# SPDX-License-Identifier: MIT
# Release provenance library (Phase 66, REL-02): functions only. Sourced by tools/release.sh and by
# tools/release-readiness.sh --selftest, never copied, so the selftest drives the same code the release
# does. Fail closed: every fetch or read failure calls provenance_refuse, which exits 2. A failed fetch
# is never swallowed (no `git fetch || true`). It uses the caller's working directory; it must not cd,
# and it defines no `refuse` (release.sh has its own).
#
# A candidate commit that is not an ancestor of the freshly fetched origin/main is refused by name
# (`release-provenance-off-main`); an unreadable origin/main is `release-provenance-main-unreadable`.

# provenance_refuse <detail>: print one named refusal line to stderr and exit 2.
provenance_refuse() { printf '%s\n' "$1" >&2; exit 2; }

# provenance_check <candidate-commit>: fetch origin/main into refs/remotes/origin/main, resolve it, and
# require the candidate to be an ancestor. On success set PROVENANCE_MAIN_TIP to the resolved main
# commit and return 0. On any failure refuse with exit 2.
provenance_check() {
  _pc_cand=$1
  git fetch --force origin '+refs/heads/main:refs/remotes/origin/main' > /dev/null 2>&1 \
    || provenance_refuse "release-provenance-main-unreadable: the origin/main fetch failed"
  _pc_main=$(git rev-parse --verify 'origin/main^{commit}' 2> /dev/null) \
    || provenance_refuse "release-provenance-main-unreadable: origin/main does not resolve"
  git merge-base --is-ancestor "$_pc_cand" "$_pc_main" 2> /dev/null \
    || provenance_refuse "release-provenance-off-main: $_pc_cand is not an ancestor of origin/main ($_pc_main)"
  PROVENANCE_MAIN_TIP=$_pc_main
  return 0
}
