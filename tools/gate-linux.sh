#!/bin/sh
# SPDX-License-Identifier: MIT
# Local pre-push helper, not a gate step and not run in CI: runs `sh tools/gate.sh` on the
# current working tree inside a throwaway Ubuntu 24.04 container (gcc 13, GNU tools, dash as
# /bin/sh, cmake 3.28), the toolchain of the hosted runner, so a hosted-only failure shows up
# before a CI round trip.
#
#   sh tools/gate-linux.sh
#
# The tree sent is `git ls-files -co --exclude-standard` (tracked plus untracked-not-ignored,
# the gate's own file list), streamed into the container as a tar archive on stdin; nothing of
# the host work tree is mounted and nothing in the working tree is written except the log. The
# container's working directory /w is a named volume (ivs-gate-linux by default, not an
# anonymous container layer), which this script removes on every exit path. Inside, the helper
# installs the packages, makes the copy a git work tree (git init, git add) and .planning an empty
# repository of its own, and runs the gate with --allow-uncommitted-planning, because the copy has no
# commit to bind the planning record to.
# Prints the gate-planning line, every `-- FAIL` line, the gate-time line and the summary line, then
# `gate-linux: exit <status>`; the full log is build/gate-linux.log (build/ is ignored).
# Exit: the gate's exit status; 2 when docker is missing, the tree cannot be listed, a container
#   of the chosen name is already in use, or the working volume cannot be created.
# Env: GATE_LINUX_IMAGE (default ubuntu:24.04), GATE_LINUX_PLATFORM (default linux/amd64, the
#   hosted runner's architecture; empty means the docker default). On an arm64 host amd64 runs
#   emulated and the gate takes several minutes.
#   GATE_LINUX_NAME / GATE_LINUX_VOLUME name the container and its working volume, both defaulting
#   to ivs-gate-linux, the project's ivs-<purpose> naming rule, so one filter verifies removal.
LC_ALL=C; export LC_ALL
here=$(cd "$(dirname "$0")" && pwd) || exit 2
ROOT=$(cd "$here/.." && pwd) || exit 2
image=${GATE_LINUX_IMAGE:-ubuntu:24.04}
platform=${GATE_LINUX_PLATFORM-linux/amd64}
# GATE_LINUX_NAME and GATE_LINUX_VOLUME name the container and its working volume; both default
# to ivs-gate-linux so a bare `sh tools/gate-linux.sh` produces resources one `ivs-` filter finds.
name=${GATE_LINUX_NAME:-ivs-gate-linux}
volume=${GATE_LINUX_VOLUME:-ivs-gate-linux}
command -v docker > /dev/null 2>&1 || { printf 'gate-linux: docker not found\n' >&2; exit 2; }
cd "$ROOT" || exit 2
mkdir -p build || exit 2
log=build/gate-linux.log
list=build/gate-linux.files
if ! git -c core.quotePath=false ls-files -co --exclude-standard > "$list.raw"; then
  printf 'gate-linux: git ls-files failed\n' >&2
  exit 2
fi
# Keep the paths that exist (a deleted, not yet staged file is listed but cannot be sent).
while IFS= read -r f; do
  [ -e "$f" ] && printf '%s\n' "$f"
done < "$list.raw" > "$list"
rm -f "$list.raw"
# One container gate at a time: an interrupted run leaves the name taken, so the next run refuses
# loudly instead of racing it. --name and --rm coexist, so a clean run still removes its own
# container and only an interrupted one leaves the name behind for the check below.
if [ -n "$(docker ps -a --filter "name=^${name}$" --format '{{.Names}}')" ]; then
  printf 'gate-linux: container name %s is in use; remove it with docker rm -f %s\n' "$name" "$name" >&2
  exit 2
fi
# The volume is removed before it is created, so a stale /w from an interrupted run cannot survive
# into this run's evidence; it is removed again on every exit path by the trap below.
docker volume rm "$volume" > /dev/null 2>&1 || :
if ! docker volume create "$volume" > /dev/null 2>&1; then
  printf 'gate-linux: docker volume create failed (GATE_LINUX_VOLUME=%s)\n' "$volume" >&2
  exit 2
fi
trap 'docker volume rm "$volume" >/dev/null 2>&1 || true' EXIT
trap 'exit 1' HUP INT TERM
set -- run --rm -i --name "$name" -v "$volume:/w"
[ -n "$platform" ] && set -- "$@" --platform "$platform"
# The container script: unpack the tree from stdin, install the toolchain, run the gate.
inner='set -u
mkdir -p /w && cd /w && tar --no-same-owner -xf - || exit 2
export DEBIAN_FRONTEND=noninteractive
{ apt-get update -q && apt-get install -y -q \
    cmake ninja-build gcc g++ dash git ca-certificates python3 coreutils; } > /apt.log 2>&1 \
  || { tail -n 20 /apt.log; echo "gate-linux: apt-get failed"; exit 2; }
git init -q && mkdir -p .git/info || exit 2
# On the host .planning is a gitlink that the gate drops from its file list. Here it arrives as
# plain files: the gate reads them, but they must not be listed or scanned as public files.
printf "/.planning/\n" >> .git/info/exclude && git add -A || exit 2
# The opt-out never relaxes "not a repository of its own", and the submodule pointer does not work
# in the copy, so the plain files become an empty repository.
if [ -d .planning ]; then rm -rf .planning/.git && git -C .planning init -q || exit 2; fi
echo "gate-linux: $(uname -m), $(gcc --version | head -n 1), $(cmake --version | head -n 1)"
# The copied tree has no commit, so the planning record cannot be checked here.
sh tools/gate.sh --allow-uncommitted-planning'
# Paths of the list are relative to ROOT; tar reads them from the list file. COPYFILE_DISABLE
# keeps macOS tar from adding AppleDouble ._ entries.
COPYFILE_DISABLE=1; export COPYFILE_DISABLE
st=0
tar -cf - -T "$list" | docker "$@" "$image" sh -c "$inner" > "$log" 2>&1 || st=$?
grep -e '^gate-linux: ' -e '^gate-planning: ' -e '^-- FAIL ' -e '^gate-time ' -e '^gate: ' "$log"
printf 'gate-linux: exit %s (log %s)\n' "$st" "$log"
exit "$st"
