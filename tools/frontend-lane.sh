#!/bin/sh
# SPDX-License-Identifier: MIT
# The local real-frontend lane (plan 76-01, LANE-01, D-123 Lane). NOT a gate step: the gate never runs it and CI never runs it.
# Its `--selftest` is also run by NO gate step and has no pinned case inventory: its `lane-case` lines and the closing
# `lane-selftest cases=<n> ok=<n>` line are the whole inventory, and an operator or reviewer runs it by hand (under sh and dash). The
# only gate-side coverage is the release-assets case `packet`, which runs this script through seven plumbing limbs (a to g: CI refusal,
# a missing frontend, an existing packet, a short asset directory, an unsafe packet directory, the unconfirmed launch and no display)
# with a missing path or a scratch witness as the frontend. None of them starts a frontend, so the manifest, the attempt budget, the
# kill rule, the stage logic and the environment allowlist are covered by `--selftest` alone.
# Usage: sh tools/frontend-lane.sh [--selftest] <extracted-asset-dir>
#   <extracted-asset-dir>  an extracted staged player archive, OUTSIDE the work tree. The module is COPIED into an isolated temp tree;
#                          the asset directory itself is never handed to the frontend.
# It would load the staged module with no content in the pinned frontend, observe load, frames, state round trip, option registration and
# geometry from the frontend's own log and exit status, and print ONE stdout line. WHAT THE WORDS MEAN: loaded=yes is the core's
# `Geometry:` line in the frontend's log; frames=yes is that same line plus a launch that ended with exit status zero inside the time
# bound. NO frame count is read, so frames=yes (and the packet field frames_ran) is not a measurement of frames shown:
#   lane: ran <frontend> <version> <host-class> loaded=.. frames=.. state=.. options=.. geometry=.. input=not-observed
#   lane: not-run: <reason>
# Every closed vocabulary, limit, version, host class, confirmation token, bundle location, menu-driver rule, check name and window-title
# prefix is read from data/expected/frontend-lane.ids and typed here nowhere.
# Optional packet (plan 76-02): when IVS_LANE_PACKET_DIR names an existing directory OUTSIDE the work tree, the lane also writes
# `frontend-lane.packet` there through tools/frontend-report.sh (the pinned field set only; the run manifest is never an input), on
# every ran and not-run result reached after the staged asset check, before the single stdout line. An unsafe directory is
# `not-run: unsafe-output-path`; an existing packet file or a writer refusal is an exit-2 refusal with one stderr line and no result line.
# Exit: 0 ran; 77 not-run (a skip reason of the pin); 2 a refusal (a refuse reason of the pin, or a usage error); 1 an internal error.
#
# THE BINDING RULES of 76-CRASH-FINDINGS.md, each with a selftest case:
#   - no frontend process is started until IVS_LANE_CONFIRM equals the pin's launch-confirm value (default: not-run: owner-paused);
#   - a set and non-empty IVS_RETROARCH is authoritative: only that path is tested, with no PATH or bundle fallback. When it is unset the
#     lookup only LOCATES (executable-file test) and never executes, until the confirmation gate has passed. Under --selftest an unset
#     IVS_RETROARCH is `no-frontend` with no lookup at all;
#   - the frontend's status command is never sent; the refused menu driver is never selected (config_rules_ok guards every config);
#   - only an extracted staged module from outside the work tree is loaded;
#   - the attempt budget of the pin is shared by every launch, the version query included, and nothing loops beyond it; a manifest kept from an earlier crash blocks
#     the next launch until the operator removes it;
#   - a run manifest (pid, executable, module, config, log, check, window title) is written BEFORE each launch; only a crash or a kill keeps
#     it, alone, outside the work tree; it is never printed, packeted or committed;
#   - only the lane's own pid is ever signalled, by pid and never by name; no host crash report is ever read.
# Nothing from a run (log, state, options file, frame) is kept or printed; the temp tree is removed on every exit path.
# Real-frontend input is declared not-observed; the in-tree probe stays the stick verification.
# STAGE 2 (state round trip): a second launch with the frontend's loopback command port on. Only after the log shows the module loaded, a
# datagram sender and lsof exist, and lsof names THIS pid as the listener on the pinned port AND every listener line of that pid names a
# loopback address (a wildcard bind is refused: nothing is sent and state stays not-observed), are the two state commands sent, once
# each, to the loopback address. The listener-line judgement (listener_loopback) is exercised by the selftest on sample lsof text; the
# real send and the real lsof call are NOT exercised by any selftest case or release step: the selftest-only switch
# IVS_LANE_ST_STATE_BYPASS skips them so that only the log parsing is exercised against the stub.
# --selftest runs only stub scripts in its own scratch tree with the frontend and confirmation variables scrubbed.
LC_ALL=C; export LC_ALL
unset CDPATH
SELFTEST=0
case $0 in */*) HERE=${0%/*} ;; *) HERE=. ;; esac
ROOT=$(cd -P -- "$HERE/.." 2> /dev/null && pwd -P) || { printf 'frontend-lane: cannot find the repository root\n' >&2; exit 2; }
PIN=$ROOT/data/expected/frontend-lane.ids
OPTPIN=$ROOT/data/expected/libretro-options.ids
MEMPIN=$ROOT/data/expected/libretro-asset-members.ids
GOLDEN=$ROOT/data/golden/demo-lamp-tone-pass.digests
PKTPIN=$ROOT/data/expected/frontend-capture-packet.ids
PKT_DIR=; PKT_ON=0; MODVER=; FEVER=
TMPD=; FE_PID=; KEEP=0; MAN=; LAUNCHES=0; CRASHES=0; MD=; BR_HOOK=

# ---- pin readers ------------------------------------------------------------------------------------------------------------
pin_val() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print; exit }' "$PIN"; }
pin_rows() { awk -v k="$1" '!/^#/ && $1 == k { sub(/^[^ \t]+[ \t]+/, ""); print }' "$PIN"; }
limit() { awk -v k="$1" '!/^#/ && $1 == "limit" && $2 == k { print $3; exit }' "$PIN"; }
reason_class() { awk -v t="$1" '!/^#/ && $1 == "reason" && $2 == t { print $3; exit }' "$PIN"; }
internal() { printf 'frontend-lane: internal error: %s\n' "$1" >&2; exit 1; }
# One stdout line and the exit class of the pin. A token the pin does not list is an internal error, so a typo cannot ship.
notrun() {
  nc=$(reason_class "$1")
  case $nc in
    refuse) nr=2 ;;
    skip) nr=77 ;;
    *) internal "unlisted reason $1" ;;
  esac
  if [ "${PKT_ON:-0}" = 1 ]; then PKT_ON=0; write_packet not-run "$1"; fi
  printf 'lane: not-run: %s\n' "$1"
  exit "$nr"
}
alive() {
  kill -0 "$1" 2> /dev/null || return 1
  as=$(ps -o stat= -p "$1" 2> /dev/null)
  case $as in Z*) return 1 ;; esac
  return 0
}
host_class() {
  hs=$(uname -s); hm=$(uname -m)
  case $hs in Darwin) hs=macos ;; Linux) hs=linux ;; *) return 1 ;; esac
  case $hm in arm64 | aarch64) hm=arm64 ;; x86_64 | amd64) hm=x86_64 ;; *) return 1 ;; esac
  printf '%s-%s\n' "$hs" "$hm"
}
soext() { case $(uname -s) in Darwin) printf 'dylib\n' ;; *) printf 'so\n' ;; esac; }
physical() { (cd -P -- "$1" 2> /dev/null && pwd -P); }
inside_tree() { case $1/ in "$ROOT/"*) return 0 ;; esac; return 1; }

# ---- the frontend lookup: LOCATES only, never executes ----------------------------------------------------------------------
locate_frontend() {
  if [ -n "${IVS_RETROARCH:-}" ]; then
    # a slash-less name is tested in the working directory, so it is also RUN from there (an absolute path), never through a PATH search
    lv=$IVS_RETROARCH
    case $lv in */*) ;; *) lv=$(pwd -P)/$lv ;; esac
    if [ -f "$lv" ] && [ -x "$lv" ]; then printf '%s\n' "$lv"; return 0; fi
    return 1
  fi
  [ "$SELFTEST" = 0 ] || return 1
  lo=$IFS; IFS=:
  for ld in $PATH; do
    IFS=$lo
    [ -n "$ld" ] || ld=.
    for ln in retroarch RetroArch; do
      if [ -f "$ld/$ln" ] && [ -x "$ld/$ln" ]; then printf '%s\n' "$ld/$ln"; return 0; fi
    done
    IFS=:
  done
  IFS=$lo
  lb=$(pin_val bundle-executable)
  [ "$SELFTEST" = 1 ] && lb=${IVS_LANE_ST_BUNDLE:-$lb}
  if [ -f "$lb" ] && [ -x "$lb" ]; then printf '%s\n' "$lb"; return 0; fi
  return 1
}

# ---- the isolated config and its guard --------------------------------------------------------------------------------------
cfg_get() { awk -v k="$2" -F' = ' '$1 == k { v = $2; gsub(/^"|"$/, "", v); print v; exit }' "$1"; }
# compose_config <file> <net true|false> <check> [menu] [mic] [save-on-exit] [language]  (the last four are for the selftest)
compose_config() {
  cc_f=$1; cc_net=$2; cc_chk=$3
  cc_md=${4:-$(pin_val menu-driver)}; cc_mic=${5:-false}; cc_sav=${6:-false}; cc_lang=${7:-0}
  cc_tk=$(pin_val window-title-key)
  case $(uname -s) in Darwin) cc_vd=metal ;; *) cc_vd=gl ;; esac
  {
    printf 'system_directory = "%s"\n' "$TMPD/system"
    printf 'savefile_directory = "%s"\n' "$TMPD/saves"
    printf 'savestate_directory = "%s"\n' "$TMPD/states"
    printf 'screenshot_directory = "%s"\n' "$TMPD/shots"
    printf 'libretro_directory = "%s"\n' "$TMPD/core"
    printf 'libretro_info_path = "%s"\n' "$TMPD/core"
    printf 'config_save_on_exit = "%s"\n' "$cc_sav"
    printf 'video_driver = "%s"\n' "$cc_vd"
    printf 'menu_driver = "%s"\n' "$cc_md"
    printf 'audio_driver = "null"\n'
    printf 'user_language = "%s"\n' "$cc_lang"
    printf 'microphone_enable = "%s"\n' "$cc_mic"
    printf 'savestate_file_compression = "false"\n'
    printf 'network_cmd_enable = "%s"\n' "$cc_net"
    printf 'network_cmd_port = "%s"\n' "$(limit udp-port)"
    if [ "$cc_tk" != none ]; then printf '%s = "%s %s"\n' "$cc_tk" "$(pin_val window-title-prefix)" "$cc_chk"; fi
  } > "$cc_f"
}
config_rules_ok() {
  cr_md=$(cfg_get "$1" menu_driver)
  [ -n "$cr_md" ] && [ "$cr_md" = "$(pin_val menu-driver)" ] || return 1
  [ "$cr_md" != "$(pin_val menu-driver-refused)" ] || return 1
  [ "$(cfg_get "$1" microphone_enable)" = false ] || return 1
  [ "$(cfg_get "$1" config_save_on_exit)" = false ] || return 1
  [ "$(cfg_get "$1" user_language)" = 0 ] || return 1
  return 0
}

# ---- cleanup: the lane's own pid only, the whole temp tree, and the manifest alone after a crash ----------------------------
cleanup() {
  trap '' HUP INT TERM
  if [ -n "$FE_PID" ] && alive "$FE_PID"; then
    kill -TERM "$FE_PID" 2> /dev/null
    cw=0; while alive "$FE_PID" && [ "$cw" -lt 2 ]; do sleep 1; cw=$((cw + 1)); done
    alive "$FE_PID" && kill -KILL "$FE_PID" 2> /dev/null
  fi
  FE_PID=
  if [ "$KEEP" = 1 ] && [ -n "$MAN" ] && [ -f "$MAN" ] && [ -n "$MD" ]; then
    kf=$(umask 077; mktemp "$MD/ivs-lane-manifest.XXXXXX" 2> /dev/null) && cat "$MAN" > "$kf" \
      && printf 'frontend-lane: a run manifest was kept after a crash: %s (remove it to allow another launch)\n' "$kf" >&2
  fi
  if [ -n "$TMPD" ]; then rm -rf "$TMPD"; fi
}

# ---- one bounded run: poll once a second with kill -0, TERM then KILL of this pid only ------------------------------------
bounded_run() {
  br_o=$1; br_e=$2; shift 2
  # The frontend child gets an ALLOWLISTED environment (env -i): HOME, TMPDIR and every XDG base directory point into the temp tree, and
  # nothing else of the operator's environment (IVS_LANE_CONFIRM, XDG_*, loader and RETROARCH_* variables) reaches it. Only PATH, the
  # locale and the display hints a window needs are passed through; the selftest also passes its two stub variables.
  if [ "$SELFTEST" = 1 ]; then set -- IVS_ST_MODE="${IVS_ST_MODE:-}" IVS_ST_SCRATCH="${IVS_ST_SCRATCH:-}" "$@"; fi
  for bv in DISPLAY WAYLAND_DISPLAY XAUTHORITY XDG_RUNTIME_DIR; do
    eval "bw=\${$bv:-}"
    if [ -n "$bw" ]; then set -- "$bv=$bw" "$@"; fi
  done
  br_home=$TMPD/home
  env -i PATH="${PATH:-/usr/bin:/bin}" LC_ALL=C HOME="$br_home" TMPDIR="$TMPD/tmp" XDG_CONFIG_HOME="$br_home" \
    XDG_DATA_HOME="$br_home/data" XDG_CACHE_HOME="$br_home/cache" XDG_STATE_HOME="$br_home/state" "$@" > "$br_o" 2> "$br_e" &
  FE_PID=$!
  BKILLED=0; bi=0
  while alive "$FE_PID"; do
    if [ "$bi" -ge "$TIMEOUT" ]; then
      BKILLED=1
      kill -TERM "$FE_PID" 2> /dev/null
      bj=0; while alive "$FE_PID" && [ "$bj" -lt "$GRACE" ]; do sleep 1; bj=$((bj + 1)); done
      alive "$FE_PID" && kill -KILL "$FE_PID" 2> /dev/null
      break
    fi
    [ -z "$BR_HOOK" ] || "$BR_HOOK" "$bi" "$FE_PID"
    sleep 1; bi=$((bi + 1))
  done
  wait "$FE_PID"; BSTATUS=$?
  FE_PID=
}

# ---- one launch of the frontend with a manifest block written first ---------------------------------------------------------
# launch <check> <frames|-> <net true|false>  (frames `-` is the version query); sets LAST_LOG, LAST_STATUS, LAST_OUTCOME (clean|crash|killed); returns 0 only when clean
launch() {
  [ "$LAUNCHES" -lt "$ATTEMPTS" ] || internal 'the attempt budget would be exceeded'
  LAUNCHES=$((LAUNCHES + 1))
  l_chk=$1; l_frames=$2; l_net=$3
  LAST_LOG=$TMPD/log.$LAUNCHES
  l_title="$(pin_val window-title-prefix) $l_chk"
  compose_config "$CFG" "$l_net" "$l_chk"
  config_rules_ok "$CFG" || internal 'the composed config breaks the config rules'
  {
    printf 'block=%s\n' "$LAUNCHES"
    printf 'executable=%s\n' "$EXE"
    printf 'module=%s\n' "$MOD"
    printf 'config=%s\n' "$CFG"
    printf 'log=%s\n' "$LAST_LOG"
    printf 'check=%s\n' "$l_chk"
    printf 'window-title=%s\n' "$l_title"
    printf 'frontend-version=%s\n' "$FEVER"
    printf 'host-class=%s\n' "$HOSTC"
  } >> "$MAN"
  if [ "$l_frames" = - ]; then
    # the version query: a launch like any other (manifest block, attempt budget, crash and kill handling)
    bounded_run "$TMPD/ver.out" "$TMPD/ver.err" sh -c 'printf "pid=%s\n" "$$" >> "$1"; shift; exec "$@"' ivs-lane "$MAN" "$EXE" -V
  else
    bounded_run "$TMPD/fe.out" "$TMPD/fe.err" sh -c 'printf "pid=%s\n" "$$" >> "$1"; shift; exec "$@"' ivs-lane \
      "$MAN" "$EXE" -c "$CFG" -v -L "$MOD" "--max-frames=$l_frames" "--log-file=$LAST_LOG"
  fi
  LAST_STATUS=$BSTATUS
  if [ "$BKILLED" = 1 ]; then LAST_OUTCOME=killed
  elif [ "$BSTATUS" -ne 0 ]; then LAST_OUTCOME=crash
  else LAST_OUTCOME=clean; fi
  printf 'status=%s\noutcome=%s\n' "$LAST_STATUS" "$LAST_OUTCOME" >> "$MAN"
  if [ "$LAST_OUTCOME" != clean ]; then KEEP=1; CRASHES=$((CRASHES + 1)); return 1; fi
  return 0
}

# ---- log and options parsing: booleans only, nothing is printed or copied ---------------------------------------------------
log_geometry() { sed -n 's/.*Geometry: *\([0-9][0-9]*x[0-9][0-9]*\).*/\1/p' "$1" 2> /dev/null | head -n 1; }
log_sanitizer() { tr 'A-Z' 'a-z' < "$1" 2> /dev/null | grep -q 'sanitizer'; }
log_core_error() { grep -Eqi '\[ERROR\].*core' "$1" 2> /dev/null; }
check_options() {
  co_pfx=$(awk '!/^#/ && $1 == "key" { sub(/_.*/, "", $2); print $2 "_"; exit }' "$OPTPIN")
  co_f=$(grep -rl "^$co_pfx" "$TMPD/home" "$TMPD/config" 2> /dev/null | sort | head -n 1)
  if [ -z "$co_f" ]; then OPTIONS=not-observed; return 0; fi
  co_want=$(awk '!/^#/ && $1 == "key" { n = split($3, v, "|"); printf "%s=%s\n", $2, v[1] }' "$OPTPIN" | sort)
  co_got=$(sed -n "s/^\\($co_pfx[A-Za-z0-9_]*\\) *= *\"\\{0,1\\}\\([^\"]*\\)\"\\{0,1\\} *\$/\\1=\\2/p" "$co_f" | sort)
  co_n=$(grep -c "^$co_pfx" "$co_f")
  co_wn=$(printf '%s\n' "$co_want" | wc -l | tr -d ' ')
  if [ "$co_want" = "$co_got" ] && [ "$co_n" = "$co_wn" ]; then OPTIONS=yes; else OPTIONS=no; fi
}

# ---- stage 2: the two state commands, sent to this pid's own loopback listener only ---------------------------------------
# listener_loopback: reads `lsof -nP` output; succeeds only when there is at least one listener line and EVERY listener line names a
# loopback address (a wildcard or other-address bind would expose the frontend's command surface, so nothing is sent to it)
listener_loopback() {
  awk '$1 != "COMMAND" && NF { n++; if ($0 !~ /(127\.0\.0\.1|\[::1\]):[0-9]/) w++ } END { exit ((n > 0 && w == 0) ? 0 : 1) }'
}
send_cmd() { printf '%s' "$1" | nc -u -w 1 127.0.0.1 "$(limit udp-port)" > /dev/null 2>&1; }
# called once a second by bounded_run with the elapsed seconds and the frontend pid
state_hook() {
  case $1 in
    2)
      SH_OK=0
      if [ "$SELFTEST" = 1 ] && [ -n "${IVS_LANE_ST_STATE_BYPASS:-}" ]; then return 0; fi
      [ -n "$(log_geometry "$LAST_LOG")" ] || return 0
      command -v nc > /dev/null 2>&1 && command -v lsof > /dev/null 2>&1 || return 0
      lsof -nP -a -p "$2" -iUDP:"$(limit udp-port)" 2> /dev/null | listener_loopback || return 0
      SH_OK=1
      send_cmd SAVE_STATE
      ;;
    3) [ "${SH_OK:-0}" = 1 ] && send_cmd LOAD_STATE ;;
  esac
  return 0
}
parse_state() {
  ps_sv=$(sed -n 's/.*Saving state.*, \([0-9][0-9]*\) bytes.*/\1/p' "$1" 2> /dev/null | head -n 1)
  ps_ld=$(sed -n 's/.*Loading state.*, \([0-9][0-9]*\) bytes.*/\1/p' "$1" 2> /dev/null | head -n 1)
  STATE=not-observed
  if [ -n "$ps_sv" ] && [ -n "$ps_ld" ]; then
    if [ "$ps_sv" = "$ps_ld" ] && [ "$ps_sv" -gt 0 ] && ! grep -Eqi '\[ERROR\].*state' "$1"; then STATE=yes; else STATE=no; fi
  elif grep -Eqi '\[ERROR\].*state' "$1" 2> /dev/null; then
    STATE=no
  fi
}

# ---- the optional result packet: the pinned field set only, written through the one writer -----------------------------------
# write_packet <ran|not-run> <reason|->: one observation line per pin field; the writer's own stdout stays out of the lane's one line
write_packet() {
  wp_lane=$1; wp_reason=$2
  wp_fev=-
  if [ -n "$FEVER" ] && [ "$(pin_rows frontend-version | grep -cx -- "$FEVER")" -ge 1 ]; then wp_fev=$FEVER; fi
  wp_mv=-
  if printf '%s\n' "$MODVER" | grep -Eq '^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$'; then wp_mv=$MODVER; fi
  wp_g=not-observed
  if [ "$wp_lane" = ran ]; then
    case ${GEOMETRY:-not-observed} in match) wp_g=yes ;; mismatch) wp_g=no ;; esac
  fi
  wp_obs=$TMPD/packet-lines
  : > "$wp_obs" || internal 'cannot write the packet lines'
  while IFS= read -r wp_row || [ -n "$wp_row" ]; do
    case $wp_row in '' | '#'* | 'when '*) continue ;; esac
    wp_f=${wp_row%% *}
    case $wp_f in
      packet) wp_v=1 ;;
      lane) wp_v=$wp_lane ;;
      reason) wp_v=$wp_reason ;;
      frontend) wp_v=$(pin_val frontend-name) ;;
      frontend_version) wp_v=$wp_fev ;;
      host_class) wp_v=$HOSTC ;;
      module_version) wp_v=$wp_mv ;;
      content) wp_v=demo ;;
      attempts) wp_v=$LAUNCHES ;;
      crashes) wp_v=$CRASHES ;;
      frames_cap) wp_v=$(limit frames-load) ;;
      loaded) wp_v=not-observed; [ "$wp_lane" != ran ] || wp_v=${LOADED:-not-observed} ;;
      frames_ran) wp_v=not-observed; [ "$wp_lane" != ran ] || wp_v=${FRAMES:-not-observed} ;;
      snapshot) wp_v=not-observed; [ "$wp_lane" != ran ] || wp_v=${STATE:-not-observed} ;;
      options_registered) wp_v=not-observed; [ "$wp_lane" != ran ] || wp_v=${OPTIONS:-not-observed} ;;
      geometry_matches_runner) wp_v=$wp_g ;;
      input) wp_v=not-observed ;;
      *) internal 'unknown packet field' ;;
    esac
    printf '%s %s\n' "$wp_f" "$wp_v" >> "$wp_obs"
  done < "$PKTPIN"
  if ! sh "$ROOT/tools/frontend-report.sh" "$PKT_DIR/frontend-lane.packet" < "$wp_obs" > /dev/null; then
    printf 'frontend-lane: the packet could not be written\n' >&2
    exit 2
  fi
}

# ---- the lane --------------------------------------------------------------------------------------------------------------
lane_main() {
  umask 077
  # (1) CI
  if [ -n "${CI:-}" ] || [ -n "${GITHUB_ACTIONS:-}" ]; then
    printf 'frontend-lane: refusing to run in CI (CI or GITHUB_ACTIONS is set)\n' >&2
    notrun ci-environment
  fi
  # (2) usage
  if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    printf 'usage: frontend-lane.sh [--selftest] <extracted-asset-dir>\n' >&2
    exit 2
  fi
  ASSET=$1
  if [ -n "${IVS_LANE_PACKET_DIR:-}" ]; then
    PKT_DIR=$(physical "$IVS_LANE_PACKET_DIR") || { printf 'frontend-lane: the packet directory does not exist\n' >&2; notrun unsafe-output-path; }
    if inside_tree "$PKT_DIR"; then
      printf 'frontend-lane: the packet directory is inside the work tree\n' >&2
      notrun unsafe-output-path
    fi
    if [ -e "$PKT_DIR/frontend-lane.packet" ] || [ -h "$PKT_DIR/frontend-lane.packet" ]; then
      printf 'frontend-lane: the packet file already exists\n' >&2
      exit 2
    fi
  fi
  TIMEOUT=$(limit timeout-s); GRACE=$(limit grace-s); ATTEMPTS=$(limit attempts)
  if [ "$SELFTEST" = 1 ]; then
    TIMEOUT=${IVS_LANE_ST_TIMEOUT:-$TIMEOUT}; GRACE=${IVS_LANE_ST_GRACE:-$GRACE}; ATTEMPTS=${IVS_LANE_ST_ATTEMPTS:-$ATTEMPTS}
  fi
  # every limit is a positive integer of at most six digits: a missing or non-numeric row must never read as "no timeout"
  for lv in "$TIMEOUT" "$GRACE" "$ATTEMPTS" "$(limit frames-load)" "$(limit frames-state)" "$(limit udp-port)"; do
    case $lv in
      '' | *[!0-9]* | 0*) internal 'a limit of the pin is missing or not a positive integer' ;;
    esac
    [ "${#lv}" -le 6 ] || internal 'a limit of the pin is too long'
  done
  # (3) host class
  HOSTC=$(host_class) || { printf 'frontend-lane: unknown host\n' >&2; exit 2; }
  [ "$(pin_rows host-class | grep -cx -- "$HOSTC")" -eq 1 ] || { printf 'frontend-lane: unpinned host class\n' >&2; exit 2; }
  # (4) the isolated temp tree, outside the work tree
  TMPD=$(mktemp -d "${TMPDIR:-/tmp}/ivs-lane.XXXXXX" 2> /dev/null) || { printf 'frontend-lane: cannot make a temporary directory\n' >&2; exit 2; }
  trap cleanup EXIT
  trap 'exit 1' HUP INT TERM
  TMPD=$(physical "$TMPD") || internal 'cannot resolve the temp tree'
  if inside_tree "$TMPD"; then
    printf 'frontend-lane: the temporary directory is inside the work tree\n' >&2
    notrun unsafe-output-path
  fi
  mkdir "$TMPD/home" "$TMPD/tmp" "$TMPD/config" "$TMPD/system" "$TMPD/saves" "$TMPD/states" "$TMPD/shots" "$TMPD/core" || internal 'cannot make the tree'
  MD=${IVS_LANE_MANIFEST_DIR:-}
  if [ -n "$MD" ] && [ -d "$MD" ]; then MD=$(physical "$MD"); else MD=; fi
  if [ -z "$MD" ] || inside_tree "$MD"; then MD=$(physical "$(dirname "$TMPD")"); fi
  # (5) the staged asset directory
  AD=$(physical "$ASSET") || notrun module-not-staged
  if inside_tree "$AD"; then notrun module-not-staged; fi
  SOX=$(soext)
  MODNAME=; INFONAME=
  while IFS= read -r mrow || [ -n "$mrow" ]; do
    case $mrow in '' | '#'*) continue ;; esac
    mrow=$(printf '%s\n' "$mrow" | sed "s/@SOEXT@/$SOX/")
    [ -f "$AD/$mrow" ] || notrun module-not-staged
    case $mrow in *."$SOX") MODNAME=$mrow ;; *.info) INFONAME=$mrow ;; esac
  done < "$MEMPIN"
  [ -n "$MODNAME" ] && [ -n "$INFONAME" ] || notrun module-not-staged
  MODVER=$(sed -n 's/^display_version *= *"\([^"]*\)".*/\1/p' "$AD/$INFONAME" | head -n 1)
  [ -n "$MODVER" ] || notrun module-not-staged
  cp "$AD/$MODNAME" "$AD/$INFONAME" "$TMPD/core/" || internal 'cannot copy the module'
  if [ -n "$PKT_DIR" ]; then PKT_ON=1; fi
  MOD=$TMPD/core/$MODNAME
  CFG=$TMPD/config/retroarch.conf
  # (6) locate the frontend: executable-file test only, nothing is run
  EXE=$(locate_frontend) || notrun no-frontend
  # (7) a display
  case $(uname -s) in
    Darwin) [ -z "${SSH_CONNECTION:-}" ] || notrun no-display ;;
    *) [ -n "${DISPLAY:-}" ] || notrun no-display ;;
  esac
  # (8) a sanitizer-linked module, by the host's own library lister (the only programs ever run on the module)
  case $(uname -s) in Darwin) lt=otool ;; *) lt=ldd ;; esac
  if command -v "$lt" > /dev/null 2>&1; then
    case $lt in otool) ll=$(otool -L "$MOD" 2>&1) ;; *) ll=$(ldd "$MOD" 2>&1) ;; esac
    if printf '%s\n' "$ll" | tr 'A-Z' 'a-z' | grep -Eq 'clang_rt\.[a-z_]*san|lib(a|ub|t|m)san'; then notrun module-sanitizer-linked; fi
  fi
  # (9) the launch confirmation: no frontend process is started without it
  [ "${IVS_LANE_CONFIRM:-}" = "$(pin_val launch-confirm)" ] || notrun owner-paused
  # (10) a manifest kept from an earlier crash blocks the launch until the operator removes it
  for pk in "$MD"/ivs-lane-manifest.*; do
    [ -e "$pk" ] && notrun frontend-unstable
  done
  # (11) the version query: the first execution of the frontend, only reachable after the gate. It is a budgeted launch: a manifest
  # block is written first, it counts against the attempt budget, and a crash or a kill (or a version printed and then a crash) keeps
  # the manifest and stops the lane; nothing retries it.
  MAN=$TMPD/run-manifest
  : > "$MAN"
  launch "$(pin_val version-check)" - false || notrun frontend-unstable
  FEVER=$(sed -n 's/.*Version: *\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' "$TMPD/ver.out" "$TMPD/ver.err" | head -n 1)
  [ -n "$FEVER" ] && [ "$(pin_rows frontend-version | grep -cx -- "$FEVER")" -ge 1 ] || notrun frontend-version-unpinned
  # stage 1: load and frames
  [ "$LAUNCHES" -lt "$ATTEMPTS" ] || notrun frontend-unstable
  while :; do
    c1=$(pin_rows check | sed -n 1p)
    launch "$c1" "$(limit frames-load)" false
    if [ -z "$(log_geometry "$LAST_LOG")" ] && [ -f "$LAST_LOG" ] && log_sanitizer "$LAST_LOG"; then notrun module-sanitizer-linked; fi
    [ "$LAST_OUTCOME" = clean ] && break
    [ "$LAUNCHES" -lt "$ATTEMPTS" ] || notrun frontend-unstable
  done
  GEO=$(log_geometry "$LAST_LOG")
  LOADED=not-observed; FRAMES=not-observed; GEOMETRY=not-observed
  if [ -n "$GEO" ]; then
    LOADED=yes; FRAMES=yes
    if [ "$GEO" = "$(awk '$1 == "video.geometry" { print $2; exit }' "$GOLDEN")" ]; then GEOMETRY=match; else GEOMETRY=mismatch; fi
  elif log_core_error "$LAST_LOG"; then
    LOADED=no
  fi
  STATE=not-observed
  if [ "$LOADED" = yes ]; then
    c2=$(pin_rows check | sed -n 2p)
    while [ "$LAUNCHES" -lt "$ATTEMPTS" ]; do
      BR_HOOK=state_hook
      launch "$c2" "$(limit frames-state)" true
      BR_HOOK=
      if [ "$LAST_OUTCOME" = clean ]; then parse_state "$LAST_LOG"; break; fi
    done
  fi
  check_options
  INPUT=not-observed
  line="lane: ran $(pin_val frontend-name) $FEVER $HOSTC"
  for ob in $(pin_rows obs); do
    case $ob in
      loaded) ov=$LOADED ;; frames) ov=$FRAMES ;; state) ov=$STATE ;; options) ov=$OPTIONS ;; geometry) ov=$GEOMETRY ;; input) ov=$INPUT ;;
      *) internal "unknown observation $ob" ;;
    esac
    [ "$(pin_rows token | grep -cx -- "$ov")" -eq 1 ] || internal "value $ov is not a pinned token"
    line="$line $ob=$ov"
  done
  if [ "$PKT_ON" = 1 ]; then PKT_ON=0; write_packet ran -; fi
  printf '%s\n' "$line"
  exit 0
}

# ---- selftest ---------------------------------------------------------------------------------------------------------------
selftest() {
  SELFTEST=1
  printf 'frontend-lane: selftest: scrubbing inherited frontend, confirmation, packet and manifest variables, CI and display hints\n' >&2
  unset IVS_RETROARCH IVS_LANE_CONFIRM IVS_LANE_PACKET_DIR IVS_LANE_MANIFEST_DIR IVS_LANE_ST_BUNDLE CI GITHUB_ACTIONS SSH_CONNECTION
  unset IVS_LANE_ST_TIMEOUT IVS_LANE_ST_GRACE IVS_LANE_ST_ATTEMPTS
  DISPLAY=:selftest; export DISPLAY
  IVS_LANE_ST_STATE_BYPASS=1; export IVS_LANE_ST_STATE_BYPASS
  ST=$(mktemp -d "${TMPDIR:-/tmp}/ivs-lane-st.XXXXXX") || { printf 'frontend-lane: cannot make the selftest scratch\n' >&2; exit 2; }
  ST=$(physical "$ST")
  DECOY=
  trap 'if [ -n "$DECOY" ]; then kill "$DECOY" 2> /dev/null; fi; rm -rf "$ST"' EXIT
  trap 'exit 1' HUP INT TERM
  if inside_tree "$ST"; then printf 'frontend-lane: the selftest scratch is inside the work tree\n' >&2; exit 2; fi
  mkdir "$ST/tmp" "$ST/decoy-home" "$ST/wit1" "$ST/wit2" "$ST/wit3" || exit 1
  : > "$ST/decoy-home/keep"
  sleep 300 &
  DECOY=$!
  HOME=$ST/decoy-home; export HOME
  TMPDIR=$ST/tmp; export TMPDIR
  CASES=0; OKS=0; FL=; MDN=0
  # the fake asset directory: every member of the pin, empty, plus a one-line info
  ASSETD=$ST/asset
  SOX=$(soext)
  mk_asset() {
    ma_d=$1; mkdir -p "$ma_d" || return 1
    while IFS= read -r ar || [ -n "$ar" ]; do
      case $ar in '' | '#'*) continue ;; esac
      ar=$(printf '%s\n' "$ar" | sed "s/@SOEXT@/$SOX/")
      mkdir -p "$ma_d/$(dirname "$ar")"
      case $ar in *.info) printf 'display_version = "0.0.0"\n' > "$ma_d/$ar" ;; *) : > "$ma_d/$ar" ;; esac
    done < "$MEMPIN"
  }
  mk_asset "$ASSETD" || exit 1
  awk '!/^#/ && $1 == "key" { n = split($3, v, "|"); printf "%s = \"%s\"\n", $2, v[1] }' "$OPTPIN" > "$ST/opts-good"
  awk '!/^#/ && $1 == "key" { n = split($3, v, "|"); printf "%s = \"%s\"\n", $2, v[2] }' "$OPTPIN" > "$ST/opts-bad"
  # the stub frontend: carries the marker line only the selftest writes
  STUB=$ST/frontend-under-test
  cat > "$STUB" << 'STUBEOF'
#!/bin/sh
# ivs-lane-selftest-stub
sc=$IVS_ST_SCRATCH
mode=$IVS_ST_MODE
env | grep -E '^(XDG_|IVS_|LD_|DYLD_|RETROARCH_)' >> "$sc/stub-env"
env | sed 's/=.*//' >> "$sc/stub-envnames"
printf '%s\n' "$mode" >> "$sc/stub-calls"
if [ "$1" = -V ]; then
  for vm in "${HOME%/home}/run-manifest"; do
    cp "$vm" "$sc/stub-vmanifest" 2> /dev/null
    if grep -q "^pid=$$\$" "$vm" 2> /dev/null; then printf 'ok\n' >> "$sc/stub-vmanifest-seen"; fi
  done
  if [ "$mode" = version-bad ]; then printf 'Version: 1.99.0\n'; else printf 'Version: 1.22.2 (Git deadbeef)\n'; fi
  if [ "$mode" = version-crash ]; then exit 3; fi
  exit 0
fi
cfg=; log=; prev=
for a in "$@"; do
  case $a in --log-file=*) log=${a#--log-file=} ;; esac
  [ "$prev" = -c ] && cfg=$a
  prev=$a
done
cdir=${cfg%/*}; troot=${cdir%/*}
n=$(($(wc -l 2> /dev/null < "$sc/stub-launches" || echo 0) + 1))
printf '%s\n' "$mode" >> "$sc/stub-launches"
printf '%s\n' "$$" > "$sc/stub-pid"
if grep -q "^pid=$$\$" "$troot/run-manifest" 2> /dev/null; then printf 'ok\n' >> "$sc/stub-manifest-seen"; fi
cp "$troot/run-manifest" "$sc/stub-manifest.$n" 2> /dev/null
cp "$cfg" "$sc/stub-cfg.$n" 2> /dev/null
printf '%s\n' "$HOME" > "$sc/stub-home"
states() { printf '[INFO] [State]: Saving state "x", %s bytes.\n[INFO] [State]: Loading state "x", %s bytes.\n' "$1" "$2" >> "$log"; }
geom() { printf '[INFO] [Core]: Geometry: %s, Aspect: 1.333, FPS: 59.92, Sample rate: 48000.00 Hz.\n' "$1" >> "$log"; }
case $mode in
  good | state-good) geom 159x192; states 4328 4328; cp "$sc/opts-good" "$HOME/core-options.opt"; exit 0 ;;
  state-size-mismatch) geom 159x192; states 4328 4000; cp "$sc/opts-good" "$HOME/core-options.opt"; exit 0 ;;
  state-absent) geom 159x192; cp "$sc/opts-good" "$HOME/core-options.opt"; exit 0 ;;
  stage2-crash) if [ "$n" -ge 2 ]; then exit 3; fi; geom 159x192; states 4328 4328; cp "$sc/opts-good" "$HOME/core-options.opt"; exit 0 ;;
  geometry-mismatch) geom 160x192; cp "$sc/opts-good" "$HOME/core-options.opt"; exit 0 ;;
  no-geometry) printf '[INFO] nothing of note\n' >> "$log"; exit 0 ;;
  sanitizer) printf '[ERROR] [Core]: dlopen failed: Sanitizer load violates platform policy\n' >> "$log"; exit 1 ;;
  crash) exit 3 ;;
  hang) trap '' TERM; while :; do sleep 1; done ;;
  options-bad) geom 159x192; cp "$sc/opts-bad" "$HOME/core-options.opt"; exit 0 ;;
esac
exit 0
STUBEOF
  chmod 700 "$STUB"
  for wn in 1:retroarch 2:RetroArch 3:bundle; do
    wd=${wn%%:*}; wf=${wn#*:}
    printf '#!/bin/sh\nprintf x > "%s/ran.%s"\n' "$ST" "$wf" > "$ST/wit$wd/$wf"
    chmod 700 "$ST/wit$wd/$wf"
  done
  st_confirm() {
    case $1 in *..*) return 1 ;; "$ST"/*) ;; *) return 1 ;; esac
    [ -f "$1" ] || return 1
    grep -q '^# ivs-lane-selftest-stub$' "$1" || return 1
    IVS_LANE_CONFIRM=$(pin_val launch-confirm); export IVS_LANE_CONFIRM
  }
  # runlane: the lane in a subshell with the stub as the frontend. X_MODE, X_CONFIRM (1/0), X_EXE, X_ASSET, X_EXTRA (shell text).
  X_MODE=good; X_CONFIRM=1; X_EXE=$STUB; X_ASSET=$ASSETD; X_EXTRA=:
  runlane() {
    rm -f "$ST"/stub-* "$ST"/ran.*
    MDN=$((MDN + 1)); MDD=$ST/md.$MDN; mkdir "$MDD"
    OUT=$( (
      IVS_RETROARCH=$X_EXE; IVS_ST_MODE=$X_MODE; IVS_ST_SCRATCH=$ST; IVS_LANE_MANIFEST_DIR=$MDD
      export IVS_RETROARCH IVS_ST_MODE IVS_ST_SCRATCH IVS_LANE_MANIFEST_DIR
      if [ "$X_CONFIRM" = 1 ]; then st_confirm "$X_EXE" || exit 1; fi
      eval "$X_EXTRA"
      lane_main "$X_ASSET"
    ) 2> "$ST/err" )
    RC=$?
  }
  resetx() { X_MODE=good; X_CONFIRM=1; X_EXE=$STUB; X_ASSET=$ASSETD; X_EXTRA=:; }
  nlaunch() { if [ -f "$ST/stub-launches" ]; then wc -l < "$ST/stub-launches" | tr -d ' '; else printf '0\n'; fi; }
  kept() { ls "$MDD" 2> /dev/null | grep -c '^ivs-lane-manifest\.'; }
  eq() { [ "$1" = "$2" ] || FL="$FL $3 (got '$1' want '$2');"; }
  t() { td=$1; shift; "$@" || FL="$FL $td;"; }
  nt() { td=$1; shift; if "$@"; then FL="$FL $td;"; fi; }
  pass() { CASES=$((CASES + 1)); OKS=$((OKS + 1)); printf -- '-- lane-case %s ok\n' "$1"; }
  fin() { if [ -z "$FL" ]; then pass "$1"; else CASES=$((CASES + 1)); printf -- '-- FAIL lane-case %s:%s\n' "$1" "$FL"; fi; FL=; resetx; }
  HOSTC=$(host_class) || { printf 'frontend-lane: unknown host\n' >&2; exit 2; }
  FEV=$(pin_rows frontend-version | sed -n 1p)
  FN=$(pin_val frontend-name)
  RAN="lane: ran $FN $FEV $HOSTC"
  TITLEP=$(pin_val window-title-prefix)
  C1=$(pin_rows check | sed -n 1p)

  # good
  runlane
  eq "$OUT" "$RAN loaded=yes frames=yes state=yes options=yes geometry=match input=not-observed" 'good line'
  eq "$RC" 0 'good exit'
  C2=$(pin_rows check | sed -n 2p)
  eq "$(grep -c '^block=' "$ST/stub-manifest.2" 2> /dev/null)" 3 'good: three manifest blocks (version query, stage 1, stage 2)'
  t 'good: stage 1 check name' grep -qx "check=$C1" "$ST/stub-manifest.2"
  t 'good: stage 2 check name' grep -qx "check=$C2" "$ST/stub-manifest.2"
  fin good
  # geometry-mismatch
  X_MODE=geometry-mismatch; runlane
  case $OUT in *' geometry=mismatch '*) ;; *) FL="$FL no geometry=mismatch ($OUT);" ;; esac
  fin geometry-mismatch
  # no-geometry
  X_MODE=no-geometry; runlane
  eq "$OUT" "$RAN loaded=not-observed frames=not-observed state=not-observed options=not-observed geometry=not-observed input=not-observed" 'no-geometry line'
  fin no-geometry
  # sanitizer
  X_MODE=sanitizer; runlane
  eq "$OUT" 'lane: not-run: module-sanitizer-linked' 'sanitizer line'; eq "$RC" 77 'sanitizer exit'
  eq "$(nlaunch)" 1 'sanitizer is not retried'
  fin sanitizer
  # crash-budget
  X_MODE=crash; runlane
  eq "$OUT" 'lane: not-run: frontend-unstable' 'crash line'; eq "$RC" 77 'crash exit'
  eq "$(nlaunch)" "$(( $(limit attempts) - 1 ))" 'crash launches (the version query is one attempt)'
eq "$(wc -l < "$ST/stub-calls" | tr -d ' ')" "$(limit attempts)" 'crash executions equal the attempt budget'
  fin crash-budget
  # hang-bounded
  X_MODE=hang; X_EXTRA='IVS_LANE_ST_TIMEOUT=1; IVS_LANE_ST_GRACE=1; IVS_LANE_ST_ATTEMPTS=2; export IVS_LANE_ST_TIMEOUT IVS_LANE_ST_GRACE IVS_LANE_ST_ATTEMPTS'; runlane
  eq "$OUT" 'lane: not-run: frontend-unstable' 'hang line'
  hp=$(cat "$ST/stub-pid" 2> /dev/null)
  t 'hang pid recorded' test -n "$hp"
  nt 'hang pid still alive' alive "${hp:-999999999}"
  fin hang-bounded
  # version-unpinned
  X_MODE=version-bad; runlane
  eq "$OUT" 'lane: not-run: frontend-version-unpinned' 'version line'; eq "$RC" 77 'version exit'
  eq "$(nlaunch)" 0 'no stage launch after an unpinned version'
  fin version-unpinned
  # version-unpinned-packet (WR-01): an unpinned version with a packet directory is a not-run packet with no version, not an exit-2 refusal
  PKV=$ST/pk-ver; mkdir "$PKV"
  X_MODE=version-bad; X_EXTRA="IVS_LANE_PACKET_DIR=$PKV; export IVS_LANE_PACKET_DIR"; runlane
  eq "$OUT" 'lane: not-run: frontend-version-unpinned' 'version-packet line'; eq "$RC" 77 'version-packet exit'
  t 'the version packet exists' test -f "$PKV/frontend-lane.packet"
  t 'the version packet names no version' grep -qx 'frontend_version -' "$PKV/frontend-lane.packet"
  t 'the version packet names the reason' grep -qx 'reason frontend-version-unpinned' "$PKV/frontend-lane.packet"
  PKN=$(awk '!/^#/ && NF && $1 != "when" { c++ } END { print c + 0 }' "$PKTPIN")
  t 'the version packet passes the checker' sh -c 'sh "$1" "$2" "$3" "$4" | grep -qx -- "-- frontend-packet fields=$5"' x "$ROOT/tools/check/frontend-packet.sh" "$PKTPIN" "$PIN" "$PKV/frontend-lane.packet" "$PKN"
  fin version-unpinned-packet
  # version-query-budgeted (WR-03): the query writes a manifest block first and counts against the attempt budget
  runlane
  t 'the version query saw its own pid in the manifest' test -f "$ST/stub-vmanifest-seen"
  t 'the version query block names the version check' grep -qx "check=$(pin_val version-check)" "$ST/stub-vmanifest"
  eq "$(wc -l < "$ST/stub-calls" | tr -d ' ')" 3 'good: the query and two stage launches'
  fin version-query-budgeted
  # version-query-crash (WR-03): a version printed and then a crash keeps the manifest, stops the lane and launches nothing
  X_MODE=version-crash; runlane
  eq "$OUT" 'lane: not-run: frontend-unstable' 'version-crash line'; eq "$RC" 77 'version-crash exit'
  eq "$(nlaunch)" 0 'version-crash: no stage launch'
  eq "$(wc -l < "$ST/stub-calls" | tr -d ' ')" 1 'version-crash: one execution'
  eq "$(kept)" 1 'version-crash: one kept manifest'
  kf=$(ls "$MDD"/ivs-lane-manifest.* 2> /dev/null | head -n 1)
  t 'version-crash: the kept manifest names the version check' grep -qx "check=$(pin_val version-check)" "$kf"
  t 'version-crash: the crash outcome is kept' grep -qx 'outcome=crash' "$kf"
  fin version-query-crash
  # bare-name-no-path-search (WR-02): a slash-less IVS_RETROARCH is run from the directory it was tested in, never found on PATH
  mkdir "$ST/bare-cwd" "$ST/wit4" || exit 1
  cp "$STUB" "$ST/bare-cwd/fe-bare"; chmod 700 "$ST/bare-cwd/fe-bare"
  printf '#!/bin/sh\nprintf x > "%s/ran.pathhit"\n' "$ST" > "$ST/wit4/fe-bare"; chmod 700 "$ST/wit4/fe-bare"
  rm -f "$ST"/stub-* "$ST"/ran.*
  MDN=$((MDN + 1)); MDD=$ST/md.$MDN; mkdir "$MDD"
  OUT=$( (
    cd "$ST/bare-cwd" || exit 1
    IVS_RETROARCH=fe-bare; IVS_ST_MODE=good; IVS_ST_SCRATCH=$ST; IVS_LANE_MANIFEST_DIR=$MDD; PATH=$ST/wit4:$PATH
    export IVS_RETROARCH IVS_ST_MODE IVS_ST_SCRATCH IVS_LANE_MANIFEST_DIR PATH
    st_confirm "$ST/bare-cwd/fe-bare" || exit 1
    lane_main "$ASSETD"
  ) 2> "$ST/err" ); RC=$?
  eq "$OUT" "$RAN loaded=yes frames=yes state=yes options=yes geometry=match input=not-observed" 'bare-name line'
  nt 'the PATH witness ran for a bare name' test -e "$ST/ran.pathhit"
  t 'the working-directory frontend ran' test -f "$ST/stub-calls"
  fin bare-name-no-path-search
  # no-frontend: a set IVS_RETROARCH is authoritative even with a witness first on PATH
  X_EXE=$ST/missing-frontend; X_CONFIRM=0; X_EXTRA="PATH=$ST/wit1:$ST/wit2:\$PATH; export PATH"; runlane
  eq "$OUT" 'lane: not-run: no-frontend' 'no-frontend line'; eq "$RC" 77 'no-frontend exit'
  nt 'a witness ran' test -e "$ST/ran.retroarch"
  nt 'a witness ran (upper)' test -e "$ST/ran.RetroArch"
  fin no-frontend
  # module-not-staged
  mk_asset "$ST/asset-short" && rm -f "$ST/asset-short/SHA256SUMS"
  X_ASSET=$ST/asset-short; runlane
  eq "$OUT" 'lane: not-run: module-not-staged' 'not-staged line'; eq "$RC" 77 'not-staged exit'
  eq "$(nlaunch)" 0 'not-staged launches'
  fin module-not-staged
  # ci-environment
  X_EXTRA='CI=1; export CI'; runlane
  eq "$OUT" 'lane: not-run: ci-environment' 'ci line'; eq "$RC" 2 'ci exit'
  eq "$(nlaunch)" 0 'ci launches'
  fin ci-environment
  # unsafe-tmp
  mkdir -p "$ROOT/build"
  UT=$(mktemp -d "$ROOT/build/ivs-lane-st-tmp.XXXXXX")
  X_EXTRA="TMPDIR=$UT; export TMPDIR"; runlane
  eq "$OUT" 'lane: not-run: unsafe-output-path' 'unsafe-tmp line'; eq "$RC" 2 'unsafe-tmp exit'
  eq "$(ls "$UT" | wc -l | tr -d ' ')" 0 'unsafe-tmp tree removed'
  rm -rf "$UT"
  fin unsafe-tmp
  # options-bad
  X_MODE=options-bad; runlane
  case $OUT in *' options=no '*) ;; *) FL="$FL no options=no ($OUT);" ;; esac
  fin options-bad
  # cleanup-and-stdout
  runlane
  eq "$(printf '%s\n' "$OUT" | wc -l | tr -d ' ')" 1 'stdout is one line'
  eq "$(ls "$ST/tmp" | grep -c '^ivs-lane\.')" 0 'no temp tree left'
  fin cleanup-and-stdout
  # module-in-tree
  IT=$(mktemp -d "$ROOT/build/ivs-lane-st-asset.XXXXXX")
  mk_asset "$IT/asset"
  X_ASSET=$IT/asset; runlane
  eq "$OUT" 'lane: not-run: module-not-staged' 'in-tree line'
  eq "$(ls "$ST"/stub-* 2> /dev/null | wc -l | tr -d ' ')" 0 'in-tree: the stub was never called'
  rm -rf "$IT"
  fin module-in-tree
  # launch-unconfirmed
  X_CONFIRM=0; runlane
  eq "$OUT" 'lane: not-run: owner-paused' 'unconfirmed line'; eq "$RC" 77 'unconfirmed exit'
  nt 'the stub was called without confirmation' test -e "$ST/stub-calls"
  fin launch-unconfirmed
  # manifest-before-load
  runlane
  t 'the stub saw its own pid in the manifest' test -f "$ST/stub-manifest-seen"
  for mk in executable module config log check window-title; do
    t "manifest has $mk" grep -q "^$mk=." "$ST/stub-manifest.1"
  done
  fin manifest-before-load
  # manifest-kept-on-crash
  X_MODE=crash; runlane
  eq "$(kept)" 1 'one kept manifest'
  kf=$(ls "$MDD"/ivs-lane-manifest.* 2> /dev/null | head -n 1)
  eq "$(ls -l "$kf" 2> /dev/null | cut -c1-10)" '-rw-------' 'manifest mode'
  t 'status line kept' grep -q '^status=3$' "$kf"
  t 'outcome line kept' grep -q '^outcome=crash$' "$kf"
  nt 'log text kept' grep -qi 'geometry' "$kf"
  X_MODE=good; runlane
  eq "$(kept)" 0 'a clean run keeps no manifest'
  fin manifest-kept-on-crash
  # prior-crash-blocks
  rm -f "$ST"/stub-* "$ST"/ran.*
  MDN=$((MDN + 1)); MDD=$ST/md.$MDN; mkdir "$MDD"; : > "$MDD/ivs-lane-manifest.AAAAAA"
  OUT=$( (
    IVS_RETROARCH=$STUB; IVS_ST_MODE=good; IVS_ST_SCRATCH=$ST; IVS_LANE_MANIFEST_DIR=$MDD
    export IVS_RETROARCH IVS_ST_MODE IVS_ST_SCRATCH IVS_LANE_MANIFEST_DIR
    st_confirm "$STUB" || exit 1
    lane_main "$ASSETD"
  ) 2> "$ST/err" ); RC=$?
  eq "$OUT" 'lane: not-run: frontend-unstable' 'prior-crash line'; eq "$RC" 77 'prior-crash exit'
  nt 'the stub was called despite a kept manifest' test -e "$ST/stub-calls"
  fin prior-crash-blocks
  # config-rules
  TMPD=$ST/cfgtest; mkdir "$TMPD"
  compose_config "$ST/cfg-good" false "$C1"
  t 'a good config is accepted' config_rules_ok "$ST/cfg-good"
  compose_config "$ST/cfg-md" false "$C1" "$(pin_val menu-driver-refused)"
  nt 'the refused menu driver is accepted' config_rules_ok "$ST/cfg-md"
  compose_config "$ST/cfg-mic" false "$C1" '' true
  nt 'the microphone on is accepted' config_rules_ok "$ST/cfg-mic"
  compose_config "$ST/cfg-sav" false "$C1" '' '' true
  nt 'saving on exit is accepted' config_rules_ok "$ST/cfg-sav"
  compose_config "$ST/cfg-lang" false "$C1" '' '' '' 5
  nt 'a non-zero language is accepted' config_rules_ok "$ST/cfg-lang"
  TMPD=
  fin config-rules
  # window-title
  runlane
  eq "$(cat "$ST/stub-manifest.1" | sed -n 's/^window-title=//p' | tail -n 1)" "$TITLEP $C1" 'manifest title'
  nt 'a title key is written with the shipped pin' grep -q "$TITLEP" "$ST/stub-cfg.1"
  sed 's/^window-title-key .*/window-title-key dummy_title_key/' "$PIN" > "$ST/pin-title"
  X_EXTRA="PIN=$ST/pin-title"; runlane
  t 'the config carries the full title' grep -qx "dummy_title_key = \"$TITLEP $C1\"" "$ST/stub-cfg.1"
  t 'the stage 2 config carries the full title' grep -qx "dummy_title_key = \"$TITLEP $C2\"" "$ST/stub-cfg.2"
  eq "$(sed -n 's/^window-title=//p' "$ST/stub-manifest.2" | tail -n 1)" "$TITLEP $C2" 'manifest title (stage 2)'
  eq "$(sed -n 's/^window-title=//p' "$ST/stub-manifest.1" | tail -n 1)" "$TITLEP $C1" 'manifest title (dummy key)'
  fin window-title
  # own-pid-only
  t 'the decoy process is alive' alive "$DECOY"
  fin own-pid-only
  # shared-state-untouched
  before=$(find "$HOME" | sort)
  runlane
  eq "$(find "$HOME" | sort)" "$before" 'the decoy home changed'
  sh_home=$(cat "$ST/stub-home" 2> /dev/null)
  case $sh_home in "$ST"/tmp/ivs-lane.*/home) ;; *) FL="$FL the stub saw HOME $sh_home;" ;; esac
  fin shared-state-untouched
  # unset-no-fallback
  X_EXE=; X_CONFIRM=0
  X_EXTRA="IVS_RETROARCH=; PATH=$ST/wit1:$ST/wit2:\$PATH; IVS_LANE_ST_BUNDLE=$ST/wit3/bundle; export PATH IVS_LANE_ST_BUNDLE"; runlane
  eq "$OUT" 'lane: not-run: no-frontend' 'unset line'
  nt 'a lower-case witness ran' test -e "$ST/ran.retroarch"
  nt 'an upper-case witness ran' test -e "$ST/ran.RetroArch"
  nt 'the bundle witness ran' test -e "$ST/ran.bundle"
  fin unset-no-fallback
  # locate-only-no-exec
  lp=$( ( SELFTEST=0; IVS_RETROARCH=; PATH=$ST/wit1:$PATH; export PATH; unset IVS_LANE_CONFIRM; locate_frontend ) )
  eq "$lp" "$ST/wit1/retroarch" 'the lookup returns the witness'
  rm -f "$ST"/stub-* "$ST"/ran.*
  MDN=$((MDN + 1)); MDD=$ST/md.$MDN; mkdir "$MDD"
  OUT=$( (
    SELFTEST=0; IVS_RETROARCH=; PATH=$ST/wit1:$PATH; IVS_LANE_MANIFEST_DIR=$MDD; export PATH IVS_LANE_MANIFEST_DIR
    unset IVS_LANE_CONFIRM
    lane_main "$ASSETD"
  ) 2> "$ST/err" ); RC=$?
  eq "$OUT" 'lane: not-run: owner-paused' 'normal-mode line'
  nt 'the normal-mode witness ran' test -e "$ST/ran.retroarch"
  fin locate-only-no-exec
  # confirm-scope
  ( st_confirm /nonexistent-outside/frontend-under-test; r=$?; [ "$r" -ne 0 ] && [ -z "${IVS_LANE_CONFIRM:-}" ] ) || FL="$FL an outside path was confirmed;"
  ( st_confirm "$ST/../frontend-under-test"; r=$?; [ "$r" -ne 0 ] && [ -z "${IVS_LANE_CONFIRM:-}" ] ) || FL="$FL a traversal path was confirmed;"
  ( st_confirm "$ST/wit1/retroarch"; r=$?; [ "$r" -ne 0 ] && [ -z "${IVS_LANE_CONFIRM:-}" ] ) || FL="$FL an unmarked witness was confirmed;"
  ( st_confirm "$STUB" && [ "$IVS_LANE_CONFIRM" = "$(pin_val launch-confirm)" ] ) || FL="$FL the scratch stub was not confirmed;"
  t 'the confirmation leaked out of a case' test -z "${IVS_LANE_CONFIRM:-}"
  fin confirm-scope

  # frontend-env-scrubbed (WR-05): the frontend child sees an allowlisted environment, not the operator's
  X_EXTRA='XDG_DATA_HOME=/nonexistent-ivs-data; XDG_CACHE_HOME=/nonexistent-ivs-cache; XDG_STATE_HOME=/nonexistent-ivs-state; LD_LIBRARY_PATH=/nonexistent-ivs-ld; DYLD_LIBRARY_PATH=/nonexistent-ivs-ld; RETROARCH_TEST=1; IVS_OTHER=1; export XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME LD_LIBRARY_PATH DYLD_LIBRARY_PATH RETROARCH_TEST IVS_OTHER'
  runlane
  eq "$RC" 0 'env-scrub exit'
  nt 'IVS_LANE_CONFIRM reached the frontend' grep -q '^IVS_LANE_CONFIRM=' "$ST/stub-env"
  nt 'IVS_OTHER reached the frontend' grep -q '^IVS_OTHER=' "$ST/stub-env"
  nt 'a loader variable reached the frontend' grep -Eq '^(LD_|DYLD_)' "$ST/stub-env"
  nt 'a RETROARCH variable reached the frontend' grep -q '^RETROARCH_' "$ST/stub-env"
  nt 'a leaked XDG path reached the frontend' grep -q 'nonexistent-ivs' "$ST/stub-env"
  nt 'an XDG path outside the temp tree' sh -c 'grep "^XDG_" "$1" | grep -v "^XDG_RUNTIME_DIR=" | grep -v "=$2/ivs-lane\."' x "$ST/stub-env" "$ST/tmp"
  t 'the XDG base directories are set' sh -c 'for v in XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME XDG_CONFIG_HOME; do grep -q "^$v=" "$1" || exit 1; done' x "$ST/stub-env"
  t 'HOME is still passed' grep -qx 'HOME' "$ST/stub-envnames"
  fin frontend-env-scrubbed
  # limits-validated (IN-05): a non-numeric or zero limit is an internal error before any launch
  for bl in IVS_LANE_ST_TIMEOUT=abc IVS_LANE_ST_ATTEMPTS=0 IVS_LANE_ST_GRACE=1x; do
    X_EXTRA="${bl%%=*}=${bl#*=}; export ${bl%%=*}"
    runlane
    eq "$RC" 1 "limit $bl exit"
    eq "$OUT" '' "limit $bl prints no result line"
    t "limit $bl launches nothing" test ! -e "$ST/stub-calls"
  done
  grep -v '^limit timeout-s ' "$PIN" > "$ST/pin-nolimit"
  X_EXTRA="PIN=$ST/pin-nolimit"; runlane
  eq "$RC" 1 'a missing timeout row exit'
  eq "$OUT" '' 'a missing timeout row prints no result line'
  t 'a missing timeout row launches nothing' test ! -e "$ST/stub-calls"
  fin limits-validated
  # listener-loopback (WR-04): only a listener bound to a loopback address may receive the state commands
  lsl='COMMAND PID USER FD TYPE DEVICE SIZE/OFF NODE NAME'
  lb_ok=$(printf '%s\nfe 1 u 5u IPv4 0x1 0t0 UDP 127.0.0.1:55497\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_v6=$(printf '%s\nfe 1 u 5u IPv6 0x1 0t0 UDP [::1]:55497\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_wild=$(printf '%s\nfe 1 u 5u IPv4 0x1 0t0 UDP *:55497\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_any=$(printf '%s\nfe 1 u 5u IPv4 0x1 0t0 UDP 0.0.0.0:55497\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_mix=$(printf '%s\nfe 1 u 5u IPv4 0x1 0t0 UDP 127.0.0.1:55497\nfe 1 u 6u IPv6 0x2 0t0 UDP *:55497\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_none=$(printf '%s\n' "$lsl" | listener_loopback && echo y || echo n)
  lb_empty=$(printf '' | listener_loopback && echo y || echo n)
  eq "$lb_ok" y 'a 127.0.0.1 listener'; eq "$lb_v6" y 'a ::1 listener'
  eq "$lb_wild" n 'a wildcard listener'; eq "$lb_any" n 'a 0.0.0.0 listener'; eq "$lb_mix" n 'a loopback plus wildcard listener'
  eq "$lb_none" n 'a header only'; eq "$lb_empty" n 'no listener'
  fin listener-loopback
  # state-good: equal sizes, parsed from the stub's log (the real send and the listener check are bypassed by the selftest switch)
  X_MODE=state-good; runlane
  case $OUT in *' state=yes '*) ;; *) FL="$FL no state=yes ($OUT);" ;; esac
  t 'the stage 2 config enables the command port' grep -q '^network_cmd_enable = "true"$' "$ST/stub-cfg.2"
  t 'the stage 1 config keeps the command port off' grep -q '^network_cmd_enable = "false"$' "$ST/stub-cfg.1"
  fin state-good
  # state-size-mismatch
  X_MODE=state-size-mismatch; runlane
  case $OUT in *' state=no '*) ;; *) FL="$FL no state=no ($OUT);" ;; esac
  fin state-size-mismatch
  # state-absent
  X_MODE=state-absent; runlane
  case $OUT in *' state=not-observed '*) ;; *) FL="$FL no state=not-observed ($OUT);" ;; esac
  fin state-absent
  # stage2-crash
  X_MODE=stage2-crash; runlane
  case $OUT in "$RAN loaded=yes frames=yes state=not-observed "*) ;; *) FL="$FL not a ran line with state=not-observed ($OUT);" ;; esac
  eq "$RC" 0 'stage2-crash exit'
  eq "$(kept)" 1 'stage2-crash kept manifest'
  kf=$(ls "$MDD"/ivs-lane-manifest.* 2> /dev/null | head -n 1)
  eq "$(grep '^check=' "$kf" 2> /dev/null | tail -n 1)" "check=$C2" 'last block names stage 2'
  eq "$(grep -c '^outcome=crash$' "$kf" 2> /dev/null)" 1 'crashes counted'
  fin stage2-crash
  # packet-written: the stub run into a scratch directory leaves one packet that passes the checker (plan 76-02)
  PKD=$ST/pk-ok; mkdir "$PKD"
  X_EXTRA="IVS_LANE_PACKET_DIR=$PKD; export IVS_LANE_PACKET_DIR"; runlane
  eq "$RC" 0 'packet-written exit'
  eq "$(printf '%s\n' "$OUT" | wc -l | tr -d ' ')" 1 'packet-written: stdout is one line'
  t 'the packet file exists' test -f "$PKD/frontend-lane.packet"
  PKN=$(awk '!/^#/ && NF && $1 != "when" { c++ } END { print c + 0 }' "$PKTPIN")
  t 'the packet passes the checker' sh -c 'sh "$1" "$2" "$3" "$4" | grep -qx -- "-- frontend-packet fields=$5"' x "$ROOT/tools/check/frontend-packet.sh" "$PKTPIN" "$PIN" "$PKD/frontend-lane.packet" "$PKN"
  eq "$(ls -a "$PKD" | grep -vc '^\.\.\?$')" 1 'only the packet is in the directory'
  fin packet-written
  # packet-unsafe-dir: a directory inside the work tree is refused and nothing is written
  mkdir -p "$ROOT/build"
  PKI=$(mktemp -d "$ROOT/build/ivs-lane-st-pk.XXXXXX")
  X_EXTRA="IVS_LANE_PACKET_DIR=$PKI; export IVS_LANE_PACKET_DIR"; runlane
  eq "$OUT" 'lane: not-run: unsafe-output-path' 'packet-unsafe-dir line'; eq "$RC" 2 'packet-unsafe-dir exit'
  eq "$(ls "$PKI" | wc -l | tr -d ' ')" 0 'nothing was written inside the tree'
  eq "$(nlaunch)" 0 'packet-unsafe-dir launches'
  rm -rf "$PKI"
  fin packet-unsafe-dir


  printf -- '-- lane-selftest cases=%s ok=%s\n' "$CASES" "$OKS"
  [ "$CASES" = "$OKS" ]
}

case ${1:-} in
  --selftest)
    [ "$#" -eq 1 ] || { printf 'usage: frontend-lane.sh --selftest\n' >&2; exit 2; }
    selftest
    exit $?
    ;;
esac
lane_main "$@"
