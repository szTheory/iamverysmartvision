# Phase 62: State, Snapshot and Determinism - Context

**Gathered:** 2026-12-10
**Status:** Ready for planning

<domain>
## Phase Boundary

Verify and extend the state, snapshot, digest and determinism work that Phase 61's
`open-while-blank` gate change already landed. This phase changes no core behavior:
it adds evidence, closes the remaining verification gaps named by GRAM-06, records
the post-fix digests/goldens and the benchmark result, and makes the fix's effect
non-vacuous with a committed old-policy stand-in. It also discharges the
EMULATOR-LESSONS 10.2 item 4 shared-constant note with one deriving check and a
deliberate-literal record. Phase 61's INV-2 correction, regenerated literals and
goldens are inputs, not work to redo.

</domain>

<decisions>
## Implementation Decisions

### INV-2 and snapshot round-trip
- Extend the existing `state.restore.roundtrip-fixed-point` case (do not add a new id). At the `SU_BOOT_UNITS` (5000, ~173,352 ticks) cut, assert before save: `access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK`, `stic.display_latch == 0`, `stic.event_index` past the frame's `IVS_STIC_EV_GMEM_CLOSE`, and `mem.gate_open[IVS_MEMSYS_GATE_GMEM] == 1`. After restore assert the target again holds `gate_open[GMEM] == 1` and `display_latch == 0`; the existing whole-instance + nine-digest comparison and 400-unit continuation already prove equality with the uninterrupted run.
- Add an inline same-judge must-fail on that same cut snapshot: copy it, write `mem.gate_open[2] = 0`, reseal, and require `ivs_machine_snapshot_restore` to refuse with `IVS_E_MALFORMED` and reason 79. This is the old unconditional-close state refused by the corrected INV-2 through the public API.
- Do not edit `machine_snapshot_restore.c` or redo `state.restore.invariants-hold-reachable`; Phase 61-02 already corrected both the event replay and the top-of-clock mirror. Add the optional display-on discrimination guard (`HP-FRAME-MID`, latch 1) only if it stays a few lines.

### Digest, golden and benchmark verification
- Treat criterion 2 as verification-and-record only: no literal or golden regeneration, no new digest machinery. Phase 61-04 regenerated every moved value and the gate is green.
- Record the existing non-vacuity chain for `mem.gate_open`: `machine.digest.coverage` (every instance byte in exactly one hashed row), `machine.digest.sensitivity-mem` (mutating each MEM row moves the MEM digest; the named fault `DIGEST_SKIPS_RAM` makes it the must-fail id), `state.sweep.row-omission` (the row at `HP-RESETPEND` diverges behaviourally), and the schema pin in `data/state/schema.literal.txt`.
- Run and record: `ctest --preset dev -R '^(state|machine|bench)$'`, the same under `release`, `ivs-bench --verify-only` in both presets, and `sh tools/gate.sh`. Record the determinism ids `state.cut.fixed-point-and-canonical`, `state.cut.slicing-independent`, `state.save.canonical-stream-literal`, `state.restore.poisoned-target-equals-source`, `state.cut.cpu-points`/`stic-points`/`device-points`, `machine.digest.stepped-literals`, `machine.digest.cpu-images-unchanged`, `run.slice.*`, `run.diag.slice`, `run.diag.repeat`, plus the `golden` step's dev-vs-release byte equality.
- Performance evidence is one informational measured release `ivs-bench` run against the committed `data/bench/baseline-darwin-arm64.tsv`, labelled non-idle. Do not commit a new baseline, threshold or comparator; restate Phase 61's O(1) argument (policy applied once per frame at `REG_CLOSE`/`GMEM_CLOSE`, per-access path still one array lookup).

### Liveness stand-in (old unconditional close)
- Add `stic.judge.disc-gram-store-old-close` to `tests/stic/stic_disc.c`. It runs the same authored GRAM witness as `stic.disc.gram-store` (`sd_prog_gram_store_to` with the same value/address) under a stack copy of the generated STIC row with `access_gating_when_off = IVS_STIC_BLANK_GROM_READ` (selector 2). Selector 2 is the exact pre-Phase-61 shipped policy and closes the graphics gate at `GMEM_CLOSE` as the removed unconditional close did.
- Assertions: the witness stores exactly once at a measured stamp `> gmem_window_ticks` and `< frame_ticks`; under selector 2 `word == 0` and `blocked == 1`; report `judge-vacuous` if the old-close limb still lands (`word == value && blocked == 0`), and `judge-wrong-reason` for any other outcome. Optionally observe the shipped selector-3 limb in the same function so the contrast is local.
- Register the id in `data/expected/tests/stic.ids`. When GRAM-06 is marked Complete, add `stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06` to `data/expected/important-gates.ids` and move `lines` 524 -> 525 in `data/expected/important-gates-count.ids` (`gates` stays 175). No new named fault and no new CI lane.

### Shared constants (frame length and GRAM base)
- Add `machine.stic.params.shared-constants` to `tests/machine/machine_stic_params.c` and register it in `data/expected/tests/machine.ids`. Derive the frame length from the registry primitives, not from `sp->frame_ticks`: `F = ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame` via `ivs_profile_get(0)`, assert `F == 59736` and `p->frame_ticks == F`. Derive the GRAM base by scanning the read view with `ivs_memsys_describe` for the first address whose `phys == IVS_MEMSYS_PHYS_GRAM`, and assert `0x3800`. The not-found fallback is the negative control.
- Derive the duplicated input literals where the diff stays bounded: replace `SC_FRAME` with a `sc_frame_ticks()` helper (refactor the `sc_ends[]` static initializer to frames/ticks), define `VM_F` from the profile's `frame_ticks`, replace `VF_GRAM_BASE` and the raw `0x3800` guest addresses with a `vf_gram_base()` helper, consolidate the per-file `59736` macros onto `VM_F`, and make `HARNESS_FPS_DEN` equal `HARNESS_NOMINAL_FRAME_TICKS`.
- Record as deliberate, with a one-line reason each: the state boundary-probe ticks (`59735`/`59736`/`119472`), the `video_delay`/`video_slot` assertion literals (tripwires), the hand-written memmap expected table (it judges the generated decode), the STIC opcode words (the test's independent oracle), and the runner/installed-consumer/psg/run literals that already carry their own derivations. If the bounded derivation grows past the named sites, the planner may stop at the one new check plus the deliberate-literal record; the one check is mandatory.

### Scope, rights and registration
- Test-only change. No core behavior change, no new dependency, no new CI lane, no host clock, no claim, release or package change, and no title-derived expectation.
- Do not re-bless a golden without an independent expectation. GRAM-06 is marked Complete only after all the evidence above is green in the same change.
- The owner-local BurgerTime observation stays a lead with `evidence: none`.

### Decided autonomously
- [INV-2 round-trip] Q: Add a new snapshot gate-open case or extend the existing round-trip? → Selected: extend `state.restore.roundtrip-fixed-point` with an explicit blank/post-close guard and an inline gmem-flip must-fail — the case already runs the blank cut, so a new id would duplicate it and churn the inventory.
- [Digests/goldens] Q: Regenerate the literals and goldens again or verify the Phase 61 values? → Selected: verification-and-record only — Phase 61-04 already regenerated every moved value and the full gate is green.
- [Liveness stand-in] Q: New test-only selector, forced gate close, or selector 2? → Selected: the new `stic.judge.disc-gram-store-old-close` under selector 2 — selector 2 is the exact pre-fix shipped policy, and the STIC suite already owns the witness machinery.
- [Shared constants] Q: Derive from `sp->frame_ticks` or from the registry primitives? → Selected: derive from the three registry primitives and the generated memmap decode — deriving from the generator output would be circular.
- [Performance] Q: Add a benchmark threshold or new baseline? → Selected: no — run the digest-asserted benchmark in both presets plus one informational measured release run; the docs forbid a numeric gate and the host is not idle.
- [Registration] Q: How is GRAM-06 registered? → Selected: the new judge id as the mutant row, `lines` 524 -> 525 — important-gates accepts only judge/mutant ids.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/stic/stic_disc.c`: `sd_prog_gram_store_to`, `sd_measure`, `sd_observe_gram_store`, `sd_gram_obs`, `sd_hits`, and the stack-copy alternate pattern already used by `stic.disc.gram-store`, `stic.disc.gram-store-second-card` and `stic.judge.disc-gram-store-dead`.
- `tests/state/state_restore.c`: `rs_roundtrip_fixed_point`, `rs_same_instance`, `rs_snap_put`, `su_reseal`, `su_boot_stepped`, `su_boot_new`; the blank cut at `SU_BOOT_UNITS` is already exercised.
- `tests/machine/machine_stic_params.c`: `ivs_profile_get`, `ivs_stic_params_get`, `ivs_memsys_describe` are already in scope.
- `core/src/machine/machine_digest.c:106` already carries the `mem.gate_open` row.

### Established Patterns
- A test expectation is a relation to the profile/specification, never a re-blessed run value.
- Every equivalence/round-trip check gets a liveness guard and a committed stand-in proving the guard can fail.
- New case ids go in `data/expected/tests/<suite>.ids` in the same commit; named faults list their must-fail ids.
- Important-gates rows use only `<suite>.judge.*`/`<suite>.mutant.*` ids and are recomputed from the registry, never incremented by hand.

### Integration Points
- `tests/CMakeLists.txt` (existing suites only), `data/expected/tests/{state,stic,machine}.ids`, `data/expected/important-gates.ids`, `data/expected/important-gates-count.ids`, `data/expected/faults/*.ids`, `tools/gate.sh`.

</code_context>

<specifics>
## Specific Ideas

- The `SU_BOOT_UNITS == 5000` cut is mid-third-frame at ~173,352 ticks, past frame 2's `GMEM_CLOSE` at 134,592, with the stand-in boot's latch clear; that is exactly the state the fix added.
- Selector 2 (`IVS_STIC_BLANK_GROM_READ`) is the value the shipped profile carried before D61-02; selector 0 is the broad test-only alternate and is not the old policy.
- Frame length is `4 * 57 * 262 = 59736`; the GRAM read base is `memmap.region.gram.lo = $3800` (hi `$3FFF`).
- The `mem.gate_open` digest row is a 4-byte `UINT` in the `MEM` domain; bytes 1-2 are covered by the byte-coverage check, not only by the sensitivity flip.

</specifics>

<deferred>
## Deferred Ideas

- Flicker classification, the display-on out-of-window census and core-vs-host delivery belong to Phase 63.
- The owner checkpoint D-110 (re-run BurgerTime on the installed post-fix core) stays a lead with `evidence: none`.
- A dedicated selector-2 blank-GROM-read test is a residual gap; it is unchanged old behavior and out of GRAM-06 scope.
- Consolidating every remaining `59736` literal outside the named sites, if the bounded derivation is chosen.

</deferred>
