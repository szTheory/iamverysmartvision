# Phase 53: Prove a Permitted MAME 0.289 Route - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

Determine whether the exact official MAME 0.289 candidate can run the existing project-authored Beacon Catch objective under its committed IVSS input schedule, expose the required guest observations, and pass the frozen positive and negative controls. A bounded, candidate-specific no-go is a complete outcome. This phase does not authorize a comparison, title media, MAME integration, core changes, claims, CI work, package changes, or release activity.

</domain>

<decisions>
## Implementation Decisions

### Frozen phase contract
- **D-106:** Carry forward the frozen v0.14.0 milestone context and guardrails without amendment. Phase 54 remains conditional on every Phase 53 go condition and both controls passing.
- Resolve the official `mame0289` tag, full tag object and peeled commit, then review the exact executable's source, notices, bundled code, system libraries, dependencies, and available host tools before checkout or build. Stop before checkout/build if any applicable term or dependency is unclear or restricted.
- Use only the project-authored boot stub, Beacon Catch source, and committed IVSS schedule. Keep any source, build, conversion, configuration, logs, and raw outputs inside one task-owned temporary directory. Do not install globally, change system packages, patch MAME, add dependencies, use owner-held or third-party media, or try another candidate.
- Preserve guest input samples `$DE`, `$FF`, `$DB`, `$FF` at ticks 119472, 179208, 238944, and 298680; progress 0/2/3/5/8 at ticks 40000/150000/200000/340000/520000; named semantic checkpoints; a 10-second scenario limit; and a 60-second outer watchdog.
- If runtime is permitted, use one live positive route and the same judge for a frozen-progress control and a live `KEY_9`-suppressed control. If an earlier blocker prevents runtime, mark both controls not run with that blocker.
- Keep the conclusion specific to this source pin and authored fixture. Retain only allowed scalar provenance and observations, stop task-owned processes, remove the temporary directory, and verify cleanup.

### the agent's Discretion
The exact read-only source inspection, already-installed tooling checks, and scratch-only probe implementation are at the agent's discretion within the frozen scope. Any uncertainty at a listed stop boundary is a refusal to proceed, not permission to infer or substitute.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `fixtures/FX-boot-stub-2/` contains the project-authored boot-stub source and listing; its manifest says it is a test substitute, never the real EXEC.
- `fixtures/FX-beacon-catch-1/` contains the Beacon Catch source/listing, with project-authored provenance and a local build recipe.
- `data/scenarios/beacon-catch-objective.ivss` and `fixtures/FX-beacon-catch-scenario-1/manifest.json` freeze the guest input schedule, sample ticks, progress checkpoints, semantic assertions, and the 10-second scenario bound.

### Established Patterns
- Fixture manifests record source, recipe, hashes, license, allowed use, and redistributability. Generated images stay in ignored build output.
- Phase 40's project-runner stand-ins are historical project-core evidence only; this phase must independently prove the MAME route and its same-judge controls.

### Integration Points
- Phase evidence belongs in phase-local result, route, and verification records. Do not add persistent gates, test IDs, claims, dependencies, or package members.
- The milestone state and roadmap must record a Phase 53 no-go and drop Phase 54 before it is planned, or preserve Phase 54 only after a verified go.

</code_context>

<specifics>
## Specific Ideas

Follow `.planning/ops/GUARDRAILS-v0.14.md` and `.planning/milestones/v0.14.0-CONTEXT.md` as the frozen contract. Distinguish source identity from rights permission, scheduled host input from guest-sampled input, host activity from guest progress, unavailable evidence from agreement, and observed facts from refusal or untested conditions.

</specifics>

<deferred>
## Deferred Ideas

Phase 54 comparison is deferred unless Phase 53 is a verified go. VIS-02, VIS-03, controller work, title investigation, core repairs, other emulator candidates, recurring CI, public claims, packaging, and releases remain outside this phase under their existing gates.

</deferred>
