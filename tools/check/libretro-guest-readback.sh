#!/bin/sh
# SPDX-License-Identifier: MIT
# The guest-readback witness check (plan 100-01/100-02, QGT-01, QGT-02, MAP-01, MAP-02, VAC-01,
# T-100-01/T-100-02). Not a gate step: called by the runner-process case
# runner-process.libretro.guest-readback and by its witness and mapping limbs under
# runner-process.judge.libretro-guest-readback, exactly as tools/check/libretro-remaps.sh is called by its
# own case.
# Usage: sh libretro-guest-readback.sh <probe-output> <input-pin> <literal> [<mapping-pin>]
#   <probe-output>  the output of `ivs_libretro_probe --mode guest-readback` (one lane, or lane inventory
#                   then lane default concatenated into one file)
#   <input-pin>     data/expected/libretro-input.ids (the 31 `mapped` rows lane inventory takes)
#   <literal>       data/input/intv-2609-ntsc-family-p1.literal.txt (the independent byte column)
#   <mapping-pin>   data/expected/mapping-profiles.ids (required only for a lane=default output)
#   Any other argument count is a usage error (exit 2).
#
# THE CHECKER DERIVES EVERY EXPECTATION FROM THE COMMITTED PINS, never from the probe's own numbers. The
# expected control is the input pin's first column with `IVS_CTRL_` stripped (lane inventory) or the
# mapping pin's `row default <stimulus> <control>` control (lane default). The expected byte is the
# literal's `byte` column, and `byte == FF XOR cleared` is recomputed as a checked redundancy (XOR 0xFF is
# `255 - n` for an 8-bit value). The $02F2 -> offset 1150 arithmetic is the probe's anchor's job; this
# checker never computes an offset.
#
# TWO LANES, ONE FILE. A two-lane output carries lane=inventory rows (all 31 controls) then lane=default
# rows (the mapping pin's 11: eight D-pad disc combos and three action buttons). The checker groups rows by
# their lane, requires each lane's expected control set exactly once, and derives `dpad=<n>/<8>` from the
# lane-default disc rows and `disc=<n>/<16>` from the lane-inventory disc rows. A one-lane output is
# accepted too (the judge's witness limbs run lane inventory only).
#
# WHAT IT CHECKS:
#   a missing or non-regular input, an output with no `libretro-guest-readback` line,
#     an unknown lane, or a lane row the pin names that the output lacks or vice versa -> guest-readback-inventory-missing
#   a literal row whose byte != FF XOR cleared                      -> guest-readback-literal
#   the probe's own `libretro-guest-readback-anchor` refusal        -> guest-readback-anchor
#   the probe's own `libretro-guest-readback-not-live` refusal      -> guest-readback-not-live
#   the probe's own `libretro-guest-readback-standin-vacuous` refusal -> guest-readback-standin-vacuous
#   a present lane's selected target set is zero (evaluated ONCE, before the per-row comparison) -> guest-readback-empty
#   every row's byte identical (more than one row)                  -> guest-readback-constant
#   a reported word equal to the controller word (word == ctrl & 0xFFFF) -> guest-readback-not-guest
#   a reported byte that is not the literal's                       -> guest-readback-mismatch
# At most one finding per row, classified in the order above. Exit: 0 pass, 1 a finding, 2 a usage error
# or a missing input. Pass: -- libretro-guest-readback lanes=<n> rows=<n>/<n> inventory=<n> default=<n>
#   distinct=<n> dpad=<n>/<8> disc=<n>/<16> marker=03C5 frames=<min> changed=1.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-guest-readback.sh <probe-output> <input-pin> <literal> [<mapping-pin>]\n' >&2
  exit 2
}
[ "$#" -ge 3 ] && [ "$#" -le 4 ] || usage
out=$1
pin=$2
literal=$3
mapping=${4:-}
for _f in "$out" "$pin" "$literal"; do
  if [ ! -f "$_f" ]; then
    printf -- '-- FAIL guest-readback-inventory-missing: %s (not a regular file)\n' "$_f"
    exit 2
  fi
done
if [ -n "$mapping" ] && [ ! -f "$mapping" ]; then
  printf -- '-- FAIL guest-readback-inventory-missing: %s (not a regular file)\n' "$mapping"
  exit 2
fi
# The output must carry at least one guest-readback line, row or refusal.
if ! grep -q 'libretro-guest-readback' "$out"; then
  printf -- '-- FAIL guest-readback-inventory-missing: %s carries no libretro-guest-readback line\n' "$out"
  exit 2
fi
# Lane default is proved only against the mapping pin, so a lane=default output without it is missing input.
if grep -q 'libretro-guest-readback lane=default ' "$out" && [ -z "$mapping" ]; then
  printf -- '-- FAIL guest-readback-inventory-missing: a lane=default output needs the mapping pin\n'
  exit 2
fi
mapfile=${mapping:-/dev/null}
awk '
  BEGIN { rc = 0 }
  function bad(token, text) { printf "-- FAIL guest-readback-%s: %s\n", token, text; rc = 1 }
  function hex2dec(h,   i, d, c) {
    d = 0; h = toupper(h)
    for (i = 1; i <= length(h); i++) {
      c = index("0123456789ABCDEF", substr(h, i, 1)) - 1
      if (c < 0) return -1
      d = d * 16 + c
    }
    return d
  }
  function strip(s) { sub(/^IVS_CTRL_/, "", s); return s }
  FNR == 1 { file++ }
  file == 1 {
    if ($0 ~ /^-- FAIL libretro-guest-readback-anchor:/) { anchor = $0; next }
    if ($0 ~ /^-- FAIL libretro-guest-readback-not-live:/) { notlive = $0; next }
    if ($0 ~ /^-- FAIL libretro-guest-readback-standin-vacuous:/) { vacuous = 1; next }
    if ($0 ~ /^-- FAIL libretro-guest-readback-usage:/) { usage = $0; next }
    if ($0 !~ /^-- libretro-guest-readback /) next
    if ($3 ~ /^result=/) next
    lane = dir = word = byte = ctrl = marker = frames = changed = ""
    for (i = 3; i <= NF; i++) {
      split($i, kv, "=")
      if (kv[1] == "lane") lane = kv[2]
      else if (kv[1] == "dir") dir = kv[2]
      else if (kv[1] == "word") word = kv[2]
      else if (kv[1] == "byte") byte = kv[2]
      else if (kv[1] == "ctrl") ctrl = kv[2]
      else if (kv[1] == "marker") marker = kv[2]
      else if (kv[1] == "frames") frames = kv[2]
      else if (kv[1] == "changed") changed = kv[2]
    }
    nr++
    r_lane[nr] = lane; r_dir[nr] = strip(dir); r_word[nr] = word; r_byte[nr] = byte
    r_ctrl[nr] = ctrl; r_marker[nr] = marker; r_frames[nr] = frames; r_changed[nr] = changed
    next
  }
  file == 2 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($3 == "mapped") {
      ctl = strip($1)
      np++; pin_order[np] = ctl; pin_set[ctl] = 1
      if ($2 ~ /^analog:0:left:/) { ndisc++; disc_set[ctl] = 1 }
    }
    next
  }
  file == 3 {
    if ($0 ~ /^#/ || NF == 0) next
    name = $1; b = ""; c = ""
    for (i = 2; i <= NF; i++) {
      if ($i ~ /^byte=/) b = toupper(substr($i, 6))
      else if ($i ~ /^cleared=/) c = toupper(substr($i, 9))
    }
    if (b != "") lit_byte[name] = b
    if (b != "" && c != "") {
      bd = hex2dec(b); cd = hex2dec(c)
      if (bd < 0 || cd < 0 || bd != 255 - cd) literal_bad = literal_bad " " name
    }
    next
  }
  file == 4 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($1 == "row" && $2 == "default") {
      nm++; map_order[nm] = $4; map_set[$4] = 1
      if ($4 ~ /^DISC_/) { ndpad++; dpad_set[$4] = 1 }
    }
    next
  }
  END {
    # A vacuous stand-in (the probe changed no observation) is a refusal by name, so the checker is honest
    # when run alone and does not rely on the runner out-of-band grep of the probe output.
    if (vacuous != 0) { bad("standin-vacuous", "the probe reported a vacuous stand-in"); exit 1 }
    if (literal_bad != "") bad("literal", "a literal row whose byte is not FF XOR cleared:" literal_bad)
    if (anchor != "") { bad("anchor", anchor); exit 1 }
    if (notlive != "") { bad("not-live", notlive); exit 1 }
    if (usage != "") { bad("inventory-missing", usage); exit 2 }
    if (nr == 0) { bad("inventory-missing", "the output carries no row line"); exit 2 }
    # The lanes present, in first-seen order; an unknown lane is a missing input, not a comparison.
    nlane = 0
    for (j = 1; j <= nr; j++) {
      l = r_lane[j]
      if (l != "inventory" && l != "default") { bad("inventory-missing", "unknown lane " l); exit 2 }
      if (!(l in lane_seen)) { lane_seen[l] = 1; nlane++; lane_list[nlane] = l }
    }
    # The zero-target check is evaluated ONCE per present lane, before the per-row inventory comparison, so
    # a pin that selects nothing is `empty`, never `inventory-missing`.
    for (k = 1; k <= nlane; k++) {
      l = lane_list[k]
      if (l == "inventory" && np == 0) { bad("empty", "the input pin names no mapped row"); exit 1 }
      if (l == "default" && nm == 0) { bad("empty", "the mapping pin names no row default line"); exit 1 }
    }
    # The row set: each present lane has exactly one row per expected control, and every row is expected.
    for (k = 1; k <= nlane; k++) {
      l = lane_list[k]
      nwant = (l == "inventory") ? np : nm
      for (i = 1; i <= nwant; i++) {
        want = (l == "inventory") ? pin_order[i] : map_order[i]
        have = 0
        for (j = 1; j <= nr; j++) if (r_lane[j] == l && r_dir[j] == want) have++
        if (have != 1) { bad("inventory-missing", "lane " l " control " want " has " have " rows, one is required"); exit 2 }
      }
    }
    for (j = 1; j <= nr; j++) {
      if (r_lane[j] == "inventory" && !(r_dir[j] in pin_set)) { bad("inventory-missing", "row " r_dir[j] " is not a mapped control of the pin"); exit 2 }
      if (r_lane[j] == "default" && !(r_dir[j] in map_set)) { bad("inventory-missing", "row " r_dir[j] " is not a row default of the mapping pin"); exit 2 }
    }
    # Constant: every row byte identical.
    if (nr > 1) {
      same = 1
      for (j = 2; j <= nr; j++) if (r_byte[j] != r_byte[1]) same = 0
      if (same) { bad("constant", "every row reports byte " r_byte[1]); exit 1 }
    }
    # Per row: not-guest before mismatch. A row that matches counts toward its lane total and, when it is a
    # disc row of its lane, toward dpad (default lane) or disc (inventory lane).
    minf = 1000000; nd = 0; ninv = 0; ndef = 0; dpadn = 0; discn = 0
    for (j = 1; j <= nr; j++) {
      matched = 0
      want = lit_byte[r_dir[j]]
      low = substr(r_ctrl[j], 5)
      if (r_word[j] == low) { bad("not-guest", "row " r_dir[j] " word=" r_word[j] " equals the controller word"); continue }
      if (want == "") { bad("literal", "no literal byte for " r_dir[j]); continue }
      if (r_byte[j] != want) { bad("mismatch", "row " r_dir[j] " byte=" r_byte[j] " want=" want); continue }
      if (r_marker[j] != "03C5" || r_frames[j] + 0 < 2 || r_changed[j] != "1") {
        bad("not-live", "row " r_dir[j] " marker=" r_marker[j] " frames=" r_frames[j] " changed=" r_changed[j])
        continue
      }
      matched = 1
      if (!(r_byte[j] in seen)) { seen[r_byte[j]] = 1; nd++ }
      if (r_frames[j] + 0 < minf) minf = r_frames[j] + 0
      if (r_lane[j] == "inventory") { ninv++; if (r_dir[j] in disc_set) discn++ }
      else { ndef++; if (r_dir[j] in dpad_set) dpadn++ }
    }
    if (rc == 0) {
      nexp = 0
      for (k = 1; k <= nlane; k++) nexp += (lane_list[k] == "inventory") ? np : nm
      printf "-- libretro-guest-readback lanes=%d rows=%d/%d inventory=%d default=%d distinct=%d dpad=%d/%d disc=%d/%d marker=03C5 frames=%d changed=1\n", nlane, nr, nexp, ninv, ndef, nd, dpadn, ndpad, discn, ndisc, minf
    }
    exit rc
  }
' "$out" "$pin" "$literal" "$mapfile"
