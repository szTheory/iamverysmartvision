---
phase: 62-state-snapshot-and-determinism
verified: 2026-12-09T00:00:00Z
status: passed
score: 7/7 must-haves verified
behavior_unverified: 0
overrides_applied: 0
covered_files: [".planning/phases/62-state-snapshot-and-determinism/62-01-PLAN.md", ".planning/phases/62-state-snapshot-and-determinism/62-01-SUMMARY.md", ".planning/phases/62-state-snapshot-and-determinism/62-02-PLAN.md", ".planning/phases/62-state-snapshot-and-determinism/62-02-SUMMARY.md", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/tests/machine.ids", "data/expected/tests/stic.ids", "tests/host/ivs_host_harness.c", "tests/machine/machine_stic_params.c", "tests/state/state_progs.c", "tests/state/state_restore.c", "tests/state/state_util.c", "tests/state/state_util.h", "tests/stic/stic_disc.c", "tests/video/video_cases.h", "tests/video/video_collision.c", "tests/video/video_mob.c"]
covered_digest: "v4:sha256:fc15bc2757b701e5dc6b8bd4e6a473a666917a5ca81d9946ec0f136f3f47fe24"
---

# Phase 62: State, Snapshot and Determinism Verification Report

**Phase Goal:** Reconcile the machine's state invariants, snapshot/digest goldens and determinism regressions after the Gate change — including the now-live `mem.gate_open` — with no determinism or performance regression, and a liveness stand-in that the old unconditional close keeps honest.
**Verified:** 2026-12-09
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | A snapshot at the SU_BOOT_UNITS blank cut, past the frame's GMEM_CLOSE with the graphics gate open, restores and continues byte-identically; the fix's `mem.gate_open[GMEM]` state survives save/restore. | ✓ VERIFIED | `tests/state/state_restore.c:1293-1344` asserts `access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK`, `display_latch == 0`, `gate_open[GMEM] == 1`, derives `rem = (time_ticks - frame_phase_ticks) % frame_ticks` past the scanned `IVS_STIC_EV_GMEM_CLOSE`, and post-restore re-reads `gate_open[GMEM] == 1`, `display_latch == 0`. Ran `ivs_tests_state --only state.restore.roundtrip-fixed-point` → `ok 1`, exit 0; the existing digest/whole-instance/400-unit comparison is unchanged. |
| 2 | The old unconditional-close state (gate=0, resealed) is refused by the corrected INV-2 through the public restore with `IVS_E_MALFORMED` / reason `IVS_REASON_SNAP_INVARIANT` (79). | ✓ VERIFIED | Inline must-fail at `state_restore.c:1317-1340`: `rs_snap_put(bad,"mem.gate_open",GMEM,1u,0u)` + `su_reseal`, then requires `ivs_machine_snapshot_restore(...) == IVS_E_MALFORMED` and `reason == 79`. Core rule `core/src/machine/machine_snapshot_restore.c:533-536` closes gmem only when latch set or policy is neither 3 nor 0, so a gate=0 blank-cut state fails INV-2 (return 0 → reason 79). The passing case proves both limbs (restore accepts gate=1, must-fail rejects gate=0). |
| 3 | The selector-2 old-close liveness judge drops the same authored out-of-window blank store that lands under the shipped policy, and reports `judge-vacuous`/`judge-wrong-reason` on the wrong limbs. | ✓ VERIFIED | `tests/stic/stic_disc.c:1534-1559` stack-copies the generated row (`old = *p; old.access_gating_when_off = IVS_STIC_BLANK_GROM_READ`), requires `word == 0 && blocked == 1`, returns `IVS_TEST_FAIL` on the vacuous/other limbs. Ran `--only stic.judge.disc-gram-store-old-close` → `ok 1`; positive `--only stic.disc.gram-store` → `ok 1` (store lands under selector 3). Contrast confirms non-vacuity. |
| 4 | The hardcoded frame length and GRAM base are derived relations to the registry primitives and the generated decode, with independent literals as expected values. | ✓ VERIFIED | `machine.stic.params.shared-constants` (`tests/machine/machine_stic_params.c:271-291`) computes `F = ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame` from `ivs_profile_get(0)`, checks `F == 59736` and `p->frame_ticks == F`, then scans `ivs_memsys_describe(0, VIEW_R, ...)` for first `phys == IVS_MEMSYS_PHYS_GRAM` and checks `0x3800`, with `found` as negative control. Ran `--only machine.stic.params.shared-constants` → `ok 1`. State `sc_frame_ticks()` (`state_util.c:146-161`) derives from `ivs_profile_get(st_profile_index())`; video `vf_frame_ticks()`/`vf_gram_base()` (`video_cases.h:161-182`) derive from the STIC row and the decode. No derivation reads a copied constant as its source. |
| 5 | The remaining literals are recorded as deliberate with one-line reasons, and `HARNESS_FPS_DEN` is the stated 59736 constant. | ✓ VERIFIED | "Deliberate literals" block at `machine_stic_params.c:20-33` names state probe ticks, video_delay/video_slot tripwires, the memmap expected table, STIC opcode words, runner/installed-consumer/psg/run literals, and the seven per-file frame literals. `ivs_host_harness.c:74` is `#define HARNESS_FPS_DEN HARNESS_NOMINAL_FRAME_TICKS` with the field-for-field 59736 derivation retained at `:63-68`. |
| 6 | The digest-asserted benchmark and snapshot/digest checks pass with no determinism or performance regression, including the live `mem.gate_open` row; no golden or literal was regenerated. | ✓ VERIFIED | `mem.gate_open` is a hashed MEM row (`core/src/machine/machine_digest.c:106`); `machine.digest.coverage`, `machine.digest.sensitivity-mem`, `state.sweep.row-omission` all `ok`. `ivs-bench --verify-only` in dev and release → all 4 workloads `verified`, exit 0. `sh tools/gate.sh` → `gate: PASS steps=38/38 controls=420/420 … gates=175 lines=525`, `tests-missing=0`, `goldens=29 reports=35`. `git diff --stat` over the branch vs merge-base touches only test sources and the two test ledgers — no `data/golden/*`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`, or `data/profile-dependents.json`. |
| 7 | GRAM-06 is Complete with its important-gates row and the recomputed count in one commit; every requirement ID is accounted for. | ✓ VERIFIED | `.planning/REQUIREMENTS.md:17` (checked) and `:57` (Complete). `data/expected/important-gates.ids:1288` `stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06`; `data/expected/important-gates-count.ids` data lines are exactly `gates 175` / `lines 525`; gate re-derivation agrees. Plans 62-01/62-02 both declare `requirements: [GRAM-06]`; GRAM-06 is the only requirement mapped to Phase 62, no orphaned IDs. |

**Score:** 7/7 truths verified (0 present, behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
| -------- | -------- | ------ | ------- |
| `tests/state/state_restore.c` | Extended `rs_roundtrip_fixed_point` with pre-save guard, must-fail, post-restore read (no new id) | ✓ VERIFIED | Present at `:1293-1344`; case id unchanged; runs green. |
| `tests/stic/stic_disc.c` | `sd_judge_gram_store_old_close` + table entry | ✓ VERIFIED | Function `:1534`, registered `:1579`; runs green. |
| `tests/machine/machine_stic_params.c` | `msp_shared_constants` + table entry + deliberate-literals block | ✓ VERIFIED | Function `:271`, entry `:299`, block `:20-33`; runs green. |
| `data/expected/tests/stic.ids` | `stic.judge.disc-gram-store-old-close` | ✓ VERIFIED | Present at `:147` with GRAM-06 comment. |
| `data/expected/tests/machine.ids` | `machine.stic.params.shared-constants` | ✓ VERIFIED | Present at `:485`. |
| `tests/state/state_util.h/.c` | `sc_frame_ticks()` decl/impl; `SC_FRAME` macro | ✓ VERIFIED | Decl `:210`, impl `:146` (fail-closed on zero, WR-01 fix), `#define SC_FRAME sc_frame_ticks()` `:211`. |
| `tests/state/state_progs.c` | `sc_end {cut; frames; tail}` + `sc_cut_end` | ✓ VERIFIED | Struct `:130`, `sc_ends[]` integer multipliers, `sc_cut_end` `:162` computes `frames * sc_frame_ticks() + tail`. |
| `tests/video/video_cases.h` | `vf_frame_ticks()`, `vf_gram_base()`; `VM_F`, `VF_GRAM_BASE` | ✓ VERIFIED | Helpers `:161-182`; macros `:183`, `:219-220`. |
| `tests/video/video_mob.c`, `video_collision.c` | raw GRAM base replaced by `vf_gram_base()` | ✓ VERIFIED | `video_mob.c:923`, `video_collision.c:169,774`. |
| `tests/host/ivs_host_harness.c` | `HARNESS_FPS_DEN == HARNESS_NOMINAL_FRAME_TICKS` | ✓ VERIFIED | `:74`. |
| `data/expected/important-gates.ids` | GRAM-06 row | ✓ VERIFIED | `:1288`. |
| `data/expected/important-gates-count.ids` | `gates 175` / `lines 525` | ✓ VERIFIED | Data lines match; gate agrees. |
| `.planning/REQUIREMENTS.md` | GRAM-06 Complete | ✓ VERIFIED | Checkbox `:17`, traceability `:57`. |

### Key Link Verification

| From | To | Via | Status | Details |
| ---- | -- | --- | ------ | ------- |
| `state_restore.c` | `ivs_machine_snapshot_restore` | resealed gate=0 copy refused with `IVS_E_MALFORMED`/reason 79 | ✓ WIRED | Public API observed; case passes. |
| `stic_disc.c` (`sd_observe_gram_store`) | `IVS_STIC_BLANK_GROM_READ` | stack-copied `ivs_stic_params` selector 2 | ✓ WIRED | Shipped row not mutated; judge passes. |
| `machine_stic_params.c` | `ivs_profile_get` / `ivs_memsys_describe` | product equals `frame_ticks`; first GRAM read-view address | ✓ WIRED | Case passes. |
| `state_progs.c` (`sc_cut_end`) | `state_util.c` (`sc_frame_ticks`) | `frames * sc_frame_ticks() + tail` | ✓ WIRED | State suite green; no call in static initializer. |
| `video_cases.h` (`vf_gram_base`) | `ivs_memsys_describe` | first read-view GRAM address | ✓ WIRED | Video suite green. |
| `important-gates.ids` row | `data/expected/tests/stic.ids` judge | mutant id resolves | ✓ WIRED | Gate re-derives accepted set; PASS. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
| -------- | ------------- | ------ | ------------------ | ------ |
| `machine.stic.params.shared-constants` | `f`, `addr` | `ivs_profile_get(0)` primitives, `ivs_memsys_describe` decode | Yes (registry/decode, not constants as source) | ✓ FLOWING |
| `sc_frame_ticks()` | frame length | `ivs_profile_get(st_profile_index())` | Yes | ✓ FLOWING |
| `vf_gram_base()` | GRAM base | `ivs_memsys_describe` scan | Yes (fail-closed zero if none) | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
| -------- | ------- | ------ | ------ |
| Blank-cut round-trip survives + INV-2 must-fail | `build/dev/tests/ivs_tests_state --only state.restore.roundtrip-fixed-point` | `ok 1`, exit 0 | ✓ PASS |
| Selector-2 old-close judge | `build/dev/tests/ivs_tests_stic --only stic.judge.disc-gram-store-old-close` | `ok 1`, exit 0 | ✓ PASS |
| Positive blank-limb contrast | `build/dev/tests/ivs_tests_stic --only stic.disc.gram-store` | `ok 1`, exit 0 | ✓ PASS |
| Shared-constants derivation | `build/dev/tests/ivs_tests_machine --only machine.stic.params.shared-constants` | `ok 1`, exit 0 | ✓ PASS |
| Affected suites (dev) | `ctest --preset dev -R '^(state|stic|machine|video|run)$'` | 5/5 passed | ✓ PASS |
| Bench determinism (both presets) | `ivs-bench --verify-only` dev + release | 4/4 `verified`, exit 0 | ✓ PASS |
| Full local gate | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 gates=175 lines=525`, tests-missing=0 | ✓ PASS |

### Probe Execution

Not applicable — the phase declares no probe scripts (`scripts/*/tests/probe-*.sh`) and none are conventionally expected for this test-evidence phase.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
| ----------- | ----------- | ----------- | ------ | -------- |
| GRAM-06 | 62-01, 62-02 | Digest-asserted benchmark and snapshot/digest checks pass; no determinism or performance regression | ✓ SATISFIED | Digest/bench/gate all green; registered as Complete with covering important-gates row; snapshot round-trip and liveness judge committed. |

No orphaned requirements: GRAM-06 is the only requirement mapped to Phase 62, and both plans declare it.

### Anti-Patterns Found

None. No `TBD`/`FIXME`/`XXX`/`TODO`/`HACK`/`placeholder` markers in any modified file. No core source, golden or literal changed; the diff is test sources, two test ledgers, the gate ledger, and REQUIREMENTS.md.

### Human Verification Required

None. Every phase exit behavior is exercised by an automated check that was run green. The owner-local BurgerTime re-run (D-110) remains a lead with `evidence: none` and is explicitly not a phase exit criterion, so it is not a blocking human item.

### Gaps Summary

No gaps. All three roadmap success criteria are observably met in the codebase and confirmed by executed checks:

- **SC1** (INV-2 preserves gate-open through restore; round-trip equals uninterrupted run): the core `ivs_snap_inv2` open-while-blank gmem rule is present, the extended round-trip case passes and reads the surviving fields, and the inline must-fail proves the old-close state is refused with reason 79 through the public API.
- **SC2** (digests/goldens including `mem.gate_open`; benchmark and snapshot/digest checks pass with no regression): the `mem.gate_open` MEM row is hashed and covered; `ivs-bench --verify-only` passes in both presets; the full gate passes with no golden/literal regeneration.
- **SC3** (sliced-run equality, reset/power-on, and a non-vacuous liveness stand-in): the run/state suites pass, and the selector-2 judge drops the same store the shipped policy lands, reporting the named diagnostics on the wrong limbs.

Non-blocking note (from 62-REVIEW.md IN-05, disposition `open`, severity info): the single GRAM-06 important-gates row registers the gating-liveness stand-in rather than a benchmark/determinism mechanism. The gate only checks set membership and the determinism claim is independently verified above, so this is a recorded design observation, not a phase-goal gap.

---

_Verified: 2026-12-09_
_Verifier: Claude (gsd-verifier)_
