#!/bin/sh
# SPDX-License-Identifier: MIT
# Sync the private planning submodule and the public pointer.
#
# The public repository tracks .planning as a submodule. GSD writes planning files there and runs
# with commit_docs=false, so its own planning commits are skipped. This script commits those files
# in the private repo, pushes them, then commits the updated gitlink in the public repo. It fails
# closed: a private commit or push failure leaves the public pointer untouched and exits non-zero.
#
# Usage: tools/planning-sync.sh ["commit message"]
set -eu

# A hook runs with GIT_DIR and friends exported; they would point git -C "$PLAN" back at the public
# repository and defeat the check below.
unset $(git rev-parse --local-env-vars)

ROOT=$(git rev-parse --show-toplevel) || exit 1
PLAN="$ROOT/.planning"
[ -d "$PLAN" ] || exit 0
git -C "$PLAN" rev-parse --git-dir > /dev/null 2>&1 || exit 0
# An uninitialised submodule (a linked worktree, a fresh clone) is an empty directory, where git -C
# answers for the public repository: add -A and the push below would act on it. Require that
# .planning is the top of its own repository.
[ "$(cd "$PLAN" && git rev-parse --show-prefix)" = "" ] || exit 0

if [ -z "$(git -C "$PLAN" status --porcelain)" ]; then
  exit 0
fi

msg=${1:-"chore(planning): sync from the public workflow"}
git -C "$PLAN" add -A
git -C "$PLAN" commit -q -m "$msg" || exit 1
git -C "$PLAN" push -q origin HEAD:main || {
  printf 'planning-sync: private push refused; the public pointer is unchanged\n' >&2
  exit 2
}

git -C "$ROOT" add .planning
if ! git -C "$ROOT" diff --cached --quiet -- .planning; then
  GSD_PLANNING_SYNC=1 git -C "$ROOT" commit -q -m "chore(planning): sync pointer"
fi
