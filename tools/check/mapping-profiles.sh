#!/bin/sh
# SPDX-License-Identifier: MIT
# The per-content mapping pin check (plan 100-02, QGT-01, QGT-02, MAP-02, VAC-01, T-100-03/T-100-04). Not a
# gate step: called by the runner-process case runner-process.libretro.guest-readback and by its mapping limbs
# under runner-process.judge.libretro-guest-readback, exactly as tools/check/libretro-remaps.sh is called by
# its own case.
# Usage: sh mapping-profiles.sh <pin> <options-pin> <input-pin> [<opt-root>]
#   <pin>          data/expected/mapping-profiles.ids (the hand-derived tier-4 mapping pin)
#   <options-pin>  data/expected/libretro-options.ids (the closed vocabularies and the key order)
#   <input-pin>    data/expected/libretro-input.ids (the mapped controls a row may name)
#   <opt-root>     when given, a scratch root holding config/ivs/<stem>.opt generated from the pin
#   Any other argument count is a usage error (exit 2).
#
# THE PIN HOLDS STRUCTURE ONLY: no expected byte lives here. The expected bytes are the independent tier-4
# literal's byte column, cross-checked by tools/check/libretro-guest-readback.sh as FF XOR cleared; this
# checker never reads a byte. Every count it prints is derived from the pins, never typed.
#
# WHAT IT CHECKS:
#   a missing or non-regular <pin>, <options-pin> or <input-pin>       -> mapping-profiles-inventory-missing
#   the pin names no lane and no row (VAC-01's zero-target control)      -> mapping-profiles-empty
#   `opt-path` is absent, repeated, or not exactly config/ivs/<stem>.opt
#     (a wrong directory, or a stem carrying an extension)             -> mapping-profiles-path
#   an `opt-key` names a key the options pin does not declare, is out
#     of the options pin's order, or is repeated; a `.opt` line is
#     sectioned, prefixed, malformed, names an undeclared key or
#     repeats a key                                                     -> mapping-profiles-key
#   a declared option key is missing from the pin's `opt-key` rows or
#     from the `.opt`                                                   -> mapping-profiles-incomplete
#   an `opt-key` value, or a `.opt` value, is outside its key's closed
#     vocabulary of the options pin                                     -> mapping-profiles-vocabulary
#   a `row` control is not a mapped row of the input pin; a duplicate
#     (lane, control); a lane count that disagrees with its rows=       -> mapping-profiles-lane
#   the `tier` row is absent, repeated or not `source-expectation C16`  -> mapping-profiles-tier
# Stat before open: a non-regular input is refused by name and never opened.
# Pass: -- libretro-mapping profiles=1 lanes=<n> rows=<n> keys=<n> mapping=pin mechanism=option+remap,
#   every count derived from the pins.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh mapping-profiles.sh <pin> <options-pin> <input-pin> [<opt-root>]\n' >&2
  exit 2
}
[ "$#" -ge 3 ] && [ "$#" -le 4 ] || usage
pin=$1
optpin=$2
inpin=$3
optroot=${4:-}
for _f in "$pin" "$optpin" "$inpin"; do
  if [ ! -f "$_f" ]; then
    printf -- '-- FAIL mapping-profiles-inventory-missing: %s (not a regular file)\n' "$_f"
    exit 2
  fi
done
# The generated `.opt` is located only under the scratch root's config/ivs: exactly one regular `*.opt`.
# Nothing outside the scratch root is enumerated, and the real player tree is never read.
optfile=/dev/null
haveopt=0
if [ -n "$optroot" ]; then
  haveopt=1
  optdir="$optroot/config/ivs"
  if [ ! -d "$optdir" ]; then
    printf -- '-- FAIL mapping-profiles-incomplete: %s (no config/ivs directory)\n' "$optroot"
    exit 1
  fi
  _n=0
  for _o in "$optdir"/*.opt; do
    [ -f "$_o" ] || continue
    _n=$((_n + 1))
    optfile=$_o
  done
  if [ "$_n" -eq 0 ]; then
    printf -- '-- FAIL mapping-profiles-incomplete: %s holds no .opt\n' "$optdir"
    exit 1
  fi
  if [ "$_n" -gt 1 ]; then
    printf -- '-- FAIL mapping-profiles-key: %s holds more than one .opt\n' "$optdir"
    exit 1
  fi
  _base=$(basename -- "$optfile")
  case $_base in
    *.opt) ;;
    *) printf -- '-- FAIL mapping-profiles-path: %s does not end in .opt\n' "$_base"; exit 1 ;;
  esac
  _stem=${_base%.opt}
  case $_stem in
    *.*) printf -- '-- FAIL mapping-profiles-path: the .opt stem %s carries an extension\n' "$_stem"; exit 1 ;;
  esac
fi

awk -v haveopt="$haveopt" '
  BEGIN { rc = 0 }
  function bad(token, text) { printf "-- FAIL mapping-profiles-%s: %s\n", token, text; rc = 1 }
  function numok(s) { return s ~ /^[0-9][0-9]*$/ }
  FNR == 1 { file++ }
  file == 1 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($1 == "opt-path") { npath++; path = $2; next }
    if ($1 == "opt-key" && NF == 3) { nkey++; kname[nkey] = $2; kval[nkey] = $3; kseen[$2]++; next }
    if ($1 == "tier" && NF == 3) { ntier++; tkind = $2; tconf = $3; next }
    if ($1 == "lane" && NF == 4) {
      # The third column (`<option-answer>`) is retained in the pin grammar but not validated here: proving
      # it against behaviour needs the probe to read the lane option value from the pin, a later contract
      # change. It is kept so the pin stays forward-compatible; it is not a dead local to delete.
      nlan++; lname[nlan] = $2; lans[nlan] = $3; lrow[nlan] = $4; lseen[$2]++
      next
    }
    if ($1 == "row" && NF == 4) { nrow++; rlane[nrow] = $2; rctl[nrow] = $4; next }
    bad("key", "a pin row outside the grammar: " $0)
    next
  }
  file == 2 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($1 == "key" && NF == 3) { okn++; okname[okn] = $2; vocab[$2] = "|" $3 "|" }
    next
  }
  file == 3 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($3 == "mapped") {
      c = $1; sub(/^IVS_CTRL_/, "", c)
      inp++; inset[c] = 1
    }
    next
  }
  file == 4 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($0 !~ /^[a-z_][a-z0-9_]* = "[^"]*"$/) {
      bad("key", "a .opt line outside key = \"value\": " $0)
      next
    }
    okey = $0; sub(/ = .*$/, "", okey)
    oval = $0; sub(/^[^=]*= /, "", oval); gsub(/^"|"$/, "", oval)
    if (oseen[okey]++) { bad("key", "the .opt names " okey " more than once"); next }
    okeys[okey] = oval
    if (!(okey in vocab)) bad("key", "the .opt names a key the options pin does not declare: " okey)
    else if (index(vocab[okey], "|" oval "|") == 0) bad("vocabulary", "the .opt value " okey "=\"" oval "\" is outside its key list")
    next
  }
  END {
    if (ntier != 1) bad("tier", "the pin names " ntier " tier row(s), one source-expectation C16 is required")
    else if (tkind != "source-expectation" || tconf != "C16") bad("tier", "the tier is \"" tkind " " tconf "\", not source-expectation C16")
    if (npath != 1) bad("path", "the pin names " npath " opt-path row(s), one config/ivs/<stem>.opt is required")
    else if (path != "config/ivs/<stem>.opt") bad("path", "opt-path is \"" path "\", not config/ivs/<stem>.opt")
    # The declared keys: the pin must name each options-pin key once, in order, with a value in its list.
    if (okn == 0) bad("incomplete", "the options pin names no key row")
    for (i = 1; i <= (nkey > okn ? nkey : okn); i++) {
      if (i > nkey) { bad("incomplete", "the pin does not name " okname[i]); continue }
      if (i > okn) { bad("key", "the pin names " kname[i] ", which the options pin does not declare"); continue }
      if (kname[i] != okname[i]) bad("key", "opt-key " i " is " kname[i] ", the options pin order is " okname[i])
      if (kseen[kname[i]] > 1) bad("key", "the pin names " kname[i] " more than once")
      if (!(kname[i] in vocab)) bad("key", "the pin names " kname[i] ", which the options pin does not declare")
      else if (index(vocab[kname[i]], "|" kval[i] "|") == 0) bad("vocabulary", "the pin value " kname[i] "=" kval[i] " is outside its key list")
    }
    for (i = 1; i <= okn; i++) if (kseen[okname[i]] == 0) bad("incomplete", "the pin does not name opt-key " okname[i])
    if (haveopt == 1) {
      for (i = 1; i <= okn; i++) if (!(okname[i] in okeys)) bad("incomplete", "the .opt does not name " okname[i])
    }
    # The lanes: two named lanes, each count agreeing with the rows it names.
    if (nlan == 0 && nrow == 0) { bad("empty", "the pin names no lane and no row"); exit 1 }
    ndef = 0
    for (i = 1; i <= nrow; i++) if (rlane[i] == "default") ndef++
    lanes = 0
    for (i = 1; i <= nlan; i++) {
      name = lname[i]
      if (lseen[name] > 1) { bad("lane", "the lane " name " is declared more than once"); continue }
      lanes++
      if (name != "inventory" && name != "default") { bad("lane", "unknown lane " name); continue }
      if (!numok(substr(lrow[i], 6)) || substr(lrow[i], 1, 5) != "rows=") {
        bad("lane", "the lane " name " names \"" lrow[i] "\", not rows=<n>")
        continue
      }
      want = (name == "inventory") ? inp : ndef
      have = substr(lrow[i], 6) + 0
      if (have != want) bad("lane", "the lane " name " names rows=" have ", its rows are " want)
    }
    for (i = 1; i <= nrow; i++) {
      lane = rlane[i]; ctl = rctl[i]
      if (lseen[lane] == 0) bad("lane", "the row names the undeclared lane " lane)
      if (!(ctl in inset)) bad("lane", "the row control " ctl " is not a mapped row of the input pin")
      if ((lane " " ctl) in dupe) bad("lane", "the row " lane " " ctl " is named more than once")
      dupe[lane " " ctl] = 1
    }
    rows = 0
    for (i = 1; i <= nlan; i++) {
      if (lseen[lname[i]] > 1) continue
      if (lname[i] == "inventory") rows += inp
      else if (lname[i] == "default") rows += ndef
    }
    if (rc == 0) printf "-- libretro-mapping profiles=1 lanes=%d rows=%d keys=%d mapping=pin mechanism=option+remap\n", lanes, rows, okn
    exit rc
  }
' "$pin" "$optpin" "$inpin" "$optfile"
