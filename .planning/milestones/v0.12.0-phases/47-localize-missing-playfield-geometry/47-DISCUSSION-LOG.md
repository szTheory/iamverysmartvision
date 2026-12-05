# Phase 47: Localize Missing Playfield Geometry - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-04
**Phase:** 47-Localize Missing Playfield Geometry
**Areas discussed:** Witness and scope, observation seams, oracle and phase activation

## Witness and scope

| Option | Description | Selected |
|--------|-------------|----------|
| Existing diagnostic alone | Reuse `diag-stic-fgbg-pass.ivss` and its static frame expectation as the complete witness. | |
| Existing diagnostic as baseline plus a minimal authored witness for uncovered live hypotheses | Preserve the existing expectations and add a bounded project-authored scene only when needed to cover card-source/GROM behavior and a progression marker. | ✓ |

**User's choice:** No prompt: this reversible technical choice was selected autonomously.
**Notes:** Existing diagnostic uses a zero-filled GROM and captures one static frame; the frozen scope says to distinguish a viable GROM hypothesis with an original nonzero authored pattern and exact expected pixels.

## Observation seams

| Option | Description | Selected |
|--------|-------------|----------|
| Use only the runner's native frame | Compare the authored scene against native pixels and stop at that seam. | |
| Trace guest state, native frame, then targeted internal or callback seams | Start with guest marker, exact pixels and delivery; narrow through existing STIC/video tests; inspect the libretro callback only if native output passes and delivery remains suspect. | ✓ |

**User's choice:** No prompt: this reversible technical choice was selected autonomously.
**Notes:** Callback pixels do not show RetroArch presentation. Existing callback probe checks frame count and color diversity, not target geometry.

## Oracle and phase activation

| Option | Description | Selected |
|--------|-------------|----------|
| Use a frame hash, color count or screenshot shape | Compact output checks that do not name the target geometry. | |
| Freeze exact pixel/frame expectations and require live omission and stall controls | Judge target geometry against a named derivation while proving guest/frame progress and detecting a missing-feature control. | ✓ |

**User's choice:** No prompt: this reversible technical choice was selected autonomously.
**Notes:** Phase 48 needs a relevant localized defect. Phase 49 needs a distinct sequence with independently expected display state and cadence; synthetic behavior cannot qualify authentic BurgerTime timing.

## the agent's Discretion

Select the smallest exact scene layout, marker and target coordinates after source inspection; keep the expected observation fixed before measurement.

## Decided autonomously

[auto] [Witness and scope] — Q: "What authored scene should anchor the investigation?" → Selected: "Use the existing FGBG diagnostic as a baseline and add only a bounded authored witness where a live hypothesis is not covered." (reversible technical — isolated project-owned fixtures do not change public contracts)

[auto] [Observation seams] — Q: "Which observations should localize the first failing boundary?" → Selected: "Start with guest state, exact native pixels and frame delivery; drill down through existing STIC/video tests, and observe callback pixels only when the native frame passes." (reversible technical — the probe order can change within existing seams)

[auto] [Oracle and phase activation] — Q: "What evidence is enough to judge the synthetic mechanism and activate follow-on phases?" → Selected: "Use frozen exact pixel/frame expectations plus live omission and stall controls; require a localized defect for Phase 48 and a separate judgeable transition for Phase 49." (reversible technical — these are phase-local acceptance choices, not compatibility claims)

## Deferred Ideas

- Original BurgerTime reproduction and compatibility qualification remain subject to owner-local evidence and content rights.
- Transition flicker is a separate conditional phase.
- Controller usability and the displaced MAME comparison remain outside this phase.
