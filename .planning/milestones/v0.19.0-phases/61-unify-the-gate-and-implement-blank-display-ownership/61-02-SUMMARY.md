---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
plan: 02
subsystem: tests/stic, tests/machine, tests/state, core/machine
tags: [stic, gating, gram, inv-2, determinism, tests]
requires:
  - "plan 61-01: shipped open-while-blank policy (selector 3) and the single effective gate"
  - "core/src/stic/stic_events.c (the timeline is the only gate writer)"
provides:
  - "re-derived stic.window.gmem-edges and stic.blocked.gram-write with a display-on drop control"
  - "a content-agnostic second GRAM card/pattern witness and a non-vacuous gram-store judge"
  - "an INV-2 gate replay that follows the restored latch and selector; the top-of-clock replay mirrors it"
affects:
  - "plan 61-04: the snapshot literals and runner goldens this policy moves"
tech-stack:
  added: []
  patterns:
    - "a test expectation is re-derived as a relation to the profile parameters, never re-blessed"
    - "a guard replays the guest's own accesses (address-any measurement) so its judge can catch a vacuous replay"
key-files:
  created: []
  modified:
    - tests/stic/stic_access.c
    - tests/stic/stic_events.c
    - tests/stic/stic_peek.c
    - tests/stic/stic_disc.c
    - tests/machine/machine_stic_params.c
    - core/src/machine/machine_snapshot_restore.c
    - tests/state/state_restore.c
    - data/expected/tests/stic.ids
    - docs/state/hidden-state-checklist.md
decisions:
  - "D61-02: a blank frame keeps the graphics gate open to the frame end; the display-on windows are unchanged and a display-on out-of-window store still drops and counts"
  - "the gram-store guard measures every write at its own address and replays the guest's own $0020 arm, so a guard replaying only the store is caught as vacuous"
  - "the second witness is derived from the GRAM card formula (card 31 row 5, $38FD, backing 253, $002A), never from content"
  - "INV-2 and the top-of-clock replay consult the restored display latch and the selector exactly as the timeline writes them"
metrics:
  duration: "~45 minutes"
  completed: 2026-12-09
status: complete
actuals:
  tokens: 17200
  tasks: 3
  commits: 3
  plan_head_before: f9e4bddc
  plan_head_after: 449d90eefbfee1b480f8600e30e0e29d234ceb1c
---

# Phase 61 Plan 02: Re-derive the Gate Expectations and Correct INV-2 Summary

Every STIC expectation that encoded the old display-off gating is re-derived as a relation to the profile parameters,
with an explicit blank limb and an explicit display-on limb; the gram-store guard replays the guest's own `$0020` arm so
its judge cannot pass on a vacuous replay; and INV-2's gate replay (and its top-of-clock mirror) now follow the restored
latch and selector, so the derived invariant stays true under the shipped `open-while-blank` policy.

## What changed

- **Access family (`stic_access.c`)** — `stic.window.gmem-edges` gains a blank limb (a GRAM store below, at and after the
  graphics close lands with no count; a loaded GROM read is served) and a display-on limb (one tick below lands, at the
  close drops and counts, the GROM read returns the undriven fill). `stic.blocked.gram-write` is split into a blank
  served limb and a display-on drop limb; `stic.blocked.gram-read` gets the same two limbs; `stic.boot.grom-read-while-blank`
  reports `gmem_window_open == 1` while blank; `stic.blocked.counters` arms the display for the same 2/3 counts and adds a
  blank limb proving a served access is not counted.
- **Events family (`stic_events.c`)** — `stic.events.edges` keeps the register edge, adds a display-on graphics edge with
  its one-cycle move (`sc_edge_armed`), a blank arm that proves the graphics gate stays open to the last tick of the frame
  while the register gate is closed, and a strict selector-2 arm proving that alternate still closes at the tick.
  `stic.reset.cursor` asserts the new invariant: on a blank frame the register gate is closed and the graphics gate open.
- **Peek family (`stic_peek.c`)** — `stic.peek.value-equals-cpu-value` gains a display-armed both-blocked limb (fill,
  two blocked reads) and a blank limb (register blocked, GRAM served with `gmem_window_open == 1`, CPU and peek equal the
  raw backing).
- **Discrimination family (`stic_disc.c`)** — `sd_measure` records each hit's own address and gains an address-any mode;
  the gram-store guard replays every recorded access at its own stamp/address and injects an arm only when the guest did
  not arm itself. `stic.disc.gram-store` now requires the blank store to land (backing value, counter 0) and the
  display-on store to drop (backing 0, counter 1). `stic.judge.disc-gram-store-dead` drives a stand-in that arms the
  display itself, so a guard that replayed only the store is caught as vacuous. `stic.disc.gram-store-second-card` proves
  the fix content-agnostic with card 31 row 5 (`$38FD`, backing 253, `$002A`). G2 now writes the stored register `$0018`
  and observes the backing as well as the counter; `sd_guest` carries an `addr` used by `sd_diagonal` and
  `sd_observe_guest`.
- **Machine suite (`machine_stic_params.c`)** — asserts the shipped selector is `IVS_STIC_OPEN_WHILE_BLANK` (3).
- **INV-2 (`machine_snapshot_restore.c`)** — the event replay closes the register gate unless the restored latch is clear
  under selector 0, and closes the graphics gate only when the display is on or the policy is neither selector 3 nor 0.
- **Top-of-clock (`state_restore.c`)** — `rs_roundtrip_top_of_clock` captures the base snapshot's display latch before
  freeing it and mirrors the predicate; the synthetic 2^63-1 snapshot is accepted.
- **Checklist (`docs/state/hidden-state-checklist.md`)** — the `mem.gate_open` row and narrative state the timeline rule
  and keep selector 0 test-only.

## Verification

- `build/dev/tests/ivs_tests_stic --only <each re-derived case>` — all pass (`stic.events.edges`,
  `stic.window.gmem-edges`, `stic.blocked.gram-write`, `stic.blocked.gram-read`, `stic.boot.grom-read-while-blank`,
  `stic.blocked.counters`, `stic.reset.cursor`, `stic.peek.value-equals-cpu-value`).
- `ctest --preset dev -R '^stic$'` — pass (115 ids, including the new `stic.disc.gram-store-second-card`).
- `ctest --preset dev -R '^machine$'` — pass.
- `build/dev/tests/ivs_tests_state --only state.restore.invariants-hold-reachable` — pass (23 programs, 411,075 unit
  boundaries, no INV-2 violation; graphics gate closed at 94,200 boundaries).
- `state.restore.roundtrip-fixed-point` — the synthetic-snapshot acceptance and every non-literal assertion pass. The
  case is still red on `stepped-snapshot-sha256`, a self-recorded repeatability literal that moved when plan 61-01 changed
  the generated selector. With that one literal regenerated the case passes end to end (validated locally, then reverted).
  The plan explicitly assigns this literal to plan 61-04.

## Deviations from Plan

### Deferred to later plans (by design)

- **Snapshot literals and digests are not re-blessed here.** The plan says "Do not change a snapshot literal here; plan 04
  regenerates the literals after this predicate is correct", and D61-06 forbids re-blessing a golden without an independent
  classification. The state suite's `state.save.canonical-stream-literal`, `state.literal.params-digest`,
  `state.literal.header-structure`, `state.read.describe-ok`, `state.cut.fixed-point-and-canonical` and
  `state.restore.roundtrip-fixed-point` remain red on the plan-04-owned literals. This is a pre-existing consequence of
  plan 61-01's selector change, not of this plan's edits; the INV-2 fix was validated to make
  `state.restore.roundtrip-fixed-point` pass once `stepped-snapshot-sha256` is regenerated.

## Known Stubs

None.

## Threat Flags

None — the diff touches test expectations, one test-only measurement helper, one derived-invariant replay and a docs row;
no endpoint, auth path, file access or trust boundary is added.

## Self-Check: PASSED

- All nine listed files exist and are committed across commits 0b6ca067, 33ced107, 449d90ee.
- `f9e4bddc..HEAD` is three commits; HEAD is 449d90ee.
- No snapshot literal, golden or display-on window was changed.
