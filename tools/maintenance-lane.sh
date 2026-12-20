#!/bin/sh
# SPDX-License-Identifier: MIT
# The scheduled maintenance lane (plan 98-01, LAN-01, LAN-02, D-98-02, D-98-04).
#
# This is the one script .github/workflows/maintenance.yml runs on a dispatch or the weekly schedule.
# It is NEVER a required check and never gates a release: a red lane is a recorded disposition. The
# lane runs each limb twice - the real case must pass and a planted twin must fail by its named
# token - so a green lane cannot hide a broken check (T-98-02).
#
# Limbs (this plan): the fuzz limb and the bench limb. The release dry-run limb lands in plan 98-02.
#   1. fuzz   configure build/fuzz with IVS_ENABLE_LIBFUZZER=ON, build ivs_fuzz_ivsc and
#             ivs_fuzz_snapshot, run each from build/fuzz/tests/ against a scratch corpus, and require
#             stat::number_of_executed_units above zero. Planted twin: a scratch aborting target,
#             which must exit 77 with the libFuzzer deadly-signal summary.
#   2. bench  build/release/tools/bench/ivs-bench prints realtime_x (column 17); the floor is 5.
#             Planted twin: a dedicated -O0 Debug build of ivs_bench must measure below 5.
#   3. release  plan 98-02.
#
# Modes:
#   sh tools/maintenance-lane.sh                 the hosted run: gate --public, then every limb
#   sh tools/maintenance-lane.sh --fuzz-only     the fuzz limb alone (local)
#   sh tools/maintenance-lane.sh --bench-only    the bench limb alone (local; needs build/release)
#   sh tools/maintenance-lane.sh --selftest      the classification cases, no compiler, no network
#   sh tools/maintenance-lane.sh --cost <file>   the median of the last three recorded rows
#
# Output contract: exactly ONE stdout line starting with `ci-row` is printed last:
#   ci-row fuzz=<ok>/<n> bench=<realtime_x|not-run|fail> release=<state> planted=<ok>/<n> cc=<resolved>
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
#   planted-bench-not-refused   the -O0 build measured at or above 5
#   lane-cpu-unmeasured         a POSIX times snapshot did not parse
#   gate-failed                 tools/gate.sh --public did not pass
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
CC_RESOLVED=

usage() {
  sed -n '2,44p' "$0" | sed 's/^# \{0,1\}//' >&2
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
  printf 'ci-row fuzz=%s bench=%s release=%s planted=%s/%s cc=%s\n' \
    "$FUZZ_FIELD" "$BENCH_FIELD" "$RELEASE_FIELD" "$PLANTED_OK" "$PLANTED_TOTAL" "${CC_RESOLVED:-unknown}"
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
  CC_RESOLVED=${CC:-clang}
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

# ---- the bench limb (plan 98-01 task 2) --------------------------------------------------------
bench_limb() {
  BENCH_FIELD=not-run
}

# ---- the release limb (plan 98-02) -------------------------------------------------------------
release_limb() {
  RELEASE_FIELD=pending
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

# ---- --selftest (plan 98-01 task 3) ------------------------------------------------------------
selftest() {
  printf 'maintenance-lane: selftest is filled in by plan 98-01 task 3\n' >&2
  exit 2
}

# ---- --cost <file> (plan 98-01 task 3) ---------------------------------------------------------
cost_mode() {
  printf 'maintenance-lane: --cost is filled in by plan 98-01 task 3\n' >&2
  exit 2
}

case ${1:-} in
  --selftest)
    [ "$#" -eq 1 ] || usage
    selftest
    exit $?
    ;;
  --cost)
    [ "$#" -eq 2 ] || usage
    cost_mode "$2"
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
