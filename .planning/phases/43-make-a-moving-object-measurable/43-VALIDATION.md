---
phase: "43"
slug: "make-a-moving-object-measurable"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-03"
---

# Phase 43 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake/CTest and TAP-producing shell harness |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `cmake --build --preset dev && ctest --preset dev -R runner-process` |
| **Full suite command** | `sh tools/gate.sh` |
| **Estimated runtime** | Not measured for this phase; each real runner process retains its 60-second watchdog |

---

## Sampling Rate

- **After every task commit:** Run the quick dev build and `runner-process` CTest above.
- **After every plan wave:** Run the full gate, which covers the dev and release presets and inventory checks.
- **Before phase verification:** The full gate must be green on the final implementation commit.
- **Max feedback latency:** A single runner process is bounded at 60 seconds; total build and suite time must be measured during execution.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| Assigned by plan | Phase 43 | All | PLAY-03 | Per-plan threat model | Keep generated images build-only and execution bounded; validate the fixture and same-judge stand-ins | Process integration + negative controls | `cmake --build --preset dev && ctest --preset dev -R runner-process` | Existing suite; extend in phase | ⬜ pending |

Task-level rows and threat IDs will be filled from the reviewed plans before
execution begins.

---

## Wave 0 Requirements

Existing CMake/CTest, the `runner-process` suite, fixture manifests and
inventory checkers cover this phase. No new test framework or Wave 0 test file
is required.

---

## Manual-Only Verifications

No manual verification is a Phase 43 exit criterion. D10 physical measurement
and D11 owner-local EXEC/GROM runs remain unperformed hard stops outside this
phase's acceptance.

---

## Validation Sign-Off

- [ ] All plan tasks have an automated `<automated>` verify command.
- [ ] Sampling continuity: no 3 consecutive tasks without automated verification.
- [ ] Wave 0 covers all missing infrastructure references.
- [ ] No watch-mode flags.
- [ ] `nyquist_compliant: true` after the plan and validation map are reconciled.

**Approval:** pending
