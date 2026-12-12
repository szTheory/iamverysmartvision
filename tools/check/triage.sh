#!/bin/sh
# SPDX-License-Identifier: MIT
# The symptom-triage ledger's closed grammar (plan 69-02, TRI-01, TRI-02, T-69-04, T-69-05,
# T-69-06). Not a gate step: called by the existing `state` step, exactly as
# tools/check/deck-tables.sh is called by runner-process.deck.tables.
# Usage: sh triage.sh <ledger> | sh triage.sh --selftest
#   Any other form is a usage error (exit 2).
# Env: ROOT (repository root; default: two levels above this script).
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect):
#   a data row with fewer than four fields             -> triage-row-form: line <n>
#   a disposition outside the closed five              -> triage-disposition: <id> <word>
#   an outcome outside the closed four                 -> triage-outcome: <id> <word>
#   a symptom id seen twice                            -> triage-id-dup: <id>
#   a basis carrying an absolute path, a traversal segment, home shorthand or a 64-hex token
#                                                      -> triage-privacy: <id> <what>
#   a `fixed` basis naming neither an existing repo-relative path nor a registered test id
#                                                      -> triage-fix-case: <id> <basis>
#   a `lead` basis without the literal `evidence: none` -> triage-lead-evidence: <id>
#   a `seed` whose disposition is not core-defect     -> triage-seed-core-defect: <id>
#   a `seed` basis without `milestone=`, `gate=` and `evidence: none`
#                                                      -> triage-seed-gate: <id>
#   a `no-go` basis without `gate=`                    -> triage-no-go-gate: <id>
#
# The dispositions and outcomes are script constants, never data. A row is parsed by awk with
# quoted variables and no eval; comment and blank lines are skipped. Stat before open: a folder,
# a FIFO or a dangling path is refused by name and never opened.
# --selftest runs four synthetic ledgers through this real checker and requires each to be refused
# for its own token: a bogus disposition, the verdict word `pass`, a `fixed` basis naming no case,
# and a `lead` without the evidence token. It prints `-- triage-selftest 4/4` on success.
# Pass: -- triage triage=<n>, where <n> is the non-comment, non-blank data-row count.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing/invalid ledger.
LC_ALL=C; export LC_ALL

usage() {
  printf 'usage: sh triage.sh <ledger> | sh triage.sh --selftest\n' >&2
  exit 2
}

# The phase's closed vocabularies, not data.
disp_vocab="host-defect core-defect content expected-hardware unknown"
outcome_vocab="fixed lead seed no-go"

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd) || exit 2
if [ -z "${ROOT:-}" ]; then
  ROOT=$(CDPATH= cd -- "$script_dir/../.." && pwd) || exit 2
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/triage.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
find="$tmp/find"
: > "$find"
fail() { printf -- '-- FAIL %s: %s\n' "$1" "$2" >> "$find"; }

# ---------------------------------------------------------------------------------------------------
# --selftest: the four must-fail stand-ins, each run through the real checker and refused by name.
# ---------------------------------------------------------------------------------------------------
st_run() {
  # <case> <ledger text> <want token+detail>
  name=$1
  text=$2
  want=$3
  printf '%s\n' "$text" > "$tmp/st-$name.ids"
  st_out=$(ROOT="$ROOT" sh "$0" "$tmp/st-$name.ids" 2>&1)
  st_rc=$?
  if [ "$st_rc" -eq 0 ] || ! printf '%s\n' "$st_out" | grep -q -F -e "$want"; then
    printf -- '-- FAIL triage-selftest-%s: %s\n' "$name" "expected '$want' and it did not appear (exit $st_rc)"
    return 1
  fi
  return 0
}

selftest() {
  st_ok=0
  st_total=4
  if st_run disposition 'S1 bogus lead evidence: none' 'triage-disposition: S1 bogus'; then
    st_ok=$((st_ok + 1))
  fi
  if st_run outcome 'S2 host-defect pass evidence: none' 'triage-outcome: S2 pass'; then
    st_ok=$((st_ok + 1))
  fi
  if st_run fix-case 'S3 host-defect fixed runner-process.no-such-case' \
      'triage-fix-case: S3 runner-process.no-such-case'; then
    st_ok=$((st_ok + 1))
  fi
  if st_run lead-evidence 'S4 content lead see-notes' 'triage-lead-evidence: S4'; then
    st_ok=$((st_ok + 1))
  fi
  if [ "$st_ok" -ne "$st_total" ]; then
    return 1
  fi
  printf -- '-- triage-selftest %s/%s\n' "$st_ok" "$st_total"
  return 0
}

if [ "$#" -ne 1 ]; then
  usage
fi
if [ "$1" = "--selftest" ]; then
  selftest
  exit $?
fi

ledger=$1
if [ ! -f "$ledger" ]; then
  printf -- '-- FAIL triage-ledger-missing: %s\n' "$ledger"
  exit 2
fi

: > "$tmp/fixed"
awk -v disp_vocab="$disp_vocab" -v outcome_vocab="$outcome_vocab" -v findfile="$find" \
    -v fixfile="$tmp/fixed" '
function member(w, list,    n, a, i) {
  n = split(list, a, " ")
  for (i = 1; i <= n; i++) if (a[i] == w) return 1
  return 0
}
function out(tok, det) { printf "-- FAIL %s: %s\n", tok, det >> findfile }
# A run of at least 64 hex digits anywhere in the token.
function hex64(t,   i, c, run) {
  run = 0
  for (i = 1; i <= length(t); i++) {
    c = substr(t, i, 1)
    if (c ~ /[0-9a-fA-F]/) { run++; if (run >= 64) return 1 }
    else run = 0
  }
  return 0
}
/^[ \t]*#/ { next }
NF == 0 { next }
{
  n = NF
  if (n < 4) { out("triage-row-form", "line " NR); next }
  id = $1
  d = $2
  o = $3
  if (id in seen) out("triage-id-dup", id)
  else seen[id] = 1
  bad_d = 0
  bad_o = 0
  if (!member(d, disp_vocab)) { out("triage-disposition", id " " d); bad_d = 1 }
  if (!member(o, outcome_vocab)) { out("triage-outcome", id " " o); bad_o = 1 }

  nf = 0
  for (i = 4; i <= n; i++) { nf++; basis[nf] = $i }

  # Privacy is judged for every outcome, before the outcome-conditional grammar.
  priv = ""
  for (i = 1; i <= nf; i++) {
    t = basis[i]
    if (substr(t, 1, 1) == "/") { priv = "absolute-path"; break }
    if (t == ".." || t ~ /^\.\.\// || t ~ /\/\.\.\// || t ~ /\/\.\.$/) { priv = "traversal"; break }
    if (t == "~" || t ~ /^~\// || index(t, "$HOME") > 0) { priv = "home"; break }
    if (hex64(t)) { priv = "digest"; break }
  }
  if (priv != "") out("triage-privacy", id " " priv)

  if (!bad_o) {
    if (o == "fixed") {
      if (nf >= 1) printf "%s %s\n", id, basis[1] >> fixfile
      else out("triage-fix-case", id " -")
    } else if (o == "lead") {
      ev = 0
      for (i = 1; i < nf; i++) if (basis[i] == "evidence:" && basis[i+1] == "none") ev = 1
      if (!ev) out("triage-lead-evidence", id)
    } else if (o == "seed") {
      if (d != "core-defect") out("triage-seed-core-defect", id)
      ev = 0; ms = 0; gt = 0
      for (i = 1; i < nf; i++) if (basis[i] == "evidence:" && basis[i+1] == "none") ev = 1
      for (i = 1; i <= nf; i++) {
        if (index(basis[i], "milestone=") == 1 && length(basis[i]) > 10) ms = 1
        if (index(basis[i], "gate=") == 1 && length(basis[i]) > 5) gt = 1
      }
      if (!ev || !ms || !gt) out("triage-seed-gate", id)
    } else if (o == "no-go") {
      gt = 0
      for (i = 1; i <= nf; i++) if (index(basis[i], "gate=") == 1 && length(basis[i]) > 5) gt = 1
      if (!gt) out("triage-no-go-gate", id)
    }
  }
}' "$ledger"

# A `fixed` basis is an existing repo-relative path under ROOT, or a registered test id (a first
# token of data/expected/*.ids or data/expected/tests/*.ids). Neither is typed here.
: > "$tmp/reg"
for f in "$ROOT"/data/expected/*.ids "$ROOT"/data/expected/tests/*.ids; do
  [ -f "$f" ] || continue
  awk '!/^#/ && NF { print $1 }' "$f"
done | sort -u > "$tmp/reg"
while IFS=' ' read -r id first; do
  [ -n "$id" ] || continue
  if [ -z "$first" ]; then
    fail triage-fix-case "$id -"
    continue
  fi
  [ -e "$ROOT/$first" ] && continue
  grep -F -x -q -e "$first" "$tmp/reg" && continue
  fail triage-fix-case "$id $first"
done < "$tmp/fixed"

rows=$(awk '!/^[ \t]*#/ && NF' "$ledger" | wc -l | tr -d ' ')
if [ -s "$find" ]; then
  sort -u "$find"
  exit 1
fi
printf -- '-- triage triage=%s\n' "$rows"
exit 0
