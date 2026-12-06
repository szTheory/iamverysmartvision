---
phase: "55"
slug: "launch-a-project-owned-demo-without-content"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-06"
---

# Phase 55 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CMake/CTest; C17 test executables |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` |
| **Full suite command** | `ctest --preset dev` |
| **Estimated runtime** | Target under 30 seconds for `runner-process`; measure during the feasibility gate |

---

## Sampling Rate

- **After every task commit:** Run the quick `runner-process` command after cheap consistency checks.
- **After every plan wave:** Run `ctest --preset dev`.
- **Before `$gsd-verify-work`:** Run the full local project gate and confirm it is green.
- **Max feedback latency:** 30 seconds for the focused test; record actual timing during execution.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 55-01-01 | 01 | 1 | DEMO-01, DEMO-02 | — | Same judges accept the positive stand-in and reject blank output and injected file access; module source remains unchanged | Integration / negative control | `ctest --preset dev -R '^runner-process$'` | Partial: runner and harness exist; controls are missing | ⬜ pending |
| 55-02-01 | 01 | 2 | DEMO-01, DEMO-02, DEMO-03 | — | Exact null launch avoids path and system-directory access; bounded callbacks match the synthetic oracle; unload permits reload without another init | Integration / lifecycle | `ctest --preset dev -R '^runner-process$'` | Partial: content route exists; null launch and direct reload are missing | ⬜ pending |
| 55-03-01 | 01 | 3 | DEMO-03 | — | Metadata truthfully advertises no-content support while all other metadata pins and ordinary refusal cases remain intact | Regression / inventory | `ctest --preset dev -R '^runner-process$'` | Partial: existing metadata and refusal checks need the new behavior and pin | ⬜ pending |

*The planner assigns final task IDs, plan/wave boundaries and threat references. Keep these requirement and oracle mappings when filling those fields.*

---

## Wave 0 Requirements

- [ ] Add a test-only feasibility gate before adapter changes; demonstrate a positive demo-shaped callback passes the output judge and a blank or missing-output stand-in fails that same judge.
- [ ] Demonstrate the file-access judge rejects an injected access attempt; count frontend system-directory queries separately from intercepted module file calls.
- [ ] Keep the module source unchanged until both negative controls and the positive stand-in pass.
- [ ] If the existing runner/harness cannot judge this contract, stop before adapter implementation and record the bounded no-go plus exact reopening evidence.

---

## Manual-Only Verifications

All phase behaviors have automated verification. A GUI smoke is optional supplemental evidence and cannot replace or gate the fake-frontend checks.

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency under 30 seconds for the focused test
- [ ] `nyquist_compliant: true` set in frontmatter after the plan's requirements are satisfied

**Approval:** pending
