#!/bin/sh
# SPDX-License-Identifier: MIT
# The input-descriptor comparison (plan 65-03, DESC-03). Not a gate step: called by the runner-process case
# runner-process.libretro.descriptors, by its must-fail judge runner-process.judge.libretro-descriptors and by
# a plan's own verify, exactly as tools/check/libretro-info.sh is.
# Usage: sh libretro-descriptors.sh <probe-output> <pin> <header>
#   <probe-output> the probe's `--mode descriptors` output
#   <pin>          data/expected/libretro-input.ids (the mapped rows the descriptors are generated from)
#   <header>       host/libretro/ivs_libretro.h (the numeric device/index/id constants)
#   Not three arguments is a usage error (exit 2).
#
# A DESCRIPTOR'S LABEL IS ITS CONTROL NAME with `IVS_CTRL_` stripped and `_` replaced by a space. The rule is
# stated in data/expected/libretro-input.ids's header, implemented once in host/CMakeLists.txt's generator and
# once here; this is the second copy, and the two must agree or every label is refused by name.
#
# EVERY NUMBER IS READ FROM THE HEADER. A joypad row expects IVS_RETRO_DEVICE_JOYPAD, index 0 and
# IVS_RETRO_DEVICE_ID_JOYPAD_<BUTTON>; an analog row expects IVS_RETRO_DEVICE_ANALOG, the LEFT axis index and
# IVS_RETRO_DEVICE_ID_ANALOG_X (the pair's first axis). No button number is typed here.
#
# WHAT IT CHECKS:
#   no `-- libretro-descriptors n=` line                -> libretro-descriptors-count
#   declared n, printed lines and pin rows disagree     -> libretro-descriptors-count
#   a mapped row with no descriptor                     -> libretro-descriptors-count
#   a descriptor label no mapped row derives            -> libretro-descriptors-label
#   a descriptor port that disagrees with its row       -> libretro-descriptors-port
#   a descriptor device/index/id that disagrees with its row,
#     including an id the pin does not carry            -> libretro-descriptors-id
#   a missing or non-regular <probe-output>, <pin>, <header>,
#     a pin with no mapped row, or a header missing a
#     constant the mapped rows use                      -> libretro-descriptors-inventory-missing
# Stat before open (W21): a non-regular file at any of the three paths is refused by name and never opened.
# Pass: -- libretro-descriptors n=<n>/<m>, where <m> is the pin's own mapped-row count, read here and never
#   quoted from a plan or a SUMMARY, and <n> is the number of descriptors that matched.
# Exit: 0 pass, 1 a finding, 2 a usage error or an unusable input.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-descriptors.sh <probe-output> <pin> <header>\n' >&2
  exit 2
}
[ "$#" -eq 3 ] || usage
probe=$1
pin=$2
header=$3
for _p in "$probe" "$pin" "$header"; do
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
awk '/^#define[ \t]+IVS_RETRO_DEVICE/ { name = $2; val = $3; sub(/[^0-9].*/, "", val); if (val != "") print name, val }' \
  "$header" > "$tmp/defs"
if [ ! -s "$tmp/defs" ]; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s names no IVS_RETRO_DEVICE_* constant\n' "$header"
  exit 2
fi

# The expected descriptor per mapped row: label, port, device, index, id, with every number read from the header.
if ! awk '
  FNR == NR { def[$1] = $2; next }
  {
    label = $1
    sub(/^IVS_CTRL_/, "", label)
    gsub(/_/, " ", label)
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
    printf "%s\t%s\t%s\t%s\t%s\n", label, parts[2], dev, idx, id
  }
' "$tmp/defs" "$tmp/pin.mapped" > "$tmp/expected"; then
  printf -- '-- FAIL libretro-descriptors-inventory-missing: %s does not name every constant the mapped rows use\n' "$header"
  exit 2
fi

# One pass: the expected rows first (FNR == NR), then the probe's own output. Findings are printed as found and
# the match pair is printed only when nothing failed, so a failing run cannot also print a passing line.
if ! awk '
  BEGIN { FS = "\t" }
  function fail(t, d) { printf "-- FAIL %s: %s\n", t, d; nfail++ }
  FNR == NR {
    exp_port[$1] = $2
    exp_dev[$1] = $3
    exp_idx[$1] = $4
    exp_id[$1] = $5
    order[++m] = $1
    seen[$1] = 0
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
    if (!(label in exp_port)) {
      fail("libretro-descriptors-label", "label \"" label "\" names no mapped row")
      next
    }
    seen[label] = 1
    if (port + 0 != exp_port[label] + 0) {
      fail("libretro-descriptors-port", "\"" label "\" port " port ", the pin maps port " exp_port[label])
      next
    }
    if (dev + 0 != exp_dev[label] + 0 || idx + 0 != exp_idx[label] + 0 || id + 0 != exp_id[label] + 0) {
      fail("libretro-descriptors-id", "\"" label "\" device/index/id " dev "/" idx "/" id \
        ", the pin maps " exp_dev[label] "/" exp_idx[label] "/" exp_id[label])
      next
    }
    matched++
    next
  }
  END {
    if (!have_declared) {
      fail("libretro-descriptors-count", "no -- libretro-descriptors n= line")
    } else if ((declared + 0) != m || c != m) {
      fail("libretro-descriptors-count", "declared n=" declared ", " c " descriptor line(s), the pin maps " m " row(s)")
    }
    for (i = 1; i <= m; i++) {
      if (!seen[order[i]]) fail("libretro-descriptors-count", "mapped row \"" order[i] "\" has no descriptor")
    }
    if (nfail == 0) {
      printf "-- libretro-descriptors n=%d/%d\n", matched, m
      exit 0
    }
    exit 1
  }
' "$tmp/expected" "$probe"; then
  rc=1
fi
exit "$rc"
