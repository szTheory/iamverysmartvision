#!/bin/sh
# SPDX-License-Identifier: MIT
# The neutral controller action tables' shape and joins (plan 67-01, DECK-01, D-113, T-67-02). Not a
# gate step: called by the runner-process case runner-process.deck.tables and by its three-limb
# stand-in runner-process.judge.deck-tables, exactly as tools/check/esde-fragment.sh is called by
# its own case and judge.
# Usage: sh deck-tables.sh <actions-pin> <profiles-pin> <input-pin>
#   <actions-pin>  data/expected/deck-actions.ids
#   <profiles-pin> data/expected/deck-profiles.ids
#   <input-pin>    data/expected/libretro-input.ids - the only valid controls are its `mapped` rows
#   Any other argument count is a usage error (exit 2).
#
# THE CLOSED VOCABULARY AND THE THREE PROFILES ARE CONSTANTS HERE, NEVER DATA: they are the phase's
# frozen words. Every count this script prints is derived from the pins it is given.
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect):
#   an input is not a regular file                         -> deck-tables-inventory-missing
#   a pin has no data row                                  -> deck-tables-inventory-empty
#   an ACTIONS data row is not 5 or 6 whitespace fields    -> deck-tables-row
#   a PROFILES data row is not exactly 3 fields            -> deck-tables-profile-row
#   a profile named by more than one PROFILES row          -> deck-tables-profile-duplicate
#   a profile outside the three, the two pins' sets differ,
#     or the set is not exactly the three                  -> deck-tables-profile
#   an action outside the closed vocabulary                -> deck-tables-action
#   the (profile, action) set is not the full 3 x 32
#     vocabulary (every profile carries every action)       -> deck-tables-coverage
#   a control that is not a `mapped` row of the input pin  -> deck-tables-control
#   required/optional outside {required, optional}         -> deck-tables-required
#   provenance outside {core, owner, pending}              -> deck-tables-provenance
#   a repeated (profile, action)                           -> deck-tables-duplicate
#   an active profile with a required `pending` row        -> deck-tables-active-pending
#
# Stat before open: a folder, a FIFO or a dangling path is refused by name and never opened.
# Pass: -- deck-tables rows=<n> profiles=<m> active=<a> declared-not-run=<d>, where <n> is the
#   actions pin's data-row count, <m> the profiles pin's, and <a>/<d> the profiles by status.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing/empty input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh deck-tables.sh <actions-pin> <profiles-pin> <input-pin>\n' >&2
  exit 2
}
[ "$#" -eq 3 ] || usage
actions=$1
profiles=$2
input=$3
# Stat, not open: a directory, a FIFO or a dangling path is refused here.
for _p in "$actions" "$profiles" "$input"; do
  if [ ! -f "$_p" ]; then
    printf -- '-- FAIL deck-tables-inventory-missing: %s\n' "$_p"
    exit 2
  fi
done
tmp=$(mktemp -d "${TMPDIR:-/tmp}/deck-tables.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

# The phase's frozen words, not data.
actions_vocab="move_n move_nne move_ne move_ene move_e move_ese move_se move_sse move_s move_ssw move_sw move_wsw move_w move_wnw move_nw move_nnw primary secondary tertiary start select clear key_0 key_1 key_2 key_3 key_4 key_5 key_6 key_7 key_8 key_9"
profiles_vocab="generic profile-a profile-b"
reasons_vocab="action-set-pending owner-unconfirmed dpad-under-16"

# member <word> <space-separated list>: 0 when <word> is an element of <list>.
member() {
  case " $2 " in
    *" $1 "*) return 0 ;;
  esac
  return 1
}

# The pins' data rows.
awk '/^#/ { next } NF { print }' "$actions" > "$tmp/actions.rows"
awk '/^#/ { next } NF { print }' "$profiles" > "$tmp/profiles.rows"
if [ ! -s "$tmp/actions.rows" ]; then
  printf -- '-- FAIL deck-tables-inventory-empty: %s\n' "$actions"
  exit 2
fi
if [ ! -s "$tmp/profiles.rows" ]; then
  printf -- '-- FAIL deck-tables-inventory-empty: %s\n' "$profiles"
  exit 2
fi

# The only valid controls: the `mapped` rows of the input pin, column 1.
awk '!/^#/ && NF >= 3 && $3 == "mapped" { print $1 }' "$input" | sort -u > "$tmp/mapped"

: > "$tmp/seen"
: > "$tmp/pending.required"
: > "$tmp/actions.profiles"
while IFS= read -r row; do
  set -f
  set -- $row
  set +f
  nf=$#
  if [ "$nf" -ne 5 ] && [ "$nf" -ne 6 ]; then
    bad deck-tables-row "$row"
    continue
  fi
  p=$1
  a=$2
  c=$3
  r=$4
  v=$5
  printf '%s\n' "$p" >> "$tmp/actions.profiles"
  if ! member "$p" "$profiles_vocab"; then
    bad deck-tables-profile "row profile '$p' is outside {generic, profile-a, profile-b}"
  fi
  if ! member "$a" "$actions_vocab"; then
    bad deck-tables-action "action '$a' is outside the closed vocabulary"
  fi
  if ! grep -F -x -q -- "$c" "$tmp/mapped"; then
    bad deck-tables-control "'$c' is not a mapped row of $input"
  fi
  if ! member "$r" "required optional"; then
    bad deck-tables-required "'$r' is not required|optional"
  fi
  if ! member "$v" "core owner pending"; then
    bad deck-tables-provenance "'$v' is not core|owner|pending"
  fi
  key="$p $a"
  if grep -F -x -q -- "$key" "$tmp/seen"; then
    bad deck-tables-duplicate "$key"
  else
    printf '%s\n' "$key" >> "$tmp/seen"
  fi
  if [ "$r" = required ] && [ "$v" = pending ]; then
    printf '%s\n' "$p" >> "$tmp/pending.required"
  fi
done < "$tmp/actions.rows"

: > "$tmp/profiles.set"
: > "$tmp/profiles.seen"
: > "$tmp/active.profiles"
active=0
declared=0
while IFS= read -r row; do
  set -f
  set -- $row
  set +f
  if [ "$#" -ne 3 ]; then
    bad deck-tables-profile-row "$row"
    continue
  fi
  p=$1
  st=$2
  reason=$3
  printf '%s\n' "$p" >> "$tmp/profiles.set"
  # One row per profile: a repeated profile would double-count active/declared-not-run, so it is
  # refused by name rather than silently deduplicated.
  if grep -F -x -q -- "$p" "$tmp/profiles.seen"; then
    bad deck-tables-profile-duplicate "profile '$p' is named by more than one row"
  else
    printf '%s\n' "$p" >> "$tmp/profiles.seen"
  fi
  if ! member "$p" "$profiles_vocab"; then
    bad deck-tables-profile "profile '$p' is outside {generic, profile-a, profile-b}"
  fi
  case "$st" in
    active)
      active=$((active + 1))
      printf '%s\n' "$p" >> "$tmp/active.profiles"
      if [ "$reason" != "-" ]; then
        bad deck-tables-profile-row "active profile '$p' carries reason '$reason', not -"
      fi
      ;;
    declared-not-run)
      declared=$((declared + 1))
      if ! member "$reason" "$reasons_vocab"; then
        bad deck-tables-profile-row "declared-not-run profile '$p' carries reason '$reason'"
      fi
      ;;
    *)
      bad deck-tables-profile-row "status '$st' is not active|declared-not-run"
      ;;
  esac
done < "$tmp/profiles.rows"

# The two pins' profile sets must agree and be exactly the three frozen profiles.
sort -u "$tmp/actions.profiles" -o "$tmp/actions.profiles"
sort -u "$tmp/profiles.set" -o "$tmp/profiles.set"
printf '%s\n' $profiles_vocab | sort -u > "$tmp/constants"
if ! cmp -s "$tmp/actions.profiles" "$tmp/profiles.set"; then
  bad deck-tables-profile "the two pins' profile sets disagree"
fi
if ! cmp -s "$tmp/profiles.set" "$tmp/constants"; then
  bad deck-tables-profile "the profile set is not exactly generic, profile-a, profile-b"
fi

# Every (profile, action) pair of the frozen 3 x 32 vocabulary must be present. The duplicate check
# above already enforces "at most once"; together they enforce exactly 96 rows, so a dropped action
# row is a finding rather than a smaller derived count.
: > "$tmp/expected"
for _p in $profiles_vocab; do
  for _a in $actions_vocab; do
    printf '%s %s\n' "$_p" "$_a"
  done
done | sort -u > "$tmp/expected"
sort -u "$tmp/seen" -o "$tmp/seen"
if ! cmp -s "$tmp/expected" "$tmp/seen"; then
  _missing=$(comm -23 "$tmp/expected" "$tmp/seen" | tr '\n' ' ')
  bad deck-tables-coverage "missing (profile, action) row(s): ${_missing% }"
fi

# An active profile must carry no required pending row.
while IFS= read -r p; do
  [ -n "$p" ] || continue
  if grep -F -x -q -- "$p" "$tmp/pending.required"; then
    bad deck-tables-active-pending "profile '$p' is active but carries a required pending row"
  fi
done < "$tmp/active.profiles"

if [ "$rc" -ne 0 ]; then
  exit 1
fi
rows=$(grep -c . "$tmp/actions.rows")
profiles_n=$(grep -c . "$tmp/profiles.rows")
printf -- '-- deck-tables rows=%s profiles=%s active=%s declared-not-run=%s\n' \
  "$rows" "$profiles_n" "$active" "$declared"
