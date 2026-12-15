#!/bin/sh
# SPDX-License-Identifier: MIT
# The one judge of committed planning state (D-121, GATE-01, GATE-02) and of the tag-bound
# attestation of it. It never commits. Plain `check` and `verify` fetch and write nothing; `check
# --release` and `attest` fetch origin/main inside .planning, `attest` also fetches and prunes the
# origin of the repository, and only `attest` writes a file. No fetch may prompt for a credential
# (GIT_TERMINAL_PROMPT=0; an ssh passphrase prompt is outside git and is not covered).
#
#   sh tools/check/planning-state.sh check [--root DIR] [--allow-uncommitted | --release]
#   sh tools/check/planning-state.sh attest [--root DIR]
#   sh tools/check/planning-state.sh verify <commit> [--root DIR]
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
#
# check --release: after the strict check, the gitlink commit must be an ancestor of the freshly fetched
# origin/main of the planning repository (release-planning-main-unreadable, release-planning-unpushed).
# It does not combine with --allow-uncommitted (exit 2).
#
# attest: check --release, then the outer tree must be clean, untracked files included
# (release-planning-dirty), and the outer HEAD contained in a freshly fetched origin ref
# (release-planning-unpushed, also when that fetch fails).
# It writes the one line `planning=checked commit=<P> outer=<O>` to
# data/expected/planning-attestation.ids; the caller commits that file alone.
#
# verify <commit>: needs only the outer git objects (the tag job has no submodule). The file at that
# commit must be that one line (release-planning-absent), P must be the .planning gitlink of the commit
# (release-planning-mismatch), O must be an ancestor of it and nothing but the file may differ between
# O and the commit (release-planning-stale). A squash or rebase of the attested commit is stale.
LC_ALL=C; export LC_ALL
# A hook or a shell may export GIT_DIR and friends; they would point every call below at another
# repository. The pathspec variables are not in that list; GIT_LITERAL_PATHSPECS would make the
# :(glob) listing of ignored records match nothing and still succeed.
unset $(git rev-parse --local-env-vars)
unset GIT_LITERAL_PATHSPECS GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS

usage() {
  printf 'usage: planning-state.sh check [--root DIR] [--allow-uncommitted | --release]\n' >&2
  printf '       planning-state.sh attest [--root DIR]\n' >&2
  printf '       planning-state.sh verify <commit> [--root DIR]\n' >&2
  exit 2
}

cmd=${1:-}
target=
case $cmd in
  check | attest) shift ;;
  verify)
    [ "$#" -ge 2 ] || usage
    target=$2
    shift 2
    ;;
  *) usage ;;
esac
root=
allow_uncommitted=0
release=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --root) [ "$#" -ge 2 ] || usage; root=$2; shift 2 ;;
    --allow-uncommitted) [ "$cmd" = check ] || usage; allow_uncommitted=1; shift ;;
    --release) [ "$cmd" = check ] || usage; release=1; shift ;;
    *) usage ;;
  esac
done
[ "$release" -eq 0 ] || [ "$allow_uncommitted" -eq 0 ] || usage
if [ -z "$root" ]; then root=$(cd "$(dirname "$0")/../.." && pwd) || exit 2; fi
plan="$root/.planning"

fail() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; exit 1; }
attestation=data/expected/planning-attestation.ids

# verify: outer git objects only, so it runs where the private submodule is absent. The file content
# is matched against an anchored grammar and never evaluated.
if [ "$cmd" = verify ]; then
  commit=$(git -C "$root" rev-parse --verify -q "$target^{commit}") \
    || fail release-planning-absent "the commit does not resolve"
  body=$(git -C "$root" cat-file blob "$commit:$attestation" 2> /dev/null) \
    || fail release-planning-absent "the commit holds no $attestation"
  lines=$(git -C "$root" cat-file blob "$commit:$attestation" | awk 'END { print NR }')
  [ "$lines" = 1 ] \
    && printf '%s\n' "$body" | grep -q -x -E 'planning=checked commit=[0-9a-f]{40} outer=[0-9a-f]{40}' \
    || fail release-planning-absent "$attestation is not one well-formed line"
  att_p=${body#planning=checked commit=}
  att_p=${att_p%% *}
  att_o=${body##* outer=}
  entry=$(git -C "$root" ls-tree "$commit" -- .planning)
  [ "$entry" = "160000 commit $att_p	.planning" ] \
    || fail release-planning-mismatch "the attested planning commit is not the .planning gitlink of the commit"
  git -C "$root" merge-base --is-ancestor "$att_o" "$commit" 2> /dev/null \
    || fail release-planning-stale "the attested commit is not an ancestor (a squash or rebase loses it)"
  git -C "$root" diff --quiet --no-ext-diff --ignore-submodules=none "$att_o" "$commit" -- \
    . ":(exclude)$attestation" 2> /dev/null \
    || fail release-planning-stale "the tree differs from the attested commit beyond $attestation"
  printf 'release-planning: attested commit=%s outer=%s\n' "$att_p" "$att_o"
  exit 0
fi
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
top=$(git -C "$plan" rev-parse --show-toplevel 2> /dev/null) || absent ".planning is not a repository"
top=$(cd "$top" 2> /dev/null && pwd -P) || absent ".planning is not a repository"
want=$(cd "$plan" 2> /dev/null && pwd -P) || absent ".planning is unreadable"
[ "$top" = "$want" ] || absent ".planning is not the top level of its own repository"

head_commit=$(git -C "$root" rev-parse --verify -q 'HEAD^{commit}') || skew "unborn: HEAD resolves to no commit"
entry=$(git -C "$root" ls-tree "$head_commit" -- .planning) || skew "pointer: the HEAD entry is unreadable"
entry=${entry%%"	"*}
case $entry in
  "160000 commit "*) pinned=${entry#160000 commit } ;;
  *) skew "pointer: HEAD holds no gitlink at .planning" ;;
esac
staged=$(git -C "$root" ls-files --stage -- .planning) || skew "pointer: the index entry is unreadable"
[ "$staged" = "160000 $pinned 0	.planning" ] || skew "pointer: the index entry differs from the HEAD gitlink"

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

# The release limb: the planning commit must already be on the planning remote's main.
if [ "$release" -eq 1 ] || [ "$cmd" = attest ]; then
  GIT_TERMINAL_PROMPT=0 git -C "$plan" fetch --quiet origin '+refs/heads/main:refs/remotes/origin/main' > /dev/null 2>&1 < /dev/null \
    || fail release-planning-main-unreadable "the fetch of origin/main in .planning failed"
  git -C "$plan" merge-base --is-ancestor "$pinned" refs/remotes/origin/main 2> /dev/null \
    || fail release-planning-unpushed "the planning commit is not on origin/main of the planning repository"
fi
printf 'gate-planning: checked commit=%s\n' "$pinned"
[ "$cmd" = attest ] || exit 0

out=$(git --no-optional-locks -C "$root" status --porcelain --untracked-files=all --ignore-submodules=none) \
  || fail release-planning-dirty "the status of the repository is unreadable"
[ -z "$out" ] || fail release-planning-dirty "the repository has uncommitted or untracked files"
# A tracking ref of a deleted or rewritten branch must not count as pushed.
GIT_TERMINAL_PROMPT=0 git -C "$root" fetch --quiet --prune --no-tags origin > /dev/null 2>&1 < /dev/null \
  || fail release-planning-unpushed "the fetch of origin in the repository failed"
out=$(git -C "$root" for-each-ref --contains "$head_commit" refs/remotes/origin) \
  || fail release-planning-unpushed "the origin refs of the repository are unreadable"
[ -n "$out" ] || fail release-planning-unpushed "HEAD is in no origin ref (push it first)"
mkdir -p "$root/data/expected" || exit 2
printf 'planning=checked commit=%s outer=%s\n' "$pinned" "$head_commit" > "$root/$attestation" || exit 2
printf 'release-planning: wrote %s commit=%s outer=%s\n' "$attestation" "$pinned" "$head_commit"
