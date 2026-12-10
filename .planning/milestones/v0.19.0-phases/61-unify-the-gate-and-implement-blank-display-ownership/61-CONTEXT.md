# Phase 61 Context — Unify the Gate and Implement Blank-Display Ownership

**Phase:** 61
**Requirements:** GRAM-03, GRAM-04, GRAM-05
**Date:** 2026-12-09

Synthesis of the approved roadmap and the four advisory reports from the v0.19.0
fan-out. Phase 60 reproduced the defect (Exit A): a display-off out-of-window
GRAM write is dropped. This phase fixes the proven layer.

## Locked decisions

- **D61-01 — One effective gate.** The blocked-write counter, the access effect
  and the memory store must observe the same effective gate for an access
  stamp. Remove or reconcile the counter-only bypass in
  `core/src/machine/machine_bus.c`; the store path in
  `core/src/memmap/memsys.c` must honor the same policy.
- **D61-02 — Blank-display ownership.** When the display latch is clear for the
  frame, the CPU retains graphics-memory access for the whole frame; when the
  display is enabled, the existing windows apply. Implement the
  `open-while-blank` policy value and select it in the profile; reconcile D-88
  (`grom-read-while-blank`) as subsumed. Keep the register-gate behavior
  explicit and tested; do not widen the display-on graphics window without
  source evidence.
- **D61-03 — Content-agnostic.** No card number, title, pattern, capture or
  fixture is special-cased. A second card number and byte pattern must pass.
- **D61-04 — Re-derived expectations.** `stic.window.gmem-edges` and
  `stic.blocked.gram-write` are re-derived with independent rationale (the
  policy change is the point, not a golden re-bless). Add a control proving an
  out-of-window write with the display on remains blocked.
- **D61-05 — Witness flips.** After the fix, Phase 60's
  `diag-gram-1-pass` scenario must pass (the card lands, pixels foreground),
  and `diag-gram-1-twin-drop` stays pass with the display-on drop poles.
  `stic.disc.gram-store` is updated: the blank-display write lands (backing
  `0x0080`, counter 0); the display-on out-of-window write stays dropped.
  Phase 60's `# expect-detail` and `guest-fail 10` registration are retired in
  the same change that makes the scenario pass.
- **D61-06 — No silent state drift.** The fix will move `mem.gate_open` and the
  state digest. List every affected golden/digest and classify it; Phase 62
  reconciles INV-2, snapshots and the benchmark. Do not re-bless a golden
  without an independent expectation.
- **D61-07 — Rights and release.** No commercial content, digest, capture,
  path or title-derived expectation. The owner-local BurgerTime re-run is a
  lead with `evidence: none`. No release, package or claim change.
- **D61-08 — Determinism.** The gate stays a pure function of machine time,
  the latch and the event cursor. No host clock, filesystem or new dependency.
- **D61-09 — Performance.** Keep the per-access change O(1); run the
  digest-asserted benchmark and record it.
- **D61-10 — Scope.** State/snapshot/digest reconciliation is Phase 62;
  flicker classification is Phase 63. This phase fixes the gate and its
  regressions only.

## Evidence carried in (lead, not evidence)

- Phase 60 Exit A: `mem 38D0 == 0080 got 0000` at 60,736 ticks; the authored
  positive fails, the display-on twin passes with the drop poles.
- Root-cause trace: the game's GRAM init sweep runs with the display latch
  clear; the unconditional `GMEM_CLOSE` drops writes outside 15,120 ticks.
- The split gate: `machine_bus.c` computes a local `open`; `memsys.c` gates the
  store separately. The `access_gating_when_off = 0` alternate zeroes the
  counter while the store still drops.
- Retarget measured: exactly `stic.window.gmem-edges` and
  `stic.blocked.gram-write` fail under the diagnostic patch; the rest of the
  112-case STIC suite stays green.

## Deferred

- INV-2, snapshot/digest and benchmark reconciliation (Phase 62).
- Display-on out-of-window census, flicker classification, core-vs-host
  (Phase 63).
- Any title-specific claim, release action or history change.
