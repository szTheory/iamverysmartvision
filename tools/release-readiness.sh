#!/bin/sh
# SPDX-License-Identifier: MIT
# Release-readiness generator (plan 08-02; D-27, D-30, D-33): the computable sections of the milestone
# close record, printed as markdown. Read-only: it writes no file outside one mktemp directory and runs
# no git write. Not a gate step (only its selftest is run by the release-assets step).
#
#   sh tools/release-readiness.sh [--allow-dirty] [--history] [--release]
#   sh tools/release-readiness.sh [--allow-dirty] --history-incremental
#   sh tools/release-readiness.sh --selftest
#   sh tools/release-readiness.sh --hosted        (ORCHESTRATOR ONLY, see below)
#   sh tools/release-readiness.sh --check-rehearse-lines LOG VERSION MEMBERS
#
# Local mode prints, in this order:
#   A Identity  the commit, its date, and the tree id of each of core runner tools data docs fixtures tests
#   F Claims    the claim table of data/claims.json (tools/check/claims-table.cmake), counts by tier and
#               standing; refused (exit 1) when any claim stands at tier measured-hardware, because no
#               hardware measurement was performed (D10)
#   G Rights    the pinned install list, the scan of tracked file names against tools/check/binary-ext.txt
#               (expected none), the fixture census, and the name check (no tracked release-surface path
#               holds the word Intellivision in any case; .planning prose is excluded because the policy's
#               surface is a package, product or repo name, not a planning record)
#   J Hygiene   sh tools/hygiene.sh --tree; with --history also sh tools/hygiene.sh --history (it takes
#               minutes and belongs to the release, never to an executor), whose findings are compared by
#               (token, short sha) pair with data/expected/hygiene-history-pinned.ids: an accepted pair is
#               printed as FAIL with its recorded disposition (D-33), a pair not on the list as NEW FINDING
#               (exit 1). A history run that had findings never prints a verdict of success. The history
#               baseline file is never touched and no rule is widened. The full scan prints its own
#               arithmetic line, `history-scan=full scanned=<n> new=<k>`: `scanned=` is the PUBLISHED
#               ref set's count (`git rev-list --remotes --tags HEAD`) and it is asserted equal to the
#               scanner's own always-printed `commits=` (the same two-substrate join the range limb makes),
#               so it is a comparison and not a printed figure (WR-03, 30-REVIEW). The pin is compared in
#               BOTH directions: a pinned pair the scan did not produce, or one whose object does not
#               resolve, is a named `history-scan-refused:` with exit 1; a pinned credential-class pair is
#               never accepted (T-66-05).
# --history-incremental is the PHASE-BOUNDARY limb of W28 (plan 30-02, EV-11), and it is its own run
# rather than a section of the report above: it asks ONE question, it must be honest on a root that
# carries nothing but a pin, and it must be cmake-free. It reads the pin's scanned-through=<40-hex>
# line, proves it three ways (shape, reachability, ancestry) BEFORE anything is scanned, then scans only
# <baseline>..HEAD through the same rule implementation, and prints one arithmetic line:
#   history-scan=incremental baseline=<10-hex> scanned=<n> new=<k>
# where scanned= is the range's own commit count and new= is the figure the "history findings:" prose line
# carries; scanned= is asserted equal to the scanner's own `commits=` before either is printed (T-30-13).
# The full scan prints the same join on its own line, `history-scan=full scanned=<n> new=<k>`, with the
# same two-substrate comparison, so the full mode's `scanned=` is a comparison and not a printed figure.
# An EMPTY range prints
#   history-scan=empty baseline=<10-hex> scanned=0 new=not-asserted (the pin is at HEAD; nothing to scan)
# and no findings line, because an empty range is not agreement (W23). A pin line that is absent, blank
# or not 40 hex, a baseline that does not resolve, and a baseline that is not an ancestor of HEAD are
# each refused by name (`history-scan-refused: ...`) with exit 1 and no scan. It is NOT a gate step: the
# full scan reads the whole published history and the gate clone may be shallow. Since 2026-12-17 the
# scanner reads each distinct blob once, so the full scan takes minutes (about 1 h before).
# With --release the planning record is checked first (tools/check/planning-state.sh check --release and
# verify on the tag of the header version, else HEAD; `release-planning: ref=<ref>`; exit 2 on refusal).
#   P4          with --release: row P4 of the release checklist, which requires a section for the version
#               of the header macros in CHANGELOG.md ("P4: ok", or "P4: FAIL release-changelog-section-missing"
#               and exit 1); without --release the row reads "P4: not checked".
# The working tree must be clean (tracked files equal HEAD) unless --allow-dirty is given: exit 2 otherwise.
# --selftest runs twenty-six cases on synthetic inputs and prints "selftest <ok>/26" as its last line: a
# measured-hardware claim, a new history finding, the pinned history findings, a dirty tree, the seven
# history-range cases (a planted home-path commit AFTER the baseline is reported as new; the baseline's
# own findings are not; an identity finding and a `.env` on a SIDE BRANCH outside the range are not the
# range's, so a clean range still prints new=0 -- the case that catches a limb scoping only its
# per-commit rules to the range, CR-01; an empty range prints not-asserted; a blank scanned-through, an
# unresolvable baseline and a reachable non-ancestor baseline are each refused by name), the full-scan
# both-directions cases (a pinned pair whose object does not resolve, and a pinned credential-shaped tree
# or message secret, are refused by name rather than accepted; a pin with a pair but no scanned-through=
# is refused as absent), the off-main provenance case (a candidate off origin/main is refused by
# name; an unreadable origin too), and the rehearse-release-lines case (the shared required-line
# predicate passes a log holding all three lines and refuses, by name, a provenance=not-checked log
# and a log whose CHANGELOG notes line is absent), and the rehearse-members-anchor case (a log carrying
# members=100 is refused for an expected 10 while a log carrying members=10 passes), and the
# planning-state-checked case (tools/check/planning-state.sh prints the checked line for a committed
# gitlink, also with a foreign GIT_DIR exported), planning-state-refusals (every refusal of that script
# by token and reason, including changes that status --porcelain does not report) and
# planning-state-flip (a requirement row flipped only in the working tree is refused) and
# planning-state-optout (the named opt-out never prints checked, never relaxes absent, and is refused
# under CI and with gate.sh --public), and planning-release-unpushed (check --release refuses a planning
# commit that is not on the planning origin/main), planning-attest-merge (an attestation committed alone
# verifies on a merge commit) and planning-attest-refusals (dirty, unpushed, absent, malformed, stale,
# mismatch, squash and rebase), planning-release-wiring (release.sh checks the record itself, also with
# --no-gate; --no-planning skips only that check for a clean, dirty and absent record, and is refused
# with --publish and --release) and planning-readiness-release (--release here refuses without the
# attestation and verifies the tag), and planning-gate-binding (gate.sh refuses a dirty record before
# any step starts and catches a record that changes or moves while the steps run).
# --hosted is the only mode that calls the GitHub CLI (read-only list and view calls). It is for the
# orchestrator alone, because the API rate limit is shared by every agent; no executor passes it and no
# selftest or gate step calls it.
# IVS_READINESS_ROOT (test hook) replaces the repository root, which is otherwise the parent of this
# script's directory.
# Exit: 0 ok, 1 a check failed or a new finding, 2 usage error, refusal (dirty tree) or a missing tool.
LC_ALL=C; export LC_ALL
# The repository that is judged must be the one that is read: drop what a hook or a shell exported.
unset $(git rev-parse --local-env-vars)
unset GIT_LITERAL_PATHSPECS GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS

usage() {
  sed -n '3,90p' "$0" | sed 's/^# \{0,1\}//'
}
refuse() { printf 'release-readiness: refused: %s\n' "$1" >&2; exit 2; }

self=$0
case $self in /*) ;; *) self=$(pwd)/$self ;; esac
# The script's OWN directory, used to reach its sibling tools/hygiene.sh. Never "$root/tools/hygiene.sh":
# a scratch IVS_READINESS_ROOT must still drive the REAL reader against the scratch repository's history,
# so one rule implementation serves two ranges (on the real tree the two paths are identical).
here=$(cd "$(dirname "$self")" && pwd) || exit 2

# history_compare <findings-file> <pinned-file> [no-note]: the output lines of hygiene --history have
# the form "-- FAIL hygiene-<kind>: <detail>"; each is paired as "<token> <detail>" (the detail is the
# short sha for a commit finding) and compared with the pinned pairs, never by token alone (T-08-06).
# Prints one line per pair, then a count line; status 1 when any pair is not pinned. The incremental limb
# keeps the NOTE for a pinned pair the range did not produce (a range covers only <baseline>..HEAD). The
# full scan passes `no-note`: its pinned-but-unproduced pairs are named refusals in history_pin_refuse,
# so a NOTE there would let a dead pin read as agreement (T-66-05).
history_compare() {
  awk -v pin="$2" -v nonote="${3:-}" '
    BEGIN {
      while ((getline l < pin) > 0) {
        sub(/^[ \t]+/, "", l)
        if (l == "" || substr(l, 1, 1) == "#") continue
        if (split(l, w, " ") == 2) {
          key = w[1] " " w[2]
          if (!(key in pinned)) { pinned[key] = 1; pord[++np] = key }
        }
      }
      close(pin)
    }
    /^-- FAIL hygiene-/ {
      line = $0
      sub(/^-- FAIL /, "", line)
      i = index(line, ": ")
      if (i == 0) next
      key = substr(line, 1, i - 1) " " substr(line, i + 2)
      if (key in seen) next
      seen[key] = 1
      order[++k] = key
    }
    END {
      acc = 0; bad = 0
      for (j = 1; j <= k; j++) {
        if (order[j] in pinned) { printf "FAIL (accepted by recorded disposition, D-33): %s\n", order[j]; acc++ }
        else { printf "NEW FINDING: %s\n", order[j]; bad++ }
      }
      for (j = 1; j <= np; j++) if (nonote != "no-note" && !(pord[j] in seen)) printf "NOTE: pinned pair not found in this run: %s\n", pord[j]
      printf "history findings: %d (accepted %d, new %d)\n", k, acc, bad
      exit (bad > 0 ? 1 : 0)
    }' "$1"
}

# history_pin_refuse <produced-findings> <pin>: the full scan's both-directions equality (T-66-05, REL-01).
# The pin's <token> <sha> pairs are the ACCEPTED record; this refuses every pair that cannot be reconciled
# with what the scan produced, by name and with status 1 (never a NOTE that exits 0):
#   (unresolvable)               the pinned pair's object is no commit of this repository
#   (not produced by this scan)  the object resolves but the scan did not print the pair
#   (credential-class, never accepted)  a pinned pair whose token is one of the three credential tokens
# The credential class is the scanner's own vocabulary: found() prefixes `hygiene-`, so the tokens are
# `hygiene-history-secret`, `hygiene-message-secret` and `hygiene-message-email`. `hygiene-identity` is NOT
# in this class - the pin records `hygiene-identity identity-not-noreply` as a harness rule about the local
# identity, not a leak - so that pair is accepted like any other and new=0 stays reachable.
history_pin_refuse() {
  _hpr_find=$1
  _hpr_pin=$2
  _hpr_rc=0
  sed -n 's/^-- FAIL \(hygiene-[^:]*\): \(.*\)$/\1 \2/p' "$_hpr_find" | sort -u > "$tmp/hpr.produced"
  awk '!/^#/ && NF == 2 { print $1 " " $2 }' "$_hpr_pin" | sort -u > "$tmp/hpr.pin"
  while IFS= read -r _hpr_pair; do
    [ -n "$_hpr_pair" ] || continue
    _hpr_tok=${_hpr_pair%% *}
    _hpr_sha=${_hpr_pair#* }
    case $_hpr_tok in
      hygiene-history-secret | hygiene-message-secret | hygiene-message-email)
        printf 'history-scan-refused: pair %s %s (credential-class, never accepted)\n' "$_hpr_tok" "$_hpr_sha"
        _hpr_rc=1
        continue ;;
    esac
    if grep -q -x -F -e "$_hpr_pair" "$tmp/hpr.produced"; then continue; fi
    if ! git cat-file -e "$_hpr_sha^{commit}" 2> /dev/null; then
      printf 'history-scan-refused: pair %s %s (unresolvable)\n' "$_hpr_tok" "$_hpr_sha"
    else
      printf 'history-scan-refused: pair %s %s (not produced by this scan)\n' "$_hpr_tok" "$_hpr_sha"
    fi
    _hpr_rc=1
  done < "$tmp/hpr.pin"
  return "$_hpr_rc"
}

# history_incremental <root>: the phase-boundary RANGE check (W28, plan 30-02, EV-11).
# The pin's `scanned-through=<40-hex>` line is the range's LEFT side; it is proved three ways before a
# single commit is read, and each failure is refused BY NAME with no scan, so an unusable baseline can
# never resolve to an empty range that exits 0 - the exact defect 29-03 recorded. The scan itself is the
# SAME rule implementation the release check uses, reached through the script's own sibling, and its
# findings are compared with the same history_compare (same pair grammar, same D-33 wording).
# `scanned=` is the range's own commit count from git, `new=` is the figure the prose line carries, and
# the two are asserted equal before either is printed (T-30-13). An EMPTY range prints the
# `new=not-asserted` shape and NO findings line, because an empty range is not agreement (W23).
history_incremental() {
  _hi_root=$1
  _hi_pin=data/expected/hygiene-history-pinned.ids
  # W21: stat before open. A path that is absent, unreadable or not a regular file is refused by name.
  if [ ! -f "$_hi_root/$_hi_pin" ] || [ ! -r "$_hi_root/$_hi_pin" ]; then
    printf 'history-scan-refused: %s (not a regular file)\n' "$_hi_pin"
    return 1
  fi
  # ONE spelling, one place: the line is `scanned-through=<40-hex>` and the value is the SUFFIX of its
  # first field. Reading it as a second whitespace-separated field would make it a two-field line, which
  # is the shape of a pinned <token> <sha> PAIR - and every reader of this file (history_compare here,
  # and the phase record's both-directions comparison) excludes or counts pairs by field count, so a
  # spaced value would enter the finding set as a pair the scan never produced.
  _hi_cnt=$(awk '!/^#/ && NF && $1 ~ /^scanned-through=/' "$_hi_root/$_hi_pin" | wc -l | tr -d ' ')
  _hi_base=
  if [ "$_hi_cnt" -gt 0 ]; then
    _hi_base=$(awk '!/^#/ && NF && $1 ~ /^scanned-through=/ {
        v = $1
        sub(/^scanned-through=/, "", v)
        print v
        exit
      }' "$_hi_root/$_hi_pin")
  fi
  if [ "$_hi_cnt" -eq 0 ]; then
    printf 'history-scan-refused: scanned-through (absent)\n'
    return 1
  fi
  if [ -z "$_hi_base" ]; then
    printf 'history-scan-refused: scanned-through (blank)\n'
    return 1
  fi
  if ! printf '%s\n' "$_hi_base" | grep -E -q '^[0-9a-f]{40}$'; then
    printf 'history-scan-refused: scanned-through (not 40 hex)\n'
    return 1
  fi
  _hi_short=$(printf '%s' "$_hi_base" | cut -c1-10)
  # The baseline is proved HERE, in this limb, three ways, each with its own named refusal, so the
  # boundary check reports the reason itself and a root that is not a repository at all reads as an
  # unresolvable baseline rather than as a completed scan. The scanner proves it AGAIN before it reads a
  # commit, so a caller that bypasses this limb cannot scan a bad range either: two implementations, one
  # rule. Reachability alone is not enough - a sha on an orphan branch resolves and is still not an
  # ancestor, so <sha>..HEAD would not mean "everything after the baseline".
  if ! git -C "$_hi_root" cat-file -e "$_hi_base^{commit}" 2> /dev/null; then
    printf 'history-scan-refused: since (%s) (unresolvable)\n' "$_hi_short"
    return 1
  fi
  if ! git -C "$_hi_root" merge-base --is-ancestor "$_hi_base" HEAD 2> /dev/null; then
    printf 'history-scan-refused: since (%s) (not an ancestor of HEAD)\n' "$_hi_short"
    return 1
  fi
  _hi_s=0
  ( cd "$_hi_root" && sh "$here/hygiene.sh" --history --since "$_hi_base" ) \
    > "$tmp/hi.out" 2> "$tmp/hi.err" < /dev/null || _hi_s=$?
  # The scanner owns the reachability and ancestry proofs, so a scratch root and the real tree agree on
  # what a usable baseline is; its two refusals are translated into this limb's one vocabulary.
  if grep -q -F -- '-- FAIL hygiene-history-since-unresolvable:' "$tmp/hi.out"; then
    printf 'history-scan-refused: since (%s) (unresolvable)\n' "$_hi_short"
    return 1
  fi
  if grep -q -F -- '-- FAIL hygiene-history-since-not-ancestor:' "$tmp/hi.out"; then
    printf 'history-scan-refused: since (%s) (not an ancestor of HEAD)\n' "$_hi_short"
    return 1
  fi
  grep '^-- FAIL hygiene-' "$tmp/hi.out" > "$tmp/hi.find" || :
  # A scan that did not complete must never read as clean: status 2 or more, or a non-zero status with
  # no finding line, is a refusal and not an empty finding set.
  if [ "$_hi_s" -ge 2 ] || { [ "$_hi_s" -ne 0 ] && [ ! -s "$tmp/hi.find" ]; }; then
    printf 'history-scan-refused: scan (did not complete, exit %s)\n' "$_hi_s"
    return 1
  fi
  _hi_n=$(git -C "$_hi_root" rev-list --count "$_hi_base..HEAD" 2> /dev/null) || _hi_n=
  if [ -z "$_hi_n" ]; then
    printf 'history-scan-refused: range (%s..HEAD) (unreadable)\n' "$_hi_short"
    return 1
  fi
  # The scanner prints its own commit count only when the range held no finding; when it does print, the
  # two substrates must agree, so a scan that read a different range cannot pass silently.
  _hi_hc=$(sed -n 's/^-- hygiene pass mode=history commits=\([0-9][0-9]*\).*$/\1/p' "$tmp/hi.out")
  if [ -n "$_hi_hc" ] && [ "$_hi_hc" != "$_hi_n" ]; then
    printf 'history-scan-refused: scanned (%s, the scanner said %s) (disagree)\n' "$_hi_n" "$_hi_hc"
    return 1
  fi
  if [ "$_hi_n" -eq 0 ]; then
    printf 'history-scan=empty baseline=%s scanned=0 new=not-asserted (the pin is at HEAD; nothing to scan)\n' \
      "$_hi_short"
    return 0
  fi
  history_compare "$tmp/hi.find" "$_hi_root/$_hi_pin" > "$tmp/hi.cmp" 2>&1 || :
  cat "$tmp/hi.cmp"
  _hi_new=$(sed -n 's/^history findings: [0-9][0-9]* (accepted [0-9][0-9]*, new \([0-9][0-9]*\))$/\1/p' \
    "$tmp/hi.cmp")
  if [ -z "$_hi_new" ]; then
    printf 'history-scan-refused: new (no count on the prose line)\n'
    return 1
  fi
  printf 'history-scan=incremental baseline=%s scanned=%s new=%s\n' "$_hi_short" "$_hi_n" "$_hi_new"
  [ "$_hi_new" -eq 0 ] || return 1
  return 0
}

# check_rehearse_lines <log> <version> <members>: the required lines of a --release dry-run log. The
# planning line is matched as a full line with a 40-hex commit (D-121). The provenance token and the CHANGELOG notes line for the derived version are matched as exact fixed
# substrings; the derived member count is matched as a whitespace/line-delimited token, so members=100
# never satisfies expected 10. A log that never reached one of them is refused by name. A
# miss prints `rehearse-lines: FAIL missing <line>` and returns 1; success prints `rehearse-lines: ok`.
# ONE implementation: tools/release-rehearse.sh calls this mode and the selftest drives the same function.
check_rehearse_lines() {
  _crl_log=$1
  _crl_ver=$2
  _crl_mem=$3
  _crl_bad=0
  if ! grep -q -x -E 'gate-planning: checked commit=[0-9a-f]{40}' "$_crl_log"; then
    printf 'rehearse-lines: FAIL missing gate-planning: checked\n'
    _crl_bad=1
  fi
  if ! grep -q -F 'provenance=ancestor-of-main' "$_crl_log"; then
    printf 'rehearse-lines: FAIL missing provenance=ancestor-of-main\n'
    _crl_bad=1
  fi
  if ! grep -q -F "notes: CHANGELOG.md section [$_crl_ver] present" "$_crl_log"; then
    printf 'rehearse-lines: FAIL missing notes: CHANGELOG.md section [%s] present\n' "$_crl_ver"
    _crl_bad=1
  fi
  if ! grep -qE "(^|[[:space:]])members=$_crl_mem([[:space:]]|$)" "$_crl_log"; then
    printf 'rehearse-lines: FAIL missing members=%s\n' "$_crl_mem"
    _crl_bad=1
  fi
  [ "$_crl_bad" -eq 0 ] || return 1
  printf 'rehearse-lines: ok\n'
  return 0
}

# stgit <git args>: git on the throwaway repository of the selftest with a fixed identity.
stgit() {
  git -C "$st_repo" -c user.name=ctl -c user.email=noreply@github.com -c commit.gpgsign=false "$@"
}

# st_repo_new <name>: a fresh throwaway repository under the selftest's own mktemp directory. Nothing
# about the developer's git can reach it: the environment names no global or system file (exported once
# by selftest) and `init --template=` gives it no hook template (T-30-12).
st_repo_new() {
  st_repo="$st_tmp/$1"
  mkdir "$st_repo" || return 1
  stgit init -q --template= || return 1
  return 0
}

# stplan <git args>: the same identity on the nested planning repository of the selftest's repository.
stplan() {
  git -C "$st_repo/.planning" -c user.name=ctl -c user.email=noreply@github.com -c commit.gpgsign=false "$@"
}

# st_planning_record: commits the nested HEAD as the .planning gitlink of the outer repository.
st_planning_record() {
  _spr=$(stplan rev-parse HEAD) || return 1
  stgit update-index --add --cacheinfo "160000,$_spr,.planning" && stgit commit -q -m record > /dev/null 2>&1
}

# The planning cases share git fixtures: each shape is built once under $st_fx and copied per case, so a
# case still owns every byte it changes. The origins live inside the git directories and are named by a
# relative URL, so a copy fetches from and pushes to its own origins.
#
# st_copy <shape> <name>: $st_repo becomes a fresh copy of that shape.
st_copy() {
  st_repo="$st_tmp/$2"
  [ -d "$st_fx/$1" ] && cp -R "$st_fx/$1" "$st_repo"
}

# st_planning_new <name>: a throwaway outer repository with a nested repository at .planning whose
# committed HEAD is recorded as its gitlink (no submodule add).
st_planning_new() {
  st_copy plan "$1"
}

# st_fixtures: the shapes. plan: the record. origins: plan with both origins. attest: origins with one
# content commit on a side branch `rel` that is on origin/rel and not on origin/main. attested: attest
# with the attestation committed. st_base is the outer branch that attest started from.
st_fixtures() {
  git init -q --bare --template= "$st_fx/bare.git" || return 1
  st_repo_new fx/plan \
    && mkdir "$st_repo/.planning" \
    && stplan init -q --template= \
    && printf 'project\n' > "$st_repo/.planning/PROJECT.md" \
    && printf 'requirements\n' > "$st_repo/.planning/REQUIREMENTS.md" \
    && stplan add PROJECT.md REQUIREMENTS.md && stplan commit -q -m seed > /dev/null 2>&1 \
    && st_planning_record || return 1
  cp -R "$st_fx/plan" "$st_fx/origins" && st_repo="$st_fx/origins" && st_planning_origins || return 1
  cp -R "$st_fx/origins" "$st_fx/attest" && st_repo="$st_fx/attest" \
    && st_base=$(stgit rev-parse --abbrev-ref HEAD) \
    && stgit checkout -q -b rel > /dev/null 2>&1 \
    && printf 'content\n' > "$st_repo/content.txt" \
    && stgit add content.txt \
    && stgit commit -q -m content > /dev/null 2>&1 \
    && stgit push -q origin rel > /dev/null 2>&1 || return 1
  cp -R "$st_fx/attest" "$st_fx/attested" && st_repo="$st_fx/attested" \
    && sh "$st_ps" attest --root "$st_repo" > /dev/null 2>&1 < /dev/null && st_att_commit
}

# st_ps_refused <limb> <token> <detail-prefix>: the helper on $st_repo must exit 1, print that refusal
# and no checked line. A miss appends <limb> to st_bad.
st_ps_refused() {
  _sr_s=0
  sh "$st_ps" check --root "$st_repo" > "$st_tmp/ps.out" 2>&1 < /dev/null || _sr_s=$?
  if [ "$_sr_s" -ne 1 ] || ! grep -q "^-- FAIL $2: $3" "$st_tmp/ps.out" \
    || grep -q '^gate-planning: checked' "$st_tmp/ps.out"; then
    st_bad="$st_bad $1"
  fi
}

# st_ps_checked <limb>: the helper on $st_repo must exit 0 with the checked line of the nested HEAD.
st_ps_checked() {
  _sc_s=0
  sh "$st_ps" check --root "$st_repo" > "$st_tmp/ps.out" 2>&1 < /dev/null || _sc_s=$?
  if [ "$_sc_s" -ne 0 ] \
    || [ "$(cat "$st_tmp/ps.out")" != "gate-planning: checked commit=$(stplan rev-parse HEAD)" ]; then
    st_bad="$st_bad $1"
  fi
}

# st_ps_unseen <limb>: the planted change must be one that status --porcelain does not report, so the
# limb proves the gap the helper closes.
st_ps_unseen() {
  _su_o=$(stplan status --porcelain) && [ -z "$_su_o" ] || st_bad="$st_bad $1-visible"
}

# st_ps_optout <limb> <reason>: with CI and GITHUB_ACTIONS unset (the hosted gate sets both), the
# opt-out on $st_repo must exit 0 with exactly that reason line.
st_ps_optout() {
  _so_s=0
  ( unset CI GITHUB_ACTIONS; sh "$st_ps" check --root "$st_repo" --allow-uncommitted ) \
    > "$st_tmp/ps.out" 2>&1 < /dev/null || _so_s=$?
  if [ "$_so_s" -ne 0 ] \
    || [ "$(cat "$st_tmp/ps.out")" != "gate-planning: uncommitted-allowed reason=$2" ]; then
    st_bad="$st_bad $1"
  fi
}

# st_planning_origins: a bare repository as the origin of the outer and of the nested repository of
# $st_repo, each holding its HEAD as refs/heads/main.
st_planning_origins() {
  cp -R "$st_fx/bare.git" "$st_repo/.git/st-origin.git" \
    && cp -R "$st_fx/bare.git" "$st_repo/.planning/.git/st-origin.git" \
    && stgit remote add origin .git/st-origin.git \
    && stplan remote add origin .git/st-origin.git \
    && st_planning_push
}

# st_planning_push: pushes both HEADs of $st_repo to refs/heads/main of their origins.
st_planning_push() {
  stplan push -q origin HEAD:refs/heads/main > /dev/null 2>&1 \
    && stgit push -q origin HEAD:refs/heads/main > /dev/null 2>&1
}

# st_att_commit: commits the attestation file alone.
st_att_commit() {
  stgit add data/expected/planning-attestation.ids \
    && stgit commit -q -m attest > /dev/null 2>&1
}

# st_att_refused <limb> <token> <planning-state.sh args>: exit 1 with that token and no success line.
st_att_refused() {
  _ar_limb=$1
  _ar_tok=$2
  shift 2
  _ar_s=0
  sh "$st_ps" "$@" --root "$st_repo" > "$st_tmp/att.out" 2>&1 < /dev/null || _ar_s=$?
  if [ "$_ar_s" -ne 1 ] || ! grep -q "^-- FAIL $_ar_tok: " "$st_tmp/att.out" \
    || grep -q '^release-planning: ' "$st_tmp/att.out"; then
    st_bad="$st_bad $_ar_limb"
  fi
}

# st_attest_new <name>: a pushed repository on a side branch `rel` that holds one unpushed-to-main
# content commit, pushed as origin/rel.
st_attest_new() {
  st_copy attest "$1"
}

# st_wiring_run <exit> <release.sh args>: the copied release.sh of $st_repo, outside any CI publish
# context; its output goes to $st_tmp/wr.out. Another exit status appends to st_bad.
st_wiring_run() {
  _wr_want=$1
  shift
  _wr_s=0
  ( unset GITHUB_ACTIONS GITHUB_REF_NAME; sh "$st_repo/tools/release.sh" "$@" ) \
    > "$st_tmp/wr.out" 2>&1 < /dev/null || _wr_s=$?
  [ "$_wr_s" -eq "$_wr_want" ] || st_bad="$st_bad exit-$_wr_s"
}

# st_gate_repo: a synthetic repository holding copies of gate.sh and the helpers it calls, a toy
# controls runner and three toy steps. The toy probe step marks that a step started and runs
# .git/toy-mutate when present, to change the planning record while the gate is running.
st_gate_repo() {
  st_planning_new g-repo \
    && mkdir -p "$st_repo/tools/check/steps" "$st_repo/data/expected/gate-steps" \
    && cp "$here/gate.sh" "$st_repo/tools/" \
    && cp "$here/check/planning-state.sh" "$here/check/pass-line.sh" "$st_repo/tools/check/" \
    && printf 'echo controls=1/1\n' > "$st_repo/tools/check/run-controls.sh" \
    && printf '# writes build/\necho "-- c-faults pass faults=1"\n' > "$st_repo/tools/check/steps/c-faults.sh" \
    && printf '# writes build/\necho "-- c-tests pass tests=1"\n' > "$st_repo/tools/check/steps/c-tests.sh" \
    && printf ': > "$ROOT/.git/toy-started"\n[ ! -f "$ROOT/.git/toy-mutate" ] || sh "$ROOT/.git/toy-mutate"\necho "-- probe pass probe=1"\n' \
      > "$st_repo/tools/check/steps/probe.sh" \
    && printf 'c-faults\nc-tests\nprobe\n' > "$st_repo/data/expected/gate-steps/toy.ids" \
    && stgit add tools data && stgit commit -q -m gate > /dev/null 2>&1
}

# st_gate_run <exit>: the copied full gate; output in $st_tmp/gr.out. Another exit status appends to
# st_bad.
st_gate_run() {
  rm -f "$st_repo/.git/toy-started"
  _gr_s=0
  ( unset GITHUB_STEP_SUMMARY; sh "$st_repo/tools/gate.sh" ) > "$st_tmp/gr.out" 2>&1 < /dev/null || _gr_s=$?
  [ "$_gr_s" -eq "$1" ] || st_bad="$st_bad exit-$_gr_s"
}

# st_lane <name>: the first command of a planning case's subshell: its name and its own temp directory.
st_lane() {
  st_name=$1
  st_tmp="$st_tmp/$1"
  mkdir "$st_tmp"
}

# selftest: twenty-six cases on synthetic inputs; every temporary path is under one mktemp directory.
selftest() {
  st_root=${IVS_READINESS_ROOT:-$(cd "$(dirname "$self")/.." && pwd)} || exit 2
  st_tmp=$(mktemp -d "${TMPDIR:-/tmp}/release-readiness.XXXXXX") || exit 2
  trap 'rm -rf "$st_tmp"' EXIT
  trap 'exit 2' HUP INT TERM
  st_ok=0
  st_pin="$st_root/data/expected/hygiene-history-pinned.ids"
  # No user, system or template configuration is read by any case: every git call passes the identity
  # and signing options with -c, the environment names no global file and no repository has a template.
  GIT_CONFIG_GLOBAL=/dev/null
  GIT_CONFIG_NOSYSTEM=1
  export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM
  unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

  # ---- the planning cases ----------------------------------------------------------------------
  # Each runs in its own subshell and temp directory, started before the other cases and beside them, so
  # they cost about as much as the slowest one. Their results are replayed after the other cases, and a
  # case that printed no ok line fails.
  st_ps="$here/check/planning-state.sh"
  st_att=data/expected/planning-attestation.ids
  st_fx="$st_tmp/fx"
  mkdir "$st_fx" && st_fixtures || printf 'selftest fixtures FAIL: the shared planning fixtures\n'
  trap 'wait; exit 2' HUP INT TERM

  # planning-state-checked: a committed gitlink that equals the nested HEAD is checked, and a GIT_DIR
  # that names another repository (what a hook leaks) does not change the answer.
  (
  st_lane planning-state-checked
  st_s=1
  st_s2=1
  st_want=
  if st_planning_new ps-other; then
    st_other="$st_repo"
    if st_planning_new ps-checked; then
      st_want="gate-planning: checked commit=$(stplan rev-parse HEAD)"
      st_s=0
      sh "$st_ps" check --root "$st_repo" > "$st_tmp/ps1.out" 2>&1 < /dev/null || st_s=$?
      st_s2=0
      ( GIT_DIR="$st_other/.git"; export GIT_DIR; sh "$st_ps" check --root "$st_repo" ) \
        > "$st_tmp/ps2.out" 2>&1 < /dev/null || st_s2=$?
    fi
  fi
  if [ "$st_s" -eq 0 ] && [ "$(cat "$st_tmp/ps1.out")" = "$st_want" ] \
    && [ "$st_s2" -eq 0 ] && [ "$(cat "$st_tmp/ps2.out")" = "$st_want" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, with GIT_DIR exit %s\n' "$st_name" "$st_s" "$st_s2"
  fi
  ) > "$st_fx/planning-state-checked.result" 2>&1 &

  # planning-state-refusals: one limb per refusal, each on a fresh throwaway repository.
  (
  st_lane planning-state-refusals
  st_bad=

  if st_planning_new r-modified && printf 'more\n' >> "$st_repo/.planning/REQUIREMENTS.md"; then
    st_ps_refused modified gate-planning-dirty 'the planning tree'
  else st_bad="$st_bad modified-setup"; fi

  if st_planning_new r-untracked && printf 'new\n' > "$st_repo/.planning/new.txt"; then
    st_ps_refused untracked gate-planning-dirty 'the planning tree'
  else st_bad="$st_bad untracked-setup"; fi

  if st_planning_new r-excluded && printf 'new.txt\n' > "$st_tmp/r-excluded.list" \
    && stplan config core.excludesFile "$st_tmp/r-excluded.list" \
    && printf 'new\n' > "$st_repo/.planning/new.txt"; then
    st_ps_unseen excludes-file
    st_ps_refused excludes-file gate-planning-dirty 'the planning tree'
  else st_bad="$st_bad excludes-file-setup"; fi

  if st_planning_new r-staged && printf 'more\n' >> "$st_repo/.planning/PROJECT.md" \
    && stplan commit -q -a -m next > /dev/null 2>&1 \
    && stgit update-index --add --cacheinfo "160000,$(stplan rev-parse HEAD),.planning"; then
    st_ps_refused staged-pointer gate-planning-gitlink-skew pointer
  else st_bad="$st_bad staged-pointer-setup"; fi

  if st_planning_new r-skew && printf 'more\n' >> "$st_repo/.planning/PROJECT.md" \
    && stplan commit -q -a -m next > /dev/null 2>&1; then
    st_ps_refused skew gate-planning-gitlink-skew skew
  else st_bad="$st_bad skew-setup"; fi

  if st_repo_new r-unborn && mkdir "$st_repo/.planning" && stplan init -q --template= \
    && printf 'project\n' > "$st_repo/.planning/PROJECT.md" \
    && stplan add PROJECT.md && stplan commit -q -m seed > /dev/null 2>&1; then
    st_ps_refused unborn gate-planning-gitlink-skew unborn
  else st_bad="$st_bad unborn-setup"; fi

  if st_planning_new r-skip && stplan update-index --skip-worktree REQUIREMENTS.md \
    && printf 'more\n' >> "$st_repo/.planning/REQUIREMENTS.md"; then
    st_ps_unseen skip-worktree
    st_ps_refused skip-worktree gate-planning-dirty hidden-index-flag
  else st_bad="$st_bad skip-worktree-setup"; fi

  if st_planning_new r-assume && stplan update-index --assume-unchanged PROJECT.md \
    && printf 'more\n' >> "$st_repo/.planning/PROJECT.md"; then
    st_ps_unseen assume-unchanged
    st_ps_refused assume-unchanged gate-planning-dirty hidden-index-flag
  else st_bad="$st_bad assume-unchanged-setup"; fi

  # An ignore file committed in the nested repository hides a record file, and two files that are
  # ignored legitimately must not be refused.
  if st_planning_new r-ignored \
    && printf '*SECURITY.md\n.gsd-returns/\n/sessions\n' > "$st_repo/.planning/.gitignore" \
    && stplan add .gitignore && stplan commit -q -m ignore > /dev/null 2>&1 && st_planning_record \
    && mkdir -p "$st_repo/.planning/phases/01-a/.gsd-returns" \
    && printf 'x\n' > "$st_repo/.planning/phases/01-a/.gsd-returns/x.md" \
    && printf 's\n' > "$st_repo/.planning/sessions"; then
    st_ps_checked ignored-non-record
    if printf 'x\n' > "$st_repo/.planning/phases/01-a/01-SECURITY.md"; then
      st_ps_unseen ignored-gitignore
      st_ps_refused ignored-gitignore gate-planning-dirty ignored-record
      # A leaked pathspec variable must not turn the listing into literal names.
      GIT_LITERAL_PATHSPECS=1
      export GIT_LITERAL_PATHSPECS
      st_ps_refused literal-pathspecs gate-planning-dirty ignored-record
      unset GIT_LITERAL_PATHSPECS
    else st_bad="$st_bad ignored-gitignore-setup"; fi
  else st_bad="$st_bad ignored-gitignore-setup"; fi

  if st_planning_new r-info && stplan rm -q REQUIREMENTS.md && stplan commit -q -m drop > /dev/null 2>&1 \
    && st_planning_record && mkdir -p "$st_repo/.planning/.git/info" \
    && printf '/REQUIREMENTS.md\n' > "$st_repo/.planning/.git/info/exclude" \
    && printf 'requirements\n' > "$st_repo/.planning/REQUIREMENTS.md"; then
    st_ps_unseen ignored-info-exclude
    st_ps_refused ignored-info-exclude gate-planning-dirty ignored-record
  else st_bad="$st_bad ignored-info-exclude-setup"; fi

  if st_planning_new r-missing && rm -rf "$st_repo/.planning"; then
    st_ps_refused missing gate-planning-absent ''
  else st_bad="$st_bad missing-setup"; fi

  if st_planning_new r-empty && rm -rf "$st_repo/.planning" && mkdir "$st_repo/.planning"; then
    st_ps_refused empty gate-planning-absent ''
  else st_bad="$st_bad empty-setup"; fi

  if st_planning_new r-plain && rm -rf "$st_repo/.planning/.git"; then
    st_ps_refused plain-directory gate-planning-absent ''
  else st_bad="$st_bad plain-directory-setup"; fi

  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-state-refusals.result" 2>&1 &

  # planning-state-flip (GATE-04): a Pending row flipped to Complete only in the working tree is not
  # evidence; it counts once it is committed and the gitlink follows.
  (
  st_lane planning-state-flip
  st_bad=
  if st_planning_new r-flip \
    && printf '| X-01 | Phase 1 | Pending |\n' > "$st_repo/.planning/REQUIREMENTS.md" \
    && stplan commit -q -a -m pending > /dev/null 2>&1 && st_planning_record; then
    st_ps_checked pending
    printf '| X-01 | Phase 1 | Complete |\n' > "$st_repo/.planning/REQUIREMENTS.md"
    st_ps_refused working-tree gate-planning-dirty 'the planning tree'
    stplan commit -q -a -m complete > /dev/null 2>&1 || st_bad="$st_bad commit"
    st_ps_refused unbumped gate-planning-gitlink-skew skew
    st_planning_record || st_bad="$st_bad record"
    st_ps_checked bumped
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-state-flip.result" 2>&1 &

  # planning-state-optout: the opt-out relaxes dirty, skew and unborn, never absent, is refused under
  # CI, and gate.sh refuses it with --public and refuses any argument it does not know.
  (
  st_lane planning-state-optout
  st_bad=

  if st_planning_new o-clean; then
    st_ps_optout clean none
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    st_ps_optout dirty dirty
    # An inherited variable of the same name is not the flag.
    _so_s=0
    ( allow_uncommitted=1 ALLOW_UNCOMMITTED=1; export allow_uncommitted ALLOW_UNCOMMITTED
      sh "$st_ps" check --root "$st_repo" ) > "$st_tmp/ps.out" 2>&1 < /dev/null || _so_s=$?
    [ "$_so_s" -eq 1 ] && grep -q '^-- FAIL gate-planning-dirty: ' "$st_tmp/ps.out" \
      || st_bad="$st_bad inherited-variable"
    for st_var in CI GITHUB_ACTIONS; do
      _so_s=0
      ( unset CI GITHUB_ACTIONS; eval "$st_var=1; export $st_var"
        sh "$st_ps" check --root "$st_repo" --allow-uncommitted ) \
        > "$st_tmp/ps.out" 2>&1 < /dev/null || _so_s=$?
      [ "$_so_s" -eq 1 ] && grep -q '^-- FAIL gate-planning-optout-refused: ' "$st_tmp/ps.out" \
        && ! grep -q '^gate-planning: ' "$st_tmp/ps.out" || st_bad="$st_bad refused-under-$st_var"
    done
    stplan commit -q -a -m next > /dev/null 2>&1 || st_bad="$st_bad commit"
    st_ps_optout skew skew
    stgit update-index --add --cacheinfo "160000,$(stplan rev-parse HEAD),.planning" \
      || st_bad="$st_bad stage"
    st_ps_optout pointer pointer
  else st_bad="$st_bad clean-setup"; fi

  if st_repo_new o-unborn && mkdir "$st_repo/.planning" && stplan init -q --template= \
    && printf 'project\n' > "$st_repo/.planning/PROJECT.md" \
    && stplan add PROJECT.md && stplan commit -q -m seed > /dev/null 2>&1; then
    st_ps_optout unborn unborn
  else st_bad="$st_bad unborn-setup"; fi

  if st_planning_new o-empty && rm -rf "$st_repo/.planning" && mkdir "$st_repo/.planning"; then
    _so_s=0
    ( unset CI GITHUB_ACTIONS; sh "$st_ps" check --root "$st_repo" --allow-uncommitted ) \
      > "$st_tmp/ps.out" 2>&1 < /dev/null || _so_s=$?
    [ "$_so_s" -eq 1 ] && grep -q '^-- FAIL gate-planning-absent: ' "$st_tmp/ps.out" \
      && ! grep -q '^gate-planning: ' "$st_tmp/ps.out" || st_bad="$st_bad empty"
  else st_bad="$st_bad empty-setup"; fi

  # A directory that is no repository of its own is absent, also while the pointer is off.
  if st_planning_new o-plain && rm -rf "$st_repo/.planning/.git" \
    && stgit update-index --force-remove .planning; then
    _so_s=0
    ( unset CI GITHUB_ACTIONS; sh "$st_ps" check --root "$st_repo" --allow-uncommitted ) \
      > "$st_tmp/ps.out" 2>&1 < /dev/null || _so_s=$?
    [ "$_so_s" -eq 1 ] && grep -q '^-- FAIL gate-planning-absent: ' "$st_tmp/ps.out" \
      && ! grep -q '^gate-planning: ' "$st_tmp/ps.out" || st_bad="$st_bad plain-directory"
  else st_bad="$st_bad plain-directory-setup"; fi

  # A compiler that does not exist: a broken argument parse then stops at the compiler check
  # (exit 1) and never starts a nested gate.
  _so_s=0
  CC=ivs-no-such-cc sh "$st_root/tools/gate.sh" --public --allow-uncommitted-planning \
    > "$st_tmp/gate-both.out" 2>&1 < /dev/null || _so_s=$?
  [ "$_so_s" -eq 2 ] || st_bad="$st_bad gate-public-optout"
  _so_s=0
  CC=ivs-no-such-cc sh "$st_root/tools/gate.sh" --bogus \
    > "$st_tmp/gate-bogus.out" 2>&1 < /dev/null || _so_s=$?
  [ "$_so_s" -eq 2 ] || st_bad="$st_bad gate-unknown-argument"

  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-state-optout.result" 2>&1 &

  # planning-release-unpushed: release mode accepts a planning commit that is on the planning
  # origin/main and refuses one that is not, and an origin that cannot be read. The plain check passes
  # in both refused states, so it did not fetch.
  (
  st_lane planning-release-unpushed
  st_bad=
  if st_copy origins u-repo; then
    _ru_s=0
    sh "$st_ps" check --release --root "$st_repo" > "$st_tmp/ru.out" 2>&1 < /dev/null || _ru_s=$?
    [ "$_ru_s" -eq 0 ] \
      && [ "$(cat "$st_tmp/ru.out")" = "gate-planning: checked commit=$(stplan rev-parse HEAD)" ] \
      || st_bad="$st_bad pushed"
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    stplan commit -q -a -m next > /dev/null 2>&1 && st_planning_record || st_bad="$st_bad commit"
    st_att_refused unpushed release-planning-unpushed check --release
    st_ps_checked offline-unpushed
    stplan remote set-url origin "$st_tmp/no-such-origin.git" || st_bad="$st_bad set-url"
    st_att_refused unreadable release-planning-main-unreadable check --release
    st_ps_checked offline-unreadable
    _ru_s=0
    ( unset CI GITHUB_ACTIONS; sh "$st_ps" check --release --allow-uncommitted --root "$st_repo" ) \
      > "$st_tmp/ru.out" 2>&1 < /dev/null || _ru_s=$?
    [ "$_ru_s" -eq 2 ] || st_bad="$st_bad release-with-optout"
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-release-unpushed.result" 2>&1 &

  # planning-attest-merge: attest, commit the file alone, merge with a merge commit; the merge commit
  # verifies.
  (
  st_lane planning-attest-merge
  st_bad=
  if st_attest_new m-repo; then
    st_p=$(stplan rev-parse HEAD)
    st_o=$(stgit rev-parse HEAD)
    # The upload-pack of each origin records what the fetching side allows: no terminal prompt.
    printf 'printf "%%s\\n" "${GIT_TERMINAL_PROMPT-unset}" >> "%s"\nexec git upload-pack "$@"\n' "$st_tmp/prompts" \
      > "$st_tmp/upload-pack.sh"
    stplan config remote.origin.uploadpack "sh '$st_tmp/upload-pack.sh'" \
      && stgit config remote.origin.uploadpack "sh '$st_tmp/upload-pack.sh'" || st_bad="$st_bad upload-pack"
    _am_s=0
    ( unset GIT_TERMINAL_PROMPT; sh "$st_ps" attest --root "$st_repo" ) > "$st_tmp/am.out" 2>&1 < /dev/null \
      || _am_s=$?
    [ "$(tr '\n' ' ' < "$st_tmp/prompts")" = '0 0 ' ] || st_bad="$st_bad prompt"
    [ "$_am_s" -eq 0 ] \
      && grep -q -x -F "release-planning: wrote $st_att commit=$st_p outer=$st_o" "$st_tmp/am.out" \
      && [ "$(cat "$st_repo/$st_att")" = "planning=checked commit=$st_p outer=$st_o" ] \
      || st_bad="$st_bad attest"
    [ "$(stgit rev-parse HEAD)" = "$st_o" ] || st_bad="$st_bad attest-committed"
    st_att_commit \
      && stgit checkout -q "$st_base" > /dev/null 2>&1 \
      && stgit merge -q --no-ff -m merge rel > /dev/null 2>&1 || st_bad="$st_bad merge"
    stgit rev-parse -q --verify 'HEAD^2' > /dev/null || st_bad="$st_bad no-merge-commit"
    _am_s=0
    sh "$st_ps" verify "$(stgit rev-parse HEAD)" --root "$st_repo" > "$st_tmp/am.out" 2>&1 < /dev/null \
      || _am_s=$?
    [ "$_am_s" -eq 0 ] \
      && [ "$(cat "$st_tmp/am.out")" = "release-planning: attested commit=$st_p outer=$st_o" ] \
      || st_bad="$st_bad verify-merge"
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-attest-merge.result" 2>&1 &

  # planning-attest-refusals: the refusals of attest and of verify, each by token. The squash limb has
  # a tree equal to the attested one, so only the ancestor test can refuse it.
  (
  st_lane planning-attest-refusals
  st_bad=

  if st_attest_new a-dirty && printf 'new\n' > "$st_repo/new.txt"; then
    st_att_refused attest-dirty release-planning-dirty attest
    [ ! -e "$st_repo/$st_att" ] || st_bad="$st_bad attest-dirty-wrote"
  else st_bad="$st_bad attest-dirty-setup"; fi

  if st_attest_new a-unpushed && stgit commit -q --allow-empty -m local > /dev/null 2>&1; then
    st_att_refused attest-unpushed release-planning-unpushed attest
    [ ! -e "$st_repo/$st_att" ] || st_bad="$st_bad attest-unpushed-wrote"
  else st_bad="$st_bad attest-unpushed-setup"; fi

  # The branch is gone on origin and the local tracking ref of it is stale.
  if st_attest_new a-gone && git -C "$st_repo/.git/st-origin.git" update-ref -d refs/heads/rel; then
    st_att_refused attest-gone-branch release-planning-unpushed attest
    [ ! -e "$st_repo/$st_att" ] || st_bad="$st_bad attest-gone-branch-wrote"
  else st_bad="$st_bad attest-gone-branch-setup"; fi

  if st_attest_new a-absent && mkdir -p "$st_repo/data/expected"; then
    st_att_refused no-file release-planning-absent verify HEAD
    st_line="planning=checked commit=$(stplan rev-parse HEAD) outer=$(stgit rev-parse HEAD)"
    printf 'planning=checked commit=abc outer=def\n' > "$st_repo/$st_att"
    st_att_commit || st_bad="$st_bad malformed-commit"
    st_att_refused malformed release-planning-absent verify HEAD
    printf '%s\n%s\n' "$st_line" "$st_line" > "$st_repo/$st_att"
    st_att_commit || st_bad="$st_bad two-lines-commit"
    st_att_refused two-lines release-planning-absent verify HEAD
  else st_bad="$st_bad absent-setup"; fi

  if st_copy attested a-later; then
    st_good=$(stgit rev-parse HEAD)
    sh "$st_ps" verify "$st_good" --root "$st_repo" > /dev/null 2>&1 < /dev/null \
      || st_bad="$st_bad later-control"
    printf 'more\n' >> "$st_repo/content.txt"
    stgit commit -q -a -m later > /dev/null 2>&1 || st_bad="$st_bad later-file-commit"
    st_att_refused later-file release-planning-stale verify HEAD
    stgit reset -q --hard "$st_good" || st_bad="$st_bad later-reset"
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    stplan commit -q -a -m next > /dev/null 2>&1 && st_planning_record || st_bad="$st_bad later-gitlink-commit"
    st_att_refused later-gitlink release-planning-mismatch verify HEAD
  else st_bad="$st_bad later-setup"; fi

  if st_copy attested a-squash \
    && stgit checkout -q "$st_base" > /dev/null 2>&1 \
    && stgit merge -q --squash rel > /dev/null 2>&1 \
    && stgit commit -q -m squash > /dev/null 2>&1; then
    st_att_refused squash release-planning-stale verify HEAD
  else st_bad="$st_bad squash-setup"; fi

  if st_copy attested a-rebase \
    && stgit checkout -q "$st_base" > /dev/null 2>&1 \
    && stgit commit -q --allow-empty -m moved > /dev/null 2>&1 \
    && stgit checkout -q rel > /dev/null 2>&1 \
    && stgit rebase -q "$st_base" > /dev/null 2>&1; then
    st_att_refused rebase release-planning-stale verify HEAD
  else st_bad="$st_bad rebase-setup"; fi

  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-attest-refusals.result" 2>&1 &

  # planning-release-wiring: copies of release.sh and its two helpers in a synthetic repository, run
  # with --no-gate. The planning record is checked anyway, the public path is not taken, and --release
  # refuses without an attestation. --no-planning skips only the record check (proven on a clean, dirty
  # and absent record) and is refused with --publish and --release.
  (
  st_lane planning-release-wiring
  st_bad=
  if st_planning_new w-repo \
    && mkdir -p "$st_repo/tools/check" "$st_repo/core/include/ivs" \
    && cp "$here/release.sh" "$here/release-provenance.sh" "$st_repo/tools/" \
    && cp "$here/check/planning-state.sh" "$st_repo/tools/check/" \
    && printf '#define IVS_API_VERSION_MAJOR 1u\n#define IVS_API_VERSION_MINOR 2u\n#define IVS_API_VERSION_PATCH 3u\n' \
      > "$st_repo/core/include/ivs/ivs.h" \
    && stgit add tools core && stgit commit -q -m tools > /dev/null 2>&1; then
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    st_wiring_run 2 --no-gate
    grep -q '^-- FAIL gate-planning-dirty: ' "$st_tmp/wr.out" \
      && ! grep -q -F 'gate-mode public' "$st_tmp/wr.out" || st_bad="$st_bad dirty"
    stplan checkout -q -- PROJECT.md || st_bad="$st_bad restore"
    mv "$st_repo/.planning" "$st_tmp/w-planning" && mkdir "$st_repo/.planning" || st_bad="$st_bad empty-setup"
    st_wiring_run 2 --no-gate
    grep -q '^-- FAIL gate-planning-absent: ' "$st_tmp/wr.out" \
      && ! grep -q -F 'gate-mode public' "$st_tmp/wr.out" || st_bad="$st_bad empty"
    rmdir "$st_repo/.planning" && mv "$st_tmp/w-planning" "$st_repo/.planning" \
      || st_bad="$st_bad empty-restore"
    # The clean record passes the check; the run then stops for the missing build.
    st_wiring_run 2 --no-gate
    grep -q -x -F "gate-planning: checked commit=$(stplan rev-parse HEAD)" "$st_tmp/wr.out" \
      && grep -q -F 'release: refused: build/release does not exist' "$st_tmp/wr.out" \
      || st_bad="$st_bad clean"
    # --no-planning skips ONLY the planning-record check (the maintenance lane's hosted dry run): the
    # run reaches the same build refusal and prints no gate-planning line, for a clean, a dirty and an
    # absent record. The record is restored after each planted state.
    st_wiring_run 2 --no-gate --no-planning
    grep -q -F 'release: refused: build/release does not exist' "$st_tmp/wr.out" \
      && ! grep -q 'gate-planning' "$st_tmp/wr.out" || st_bad="$st_bad noplanning-clean"
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    st_wiring_run 2 --no-gate --no-planning
    grep -q -F 'release: refused: build/release does not exist' "$st_tmp/wr.out" \
      && ! grep -q 'gate-planning' "$st_tmp/wr.out" || st_bad="$st_bad noplanning-dirty"
    stplan checkout -q -- PROJECT.md || st_bad="$st_bad restore"
    mv "$st_repo/.planning" "$st_tmp/w-planning-np" && mkdir "$st_repo/.planning" \
      || st_bad="$st_bad empty-setup-np"
    st_wiring_run 2 --no-gate --no-planning
    grep -q -F 'release: refused: build/release does not exist' "$st_tmp/wr.out" \
      && ! grep -q 'gate-planning' "$st_tmp/wr.out" || st_bad="$st_bad noplanning-absent"
    rmdir "$st_repo/.planning" && mv "$st_tmp/w-planning-np" "$st_repo/.planning" \
      || st_bad="$st_bad empty-restore-np"
    # The skip is refused with the two modes that must keep the full planning check: --publish before
    # the gh lookup and --release before any provenance work.
    _wr_s=0
    ( GITHUB_ACTIONS=true; export GITHUB_ACTIONS; unset GITHUB_REF_NAME; \
      sh "$st_repo/tools/release.sh" --publish --no-planning ) > "$st_tmp/wr.out" 2>&1 < /dev/null \
      || _wr_s=$?
    [ "$_wr_s" -eq 2 ] \
      && grep -q -F -- '--no-planning cannot be combined with --publish' "$st_tmp/wr.out" \
      || st_bad="$st_bad noplanning-publish"
    _wr_s=0
    ( unset GITHUB_ACTIONS GITHUB_REF_NAME; \
      sh "$st_repo/tools/release.sh" --release --no-planning ) > "$st_tmp/wr.out" 2>&1 < /dev/null \
      || _wr_s=$?
    [ "$_wr_s" -eq 2 ] \
      && grep -q -F -- '--no-planning cannot be combined with --release' "$st_tmp/wr.out" \
      && ! grep -q 'provenance=' "$st_tmp/wr.out" || st_bad="$st_bad noplanning-release"
    st_planning_origins || st_bad="$st_bad origins"
    # A leaked GIT_DIR must not change which repository release.sh reads.
    st_repo_new w-other || st_bad="$st_bad other-setup"
    st_other="$st_repo"
    st_repo="$st_tmp/w-repo"
    GIT_DIR="$st_other/.git"
    export GIT_DIR
    st_wiring_run 2 --release --no-gate
    unset GIT_DIR
    grep -q -x -F 'release: provenance=ancestor-of-main' "$st_tmp/wr.out" \
      && grep -q '^-- FAIL release-planning-absent: ' "$st_tmp/wr.out" || st_bad="$st_bad release"
    # A planning commit that is not on the planning origin/main: release mode, not the plain check.
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    stplan commit -q -a -m local > /dev/null 2>&1 && st_planning_record \
      && stgit push -q origin HEAD:refs/heads/main > /dev/null 2>&1 || st_bad="$st_bad local-setup"
    st_wiring_run 2 --release --no-gate
    grep -q '^-- FAIL release-planning-unpushed: ' "$st_tmp/wr.out" || st_bad="$st_bad release-mode"
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-release-wiring.result" 2>&1 &

  # planning-readiness-release: --release refuses without the attestation; with it, and after a later
  # commit moved only the gitlink, the tag of the header version is what is verified. A tag off the
  # history of HEAD, or any other commit after the tag, makes HEAD the judged commit.
  (
  st_lane planning-readiness-release
  st_bad=
  if st_planning_new q-repo \
    && mkdir -p "$st_repo/core/include/ivs" \
    && printf '#define IVS_API_VERSION_MAJOR 1u\n#define IVS_API_VERSION_MINOR 2u\n#define IVS_API_VERSION_PATCH 3u\n' \
      > "$st_repo/core/include/ivs/ivs.h" \
    && stgit add core && stgit commit -q -m header > /dev/null 2>&1 \
    && st_planning_origins; then
    _qr_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --release > "$st_tmp/qr.out" 2>&1 < /dev/null || _qr_s=$?
    [ "$_qr_s" -eq 2 ] && grep -q -x -F 'release-planning: ref=HEAD' "$st_tmp/qr.out" \
      && grep -q '^-- FAIL release-planning-absent: ' "$st_tmp/qr.out" \
      && ! grep -q '^# Release readiness' "$st_tmp/qr.out" || st_bad="$st_bad unattested"
    st_p=$(stplan rev-parse HEAD)
    sh "$st_ps" attest --root "$st_repo" > /dev/null 2>&1 < /dev/null && st_att_commit \
      && stgit tag v1.2.3 || st_bad="$st_bad attest"
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    stplan commit -q -a -m close > /dev/null 2>&1 && st_planning_record && st_planning_push \
      || st_bad="$st_bad later"
    # A leaked GIT_DIR must not move the tag lookup to another repository.
    st_q="$st_repo"
    st_repo_new q-other || st_bad="$st_bad other-setup"
    ( GIT_DIR="$st_repo/.git"; export GIT_DIR; IVS_READINESS_ROOT="$st_q" sh "$self" --release ) \
      > "$st_tmp/qr.out" 2>&1 < /dev/null || :
    st_repo="$st_q"
    grep -q -x -F 'release-planning: ref=v1.2.3' "$st_tmp/qr.out" \
      && grep -q "^release-planning: attested commit=$st_p outer=" "$st_tmp/qr.out" \
      || st_bad="$st_bad tag"
    # A tag that is no ancestor of HEAD, with the very tree of HEAD but for the gitlink, is not used.
    st_tagged=$(stgit rev-parse 'refs/tags/v1.2.3^{commit}')
    st_orphan=$(stgit commit-tree -m orphan "$st_tagged^{tree}") && stgit tag -f v1.2.3 "$st_orphan" > /dev/null 2>&1 \
      || st_bad="$st_bad orphan-setup"
    _qr_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --release > "$st_tmp/qr.out" 2>&1 < /dev/null || _qr_s=$?
    [ "$_qr_s" -eq 2 ] && grep -q -x -F 'release-planning: ref=HEAD' "$st_tmp/qr.out" \
      || st_bad="$st_bad tag-off-history"
    # The tag back in place, then a commit of anything but the gitlink: HEAD is judged and refused.
    stgit tag -f v1.2.3 "$st_tagged" > /dev/null 2>&1 \
      && printf 'unattested\n' > "$st_repo/unattested.txt" && stgit add unattested.txt \
      && stgit commit -q -m unattested > /dev/null 2>&1 || st_bad="$st_bad unattested-setup"
    _qr_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --release > "$st_tmp/qr.out" 2>&1 < /dev/null || _qr_s=$?
    [ "$_qr_s" -eq 2 ] && grep -q -x -F 'release-planning: ref=HEAD' "$st_tmp/qr.out" \
      && grep -q '^-- FAIL release-planning-' "$st_tmp/qr.out" \
      && ! grep -q '^# Release readiness' "$st_tmp/qr.out" || st_bad="$st_bad past-tag"
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-readiness-release.result" 2>&1 &

  # planning-gate-binding: copies of gate.sh in a synthetic repository. A dirty record is refused before
  # any step starts; a change made while the steps run is caught before the summary.
  (
  st_lane planning-gate-binding
  st_bad=
  if st_gate_repo; then
    st_gate_run 0
    grep -q -x -F "gate-planning: checked commit=$(stplan rev-parse HEAD)" "$st_tmp/gr.out" \
      && grep -q '^gate: PASS steps=3/3 controls=1/1 ' "$st_tmp/gr.out" || st_bad="$st_bad clean"
    printf 'more\n' >> "$st_repo/.planning/PROJECT.md"
    st_gate_run 1
    grep -q '^-- FAIL gate-planning-dirty: ' "$st_tmp/gr.out" \
      && [ ! -e "$st_repo/.git/toy-started" ] || st_bad="$st_bad first-check"
    stplan checkout -q -- PROJECT.md || st_bad="$st_bad restore"
    printf 'printf "more\\n" >> "$ROOT/.planning/PROJECT.md"\n' > "$st_repo/.git/toy-mutate"
    st_gate_run 1
    grep -q '^-- FAIL gate-planning-dirty: ' "$st_tmp/gr.out" \
      && [ -e "$st_repo/.git/toy-started" ] || st_bad="$st_bad last-check"
    stplan checkout -q -- PROJECT.md || st_bad="$st_bad restore-2"
    # The record moves to another committed, clean state during the run.
    cat > "$st_repo/.git/toy-mutate" <<'MUTATE'
p="$ROOT/.planning"
printf 'more\n' >> "$p/PROJECT.md"
git -C "$p" -c user.name=ctl -c user.email=noreply@github.com -c commit.gpgsign=false commit -q -a -m moved
git -C "$ROOT" update-index --cacheinfo "160000,$(git -C "$p" rev-parse HEAD),.planning"
git -C "$ROOT" -c user.name=ctl -c user.email=noreply@github.com -c commit.gpgsign=false commit -q -m moved
MUTATE
    st_gate_run 1
    grep -q '^-- FAIL gate-planning-gitlink-skew: the checked commit moved during the run' "$st_tmp/gr.out" \
      || st_bad="$st_bad moved"
  else st_bad="$st_bad setup"; fi
  if [ -z "$st_bad" ]; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL:%s\n' "$st_name" "$st_bad"
  fi
  ) > "$st_fx/planning-gate-binding.result" 2>&1 &

  # claim-measured-hardware: the table generator refuses a claim at tier measured-hardware.
  st_name=claim-measured-hardware
  printf '{"claims":[{"id":"CL-0001","tier":"measured-hardware","standing":"provisional","artifact":"data/x"}]}\n' \
    > "$st_tmp/claims.json"
  st_s=0
  cmake -DROOT="$st_root" -DCLAIMS="$st_tmp/claims.json" -P "$st_root/tools/check/claims-table.cmake" \
    > "$st_tmp/c1.out" 2> "$st_tmp/c1.err" || st_s=$?
  if [ "$st_s" -ne 0 ] && grep -q -x -F 'release-claims-measured-hardware: CL-0001' "$st_tmp/c1.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, no refusal line\n' "$st_name" "$st_s"
  fi

  # The pinned pairs as hygiene --history would print them.
  awk '/^#/ { next } NF == 2 { printf "-- FAIL %s: %s\n", $1, $2 }' "$st_pin" > "$st_tmp/pinned.find" 2> /dev/null

  # history-new-finding: the pinned pairs plus one more must fail with NEW FINDING.
  st_name=history-new-finding
  { cat "$st_tmp/pinned.find"; printf -- '-- FAIL hygiene-history-home-path: 0123456789\n'; } > "$st_tmp/new.find"
  st_s=0
  history_compare "$st_tmp/new.find" "$st_pin" > "$st_tmp/c2.out" 2>&1 || st_s=$?
  if [ -s "$st_tmp/pinned.find" ] && [ "$st_s" -eq 1 ] \
    && grep -q -x -F 'NEW FINDING: hygiene-history-home-path 0123456789' "$st_tmp/c2.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, no NEW FINDING line\n' "$st_name" "$st_s"
  fi

  # history-pinned-ok: exactly the pinned pairs exit 0, carry the disposition wording and no success verdict.
  st_name=history-pinned-ok
  st_s=0
  history_compare "$st_tmp/pinned.find" "$st_pin" > "$st_tmp/c3.out" 2>&1 || st_s=$?
  st_n=$(grep -c '^FAIL (accepted by recorded disposition, D-33): ' "$st_tmp/c3.out")
  st_want=$(grep -c . "$st_tmp/pinned.find")
  if [ -s "$st_tmp/pinned.find" ] && [ "$st_s" -eq 0 ] && [ "$st_n" -eq "$st_want" ] \
    && ! grep -q -i -e 'NEW FINDING' -e 'pass' "$st_tmp/c3.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, %s of %s lines carry the disposition\n' "$st_name" "$st_s" "$st_n" "$st_want"
  fi

  # dirty-tree-refused: in a throwaway repository with one tracked file modified, local mode exits 2.
  # No user, system or template configuration is read: every git call passes the identity and signing
  # options with -c, the environment names no global file and the repository has no hook template.
  st_name=dirty-tree-refused
  st_s=1
  if st_repo_new repo \
    && printf 'one\n' > "$st_repo/a" && stgit add a \
    && stgit commit -q -m seed > /dev/null 2>&1 \
    && printf 'two\n' > "$st_repo/a"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" > "$st_tmp/c4.out" 2> "$st_tmp/c4.err" < /dev/null || st_s=$?
  fi
  if [ "$st_s" -eq 2 ] && ! grep -q '^## ' "$st_tmp/c4.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s\n' "$st_name" "$st_s"
  fi

  # ---- the history RANGE cases (W28, plan 30-02, EV-11) ---------------------------------------
  # The planted shape is ASSEMBLED at run time from a format string and a word, so this script, the plan
  # and every commit message carry the two halves and never the concatenated path: the string exists
  # only inside $st_tmp, which the trap above removes (T-30-10).

  # history-scan-new: W28's first half. A commit carrying the planted shape AFTER the baseline is new.
  st_name=history-scan-new
  st_s=1
  if st_repo_new hs-new \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=%s\n' "$st_c1" > "$st_repo/data/expected/hygiene-history-pinned.ids" \
    && printf '%s/%s/x\n' "/Users" "planted" > "$st_repo/planted.txt" \
    && stgit add planted.txt > /dev/null 2>&1 \
    && stgit commit -q -m two > /dev/null 2>&1 \
    && st_c2=$(stgit rev-parse HEAD); then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-new.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_want="history-scan=incremental baseline=$(printf '%s' "$st_c1" | cut -c1-10) scanned=1 new=1"
  if [ "$st_s" -eq 1 ] && grep -q -x -F "$st_want" "$st_tmp/hs-new.out" 2> /dev/null \
    && grep -q -x -F "NEW FINDING: hygiene-history-home-path $(printf '%s' "$st_c2" | cut -c1-10)" \
      "$st_tmp/hs-new.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, the planted finding was not reported as new\n' "$st_name" "$st_s"
  fi

  # history-scan-baseline-clean: W28's second half. The baseline's OWN findings are not new: the shape is
  # in the baseline commit, and the next commit REMOVES the file, so no tree in the range carries it. (A
  # scan reads each commit's TREE, so an empty commit would inherit the shape - the file must go.)
  st_name=history-scan-baseline-clean
  st_s=1
  if st_repo_new hs-clean \
    && mkdir -p "$st_repo/data/expected" \
    && printf '%s/%s/x\n' "/Users" "planted" > "$st_repo/planted.txt" \
    && stgit add planted.txt > /dev/null 2>&1 \
    && stgit commit -q -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && stgit rm -q planted.txt > /dev/null 2>&1 \
    && stgit commit -q -m two > /dev/null 2>&1 \
    && stgit commit -q --allow-empty -m three > /dev/null 2>&1; then
    printf 'scanned-through=%s\n' "$st_c1" > "$st_repo/data/expected/hygiene-history-pinned.ids"
    printf 'hygiene-history-home-path %s\n' "$(printf '%s' "$st_c1" | cut -c1-10)" \
      >> "$st_repo/data/expected/hygiene-history-pinned.ids"
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-clean.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_want="history-scan=incremental baseline=$(printf '%s' "$st_c1" | cut -c1-10) scanned=2 new=0"
  if [ "$st_s" -eq 0 ] && grep -q -x -F "$st_want" "$st_tmp/hs-clean.out" 2> /dev/null \
    && ! grep -q -F 'NEW FINDING' "$st_tmp/hs-clean.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, the own finding of the baseline read as new\n' "$st_name" "$st_s"
  fi

  # history-scan-empty-range: a baseline equal to HEAD is NOT agreement (W23, the 29-03 defect):
  # the not-asserted shape is printed and no findings line at all.
  st_name=history-scan-empty-range
  st_s=1
  if st_repo_new hs-empty \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=%s\n' "$st_c1" > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-empty.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_want="history-scan=empty baseline=$(printf '%s' "$st_c1" | cut -c1-10) scanned=0 new=not-asserted (the pin is at HEAD; nothing to scan)"
  if [ "$st_s" -eq 0 ] && grep -q -x -F "$st_want" "$st_tmp/hs-empty.out" 2> /dev/null \
    && ! grep -q '^history findings:' "$st_tmp/hs-empty.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, an empty range was not reported as not-asserted\n' "$st_name" "$st_s"
  fi

  # history-scan-pin-blank: a blank baseline is refused BY NAME before any scan runs.
  st_name=history-scan-pin-blank
  st_s=1
  if st_repo_new hs-blank \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=\n' > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-blank.out" 2>&1 < /dev/null || st_s=$?
  fi
  if [ "$st_s" -eq 1 ] \
    && grep -q -x -F 'history-scan-refused: scanned-through (blank)' "$st_tmp/hs-blank.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, a blank baseline was not refused by name\n' "$st_name" "$st_s"
  fi

  # history-scan-since-unresolvable: a well-formed sha that is no commit is refused by name, so a
  # HEAD..HEAD-shaped range cannot resolve to scanned=0 new=0.
  st_name=history-scan-since-unresolvable
  st_s=1
  if st_repo_new hs-nocommit \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=%s\n' "0000000000000000000000000000000000000000" \
      > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-nocommit.out" 2>&1 < /dev/null || st_s=$?
  fi
  if [ "$st_s" -eq 1 ] \
    && grep -q -x -F 'history-scan-refused: since (0000000000) (unresolvable)' \
      "$st_tmp/hs-nocommit.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, an unresolvable baseline was not refused by name\n' "$st_name" "$st_s"
  fi

  # history-scan-since-not-ancestor: the NEAR MISS. A sha on an orphan branch resolves (a bare
  # `git cat-file -e` would pass it) and is still not an ancestor, so <sha>..HEAD would not mean
  # "everything after the baseline".
  st_name=history-scan-since-not-ancestor
  st_s=1
  if st_repo_new hs-orphan \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_b0=$(stgit rev-parse --abbrev-ref HEAD) \
    && stgit checkout -q --orphan side > /dev/null 2>&1 \
    && stgit commit -q --allow-empty -m side > /dev/null 2>&1 \
    && st_s1=$(stgit rev-parse HEAD) \
    && stgit checkout -q "$st_b0" > /dev/null 2>&1 \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=%s\n' "$st_s1" > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-orphan.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_want="history-scan-refused: since ($(printf '%s' "$st_s1" | cut -c1-10)) (not an ancestor of HEAD)"
  if [ "$st_s" -eq 1 ] && grep -q -x -F "$st_want" "$st_tmp/hs-orphan.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, a non-ancestor baseline was not refused by name\n' "$st_name" "$st_s"
  fi

  # history-scan-range-only: the case that would have caught CR-01 (30-REVIEW). An identity finding and a
  # binary-name finding are planted on a SIDE BRANCH that no commit of the range reaches, so a limb that
  # scopes only its three per-commit rules to <baseline>..HEAD and keeps `git log --all` for the identity
  # and binary-name rules reports another ref's leak as the range's. The range here is CLEAN, so the run
  # must print new=0 and exit 0. `gsd@local` is the shape the real tree's leak had and matches no
  # tree-scan rule (the email rule needs a dotted domain), so this file can carry it literally.
  st_name=history-scan-range-only
  st_s=1
  if st_repo_new hs-side \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && st_b0=$(stgit rev-parse --abbrev-ref HEAD) \
    && stgit checkout -q -b side > /dev/null 2>&1 \
    && : > "$st_repo/.env" \
    && stgit add .env > /dev/null 2>&1 \
    && git -C "$st_repo" -c user.name=ctl -c user.email=gsd@local -c commit.gpgsign=false \
         commit -q -m side > /dev/null 2>&1 \
    && stgit checkout -q "$st_b0" > /dev/null 2>&1 \
    && stgit commit -q --allow-empty -m two > /dev/null 2>&1 \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'scanned-through=%s\n' "$st_c1" > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-side.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_want="history-scan=incremental baseline=$(printf '%s' "$st_c1" | cut -c1-10) scanned=1 new=0"
  if [ "$st_s" -eq 0 ] && grep -q -x -F "$st_want" "$st_tmp/hs-side.out" 2> /dev/null \
    && ! grep -q -F 'NEW FINDING' "$st_tmp/hs-side.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, a finding outside the range was reported as the range\n' \
      "$st_name" "$st_s"
  fi

  # history-scan-stale-pair: the full scan refuses a pinned pair it cannot reconcile, by name, in BOTH
  # directions and for the credential class. Limb one: a pinned pair whose object does not resolve is
  # `(unresolvable)`. Limb two: a pinned pair the scan DID produce, whose token is `hygiene-history-secret`,
  # is `(credential-class, never accepted)` - the planted leak is refused, not accepted. Limb three: the
  # same for a MESSAGE secret (`hygiene-message-secret`). The secret is assembled at run time from a
  # format string and pieces, so this source, the plan and every commit message carry the halves and never
  # the concatenated token (T-30-10); it exists only inside $st_tmp.
  st_name=history-scan-stale-pair
  st_s=1
  if st_repo_new hs-stale \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'hygiene-history-home-path 0123456789\nscanned-through=%s\n' "$st_c1" \
      > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history --allow-dirty \
      > "$st_tmp/hs-stale.out" 2>&1 < /dev/null || st_s=$?
  fi
  st_secret=$(printf '%s%s_%s' gh p abcdefghijklmnopqrstuvwxyz0123456789)
  st_short_tree=
  st_s2=1
  if st_repo_new hs-secret-tree \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && printf '%s\n' "$st_secret" > "$st_repo/token.txt" \
    && stgit add token.txt > /dev/null 2>&1 \
    && stgit commit -q -m two > /dev/null 2>&1 \
    && st_short_tree=$(printf '%s' "$(stgit rev-parse HEAD)" | cut -c1-10) \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'hygiene-history-secret %s\nscanned-through=%s\n' "$st_short_tree" "$st_c1" \
      > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s2=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history --allow-dirty \
      > "$st_tmp/hs-stale-tree.out" 2>&1 < /dev/null || st_s2=$?
  fi
  st_short_msg=
  st_s3=1
  if st_repo_new hs-secret-msg \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && st_c1=$(stgit rev-parse HEAD) \
    && stgit commit -q --allow-empty -m "$st_secret" > /dev/null 2>&1 \
    && st_short_msg=$(printf '%s' "$(stgit rev-parse HEAD)" | cut -c1-10) \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'hygiene-message-secret %s\nscanned-through=%s\n' "$st_short_msg" "$st_c1" \
      > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s3=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history --allow-dirty \
      > "$st_tmp/hs-stale-msg.out" 2>&1 < /dev/null || st_s3=$?
  fi
  if [ "$st_s" -eq 1 ] && [ -n "$st_short_tree" ] && [ -n "$st_short_msg" ] \
    && grep -q -F 'history-scan-refused: pair hygiene-history-home-path 0123456789 (unresolvable)' \
      "$st_tmp/hs-stale.out" 2> /dev/null \
    && [ "$st_s2" -eq 1 ] \
    && grep -q -F "history-scan-refused: pair hygiene-history-secret $st_short_tree (credential-class, never accepted)" \
      "$st_tmp/hs-stale-tree.out" 2> /dev/null \
    && [ "$st_s3" -eq 1 ] \
    && grep -q -F "history-scan-refused: pair hygiene-message-secret $st_short_msg (credential-class, never accepted)" \
      "$st_tmp/hs-stale-msg.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: unresolvable exit %s, tree-secret exit %s, message-secret exit %s\n' \
      "$st_name" "$st_s" "$st_s2" "$st_s3"
  fi

  # history-scan-baseline-absent: a pin that holds a pair but no `scanned-through=` line is refused by
  # name before any range is scanned (`history-scan-refused: scanned-through (absent)`), never read as an
  # empty range that exits 0.
  st_name=history-scan-baseline-absent
  st_s=1
  if st_repo_new hs-baseline-absent \
    && stgit commit -q --allow-empty -m one > /dev/null 2>&1 \
    && mkdir -p "$st_repo/data/expected" \
    && printf 'hygiene-history-home-path 0123456789\n' \
      > "$st_repo/data/expected/hygiene-history-pinned.ids"; then
    st_s=0
    IVS_READINESS_ROOT="$st_repo" sh "$self" --history-incremental --allow-dirty \
      > "$st_tmp/hs-baseline-absent.out" 2>&1 < /dev/null || st_s=$?
  fi
  if [ "$st_s" -eq 1 ] \
    && grep -q -x -F 'history-scan-refused: scanned-through (absent)' \
      "$st_tmp/hs-baseline-absent.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: exit %s, an absent baseline was not refused by name\n' "$st_name" "$st_s"
  fi

  # release-provenance-off-main: drive the REAL library, sourced from this script's own directory (never
  # copied), on a throwaway clone. One commit is pushed to the bare origin's main, so the positive
  # candidate is an ancestor and exits 0. A SECOND commit is made in the same clone and never pushed, so
  # origin/main stays at the first commit. The refusal must be non-vacuous: rev-list proves the second
  # commit is real (=2) and --is-ancestor exits 1, then the library refuses by name with exit 2. A third
  # limb points origin at a path that does not exist and requires release-provenance-main-unreadable.
  st_name=release-provenance-off-main
  st_s=1
  st_pbad=1
  prov_lib="$here/release-provenance.sh"
  st_pbare="$st_tmp/prov-origin.git"
  st_pwork="$st_tmp/prov-work"
  if [ -f "$prov_lib" ] \
    && git init -q --bare --template= "$st_pbare" \
    && git clone -q "$st_pbare" "$st_pwork" 2> /dev/null; then
    stpg() { git -C "$st_pwork" -c user.name=ctl -c user.email=noreply@github.com -c commit.gpgsign=false "$@"; }
    # The positive limb: one commit, pushed to main, is an ancestor of origin/main and sets the tip.
    st_pos=1
    if stpg commit -q --allow-empty -m one \
      && stpg push -q origin HEAD:main \
      && [ "$(git -C "$st_pwork" rev-list --count HEAD)" -eq 1 ] \
      && ( cd "$st_pwork" && . "$prov_lib" \
             && provenance_check "$(git rev-parse HEAD)" && [ -n "$PROVENANCE_MAIN_TIP" ] ); then
      st_pos=0
    fi
    # The off-main limb: a second, unpushed commit leaves origin/main at the first commit.
    if [ "$st_pos" -eq 0 ] \
      && stpg commit -q --allow-empty -m two \
      && [ "$(git -C "$st_pwork" rev-list --count HEAD)" -eq 2 ] \
      && git -C "$st_pwork" fetch -q origin '+refs/heads/main:refs/remotes/origin/main'; then
      st_off=0
      git -C "$st_pwork" merge-base --is-ancestor HEAD origin/main 2> /dev/null || st_off=$?
      if [ "$st_off" -eq 1 ]; then
        ( cd "$st_pwork" && . "$prov_lib" && provenance_check "$(git rev-parse HEAD)" ) \
          > "$st_tmp/prov-off.out" 2>&1 < /dev/null || st_s=$?
      fi
    fi
    # The unreadable limb: origin at a path that does not exist refuses as main-unreadable.
    if [ "$st_s" -eq 2 ]; then
      ( cd "$st_pwork" && git remote set-url origin "$st_tmp/no-such-origin.git" \
          && . "$prov_lib" && provenance_check "$(git rev-parse HEAD)" ) \
        > "$st_tmp/prov-bad.out" 2>&1 < /dev/null || st_pbad=$?
    fi
  fi
  if [ "$st_s" -eq 2 ] && grep -q -F 'release-provenance-off-main' "$st_tmp/prov-off.out" 2> /dev/null \
    && [ "$st_pbad" -eq 2 ] && grep -q -F 'release-provenance-main-unreadable' "$st_tmp/prov-bad.out" 2> /dev/null; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: off-main exit %s, unreadable exit %s\n' "$st_name" "$st_s" "$st_pbad"
  fi

  # rehearse-release-lines: the shared predicate the rehearsal calls, driven in-process on three synthetic
  # logs. The first carries all three required lines and must pass; the second carries provenance=not-checked
  # and must be refused by name; the third carries `notes: ... absent` and must be refused by name. A case
  # that passed on an empty file would be the not-run-read-as-a-pass defect this predicate exists to stop.
  st_name=rehearse-release-lines
  st_gp='gate-planning: checked commit=0123456789012345678901234567890123456789'
  printf '%s\nprovenance=ancestor-of-main\nnotes: CHANGELOG.md section [9.9.9] present\nmembers=3\n' "$st_gp" \
    > "$st_tmp/rl-good.log"
  printf '%s\nprovenance=not-checked\nnotes: CHANGELOG.md section [9.9.9] present\nmembers=3\n' "$st_gp" \
    > "$st_tmp/rl-notchecked.log"
  printf '%s\nprovenance=ancestor-of-main\nnotes: CHANGELOG.md section [9.9.9] absent\nmembers=3\n' "$st_gp" \
    > "$st_tmp/rl-absent.log"
  printf 'gate-planning: uncommitted-allowed reason=dirty\nprovenance=ancestor-of-main\nnotes: CHANGELOG.md section [9.9.9] present\nmembers=3\n' \
    > "$st_tmp/rl-optout.log"
  st_s4=0
  check_rehearse_lines "$st_tmp/rl-optout.log" 9.9.9 3 > "$st_tmp/rl-oo.out" 2>&1 || st_s4=$?
  st_s=0
  check_rehearse_lines "$st_tmp/rl-good.log" 9.9.9 3 > "$st_tmp/rl-good.out" 2>&1 || st_s=$?
  st_s2=0
  check_rehearse_lines "$st_tmp/rl-notchecked.log" 9.9.9 3 > "$st_tmp/rl-nc.out" 2>&1 || st_s2=$?
  st_s3=0
  check_rehearse_lines "$st_tmp/rl-absent.log" 9.9.9 3 > "$st_tmp/rl-ab.out" 2>&1 || st_s3=$?
  if [ "$st_s" -eq 0 ] && grep -q -x -F 'rehearse-lines: ok' "$st_tmp/rl-good.out" \
    && [ "$st_s2" -eq 1 ] \
    && grep -q -x -F 'rehearse-lines: FAIL missing provenance=ancestor-of-main' "$st_tmp/rl-nc.out" \
    && [ "$st_s3" -eq 1 ] \
    && grep -q -x -F 'rehearse-lines: FAIL missing notes: CHANGELOG.md section [9.9.9] present' "$st_tmp/rl-ab.out" \
    && [ "$st_s4" -eq 1 ] \
    && grep -q -x -F 'rehearse-lines: FAIL missing gate-planning: checked' "$st_tmp/rl-oo.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: good exit %s, not-checked exit %s, absent exit %s, opt-out exit %s\n' \
      "$st_name" "$st_s" "$st_s2" "$st_s3" "$st_s4"
  fi

  # rehearse-members-anchor: the derived member count is a whitespace/line-delimited token, not a bare
  # substring. A log carrying members=10 passes at expected 10; a log carrying members=100 - the digit
  # superset a bare substring would wrongly admit - is refused by name at expected 10.
  st_name=rehearse-members-anchor
  printf '%s\nprovenance=ancestor-of-main\nnotes: CHANGELOG.md section [9.9.9] present\nmembers=10\n' "$st_gp" \
    > "$st_tmp/rma-good.log"
  printf '%s\nprovenance=ancestor-of-main\nnotes: CHANGELOG.md section [9.9.9] present\nmembers=100\n' "$st_gp" \
    > "$st_tmp/rma-bad.log"
  st_s=0
  check_rehearse_lines "$st_tmp/rma-good.log" 9.9.9 10 > "$st_tmp/rma-good.out" 2>&1 || st_s=$?
  st_s2=0
  check_rehearse_lines "$st_tmp/rma-bad.log" 9.9.9 10 > "$st_tmp/rma-bad.out" 2>&1 || st_s2=$?
  if [ "$st_s" -eq 0 ] && grep -q -x -F 'rehearse-lines: ok' "$st_tmp/rma-good.out" \
    && [ "$st_s2" -eq 1 ] \
    && grep -q -x -F 'rehearse-lines: FAIL missing members=10' "$st_tmp/rma-bad.out"; then
    st_ok=$((st_ok + 1)); printf 'selftest %s ok\n' "$st_name"
  else
    printf 'selftest %s FAIL: good exit %s, members-100 exit %s\n' \
      "$st_name" "$st_s" "$st_s2"
  fi

  wait
  for st_name in planning-state-checked planning-state-refusals planning-state-flip \
    planning-state-optout planning-release-unpushed planning-attest-merge \
    planning-attest-refusals planning-release-wiring planning-readiness-release \
    planning-gate-binding; do
    cat "$st_fx/$st_name.result"
    if grep -q -x -F "selftest $st_name ok" "$st_fx/$st_name.result"; then
      st_ok=$((st_ok + 1))
    elif ! grep -q "^selftest $st_name FAIL" "$st_fx/$st_name.result"; then
      printf 'selftest %s FAIL: no result\n' "$st_name"
    fi
  done

  printf 'selftest %s/26\n' "$st_ok"
  [ "$st_ok" -eq 26 ]
}

# hosted: read-only GitHub calls for sections B and C of the close record. ORCHESTRATOR ONLY.
hosted() {
  command -v gh > /dev/null 2>&1 || refuse "the GitHub CLI is required for --hosted (orchestrator only)"
  printf '# Release readiness, hosted inputs (read-only, orchestrator only)\n'
  printf '\n## B Runs on main (id, head sha, event, conclusion, created)\n\n'
  gh run list --branch main --limit 5 --json databaseId,headSha,event,conclusion,createdAt \
    --jq '.[] | [.databaseId, .headSha, .event, .conclusion, .createdAt] | @tsv' || rc=1
  printf '\n## C Open pull requests (number, title)\n\n'
  gh pr list --state open --json number,title --jq '.[] | [.number, .title] | @tsv' || rc=1
  printf '\n## C Open issues (number, title)\n\n'
  gh issue list --state open --json number,title --jq '.[] | [.number, .title] | @tsv' || rc=1
  printf '\n## C Rulesets (id, name, target, enforcement)\n\n'
  gh api 'repos/{owner}/{repo}/rulesets' --jq '.[] | [.id, .name, .target, .enforcement] | @tsv' || rc=1
  printf '\n## C Releases\n\n'
  gh release list --limit 10 || rc=1
}

allow_dirty=0
history=0
incr=0
release=0
mode=local
while [ "$#" -gt 0 ]; do
  case $1 in
    --allow-dirty) allow_dirty=1 ;;
    --history) history=1 ;;
    --history-incremental) incr=1 ;;
    --release) release=1 ;;
    --selftest) mode=selftest ;;
    --hosted) mode=hosted ;;
    --check-rehearse-lines)
      # Terminal: the predicate alone, no report and no dirty-tree check. Three fixed arguments follow.
      [ "$#" -ge 4 ] || { usage >&2; exit 2; }
      check_rehearse_lines "$2" "$3" "$4"
      exit $?
      ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done
# The full scan and the range limb answer different questions and are never combined; neither is a
# modifier of the other, and a release row is meaningless on a range check.
if [ "$history" -eq 1 ] && [ "$incr" -eq 1 ]; then usage >&2; exit 2; fi
if [ "$incr" -eq 1 ] && [ "$release" -eq 1 ]; then usage >&2; exit 2; fi
if [ "$mode" != local ] && [ "$allow_dirty$history$incr$release" != 0000 ]; then usage >&2; exit 2; fi

rc=0
if [ "$mode" = selftest ]; then
  selftest
  exit $?
fi
if [ "$mode" = hosted ]; then
  hosted
  exit $rc
fi

# ---- the incremental history limb (W28, plan 30-02) ----
# Its own run, not a section of the local report: it asks ONE question and must be honest on a root that
# carries nothing but a pin. The local report's Identity section refuses a root without the seven trees,
# so a report-shaped limb could never be run against a scratch repository, and printing a whole report to
# answer one question (or exiting 0 while that report said ABSENT) is the dishonesty this limb removes.
# It is cmake-free by construction, so a phase boundary costs one shell run.
if [ "$incr" -eq 1 ]; then
  unset FILELIST
  for tool in git awk sed grep sort; do
    command -v "$tool" > /dev/null 2>&1 || refuse "$tool not found"
  done
  root=${IVS_READINESS_ROOT:-$(cd "$(dirname "$self")/.." && pwd)} || exit 2
  cd "$root" || exit 2
  # The dirty check is a courtesy and applies only to a work tree. A root that is not a repository at all
  # is NOT refused here: the limb's own pin-shape refusals are pure file tests and must fire first (they
  # are what a boundary check reports), and a root with no history is then refused by name as an
  # unresolvable baseline rather than as an unreadable tree.
  if git rev-parse --is-inside-work-tree > /dev/null 2>&1 \
    && [ "$allow_dirty" -eq 0 ] \
    && [ -n "$(git status --porcelain --untracked-files=no 2> /dev/null)" ]; then
    refuse "tracked files differ from HEAD (commit them, or pass --allow-dirty for a local look)"
  fi
  tmp=$(mktemp -d "${TMPDIR:-/tmp}/release-readiness.XXXXXX") || exit 2
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 2' HUP INT TERM
  history_incremental "$root"
  exit $?
fi

# ---- local mode ----
unset FILELIST
for tool in git awk cmake sed grep sort; do
  command -v "$tool" > /dev/null 2>&1 || refuse "$tool not found"
done
root=${IVS_READINESS_ROOT:-$(cd "$(dirname "$self")/.." && pwd)} || exit 2
cd "$root" || exit 2
git rev-parse --is-inside-work-tree > /dev/null 2>&1 || refuse "$root is not a git work tree"
dirty=
if [ -n "$(git status --porcelain --untracked-files=no 2> /dev/null)" ]; then dirty=1; fi
if [ -n "$dirty" ] && [ "$allow_dirty" -eq 0 ]; then
  refuse "tracked files differ from HEAD (commit them, or pass --allow-dirty for a local look)"
fi
# --release refuses without a checked planning record and its attestation, before any report output
# (D-121). The tag of the header version is verified when HEAD differs from it only in the gitlink: at a
# milestone close the records commit has moved it past the released one. --allow-dirty does not relax it.
if [ "$release" -eq 1 ]; then
  rr_hdr=core/include/ivs/ivs.h
  rr_ver=$(for k in MAJOR MINOR PATCH; do
    sed -n "s/^#define IVS_API_VERSION_$k \([0-9][0-9]*\)[uU]\{0,1\}\$/\1/p" "$rr_hdr" 2> /dev/null
  done | awk 'NR > 1 { printf "." } { printf "%s", $0 } END { if (NR != 3) printf "-incomplete" }')
  # The tag stands for HEAD only when it is an ancestor and nothing but the planning pointer moved since;
  # otherwise HEAD holds content that the attestation of the tag says nothing about.
  rr_ref=HEAD
  if git rev-parse --verify -q "refs/tags/v$rr_ver^{commit}" > /dev/null \
    && git merge-base --is-ancestor "v$rr_ver" HEAD 2> /dev/null \
    && git diff --quiet --no-ext-diff --ignore-submodules=none "v$rr_ver" HEAD -- . ':(exclude).planning'; then
    rr_ref=v$rr_ver
  fi
  sh "$here/check/planning-state.sh" check --release --root "$root" || refuse "the planning record was refused"
  printf 'release-planning: ref=%s\n' "$rr_ref"
  sh "$here/check/planning-state.sh" verify "$rr_ref" --root "$root" \
    || refuse "the planning attestation was refused"
fi
tmp=$(mktemp -d "${TMPDIR:-/tmp}/release-readiness.XXXXXX") || exit 2
trap 'rm -rf "$tmp"' EXIT
trap 'exit 2' HUP INT TERM

printf '# Release readiness (generated, read-only)\n'

# ---- A Identity ----
printf '\n## A Identity\n\n'
head_sha=$(git rev-parse HEAD) || exit 2
printf -- '- commit: %s\n' "$head_sha"
printf -- '- commit date (UTC): %s\n' \
  "$(TZ=UTC git log -1 --format=%cd --date=format-local:%Y-%m-%dT%H:%M:%SZ HEAD)"
if [ -n "$dirty" ]; then
  printf -- '- working tree: dirty (tracked files differ from HEAD; --allow-dirty); the ids below are those of HEAD\n'
else
  printf -- '- working tree: clean\n'
fi
for d in core runner tools data docs fixtures tests; do
  if id=$(git rev-parse --verify "HEAD:$d" 2> /dev/null); then
    printf -- '- tree %s: %s\n' "$d" "$id"
  else
    printf -- '- tree %s: ABSENT\n' "$d"
    rc=1
  fi
done

# ---- F Claims ----
printf '\n## F Claims\n\n'
if cmake -DROOT="$root" -P "$root/tools/check/claims-table.cmake" > "$tmp/claims.out" 2> "$tmp/claims.err" < /dev/null; then
  cat "$tmp/claims.out"
  printf '\nBy tier:'
  awk -F' [|] ' '/^[|] CL-/ { c[$2]++; if (!($2 in s)) { s[$2] = 1; o[++n] = $2 } }
    END { for (i = 1; i <= n; i++) printf " %s=%d", o[i], c[o[i]]; printf "\n" }' "$tmp/claims.out"
else
  rc=1
  printf 'FAIL: the claim table was refused\n\n'
  sed -n '1,20p' "$tmp/claims.out"
fi

# ---- G Rights and package audit ----
printf '\n## G Rights and package audit\n\n'
pin=data/expected/pkg-install-files.ids
if [ -f "$pin" ]; then
  grep -v -e '^#' -e '^[[:space:]]*$' "$pin" > "$tmp/install.list"
  printf -- '- pinned install list (%s): %s files\n' "$pin" "$(grep -c . "$tmp/install.list")"
  sed 's/^/  - /' "$tmp/install.list"
else
  printf -- '- pinned install list: MISSING (%s)\n' "$pin"
  rc=1
fi
git ls-files > "$tmp/tracked.list" || exit 2
extfile=tools/check/binary-ext.txt
if [ -f "$extfile" ]; then
  awk -v extfile="$extfile" '
    BEGIN {
      while ((getline l < extfile) > 0) {
        sub(/^[ \t]+/, "", l)
        if (l == "" || substr(l, 1, 1) == "#") continue
        sub(/[ \t].*$/, "", l)
        bin[tolower(l)] = 1
      }
      close(extfile)
    }
    {
      base = $0
      sub(/^.*\//, "", base)
      k = split(base, part, ".")
      if (k >= 2 && (tolower(part[k]) in bin)) print
    }' "$tmp/tracked.list" > "$tmp/binhits"
  nb=$(grep -c . "$tmp/binhits")
  printf -- '- tracked binaries by name (git ls-files against %s): %s\n' "$extfile" "$nb"
  if [ "$nb" -ne 0 ]; then
    sed -n '1,20p' "$tmp/binhits" | sed 's/^/  - FAIL /'
    rc=1
  fi
else
  printf -- '- tracked binaries by name: MISSING (%s)\n' "$extfile"
  rc=1
fi
fx=data/expected/fixtures.ids
if [ -f "$fx" ]; then
  grep -v -e '^#' -e '^[[:space:]]*$' "$fx" | awk '{ print $1 }' > "$tmp/fixtures.list"
  fy=0
  fn=0
  fu=0
  fm=0
  while IFS= read -r f; do
    m=fixtures/$f/manifest.json
    if [ ! -f "$m" ]; then fm=$((fm + 1)); continue; fi
    if grep -q '"redistributable": "yes"' "$m"; then fy=$((fy + 1))
    elif grep -q '"redistributable": "no"' "$m"; then fn=$((fn + 1))
    else fu=$((fu + 1)); fi
  done < "$tmp/fixtures.list"
  printf -- '- fixture census (%s): %s manifests, redistributable yes %s, no %s, unknown or other %s, missing %s\n' \
    "$fx" "$(grep -c . "$tmp/fixtures.list")" "$fy" "$fn" "$fu" "$fm"
  if [ "$fm" -ne 0 ]; then rc=1; fi
else
  printf -- '- fixture census: MISSING (%s)\n' "$fx"
  rc=1
fi
grep -v '^\.planning/' "$tmp/tracked.list" | grep -i 'intellivision' > "$tmp/names.hit"
nn=$(grep -c . "$tmp/names.hit")
printf -- '- name check (tracked release-surface paths holding the word Intellivision in any case; .planning prose excluded): %s\n' "$nn"
if [ "$nn" -ne 0 ]; then
  sed -n '1,20p' "$tmp/names.hit" | sed 's/^/  - FAIL /'
  rc=1
fi

# ---- J Hygiene ----
printf '\n## J Hygiene\n\n'
# The tree scan reads the gate's own file list (tracked plus untracked-not-ignored, with the
# `.planning` gitlink dropped). Bare `hygiene.sh --tree` reads the gitlink as a path and fails
# `hygiene-unreadable: .planning` on a checkout that carries the private submodule, which is
# every local rehearsal; the release job's checkout has no submodule, so this list changes
# nothing there. A failing `git ls-files` is a refused scan, never an empty clean list.
fl="$tmp/filelist"
: > "$fl"
if (cd "$root" && git -c core.quotePath=false ls-files --cached --others --exclude-standard) > "$tmp/files.raw" 2> /dev/null; then
  while IFS= read -r f; do
    case $f in
      *[!A-Za-z0-9._/-]*) printf '%s\n' "$f" >> "$fl" ;;
      *) if [ -e "$root/$f" ]; then printf '%s\n' "$f" >> "$fl"; fi ;;
    esac
  done < "$tmp/files.raw"
  sort -u "$fl" -o "$fl"
  if (cd "$root" && git ls-files --stage -- .planning 2> /dev/null | grep -q '^160000 '); then
    grep -v -x -F '.planning' "$fl" > "$tmp/files.nogitlink" && mv "$tmp/files.nogitlink" "$fl"
  fi
  ts=0
  ROOT="$root" FILELIST="$fl" sh "$root/tools/hygiene.sh" --tree > "$tmp/tree.out" 2> "$tmp/tree.err" < /dev/null || ts=$?
else
  ts=2
  printf 'gate-filelist: git ls-files failed\n' > "$tmp/tree.out"
fi
if [ "$ts" -eq 0 ]; then
  printf -- '- tree scan (sh tools/hygiene.sh --tree), exit 0: %s\n' "$(tail -n 1 "$tmp/tree.out")"
else
  printf -- '- tree scan (sh tools/hygiene.sh --tree), exit %s:\n' "$ts"
  sed -n '1,20p' "$tmp/tree.out" | sed 's/^/  - /'
  rc=1
fi
if [ "$history" -eq 1 ]; then
  hs=0
  (cd "$root" && sh "$here/hygiene.sh" --history) > "$tmp/hist.out" 2> "$tmp/hist.err" < /dev/null || hs=$?
  grep '^-- FAIL hygiene-' "$tmp/hist.out" > "$tmp/hist.find"
  if [ "$hs" -ge 2 ] || { [ "$hs" -ne 0 ] && [ ! -s "$tmp/hist.find" ]; }; then
    printf -- '- history scan (sh tools/hygiene.sh --history): did not complete, exit %s\n' "$hs"
    rc=1
  else
    printf -- '- history scan (sh tools/hygiene.sh --history), exit %s; findings compared by (token, short sha) with data/expected/hygiene-history-pinned.ids:\n' "$hs"
    hc=0
    history_compare "$tmp/hist.find" data/expected/hygiene-history-pinned.ids no-note > "$tmp/hist.cmp" || hc=$?
    sed 's/^/  - /' "$tmp/hist.cmp"
    [ "$hc" -eq 0 ] || rc=1
    # Both-directions pin equality (T-66-05): a pinned pair the scan did not produce, one whose object
    # does not resolve, and any pinned credential-class pair are named refusals with exit 1 - never a
    # NOTE that exits 0. This is the full scan's counterpart to the incremental limb's `since` refusals.
    hpr=0
    history_pin_refuse "$tmp/hist.find" data/expected/hygiene-history-pinned.ids > "$tmp/hist.refuse" || hpr=$?
    sed 's/^/  - /' "$tmp/hist.refuse"
    [ "$hpr" -eq 0 ] || rc=1
    # The full scan's own arithmetic, with the SAME two-substrate join the range limb makes: the token's
    # new= IS the prose line's new, and `scanned=` is the PUBLISHED set's count - `git rev-list --remotes
    # --tags HEAD`, the same set the scanner reads - joined against the scanner's own count. The scanner
    # prints its scan line even when findings exist, so the join applies UNCONDITIONALLY; the arithmetic
    # line itself is printed only when the comparison and the pin refusal both agree (WR-03, 30-REVIEW).
    hfull_n=$(git rev-list --remotes --tags HEAD | wc -l | tr -d ' ')
    hfull_hc=$(sed -n 's/^-- hygiene scan mode=history commits=\([0-9][0-9]*\).*$/\1/p' "$tmp/hist.out")
    if [ -z "$hfull_hc" ]; then
      hfull_hc=$(sed -n 's/^-- hygiene pass mode=history commits=\([0-9][0-9]*\).*$/\1/p' "$tmp/hist.out")
    fi
    hfull_new=$(sed -n 's/^history findings: [0-9][0-9]* (accepted [0-9][0-9]*, new \([0-9][0-9]*\))$/\1/p' \
      "$tmp/hist.cmp")
    if [ -z "$hfull_hc" ]; then
      printf 'history-scan-refused: scanned (%s, the scanner printed no count) (disagree)\n' "$hfull_n"
      rc=1
    elif [ "$hfull_hc" != "$hfull_n" ]; then
      # No arithmetic line on a disagreement, exactly as the range limb refuses: printing
      # `scanned=<n> new=<k>` beside a refusal would be two numbers side by side that read as
      # arithmetic (the F-05 shape WR-03 names).
      printf 'history-scan-refused: scanned (%s, the scanner said %s) (disagree)\n' "$hfull_n" "$hfull_hc"
      rc=1
    elif [ "$hc" -ne 0 ] || [ "$hpr" -ne 0 ]; then
      : # a refusal was printed above; no arithmetic line beside it
    elif [ -z "$hfull_new" ]; then
      printf 'history-scan=full scanned=%s new=(no count)\n' "$hfull_n"
      rc=1
    else
      printf 'history-scan=full scanned=%s new=%s\n' "$hfull_n" "$hfull_new"
    fi
    if [ -s "$tmp/hist.find" ]; then
      printf -- '- disposition (D-33): accepted without a rewrite as a delegated decision; the baseline file is not moved and no rule is widened; a new finding fails this check; the owner may veto, a rewrite being an owner-only stop\n'
    fi
  fi
else
  printf -- '- history scan: not run (a release step: pass --history; it takes minutes; the phase-boundary range check is --history-incremental)\n'
fi

# ---- P4 ----
printf '\n## P4\n\n'
if [ "$release" -eq 1 ]; then
  hdr=core/include/ivs/ivs.h
  vmaj=$(sed -n 's/^#define IVS_API_VERSION_MAJOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr" 2> /dev/null)
  vmin=$(sed -n 's/^#define IVS_API_VERSION_MINOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr" 2> /dev/null)
  vpat=$(sed -n 's/^#define IVS_API_VERSION_PATCH \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr" 2> /dev/null)
  if [ -n "$vmaj" ] && [ -n "$vmin" ] && [ -n "$vpat" ] \
    && sh tools/check/release-assets.sh changelog "$vmaj.$vmin.$vpat" CHANGELOG.md > "$tmp/p4.out" 2>&1; then
    printf 'P4: ok\n'
  else
    printf 'P4: FAIL release-changelog-section-missing\n'
    if [ -s "$tmp/p4.out" ]; then sed -n '1,3p' "$tmp/p4.out"; fi
    rc=1
  fi
else
  printf 'P4: not checked\n'
fi

exit $rc
