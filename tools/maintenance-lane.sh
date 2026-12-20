#!/bin/sh
# SPDX-License-Identifier: MIT
# The scheduled maintenance lane (plan 98-01, LAN-01, LAN-02, D-98-02, D-98-04).
#
# This is the one script .github/workflows/maintenance.yml runs on a dispatch or the weekly schedule.
# It is NEVER a required check and never gates a release: a red lane is a recorded disposition. The
# lane runs each limb twice - the real case must pass and a planted twin must fail by its named
# token - so a green lane cannot hide a broken check (T-98-02).
#
# Limbs (this plan): the fuzz limb, the bench limb and the release dry run.
#   1. fuzz   configure build/fuzz with IVS_ENABLE_LIBFUZZER=ON, build ivs_fuzz_ivsc and
#             ivs_fuzz_snapshot, run each from build/fuzz/tests/ against a scratch corpus, and require
#             stat::number_of_executed_units above zero. Planted twin: a scratch aborting target,
#             which must exit 77 with the libFuzzer deadly-signal summary.
#   2. bench  build/release/tools/bench/ivs-bench prints realtime_x (column 17); the floor is 5.
#             Planted twin (milestone scope): a scratch COPY of the bench source with a deliberate
#             bounded busy-wait inside the timed span, so realtime_x is deterministically below 1.0
#             and fails bench-floor. The shipped bench and the floor are untouched; the -O0 build is
#             recorded only as an observation.
#   3. release  the real dry run, sh tools/release.sh --no-gate --no-planning, with the tag derived
#             from the three IVS_API_VERSION macros of core/include/ivs/ivs.h and passed as --tag:
#             GitHub sets GITHUB_REF_NAME to the branch on workflow_dispatch and to the default branch
#             on schedule, and release.sh takes it when no --tag is given and refuses a branch name.
#             No --publish and no gh call are reachable. Planted twin: a scratch archive whose one
#             inner SHA256SUMS digest is wrong, refused by the real release-assets inner judge.
#
# Modes:
#   sh tools/maintenance-lane.sh                 the hosted run: gate --public, then every limb
#   sh tools/maintenance-lane.sh --fuzz-only     the fuzz limb alone (local)
#   sh tools/maintenance-lane.sh --bench-only    the bench limb alone (local; needs build/release)
#   sh tools/maintenance-lane.sh --release-only  the release dry-run limb alone (local; needs build/release)
#   sh tools/maintenance-lane.sh --selftest      the classification cases, no compiler, no network
#   sh tools/maintenance-lane.sh --cost <file>   the median of the last three recorded rows
#
# The fuzz compiler is CC (the hosted workflow sets CC=clang); IVS_FUZZ_CC overrides it for the fuzz
# limb alone, so a local Homebrew LLVM run does not change the nested gate's compiler.
#
# Output contract: exactly ONE stdout line starting with `ci-row` is printed last:
#   ci-row fuzz=<ok>/<n> bench=<realtime_x|not-run|fail> release=<state> planted=<ok>/<n>
#          planted-mechanism=<delay> cc=<resolved>
# The hosted run first passes tools/gate.sh --public's stdout through unchanged, so the gate's
# step-time, gate-env, gate-cpu and gate-time lines reach tools/ci-record.sh. After the last limb the
# lane prints its OWN `gate-cpu user=<s> sys=<s>` line from a lane-level POSIX times snapshot pair:
# ci-record.sh keeps the LAST gate-cpu line, so the recorded cpu_s is the whole lane (gate plus fuzz
# plus bench plus release), never only the nested gate's. The lane never calls gh and never uses the
# network; the orchestrator records the row with tools/ci-record.sh.
#
# Named failures (every one is a `-- FAIL <token>: <detail>` line and a non-zero exit):
#   fuzz-toolchain-missing      the compiler cannot link the libFuzzer runtime
#   fuzz-build-failed           the fuzz build failed for another reason
#   fuzz-target-missing         a built fuzz binary is absent
#   fuzz-zero-runs              a fuzz target executed zero units
#   fuzz-target-crashed         a real fuzz target crashed
#   fuzz-unmeasured             a fuzz log carries no stat line and no crash summary
#   planted-crash-not-refused   the planted aborting target did not exit 77 with the summary token
#   bench-unmeasured            ivs-bench ran no workload or printed no realtime_x row
#   bench-floor                 the real realtime_x is below 5
#   planted-bench-not-refused   the deliberate-delay scratch copy measured at or above 5
#   lane-cpu-unmeasured         a POSIX times snapshot did not parse
#   gate-failed                 tools/gate.sh --public did not pass
#   release-tag-unresolved      the IVS_API_VERSION macros are unreadable or do not form v<d>.<d>.<d>
#   release-dry-run             the real dry run exited non-zero or printed no inner/claims pass line
#   release-unmeasured          the dry run wrote no asset directory
#   planted-checksum-not-refused the corrupted-digest scratch archive was not refused by name
#   lane-internal               the lane could not make its scratch tree
LC_ALL=C; export LC_ALL
unset CDPATH

FUZZ_SECONDS=3
BENCH_FLOOR=5
COST_WALL_MAX=600
COST_CPU_MAX=1600
BENCH_WORKLOAD=bench-lamp-cold

LANE_MODE=real
case $0 in */*) HERE=${0%/*} ;; *) HERE=. ;; esac
ROOT=$(cd -P -- "$HERE/.." 2> /dev/null && pwd -P) \
  || { printf 'maintenance-lane: cannot find the repository root\n' >&2; exit 2; }
WORK=
LANE_FAIL=0
FUZZ_FIELD=not-run
BENCH_FIELD=not-run
RELEASE_FIELD=pending
PLANTED_OK=0
PLANTED_TOTAL=0
PLANTED_MECHANISM=delay
CC_RESOLVED=

usage() {
  sed -n '2,65p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

cleanup() { [ -z "$WORK" ] || rm -rf "$WORK"; }
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

# One named failure line. The lane keeps going so every limb reports; the exit status is set here.
fail() {
  LANE_FAIL=1
  printf -- '-- FAIL %s: %s\n' "$1" "$2"
}

# ---- POSIX times: the lane-level CPU, children line (the gate and every build are children) ------
cpu_snapshot() { command times > "$1" 2> /dev/null; }
cpu_pair_ms() {
  sed -n 2p "$1" 2> /dev/null | awk '
    function ms(f,   a) {
      if (f !~ /^[0-9]+m[0-9]+([.][0-9]+)?s$/) return -1
      split(f, a, /[ms]/)
      return a[1] * 60000 + a[2] * 1000
    }
    { u = ms($1); s = ms($2)
      if (u < 0 || s < 0 || NF != 2) { print "-1 -1"; exit }
      printf "%.0f %.0f\n", u, s }'
}
# Prints the one `gate-cpu user=.. sys=..` line, or returns 1 when a snapshot did not parse.
cpu_emit_delta() {
  ce_b=$(cpu_pair_ms "$1")
  ce_a=$(cpu_pair_ms "$2")
  case "$ce_b $ce_a" in *-1*) return 1 ;; esac
  # shellcheck disable=SC2086
  set -- $ce_b $ce_a
  ce_du=$(( $3 - $1 ))
  ce_ds=$(( $4 - $2 ))
  [ "$ce_du" -ge 0 ] || ce_du=0
  [ "$ce_ds" -ge 0 ] || ce_ds=0
  awk -v u="$ce_du" -v s="$ce_ds" 'BEGIN { printf "gate-cpu user=%.2f sys=%.2f\n", u / 1000, s / 1000 }'
}

# ---- the one stdout line -----------------------------------------------------------------------
emit_row() {
  printf 'ci-row fuzz=%s bench=%s release=%s planted=%s/%s planted-mechanism=%s cc=%s\n' \
    "$FUZZ_FIELD" "$BENCH_FIELD" "$RELEASE_FIELD" "$PLANTED_OK" "$PLANTED_TOTAL" \
    "$PLANTED_MECHANISM" "${CC_RESOLVED:-unknown}"
}

make_work() {
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/ivs-maint.XXXXXX" 2> /dev/null) \
    || { printf 'maintenance-lane: cannot make a scratch tree\n' >&2; exit 2; }
}

# ---- the fuzz limb -----------------------------------------------------------------------------
# stat::number_of_executed_units is the libFuzzer execution count; the last one wins.
fuzz_units() {
  sed -n 's/^stat::number_of_executed_units:[[:space:]]*\([0-9][0-9]*\).*$/\1/p' "$1" 2> /dev/null | tail -n 1
}

# fuzz_verdict <log> <exit>: prints ok or the named token and returns 0/1.
fuzz_verdict() {
  fv_n=$(fuzz_units "$1")
  if [ -n "$fv_n" ]; then
    if [ "$fv_n" -gt 0 ]; then printf 'ok\n'; return 0; fi
    printf 'fuzz-zero-runs\n'
    return 1
  fi
  if [ "$2" -eq 77 ] && grep -q -F 'SUMMARY: libFuzzer: deadly signal' "$1" 2> /dev/null; then
    printf 'fuzz-target-crashed\n'
    return 1
  fi
  printf 'fuzz-unmeasured\n'
  return 1
}

# crash_refused <exit> <log>: the planted twin's contract, exit 77 plus the summary token.
# Prints `refused` and returns 0, else `fuzz-unmeasured` and returns 1.
crash_refused() {
  if [ "$1" -eq 77 ] && grep -q -F 'SUMMARY: libFuzzer: deadly signal' "$2" 2> /dev/null; then
    printf 'refused\n'
    return 0
  fi
  printf 'fuzz-unmeasured\n'
  return 1
}

# A configure or link failure that names the libFuzzer runtime is its own named failure.
fuzz_build_failed() {
  if grep -q -e 'libclang_rt' -e 'clang_rt\.fuzzer' -e 'fsanitize=fuzzer' "$1" 2> /dev/null; then
    fail fuzz-toolchain-missing "the compiler cannot link the libFuzzer runtime ($CC_RESOLVED)"
  else
    fail fuzz-build-failed "$(basename "$1")"
  fi
}

fuzz_configure_build() {
  fcb_ok=1
  # A stale compiler on an existing CMakeCache can silently drop the -DIVS_ENABLE_LIBFUZZER cache
  # entry when the compiler changes between runs (measured: the option reads OFF and the targets are
  # unknown, so a missing-runtime failure would be misnamed). Clear only the cache and the compiler
  # detection state; build/fuzz is ignored, and any corpus a developer keeps there is preserved.
  rm -rf "$ROOT/build/fuzz/CMakeCache.txt" "$ROOT/build/fuzz/CMakeFiles"
  if ! cmake -S "$ROOT" -B "$ROOT/build/fuzz" -G Ninja \
    -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_C_COMPILER="$CC_RESOLVED" \
    -DCMAKE_C_FLAGS=-fsanitize=fuzzer-no-link \
    -DIVS_ENABLE_LIBFUZZER=ON \
    -DIVS_LIBFUZZER_SANITIZERS=fuzzer,undefined > "$WORK/fuzz-configure.log" 2>&1; then
    fuzz_build_failed "$WORK/fuzz-configure.log"
    fcb_ok=0
  fi
  if [ "$fcb_ok" -eq 1 ] \
    && ! cmake --build "$ROOT/build/fuzz" --target ivs_fuzz_ivsc ivs_fuzz_snapshot > "$WORK/fuzz-build.log" 2>&1; then
    fuzz_build_failed "$WORK/fuzz-build.log"
    fcb_ok=0
  fi
  [ "$fcb_ok" -eq 1 ]
}

# fuzz_target <target> <corpus dir>: run one built target and judge its execution count.
fuzz_target() {
  ft_bin=$ROOT/build/fuzz/tests/$1
  FUZZ_TOTAL=$((FUZZ_TOTAL + 1))
  if [ ! -x "$ft_bin" ]; then
    fail fuzz-target-missing "$ft_bin"
    return
  fi
  ft_art=$WORK/art-$1
  mkdir -p "$ft_art" || { fail lane-internal "cannot make $ft_art"; return; }
  "$ft_bin" "$2" -max_total_time="$FUZZ_SECONDS" -print_final_stats=1 -artifact_prefix="$ft_art/" \
    > "$WORK/fuzz-$1.log" 2>&1
  ft_rc=$?
  ft_v=$(fuzz_verdict "$WORK/fuzz-$1.log" "$ft_rc")
  if [ "$ft_v" = ok ]; then
    FUZZ_OK=$((FUZZ_OK + 1))
    printf 'maintenance-lane: case %s ok executions=%s\n' "$1" "$(fuzz_units "$WORK/fuzz-$1.log")"
  else
    fail "$ft_v" "$1 exit=$ft_rc"
  fi
}

planted_crash() {
  PLANTED_TOTAL=$((PLANTED_TOTAL + 1))
  pc_dir=$WORK/planted-crash
  mkdir -p "$pc_dir/corpus" "$pc_dir/art" \
    || { fail lane-internal "cannot make the planted crash tree"; return; }
  cat > "$pc_dir/crash.c" <<'EOF'
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
int LLVMFuzzerTestOneInput(const uint8_t *d, size_t n) { (void)d; if (n > 0) abort(); return 0; }
EOF
  if ! "$CC_RESOLVED" -fsanitize=fuzzer,undefined -g -o "$pc_dir/crash" "$pc_dir/crash.c" \
    > "$pc_dir/build.log" 2>&1; then
    fail planted-crash-not-refused "the planted target did not compile"
    return
  fi
  printf 'x' > "$pc_dir/corpus/seed"
  "$pc_dir/crash" "$pc_dir/corpus" -max_total_time=5 -artifact_prefix="$pc_dir/art/" \
    > "$pc_dir/run.log" 2>&1
  pc_rc=$?
  pc_v=$(crash_refused "$pc_rc" "$pc_dir/run.log")
  if [ "$pc_v" = refused ]; then
    PLANTED_OK=$((PLANTED_OK + 1))
    printf 'maintenance-lane: case planted-crash refused exit=%s token=deadly-signal\n' "$pc_rc"
  else
    fail planted-crash-not-refused "exit=$pc_rc without the deadly-signal summary"
  fi
}

fuzz_limb() {
  FUZZ_OK=0
  FUZZ_TOTAL=0
  # The hosted workflow sets CC=clang for the whole job. IVS_FUZZ_CC is a local override for only the
  # fuzz limb, so a Homebrew LLVM fuzz build does not also change the nested gate's compiler (the
  # core-purity-strlen control is calibrated per compiler; a global CC override reddens it).
  CC_RESOLVED=${IVS_FUZZ_CC:-${CC:-clang}}
  if ! command -v "$CC_RESOLVED" > /dev/null 2>&1; then
    fail fuzz-toolchain-missing "compiler $CC_RESOLVED not found"
    FUZZ_FIELD="0/2"
    planted_crash
    return
  fi
  printf 'maintenance-lane: fuzz cc=%s\n' "$CC_RESOLVED"
  if fuzz_configure_build; then
    mkdir -p "$WORK/corpus-ivsc" "$WORK/corpus-snapshot" \
      || { fail lane-internal "cannot make the fuzz corpora"; return; }
    # The snapshot target's first input is a control byte (bit 0 reseals the trailer); a one-byte
    # seed makes the first input well formed.
    printf '\001' > "$WORK/corpus-snapshot/seed"
    fuzz_target ivs_fuzz_ivsc "$WORK/corpus-ivsc"
    fuzz_target ivs_fuzz_snapshot "$WORK/corpus-snapshot"
  else
    FUZZ_TOTAL=2
  fi
  FUZZ_FIELD="$FUZZ_OK/$FUZZ_TOTAL"
  planted_crash
}

# ---- the bench limb ----------------------------------------------------------------------------
# realtime_x is column 17 of the ivs-bench TSV data row (the header's first field is `workload`).
bench_value() {
  awk -F '\t' -v w="$BENCH_WORKLOAD" '$1 == w { print $17; exit }' "$1" 2> /dev/null
}

# bench_verdict <value>: prints ok, bench-floor or bench-unmeasured and returns 0/1.
bench_verdict() {
  case $1 in
    '' | *[!0-9.]* | *.*.*)
      printf 'bench-unmeasured\n'
      return 1
      ;;
  esac
  if awk -v v="$1" -v f="$BENCH_FLOOR" 'BEGIN { exit !(v + 0 < f) }'; then
    printf 'bench-floor\n'
    return 1
  fi
  printf 'ok\n'
  return 0
}

# The planted-slow twin (milestone scope, .planning/ops/scoping-v0.31-verification.md): a scratch COPY
# of the bench source outside the work tree, with a deliberate bounded busy-wait inside the timed span,
# sized so realtime_x is deterministically well below the floor on any host (about 0.22 here: the
# workload's guest time is ~0.225 s and the delay is 1 s, so the ratio is bounded by 0.225/1.0). The
# shipped bench and the floor are untouched. The -O0 build is recorded only as an observation, never
# as the refusal mechanism.
planted_bench() {
  PLANTED_TOTAL=$((PLANTED_TOTAL + 1))
  pb_dir=$WORK/planted-bench
  mkdir -p "$pb_dir/src" "$pb_dir/build" \
    || { fail lane-internal "cannot make the planted bench tree"; return; }
  if ! git -C "$ROOT" archive --format=tar HEAD > "$pb_dir/src.tar" 2> "$pb_dir/archive.log"; then
    fail planted-bench-not-refused "the scratch source archive failed"
    return
  fi
  if ! tar -xf "$pb_dir/src.tar" -C "$pb_dir/src" 2> "$pb_dir/extract.log"; then
    fail planted-bench-not-refused "the scratch source extract failed"
    return
  fi
  pb_src=$pb_dir/src/tools/bench/bench.c
  pb_anchor='      (void)ivs_runner_execute(w->scn, &host, &opts, &res);'
  if ! grep -q -x -F "$pb_anchor" "$pb_src"; then
    fail planted-bench-not-refused "the timed-loop anchor moved"
    return
  fi
  # Insert the delay function after the includes and its call inside the timed span (after the
  # execute, before the closing clock read), so the wall median includes the deliberate delay.
  awk -v anchor="$pb_anchor" '
    { print }
    /^#include "ivs_runner\.h"$/ {
      print ""
      print "/* planted-slow twin: a bounded busy-wait inside the timed span (lane-local copy only) */"
      print "static void bench_planted_delay(void)"
      print "{"
      print "  uint64_t start = 0;"
      print "  uint64_t now = 0;"
      print "  if (bench_now_ns(&start) != 0) return;"
      print "  do {"
      print "    if (bench_now_ns(&now) != 0) return;"
      print "  } while (now - start < 1000000000u);"
      print "}"
    }
    $0 == anchor { print "      bench_planted_delay();" }
  ' "$pb_src" > "$pb_src.patched" && mv "$pb_src.patched" "$pb_src" \
    || { fail planted-bench-not-refused "the scratch source patch failed"; return; }
  if ! cmake -S "$pb_dir/src" -B "$pb_dir/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Debug -DIVS_WERROR=OFF > "$pb_dir/config.log" 2>&1; then
    fail planted-bench-not-refused "the scratch configure failed"
    return
  fi
  if ! cmake --build "$pb_dir/build" --target ivs_bench > "$pb_dir/build.log" 2>&1; then
    fail planted-bench-not-refused "the scratch build failed"
    return
  fi
  "$pb_dir/build/tools/bench/ivs-bench" --root "$ROOT" \
    --content-dir "$ROOT/build/release/images" --workload "$BENCH_WORKLOAD" \
    > "$pb_dir/run.log" 2>&1
  pb_rc=$?
  pb_v=$(bench_value "$pb_dir/run.log")
  pb_t=$(bench_verdict "$pb_v")
  if [ "$pb_t" = bench-floor ]; then
    PLANTED_OK=$((PLANTED_OK + 1))
    printf 'maintenance-lane: case planted-bench refused mechanism=delay realtime_x=%s\n' "$pb_v"
  else
    fail planted-bench-not-refused "mechanism=delay realtime_x=${pb_v:-none} exit=$pb_rc"
  fi
}

# Observation only, never a refusal mechanism: the -O0 Debug build of the shipped bench, recorded so
# a reader can see where it sits against the floor on this host.
observe_o0_bench() {
  ob_dir=$WORK/o0-bench
  if ! cmake -S "$ROOT" -B "$ob_dir" -G Ninja -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_C_FLAGS_DEBUG=-O0 -DIVS_WERROR=OFF > "$WORK/o0-config.log" 2>&1 \
    || ! cmake --build "$ob_dir" --target ivs_bench > "$WORK/o0-build.log" 2>&1; then
    printf 'maintenance-lane: observation planted-o0 unmeasured\n'
    return
  fi
  "$ob_dir/tools/bench/ivs-bench" --content-dir "$ROOT/build/release/images" \
    --workload "$BENCH_WORKLOAD" > "$WORK/o0-run.log" 2>&1
  printf 'maintenance-lane: observation planted-o0 realtime_x=%s (observation only; the refusal mechanism is delay)\n' \
    "$(bench_value "$WORK/o0-run.log")"
}

bench_limb() {
  BENCH_FIELD=not-run
  bl_bin=$ROOT/build/release/tools/bench/ivs-bench
  if [ ! -x "$bl_bin" ]; then
    fail bench-unmeasured "$bl_bin"
    BENCH_FIELD=fail
    planted_bench
    return
  fi
  "$bl_bin" --content-dir "$ROOT/build/release/images" --workload "$BENCH_WORKLOAD" \
    > "$WORK/bench.log" 2>&1
  bl_rc=$?
  bl_v=$(bench_value "$WORK/bench.log")
  bl_t=$(bench_verdict "$bl_v")
  if [ "$bl_t" = ok ]; then
    printf 'maintenance-lane: case %s ok realtime_x=%s\n' "$BENCH_WORKLOAD" "$bl_v"
    BENCH_FIELD=$bl_v
  else
    fail "$bl_t" "$BENCH_WORKLOAD value=${bl_v:-none} exit=$bl_rc"
    BENCH_FIELD=fail
  fi
  planted_bench
  observe_o0_bench
}

# ---- the release limb (plan 98-02) -------------------------------------------------------------
# The tag of the header macros, read exactly as tools/capture-lane.sh's module_identity_selftest reads
# them. The explicit --tag is required, not optional: GitHub sets GITHUB_REF_NAME to the branch on
# workflow_dispatch and to the default branch on schedule, tools/release.sh takes it when no --tag is
# given, and refuses a branch name. Unreadable macros, or an assembled tag outside the release
# script's strict v<digits>.<digits>.<digits> form, fail release-tag-unresolved.
release_tag() {
  rt_hdr=$ROOT/core/include/ivs/ivs.h
  rt_maj=$(sed -n 's/^#define IVS_API_VERSION_MAJOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$rt_hdr" 2> /dev/null)
  rt_min=$(sed -n 's/^#define IVS_API_VERSION_MINOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$rt_hdr" 2> /dev/null)
  rt_pat=$(sed -n 's/^#define IVS_API_VERSION_PATCH \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$rt_hdr" 2> /dev/null)
  case "$rt_maj" in '' | *'
'*) return 1 ;; esac
  case "$rt_min" in '' | *'
'*) return 1 ;; esac
  case "$rt_pat" in '' | *'
'*) return 1 ;; esac
  rt_tag=v$rt_maj.$rt_min.$rt_pat
  printf '%s\n' "$rt_tag" | grep -E -q '^v[0-9]+[.][0-9]+[.][0-9]+$' || return 1
  printf '%s\n' "$rt_tag"
}

# The planted checksum twin: a scratch archive holding one text member and a SHA256SUMS whose one
# digest is corrupted by one digit. The real inner judge must refuse it by name. The archive, the
# member list and the staging tree all live under $WORK, never in the work tree.
planted_checksum() {
  PLANTED_TOTAL=$((PLANTED_TOTAL + 1))
  pc_dir=$WORK/planted-checksum
  pc_tree=$pc_dir/tree/ivs-lr
  mkdir -p "$pc_tree" \
    || { fail lane-internal "cannot make the planted checksum tree"; return; }
  printf 'x\n' > "$pc_tree/README.txt"
  if ! ( cd "$pc_tree" && cmake -E sha256sum README.txt > SHA256SUMS ); then
    fail planted-checksum-not-refused "the scratch SHA256SUMS failed"
    return
  fi
  awk 'NR == 1 { h = $1; c = substr(h, 1, 1); n = (c == "0" ? "1" : "0"); $1 = n substr(h, 2) } { print }' \
    "$pc_tree/SHA256SUMS" > "$pc_tree/S" \
    && mv "$pc_tree/S" "$pc_tree/SHA256SUMS" \
    || { fail planted-checksum-not-refused "the scratch digest corruption failed"; return; }
  printf 'README.txt\nSHA256SUMS\n' > "$pc_dir/list"
  if ! ( cd "$pc_dir/tree" && COPYFILE_DISABLE=1 tar -czf "$pc_dir/planted.tar.gz" ivs-lr ) \
    > "$pc_dir/tar.log" 2>&1; then
    fail planted-checksum-not-refused "the scratch archive failed"
    return
  fi
  pc_out=$(sh "$ROOT/tools/check/release-assets.sh" inner "$pc_dir/planted.tar.gz" ivs-lr \
    "$pc_dir/list" "$pc_tree" 2>&1)
  pc_rc=$?
  if [ "$pc_rc" -eq 1 ] && printf '%s\n' "$pc_out" | grep -qx 'release-assets-inner-digest: README.txt'; then
    PLANTED_OK=$((PLANTED_OK + 1))
    printf 'maintenance-lane: case planted-checksum refused token=release-assets-inner-digest member=README.txt\n'
  else
    fail planted-checksum-not-refused "rc=$pc_rc out=$pc_out"
  fi
}

release_limb() {
  RELEASE_FIELD=not-run
  rl_tag=$(release_tag)
  if [ -z "$rl_tag" ]; then
    fail release-tag-unresolved "core/include/ivs/ivs.h"
    RELEASE_FIELD=fail
    planted_checksum
    return
  fi
  printf 'maintenance-lane: release tag=%s\n' "$rl_tag"
  # The hosted-shaped invocation: whatever GITHUB_REF_NAME holds, the derived tag is what release.sh
  # judges. The assets go to the lane's scratch tree, not the work tree; there is no --publish.
  rl_assets=$WORK/release-assets
  rl_log=$WORK/release.log
  sh "$ROOT/tools/release.sh" --no-gate --no-planning --tag "$rl_tag" --out "$rl_assets" \
    > "$rl_log" 2>&1
  rl_rc=$?
  if [ "$rl_rc" -ne 0 ]; then
    fail release-dry-run "exit=$rl_rc $(sed -n '$p' "$rl_log")"
    RELEASE_FIELD=fail
  elif [ ! -d "$rl_assets" ]; then
    fail release-unmeasured "$rl_assets"
    RELEASE_FIELD=fail
  elif ! grep -q -E '^release-assets inner ok members=[0-9]+( shipped=[0-9]+)?$' "$rl_log"; then
    fail release-dry-run "the dry run printed no inner checksum pass line"
    RELEASE_FIELD=fail
  elif ! grep -q -E '^release-assets claims ok files=[0-9]+$' "$rl_log"; then
    fail release-dry-run "the dry run printed no claims pass line"
    RELEASE_FIELD=fail
  elif ! grep -q -F 'release: dry run complete, nothing was published' "$rl_log" \
    || grep -q -F 'release: draft pre-release' "$rl_log"; then
    fail release-dry-run "the dry run did not complete on the no-publish path"
    RELEASE_FIELD=fail
  else
    printf 'maintenance-lane: case release-dry-run ok release=ok tag=%s\n' "$rl_tag"
    RELEASE_FIELD=$rl_tag
  fi
  planted_checksum
}

# ---- the hosted run: gate, every limb, the lane CPU line, the one ci-row line --------------------
hosted_run() {
  LANE_MODE=real
  make_work
  cpu_snapshot "$WORK/cpu.before" || fail lane-cpu-unmeasured "the lane start snapshot"
  printf 'maintenance-lane: gate (public)\n'
  sh "$ROOT/tools/gate.sh" --public || fail gate-failed "tools/gate.sh --public"
  fuzz_limb
  bench_limb
  release_limb
  cpu_snapshot "$WORK/cpu.after"
  cpu_emit_delta "$WORK/cpu.before" "$WORK/cpu.after" \
    || fail lane-cpu-unmeasured "the lane end snapshot"
  emit_row
  [ "$LANE_FAIL" -eq 0 ]
}

fuzz_only() {
  LANE_MODE=local
  make_work
  fuzz_limb
  emit_row
  [ "$LANE_FAIL" -eq 0 ]
}

bench_only() {
  LANE_MODE=local
  make_work
  bench_limb
  emit_row
  [ "$LANE_FAIL" -eq 0 ]
}

release_only() {
  LANE_MODE=local
  make_work
  release_limb
  emit_row
  [ "$LANE_FAIL" -eq 0 ]
}

# ---- --selftest: the classification cases, no compiler, no network, no gh ------------------------
# Each case drives the same function the hosted run uses with synthetic input, so a renamed or broken
# classifier fails here. The release-assets case runs the real tools/check/release-assets.sh inner on
# a synthetic archive whose one digest is corrupted; the ci-row grammar itself is held by the existing
# ci-log-fields, ci-log-header, ci-log-duplicate and ci-log-order controls (no new malformed-row
# control is added).
selftest() {
  LANE_MODE=selftest
  make_work
  ST=$WORK
  CASES=0
  OKS=0
  st_ok() { CASES=$((CASES + 1)); OKS=$((OKS + 1)); printf -- 'maintenance-lane: selftest case %s ok\n' "$1"; }
  st_bad() { CASES=$((CASES + 1)); printf -- 'maintenance-lane: selftest case %s FAIL %s\n' "$1" "$2"; }
  # st_expect <name> <want> <got> <want-rc> <got-rc>
  st_expect() {
    if [ "$3" = "$2" ] && [ "$5" -eq "$4" ]; then
      st_ok "$1"
    else
      st_bad "$1" "got='$3' rc=$5 want='$2' rc=$4"
    fi
  }

  printf 'stat::number_of_executed_units: 0\n' > "$ST/fuzz-zero.log"
  st_v=$(fuzz_verdict "$ST/fuzz-zero.log" 0); st_rc=$?
  st_expect fuzz-zero-runs fuzz-zero-runs "$st_v" 1 "$st_rc"

  printf 'stat::number_of_executed_units: 42\n' > "$ST/fuzz-pos.log"
  st_v=$(fuzz_verdict "$ST/fuzz-pos.log" 0); st_rc=$?
  st_expect fuzz-positive ok "$st_v" 0 "$st_rc"

  printf '== ERROR: libFuzzer: deadly signal\nSUMMARY: libFuzzer: deadly signal\n' > "$ST/crash.log"
  st_v=$(crash_refused 77 "$ST/crash.log"); st_rc=$?
  st_expect crash-refused refused "$st_v" 0 "$st_rc"

  printf '== ERROR: a different failure\n' > "$ST/crash-notoken.log"
  st_v=$(crash_refused 77 "$ST/crash-notoken.log"); st_rc=$?
  st_expect crash-unmeasured fuzz-unmeasured "$st_v" 1 "$st_rc"

  st_v=$(bench_verdict 0.206); st_rc=$?
  st_expect planted-delay-refused bench-floor "$st_v" 1 "$st_rc"

  st_v1=$(bench_verdict 5.0); st_rc1=$?
  st_v2=$(bench_verdict 16.489); st_rc2=$?
  if [ "$st_v1" = ok ] && [ "$st_rc1" -eq 0 ] && [ "$st_v2" = ok ] && [ "$st_rc2" -eq 0 ]; then
    st_ok real-bench-pass
  else
    st_bad real-bench-pass "floor-boundary='$st_v1' rc=$st_rc1 above='$st_v2' rc=$st_rc2"
  fi

  st_expect planted-mechanism delay "$PLANTED_MECHANISM" 0 0

  st_sha=0000000000000000000000000000000000000000
  printf '%s\n' \
    "2026-12-19	1	$st_sha	workflow_dispatch	success	0	1	60	120	180	200	4	400" \
    "2026-12-19	2	$st_sha	workflow_dispatch	success	0	1	60	120	180	210	4	420" \
    "2026-12-19	3	$st_sha	workflow_dispatch	success	0	1	60	120	180	220	4	440" \
    > "$ST/cost3.rows"
  st_v=$(cost_verdict "$ST/cost3.rows"); st_rc=$?
  st_expect cost-median 'lane=green cost=wall=210s cpu=420s' "$st_v" 0 "$st_rc"

  printf '%s\n' \
    "2026-12-19	1	$st_sha	workflow_dispatch	success	0	1	60	120	180	700	4	1700" \
    "2026-12-19	2	$st_sha	workflow_dispatch	success	0	1	60	120	180	710	4	1710" \
    "2026-12-19	3	$st_sha	workflow_dispatch	success	0	1	60	120	180	720	4	1720" \
    > "$ST/cost-over.rows"
  st_v=$(cost_verdict "$ST/cost-over.rows"); st_rc=$?
  st_expect cost-no-go 'lane=no-go cost=wall=710s cpu=1710s' "$st_v" 1 "$st_rc"

  printf '%s\n' \
    "2026-12-19	1	$st_sha	workflow_dispatch	success	0	1	60	120	180	200	4	400" \
    "2026-12-19	2	$st_sha	workflow_dispatch	success	0	1	60	120	180	210	4	420" \
    > "$ST/cost-two.rows"
  st_v=$(cost_verdict "$ST/cost-two.rows"); st_rc=$?
  st_expect cost-pending 'lane=pending cost=rows=2' "$st_v" 1 "$st_rc"

  # A shared ledger passed without run ids must be refused, never medianed (review WR-01).
  : > "$ST/cost-many.rows"
  st_i=1
  while [ "$st_i" -le 21 ]; do
    printf '2026-12-19\t%s\t%s\tworkflow_dispatch\tsuccess\t0\t1\t60\t120\t180\t200\t4\t400\n' "$st_i" "$st_sha" >> "$ST/cost-many.rows"
    st_i=$((st_i + 1))
  done
  st_v=$(cost_verdict "$ST/cost-many.rows"); st_rc=$?
  st_expect cost-file-not-dedicated 'lane=refused cost-file-not-dedicated rows=21' "$st_v" 2 "$st_rc"
  st_v=$(cost_verdict "$ST/cost-many.rows" 5,6,7); st_rc=$?
  st_expect cost-run-ids 'lane=green cost=wall=200s cpu=400s' "$st_v" 0 "$st_rc"

  # The real inner-digest judge: one member plus a SHA256SUMS whose digest is corrupted by one digit.
  mkdir -p "$ST/rel/ivs-lr" || st_bad release-inner-digest "cannot make the archive tree"
  printf 'x\n' > "$ST/rel/ivs-lr/README.txt"
  ( cd "$ST/rel/ivs-lr" && cmake -E sha256sum README.txt > SHA256SUMS )
  awk 'NR == 1 { h = $1; c = substr(h, 1, 1); n = (c == "0" ? "1" : "0"); $1 = n substr(h, 2) } { print }' \
    "$ST/rel/ivs-lr/SHA256SUMS" > "$ST/rel/ivs-lr/S" \
    && mv "$ST/rel/ivs-lr/S" "$ST/rel/ivs-lr/SHA256SUMS"
  printf 'README.txt\nSHA256SUMS\n' > "$ST/rel/list"
  ( cd "$ST/rel" && COPYFILE_DISABLE=1 tar -czf a.tar.gz ivs-lr ) 2> /dev/null
  st_out=$(sh "$ROOT/tools/check/release-assets.sh" inner "$ST/rel/a.tar.gz" ivs-lr "$ST/rel/list" 2>&1)
  st_rc=$?
  if [ "$st_rc" -eq 1 ] && printf '%s\n' "$st_out" | grep -qx 'release-assets-inner-digest: README.txt'; then
    st_ok release-inner-digest
  else
    st_bad release-inner-digest "rc=$st_rc out=$st_out"
  fi

  printf 'maintenance-lane selftest cases=%s ok=%s\n' "$CASES" "$OKS"
  [ "$CASES" -gt 0 ] && [ "$CASES" = "$OKS" ]
}

# ---- --cost <file>: the median of the last three recorded rows -----------------------------------
# Columns 11 (total_s) and 13 (cpu_s) of the 13-column .planning/ci-runs.tsv grammar. Rows with a
# non-numeric total/cpu (a -1 "not available") are not usable for a median.
# The cost decision is the median of THREE MAINTENANCE rows. The shared ledger also carries gate and
# capture rows, so a bare "last three rows" would median those in steady state (review WR-01). Either
# name the three run ids (`--cost <file> <id,id,id>`) or pass a dedicated extract of at most 20 rows;
# anything else is refused by name rather than silently medians the wrong rows.
cost_verdict() {
  cv_file=$1
  cv_ids=${2:-}
  cv_rows=
  if [ -f "$cv_file" ]; then
    cv_all=$(awk -F '\t' 'NF == 13 && $1 != "date" && $11 ~ /^[0-9]+$/ && $13 ~ /^[0-9]+$/ { print }' "$cv_file")
    if [ -n "$cv_ids" ]; then
      cv_rows=$(printf '%s\n' "$cv_all" | awk -F '\t' -v ids="$cv_ids" 'BEGIN { n = split(ids, a, ","); for (i = 1; i <= n; i++) want[a[i]] = 1 } want[$2] { print }' | tail -n 3)
    else
      cv_n_all=$(printf '%s\n' "$cv_all" | grep -c .)
      if [ "$cv_n_all" -gt 20 ]; then
        printf 'lane=refused cost-file-not-dedicated rows=%s\n' "$cv_n_all"
        return 2
      fi
      cv_rows=$(printf '%s\n' "$cv_all" | tail -n 3)
    fi
  fi
  cv_n=$(printf '%s\n' "$cv_rows" | grep -c .)
  if [ "$cv_n" -lt 3 ]; then
    printf 'lane=pending cost=rows=%s\n' "$cv_n"
    return 1
  fi
  cv_w=$(printf '%s\n' "$cv_rows" | awk -F '\t' '{ print $11 }' | sort -n | sed -n 2p)
  cv_c=$(printf '%s\n' "$cv_rows" | awk -F '\t' '{ print $13 }' | sort -n | sed -n 2p)
  if [ "$cv_w" -gt "$COST_WALL_MAX" ] || [ "$cv_c" -gt "$COST_CPU_MAX" ]; then
    printf 'lane=no-go cost=wall=%ss cpu=%ss\n' "$cv_w" "$cv_c"
    return 1
  fi
  printf 'lane=green cost=wall=%ss cpu=%ss\n' "$cv_w" "$cv_c"
  return 0
}

cost_mode() { cost_verdict "$1" "${2:-}"; }

case ${1:-} in
  --selftest)
    [ "$#" -eq 1 ] || usage
    selftest
    exit $?
    ;;
  --cost)
    [ "$#" -eq 2 ] || [ "$#" -eq 3 ] || usage
    cost_mode "$2" "${3:-}"
    exit $?
    ;;
  --fuzz-only)
    [ "$#" -eq 1 ] || usage
    fuzz_only
    exit $?
    ;;
  --bench-only)
    [ "$#" -eq 1 ] || usage
    bench_only
    exit $?
    ;;
  --release-only)
    [ "$#" -eq 1 ] || usage
    release_only
    exit $?
    ;;
  -h | --help)
    usage
    ;;
  '')
    hosted_run
    exit $?
    ;;
  *)
    usage
    ;;
esac
