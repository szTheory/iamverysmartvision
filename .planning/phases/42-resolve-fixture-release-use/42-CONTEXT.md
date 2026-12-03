# Phase 42: Resolve Fixture Release Use - Context

**Gathered:** 2026-12-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Make release permission verifiable for every committed fixture output selected by the complete tracked-file source archive, preserve the documented cold source build, and stop release of any specific output whose existing authorship evidence does not cover it. This phase updates the existing manifest check and its controls; it does not change archive membership or previously published artifacts.

</domain>

<decisions>
## Implementation Decisions

### Release archive and rights
- Carry forward D-94: preserve the complete tracked-file source archive and require effective redistributability plus explicit `allowed_use.release` for every included committed fixture output. Add the missing use to the seven records identified below, based on their existing project-authorship attestations and MIT evidence; stop an affected output if review finds its attestation does not cover it. Do not rewrite v0.7.1. — **Reversibility:** one-way — already distributed source bytes cannot be recalled, so the decision applies prospectively.
- The seven records are `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, `FX-boot-stub`, `FX-diag-cpu-1`, `FX-diag-ctrl-psg-1`, `FX-diag-stic-1`, and `FX-ivsc-vectors`. Their current manifest notes describe the listed source, schedule, listing, or text-vector outputs as project-authored; the records carry effective-yes MIT evidence and `author-attested` reviews. No contrary provenance was found in this record review.

### Manifest check and controls
- Use the existing `manifests` check and its source-archive path semantics. The checked output set must be nonempty; every selected committed output must join to a manifest that is effectively redistributable and includes `allowed_use.release`; empty or unmapped selections fail closed.
- Keep a positive authorized committed output in the same checker and extend the existing `manifests-unknown-committed` control with a separate effective-yes committed fixture whose output lacks `release`. Require a specific missing-release refusal while preserving the control's original unknown-rights refusal and the intended findings of other manifest controls.
- Reuse the existing `release-posture` gate name and control harness. Update the main important-gates registry and all mirrored fixture-tree registries and requirement counts required by `.planning/ops/GUARDRAILS-v0.10.md`; keep the unique gate count at 173. Do not add a gate step, dependency, CI lane, fault, golden, or new control id.

### the agent's Discretion
Choose local CMake factoring and fixture-control file layout that follow the current manifest checker and control harness, provided the frozen paths, findings, and recomputed counts remain exact.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/check/manifests.cmake` and `tools/check/manifest-lib.cmake` load and validate committed fixture manifests and their output paths.
- `tools/check/steps/manifests.sh` already runs this check inside the existing gate step.
- `tools/check/controls/manifests-unknown-committed` supplies the existing negative control; `tools/check/controls/_good/tree` supplies the positive fixture tree.

### Established Patterns
- Manifest validation uses fail-closed named findings, committed-file selection, and expected output assertions in per-control trees.
- Gate inventories and requirement completeness are mirrored across the main registry and fixture/control trees; count checks derive from those files.
- `tools/release.sh` builds the complete source archive from tracked files. `tools/check/steps/release-assets.sh` checks archive membership but does not currently enforce manifest `allowed_use.release`.

### Integration Points
- Extend the existing `manifests` preflight and its existing control suite.
- Add `PKG-07` coverage through `release-posture` in `data/expected/important-gates.ids` and the mirrored records/counts specified by the frozen guardrails.
- Preserve the cold source build from a fresh extraction of the unchanged tracked-file archive.

</code_context>

<specifics>
## Specific Ideas

Use the actual source-archive member set as the selected path set, join each committed fixture output to its manifest, and make the missing-`release` stand-in fail for that exact reason. Keep the old unknown-committed case live. The governing references are `.planning/MILESTONE-CONTEXT.md`, `.planning/ROADMAP.md`, `.planning/ops/GUARDRAILS-v0.10.md`, `.planning/REQUIREMENTS.md`, `docs/fixture-manifest.md`, and `tools/release.sh`.

</specifics>

<deferred>
## Deferred Ideas

Phase 43's authored moving-object objective remains conditional on its post-Phase-42 entry probe and is out of scope for this phase.

</deferred>
