#!/bin/sh
# SPDX-License-Identifier: MIT
# The input-descriptor comparison (plan 65-03, DESC-03; plan 101-02, CTL-01, CTL-02). Not a gate step: called
# by the runner-process case runner-process.libretro.descriptors, by its must-fail judge
# runner-process.judge.libretro-descriptors and by a plan's own verify, exactly as tools/check/libretro-info.sh is.
# Usage: sh libretro-descriptors.sh <probe-output> <input-pin> <labels-pin> <options-pin> <header>
#   <probe-output> the probe's `--mode descriptors` output
#   <input-pin>    data/expected/libretro-input.ids (the mapped rows the analog descriptors come from)
#   <labels-pin>   data/expected/libretro-labels.ids (plan 101-01, CTL-02): the label of each mapped row
#   <options-pin>  data/expected/libretro-options.ids (plan 101-02): the D-pad-first rows and the SELECT label
#   <header>       host/libretro/ivs_libretro.h (the numeric device/index/id constants)
#   Not five arguments is a usage error (exit 2).
#
# THE PRE-INIT SET IS THE D-PAD-FIRST SET (plan 101-02). SET_INPUT_DESCRIPTORS is answered from
# retro_set_environment before init, when the option index is its declared default (enabled), so the descriptors
# handed over are: the sixteen analog disc rows, four D-pad directions, the eleven button-layer rows, the SELECT
# row and two left-stick summaries, on BOTH ports. That is 32 rows per port plus 2 summaries, 68 in all.
#
# A DESCRIPTOR IS KEYED BY ITS FULL (port, device, index, id, label) TUPLE, never by label alone: under
# D-pad-first the four D-pad direction labels DISC N/S/W/E repeat four analog labels and differ only in device
# and id. Every expected tuple appears exactly once per port, and every emitted tuple must be expected.
#
# EVERY NUMBER IS READ FROM THE HEADER. A joypad row expects IVS_RETRO_DEVICE_JOYPAD, index 0 and the
# IVS_RETRO_DEVICE_ID_JOYPAD_<BUTTON> its stimulus names; an analog row expects IVS_RETRO_DEVICE_ANALOG, the LEFT
# axis index and IVS_RETRO_DEVICE_ID_ANALOG_X. No button number is typed here.
#
# WHAT IT CHECKS:
#   no `-- libretro-descriptors n=` line                -> libretro-descriptors-count
#   declared n, printed lines and 2 x rows + 4 disagree -> libretro-descriptors-count
#   an expected tuple with no descriptor on a port,
#     or carried twice on one                           -> libretro-descriptors-count
#   a descriptor label no expected row derives          -> libretro-descriptors-label
#   the options pin names a control the labels pin lacks -> libretro-descriptors-label
#   the four action/start labels or the SELECT label
#     did not all match                                 -> libretro-descriptors-label
#   a descriptor port other than 0 or 1                 -> libretro-descriptors-port
#   a descriptor device/index/id that names no expected
#     tuple (including an id the pin does not carry)    -> libretro-descriptors-id
#   a summary before an analog-row descriptor of its port -> libretro-descriptors-order
#   a missing or non-regular input, a pin with no mapped
#     row, a labels pin with no data row, a mapped control
#     with no labels row, an options pin missing a case or
#     the SELECT label, or a header missing a constant  -> libretro-descriptors-inventory-missing
# Stat before open (W21): a non-regular file at any of the five paths is refused by name and never opened.
# Pass: -- libretro-descriptors n=<n>/<m> ports=2 summaries=4 actions=1, where <m> is the expected-row count
#   derived from the pins (32), read here and never quoted from a plan or a SUMMARY, and <n> is the number of
#   rows matched on each port.
# Exit: 0 pass, 1 a finding, 2 a usage error or an unusable input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-descriptors.sh <probe-output> <input-pin> <labels-pin> <options-pin> <header>\n' >&2
  exit 2
}
[ "$#" -eq 5 ] || usage
probe=$1
pin=$2
labels=$3
options=$4
header=$5
for _p in "$probe" "$pin" "$labels" "$options" "$header"; do
  if [ ! -f "$_p" ]; then
    printf -- '-- FAIL libretro-descriptors-inventory-missing: %s\n' "$_p"
    exit 2
  fi
done
tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-descriptors.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0

# The pin's mapped rows only, and the header's numeric IVS_RETRO_DEVICE_* defines.
awk '!/^#/ && NF && $3 == "mapped"' "$pin" > "$tmp/pin.mapped"
if [ ! -s "$tmp/pin.mapped" ]; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s has no mapped row\n' "$pin"
  exit 2
fi
awk '{ print $1 }' "$tmp/pin.mapped" | sort -u > "$tmp/pin.ctrls"

# The labels pin, keyed by control name. A labels pin with no data row selects nothing, so it is the inventory
# finding before any per-row comparison; a mapped control with no label row is the same finding. The label is
# the token with `_` read as a space, so the map carries the final label and no control name is stripped here.
awk '!/^#/ && NF' "$labels" > "$tmp/labels.rows"
if [ ! -s "$tmp/labels.rows" ]; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s has no data row\n' "$labels"
  exit 2
fi
# A repeated control names one control twice: a labels finding, before either direction of the join.
_dup=$(awk '!/^#/ && NF { print $1 }' "$labels" | sort | uniq -d)
if [ -n "$_dup" ]; then
  printf -- '-- FAIL libretro-descriptors-label: %s repeats: %s\n' "$labels" "$(printf '%s' "$_dup" | tr '\n' ' ')"
  exit 2
fi
awk '!/^#/ && NF { l = $2; gsub(/_/, " ", l); printf "%s\t%s\n", $1, l }' "$labels" > "$tmp/labels.map"
awk '!/^#/ && NF { print $1 }' "$labels" | sort -u > "$tmp/labels.ctrls"
# Total both ways against the input pin's mapped rows: a mapped control with no label row is the inventory
# finding; a labels row naming a control the input pin does not map is a labels finding.
_uncovered=$(comm -23 "$tmp/pin.ctrls" "$tmp/labels.ctrls")
if [ -n "$_uncovered" ]; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s has no label row for: %s\n' "$labels" \
    "$(printf '%s' "$_uncovered" | tr '\n' ' ')"
  exit 2
fi
_orphan=$(comm -13 "$tmp/pin.ctrls" "$tmp/labels.ctrls")
if [ -n "$_orphan" ]; then
  printf -- '-- FAIL libretro-descriptors-label: %s names control(s) the input pin does not map: %s\n' "$labels" \
    "$(printf '%s' "$_orphan" | tr '\n' ' ')"
  exit 2
fi

awk '/^#define[ \t]+IVS_RETRO_DEVICE/ { name = $2; val = $3; sub(/[^0-9].*/, "", val); if (val != "") print name, val }' \
  "$header" > "$tmp/defs"
if [ ! -s "$tmp/defs" ]; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s names no IVS_RETRO_DEVICE_* constant\n' "$header"
  exit 2
fi

# The expected descriptor per row: kind, device, index, id, label and a tag for the action/start/SELECT limbs.
# The sixteen analog rows come from the input pin's `analog:` rows; the four D-pad directions, the eleven button
# rows and the SELECT row come from the options pin's D-pad-first cases and its SELECT label row. A control the
# options pin names that the labels pin does not carry is a label finding; a missing case or label row is an
# inventory finding.
: > "$tmp/derive.findings"
if ! awk -v find="$tmp/derive.findings" '
  function fail(t, d) { printf "-- FAIL %s: %s\n", t, d > find; nfail++ }
  function need(n) { if (def[n] == "") { fail("libretro-descriptors-inventory-missing", "the header names no " n); return 0 } return 1 }
  FILENAME == ARGV[1] { def[$1] = $2; next }
  FILENAME == ARGV[2] {
    if ($0 ~ /^#/ || NF == 0) next
    name = $1; sub(/^IVS_CTRL_/, "", name)
    label = $0; sub(/^[^ \t]+[ \t]+/, "", label)
    label_of[name] = label
    next
  }
  FILENAME == ARGV[3] {
    if ($0 ~ /^#/ || NF == 0) next
    if ($3 == "mapped" && $2 ~ /^analog:/) {
      ctrl = $1; sub(/^IVS_CTRL_/, "", ctrl)
      if (!(ctrl in label_of)) { fail("libretro-descriptors-label", "the input pin maps " $1 " with no labels row"); next }
      if (!need("IVS_RETRO_DEVICE_ANALOG") || !need("IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT") || !need("IVS_RETRO_DEVICE_ID_ANALOG_X")) next
      printf "analog\t%s\t%s\t%s\t%s\t\n", def["IVS_RETRO_DEVICE_ANALOG"], def["IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT"], def["IVS_RETRO_DEVICE_ID_ANALOG_X"], label_of[ctrl]
    }
    next
  }
  FILENAME == ARGV[4] {
    if ($0 ~ /^#/ || NF == 0) next
    if ($1 == "case" && NF == 5) { cstim[$2] = $4; cexp[$2] = $5 }
    else if ($1 == "label" && NF == 4) { lopt[$2 "," $3] = $4 }
    next
  }
  END {
    split("n s w e", dirs, " ")
    split("UP DOWN LEFT RIGHT", dids, " ")
    for (k = 1; k <= 4; k++) {
      id = "dpad-" dirs[k]
      if (!(id in cexp)) { fail("libretro-descriptors-inventory-missing", "the options pin has no case " id); continue }
      if (cstim[id] != dids[k]) { fail("libretro-descriptors-id", "case " id " names stimulus " cstim[id] ", not " dids[k]); continue }
      if (!(cexp[id] in label_of)) { fail("libretro-descriptors-label", "case " id " names control " cexp[id] " with no labels row"); continue }
      n = "IVS_RETRO_DEVICE_ID_JOYPAD_" dids[k]
      if (!need(n) || !need("IVS_RETRO_DEVICE_JOYPAD")) continue
      printf "joypad\t%s\t0\t%s\t%s\t\n", def["IVS_RETRO_DEVICE_JOYPAD"], def[n], label_of[cexp[id]]
    }
    split("Y B A X L R L2 R2 L3 R3 START", buttons, " ")
    for (k = 1; k <= 11; k++) {
      b = buttons[k]; lb = tolower(b)
      cid = "dpad-" lb
      if (!(cid in cexp)) { fail("libretro-descriptors-inventory-missing", "the options pin has no case " cid); continue }
      if (cstim[cid] != b) { fail("libretro-descriptors-id", "case " cid " names stimulus " cstim[cid] ", not " b); continue }
      plain = cexp[cid]
      if (!(plain in label_of)) { fail("libretro-descriptors-label", "case " cid " names control " plain " with no labels row"); continue }
      layer = plain
      scid = "dpad-select-" lb
      if (scid in cexp) {
        if (cstim[scid] != "SELECT+" b) { fail("libretro-descriptors-id", "case " scid " names stimulus " cstim[scid] ", not SELECT+" b); continue }
        layer = cexp[scid]
        if (!(layer in label_of)) { fail("libretro-descriptors-label", "case " scid " names control " layer " with no labels row"); continue }
      }
      label = label_of[plain]
      if (layer != plain) label = label ", SELECT: " label_of[layer]
      n = "IVS_RETRO_DEVICE_ID_JOYPAD_" b
      if (!need(n) || !need("IVS_RETRO_DEVICE_JOYPAD")) continue
      # The tag follows the CONTROL, not the button: the four action/start labels are whatever button carries
      # SIDE_LOWER_LEFT, SIDE_LOWER_RIGHT, SIDE_TOP or KEY_ENTER, before or after the X/Y swap.
      if (plain == "SIDE_LOWER_LEFT" || plain == "SIDE_LOWER_RIGHT" || plain == "SIDE_TOP" || plain == "KEY_ENTER") {
        tag = label_of[plain]
      } else {
        tag = ""
      }
      printf "joypad\t%s\t0\t%s\t%s\t%s\n", def["IVS_RETRO_DEVICE_JOYPAD"], def[n], label, tag
    }
    if (!(("ivs_dpad_first=enabled,SELECT") in lopt)) {
      fail("libretro-descriptors-inventory-missing", "the options pin has no label ivs_dpad_first=enabled SELECT row")
    } else if (need("IVS_RETRO_DEVICE_ID_JOYPAD_SELECT") && need("IVS_RETRO_DEVICE_JOYPAD")) {
      slabel = lopt["ivs_dpad_first=enabled,SELECT"]; gsub(/_/, " ", slabel)
      printf "joypad\t%s\t0\t%s\t%s\tSELECT_ROW\n", def["IVS_RETRO_DEVICE_JOYPAD"], def["IVS_RETRO_DEVICE_ID_JOYPAD_SELECT"], slabel
    }
    exit (nfail ? 1 : 0)
  }
' "$tmp/defs" "$tmp/labels.map" "$tmp/pin.mapped" "$options" > "$tmp/expected"; then
  cat "$tmp/derive.findings"
  exit 1
fi

if ! awk '
  { def[$1] = $2 }
  END {
    dev = def["IVS_RETRO_DEVICE_ANALOG"]
    idx = def["IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT"]
    x = def["IVS_RETRO_DEVICE_ID_ANALOG_X"]
    y = def["IVS_RETRO_DEVICE_ID_ANALOG_Y"]
    if (dev == "" || idx == "" || x == "" || y == "") exit 1
    printf "summary\t%s\t%s\t%s\tDISC (LEFT STICK, X)\t\n", dev, idx, x
    printf "summary\t%s\t%s\t%s\tDISC (LEFT STICK, Y)\t\n", dev, idx, y
  }
' "$tmp/defs" >> "$tmp/expected"; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s does not name the left-stick constants\n' "$header"
  exit 2
fi

# One pass: the expected rows first (FNR == NR), then the probe's own output. Findings are printed as found and
# the match pair is printed only when nothing failed, so a failing run cannot also print a passing line.
if ! awk '
  BEGIN { FS = "\t" }
  function fail(t, d) { printf "-- FAIL %s: %s\n", t, d; nfail++ }
  FNR == NR {
    tuple = $2 SUBSEP $3 SUBSEP $4 SUBSEP $5
    exp_kind[tuple] = $1
    exp_label[$5] = 1
    exp_tag[tuple] = $6
    order[++total] = tuple
    if ($1 == "summary") nsum++; else m++
    next
  }
  /^-- libretro-descriptors n=[0-9]+$/ {
    declared = $0
    sub(/^-- libretro-descriptors n=/, "", declared)
    have_declared = 1
    next
  }
  /^-- libretro-descriptor port=[0-9]+ device=[0-9]+ index=[0-9]+ id=[0-9]+ label=/ {
    line = $0
    sub(/^-- libretro-descriptor port=/, "", line)
    port = line; sub(/ .*/, "", port)
    sub(/^[^ ]* device=/, "", line)
    dev = line; sub(/ .*/, "", dev)
    sub(/^[^ ]* index=/, "", line)
    idx = line; sub(/ .*/, "", idx)
    sub(/^[^ ]* id=/, "", line)
    id = line; sub(/ .*/, "", id)
    sub(/^[^ ]* label=/, "", line)
    label = line
    tuple = dev SUBSEP idx SUBSEP id SUBSEP label
    c++
    if (!(label in exp_label)) {
      fail("libretro-descriptors-label", "label \"" label "\" names no expected descriptor")
      next
    }
    if (port != "0" && port != "1") {
      fail("libretro-descriptors-port", "\"" label "\" port " port ", only ports 0 and 1 are read")
      next
    }
    if (seen[port, tuple]++) {
      fail("libretro-descriptors-count", "\"" label "\" is carried twice on port " port)
      next
    }
    if (!(tuple in exp_kind)) {
      fail("libretro-descriptors-id", "\"" label "\" port " port " device/index/id " dev "/" idx "/" id \
        " names no expected descriptor")
      next
    }
    if (exp_kind[tuple] == "analog" && summary_seen[port]) {
      fail("libretro-descriptors-order", "\"" label "\" follows a left-stick summary on port " port)
      next
    }
    if (exp_kind[tuple] == "summary") summary_seen[port] = 1
    if (exp_kind[tuple] == "summary") summaries++; else matched++
    if (exp_tag[tuple] != "") action_seen[exp_tag[tuple]] = 1
    next
  }
  END {
    want = 2 * (m + nsum)
    if (!have_declared) {
      fail("libretro-descriptors-count", "no -- libretro-descriptors n= line")
    } else if ((declared + 0) != want || c != want) {
      fail("libretro-descriptors-count", "declared n=" declared ", " c " descriptor line(s), expected " want)
    }
    for (p = 0; p <= 1; p++) {
      for (i = 1; i <= total; i++) {
        if (!((p "", order[i]) in seen)) {
          what = exp_kind[order[i]] == "summary" ? "summary" : "mapped row"
          fail("libretro-descriptors-count", what " \"" order[i] "\" has no descriptor on port " p)
        }
      }
    }
    actions = (action_seen["ACTION 1"] && action_seen["ACTION 2"] && action_seen["ACTION 3"] && \
               action_seen["START (ENTER)"] && action_seen["SELECT_ROW"]) ? 1 : 0
    if (nfail == 0 && actions != 1) {
      fail("libretro-descriptors-label", "the four action/start labels and the SELECT label did not all match")
    }
    if (nfail == 0) {
      printf "-- libretro-descriptors n=%d/%d ports=2 summaries=%d actions=1\n", matched / 2, m, summaries
      exit 0
    }
    exit 1
  }
' "$tmp/expected" "$probe"; then
  rc=1
fi
exit "$rc"
