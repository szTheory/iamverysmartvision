---
phase: "47"
slug: "localize-missing-playfield-geometry"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| **Quick run command** | `ctest --preset dev -R '^(stic|video|runner-process)$'` |
| **Full suite command** | `sh tools/gate.sh` and `dash tools/gate.sh`, with byte-identical final gate lines |
| **Estimated runtime** | Not measured at planning time; record the first execution result |

---

## Sampling Rate

- **After every task commit:** Run the smallest affected CTest suite; use the quick command above when the task touches the complete witness path.
- **After every plan wave:** Run the full project gate in both supported shells.
- **Before `$gsd-verify-work`:** Both full gate runs must pass.
- **Max feedback latency:** Not measured at planning time; record it during the first targeted run.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 47-01-01 | 01 | 1 | VIS-01 | T-47-01 | Keep scenario execution and frame capture bounded; use project-authored content only. | runner end-to-end | `ctest --preset dev -R '^runner-process$'` | ✅ | ⬜ pending |
| 47-01-02 | 01 | 1 | VIS-01 | T-47-01 | Same-judge omission and liveness controls must fail for their named reason. | runner negative controls | `ctest --preset dev -R '^runner-process$'` | ✅ | ⬜ pending |
| 47-01-03 | 01 | 1 | VIS-01 | T-47-01 | Record measured native/callback boundaries without storing owner content or captures. | verification record | `sh tools/gate.sh` and `dash tools/gate.sh` | ✅ | ⬜ pending |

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

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency is recorded after targeted verification
- [ ] `nyquist_compliant: true` set in frontmatter after verification

**Approval:** pending
