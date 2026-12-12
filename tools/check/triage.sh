#!/bin/sh
# SPDX-License-Identifier: MIT
# The symptom-triage ledger's closed vocabulary (plan 69-02, TRI-01, TRI-02, T-69-04, T-69-05,
# T-69-06). Not a gate step: called by the existing `state` step, exactly as
# tools/check/deck-tables.sh is called by runner-process.deck.tables.
# Usage: sh triage.sh <ledger>
#   Any other form is a usage error (exit 2).
#
# WHAT IT CHECKS (one `-- FAIL <token>: <detail>` line per defect):
#   a data row with fewer than four fields             -> triage-row-form: line <n>
#   a disposition outside the closed five              -> triage-disposition: <id> <word>
#   an outcome outside the closed four                 -> triage-outcome: <id> <word>
#   a symptom id seen twice                            -> triage-id-dup: <id>
#
# The dispositions and outcomes are script constants, never data. A row is parsed by awk with
# quoted variables and no eval; comment and blank lines are skipped. Stat before open: a folder,
# a FIFO or a dangling path is refused by name and never opened.
# Pass: -- triage triage=<n>, where <n> is the non-comment, non-blank data-row count.
# Exit: 0 pass, 1 a finding, 2 a usage error or a missing/invalid ledger.
LC_ALL=C; export LC_ALL

usage() {
  printf 'usage: sh triage.sh <ledger>\n' >&2
  exit 2
}

# The phase's closed vocabularies, not data.
disp_vocab="host-defect core-defect content expected-hardware unknown"
outcome_vocab="fixed lead seed no-go"

if [ "$#" -ne 1 ]; then
  usage
fi
ledger=$1
if [ ! -f "$ledger" ]; then
  printf -- '-- FAIL triage-ledger-missing: %s\n' "$ledger"
  exit 2
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/triage.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
find="$tmp/find"
: > "$find"
fail() { printf -- '-- FAIL %s: %s\n' "$1" "$2" >> "$find"; }

awk -v disp_vocab="$disp_vocab" -v outcome_vocab="$outcome_vocab" -v findfile="$find" '
function member(w, list,    n, a, i) {
  n = split(list, a, " ")
  for (i = 1; i <= n; i++) if (a[i] == w) return 1
  return 0
}
function out(tok, det) { printf "-- FAIL %s: %s\n", tok, det >> findfile }
/^[ \t]*#/ { next }
NF == 0 { next }
{
  if (NF < 4) { out("triage-row-form", "line " NR); next }
  id = $1
  if (id in seen) out("triage-id-dup", id)
  else seen[id] = 1
  if (!member($2, disp_vocab)) out("triage-disposition", id " " $2)
  if (!member($3, outcome_vocab)) out("triage-outcome", id " " $3)
}' "$ledger"

rows=$(awk '!/^[ \t]*#/ && NF' "$ledger" | wc -l | tr -d ' ')
if [ -s "$find" ]; then
  sort -u "$find"
  exit 1
fi
printf -- '-- triage triage=%s\n' "$rows"
exit 0
