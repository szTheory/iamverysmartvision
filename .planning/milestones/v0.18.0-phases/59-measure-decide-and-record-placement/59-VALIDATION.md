---
phase: "59"
slug: "measure-decide-and-record-placement"
status: validated
nyquist_compliant: true
wave_0_complete: true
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
| 59-01-01 | 01 | 1 | COV-05 | T-59-02 | One dev matched pair recorded; protocol fixed; no suite edit | measurement | `59-MEASUREMENT.md` protocol + one 11-field dev row | ❌ W0 | ✅ green |
| 59-01-02 | 01 | 1 | COV-05 | T-59-02, T-59-03 | 7+7 alternating pairs; medians/max and hosted window derived by command; d_cpu-based projection | measurement | derived-block and projection recompute in `59-MEASUREMENT.md` | ❌ W0 | ✅ green |
| 59-01-03 | 01 | 1 | COV-05 | T-59-01 | Named mutation: mutated suite passes (`failed=0`, exit 0) and case fails at `initial`/`beacon-move`; adapter restored | measurement | labelled mutated-run lines + empty adapter diff | ❌ W0 | ✅ green |
| 59-02-01 | 02 | 2 | COV-05 | T-59-04 | Rule applied threshold by threshold; D59-01 `figures:` recomputed and matched | records | recompute raw medians/hosted/threshold/projection vs derived lines and D59-01 figures | ❌ W0 | ✅ green |
| 59-02-02 | 02 | 2 | COV-05 | T-59-05, T-59-06 | Admitted: case wired before the `libretro-cases` view and gate green; declared-not-run: nothing registered | integration | `sh tools/gate.sh` + `dash tools/gate.sh` + inventory/token/order greps | ✅ existing | ✅ green |
| 59-02-03 | 02 | 2 | COV-05 | T-59-05, T-59-06 | Four promotion controls proven on the new id, or recorded not applicable | integration | token-drop scratch check + `libretro-cases=17/17` | ✅ existing | ✅ green |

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

- [x] All tasks have an automated verify or Wave 0 dependency
- [x] The rule's thresholds are each recorded met or not
- [x] Decision row present
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-09

---

## Validation Audit 2026-12-09

Every task's automated verify was executed by its executor and independently re-run by the phase
verifier (`59-VERIFICATION.md`, 8/8 applicable must-haves verified):

| Task | Verify executed | Observed |
|------|-----------------|----------|
| 59-01-01 | protocol + one 11-field dev row | recorded |
| 59-01-02 | derived block and projection recompute | medians/max pooled 3.24; prototype 202.37, all recomputed |
| 59-01-03 | labelled mutated-run lines + empty adapter diff | `failed=5`, exit 8; `git diff --exit-code` clean |
| 59-02-01 | recompute raw medians/hosted/threshold/projection vs D59-01 figures | all match |
| 59-02-02 | gate + inventory/token/order greps | `gate: PASS`; nothing registered |
| 59-02-03 | promotion controls | recorded `not-applicable: no case is registered` |

Gaps found 0 / Resolved n/a / Escalated 0. The phase is records-only (`declared-not-run`); no
implementation code was added.
