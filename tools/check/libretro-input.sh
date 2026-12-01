#!/bin/sh
# SPDX-License-Identifier: MIT
# The conforming core's controller-bit totality check (plan 31-01, FE-01, I17, W19, W23). Not a gate step:
# called by the runner-process case runner-process.libretro.input and by a plan's own verify, exactly as
# tools/check/host-symbols.sh is.
# Usage: sh libretro-input.sh [<table> [<bits>]]
#   Both arguments are optional and default to the two committed files, so a bare invocation checks this
#   tree: ${ROOT}/data/expected/libretro-input.ids against ${ROOT}/data/expected/input-bits.ids. More than
#   two arguments is a usage error (exit 2), and so is a missing or unreadable input.
# Env: ROOT (repository root; default: two levels above this script).
# WHAT IT CHECKS, in both directions, because a table that only covered the bits it happens to list would
# pass while a bit went missing:
#   a bit of input-bits.ids with no row                 -> libretro-input-missing: <name>
#   a row naming a bit input-bits.ids does not carry     -> libretro-input-extra: <name>
#   a state that is neither `mapped` nor `unmapped:<r>`  -> libretro-input-state: <name>
#   `mapped` with `-` in the frontend-id column          -> libretro-input-noid: <name>
#   `unmapped:<reason>` carrying a frontend id           -> libretro-input-unmapped-id: <name>
#   any blank column                                     -> libretro-input-blank: <name>/<column>  (W23)
#   a bit listed twice                                   -> libretro-input-duplicate: <name>  (WR-05)
#   a `mapped` row the ARTIFACT can never act on          -> libretro-input-unreachable: <name>  (WR-04)
#   a missing or empty input file                        -> libretro-input-inventory-missing: <path>
# The last two are the halves a totality check can otherwise report as covered: `mapped=31/31` says every bit
# has a row, not that the row reaches the artifact. A duplicate row makes `mapped + unmapped = total` false while
# the script still exits 0, and a port outside 0..3 or an analog sign pair of 0:0 is a row host/CMakeLists.txt
# generates a binding for that `lr_sample_input` skips or `lr_disc_word` can never match. Both are refused here,
# and the same two ranges are a configure error in the generator, so a hand edit cannot reach the artifact.
# The counts are read from the two committed files and never from the artifact: `total` is input-bits.ids's
# own data-row count, `mapped` and `unmapped` are the table's own state counts. The pass line prints all
# three, so `mapped + unmapped = total` is a printed arithmetic fact and not an assertion inside the script.
# Stat before open (W21): a non-regular file at either path is refused by name and never opened.
# Tokens: libretro-input-missing, libretro-input-extra, libretro-input-state, libretro-input-noid,
#   libretro-input-unmapped-id, libretro-input-blank, libretro-input-duplicate, libretro-input-unreachable,
#   libretro-input-inventory-missing.
# Pass: -- libretro-input mapped=<m>/<total> unmapped=<u> total=<t>
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-input.sh [<table> [<bits>]]\n' >&2
  exit 2
}
[ "$#" -le 2 ] || usage
here=$(cd "$(dirname "$0")" && pwd) || exit 2
root=${ROOT:-$(cd "$here/../.." && pwd)}
table=${1:-$root/data/expected/libretro-input.ids}
bits=${2:-$root/data/expected/input-bits.ids}
if [ ! -f "$table" ]; then
  printf -- '-- FAIL libretro-input-inventory-missing: %s\n' "$table"
  exit 2
fi
if [ ! -f "$bits" ]; then
  printf -- '-- FAIL libretro-input-inventory-missing: %s\n' "$bits"
  exit 2
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-input.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

awk '/^#/ { next } NF { print $1 }' "$bits" | sort -u > "$tmp/bits.names"
if [ ! -s "$tmp/bits.names" ]; then
  printf -- '-- FAIL libretro-input-inventory-missing: %s\n' "$bits"
  exit 2
fi
awk '/^#/ { next } NF { print }' "$table" > "$tmp/table.rows"
if [ ! -s "$tmp/table.rows" ]; then
  printf -- '-- FAIL libretro-input-inventory-missing: %s\n' "$table"
  exit 2
fi

awk '{ print $1 }' "$tmp/table.rows" | sort -u > "$tmp/table.names"

# A bit of the inventory with no row: the table is not total.
comm -23 "$tmp/bits.names" "$tmp/table.names" | while IFS= read -r n; do
  printf -- '-- FAIL libretro-input-missing: %s\n' "$n"
done
[ -z "$(comm -23 "$tmp/bits.names" "$tmp/table.names")" ] || rc=1

# A row naming a bit the inventory does not carry.
comm -13 "$tmp/bits.names" "$tmp/table.names" | while IFS= read -r n; do
  printf -- '-- FAIL libretro-input-extra: %s\n' "$n"
done
[ -z "$(comm -13 "$tmp/bits.names" "$tmp/table.names")" ] || rc=1

# The three value rules and the two blank rules, row by row, in one pass.
awk '{
       name = (NF >= 1 && $1 != "") ? $1 : "row" NR
       if (NF < 1 || $1 == "") { printf "-- FAIL libretro-input-blank: %s/ivs_ctrl_name\n", name; next }
       if (NF < 2 || $2 == "") { printf "-- FAIL libretro-input-blank: %s/frontend_input_id\n", name; next }
       if (NF < 3 || $3 == "") { printf "-- FAIL libretro-input-blank: %s/state\n", name; next }
       if (NF > 3) { printf "-- FAIL libretro-input-blank: %s/state\n", name; next }
       state = $3
       if (state == "mapped") {
         if ($2 == "-") printf "-- FAIL libretro-input-noid: %s\n", name
         next
       }
       if (state ~ /^unmapped:/) {
         if (length(state) <= length("unmapped:")) { printf "-- FAIL libretro-input-state: %s\n", name; next }
         if ($2 != "-") printf "-- FAIL libretro-input-unmapped-id: %s\n", name
         next
       }
       printf "-- FAIL libretro-input-state: %s\n", name
     }' "$tmp/table.rows" > "$tmp/rules.out"
cat "$tmp/rules.out"
[ ! -s "$tmp/rules.out" ] || rc=1

# A bit listed twice: `mapped` and `unmapped` count ROWS while `total` counts distinct names, so a duplicate
# makes the pass line's own arithmetic false (WR-05). Refused before any count is taken.
awk '{ print $1 }' "$tmp/table.rows" | sort | uniq -d > "$tmp/dup.names"
while IFS= read -r n; do
  printf -- '-- FAIL libretro-input-duplicate: %s\n' "$n"
done < "$tmp/dup.names"
[ ! -s "$tmp/dup.names" ] || rc=1

# A `mapped` row the artifact can never act on (WR-04). The grammar is the one the table's own header states,
# and each refusal is a fact about the artifact: `host/CMakeLists.txt` transcribes the port TEXTUALLY, and
# `lr_sample_input` silently skips a binding whose port is outside IVS_INPUT_CONTROLLER_WORDS (4), while an
# analog row whose sign pair is 0:0 can match no class test at all (both axes zero is inside the dead zone).
awk '{
       name = $1
       if ($3 != "mapped") next
       n = split($2, f, ":")
       if (f[1] == "joypad") {
         if (n != 3) {
           printf "-- FAIL libretro-input-unreachable: %s (joypad token has %d fields, not 3)\n", name, n
           next
         }
         if (f[2] !~ /^[0-3]$/) {
           printf "-- FAIL libretro-input-unreachable: %s (port %s is outside 0..3, the words the artifact reads)\n", name, f[2]
           next
         }
         if (f[3] !~ /^[A-Z][A-Z0-9]*$/) {
           printf "-- FAIL libretro-input-unreachable: %s (button name \"%s\" is not a header constant suffix)\n", name, f[3]
         }
         next
       }
       if (f[1] == "analog") {
         if (n != 6) {
           printf "-- FAIL libretro-input-unreachable: %s (analog token has %d fields, not 6)\n", name, n
           next
         }
         if (f[2] !~ /^[0-3]$/) {
           printf "-- FAIL libretro-input-unreachable: %s (port %s is outside 0..3, the words the artifact reads)\n", name, f[2]
           next
         }
         if (f[3] != "left") {
           printf "-- FAIL libretro-input-unreachable: %s (axis \"%s\" is not the analog selector the artifact reads)\n", name, f[3]
           next
         }
         if (f[4] !~ /^[-+0]$/ || f[5] !~ /^[-+0]$/) {
           printf "-- FAIL libretro-input-unreachable: %s (sign pair %s:%s is not two of +, - and 0)\n", name, f[4], f[5]
           next
         }
         if (f[4] == "0" && f[5] == "0") {
           printf "-- FAIL libretro-input-unreachable: %s (both signs are 0, so no class test can reach this row)\n", name
           next
         }
         if (f[6] !~ /^(axis|shallow|diag|steep)$/) {
           printf "-- FAIL libretro-input-unreachable: %s (class \"%s\" is not one of the four)\n", name, f[6]
         }
         next
       }
       printf "-- FAIL libretro-input-unreachable: %s (frontend id names binding kind \"%s\", which is neither joypad nor analog)\n", name, f[1]
     }' "$tmp/table.rows" > "$tmp/reach.out"
cat "$tmp/reach.out"
[ ! -s "$tmp/reach.out" ] || rc=1

[ "$rc" -eq 0 ] || exit 1
mapped=$(awk '$3 == "mapped"' "$tmp/table.rows" | grep -c .)
unmapped=$(awk '$3 ~ /^unmapped:/' "$tmp/table.rows" | grep -c .)
total=$(grep -c . "$tmp/bits.names")
printf -- '-- libretro-input mapped=%s/%s unmapped=%s total=%s\n' "$mapped" "$total" "$unmapped" "$total"
