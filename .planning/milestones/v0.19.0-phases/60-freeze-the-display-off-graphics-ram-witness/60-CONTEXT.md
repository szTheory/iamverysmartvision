# Phase 60 Context — Freeze the Display-Off Graphics-RAM Witness

**Phase:** 60 — Freeze the Display-Off Graphics-RAM Witness
**Requirements:** GRAM-01, GRAM-02
**Date:** 2026-12-09

This context is the orchestrator's synthesis of the owner's fan-out instruction
and four advisory reports (root cause, rights-safe witness, flicker, adversarial
review). The owner asked for a coherent recommendation set and to auto-follow
it; these are the resulting locked decisions for this phase. They are not
commercial-title claims and do not replace D10 hardware measurement.

## Goal

Freeze a project-authored witness that reproduces, on the old core, the dropped
graphics-RAM write that hides playfield geometry: a GRAM card written while the
display latch is clear and past the modeled graphics-memory window, with its
expected backing and blocked-write counter frozen before any run, plus a
display-on out-of-window twin control. If the authored guest passes on the old
core, record a bounded no-reproduction and change no behavior.

## Locked decisions

- **D60-01 — Project-authored only.** The witness is an original CP1610 program
  built with the in-tree `ivs_asm` and `ivs_pack` (MIT). No commercial ROM,
  EXEC/GROM, capture, digest, path, frame or title-derived expectation enters
  the repository, CI or release. No new dependency.
- **D60-02 — The positive case.** In frame 0, with no display strobe (latch
  clear), delay past the modeled graphics-memory window, then write one GRAM
  card. Wait to a later frame, strobe the display inside the register window,
  and write a BACKTAB word referencing that GRAM card. The raw frame and a
  `mem` observation must show the card.
- **D60-03 — The twin control.** A display-on twin performs the same
  out-of-window write with the display enabled. It isolates the defect to the
  display-off + out-of-window condition and must keep its expected behavior
  after the fix.
- **D60-04 — Expectations frozen first.** The expected GRAM backing word, the
  blocked-write counter, the displayed flag and at least one foreground and one
  background pixel are hand-derived from the card rules and written down before
  the first run. A frame hash is repeatability only, never accuracy.
- **D60-05 — Reproduce or falsify.** On the old core the positive case must
  fail with the card absent and the drop observable. If it passes, Exit B is a
  bounded no-reproduction: record the test, controls and layer evidence, change
  no behavior, and Phases 61–63 do not run.
- **D60-06 — Observation mechanics.** Use `assert mem` (gate-sensitive
  `ivs_machine_peek`) and `assert frame <n> pixel` / `displayed` assertions.
  `--video-raw` and `--frame-ppm` are refused for `content ... user`; do not
  use them. `capture video` may hold frames in memory without writing files.
- **D60-07 — Layer order.** Record the first disagreeing layer in order: gate
  state, blocked-write counter, GRAM word, row latch, then rendered pixel.
- **D60-08 — Split-gate observation.** Under the shipped policy the counter and
  the store both drop. Under the `open-while-blank` alternate the counter
  reports open while the store still drops. Record both observations; the
  second is the mechanism, not only the symptom.
- **D60-09 — Rights boundary.** The owner-local BurgerTime run is a lead with
  `evidence: none`; it is never a fixture, oracle, golden or claim. VIS-02 and
  VIS-03 remain deferred under their existing gates.
- **D60-10 — No scope creep.** This phase freezes the witness and localizes the
  drop. The fix, state/snapshot work and flicker classification belong to
  Phases 61–63. No release, package or claim change.

## Evidence carried in (lead, not evidence)

- Headless reproduction with the owner-local BurgerTime IVSC, EXEC and GROM:
  gameplay BACKTAB references GRAM cards 26–39, GRAM is empty except card 4, and
  a diagnostic build that allows GMEM writes with the display latch clear fills
  GRAM and renders the ladders.
- Root-cause trace: the game writes cards 0–46 in frames 2–8 with the display
  latch clear; 2,449 of 6,173 GRAM writes fall outside the modeled window and
  are dropped; referenced ladder cards are fully lost.
- Frame-9 `$0020` display-enable strobes land outside the register window and
  are dropped — a related symptom for Phase 63.
- Existing tests: `stic.window.gmem-edges` and `stic.blocked.gram-write`
  encode the current policy; `stic_disc.c` G2 asserts only the counter.

## Deferred

- The content-agnostic fix and policy value (Phase 61).
- State/snapshot/digest reconciliation (Phase 62).
- Display-path classification, display-on out-of-window census and flicker
  (Phase 63).
- Any title-specific claim or release action.
