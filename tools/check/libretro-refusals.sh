#!/bin/sh
# SPDX-License-Identifier: MIT
# The named refusal matrix's ONE comparator (plan 32-01, FE-02, W25, W19, W23, I7). Not a gate step: called by the
# runner-process case runner-process.libretro.refusal-matrix, by that case's judge limbs and by the plan's own
# verify, exactly as tools/check/host-symbols.sh and tools/check/libretro-input.sh are. ONE code path for the accept
# limb, the stand-ins and the plan's check is the point: a stand-in is never a re-statement of the comparison it
# falsifies.
# Usage: sh libretro-refusals.sh <pin> <run output>
#   <pin> is data/expected/libretro-refusals.ids (four columns: <class> <limb> <expected-calls> <expected-text>,
#   the text running to the end of the row). <run output> is the matrix binary's stdout, which carries one
#   `-- libretro-refusals case=<class>/<limb> named=<0|1> intercepted=<n> total=<m> reason=<...>` line per case
#   followed by that case's own `LOG:` echo lines.
# WHAT IT COMPARES, row by row, in both columns:
#   <expected-calls> against the case's printed `intercepted`   -> libretro-refusals-count: case=... intercepted=... expected=...
#   <expected-text>  against the case's own `LOG:` echo lines    -> libretro-refusals-text: case=...
#   a pin row with no matching case line                        -> libretro-refusals-missing: case=...
# THE TEXT IS COMPARED WHOLE, NEVER AS A SUBSTRING (Phase 32 review CR-02). `grep -F` without `-x` accepted a
# substring, and the pin's `absent` sentence was a strict PREFIX of the `read-error/io` one, so an absent case
# that printed the read-error line satisfied the absent row - the one distinction the typed reader was
# introduced to make, unenforced by the mechanism that judged it. `case_detail` therefore reduces each `LOG:`
# echo to the refusal's own SENTENCE and the comparison is `grep -F -x`, whole-line equality. The two
# adornments it removes are fixed and are not part of the claim: the adapter's channel prefix (`ivs: <what>:
# `, the channel a frontend routes on) and, when present, the core-reason suffix the reason column judges
# (` (IVS_REASON_<n>)`). Neither removal is a substring search: a detail that does not carry the prefix is
# compared whole and simply fails, which is what a log line from somewhere else should do.
#   a missing or empty pin file                                 -> libretro-refusals-inventory-missing / -inventory-empty
# ORDERING (WR-02), and it is load-bearing: a limb whose printed `intercepted` is 0 is NOT count-compared. The
# binary has already refused it as `libretro-refusals-nothing`, and a limb that intercepted nothing has no count to
# compare, so `--misplant` yields exactly ONE token and not two. A judge limb that observed a second token would be
# a finding: an extra token means the stand-in differed in a second place and the rejection says nothing about the
# limb under test.
# The denominators are recomputed FROM THE PIN, never typed: `limbs` is the pin's own data-row count and the
# denominator of `named` is the pin's own distinct class count, so a pin that lost a row or a class fails instead of
# shrinking quietly (W11).
# Stat before open (W21): a non-regular file at either path is refused by name and never opened.
# Tokens: libretro-refusals-count, libretro-refusals-text, libretro-refusals-missing,
#   libretro-refusals-inventory-missing, libretro-refusals-inventory-empty.
# Pass: -- libretro-refusals named=<judged>/<classes> limbs=<rows> intercepted=<sum>
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-refusals.sh <pin> <run output>\n' >&2
  exit 2
}
[ "$#" -eq 2 ] || usage
pin=$1
run=$2
if [ ! -f "$pin" ]; then
  printf -- '-- FAIL libretro-refusals-inventory-missing: %s\n' "$pin"
  exit 2
fi
if [ ! -f "$run" ]; then
  printf -- '-- FAIL libretro-refusals-inventory-missing: %s\n' "$run"
  exit 2
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-refusals.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

awk '!/^#/ && NF { print }' "$pin" > "$tmp/pin.rows"
if [ ! -s "$tmp/pin.rows" ]; then
  printf -- '-- FAIL libretro-refusals-inventory-empty: %s\n' "$pin"
  exit 2
fi
rows=$(grep -c . "$tmp/pin.rows")
classes=$(awk '{ print $1 }' "$tmp/pin.rows" | sort -u | grep -c .)

# The fields of one case, and its own `LOG:` echo lines. A `LOG:` line belongs to the most recent `case=` line
# above it: that adjacency is the contract the binary prints and the reason it buffers a case's echo instead of
# writing it during the load.
case_field() {
  _key=$1
  _field=$2
  if [ "$_field" = LOG ]; then
    awk -v k="case=$_key" '
      /^-- libretro-refusals case=/ { on = ($3 == k) ? 1 : 0; next }
      on && /^LOG: / { print substr($0, 6) }' "$run"
  else
    # A field is found by PREFIX, not by "value followed by a space": `reason=` is the LAST field of the case
    # line, so a pattern that required a trailing space could never read it (Phase 32 review CR-01).
    awk -v k="case=$_key" -v f="$_field" '
      /^-- libretro-refusals case=/ && $3 == k {
        for (i = 1; i <= NF; i++) {
          if (index($i, f "=") == 1) { print substr($i, length(f) + 2); exit }
        }
      }' "$run"
  fi
}

# The DETAIL of one case's `LOG:` echo: the sentence the module named, with the adapter's channel prefix and its
# core-reason suffix removed. See the header note (CR-02): what remains is compared WHOLE.
case_detail() {
  case_field "$1" LOG | sed -e 's/^ivs: [^:]*: //' -e 's/ (IVS_REASON_[0-9][0-9]*)$//'
}

sum=0
judged=0
: > "$tmp/judged.classes"
while read -r cls limb want_calls want_text; do
  key="$cls/$limb"
  got_calls=$(case_field "$key" intercepted | head -n 1)
  if [ -z "$got_calls" ]; then
    bad libretro-refusals-missing "$key"
    continue
  fi
  sum=$((sum + got_calls))
  # WR-02's ordering: a limb that intercepted nothing was already refused by the binary, and it has no count to
  # compare. Comparing it here as well would print a second token for one defect.
  if [ "$got_calls" -ne 0 ]; then
    if [ "$got_calls" -ne "$want_calls" ]; then
      bad libretro-refusals-count "$key intercepted=$got_calls expected=$want_calls"
    fi
    if ! case_detail "$key" | grep -q -F -x -e "$want_text"; then
      bad libretro-refusals-text "$key"
    fi
  fi
  if [ "$(case_field "$key" named | head -n 1)" = "1" ]; then
    printf '%s\n' "$cls" >> "$tmp/judged.classes"
  fi
done < "$tmp/pin.rows"

if [ -s "$tmp/judged.classes" ]; then
  judged=$(sort -u "$tmp/judged.classes" | grep -c .)
fi

[ "$rc" -eq 0 ] || exit 1
printf -- '-- libretro-refusals named=%s/%s limbs=%s intercepted=%s\n' "$judged" "$classes" "$rows" "$sum"
