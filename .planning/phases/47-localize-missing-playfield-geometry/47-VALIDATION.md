---
phase: "47"
slug: "localize-missing-playfield-geometry"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-04"
---

# Phase 47 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CTest/CMake suites and project gate scripts |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `sh "${IVS_PHASE47_TMP:?}/probe.sh" baseline`, `sh "${IVS_PHASE47_TMP:?}/probe.sh" witness`, and `sh "${IVS_PHASE47_TMP:?}/probe.sh" verify-result` |
| **Full suite command** | Run `sh tools/gate.sh` and `dash tools/gate.sh` sequentially, with byte-identical final gate lines |
| **Measured feedback** | First baseline report arrived 12m 39s after task scratch setup; paired runner witness completed 23m 56s after setup; callback pair completed 33m 10s after setup. |

---

## Sampling Rate

- **After every task commit:** Run that task's `probe.sh` mode; the witness task runs both positive and negative controls under one judge.
- **After every plan wave:** Run the full project gate in both supported shells.
- **Before `$gsd-verify-work`:** Both full gate runs must pass.
- **Max feedback latency:** Not measured at planning time; record it during the first targeted run.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 47-01-01 | 01 | 1 | VIS-01 | T-47-01, T-47-02 | Keep scenario execution and frame capture bounded; use project-authored content only. | baseline runner probe | `sh "${IVS_PHASE47_TMP:?}/probe.sh" baseline` | ✅ | ✅ pass — 25/25 assertions, one delivered frame, 15,296 video bytes |
| 47-01-02 | 01 | 1 | VIS-01 | T-47-01, T-47-02 | Same-judge omission and liveness controls must fail for their named reason. | paired runner probe | `sh "${IVS_PHASE47_TMP:?}/probe.sh" witness` | ✅ | ✅ pass — positive 35/35; six GROM omission failures; stalled marker rejected |
| 47-01-03 | 01 | 1 | VIS-01 | T-47-02 | Record measured native/callback boundaries without storing owner content or captures. | evidence and gate checks | `sh "${IVS_PHASE47_TMP:?}/probe.sh" verify-result`<br>`git diff --check "${IVS_PHASE47_BASE:?}" HEAD`<br>`sh tools/hygiene.sh --tree`<br>`sh tools/gate.sh`<br>`dash tools/gate.sh` | ✅ | ✅ pass — result/report reconciliation passed; tree hygiene passed; both gates passed with identical lines |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing CTest, CMake, runner and gate infrastructure covers the phase requirement; no new framework or dependency is needed.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Reproduce the owner's original BurgerTime scene | VIS-01 | Exact-title evidence uses owner-local content under D11 and applicable rights boundaries. This phase must remain honest about the gap. | No owner action is needed to complete the authored investigation; record that title-specific behavior remains unverified and name the evidence that would reopen it. |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency is recorded after targeted verification
- [x] `nyquist_compliant: true` set in frontmatter after final verification

**Approval:** Automated verification complete. The title-specific visual behavior remains unverified as recorded in the result.

## Validation Audit 2026-12-05

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
