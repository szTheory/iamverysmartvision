# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind every compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw video,
raw audio and host presentation independently observable.

## Milestones

- 🚧 **v0.14.0 MAME Playability Reference** — Active queue: Phase 53 required; Phase 54 conditional on a verified Phase 53 go. Phase work has not started.
- ✅ **v0.13.0 BurgerTime Visual Recheck and Localization** — Closed 2026-12-05 with a bounded, reviewed-records no-go for VIS-04. Artifact PR #78 merged at `4dc61ad5`; exact push run `47554260965` passed. [Archive](milestones/v0.13.0-ROADMAP.md) · [Audit](milestones/v0.13.0-MILESTONE-AUDIT.md) · [Close](milestones/v0.13.0-MILESTONE-CLOSE.md) · [Accepted debt](milestones/v0.13.0-ACCEPTED-DEBT.md)
- ✅ **v0.12.0 Playfield Visual Fidelity** — Closed with known gaps on 2026-12-05; Phase 47 verified and VIS-02/VIS-03 remain conditional. [Archive](milestones/v0.12.0-ROADMAP.md) · [Audit](milestones/v0.12.0-MILESTONE-AUDIT.md) · [Close](milestones/v0.12.0-MILESTONE-CLOSE.md)
- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04 with a candidate-specific source-level no-go; ORACLE-04 remains deferred. [Archive](milestones/v0.11.0-ROADMAP.md) · [Close](milestones/v0.11.0-MILESTONE-CLOSE.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md) · [Close](milestones/v0.10.0-MILESTONE-CLOSE.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md) · [Close](milestones/v0.9.0-MILESTONE-CLOSE.md)
- ✅ **v0.8.0 The Real Executive** — Closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Near — active milestone, BurgerTime witness, and release readiness [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | v0.14.0 MAME Playability Reference — Phase 53, then conditional Phase 54 | Establish a bounded, candidate-specific feasibility result for official MAME 0.289 and the authored Beacon Catch route; compare only after a verified Phase 53 go. | Before checkout/build, resolve the exact source pin and review applicable source, notice, dependency, firmware and host-tool terms. Use authored material only. A go also requires exact guest input samples, progress/semantic observations, fixed bounds, repeatability and live same-judge controls; Phase 54 additionally requires a frozen paired protocol. |
| 2 | Reopen the BurgerTime witness route | Keep title-specific interpretation closed until one exact permitted profile/revision and an independently retained geometry oracle can be named; if no route is established, preserve the bounded no-go. | Permission covers witness use and oracle retention, with a privacy-safe exact profile, frozen operation/frame schedule, bounded liveness and same-judge live omission/stall controls. |
| 3 | v0.7.2 source-only release readiness | Keep publication withheld while resolving history, qualification, package and content-rights readiness. | Exact tested main commit passes release checks; P2 is resolved; D10/D11 authority boundaries are resolved for any claimed qualification; every included artifact has documented rights and package checks pass. |

## Mid — conditional candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Restore and verify playfield geometry (VIS-02) | Do not plan a repair until a permitted witness reproduces the reported class of geometry loss. | Live guest progress accompanies the missing geometry, the affected consumer is identified, and the same judge rejects omission and stall controls. |
| 2 | Resolve transition flicker (VIS-03) | Keep title/start and death/respawn separate from steady-play geometry. | A distinct permitted before/during/after sequence has independent expected display state and frame cadence, and its judge rejects an extra live blank/drop and a stalled transition. |
| 3 | Intuitive controller profiles | Resume title-specific keyboard, Xbox and DualSense defaults only after representative gameplay geometry is readable. | A permitted exact title/profile and scene are identified; movement, action, player start, fresh-launch selection and effective frontend inputs are independently checked. |
| 4 | Lightweight playability feedback seed | Reopen the seed when a concrete guest objective exposes a consequential gap in current feedback. | Exact profile, input, guest response and raw observation are independently judged with live controls, and a distinct recurring miss justifies the measured cost. [Seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |

## Long — standing intent [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface and separately observable input, guest progress, raw video, raw audio and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile; D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration; each title claim requires exact-profile evidence and applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for every included artifact, package readiness, and a green exact-commit release gate all pass before publication. |

## Deferred inputs

- The BurgerTime graphics/flicker report remains the reason to revisit the witness route, but does not authorize title inspection or runtime work by itself. [Seed](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md)
- The controller usability seed remains deferred until representative gameplay geometry is readable. [Seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md)
- ORACLE-05 is active in v0.14.0 Phase 53; ORACLE-04 activates only after a verified Phase 53 go and is dropped before planning if Phase 53 is no-go. Prior reversal conditions remain in the v0.11.0 and v0.12.0 archives.

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence; they do not establish accuracy.

## v0.14.0 — MAME Playability Reference

The [frozen context](milestones/v0.14.0-CONTEXT.md), [requirements](REQUIREMENTS.md),
and [execution guardrails](ops/GUARDRAILS-v0.14.md) govern this milestone. The
initial active queue contains required Phase 53; Phase 54 remains conditional
until Phase 53 has a verified go. No MAME source checkout, build, runtime, or
independent MAME evidence exists yet.

### Phases

- [ ] **Phase 53: Prove a Permitted MAME 0.289 Route** - Establish a bounded, source-pinned, candidate-specific go/no-go for the authored Beacon Catch route; a no-go records the first supported blocker and exact reopening condition.
- [ ] **Phase 54: Compare Beacon Catch** - Conditional: compare only frozen shared observations after a verified Phase 53 go; otherwise drop before planning and leave ORACLE-04 deferred.

### Phase Details

### Phase 53: Prove a Permitted MAME 0.289 Route

**Goal**: A maintainer can decide whether the exact MAME 0.289 candidate provides a permitted, bounded route for the project-authored Beacon Catch objective, or identify the first supported blocker and what evidence would reopen it.

**Depends on**: Nothing

**Requirements**: ORACLE-05

**Success Criteria** (what must be TRUE):

1. The result identifies the exact official source tag/object/commit and applicable source, notice, dependency and host-tool preflight disposition before checkout/build; an early refusal names its first source-backed blocker and exact reversal condition.
2. If preflight permits runtime, the repeatable route uses only the authored boot stub, Beacon Catch source and committed IVSS schedule; guest reads match `$DE`, `$FF`, `$DB`, `$FF` at ticks 119472, 179208, 238944 and 298680, while `V_PROGRESS` is 0/2/3/5/8 at ticks 40000/150000/200000/340000/520000 and the named `V_CATCHER`, `V_BEACON_LANE`, `V_ACTIONS`, `V_SCORE` and `V_TONE` checkpoints match within the 10-second scenario and 60-second wall bounds.
3. The same judge accepts the live positive route and rejects live frozen-progress and `KEY_9`-suppressed controls for their intended reasons; if an earlier blocker prevents runtime, both controls are marked not run with that blocker.
4. The conclusion stays specific to this pinned candidate and fixture, retains only allowed scalar evidence, and confirms task-owned processes and temporary candidate material are cleaned up.

**Plans**: TBD

### Phase 54: Compare Beacon Catch

**Goal**: If Phase 53 is verified go, a maintainer can compare only the Beacon Catch observations both the project core and pinned MAME expose under a protocol frozen before paired runs.

**Depends on**: Phase 53

**Requirements**: ORACLE-04 (conditional on verified Phase 53 go)

**Success Criteria** (what must be TRUE):

1. Before either side runs, the record freezes the exact candidate/build/model, media roles, input mapping and ticks, shared checkpoints, observation ordering, channel availability rules and tolerances.
2. The same comparison judge accepts a live positive pair and rejects live frozen-progress and input-suppressed controls for the named reasons.
3. The result reports paired scalar observations and labels unavailable channels explicitly; agreement or mismatch is presented only as exploratory evidence, not correctness or hardware qualification.

**Plans**: TBD

## Progress

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 53. Prove a Permitted MAME 0.289 Route | v0.14.0 | 0/TBD | Not started | - |
| 54. Compare Beacon Catch | v0.14.0 | 0/TBD | Conditional on verified Phase 53 go | - |
