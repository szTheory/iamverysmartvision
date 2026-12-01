#!/bin/sh
# SPDX-License-Identifier: MIT
# The conforming core's ABI SHAPE comparison (plan 31-01, FE-01, W24, T-31-02). Not a gate step: called by
# the runner-process case runner-process.libretro.shape and by a plan's own verify, exactly as
# tools/check/host-symbols.sh is. The export pin is the linker's and the shape pin is this script's; a
# names-only pin may not be described as an ABI conformance check, and this is the other half.
# Usage: sh libretro-shape.sh <probe> [<ids>]
#   (no probe: usage, exit 2; the ids path is positional AFTER the probe and defaults to
#   ${ROOT}/data/expected/libretro-abi-shape.ids, the same argument order host-symbols.sh uses)
# Env: ROOT (repository root; default: two levels above this script).
# THE TWO READERS ARE DIFFERENT PROGRAMS ON PURPOSE (W24's liveness clause): the probe prints the numbers
# of host/libretro/ivs_libretro.h and never reads the ids file, so a run that compared the file to itself
# could not pass.
# The comparison, in this order:
#   1. the probe's `-- libretro-shape rows=<n> pointer=<n>` trailer must be present, and `pointer` must be
#      8: a 32-bit host would silently shift every offset, so it is refused by name, never compared;
#   2. a committed row whose field the probe did not print -> libretro-abi-shape-stale: <name> (no such field)
#      a probe row the committed file does not carry  -> libretro-abi-shape-stale: <name> (no shape row)
#      a differing value                              -> libretro-abi-shape-stale: <name> (printed <p>, expected <e>)
#      a blank value cell                             -> libretro-abi-shape-stale: <name> (blank)  (W23)
#   3. the whole regenerated block by SHA-256 LAST, so a reordering or a stray row that still matches
#      somewhere is a finding (libretro-abi-shape-file).
# Stat before open (W21): a non-regular file at the ids path is refused by name in under a second and is
# never opened.
# Tokens: libretro-abi-shape-stale, libretro-abi-shape-pointer, libretro-abi-shape-file,
#   libretro-abi-shape-probe, libretro-abi-shape-inventory-missing.
# Pass: -- libretro-abi-shape <m>/<m>, where m is the committed file's own data-row count, read here and
#   never quoted from a plan or a SUMMARY.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-shape.sh <probe> [<ids>]\n' >&2
  exit 2
}
[ "$#" -ge 1 ] || usage
probe=$1
[ -f "$probe" ] || {
  printf -- '-- FAIL libretro-abi-shape-inventory-missing: %s\n' "$probe"
  exit 2
}
here=$(cd "$(dirname "$0")" && pwd) || exit 2
root=${ROOT:-$(cd "$here/../.." && pwd)}
ids=${2:-$root/data/expected/libretro-abi-shape.ids}
# A stat, not an open: a directory, a FIFO or a dangling path is refused here.
if [ ! -f "$ids" ]; then
  printf -- '-- FAIL libretro-abi-shape-inventory-missing: %s\n' "$ids"
  exit 2
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-shape.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

awk '/^#/ { next } NF { print }' "$ids" > "$tmp/want.rows"
if [ ! -s "$tmp/want.rows" ]; then
  printf -- '-- FAIL libretro-abi-shape-inventory-missing: %s\n' "$ids"
  exit 2
fi

if ! "$probe" > "$tmp/probe.out" 2>&1; then
  cat "$tmp/probe.out"
  bad libretro-abi-shape-probe "$probe"
  exit 1
fi
awk '$1 == "size" || $1 == "offset" || $1 == "enum" { print }' "$tmp/probe.out" > "$tmp/have.rows"
pointer=$(awk '$1 == "--" && $2 == "libretro-shape" { for (i = 3; i <= NF; i++) { split($i, kv, "="); if (kv[1] == "pointer") print kv[2] } }' "$tmp/probe.out")
if [ -z "$pointer" ]; then
  bad libretro-abi-shape-probe "$probe (no -- libretro-shape trailer)"
  exit 1
fi
if [ "$pointer" != "8" ]; then
  bad libretro-abi-shape-pointer "$pointer"
  exit 1
fi
if [ ! -s "$tmp/have.rows" ]; then
  bad libretro-abi-shape-probe "$probe (the probe printed no shape rows)"
  exit 1
fi

awk '{ print $2 }' "$tmp/want.rows" | sort -u > "$tmp/want.names"
awk '{ print $2 }' "$tmp/have.rows" | sort -u > "$tmp/have.names"

# A committed field the probe did not print: the pin cannot shrink quietly.
comm -23 "$tmp/want.names" "$tmp/have.names" | while IFS= read -r n; do
  printf -- '-- FAIL libretro-abi-shape-stale: %s (no such field)\n' "$n"
done
[ -z "$(comm -23 "$tmp/want.names" "$tmp/have.names")" ] || rc=1

# A printed field the committed file does not carry: the pin cannot widen quietly either.
comm -13 "$tmp/want.names" "$tmp/have.names" | while IFS= read -r n; do
  printf -- '-- FAIL libretro-abi-shape-stale: %s (no shape row)\n' "$n"
done
[ -z "$(comm -13 "$tmp/want.names" "$tmp/have.names")" ] || rc=1

# The values, cell by cell, and a blank cell is a refusal and never agreement (W23).
awk 'NR == FNR { have[$2] = (NF >= 3) ? $3 : ""; seen[$2] = 1; next }
     {
       name = $2
       if (NF < 3 || $3 == "") {
         printf "-- FAIL libretro-abi-shape-stale: %s (blank)\n", name
         next
       }
       if (!(name in seen)) next
       if ($3 != have[name]) {
         printf "-- FAIL libretro-abi-shape-stale: %s (printed %s, expected %s)\n", name, have[name], $3
       }
     }' "$tmp/have.rows" "$tmp/want.rows" > "$tmp/values.out"
cat "$tmp/values.out"
[ ! -s "$tmp/values.out" ] || rc=1

# The whole regenerated block, by SHA-256, LAST: a reordering or a stray row fails here even when every
# value still matches somewhere.
awk '!/^#/ && NF { print $1, $2, $3 }' "$ids" > "$tmp/want.block"
awk '{ print $1, $2, $3 }' "$tmp/have.rows" > "$tmp/have.block"
want_sha=$(cmake -E sha256sum "$tmp/want.block" | awk '{ print $1 }')
have_sha=$(cmake -E sha256sum "$tmp/have.block" | awk '{ print $1 }')
if [ "$want_sha" != "$have_sha" ]; then
  bad libretro-abi-shape-file "the committed rows are not the probe's rows in the same order (committed $want_sha, printed $have_sha)"
fi

[ "$rc" -eq 0 ] || exit 1
m=$(grep -c . "$tmp/want.rows")
printf -- '-- libretro-abi-shape %s/%s\n' "$m" "$m"
