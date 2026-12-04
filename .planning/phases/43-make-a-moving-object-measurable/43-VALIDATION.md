---
phase: "43"
slug: "make-a-moving-object-measurable"
status: draft
nyquist_compliant: true
wave_0_complete: true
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
| 43-01-T1 | 43-01 | 1 | PLAY-03 | T-43-01 | Author-attested manifests and fresh positive runner evidence | Manifest + process integration | See 43-01 Task 1 `<verify>` | Existing manifest and runner tools | ⬜ pending |
| 43-01-T2 | 43-01 | 1 | PLAY-03 | T-43-02, T-43-03 | Bound runner execution; each suppression keeps independent predicates live | Process integration + negative controls | See 43-01 Task 2 `<verify>` | Existing `runner-process` CTest | ⬜ pending |
| 43-02-T1 | 43-02 | 2 | PLAY-03 | T-43-04 | Exact append-only rows preserve malformed-requirement refusals | Scoped controls | `sh tools/check/run-controls.sh` with the two named controls | Existing control runner | ⬜ pending |
| 43-02-T2 | 43-02 | 2 | PLAY-03 | T-43-05 | Local count pins derive from each uncovered-requirement overlay | Scoped controls | `sh tools/check/run-controls.sh` with the two named controls | Existing control runner | ⬜ pending |
| 43-03-T1 | 43-03 | 2 | PLAY-03 | T-43-06, T-43-07 | Uncovered-gate and unknown-ID findings retain their exact causes and pins | Scoped controls | `sh tools/check/run-controls.sh` with the named controls | Existing control runner | ⬜ pending |
| 43-03-T2 | 43-03 | 2 | PLAY-03 | T-43-06, T-43-07 | Phase 5/6 unknown-ID findings retain their exact causes and pins | Scoped controls | `sh tools/check/run-controls.sh` with the named controls | Existing control runner | ⬜ pending |
| 43-04-T1 | 43-04 | 2 | PLAY-03 | T-43-11 | Phase 7 uncovered-requirement finding remains intact | Scoped controls | `sh tools/check/run-controls.sh` with the named control | Existing control runner | ⬜ pending |
| 43-05-T1 | 43-05 | 2 | PLAY-03 | T-43-08 | Good-tree requirement mirrors and derived 60/73 pin agree | Good-tree checker | `sh tools/check/steps/important-gates.sh` on the good tree | Existing important-gates checker | ⬜ pending |
| 43-05-T2 | 43-05 | 2 | PLAY-03 | T-43-09 | Stale overlay remains exactly one row short with no local pin | Scoped controls | `sh tools/check/run-controls.sh` with stale-count control | Existing control runner | ⬜ pending |
| 43-05-T3 | 43-05 | 2 | PLAY-03 | T-43-08, T-43-10 | Main requirement row resolves the judge; all ten controls and full gate pass on one commit | Registry integration + full gate | `sh tools/check/run-controls.sh`; `sh tools/gate.sh` | Existing control runner and gate | ⬜ pending |

Task IDs and threat references mirror the five Phase 43 plans. Exact commands,
assertions, and failure signals are recorded in each task's `<verify>` block.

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

- [x] All plan tasks have an automated `<automated>` verify command.
- [x] Sampling continuity: no 3 consecutive tasks without automated verification.
- [x] Wave 0 covers all missing infrastructure references.
- [x] No watch-mode flags.
- [x] `nyquist_compliant: true` after the plan and validation map are reconciled.

**Approval:** Owner-authorized through `$gsd-autonomous`; the independent plan checker passed.
