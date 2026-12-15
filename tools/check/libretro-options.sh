#!/bin/sh
# SPDX-License-Identifier: MIT
# The core-option check (plan 75-02, CTL-01, CTL-03, D-122). Not a gate step: called by the runner-process case
# runner-process.libretro.options and by its three-limb stand-in runner-process.judge.libretro-options.
# Usage: sh libretro-options.sh words <probe-output> <pin> <input-bits>
#        sh libretro-options.sh card <pin> <file>...   (plan 75-04, CTL-05)
#   <probe-output> the output of ivs_libretro_probe --mode options
#   <pin>          data/expected/libretro-options.ids
#   <input-bits>   data/expected/input-bits.ids
#   Any other argument list is a usage error (exit 2).
#
# WHAT IT CHECKS. Every expected word comes from the pin's expect column and the pinned bit positions; nothing
# here or in the probe derives one from the module.
#   a missing or non-regular input, a pin with no key, case,
#     label or visible row, or an expect name with no pinned bit -> libretro-options-inventory-missing
#   declared variables differ from the pin's `key` rows, in
#     either direction or in order                             -> libretro-options-vocabulary
#   a case's controller word differs, is absent, or has no
#     pinned case                                              -> libretro-options-word
#   a descriptor label differs or is absent                    -> libretro-options-label
#   under a `visible` row, a control of the input bits is no
#     whole segment (split at ", SELECT: ") of any label on
#     port 0, or on port 1                                     -> libretro-options-visible
#   a case whose value is outside its key's list does not have
#     exactly one WARN line of at most 128 bytes naming the
#     key, or any other case has an option log line            -> libretro-options-refusal
#   SET_VARIABLES, GET_VARIABLE or GET_VARIABLE_UPDATE unused  -> libretro-options-calls
# Stat before open: a non-regular file is refused by name and never opened.
# Pass: -- libretro-options keys=<k> cases=<n>/<n> unknown-refused=<u> visible=<sets>, every count read from the pin.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing input.
# MODE card: the controls card. Each <file> carries, for each pin `key` row, at least one line that reads (leading
#   blanks aside) `<key>: <v1|v2|...> (default <v1>)`, and no other line starting `<key>:`. The values and the
#   default are the pin's. A miss is libretro-card-option: <file> <key>; a pin with no key row is
#   libretro-options-inventory-missing.
# Pass: -- libretro-card files=<f> keys=<k>.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-options.sh words <probe-output> <pin> <input-bits> | card <pin> <file>...\n' >&2
  exit 2
}
if [ "${1:-}" = card ]; then
  [ "$#" -ge 3 ] || usage
  shift
  for _f in "$@"; do
    if [ ! -f "$_f" ]; then
      printf -- '-- FAIL libretro-options-inventory-missing: %s (not a regular file)\n' "$_f"
      exit 2
    fi
  done
  pin=$1
  shift
  keys=$(awk '$1 == "key" && NF == 3' "$pin" | grep -c .)
  if [ "$keys" -eq 0 ]; then
    printf -- '-- FAIL libretro-options-inventory-missing: the pin has no key row\n'
    exit 2
  fi
  rc=0
  for _f in "$@"; do
    awk -v name="$_f" '
      FILENAME == ARGV[1] {
        if ($1 == "key" && NF == 3) {
          nk++; key[nk] = $2
          first = $3; sub(/[|].*$/, "", first)
          want[nk] = $2 ": " $3 " (default " first ")"
        }
        next
      }
      {
        line = $0; sub(/^[ \t]+/, "", line)
        for (i = 1; i <= nk; i++) {
          if (index(line, key[i] ":") == 1) {
            if (line == want[i]) good[i]++
            else wrong[i] = line
          }
        }
      }
      END {
        for (i = 1; i <= nk; i++) {
          if (!good[i] || (i in wrong)) {
            printf "-- FAIL libretro-card-option: %s %s (want \"%s\")\n", name, key[i], want[i]
            rc = 1
          }
        }
        exit rc
      }
    ' "$pin" "$_f" || rc=1
  done
  [ "$rc" -eq 0 ] || exit 1
  printf -- '-- libretro-card files=%d keys=%d\n' "$#" "$keys"
  exit 0
fi
[ "$#" -eq 4 ] || usage
[ "$1" = words ] || usage
out=$2
pin=$3
bits=$4
for _f in "$out" "$pin" "$bits"; do
  if [ ! -f "$_f" ]; then
    printf -- '-- FAIL libretro-options-inventory-missing: %s (not a regular file)\n' "$_f"
    exit 2
  fi
done

# The three files are told apart by position: the bits, then the pin, then the probe output.
awk '
  function bad(token, text) { printf "-- FAIL libretro-options-%s: %s\n", token, text; rc = 1 }
  FNR == 1 { file++ }
  file == 1 {
    if ($0 !~ /^#/ && NF == 2) {
      name = $1; sub(/^IVS_CTRL_/, "", name); bit[name] = $2
      gsub(/_/, " ", name); nctl++; control[nctl] = name
    }
    next
  }
  file == 2 {
    if ($0 ~ /^#/ || NF == 0) next
    if ($1 == "key" && NF == 3) {
      nk++; kname[nk] = $2; kvals[nk] = $3; vocab[$2] = "|" $3 "|"
    } else if ($1 == "case" && NF == 5) {
      nc++; cid[nc] = $2; copt[nc] = $3; cexp[nc] = $5; pinned[$2] = 1
    } else if ($1 == "label" && NF == 4) {
      nl++; lkey[nl] = "options=" $2 " button=" $3; ltext = $4; gsub(/_/, " ", ltext); lwant[nl] = ltext
    } else if ($1 == "visible" && NF == 3) {
      nv++; vset[nv] = $2
    } else {
      bad("inventory-missing", "a pin row outside the grammar: " $0); missing = 1
    }
    next
  }
  $1 == "--" && $2 == "libretro-option-decl" {
    nd++; dname[nd] = $3; sub(/^key=/, "", dname[nd]); dvals[nd] = $4; sub(/^values=/, "", dvals[nd])
  }
  $1 == "--" && $2 == "libretro-option-case" {
    id = $3; sub(/^id=/, "", id); w = $4; sub(/^word=/, "", w); words[id] = w; seen[id]++
    if (!(id in pinned)) bad("word", "id=" id " is not a case of the pin")
  }
  $1 == "--" && $2 == "libretro-option-label" {
    text = $0; sub(/^.* label=/, "", text); labels[$3 " " $4] = text
  }
  $1 == "--" && $2 == "libretro-option-desc" {
    set_id = $3; sub(/^set=/, "", set_id); port = $4; sub(/^port=/, "", port)
    text = $0; sub(/^.* label=/, "", text)
    n = split(text, segments, ", SELECT: ")
    for (j = 1; j <= n; j++) shown[set_id " " port " " segments[j]] = 1
  }
  $1 == "--" && $2 == "libretro-option-log" {
    id = $3; sub(/^id=/, "", id); level = $4; sub(/^level=/, "", level); size = $5; sub(/^bytes=/, "", size)
    text = $0; sub(/^.* line=/, "", text)
    logs[id]++; llevel[id] = level; lsize[id] = size; ltextof[id] = text
    if (!(id in pinned)) bad("refusal", "an option log line outside every case (id=" id "): " text)
  }
  $1 == "--" && $2 == "libretro-option-calls" {
    set = $3; sub(/^set=/, "", set); get = $4; sub(/^get=/, "", get); upd = $5; sub(/^update=/, "", upd)
  }
  END {
    if (nk == 0 || nc == 0 || nl == 0 || nv == 0) { bad("inventory-missing", "the pin lacks a key, case, label or visible row"); exit 2 }
    for (i = 1; i <= (nk > nd ? nk : nd); i++) {
      want = i <= nk ? kname[i] " " kvals[i] : "(none)"
      got = i <= nd ? dname[i] " " dvals[i] : "(none)"
      if (want != got) bad("vocabulary", "variable " i ": the pin names \"" want "\", the module declared \"" got "\"")
    }
    if (set + 0 < 1 || get + 0 < 1 || upd + 0 < 1) {
      bad("calls", "set=" set + 0 " get=" get + 0 " update=" upd + 0 ", each must be at least 1")
    }
    matched = 0
    refused = 0
    for (i = 1; i <= nc; i++) {
      id = cid[i]
      value = 0
      if (cexp[i] != "-") {
        n = split(cexp[i], names, "+")
        for (j = 1; j <= n; j++) {
          if (!(names[j] in bit)) { bad("inventory-missing", "no pinned bit for " names[j]); missing = 1 }
          else value += 2 ^ bit[names[j]]
        }
      }
      want = sprintf("%08x", value)
      if (seen[id] != 1) bad("word", "id=" id " has " seen[id] + 0 " words, one is required")
      else if (words[id] != want) bad("word", "id=" id " word=" words[id] " want=" want)
      else matched++
      # A value outside its key list must be named once; every other case must be silent.
      outside = ""
      opts = copt[i]
      sub(/^load:/, "", opts)
      if (opts != "-" && opts != "null") {
        n = split(opts, pairs, ",")
        for (j = 1; j <= n; j++) {
          split(pairs[j], kv, "=")
          if (index(vocab[kv[1]], "|" kv[2] "|") == 0) outside = kv[1]
        }
      }
      if (outside == "") {
        if (logs[id] + 0 != 0) bad("refusal", "id=" id " has a known value and logged: " ltextof[id])
      } else if (logs[id] != 1 || llevel[id] != 2 || lsize[id] + 0 > 128 || index(ltextof[id], outside) == 0) {
        bad("refusal", "id=" id " requires one WARN line of at most 128 bytes naming " outside ", saw " logs[id] + 0 \
            " (level=" llevel[id] " bytes=" lsize[id] ")")
      } else {
        refused++
      }
    }
    for (i = 1; i <= nl; i++) {
      if (!(lkey[i] in labels)) bad("label", lkey[i] " has no label")
      else if (labels[lkey[i]] != lwant[i]) bad("label", lkey[i] " label=\"" labels[lkey[i]] "\" want=\"" lwant[i] "\"")
    }
    for (i = 1; i <= nv; i++) {
      for (port = 0; port <= 1; port++) {
        for (j = 1; j <= nctl; j++) {
          if (!((vset[i] " " port " " control[j]) in shown)) bad("visible", "set=" vset[i] " port=" port " " control[j])
        }
      }
    }
    if (rc == 0) printf "-- libretro-options keys=%d cases=%d/%d unknown-refused=%d visible=%d\n", nk, matched, nc, refused, nv
    exit (missing ? 2 : rc)
  }
' "$bits" "$pin" "$out"
