#!/bin/sh
# SPDX-License-Identifier: MIT
# Step hygiene-history: runs the --history mode of tools/hygiene.sh over a throwaway one-commit
# repository holding the FILELIST files (WR-06). --history walks real history and is a publication
# step, not a gate step; this step keeps its git code path alive in the gate, and lets a control
# prove that a leak committed to history, or an unreadable object, fails it.
# The repository lives in a temp directory (git dir outside ROOT, ROOT as work tree), so the real
# repository, its index and its config are never touched.
# Baseline share (REL-01, plan 66-02): before the scanner runs, the real pin
# data/expected/hygiene-history-pinned.ids must have the shape of exactly one non-comment
# `scanned-through=<40 hex>` line, and the throwaway repository proves the resolve + ancestor
# mechanism a synthetic baseline needs. The gate clone may be SHALLOW, so the real pin's object is
# proved by the release-only full scan and the phase-boundary incremental limb, not here: this step
# proves the shape and the mechanism, and says so with `baseline=shape-ok`.
# Test hook: a FILELIST file named selftest-corrupt-blob whose first line is a repo-relative path
# makes the step delete that path's loose object after committing (the unreadable-object control).
# Reads ROOT, CHECK_DIR and FILELIST only.
# Tokens: hygiene-history-setup: <what>, hygiene-history-baseline: <detail>, plus every token of
# hygiene.sh --history.
# Stats: history-commits=<n>, baseline=shape-ok.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/hygiene-history.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; }

# A clean git environment: no user or system config, no hooks, no template files.
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
repo="$tmp/repo"
gdir="$repo/.git"
t() { git --git-dir="$gdir" --work-tree="$ROOT" "$@"; }

git init -q --template= "$repo" > /dev/null 2>&1 || { bad hygiene-history-setup "git init"; exit 1; }
if ! tr '\n' '\000' < "$FILELIST" | xargs -0 git --git-dir="$gdir" --work-tree="$ROOT" add -f -- > "$tmp/add.out" 2>&1; then
  bad hygiene-history-setup "git add"
  sed -n '1,3p' "$tmp/add.out"
  exit 1
fi
# gc.auto=0 and maintenance.auto=false: `git commit` otherwise launches a DETACHED auto-maintenance
# run in this throwaway repo, which holds .git open and races the EXIT-trap `rm -rf` above, so
# `rm: ... Directory not empty` lands in the shared gate log AFTER the pass line and the runner
# reports gate-step-no-pass-line (plan 15-03, measured: the temp repo's loose-object count crosses
# git's sampled gc.auto threshold once the file set's blob hashes distribute that way). Nothing here
# wants a pack, so the auto run is disabled rather than waited for.
if ! t -c user.name=gate -c user.email=noreply@github.com -c commit.gpgsign=false \
  -c gc.auto=0 -c maintenance.auto=false commit -q --no-verify \
  -m "gate history self-test" > "$tmp/commit.out" 2>&1; then
  bad hygiene-history-setup "git commit"
  sed -n '1,3p' "$tmp/commit.out"
  exit 1
fi

if grep -q -x -F 'selftest-corrupt-blob' "$FILELIST"; then
  victim=$(head -n 1 "$ROOT/selftest-corrupt-blob")
  case $victim in ''|*[!A-Za-z0-9._/-]*) bad hygiene-history-setup "corrupt-blob path"; exit 1 ;; esac
  id=$(t rev-parse "HEAD:$victim" 2> /dev/null) || { bad hygiene-history-setup "corrupt-blob lookup"; exit 1; }
  rest=${id#??}
  rm -f "$gdir/objects/${id%"$rest"}/$rest"
fi

# The real pin's SHAPE, proved before the scanner reads a commit. The value itself (the object) is
# NOT resolved here: the gate clone may be shallow, so its object need not exist. Details name the
# field so the refusal reads `scanned-through (absent)` and not a bare `(absent)`.
pin=$ROOT/data/expected/hygiene-history-pinned.ids
if [ ! -e "$pin" ]; then
  bad hygiene-history-baseline "data/expected/hygiene-history-pinned.ids (absent)"
  exit 1
fi
if [ ! -f "$pin" ] || [ ! -r "$pin" ]; then
  bad hygiene-history-baseline "data/expected/hygiene-history-pinned.ids (not a regular file)"
  exit 1
fi
scnt=$(awk '!/^#/ && NF && $1 ~ /^scanned-through=/' "$pin" | wc -l | tr -d ' ')
if [ "$scnt" -eq 0 ]; then
  bad hygiene-history-baseline "scanned-through (absent)"
  exit 1
fi
if [ "$scnt" -gt 1 ]; then
  bad hygiene-history-baseline "scanned-through (more than one line)"
  exit 1
fi
sbase=$(awk '!/^#/ && NF && $1 ~ /^scanned-through=/ {
    v = $1
    sub(/^scanned-through=/, "", v)
    print v
    exit
  }' "$pin")
if [ -z "$sbase" ]; then
  bad hygiene-history-baseline "scanned-through (blank)"
  exit 1
fi
if ! printf '%s\n' "$sbase" | grep -E -q '^[0-9a-f]{40}$'; then
  bad hygiene-history-baseline "scanned-through (not 40 hex)"
  exit 1
fi

# The MECHANISM, proved on the throwaway repository: a synthetic `scanned-through=<commit>` resolves,
# is an ancestor of HEAD, stays an ancestor after a second commit, and an orphan commit's sha (which
# resolves - a bare `cat-file -e` would pass it) is NOT an ancestor. Same three-way shape as
# tools/release-readiness.sh's incremental limb, so the gate and the phase-boundary check speak one
# vocabulary. Any failure of the mechanism exits 1 by name.
head0=$(t rev-parse HEAD 2> /dev/null) || { bad hygiene-history-baseline "synthetic commit (unreadable)"; exit 1; }
printf 'scanned-through=%s\n' "$head0" > "$tmp/synthetic-pin"
t cat-file -e "$head0^{commit}" 2> /dev/null \
  || { bad hygiene-history-baseline "synthetic baseline (unresolvable)"; exit 1; }
t merge-base --is-ancestor "$head0" HEAD 2> /dev/null \
  || { bad hygiene-history-baseline "synthetic baseline (not an ancestor of HEAD)"; exit 1; }
t -c user.name=gate -c user.email=noreply@github.com -c commit.gpgsign=false \
  -c gc.auto=0 -c maintenance.auto=false commit -q --no-verify --allow-empty \
  -m "gate baseline ancestry" > /dev/null 2>&1 \
  || { bad hygiene-history-baseline "synthetic second commit"; exit 1; }
t merge-base --is-ancestor "$head0" HEAD 2> /dev/null \
  || { bad hygiene-history-baseline "synthetic baseline after a second commit (not an ancestor of HEAD)"; exit 1; }
side_tree=$(t rev-parse 'HEAD^{tree}' 2> /dev/null) \
  || { bad hygiene-history-baseline "synthetic orphan tree (unreadable)"; exit 1; }
side=$(t -c user.name=gate -c user.email=noreply@github.com -c commit.gpgsign=false \
  commit-tree "$side_tree" -m "synthetic orphan" 2> /dev/null) \
  || { bad hygiene-history-baseline "synthetic orphan commit"; exit 1; }
t cat-file -e "$side^{commit}" 2> /dev/null \
  || { bad hygiene-history-baseline "synthetic orphan (unresolvable)"; exit 1; }
if t merge-base --is-ancestor "$side" HEAD 2> /dev/null; then
  bad hygiene-history-baseline "synthetic orphan (read as an ancestor of HEAD)"
  exit 1
fi

rc=0
GIT_DIR=$gdir GIT_WORK_TREE=$ROOT sh "$CHECK_DIR/../hygiene.sh" --history > "$tmp/out" 2>&1 || rc=1
n=$(sed -n 's/^-- hygiene pass mode=history commits=\([0-9][0-9]*\)$/\1/p' "$tmp/out")
grep -v -e '^-- hygiene pass ' "$tmp/out"
[ "$rc" -eq 0 ] || exit 1
[ -n "$n" ] || { bad hygiene-history-setup "no pass line from hygiene.sh"; exit 1; }
printf -- '-- hygiene-history pass history-commits=%s baseline=shape-ok\n' "$n"
