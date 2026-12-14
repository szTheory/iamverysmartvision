#!/bin/sh
# SPDX-License-Identifier: MIT
# The one judge of committed planning state (D-121, GATE-01, GATE-02). It reads only: it commits,
# fetches and writes nothing.
#
#   sh tools/check/planning-state.sh check [--root DIR] [--allow-uncommitted]
#
# DIR is the repository to judge (default: two directories above this script). The classes are
# tried in this order and the first hit ends the run:
#   gate-planning-absent        .planning is no directory, holds no PROJECT.md, or is not the top
#                               level of its own repository
#   gate-planning-gitlink-skew  unborn   the outer HEAD resolves to no commit
#                               pointer  HEAD or the index does not hold the same gitlink
#                               skew     the submodule HEAD is not the gitlink of HEAD
#   gate-planning-dirty         anything status reports; an assume-unchanged or skip-worktree entry
#                               (hidden-index-flag); an ignored untracked file at a judged record
#                               path (ignored-record)
# Success prints `gate-planning: checked commit=<40 hex>` and exits 0. A refusal prints
# `-- FAIL <token>: <detail>` and exits 1; for skew the detail starts with the reason word. No
# submodule file name is printed (a slug may be private). Usage errors exit 2.
#
# --allow-uncommitted is a flag only; no environment variable stands for it. It is refused while CI
# or GITHUB_ACTIONS is non-empty (gate-planning-optout-refused). It turns skew and dirty into
# `gate-planning: uncommitted-allowed reason=<unborn|pointer|skew|dirty>` with exit 0 and a clean
# pass into reason=none, so it never prints `checked`. It never relaxes absent.
LC_ALL=C; export LC_ALL
# A hook or a shell may export GIT_DIR and friends; they would point every call below at another
# repository.
unset $(git rev-parse --local-env-vars)

usage() { printf 'usage: planning-state.sh check [--root DIR] [--allow-uncommitted]\n' >&2; exit 2; }

[ "${1:-}" = check ] || usage
shift
root=
allow_uncommitted=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --root) [ "$#" -ge 2 ] || usage; root=$2; shift 2 ;;
    --allow-uncommitted) allow_uncommitted=1; shift ;;
    *) usage ;;
  esac
done
if [ -z "$root" ]; then root=$(cd "$(dirname "$0")/../.." && pwd) || exit 2; fi
plan="$root/.planning"

fail() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; exit 1; }
# allowed <reason>: under the opt-out a relaxable class ends the run here, with exit 0.
allowed() {
  [ "$allow_uncommitted" -eq 1 ] || return 0
  printf 'gate-planning: uncommitted-allowed reason=%s\n' "$1"
  exit 0
}
absent() { fail gate-planning-absent "$1"; }
skew() { allowed "${1%%:*}"; fail gate-planning-gitlink-skew "$1"; }
dirty() { allowed dirty; fail gate-planning-dirty "$1 (run git status inside .planning)"; }

if [ "$allow_uncommitted" -eq 1 ] && [ -n "${CI:-}${GITHUB_ACTIONS:-}" ]; then
  fail gate-planning-optout-refused "--allow-uncommitted is not accepted while CI or GITHUB_ACTIONS is set"
fi

# pgit: git on the submodule; status must not refresh its index and no global or repository exclude
# file may hide a path.
pgit() { git --no-optional-locks -c core.excludesFile=/dev/null -C "$plan" "$@"; }

# PROJECT.md, not REQUIREMENTS.md: a milestone close removes REQUIREMENTS.md.
[ -d "$plan" ] && [ -f "$plan/PROJECT.md" ] || absent ".planning is missing or holds no PROJECT.md"

head_commit=$(git -C "$root" rev-parse --verify -q 'HEAD^{commit}') || skew "unborn: HEAD resolves to no commit"
entry=$(git -C "$root" ls-tree "$head_commit" -- .planning) || skew "pointer: the HEAD entry is unreadable"
entry=${entry%%"	"*}
case $entry in
  "160000 commit "*) pinned=${entry#160000 commit } ;;
  *) skew "pointer: HEAD holds no gitlink at .planning" ;;
esac
staged=$(git -C "$root" ls-files --stage -- .planning) || skew "pointer: the index entry is unreadable"
[ "$staged" = "160000 $pinned 0	.planning" ] || skew "pointer: the index entry differs from the HEAD gitlink"

top=$(git -C "$plan" rev-parse --show-toplevel 2> /dev/null) || absent ".planning is not a repository"
top=$(cd "$top" 2> /dev/null && pwd -P) || absent ".planning is not a repository"
want=$(cd "$plan" 2> /dev/null && pwd -P) || absent ".planning is unreadable"
[ "$top" = "$want" ] || absent ".planning is not the top level of its own repository"

sub=$(git -C "$plan" rev-parse --verify -q 'HEAD^{commit}') || skew "skew: the submodule HEAD resolves to no commit"
[ "$sub" = "$pinned" ] || skew "skew: the submodule HEAD differs from the gitlink of HEAD"

out=$(pgit status --porcelain --untracked-files=all --ignore-submodules=none) || dirty "status is unreadable"
[ -z "$out" ] || dirty "the planning tree has uncommitted or untracked files"

# status reports a modified file as clean when it carries one of these index flags.
out=$(pgit ls-files -v) || dirty "hidden-index-flag: the index is unreadable"
if printf '%s\n' "$out" | grep -q '^[a-zS] '; then dirty "hidden-index-flag"; fi

# Only judged record paths: sessions, lock files and .gsd-returns/ are ignored legitimately.
out=$(pgit ls-files --others --ignored --exclude-standard -- \
  PROJECT.md REQUIREMENTS.md ROADMAP.md STATE.md ci-runs.tsv \
  ':(glob)phases/**/*.md' ':(glob)milestones/**/*.md' ':(glob)ops/**/*.md' \
  ':(exclude,glob)**/.gsd-returns/**') || dirty "ignored-record: the listing is unreadable"
[ -z "$out" ] || dirty "ignored-record"

allowed none
printf 'gate-planning: checked commit=%s\n' "$pinned"
