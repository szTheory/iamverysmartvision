#!/bin/sh
# SPDX-License-Identifier: MIT
# Public-repo hygiene (AUTONOMY.md section 6): no home or scratch path, no secret-shaped
# token, no password assignment and no non-noreply email in anything that is published.
#
#   sh tools/hygiene.sh --tree      every tracked or untracked-not-ignored file (gate step)
#   sh tools/hygiene.sh --history   every commit tree, message, identity and file name
#                                   (publication and release step, not a gate step)
#   sh tools/hygiene.sh --history --since <sha>
#                                   the SAME rule implementation over the range <sha>..HEAD only, for
#                                   the incremental phase-boundary check (W28, plan 30-02). <sha> is
#                                   proved before anything is scanned: it must be a commit of this
#                                   repository AND an ancestor of HEAD, or the scan is refused by name
#                                   (`history-since-unresolvable` / `history-since-not-ancestor`) and
#                                   nothing is scanned, so an unusable baseline can never print
#                                   commits=0 and read as clean. `commits=0` is legal in range mode and
#                                   is a fact about the range; turning it into a non-agreement state is
#                                   the caller's job, never this script's. The strictness baseline
#                                   (tools/check/hygiene-baseline.txt) is read exactly as in full mode.
#                                   EVERY rule reads that one commit set, not just the three per-commit
#                                   rules: the two set rules (identity and binary file name) read
#                                   `<sha>..HEAD` through the same `$rng` argument, so no finding can
#                                   come from a commit the reported `commits=` count excludes. Full mode
#                                   is the same code with `$rng=--remotes --tags HEAD` (the PUBLISHED set:
#                                   a fresh clone sees those refs, never a local-only branch); a limb that
#                                   scoped only the per-commit rules would report another ref's leak as the
#                                   range's (CR-01, 30-REVIEW).
#
# Env for --tree: ROOT (repository root; default git toplevel) and FILELIST (newline list of
# paths relative to ROOT; default git ls-files --cached --others --exclude-standard).
# Findings name the rule and the file (or short commit), never the matched text, so the
# output is safe to paste anywhere. Exit status is 1 if anything was found, 2 on usage.
set -eu
LC_ALL=C
export LC_ALL

HOME_PATH='/Users/[A-Za-z0-9][A-Za-z0-9._-]*|/home/[A-Za-z0-9][A-Za-z0-9._-]*|-Users-[A-Za-z0-9][A-Za-z0-9._]*-|[A-Za-z]:\\Users\\[A-Za-z0-9]'
# Applied to grep -o output (the match alone), so anchors are exact.
HOME_OK='^/home/runner$|^~/[.]claude$'
TOKEN='gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
# More provider shapes. Every character class directly follows a literal that the rule text itself
# does not satisfy (a bracket expression is not a class member), so this file never matches itself.
TOKEN_NEW='xox[baprs]-[A-Za-z0-9-]{10,}|sk-ant-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|glpat-[A-Za-z0-9_-]{20}|ASIA[0-9A-Z]{16}'
# Used with grep -i. Value starts alphanumeric and has 8 or more value characters, so the bare
# word, a backticked prefix and placeholders such as <...> or $VAR do not match.
# PW_NEW (WR-03): the key may be followed by a closing quote (JSON or YAML "password": "..."); the
# password keyword also covers passwd; secret, api_key and token assignments need a quoted value of
# 16 or more value characters so that prose such as "token: expired" is not a finding.
PW_ASSIGN='[p]assword[ ]*[=:][ ]*["'"'"']?[A-Za-z0-9][A-Za-z0-9._~!@#%^&*+/-]{7,}'
PW_NEW='[p]ass(word|wd)["'"'"']?[ ]*[=:][ ]*["'"'"']?[A-Za-z0-9][A-Za-z0-9._~!@#%^&*+/-]{7,}'
PW_NEW="$PW_NEW"'|(secret|api[_-]?key|token)[A-Za-z_]*["'"'"']?[ ]*[=:][ ]*["'"'"'][A-Za-z0-9._~+/-]{16,}'
PW_NEW="$PW_NEW"'|aws_secret_access_key[ ]*[=:][ ]*["'"'"']?[A-Za-z0-9/+]{40}'
# Full rule set: held against the tree and against every commit after the history baseline.
# Commits at or before the baseline (tools/check/hygiene-baseline.txt) were published, or are the
# review record, before these shapes existed and cannot be rewritten; they keep the rules above.
# HOME_NEW (WR-04) adds the scratch and temp-directory forms R4 forbids and tilde-relative paths. A
# tilde path to the tool config directory is allowed (HOME_OK). Names need 3 or more characters so
# that two chance bytes in a binary file do not read as a path.
HOME_NEW='/private/tmp/[A-Za-z0-9._-]+|/private/var/[A-Za-z0-9._-]+|/var/folders/[A-Za-z0-9]|/tmp/claude-[A-Za-z0-9._-]+|/root/[A-Za-z0-9.]|~/[A-Za-z0-9._-]{3,}|-private-tmp-[A-Za-z0-9]'
HOME_ALL="$HOME_PATH|$HOME_NEW"
TOKEN_ALL="$TOKEN|$TOKEN_NEW"
PW_ALL=$PW_NEW
EMAIL='[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z][A-Za-z]+'
# Applied to grep -o output; anchored so a look-alike suffix domain is still a finding.
EMAIL_OK='@users\.noreply\.github\.com$|^noreply@github\.com$|@example\.(com|org|net)$|^git@github\.com$|^noreply@anthropic\.com$'
# Binary-by-name extensions come from the one list the gate also reads (tools/check/binary-ext.txt).
here=$(cd "$(dirname "$0")" && pwd) || exit 1
BINARY_NAME=
if [ -s "$here/check/binary-ext.txt" ]; then
  BINARY_NAME='\.('$(grep -v -e '^#' -e '^[[:space:]]*$' "$here/check/binary-ext.txt" | tr '\n' '|' | sed 's/|$//')')$'
fi

fail=0
found() { printf -- '-- FAIL hygiene-%s: %s\n' "$1" "$2"; fail=1; }

usage() { printf 'usage: sh tools/hygiene.sh --tree | --history [--since <sha>]\n' >&2; exit 2; }
mode=
since=
have_since=0
while [ "$#" -gt 0 ]; do
  case $1 in
    --tree|--history)
      [ -z "$mode" ] || usage
      mode=$1
      shift ;;
    --since)
      [ "$#" -ge 2 ] || usage
      since=$2
      have_since=1
      shift 2 ;;
    *) usage ;;
  esac
done
[ -n "$mode" ] || usage
[ "$have_since" -eq 0 ] || [ "$mode" = --history ] || usage
if [ -z "$BINARY_NAME" ]; then found unreadable "binary-ext.txt"; exit 1; fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/hygiene.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

# True if file $1 has a match of ERE $2 that is not allowed by ERE $3 (grep flags in $4; $5 is the
# name reported if grep itself fails, default $1). A grep failure (exit status 2 or more) is a
# finding, never "no match": unreadable input must not read as clean.
file_leaks() {
  _s=0
  grep -a -o $4 -E -e "$2" "$1" > "$tmp/fl.out" 2> "$tmp/fl.err" || _s=$?
  if [ "$_s" -ge 2 ]; then
    found grep-error "${5:-$1}"
    sed -n '1,3p' "$tmp/fl.err" >&2
    return 1
  fi
  grep -a -v -E -e "$3" "$tmp/fl.out" | grep -q .
}

if [ "$mode" = --tree ]; then
  if [ -n "${ROOT:-}" ]; then root=$ROOT; else root=$(git rev-parse --show-toplevel) || exit 1; fi
  cd "$root" || exit 1
  if [ -n "${FILELIST:-}" ]; then
    [ -f "$FILELIST" ] || { found unreadable "FILELIST"; printf -- '-- hygiene: no file list\n'; exit 1; }
    cp "$FILELIST" "$tmp/files"
  else
    git -c core.quotePath=false ls-files --cached --others --exclude-standard > "$tmp/files.raw" \
      || { found unreadable "git-ls-files"; exit 1; }
    : > "$tmp/files"
    while IFS= read -r f; do
      if [ -e "$f" ]; then printf '%s\n' "$f" >> "$tmp/files"; fi
    done < "$tmp/files.raw"
  fi
  n=$(grep -c . "$tmp/files" || true)
  if [ "$n" -eq 0 ]; then found unreadable "empty-file-list"; exit 1; fi

  # Readability is checked per file (fail closed); the content scans are batched.
  : > "$tmp/ok"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if [ -f "$f" ] && [ -r "$f" ]; then printf './%s\0' "$f" >> "$tmp/ok"; else found unreadable "$f"; fi
  done < "$tmp/files"

  # Batch candidate scans, then filter the few candidates one by one. The batch runs grep through
  # a wrapper that turns grep status 2 or more into status 255, which makes xargs stop and fail:
  # status 1 (no match in a batch) is normal, an error is a finding.
  cand() { # $1 regex, $2 grep flags; prints candidate files
    [ -s "$tmp/ok" ] || return 0
    GF=$2 PAT=$1 xargs -0 sh -c 'grep -a -l $GF -E -e "$PAT" "$@"; s=$?; [ "$s" -le 1 ] || exit 255' sh \
      < "$tmp/ok" 2> "$tmp/cand.err" || {
      found grep-error "candidate-scan"
      sed -n '1,3p' "$tmp/cand.err" >&2
    }
  }
  cand "$HOME_ALL" "" > "$tmp/c.raw"
  sort -u "$tmp/c.raw" > "$tmp/c.home"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if file_leaks "$f" "$HOME_ALL" "$HOME_OK" "" "${f#./}"; then found home-path "${f#./}"; fi
  done < "$tmp/c.home"
  { cand "$TOKEN_ALL" ""; cand "$PW_ALL" "-i"; } > "$tmp/c.raw"
  sort -u "$tmp/c.raw" > "$tmp/c.secret"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    found secret "${f#./}"
  done < "$tmp/c.secret"
  cand "$EMAIL" "" > "$tmp/c.raw"
  sort -u "$tmp/c.raw" > "$tmp/c.email"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if file_leaks "$f" "$EMAIL" "$EMAIL_OK" "" "${f#./}"; then found email "${f#./}"; fi
  done < "$tmp/c.email"

  # ---- the clean-state limb (plan 24-02, EV-09, D24-04, D24-15, W15) -------------------------
  # The named-path reader: it prints one `<token> <rel>` line per finding among the paths $2 names,
  # resolved against root $1, and opens NO file it tests. $2 is already filtered (no comments, no
  # blank lines). data/expected/root-paths.ids is the whole bound on the read, so the named pipe
  # that blocks a recursive reader over the root (measured: rc 124) is a `[ -p ]` test here and
  # never a read (W15.2, T-24-05). A path that is not there is not a finding.
  # Two rules, because no single walk sees both defects: `find -maxdepth 1 -type f` prints two.bin
  # and neither FIFO, `find -maxdepth 1 ! -type f ! -type d` prints both FIFOs and not two.bin
  # (both measured, T-24-06).
  root_path_findings() {
    _rr_root=$1
    while IFS= read -r _rr_rel; do
      [ -n "$_rr_rel" ] || continue
      _rr_p=$_rr_root/$_rr_rel
      if [ ! -e "$_rr_p" ] && [ ! -L "$_rr_p" ]; then continue; fi
      # A dangling symlink is a special path too, and `[ -e ]` is false for it, so `[ -L ]` is the
      # only probe that sees it.
      if [ -L "$_rr_p" ] && [ ! -e "$_rr_p" ]; then
        printf 'special-path %s\n' "$_rr_rel"
        continue
      fi
      if [ -p "$_rr_p" ] || [ -S "$_rr_p" ] || [ -b "$_rr_p" ] || [ -c "$_rr_p" ]; then
        printf 'special-path %s\n' "$_rr_rel"
        continue
      fi
      # The leftover rule: a named regular file at depth 1 that git does not track. It is
      # UNTRACKED, a superset of D24-05's literal "ignored": `git check-ignore` needs an ignore
      # file, the toy tree carries none (so sixteen controls would turn red) and W15.4 forbids
      # weakening the real one. The ids file is the bound, so the superset can only fire on a path
      # this record already named.
      case $_rr_rel in */*) continue ;; esac
      if [ ! -f "$_rr_p" ]; then continue; fi
      # A tree that is not a git work tree has no index to be untracked against, so the rule is
      # skipped there and never fired -- every control tree is such a tree (T-24-08).
      if ! git -C "$_rr_root" rev-parse --git-dir > /dev/null 2>&1; then continue; fi
      if ! git -C "$_rr_root" ls-files --error-unmatch -- "$_rr_rel" > /dev/null 2>&1; then
        printf 'root-leftover %s\n' "$_rr_rel"
      fi
    done < "$2"
    return 0
  }

  # A missing or pathless inventory is refused by name, never read as clean (fail closed).
  rpids=$root/data/expected/root-paths.ids
  : > "$tmp/rootpaths"
  if [ -s "$rpids" ]; then
    grep -v -e '^#' -e '^[[:space:]]*$' "$rpids" > "$tmp/rootpaths" || :
  fi
  if [ ! -s "$tmp/rootpaths" ]; then
    found unreadable "root-paths.ids"
  else
    root_path_findings "$root" "$tmp/rootpaths" > "$tmp/rootfind" || :
    while IFS= read -r _l; do
      [ -n "$_l" ] || continue
      found "${_l%% *}" "${_l#* }"
    done < "$tmp/rootfind"
  fi

  # ---- the in-step selftest (lesson 34) -----------------------------------------------------
  # The count on the pass line is this inventory's line count and the arms that matched, never a
  # literal, and the comparison runs in BOTH directions (T-24-07): an inventory name with no arm is
  # `hygiene-selftest-missing`, an arm this file does not name is `hygiene-selftest-dead`, and a
  # case whose own comparison fails is `hygiene-selftest-broken`. Each fixture is built under $tmp
  # and removed by the trap above, so no control directory carries it (D24-17).
  HYG_CASES='hygiene-special-path hygiene-tracked-quiet hygiene-root-leftover'
  st_ok=0
  st_total=0
  : > "$tmp/st.names"
  if [ -s "$root/data/expected/hygiene-selftests.ids" ]; then
    grep -v -e '^#' -e '^[[:space:]]*$' "$root/data/expected/hygiene-selftests.ids" \
      > "$tmp/st.names" || :
  fi
  if [ ! -s "$tmp/st.names" ]; then
    found selftest-missing "data/expected/hygiene-selftests.ids"
  fi
  for _c in $HYG_CASES; do
    if ! grep -q -x -F -e "$_c" "$tmp/st.names"; then found selftest-dead "$_c"; fi
  done
  while IFS= read -r _c; do
    st_total=$((st_total + 1))
    _scr=$tmp/st.$st_total
    rm -rf "$_scr"
    mkdir "$_scr"
    _names=$_scr/names.ids
    _want=
    _n=0
    case $_c in
      hygiene-special-path)
        # A named path that is a named pipe must fire, by name: the limb's reason for existing.
        if mkfifo "$_scr/fifo.in" 2> /dev/null; then
          printf 'fifo.in\n' > "$_names"
          _want='special-path fifo.in'
          _n=1
        else
          found selftest-setup "mkfifo $_c"
          continue
        fi ;;
      hygiene-tracked-quiet)
        # The specificity guard: a TRACKED regular file at the same name must print NOTHING, so a
        # limb that refuses every named path fails here. `git add -f` so a global ignore file cannot
        # turn the case into a setup failure and hide the guard.
        if ( cd "$_scr" && git init -q --template= && : > fifo.in && git add -f fifo.in ) \
            > /dev/null 2>&1; then
          printf 'fifo.in\n' > "$_names"
          _want=
          _n=0
        else
          found selftest-setup "git init $_c"
          continue
        fi ;;
      hygiene-root-leftover)
        # The liveness guard for the case above: an UNTRACKED regular file at depth 1 must fire.
        if ( cd "$_scr" && git init -q --template= && : > two.bin ) > /dev/null 2>&1; then
          printf 'two.bin\n' > "$_names"
          _want='root-leftover two.bin'
          _n=1
        else
          found selftest-setup "git init $_c"
          continue
        fi ;;
      *)
        found selftest-missing "$_c"
        continue ;;
    esac
    _got=$(root_path_findings "$_scr" "$_names")
    _cnt=$(printf '%s\n' "$_got" | grep -c . || true)
    _ok=0
    if [ "$_n" -eq 0 ]; then
      if [ -z "$_got" ]; then _ok=1; fi
    else
      if [ "$_cnt" -eq "$_n" ]; then
        if printf '%s\n' "$_got" | grep -q -x -F -e "$_want"; then _ok=1; fi
      fi
    fi
    if [ "$_ok" -eq 1 ]; then
      st_ok=$((st_ok + 1))
    else
      found selftest-broken "$_c"
    fi
  done < "$tmp/st.names"

  if [ "$fail" -eq 0 ]; then
    printf -- '-- hygiene pass mode=tree hygiene-files=%s hygiene-selftest=%s/%s\n' \
      "$n" "$st_ok" "$st_total"
  fi
  [ "$fail" -eq 0 ]
  exit $?
fi

# --history: publication check over every commit reachable from any ref, or over the range
# <since>..HEAD when --since was given (W28's incremental half). `$rng` is the ONE commit set: every git
# read below passes it, so the per-commit rules and the two set rules cannot disagree about the range.
git() { command git -c core.quotePath=false "$@"; }
cd "$(git rev-parse --show-toplevel)" || exit 1
if [ "$have_since" -eq 1 ]; then
  # The range's LEFT SIDE is proved before a single commit is read, three ways, each with its own
  # named finding, and the script exits 1 WITHOUT scanning. Reachability alone is not enough: a sha on
  # an orphan branch resolves and is still not an ancestor, so <sha>..HEAD would not mean "everything
  # after the baseline" - the near miss a bare `git cat-file -e` would pass.
  since_short=$(printf '%s' "$since" | cut -c1-10)
  if [ -z "$since" ]; then
    found history-since-unresolvable "(blank)"
    printf -- '-- hygiene: no scan run (a blank range baseline is not a range)\n'
    exit 1
  fi
  if ! git cat-file -e "$since^{commit}" 2> /dev/null; then
    found history-since-unresolvable "$since_short"
    printf -- '-- hygiene: no scan run (the range baseline is no commit of this repository)\n'
    exit 1
  fi
  if ! git merge-base --is-ancestor "$since" HEAD 2> /dev/null; then
    found history-since-not-ancestor "$since_short"
    printf -- '-- hygiene: no scan run (the range baseline is not an ancestor of HEAD)\n'
    exit 1
  fi
  rng="$since..HEAD"
  git rev-list "$since..HEAD" > "$tmp/commits" || { found unreadable "git-rev-list"; exit 1; }
else
  # The PUBLISHED set: refs a fresh clone can see, so a local-only branch cannot make the scan's
  # finding set differ from what a fresh clone would scan (and the release check's both-directions
  # equality against the pin holds). `$rng` stays unquoted so every read below sees one set.
  rng='--remotes --tags HEAD'
  git rev-list $rng > "$tmp/commits" || { found unreadable "git-rev-list"; exit 1; }
fi
n=$(grep -c . "$tmp/commits" || true)
# The commit count is printed ALWAYS, before the per-commit loop, so a scan that has findings still
# carries its own figure for the caller's `scanned=` join (the pass line prints only on zero findings).
printf -- '-- hygiene scan mode=history commits=%s\n' "$n"
# History baseline: first non-comment line of tools/check/hygiene-baseline.txt, if it names a
# commit of this repository. Without one (for example a fresh repository) every commit is strict.
base_commit=
if [ -f "$here/check/hygiene-baseline.txt" ]; then
  b=$(grep -v -e '^#' -e '^[[:space:]]*$' "$here/check/hygiene-baseline.txt" | head -n 1 || true)
  if [ -n "$b" ] && git cat-file -e "$b^{commit}" 2>/dev/null; then base_commit=$b; fi
fi
# git grep wrapper: prints to $tmp/hg.out. Status 0 (match) and 1 (no match) are normal; any other
# status is a finding, and so is an "error:" or "fatal:" line on stderr (git grep reports an
# unreadable object that way while still exiting 1, which would otherwise read as "no match").
hgrep() {
  _s=0
  git grep "$@" > "$tmp/hg.out" 2> "$tmp/hg.err" || _s=$?
  if [ "$_s" -ge 2 ] || grep -q -E '^(error|fatal):' "$tmp/hg.err"; then
    found history-grep-error "$s"
    sed -n '1,3p' "$tmp/hg.err" >&2
    return 1
  fi
  return 0
}
while IFS= read -r c; do
  [ -n "$c" ] || continue
  s=$(printf '%s' "$c" | cut -c1-10)
  h=$HOME_ALL; t=$TOKEN_ALL; w=$PW_ALL
  if [ -n "$base_commit" ] && git merge-base --is-ancestor "$c" "$base_commit"; then
    h=$HOME_PATH; t=$TOKEN; w=$PW_ASSIGN
  fi
  if hgrep -a -h -o -E -e "$h" "$c" -- . && grep -a -v -E -e "$HOME_OK" "$tmp/hg.out" | grep -q .; then
    found history-home-path "$s"
  fi
  leak=0
  if hgrep -a -l -E -e "$t" "$c" -- . && [ -s "$tmp/hg.out" ]; then leak=1; fi
  if hgrep -a -l -i -E -e "$w" "$c" -- . && [ -s "$tmp/hg.out" ]; then leak=1; fi
  if [ "$leak" -eq 1 ]; then found history-secret "$s"; fi
  if ! git log -1 --format=%B "$c" > "$tmp/msg" 2> "$tmp/hg.err"; then
    found history-log-error "$s"
    continue
  fi
  if file_leaks "$tmp/msg" "$h" "$HOME_OK" "" "message-$s"; then found message-home-path "$s"; fi
  if file_leaks "$tmp/msg" "$t" '^$' "" "message-$s" || file_leaks "$tmp/msg" "$w" '^$' "-i" "message-$s"; then
    found message-secret "$s"
  fi
  if file_leaks "$tmp/msg" "$EMAIL" "$EMAIL_OK" "" "message-$s"; then found message-email "$s"; fi
done < "$tmp/commits"
# `$rng` is unquoted on purpose: it is one set this script itself builds (`--remotes --tags HEAD` in
# full mode, `<40-hex>..HEAD` in range mode), and the range must reach the identity and binary-name rules
# too (CR-01), so every read sees the same commits.
git log $rng --format='%ae%n%ce' > "$tmp/idents.raw" || { found unreadable "git-log-identities"; exit 1; }
sort -u "$tmp/idents.raw" > "$tmp/idents"
while IFS= read -r e; do
  [ -n "$e" ] || continue
  if ! printf '%s\n' "$e" | grep -q -E -e "$EMAIL_OK"; then found identity "identity-not-noreply"; fi
done < "$tmp/idents"
git log $rng --name-only --format= > "$tmp/names.raw" || { found unreadable "git-log-names"; exit 1; }
sort -u "$tmp/names.raw" > "$tmp/names"
# The binary-name rule runs once over the whole sorted list (D-45 lever, plan 04-LEVER-01; it was
# one grep per name). Its matches keep the list's order, so the loop walks both lists in step and
# reports the same names in the same order. A grep error is a finding, never "no match".
_s=0
grep -i -E -e "$BINARY_NAME" "$tmp/names" > "$tmp/names.bin" 2> "$tmp/names.err" || _s=$?
if [ "$_s" -ge 2 ]; then
  found unreadable "history-names-grep"
  sed -n '1,3p' "$tmp/names.err" >&2
fi
exec 3< "$tmp/names.bin"
nb=
IFS= read -r nb <&3 || nb=
while IFS= read -r p; do
  [ -n "$p" ] || continue
  base=${p##*/}
  hit=0
  if [ -n "$nb" ] && [ "$p" = "$nb" ]; then
    hit=1
    IFS= read -r nb <&3 || nb=
  fi
  case $p in refs/*) hit=1 ;; esac
  case $base in .env|.env.*) hit=1 ;; esac
  if [ "$hit" -eq 1 ]; then found history-binary "$p"; fi
done < "$tmp/names"
exec 3<&-
if [ "$fail" -eq 0 ]; then
  if [ "$have_since" -eq 1 ]; then
    printf -- '-- hygiene pass mode=history commits=%s since=%s\n' "$n" "$since_short"
  else
    printf -- '-- hygiene pass mode=history commits=%s\n' "$n"
  fi
fi
[ "$fail" -eq 0 ]
