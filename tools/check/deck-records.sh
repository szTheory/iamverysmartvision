#!/bin/sh
# SPDX-License-Identifier: MIT
# The D-pad spike record's shape and the fallback's pre-commitment (plan 67-03, DECK-01, DECK-02,
# T-67-05). ONE-TIME records act, not a recurring gate check: it adds no control directory and no
# gate id (GUARDRAILS section 5 exemption, recorded in 67-03-PLAN.md and 67-03-SUMMARY.md).
# Usage: sh deck-records.sh --summary <file> --fallback <commit> [--head <rev>]
#   --summary  the committed-plan SUMMARY that must carry exactly one dpad-spike line
#   --fallback the commit that must be an ancestor of <head> and must add data/expected/deck-profiles.ids
#   --head     the revision the fallback must be an ancestor of (default HEAD)
#   Any other form is a usage error (exit 2).
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect):
#   the summary is not a regular file, or it does not carry exactly one line matching the pinned
#     dpad-spike ERE, or that line's hit + miss != 16, or its verdict contradicts its directions
#     (verdict=active requires directions=16; verdict=fallback requires directions<16) -> dpad-spike-missing
#   the fallback is not an ancestor of <head>, or its own commit does not list
#     data/expected/deck-profiles.ids                                     -> fallback-not-precommitted
#
# Stat before open: a folder, a FIFO or a dangling summary path is refused by name and never opened.
# The ERE is matched with grep -E: a BRE treats its parentheses and pipe literally and could never
# accept verdict=fallback, so the ERE form is the one that measures.
# Pass: -- deck-records dpad-spike=1 of=16 directions=<n> fallback=ancestor verdict=<v>, every
#   figure read from the summary line.
# Exit: 0 pass, 1 a finding, 2 a usage error.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh deck-records.sh --summary <file> --fallback <commit> [--head <rev>]\n' >&2
  exit 2
}
summary=''
fallback=''
head='HEAD'
while [ "$#" -gt 0 ]; do
  case $1 in
    --summary)
      [ "$#" -ge 2 ] || usage
      summary=$2
      shift 2
      ;;
    --fallback)
      [ "$#" -ge 2 ] || usage
      fallback=$2
      shift 2
      ;;
    --head)
      [ "$#" -ge 2 ] || usage
      head=$2
      shift 2
      ;;
    *)
      usage
      ;;
  esac
done
[ -n "$summary" ] && [ -n "$fallback" ] || usage

# Stat, not open: a directory, a FIFO or a dangling path is refused here.
if [ ! -f "$summary" ]; then
  printf -- '-- FAIL dpad-spike-missing: %s\n' "$summary"
  exit 1
fi

# Exactly one line, matched as an ERE.
ere='^dpad-spike directions=[0-9]+ of=16 hit=[0-9]+ miss=[0-9]+ vectors=[0-9]+ module[.]sha256=[0-9a-f]{64} verdict=(active|fallback)$'
n=$(grep -Ec "$ere" "$summary" || :)
[ -n "$n" ] || n=0
if [ "$n" -ne 1 ]; then
  printf -- '-- FAIL dpad-spike-missing: %s (matching lines=%s)\n' "$summary" "$n"
  exit 1
fi
line=$(grep -E "$ere" "$summary")

# Every figure is read from the summary line; the field grammar is the line's own.
parsed=$(printf '%s\n' "$line" | awk '{
    d = "-"; h = "-"; m = "-"; v = "-"
    for (i = 2; i <= NF; i++) {
      split($i, a, "=")
      if (a[1] == "directions") { d = a[2] }
      else if (a[1] == "hit") { h = a[2] }
      else if (a[1] == "miss") { m = a[2] }
      else if (a[1] == "verdict") { v = a[2] }
    }
    printf "%s %s %s %s\n", d, h, m, v
  }')
set -- $parsed
directions=$1
hit=$2
miss=$3
verdict=$4
if [ $((hit + miss)) -ne 16 ]; then
  printf -- '-- FAIL dpad-spike-missing: hit + miss != 16 (hit=%s miss=%s)\n' "$hit" "$miss"
  exit 1
fi
# D-116's policy: 16 of 16 directions is what flips a profile to `active`; anything under 16 must
# record `fallback`. A line whose verdict contradicts its own directions is internally inconsistent.
if [ "$verdict" = active ] && [ "$directions" -ne 16 ]; then
  printf -- '-- FAIL dpad-spike-missing: verdict=active with directions=%s, but D-116 requires 16\n' "$directions"
  exit 1
fi
if [ "$verdict" = fallback ] && [ "$directions" -eq 16 ]; then
  printf -- '-- FAIL dpad-spike-missing: verdict=fallback with directions=16 contradicts D-116\n'
  exit 1
fi

# The pre-commitment: the fallback is an ancestor AND its own commit added the fallback file.
if ! git merge-base --is-ancestor "$fallback" "$head" 2> /dev/null; then
  printf -- '-- FAIL fallback-not-precommitted: %s is not an ancestor of %s\n' "$fallback" "$head"
  exit 1
fi
if ! git show --diff-filter=A --name-only --format= "$fallback" 2> /dev/null | grep -qx 'data/expected/deck-profiles.ids'; then
  printf -- '-- FAIL fallback-not-precommitted: %s does not add data/expected/deck-profiles.ids\n' "$fallback"
  exit 1
fi

printf -- '-- deck-records dpad-spike=1 of=16 directions=%s fallback=ancestor verdict=%s\n' \
  "$directions" "$verdict"
exit 0
