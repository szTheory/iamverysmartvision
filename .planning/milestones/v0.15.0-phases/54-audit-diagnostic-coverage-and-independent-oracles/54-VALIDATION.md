---
phase: "54"
slug: "audit-diagnostic-coverage-and-independent-oracles"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
---

# Phase 54 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Plan-embedded `jq` and Node artifact checks; CMake/CTest and project tests are out of scope for Phase 54. |
| **Config file** | Inline checks in `54-01-PLAN.md` and `54-02-PLAN.md`; no test configuration added. |
| **Quick run command** | `jq -e --slurpfile d data/discrepancies.json --slurpfile c data/claims.json '(.discrepancies|map(.id)|sort) as $md | (.claims|map(.id)|sort) as $mc | ($d[0].discrepancies|map(.id)|sort) as $ed | ($c[0].claims|map(.id)|sort) as $ec | ($md==$ed) and ($mc==$ec) and (($md|unique|length)==($md|length)) and (($mc|unique|length)==($mc|length))' .planning/phases/54-audit-diagnostic-coverage-and-independent-oracles/54-COVERAGE-MAP.json` |
| **Full suite command** | Not applicable: this phase is a read-only repository evidence audit. Run the exact-set consistency check and inspect every candidate's registered assertion and oracle lineage. |
| **Estimated runtime** | Under 1 second for the exact-set check; source review time depends on candidate count. |

---

## Sampling Rate

- **After each census batch:** Run the exact-set check when the map is complete; before then, compare the batch's extracted IDs with its source ledger.
- **After the plan wave:** Recompute the full discrepancy/claim ID sets and review all source joins, coverage labels, and candidate/no-go fields.
- **Before `$gsd-verify-work`:** Complete the exact-set check and full source review; no CMake/CTest, fixture build, ROM, or emulator command is in scope.
- **Max feedback latency:** 1 second for the structural check; source review is bounded by the candidate set.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 54-01-01 | 54-01 | 1 | DIAG-01 | T-54-01 | Source evidence is read at a pinned commit; row content is treated as data. | artifact trace | `54-01-PLAN.md` Task 1 `<verify><automated>` (C87 `jq -e` trace) | N/A — inline command | ✅ green |
| 54-01-02 | 54-01 | 1 | DIAG-01 | T-54-01 | Exact census, unique IDs, tracked paths and anchored joins are checked against the pin. | artifact consistency | `54-01-PLAN.md` Task 2 `<verify><automated>` (`CHECK_COVERAGE`) | N/A — inline command | ✅ green* |
| 54-02-01 | 54-02 | 2 | DIAG-01 | T-54-02 | Outcome is phase-local, exclusive, pinned and records no runtime evidence. | artifact consistency | `54-02-PLAN.md` Task 1 `<verify><automated>` (`CHECK_OUTCOME`) | N/A — inline command | ✅ green |
| 54-02-02 | 54-02 | 2 | DIAG-01 | T-54-02 | Traceability and phase routing agree with the selected outcome; audited source paths remain pinned. | artifact consistency | `54-02-PLAN.md` Task 2 `<verify><automated>` (`CHECK_ROUTE`) | N/A — inline command | ✅ green |

---

*The `CHECK_COVERAGE` run is recorded as passing in the plan summary with dropped-row, duplicate-row, and dangling-ID falsifiers. The dangling-ID falsifier needed its matching oracle ID changed in memory as well, so the checker reached the intended unknown-inventory-ID assertion. No plan or map file was changed for that adjustment; see the audit record below.*

---

## Validation Audit

**Result:** Nyquist-compliant for the Phase 54 source-audit exit. All four tasks have an effective automated artifact check and recorded source review. No test files were added because the phase verifies a pinned evidence audit, not emulator behavior.

- **54-01-01:** The C87 `jq` crosswalk check passed in the plan summary and in the post-wave check. The exact all-ID-set `jq` check in this validation map also passed in 0.029 seconds.
- **54-01-02:** The Node coverage verifier passed for all 139 rows, 2,051 test links, 672 unique registered IDs and 437 profile-dependency joins. Dropped-row and duplicate-row falsifiers failed at their intended checks. For the dangling-ID falsifier, the matching oracle ID was changed in memory so the verifier reached the intended unknown-inventory-ID assertion. This adjustment is recorded in the summary; no plan or map change was made for it.
- **54-02-01:** The exact `CHECK_OUTCOME` command passed in a post-wave rerun: the no-go is exclusive, phase-local, matches the map pin and records `Runtime evidence: not run`. The Plan 54-02 summary's first verification bullet is misattributed to the C87 check; this row relies on the exact post-wave outcome rerun.
- **54-02-02:** The exact `CHECK_ROUTE` command passed in the plan summary and post-wave rerun. It confirms DIAG-01 links, the dropped Phase 55/DIAG-02 route, and that audited source paths still match the pin.
- **Source review:** Plan 54-01 records review of source and judge anchors, profile joins and all 139 rows. Plan 54-02 records the candidate-by-candidate no-go rationale and reopening evidence. These are source-review results, not runtime claims.
- No project tests, builds, emulator runs, generated guest images, external operations, network activity, or owner-only UAT were performed, as required by the phase boundary. Normal Phase 54 verification passed on 2026-12-06; DIAG-01 is complete.

---

## Wave 0 Requirements

Existing JSON ledgers and installed `jq`, `rg`, and `node` cover this audit. No test framework, dependency, or project code setup is required; Wave 0 is complete.

---

## Manual-Only Verifications

No owner-only verification is required. Phase verification includes agent review of each proposed source/assertion join; there is no physical, subjective display/audio, or owner-media procedure in scope.

---

## Validation Sign-Off

- [x] All plan tasks have an automated artifact check or an explicit source-review check.
- [x] Sampling continuity: no 3 consecutive tasks without verification.
- [x] No Wave 0 installation or missing dependency remains.
- [x] No watch-mode flags.
- [x] Structural feedback latency is under 1 second (the exact-set check took 0.029 seconds).
- [x] Per-task source-review disposition is recorded in the plan summaries.
- [x] `nyquist_compliant: true` set in frontmatter after validation.

**Approval:** approved 2026-12-06

## Validation Audit 2026-12-06

| Metric | Count |
|---|---|
| Gaps found | 4 |
| Resolved | 4 |
| Escalated | 0 |
