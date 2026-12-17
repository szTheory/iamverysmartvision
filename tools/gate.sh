#!/bin/sh
# SPDX-License-Identifier: MIT
# The single local/CI command: sh tools/gate.sh [--public | --allow-uncommitted-planning] (any
# other argument, and the two together, exit 2). See SKELETON.md section 1. Without --public,
# tools/check/planning-state.sh binds the run to the committed .planning gitlink, before any step
# or control starts and again before the summary. --allow-uncommitted-planning is for interim local
# runs and the container copy: it is refused under CI and never prints `checked`, so a run with it
# is no evidence about the committed record.
# Measurement lines (not tokens; the summary line ignores them): `step-time <name> <s>` per step,
# then `gate-env ncpu=<n> cc=<id>-<version>` and `gate-cpu user=<s> sys=<s>` (children CPU from
# POSIX `times`, read in this shell after the controls `wait`), then `gate-time total=<s>`.
# Preflight partition (A-05): steps whose source references neither $IVS_GATE_DIR nor build/ are
# consistency checks that need no built artifact, so they run FIRST and print
# `gate-preflight: PASS steps=<n>/<n>` (or `gate-preflight: FAIL <name>...`) before the producers
# start: a typo in a checker is reported before the build and suites, not after them. The class is
# DERIVED from each step's source text by the grep below, never a hand-maintained list. The listing
# step is a producer because it checks a generated fixture listing under build/<preset>/images; it
# runs after c-build has produced that file. The partition is printed before any step runs, so a
# step that starts reading the results directory shows up as a change of class in the log.
# Preflight lanes: the preflight steps run $pf_lanes at a time (they share no state), each claiming
# the next unclaimed name. A step that fails, in either group, has its output printed at once, every
# line prefixed `gate-early <name>:`, and again in its usual place in the replay; nothing stops.
# Overlap pair (Phase 16 cost-only lever): `c-tests` and `c-faults` are the two producers whose
# results subdirectories are disjoint (<results>/{dev,release} versus <results>/faults) and whose
# stdout is already buffered per step and replayed in steps.have order, so they run at the same
# time. The earlier member in steps.have order (c-faults) is started in the background with the
# same redirection the foreground path uses, the later member (c-tests) runs in the foreground
# exactly as before, and the partner is joined immediately after it - on the foreground member's
# normal path AND when it fails, since this loop never stops at a failure - writing *its*
# rc.<name> and t.<name> from the wait status and its own start time. The replay, keep_fails, the
# token accumulation and the summary construction are untouched, so the summary token line stays
# byte-identical and only wall time moves. The pair is printed once as
# `gate-overlap pair=c-faults+c-tests` before any step runs, so a log alone shows the overlap
# happened; it is a measurement line, never a token. Both step scripts take one mkdir build lock
# (their `build-lock` blocks) because the two share build/dev.
# The replay's OUTPUT order is unchanged: each step's whole stdout+stderr is buffered in
# $GATE_TMP/step.out.<name> (one reused file cannot hold 38 bodies) and replayed after both groups in
# steps.have order, so `cat`, keep_fails, the bad lines, the tokens and step-time are all emitted in
# the sorted-name order a reader of an earlier log expects. Only a failed step is shown early.
# Job summary (D-42): when GITHUB_STEP_SUMMARY is non-empty, the EXIT trap runs
# tools/check/ci-summary.sh on the files kept in $GATE_TMP (summary.line, measure.lines,
# step.times, fail.lines) before the temp dir is removed. It prints nothing and its status is
# ignored, so it cannot change the verdict; early exits are summarized too.
LC_ALL=C; export LC_ALL
gate_t0=$(date +%s)
here=$(cd "$(dirname "$0")" && pwd) || exit 1
ROOT=$(cd "$here/.." && pwd) || exit 1
CHECK_DIR="$ROOT/tools/check"
# --public: the CI gate for a checkout without the private planning submodule. The seven steps
# that read .planning (directly or through the rights/files cmake libraries) are skipped with a
# named gate-planning line; the full gate (no flag) runs every step locally.
PUBLIC=0
ALLOW_UNCOMMITTED=0
for arg in "$@"; do
  case $arg in
    --public) PUBLIC=1 ;;
    --allow-uncommitted-planning) ALLOW_UNCOMMITTED=1 ;;
    *) printf 'gate: refused: unknown argument %s\n' "$arg" >&2; exit 2 ;;
  esac
done
if [ "$PUBLIC" -eq 1 ] && [ "$ALLOW_UNCOMMITTED" -eq 1 ]; then
  printf 'gate: refused: --allow-uncommitted-planning cannot be combined with --public\n' >&2
  exit 2
fi
GATE_TMP=$(mktemp -d "${TMPDIR:-/tmp}/gate.XXXXXX") || exit 1
ctl_pid=
# The declared overlap pair (see the header contract). Both must be producers or the overlap
# silently degrades to the old serial chain, so that is checked below, not assumed.
overlap_bg=c-faults
overlap_fg=c-tests
bg_pid=
bg_name=
bg_t0=
pf_lanes=4
lane_pids=
on_exit() {
  if [ -n "$lane_pids" ]; then kill $lane_pids 2> /dev/null; wait $lane_pids 2> /dev/null; fi
  if [ -n "$ctl_pid" ]; then kill "$ctl_pid" 2> /dev/null; wait "$ctl_pid" 2> /dev/null; fi
  # A background partner is killed the way the controls runner is: the TERM reaches it before the
  # temp dir holding its output buffer is removed.
  if [ -n "$bg_pid" ]; then kill "$bg_pid" 2> /dev/null; wait "$bg_pid" 2> /dev/null; fi
  [ -z "${GITHUB_STEP_SUMMARY:-}" ] || sh "$CHECK_DIR/ci-summary.sh" "$GATE_TMP" > /dev/null 2>&1 || :
  rm -rf "$GATE_TMP"
}
trap on_exit EXIT
trap 'exit 1' HUP INT TERM
FILELIST="$GATE_TMP/filelist"
export ROOT CHECK_DIR FILELIST GATE_TMP
fail=0
tokens=""
bad() {
  printf -- '-- FAIL %s: %s\n' "$1" "$2"
  printf -- '-- FAIL %s: %s\n' "$1" "$2" >> "$GATE_TMP/fail.lines"
  fail=1
}
# Early exit: the summary line on stdout and in $GATE_TMP for the job summary.
early_exit() { printf 'gate: FAIL\n'; printf 'gate: FAIL\n' > "$GATE_TMP/summary.line"; exit 1; }
# FAIL lines of a step's or the controls' output, kept for the job summary.
keep_fails() { grep '^-- FAIL ' "$1" >> "$GATE_TMP/fail.lines"; }
# Wall-clock timing (whole seconds, POSIX date): one `step-time <name> <s>` line per step, so a
# hosted log shows where the time goes. Not tokens: the summary line ignores them.
step_time() {
  printf 'step-time %s %s\n' "$1" $(($2 - $3))
  printf 'step-time %s %s\n' "$1" $(($2 - $3)) >> "$GATE_TMP/step.times"
}

command -v cmake >/dev/null 2>&1 || { bad gate-no-cmake cmake; early_exit; }
command -v ninja >/dev/null 2>&1 || { bad gate-no-ninja ninja; early_exit; }
command -v "${CC:-cc}" >/dev/null 2>&1 || { bad gate-no-cc "${CC:-cc}"; early_exit; }

# The committed planning record (D-121), judged before anything reads .planning.
planning_check() {
  if [ "$ALLOW_UNCOMMITTED" -eq 1 ]; then
    sh "$CHECK_DIR/planning-state.sh" check --root "$ROOT" --allow-uncommitted > "$1"
  else
    sh "$CHECK_DIR/planning-state.sh" check --root "$ROOT" > "$1"
  fi
}
if [ "$PUBLIC" -eq 0 ]; then
  if planning_check "$GATE_TMP/planning.first"; then
    cat "$GATE_TMP/planning.first"
  else
    cat "$GATE_TMP/planning.first"
    keep_fails "$GATE_TMP/planning.first"
    early_exit
  fi
fi

# FILELIST: tracked plus untracked-not-ignored paths. A failing git must not read as a clean list.
cd "$ROOT" || exit 1
if ! git -c core.quotePath=false ls-files --cached --others --exclude-standard > "$GATE_TMP/files.raw"; then
  bad gate-filelist "git ls-files failed"
  early_exit
fi
: > "$GATE_TMP/files.keep"
while IFS= read -r f; do
  case $f in
    *[!A-Za-z0-9._/-]*) printf '%s\n' "$f" >> "$GATE_TMP/files.keep" ;;
    *) if [ -e "$f" ]; then printf '%s\n' "$f" >> "$GATE_TMP/files.keep"; fi ;;
  esac
done < "$GATE_TMP/files.raw"
sort -u "$GATE_TMP/files.keep" > "$FILELIST"
# A submodule is a gitlink (mode 160000), not a readable file. Drop it from the list so hygiene
# and integrity do not try to read the private planning tree through the pointer.
if git ls-files --stage -- .planning 2> /dev/null | grep -q '^160000 '; then
  grep -v -x -F '.planning' "$FILELIST" > "$GATE_TMP/files.nogitlink" && mv "$GATE_TMP/files.nogitlink" "$FILELIST"
fi

# Results directory contract: a fresh build/gate/ per run; NONCE is the basename of this run's temp dir.
# The C steps export-read IVS_GATE_DIR and IVS_TEST_NONCE; build/ is ignored, so nothing enters FILELIST.
NONCE=$(basename "$GATE_TMP")
IVS_GATE_DIR="$ROOT/build/gate"
if rm -rf "$IVS_GATE_DIR" && mkdir -p "$IVS_GATE_DIR" && printf '%s\n' "$NONCE" > "$IVS_GATE_DIR/NONCE"; then :; else
  bad gate-results-dir build/gate
  early_exit
fi
IVS_TEST_NONCE=$NONCE
export IVS_GATE_DIR IVS_TEST_NONCE

# Negative controls start now, in the background, and overlap the steps (D-22 next lever).
# The runner reads only tools/check/ and copies of controls/_good/tree into its own temp dir,
# never ROOT's build/ or the steps' outputs, so nothing a step writes can change its result.
# Its output is held in a file and printed after the steps, in the same place as before.
# The runner is the background job itself, so the EXIT trap's TERM reaches it, and it stops
# its lanes and their steps before it exits (review WR-04); it writes its own end time.
ctl_t0=$(date +%s)
CONTROLS_END_FILE="$GATE_TMP/controls.end" sh "$CHECK_DIR/run-controls.sh" > "$GATE_TMP/controls.out" 2>&1 < /dev/null &
ctl_pid=$!
step_time setup "$ctl_t0" "$gate_t0"

# Step inventory: step scripts must equal the union of data/expected/gate-steps/*.ids.
: > "$GATE_TMP/steps.have"
for s in "$CHECK_DIR"/steps/*.sh; do
  [ -f "$s" ] || continue
  basename "$s" .sh >> "$GATE_TMP/steps.have"
done
sort -u "$GATE_TMP/steps.have" -o "$GATE_TMP/steps.have"
: > "$GATE_TMP/steps.want"
for f in "$ROOT"/data/expected/gate-steps/*.ids; do
  [ -f "$f" ] || continue
  awk '/^#/ { next } NF { print $1 }' "$f" >> "$GATE_TMP/steps.want"
done
sort -u "$GATE_TMP/steps.want" -o "$GATE_TMP/steps.want"
if [ ! -s "$GATE_TMP/steps.want" ]; then bad gate-steps-empty "data/expected/gate-steps"; fi
want=$(grep -c . "$GATE_TMP/steps.want")
for name in $(comm -23 "$GATE_TMP/steps.want" "$GATE_TMP/steps.have"); do bad gate-step-missing "$name"; done
for name in $(comm -13 "$GATE_TMP/steps.want" "$GATE_TMP/steps.have"); do bad gate-step-extra "$name"; done

# Public mode: skip the steps that read the private planning tree. The inventory check above still
# sees every step, so a missing/extra script is refused exactly as in the full gate.
: > "$GATE_TMP/steps.skip"
if [ "$PUBLIC" -eq 1 ]; then
  for name in ci-log denylist files glossary important-gates manifests profile; do
    printf '%s\n' "$name" >> "$GATE_TMP/steps.skip"
  done
  sort -u "$GATE_TMP/steps.skip" -o "$GATE_TMP/steps.skip"
  printf 'gate-planning: absent (public mode; %s planning-dependent steps skipped)\n' "$(grep -c . "$GATE_TMP/steps.skip")"
fi
skip_n=$(grep -c . "$GATE_TMP/steps.skip" 2>/dev/null || true); skip_n=${skip_n:-0}
run_n=$((want - skip_n))

# Preflight partition: a step is a producer iff its script names the results directory or build/.
# Anything else is a pure consistency check and runs in the first group. Both lists are sorted
# because they are derived from steps.have, which is sorted.
: > "$GATE_TMP/preflight"
: > "$GATE_TMP/producers"
for name in $(cat "$GATE_TMP/steps.have"); do
  grep -qxF "$name" "$GATE_TMP/steps.skip" && continue
  if grep -q -e 'IVS_GATE_DIR' -e 'build/' "$CHECK_DIR/steps/$name.sh"; then
    printf '%s\n' "$name" >> "$GATE_TMP/producers"
  else
    printf '%s\n' "$name" >> "$GATE_TMP/preflight"
  fi
done
pf_n=$(grep -c . "$GATE_TMP/preflight")
pr_n=$(grep -c . "$GATE_TMP/producers")
printf 'gate-partition preflight=%s producers=%s: %s\n' "$pf_n" "$pr_n" \
  "$(awk '{ printf "%s%s", sep, $0; sep = " " }' "$GATE_TMP/preflight")"
for name in $overlap_bg $overlap_fg; do
  grep -q -x -F -e "$name" "$GATE_TMP/producers" || bad gate-overlap-pair "$name (not a producer)"
done
printf 'gate-overlap pair=%s+%s\n' "$overlap_bg" "$overlap_fg"

# rc.<name>: the status the sequential loop wrote, from an exit code or a wait status.
record_rc() {
  if [ "$2" -eq 0 ]; then
    printf '0\n' > "$GATE_TMP/rc.$1"
  else
    printf '1\n' > "$GATE_TMP/rc.$1"
    sed "s/^/gate-early $1: /" "$GATE_TMP/step.out.$1"
  fi
}
# One preflight lane: run every preflight step no other lane has claimed. The step runs in the
# background so that the TERM of the EXIT trap stops it with its lane.
lane() {
  child=
  trap 'if [ -n "$child" ]; then kill "$child" 2> /dev/null; wait "$child"; fi; exit 1' TERM
  for name in $(cat "$GATE_TMP/preflight"); do
    mkdir "$GATE_TMP/claim.$name" 2> /dev/null || continue
    t0=$(date +%s)
    sh "$CHECK_DIR/steps/$name.sh" > "$GATE_TMP/step.out.$name" 2>&1 < /dev/null &
    child=$!
    if wait "$child"; then record_rc "$name" 0; else record_rc "$name" 1; fi
    child=
    printf '%s %s\n' "$(date +%s)" "$t0" > "$GATE_TMP/t.$name"
  done
}
# Run every step (sorted within each group, never stopping at the first failure), preflight first.
# Output goes to a per-step buffer and nothing is printed here: the replay below does all of it.
for group in preflight producers; do
  names=$(cat "$GATE_TMP/$group")
  if [ "$group" = preflight ]; then
    i=0
    while [ "$i" -lt "$pf_lanes" ]; do
      lane &
      lane_pids="$lane_pids $!"
      i=$((i + 1))
    done
    wait $lane_pids
    lane_pids=
    # A step no lane finished (a lane that died) is a failure, never a silent pass.
    for name in $names; do
      [ -s "$GATE_TMP/rc.$name" ] && continue
      printf -- '-- FAIL gate-step-not-run: %s\n' "$name" >> "$GATE_TMP/step.out.$name"
      record_rc "$name" 1
      printf '0 0\n' > "$GATE_TMP/t.$name"
    done
    names=
  fi
  for name in $names; do
    # The declared pair's earlier member starts here and is joined after its partner (below).
    if [ "$group" = producers ] && [ "$name" = "$overlap_bg" ]; then
      bg_name=$name
      bg_t0=$(date +%s)
      sh "$CHECK_DIR/steps/$name.sh" > "$GATE_TMP/step.out.$name" 2>&1 < /dev/null &
      bg_pid=$!
      continue
    fi
    t0=$(date +%s)
    if sh "$CHECK_DIR/steps/$name.sh" > "$GATE_TMP/step.out.$name" 2>&1; then
      record_rc "$name" 0
    else
      record_rc "$name" 1
    fi
    printf '%s %s\n' "$(date +%s)" "$t0" > "$GATE_TMP/t.$name"
    if [ -n "$bg_pid" ] && [ "$name" = "$overlap_fg" ]; then
      if wait "$bg_pid"; then record_rc "$bg_name" 0; else record_rc "$bg_name" 1; fi
      printf '%s %s\n' "$(date +%s)" "$bg_t0" > "$GATE_TMP/t.$bg_name"
      bg_pid=
      bg_name=
      bg_t0=
    fi
  done
  # Safety net, never reached while the pair is declared in steps.have order: a partner that was
  # not joined by the foreground member is joined here, so a reordered declaration still writes
  # every rc.<name> and t.<name> the replay reads.
  if [ -n "$bg_pid" ]; then
    if wait "$bg_pid"; then record_rc "$bg_name" 0; else record_rc "$bg_name" 1; fi
    printf '%s %s\n' "$(date +%s)" "$bg_t0" > "$GATE_TMP/t.$bg_name"
    bg_pid=
    bg_name=
    bg_t0=
  fi
  # The early verdict: printed as soon as the preflight group has finished, before any producer
  # runs. It never stops the run - the producers and the replay still happen.
  if [ "$group" = preflight ]; then
    pf_failed=
    for name in $(cat "$GATE_TMP/preflight"); do
      [ "$(cat "$GATE_TMP/rc.$name")" -eq 0 ] || pf_failed="$pf_failed $name"
    done
    if [ -z "$pf_failed" ]; then
      printf 'gate-preflight: PASS steps=%s/%s\n' "$pf_n" "$pf_n"
    else
      printf 'gate-preflight: FAIL%s\n' "$pf_failed"
    fi
  fi
done

# Replay in steps.have order, which is sorted name order: the same cat, keep_fails, pass/fail
# branch, token accumulation and step-time line as a single sorted loop emitted before the
# partition existed. keep_fails runs HERE, not during execution, so $GATE_TMP/fail.lines - and so
# the job summary - keeps its order.
passed=0
for name in $(cat "$GATE_TMP/steps.have"); do
  grep -qxF "$name" "$GATE_TMP/steps.skip" && continue
  cat "$GATE_TMP/step.out.$name"
  keep_fails "$GATE_TMP/step.out.$name"
  if [ "$(cat "$GATE_TMP/rc.$name")" -eq 0 ]; then
    # The pass line must be the step's LAST non-empty line (A-02/O2, EV-03; review WR-02). This is
    # the only place the rule can cover all 38 steps: run-controls.sh's copy runs once per distinct
    # CHECK, so the five steps no control names would otherwise keep only the weaker
    # 'a pass line exists somewhere'. The rule itself lives in tools/check/pass-line.sh so the
    # runner-selftest st-gate-pass-line case can make it fail for its intended reason. Both shapes
    # report gate-step-no-pass-line, and the detail says which: gate.sh has no ids inventory of its
    # own tokens, so a second token here would be a name nothing pins, and the shape is carried by
    # the detail instead. The token is reused rather than renamed because the invariant is one
    # invariant - a step that exits 0 must END with its verdict - and every earlier log reads this
    # name.
    pl_rc=0
    sh "$CHECK_DIR/pass-line.sh" "$name" "$GATE_TMP/step.out.$name" || pl_rc=$?
    case $pl_rc in
      0)
        passed=$((passed + 1))
        toks=$(sed -n "s/^-- $name pass //p" "$GATE_TMP/step.out.$name" | tr '\n' ' ')
        tokens="$tokens$toks"
        ;;
      2) bad gate-step-no-pass-line "$name (the pass line is not the last non-empty line)" ;;
      *) bad gate-step-no-pass-line "$name" ;;
    esac
  else
    bad gate-step-failed "$name"
  fi
  step_time "$name" $(cat "$GATE_TMP/t.$name")
done

# Negative controls.
ctl_ok=0
ctl_total=0
wait_t0=$(date +%s)
if wait "$ctl_pid"; then ctl_rc=0; else ctl_rc=1; fi
ctl_pid=
wait_t1=$(date +%s)
if [ "$ctl_rc" -ne 0 ]; then bad gate-controls-failed "run-controls"; fi
cat "$GATE_TMP/controls.out"
keep_fails "$GATE_TMP/controls.out"
ctl_t1=$wait_t1
if [ -s "$GATE_TMP/controls.end" ]; then ctl_t1=$(cat "$GATE_TMP/controls.end"); fi
step_time controls "$ctl_t1" "$ctl_t0"
step_time controls-wait "$wait_t1" "$wait_t0"
line=$(sed -n 's/^controls=\([0-9][0-9]*\)\/\([0-9][0-9]*\)$/\1 \2/p' "$GATE_TMP/controls.out" | tail -n 1)
if [ -n "$line" ]; then
  ctl_ok=${line% *}
  ctl_total=${line#* }
else
  bad gate-controls-line "no controls=<ok>/<total> line"
fi
if [ "$ctl_total" -eq 0 ]; then bad gate-controls-empty "no controls ran"; fi

# Measurement (D-44). `times` runs as a plain command in this shell, after every child was
# waited for: inside a pipeline or $( ) it would run in a subshell and report zeros (Pitfall 9).
# `command` keeps a redirection error from exiting the shell (times is a special built-in).
ncpu=$(getconf _NPROCESSORS_ONLN 2> /dev/null) || ncpu=
case $ncpu in '' | *[!0-9]*) ncpu=unknown ;; esac
cc_id=
cc_cfg=
cc_cache="$ROOT/build/dev/CMakeCache.txt"
if [ -f "$cc_cache" ]; then
  cc_ver=$(awk -F= '/^CMAKE_CACHE_MAJOR_VERSION:/ { a = $2 } /^CMAKE_CACHE_MINOR_VERSION:/ { b = $2 }
    /^CMAKE_CACHE_PATCH_VERSION:/ { c = $2 } END { if (a != "" && b != "" && c != "") print a "." b "." c }' "$cc_cache")
  if [ -n "$cc_ver" ] && [ -f "$ROOT/build/dev/CMakeFiles/$cc_ver/CMakeCCompiler.cmake" ]; then
    cc_cfg="$ROOT/build/dev/CMakeFiles/$cc_ver/CMakeCCompiler.cmake"
  fi
fi
if [ -n "$cc_cfg" ]; then
  cc_name=$(sed -n 's/^set(CMAKE_C_COMPILER_ID "\([^"]*\)")$/\1/p' "$cc_cfg" | head -n 1)
  cc_v=$(sed -n 's/^set(CMAKE_C_COMPILER_VERSION "\([^"]*\)")$/\1/p' "$cc_cfg" | head -n 1)
  if [ -n "$cc_name" ] && [ -n "$cc_v" ]; then cc_id="$cc_name-$cc_v"; else cc_id=$cc_name; fi
fi
[ -n "$cc_id" ] || cc_id=unknown
printf 'gate-env ncpu=%s cc=%s\n' "$ncpu" "$cc_id" > "$GATE_TMP/measure.lines"
command times > "$GATE_TMP/times.out"
sh "$CHECK_DIR/ci-summary.sh" --cpu < "$GATE_TMP/times.out" >> "$GATE_TMP/measure.lines"
cat "$GATE_TMP/measure.lines"

# The record must not have moved while the gate ran. An identical success prints nothing, so the
# checked line appears once. Under the opt-out only a refusal counts.
if [ "$PUBLIC" -eq 0 ]; then
  if ! planning_check "$GATE_TMP/planning.last"; then
    cat "$GATE_TMP/planning.last"
    keep_fails "$GATE_TMP/planning.last"
    fail=1
  elif [ "$ALLOW_UNCOMMITTED" -eq 0 ] && [ "$(cat "$GATE_TMP/planning.first")" != "$(cat "$GATE_TMP/planning.last")" ]; then
    bad gate-planning-gitlink-skew "the checked commit moved during the run"
  fi
fi

status=PASS
[ "$fail" -eq 0 ] || status=FAIL
tokens=${tokens% }
printf 'gate-time total=%s\n' $(($(date +%s) - gate_t0)) | tee -a "$GATE_TMP/measure.lines"
printf 'gate: %s steps=%s/%s controls=%s/%s %s\n' "$status" "$passed" "$run_n" "$ctl_ok" "$ctl_total" "$tokens" > "$GATE_TMP/summary.line"
cat "$GATE_TMP/summary.line"
[ "$fail" -eq 0 ]
