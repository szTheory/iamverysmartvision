#!/bin/sh
# SPDX-License-Identifier: MIT
# The one command of the macOS job (.github/workflows/platforms.yml) and of the manual Windows job
# (.github/workflows/windows.yml).
#   macOS    the same public gate as the pull-request job.
#   Windows  MSVC: configure, build, ctest, install, then the installed consumer on the built images,
#            compared with data/expected/pkg-consumer.golden. The POSIX gate steps and the sanitizers
#            do not run there, so a Windows pass is narrower than a Linux or macOS pass.
# Only the weekly schedule may end early, when HEAD is older than 8 days (main unchanged since the
# last run); a release call, a dispatch and a local run always build.
LC_ALL=C; export LC_ALL
cd "$(dirname "$0")/.." || exit 1
fail() { printf 'platform-gate: FAIL: %s\n' "$1" >&2; exit 1; }

if [ "${GITHUB_EVENT_NAME:-}" = schedule ]; then
  ct=$(git log -1 --format=%ct) || fail "git log"
  if [ $(($(date +%s) - ct)) -gt 691200 ]; then
    printf 'platform-gate: not-run (main unchanged for more than 8 days)\n'
    exit 0
  fi
fi

case $(uname -s) in
  Darwin) exec sh tools/gate.sh --public ;;
  MINGW* | MSYS*) ;;
  *) fail "no platform lane for $(uname -s) (Linux runs tools/gate.sh --public)" ;;
esac

set -e
b=build/windows
rm -rf "$b"
cmake -S . -B "$b" -DIVS_WERROR=ON
cmake --build "$b" --config Release --parallel
ctest --test-dir "$b" -C Release --output-on-failure --no-tests=error
cmake --install "$b" --config Release --prefix "$PWD/$b/prefix"
cmake -S tests/installed-consumer -B "$b/consumer" -DCMAKE_PREFIX_PATH="$PWD/$b/prefix"
cmake --build "$b/consumer" --config Release
set --
for i in boot-stub.exec diag-cpu-1.ivsc diag-ctrl-psg-1.ivsc diag-stic-1.ivsc boot-stub-2.exec lamp-tone.ivsc; do
  set -- "$@" "$b/images/$i"
done
"$b/consumer/Release/consumer.exe" "$@" > "$b/consumer.out"
grep -v '^#' data/expected/pkg-consumer.golden > "$b/golden.body"
# Only the line ending of the C text stream is normalised.
tr -d '\r' < "$b/consumer.out" | diff "$b/golden.body" - || fail "the consumer output differs from the golden"
printf 'platform-gate: PASS windows\n'
