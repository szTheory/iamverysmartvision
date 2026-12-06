# Phase 54: Audit diagnostic coverage and independent oracles - Context

**Gathered:** 2026-12-05
**Status:** Ready for planning

<domain>
## Phase Boundary

Produce a reviewable map of compatibility discrepancies and claims to existing project-owned fixtures, IVSS scenarios, goldens, and assertion-bearing expected test IDs. Distinguish implemented behavior and repeatability from independent support for an expected result. Select a candidate only when its behavior is genuinely uncovered and has a permitted independent basis, exact profile and schedule assumptions, a bounded observation, guest-progress liveness, and a same-judge live must-fail control. If no candidate passes, record the missing evidence and exact reopening condition as a bounded no-go, then drop conditional Phase 55 before it is planned.

This phase is an audit. It does not authorize a new fixture, implementation, external emulator or media, hardware or owner-media use, a claim, a dependency, CI expansion, package change, software version, tag, or release. Keep D10, D11, P2, rights, and package-readiness boundaries in force.

</domain>

<decisions>
## Implementation Decisions

### Audit boundary
- Inventory every open or partial discrepancy and every compatibility claim against current fixtures, scenarios, goldens, and assertion-bearing test IDs. Keep resolved discrepancy rows visible as context, not candidate gaps. Do not infer that an `open` discrepancy is untested merely from its status.
- Deep-screen only candidate behaviors. For each, record why current coverage does not exercise the target failure mode, the independent source or derivation and its lineage, exact profile/schedule assumptions, expected observation, minimal reproduction, execution bound, liveness condition, and same-judge negative that removes the target result while unrelated activity remains live.
- If no candidate meets every gate, produce a bounded no-go naming the missing source/oracle and exact evidence needed to reopen. Do not add a test to increase counts or encode the implementation's current behavior as its own oracle.
- Keep the map and its citations phase-local and reviewable. Do not run the emulator or tests merely to make a candidate look supported; this phase's result is a source and coverage audit.

### Decided autonomously
- [Audit boundary] Q: "How broad should the discrepancy and claim inventory be before ruling a behavior uncovered?" → Selected: "Map all open/partial discrepancy rows and all claims to the current diagnostic inventories, with resolved rows retained as context; deep-screen only candidate gaps." — The read-only crosswalk can be expanded or corrected before planning without changing code, public contracts, rights, or compatibility claims.

### the agent's Discretion
Choose a concise phase-local artifact layout and organize the crosswalk so each row can be traced to the exact fixture, scenario, golden, expected test ID, and oracle lineage. Candidate acceptance gates and the conditional Phase 55 drop rule are fixed by the milestone records.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/discrepancies.json` and `data/claims.json` are the source ledgers to audit.
- `fixtures/*/manifest.json`, `data/scenarios/*.ivss`, `data/golden/`, and `data/expected/tests/*.ids` provide existing fixture provenance, guest scenarios, expected output records, and assertion inventory.
- `docs/runner.md`, `docs/fixture-manifest.md`, and the relevant CPU/STIC reference notes describe the runner and existing oracle lineage.

### Established Patterns
- Fixture manifests retain project authorship, recipe, and allowed-use details; generated guest images remain build outputs.
- IVSS cases state setup, schedules, assertions, and bounds. Positive and negative scenarios can share a judge, but a live negative must preserve unrelated guest progress.
- Expected test IDs are registered in the existing test inventory. A repeated digest or agreement among components sharing an implementation is repeatability, not independent accuracy evidence.

### Integration Points
- The phase-local coverage map and case-contract or no-go record provide the exit evidence for DIAG-01.
- Update requirement traceability and the active roadmap only after the audit result establishes whether DIAG-02 is activated or dropped.
- Do not change runner code or the recurring gate in this audit phase.

</code_context>

<specifics>
## Specific Ideas

Use a row-by-row crosswalk for all open/partial discrepancy entries and claims. Separate direct coverage from partial/indirect coverage and from no matching test. Preserve the distinction between (1) what the implementation and current tests do, (2) what the permitted source or independent derivation supports, and (3) what remains unknown. The prior `v0.15.0-coverage-to-oracle-audit.md` is a targeted review, not a substitute for this census.

</specifics>

<deferred>
## Deferred Ideas

Phase 55 remains conditional and is dropped before planning on a no-go. Owner-facing smoke is optional and supplemental only for a specific subjective question. Commercial titles, third-party ROMs, external emulator builds, a menu/UI phase, physical qualification, owner-held EXEC/GROM, and any release or compatibility claim remain out of scope under the frozen milestone context.

</deferred>
