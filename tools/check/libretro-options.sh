#!/bin/sh
# SPDX-License-Identifier: MIT
# The core-option check (plan 75-02, CTL-01, CTL-03, D-122). Not a gate step: called by the runner-process case
# runner-process.libretro.options and by its three-limb stand-in runner-process.judge.libretro-options.
# Usage: sh libretro-options.sh words <probe-output> <pin> <input-bits> <labels>
#        sh libretro-options.sh card <pin> <input-pin> <labels-pin> <positions-pin> <file>...  (plan 101-05, CTL-03)
#   <probe-output> the output of ivs_libretro_probe --mode options
#   <pin>          data/expected/libretro-options.ids
#   <input-pin>    data/expected/libretro-input.ids (card mode)
#   <labels-pin>   data/expected/libretro-labels.ids (card mode): the control each position gives
#   <positions-pin> data/expected/libretro-positions.ids (card mode): the position phrase of each joypad id
#   <input-bits>   data/expected/input-bits.ids
#   <labels>       data/expected/libretro-labels.ids (plan 101-01, CTL-02): the descriptor label of each
#                  `visible` control is this pin's row, never the control name the module might print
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
# MODE card (plan 101-05, CTL-03): the controls card. Each <file> is held to the four pins.
#   Option lines: for each pin `key` row, at least one line that reads (leading blanks aside)
#   `<key>: <v1|v2|...> (default <v1>)`, and no other line starting `<key>:`. A miss is
#   libretro-card-option: <file> <key>.
#   Keypad-first table: for each of the fifteen mapped joypad ids the input pin names, the positions pin's
#   phrase and the labels pin's word; then the DOWN position with `nothing`, the left-stick disc list and
#   `Right stick nothing`. A row no pin gives, and a pin row the table lacks, is libretro-card-table.
#   D-pad-first table: the D-pad direction list and count, the left-stick sentence, the eleven button rows as
#   `position plain [layer]` (the layer only when the labels pin gives a different word for the SELECT-held
#   control), and the SELECT row. A miss is libretro-card-table.
#   Actions: for every labels-pin row of class action or start, the label and the position of the joypad
#   button whose `dpad-<button>` case expects that control, plus the pin's SELECT label with `hold SELECT`.
#   A miss is libretro-card-actions.
#   A line in a scheme table that begins with a bare joypad id is libretro-card-position, never skipped.
#   Sentences: the D-pad-over-stick and ENTER-under-D-pad-first lines are required while the pin's `case`
#   rows still say so; `START sends ENTER.` and `Hold SELECT for the keypad layer.` while `dpad-start` is
#   KEY_ENTER and `dpad-select` is `-`; the chord line while dpad-select-b is KEY_1, dpad-select-x is KEY_2
#   and dpad-start is KEY_ENTER. The Controls-screen restore sentence, the `.opt` sentence and the saved-option
#   notice are required always. A miss is libretro-card-sentence, libretro-card-restore or libretro-card-notice.
#   A pin with no key row, or no input row, is libretro-options-inventory-missing.
# Pass: -- libretro-card files=<f> keys=<k> rows=<r> actions=<a> [start=chord], `start=chord` only while the pin
# gives the chord.
LC_ALL=C; export LC_ALL
usage() {
  printf 'usage: sh libretro-options.sh words <probe-output> <pin> <input-bits> <labels> | card <pin> <input-pin> <labels-pin> <positions-pin> <file>...\n' >&2
  exit 2
}
if [ "${1:-}" = card ]; then
  [ "$#" -ge 6 ] || usage
  shift
  pin=$1
  inpin=$2
  labpin=$3
  pospin=$4
  shift 4
  for _f in "$pin" "$inpin" "$labpin" "$pospin" "$@"; do
    if [ ! -f "$_f" ]; then
      printf -- '-- FAIL libretro-options-inventory-missing: %s (not a regular file)\n' "$_f"
      exit 2
    fi
  done
  keys=$(awk '$1 == "key" && NF == 3' "$pin" | grep -c .)
  if [ "$keys" -eq 0 ]; then
    printf -- '-- FAIL libretro-options-inventory-missing: the pin has no key row\n'
    exit 2
  fi
  if ! awk '$1 ~ /^IVS_CTRL_/ && $3 == "mapped"' "$inpin" | grep -q .; then
    printf -- '-- FAIL libretro-options-inventory-missing: the input pin has no mapped row\n'
    exit 2
  fi
  # The chord sentence is required, and its token printed, only while the pin still gives the chord.
  chord_ok=0
  if awk '
    $1 == "case" && $2 == "dpad-select-b" && $5 == "KEY_1" { a = 1 }
    $1 == "case" && $2 == "dpad-select-x" && $5 == "KEY_2" { b = 1 }
    $1 == "case" && $2 == "dpad-start" && $5 == "KEY_ENTER" { c = 1 }
    END { exit !(a && b && c) }
  ' "$pin"; then chord_ok=1; fi
  rc=0
  rows=0
  actions=0
  for _f in "$@"; do
    _r=$(awk -v name="$_f" '
      function norm(x) { gsub(/[ \t]+/, " ", x); sub(/^ /, "", x); sub(/ $/, "", x); return x }
      function tbad(detail) { printf "-- FAIL libretro-card-table: %s %s\n", name, detail; rc = 1 }
      function abad(detail) { printf "-- FAIL libretro-card-actions: %s %s\n", name, detail; rc = 1 }
      function sbad(detail) { printf "-- FAIL libretro-card-sentence: %s %s\n", name, detail; rc = 1 }
      function rbad(detail) { printf "-- FAIL libretro-card-restore: %s %s\n", name, detail; rc = 1 }
      function nbad(detail) { printf "-- FAIL libretro-card-notice: %s %s\n", name, detail; rc = 1 }
      FNR == 1 { fi++ }
      fi == 1 {
        if ($1 == "key" && NF == 3) {
          nk++; key[nk] = $2
          first = $3; sub(/[|].*$/, "", first)
          want[nk] = $2 ": " $3 " (default " first ")"
        } else if ($1 == "case" && NF == 5) {
          cexp[$2] = $5
          if ($2 ~ /^dpad-(n|ne|e|se|s|sw|w|nw)$/) { nd8++; d8[nd8] = $5; sub(/^DISC_/, "", d8[nd8]) }
        } else if ($1 == "label" && NF == 4 && $3 == "SELECT") {
          sel = $4; gsub(/_/, " ", sel); select_label = sel
        }
        next
      }
      fi == 2 {
        if ($1 ~ /^IVS_CTRL_/ && $3 == "mapped") {
          ctl = substr($1, 10)
          if ($2 ~ /^joypad:0:/) { jn = substr($2, 10); defl[jn] = ctl }
          else if ($2 ~ /^analog:0:left:/) { nd16++; d16[nd16] = ctl; sub(/^DISC_/, "", d16[nd16]) }
          else if ($2 ~ /^analog:0:right/) right = 1
        }
        next
      }
      fi == 3 {
        if ($0 ~ /^#/ || NF == 0) next
        nl++
        lctrl[nl] = substr($1, 10)
        ltok = $2; gsub(/_/, " ", ltok); llabel[nl] = ltok
        lclass[nl] = $3
        label_of[$1] = ltok
        next
      }
      fi == 4 {
        if ($0 ~ /^#/ || NF == 0) next
        ptok = $2; gsub(/_/, " ", ptok); pos_of[$1] = ptok
        next
      }
      fi == 5 && FNR == 1 {
        n1 = split("B Y A X L R L2 R2 L3 R3 SELECT START UP LEFT RIGHT", jl, " ")
        for (i = 1; i <= n1; i++) {
          j = jl[i]
          if (!(j in defl)) { tbad("the input pin has no row for joypad " j); continue }
          if (!(j in pos_of)) { tbad("the positions pin has no row for joypad " j); continue }
          if (!(("IVS_CTRL_" defl[j]) in label_of)) { tbad("the labels pin has no row for " defl[j]); continue }
          w1[pos_of[j] " " label_of["IVS_CTRL_" defl[j]]] = 1
        }
        if (cexp["dpad-off-down"] == "-" && ("DOWN" in pos_of)) w1[pos_of["DOWN"] " nothing"] = 1
        else tbad("the pin gives D-pad DOWN a control under the keypad-first scheme, or the positions pin has no DOWN row")
        list16 = ""
        for (i = 1; i <= nd16; i++) list16 = list16 (i > 1 ? " " : "") d16[i]
        w1["Left stick the " nd16 " disc directions: " list16] = 1
        if (!right) w1["Right stick nothing"] = 1
        list8 = ""
        for (i = 1; i <= nd8; i++) list8 = list8 (i > 1 ? " " : "") d8[i]
        w2["D-pad " nd8 " disc directions: " list8] = 1
        w2["Left stick the " nd16 " disc directions, while the D-pad is neutral"] = 1
        n2 = split("B Y A X L R L2 R2 L3 R3 START", bl, " ")
        for (i = 1; i <= n2; i++) {
          b = bl[i]; lb = tolower(b)
          if (!(("dpad-" lb) in cexp)) { tbad("the pin has no case dpad-" lb); continue }
          if (!(b in pos_of)) { tbad("the positions pin has no row for joypad " b); continue }
          plain_ctl = cexp["dpad-" lb]
          if (!(("IVS_CTRL_" plain_ctl) in label_of)) { tbad("the labels pin has no row for " plain_ctl); continue }
          plain = label_of["IVS_CTRL_" plain_ctl]
          if (("dpad-select-" lb) in cexp) layer_ctl = cexp["dpad-select-" lb]; else layer_ctl = plain_ctl
          if (!(("IVS_CTRL_" layer_ctl) in label_of)) { tbad("the labels pin has no row for " layer_ctl); continue }
          layer = label_of["IVS_CTRL_" layer_ctl]
          row = pos_of[b] " " plain
          if (layer != plain) row = row " " layer
          w2[row] = 1
        }
        if (cexp["dpad-select"] == "-" && ("SELECT" in pos_of)) w2[pos_of["SELECT"] " the keypad layer while held, no control of its own"] = 1
        else tbad("the pin gives SELECT alone a control under D-pad-first, or the positions pin has no SELECT row")
        for (i = 1; i <= nl; i++) {
          if (lclass[i] != "action" && lclass[i] != "start") continue
          found = ""
          for (k = 1; k <= n2; k++) {
            bb = bl[k]; lb2 = tolower(bb)
            if (("dpad-" lb2) in cexp && cexp["dpad-" lb2] == lctrl[i]) { found = bb; break }
          }
          if (found == "") { tbad("no dpad case expects " lctrl[i]); continue }
          if (!(found in pos_of)) { tbad("the positions pin has no row for joypad " found); continue }
          w3[llabel[i] " " pos_of[found]] = 1
        }
        if (select_label != "") w3[select_label " hold SELECT"] = 1
        else tbad("the pin has no SELECT label row")
        s_over = (cexp["dpad-up-down"] == "-" && cexp["dpad-left-right"] == "-" && cexp["dpad-over-stick"] == "DISC_N")
        s_enter = (cexp["start-key1-b"] == "KEY_ENTER" && cexp["dpad-key1-select-b"] == "KEY_ENTER")
        s_chord = (cexp["dpad-select-b"] == "KEY_1" && cexp["dpad-select-x"] == "KEY_2" && cexp["dpad-start"] == "KEY_ENTER")
        s_start = (cexp["dpad-start"] == "KEY_ENTER")
        s_layer = (cexp["dpad-select"] == "-")
        if (!s_over) sbad("the pin no longer gives the D-pad-over-stick sentence")
        if (!s_enter) sbad("the pin no longer gives the ENTER-under-D-pad-first sentence")
        sentence_over = "A non-neutral D-pad replaces the stick'"'"'s disc, and opposite D-pad directions cancel."
        sentence_enter = "Under D-pad-first, ENTER moves to SELECT plus that key'"'"'s button."
        sentence_chord = "Hold SELECT and the south face button for one player, or SELECT and the north face button for two, then press START."
        sentence_start = "START sends ENTER."
        sentence_layer = "Hold SELECT for the keypad layer."
        sentence_restore = "The frontend'"'"'s Controls screen maps a physical button to each position; its restore-default action returns the bindings to this card."
        sentence_opt = "A per-content .opt replaces the global option values for that content; deleting config/ivs/<content stem>.opt restores them."
        sentence_notice = "A saved ivs_dpad_first=disabled option is reported in the frontend'"'"'s log."
        next
      }
      fi == 5 && FNR > 1 {
        line = $0; sub(/^[ \t]+/, "", line)
        for (i = 1; i <= nk; i++) {
          if (index(line, key[i] ":") == 1) {
            if (line == want[i]) good[i]++
            else wrong[i] = line
          }
        }
        t = norm($0); sub(/^#+ /, "", t)
        if (t == "") next
        if (t ~ /^Keypad-first scheme/) { sect = 1; next }
        if (t ~ /^D-pad-first scheme/) { sect = 2; next }
        if (t ~ /^Actions/) { sect = 3; next }
        if (t ~ /^(Options|Two controllers|Notes|Remaps|Quick start|Controls)/) { sect = 0; next }
        if (t == sentence_over) seen_over++
        if (t == sentence_enter) seen_enter++
        if (t == sentence_chord) seen_chord++
        if (t == sentence_start) seen_start++
        if (t == sentence_layer) seen_layer++
        if (t == sentence_restore) seen_restore++
        if (t == sentence_opt) seen_opt++
        if (t == sentence_notice) seen_notice++
        if (t ~ /^```/) next
        if (t ~ /^RetroPad /) next
        if (sect == 0) next
        if (t == sentence_over || t == sentence_enter) next
        if ((sect == 1 || sect == 2) && t ~ /^(B|Y|A|X|L|R|L2|R2|L3|R3|SELECT|START|UP|DOWN|LEFT|RIGHT) /) {
          printf "-- FAIL libretro-card-position: %s \"%s\"\n", name, t; rc = 1
          next
        }
        if (sect == 1) { if (t in w1) got1[t]++; else tbad("keypad-first row not in the pins: \"" t "\"") }
        else if (sect == 2) { if (t in w2) got2[t]++; else tbad("D-pad-first row not in the pins: \"" t "\"") }
        else if (sect == 3) { if (t in w3) got3[t]++; else abad("Actions row not in the pins: \"" t "\"") }
      }
      END {
        for (i = 1; i <= nk; i++) {
          if (!good[i] || (i in wrong)) {
            printf "-- FAIL libretro-card-option: %s %s (want \"%s\")\n", name, key[i], want[i]
            rc = 1
          }
        }
        nrows = 0
        for (t in w1) { nrows++; if (got1[t] != 1) tbad("keypad-first row missing or repeated: \"" t "\"") }
        for (t in w2) { nrows++; if (got2[t] != 1) tbad("D-pad-first row missing or repeated: \"" t "\"") }
        nactions = 0
        for (t in w3) { nactions++; if (got3[t] != 1) abad("Actions row missing or repeated: \"" t "\"") }
        if (s_over && seen_over < 1) sbad("missing sentence: " sentence_over)
        if (s_enter && seen_enter < 1) sbad("missing sentence: " sentence_enter)
        if (s_chord && seen_chord < 1) sbad("missing sentence: " sentence_chord)
        if (s_start && seen_start < 1) sbad("missing sentence: " sentence_start)
        if (s_layer && seen_layer < 1) sbad("missing sentence: " sentence_layer)
        if (seen_restore < 1) rbad("missing sentence: " sentence_restore)
        if (seen_opt < 1) rbad("missing sentence: " sentence_opt)
        if (seen_notice < 1) nbad("missing sentence: " sentence_notice)
        print "ROWS " nrows
        print "ACTIONS " nactions
        exit rc
      }
    ' "$pin" "$inpin" "$labpin" "$pospin" "$_f") || rc=1
    printf '%s\n' "$_r" | grep -v '^ROWS ' | grep -v '^ACTIONS ' || :
    rows=$(printf '%s\n' "$_r" | sed -n 's/^ROWS \([0-9]*\)$/\1/p' | head -n 1)
    actions=$(printf '%s\n' "$_r" | sed -n 's/^ACTIONS \([0-9]*\)$/\1/p' | head -n 1)
  done
  [ "$rc" -eq 0 ] || exit 1
  if [ "$chord_ok" -eq 1 ]; then
    printf -- '-- libretro-card files=%d keys=%d rows=%d actions=%d start=chord\n' "$#" "$keys" "${rows:-0}" "${actions:-0}"
  else
    printf -- '-- libretro-card files=%d keys=%d rows=%d actions=%d\n' "$#" "$keys" "${rows:-0}" "${actions:-0}"
  fi
  exit 0
fi
[ "$#" -eq 5 ] || usage
[ "$1" = words ] || usage
out=$2
pin=$3
bits=$4
labels=$5
for _f in "$out" "$pin" "$bits" "$labels"; do
  if [ ! -f "$_f" ]; then
    printf -- '-- FAIL libretro-options-inventory-missing: %s (not a regular file)\n' "$_f"
    exit 2
  fi
done

# The four files are told apart by position: the bits, then the pin, then the labels, then the probe output.
awk '
  function bad(token, text) { printf "-- FAIL libretro-options-%s: %s\n", token, text; rc = 1 }
  # The options column is a comma-joined list; a token match is exact, so `ivs_dpad_first=disabled` is found
  # only as a whole pair and `ivs_dpad_first=enabled` is not mistaken for it.
  function has_token(opts, tok,   n, pairs, j) {
    n = split(opts, pairs, ",")
    for (j = 1; j <= n; j++) if (pairs[j] == tok) return 1
    return 0
  }
  function has_prefix(opts, pre,   n, pairs, j) {
    n = split(opts, pairs, ",")
    for (j = 1; j <= n; j++) if (index(pairs[j], pre) == 1) return 1
    return 0
  }
  FNR == 1 { file++ }
  file == 1 {
    if ($0 !~ /^#/ && NF == 2) {
      name = $1; sub(/^IVS_CTRL_/, "", name); bit[name] = $2
      nctl++; rawname[nctl] = $1
      gsub(/_/, " ", name); control[nctl] = name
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
      lopt[nl] = $2
    } else if ($1 == "visible" && NF == 3) {
      nv++; vset[nv] = $2; vopt[nv] = $3
    } else {
      bad("inventory-missing", "a pin row outside the grammar: " $0); missing = 1
    }
    next
  }
  file == 3 {
    # The labels pin, keyed by the raw IVS_CTRL_* name so the visible loop reads the pin row, not the
    # module own spelling. A control with no row is caught by the visible loop below.
    if ($0 ~ /^#/ || NF == 0) next
    ltok = $2; gsub(/_/, " ", ltok); label_of[$1] = ltok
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
    logs[id]++
    if (level == 2) { warn[id]++; wlevel[id] = level; wsize[id] = size; wtext[id] = text }
    else if (level == 1) { info[id]++; ilevel[id] = level }
    llevel[id] = level; lsize[id] = size; ltextof[id] = text
    if (!(id in pinned) && id != "label" && id != "visible") bad("refusal", "an option log line outside every case (id=" id "): " text)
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
      if (seen[id] != 1) {
        bad("word", "id=" id " has " seen[id] + 0 " words, one is required")
      } else if (words[id] != want) {
        # A no-option D-pad case is the must-fail stand-in target: under an answered `disabled` it measures
        # the keypad-first scheme, so it is refused by a BARE token, not the libretro-options- one.
        if (id ~ /^default-dpad-/) {
          printf "-- FAIL dpad-default-disabled: id=%s word=%s want=%s\n", id, words[id], want
          rc = 1
        } else {
          bad("word", "id=" id " word=" words[id] " want=" want)
        }
      } else {
        matched++
      }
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
        if (warn[id] + 0 != 0) bad("refusal", "id=" id " has a known value and logged: " wtext[id])
      } else if (warn[id] != 1 || wlevel[id] != 2 || wsize[id] + 0 > 128 || index(wtext[id], outside) == 0) {
        bad("refusal", "id=" id " requires one WARN line of at most 128 bytes naming " outside ", saw " warn[id] + 0 \
            " (level=" wlevel[id] " bytes=" wsize[id] ")")
      } else {
        refused++
      }
    }
    # The saved-option notice. The core cannot see provenance, so the one observable is an INFO line when the
    # module observes an answered `disabled`: a case whose options column says `ivs_dpad_first=disabled` must
    # have exactly one INFO line at level 1; an explicitly enabled value must have none; a case that omits the
    # key may have zero (the default) or one (a stand-in answering `disabled`). A wrong count is a refusal.
    noticed = 0
    for (i = 1; i <= nc; i++) {
      id = cid[i]
      opts = copt[i]; sub(/^load:/, "", opts)
      if (has_token(opts, "ivs_dpad_first=disabled")) {
        if (info[id] + 0 != 1 || ilevel[id] != 1) {
          bad("refusal", "id=" id " answers ivs_dpad_first=disabled and requires exactly one INFO line at level 1, saw " \
              info[id] + 0 " (level=" ilevel[id] ")")
        } else {
          noticed++
        }
      } else if (has_prefix(opts, "ivs_dpad_first=")) {
        if (info[id] + 0 != 0) bad("refusal", "id=" id " answers an enabled ivs_dpad_first and must log no INFO line, saw " info[id] + 0)
      } else if (info[id] + 0 > 1 || (info[id] + 0 == 1 && ilevel[id] != 1)) {
        bad("refusal", "id=" id " omits ivs_dpad_first and may log at most one INFO line at level 1, saw " info[id] + 0)
      }
    }
    # A `label` or `visible` pseudo-id answers every one of its rows under the same id, so the count of
    # disabled rows in the pin is the expected INFO count for that pseudo-id.
    _ldis = 0
    for (i = 1; i <= nl; i++) {
      o = lopt[i]; sub(/^load:/, "", o)
      if (has_token(o, "ivs_dpad_first=disabled")) _ldis++
    }
    if (info["label"] + 0 != _ldis) {
      bad("refusal", "the label pseudo-id answers ivs_dpad_first=disabled " _ldis " time(s) and logged " info["label"] + 0 " INFO line(s)")
    } else if (_ldis > 0) {
      noticed++
    }
    _vdis = 0
    for (i = 1; i <= nv; i++) {
      o = vopt[i]; sub(/^load:/, "", o)
      if (has_token(o, "ivs_dpad_first=disabled")) _vdis++
    }
    if (info["visible"] + 0 != _vdis) {
      bad("refusal", "the visible pseudo-id answers ivs_dpad_first=disabled " _vdis " time(s) and logged " info["visible"] + 0 " INFO line(s)")
    } else if (_vdis > 0) {
      noticed++
    }
    if (noticed == 0) bad("refusal", "no case answers ivs_dpad_first=disabled, so saved-option=noticed would be vacuous")
    for (i = 1; i <= nl; i++) {
      if (!(lkey[i] in labels)) bad("label", lkey[i] " has no label")
      else if (labels[lkey[i]] != lwant[i]) bad("label", lkey[i] " label=\"" labels[lkey[i]] "\" want=\"" lwant[i] "\"")
    }
    for (i = 1; i <= nv; i++) {
      for (port = 0; port <= 1; port++) {
        for (j = 1; j <= nctl; j++) {
          if (!(rawname[j] in label_of)) { bad("inventory-missing", "no labels row for " rawname[j]); missing = 1; continue }
          if (!((vset[i] " " port " " label_of[rawname[j]]) in shown)) bad("visible", "set=" vset[i] " port=" port " " label_of[rawname[j]])
        }
      }
    }
    if (rc == 0) printf "-- libretro-options keys=%d cases=%d/%d unknown-refused=%d visible=%d saved-option=noticed\n", nk, matched, nc, refused, nv
    exit (missing ? 2 : rc)
  }
' "$bits" "$pin" "$labels" "$out"
