# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

## Milestones

- 🚧 **v0.13.0 BurgerTime Visual Recheck and Localization** — Scoped 2026-12-05; Phase 50 gates a permitted title witness and may end with a bounded no-go. [Context](milestones/v0.13.0-CONTEXT.md) · [Requirements](REQUIREMENTS.md) · [Guardrails](ops/GUARDRAILS-v0.13.md)
- ✅ **v0.12.0 Playfield Visual Fidelity** — Closed with known gaps on 2026-12-05. Phase 47 verified; VIS-02 and VIS-03 remain deferred under their activation gates. [Roadmap](milestones/v0.12.0-ROADMAP.md) · [Requirements](milestones/v0.12.0-REQUIREMENTS.md) · [Audit](milestones/v0.12.0-MILESTONE-AUDIT.md) · [Close record](milestones/v0.12.0-MILESTONE-CLOSE.md)
- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04. Phase 44 passed verification and recorded a candidate-specific source-level no-go; ORACLE-04 remains deferred. [Archive](milestones/v0.11.0-ROADMAP.md) · [Close record](milestones/v0.11.0-MILESTONE-CLOSE.md)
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

## Near — active milestone and release readiness [REC]

| Priority | Workstream | Direction | Gate |
|---:|---|---|---|
| 1 | v0.13.0 Phase 50 — Gate a New BurgerTime Witness | Decide whether an independently judgeable and permitted title witness can be frozen; close with a precise no-go if not. | Freeze exact profile/revision, input/frame schedule, independent expected geometry, live progress, and same-judge omission/stall controls, or name the missing evidence/authority and exact reopen condition. |
| 2 | v0.7.2 source-only release readiness | Keep publication withheld while resolving recorded history, qualification, package and content-rights requirements. | Exact tested main commit passes release readiness with no unresolved P2 findings, documented rights for every included artifact, package checks, and applicable D10/D11 authority boundaries resolved. |

## Mid — conditional candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Restore and verify playfield geometry (VIS-02) | Do not plan a repair until Phase 50 finds a permitted witness that reproduces the reported class of geometry loss. | Live guest progress accompanies the missing geometry, and the same judge rejects both a live omission and a stalled run; the affected consumer is identified. |
| 2 | Resolve transition flicker (VIS-03) | Keep title/start and death/respawn separate from steady-play geometry. | A distinct permitted before/during/after sequence has independent expected display state and frame cadence, and its judge rejects an extra live blank/drop and a stalled transition. |
| 3 | Intuitive controller profiles | Resume game-specific keyboard, Xbox and DualSense defaults with BurgerTime and Defender first when representative geometry is readable. | Exact permitted title/profile and scene are identified; movement, action, player start, fresh-launch selection and effective frontend inputs are independently checked. |
| 4 | Lightweight playability feedback | Reopen the playability seed when a concrete guest objective exposes a consequential gap in current feedback. | The exact profile, input, guest response and raw observation are independently judged with live controls, and a distinct recurring miss justifies the measured cost. [Seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| 5 | MAME Playability Reference | Reopen the displaced independent comparison only when it answers a current playability question. | Exact source/license review, permitted authored media, bounded liveness, guest-sampled input and required observations are available. [Displaced scope](milestones/v0.12.0-CONTEXT.md) · [Comparison debt](milestones/v0.11.0-ACCEPTED-DEBT.md) |

## Long — standing intent [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface and separately observable input, guest progress, raw video, raw audio and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile; D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration; each title claim requires exact-profile evidence and applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for every included artifact, package readiness, and a green exact-commit release gate all pass before publication. |

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence; they do not establish accuracy.

## Active seed input

- [Investigate BurgerTime scene rendering and flicker](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md) — selected for v0.13.0; Phase 50 gates title-specific localization.

## Deferred seeds

- [Make Intellivision games pick-up-and-play](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) — reopen when representative gameplay geometry is visible.

## Deferred requirement gates

- **VIS-02:** reopen only when a permitted deterministic witness reproduces missing geometry while progress stays live and the same judge rejects omission and stall controls.
- **VIS-03:** reopen only when a separate permitted transition sequence has independent expected display state and frame behavior.
- **ORACLE-04/05:** retain the recorded comparison and source-feasibility reversal conditions in the v0.11 and v0.12 archives.

## v0.13.0 — BurgerTime Visual Recheck and Localization

The [frozen context](milestones/v0.13.0-CONTEXT.md), [requirements](REQUIREMENTS.md),
and [execution guardrails](ops/GUARDRAILS-v0.13.md) govern this milestone. The
owner-requested local RetroArch module install and optional retry are separate
setup and informal feedback; neither is formal phase evidence. VIS-02 and
VIS-03 remain deferred until their own gates pass.

### Phases

- [x] **Phase 50: Gate a New BurgerTime Witness** - Determine whether a permitted, independent title witness can be frozen, or record a bounded no-go with its exact reopening condition. (completed 2026-12-05)

### Phase Details

### Phase 50: Gate a New BurgerTime Witness

**Goal**: A maintainer can tell whether the reported BurgerTime geometry can be evaluated through a permitted, independently judgeable route, and what evidence would reopen localization if it cannot.

**Depends on**: Nothing

**Requirements**: VIS-04

**Success Criteria** (what must be TRUE):

1. The record identifies whether a permitted source and exact usable profile/revision exist without exposing private media identity.
2. If a witness is viable, its repeatable input/operation, frame schedule, independently derived expected geometry, guest-progress liveness, and same-judge omission/stall controls are frozen before interpreting output.
3. If no witness is viable, the record names the specific missing evidence or authority and the exact condition that would reopen localization; VIS-02 and VIS-03 remain deferred.

**Plans**: 1
- [x] 50-01-PLAN.md

**Outcome**: Bounded no-go within the reviewed project records; see the [Phase 50 result](phases/50-gate-a-new-burgertime-witness/50-RESULT.md) and its exact reopening condition. VIS-02 and VIS-03 remain inactive under their separate gates.

## Progress

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 50. Gate a New BurgerTime Witness | v0.13.0 | 1/1 | Complete    | 2026-12-05 |
