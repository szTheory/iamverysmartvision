# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind every compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw video,
raw audio and host presentation independently observable.

## Milestones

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

## Near — candidate work and release readiness [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Reopen the BurgerTime witness route | Keep title-specific interpretation closed until one exact permitted profile/revision and an independently retained geometry oracle can be named; if no route is established, preserve the bounded no-go. | Permission covers witness use and oracle retention, with a privacy-safe exact profile, frozen operation/frame schedule, bounded liveness and same-judge live omission/stall controls. |
| 2 | v0.7.2 source-only release readiness | Keep publication withheld while resolving history, qualification, package and content-rights readiness. | Exact tested main commit passes release checks, no unresolved P2 finding remains, included artifacts have documented rights, and applicable D10/D11 authority boundaries are resolved. |

## Mid — conditional candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Restore and verify playfield geometry (VIS-02) | Do not plan a repair until a permitted witness reproduces the reported class of geometry loss. | Live guest progress accompanies the missing geometry, the affected consumer is identified, and the same judge rejects omission and stall controls. |
| 2 | Resolve transition flicker (VIS-03) | Keep title/start and death/respawn separate from steady-play geometry. | A distinct permitted before/during/after sequence has independent expected display state and frame cadence, and its judge rejects an extra live blank/drop and a stalled transition. |
| 3 | Intuitive controller profiles | Resume game-specific keyboard, Xbox and DualSense defaults after representative gameplay geometry is readable. | Exact permitted title/profile and scene are identified; movement, action, player start, fresh-launch selection and effective frontend inputs are independently checked. |
| 4 | Lightweight playability feedback | Reopen the playability seed when a concrete guest objective exposes a consequential gap in current feedback. | Exact profile, input, guest response and raw observation are independently judged with live controls, and a distinct recurring miss justifies the measured cost. [Seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| 5 | MAME Playability Reference | Reopen the displaced independent comparison only when it answers a current playability question. | Exact source/license review, permitted authored media, bounded liveness, guest-sampled input and required observations are available. [Displaced scope](milestones/v0.12.0-CONTEXT.md) · [Comparison debt](milestones/v0.11.0-ACCEPTED-DEBT.md) |

## Long — standing intent [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface and separately observable input, guest progress, raw video, raw audio and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile; D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration; each title claim requires exact-profile evidence and applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for every included artifact, package readiness, and a green exact-commit release gate all pass before publication. |

## Deferred inputs

- The BurgerTime graphics/flicker report remains the reason to revisit the witness route, but does not authorize title inspection or runtime work by itself. [Seed](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md)
- The controller usability seed remains deferred until representative gameplay geometry is readable. [Seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md)
- ORACLE-04 and ORACLE-05 retain their existing reversal conditions in the v0.11.0 and v0.12.0 archives.

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence; they do not establish accuracy.
