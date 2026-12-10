---
phase: 62-state-snapshot-and-determinism
plan: 01
subsystem: testing
tags: [snapshot, restore, stic, memsys, gram, determinism, ctest]

# Dependency graph
requires:
  - phase: 61-blank-display-graphics-bus-gating-fix
    provides: the shipped open-while-blank policy (IVS_STIC_OPEN_WHILE_BLANK), the corrected INV-2, and the regenerated goldens/literals (61-04)
provides:
  - state.restore.roundtrip-fixed-point now proves the fix's mem.gate_open state survives a blank-cut snapshot round-trip and that the old unconditional-close state is refused (IVS_E_MALFORMED / reason 79) through the public API
  - stic.judge.disc-gram-store-old-close: a selector-2 (pre-Phase-61) liveness stand-in proving the fix is non-vacuous
  - machine.stic.params.shared-constants: the frame length and GRAM base checked as relations to the registry primitives and the generated decode
affects: [62-02 (flips GRAM-06 Complete and registers the important-gates row), 63 flicker classification]

# Actuals (#2632) — pairs with the plan's `estimate` to calibrate future estimates.
# Same estimateTokens scale (chars/4 over the realized diff), never a harness token count.
actuals:
  tokens: 2600        # ~10,425 diff chars / 4
  tasks: 3
  commits: 3

tech-stack:
  added: []
  patterns:
    - "A guard must show both limbs: the positive blank-limb result is paired with a committed selector-2 stand-in that drops it"
    - "Expectations are relations to the registry/generated decode, never re-blessed run values"

key-files:
  created: []
  modified:
    - tests/state/state_restore.c
    - tests/stic/stic_disc.c
    - tests/machine/machine_stic_params.c
    - data/expected/tests/stic.ids
    - data/expected/tests/machine.ids

key-decisions:
  - "Extend the existing state.restore.roundtrip-fixed-point case (no new id) rather than add a blank-cut duplicate"
  - "Selector 2 (IVS_STIC_BLANK_GROM_READ) is the exact pre-Phase-61 shipped policy, applied to a stack copy of the generated row; the shipped row is never mutated"
  - "Derive the frame length from ivs_profile_get(0) primitives and the GRAM base by scanning ivs_memsys_describe, never from the STIC generator output (circular)"
  - "GRAM-06 stays in progress: this plan provides the evidence, but the Complete flip and the important-gates row are 62-02 task 3 (a two-way constraint, Pitfall 4)"

patterns-established:
  - "Inline same-judge must-fail within a round-trip: mutate a resealed snapshot copy and require the public restore to refuse it for the named invariant"

requirements-completed: []  # GRAM-06 is a whole-phase requirement; its Complete flip + important-gates row land in 62-02 task 3.
requirements-evidence: [GRAM-06]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The blank-cut snapshot round-trip proves the fix's mem.gate_open state survives save/restore and the old unconditional-close state is refused with IVS_E_MALFORMED / reason 79"
    requirement: GRAM-06
    verification:
      - kind: unit
        ref: "build/dev/tests/ivs_tests_state --only state.restore.roundtrip-fixed-point"
        status: pass
    human_judgment: false
  - id: D2
    description: "The selector-2 old-close judge proves the open-while-blank fix is non-vacuous: the same authored store drops (word 0, counter 1) under the pre-fix policy"
    requirement: GRAM-06
    verification:
      - kind: unit
        ref: "build/dev/tests/ivs_tests_stic --only stic.judge.disc-gram-store-old-close"
        status: pass
    human_judgment: false
  - id: D3
    description: "The frame length (59736) and GRAM base (0x3800) are checked as relations to ivs_profile_get(0) primitives and the generated memsys decode, with a not-found negative control"
    requirement: GRAM-06
    verification:
      - kind: unit
        ref: "build/dev/tests/ivs_tests_machine --only machine.stic.params.shared-constants"
        status: pass
    human_judgment: false

# Metrics
duration: 12min
completed: 2026-12-09
plan_head_before: fce6d5754ee2f5d0415f3c8a0b6e9655a691e6f6
plan_head_after: dee5fc4e0552783e85617939d412975fc4173634
status: complete
---

# Phase 62 Plan 01: State, Snapshot and Determinism — evidence for the open-while-blank fix

**The Phase 61 open-while-blank fix is now verified end to end: its added `mem.gate_open` state survives a blank-cut snapshot round-trip, the corrected INV-2 refuses the old unconditional-close state through the public API, a selector-2 stand-in makes the fix non-vacuous, and the duplicated frame-length/GRAM-base literals are derived relations, not copies — with no core behavior change.**

## Commands run and results

All targeted cases and the three affected suites are green at `dee5fc4e`:

| Command | Result |
|---------|--------|
| `cmake --preset dev && cmake --build --preset dev` | exit 0 |
| `build/dev/tests/ivs_tests_state --only state.restore.roundtrip-fixed-point` | `ok 1`, exit 0 |
| `build/dev/tests/ivs_tests_stic --only stic.judge.disc-gram-store-old-close` | `ok 1`, exit 0 |
| `build/dev/tests/ivs_tests_machine --only machine.stic.params.shared-constants` | `ok 1`, exit 0 |
| `ctest --preset dev -R '^(state\|stic\|machine)$'` | 3/3 tests passed (6.10 s) |

## Tasks completed

1. **Blank-cut round-trip gate-open guard + inline INV-2 must-fail** (`tests/state/state_restore.c`, commit `0d4012d6`). Inside the existing `SU_BOOT_UNITS` branch of `state.restore.roundtrip-fixed-point` (no new id): asserts `access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK`, `display_latch == 0`, `mem.gate_open[IVS_MEMSYS_GATE_GMEM] == 1`, and derives the frame-relative tick (`(time_ticks - frame_phase_ticks) % frame_ticks`) past this frame's `IVS_STIC_EV_GMEM_CLOSE` with `event_index` past that index (event index found by scanning `sp->event_kind[]`, no tick or index hardcoded). Then copies `s1`, writes `mem.gate_open[GMEM]=0`, reseals, and requires the public `ivs_machine_snapshot_restore` to return `IVS_E_MALFORMED` with reason `IVS_REASON_SNAP_INVARIANT` (79). After the restore, reads the target and asserts `gate_open[GMEM] == 1` and `display_latch == 0`.

2. **Selector-2 old-close liveness judge** (`tests/stic/stic_disc.c`, `data/expected/tests/stic.ids`, commit `28412059`). New `sd_judge_gram_store_old_close` / `stic.judge.disc-gram-store-old-close` runs the same authored out-of-window blank GRAM store as `stic.disc.gram-store` under a stack copy of the generated row with `access_gating_when_off = IVS_STIC_BLANK_GROM_READ` (2, the exact pre-Phase-61 shipped policy). Asserts the measured stamp is past `gmem_window_ticks` and short of `frame_ticks`, and requires `word == 0 && blocked == 1`. `judge-vacuous` if the old close lands the store; `judge-wrong-reason` for any other outcome.

3. **Shared-constants derivation check** (`tests/machine/machine_stic_params.c`, `data/expected/tests/machine.ids`, commit `dee5fc4e`). New `msp_shared_constants` / `machine.stic.params.shared-constants` derives `F = ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame` from `ivs_profile_get(0)`, asserts `F == 59736` and `p->frame_ticks == F`, then scans `ivs_memsys_describe(0, IVS_MEMSYS_VIEW_R, ...)` for the first `phys == IVS_MEMSYS_PHYS_GRAM` and asserts `0x3800`. `found` is asserted as the negative control.

## Deviations from Plan

None — the plan executed exactly as written. No core behavior, golden, literal, dependency or CI-lane change. `git diff --stat` over the plan's commits touches only the three test files and the two `.ids` ledgers.

## Known Stubs

None.

## Threat Flags

None — no new network, auth, file-access or schema surface was introduced; the changes are test-source and ledger edits.

## Requirement status

GRAM-06 is the phase requirement this plan supplies evidence for, but it is **not** flipped Complete here: the `GRAM-06` Complete row, the `important-gates.ids` mutant row and the `important-gates-count.ids` `lines` 524→525 move are a two-way constraint that plan 62-02 task 3 lands in one commit. Marking GRAM-06 Complete now would trip `important-gates-complete-uncovered`.

## Self-Check

- FOUND: tests/state/state_restore.c
- FOUND: tests/stic/stic_disc.c
- FOUND: tests/machine/machine_stic_params.c
- FOUND: 0d4012d6, 28412059, dee5fc4e (all ancestors of HEAD)

## Self-Check: PASSED
