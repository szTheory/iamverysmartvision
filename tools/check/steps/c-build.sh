#!/bin/sh
# SPDX-License-Identifier: MIT
# Step c-build: configure and build the dev and release presets (D-19, D-22), plus the
# named-fault executables (target ivs_faults) in the dev tree (D-18), then fail on any
# tracked or untracked-not-ignored core/**/*.c, runner/**/*.c, tools/pack/**/*.c, tools/pcm/**/*.c,
# tools/asm/**/*.c, tools/bench/**/*.c, tools/flatwrap/**/*.c, tools/inspect/**/*.c or tools/present/**/*.c that the
# build does not compile (the build writes its
# repo-relative source lists to
# build/dev/ivs-core-sources.txt, since plan 04-04 (D-24) build/dev/ivs-runner-sources.txt, since plan 04-14
# (D-30) build/dev/ivs-pack-sources.txt, since plan 05-10 (D-21, A-07) build/dev/ivs-pcm-sources.txt, since
# plan 07-03 (D-17) build/dev/ivs-asm-sources.txt, since plan 08-18 (D-21) build/dev/ivs-bench-sources.txt and since
# plan 14-01 (D-47) build/dev/ivs-flatwrap-sources.txt and since plan 23-02 (TOOL-10)
# build/dev/ivs-present-sources.txt).
# The control tree (tools/check/controls/_good/tree) is a toy CMake project with the same presets and
# the NINE lists, so this step has a positive and a negative control per tool directory
# (c-build-unlisted-pcm-source, c-build-unlisted-asm-source, c-build-unlisted-bench-source,
# c-build-unlisted-flatwrap-source, c-build-unlisted-present-source). Plan 23-02 added the ninth list:
# the toy project now writes ivs-present-sources.txt too, or the new module line would have no toy
# substrate and _good/c-build -- and with it every c-build control -- would go red.
# Build logs are printed only on failure.
# Tokens: c-build-failed: <preset>, c-build-unlisted-source: <path>, and the capture stub's three
# limbs (review WR-07): c-build-stub-sentinel, c-build-stub-symbols, c-build-stub-load.
# Stats: cc=<CMAKE_C_COMPILER_ID of the dev tree> c-presets=<n>.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/c-build.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }
cd "$ROOT" || exit 1

built=0
for preset in dev release; do
  if cmake --preset "$preset" > "$tmp/$preset.configure.log" 2>&1 \
    && cmake --build --preset "$preset" > "$tmp/$preset.build.log" 2>&1; then
    built=$((built + 1))
  else
    cat "$tmp/$preset.configure.log"
    [ -f "$tmp/$preset.build.log" ] && cat "$tmp/$preset.build.log"
    bad c-build-failed "$preset"
    continue
  fi
  if [ "$preset" = dev ] && ! cmake --build --preset dev --target ivs_faults > "$tmp/dev.faults.log" 2>&1; then
    cat "$tmp/dev.faults.log"
    bad c-build-failed "dev (ivs_faults)"
  fi
done

# The capture gate's stub module is EXCLUDE_FROM_ALL, so no preset builds it and the hosted lane is
# dispatch-only. Build it here and prove its sentinel, its exported surface and its load, so a compile
# break or a symbol drift is red on every gate (review WR-07). The toy control project defines an empty
# target of the same name and compiles nothing, so the sentinel/symbol/load checks run only where the
# real stub file exists.
if ! cmake --build --preset dev --target ivs_capture_stub > "$tmp/dev.stub.log" 2>&1; then
  cat "$tmp/dev.stub.log"
  bad c-build-failed "dev (ivs_capture_stub)"
else
  case $(uname -s) in Darwin) stub_ext=dylib ;; *) stub_ext=so ;; esac
  stub="$ROOT/build/dev/tests/ivs_capture_stub.$stub_ext"
  probe="$ROOT/build/dev/tests/ivs_libretro_probe"
  if [ -f "$stub" ]; then
    stub_out=$(sh "$CHECK_DIR/capture-selftest.sh" --module-is-stub "$stub" 2>&1)
    printf '%s\n' "$stub_out"
    case $stub_out in
      module=stub) ;;
      *) bad c-build-stub-sentinel "the stub module is not refused as module=stub" ;;
    esac
    sym_out=$(sh "$CHECK_DIR/host-symbols.sh" "$stub" "$ROOT/data/expected/libretro-symbols.ids" 2>&1)
    sym_rc=$?
    printf '%s\n' "$sym_out"
    [ "$sym_rc" -eq 0 ] || bad c-build-stub-symbols "host-symbols exited $sym_rc"
    if [ -f "$probe" ]; then
      mkdir -p "$tmp/stub-sys" "$tmp/stub-cart"
      load_out=$("$probe" "$stub" "$tmp/stub-sys" "$tmp/stub-cart/stub.ivsc" --mode stub-load 2>&1)
      load_rc=$?
      printf '%s\n' "$load_out"
      case $load_out in
        *'-- libretro-stub-load loaded=1 video=0 audio=0 name=ivs-capture-stub'*) ;;
        *) bad c-build-stub-load "the stub-load probe printed no pass line (exit $load_rc)" ;;
      esac
    else
      bad c-build-stub-load "ivs_libretro_probe is not built"
    fi
  fi
fi

# Each item: <tracked-path regex> <repo-relative source list the build writes to build/dev>.
for mod in '^core/.*[.]c$ ivs-core-sources.txt' '^runner/.*[.]c$ ivs-runner-sources.txt' \
  '^tools/pack/.*[.]c$ ivs-pack-sources.txt' '^tools/pcm/.*[.]c$ ivs-pcm-sources.txt' \
  '^tools/asm/.*[.]c$ ivs-asm-sources.txt' '^tools/bench/.*[.]c$ ivs-bench-sources.txt' \
  '^tools/flatwrap/.*[.]c$ ivs-flatwrap-sources.txt' '^tools/inspect/.*[.]c$ ivs-inspect-sources.txt' \
  '^tools/present/.*[.]c$ ivs-present-sources.txt'; do
  re=${mod%% *}
  name=${mod#* }
  listed="$ROOT/build/dev/$name"
  grep -E "$re" "$FILELIST" | sort -u > "$tmp/tracked"
  if [ -f "$listed" ]; then
    sort -u "$listed" > "$tmp/listed"
    for p in $(comm -23 "$tmp/tracked" "$tmp/listed"); do bad c-build-unlisted-source "$p"; done
  else
    bad c-build-failed "dev (no $name)"
  fi
done

# The compiler id comes from the CMakeFiles/<version>/ directory of the CMake version that wrote
# the cache, so a stale directory left by an older CMake is never read (review IN-04).
cc=
cfg=
cache="$ROOT/build/dev/CMakeCache.txt"
if [ -f "$cache" ]; then
  ver=$(awk -F= '/^CMAKE_CACHE_MAJOR_VERSION:/ { a = $2 } /^CMAKE_CACHE_MINOR_VERSION:/ { b = $2 }
    /^CMAKE_CACHE_PATCH_VERSION:/ { c = $2 } END { if (a != "" && b != "" && c != "") print a "." b "." c }' "$cache")
  if [ -n "$ver" ] && [ -f "$ROOT/build/dev/CMakeFiles/$ver/CMakeCCompiler.cmake" ]; then
    cfg="$ROOT/build/dev/CMakeFiles/$ver/CMakeCCompiler.cmake"
  fi
fi
if [ -n "$cfg" ]; then
  cc=$(sed -n 's/^set(CMAKE_C_COMPILER_ID "\([^"]*\)")$/\1/p' "$cfg" | head -n 1)
fi
[ -n "$cc" ] || bad c-build-failed "dev (no compiler id)"

[ "$rc" -eq 0 ] || exit 1
printf -- '-- c-build pass cc=%s c-presets=%s\n' "$cc" "$built"
