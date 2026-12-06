---
phase: "54"
slug: "audit-diagnostic-coverage-and-independent-oracles"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-05"
---

# Phase 54 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake/CTest and line-based test inventories; Phase 54 does not execute project tests or the emulator. |
| **Config file** | `tests/CMakeLists.txt` (existing runner/test registration only) |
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
| 54-01-01 | 54-01 | 1 | DIAG-01 | T-54-01 | Source evidence is read at a pinned commit; row content is treated as data. | artifact trace | `54-01-PLAN.md` Task 1 `<verify><automated>` (C87 `jq -e` trace) | ⬜ pending | ⬜ pending |
| 54-01-02 | 54-01 | 1 | DIAG-01 | T-54-01 | Exact census, unique IDs, tracked paths and anchored joins are checked against the pin. | artifact consistency | `54-01-PLAN.md` Task 2 `<verify><automated>` (`CHECK_COVERAGE`) | ⬜ pending | ⬜ pending |
| 54-02-01 | 54-02 | 2 | DIAG-01 | T-54-02 | Outcome is phase-local, exclusive, pinned and records no runtime evidence. | artifact consistency | `54-02-PLAN.md` Task 1 `<verify><automated>` (`CHECK_OUTCOME`) | ⬜ pending | ⬜ pending |
| 54-02-02 | 54-02 | 2 | DIAG-01 | T-54-02 | Traceability and phase routing agree with the selected outcome; audited source paths remain pinned. | artifact consistency | `54-02-PLAN.md` Task 2 `<verify><automated>` (`CHECK_ROUTE`) | ⬜ pending | ⬜ pending |

---

## Wave 0 Requirements

Existing JSON ledgers and installed `jq`, `rg`, and `node` cover this audit. No test framework, dependency, or project code setup is required.

---

## Manual-Only Verifications

No owner-only verification is required. Phase verification includes agent review of each proposed source/assertion join; there is no physical, subjective display/audio, or owner-media procedure in scope.

---

## Validation Sign-Off

- [ ] All plan tasks have an automated artifact check or an explicit source-review check.
- [ ] Sampling continuity: no 3 consecutive tasks without verification.
- [ ] No Wave 0 installation or missing dependency remains.
- [ ] No watch-mode flags.
- [ ] Structural feedback latency is under 1 second.
- [ ] Per-task source-review disposition is recorded in the plan summaries.
- [ ] `nyquist_compliant: true` set in frontmatter after validation.

**Approval:** pending
