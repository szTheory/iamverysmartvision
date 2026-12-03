# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

This is the rolling recommendation register, not a promise or a requirement
list. Requirements are scoped in `.planning/REQUIREMENTS.md` at each milestone
opening. Every candidate names its gate. Archived phase detail is append-only
under `.planning/milestones/`.

## Milestones

- ✅ **v0.9.0 The Playability Feedback Loop** — Phases 39–41, closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md) · [Close](milestones/v0.9.0-MILESTONE-CLOSE.md)
- ✅ **v0.8.0 The Real Executive** — Phases 34–38, closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Phases 30–33, closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Phases 25–29, closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Phases 21–24, closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Phases 17–20, closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Phases 13–16, closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Phases 9–12, closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Phases 1–8, closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Near — next milestone opening `[REC]`

No milestone is active. At the next opening, re-triage these candidates and use
dormant seed `SEED-261202-0ih` as an input. Commit the milestone choice and its
upstream phase, cost, rights and verification scope before phase planning.
**Gate:** no phase planning before the choice and upstream scoping set are
frozen under `.planning/ops/MILESTONE-RITUAL.md`.

## Mid — candidate milestones `[REC]`

| Candidate | Delivers | Gate |
|---|---|---|
| Playability on more than one authored fixture | A second rights-cleared program or broader objective suite with a distinct input, video or audio failure class | The fixture needs its own source, recipe and rights manifest; no new gate step or golden without a named retirement under I18. |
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

## Phases

<details>
<summary>✅ v0.9.0 The Playability Feedback Loop (Phases 39–41) — closed 2026-12-03</summary>

- [x] Phase 39: Isolate the Black Frames — bounded black-frame non-reproduction across guest progress, raw video and host presentation; completed 2026-12-02.
- [x] Phase 40: Play One Objective — authored Beacon Catch objective with bounded input, guest state, visible raw frames and digital audio; completed 2026-12-02.
- [x] Phase 41: Compare and Close the Loop — candidate-specific MAME no-go recorded; jzIntv not evaluated and no comparison run; completed 2026-12-03.

Full phase details and opening evidence: [v0.9.0 roadmap archive](milestones/v0.9.0-ROADMAP.md). Final requirement traceability: [v0.9.0 requirements archive](milestones/v0.9.0-REQUIREMENTS.md). The close audit records 4/4 requirements, 3/3 product seams and the next-milestone seed acknowledgment.

</details>
