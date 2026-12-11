#!/bin/sh
# SPDX-License-Identifier: MIT
# The `.rmp` target check (plan 67-02, DECK-02, T-67-04). Not a gate step: called by the runner-process
# case runner-process.libretro.remaps and by its three-limb stand-in runner-process.judge.libretro-remaps,
# exactly as tools/check/esde-fragment.sh is called by its own case.
# Usage: sh libretro-remaps.sh <remap-dir> <input-pin>
#   <remap-dir> the remap asset directory (host/libretro/remap)
#   <input-pin> data/expected/libretro-input.ids (the mapped joypad rows every target must name)
#   Any other argument count is a usage error (exit 2).
#
# THE SURFACE IS EXACTLY TWO FILES: intellivision-core.rmp and make-content-remap.sh. Any other entry,
# or a `.rmp` under another name, is a surface finding. The directory is iterated, never assumed.
#
# THE ASSIGNMENT GRAMMAR is pinned from the one bounded read under the committed retroarch-interface
# rights row (D-113): `input_player1_<joypad-id>_btn = "<physical-button-number>"`. The libretro id is
# uppercased and required to be a `mapped` row of the input pin as `joypad:0:<ID>`; a target the pin does
# not map (DOWN is the live example, because no control uses it) is refused by name.
#
# WHAT IT CHECKS:
#   a missing <remap-dir>, the `.rmp`, the generator or <input-pin>,
#     or a pin with no mapped joypad row                  -> libretro-remaps-inventory-missing
#   a `.rmp` not named intellivision-core.rmp,
#     or any other entry in the directory                 -> libretro-remaps-surface
#   a data line outside the assignment grammar, or a physical-button
#     value outside the pinned 0..15 range                    -> libretro-remaps-key
#   a target that is not a mapped joypad row              -> libretro-remaps-target
#   a target named twice                                  -> libretro-remaps-duplicate
#   no assignment in a `.rmp`                             -> libretro-remaps-empty
# Stat before open: a non-regular file at either path is refused by name and never opened.
# Pass: -- libretro-remaps remaps=<n> targets=<n>, both derived (the `.rmp` files parsed and the
#   assignments matched).
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-remaps.sh <remap-dir> <input-pin>\n' >&2
  exit 2
}
[ "$#" -eq 2 ] || usage
dir=$1
pin=$2
if [ ! -e "$dir" ]; then
  printf -- '-- FAIL libretro-remaps-inventory-missing: %s\n' "$dir"
  exit 2
fi
if [ ! -d "$dir" ]; then
  printf -- '-- FAIL libretro-remaps-inventory-missing: %s (not a directory)\n' "$dir"
  exit 2
fi
if [ ! -f "$pin" ]; then
  printf -- '-- FAIL libretro-remaps-inventory-missing: %s (not a regular file)\n' "$pin"
  exit 2
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-remaps.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }

# The pin's mapped joypad tokens, column 2.
awk '!/^#/ && NF && $3 == "mapped" && $2 ~ /^joypad:/ { print $2 }' "$pin" > "$tmp/mapped"
if [ ! -s "$tmp/mapped" ]; then
  printf -- '-- FAIL libretro-remaps-inventory-missing: %s has no mapped joypad row\n' "$pin"
  exit 2
fi

# The directory's tracked set: exactly the two scope-named files.
find "$dir" -mindepth 1 -maxdepth 1 -print 2> /dev/null | sort > "$tmp/entries"
have_rmp=0
have_gen=0
while IFS= read -r _e; do
  _b=$(basename -- "$_e")
  case $_b in
    intellivision-core.rmp)
      if [ -f "$_e" ]; then have_rmp=1; else bad libretro-remaps-surface "$_b is not a regular file"; fi
      ;;
    make-content-remap.sh)
      if [ -f "$_e" ]; then have_gen=1; else bad libretro-remaps-surface "$_b is not a regular file"; fi
      ;;
    *) bad libretro-remaps-surface "unexpected entry $_b" ;;
  esac
done < "$tmp/entries"
[ "$have_rmp" -eq 1 ] || bad libretro-remaps-inventory-missing "$dir/intellivision-core.rmp"
[ "$have_gen" -eq 1 ] || bad libretro-remaps-inventory-missing "$dir/make-content-remap.sh"

remaps=0
targets=0
: > "$tmp/seen"
if [ "$have_rmp" -eq 1 ]; then
  for _f in "$dir"/*.rmp; do
    [ -f "$_f" ] || continue
    _fb=$(basename -- "$_f")
    [ "$_fb" = "intellivision-core.rmp" ] || continue
    remaps=$((remaps + 1))
    _file_targets=0
    while IFS= read -r _l || [ -n "$_l" ]; do
      case $_l in '' | '#'*) continue ;; esac
      _id=$(printf '%s\n' "$_l" | sed -n 's/^input_player1_\([a-z0-9][a-z0-9]*\)_btn = "\([0-9][0-9]*\)"$/\1/p')
      if [ -z "$_id" ]; then
        bad libretro-remaps-key "$_fb: $_l"
        continue
      fi
      # The value is the frontend's RetroPad digital button id: a decimal 0..15. A hand-edited or
      # corrupted binding such as "99" names no such id, so it is refused by value, not just by shape.
      _val=$(printf '%s\n' "$_l" | sed -n 's/^input_player1_\([a-z0-9][a-z0-9]*\)_btn = "\([0-9][0-9]*\)"$/\2/p')
      case $_val in
        0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15) ;;
        *)
          bad libretro-remaps-key "$_fb: $_l (physical-button value '$_val' is outside 0..15)"
          continue
          ;;
      esac
      _ID=$(printf '%s' "$_id" | tr 'a-z' 'A-Z')
      _file_targets=$((_file_targets + 1))
      targets=$((targets + 1))
      if ! grep -qxF "joypad:0:$_ID" "$tmp/mapped"; then
        bad libretro-remaps-target "$_ID is not a mapped joypad row of $pin"
      fi
      if grep -qxF "$_ID" "$tmp/seen"; then
        bad libretro-remaps-duplicate "$_ID is named twice"
      else
        printf '%s\n' "$_ID" >> "$tmp/seen"
      fi
    done < "$_f"
    if [ "$_file_targets" -eq 0 ]; then
      bad libretro-remaps-empty "$_fb holds no assignment"
    fi
  done
fi

if [ "$rc" -eq 0 ]; then
  printf -- '-- libretro-remaps remaps=%s targets=%s\n' "$remaps" "$targets"
fi
exit "$rc"
