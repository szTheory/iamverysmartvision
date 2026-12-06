# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind every compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw video,
raw audio and host presentation independently observable.

## Milestones

- 🚧 **v0.15.0 Project-Owned Diagnostic Coverage** — Upstream scope frozen; Phase 54 is the next phase and Phase 55 is conditional on a qualifying gap. [Context](milestones/v0.15.0-CONTEXT.md) · [Discussion](milestones/v0.15.0-DISCUSSION-LOG.md) · [Requirements](REQUIREMENTS.md) · [Guardrails](ops/GUARDRAILS-v0.15.md)
- ✅ **v0.14.0 MAME Playability Reference** — Closed 2026-12-05 after artifact PR #80 and close-record PR #81 were merged. Phase 53 recorded a verified bounded no-go before checkout/build; Phase 54 was dropped before planning and ORACLE-04 remains deferred. [Archive](milestones/v0.14.0-ROADMAP.md) · [Requirements](milestones/v0.14.0-REQUIREMENTS.md) · [Audit](milestones/v0.14.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) · [Close record](milestones/v0.14.0-MILESTONE-CLOSE.md)
- ✅ **v0.13.0 BurgerTime Visual Recheck and Localization** — Closed 2026-12-05 with a bounded, reviewed-records no-go for VIS-04. [Archive](milestones/v0.13.0-ROADMAP.md) · [Audit](milestones/v0.13.0-MILESTONE-AUDIT.md) · [Close](milestones/v0.13.0-MILESTONE-CLOSE.md) · [Accepted debt](milestones/v0.13.0-ACCEPTED-DEBT.md)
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

## Near — v0.15.0 Project-Owned Diagnostic Coverage [REC]

**Status:** Upstream scope remains frozen. Plan 54-01 is complete, and Plan
54-02 remains. Phase 55 is conditional and must be dropped before planning if
Phase 54 finds no qualifying behavior. No implementation has started.

**Direction:** Map discrepancies and claims to current project-owned fixture
and test coverage. Add a minimal diagnostic only when the behavior is
uncovered, independently source-answerable, and rejectable by a live
same-judge control. The bounded audit found no qualifying case yet; it is not
an exhaustive review. [Coverage audit](research/v0.15.0-coverage-to-oracle-audit.md)

**Opening inventory:** 29 claims (28 provisional, 1 established). The 187
hosted CI rows recompute to last-five medians of build 42s, test 153s, gate
195s, total 205s, and CPU 568s. These are committed-record figures, not a new
test run; the latest close records 38 gate steps and 420 controls.

### Phase Checklist

- [ ] **Phase 54: Audit diagnostic coverage and independent oracles** — Produce a reviewable gap map and freeze one case contract, or record a bounded no-go with exact reopening evidence. (DIAG-01)
- [ ] **Phase 55: Add one project-owned diagnostic case** — Conditional on a qualifying Phase 54 result; build a minimal, bounded IVSC/IVSS case with an independent oracle, live progress, and a must-fail control. (DIAG-02)

### Phase Details

### Phase 54: Audit diagnostic coverage and independent oracles
**Goal**: The owner can distinguish existing coverage from genuinely untested, independently supported compatibility behavior.
**Depends on**: Nothing
**Requirements**: DIAG-01
**Success Criteria** (what must be TRUE):
  1. A reviewable map connects relevant open discrepancies and claims to existing fixtures, scenarios, goldens, and expected test IDs, and distinguishes repeatability from independent evidence.
  2. Any proposed gap names its exact profile assumptions, permitted source, expected observation, minimal reproduction, bound, liveness condition, and same-judge must-fail control before a phase plan for implementation is written.
  3. If no gap meets those conditions, the owner can see the missing source/oracle and exact reversal evidence in a bounded no-go; Phase 55 is dropped before planning.
**Plans**: 1/2 plans executed
- [x] 54-01-PLAN.md
- [ ] 54-02-PLAN.md

### Phase 55: Add one project-owned diagnostic case
**Goal**: A selected, source-answerable behavior has a reproducible diagnostic result in the current project runner.
**Depends on**: Phase 54
**Requirements**: DIAG-02
**Success Criteria** (what must be TRUE):
  1. The selected fixture builds reproducibly from project-owned source and a manifest records its recipe, profile assumptions, provenance, and allowed uses.
  2. A bounded IVSS run reports the named guest/output observation and proves guest progress separately from input, raw video, raw audio, and host presentation as applicable.
  3. The same judge accepts the positive case and rejects a live stand-in that removes the target behavior while unrelated progress remains live; any recurring gate inclusion has measured useful cost.
**Plans**: TBD

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 54. Audit diagnostic coverage and independent oracles | 1/2 | In progress | — |
| 55. Add one project-owned diagnostic case | 0/TBD | Conditional on Phase 54 go | — |

## Mid — next conditional product work [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | BurgerTime geometry and transition witness (VIS-02/VIS-03) | Preserve the owner's title-specific visual priority; keep missing geometry and transition flicker as separate questions. | Exact permitted title/revision, independently retained expected geometry or before/during/after frames, frozen schedule, live guest progress, and same-judge omission/stall controls. See [seed](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md) and [v0.14 debt](milestones/v0.14.0-ACCEPTED-DEBT.md). |
| 2 | Independent emulator comparison (ORACLE-04) | Use another implementation only to localize disagreement on a project-authored case; agreement is not ground truth. | MAME exact build/dependency/SDL rights closure before checkout/build, or another pinned candidate that clears rights, format, input schedule, guest observations, bounds, and live controls. |
| 3 | Source-only software v0.7.2 release readiness | Keep publication separate from milestone labels and withhold it while the hygiene and package gates remain open. | P2 resolved without rewriting published history; every included artifact cleared; applicable D10/D11 authority and package readiness resolved; exact tested `main` passes release checks. |
| 4 | Intuitive controller profiles | Keep game-aware defaults behind representative readable gameplay; do not use an unqualified title report as a profile source. | Exact permitted title/profile and scene, effective frontend inputs, action semantics, fresh-launch selection, and readable gameplay evidence. See [seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md). |
| 5 | Broader lightweight playability feedback | Reopen after Phase 54 only if it identifies a distinct observable gap beyond current authored objectives. | One repeatable objective with an independent predicate, a live negative, and a measured reason to add recurring coverage. See [seed](seeds/SEED-261202-0ih-playability-feedback-loop.md). |

## Long — standing intent [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with input, guest progress, raw video, raw audio, and host presentation separately observable. | Bounded tests with independent expectations and live failure controls for an exact profile; D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration; each title statement needs exact-profile evidence and applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for every included artifact, package readiness, and a green exact-commit release gate. |

## Deferred inputs

- `SEED-261202-0ih` is selected for a project-owned coverage-to-oracle audit in v0.15.0; its emulator-comparison portion remains behind candidate gates.
- The BurgerTime graphics/flicker report stays on the roadmap but does not authorize title inspection or runtime work by itself. [Seed](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md)
- Controller usability remains deferred until representative gameplay geometry is readable. [Seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md)
- ORACLE-04 remains deferred under the [v0.14.0 accepted-debt record](milestones/v0.14.0-ACCEPTED-DEBT.md).

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures, or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence; they do not establish accuracy.

*Last updated: 2026-12-05 after freezing v0.15.0 upstream scope.*
