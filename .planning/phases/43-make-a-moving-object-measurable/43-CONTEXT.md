# Phase 43: Make a Moving Object Measurable - Context

**Gathered:** 2026-12-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver one project-authored, rights-cleared objective that demonstrates the
existing `runner-process` path can observe scheduled logical input, a guest
response, a visibly moving STIC MOB, a nonzero collision and later guest
progress. The existing bounded entry differential passed, so `PLAY-03` remains
in scope. Keep the work within the existing runner, inventory and registry
paths; do not add a gate step, unique gate, control, fault, golden, dependency,
CI lane, installed artifact or compatibility claim.

</domain>

<decisions>
## Implementation Decisions

### Cross-layer witness
- **D-01:** Carry the frozen `PLAY-03` witness through implementation: assert
  consumed scheduled input and guest-state response; distinct MOB coordinates
  and corresponding raw pixels at two displayed checkpoints; nonzero STIC
  collision; and a later guest objective result. The same judge must reject a
  collision-to-progress suppression stand-in while input and visible motion
  stay live. Its input and visibility assertions must also fail when the
  guest response or rendered motion is suppressed. **Auto-selected from the
  frozen milestone acceptance and passing entry probe.**
- **D-02:** Use the existing `runner-process` CTest in development and release
  presets, the 60-second watchdog and at most 16 captured frames. Register one
  scenario and one `runner-process.judge.<slug>` ID (four expected executions
  across the presets), and add `PLAY-03` under the existing `runner-process`
  gate name. **Auto-selected from the frozen milestone scope.**

### Rights and evidence
- **D-03:** Use original project source and IVSS schedule with separate fixture
  manifests as needed; record MIT evidence, source/recipe/output digests and
  author attestation before the first committed run. Build generated cartridge
  images locally; do not commit them. **Auto-selected from W37, the fixture
  policy and the passing probe.**
- **D-04:** Reconcile the main important-gates registry and count expectation,
  all ten control-overlay registries, the nine existing overlay count files,
  and both good-tree requirement records/count file with the new `PLAY-03`
  row. Preserve `important-gates-count-stale` without a local count file and
  update its `EXPECT` while keeping the intended one-line discrepancy. This
  matches the verified Phase 42 control pattern. Recompute each real count
  from its own file. Keep D10 and D11 unperformed and outside the exit
  criteria. **Auto-selected from the frozen bookkeeping, Phase 42 pattern,
  and hard stops.**

### the agent's Discretion
- No unresolved owner preference remains after the milestone scope and entry
  differential. Research and planning may choose the concrete assembly,
  inventory slug, and same-judge stand-in construction, provided they preserve
  D-01 through D-04 and the listed guardrails.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Frozen scope and verification bounds
- `.planning/ROADMAP.md` — Phase 43 goal and success criteria.
- `.planning/REQUIREMENTS.md` — `PLAY-03` retention gate, exit evidence and
  traceability.
- `.planning/MILESTONE-CONTEXT.md` §§3.2–3.5 — gate delta, evidence, rights
  policy and downstream guardrails.
- `.planning/ops/GUARDRAILS-v0.10.md` §§1.2, 3–5 — carried rules, acceptance
  bounds, refusals and retarget/close order.
- `.planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md` —
  passing differential, calibrated schedule, independent observations and
  reason the phase is distinct from existing checks.

### Runner, scenario and fixture contracts
- `docs/runner.md` §§Scenario format: IVSS v1, Process-level tests, and
  Goldens — scenario semantics, runner-process boundary, report predicates
  and capture limits.
- `docs/fixture-manifest.md` — required fixture provenance, recipe, digest,
  license and rights fields.
- `docs/diagnostics.md` — current STIC MOB/collision diagnostic and Beacon
  Catch context used by the retention differential.
- `fixtures/FX-beacon-catch-1/manifest.json` and
  `fixtures/FX-beacon-catch-scenario-1/manifest.json` — project-authored source
  and IVSS manifest examples.

### Existing inventories and integration points
- `tests/runner-process-tap.sh` and `tests/CMakeLists.txt` — process-test
  implementation and registration.
- `data/expected/runner-scenarios.ids` and
  `data/expected/tests/runner-process.ids` — scenario and test-id inventories.
- `data/expected/important-gates.ids` and
  `data/expected/important-gates-count.ids` — requirement-to-gate mapping and
  count check.
- `.planning/phases/42-resolve-fixture-release-use/42-PATTERNS.md` and
  `42-03-PLAN.md` — all ten overlay registries, the nine local count pins,
  and the intentional stale-count control behavior.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `runner/ivs_run` and the IVSS parser/executor — already expose guest asserts,
  input schedules and captured raw video through the runner contract.
- `tests/runner-process-tap.sh` — drives the real runner, checks report
  outcomes, and contains same-judge negative-control patterns.
- `fixtures/FX-beacon-catch-1` and its scenario fixture — working examples of
  project-authored assembly, local image generation and rights manifests.

### Established Patterns
- Register scenarios in `data/expected/runner-scenarios.ids`; register test
  cases in `data/expected/tests/runner-process.ids`; run them through the
  existing CTest target in both presets.
- Keep authored assembly and IVSS schedules tracked and rights-cleared;
  generated images stay under the build tree.
- Give every predicate a live same-judge stand-in, keep input, guest state,
  raw video and collision observations separate, and bound captured frames.

### Integration Points
- Extend the runner-process case/judge path and the two existing inventories;
  do not create a new test suite or gate step.
- Add the `PLAY-03` row under the existing `runner-process` gate name and
  propagate its completed-requirement bookkeeping to the frozen registry
  mirrors.

</code_context>

<specifics>
## Specific Ideas

Use the final calibrated probe schedule as the starting point: profile
`intv-2609-ntsc-family-p1`, KEY_3 at tick 160,000, neutral input at 220,000,
and checkpoints at 150,000, 260,000 and 320,000. Preserve the probe's evidence
that the object moves between displayed frames, remains collidable and later
advances the guest score. Any adjustment must retain the same differential and
be frozen before the first committed runner execution.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within the frozen Phase 43 scope. Independent
emulator comparison remains gated in the mid-horizon roadmap; D10 physical
measurement and D11 owner-local image runs remain unperformed.

</deferred>

---

*Phase: 43-make-a-moving-object-measurable*
*Context gathered: 2026-12-03*
