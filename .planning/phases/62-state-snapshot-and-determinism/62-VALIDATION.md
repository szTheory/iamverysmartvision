---
phase: "62"
slug: "state-snapshot-and-determinism"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-10"
---

# Phase 62 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CTest + in-repo C case harness (`ivs_test_case`/`IVS_TEST_PASS`; per-suite executables) |
| **Config file** | `tests/CMakeLists.txt` (`add_test(NAME machine/stic/state/bench …)`) |
| **Quick run command** | `ctest --preset dev -R '^(state|stic|machine)$'` or `build/dev/tests/ivs_tests_stic --only <id>` |
| **Full suite command** | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev` then `sh tools/gate.sh` |
| **Estimated runtime** | ~240 s for the full local gate (Phase 61 measured 208 s; re-derive, never quote) |

---

## Sampling Rate

- **After every task commit:** `ctest --preset dev -R '^(state|stic|machine)$'` plus the specific `--only` id.
- **After every plan wave:** `ctest --preset dev` and `ctest --preset release`; `ivs-bench --verify-only` in both presets.
- **Before `/gsd-verify-work`:** full `ctest` dev+release, the one informational measured release `ivs-bench` run, and `sh tools/gate.sh` green before `/gsd-verify-work`.
- **Max feedback latency:** ~240 s (full gate); the targeted `--only` runs are seconds.

---

## Per-Task Verification Map

Task IDs are assigned by the planner; the requirement-level checks below bind every task to an automated command.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 62-01-01 | 62-01 | 1 | GRAM-06 / SC1 | T-62-01 | A restored blank-frame snapshot keeps the graphics gate open and continues identically | unit (snapshot) | `build/dev/tests/ivs_tests_state --only state.restore.roundtrip-fixed-point` | ✅ exists; extended `state_restore.c:1269` | ✅ green |
| 62-01-01 | 62-01 | 1 | GRAM-06 / SC1 | T-62-02 | The old unconditional-close state is refused by INV-2 | unit (snapshot) | same case; inline gmem-flip asserts `IVS_E_MALFORMED` / reason 79 | ✅ same case | ✅ green |
| 62-01-02 | 62-01 | 1 | GRAM-06 / SC3 | T-62-03 | The authored GRAM witness drops under the old close and lands under the shipped policy | unit (judge) | `build/dev/tests/ivs_tests_stic --only stic.judge.disc-gram-store-old-close` | ✅ `stic_disc.c` + `stic.ids` | ✅ green |
| 62-01-03 | 62-01 | 1 | GRAM-06 / note | T-62-04 | Frame length and GRAM base derive from the registry/generated decode | unit | `build/dev/tests/ivs_tests_machine --only machine.stic.params.shared-constants` | ✅ `machine_stic_params.c` + `machine.ids` | ✅ green |
| 62-02-01 | 62-02 | 2 | GRAM-06 / SC2 | T-62-05 | The state suite's frame length derives from the registry, values unchanged | unit | `ctest --preset dev -R '^state$'` | ✅ `state_util.c`/`state_progs.c` | ✅ green |
| 62-02-02 | 62-02 | 2 | GRAM-06 / SC2 | T-62-05 | Video/host constants derive or are recorded deliberate; every named literal is covered | unit | `ctest --preset dev -R '^(video|machine)$'` | ✅ `video_cases.h`/`ivs_host_harness.c` | ✅ green |
| 62-02-03 | 62-02 | 2 | GRAM-06 / SC2, SC3 | T-62-06 | Digest/golden/snapshot checks and the digest-asserted benchmark pass with no regression; GRAM-06 registers in one commit | suite + bench + gate | `ctest --preset dev -R '^(state|machine|bench|run)$'`; same `--preset release`; `ivs-bench --verify-only` both presets; `sh tools/gate.sh` | ✅ existing | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `tests/state/state_restore.c` — extend `rs_roundtrip_fixed_point` with the blank/post-`GMEM_CLOSE`/gate-open guard and the inline INV-2 must-fail (no new id).
- [x] `tests/stic/stic_disc.c` — add `sd_judge_gram_store_old_close` + case-table entry; `data/expected/tests/stic.ids` row.
- [x] `tests/machine/machine_stic_params.c` — add `msp_shared_constants` + case-table entry; `data/expected/tests/machine.ids` row.
- [x] `data/expected/important-gates.ids` + `data/expected/important-gates-count.ids` (`lines` 524→525) + `REQUIREMENTS.md` GRAM-06 Complete — one commit.
- [x] Optional bounded derivations (`sc_frame_ticks()`, `VM_F`, `VF_GRAM_BASE`/`vf_gram_base()`, per-file macros, `HARNESS_FPS_DEN`) + a deliberate-literal record.

*Existing infrastructure covers the rest; no framework install, no new CI lane.*

---

## Manual-Only Verifications

All phase behaviors have automated verification. The owner-local BurgerTime re-run (D-110) stays a lead with `evidence: none` and is not a phase exit criterion.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 300 s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-10 (automated audit; all six tasks green in dev and release)

## Validation Audit 2026-12-10

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
