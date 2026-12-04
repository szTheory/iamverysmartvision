# Milestone context: v0.10.0 “Visible Objects, Measurable Playability”

**Frozen upstream artifact.** Written 2026-12-03 under `.planning/ops/MILESTONE-RITUAL.md`. The milestone-choice fan-out is in `.planning/MILESTONE-DISCUSSION-LOG.md`; its separate five-point upstream scoping pass is in `.planning/research/v0.10.0-scoping-*.md`.

**Owner direction:** carry forward the playability seed `.planning/seeds/SEED-261202-0ih-playability-feedback-loop.md`. Automate repeatable feedback early, use project-authored or redistributable content, and compare independent emulators only when the path is permitted and repeatable. The owner delegated reversible milestone choices to researched recommendations (`.planning/AUTONOMY.md` §1–2).

## 1. Why this milestone, and what it is

### Opening state

| Observation | Value | Source and limit |
|---|---|---|
| v0.9.0 complete | Closed 2026-12-03; current opening branch starts at main commit `00cc6dc2594fd9c8eef1fb06a28a78bad6cbaac9` | `.planning/milestones/v0.9.0-MILESTONE-CLOSE.md`; no emulator test is rerun by the scope decision |
| Latest published software | v0.7.1 prerelease from `3a5b9d5dab616b6ff94cda058ff55f1884ea80f1` | v0.9 close; software version remains separate from the v0.10.0 milestone label |
| Release-use mismatch | Seven committed, effective-yes, MIT and author-attested fixture manifests omit `release`: `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, `FX-boot-stub`, `FX-diag-cpu-1`, `FX-diag-ctrl-psg-1`, `FX-diag-stic-1`, and `FX-ivsc-vectors` | `docs/fixture-manifest.md`, those fixture manifests, `tools/release.sh`, and `tools/check/steps/release-assets.sh`; the full source archive includes tracked files while the archive checker does not inspect fixture `allowed_use` |
| Rights interpretation | This is a recorded project-contract mismatch and an authorization record gap; current evidence does not establish a third-party rights violation | Existing author attestations and MIT evidence; no change to already published v0.7.1 or published history |
| Candidate cross-layer gap | Beacon Catch uses guest-owned collision logic; low-level STIC MOB/collision tests and a static collision diagnostic already exist | v0.9 runner fixture, `data/expected/important-gates.ids`, and `docs/diagnostics.md`; a distinct dynamic MOB-to-collision-to-progress failure is not yet demonstrated |
| Gate inventory | `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `gates=173`, `lines=511` | Recomputed in the Phase 41 closing gate at the unchanged v0.9 tree; no implementation changed on the main commit since that gate |
| Test inventory | 2,589 test ids; 5,178 expected runs, 5,172 executed and 6 skipped | `.planning/milestones/v0.9.0-phases/41-compare-and-close-the-loop/41-VERIFICATION.md`; each suite runs in development and release presets |
| Claims and package | 29 claims (28 provisional, 1 established); 11 installed files; 0 listed binaries; 11 handoff rows | `data/claims.json`, package inventories, and `data/expected/handoffs.ids`; this milestone adds no claim or installed surface |
| Hosted CI | 162 rows. Last five runs: `47148736949`, `47169587927`, `47170401360`, `47176458578`, `47177156395`; medians `cpu_s=469`, `build_s=37`, `test_s=131`, `gate_s=167`, `total_s=186`. All totals are below 300 seconds. | Recomputed from `.planning/ci-runs.tsv`; retain D-86's single review trigger and do not change hosted scheduling |
| Hard stops | D10 physical measurement and D11 owner-local real EXEC/GROM runs remain unperformed | `.planning/PROJECT.md`; neither is required for acceptance here |

### Goal

Before another release, make fixture permissions agree with the complete tracked-file source archive. Keep that archive and correct the seven author-attested MIT manifests, with a fail-closed assertion in the existing manifest gate path. Then add one small project-authored moving-object/collision objective only if a bounded entry probe proves a distinct integration failure beyond the existing STIC diagnostic and Beacon Catch. The objective must connect logical input, live visible MOB motion, STIC collision observation and a guest progress/result change through the existing `runner-process` seam.

The objective phase is droppable after Phase 42 and before Phase 43 planning if the differential failure cannot be shown. Independent-emulator comparison stays a mid-horizon candidate until a permitted, pinned executable and repeatable firmware/input/semantic-observation path exist. This scope makes no commercial-title or hardware claim and does not perform D10 or D11 work.

## 2. Milestone-choice fan-out and auto-selection

The four-lens fan-out and candidate alternatives are recorded in `.planning/MILESTONE-DISCUSSION-LOG.md`.

| Lens | Finding |
|---|---|
| Product / integration | A second objective is useful only if it exposes a distinct integration failure; otherwise improve no behavior by adding a duplicate fixture. A real title requires D11 inputs and remains excluded. |
| Technical / architecture | Existing low-level MOB/collision tests and Beacon Catch leave a plausible guest-input → visible STIC MOB → collision → guest-progress seam. Keep the phase conditional on a differential probe. |
| QA / evidence | Put the manifest rule in the existing `manifests` path with a nonempty checked-set guard, an authorized positive, and an effective-yes/missing-release must-fail fixture. For a retained objective, require separate input, guest-state, raw-pixel and collision/result observations with a live same-judge falsifier. |
| Rights / security / operations | Preserve the full source archive if existing authorship attestations remain valid; add `release` to the seven project-authored MIT manifests and prevent recurrence before publication. Do not rewrite v0.7.1. Keep no new CI lane or dependency. |

**Auto-selected: v0.10.0 “Visible Objects, Measurable Playability.”** Phase 42 resolves the source-release contract mismatch before the next release. Phase 43 is retained only after its entry probe demonstrates a distinct cross-layer failure class; otherwise it is dropped before planning. Further candidate research is unlikely to change this choice: the release contract and author-attested fixture evidence are present, while the remaining unknowns have explicit local falsifiers. The user selected the dormant seed to carry forward at the v0.9.0 close.

## 3. Frozen upstream scoping pass

The separate five-point pass is frozen in `.planning/research/v0.10.0-scoping-1-phase-decomposition.md` through `-5-guardrails-autonomy.md`.

### 3.1 Phase sequence

| Phase | Name | Required exit |
|---|---|---|
| 42 | Resolve Fixture Release Use | Keep full source archive membership. Add `release` to the seven effective-yes, MIT, author-attested fixture manifests. Existing `manifests` gate refuses an included committed fixture output lacking effective redistributability or `allowed_use.release`; its checked set must be nonempty, include a positively authorized output, and join output paths to manifest entries. Extend an existing control with a second effective-yes committed fixture that omits `release`, preserving the existing unknown-committed negative. |
| 43 | Make a Moving Object Measurable | **Droppable before planning.** Retain only if a bounded project-authored entry probe demonstrates a collision-to-guest-progress failure that existing low-level MOB/collision checks and Beacon Catch do not catch, while input and visible motion remain live. If retained, the same `runner-process` judge reports consumed input, guest response, changed MOB state/raw pixels, nonzero STIC collision and the resulting objective state; a same-path stand-in freezes collision-to-progress while preserving input and motion. |

Phase 42 is required before another release. Phase 43 has a frozen evidence gate and is removed with its requirement if the differential does not hold. The milestone close and release decision follow the normal GSD close workflow; there is no separate ceremonial phase.

### 3.2 Gate and evidence

Use the existing `manifests` preflight step and existing `manifests-unknown-committed` control id, extended to preserve its current negative and check a separate effective-yes committed fixture missing `release`. Add an acceptance and a refusal in the same checker. The manifest outputs selected for the source archive must be nonempty and path-joined to the manifests, so an empty or unmapped set cannot pass. No new gate step, control id, fault, golden, dependency or CI lane.

When `PKG-07` is marked Complete, add its `release-posture` important-gates row in the same commit and recompute the registry line expectation. The current checker also requires that the accepted requirement be mirrored in all 10 control-overlay toy registries and the two requirement records in the good toy tree. Recompute the nine existing overlay count files and the good-tree count from their own files. `important-gates-count-stale` intentionally has no local count file; update its `EXPECT` to retain the one-line discrepancy. Reuse the existing `release-posture` name, so the unique gate count remains unchanged.

If Phase 43 survives its entry gate, reuse the existing `runner-process` CTest in both presets, its 60-second wall watchdog, and its 16-frame capture bound. One scenario id and one `runner-process.judge.<slug>` id add two test inventory ids (four expected executions across development and release); register the judge against `PLAY-03` in the existing important-gates registry and mirror the Complete requirement in the same set of toy registries/requirements/count files described above. Do not add a new control id or repeat audio predicates. Existing STIC diagnostics and Beacon Catch remain part of the differential comparison.

The pre-planning probe and any independent-emulator feasibility check are local and throwaway. CI keeps the current fast path because the new rules fit existing steps. Review the next hosted runs under D-86; do not add budgets or phase cost lines.

### Registry mirror clarification (2026-12-03)

The current control tree has 10 overlay important-gates registries and 9
overlay `important-gates-count.ids` files. The
`important-gates-count-stale` control intentionally inherits the good-tree
count and proves its negative through `EXPECT`; Phase 42 documents that
structure in `42-PATTERNS.md` and `42-03-PLAN.md`. For Phase 43, update all 10
registry overlays, recompute the 9 local count pins, and adjust the stale
control's expected mismatch without adding a local count file. This clarifies
the generic “count files” wording above and does not change the frozen scope.

### 3.3 Rights, format and packaging

Retain the full tracked-file source archive and the cold source build route. Treat `release` as required permission for each committed fixture output selected into the source archive. For the seven listed entries, rely on their existing project-authorship attestations, MIT license evidence and effective-yes status; add only the missing `release` use. A contrary authorship or provenance finding is a stop for that specific material and reopens the policy before publication. The mismatch does not itself establish a legal violation, and this work does not rewrite or delete the published v0.7.1 artifact.

Any new Phase 43 fixture is original project source, with a separate manifest, recipe, hashes, MIT/license evidence and `rights_review: author-attested` recorded before its first committed run. Include `release` only for outputs intended to ship. Generated images remain build-only. Do not commit emulator code/binaries, third-party firmware, owner content, screenshots, captures or duplicate IVSL schedules.

### 3.4 Verification

For Phase 42, check the actual source archive file set against committed manifest outputs, require a nonempty path join and a positive authorized fixture, and run the same checker over the missing-release stand-in. The stand-in must fail specifically for missing release permission while the existing unknown-committed negative remains live.

For a retained Phase 43, use a project-built synthetic fixture and freeze the event schedule and expected collision/score checkpoints before the first run. Liveness requires consumed scheduled events, a guest-side response, displayed frames with a visible MOB at two distinct positions, a nonzero collision observation and a later guest objective transition. The stand-in must keep input and visible motion live while suppressing collision-to-progress, then fail the same judge for that reason. Stay within 16 captured frames and the existing runner watchdog. No handoff is a phase exit; D10/D11 remain `not-performed`.

### 3.5 Autonomous downstream guardrails

Each plan pins its start commit, recomputes relevant inventories and predicted deltas, cites carried guardrails, and states refusal and cleanup conditions. Phase 42 adds one `PKG-07` important-gates registry line; if Phase 43 survives, its `PLAY-03` adds one more. Neither adds a new unique gate name. Phase 43 adds two runner-process inventory ids and four expected executions; all other counts remain governed by I18 and named retirement. Do not revive D-86 cost budgets or checkpoints. The detailed acceptance and close boilerplate is `.planning/ops/GUARDRAILS-v0.10.md`.

## 4. Frozen delegated decisions

| Decision | Frozen choice | Reversal evidence |
|---|---|---|
| D-93 | Select v0.10.0 “Visible Objects, Measurable Playability”; carry forward the dormant playability seed. Resolve fixture release-use first; retain the moving-object phase only if its entry probe proves distinct cross-layer coverage. | A rights review contradicts current authorship evidence, or the proposed objective is redundant under the frozen differential. Amend the affected scope before planning. |
| D-94 | Preserve the full tracked-file source archive. Require effective redistributability and `allowed_use.release` for included committed fixture outputs; correct the seven author-attested MIT records and guard the existing manifest step. Do not rewrite v0.7.1. | Evidence of third-party ownership or intentionally withheld tracked content requires a stop for that material and a reconsideration before release. |
| D-95 | Phase 43 is droppable before planning unless the bounded differential shows an uncovered collision-to-progress failure while existing checks pass. | The differential fails or duplicates an existing path; omit Phase 43 and `PLAY-03` instead of adding redundant coverage. |

All three are delegated decisions under owner authorization 2026-11-09; they are recorded in the PROJECT Decision Register and are reversible by the evidence above.

## 5. Risks and refusals

| Risk | Mitigation |
|---|---|
| Existing author attestation does not cover a fixture output | Stop that material's release; do not rely on a hash or MIT label alone; reconsider only the affected archive path before publication. |
| Manifest rule checks an empty set or misses an output/manifest join | Require nonempty selected outputs and assert the positive path and same-judge negative. |
| Phase 43 repeats static STIC or Beacon Catch coverage | Enforce the entry differential before planning; drop the phase if existing checks catch the same failure. |
| Input is consumed but the guest or visible object does not respond | Assert input, guest state, MOB coordinates/raw pixels, collision state and objective separately, plus the live stand-in. |
| A software comparison is interpreted as hardware qualification | Keep comparison as a mid-roadmap candidate until permitted repeatable prerequisites exist; D10/D11 stay hard stops. |

Refuse: narrowing or rewriting source history without evidence, distributing any material whose authorship/rights are unclear, use of owner/private EXEC/GROM or commercial content, third-party emulator binaries/firmware/captures, a new CI lane/dependency, a new gate step/fault/golden/control without I18 retirement, frontend features, package-surface changes, compatibility claims, physical qualification, and any D-86 cost budget/checkpoint apparatus.

## 6. Current-milestone artifacts

- Requirements: `.planning/REQUIREMENTS.md` (`PKG-07`, conditional `PLAY-03`, and milestone close traceability).
- Rolling roadmap: `.planning/ROADMAP.md`.
- Guardrails: `.planning/ops/GUARDRAILS-v0.10.md`.
- Discussion: `.planning/MILESTONE-DISCUSSION-LOG.md`.
- Scoping evidence: `.planning/research/v0.10.0-scoping-*.md`.
- Current project state: `.planning/STATE.md` (updated by the installed GSD CLI).
