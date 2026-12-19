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
#   sh capture-selftest.sh --content-path <path> <fixture-root>
#   sh capture-selftest.sh --module-is-stub <file>
#   sh capture-selftest.sh --zero-capture <count>
#   sh capture-selftest.sh --cases <root> <ran>
#   sh capture-selftest.sh --selftests <inventory> <ran>
# Findings are `-- FAIL <token>: <detail>` lines; exit 0 on pass, 1 on any finding, 2 on a refused
# content path or an absent decoder, 3 on usage. The pin is the only spelling source for the frame
# geometry, bit depth, colour type, interlace flag, distinct-colour floor and PCM peak floor; the
# helper types none of those values. The decoders are python3 -I child processes, so this helper stays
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
  python3 -I - "$df_png" "$df_depth" "$df_colour" "$df_interlace" "$df_geom" "$df_distinct" <<'PY'
import struct
import sys
import zlib

path = sys.argv[1]
want_depth = int(sys.argv[2])
want_colour = int(sys.argv[3])
want_interlace = int(sys.argv[4])
want_geom = sys.argv[5]
want_distinct = int(sys.argv[6])

MAX_BYTES = 64 * 1024 * 1024


def fail(msg):
    print('-- FAIL capture-frame-format: %s' % msg)
    sys.exit(1)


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


prev = bytearray(stride)
distinct = set()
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
    for x in range(width):
        distinct.add(bytes(line[x * 3:x * 3 + 3]))
    prev = line

geom = '%dx%d' % (width, height)
count = len(distinct)
print('size=%s distinct=%d' % (geom, count))
if geom != want_geom:
    print('-- FAIL capture-frame-geometry: %s want %s' % (geom, want_geom))
    sys.exit(1)
if count < want_distinct:
    print('-- FAIL capture-frame-uniform: distinct=%d want>=%d' % (count, want_distinct))
    sys.exit(1)
sys.exit(0)
PY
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

# Refuse an owner or out-of-fixture content path before any open. A path is refused when it is
# absolute, carries a `..` component, has `refs` as its first component (after normalizing leading
# `./`), or (for an existing path) does not resolve under the fixture root. The whole target is
# resolved, so a symlink file inside the root that points outside is refused too (review WR-03). A
# refused path is named in one line and its bytes are never read, statted, copied or hashed.
do_content_path() {
  cp_path=$1
  cp_root=$2
  cp_bad=0
  case $cp_path in
    '' | /*) cp_bad=1 ;;
  esac
  # `./refs/x` and `refs/x` are the same path; normalize leading `./` before the first-component rule.
  cp_norm=$cp_path
  while :; do
    case $cp_norm in
      ./*) cp_norm=${cp_norm#./} ;;
      *) break ;;
    esac
  done
  cp_first=${cp_norm%%/*}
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

    # The subcommand itself refuses a refs/ path (including the `./refs/` spelling) and an absolute
    # path, and accepts a valid name.
    for bad in refs/owner-game.ivsc /tmp/owner-game.ivsc ./refs/owner-game.ivsc; do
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
