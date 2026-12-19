#!/bin/sh
# SPDX-License-Identifier: MIT
# Step claims: the claim ledger (kind claim) and the handoff ledger's grammar (EV-05).
# The handoff ledger data/expected/handoffs.ids holds one row per human-only item, four tokens:
#   <id> <handed-off|not-performed> evidence: none
# The ledger is REQUIRED (EV-05): it is this phase's deliverable, so its absence is a refusal, not
# an empty set, and a path that exists without being a readable regular file is refused with its
# own detail. Its row set is pinned too, in both directions: the id set is a property of the
# project, not of the tree, so it lives here rather than in the file's own header, which a deletion
# would take with it. The rows are read directly: the single-column inventory reader
# (tools/check/lib.cmake:75-101) appends whole lines, so it cannot parse a four-token file.
# Tokens: claim-handoff-row with a typed detail, the convention this file already uses for the
# grammar (`line <n>`, `no rows`): `no ledger` (the file is absent), `unreadable` (it exists but is
# not a readable regular file), `unknown id <id>` (a row the project does not have), `missing id
# <id>` (a project id with no row). One token with a detail keeps a control's EXPECT readable while
# each case stays distinguishable.
# The pass line also carries `handoffs=<n>`, the ledger's row count, counted from the file on every
# run so no record has to quote a figure that can go stale (the project's own rule: recompute,
# never quote). It is a STAT for a reader, not a check, and it has no control on purpose: the
# mechanism that keeps the ledger honest is the pair of pinned lists below, where a missing row, an
# extra row, a duplicate and a wrong disposition are each a named finding in both directions. A
# control of the count would prove the count rather than the ledger, and GUARDRAILS 2.4 asks a new
# control only for a new check - this step adds none.
# The step also runs tools/check/phase-records.sh: every phase record directory declares its
# validation and security state in data/expected/phase-declarations.ids, and a draft, missing or
# stale record is refused by phase number. Its pass line counts the declaration rows.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
rc=0
out=$(cmake -DROOT="$ROOT" -DKIND=claim -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out"
[ "$rc" -eq 0 ] || exit 1
stats=$(printf '%s\n' "$out" | sed -n 's/^-- claim pass records=[0-9][0-9]* //p')
[ -n "$stats" ] || exit 1

# The eight ids the project's own records already use: an H-id of a phase verification record or a
# milestone close record, or a D-id owner gate. Frozen here so the set cannot be edited away
# together with the ledger. Phase 16 added H16-1, H16-2 and H16-3, the three owner-only questions
# that phase offered as rows. Phase 20 added D10-VID-08, the STIC display-strobe and latch item
# (GUARDRAILS-v0.4 W6), so the set was nine rows and not the eight this comment was first written for.
# Phase 33 added H30-1, the one procedure no tool on a hosted runner can perform (a real frontend
# loading the build-only module). Its disposition is `handed-off`:
# the item has been offered to the owner with the procedure it needs, and a GUI plus a real
# frontend is neither hardware nor an owner-local image.
# Phase 37 added the operator-local visual check H31-1 with disposition `not-performed`.
# Phase 58 added H18-1, the owner-only P2 history-disposition handoff, with disposition `handed-off`.
# Phase 63 added H63-1, the owner-local per-frame displayed table for the reported flicker, with disposition
# `handed-off`: no tool on this host may run an owner-local game (D11), so the agent cannot produce the table; the
# owner performed the run on 2026-12-10 and the result is a lead with `evidence: none`.
# Phase 64 added H64-1, the owner Deck/ES-DE launch and first-run visibility check. The owner run was
# not performed before the v0.21.0 close, so the row reads `not-performed` (GUARDRAILS-v0.21 rule 14); it
# still needs the owner's hardware and a real frontend, so no tool on this host can perform it.
# Phase 65 added H64-2 (the owner Deck analog-disc feel and descriptor display check) and H64-3 (the
# firmware-missing UX check in a real frontend), both with disposition `not-performed`: they need the
# owner's hardware or a real frontend, so no tool on this host can perform them.
# Phase 87 added H87-1, the owner's optional look at the sixteen colours in a real frontend, with disposition
# `not-performed`; the pinned set then held seventeen ids.
# Phase 88 added H88-1, the owner's optional look at scrolling in a real frontend, with disposition
# `not-performed`; the pinned set then held eighteen ids.
# Phase 92 added H90-1, the flicker probe packet's one-command owner run on the Deck, with disposition
# `not-performed`: the packet exists and the run has not been performed, and the pinned set now holds
# nineteen ids.
# Phase 96 added H96-1, the physical Xbox labels (View+A -> keypad 1, Menu -> Enter, D-pad -> disc) as a
# single-setup observation, with disposition `not-performed`: the labels are recorded and the one
# physical confirmation has not been performed, and the pinned set now holds twenty ids.
# Phase 97 added H97-1, the owner-content sweep run over the owner's own images as a single local
# observation, with disposition `not-performed`: the packet exists and the run has not been
# performed, and the pinned set now holds twenty-one ids.
HANDOFF_IDS='H7-1 H7-2 H8-3 D10 D11 H16-1 H16-2 H16-3 D10-VID-08 H30-1 H31-1 H18-1 H63-1 H64-1 H64-2 H64-3 H87-1 H88-1 H90-1 H96-1 H97-1'
# The disposition each id carries, pinned here for the same reason the id set is: a row with the
# right id and the wrong disposition reads as a performed handoff that nobody performed, and the
# ledger is the only place a later milestone looks. Edit both lists together or not at all.
HANDOFF_DISP='H7-1=handed-off H7-2=handed-off H8-3=handed-off D10=not-performed D11=not-performed H16-1=handed-off H16-2=handed-off H16-3=handed-off D10-VID-08=not-performed H30-1=handed-off H31-1=not-performed H18-1=handed-off H63-1=handed-off H64-1=handed-off H64-2=not-performed H64-3=not-performed H87-1=not-performed H88-1=not-performed H90-1=not-performed H96-1=not-performed H97-1=not-performed'
hled="$ROOT/data/expected/handoffs.ids"

hb=$(mktemp "${TMPDIR:-/tmp}/claims.XXXXXX") || exit 1
trap 'rm -f "$hb"' EXIT
trap 'exit 1' HUP INT TERM
if [ ! -e "$hled" ]; then
  printf -- '-- FAIL claim-handoff-row: no ledger (data/expected/handoffs.ids)\n'
  exit 1
fi
if [ ! -f "$hled" ] || [ ! -r "$hled" ]; then
  printf -- '-- FAIL claim-handoff-row: unreadable (data/expected/handoffs.ids)\n'
  exit 1
fi
if ! awk '
    /^[[:space:]]*#/ { next }
    NF == 0 { next }
    {
      rows++
      if (NF != 4) { print "-- FAIL claim-handoff-row: line " NR; next }
      if ($2 != "handed-off" && $2 != "not-performed") {
        print "-- FAIL claim-handoff-row: line " NR; next
      }
      if ($3 != "evidence:" || $4 != "none") {
        print "-- FAIL claim-handoff-row: line " NR
      }
    }
    END { if (rows == 0) print "-- FAIL claim-handoff-row: no rows" }
  ' "$hled" > "$hb"; then
  cat "$hb"
  printf -- '-- FAIL claim-handoff-row: unreadable (data/expected/handoffs.ids)\n'
  exit 1
fi
cat "$hb"
[ -s "$hb" ] && exit 1
# The row set, both directions, only once the grammar is clean: a malformed row already fails the
# step, and one finding per ledger is enough to refuse it.
if ! awk -v want="$HANDOFF_IDS" -v disp="$HANDOFF_DISP" '
    BEGIN {
      n = split(want, w, " "); for (i = 1; i <= n; i++) pin[w[i]] = 1
      m = split(disp, d, " "); for (i = 1; i <= m; i++) { split(d[i], kv, "="); want_disp[kv[1]] = kv[2] }
    }
    /^[[:space:]]*#/ { next }
    NF == 0 { next }
    {
      if ($1 in seen) { print "-- FAIL claim-handoff-row: duplicate id " $1; next }
      if (!($1 in seen)) ord[++nr] = $1; seen[$1] = 1
      if (($1 in want_disp) && $2 != want_disp[$1]) {
        print "-- FAIL claim-handoff-row: disposition " $1 " is " $2 ", pinned " want_disp[$1]
      }
    }
    END {
      for (i = 1; i <= nr; i++) if (!(ord[i] in pin)) print "-- FAIL claim-handoff-row: unknown id " ord[i]
      for (i = 1; i <= n; i++) if (!(w[i] in seen)) print "-- FAIL claim-handoff-row: missing id " w[i]
    }
  ' "$hled" > "$hb"; then
  cat "$hb"
  printf -- '-- FAIL claim-handoff-row: unreadable (data/expected/handoffs.ids)\n'
  exit 1
fi
cat "$hb"
[ -s "$hb" ] && exit 1
# The row count is the file's, read with the same predicate the grammar pass uses for a row (a
# non-comment line with fields), and appended after the hook's own stats rather than inserted into
# the captured string, so the hook's token order stays byte-identical.
handoff_rows=$(awk '/^[[:space:]]*#/ { next } NF == 0 { next } { n++ } END { print n + 0 }' "$hled")

# The retro security records (REL-04, plan 66-04). `data/expected/security-phases.ids` lists one
# record path per line; `m` is its non-comment, non-blank row count (awk, never `grep -c .`, which
# counts the header) and `n` is how many of those records satisfy the open-risk rule. A record whose
# frontmatter `threats_open:` is not 0 and which carries no named `accepted_risk:` line is refused
# by name. Root `SECURITY.md` must carry each required heading exactly once and one statement token
# per heading; a missing heading or statement is refused with its heading (and token) named. The
# count rides the existing `claims` pass line; no new step is added.
sec_fail=0
secinv="$ROOT/data/expected/security-phases.ids"
if [ ! -f "$secinv" ]; then
  printf -- '-- FAIL security-inventory-missing: data/expected/security-phases.ids\n'
  exit 1
fi
sec_m=$(awk '!/^#/ && NF' "$secinv" | wc -l | tr -d ' ')
sec_n=0
if [ -d "$ROOT/.planning/milestones" ]; then
  while IFS= read -r sec_rec || [ -n "$sec_rec" ]; do
    case $sec_rec in ''|'#'*) continue ;; esac
    sec_file="$ROOT/$sec_rec"
    if [ ! -f "$sec_file" ]; then
      printf -- '-- FAIL security-record-missing: %s\n' "$sec_rec"
      sec_fail=1
      continue
    fi
    sec_open=$(sed -n 's/^threats_open:[[:space:]]*//p' "$sec_file" | head -n 1 | tr -d ' \r')
    if [ "$sec_open" != "0" ]; then
      sec_acc=$(sed -n 's/^accepted_risk:[[:space:]]*//p' "$sec_file" | head -n 1 | tr -d ' \r')
      if [ -z "$sec_acc" ]; then
        printf -- '-- FAIL security-record-open: %s\n' "$sec_rec"
        sec_fail=1
        continue
      fi
    fi
    sec_n=$((sec_n + 1))
  done < "$secinv"
else
  # CI checks out the public tree without the private planning submodule. The record check is a
  # local/full-gate check; the public run prints the absence instead of a false pass or failure.
  printf -- '-- claims security: absent (private planning submodule not checked out)\n'
  sec_n=absent
  sec_m=absent
fi

secpol="$ROOT/SECURITY.md"
sec_policy_heading() {
  _h=$1
  if [ ! -f "$secpol" ]; then
    printf -- '-- FAIL security-policy-missing: %s\n' "$_h"
    sec_fail=1
    return 1
  fi
  _c=$(grep -c -x -F -e "$_h" "$secpol" 2> /dev/null || : )
  [ -n "$_c" ] || _c=0
  if [ "$_c" -ne 1 ]; then
    printf -- '-- FAIL security-policy-missing: %s\n' "$_h"
    sec_fail=1
    return 1
  fi
  return 0
}
sec_policy_token() {
  _h=$1
  _t=$2
  if [ ! -f "$secpol" ] || ! grep -q -F -e "$_t" "$secpol"; then
    printf -- '-- FAIL security-policy-statement-missing: %s (%s)\n' "$_h" "$_t"
    sec_fail=1
  fi
}
sec_policy_heading '## Supported versions'
sec_policy_heading '## Reporting a vulnerability'
sec_policy_heading '## Scope'
sec_policy_heading '## Builds and checksums'
sec_policy_heading '## Firmware and content'
sec_policy_heading '## Network, subprocess and privilege'
sec_policy_token '## Supported versions' '0.10.x'
sec_policy_token '## Reporting a vulnerability' 'private vulnerability reporting'
sec_policy_token '## Scope' 'core'
sec_policy_token '## Scope' 'runner'
sec_policy_token '## Scope' 'libretro'
sec_policy_token '## Scope' 'installer'
sec_policy_token '## Builds and checksums' 'unsigned'
sec_policy_token '## Builds and checksums' 'SHA256SUMS'
sec_policy_token '## Firmware and content' 'EXEC'
sec_policy_token '## Firmware and content' 'GROM'
sec_policy_token '## Network, subprocess and privilege' 'sudo'

# The phase-record declarations (GATE-03, GATE-04, D-121). Its lines print before the claims pass
# line, which stays last.
sh "$CHECK_DIR/phase-records.sh" || sec_fail=1

[ "$sec_fail" -eq 0 ] || exit 1
printf -- '-- claims pass %s handoffs=%s security=%s/%s\n' "$stats" "$handoff_rows" "$sec_n" "$sec_m"
