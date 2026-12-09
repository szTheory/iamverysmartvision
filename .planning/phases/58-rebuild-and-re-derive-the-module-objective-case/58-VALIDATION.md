---
phase: "58"
slug: "rebuild-and-re-derive-the-module-objective-case"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-09"
---

# Phase 58 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest; committed shell wrapper `tests/libretro-objective.sh`; no new framework or dependency |
| **Config file** | `tests/CMakeLists.txt` (existing probe/module/images targets); no new recurring case registration this phase |
| **Quick run command** | `sh tests/libretro-objective.sh self-control` (synthetic reports, `set -u`) |
| **Full suite command** | `IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset dev -R '^runner-process$' --output-on-failure` |
| **Estimated runtime** | wrapper self-control < 5 s; every per-task verify < 15 s; five module sessions ≤ 15 s each (armed watchdog); full `runner-process` at its existing baseline; the full local gate is the phase-boundary check and its measured duration is recorded in `58-RECEIPT.md` |

---

## Sampling Rate

- **After every task commit:** Run that task's own fast `<automated>` verify (the greps/build, or the wrapper `self-control`); every one is well under 15 s.
- **After every plan wave:** Run the full `runner-process` regression with `IVS_TEST_OUT_DIR` set, confirming Phase 55 cases unchanged.
- **Before `/gsd-verify-work`:** Positive + four controls + two corrupted-expectation stand-ins green; `58-RECEIPT.md` digest-bound.
- **Max feedback latency:** 15 s per task verify. The full local gate (`sh tools/gate.sh` and `dash tools/gate.sh`) is a PHASE-BOUNDARY check, not a per-task one: plan 58-03 task 2 runs it once and records its measured wall-clock duration in `58-RECEIPT.md`. The suite run (`ctest --preset dev -R '^runner-process$'`) is the wave-boundary check at its existing baseline runtime.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 58-01-01 | 01 | 1 | P2-01, P2-02 | T-58-01 | Census carries tokens/short SHAs only; the `H18-1` row is registered in the claims step and its five mirrors | static | `git diff --check` + `grep` over `58-P2-CENSUS.md`/ledger/mirrors + `ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/claims.sh` | ❌ W0 | ⬜ pending |
| 58-01-02 | 01 | 1 | COV-01 | T-58-02 | Expected values re-derived from source; ids frozen by digest before first run | build | `cmake --build --preset dev --target ivs_libretro_probe` + `grep` over the ids file | ❌ W0 | ⬜ pending |
| 58-01-03 | 01 | 1 | COV-04 | T-58-05 | Wrapper parses under `sh` and `dash`, carries SPDX and `set -u`, and its self-control discriminates | unit | `sh -n` + `dash -n` + `sh tests/libretro-objective.sh self-control` | ❌ W0 | ⬜ pending |
| 58-02-01 | 02 | 2 | COV-02 | T-58-03 | Four controls each reject exactly their named predicate; liveness live | integration | `sh tests/libretro-objective.sh positive` then `sh tests/libretro-objective.sh controls` | ❌ W0 | ⬜ pending |
| 58-02-02 | 02 | 2 | COV-03 | T-58-04 | Corrupted expectation fails at its named predicate; rest pass | integration | `sh tests/libretro-objective.sh corrupted` + `sh tests/libretro-objective.sh self-control` | ❌ W0 | ⬜ pending |
| 58-03-01 | 03 | 3 | COV-04 | T-58-05 | Wrapper exits 0 on synthetic all-pass, non-zero on forced rejection under `set -u` | unit | `sh tests/libretro-objective.sh self-control` and `dash tests/libretro-objective.sh self-control` | ❌ W0 | ⬜ pending |
| 58-03-02 | 03 | 3 | preservation | T-58-06 | Phase 55 ordinary-content cases unchanged and green; requirement flips and exclusion rows land together | integration | `ctest --preset dev -R '^runner-process$'` then `sh tools/gate.sh` and `dash tools/gate.sh` (phase boundary) | ✅ existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `tests/ivs_libretro_probe.c` — `--mode objective` + `--objective-ids` + `--objective-role` (new mode)
- [ ] `data/expected/libretro-objective.ids` — source-cited witness, digest-frozen
- [ ] `tests/libretro-objective.sh` — wrapper with positive/controls/corrupted/self-control subcommands
- [ ] `58-P2-CENSUS.md`, `58-RECEIPT.md` — records

*Existing infrastructure covers the build, module, probe and generated images.*

---

## Manual-Only Verifications

*All phase behaviors have automated verification. No owner-local observation is required.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency: per-task < 15 s; the full gate is measured once at the phase boundary
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
