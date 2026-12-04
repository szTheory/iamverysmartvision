# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

## Milestones

- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04. Phase 44 passed verification and recorded a candidate-specific source-level no-go; ORACLE-04 remains deferred. Artifact and close-record PRs are integrated through protected `main`; software release remains blocked by P2. [Roadmap](milestones/v0.11.0-ROADMAP.md) · [Requirements](milestones/v0.11.0-REQUIREMENTS.md) · [Audit](milestones/v0.11.0-MILESTONE-AUDIT.md) · [Close record](milestones/v0.11.0-MILESTONE-CLOSE.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Phases 42–43, closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md) · [Close](milestones/v0.10.0-MILESTONE-CLOSE.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Phases 39–41, closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md) · [Close](milestones/v0.9.0-MILESTONE-CLOSE.md)
- ✅ **v0.8.0 The Real Executive** — Phases 34–38, closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Phases 30–33, closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Phases 25–29, closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Phases 21–24, closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Phases 17–20, closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Phases 13–16, closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Phases 9–12, closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Phases 1–8, closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Near — v0.12.0 phases [REC]

| Priority | Phase | Direction | Gate |
|---:|---|---|---|
| 1 | Phase 45 — Prove a Permitted MAME Route | Determine whether exact MAME 0.289 can run authored Beacon Catch with committed tick input and named guest observations; record a bounded go or candidate-specific no-go. | Full source pin and exact license/notice review before checkout/build; project-authored media only; exact guest samples and live progress, otherwise no-go with reversal condition. |
| 2 | Phase 46 — Compare Beacon Catch (conditional) | Compare paired semantic observations only after Phase 45 go; keep raw A/V and host presentation separate. | Phase 45 go, frozen model/media/mapping/timing/checkpoints/tolerances, bounded liveness and same-judge must-fail control. |

## Mid — subsequent candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | P2 history disposition | Keep releases withheld; revisit only a non-rewriting remedy that actually clears the history check. | tools/release-readiness.sh --history has no unresolved findings; rewriting published history remains an owner hard stop. |
| 2 | Real-title input and progression | Isolate one title-specific stop, missing object or audio issue when the owner-local content route is available. | D11 owner-local EXEC/GROM evidence, title-specific rights review and a controlled reproducer. |
| 3 | Physical display and input qualification | Resolve selected STIC/controller questions on named hardware. | D10 owner physical measurements and a validated instrument before hardware qualification. |

## Long — standing intent and explicit non-goals [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface, separately observable input, guest progress, raw video, raw audio and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile. D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration. Each commercial compatibility statement requires its own evidence on an exact profile and the applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for each included artifact and release readiness on the exact tested commit gate publication. |

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence. Compatibility claims require
independent evidence tied to the exact profile.
