#!/bin/sh
# SPDX-License-Identifier: MIT
# Step discrepancies: the discrepancy log (kind discrepancy).
# Tokens: discrepancy-* (see kinds/discrepancy.cmake), exit-negative-* (tools/check/exit-negative.cmake;
#   the `-status`, `-retracted`, `-count-missing` and `-count-underived` family is the security audit's
#   F-01, the phase's bounded final negative made checkable), discrepancies-selftest-* (the in-step
#   harness below).
# Stats: discrepancies=<n> pending-resolvers=<n> open=<n> d10-items=<n> (the kind's own counts, which
#   this step merges unchanged), exit-negative=<rows matched>/<rows named> and
#   exit-negative-derived=<total>/<pending>/<open> (the independent derivation), and
#   discrepancies-selftest=<ok>/<total>.
# Since the phase-22 security audit (SECURITY.md F-01) the step also runs tools/check/exit-negative.cmake,
# which re-derives the three counts from the record and compares them to the kind's own pass line, and
# which proves the six retired resolvers still carry their status and their dated `closed-negative:`
# append. The audit retired that negative with two one-line edits and the gate green; both limbs are
# refusals now.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/disc.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
out=$(cmake -DROOT="$ROOT" -DKIND=discrepancy -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out"
[ "${rc:-0}" -eq 0 ] || exit 1
stats=$(printf '%s\n' "$out" | sed -n 's/^-- discrepancy pass records=[0-9][0-9]* //p')
[ -n "$stats" ] || exit 1
printf '%s\n' "$out" > "$tmp/kind.out"

# The exit's recorded negative, re-derived and compared (SECURITY.md F-01, T-22-13). The kind's line is
# handed over whole, because the three counts are re-derived from the record and compared to it, and
# the six-row inventory is compared to the record itself.
rc=0
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTEP_OUT="$tmp/kind.out" \
  -P "$CHECK_DIR/exit-negative.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- exit-negative pass '
[ "${rc:-0}" -eq 0 ] || exit 1
estats=$(printf '%s\n' "$out" | sed -n 's/^-- exit-negative pass //p')
[ -n "$estats" ] || exit 1

# ---- the in-step selftest (lesson 34) ---------------------------------------------------------
# The counts limb's liveness, on every gate run. Each case is the shape the finding names, produced by
# doctoring THIS run's kind line by exactly the bytes the exploit removes or moves: a deleted
# `gate_stat` call leaves a token off the line at rc 0 (nothing else reads it), and a literal in its
# place prints a number the record does not hold. The checker is the real one and the record is the
# tree's own, so a case is refused for its own mutation and for nothing else. A case name this step
# does not implement is refused by name, and the inventory is what the `important-gates` step resolves
# a `mutant` registry row through, so the two cannot disagree.
if [ ! -f "$ROOT/data/expected/discrepancies-selftests.ids" ]; then
  printf -- '-- FAIL discrepancies-selftest-missing: %s\n' data/expected/discrepancies-selftests.ids
  exit 1
fi
awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/discrepancies-selftests.ids" > "$tmp/names"
if [ ! -s "$tmp/names" ]; then
  printf -- '-- FAIL discrepancies-selftest-missing: %s\n' "data/expected/discrepancies-selftests.ids (no case)"
  exit 1
fi
st_ok=0
st_total=0
while IFS= read -r _c; do
  st_total=$((st_total + 1))
  case $_c in
    exit-negative-count-missing)
      # The exploit's first shape: `gate_stat(open "${no}")` deleted, so the line prints one number
      # fewer and every other reader of the line sees a healthy step.
      sed 's/ open=[0-9][0-9]*//' "$tmp/kind.out" > "$tmp/case.out"
      _want="-- FAIL exit-negative-count-missing: open" ;;
    exit-negative-count-underived)
      # The same call replaced by a literal: a number the record does not hold. 999 cannot be this
      # tree's `open` count whatever else changes, so the case cannot rot into passing.
      sed 's/ open=[0-9][0-9]*/ open=999/' "$tmp/kind.out" > "$tmp/case.out"
      _want="-- FAIL exit-negative-count-underived: open (printed 999" ;;
    *)
      printf -- '-- FAIL discrepancies-selftest-missing: %s\n' "$_c"
      continue ;;
  esac
  _cout=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -DSTEP_OUT="$tmp/case.out" \
    -P "$CHECK_DIR/exit-negative.cmake" 2>&1)
  _crc=$?
  if [ "$_crc" -eq 0 ]; then
    printf -- '-- FAIL discrepancies-selftest-%s: %s\n' "$_c" "the doctored line still passed"
  elif ! printf '%s\n' "$_cout" | grep -q -F -e "$_want"; then
    printf -- '-- FAIL discrepancies-selftest-%s: %s\n' "$_c" "expected '$_want' and it did not appear"
  else
    st_ok=$((st_ok + 1))
  fi
done < "$tmp/names"
[ "$st_ok" -eq "$st_total" ] || exit 1

printf -- '-- discrepancies pass %s %s discrepancies-selftest=%s/%s\n' \
  "$stats" "$estats" "$st_ok" "$st_total"
