# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

## Milestones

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

## Near — next milestone and release readiness [REC]

| Priority | Workstream | Direction | Gate |
|---:|---|---|---|
| 1 | Next milestone opening | Re-triage the rolling roadmap and use deferred seeds as inputs; freeze scope only after the standing milestone ritual and upstream scoping pass. | The selected milestone has a prioritized near/mid/long roadmap, recorded decision, phase decomposition, rights and packaging policy, and frozen verification gates. |
| 2 | v0.7.2 source-only release readiness | Keep software publication withheld while clearing the recorded history, qualification, package and content-rights requirements. | Exact tested main commit passes release readiness with no unresolved P2 findings, documented rights for every included artifact, package checks, and all applicable D10/D11 authority boundaries resolved. |

## Mid — conditional candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Restore and verify playfield geometry (VIS-02) | Do not plan a repair until a permitted witness reproduces the reported class of geometry loss. | Live guest progress accompanies the missing geometry, and the same judge rejects both a live omission and a stalled run; the exact affected consumer is identified. |
| 2 | Resolve transition flicker (VIS-03) | Keep title/start and death/respawn separate from steady-play geometry. | A distinct permitted before/during/after sequence has independent expected display state and frame cadence, and its judge rejects an extra live blank/drop and a stalled transition. |
| 3 | Intuitive controller profiles | Resume game-specific keyboard, Xbox and DualSense defaults with BurgerTime and Defender first when representative geometry is readable. | Exact cartridge and active profile are identified; movement, action, player start, fresh-launch selection and effective frontend inputs are independently checked. |
| 4 | MAME Playability Reference | Reopen the displaced independent comparison only when it answers a current playability question. | Exact source/license review, permitted authored media, bounded liveness, guest-sampled input and required observations are available. [Displaced scope](milestones/v0.12.0-CONTEXT.md) · [Comparison debt](milestones/v0.11.0-ACCEPTED-DEBT.md) |

## Long — standing intent [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface and separately observable input, guest progress, raw video, raw audio and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile; D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration; each title claim requires exact-profile evidence and applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for every included artifact, package readiness, and a green exact-commit release gate all pass before publication. |

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence; they do not establish accuracy.

## Deferred seeds

- [Make Intellivision games pick-up-and-play](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) — reopen when representative gameplay geometry is visible.
- [Investigate BurgerTime scene rendering and flicker](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md) — reopen on a permitted deterministic geometry witness or a separately judgeable transition sequence.

## Deferred requirement gates

- **VIS-02:** reopen only when a permitted deterministic witness reproduces missing geometry while progress stays live and the same judge rejects omission and stall controls.
- **VIS-03:** reopen only when a separate permitted transition sequence has independent expected display state and frame behavior.
- **ORACLE-04/05:** retain the recorded comparison and source-feasibility reversal conditions in the v0.11 and v0.12 archives.
