# Milestone discussion log — v0.10.0

**Date:** 2026-12-03 · **Decision:** select the next milestone under delegated autonomy. This record preserves the milestone-choice fan-out and the distinct five-point upstream scoping pass required by `.planning/AUTONOMY.md` §2 and `.planning/ops/MILESTONE-RITUAL.md` §§3–4.

## Candidates considered

| Candidate | Why it was plausible | Disposition |
|---|---|---|
| Resolve fixture release permission and keep the complete source archive | Seven committed, effective-yes, MIT and author-attested fixture manifests omit `release`, while `tools/release.sh` archives all tracked files | **Select Phase 42.** This is a concrete project-contract mismatch to close before another release. Correct the records and enforce the rule in the existing manifest gate; do not rewrite the published v0.7.1 artifact. |
| Add another authored objective for a moving STIC object and collision | The seed calls for measurable playability; Beacon Catch uses guest-owned collision logic, while static and low-level STIC tests already exist | **Conditional Phase 43.** Retain only if a pre-planning differential demonstrates a collision-to-progress failure that the existing checks miss while input and visible motion remain live. Otherwise drop it. |
| Independent emulator comparison | Independent implementation would provide evidence beyond the shared core | Keep as a mid-roadmap candidate: no permitted, pinned executable plus repeatable firmware, input and semantic observation path is established. No lane or claim follows yet. |
| Real-title compatibility or physical qualification | The owner has private title observations and unresolved device questions | Exclude. D11 owner-local images and D10 hardware measurements are explicit hard stops. |

## Milestone-choice fan-out

| Lens | Recommendation and adversarial check |
|---|---|
| Product / integration | A second authored objective is useful only if it closes a distinct integration gap. A redundant fixture adds maintenance without more evidence; real-title work remains D11-gated. |
| Technical / architecture | Cross guest input, visible STIC MOB motion, collision observation and guest progress through the existing runner seam. Existing device tests and Beacon Catch do not yet establish that combined dynamic failure class, so require an entry probe. |
| QA / evidence | For release-use, guard the nonempty manifest/output join, an authorized positive and a specific missing-release negative in the same existing checker. For playability, keep state/input/raw pixels/collision/result separate and run the must-fail stand-in through the same judge. |
| Rights / security / operations | Existing author attestations and MIT evidence support the narrow correction if each remains valid. Keep the complete source archive; add `release` to seven records; do not rewrite v0.7.1. Preserve D10/D11, add no lane, dependency or new gate machinery. |

**Adversarial pass:** the release mismatch could indicate a real restriction, so check the existing rights evidence rather than assuming the MIT label settles it; current records identify project-authored, author-attested source and no third-party ownership. The dynamic objective could merely repeat `diag-stic2` and Beacon Catch; it remains droppable unless a frozen mutation passes both existing checks and fails the new same-judge result. Neither concern changes the selected Phase 42 prerequisite or the conditional Phase 43 rule.

**Auto-selection:** v0.10.0 “Visible Objects, Measurable Playability.” The user selected the dormant playability seed to carry forward at the v0.9.0 close. Further research is unlikely to change the ranking: the release mismatch is evidenced in the manifest/archive contract, and the remaining uncertainty has bounded local falsifiers.

## Separate five-point upstream scoping fan-out

| Point | Frozen answer | Artifact |
|---|---|---|
| Phase decomposition | 42 Resolve Fixture Release Use; 43 Make a Moving Object Measurable, droppable before planning on the frozen differential | `.planning/research/v0.10.0-scoping-1-phase-decomposition.md` |
| Gate cost/evidence | Use existing `manifests` step and an extended existing control; if retained, use `runner-process`; no new step, fault, golden, control or CI lane | `.planning/research/v0.10.0-scoping-2-gate-cost.md` |
| Rights/format/packaging | Keep complete tracked source archive; add explicit `release` permission to seven attested MIT fixtures; no history rewrite; original-only manifests for a new fixture | `.planning/research/v0.10.0-scoping-3-rights-format-packaging.md` |
| Verification | Positive nonempty archive/manifest join and specific release refusal; same-judge input/MOB/collision/progress liveness and stand-in; local probe first | `.planning/research/v0.10.0-scoping-4-verification.md` |
| Guardrails/autonomy | v0.10-specific W36/W37, inherited guardrails by citation, D10/D11 preserved, D-86 apparatus remains retired, §7 clean close | `.planning/research/v0.10.0-scoping-5-guardrails-autonomy.md` |
