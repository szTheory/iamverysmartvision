---
phase: "56"
slug: "prove-beacon-catch-through-the-dynamically-loaded-module"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-07"
---

# Phase 56 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest; no new framework or dependency |
| **Config file** | `tests/CMakeLists.txt` |
| **Quick run command** | `ctest --preset dev -R '^runner-process$' --output-on-failure` |
| **Full suite command** | `sh tools/gate.sh` followed by `dash tools/gate.sh` |
| **Estimated runtime** | Focused runner-process baseline was 34.90 seconds; remeasure after changes |

---

## Sampling Rate

- **After every task commit:** Run the focused command for changes to the module probe or runner-process path; for planning-only commits, run the relevant GSD consistency checks.
- **After every plan wave:** Run `ctest --preset dev -R '^runner-process$' --output-on-failure`; after implementation, run both shell forms of the local fast gate.
- **Before `$gsd-verify-work`:** Focused integration and both local gate forms must be green; run the approved workflow-shape and Ubuntu-substance checks before any hosted push.
- **Max feedback latency:** Keep the positive and each control under the existing process watchdog; measure the full focused runner after changes and review any increase against the recorded 34.90-second baseline.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 56-01-01 | 01 | 1 | PLAY-04 | T-56-01 / — | Generated project content only; no hidden memory/debug observation | Static derivation | Source/profile review; no positive run until the schedule and callback predicates are frozen | ❌ W0 | ⬜ pending |
| 56-01-02 | 01 | 1 | PLAY-04 | T-56-01 / — | Bounded ordinary-content session with separately recorded input, callback delivery, XRGB and PCM | Integration feasibility | Disposable task-scratch probe; positive plus same-judge live controls; each session watchdog-bounded | ❌ W0 | ⬜ pending |
| 56-02-01 | 02 | 2 | PLAY-04 | T-56-01 / — | Recurring checks use manifested project fixtures and retain a live falsifier for every acceptance predicate | Integration / negative control | `ctest --preset dev -R '^runner-process$' --output-on-failure` | ❌ W0 | ⬜ pending |
| 56-02-02 | 02 | 2 | PLAY-04 | T-56-01 / — | Phase 55 contracts and build-only packaging remain intact | Regression / consistency | `sh tools/gate.sh` and `dash tools/gate.sh` | ✅ existing | ⬜ pending |

---

## Wave 0 Requirements

Existing infrastructure covers this phase: the dynamic fake frontend, `ivs_libretro_probe`, CMake/CTest `runner-process` registration, and the existing watchdog. The feasibility driver and generated content remain disposable until feasibility passes. No new dependency or framework installation is planned.

---

## Manual-Only Verifications

All phase behaviors have automated verification. No human UAT, GUI check, owner media, physical measurement, or external emulator is in scope.

---

## Validation Sign-Off

- [ ] All tasks have automated verification or a defined planning-only review.
- [ ] Every positive objective predicate has a live same-judge stand-in that makes it fail.
- [ ] Suppressed-input, guest-progress-stall, video omission/blanking, and audio omission/blanking controls retain callback liveness and their required other output lane.
- [ ] No three consecutive implementation tasks lack automated verification.
- [ ] No watch-mode flags.
- [ ] `nyquist_compliant: true` set in frontmatter after phase validation.

**Approval:** pending
