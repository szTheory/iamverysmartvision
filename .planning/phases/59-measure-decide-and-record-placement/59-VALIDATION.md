---
phase: "59"
slug: "measure-decide-and-record-placement"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-09"
---

# Phase 59 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest + the committed objective wrapper; shell `time` for matched A/B; no new framework |
| **Config file** | `CMakePresets.json` (`dev`, `release`); `.planning/ci-runs.tsv` for hosted medians |
| **Quick run command** | one measurement pair: focused `runner-process` alone, then suite + case, in the same shell |
| **Full suite command** | `IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset <dev|release> -R '^runner-process$' --output-on-failure` |
| **Estimated runtime** | each focused arm at its existing ~35 s baseline; 7 alternating pairs per preset |

---

## Sampling Rate

- **Per measurement pair:** record both arms' wall seconds; alternate the order across pairs.
- **After every plan wave:** re-derive the medians from the recorded rows.
- **Before `/gsd-verify-work`:** the rule is applied with every threshold recorded met or not; the decision row exists; if admitted, the gate is green with the case registered.
- **Max feedback latency:** the measurement itself is the deliverable; no per-task 15 s budget.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 59-01-01 | 01 | 1 | COV-05 | T-59-01 | Matched A/B recorded with ≥7 alternating pairs per preset | measurement | shell `time` rows in `59-MEASUREMENT.md` | ❌ W0 | ⬜ pending |
| 59-01-02 | 01 | 1 | COV-05 | T-59-02 | Value mutation: suite passes, case fails, both lines committed, source reverted | measurement | scratch build + suite + case | ❌ W0 | ⬜ pending |
| 59-02-01 | 02 | 1 | COV-05 | T-59-03 | Rule applied; decision row supersedes D57-06; home named or `declared-not-run` | records | `59-MEASUREMENT.md` + `PROJECT.md` row | ❌ W0 | ⬜ pending |
| 59-02-02 | 02 | 1 | COV-05 | T-59-04 | If admitted: registration + gate green; if not: nothing registered | integration | `sh tools/gate.sh` + inventory/token greps | ✅ existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `59-MEASUREMENT.md` — matched A/B table, value-mutation evidence, rule application, decision
- [ ] `PROJECT.md` — decision row superseding D57-06

*Existing infrastructure covers the measurement and, on admission, the registration.*

---

## Manual-Only Verifications

*All phase behaviors have automated or machine-recorded verification.*

---

## Validation Sign-Off

- [ ] All tasks have an automated verify or Wave 0 dependency
- [ ] The rule's thresholds are each recorded met or not
- [ ] Decision row present
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
