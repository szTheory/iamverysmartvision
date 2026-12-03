# Phase 40: Play One Objective - Context

**Gathered:** 2026-12-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Create one original, rights-clean objective program and its canonical IVSS schedule. Through the existing `runner-process` path, prove that bounded logical input changes guest state, advances a scored objective, moves a visible object in raw frames, and emits digital audio. Keep the source, scenario and their fixture manifests/recipes tracked; keep generated cartridge/reference payloads and captures out of tracked and release paths. This phase adds no new gate step, compatibility claim, host UI/input mapping, frontend or physical-hardware evidence.

</domain>

<decisions>
## Implementation Decisions

### Gameplay loop and feedback
- Delegated product decision, auto-selected from the advisor comparison under `.planning/AUTONOMY.md` §1–2: make the authored title **Beacon Catch**. The player moves a catcher between two lanes and presses an action when a moving beacon reaches the selected lane; one successful catch advances the score to the declared one-catch objective and emits a short project-generated PSG tone. Keep graphics original and geometric; use no third-party artwork, glyphs, music or firmware.
- Prefer a guest-owned lane/action/score state machine over STIC collision flags as the objective oracle. It keeps the objective semantics observable in guest state and pixels, and avoids making Phase 41 depend on collision behavior that is outside this objective.
- Keep the title visible in the playable scene; do not add a separate menu or attract flow. The runner starts directly in the bounded scenario and can observe the title, input response and objective in one trace.

### Fixture and verification boundary
- IVSS is the only committed logical-input schedule. Keep the original program fixture and scenario fixture in separate manifests with explicit permissions. The program manifest has its assembler/packer recipe; the directly authored IVSS manifest records `recipe: null` and the schedule digest because that material is not built. Do not add a synthetic scenario generator to make the recipe non-null. Build packed images and any reference-emulator payloads only under build or per-task temporary directories.
- Put repeatable runner coverage in the existing `runner-process` / `c-tests` path. Do not add a gate step, output golden, fault, control or compatibility claim; any proposed registered mechanism needs a named retirement under I18.
- For each claimed predicate, keep the accepting observation, a liveness guard and its same-judge must-fail stand-in. In particular, input consumption must be paired with guest response; visible movement with changed object state and pixel probes; every captured frame with a nonblank marker; and sound with both a PSG record and delivered raw samples.
- Keep machine progress, consumed logical input, guest state, raw frame slots/pixels, PSG records, delivered raw audio and any later host presentation as distinct observations. Capture at most 16 frames and use the existing runner watchdog.

### the agent's Discretion
- Exact assembly layout, source/listing generation details, memory addresses, graphics patterns, input bytes/ticks, object coordinates, checkpoint values, audio sample positions and tick/wall bounds are implementation choices. Freeze exact expected predicates before the first fixture run, using the existing runner and fixture conventions.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `fixtures/FX-demo-lamp-tone-1/lamp-tone.asm` and its manifest show the project-authored assembly, generated listing, recipe digests, rights statement and build-only cartridge pattern.
- `data/scenarios/demo-lamp-tone-idle.ivss` shows bounded input-free play, state/frame/PSG/audio assertions and the 13-frame capture precedent.
- `data/scenarios/diag-stic2-mob-pass.ivss` and `docs/video/diag-stic-2-derivation.md` show moving-object register and raw-pixel observations.
- `docs/runner.md` documents scheduled controller words, guest-state and frame/pixel assertions, PSG/audio captures, tick bounds and the 16-frame ceiling.
- `tests/runner-process-tap.sh` and `data/expected/tests/runner-process.ids` contain the current real-process scenario test seam and test inventory.

### Established Patterns
- The `.asm` source is authoritative; the generated assembler listing is committed and equality-checked. Packed images are build outputs.
- Scenario and program fixtures have separate manifests and recipes. Rights and allowed-use fields are explicit.
- A runner report that accepts input is not enough: assert the guest-side response and objective state, with positive observations and intended-reason negative controls.

### Integration Points
- The authored source is assembled and packed into the existing build image directory, then named by an IVSS scenario using the project boot stub and zero GROM.
- The scenario runs through the existing `runner-process` case path. Its inventory remains in the existing test/gate system.

</code_context>

<specifics>
## Specific Ideas

- Frozen phase and milestone requirements: `.planning/ROADMAP.md`, `.planning/REQUIREMENTS.md`, `.planning/milestones/v0.9.0-CONTEXT.md`, `.planning/ops/GUARDRAILS-v0.9.md`, and `.planning/milestones/v0.9.0-scoping-2-gate-cost.md` through `-5-guardrails-autonomy.md`.
- The independent comparison in Phase 41 uses MAME first only if a pinned, rights-clean and repeatable path can run the authored fixture. This mechanic is intended to expose compact semantic observations; it does not establish that MAME can run the fixture.
- The advisor compared a moving-beacon catch, bounce-and-return, and shooting a moving target. Catching the beacon was selected because it needs fewer state transitions and yields separate player position, beacon position, score, pixel and sound observations. An adversarial check requires a mistimed or removed-action stand-in so a canned animation cannot satisfy the objective.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within the phase boundary.

</deferred>
