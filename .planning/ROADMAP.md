# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

The rolling roadmap records the active milestone and gated candidates.
Requirements are scoped in `.planning/REQUIREMENTS.md` at each milestone opening.
Archived phase detail is append-only under `.planning/milestones/`.

## Milestones

- 🚧 **v0.10.0 Visible Objects, Measurable Playability** — Phase 42 required, Phase 43 conditional on its entry probe. [Frozen scope](MILESTONE-CONTEXT.md) · [Guardrails](ops/GUARDRAILS-v0.10.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Phases 39–41, closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md) · [Close](milestones/v0.9.0-MILESTONE-CLOSE.md)
- ✅ **v0.8.0 The Real Executive** — Phases 34–38, closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Phases 30–33, closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Phases 25–29, closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Phases 21–24, closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Phases 17–20, closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Phases 13–16, closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Phases 9–12, closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Phases 1–8, closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Near — v0.10.0 Visible Objects, Measurable Playability `[REC]`

Resolve the fixture release-use mismatch before the next release. Carry
forward the playability seed with an original moving-object objective only
if a local probe proves the existing checks miss a distinct
collision-to-guest-progress failure. The latest published software is the
v0.7.1 prerelease. The v0.10.0 label refers to the GSD milestone.

| Phase | Direction | Gate |
|---|---|---|
| 42 — Resolve Fixture Release Use | Keep the full tracked-file source archive and make the fixture authorization verifiable. | Before another release, the existing manifest check joins each included committed fixture output to an effectively redistributable manifest with explicit release permission and rejects the missing-permission stand-in. |
| 43 — Make a Moving Object Measurable | An original objective links logical input, visible MOB motion, STIC collision and guest progress. | A local probe must show that suppressing the collision-to-progress transition still passes the existing STIC MOB/collision checks and Beacon Catch but fails the proposed same-judge objective with input and motion live. |

The [milestone context](MILESTONE-CONTEXT.md) freezes the phase sequence,
rights policy and verification bounds. Execute Phase 42 first; run the Phase
43 entry probe after Phase 42 and before writing the Phase 43 plan. If the probe fails to demonstrate distinct
coverage, record the observed reason and reversal condition, defer `PLAY-03`
in the requirements, and remove Phase 43 from the active roadmap before
planning.

## Mid — candidate milestones `[REC]`

| Candidate | Delivers | Gate |
|---|---|---|
| Independent comparison of Beacon Catch | A comparison against a mature, separately implemented emulator | A permitted version-pinned executable must run the authored fixture with a repeatable firmware, input, mapping and semantic-observation path; otherwise keep the candidate-specific no-go. |
| Real-title input and progression | Resolve a specific title's stop, missing object or audio issue | Owner-local source/images and D11 remain hard stops; each case needs rights review and a controlled reproducer. Synthetic results do not qualify commercial claims. |
| Physical display/input qualification | Resolve selected STIC/controller questions on named hardware | D10 physical measurement and a validated instrument are required; no owner commitment is recorded. |

## Long — standing intent and explicit non-goals

The standing intent is an accurate, deterministic and useful emulator with a
narrow headless interface, independently testable input, guest progress, raw
video and raw audio, exact-build snapshots, and reproducible host integration.

Commercial compatibility and hardware-accuracy claims remain gated by D10/D11
and their required evidence. Third-party ROMs, firmware, captures and emulator
source remain rights-bearing; no unapproved material enters the repository or
release. A compatibility claim is never inferred from repeatability or shared-
core agreement.

## v0.10.0 — Visible Objects, Measurable Playability

## Phases

- [x] **Phase 42: Resolve Fixture Release Use** - Make release permission verifiable for every committed fixture output in the complete source archive. (completed 2026-12-03)
- [ ] **Phase 43: Make a Moving Object Measurable** - Verify an authored moving-object objective through the existing runner if the entry probe proves distinct coverage.

## Phase Details

### Phase 42: Resolve Fixture Release Use

**Goal**: A maintainer can verify fixture release permission for the full
tracked-file source archive, and a consumer can build from a fresh extraction
of that archive.

**Depends on**: Nothing

**Requirements**: PKG-07

**Success Criteria** (what must be TRUE):

1. The full tracked-file archive supports the documented cold source build.
   All seven fixture records identified at opening explicitly allow release
   after their authorship attestations are verified for every listed output.
   A contrary finding stops release of the affected material.
2. The existing `manifests` preflight accepts a nonempty selection of
   committed fixture outputs that uses the source archive's path semantics.
   Every selected output joins to an effectively redistributable manifest
   with `allowed_use.release`. Empty selections and unmapped outputs fail.
3. The same checker accepts an authorized committed output and reports a
   specific missing-release refusal for an effective-yes committed fixture.
   The extended `manifests-unknown-committed` control still detects the
   original unknown-rights case. The other manifest controls keep their
   intended findings after the release permission rule is applied.
4. The existing important-gates check accepts `PKG-07` with a
   `release-posture` row for that control. The main registry gains one row
   (511 to 512) and stays at 173 gate names. The existing fixture trees
   report their own recomputed counts and preserve their expected refusals.

**Plans**: 5/5 plans complete
- [x] 42-01-PLAN.md
- [x] 42-02-PLAN.md
- [x] 42-03-PLAN.md
- [x] 42-04-PLAN.md
- [x] 42-05-PLAN.md

Retarget the known-good tree's `FX-good` manifest and the three copies in
`manifests-derived-from-unknown`, `manifests-output-anchor` and
`manifests-recipe-source-digest` as needed to preserve each control's reason.
The extended `manifests-unknown-committed` control carries both its original
fixture and a separate effective-yes committed fixture missing `release`.

### Phase 43: Make a Moving Object Measurable

**Goal**: A maintainer can observe an authored objective respond to input,
move a visible STIC MOB and advance when the guest observes a collision.

**Depends on**: Phase 42

**Requirements**: PLAY-03

**Entry gate**: Passed before planning. The bounded project-authored probe
showed the low-level STIC/MOB suites, static MOB/collision diagnostics, and
Beacon Catch pass while the same IVSS judge rejects a stand-in that preserves
input, visible movement, and collision observation but suppresses guest score
progress. See [entry probe](phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md).

**Success Criteria** (what must be TRUE):

1. The original scenario uses documented project-authored MIT source and an
   IVSS input schedule. The source and any separately committed scenario
   have their own manifest, recipe, digests and authorship attestation.
   Generated images are built locally from that source.
2. The existing `runner-process` CTest runs the case in both development and
   release presets within its 60-second watchdog and 16 captured frames. Its
   observations distinguish consumed input, guest response, different MOB
   coordinates and corresponding raw pixels at two displayed checkpoints,
   nonzero STIC collision and the later guest objective result.
3. The same judge rejects the stand-in that suppresses collision-to-progress
   while input and visible motion stay live. Input and visibility assertions
   also fail when their respective guest response and motion or rendering
   are suppressed.
4. The runner inventory grows by one scenario and one
   `runner-process.judge.<slug>` ID, for four expected executions across
   both presets. The existing important-gates check accepts `PLAY-03` with
   a `runner-process` row for that judge. The main registry gains one row
   (512 to 513) and stays at 173 gate names. Fixture-tree counts and
   expected refusals reconcile as in Phase 42.

**Plans**: 1/5 plans executed
- [x] 43-01-PLAN.md
- [ ] 43-02-PLAN.md
- [ ] 43-03-PLAN.md
- [ ] 43-04-PLAN.md
- [ ] 43-05-PLAN.md

### Shared acceptance bookkeeping

Mark each requirement Complete together with its real registry row, the
recomputed main `important-gates-count.ids` line expectation, and the
corresponding fixture updates. The good tree and ten registry overlays
each gain a toy row under an existing gate name. Add the matching Complete
row to both good-tree requirement records. Recompute the good-tree count
file and nine overlay count files from their respective registries, and
update both numbers in the count-stale control's expected refusal while
preserving its mismatch. Append toy rows so controls that match diagnostic
line numbers still exercise the same rows.

Use the existing preflight and runner paths under the
[v0.10.0 guardrails](ops/GUARDRAILS-v0.10.md). D10 physical measurements
and D11 owner-local EXEC/GROM runs remain hard stops. Independent comparison
remains subject to the mid-horizon gate. The milestone proceeds through the
normal close and release decision after its retained phases are verified.

## Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 42. Resolve Fixture Release Use | 5/5 | Complete    | 2026-12-03 |
| 43. Make a Moving Object Measurable | 1/5 | Retained; entry differential passed, ready to plan | — |

<details>
<summary>✅ v0.9.0 The Playability Feedback Loop (Phases 39–41) — closed 2026-12-03</summary>

- [x] Phase 39: Isolate the Black Frames — bounded black-frame non-reproduction across guest progress, raw video and host presentation; completed 2026-12-02.
- [x] Phase 40: Play One Objective — authored Beacon Catch objective with bounded input, guest state, visible raw frames and digital audio; completed 2026-12-02.
- [x] Phase 41: Compare and Close the Loop — candidate-specific MAME no-go recorded; jzIntv not evaluated and no comparison run; completed 2026-12-03.

Full phase details and opening evidence: [v0.9.0 roadmap archive](milestones/v0.9.0-ROADMAP.md). Final requirement traceability: [v0.9.0 requirements archive](milestones/v0.9.0-REQUIREMENTS.md). The close audit records 4/4 requirements, 3/3 product seams and the next-milestone seed acknowledgment.

</details>
