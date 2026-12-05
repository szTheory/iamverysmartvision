# Phase 47: Localize Missing Playfield Geometry - Context

**Gathered:** 2026-12-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Trace the reported missing background geometry through a bounded project-authored scene, from guest writes and STIC row/card processing through native frame pixels and any exercised delivery boundary. Record the first reproducible mismatch against a pre-existing independent expectation, or document the specific evidence gap and the condition that would reopen the investigation. This phase does not qualify BurgerTime behavior, alter title-specific behavior, or combine the separate transition-flicker report with steady-play geometry.

</domain>

<decisions>
## Implementation Decisions

No hard-to-reverse technical or product-preference decision remained after applying the frozen milestone scope. The reversible technical choices are listed below.

### Decided autonomously
- [Witness and scope] Q: "What authored scene should anchor the investigation?" → Selected: "Use the existing FGBG diagnostic as a baseline and add only a bounded authored witness where a live hypothesis is not covered." — it is isolated to project-owned test fixtures and has no public contract impact.
- [Observation seams] Q: "Which observations should localize the first failing boundary?" → Selected: "Start with guest state, exact native pixels and frame delivery; drill down through existing STIC/video tests, and observe callback pixels only when the native frame passes." — the observation order can be changed by editing the phase plan without data migration.
- [Oracle and activation] Q: "What evidence is enough to judge the synthetic mechanism and activate follow-on phases?" → Selected: "Use frozen exact pixel/frame expectations plus live omission and stall controls; require a localized defect for Phase 48 and a separate judgeable transition for Phase 49." — these are phase-local acceptance choices and do not assert commercial compatibility.

### the agent's Discretion
Choose the exact authored scene layout, target coordinates, marker representation and minimal internal probe after source inspection. Keep every expected value fixed before its measured run and preserve an explicit no-reproduction route.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/scenarios/diag-stic-fgbg-pass.ivss`, `data/golden/diag-stic-fgbg-pass.expect`, and `data/video/frames/F-D1.frame` provide an authored FGBG baseline with hand-derived pixel predicates.
- `docs/video/frame-derivations.md` and `docs/video/diag-stic-1-derivation.md` document card rules and the existing frame expectation.
- `tests/stic/stic_fetch.c`, `tests/video/video_card.c`, and `tests/ivs_libretro_probe.c` cover row fetch, card rendering, and the current frontend callback probe.

### Established Patterns
- Keep guest progress, STIC writes/latches, native frame pixels, callback pixels and host presentation as separate observations.
- Use exact pixel predicates where geometry matters. Hashes and color counts establish repeatability or diversity only.
- Same-judge omission and liveness controls must prove the target can be missing while progress remains live and that a stalled/non-producing run is rejected.

### Integration Points
- The existing `ivs-run` scenario path supports guest memory assertions, bounded frame capture, exact pixel predicates and frame counts.
- `core/src/stic/stic_events.c` and `core/src/stic/stic_frame.c` contain the row/event and native-frame path; the libretro callback is a later boundary if the runner evidence points there.

</code_context>

<specifics>
## Specific Ideas

The owner reported that BurgerTime gameplay sprites appeared without much of the platform and ladder geometry, making it hard to tell when the chef was on a ladder. This report directs the investigation but has not been reproduced from permitted raw-frame evidence. Synthetic success will describe only the authored mechanism it exercises.

</specifics>

<deferred>
## Deferred Ideas

- Reproducing or qualifying the original BurgerTime scene remains separate owner-local evidence under D11 and applicable content rights.
- Start/death transition flicker remains a distinct conditional investigation; do not infer its cause from a steady-play witness.
- Controller-profile usability and the displaced MAME comparison remain outside this phase.

</deferred>
