#!/bin/sh
# SPDX-License-Identifier: MIT
# The input-descriptor comparison (plan 65-03, DESC-03). Not a gate step: called by the runner-process case
# runner-process.libretro.descriptors, by its must-fail judge runner-process.judge.libretro-descriptors and by
# a plan's own verify, exactly as tools/check/libretro-info.sh is.
# Usage: sh libretro-descriptors.sh <probe-output> <pin> <labels-pin> <header>
#   <probe-output> the probe's `--mode descriptors` output
#   <pin>          data/expected/libretro-input.ids (the mapped rows the descriptors are generated from)
#   <labels-pin>   data/expected/libretro-labels.ids (plan 101-01, CTL-02): the label of each mapped row
#   <header>       host/libretro/ivs_libretro.h (the numeric device/index/id constants)
#   Not four arguments is a usage error (exit 2).
#
# A DESCRIPTOR'S LABEL IS THE LABELS PIN'S ROW, keyed by the control name the input pin maps. This checker
# reads the pin; the same pin drives host/CMakeLists.txt's generator, so the artifact and the checker read
# ONE table and no label is derived from a control name. A mapped control with no labels row is
# libretro-descriptors-inventory-missing; a labels row naming a control the input pin does not map, or a
# repeated row, is libretro-descriptors-label.
#
# EVERY NUMBER IS READ FROM THE HEADER. A joypad row expects IVS_RETRO_DEVICE_JOYPAD, index 0 and
# IVS_RETRO_DEVICE_ID_JOYPAD_<BUTTON>; an analog row expects IVS_RETRO_DEVICE_ANALOG, the LEFT axis index and
# IVS_RETRO_DEVICE_ID_ANALOG_X (the pair's first axis). No button number is typed here.
#
# THE PIN'S ROWS ARE THE PORT-0 TEMPLATE (D-122): each mapped row is expected once on port 0 and once on port 1,
# keyed by (port, label). Each of those two ports also carries two left-stick summaries, `DISC (LEFT STICK, X)`
# and `DISC (LEFT STICK, Y)`: the analog device, the left index and the matching axis id, placed after that port's
# analog-row descriptors.
#
# WHAT IT CHECKS:
#   no `-- libretro-descriptors n=` line                -> libretro-descriptors-count
#   declared n, printed lines and 2 x rows + 4 disagree -> libretro-descriptors-count
#   a mapped row or a summary with no descriptor on a port,
#     or carried twice on one                           -> libretro-descriptors-count
#   a descriptor label no row or summary derives        -> libretro-descriptors-label
#   a labels row naming a control the input pin does not
#     map, or a repeated labels row                      -> libretro-descriptors-label
#   a descriptor port other than 0 or 1                 -> libretro-descriptors-port
#   a descriptor device/index/id that disagrees with its row or summary,
#     including an id the pin does not carry            -> libretro-descriptors-id
#   a summary before an analog-row descriptor of its port -> libretro-descriptors-order
#   a missing or non-regular <probe-output>, <pin>, <labels-pin>, <header>,
#     a pin with no mapped row, a labels pin with no
#     data row, a mapped control with no labels row, or
#     a header missing a constant the mapped rows use   -> libretro-descriptors-inventory-missing
# Stat before open (W21): a non-regular file at any of the four paths is refused by name and never opened.
# Pass: -- libretro-descriptors n=<n>/<m> ports=2 summaries=4, where <m> is the pin's own mapped-row count, read
#   here and never quoted from a plan or a SUMMARY, and <n> is the number of rows matched on each port.
# Exit: 0 pass, 1 a finding, 2 a usage error or an unusable input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-descriptors.sh <probe-output> <pin> <labels-pin> <header>\n' >&2
  exit 2
}
[ "$#" -eq 4 ] || usage
probe=$1
pin=$2
labels=$3
header=$4
for _p in "$probe" "$pin" "$labels" "$header"; do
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

# The expected descriptor per mapped row: label, binding kind, device, index, id, with every number read from the
# header and the label from the labels pin. The two summaries follow as kind `summary`.
if ! awk '
  FILENAME == ARGV[1] { def[$1] = $2; next }
  FILENAME == ARGV[2] {
    if ($0 ~ /^#/ || NF == 0) next
    ctrl = $1
    sub(/^[^ \t]+[ \t]+/, "", $0)
    label_of[ctrl] = $0
    next
  }
  {
    ctrl = $1
    label = label_of[ctrl]
    split($2, parts, ":")
    if (parts[1] == "joypad") {
      dev = def["IVS_RETRO_DEVICE_JOYPAD"]
      idx = "0"
      id = def["IVS_RETRO_DEVICE_ID_JOYPAD_" parts[3]]
    } else {
      dev = def["IVS_RETRO_DEVICE_ANALOG"]
      idx = def["IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT"]
      id = def["IVS_RETRO_DEVICE_ID_ANALOG_X"]
    }
    if (dev == "" || idx == "" || id == "") { miss = 1; exit 1 }
    printf "%s\t%s\t%s\t%s\t%s\n", label, parts[1], dev, idx, id
  }
' "$tmp/defs" "$tmp/labels.map" "$tmp/pin.mapped" > "$tmp/expected"; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s does not name every constant the mapped rows use\n' "$header"
  exit 2
fi

if ! awk '
  { def[$1] = $2 }
  END {
    dev = def["IVS_RETRO_DEVICE_ANALOG"]
    idx = def["IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT"]
    x = def["IVS_RETRO_DEVICE_ID_ANALOG_X"]
    y = def["IVS_RETRO_DEVICE_ID_ANALOG_Y"]
    if (dev == "" || idx == "" || x == "" || y == "") exit 1
    printf "DISC (LEFT STICK, X)\tsummary\t%s\t%s\t%s\n", dev, idx, x
    printf "DISC (LEFT STICK, Y)\tsummary\t%s\t%s\t%s\n", dev, idx, y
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
    exp_kind[$1] = $2
    exp_dev[$1] = $3
    exp_idx[$1] = $4
    exp_id[$1] = $5
    order[++total] = $1
    if ($2 == "summary") nsum++; else m++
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
    c++
    if (!(label in exp_kind)) {
      fail("libretro-descriptors-label", "label \"" label "\" names no mapped row and no summary")
      next
    }
    if (port != "0" && port != "1") {
      fail("libretro-descriptors-port", "\"" label "\" port " port ", only ports 0 and 1 are read")
      next
    }
    if (seen[port, label]++) {
      fail("libretro-descriptors-count", "\"" label "\" is carried twice on port " port)
      next
    }
    if (exp_kind[label] == "analog" && summary_seen[port]) {
      fail("libretro-descriptors-order", "\"" label "\" follows a left-stick summary on port " port)
      next
    }
    if (exp_kind[label] == "summary") summary_seen[port] = 1
    if (dev + 0 != exp_dev[label] + 0 || idx + 0 != exp_idx[label] + 0 || id + 0 != exp_id[label] + 0) {
      fail("libretro-descriptors-id", "\"" label "\" port " port " device/index/id " dev "/" idx "/" id \
        ", expected " exp_dev[label] "/" exp_idx[label] "/" exp_id[label])
      next
    }
    if (exp_kind[label] == "summary") summaries++; else matched++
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
    if (nfail == 0) {
      printf "-- libretro-descriptors n=%d/%d ports=2 summaries=%d\n", matched / 2, m, summaries
      exit 0
    }
    exit 1
  }
' "$tmp/expected" "$probe"; then
  rc=1
fi
exit "$rc"
