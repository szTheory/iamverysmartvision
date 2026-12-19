#!/bin/sh
# SPDX-License-Identifier: MIT
# The frontend-free half of the capture capability gate (plan 95-01, CAP-01, CAP-02, D-95-04, D-95-11).
# This helper decodes a captured frame PNG and a captured PCM WAV, refuses an owner or out-of-fixture
# content path, refuses a stub module by its sentinel and fails on a zero capture. None of these modes
# starts a frontend or touches the network, so every guard the capture lane relies on is re-run on
# every gate without the hosted attempt. The hosted run is the one thing this helper cannot prove.
# Usage:
#   sh capture-selftest.sh --frame <png>
#   sh capture-selftest.sh --pcm <wav>
#   sh capture-selftest.sh --slot-frame <raw> <k>
#   sh capture-selftest.sh --expect-frame <frame-file>
#   sh capture-selftest.sh --compare-frames <hash-a> <hash-b>
#   sh capture-selftest.sh --index-plane <png> <palette> <k>
#   sh capture-selftest.sh --pcm-summary <wav>
#   sh capture-selftest.sh --pcm-compare <wav> <frames> <peak> <first-nonzero>
#   sh capture-selftest.sh --content-path <path> <fixture-root>
#   sh capture-selftest.sh --module-is-stub <file>
#   sh capture-selftest.sh --zero-capture <count>
#   sh capture-selftest.sh --cases <root> <ran>
#   sh capture-selftest.sh --selftests <inventory> <ran>
# Findings are `-- FAIL <token>: <detail>` lines; exit 0 on pass, 1 on any finding, 2 on a refused
# content path, an absent decoder or a malformed hash argument, 3 on usage. The pin is the only
# spelling source for the frame geometry, bit depth, colour type, interlace flag, distinct-colour
# floor, slot header size, aligned/misaligned indices and PCM tolerances; the helper types none of
# those values. The decoders are python3 -I child processes, so this helper stays
# POSIX and runs under sh and dash. This rule lives in its own file for the same reason
# selftest-inventory.sh and verify-targets.sh do: a guard inlined in the step is reachable only by
# the step running itself.
LC_ALL=C; export LC_ALL
[ "$#" -ge 1 ] || exit 3

here=$(cd "$(dirname "$0")" && pwd) || exit 3
root=$(cd "$here/../.." && pwd) || exit 3
PIN=$root/data/expected/capture-media.ids

pin_val() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$PIN"; }
pin_rows() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print }' "$PIN"; }
limit() { awk -v k="$1" '!/^#/ && $1 == "limit" && $2 == k { print $3; exit }' "$PIN"; }
physical() { (cd -P -- "$1" 2> /dev/null && pwd -P); }

# Resolve a path's final component through any symlink chain and its directory through `cd -P`.
# `physical` cannot be used on a file (cd fails on a non-directory), so a symlink *file* inside the
# root would otherwise pass the containment test unresolved (review WR-03).
physical_path() {
  pp_path=$1
  pp_hops=0
  while [ -L "$pp_path" ] && [ "$pp_hops" -lt 40 ]; do
    pp_link=$(readlink "$pp_path" 2> /dev/null) || return 1
    case $pp_link in
      /*) pp_path=$pp_link ;;
      *) pp_path=$(dirname "$pp_path")/$pp_link ;;
    esac
    pp_hops=$((pp_hops + 1))
  done
  [ "$pp_hops" -lt 40 ] || return 1
  pp_dir=$(physical "$(dirname "$pp_path")") || return 1
  [ -n "$pp_dir" ] || return 1
  printf '%s/%s\n' "$pp_dir" "$(basename "$pp_path")"
}

# The pin is an inventory: an absent or empty one is a named finding, never a quiet pass.
pin_ready() {
  if [ ! -f "$PIN" ] || ! grep -q '[^[:space:]]' "$PIN" 2> /dev/null; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  return 0
}

# One PNG decoder for both modes (plan 96-02): `frame` prints the size and distinct-colour count and
# enforces the distinct floor exactly as before; `index` maps every pixel to exactly one palette entry
# and prints the runner's index-row hash. The signature/IHDR/IDAT/filter code is shared, so the two
# modes cannot disagree about a pixel.
png_decode() {
  python3 -I - "$@" <<'PY'
import hashlib
import struct
import sys
import zlib

mode = sys.argv[1]
path = sys.argv[2]
want_depth = int(sys.argv[3])
want_colour = int(sys.argv[4])
want_interlace = int(sys.argv[5])
want_geom = sys.argv[6]
want_distinct = int(sys.argv[7])
palette_path = sys.argv[8] if mode == 'index' else None
want_k = sys.argv[9] if mode == 'index' else None

MAX_BYTES = 64 * 1024 * 1024


def fail(msg):
    print('-- FAIL capture-frame-format: %s' % msg)
    sys.exit(1)


def fail_token(tok, msg):
    print('-- FAIL %s: %s' % (tok, msg))
    sys.exit(1)


def parse_palette(p):
    triples = {}
    duplicate = False
    try:
        with open(p, 'r', encoding='ascii') as fh:
            for raw in fh:
                parts = raw.split()
                if not parts or parts[0].startswith('#'):
                    continue
                if parts[0] != 'palette':
                    continue
                if len(parts) == 2 and parts[1].startswith('entries='):
                    continue
                if len(parts) != 5:
                    continue
                try:
                    idx = int(parts[1])
                    rgb = (int(parts[2]), int(parts[3]), int(parts[4]))
                except ValueError:
                    fail_token('capture-selftest-inventory', 'bad palette row %s' % raw.strip())
                if rgb in triples:
                    duplicate = True
                else:
                    triples[rgb] = idx
    except OSError:
        fail_token('capture-selftest-inventory', 'cannot read %s' % p)
    if not triples:
        fail_token('capture-selftest-inventory', 'empty palette %s' % p)
    if duplicate:
        fail_token('capture-palette-unmapped', 'duplicate triple in %s' % p)
    return triples


try:
    with open(path, 'rb') as fh:
        data = fh.read(MAX_BYTES + 1)
except OSError:
    fail('cannot read %s' % path)
if len(data) > MAX_BYTES:
    fail('file larger than %d bytes' % MAX_BYTES)
if data[:8] != b'\x89PNG\r\n\x1a\n':
    fail('not a PNG signature')

pos = 8
ihdr = None
idat = []
while pos + 8 <= len(data):
    length = struct.unpack('>I', data[pos:pos + 4])[0]
    typ = data[pos + 4:pos + 8]
    if length > MAX_BYTES or pos + 12 + length > len(data):
        fail('truncated chunk')
    body = data[pos + 8:pos + 8 + length]
    if typ == b'IHDR':
        if length != 13:
            fail('bad IHDR length')
        ihdr = struct.unpack('>IIBBBBB', body)
    elif typ == b'IDAT':
        idat.append(body)
    elif typ == b'IEND':
        break
    pos += 12 + length
if ihdr is None:
    fail('no IHDR')

width, height, depth, colour, compression, filt, interlace = ihdr
if depth != want_depth or colour != want_colour or interlace != want_interlace:
    fail('depth=%d colour=%d interlace=%d' % (depth, colour, interlace))
if colour != 2:
    fail('unsupported colour type %d' % colour)
if compression != 0 or filt != 0:
    fail('unsupported compression or filter method')
if width == 0 or height == 0:
    fail('empty image')
if width > 100000 or height > 100000:
    fail('image dimensions out of range')
if not idat:
    fail('no IDAT')

try:
    d = zlib.decompressobj()
    raw = d.decompress(b''.join(idat), MAX_BYTES + 1)
except zlib.error:
    fail('bad zlib stream')
if len(raw) > MAX_BYTES:
    fail('image data larger than %d bytes' % MAX_BYTES)

bpp = 3
stride = width * bpp
if len(raw) < height * (stride + 1):
    fail('short image data')


def paeth(a, b, c):
    p = a + b - c
    pa = abs(p - a)
    pb = abs(p - b)
    pc = abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


triples = parse_palette(palette_path) if mode == 'index' else None
digits = b'0123456789ABCDEF'
prev = bytearray(stride)
distinct = set()
index_rows = []
off = 0
for _y in range(height):
    ft = raw[off]
    off += 1
    line = bytearray(raw[off:off + stride])
    off += stride
    if ft == 0:
        pass
    elif ft == 1:
        for i in range(bpp, stride):
            line[i] = (line[i] + line[i - bpp]) & 0xff
    elif ft == 2:
        for i in range(stride):
            line[i] = (line[i] + prev[i]) & 0xff
    elif ft == 3:
        for i in range(stride):
            left = line[i - bpp] if i >= bpp else 0
            line[i] = (line[i] + ((left + prev[i]) >> 1)) & 0xff
    elif ft == 4:
        for i in range(stride):
            left = line[i - bpp] if i >= bpp else 0
            up_left = prev[i - bpp] if i >= bpp else 0
            line[i] = (line[i] + paeth(left, prev[i], up_left)) & 0xff
    else:
        fail('bad filter %d' % ft)
    if mode == 'frame':
        for x in range(width):
            distinct.add(bytes(line[x * 3:x * 3 + 3]))
    else:
        row = bytearray()
        for x in range(width):
            rgb = (line[x * 3], line[x * 3 + 1], line[x * 3 + 2])
            idx = triples.get(rgb)
            if idx is None:
                fail_token('capture-palette-unmapped', 'pixel %d %d rgb=%d,%d,%d' % (x, _y, rgb[0], rgb[1], rgb[2]))
            if idx == 16:
                fail_token('capture-frame-blank', 'pixel %d %d maps to the blank entry' % (x, _y))
            if idx < 0 or idx > 15:
                fail('palette index %d out of range' % idx)
            row.append(idx)
        index_rows.append(row)
    prev = line

geom = '%dx%d' % (width, height)
if mode == 'frame':
    count = len(distinct)
    print('size=%s distinct=%d' % (geom, count))
    if geom != want_geom:
        print('-- FAIL capture-frame-geometry: %s want %s' % (geom, want_geom))
        sys.exit(1)
    if count < want_distinct:
        print('-- FAIL capture-frame-uniform: distinct=%d want>=%d' % (count, want_distinct))
        sys.exit(1)
    sys.exit(0)

if geom != want_geom:
    print('-- FAIL capture-frame-geometry: %s want %s' % (geom, want_geom))
    sys.exit(1)
colours = set()
for row in index_rows:
    colours.update(row)
h = hashlib.sha256()
for row in index_rows:
    h.update(bytes(digits[i] for i in row) + b'\n')
uniform = 1 if len(colours) < want_distinct else 0
print('frame=%s sha256=%s uniform=%d colours=%d' % (want_k, h.hexdigest(), uniform, len(colours)))
sys.exit(0)
PY
}

# Decode one PNG and judge it against the pin. Prints `size=<w>x<h> distinct=<n>` and exits 0 only
# when the geometry equals frame-geometry and the distinct count is at least frame-distinct-min.
# A different IHDR (bit depth, colour type, interlace) is capture-frame-format, a wrong geometry is
# capture-frame-geometry and too few colours is capture-frame-uniform.
do_frame() {
  df_png=$1
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pin_ready || return 1
  df_depth=$(pin_val frame-bit-depth)
  df_colour=$(pin_val frame-colour-type)
  df_interlace=$(pin_val frame-interlace)
  df_geom=$(pin_val frame-geometry)
  df_distinct=$(pin_val frame-distinct-min)
  if [ -z "$df_depth" ] || [ -z "$df_colour" ] || [ -z "$df_interlace" ] \
    || [ -z "$df_geom" ] || [ -z "$df_distinct" ]; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  png_decode frame "$df_png" "$df_depth" "$df_colour" "$df_interlace" "$df_geom" "$df_distinct"
}

# Map one PNG to the palette's indices and print the runner's index-row hash (plan 96-02): every
# pixel must match exactly one palette triple, the blank entry (index 16) is refused in a displayed
# frame, and `uniform` is 1 when the distinct index count is below the pin's floor.
do_index_plane() {
  ip_png=$1
  ip_pal=$2
  ip_k=$3
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pin_ready || return 1
  ip_depth=$(pin_val frame-bit-depth)
  ip_colour=$(pin_val frame-colour-type)
  ip_interlace=$(pin_val frame-interlace)
  ip_geom=$(pin_val frame-geometry)
  ip_distinct=$(pin_val frame-distinct-min)
  if [ -z "$ip_depth" ] || [ -z "$ip_colour" ] || [ -z "$ip_interlace" ] \
    || [ -z "$ip_geom" ] || [ -z "$ip_distinct" ]; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  png_decode index "$ip_png" "$ip_depth" "$ip_colour" "$ip_interlace" "$ip_geom" "$ip_distinct" "$ip_pal" "$ip_k"
}

# Parse a runner `--video-raw` stream and hash one slot (plan 96-02, CAP-03, D-96-03). The stream is
# whole slots of `frame-header-bytes` + width*height, each header big-endian: index at 8, width at 16,
# height at 20, flags at 24. A trailing remainder is capture-slot-truncated, a header geometry that
# differs from the pin is capture-slot-geometry, no slot with the wanted index is capture-slot-missing,
# and the selected plane must be 0..15 (0xFF is capture-frame-blank, anything else capture-frame-format).
# The hash is the runner's index-row text hash: 159 uppercase hex characters plus a newline per row.
do_slot_frame() {
  sf_raw=$1
  sf_k=$2
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pin_ready || return 1
  sf_geom=$(pin_val frame-geometry)
  sf_hdr=$(pin_val frame-header-bytes)
  sf_distinct=$(pin_val frame-distinct-min)
  if [ -z "$sf_geom" ] || [ -z "$sf_hdr" ] || [ -z "$sf_distinct" ]; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  python3 -I - "$sf_raw" "$sf_k" "$sf_geom" "$sf_hdr" "$sf_distinct" <<'PY'
import hashlib
import struct
import sys

path = sys.argv[1]
want_k = int(sys.argv[2])
want_geom = sys.argv[3]
header_bytes = int(sys.argv[4])
want_distinct = int(sys.argv[5])

MAX_BYTES = 64 * 1024 * 1024
digits = b'0123456789ABCDEF'

try:
    w_str, h_str = want_geom.split('x', 1)
    width = int(w_str)
    height = int(h_str)
except ValueError:
    print('-- FAIL capture-selftest-inventory: frame-geometry %s' % want_geom)
    sys.exit(1)
if width <= 0 or height <= 0 or header_bytes < 28:
    print('-- FAIL capture-selftest-inventory: frame-geometry %s header=%d' % (want_geom, header_bytes))
    sys.exit(1)
slot_bytes = header_bytes + width * height

try:
    with open(path, 'rb') as fh:
        data = fh.read(MAX_BYTES + 1)
except OSError:
    print('-- FAIL capture-slot-truncated: cannot read %s' % path)
    sys.exit(1)
if len(data) > MAX_BYTES:
    print('-- FAIL capture-slot-truncated: size=%d' % len(data))
    sys.exit(1)

count = len(data) // slot_bytes
remainder = len(data) % slot_bytes
if remainder != 0:
    print('-- FAIL capture-slot-truncated: remainder=%d slot=%d' % (remainder, slot_bytes))
    sys.exit(1)

selected = None
selected_off = 0
uniform = 0
for i in range(count):
    off = i * slot_bytes
    idx = struct.unpack('>Q', data[off + 8:off + 16])[0]
    sw = struct.unpack('>I', data[off + 16:off + 20])[0]
    sh = struct.unpack('>I', data[off + 20:off + 24])[0]
    if sw != width or sh != height:
        print('-- FAIL capture-slot-geometry: index=%d got=%dx%d want=%dx%d' % (idx, sw, sh, width, height))
        sys.exit(1)
    plane = data[off + header_bytes:off + slot_bytes]
    if len(set(plane)) < want_distinct:
        uniform += 1
    if idx == want_k:
        selected = plane
        selected_off = off

if selected is None:
    print('-- FAIL capture-slot-missing: frame=%d frames=%d' % (want_k, count))
    sys.exit(1)

for pos, b in enumerate(selected):
    if b == 0xFF:
        print('-- FAIL capture-frame-blank: frame=%d offset=%d' % (want_k, pos))
        sys.exit(1)
    if b > 15:
        print('-- FAIL capture-frame-format: frame=%d offset=%d byte=%d' % (want_k, pos, b))
        sys.exit(1)

h = hashlib.sha256()
for y in range(height):
    row = selected[y * width:(y + 1) * width]
    h.update(bytes(digits[p] for p in row) + b'\n')
flags = struct.unpack('>I', data[selected_off + 24:selected_off + 28])[0]
print('frame=%d sha256=%s frames=%d uniform=%d displayed=%d' % (want_k, h.hexdigest(), count, uniform, flags & 1))
sys.exit(0)
PY
}

# Read the independent `sha256-text` line from a committed frame literal (plan 96-02): the aligned
# rung compares the runner/frontend hash against this hand-derived value, never against a run's output.
do_expect_frame() {
  ef_file=$1
  ef_val=$(sed -n 's/^sha256-text \([0-9a-f][0-9a-f]*\)$/\1/p' "$ef_file" 2> /dev/null | head -n 1)
  case $ef_val in
    '')
      printf -- '-- FAIL capture-frame-format: no sha256-text line in %s\n' "$ef_file"
      return 1
      ;;
  esac
  if [ "${#ef_val}" -ne 64 ]; then
    printf -- '-- FAIL capture-frame-format: sha256-text length %d in %s\n' "${#ef_val}" "$ef_file"
    return 1
  fi
  printf 'sha256=%s\n' "$ef_val"
  return 0
}

# Compare two frame hashes (plan 96-02, D-96-03): equal is `compare=match` and exit 0, different is
# `compare=mismatch` and exit 1, and anything that is not two 64-character lowercase hex strings is
# capture-frame-format and exit 2. This is the misaligned control's must-fail limb.
do_compare_frames() {
  cf_a=$1
  cf_b=$2
  cf_ok=1
  case $cf_a in
    '' | *[!0-9a-f]*) cf_ok=0 ;;
  esac
  case $cf_b in
    '' | *[!0-9a-f]*) cf_ok=0 ;;
  esac
  [ "${#cf_a}" -eq 64 ] || cf_ok=0
  [ "${#cf_b}" -eq 64 ] || cf_ok=0
  if [ "$cf_ok" -ne 1 ]; then
    printf -- '-- FAIL capture-frame-format: compare needs two 64-character lowercase hex hashes\n'
    return 2
  fi
  if [ "$cf_a" = "$cf_b" ]; then
    printf 'compare=match\n'
    return 0
  fi
  printf 'compare=mismatch\n'
  return 1
}

# Decode one WAV and judge it against the pin. The pinned frontend writes a non-standard 56-byte
# header (five-byte tags: a four-character tag plus a NUL pad), so a chunk's 4-byte little-endian size
# follows the pad and its payload starts twelve bytes after the tag, never at a fixed 44-byte RIFF
# offset. The payload is read to exactly the declared `data` size, so bytes after the samples (a
# trailing LIST/INFO chunk is a normal RIFF structure) are never interpreted as audio, and the `data`
# tag is accepted only when its declared size is a positive whole number of 16-bit stereo frames that
# fits in the file, so a `data` literal inside an earlier metadata chunk is not taken as the payload.
# Prints `peak=<n>` and exits 0 only when the maximum absolute sample is at least pcm-peak-min. A zero
# peak is capture-pcm-silent; no usable data chunk is capture-pcm-header.
do_pcm() {
  dp_wav=$1
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pin_ready || return 1
  dp_min=$(pin_val pcm-peak-min)
  if [ -z "$dp_min" ]; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  python3 -I - "$dp_wav" "$dp_min" <<'PY'
import struct
import sys

path = sys.argv[1]
want = int(sys.argv[2])
MAX_BYTES = 256 * 1024 * 1024

# The pinned build's chunk layout (D-95-04), measured from the real 1.22.2 WAV header: a
# four-character tag, a NUL pad, three pad bytes, then a 4-byte little-endian size, so the payload
# starts twelve bytes after the tag and the size sits at tag+8. Named here so the offset is one
# contract, not a magic number in the loop below.
DATA_SIZE_OFF = 8        # four-character tag + NUL pad + three pad bytes
DATA_PAYLOAD_OFF = 12    # tag + pad + size + three-byte alignment pad
FRAME_BYTES = 4          # 16-bit stereo: one left sample and one right sample

try:
    with open(path, 'rb') as fh:
        data = fh.read(MAX_BYTES + 1)
except OSError:
    print('-- FAIL capture-pcm-header: cannot read %s' % path)
    sys.exit(1)
if len(data) > MAX_BYTES:
    print('-- FAIL capture-pcm-header: file larger than %d bytes' % MAX_BYTES)
    sys.exit(1)

# Locate the PCM data chunk by its declared size, never by the first literal `data` bytes in the
# file: a LIST/INFO chunk may legally carry the four bytes `data` before the real payload. An
# occurrence is the data chunk only when its declared size is a positive whole number of 16-bit
# stereo frames and the declared payload fits inside the file. The payload is then exactly that many
# bytes, so a trailing chunk after the samples contributes nothing to the peak (review CR-01).
declared = 0
payload = b''
pos = 0
while True:
    at = data.find(b'data', pos)
    if at < 0:
        break
    pos = at + 1
    if at + DATA_PAYLOAD_OFF + FRAME_BYTES > len(data):
        continue
    size_at = at + DATA_SIZE_OFF
    cand = struct.unpack('<I', data[size_at:size_at + 4])[0]
    if cand < FRAME_BYTES or cand % FRAME_BYTES != 0:
        continue
    if at + DATA_PAYLOAD_OFF + cand > len(data):
        continue
    declared = cand
    payload = data[at + DATA_PAYLOAD_OFF:at + DATA_PAYLOAD_OFF + cand]
    break
if declared == 0:
    # Diagnostic: the first 64 bytes identify the writer's chunk layout when a header fails to parse.
    print('-- FAIL capture-pcm-header: no data chunk with a declared size head=%s' % data[:64].hex())
    sys.exit(1)
if len(payload) < declared:
    print('-- FAIL capture-pcm-header: data size=%d available=%d' % (declared, len(payload)))
    sys.exit(1)
peak = 0
usable = len(payload) // FRAME_BYTES * FRAME_BYTES
for left, right in struct.iter_unpack('<hh', payload[:usable]):
    if abs(left) > peak:
        peak = abs(left)
    if abs(right) > peak:
        peak = abs(right)
print('peak=%d' % peak)
if peak < want:
    print('-- FAIL capture-pcm-silent: peak=%d want>=%d' % (peak, want))
    sys.exit(1)
sys.exit(0)
PY
}

# One PCM summary/comparator for both modes (plan 96-02, CAP-03): it locates each chunk whether the
# writer used a standard four-byte tag (size at tag+4, payload at tag+8; the runner's --audio-wav) or
# the pinned frontend's non-standard five-byte tag padded to a four-byte boundary (size at
# align4(tag+5), payload after the size; the frontend's 56-byte header). The fmt payload supplies the
# channel count and bit depth (16-bit, one or two channels), and the data payload is read to exactly
# its declared size. The summary uses the first channel, because the module duplicates mono into both
# channels. `--pcm-compare` requires the callback's peak exactly and its frames and first-nonzero
# within the pin's named tolerances; a zero callback frame count is capture-pcm-empty.
pcm_decode() {
  python3 -I - "$@" <<'PY'
import struct
import sys

mode = sys.argv[1]
path = sys.argv[2]
if mode == 'compare':
    want_frames = int(sys.argv[3])
    want_peak = int(sys.argv[4])
    want_first = int(sys.argv[5])
    tol_frames = int(sys.argv[6])
    tol_first = int(sys.argv[7])

MAX_BYTES = 256 * 1024 * 1024


def header(msg):
    print('-- FAIL capture-pcm-header: %s' % msg)
    sys.exit(1)


def align4(n):
    return (n + 3) & ~3


# The size field of a chunk tag sits at one of three offsets: a standard four-byte tag has it at
# tag+4; the pinned frontend's five-byte tag has it at tag+8 when the tag is four-aligned (the data
# tag) and at align4(tag+5) when it is not (the fmt tag). Try each in turn so one decoder serves both
# the frontend's non-standard header and the runner's standard one.
def size_offsets(at):
    out = []
    for off in (at + 4, at + 8, align4(at + 5)):
        if off not in out:
            out.append(off)
    return out


try:
    with open(path, 'rb') as fh:
        data = fh.read(MAX_BYTES + 1)
except OSError:
    header('cannot read %s' % path)
if len(data) > MAX_BYTES:
    header('file larger than %d bytes' % MAX_BYTES)

channels = None
bits = None
pos = 0
while channels is None:
    at = data.find(b'fmt ', pos)
    if at < 0:
        break
    pos = at + 1
    for size_off in size_offsets(at):
        payload_off = size_off + 4
        if payload_off + 16 > len(data):
            continue
        size = struct.unpack('<I', data[size_off:size_off + 4])[0]
        if size < 16 or payload_off + size > len(data):
            continue
        fmt, ch, rate, byte_rate, block_align, bps = struct.unpack('<HHIIHH', data[payload_off:payload_off + 16])
        if fmt != 1 or ch not in (1, 2) or bps != 16 or block_align != ch * 2:
            continue
        channels = ch
        bits = bps
        break
if channels is None:
    header('no usable fmt chunk head=%s' % data[:64].hex())
frame_bytes = channels * (bits // 8)

declared = 0
payload = b''
pos = 0
while declared == 0:
    at = data.find(b'data', pos)
    if at < 0:
        break
    pos = at + 1
    for size_off in size_offsets(at):
        payload_off = size_off + 4
        if payload_off + frame_bytes > len(data):
            continue
        cand = struct.unpack('<I', data[size_off:size_off + 4])[0]
        if cand < frame_bytes or cand % frame_bytes != 0:
            continue
        if payload_off + cand > len(data):
            continue
        declared = cand
        payload = data[payload_off:payload_off + cand]
        break
if declared == 0:
    header('no data chunk with a declared size head=%s' % data[:64].hex())
if len(payload) < declared:
    header('data size=%d available=%d' % (declared, len(payload)))

frames = declared // frame_bytes
peak = 0
first = -1
for i in range(frames):
    sample = struct.unpack('<h', payload[i * frame_bytes:i * frame_bytes + 2])[0]
    a = abs(sample)
    if a > peak:
        peak = a
    if sample != 0 and first < 0:
        first = i
if mode == 'summary':
    print('frames=%d peak=%d first-nonzero=%d' % (frames, peak, first))
    sys.exit(0)
if want_frames == 0:
    print('-- FAIL capture-pcm-empty: frames=0')
    sys.exit(1)
if peak != want_peak or abs(frames - want_frames) > tol_frames or abs(first - want_first) > tol_first:
    print('-- FAIL capture-pcm-mismatch: frames=%d want=%d peak=%d want=%d first-nonzero=%d want=%d'
          % (frames, want_frames, peak, want_peak, first, want_first))
    sys.exit(1)
print('pcm-compare=match frames=%d peak=%d first-nonzero=%d' % (frames, peak, first))
sys.exit(0)
PY
}

# Print the frontend WAV's frames, peak and first-nonzero sample.
do_pcm_summary() {
  ps_wav=$1
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pcm_decode summary "$ps_wav"
}

# Compare the frontend WAV's summary with the callback's three values under the pin's named tolerances.
do_pcm_compare() {
  pc_wav=$1
  pc_frames=$2
  pc_peak=$3
  pc_first=$4
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  pin_ready || return 1
  pc_tol_frames=$(limit pcm-frames-tolerance)
  pc_tol_first=$(limit pcm-first-nonzero-tolerance)
  if [ -z "$pc_tol_frames" ] || [ -z "$pc_tol_first" ]; then
    printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
    return 1
  fi
  pcm_decode compare "$pc_wav" "$pc_frames" "$pc_peak" "$pc_first" "$pc_tol_frames" "$pc_tol_first"
}

# Refuse an owner or out-of-fixture content path before any open. A path is refused when it is
# absolute, carries a `..` component, has `refs` as its first meaningful component, or (for an
# existing path) does not resolve under the fixture root. Empty and `.` components are collapsed
# before the first-component rule, so `.//refs/x` and `././/refs/x` are the same path as `refs/x`
# (review WR-02). The whole target is resolved, so a symlink file inside the root that points outside
# is refused too (review WR-03). A refused path is named in one line and its bytes are never read,
# statted, copied or hashed.
do_content_path() {
  cp_path=$1
  cp_root=$2
  cp_bad=0
  case $cp_path in
    '' | /*) cp_bad=1 ;;
  esac
  # Walk the components, discarding empty and `.` ones, and check the first meaningful component.
  cp_scan=$cp_path
  cp_first=
  while :; do
    cp_comp=${cp_scan%%/*}
    case $cp_comp in
      '' | .) ;;
      *)
        cp_first=$cp_comp
        break
        ;;
    esac
    case $cp_scan in
      */*) cp_scan=${cp_scan#*/} ;;
      *) break ;;
    esac
  done
  [ "$cp_first" = "refs" ] && cp_bad=1
  cp_rest=$cp_path
  while :; do
    cp_comp=${cp_rest%%/*}
    [ "$cp_comp" = ".." ] && cp_bad=1
    case $cp_rest in
      */*) cp_rest=${cp_rest#*/} ;;
      *) break ;;
    esac
  done
  if [ "$cp_bad" -eq 0 ] && [ -e "$cp_root/$cp_path" ]; then
    cp_target=$cp_root/$cp_path
    cp_real=$(physical "$cp_root")
    cp_treal=$(physical_path "$cp_target")
    if [ -z "$cp_real" ] || [ -z "$cp_treal" ]; then
      cp_bad=1
    else
      case "$cp_treal" in
        "$cp_real" | "$cp_real"/*) ;;
        *) cp_bad=1 ;;
      esac
    fi
  fi
  if [ "$cp_bad" -ne 0 ]; then
    printf -- '-- FAIL capture-content-path-refused: %s\n' "$cp_path"
    return 2
  fi
  return 0
}

# Refuse a module carrying the stub sentinel before it is run. The sentinel is the library_name the
# project-authored stub reports; a real module must not carry it, so a file without it is module=real.
do_module_is_stub() {
  ms_file=$1
  if [ ! -f "$ms_file" ] || [ ! -r "$ms_file" ]; then
    printf -- '-- FAIL capture-stub-unreadable: %s\n' "$ms_file"
    return 2
  fi
  if LC_ALL=C grep -a -q -F -e 'ivs-capture-stub' "$ms_file"; then
    printf 'module=stub\n'
    return 0
  fi
  printf 'module=real\n'
  return 1
}

# Zero captures is a failure, never a skip: only a positive integer passes, zero and a non-integer
# are named failures and there is no skip branch.
do_zero_capture() {
  zc=$1
  case $zc in
    '' | *[!0-9]*)
      printf -- '-- FAIL capture-zero-capture-unmeasured: %s\n' "$zc"
      return 1
      ;;
  esac
  if [ "${#zc}" -gt 9 ]; then
    printf -- '-- FAIL capture-zero-capture-unmeasured: %s\n' "$zc"
    return 1
  fi
  if [ "$zc" -eq 0 ]; then
    printf -- '-- FAIL capture-zero-capture: %s\n' "$zc"
    return 1
  fi
  printf 'capture-count=%s\n' "$zc"
  return 0
}

# Decode one committed base64 fixture into the case scratch tree. The fixture bytes are committed as
# text because the gate's hygiene history rule refuses a binary-by-name file; the decoded bytes are
# the same committed bytes, and the decoders judge them exactly as they judge a captured artifact.
decode_fixture() {
  dc_src=$1
  dc_dst=$2
  if ! command -v python3 > /dev/null 2>&1; then
    printf -- '-- FAIL capture-decoder-unavailable: python3\n'
    return 2
  fi
  python3 -I - "$dc_src" "$dc_dst" <<'PY'
import base64
import sys

with open(sys.argv[1], 'r', encoding='ascii') as fh:
    data = base64.b64decode(fh.read())
with open(sys.argv[2], 'wb') as fh:
    fh.write(data)
PY
}

case $1 in
  --frame)
    [ "$#" -eq 2 ] || exit 3
    do_frame "$2"
    exit $?
    ;;
  --pcm)
    [ "$#" -eq 2 ] || exit 3
    do_pcm "$2"
    exit $?
    ;;
  --slot-frame)
    [ "$#" -eq 3 ] || exit 3
    do_slot_frame "$2" "$3"
    exit $?
    ;;
  --expect-frame)
    [ "$#" -eq 2 ] || exit 3
    do_expect_frame "$2"
    exit $?
    ;;
  --compare-frames)
    [ "$#" -eq 3 ] || exit 3
    do_compare_frames "$2" "$3"
    exit $?
    ;;
  --index-plane)
    [ "$#" -eq 4 ] || exit 3
    do_index_plane "$2" "$3" "$4"
    exit $?
    ;;
  --pcm-summary)
    [ "$#" -eq 2 ] || exit 3
    do_pcm_summary "$2"
    exit $?
    ;;
  --pcm-compare)
    [ "$#" -eq 5 ] || exit 3
    do_pcm_compare "$2" "$3" "$4" "$5"
    exit $?
    ;;
  --content-path)
    [ "$#" -eq 3 ] || exit 3
    do_content_path "$2" "$3"
    exit $?
    ;;
  --module-is-stub)
    [ "$#" -eq 2 ] || exit 3
    do_module_is_stub "$2"
    exit $?
    ;;
  --zero-capture)
    [ "$#" -eq 2 ] || exit 3
    do_zero_capture "$2"
    exit $?
    ;;
  --cases)
    [ "$#" -eq 3 ] || exit 3
    case_root=$2
    ran=$3
    PIN=$case_root/data/expected/capture-media.ids
    if [ ! -f "$PIN" ] || ! grep -q '[^[:space:]]' "$PIN" 2> /dev/null; then
      printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
      exit 1
    fi
    # The committed fixtures resolve beside the helper's own tree, never under <root>: the control
    # runner copies only the tree and exports the real CHECK_DIR, and the toy tree carries no
    # fixture bytes, so a root-relative lookup would make every control case fail for a missing
    # fixture instead of the behavior it plants. The manifest requires committed binary outputs to
    # live under fixtures/<id>/, so the synthetic media live there rather than under tools/check.
    fxdir=$here/../../fixtures/FX-capture-selftest-media
    case_tmp=$(mktemp -d "${TMPDIR:-/tmp}/ivs-capture-cases.XXXXXX") || exit 1
    trap 'rm -rf "$case_tmp"' 0 1 2 15
    frame_two=$case_tmp/frame-two-colours.png
    frame_uni=$case_tmp/frame-uniform.png
    pcm_tone=$case_tmp/pcm-tone.wav
    pcm_silent=$case_tmp/pcm-silent.wav
    pcm_silent_trailing=$case_tmp/pcm-silent-trailing.wav
    fixture_ok=1
    decode_fixture "$fxdir/frame-two-colours.png.b64" "$frame_two" || fixture_ok=0
    decode_fixture "$fxdir/frame-uniform.png.b64" "$frame_uni" || fixture_ok=0
    decode_fixture "$fxdir/pcm-tone.wav.b64" "$pcm_tone" || fixture_ok=0
    decode_fixture "$fxdir/pcm-silent.wav.b64" "$pcm_silent" || fixture_ok=0
    decode_fixture "$fxdir/pcm-silent-trailing.wav.b64" "$pcm_silent_trailing" || fixture_ok=0
    if [ "$fixture_ok" -ne 1 ]; then
      printf -- '-- FAIL capture-selftest-unrunnable: fixtures the committed base64 media did not decode\n'
      exit 1
    fi
    : > "$ran" || exit 1
    rc=0
    cases=0
    case_pass() {
      cases=$((cases + 1))
      printf -- '-- capture-selftest %s ok\n' "$1"
      printf '%s\n' "$1" >> "$ran"
    }
    case_fail() {
      cases=$((cases + 1))
      printf -- '-- FAIL capture-selftest-unrunnable: %s %s\n' "$1" "$2"
      rc=1
    }

    # A committed two-colour PNG decodes at the pin's geometry and distinct-colour floor.
    out=$(do_frame "$frame_two" 2>&1)
    st=$?
    if [ "$st" -eq 0 ] && printf '%s\n' "$out" \
      | grep -q -x -F -e "size=$(pin_val frame-geometry) distinct=$(pin_val frame-distinct-min)"; then
      case_pass capture-frame-decoded
    else
      printf '%s\n' "$out"
      case_fail capture-frame-decoded "two-colour frame did not decode"
    fi

    # A uniform PNG is refused by name, never accepted as a capture.
    out=$(do_frame "$frame_uni" 2>&1)
    st=$?
    if [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-frame-uniform'; then
      case_pass capture-frame-uniform-refused
    else
      printf '%s\n' "$out"
      case_fail capture-frame-uniform-refused "uniform frame was not refused"
    fi

    # A committed tone WAV decodes to a nonzero peak at or above the pin's floor.
    out=$(do_pcm "$pcm_tone" 2>&1)
    st=$?
    pk=$(printf '%s\n' "$out" | sed -n 's/^peak=\([0-9][0-9]*\)$/\1/p' | head -n 1)
    if [ "$st" -eq 0 ] && [ -n "$pk" ] && [ "$pk" -gt 0 ]; then
      case_pass capture-pcm-peak
    else
      printf '%s\n' "$out"
      case_fail capture-pcm-peak "tone WAV did not decode to a nonzero peak"
    fi

    # An all-zero payload is refused by name, never accepted as a capture.
    out=$(do_pcm "$pcm_silent" 2>&1)
    st=$?
    if [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-silent'; then
      case_pass capture-pcm-silent-refused
    else
      printf '%s\n' "$out"
      case_fail capture-pcm-silent-refused "silent WAV was not refused"
    fi

    # A silent payload followed by a trailing LIST chunk is still silent: the decoder reads exactly
    # the declared data size, so the metadata bytes are never counted as samples (review CR-01).
    out=$(do_pcm "$pcm_silent_trailing" 2>&1)
    st=$?
    if [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-silent'; then
      case_pass capture-pcm-silent-trailing-refused
    else
      printf '%s\n' "$out"
      case_fail capture-pcm-silent-trailing-refused "trailing chunk was read as samples"
    fi

    # Content-path containment, in two halves. First, every media row of the root pin must carry a
    # relative fixture source under the pin's fixture-dir and a bare built-image name; a refs/,
    # absolute, .. or out-of-fixture source is refused by name before any open. Second, a synthetic
    # pin's refs/, outside and absolute rows are refused and a valid fixtures/ row is accepted.
    validate_media_rows() {
      vm_fx=$(pin_val fixture-dir)
      vm_rc=0
      if [ -z "$vm_fx" ]; then
        printf -- '-- FAIL capture-selftest-inventory: %s\n' "$PIN"
        return 1
      fi
      awk '!/^#/ && $1 == "media" { print $2 "|" $3 "|" $4 "|" $5 }' "$PIN" > "$case_tmp/media.rows"
      while IFS='|' read -r vm_name vm_src vm_built vm_sha; do
        if [ -z "$vm_name" ] || [ -z "$vm_src" ] || [ -z "$vm_built" ] || [ -z "$vm_sha" ]; then
          printf -- '-- FAIL capture-media-missing: %s\n' "${vm_name:-?}"
          vm_rc=1
          continue
        fi
        vm_bad=0
        case $vm_src in
          /*) vm_bad=1 ;;
        esac
        vm_first=${vm_src%%/*}
        [ "$vm_first" = "refs" ] && vm_bad=1
        [ "$vm_first" = "$vm_fx" ] || vm_bad=1
        vm_rest=$vm_src
        while :; do
          vm_comp=${vm_rest%%/*}
          [ "$vm_comp" = ".." ] && vm_bad=1
          case $vm_rest in
            */*) vm_rest=${vm_rest#*/} ;;
            *) break ;;
          esac
        done
        if [ "$vm_bad" -ne 0 ]; then
          printf -- '-- FAIL capture-content-path-refused: %s\n' "$vm_src"
          vm_rc=1
          continue
        fi
        case $vm_built in
          */* | *..*)
            printf -- '-- FAIL capture-content-path-refused: %s\n' "$vm_built"
            vm_rc=1
            ;;
        esac
      done < "$case_tmp/media.rows"
      return "$vm_rc"
    }

    cp_ok=1
    validate_media_rows || cp_ok=0

    # The synthetic pin's rows are validated by the same media-row rule: refs/, outside and
    # absolute sources are refused by name and a fixtures/ row is accepted.
    mkdir -p "$case_tmp/fixtures" "$case_tmp/outside" || cp_ok=0
    {
      printf 'fixture-dir fixtures\n'
      printf 'media refs-row refs/owner-game.ivsc owner-game.ivsc -\n'
      printf 'media outside-row outside/owner-game.ivsc owner-game.ivsc -\n'
      printf 'media absolute-row /tmp/owner-game.ivsc owner-game.ivsc -\n'
      printf 'media valid-row fixtures/FX-demo-lamp-tone-1/lamp-tone.asm lamp-tone.ivsc -\n'
    } > "$case_tmp/synth.ids" || cp_ok=0
    real_pin=$PIN
    PIN=$case_tmp/synth.ids
    synth_out=$(validate_media_rows 2>&1)
    synth_st=$?
    PIN=$real_pin
    printf '%s\n' "$synth_out" | grep -q -F -e 'capture-content-path-refused: refs/owner-game.ivsc' || cp_ok=0
    printf '%s\n' "$synth_out" | grep -q -F -e 'capture-content-path-refused: outside/owner-game.ivsc' || cp_ok=0
    printf '%s\n' "$synth_out" | grep -q -F -e 'capture-content-path-refused: /tmp/owner-game.ivsc' || cp_ok=0
    [ "$synth_st" -eq 1 ] || cp_ok=0

    # The subcommand itself refuses a refs/ path (including the `./refs/` spelling, an empty component
    # and a `.` component before `refs`) and an absolute path, and accepts a valid name.
    for bad in refs/owner-game.ivsc /tmp/owner-game.ivsc ./refs/owner-game.ivsc \
      .//refs/owner-game.ivsc ././/refs/owner-game.ivsc; do
      out=$(do_content_path "$bad" "$case_tmp/fixtures" 2>&1)
      st=$?
      { [ "$st" -eq 2 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-content-path-refused'; } || cp_ok=0
    done
    # A symlink file inside the root that resolves outside it is refused: the final component is
    # resolved, not just its directory (review WR-03).
    printf 'owner\n' > "$case_tmp/outside/owner.ivsc" || cp_ok=0
    ln -s "$case_tmp/outside/owner.ivsc" "$case_tmp/fixtures/lamp-link.ivsc" 2> /dev/null || cp_ok=0
    out=$(do_content_path "lamp-link.ivsc" "$case_tmp/fixtures" 2>&1)
    st=$?
    { [ "$st" -eq 2 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-content-path-refused'; } || cp_ok=0
    do_content_path "fixtures/FX-demo-lamp-tone-1/lamp-tone.asm" "$case_tmp/fixtures" || cp_ok=0

    if [ "$cp_ok" -eq 1 ]; then
      case_pass capture-content-path-refused
    else
      case_fail capture-content-path-refused "content path guard did not refuse"
    fi

    # A module carrying the stub sentinel is refused by name; a file without it is not.
    stub_ok=1
    printf 'ivs-capture-stub\n' > "$case_tmp/stub.bin" || stub_ok=0
    out=$(do_module_is_stub "$case_tmp/stub.bin" 2>&1)
    st=$?
    { [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -x -F -e 'module=stub'; } || stub_ok=0
    printf 'not the sentinel\n' > "$case_tmp/real.bin" || stub_ok=0
    out=$(do_module_is_stub "$case_tmp/real.bin" 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -x -F -e 'module=real'; } || stub_ok=0
    if [ "$stub_ok" -eq 1 ]; then
      case_pass capture-stub-module
    else
      case_fail capture-stub-module "stub sentinel was not refused"
    fi

    # Zero captures is a failure, never a skip; a positive count passes.
    zc_ok=1
    out=$(do_zero_capture 0 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-zero-capture'; } || zc_ok=0
    do_zero_capture 1 > /dev/null 2>&1 || zc_ok=0
    if [ "$zc_ok" -eq 1 ]; then
      case_pass capture-zero-capture
    else
      case_fail capture-zero-capture "zero capture was not refused"
    fi

    # Synthetic media for the comparison cases (plan 96-02): a two-slot raw stream whose slot 1
    # carries the committed two-colour fixture's rectangle, a truncated stream, a two-entry palette,
    # a shifted-rectangle PNG and an off-palette PNG. The slot parser and the PNG mapper must agree
    # on the two-colour plane's hash; the shifted plane must not.
    synth_ok=1
    python3 -I - "$case_tmp" <<'PY' || synth_ok=0
import struct
import sys
import zlib

out = sys.argv[1]
W, H, HDR = 159, 192, 32


def plane_rect(x0, x1, y0, y1):
    p = bytearray(W * H)
    for y in range(y0, y1):
        for x in range(x0, x1):
            p[y * W + x] = 1
    return p


def slot(index, plane):
    h = bytearray(HDR)
    struct.pack_into('>Q', h, 0, 0)
    struct.pack_into('>Q', h, 8, index)
    struct.pack_into('>I', h, 16, W)
    struct.pack_into('>I', h, 20, H)
    struct.pack_into('>I', h, 24, 1)
    return bytes(h) + bytes(plane)


uniform = bytes(W * H)
two = plane_rect(30, 90, 40, 80)
full = slot(0, uniform) + slot(1, two)
with open(out + '/slots.raw', 'wb') as fh:
    fh.write(full)
with open(out + '/slots-truncated.raw', 'wb') as fh:
    fh.write(full[:-100])
with open(out + '/palette.ids', 'w', encoding='ascii') as fh:
    fh.write('palette entries=2\npalette 0 0 0 0\npalette 1 16 64 224\n')


def chunk(typ, body):
    return struct.pack('>I', len(body)) + typ + body + struct.pack('>I', zlib.crc32(typ + body) & 0xffffffff)


def png(path, colour_at):
    raw = bytearray()
    for y in range(H):
        raw.append(0)
        for x in range(W):
            raw += bytes(colour_at(x, y))
    encoded = b'\x89PNG\r\n\x1a\n'
    encoded += chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0))
    encoded += chunk(b'IDAT', zlib.compress(bytes(raw), 9))
    encoded += chunk(b'IEND', b'')
    with open(path, 'wb') as fh:
        fh.write(encoded)


def shifted(x, y):
    return (16, 64, 224) if 31 <= x < 91 and 40 <= y < 80 else (0, 0, 0)


def offpalette(x, y):
    if x == 0 and y == 0:
        return (1, 2, 3)
    return (16, 64, 224) if 30 <= x < 90 and 40 <= y < 80 else (0, 0, 0)


png(out + '/frame-shifted.png', shifted)
png(out + '/frame-offpalette.png', offpalette)
PY

    if [ "$synth_ok" -ne 1 ]; then
      for nm in capture-slot-frame capture-slot-truncated capture-palette-unmapped \
        capture-misaligned-mismatch capture-uniform-classified; do
        case_fail "$nm" "synthetic media did not build"
      done
    else
      # The runner slot parser and the PNG palette mapper agree on the two-colour plane's hash.
      out=$(do_slot_frame "$case_tmp/slots.raw" 1 2>&1)
      st=$?
      slot_sha=$(printf '%s\n' "$out" | sed -n 's/^frame=1 sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
      out2=$(do_index_plane "$frame_two" "$case_tmp/palette.ids" 0 2>&1)
      st2=$?
      png_sha=$(printf '%s\n' "$out2" | sed -n 's/^frame=0 sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
      if [ "$st" -eq 0 ] && [ "$st2" -eq 0 ] && [ -n "$slot_sha" ] && [ "$slot_sha" = "$png_sha" ] \
        && printf '%s\n' "$out" | grep -q -x -F -e "frame=1 sha256=$slot_sha frames=2 uniform=1 displayed=1"; then
        case_pass capture-slot-frame
      else
        printf '%s\n%s\n' "$out" "$out2"
        case_fail capture-slot-frame "slot and PNG hashes did not agree"
      fi

      # A partial trailing slot is refused by name.
      out=$(do_slot_frame "$case_tmp/slots-truncated.raw" 1 2>&1)
      st=$?
      if [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-slot-truncated'; then
        case_pass capture-slot-truncated
      else
        printf '%s\n' "$out"
        case_fail capture-slot-truncated "truncated stream was not refused"
      fi

      # A pixel outside the palette is refused by name.
      out=$(do_index_plane "$case_tmp/frame-offpalette.png" "$case_tmp/palette.ids" 0 2>&1)
      st=$?
      if [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-palette-unmapped'; then
        case_pass capture-palette-unmapped
      else
        printf '%s\n' "$out"
        case_fail capture-palette-unmapped "off-palette pixel was not refused"
      fi

      # The comparison can fail: equal hashes match, the shifted plane mismatches (D-96-03).
      shifted_sha=$(do_index_plane "$case_tmp/frame-shifted.png" "$case_tmp/palette.ids" 0 2>&1 \
        | sed -n 's/^frame=0 sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
      out=$(do_compare_frames "$png_sha" "$png_sha" 2>&1)
      st=$?
      out2=$(do_compare_frames "$png_sha" "$shifted_sha" 2>&1)
      st2=$?
      if [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -x -F -e 'compare=match' \
        && [ "$st2" -eq 1 ] && printf '%s\n' "$out2" | grep -q -x -F -e 'compare=mismatch' \
        && [ -n "$shifted_sha" ] && [ "$png_sha" != "$shifted_sha" ]; then
        case_pass capture-misaligned-mismatch
      else
        printf '%s\n%s\n' "$out" "$out2"
        case_fail capture-misaligned-mismatch "the comparison could not fail"
      fi

      # The uniform classifier: the two-slot stream counts one uniform slot, the two-colour PNG none.
      out=$(do_slot_frame "$case_tmp/slots.raw" 1 2>&1)
      st=$?
      out2=$(do_index_plane "$frame_two" "$case_tmp/palette.ids" 0 2>&1)
      st2=$?
      if [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -F -e 'uniform=1' \
        && [ "$st2" -eq 0 ] && printf '%s\n' "$out2" | grep -q -F -e 'uniform=0 colours=2'; then
        case_pass capture-uniform-classified
      else
        printf '%s\n%s\n' "$out" "$out2"
        case_fail capture-uniform-classified "uniform classification was wrong"
      fi
    fi

    # The PCM comparison is a real summary comparison, never peak-only (plan 96-02, review WR-05): the
    # committed tone matches frames=4800 peak=9999 first-nonzero=1; a wrong peak, an all-zero stream, a
    # one-frame count difference and a one-sample first-nonzero difference fail under the pin's zero
    # tolerances; a zero callback frame count is capture-pcm-empty and a header-only WAV is
    # capture-pcm-header.
    pcm_ok=1
    out=$(do_pcm_summary "$pcm_tone" 2>&1)
    st=$?
    { [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -x -F -e 'frames=4800 peak=9999 first-nonzero=1'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_tone" 4800 9999 1 2>&1)
    st=$?
    { [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -F -e 'pcm-compare=match'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_tone" 4800 9000 1 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-mismatch'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_tone" 0 9999 1 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-empty'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_silent" 4800 9999 1 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-mismatch'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_tone" 4801 9999 1 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-mismatch'; } || pcm_ok=0
    out=$(do_pcm_compare "$pcm_tone" 4800 9999 2 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-mismatch'; } || pcm_ok=0
    python3 -I - "$pcm_tone" "$case_tmp/pcm-no-data.wav" <<'PY' || pcm_ok=0
import sys

with open(sys.argv[1], 'rb') as fh:
    data = fh.read(44)
with open(sys.argv[2], 'wb') as fh:
    fh.write(data)
PY
    out=$(do_pcm_summary "$case_tmp/pcm-no-data.wav" 2>&1)
    st=$?
    { [ "$st" -eq 1 ] && printf '%s\n' "$out" | grep -q -F -e 'capture-pcm-header'; } || pcm_ok=0
    # The runner's --audio-wav writes a standard 44-byte RIFF header (mono s16le), not the frontend's
    # non-standard 56-byte one; the same decoder must parse it, or the lane's diagnostic runner summary
    # would fail capture-pcm-header (the 96-04 hosted run's cause).
    python3 -I - "$case_tmp/pcm-standard.wav" <<'PY' || pcm_ok=0
import struct
import sys

frames = 4800
payload = b''.join(struct.pack('<h', 9999 if i == 1 else 0) for i in range(frames))
hdr = b'RIFF' + struct.pack('<I', 36 + len(payload)) + b'WAVE'
hdr += b'fmt ' + struct.pack('<IHHIIHH', 16, 1, 1, 48000, 96000, 2, 16)
hdr += b'data' + struct.pack('<I', len(payload))
with open(sys.argv[1], 'wb') as fh:
    fh.write(hdr + payload)
PY
    out=$(do_pcm_summary "$case_tmp/pcm-standard.wav" 2>&1)
    st=$?
    { [ "$st" -eq 0 ] && printf '%s\n' "$out" | grep -q -x -F -e 'frames=4800 peak=9999 first-nonzero=1'; } || pcm_ok=0
    if [ "$pcm_ok" -eq 1 ]; then
      case_pass capture-pcm-compare
    else
      printf '%s\n' "$out"
      case_fail capture-pcm-compare "PCM summary comparison was wrong"
    fi

    [ "$rc" -eq 0 ] || exit 1
    printf -- '-- capture-selftest pass cases=%s\n' "$cases"
    exit 0
    ;;
  --selftests)
    [ "$#" -eq 3 ] || exit 3
    inv=$2
    ran=$3
    if [ ! -f "$inv" ]; then
      printf -- '-- FAIL capture-selftest-inventory: %s\n' "$inv"
      exit 1
    fi
    names=$(awk '/^#/ { next } NF { print $1 }' "$inv")
    if [ -z "$names" ]; then
      printf -- '-- FAIL capture-selftest-inventory: %s\n' "$inv"
      exit 1
    fi
    bad=0
    cases=0
    for name in $names; do
      cases=$((cases + 1))
      if [ ! -f "$ran" ] || ! grep -q -x -F -e "$name" "$ran"; then
        printf -- '-- FAIL capture-selftest-missing: %s\n' "$name"
        bad=1
      fi
    done
    [ "$bad" -eq 0 ] || exit 1
    printf -- '-- capture-selftest selftests pass cases=%s\n' "$cases"
    exit 0
    ;;
  *)
    exit 3
    ;;
esac
