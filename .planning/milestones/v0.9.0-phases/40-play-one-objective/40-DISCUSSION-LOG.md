# Phase 40: Play One Objective - Discussion Log

> **Audit trail only.** Decisions are captured in `40-CONTEXT.md`.

**Date:** 2026-12-02
**Phase:** 40-Play One Objective
**Areas discussed:** Gameplay loop and feedback

---

## Gameplay loop and feedback

| Option | Description | Selected |
|--------|-------------|----------|
| Catch a moving beacon | Move a catcher between two lanes; press when a moving beacon reaches the selected lane. One catch scores, completes the declared objective, and plays a PSG blip. State, pixels and sound can be observed separately. | ✓ |
| Bounce and return | Move a paddle to return a bouncing object. This supports a longer loop but adds bounce and boundary state to the bounded trace. | |
| Shoot a moving target | Move and fire at a target. This makes the action visible but adds projectile lifecycle and collision cases. | |

**Selection:** Auto-selected the advisor's moving-beacon recommendation under the owner-delegated autonomous decision policy in `.planning/AUTONOMY.md` §1–2. No owner response was required.

**Evidence and tradeoff:** The existing runner can schedule controller input and assert guest memory, raw frame pixels, PSG records and raw audio (`docs/runner.md`). Existing project-authored assembly and the MOB diagnostic establish local video/audio seams (`fixtures/FX-demo-lamp-tone-1/lamp-tone.asm`, `data/scenarios/diag-stic2-mob-pass.ivss`). The Intellivision II service manual describes controller input, object positioning and PSG output; the MAME Intellivision driver exposes the corresponding cartridge, STIC and PSG devices. These sources establish feasibility context, not tested compatibility or a working Phase 41 path. The catch loop minimizes state for a semantic trace; a mistimed or removed-action stand-in must still reject a canned success animation.

## Decided autonomously

[auto] [Gameplay loop and feedback] — Q: "Which original game loop best fits one bounded, independently observable objective?" → Selected: "Beacon Catch: move between two lanes, time an action to catch the moving beacon, score once, and emit a synthesized PSG blip." (delegated product choice under owner authorization 2026-11-09; auto-selected from the researched recommendation per `.planning/AUTONOMY.md` §2)

[auto] [Fixture provenance] — Q: "How should the separate IVSS scenario manifest represent the authored schedule?" → Selected: "Record the committed IVSS schedule in its own manifest with `recipe: null` and its output digest; do not invent a generator." (the manifest schema defines `recipe: null` for material that is not built; this preserves the frozen fixture boundary without new tooling)

## the agent's Discretion

- Exact assembly layout, memory addresses, art patterns, input bytes and ticks, coordinates, checkpoint values, audio sample positions, and run bounds; freeze the expected values before the first fixture run.
- Keep the title in the play scene; no separate menu/attract state is needed.

## Deferred Ideas

None.
