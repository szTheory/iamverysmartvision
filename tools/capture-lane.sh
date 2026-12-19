#!/bin/sh
# SPDX-License-Identifier: MIT
# The hosted headless capture lane (plan 95-03, CAP-01, CAP-02, D-95-01..D-95-12).
#
# This is the one script .github/workflows/capture.yml runs on a manual dispatch. It fetches the
# pinned official RetroArch 1.22.2 linux-x86_64 prebuilt, proves its digest and version, stages the
# release-preset libretro module (the exact bytes tools/release.sh packages), and judges the same
# authored frame and PCM at three rungs: the runner (--video-raw / --audio-wav), the callback probe
# (--mode palette / capture-k) and the frontend (--max-frames-ss / --record). It compares the aligned
# frame against the committed independent literal, runs one misaligned control that must mismatch,
# compares the frontend PCM with the callback under the pin's tolerances, refuses the stub module by
# name, fails on a zero capture, measures each attempt and decides the median against the
# pre-committed 180 s / 400 cpu-s bound. It prints exactly ONE stdout line:
#   capture=judged frontend=.. frontend-version=.. host-class=.. frontend-sha256=.. module-sha256=..
#        aligned=match misaligned=mismatch pcm-compare=match uniform-runner=<n>
#        uniform-callback=<n> uniform-frontend=<n> callback-frames=<n>
#        frontend-bound=reached runner-frame-sha256=.. callback-frame-sha256=..
#        frontend-frame-sha256=.. frames=<w>x<h> distinct=<n> pcm-peak=<n> stub=refused
#        zero-capture=fail attempts=<n> wall-s=<median> cpu-s=<median>
# or exactly one failure line and a non-zero exit:
#   capture=no-go reason=<token> detail=<one-line detail>
#   lane=no-go cost=wall=<median>s cpu=<median>s
#
# EXIT CLASSES: 0 proven; non-zero failed-with-name. There is NO skip path: a token the
# data/expected/frontend-lane.ids pin classifies as `skip` is still a non-zero named failure here
# (D-95-07), because "captured nothing" is never a skip.
#
# Every version, host class, reason, token, limit and tolerance is read from a pin and typed nowhere
# at the call site:
#   data/expected/frontend-lane.ids  frontend name, pinned version(s), host class(es), menu driver,
#                                    grace period, the frontend-version-unpinned reason
#   data/expected/capture-media.ids  frontend URL/digest, authored media rows, capture reasons,
#                                    observation tokens, the attempt bounds, the frame/PCM tolerances
# The required host class is the platform the pinned URL names (`linux-x86_64`), checked against the
# frontend-lane pin's host-class rows; no class is typed here.
#
# Modes:
#   sh tools/capture-lane.sh                 the hosted attempt (the only mode capture.yml runs)
#   sh tools/capture-lane.sh --dry-run       print the exact command lines and pin values, execute nothing
#   sh tools/capture-lane.sh --selftest      drive one fake frontend through the same orchestration, no
#                                            download, no release build, no real frontend, no network
#   sh tools/capture-lane.sh --selftests <inventory> <ran>
#                                            refuse an inventory name this run's --selftest did not pass
#   sh tools/capture-lane.sh --module-identity-selftest
#                                            prove locally that build/release/host/ivs_retro_libretro.<ext>
#                                            is byte-identical to the member tools/release.sh packages;
#                                            a post-commit check (it needs a committed .planning record),
#                                            never called on the hosted or CI path
#
# The frame run and the PCM run are two launches on the same pinned binary with two distinct isolated
# configs and two distinct system directories (D-95-03, D-95-05a): the frame run pairs lamp-tone.ivsc
# with boot-stub-2.exec (contract 2) under $WORK/sys2, the PCM run pairs diag-ctrl-psg-1.ivsc with
# boot-stub.exec (contract 1) under $WORK/sys. No grom.bin is supplied (the module's named zero-GROM
# fallback). The stub module is run once as the zero-capture control; its captured-image count (0) is the
# expected failure the helper names capture-zero-capture, recorded as zero-capture=fail.
#
# The lane never reads, names, copies or digests an owner image or any path under refs/: every media
# name is validated in its relative form against the lane's own content directory before use.
LC_ALL=C; export LC_ALL
unset CDPATH

LANE_MODE=real
case $0 in */*) HERE=${0%/*} ;; *) HERE=. ;; esac
ROOT=$(cd -P -- "$HERE/.." 2> /dev/null && pwd -P) || { printf 'capture-lane: cannot find the repository root\n' >&2; exit 2; }
# IVS_CAPTURE_PIN is selftest-only: the lane selftest points it at a scratch copy of the pin whose
# media rows carry the selftest stand-ins' measured digest, so the digest limb runs in the selftest too.
CAP_PIN=${IVS_CAPTURE_PIN:-$ROOT/data/expected/capture-media.ids}
FE_PIN=$ROOT/data/expected/frontend-lane.ids
CHECK=$ROOT/tools/check/capture-selftest.sh
WORK=

usage() {
  sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

# ---- pin readers ------------------------------------------------------------------------------
pin_val() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$CAP_PIN"; }
pin_rows() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print }' "$CAP_PIN"; }
limit() { awk -v k="$1" '!/^#/ && $1 == "limit" && $2 == k { print $3; exit }' "$CAP_PIN"; }
media_built() { awk -v k="$1" '!/^#/ && $1 == "media" && $2 == k { print $4; exit }' "$CAP_PIN"; }
media_sha() { awk -v k="$1" '!/^#/ && $1 == "media" && $4 == k { print $5; exit }' "$CAP_PIN"; }
fe_pin_val() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$FE_PIN"; }
fe_pin_rows() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print }' "$FE_PIN"; }
fe_limit() { awk -v k="$1" '!/^#/ && $1 == "limit" && $2 == k { print $3; exit }' "$FE_PIN"; }

# A reason is known when either pin names it. Every reason here is a named failure; the frontend-lane
# pin's `skip` class is deliberately ignored (no skip path).
reason_known() {
  awk -v t="$1" '!/^#/ && $1 == "reason" && $2 == t { found = 1 } END { exit !found }' "$CAP_PIN" \
    || awk -v t="$1" '!/^#/ && $1 == "reason" && $2 == t { found = 1 } END { exit !found }' "$FE_PIN"
}
# Every exit path prints the one stdout line (D-95-10, review WR-10): an internal error is still a
# named no-go with a pinned reason, not a silent stderr-only exit. It does NOT route through no_go(),
# because no_go() validates the reason against the pin and the pin itself may be the broken input.
internal() {
  in_detail=$(printf '%s' "$1" | tr '\n\r\t' '   ')
  printf 'capture=no-go reason=capture-lane-internal detail=%s\n' "$in_detail"
  printf 'capture-lane: internal error: %s\n' "$1" >&2
  exit 1
}

# Read a positive integer limit from the pin, or refuse by name. A missing or non-numeric limit must
# never reach a numeric comparison: `[ 0 -ge "" ]` is an error (false) in sh and dash, so the timeout
# loop would never fire and the run would be unbounded (review WR-04). Called directly (not inside a
# command substitution) so internal()'s exit ends the lane.
limit_or_die() {
  lod_name=$1
  lod_var=$2
  lod_v=$(limit "$lod_name")
  case $lod_v in
    '' | *[!0-9]* | 0) internal "the capture pin names no positive limit $lod_name" ;;
  esac
  eval "$lod_var=\$lod_v"
}

# One stdout line, one named exit. The detail is flattened to one line so a helper's multi-line
# output can never break the `capture=no-go reason=<token> detail=<one-line>` contract.
no_go() {
  ng_tok=$1; ng_detail=$2
  reason_known "$ng_tok" || internal "unlisted reason $ng_tok"
  ng_detail=$(printf '%s' "$ng_detail" | tr '\n\r\t' '   ')
  printf 'capture=no-go reason=%s detail=%s\n' "$ng_tok" "$ng_detail"
  exit 1
}

# The platform the pinned artifact names, e.g. linux-x86_64 from .../linux/x86_64/RetroArch.7z.
capture_required_host_class() {
  cr_url=$(pin_val frontend-url)
  case $cr_url in
    *://*) cr_path=${cr_url#*://}; cr_path=${cr_path#*/} ;;
    *) cr_path=$cr_url ;;
  esac
  cr_dir=${cr_path%/*}
  cr_arch=${cr_dir##*/}
  cr_dir=${cr_dir%/*}
  cr_os=${cr_dir##*/}
  [ -n "$cr_os" ] && [ -n "$cr_arch" ] || return 1
  printf '%s-%s\n' "$cr_os" "$cr_arch"
}

host_class() {
  hs=$(uname -s); hm=$(uname -m)
  case $hs in Darwin) hs=macos ;; Linux) hs=linux ;; *) return 1 ;; esac
  case $hm in arm64 | aarch64) hm=arm64 ;; x86_64 | amd64) hm=x86_64 ;; *) return 1 ;; esac
  printf '%s-%s\n' "$hs" "$hm"
}

soext() { case $(uname -s) in Darwin) printf 'dylib\n' ;; *) printf 'so\n' ;; esac; }
SOEXT=$(soext)

alive() {
  kill -0 "$1" 2> /dev/null || return 1
  as=$(ps -o stat= -p "$1" 2> /dev/null)
  case $as in Z*) return 1 ;; esac
  return 0
}

# ---- the isolated headless config (research Pattern 2) -----------------------------------------
compose_capture_config() {
  cc_f=$1; cc_sys=$2
  {
    printf 'system_directory = "%s"\n' "$cc_sys"
    printf 'savefile_directory = "%s"\n' "$WORK/saves"
    printf 'savestate_directory = "%s"\n' "$WORK/states"
    printf 'screenshot_directory = "%s"\n' "$WORK/shots"
    printf 'libretro_directory = "%s"\n' "$WORK/cores"
    printf 'libretro_info_path = "%s"\n' "$WORK/cores"
    printf 'video_driver = "null"\n'
    printf 'audio_driver = "null"\n'
    printf 'input_driver = "null"\n'
    printf 'input_joypad_driver = "null"\n'
    printf 'menu_driver = "%s"\n' "$(fe_pin_val menu-driver)"
    printf 'config_save_on_exit = "false"\n'
    printf 'user_language = "0"\n'
    printf 'microphone_enable = "false"\n'
    printf 'network_cmd_enable = "false"\n'
    printf 'savestate_file_compression = "false"\n'
    printf 'video_vsync = "false"\n'
    printf 'video_threaded = "false"\n'
    printf 'audio_enable = "true"\n'
    printf 'log_verbosity = "true"\n'
    printf 'libretro_log_level = "1"\n'
  } > "$cc_f"
}

# ---- one bounded run: env -i allowlist, wall timeout, TERM, grace, KILL by pid, wait -----------
bounded_run() {
  br_t=$1; br_o=$2; br_e=$3; shift 3
  BR_KILLED=0
  set -- PATH="${PATH:-/usr/bin:/bin}" LC_ALL=C HOME="$WORK/h" TMPDIR="$WORK/tmp" \
    XDG_CONFIG_HOME="$WORK/h" XDG_DATA_HOME="$WORK/h/data" \
    XDG_CACHE_HOME="$WORK/h/cache" XDG_STATE_HOME="$WORK/h/state" "$@"
  if [ "$LANE_MODE" = selftest ]; then
    set -- IVS_CAPTURE_ST_FRAME="${IVS_CAPTURE_ST_FRAME:-}" \
      IVS_CAPTURE_ST_PCM="${IVS_CAPTURE_ST_PCM:-}" \
      IVS_CAPTURE_ST_MODE="${IVS_CAPTURE_ST_MODE:-good}" "$@"
  fi
  env -i "$@" > "$br_o" 2> "$br_e" &
  br_pid=$!
  br_i=0
  while alive "$br_pid"; do
    if [ "$br_i" -ge "$br_t" ]; then
      BR_KILLED=1
      kill -TERM "$br_pid" 2> /dev/null
      br_j=0
      while alive "$br_pid" && [ "$br_j" -lt "$GRACE" ]; do sleep 1; br_j=$((br_j + 1)); done
      alive "$br_pid" && kill -KILL "$br_pid" 2> /dev/null
      break
    fi
    sleep 1
    br_i=$((br_i + 1))
  done
  wait "$br_pid"; BR_STATUS=$?
}

# ---- cpu accounting from the POSIX times builtin (children line, either observed shape) -------
cpu_snapshot() { command times > "$1" 2> /dev/null; }
cpu_ms() {
  sed -n 2p "$1" | awk '
    function secs(f,   a) {
      if (f !~ /^[0-9]+m[0-9]+([.][0-9]+)?s$/) return -1
      split(f, a, /[ms]/)
      return a[1] * 60000 + a[2] * 1000
    }
    { u = secs($1); s = secs($2)
      if (u < 0 || s < 0 || NF != 2) { print 0; exit }
      printf "%.0f\n", u + s }'
}
cpu_delta() {
  cd_a=$(cpu_ms "$1"); cd_b=$(cpu_ms "$2")
  # Monotonic by construction: cpu_snapshot runs the POSIX `times` builtin in this same shell for both
  # snapshots, its children line is cumulative, and cpu_ms maps an unparseable line to 0, so the same
  # line shape parses or fails for both and cd_b >= cd_a always. The old negative clamp guarded an
  # impossible state (review WR-11).
  printf '%s\n' "$((cd_b - cd_a))"
}

# ---- the media content-path guard: the helper's refusal, named by the lane --------------------
content_path_guard() {
  cg_name=$1; cg_root=$2
  cg_out=$(sh "$CHECK" --content-path "$cg_name" "$cg_root" 2>&1); cg_rc=$?
  [ "$cg_rc" -eq 0 ] || no_go capture-content-path-refused "$cg_name"
}

# ---- a helper finding becomes the lane's named no-go ------------------------------------------
no_go_from_helper() {
  nh_line=$(printf '%s\n' "$1" | awk '/^-- FAIL / { print; exit }')
  [ -n "$nh_line" ] || no_go capture-decoder-unavailable "the helper printed no finding"
  nh_tok=${nh_line#-- FAIL }
  nh_tok=${nh_tok%%:*}
  nh_det=${nh_line#*: }
  nh_det=${nh_det# }
  no_go "$nh_tok" "$nh_det"
}

# ---- the three rungs (plan 96-03, CAP-03, D-96-02) --------------------------------------------
# The runner rung: the runner's own frame-k stream (`--video-raw`) and PCM (`--audio-wav`) for the
# authored scenarios. In the selftest, IVS_CAPTURE_RUNNER_DIR supplies the two outputs instead of
# running the binary; a missing stand-in is the same named failure as a runner that did not run.
runner_rung() {
  ru_dir=$1
  mkdir -p "$ru_dir" || internal 'cannot make the attempt directory'
  if [ "$LANE_MODE" = selftest ] && [ -n "${IVS_CAPTURE_RUNNER_DIR:-}" ]; then
    [ -f "$IVS_CAPTURE_RUNNER_DIR/runner.raw" ] && [ -f "$IVS_CAPTURE_RUNNER_DIR/runner.wav" ] \
      || no_go capture-runner-unavailable "the runner stand-in"
    cp "$IVS_CAPTURE_RUNNER_DIR/runner.raw" "$ru_dir/runner.raw" \
      || no_go capture-runner-unavailable "runner.raw copy"
    cp "$IVS_CAPTURE_RUNNER_DIR/runner.wav" "$ru_dir/runner.wav" \
      || no_go capture-runner-unavailable "runner.wav copy"
    return 0
  fi
  ru_run=$ROOT/build/release/runner/ivs-run
  [ -x "$ru_run" ] || no_go capture-runner-unavailable "$ru_run"
  ru_scen_frame=$(pin_val scenario-frame)
  ru_scen_pcm=$(pin_val scenario-pcm)
  [ -n "$ru_scen_frame" ] && [ -n "$ru_scen_pcm" ] || internal 'the capture pin names no runner scenario'
  bounded_run "$co_bound" "$ru_dir/runner-frame.out" "$ru_dir/runner-frame.err" \
    "$ru_run" --content-dir "$ROOT/build/release/images" \
    --video-raw "$ru_dir/runner.raw" "$ROOT/data/scenarios/$ru_scen_frame.ivss"
  attempt_bound runner-frame
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "runner frame run exceeded ${co_bound}s"
  [ "$BR_STATUS" -eq 0 ] || no_go capture-runner-unavailable "runner frame run exited $BR_STATUS"
  bounded_run "$co_bound" "$ru_dir/runner-pcm.out" "$ru_dir/runner-pcm.err" \
    "$ru_run" --content-dir "$ROOT/build/release/images" \
    --audio-wav "$ru_dir/runner.wav" "$ROOT/data/scenarios/$ru_scen_pcm.ivss"
  attempt_bound runner-pcm
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "runner pcm run exceeded ${co_bound}s"
  [ "$BR_STATUS" -eq 0 ] || no_go capture-runner-unavailable "runner pcm run exited $BR_STATUS"
}

# The callback rung: the staged release probe prints the module's one palette, hashes the aligned
# frame's index rows and summarizes the PCM. IVS_CAPTURE_PROBE_DIR supplies the three outputs in the
# selftest. A probe that exits non-zero without a line is capture-callback-unavailable, never a skip.
callback_rung() {
  cb_dir=$1
  mkdir -p "$cb_dir" || internal 'cannot make the attempt directory'
  if [ "$LANE_MODE" = selftest ] && [ -n "${IVS_CAPTURE_PROBE_DIR:-}" ]; then
    for cb_f in palette.ids probe-frame.txt probe-pcm.txt; do
      [ -f "$IVS_CAPTURE_PROBE_DIR/$cb_f" ] || no_go capture-callback-unavailable "the probe stand-in $cb_f"
      cp "$IVS_CAPTURE_PROBE_DIR/$cb_f" "$cb_dir/$cb_f" || no_go capture-callback-unavailable "$cb_f copy"
    done
    return 0
  fi
  cb_probe=$ROOT/build/release/tests/ivs_libretro_probe
  [ -x "$cb_probe" ] || no_go capture-callback-unavailable "$cb_probe"
  cb_aligned=$(pin_val frame-aligned-index)
  cb_distinct=$(pin_val frame-distinct-min)
  [ -n "$cb_aligned" ] && [ -n "$cb_distinct" ] \
    || internal 'the capture pin names no aligned index or distinct floor'
  bounded_run "$co_bound" "$cb_dir/palette.ids" "$cb_dir/palette.err" \
    "$cb_probe" "$co_mod" --mode palette
  attempt_bound callback-palette
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "palette probe exceeded ${co_bound}s"
  { [ "$BR_STATUS" -eq 0 ] && [ -s "$cb_dir/palette.ids" ]; } || no_go capture-callback-unavailable "palette probe"
  bounded_run "$co_bound" "$cb_dir/probe-frame.txt" "$cb_dir/probe-frame.err" \
    "$cb_probe" "$co_mod" "$WORK/sys2" "$WORK/content/$co_frame_content" \
    --mode capture-k --frame-index "$cb_aligned" --max-frames "$((cb_aligned + 1))" --distinct-min "$cb_distinct"
  attempt_bound callback-frame
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "frame probe exceeded ${co_bound}s"
  { [ "$BR_STATUS" -eq 0 ] && [ -s "$cb_dir/probe-frame.txt" ]; } || no_go capture-callback-unavailable "frame probe"
  bounded_run "$co_bound" "$cb_dir/probe-pcm.txt" "$cb_dir/probe-pcm.err" \
    "$cb_probe" "$co_mod" "$WORK/sys" "$WORK/content/$co_pcm_content" \
    --mode capture-k --pcm --max-frames "$co_frames" --distinct-min "$cb_distinct"
  attempt_bound callback-pcm
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "pcm probe exceeded ${co_bound}s"
  { [ "$BR_STATUS" -eq 0 ] && [ -s "$cb_dir/probe-pcm.txt" ]; } || no_go capture-callback-unavailable "pcm probe"
}

# The frontend rung: one frame image at a pinned frame index. The 180-frame PCM run stays in
# capture_attempt. In the selftest, IVS_CAPTURE_ST_FRAME_ALIGNED / _MISALIGNED pick the stand-in PNG
# for the role, so the fake AppRun copies the right one.
frontend_frame_rung() {
  ff_index=$1; ff_png=$2; ff_role=$3
  ff_pick=
  if [ "$LANE_MODE" = selftest ]; then
    case $ff_role in
      aligned) ff_pick=${IVS_CAPTURE_ST_FRAME_ALIGNED:-${IVS_CAPTURE_ST_FRAME:-}} ;;
      misaligned) ff_pick=${IVS_CAPTURE_ST_FRAME_MISALIGNED:-${IVS_CAPTURE_ST_FRAME:-}} ;;
    esac
  fi
  ff_save=${IVS_CAPTURE_ST_FRAME:-}
  [ -n "$ff_pick" ] && IVS_CAPTURE_ST_FRAME=$ff_pick
  bounded_run "$co_bound" "$ff_png.out" "$ff_png.err" "$SQ/AppRun" -v \
    -c "$WORK/frame.cfg" -L "$co_mod" "$WORK/content/$co_frame_content" \
    "--max-frames=$ff_index" --max-frames-ss "--max-frames-ss-path=$ff_png" \
    "--log-file=$ff_png.log"
  attempt_bound frontend-$ff_role
  ff_rc=$BR_STATUS; ff_killed=$BR_KILLED
  IVS_CAPTURE_ST_FRAME=$ff_save
  [ "$ff_killed" = 1 ] && no_go capture-timeout "frontend frame run ($ff_role) exceeded ${co_bound}s"
  [ "$ff_rc" -eq 0 ] || no_go capture-frontend-unrunnable "frontend frame run ($ff_role) exited $ff_rc"
  # The frontend log's max-frames line proves the runloop reached --max-frames=$ff_index, so the image
  # is the one asked for. The delivered index itself is not observable (every frontend frame is F-S1),
  # so the record states the aligned rung is index-invariant within the idle window and the misaligned
  # control is the index-sensitivity proof (review WR-04). The line is read from the pin, never typed.
  ff_bound=$(pin_val frontend-log-bound)
  [ -n "$ff_bound" ] || internal 'the capture pin names no frontend log bound line'
  grep -q -F "$ff_bound" "$ff_png.log" 2> /dev/null \
    || no_go capture-frontend-bound "frontend frame run ($ff_role) did not log the --max-frames=$ff_index bound"
}

# Check the attempt bound after every bounded run (review WR-07). Each run has its own timeout, but
# a uniformly slow attempt (eight runs near the per-run bound) could otherwise run past the workflow's
# 15-minute job timeout before the post-attempt check fires. Called immediately after each run, so the
# attempt drops with the named capture-timeout line while the job can still print it.
attempt_bound() {
  ab_rung=$1
  ab_now=$(date +%s)
  ab_wall=$((ab_now - ATTEMPT_START_WALL))
  cpu_snapshot "$WORK/attempt.cpu.now"
  ab_cpu_ms=$(cpu_delta "$ATTEMPT_CPU_BEFORE" "$WORK/attempt.cpu.now")
  ab_cpu=$((ab_cpu_ms / 1000))
  [ "$ab_wall" -le "$ATTEMPT_S" ] \
    || no_go capture-timeout "attempt $ATTEMPT_NO $ab_rung wall=${ab_wall}s bound=${ATTEMPT_S}s"
  [ "$ab_cpu" -le "$ATTEMPT_CPU_S" ] \
    || no_go capture-timeout "attempt $ATTEMPT_NO $ab_rung cpu=${ab_cpu}s bound=${ATTEMPT_CPU_S}s"
}

# One capture attempt: the three rungs, the aligned and misaligned comparisons and the PCM
# comparison, all judged from the pin's indices and the committed independent literal. The last
# attempt's measured values land in CA_* for the one-line print.
capture_attempt() {
  ca_dir=$1
  mkdir -p "$ca_dir" || internal 'cannot make the attempt directory'
  ca_aligned=$(pin_val frame-aligned-index)
  ca_mis_run=$(pin_val frame-misaligned-runner-index)
  ca_mis_fe=$(pin_val frame-misaligned-frontend-index)
  ca_source=$(pin_val frame-aligned-source)
  for ca_v in "$ca_aligned" "$ca_mis_run" "$ca_mis_fe"; do
    case $ca_v in '' | *[!0-9]*) internal 'the capture pin names no aligned/misaligned index' ;; esac
  done
  [ -n "$ca_source" ] || internal 'the capture pin names no aligned source'

  runner_rung "$ca_dir"
  attempt_bound runner
  callback_rung "$ca_dir"
  attempt_bound callback
  # The callback's delivered frame count is observable in its one line and must equal the requested
  # --max-frames (the aligned index plus one), so the selected frame is bounded to the intended index
  # (review WR-04). The PCM probe's video deliveries must equal the pin's frame budget.
  ca_callback_frames=$(sed -n 's/^-- libretro-capture-k .* frames=\([0-9][0-9]*\).*$/\1/p' "$ca_dir/probe-frame.txt" | head -n 1)
  [ -n "$ca_callback_frames" ] || no_go capture-callback-unavailable "no frame count in probe-frame.txt"
  [ "$ca_callback_frames" = "$((ca_aligned + 1))" ] \
    || no_go capture-callback-frames "frame probe delivered=$ca_callback_frames want=$((ca_aligned + 1))"
  ca_callback_pcm_frames=$(sed -n 's/^-- libretro-capture-k .* frames=\([0-9][0-9]*\).*$/\1/p' "$ca_dir/probe-pcm.txt" | head -n 1)
  [ -n "$ca_callback_pcm_frames" ] || no_go capture-callback-unavailable "no frame count in probe-pcm.txt"
  [ "$ca_callback_pcm_frames" = "$co_frames" ] \
    || no_go capture-callback-frames "pcm probe delivered=$ca_callback_pcm_frames want=$co_frames"
  frontend_frame_rung "$ca_aligned" "$ca_dir/frame-aligned.png" aligned
  attempt_bound frontend-aligned
  frontend_frame_rung "$ca_mis_fe" "$ca_dir/frame-misaligned.png" misaligned
  attempt_bound frontend-misaligned

  # The aligned PNG is decoded with the existing --frame mode for the frames/distinct fields and the
  # distinct floor, so a uniform capture still fails capture-frame-uniform.
  ca_frame_out=$(sh "$CHECK" --frame "$ca_dir/frame-aligned.png" 2>&1); ca_frame_rc=$?
  [ "$ca_frame_rc" -eq 0 ] || no_go_from_helper "$ca_frame_out"
  ca_frame_geom=$(printf '%s\n' "$ca_frame_out" | sed -n 's/^size=\([0-9][0-9]*x[0-9][0-9]*\) distinct=.*$/\1/p' | head -n 1)
  ca_frame_distinct=$(printf '%s\n' "$ca_frame_out" | sed -n 's/^size=[0-9][0-9]*x[0-9][0-9]* distinct=\([0-9][0-9]*\)$/\1/p' | head -n 1)
  [ -n "$ca_frame_geom" ] && [ -n "$ca_frame_distinct" ] || internal 'the frame decoder printed no measurement'

  # The existing 180-frame frontend PCM run stays; the retained --pcm decode runs before the summary
  # comparison, so an all-zero stream is still capture-pcm-silent.
  bounded_run "$co_bound" "$ca_dir/pcm.out" "$ca_dir/pcm.err" "$SQ/AppRun" -v \
    -c "$WORK/pcm.cfg" -L "$co_mod" "$WORK/content/$co_pcm_content" \
    "--max-frames=$co_frames" "--record=$ca_dir/pcm.wav" "--log-file=$ca_dir/pcm.log"
  attempt_bound frontend-pcm
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "pcm run exceeded ${co_bound}s"
  [ "$BR_STATUS" -eq 0 ] || no_go capture-frontend-unrunnable "pcm run exited $BR_STATUS"
  attempt_bound frontend-pcm
  ca_pcm_out=$(sh "$CHECK" --pcm "$ca_dir/pcm.wav" 2>&1); ca_pcm_rc=$?
  [ "$ca_pcm_rc" -eq 0 ] || no_go_from_helper "$ca_pcm_out"
  ca_pcm_peak=$(printf '%s\n' "$ca_pcm_out" | sed -n 's/^peak=\([0-9][0-9]*\)$/\1/p' | head -n 1)
  [ -n "$ca_pcm_peak" ] || internal 'the PCM decoder printed no peak'

  # The aligned comparison: the runner must equal the committed literal, the callback must equal the
  # runner, and the frontend must equal the runner. Each failure names both hashes.
  ca_runner_out=$(sh "$CHECK" --slot-frame "$ca_dir/runner.raw" "$ca_aligned" 2>&1); ca_runner_rc=$?
  [ "$ca_runner_rc" -eq 0 ] || no_go_from_helper "$ca_runner_out"
  ca_runner_sha=$(printf '%s\n' "$ca_runner_out" | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  ca_runner_uniform=$(printf '%s\n' "$ca_runner_out" | sed -n 's/^.* uniform=\([0-9][0-9]*\) displayed=.*$/\1/p' | head -n 1)
  [ -n "$ca_runner_sha" ] || internal 'the slot decoder printed no hash'

  ca_expect_out=$(sh "$CHECK" --expect-frame "$ca_source" 2>&1); ca_expect_rc=$?
  [ "$ca_expect_rc" -eq 0 ] || no_go_from_helper "$ca_expect_out"
  ca_expect_sha=$(printf '%s\n' "$ca_expect_out" | sed -n 's/^sha256=\([0-9a-f][0-9a-f]*\)$/\1/p' | head -n 1)
  [ -n "$ca_expect_sha" ] || internal 'the literal reader printed no hash'

  ca_callback_sha=$(sed -n 's/^-- libretro-capture-k .* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' "$ca_dir/probe-frame.txt" | head -n 1)
  [ -n "$ca_callback_sha" ] || no_go capture-callback-unavailable "no frame hash in probe-frame.txt"
  ca_callback_uniform=$(sed -n 's/^-- libretro-capture-k .* uniform=\([0-9][0-9]*\) .*$/\1/p' "$ca_dir/probe-frame.txt" | head -n 1)

  ca_frontend_out=$(sh "$CHECK" --index-plane "$ca_dir/frame-aligned.png" "$ca_dir/palette.ids" "$ca_aligned" 2>&1); ca_frontend_rc=$?
  [ "$ca_frontend_rc" -eq 0 ] || no_go_from_helper "$ca_frontend_out"
  ca_frontend_sha=$(printf '%s\n' "$ca_frontend_out" | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  ca_frontend_uniform=$(printf '%s\n' "$ca_frontend_out" | sed -n 's/^.* uniform=\([0-9][0-9]*\) colours=.*$/\1/p' | head -n 1)
  [ -n "$ca_frontend_sha" ] || internal 'the palette mapper printed no hash'

  [ "$ca_runner_sha" = "$ca_expect_sha" ] \
    || no_go capture-aligned-mismatch "runner=$ca_runner_sha expect=$ca_expect_sha"
  [ "$ca_callback_sha" = "$ca_runner_sha" ] \
    || no_go capture-callback-mismatch "callback=$ca_callback_sha runner=$ca_runner_sha"
  [ "$ca_frontend_sha" = "$ca_runner_sha" ] \
    || no_go capture-aligned-mismatch "frontend=$ca_frontend_sha runner=$ca_runner_sha"

  # The misaligned image must also be a real frame: --frame enforces the geometry and distinct floor,
  # so an all-black misaligned capture fails capture-frame-uniform instead of merely comparing unequal
  # to the runner (review WR-03).
  ca_mis_frame_out=$(sh "$CHECK" --frame "$ca_dir/frame-misaligned.png" 2>&1); ca_mis_frame_rc=$?
  [ "$ca_mis_frame_rc" -eq 0 ] || no_go_from_helper "$ca_mis_frame_out"

  # The misaligned control (D-96-03): runner frame k versus frontend frame k+1 must mismatch. A
  # runner frame that equals the aligned frame is vacuous; a comparison that matches fails by name.
  ca_mis_run_out=$(sh "$CHECK" --slot-frame "$ca_dir/runner.raw" "$ca_mis_run" 2>&1); ca_mis_run_rc=$?
  [ "$ca_mis_run_rc" -eq 0 ] || no_go_from_helper "$ca_mis_run_out"
  ca_mis_run_sha=$(printf '%s\n' "$ca_mis_run_out" | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  [ -n "$ca_mis_run_sha" ] || internal 'the slot decoder printed no misaligned hash'
  [ "$ca_mis_run_sha" = "$ca_runner_sha" ] \
    && no_go capture-misaligned-vacuous "runner frame $ca_mis_run equals frame $ca_aligned"

  ca_mis_fe_out=$(sh "$CHECK" --index-plane "$ca_dir/frame-misaligned.png" "$ca_dir/palette.ids" "$ca_mis_fe" 2>&1); ca_mis_fe_rc=$?
  [ "$ca_mis_fe_rc" -eq 0 ] || no_go_from_helper "$ca_mis_fe_out"
  ca_mis_fe_sha=$(printf '%s\n' "$ca_mis_fe_out" | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  [ -n "$ca_mis_fe_sha" ] || internal 'the palette mapper printed no misaligned hash'
  ca_cmp_out=$(sh "$CHECK" --compare-frames "$ca_mis_run_sha" "$ca_mis_fe_sha" 2>&1); ca_cmp_rc=$?
  { [ "$ca_cmp_rc" -eq 1 ] && printf '%s\n' "$ca_cmp_out" | grep -qx 'compare=mismatch'; } \
    || no_go capture-misaligned-matched "runner=$ca_mis_run_sha frontend=$ca_mis_fe_sha"

  # The PCM comparison is against the callback's summary, under the pin's named tolerances.
  ca_pcm_frames=$(sed -n 's/^-- libretro-capture-k .* pcm-frames=\([0-9][0-9]*\) .*$/\1/p' "$ca_dir/probe-pcm.txt" | head -n 1)
  ca_pcm_peak_cb=$(sed -n 's/^-- libretro-capture-k .* pcm-peak=\([0-9][0-9]*\) .*$/\1/p' "$ca_dir/probe-pcm.txt" | head -n 1)
  ca_pcm_first=$(sed -n 's/^-- libretro-capture-k .* pcm-first-nonzero=\(-\{0,1\}[0-9][0-9]*\)$/\1/p' "$ca_dir/probe-pcm.txt" | head -n 1)
  { [ -n "$ca_pcm_frames" ] && [ -n "$ca_pcm_peak_cb" ] && [ -n "$ca_pcm_first" ]; } \
    || no_go capture-callback-unavailable "no PCM summary in probe-pcm.txt"
  ca_pcm_cmp_out=$(sh "$CHECK" --pcm-compare "$ca_dir/pcm.wav" "$ca_pcm_frames" "$ca_pcm_peak_cb" "$ca_pcm_first" 2>&1)
  ca_pcm_cmp_rc=$?
  [ "$ca_pcm_cmp_rc" -eq 0 ] || no_go_from_helper "$ca_pcm_cmp_out"

  # The runner PCM summary is printed (stderr), not compared; it names no owner content.
  ca_runner_pcm_out=$(sh "$CHECK" --pcm-summary "$ca_dir/runner.wav" 2>&1); ca_runner_pcm_rc=$?
  [ "$ca_runner_pcm_rc" -eq 0 ] || no_go_from_helper "$ca_runner_pcm_out"
  printf 'capture-lane: runner pcm: %s\n' "$ca_runner_pcm_out" >&2

  CA_FRAME_GEOM=$ca_frame_geom
  CA_FRAME_DISTINCT=$ca_frame_distinct
  CA_RUNNER_SHA=$ca_runner_sha
  CA_CALLBACK_SHA=$ca_callback_sha
  CA_FRONTEND_SHA=$ca_frontend_sha
  # The runner and callback figures count uniform frames over the whole run; the frontend figure
  # classifies the one aligned PNG, so the three fields are not three run counts (review WR-06).
  CA_UNIFORM_RUNNER=$ca_runner_uniform
  CA_UNIFORM_CALLBACK=$ca_callback_uniform
  CA_UNIFORM_FRONTEND=$ca_frontend_uniform
  CA_CALLBACK_FRAMES=$ca_callback_frames
  CA_PCM_PEAK=$ca_pcm_peak
}

# ---- the cost decision (plan 96-03, CAP-03, D-96-04) ------------------------------------------
# The median of three attempts against the pin's frozen bounds. The median is the second of the
# three sorted values. An over-bound median prints exactly one stdout line and returns 1; the
# orchestration exits on a non-zero return.
cost_decision() {
  cd_w=$(printf '%s\n%s\n%s\n' "$1" "$2" "$3" | sort -n | sed -n 2p)
  cd_c=$(printf '%s\n%s\n%s\n' "$4" "$5" "$6" | sort -n | sed -n 2p)
  COST_WALL=$cd_w
  COST_CPU=$cd_c
  cd_wb=$(limit attempt-s)
  cd_cb=$(limit attempt-cpu-s)
  if [ "$cd_w" -gt "$cd_wb" ] || [ "$cd_c" -gt "$cd_cb" ]; then
    printf 'lane=no-go cost=wall=%ss cpu=%ss\n' "$cd_w" "$cd_c"
    return 1
  fi
  return 0
}

# ---- the orchestration: the selftest and the default path share this one function -------------
# capture_orchestration <selftest|real>
capture_orchestration() {
  co_mode=$1
  LANE_MODE=$co_mode
  # IVS_CAPTURE_PIN is selftest-only (see the assignment at the top): a subshell that exports it must
  # be able to point the orchestration at its scratch pin, so re-read it here.
  [ -n "${IVS_CAPTURE_PIN:-}" ] && CAP_PIN=$IVS_CAPTURE_PIN
  # The TERM grace period is the frontend pin's `limit grace-s`, not an empty value: an empty value
  # makes `[ "$br_j" -lt "" ]` an error (false) in sh and dash, so KILL follows TERM with no wait and
  # a frontend flushing its log/PNG/WAV is killed mid-write (review WR-01).
  GRACE=$(fe_limit grace-s)
  case $GRACE in
    '' | *[!0-9]* | 0) internal 'the frontend pin names no positive limit grace-s' ;;
  esac
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/ivs-capture.XXXXXX" 2> /dev/null) || internal 'cannot make a scratch tree'
  trap 'rm -rf "$WORK"' EXIT
  trap 'exit 1' HUP INT TERM
  mkdir -p "$WORK/h" "$WORK/tmp" "$WORK/saves" "$WORK/states" "$WORK/shots" \
    "$WORK/cores" "$WORK/content" "$WORK/sys" "$WORK/sys2" || internal 'cannot make the tree'

  # (1) host class: the current host must be the platform the pinned artifact names, and that class
  # must be a pinned frontend-lane row. IVS_CAPTURE_HOST_CLASS is selftest-only.
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_HOST_CLASS:-}" ]; then
    co_hc=$IVS_CAPTURE_HOST_CLASS
  else
    co_hc=$(host_class) || no_go capture-host-class-unpinned "unknown host"
  fi
  co_want=$(capture_required_host_class) || internal 'the frontend URL names no host class'
  [ "$(fe_pin_rows host-class | grep -cx -- "$co_want")" -eq 1 ] \
    || internal "the artifact platform $co_want is not a pinned host class"
  [ "$co_hc" = "$co_want" ] || no_go capture-host-class-unpinned "$co_hc want $co_want"

  # (2) the frontend: a verified pinned artifact, or the selftest's fake frontend directory.
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_FRONTEND_DIR:-}" ]; then
    SQ=$IVS_CAPTURE_FRONTEND_DIR
    [ -x "$SQ/AppRun" ] || no_go capture-frontend-unrunnable "no executable AppRun in the fake frontend"
    co_fe_sha=$(cmake -E sha256sum "$SQ/AppRun" 2> /dev/null | awk '{ print $1 }')
    [ -n "$co_fe_sha" ] || internal 'cannot hash the fake frontend'
  elif [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_FRONTEND_ARCHIVE:-}" ]; then
    cp "$IVS_CAPTURE_FRONTEND_ARCHIVE" "$WORK/RetroArch.7z" 2> /dev/null \
      || no_go capture-extractor-unavailable "copy of the local archive"
    co_fe_sha=$(cmake -E sha256sum "$WORK/RetroArch.7z" 2> /dev/null | awk '{ print $1 }')
    [ "$co_fe_sha" = "$(pin_val frontend-sha256)" ] \
      || no_go capture-frontend-digest-mismatch "$co_fe_sha want $(pin_val frontend-sha256)"
    # The selftest never extracts; a matching archive is only the digest case's negative path.
    no_go capture-extractor-unavailable "selftest archive extraction is not exercised"
  else
    for co_t in curl 7z ldd; do
      command -v "$co_t" > /dev/null 2>&1 || no_go capture-extractor-unavailable "$co_t"
    done
    curl -fsSL -o "$WORK/RetroArch.7z" "$(pin_val frontend-url)" 2> "$WORK/curl.err" \
      || no_go capture-extractor-unavailable "curl fetch"
    co_fe_sha=$(cmake -E sha256sum "$WORK/RetroArch.7z" 2> /dev/null | awk '{ print $1 }')
    [ "$co_fe_sha" = "$(pin_val frontend-sha256)" ] \
      || no_go capture-frontend-digest-mismatch "$co_fe_sha want $(pin_val frontend-sha256)"
    co_app=$WORK/ra/RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage
    mkdir -p "$WORK/ra" || internal 'cannot make the extract tree'
    # Extract ONLY the named AppImage member (the archive also carries a 420 MB .home tree).
    7z x -y -o"$WORK/ra" "$WORK/RetroArch.7z" \
      "RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage" > /dev/null 2>&1 \
      || no_go capture-extractor-unavailable "7z"
    [ -f "$co_app" ] || no_go capture-extractor-unavailable "7z member"
    chmod +x "$co_app" 2> /dev/null || no_go capture-extractor-unavailable "chmod"
    if (cd "$WORK/ra/RetroArch-Linux-x86_64" && "$co_app" --appimage-extract > /dev/null 2>&1); then
      SQ=$WORK/ra/RetroArch-Linux-x86_64/squashfs-root
    else
      command -v unsquashfs > /dev/null 2>&1 || no_go capture-extractor-unavailable "unsquashfs"
      co_off=0; co_ok=0
      while :; do
        co_off=$(grep -abo 'hsqs' "$co_app" | awk -F: -v o="$co_off" '$1 >= o { print $1; exit }')
        [ -n "$co_off" ] || break
        if unsquashfs -s -o "$co_off" "$co_app" 2>&1 | grep -q 'Found a valid SQUASHFS'; then
          unsquashfs -o "$co_off" -d "$WORK/ra/RetroArch-Linux-x86_64/squashfs-root" "$co_app" > /dev/null 2>&1 \
            || no_go capture-extractor-unavailable "unsquashfs"
          co_ok=1
          break
        fi
        co_off=$((co_off + 1))
      done
      [ "$co_ok" = 1 ] || no_go capture-extractor-unavailable "unsquashfs"
      SQ=$WORK/ra/RetroArch-Linux-x86_64/squashfs-root
    fi
    [ -x "$SQ/AppRun" ] || no_go capture-extractor-unavailable "AppRun"
    co_ldd=$(ldd "$SQ/AppRun" 2>&1 || true)
    co_missing=$(printf '%s\n' "$co_ldd" | awk '/not found/ { print $1 }' | tr '\n' ' ')
    [ -z "$co_missing" ] || no_go capture-frontend-unrunnable "missing libraries: $co_missing"
  fi

  # (3) the version query: the first execution of the frontend.
  limit_or_die attempt-s co_bound
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_ST_BOUND_S:-}" ]; then
    co_bound=$IVS_CAPTURE_ST_BOUND_S
  fi
  bounded_run "$co_bound" "$WORK/ver.out" "$WORK/ver.err" "$SQ/AppRun" --version
  [ "$BR_KILLED" = 1 ] && no_go capture-timeout "version query exceeded ${co_bound}s"
  [ "$BR_STATUS" -eq 0 ] || no_go capture-frontend-unrunnable "version query exited $BR_STATUS"
  co_ver=$(sed -n 's/.*Version: *\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' "$WORK/ver.out" "$WORK/ver.err" | head -n 1)
  [ -n "$co_ver" ] || no_go capture-frontend-unrunnable "the frontend printed no version"
  [ "$(fe_pin_rows frontend-version | grep -cx -- "$co_ver")" -ge 1 ] \
    || no_go frontend-version-unpinned "$co_ver"

  # (4) the release module: the exact file tools/release.sh packages, or the selftest's module.
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_SKIP_BUILD:-}" ]; then
    [ -n "${IVS_CAPTURE_MODULE:-}" ] && [ -f "$IVS_CAPTURE_MODULE" ] \
      || no_go capture-module-missing "the selftest module"
    cp "$IVS_CAPTURE_MODULE" "$WORK/cores/ivs_retro_libretro.$SOEXT" || internal 'cannot copy the module'
  else
    cmake --preset release > "$WORK/configure.log" 2>&1 || no_go capture-release-build-failed "cmake --preset release"
    cmake --build --preset release > "$WORK/build.log" 2>&1 || no_go capture-release-build-failed "cmake --build --preset release"
    co_mod_src=$ROOT/build/release/host/ivs_retro_libretro.$SOEXT
    co_info_src=$ROOT/build/release/host/ivs_retro_libretro.info
    [ -f "$co_mod_src" ] || no_go capture-module-missing "$co_mod_src"
    [ -f "$co_info_src" ] || no_go capture-module-missing "$co_info_src"
    cp "$co_mod_src" "$WORK/cores/ivs_retro_libretro.$SOEXT" || internal 'cannot copy the module'
    cp "$co_info_src" "$WORK/cores/ivs_retro_libretro.info" || internal 'cannot copy the info'
  fi
  co_mod=$WORK/cores/ivs_retro_libretro.$SOEXT
  co_mod_sha=$(cmake -E sha256sum "$co_mod" 2> /dev/null | awk '{ print $1 }')
  [ -n "$co_mod_sha" ] || internal 'cannot hash the staged module'

  # (5) the authored media: every bare built-image name is validated against the lane's own content
  # directory BEFORE any open or copy (SC4/D-95-06, review WR-02), then copied from the release images
  # (or the selftest media directory), then each row's measured digest is verified (review WR-08).
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_MEDIA_DIR:-}" ]; then
    co_media_src=$IVS_CAPTURE_MEDIA_DIR
  else
    co_media_src=$ROOT/build/release/images
  fi
  co_media_names=$(pin_rows media | awk '{ print $3 }')
  co_frame_content=$(media_built lamp-tone)
  co_pcm_content=$(media_built diag-ctrl-psg-1)
  co_exec1=$(media_built boot-stub)
  co_exec2=$(media_built boot-stub-2)
  for co_name in $co_media_names "$co_frame_content" "$co_pcm_content" "$co_exec1" "$co_exec2"; do
    content_path_guard "$co_name" "$WORK/content"
  done
  for co_name in $co_media_names; do
    [ -f "$co_media_src/$co_name" ] || no_go capture-media-missing "$co_name"
    cp "$co_media_src/$co_name" "$WORK/content/$co_name" || internal 'cannot copy the media'
  done
  for co_name in $co_media_names; do
    co_want_sha=$(media_sha "$co_name")
    case $co_want_sha in
      '' | -) internal "the pin names no measured digest for $co_name" ;;
    esac
    co_got_sha=$(cmake -E sha256sum "$WORK/content/$co_name" 2> /dev/null | awk '{ print $1 }')
    [ -n "$co_got_sha" ] || internal "cannot hash the media $co_name"
    [ "$co_got_sha" = "$co_want_sha" ] \
      || no_go capture-media-digest-mismatch "$co_name got=$co_got_sha want=$co_want_sha"
  done
  cp "$WORK/content/$co_exec2" "$WORK/sys2/exec.bin" || no_go capture-media-missing "$co_exec2"
  cp "$WORK/content/$co_exec1" "$WORK/sys/exec.bin" || no_go capture-media-missing "$co_exec1"

  # (6) two isolated configs and two distinct system directories (D-95-03).
  compose_capture_config "$WORK/frame.cfg" "$WORK/sys2"
  compose_capture_config "$WORK/pcm.cfg" "$WORK/sys"
  compose_capture_config "$WORK/stub.cfg" "$WORK/sys"

  # (7) the capture attempts: the runner, callback and frontend rungs, the aligned/misaligned
  # comparisons and the PCM comparison, each attempt measured. The pin's attempt count is three; the
  # median of the three wall/cpu pairs decides the cost gate. The build, fetch, extract and stub
  # control stay outside this bound.
  limit_or_die frames co_frames
  limit_or_die attempt-s co_attempt_s
  limit_or_die attempt-cpu-s co_attempt_cpu
  limit_or_die attempts co_attempts
  [ "$co_attempts" -eq 3 ] || internal 'the capture pin names an attempt count other than 3'
  ca_walls=
  ca_cpus=
  co_i=0
  while [ "$co_i" -lt "$co_attempts" ]; do
    co_i=$((co_i + 1))
    co_dir=$WORK/a$co_i
    mkdir -p "$co_dir" || internal 'cannot make the attempt directory'
    co_wall0=$(date +%s)
    cpu_snapshot "$co_dir/cpu.before"
    ATTEMPT_NO=$co_i
    ATTEMPT_START_WALL=$co_wall0
    ATTEMPT_CPU_BEFORE=$co_dir/cpu.before
    ATTEMPT_S=$co_attempt_s
    ATTEMPT_CPU_S=$co_attempt_cpu
    capture_attempt "$co_dir"
    co_wall1=$(date +%s)
    cpu_snapshot "$co_dir/cpu.after"
    co_cpu_ms=$(cpu_delta "$co_dir/cpu.before" "$co_dir/cpu.after")
    co_wall=$((co_wall1 - co_wall0))
    co_cpu=$((co_cpu_ms / 1000))
    [ "$co_wall" -le "$co_attempt_s" ] \
      || no_go capture-timeout "attempt $co_i wall=${co_wall}s bound=${co_attempt_s}s"
    [ "$co_cpu" -le "$co_attempt_cpu" ] \
      || no_go capture-timeout "attempt $co_i cpu=${co_cpu}s bound=${co_attempt_cpu}s"
    ca_walls="$ca_walls $co_wall"
    ca_cpus="$ca_cpus $co_cpu"
  done
  # shellcheck disable=SC2086
  cost_decision $ca_walls $ca_cpus || exit 1

  # (8) the stub: built (or the selftest's sentinel file), refused by name, then run once as the
  # zero-capture control. The refusal is the gate's verdict; the run is the proof it delivers nothing.
  if [ "$co_mode" = selftest ] && [ -n "${IVS_CAPTURE_SKIP_BUILD:-}" ]; then
    co_stub=${IVS_CAPTURE_STUB_MODULE:-}
  else
    cmake --build --preset release --target ivs_capture_stub > "$WORK/stub-build.log" 2>&1 \
      || no_go capture-release-build-failed "ivs_capture_stub"
    co_stub=$ROOT/build/release/tests/ivs_capture_stub.$SOEXT
  fi
  [ -n "$co_stub" ] && [ -f "$co_stub" ] || no_go capture-module-missing "the stub module"
  co_stub_out=$(sh "$CHECK" --module-is-stub "$co_stub" 2>&1)
  case $co_stub_out in
    module=stub) printf 'capture-lane: stub refusal: capture-stub-module\n' >&2 ;;
    *) no_go capture-stub-module "the stub target does not carry the sentinel" ;;
  esac
  # The stub delivers no frames, so the frontend never reaches a frame budget and never exits on its
  # own. A short bound and a small budget make the timeout the EXPECTED outcome; the observation is
  # that no image was written. A stub that exits cleanly is also fine. Either way the run must have
  # started (its log names the core), so a stub that never ran is a named failure, not a silent pass.
  # Both values are read from the pin, never typed here (D-95-08, review WR-05).
  limit_or_die stub-s stub_bound
  limit_or_die stub-frames stub_frames
  bounded_run "$stub_bound" "$WORK/stub.out" "$WORK/stub.err" "$SQ/AppRun" -v \
    -c "$WORK/stub.cfg" -L "$co_stub" "$WORK/content/$co_frame_content" \
    "--max-frames=$stub_frames" --max-frames-ss "--max-frames-ss-path=$WORK/stub.png" \
    "--log-file=$WORK/stub.log"
  if [ "$BR_KILLED" = 0 ] && [ "$BR_STATUS" -ne 0 ]; then
    no_go capture-frontend-unrunnable "stub run exited $BR_STATUS"
  fi
  [ -s "$WORK/stub.log" ] || no_go capture-stub-unreadable "the stub run wrote no log"
  grep -q -F "$(basename "$co_stub")" "$WORK/stub.log" 2> /dev/null \
    || no_go capture-stub-unreadable "the stub log does not name the core"
  if [ -s "$WORK/stub.png" ]; then
    no_go capture-stub-produced-frame "the stub produced an image"
  fi
  co_zc_out=$(sh "$CHECK" --zero-capture 0 2>&1); co_zc_rc=$?
  case $co_zc_out in
    *capture-zero-capture*) printf 'capture-lane: zero-capture control: %s\n' "$(printf '%s\n' "$co_zc_out" | sed -n '1p')" >&2 ;;
    *) no_go capture-zero-capture-unmeasured "the zero-capture control did not run" ;;
  esac
  [ "$co_zc_rc" -ne 0 ] || no_go capture-stub-produced-frame "the zero-capture control passed"

  # (9) exactly one stdout line. The three rung hashes are the measured values the phase record
  # copies; the medians are the pin's 3-attempt cost decision.
  printf 'capture=judged frontend=%s frontend-version=%s host-class=%s frontend-sha256=%s module-sha256=%s aligned=match misaligned=mismatch pcm-compare=match uniform-runner=%s uniform-callback=%s uniform-frontend=%s callback-frames=%s frontend-bound=reached runner-frame-sha256=%s callback-frame-sha256=%s frontend-frame-sha256=%s frames=%s distinct=%s pcm-peak=%s stub=refused zero-capture=fail attempts=%s wall-s=%s cpu-s=%s\n' \
    "$(fe_pin_val frontend-name)" "$co_ver" "$co_hc" "$co_fe_sha" "$co_mod_sha" \
    "$CA_UNIFORM_RUNNER" "$CA_UNIFORM_CALLBACK" "$CA_UNIFORM_FRONTEND" \
    "$CA_CALLBACK_FRAMES" "$CA_RUNNER_SHA" "$CA_CALLBACK_SHA" "$CA_FRONTEND_SHA" \
    "$CA_FRAME_GEOM" "$CA_FRAME_DISTINCT" "$CA_PCM_PEAK" "$co_attempts" "$COST_WALL" "$COST_CPU"
  exit 0
}

# ---- --dry-run: the exact command lines and pin values, nothing executed ----------------------
dry_run() {
  dw=$(mktemp -d "${TMPDIR:-/tmp}/ivs-capture-dry.XXXXXX" 2> /dev/null) || exit 2
  trap 'rm -rf "$dw"' EXIT
  dw_url=$(pin_val frontend-url)
  dw_ver=$(fe_pin_rows frontend-version | sed -n 1p)
  dw_hc=$(capture_required_host_class) || exit 1
  dw_frames=$(limit frames)
  dw_stub_bound=$(limit stub-s)
  dw_stub_frames=$(limit stub-frames)
  dw_frame_content=$(media_built lamp-tone)
  dw_pcm_content=$(media_built diag-ctrl-psg-1)
  dw_exec1=$(media_built boot-stub)
  dw_exec2=$(media_built boot-stub-2)
  dw_aligned=$(pin_val frame-aligned-index)
  dw_mis_run=$(pin_val frame-misaligned-runner-index)
  dw_mis_fe=$(pin_val frame-misaligned-frontend-index)
  dw_distinct=$(pin_val frame-distinct-min)
  dw_scen_frame=$(pin_val scenario-frame)
  dw_scen_pcm=$(pin_val scenario-pcm)
  dw_sq=$dw/ra/RetroArch-Linux-x86_64/squashfs-root
  printf 'capture-lane: dry-run (no command is executed)\n'
  printf 'frontend-url %s\n' "$dw_url"
  printf 'frontend-version %s\n' "$dw_ver"
  printf 'host-class %s\n' "$dw_hc"
  printf 'fetch: curl -fsSL -o %s/RetroArch.7z %s\n' "$dw" "$dw_url"
  printf 'extract: 7z x -y -o%s/ra %s/RetroArch.7z RetroArch-Linux-x86_64/RetroArch-Linux-x86_64.AppImage\n' "$dw" "$dw"
  printf 'extract: (cd %s/ra/RetroArch-Linux-x86_64 && ./RetroArch-Linux-x86_64.AppImage --appimage-extract)\n' "$dw"
  printf 'version: %s/AppRun --version\n' "$dw_sq"
  printf 'build: cmake --preset release\n'
  printf 'build: cmake --build --preset release\n'
  printf 'module: %s/build/release/host/ivs_retro_libretro.%s\n' "$ROOT" "$SOEXT"
  printf 'module-info: %s/build/release/host/ivs_retro_libretro.info\n' "$ROOT"
  printf 'stub: cmake --build --preset release --target ivs_capture_stub\n'
  for dw_n in $(pin_rows media | awk '{ print $3 }'); do
    printf 'media: %s/build/release/images/%s -> %s/content/%s\n' "$ROOT" "$dw_n" "$dw" "$dw_n"
  done
  printf 'frame-config: %s/frame.cfg system_directory=%s/sys2\n' "$dw" "$dw"
  printf 'pcm-config: %s/pcm.cfg system_directory=%s/sys\n' "$dw" "$dw"
  printf 'sys2/exec.bin <- %s/build/release/images/%s\n' "$ROOT" "$dw_exec2"
  printf 'sys/exec.bin <- %s/build/release/images/%s\n' "$ROOT" "$dw_exec1"
  printf 'runner-frame: %s/build/release/runner/ivs-run --content-dir %s/build/release/images --video-raw %s/a1/runner.raw %s/data/scenarios/%s.ivss\n' \
    "$ROOT" "$ROOT" "$dw" "$ROOT" "$dw_scen_frame"
  printf 'runner-pcm: %s/build/release/runner/ivs-run --content-dir %s/build/release/images --audio-wav %s/a1/runner.wav %s/data/scenarios/%s.ivss\n' \
    "$ROOT" "$ROOT" "$dw" "$ROOT" "$dw_scen_pcm"
  printf 'probe-palette: %s/build/release/tests/ivs_libretro_probe %s/cores/ivs_retro_libretro.%s --mode palette\n' \
    "$ROOT" "$dw" "$SOEXT"
  printf 'probe-frame: %s/build/release/tests/ivs_libretro_probe %s/cores/ivs_retro_libretro.%s %s/sys2 %s/content/%s --mode capture-k --frame-index %s --max-frames %s --distinct-min %s\n' \
    "$ROOT" "$dw" "$SOEXT" "$dw" "$dw" "$dw_frame_content" "$dw_aligned" "$((dw_aligned + 1))" "$dw_distinct"
  printf 'probe-pcm: %s/build/release/tests/ivs_libretro_probe %s/cores/ivs_retro_libretro.%s %s/sys %s/content/%s --mode capture-k --pcm --max-frames %s --distinct-min %s\n' \
    "$ROOT" "$dw" "$SOEXT" "$dw" "$dw" "$dw_pcm_content" "$dw_frames" "$dw_distinct"
  printf 'frontend-aligned: %s/AppRun -v -c %s/frame.cfg -L %s/cores/ivs_retro_libretro.%s %s/content/%s --max-frames=%s --max-frames-ss --max-frames-ss-path=%s/a1/frame-aligned.png --log-file=%s/a1/frame-aligned.log\n' \
    "$dw_sq" "$dw" "$dw" "$SOEXT" "$dw" "$dw_frame_content" "$dw_aligned" "$dw" "$dw"
  printf 'frontend-misaligned: %s/AppRun -v -c %s/frame.cfg -L %s/cores/ivs_retro_libretro.%s %s/content/%s --max-frames=%s --max-frames-ss --max-frames-ss-path=%s/a1/frame-misaligned.png --log-file=%s/a1/frame-misaligned.log\n' \
    "$dw_sq" "$dw" "$dw" "$SOEXT" "$dw" "$dw_frame_content" "$dw_mis_fe" "$dw" "$dw"
  printf 'frontend-pcm: %s/AppRun -v -c %s/pcm.cfg -L %s/cores/ivs_retro_libretro.%s %s/content/%s --max-frames=%s --record=%s/a1/pcm.wav --log-file=%s/a1/pcm.log\n' \
    "$dw_sq" "$dw" "$dw" "$SOEXT" "$dw" "$dw_pcm_content" "$dw_frames" "$dw" "$dw"
  printf 'compare-aligned: sh tools/check/capture-selftest.sh --slot-frame %s/a1/runner.raw %s ; --index-plane %s/a1/frame-aligned.png %s/a1/palette.ids %s\n' \
    "$dw" "$dw_aligned" "$dw" "$dw" "$dw_aligned"
  printf 'compare-misaligned: sh tools/check/capture-selftest.sh --slot-frame %s/a1/runner.raw %s ; --index-plane %s/a1/frame-misaligned.png %s/a1/palette.ids %s ; --compare-frames <runner> <frontend>\n' \
    "$dw" "$dw_mis_run" "$dw" "$dw" "$dw_mis_fe"
  printf 'stub-bound: %ss\n' "$dw_stub_bound"
  printf 'stub-run: %s/AppRun -v -c %s/stub.cfg -L %s/cores/ivs_capture_stub.%s %s/content/%s --max-frames=%s --max-frames-ss --max-frames-ss-path=%s/stub.png --log-file=%s/stub.log\n' \
    "$dw_sq" "$dw" "$dw" "$SOEXT" "$dw" "$dw_frame_content" "$dw_stub_frames" "$dw" "$dw"
  printf 'decode-frame: sh tools/check/capture-selftest.sh --frame %s/a1/frame-aligned.png\n' "$dw"
  printf 'decode-pcm: sh tools/check/capture-selftest.sh --pcm %s/a1/pcm.wav\n' "$dw"
  exit 0
}

# ---- --module-identity-selftest: the staged module equals the release archive member ----------
module_identity_selftest() {
  [ -f "$ROOT/.planning/PROJECT.md" ] \
    || { printf -- '-- FAIL capture-module-identity: planning-absent\n'; exit 2; }
  mi_hdr=$ROOT/core/include/ivs/ivs.h
  mi_maj=$(sed -n 's/^#define IVS_API_VERSION_MAJOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$mi_hdr")
  mi_min=$(sed -n 's/^#define IVS_API_VERSION_MINOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$mi_hdr")
  mi_pat=$(sed -n 's/^#define IVS_API_VERSION_PATCH \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$mi_hdr")
  [ -n "$mi_maj" ] && [ -n "$mi_min" ] && [ -n "$mi_pat" ] \
    || { printf -- '-- FAIL capture-module-identity: header-version-absent\n'; exit 1; }
  mi_tag=v$mi_maj.$mi_min.$mi_pat
  mi=$(mktemp -d "${TMPDIR:-/tmp}/ivs-capture-id.XXXXXX" 2> /dev/null) || exit 2
  trap 'rm -rf "$mi"' EXIT
  mi_out=$(sh "$ROOT/tools/release.sh" --no-gate --tag "$mi_tag" --out "$mi/assets" 2>&1); mi_rc=$?
  if [ "$mi_rc" -ne 0 ]; then
    mi_last=$(printf '%s\n' "$mi_out" | sed -n '$p')
    printf -- '-- FAIL capture-module-identity: %s\n' "${mi_last:-release exited $mi_rc}"
    exit 1
  fi
  mi_os=$(uname -s | tr 'A-Z' 'a-z')
  mi_arch=$(uname -m | tr 'A-Z' 'a-z')
  mi_lr=$(ls "$mi/assets"/ivs-*-"$mi_os"-"$mi_arch"-libretro.tar.gz 2> /dev/null | head -n 1)
  [ -n "$mi_lr" ] || { printf -- '-- FAIL capture-module-identity: archive-absent\n'; exit 1; }
  mkdir -p "$mi/extract" || exit 1
  tar -xzf "$mi_lr" -C "$mi/extract" || { printf -- '-- FAIL capture-module-identity: archive-extract\n'; exit 1; }
  mi_a=$(find "$mi/extract" -type f -name "ivs_retro_libretro.$SOEXT" 2> /dev/null | head -n 1)
  mi_b=$ROOT/build/release/host/ivs_retro_libretro.$SOEXT
  [ -n "$mi_a" ] && [ -f "$mi_b" ] \
    || { printf -- '-- FAIL capture-module-identity: module-absent\n'; exit 1; }
  mi_ha=$(cmake -E sha256sum "$mi_a" 2> /dev/null | awk '{ print $1 }')
  mi_hb=$(cmake -E sha256sum "$mi_b" 2> /dev/null | awk '{ print $1 }')
  if [ -n "$mi_ha" ] && [ "$mi_ha" = "$mi_hb" ]; then
    printf -- '-- capture-lane-case capture-lane-module-identity ok module-identity=identical sha256=%s\n' "$mi_ha"
    exit 0
  fi
  printf -- '-- FAIL capture-module-identity: %s != %s\n' "${mi_ha:-none}" "${mi_hb:-none}"
  exit 1
}

# ---- --selftest: one fake frontend through the same orchestration, observed cases --------------
decode_fixture() {
  python3 -I - "$1" "$2" <<'PY'
import base64
import sys
with open(sys.argv[1], 'r', encoding='ascii') as fh:
    data = base64.b64decode(fh.read())
with open(sys.argv[2], 'wb') as fh:
    fh.write(data)
PY
}

selftest() {
  unset IVS_CAPTURE_FRONTEND_DIR IVS_CAPTURE_FRONTEND_ARCHIVE IVS_CAPTURE_HOST_CLASS \
    IVS_CAPTURE_MODULE IVS_CAPTURE_STUB_MODULE IVS_CAPTURE_MEDIA_DIR IVS_CAPTURE_SKIP_BUILD \
    IVS_CAPTURE_ST_BOUND_S IVS_CAPTURE_ST_FRAME IVS_CAPTURE_ST_PCM IVS_CAPTURE_ST_MODE IVS_CAPTURE_PIN \
    IVS_CAPTURE_RUNNER_DIR IVS_CAPTURE_PROBE_DIR IVS_CAPTURE_ST_FRAME_ALIGNED IVS_CAPTURE_ST_FRAME_MISALIGNED
  ST=$(mktemp -d "${TMPDIR:-/tmp}/ivs-capture-st.XXXXXX" 2> /dev/null) || { printf 'capture-lane: cannot make the selftest scratch\n' >&2; exit 2; }
  trap 'rm -rf "$ST"' EXIT
  trap 'exit 1' HUP INT TERM
  fx=$ROOT/fixtures/FX-capture-selftest-media
  for f in frame-two-colours.png frame-uniform.png pcm-tone.wav pcm-silent.wav pcm-silent-trailing.wav; do
    decode_fixture "$fx/$f.b64" "$ST/$f" || { printf 'capture-lane: cannot decode the selftest fixture %s\n' "$f" >&2; exit 2; }
  done
  # The three-rung stand-ins (plan 96-03): a 13-slot runner stream whose slot 11 is the fixture plane
  # (background 0, rectangle 30<=x<90, 40<=y<80 at index 1) and whose slot 3 is the same rectangle
  # shifted one pixel, a vacuous stream whose slot 3 equals slot 11, the palette, and the three PNGs
  # the frontend rung copies. Geometry and header size are the pin's, never typed.
  st_geom=$(pin_val frame-geometry)
  st_hdr=$(pin_val frame-header-bytes)
  [ -n "$st_geom" ] && [ -n "$st_hdr" ] || { printf 'capture-lane: the pin names no frame geometry or header\n' >&2; exit 2; }
  python3 -I - "$ST" "$st_hdr" "$st_geom" <<'PY' || { printf 'capture-lane: cannot build the rung stand-ins\n' >&2; exit 2; }
import os
import struct
import sys
import zlib

root = sys.argv[1]
hdr = int(sys.argv[2])
geom = sys.argv[3]
w_str, h_str = geom.split('x', 1)
W, H = int(w_str), int(h_str)
for d in ('runner', 'runner-vacuous', 'expected', 'probe', 'probe-callbackbad', 'probe-pcmbad'):
    os.makedirs(os.path.join(root, d), exist_ok=True)


def plane(shift):
    p = bytearray(W * H)
    for y in range(40, 80):
        for x in range(30 + shift, 90 + shift):
            if 0 <= x < W:
                p[y * W + x] = 1
    return p


def slot(index, p):
    h = bytearray(hdr)
    struct.pack_into('>Q', h, 8, index)
    struct.pack_into('>I', h, 16, W)
    struct.pack_into('>I', h, 20, H)
    struct.pack_into('>I', h, 24, 1)
    return bytes(h) + bytes(p)


base = plane(0)
shifted = plane(1)
with open(os.path.join(root, 'runner', 'runner.raw'), 'wb') as fh:
    for i in range(13):
        fh.write(slot(i, shifted if i == 3 else base))
with open(os.path.join(root, 'runner-vacuous', 'runner.raw'), 'wb') as fh:
    for i in range(13):
        fh.write(slot(i, base))


def chunk(typ, body):
    return struct.pack('>I', len(body)) + typ + body + struct.pack('>I', zlib.crc32(typ + body) & 0xffffffff)


def png(path, p):
    raw = bytearray()
    for y in range(H):
        raw.append(0)
        for x in range(W):
            raw += bytes((16, 64, 224)) if p[y * W + x] == 1 else bytes((0, 0, 0))
    data = b'\x89PNG\r\n\x1a\n'
    data += chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0))
    data += chunk(b'IDAT', zlib.compress(bytes(raw), 9))
    data += chunk(b'IEND', b'')
    with open(path, 'wb') as fh:
        fh.write(data)


png(os.path.join(root, 'expected', 'fixture-aligned.png'), base)
png(os.path.join(root, 'expected', 'fixture-misaligned.png'), base)
png(os.path.join(root, 'expected', 'fixture-shifted.png'), shifted)
with open(os.path.join(root, 'probe', 'palette.ids'), 'w', encoding='ascii') as fh:
    fh.write('palette entries=2\npalette 0 0 0 0\npalette 1 16 64 224\n')
PY
  cp "$ST/pcm-tone.wav" "$ST/runner/runner.wav" || exit 2
  cp "$ST/pcm-tone.wav" "$ST/runner-vacuous/runner.wav" || exit 2
  st_align_k=$(pin_val frame-aligned-index)
  st_mis_k=$(pin_val frame-misaligned-runner-index)
  st_align_sha=$(sh "$CHECK" --slot-frame "$ST/runner/runner.raw" "$st_align_k" 2>&1 \
    | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  st_shifted_sha=$(sh "$CHECK" --slot-frame "$ST/runner/runner.raw" "$st_mis_k" 2>&1 \
    | sed -n 's/^frame=[0-9][0-9]* sha256=\([0-9a-f][0-9a-f]*\) .*$/\1/p' | head -n 1)
  st_pcm_summary=$(sh "$CHECK" --pcm-summary "$ST/pcm-tone.wav" 2>&1)
  st_pcm_frames=$(printf '%s\n' "$st_pcm_summary" | sed -n 's/^frames=\([0-9][0-9]*\) peak=.*$/\1/p')
  st_pcm_peak=$(printf '%s\n' "$st_pcm_summary" | sed -n 's/^frames=[0-9][0-9]* peak=\([0-9][0-9]*\) first-nonzero=.*$/\1/p')
  st_pcm_first=$(printf '%s\n' "$st_pcm_summary" | sed -n 's/^frames=[0-9][0-9]* peak=[0-9][0-9]* first-nonzero=\(.*\)$/\1/p')
  [ -n "$st_align_sha" ] && [ -n "$st_shifted_sha" ] && [ -n "$st_pcm_frames" ] \
    || { printf 'capture-lane: cannot measure the rung stand-ins\n' >&2; exit 2; }
  printf -- '-- libretro-capture-k frame=%s sha256=%s uniform=0 frames=%s\n' \
    "$st_align_k" "$st_align_sha" "$((st_align_k + 1))" > "$ST/probe/probe-frame.txt"
  printf -- '-- libretro-capture-k frame=0 sha256=%s uniform=0 frames=%s pcm-frames=%s pcm-peak=%s pcm-first-nonzero=%s\n' \
    "$st_align_sha" "$(limit frames)" "$st_pcm_frames" "$st_pcm_peak" "$st_pcm_first" > "$ST/probe/probe-pcm.txt"
  printf -- '-- libretro-capture-k frame=%s sha256=%s uniform=0 frames=%s\n' \
    "$st_align_k" "$st_shifted_sha" "$((st_align_k + 1))" > "$ST/probe-callbackbad/probe-frame.txt"
  cp "$ST/probe/probe-pcm.txt" "$ST/probe-callbackbad/probe-pcm.txt" || exit 2
  awk '$0 ~ /pcm-peak=/ { sub(/pcm-peak=[0-9][0-9]*/, "pcm-peak=9000") } { print }' \
    "$ST/probe/probe-pcm.txt" > "$ST/probe-pcmbad/probe-pcm.txt" || exit 2
  cp "$ST/probe/probe-frame.txt" "$ST/probe-pcmbad/probe-frame.txt" || exit 2
  cp "$ST/probe/palette.ids" "$ST/probe-callbackbad/palette.ids" || exit 2
  cp "$ST/probe/palette.ids" "$ST/probe-pcmbad/palette.ids" || exit 2
  # The callback delivered-count limb: the same line with a wrong frame count must fail by name.
  mkdir -p "$ST/probe-framebad" || exit 2
  cp "$ST/probe/palette.ids" "$ST/probe-framebad/palette.ids" || exit 2
  cp "$ST/probe/probe-pcm.txt" "$ST/probe-framebad/probe-pcm.txt" || exit 2
  awk '$0 ~ / frames=/ { sub(/ frames=[0-9][0-9]*/, " frames=13") } { print }' \
    "$ST/probe/probe-frame.txt" > "$ST/probe-framebad/probe-frame.txt" || exit 2
  mkdir -p "$ST/runner-missing" || exit 2
  fev=$(fe_pin_rows frontend-version | sed -n 1p)
  want_hc=$(capture_required_host_class) || { printf 'capture-lane: the frontend URL names no host class\n' >&2; exit 2; }
  mkdir -p "$ST/fe" "$ST/media" || exit 2
  cat > "$ST/fe/AppRun" <<'EOF'
#!/bin/sh
mode=${IVS_CAPTURE_ST_MODE:-good}
if [ "$1" = "--version" ] || [ "$1" = "-V" ]; then
  if [ "$mode" = version-bad ]; then printf 'Version: 1.99.0 (selftest)\n'; else printf 'Version: @VERSION@ (selftest)\n'; fi
  exit 0
fi
if [ "$mode" = hang ]; then exec sleep 5; fi
if [ "$mode" = slow ]; then
  logf=
  png=
  for a in "$@"; do
    case $a in
      --log-file=*) logf=${a#*=} ;;
      --max-frames-ss-path=*) png=${a#*=} ;;
    esac
  done
  [ -n "$png" ] && cp "$IVS_CAPTURE_ST_FRAME" "$png"
  [ -n "$logf" ] && printf '[Screenshot] Taking a s%s before exiting...\n' creenshot >> "$logf"
  sleep 5
  exit 0
fi
mod=
logf=
prev=
for a in "$@"; do
  if [ "$prev" = -L ]; then mod=$a; fi
  prev=$a
  case $a in --log-file=*) logf=${a#*=} ;; esac
done
if [ -n "$mod" ] && grep -a -q 'ivs-capture-stub' "$mod" 2>/dev/null; then
  for a in "$@"; do
    case $a in --log-file=*) printf '[INFO] [Core] Loading core %s\n' "$mod" > "${a#*=}" ;; esac
  done
  exit 0
fi
for a in "$@"; do
  case $a in
    --max-frames-ss-path=*)
      cp "$IVS_CAPTURE_ST_FRAME" "${a#*=}"
      [ -n "$logf" ] && [ "$mode" != no-screenshot-log ] \
        && printf '[Screenshot] Taking a s%s before exiting...\n' creenshot >> "$logf"
      ;;
    --record=*) cp "$IVS_CAPTURE_ST_PCM" "${a#*=}" ;;
  esac
done
exit 0
EOF
  sed "s/@VERSION@/$fev/" "$ST/fe/AppRun" > "$ST/fe/AppRun.tmp" && mv "$ST/fe/AppRun.tmp" "$ST/fe/AppRun" || exit 2
  chmod 700 "$ST/fe/AppRun" || exit 2
  for n in $(pin_rows media | awk '{ print $3 }'); do : > "$ST/media/$n"; done
  printf 'a real module\n' > "$ST/module.$SOEXT"
  printf 'ivs-capture-stub\n' > "$ST/stub.$SOEXT"
  printf 'not the pinned archive\n' > "$ST/bad.7z"
  # The selftest's media are empty stand-ins, so the digest limb is exercised against a scratch pin
  # whose media rows carry the empty file's measured digest (the real run checks the same column).
  st_media_first=$(pin_rows media | awk 'NR == 1 { print $3 }')
  st_empty_sha=$(cmake -E sha256sum "$ST/media/$st_media_first" 2> /dev/null | awk '{ print $1 }')
  [ -n "$st_empty_sha" ] || { printf 'capture-lane: cannot hash the selftest media stand-in\n' >&2; exit 2; }
  # The aligned rung reads the pin's frame-aligned-source. The selftest points that row at a scratch
  # literal carrying the synthetic slot-11 hash, so the aligned comparison still reads an independent
  # literal file; the real pin and data/video/frames/F-S1.frame are never touched.
  printf 'frame F-S1-standin\nsha256-text %s\n' "$st_align_sha" > "$ST/expected/F-S1-standin.frame" || exit 2
  awk -v s="$st_empty_sha" -v src="$ST/expected/F-S1-standin.frame" \
    '$1 == "media" { $5 = s } $1 == "frame-aligned-source" { $2 = src } { print }' \
    "$CAP_PIN" > "$ST/pin.ids" || exit 2

  CASES=0; OKS=0
  case_ok() { CASES=$((CASES + 1)); OKS=$((OKS + 1)); printf -- '-- capture-lane-case %s ok\n' "$1"; }
  case_fail() { CASES=$((CASES + 1)); printf -- '-- FAIL capture-lane-case %s: %s\n' "$1" "$2"; }

  base_env="IVS_CAPTURE_PIN=$ST/pin.ids IVS_CAPTURE_SKIP_BUILD=1 IVS_CAPTURE_FRONTEND_DIR=$ST/fe IVS_CAPTURE_HOST_CLASS=$want_hc IVS_CAPTURE_MODULE=$ST/module.$SOEXT IVS_CAPTURE_STUB_MODULE=$ST/stub.$SOEXT IVS_CAPTURE_MEDIA_DIR=$ST/media IVS_CAPTURE_RUNNER_DIR=$ST/runner IVS_CAPTURE_PROBE_DIR=$ST/probe IVS_CAPTURE_ST_FRAME=$ST/frame-two-colours.png IVS_CAPTURE_ST_FRAME_ALIGNED=$ST/expected/fixture-aligned.png IVS_CAPTURE_ST_FRAME_MISALIGNED=$ST/expected/fixture-misaligned.png IVS_CAPTURE_ST_PCM=$ST/pcm-tone.wav"

  # run_orch <name> <zero|nonzero> <needle> [KEY=value ...]
  run_orch() {
    ro_name=$1; ro_want=$2; ro_needle=$3; shift 3
    ro_out=$( (
      eval "export $base_env"
      for ro_a in "$@"; do eval "export $ro_a"; done
      capture_orchestration selftest
    ) 2> "$ST/case.err" )
    ro_rc=$?
    ro_err=$(cat "$ST/case.err")
    ro_ok=1
    if [ "$ro_want" = zero ]; then [ "$ro_rc" -eq 0 ] || ro_ok=0; else [ "$ro_rc" -ne 0 ] || ro_ok=0; fi
    printf '%s\n%s\n' "$ro_out" "$ro_err" | grep -q -F -e "$ro_needle" || ro_ok=0
    if [ "$ro_ok" = 1 ]; then
      case_ok "$ro_name"
    else
      case_fail "$ro_name" "rc=$ro_rc out=$ro_out err=$ro_err"
    fi
  }

  # 1. judged: one line, the three rungs, the aligned/misaligned/PCM comparisons, the stub refusal
  # and the zero-capture failure.
  judged_out=$( (
    eval "export $base_env"
    capture_orchestration selftest
  ) 2> "$ST/judged.err" )
  judged_rc=$?
  judged_err=$(cat "$ST/judged.err")
  judged_ok=1
  [ "$judged_rc" -eq 0 ] || judged_ok=0
  [ "$(printf '%s\n' "$judged_out" | grep -c .)" -eq 1 ] || judged_ok=0
  for needle in 'capture=judged' "frontend-version=$fev" "host-class=$want_hc" \
    'aligned=match' 'misaligned=mismatch' 'pcm-compare=match' \
    'uniform-runner=' 'uniform-callback=' 'uniform-frontend=' \
    'callback-frames=12' 'frontend-bound=reached' \
    'runner-frame-sha256=' 'callback-frame-sha256=' 'frontend-frame-sha256=' \
    'frames=' 'distinct=' 'pcm-peak=' 'stub=refused' 'zero-capture=fail' \
    'attempts=3' 'wall-s=' 'cpu-s='; do
    printf '%s\n' "$judged_out" | grep -q -F -e "$needle" || judged_ok=0
  done
  j_runner=$(printf '%s\n' "$judged_out" | sed -n 's/.*runner-frame-sha256=\([0-9a-f][0-9a-f]*\).*/\1/p')
  j_callback=$(printf '%s\n' "$judged_out" | sed -n 's/.*callback-frame-sha256=\([0-9a-f][0-9a-f]*\).*/\1/p')
  j_frontend=$(printf '%s\n' "$judged_out" | sed -n 's/.*frontend-frame-sha256=\([0-9a-f][0-9a-f]*\).*/\1/p')
  [ -n "$j_runner" ] && [ "$j_runner" = "$j_callback" ] && [ "$j_runner" = "$j_frontend" ] || judged_ok=0
  printf '%s\n' "$judged_err" | grep -q -F -e 'capture-stub-module' || judged_ok=0
  printf '%s\n' "$judged_err" | grep -q -F -e 'capture-zero-capture' || judged_ok=0
  # the two configs name two distinct system directories (a swapped pair would fail here).
  WORK=$ST/wcfg
  mkdir -p "$WORK" "$ST/sys2" "$ST/sys" || judged_ok=0
  compose_capture_config "$ST/frame.cfg" "$ST/sys2"
  compose_capture_config "$ST/pcm.cfg" "$ST/sys"
  grep -qx "system_directory = \"$ST/sys2\"" "$ST/frame.cfg" || judged_ok=0
  grep -qx "system_directory = \"$ST/sys\"" "$ST/pcm.cfg" || judged_ok=0
  WORK=
  if [ "$judged_ok" = 1 ]; then
    case_ok capture-lane-judged
  else
    case_fail capture-lane-judged "rc=$judged_rc out=$judged_out err=$judged_err"
  fi

  # 2-7. the named failure cases and the two refusal observations.
  run_orch capture-lane-version-unpinned nonzero 'capture=no-go reason=frontend-version-unpinned' IVS_CAPTURE_ST_MODE=version-bad
  run_orch capture-lane-digest-mismatch nonzero 'capture=no-go reason=capture-frontend-digest-mismatch' \
    "IVS_CAPTURE_FRONTEND_DIR=" IVS_CAPTURE_FRONTEND_ARCHIVE="$ST/bad.7z"
  run_orch capture-lane-frame-uniform nonzero 'capture=no-go reason=capture-frame-uniform' \
    IVS_CAPTURE_ST_FRAME_ALIGNED="$ST/frame-uniform.png"
  run_orch capture-lane-misaligned-uniform nonzero 'capture=no-go reason=capture-frame-uniform' \
    IVS_CAPTURE_ST_FRAME_MISALIGNED="$ST/frame-uniform.png"
  run_orch capture-lane-pcm-silent nonzero 'capture=no-go reason=capture-pcm-silent' \
    IVS_CAPTURE_ST_PCM="$ST/pcm-silent.wav"
  run_orch capture-lane-pcm-silent-trailing nonzero 'capture=no-go reason=capture-pcm-silent' \
    IVS_CAPTURE_ST_PCM="$ST/pcm-silent-trailing.wav"
  run_orch capture-lane-stub-refused zero 'capture-stub-module'
  run_orch capture-lane-zero-capture zero 'capture-zero-capture'
  run_orch capture-lane-timeout nonzero 'capture=no-go reason=capture-timeout' \
    IVS_CAPTURE_ST_MODE=hang IVS_CAPTURE_ST_BOUND_S=2
  # A uniformly slow run is caught immediately after it, before the workflow's job timeout (WR-07):
  # the attempt bound is 2 s while the first frontend run takes 5 s, so capture-timeout fires with the
  # rung named in its detail, proving the check runs inside the attempt rather than only after it.
  awk '$1 == "limit" && $2 == "attempt-s" { $3 = "2" } { print }' "$ST/pin.ids" > "$ST/pin-bound.ids" || exit 2
  run_orch capture-lane-attempt-bound nonzero 'capture=no-go reason=capture-timeout detail=attempt 1 frontend-aligned' \
    IVS_CAPTURE_PIN="$ST/pin-bound.ids" IVS_CAPTURE_ST_MODE=slow IVS_CAPTURE_ST_BOUND_S=10
  # A pin with a numeric limit removed is a named refusal, never an unbounded timeout loop (WR-04).
  awk '$1 == "limit" && $2 == "attempt-s" { next } { print }' "$ST/pin.ids" > "$ST/pin-nolimit.ids" || exit 2
  run_orch capture-lane-limit-invalid nonzero 'capture=no-go reason=capture-lane-internal' \
    IVS_CAPTURE_PIN="$ST/pin-nolimit.ids"
  # A media row whose measured digest disagrees with the built image is refused before the run (WR-08).
  awk 'BEGIN { done = 0 } $1 == "media" && !done { $5 = "0000000000000000000000000000000000000000000000000000000000000000"; done = 1 } { print }' \
    "$ST/pin.ids" > "$ST/pin-baddigest.ids" || exit 2
  run_orch capture-lane-media-digest-mismatch nonzero 'capture=no-go reason=capture-media-digest-mismatch' \
    IVS_CAPTURE_PIN="$ST/pin-baddigest.ids"

  # 8b. the three-rung comparison's named failures, each with one stand-in changed.
  run_orch capture-lane-callback-mismatch nonzero 'capture=no-go reason=capture-callback-mismatch' \
    IVS_CAPTURE_PROBE_DIR="$ST/probe-callbackbad"
  run_orch capture-lane-callback-frames nonzero 'capture=no-go reason=capture-callback-frames' \
    IVS_CAPTURE_PROBE_DIR="$ST/probe-framebad"
  run_orch capture-lane-frontend-bound nonzero 'capture=no-go reason=capture-frontend-bound' \
    IVS_CAPTURE_ST_MODE=no-screenshot-log
  run_orch capture-lane-aligned-mismatch nonzero 'capture=no-go reason=capture-aligned-mismatch' \
    IVS_CAPTURE_ST_FRAME_ALIGNED="$ST/expected/fixture-shifted.png"
  run_orch capture-lane-misaligned-matched nonzero 'capture=no-go reason=capture-misaligned-matched' \
    IVS_CAPTURE_ST_FRAME_MISALIGNED="$ST/expected/fixture-shifted.png"
  run_orch capture-lane-misaligned-vacuous nonzero 'capture=no-go reason=capture-misaligned-vacuous' \
    IVS_CAPTURE_RUNNER_DIR="$ST/runner-vacuous"
  run_orch capture-lane-pcm-mismatch nonzero 'capture=no-go reason=capture-pcm-mismatch' \
    IVS_CAPTURE_PROBE_DIR="$ST/probe-pcmbad"
  run_orch capture-lane-runner-unavailable nonzero 'capture=no-go reason=capture-runner-unavailable' \
    IVS_CAPTURE_RUNNER_DIR="$ST/runner-missing"

  # 8c. the cost decision: an over-bound median prints the exact line and returns non-zero; an
  # under-bound median returns zero and sets the medians.
  cost_ok=1
  cost_decision 181 182 183 401 402 403 > "$ST/cost-over.out" 2>&1; cost_rc=$?
  [ "$cost_rc" -ne 0 ] || cost_ok=0
  grep -qx 'lane=no-go cost=wall=182s cpu=402s' "$ST/cost-over.out" || cost_ok=0
  cost_decision 2 3 4 10 11 12 > "$ST/cost-under.out" 2>&1; cost_rc=$?
  [ "$cost_rc" -eq 0 ] || cost_ok=0
  { [ "$COST_WALL" = 3 ] && [ "$COST_CPU" = 11 ]; } || cost_ok=0
  if [ "$cost_ok" = 1 ]; then
    case_ok capture-lane-cost-no-go
  else
    case_fail capture-lane-cost-no-go "rc=$cost_rc out=$(cat "$ST/cost-over.out" "$ST/cost-under.out" 2>/dev/null) wall=${COST_WALL:-} cpu=${COST_CPU:-}"
  fi

  # 8. content-path refusal: the guard refuses a refs/ path (and its `./refs/`, `.//refs/` and
  # `././/refs/` spellings) and an absolute path by name.
  cp_ok=1
  for bad in 'refs/owner-game.ivsc' '/tmp/owner-game.ivsc' './refs/owner-game.ivsc' \
    './/refs/owner-game.ivsc' '././/refs/owner-game.ivsc' 'fixtures/../refs/owner-game.ivsc'; do
    bad_out=$( ( content_path_guard "$bad" "$ST/media" ) 2>&1 ); bad_rc=$?
    [ "$bad_rc" -ne 0 ] || cp_ok=0
    printf '%s\n' "$bad_out" | grep -q -F -e 'capture=no-go reason=capture-content-path-refused' || cp_ok=0
  done
  if [ "$cp_ok" = 1 ]; then
    case_ok capture-lane-content-path-refused
  else
    case_fail capture-lane-content-path-refused "a refused path was accepted"
  fi

  printf 'capture-lane-selftest cases=%s ok=%s\n' "$CASES" "$OKS"
  [ "$CASES" = "$OKS" ]
}

# ---- --selftests: every inventory name must be a case this run passed ------------------------
# The same honesty rule the capture helper uses (D-95-11, review WR-06): a renamed or deleted case
# cannot leave a committed inventory row resolving through nothing.
selftests_check() {
  sc_inv=$1
  sc_ran=$2
  if [ ! -f "$sc_inv" ]; then
    printf -- '-- FAIL capture-lane-selftest-inventory: %s\n' "$sc_inv"
    exit 1
  fi
  sc_names=$(awk '/^#/ { next } NF { print $1 }' "$sc_inv")
  if [ -z "$sc_names" ]; then
    printf -- '-- FAIL capture-lane-selftest-inventory: %s\n' "$sc_inv"
    exit 1
  fi
  sc_bad=0
  sc_cases=0
  for sc_name in $sc_names; do
    sc_cases=$((sc_cases + 1))
    if [ ! -f "$sc_ran" ] || ! grep -q -x -F -e "$sc_name" "$sc_ran"; then
      printf -- '-- FAIL capture-lane-selftest-missing: %s\n' "$sc_name"
      sc_bad=1
    fi
  done
  [ "$sc_bad" -eq 0 ] || exit 1
  printf -- '-- capture-lane-selftest selftests pass cases=%s\n' "$sc_cases"
}

case ${1:-} in
  --selftest)
    [ "$#" -eq 1 ] || usage
    selftest
    exit $?
    ;;
  --selftests)
    [ "$#" -eq 3 ] || usage
    selftests_check "$2" "$3"
    exit $?
    ;;
  --dry-run)
    [ "$#" -eq 1 ] || usage
    dry_run
    exit $?
    ;;
  --module-identity-selftest)
    [ "$#" -eq 1 ] || usage
    module_identity_selftest
    exit $?
    ;;
  -h | --help)
    usage
    ;;
  '')
    capture_orchestration real
    ;;
  *)
    usage
    ;;
esac
