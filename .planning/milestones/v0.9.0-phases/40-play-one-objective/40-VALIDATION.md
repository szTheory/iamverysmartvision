---
phase: "40"
slug: "play-one-objective"
status: validated
nyquist_compliant: true
wave_0_complete: true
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
| **Measured local runtime** | 172 seconds for `sh tools/gate.sh` (CTest 54 seconds) and 276 seconds for `dash tools/gate.sh` (CTest 77 seconds) |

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
| 40-01-01 | 01 | 1 | PLAY-02 | T-40-01, T-40-02 | Guest execution stays within declared tick/wall bounds; input, state, video, PSG and raw samples are observed independently | bounded scenario trace | `build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/beacon-catch-objective.ivss` | Yes — source-built image and canonical IVSS | ✅ pass — 56 assertions; input 4/4; 8 video slots; 32,501 audio samples; 520,000-tick stop |
| 40-01-02 | 01 | 1 | PLAY-02 | T-40-03, T-40-SC | Only project-authored fixture bytes and existing build tools are recorded and used | provenance and source regeneration | `ctest --preset dev -R '^asm$'` | Yes — registered source/listing regeneration test | ✅ pass — 57 executed, 0 skipped, 0 failed; fixture manifests and listing preflight passed |
| 40-02-01 | 02 | 2 | PLAY-02 | T-40-04, T-40-05, T-40-06 | Isolated same-judge stand-ins fail for their intended observation while the positive report remains intact | runner-process integration | `ctest --preset dev -R '^runner-process$'` | Yes — existing case with one Beacon Catch result and stand-ins | ✅ pass — post-fix run: 191 executed, 3 expected skips, 0 failures; tone-disabled control failed only assertion 5.60 |
| 40-02-02 | 02 | 2 | PLAY-02 | T-40-06 | Both presets and frozen inventories reconcile without changing protected surfaces | full gate | `sh tools/gate.sh`; `dash tools/gate.sh` | Yes — existing gate | ✅ pass — both shells 38/38 steps, 420 controls; 5,178 expected, 5,172 executed, 6 skipped, 0 missing |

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

- [x] Every plan task has an automated verification command.
- [x] Sampling continuity: every task has automated verification.
- [x] Existing infrastructure covers all phase requirements; no Wave 0 setup is missing.
- [x] No watch-mode flags.
- [x] `nyquist_compliant: true` set in frontmatter after execution verification.

**Evidence status:** All four plan tasks have passing recorded checks. The direct scenario, source/listing regeneration, process integration with its stand-ins (including a tone-disabled DC negative control), and both dev/release full-gate shell variants cover PLAY-02. The canonical raw PSG output transitions from C=15 at tick 320,000 to C=0 at tick 320,256; the negative control fails the transition predicate. The check matrix is complete; no additional test file was needed.

**Approval:** validated 2026-12-02 from committed automated evidence.

## Validation Audit 2026-12-02

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

All four plan tasks map to an automated command, and their executed results are recorded in the plan summaries. No validation gaps remain.
