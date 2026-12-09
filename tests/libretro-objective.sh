#!/bin/sh
# SPDX-License-Identifier: MIT
# Phase 58 module objective case driver (COV-01..04, 58-CONTEXT "Wrapper and exit-code fix").
#
# Runs the committed `--mode objective` probe under a per-child watchdog and judges the exact
# `-- libretro-objective` tokens. The case is LOCAL in Phase 58: it is not registered in
# data/expected/tests/runner-process.ids, not a tests/CMakeLists.txt recurring case, and carries
# no `# -- libretro-objective` suite token. Phase 59 decides placement.
#
# Positional contract:
#   libretro-objective.sh positive|controls|corrupted <module> <probe> <images-dir> <ids> \
#       <fixture-source-dir> <ivs-asm> <ivs-pack>
#   libretro-objective.sh self-control
#
# positive/controls/corrupted require IVS_OBJECTIVE_DERIVATION_COMMIT and IVS_OBJECTIVE_IDS_SHA256
# in the environment: the derivation commit must be an ancestor of HEAD and the ids file's SHA-256
# must equal the declared digest before the first child runs.
#
# Exit 0 only when the requested verdict holds; every finding is printed by name. The Phase 57
# `hung`-in-a-subshell defect is fixed here: rc, hung and wdbad are initialised in the parent and
# every variable the parent reads is assigned in the parent, never inside `$(...)` or a subshell.
set -u
LC_ALL=C
export LC_ALL

case_id=runner-process.libretro.objective
limit=15
wd_polls=500

usage() {
  printf '%s\n' \
    'usage: libretro-objective.sh positive|controls|corrupted <module> <probe> <images-dir> <ids> <fixture-source-dir> <ivs-asm> <ivs-pack>' \
    '       libretro-objective.sh self-control'
}

fail() { printf 'libretro-objective: FAIL %s: %s\n' "$1" "$2" >&2; }

abs_path() {
  case $1 in
    /*) printf '%s\n' "$1" ;;
    *) printf '%s/%s\n' "$(pwd)" "$1" ;;
  esac
}

require_file() {
  [ -f "$2" ] || { fail "$1" "not a file: $2"; return 1; }
}

require_dir() {
  [ -d "$2" ] || { fail "$1" "not a directory: $2"; return 1; }
}

tmp=$(mktemp -d "${TMPDIR:-/tmp}/libretro-objective.XXXXXX") || { fail scratch 'mktemp failed'; exit 1; }
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT INT TERM HUP
mkdir -p "$tmp/runs" || { fail scratch 'mkdir failed'; exit 1; }

whytarget=
found=0
why() { printf '%s: %s\n' "$1" "$2" >> "${whytarget:-$tmp/why}"; found=1; }

# ---- The copied runner-process watchdog ------------------------------------------------
# wd_child <pid> <mark>: sets its TERM trap, starts its sleep, creates <mark>.armed (the arming
# signal), then after $limit seconds writes <mark> BEFORE TERM. A function so it can be replaced.
wd_child() {
  _s=
  trap 'if [ -n "$_s" ]; then kill "$_s" 2> /dev/null; fi; exit 0' TERM
  sleep "$limit" &
  _s=$!
  : > "$2.armed"
  wait "$_s"
  : > "$2"
  kill -TERM "$1" 2> /dev/null
}

# wd_start <pid> <mark>: starts the watchdog and returns 0 only once it is armed (bounded poll).
wd_start() {
  _wp=$1; _wm=$2
  rm -f "$_wm" "$_wm.armed"
  ( wd_child "$_wp" "$_wm" ) > /dev/null 2>&1 < /dev/null &
  _wd=$!
  _wa=1
  _n=0
  while [ ! -e "$_wm.armed" ]; do
    if [ "$_n" -ge "$wd_polls" ] || ! kill -0 "$_wd" 2> /dev/null; then
      [ -e "$_wm.armed" ] || _wa=0
      break
    fi
    _n=$((_n + 1))
    sleep 0.01
  done
  rm -f "$_wm.armed"
  [ "$_wa" -eq 1 ]
}

# wd_stop: stops the watchdog started last (its sleep too) and waits for it.
wd_stop() {
  kill -TERM "$_wd" 2> /dev/null
  wait "$_wd" 2> /dev/null
}

# The parent-owned run state. Initialised here so `set -u` can never trip on them.
rc=0
hung=0
wdbad=0

# run_one <cwd> <name> <command...>: runs the command with stdin /dev/null, arms the watchdog,
# waits, reaps, and sets rc, wdbad and hung IN THE PARENT.
run_one() {
  _cwd=$1; _name=$2; shift 2
  case $1 in *.sh) set -- sh "$@" ;; esac
  _mark="$tmp/runs/$_name.hung"
  (cd "$_cwd" && exec "$@") > "$tmp/runs/$_name.out" 2> "$tmp/runs/$_name.err" < /dev/null &
  _pid=$!
  wdbad=0
  if ! wd_start "$_pid" "$_mark"; then
    wdbad=1
    kill -TERM "$_pid" 2> /dev/null
  fi
  wait "$_pid"
  rc=$?
  wd_stop
  hung=0
  if [ -f "$_mark" ]; then hung=1; fi
}

# run_child <name> <command...>: run_one plus the watchdog/exit findings.
run_child() {
  _rn_name=$1
  shift
  run_one "$tmp" "$_rn_name" "$@"
  if [ "$wdbad" -ne 0 ]; then
    fail "$_rn_name" 'watchdog was not armed'
    return 1
  fi
  if [ "$hung" -ne 0 ]; then
    fail "$_rn_name" 'child timed out'
    return 1
  fi
  if [ "$rc" -ne 0 ]; then
    fail "$_rn_name" "probe exit $rc"
    return 1
  fi
  return 0
}

# ---- The judge ---------------------------------------------------------------------------

# obj_field <line> <name>: the value of one `name=value` token of the objective line.
obj_field() {
  _of_line=$1
  _of_name=$2
  printf '%s\n' "$_of_line" | tr ' ' '\n' | sed -n "s/^$_of_name=//p" | head -n 1
}

objective_line() {
  grep '^-- libretro-objective ' "$1" 2> /dev/null | head -n 1
}

require_one() {
  _rone_line=$1; _rone_role=$2
  shift 2
  for _rone_name in "$@"; do
    _rone_val=$(obj_field "$_rone_line" "$_rone_name")
    if [ "$_rone_val" != 1 ]; then
      why judge-wrong-predicate "$_rone_role: $_rone_name=$_rone_val"
      return 1
    fi
  done
  return 0
}

require_zero() {
  _rzero_line=$1; _rzero_role=$2; _rzero_name=$3
  _rzero_val=$(obj_field "$_rzero_line" "$_rzero_name")
  if [ "$_rzero_val" != 0 ]; then
    why judge-wrong-predicate "$_rzero_role: $_rzero_name=$_rzero_val"
    return 1
  fi
  return 0
}

require_counts() {
  _rcnt_line=$1; _rcnt_role=$2
  for _rcnt_pair in runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0; do
    _rcnt_name=${_rcnt_pair%%=*}
    _rcnt_want=${_rcnt_pair#*=}
    _rcnt_val=$(obj_field "$_rcnt_line" "$_rcnt_name")
    if [ "$_rcnt_val" != "$_rcnt_want" ]; then
      why judge-wrong-count "$_rcnt_role: $_rcnt_name=$_rcnt_val want=$_rcnt_want"
      return 1
    fi
  done
  return 0
}

# judge_objective <role> <report>: the frozen per-role token expectations.
judge_objective() {
  _jo_role=$1; _jo_report=$2
  if [ ! -f "$_jo_report" ] || [ ! -s "$_jo_report" ]; then
    why judge-missing "$_jo_role: no report"
    return 1
  fi
  _jo_line=$(objective_line "$_jo_report")
  if [ -z "$_jo_line" ]; then
    why judge-missing "$_jo_role: no -- libretro-objective line"
    return 1
  fi
  _jo_result=$(obj_field "$_jo_line" result)
  _jo_first=$(obj_field "$_jo_line" first)
  case $_jo_role in
    positive)
      [ "$_jo_result" = pass ] || { why judge-wrong-result "$_jo_role: result=$_jo_result"; return 1; }
      [ "$_jo_first" = none ] || { why judge-wrong-first "$_jo_role: first=$_jo_first"; return 1; }
      require_one "$_jo_line" "$_jo_role" liveness delivery initial catcher_move beacon_move score pcm_prescore pcm_tone pcm_stereo || return 1
      require_counts "$_jo_line" "$_jo_role" || return 1
      ;;
    suppressed-action)
      [ "$_jo_result" = reject ] || { why judge-wrong-result "$_jo_role: result=$_jo_result"; return 1; }
      [ "$_jo_first" = score ] || { why judge-wrong-first "$_jo_role: first=$_jo_first"; return 1; }
      require_one "$_jo_line" "$_jo_role" liveness delivery initial catcher_move beacon_move || return 1
      ;;
    beacon-stall)
      [ "$_jo_result" = reject ] || { why judge-wrong-result "$_jo_role: result=$_jo_result"; return 1; }
      [ "$_jo_first" = beacon-move ] || { why judge-wrong-first "$_jo_role: first=$_jo_first"; return 1; }
      require_one "$_jo_line" "$_jo_role" liveness delivery initial catcher_move || return 1
      ;;
    video-blank)
      [ "$_jo_result" = reject ] || { why judge-wrong-result "$_jo_role: result=$_jo_result"; return 1; }
      [ "$_jo_first" = initial ] || { why judge-wrong-first "$_jo_role: first=$_jo_first"; return 1; }
      require_one "$_jo_line" "$_jo_role" liveness delivery pcm_tone || return 1
      ;;
    audio-blank)
      [ "$_jo_result" = reject ] || { why judge-wrong-result "$_jo_role: result=$_jo_result"; return 1; }
      [ "$_jo_first" = pcm-tone ] || { why judge-wrong-first "$_jo_role: first=$_jo_first"; return 1; }
      require_one "$_jo_line" "$_jo_role" liveness delivery initial catcher_move beacon_move score || return 1
      ;;
    *)
      why judge-role "$_jo_role: unknown role"
      return 1
      ;;
  esac
  return 0
}

# judge_corrupted <lane> <report>: the two corrupted-expectation stand-ins reject at their named
# predicate while every other predicate still passes (the comparator reads expectations).
judge_corrupted() {
  _jc_lane=$1; _jc_report=$2
  if [ ! -f "$_jc_report" ] || [ ! -s "$_jc_report" ]; then
    why judge-missing "$_jc_lane: no report"
    return 1
  fi
  _jc_line=$(objective_line "$_jc_report")
  if [ -z "$_jc_line" ]; then
    why judge-missing "$_jc_lane: no -- libretro-objective line"
    return 1
  fi
  _jc_result=$(obj_field "$_jc_line" result)
  _jc_first=$(obj_field "$_jc_line" first)
  [ "$_jc_result" = reject ] || { why judge-wrong-result "$_jc_lane: result=$_jc_result"; return 1; }
  case $_jc_lane in
    video-lane)
      [ "$_jc_first" = initial ] || { why judge-wrong-first "$_jc_lane: first=$_jc_first"; return 1; }
      require_zero "$_jc_line" "$_jc_lane" initial || return 1
      require_one "$_jc_line" "$_jc_lane" liveness delivery catcher_move beacon_move score pcm_prescore pcm_tone pcm_stereo || return 1
      ;;
    pcm-lane)
      [ "$_jc_first" = pcm-tone ] || { why judge-wrong-first "$_jc_lane: first=$_jc_first"; return 1; }
      require_zero "$_jc_line" "$_jc_lane" pcm_tone || return 1
      require_one "$_jc_line" "$_jc_lane" liveness delivery initial catcher_move beacon_move score pcm_prescore pcm_stereo || return 1
      ;;
    *)
      why judge-lane "$_jc_lane: unknown lane"
      return 1
      ;;
  esac
  return 0
}

# ---- Scratch beacon-frozen cart ----------------------------------------------------------

beacon_edit_after_label() {
  _el_file=$1; _el_label=$2; _el_old=$3; _el_new=$4
  _el_labels=$(grep -Fxc "$_el_label" "$_el_file" || true)
  [ "$_el_labels" -eq 1 ] || return 1
  awk -v label="$_el_label" -v old="$_el_old" -v repl="$_el_new" '
    pending && !handled { pending = 0; handled = 1; if ($0 == old) { changed++; print repl; next } bad = 1 }
    $0 == label { labels++; pending = 1; handled = 0; print; next }
    { print }
    END { if (labels != 1 || changed != 1 || bad || pending) exit 1 }
  ' "$_el_file" > "$_el_file.new" || { rm -f "$_el_file.new"; return 1; }
  mv "$_el_file.new" "$_el_file" || return 1
  awk -v label="$_el_label" -v repl="$_el_new" '$0 == label { if (getline following > 0 && following == repl) found++ } END { exit found != 1 }' "$_el_file"
}

# build_beacon_stall: a scratch copy of the authored source with the frozen `beacon_to_bottom:`
# recipe (MVII #1, R2 -> CLRR R2), assembled and packed in the scratch dir; refuse unchanged bytes.
build_beacon_stall() {
  _bs_dir="$tmp/beacon-stall"
  mkdir -p "$_bs_dir" || return 1
  cp "$fixture_source_dir/beacon-catch.asm" "$_bs_dir/beacon-catch.asm" || return 1
  beacon_edit_after_label "$_bs_dir/beacon-catch.asm" 'beacon_to_bottom:' '        MVII  #1, R2' '        CLRR  R2' || return 1
  ( cd "$_bs_dir" && "$ivs_asm" beacon-catch.asm beacon-catch.listing ) > "$_bs_dir/asm.out" 2> "$_bs_dir/asm.err" || return 1
  "$ivs_pack" --ivsc "$_bs_dir/beacon-catch.listing" "$_bs_dir/beacon-catch.ivsc" > "$_bs_dir/pack.out" 2> "$_bs_dir/pack.err" || return 1
  if cmp -s "$_bs_dir/beacon-catch.ivsc" "$images/beacon-catch.ivsc"; then
    return 1
  fi
  return 0
}

# ---- Preconditions -----------------------------------------------------------------------

precheck() {
  if [ -z "${IVS_OBJECTIVE_DERIVATION_COMMIT:-}" ]; then
    fail precheck 'IVS_OBJECTIVE_DERIVATION_COMMIT is not set'
    return 1
  fi
  if [ -z "${IVS_OBJECTIVE_IDS_SHA256:-}" ]; then
    fail precheck 'IVS_OBJECTIVE_IDS_SHA256 is not set'
    return 1
  fi
  if ! git merge-base --is-ancestor "$IVS_OBJECTIVE_DERIVATION_COMMIT" HEAD 2> /dev/null; then
    fail precheck "derivation commit $IVS_OBJECTIVE_DERIVATION_COMMIT is not an ancestor of HEAD"
    return 1
  fi
  _have=$(cmake -E sha256sum "$ids" | awk '{print $1}')
  if [ "$_have" != "$IVS_OBJECTIVE_IDS_SHA256" ]; then
    fail precheck "ids digest $_have != $IVS_OBJECTIVE_IDS_SHA256"
    return 1
  fi
  return 0
}

# ---- Subcommands -------------------------------------------------------------------------

run_control() {
  _ctl_role=$1; _ctl_cart=$2
  if ! run_child "$_ctl_role" "$probe" "$module" "$sys" "$_ctl_cart" --mode objective --objective-ids "$ids" --objective-role "$_ctl_role"; then
    return 1
  fi
  whytarget="$tmp/$_ctl_role.why"; : > "$whytarget"
  if judge_objective "$_ctl_role" "$tmp/runs/$_ctl_role.out"; then
    _ctl_first=$(obj_field "$(objective_line "$tmp/runs/$_ctl_role.out")" first)
    whytarget=
    printf '%s result=reject first=%s case=%s\n' "$_ctl_role" "$_ctl_first" "$case_id"
    return 0
  fi
  cat "$whytarget" >&2 2> /dev/null || true
  whytarget=
  printf '%s result=wrong case=%s\n' "$_ctl_role" "$case_id"
  return 1
}

cmd_positive() {
  precheck || return 1
  if ! run_child positive "$probe" "$module" "$sys" "$cart" --mode objective --objective-ids "$ids" --objective-role positive; then
    return 1
  fi
  whytarget="$tmp/positive.why"; : > "$whytarget"
  if judge_objective positive "$tmp/runs/positive.out"; then
    whytarget=
    printf 'positive result=pass first=none case=%s\n' "$case_id"
    return 0
  fi
  cat "$whytarget" >&2 2> /dev/null || true
  whytarget=
  printf 'positive result=wrong case=%s\n' "$case_id"
  return 1
}

cmd_controls() {
  precheck || return 1
  _bad=0
  run_control suppressed-action "$cart" || _bad=1
  if build_beacon_stall; then
    run_control beacon-stall "$tmp/beacon-stall/beacon-catch.ivsc" || _bad=1
  else
    fail beacon-stall 'could not build the scratch beacon-frozen cart'
    _bad=1
  fi
  run_control video-blank "$cart" || _bad=1
  run_control audio-blank "$cart" || _bad=1
  [ "$_bad" -eq 0 ]
}

cmd_corrupted() {
  precheck || return 1
  _bad=0
  _cdir="$tmp/corrupted"
  mkdir -p "$_cdir" || return 1
  sed 's/^slot1-catcher-top 35,48,0x00228822$/slot1-catcher-top 35,48,0x00228823/' "$ids" > "$_cdir/video.ids"
  sed 's/^pcm-tone-high-max 8958$/pcm-tone-high-max 8000/' "$ids" > "$_cdir/pcm.ids"
  if cmp -s "$_cdir/video.ids" "$ids"; then
    fail corrupted-video 'the scratch ids copy did not change'
    _bad=1
  fi
  if cmp -s "$_cdir/pcm.ids" "$ids"; then
    fail corrupted-pcm 'the scratch ids copy did not change'
    _bad=1
  fi

  if run_child corrupted-video "$probe" "$module" "$sys" "$cart" --mode objective --objective-ids "$_cdir/video.ids" --objective-role positive; then
    whytarget="$tmp/corrupted-video.why"; : > "$whytarget"
    if judge_corrupted video-lane "$tmp/runs/corrupted-video.out"; then
      whytarget=
      printf 'corrupted video-lane result=reject first=initial case=%s\n' "$case_id"
    else
      cat "$whytarget" >&2 2> /dev/null || true
      whytarget=
      printf 'corrupted video-lane result=wrong case=%s\n' "$case_id"
      _bad=1
    fi
  else
    _bad=1
  fi

  if run_child corrupted-pcm "$probe" "$module" "$sys" "$cart" --mode objective --objective-ids "$_cdir/pcm.ids" --objective-role positive; then
    whytarget="$tmp/corrupted-pcm.why"; : > "$whytarget"
    if judge_corrupted pcm-lane "$tmp/runs/corrupted-pcm.out"; then
      whytarget=
      printf 'corrupted pcm-lane result=reject first=pcm-tone case=%s\n' "$case_id"
    else
      cat "$whytarget" >&2 2> /dev/null || true
      whytarget=
      printf 'corrupted pcm-lane result=wrong case=%s\n' "$case_id"
      _bad=1
    fi
  else
    _bad=1
  fi
  [ "$_bad" -eq 0 ]
}

sc_expect_pass() {
  _sep_role=$1; _sep_report=$2; _sep_desc=$3
  whytarget="$tmp/sc.why"; : > "$whytarget"
  if judge_objective "$_sep_role" "$_sep_report"; then
    _sep_rc=0
  else
    _sep_rc=1
  fi
  whytarget=
  if [ "$_sep_rc" -ne 0 ]; then
    cat "$tmp/sc.why" >&2 2> /dev/null || true
    printf 'self-control: %s: the judge rejected a correct report\n' "$_sep_desc" >&2
    return 1
  fi
  return 0
}

sc_expect_fail() {
  _sef_role=$1; _sef_report=$2; _sef_desc=$3
  whytarget="$tmp/sc.why"; : > "$whytarget"
  if judge_objective "$_sef_role" "$_sef_report"; then
    _sef_rc=0
  else
    _sef_rc=1
  fi
  whytarget=
  if [ "$_sef_rc" -eq 0 ]; then
    printf 'self-control: %s: the judge accepted a wrong report\n' "$_sef_desc" >&2
    return 1
  fi
  return 0
}

cmd_self_control() {
  _scdir="$tmp/self"
  mkdir -p "$_scdir" || return 1
  _sbad=0
  printf '%s\n' '-- libretro-objective mode=positive result=pass first=none liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/positive.out"
  printf '%s\n' '-- libretro-objective mode=suppressed-action result=reject first=score liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=0 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=4' > "$_scdir/suppressed.out"
  printf '%s\n' '-- libretro-objective mode=beacon-stall result=reject first=beacon-move liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=0 score=0 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/beacon.out"
  printf '%s\n' '-- libretro-objective mode=video-blank result=reject first=initial liveness=1 delivery=1 initial=0 catcher_move=0 beacon_move=0 score=0 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=0 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/video.out"
  printf '%s\n' '-- libretro-objective mode=audio-blank result=reject first=pcm-tone liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/audio.out"
  printf '%s\n' '-- libretro-objective mode=suppressed-action result=pass first=none liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/control-claims-pass.out"
  printf '%s\n' '-- libretro-objective mode=positive result=reject first=initial liveness=1 delivery=1 initial=0 catcher_move=1 beacon_move=1 score=1 pcm_prescore=1 pcm_tone=1 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/positive-claims-reject.out"
  printf '%s\n' '-- libretro-objective mode=beacon-stall result=reject first=score liveness=1 delivery=1 initial=1 catcher_move=1 beacon_move=1 score=0 pcm_prescore=1 pcm_tone=0 pcm_stereo=1 title=1 runs=8 polls=8 video_callbacks=8 audio_batches=8 audio_frames=6408 memory_view=0 distinct=5' > "$_scdir/beacon-wrong-first.out"
  : > "$_scdir/empty.out"

  sc_expect_pass positive "$_scdir/positive.out" 'all-pass positive' || _sbad=1
  sc_expect_pass suppressed-action "$_scdir/suppressed.out" 'suppressed-action' || _sbad=1
  sc_expect_pass beacon-stall "$_scdir/beacon.out" 'beacon-stall' || _sbad=1
  sc_expect_pass video-blank "$_scdir/video.out" 'video-blank' || _sbad=1
  sc_expect_pass audio-blank "$_scdir/audio.out" 'audio-blank' || _sbad=1

  sc_expect_fail suppressed-action "$_scdir/control-claims-pass.out" 'control claims pass' || _sbad=1
  sc_expect_fail positive "$_scdir/positive-claims-reject.out" 'positive claims reject' || _sbad=1
  sc_expect_fail beacon-stall "$_scdir/beacon-wrong-first.out" 'beacon-stall wrong first' || _sbad=1
  sc_expect_fail positive "$_scdir/missing.out" 'missing report' || _sbad=1
  sc_expect_fail positive "$_scdir/empty.out" 'empty report' || _sbad=1

  if [ "$_sbad" -ne 0 ]; then
    printf 'self-control result=fail case=%s\n' "$case_id"
    return 1
  fi
  printf 'self-control result=pass forced-exit=1 case=%s controls=4 stand-ins=4\n' "$case_id"
  return 0
}

# ---- main --------------------------------------------------------------------------------

main() {
  if [ "$#" -lt 1 ]; then
    usage >&2
    exit 1
  fi
  cmd=$1
  case $cmd in
    self-control)
      [ "$#" -eq 1 ] || { usage >&2; exit 1; }
      cmd_self_control
      ;;
    positive|controls|corrupted)
      [ "$#" -eq 8 ] || { usage >&2; exit 1; }
      module=$(abs_path "$2")
      probe=$(abs_path "$3")
      images=$(abs_path "$4")
      ids=$(abs_path "$5")
      fixture_source_dir=$(abs_path "$6")
      ivs_asm=$(abs_path "$7")
      ivs_pack=$(abs_path "$8")
      cart="$images/beacon-catch.ivsc"
      require_file module "$module" || exit 1
      require_file probe "$probe" || exit 1
      require_dir images "$images" || exit 1
      require_file ids "$ids" || exit 1
      require_dir fixture-source-dir "$fixture_source_dir" || exit 1
      require_file ivs-asm "$ivs_asm" || exit 1
      require_file ivs-pack "$ivs_pack" || exit 1
      require_file cart "$cart" || exit 1
      mkdir -p "$tmp/system" || { fail scratch 'mkdir failed'; exit 1; }
      cp "$images/boot-stub-2.exec" "$tmp/system/exec.bin" || { fail system 'no boot-stub-2.exec'; exit 1; }
      sys="$tmp/system"
      case $cmd in
        positive) cmd_positive ;;
        controls) cmd_controls ;;
        corrupted) cmd_corrupted ;;
      esac
      ;;
    *)
      usage >&2
      exit 1
      ;;
  esac
}

main "$@"
