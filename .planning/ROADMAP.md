# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

## Milestones

- 🚧 **v0.12.0 Playfield Visual Fidelity** — Phase 47 recorded a bounded no-reproduction result on 2026-12-05; conditional Phases 48 and 49 are deferred under their activation gates. [Frozen scope](milestones/v0.12.0-visual-CONTEXT.md) · [Requirements](REQUIREMENTS.md) · [Guardrails](ops/GUARDRAILS-v0.12-visual.md)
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

## Near — v0.12.0 phase close [REC]

| Priority | Phase | Direction | Gate |
|---:|---|---|---|
| 1 | Phase 47 — Localize Missing Playfield Geometry | Close the recorded evidence gap and preserve its reopen condition. | The bounded authored baseline and paired scene pass; title-specific behavior remains unverified. |

### Deferred conditional phases

| Phase | Status and direction | Reopen gate |
|---|---|---|
| Phase 48 — Restore and Verify Playfield Geometry | Deferred; do not plan a repair without an isolated relevant defect. | A permitted deterministic witness reproduces missing geometry while progress stays live and the same judge rejects the omission and a stalled run. |
| Phase 49 — Resolve Transition Flicker | Deferred; keep separate from steady-play geometry. | A permitted before/during/after sequence has independent expected display state and frame cadence, and rejects a live extra blank/drop plus a stalled transition. |

## Mid — subsequent candidates [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | Representative gameplay visuals and natural controls | Extend visual coverage where the first repair exposes another consequential issue, then return to intuitive per-game Xbox, DualSense and keyboard profiles with BurgerTime and Defender first. | Representative scenes have readable ladders/platforms or other movement cues and the active title can be exercised via a permitted route. Controls then need independent movement, action and start-sequence checks. |
| 2 | MAME Playability Reference | Reopen the displaced Beacon Catch feasibility and comparison proposal when the independent result answers a current playability question. | Exact source/license review, permitted authored media, bounded liveness, guest-sampled input and required observations. [Displaced scope](milestones/v0.12.0-CONTEXT.md) · [Comparison debt](milestones/v0.11.0-ACCEPTED-DEBT.md) |
| 3 | P2 history disposition | Find a safe release-readiness remedy while software publication is withheld. | `tools/release-readiness.sh --history` has no unresolved findings; rewriting published history remains an owner hard stop. |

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

## v0.12.0 — Playfield Visual Fidelity

The [scope amendment](milestones/v0.12.0-visual-CONTEXT.md) supersedes the
unstarted MAME proposal. The [requirements](REQUIREMENTS.md) and
[guardrails](ops/GUARDRAILS-v0.12-visual.md) define the active route.
Phases 45–46 are retained only as historical identifiers.

### Phases

- **Complete — Phase 47: Localize Missing Playfield Geometry.** Recorded the bounded evidence gap and reopening condition; no relevant defect was reproduced.
- **Deferred — Phase 48: Restore and Verify Playfield Geometry.** Reopen only after a permitted witness reproduces the relevant failure under live progress.
- **Deferred — Phase 49: Resolve Transition Flicker.** Reopen only after a separate permitted transition sequence has independent expectations.

### Phase Details

### Phase 47: Localize Missing Playfield Geometry

**Goal**: Determine where the reported kind of visual loss first arises, with a falsifiable witness or a specific evidence gap.

**Outcome**: Completed 2026-12-05 with a bounded no-reproduction result; authored native and callback geometry passed.

**Depends on**: Nothing

**Requirements**: VIS-01

**Success Criteria** (what must be TRUE):

1. Record the symptom provenance, available authored fixtures, hypotheses and predicted points of divergence before testing.
2. Exercise a bounded authored background scene that distinguishes guest write or timing failure, tile fetch or composition failure, and incorrect video delivery, using the smallest relevant observation set. Establish an independent expected pixel or frame observation and verify guest/frame liveness.
3. Record the first reproducibly failing boundary, or explicitly report why the attempted routes do not reproduce a relevant defect and what would reopen the work. A synthetic witness and an original-title reproduction have separate dispositions.

**Plans**: 1/1 plans executed
- [x] 47-01-PLAN.md

### Phase 48: Restore and Verify Playfield Geometry

**Status**: Deferred. Phase 47 did not reproduce a relevant failing witness; the frozen activation gate remains required.

**Goal**: Restore the geometry or delivery lost at the boundary isolated in Phase 47.

**Depends on**: Phase 47

**Requirements**: VIS-02

**Success Criteria** (what must be TRUE):

1. The original permitted witness fails before the change and passes after a cause-specific repair. The same judge rejects a live omission of the target geometry and a stalled or non-producing run.
2. The relevant consumer exercises the exact repair artifact on authored content. For native video, verify the installed public API where it can exercise the case and verify libretro callback pixels when the visible frontend path is affected. Keep any real RetroArch smoke comparable and within existing local-use permission.
3. Record whether the original BurgerTime scene was verified separately. Preserve a targeted regression only where it adds distinct coverage at useful cost.

**Plans**: TBD — only after Phase 47 reports a relevant failing witness.

### Phase 49: Resolve Transition Flicker

**Status**: Deferred. No separate permitted deterministic transition with independent expectations is available.

**Goal**: Establish whether the reported class of flicker represents intended blanking, a defect in native frames, or a presentation defect.

**Depends on**: Phase 48

**Requirements**: VIS-03

**Success Criteria** (what must be TRUE):

1. Freeze a permitted sequence before, during and after the transition with independent expectations for display state and delivery cadence. The judge rejects a live sequence with an extra drop or blank and a stalled transition stand-in.
2. For a proven defect, verify the repair at the affected seam and through the relevant consumer. For expected blanking, record its source and observed sequence. If the activation gate cannot be met, defer explicitly with the missing evidence.

**Plans**: TBD — only after the geometry outcome and a distinct, judgeable sequence. If Phase 48 is deferred and this phase qualifies independently, set its dependency to Phase 47 before autonomous rediscovery.

### Progress

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 47. Localize Missing Playfield Geometry | 1/1 | Complete | 2026-12-05 |
| 48. Restore and Verify Playfield Geometry | 0/TBD | Deferred | - |
| 49. Resolve Transition Flicker | 0/TBD | Deferred | - |
