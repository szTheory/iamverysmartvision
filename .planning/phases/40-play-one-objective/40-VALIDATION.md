---
phase: "40"
slug: "play-one-objective"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-02"
---

# Phase 40 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CTest with existing shell TAP suites |
| **Config file** | `CMakePresets.json`; `tests/CMakeLists.txt` registers the existing `runner-process` case |
| **Quick run command** | `ctest --preset dev -R '^(asm|runner-process)$'` after the preset is built |
| **Full suite command** | `sh tools/gate.sh` (existing dev and release gate) |
| **Estimated runtime** | ~185 seconds, the recomputed median `total_s` from the last five hosted gate rows in `.planning/ci-runs.tsv`; local Phase 40 runtime is not measured yet |

---

## Sampling Rate

- **After fixture source/listing changes:** Run `ctest --preset dev -R '^asm$'`.
- **After scenario and runner-process changes:** Run `ctest --preset dev -R '^runner-process$'`.
- **Before `$gsd-verify-work`:** Run `sh tools/gate.sh`; the phase must leave the existing full gate green.
- **Max feedback latency:** Keep the targeted runner-process run within the existing 60-second watchdog; the hosted gate median is a baseline only, not a local timing claim.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 40-01-01 | 01 | 1 | PLAY-02 | T-40-01, T-40-02 | Guest execution stays within declared tick/wall bounds; input, state, video, PSG and raw samples are observed independently | bounded scenario trace | `build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/beacon-catch-objective.ivss` | Built by task 1; scenario is new | ⬜ pending |
| 40-01-02 | 01 | 1 | PLAY-02 | T-40-03, T-40-SC | Only project-authored fixture bytes and existing build tools are recorded and used | provenance and source regeneration | `ctest --preset dev -R '^asm$'` | Existing suite; new source/listing registration required | ⬜ pending |
| 40-02-01 | 02 | 2 | PLAY-02 | T-40-04, T-40-05, T-40-06 | Isolated same-judge stand-ins fail for their intended observation while the positive report remains intact | runner-process integration | `ctest --preset dev -R '^runner-process$'` | Existing suite; new scenario/test registration required | ⬜ pending |
| 40-02-02 | 02 | 2 | PLAY-02 | T-40-06 | Both presets and frozen inventories reconcile without changing protected surfaces | full gate | `sh tools/gate.sh` | Existing gate | ⬜ pending |

---

## Wave 0 Requirements

Existing CMake/CTest, the assembler regeneration suite, the fixture-manifest checker, and `runner-process` already cover the phase. No new test framework or Wave 0 setup is required.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | PLAY-02 | Acceptance is limited to machine state, raw pixels, PSG writes and delivered raw audio samples; subjective sound quality and physical-console behavior are outside scope. | No human handoff. |

---

## Validation Sign-Off

- [ ] Every plan task has an automated verification command.
- [ ] Sampling continuity: no 3 consecutive tasks without automated verification.
- [ ] Existing infrastructure covers all phase requirements; no Wave 0 setup is missing.
- [ ] No watch-mode flags.
- [ ] `nyquist_compliant: true` set in frontmatter after execution verification.

**Approval:** pending
