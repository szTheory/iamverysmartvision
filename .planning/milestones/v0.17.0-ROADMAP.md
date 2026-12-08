# Roadmap: iamverysmartvision

## Milestones

- ⏸ **v0.17.0 Libretro Gameplay Integration** — Phase 57's corrected public-witness gate passed on 2026-12-08; PLAY-04 is fulfilled and the preservation verification (57-02) is complete. [Frozen context](milestones/v0.17.0-CONTEXT.md) · [Upstream scope](milestones/v0.17.0-UPSTREAM-SCOPE.md) · [Execution guardrails](ops/GUARDRAILS-v0.17.md)
- ✅ **v0.16.0 No-Content Libretro Demo** — Closed 2026-12-07; Phase 55 verified all three requirements. Software release remains withheld by P2 and other release gates. [Archive](milestones/v0.16.0-ROADMAP.md) · [Requirements](milestones/v0.16.0-REQUIREMENTS.md) · [Audit](milestones/v0.16.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.16.0-ACCEPTED-DEBT.md) · [Close](milestones/v0.16.0-MILESTONE-CLOSE.md) · [Phase records](milestones/v0.16.0-phases/)
- ✅ **v0.15.0 Project-Owned Diagnostic Coverage** — Closed 2026-12-06 with a bounded documentation-only no-go. [Archive](milestones/v0.15.0-ROADMAP.md) · [Requirements](milestones/v0.15.0-REQUIREMENTS.md) · [Audit](milestones/v0.15.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Phase records](milestones/v0.15.0-phases/)
- ✅ **v0.14.0 MAME Playability Reference** — Closed 2026-12-05 with a candidate-specific bounded no-go. [Archive](milestones/v0.14.0-ROADMAP.md) · [Close](milestones/v0.14.0-MILESTONE-CLOSE.md)
- ✅ **v0.13.0 BurgerTime Visual Recheck and Localization** — Closed 2026-12-05 with a bounded reviewed-records no-go. [Archive](milestones/v0.13.0-ROADMAP.md) · [Close](milestones/v0.13.0-MILESTONE-CLOSE.md)
- ✅ **v0.12.0 Playfield Visual Fidelity** — Closed 2026-12-05 with known evidence gaps. [Archive](milestones/v0.12.0-ROADMAP.md) · [Close](milestones/v0.12.0-MILESTONE-CLOSE.md)
- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04 with a candidate-specific source-level no-go. [Archive](milestones/v0.11.0-ROADMAP.md) · [Close](milestones/v0.11.0-MILESTONE-CLOSE.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md)
- ✅ **v0.8.0 The Real Executive** — Closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Phases

<details>
<summary>✅ v0.16.0 No-Content Libretro Demo — closed 2026-12-07</summary>

- [x] Phase 55: Launch a Project-Owned Demo Without Content — completed 2026-12-07 (3/3 plans; verification passed 7/7)

</details>

<details>
<summary>✅ v0.15.0 Project-Owned Diagnostic Coverage — closed 2026-12-06</summary>

- [x] Phase 54: Audit diagnostic coverage and independent oracles — completed 2026-12-06 (2/2 plans; verification passed 10/10)

</details>

## v0.17.0 — Libretro Gameplay Integration

### De-scoped outcome

- **Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module** — no-go on 2026-12-07. The single bounded ordinary-content positive had live input and callbacks but missed the frozen slot-1 catcher-top XRGB witness; the slot-7 score and PCM witnesses were also absent. The four controls were not run and Plan 56-02 was not started. [No-go record](phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-NO-GO.md) · [Feasibility receipt](phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-FEASIBILITY.md) · [Frozen oracle](phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-ORACLE.md) · [Plan 01 disposition](phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-01-SUMMARY.md)

Reconsider PLAY-04 only through a new reviewed phase plan that explains the
missing output marker from the authored source and freezes a corrected
source-derived public witness before a new positive run. The phase directory
preserves the prior plan and evidence; it is not queued for execution.
[Execution guardrails](ops/GUARDRAILS-v0.17.md)

### Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 57. Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch | 2/2 | Complete — gate passed, PLAY-04 fulfilled | 2026-12-08 |

### Phase 57: Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch

**Goal:** Starting from the authored Beacon Catch source and listing, the unchanged
IVSS, the selected profile `intv-2609-ntsc-family-p1`, the frame-export palette and
the module call/slot boundaries, derive and explain why Phase 56's slot-1
catcher-top pixel `(35,48)` read `0x00000000` instead of `0x00228822`. Freeze a
corrected public XRGB/PCM witness that the unchanged objective can satisfy — an
exact pixel coordinate, palette word and bounded callback slot for initial catcher
and beacon movement, plus re-frozen later score pixels and PCM samples — and bind
the frozen oracle and disposable comparator by commit and digest before any run.
Then run one bounded ordinary-content positive with separate offered-input,
callback, XRGB and PCM observations. Only if it passes, run the four controls
(suppressed action, source-authored beacon-lane freeze at the earlier movement
witness, video blanking, audio blanking) and show the same judge rejecting each
while unaffected outputs and the run/callback liveness checks pass. No RAM/debug
API or hidden-counter observation is allowed. Reopens deferred PLAY-04 only if the
positive passes; otherwise record a new bounded no-go. Supersedes the de-scoped
Phase 56 and preserves its evidence.
**Requirements**: PLAY-04 — fulfilled 2026-12-08 by 57-01 (positive plus four controls)
**Depends on:** Nothing
**Plans:** 2/2 plans complete

**Gate outcome (57-01, 2026-12-08):** passed. The corrected source-derived oracle
([57-ORACLE.md](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md))
was committed and digest-bound before any run; one bounded ordinary-content positive accepted
every XRGB/PCM predicate, and the four same-judge controls each rejected exactly their named
predicate with liveness and the unaffected lane live. The disposition is
`feasibility_status: passed` in
[57-FEASIBILITY.md](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md).
Plan 57-02 records Phase 55 preservation (200 executed, 3 skipped, 0 failed) and repo hygiene; the phase-level verification passed 11/11 must-haves.

Plans:
**Wave 1**
- [x] 57-01-PLAN.md — Freeze the corrected source-bound witness and run one bounded positive plus, only on pass, the four same-judge controls — completed 2026-12-08 (gate passed)

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 57-02-PLAN.md — Confirm Phase 55 preservation and repo hygiene and finalize the verification record

## Rolling Roadmap [REC]

Re-triaged 2026-12-07. This recommendation register follows the selected
v0.17.0 scope and keeps each later candidate behind its named evidence, rights,
consumer, cost, or authority gate.

| Horizon | Priority | Candidate | Gate |
|---|---:|---|---|
| Mid | 1 | Establish a permitted deterministic BurgerTime witness for the reported missing geometry (VIS-02). | Before repair, establish permission to use and retain the expectation, a privacy-safe exact profile and revision, a frozen operation/input schedule and frame ordinals, independent expected geometry, bounded live guest progress and output, and one judge that accepts the live case and rejects omission and stall controls. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 2 | Investigate transition flicker as a separate visual behavior (VIS-03). | Require a permitted before/during/after sequence with independent expected display state and frames, plus live controls that reject an extra blank/drop and a stalled transition. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) |
| Mid | 3 | Compare the project-authored Beacon Catch objective with an independent emulator (ORACLE-04). | A permitted pinned candidate must accept the committed schedule and expose bounded guest observations on project-authored media, or an independently reproducible equivalent must fit the rights boundary. MAME 0.289 also needs exact source/object/link/SDL closure before checkout/build, then a verified go and both live controls. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Long | 1 | Extend accurate, deterministic machine behavior and lightweight playability feedback. | New diagnostics need an independently supported uncovered behavior for the exact profile, a frozen bounded observation and a same-judge live failure control. Recurring playability checks need a distinct objective and measured value; D10 authority gates physical measurement. [Diagnostic debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. | A real consumer gates a second adapter. Installed-consumer evidence gates packaging. Title claims require independent evidence for the exact profile, applicable D11 authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Reassess software release readiness, currently blocked by P2 and the standing rights and qualification gates. | Require history findings equal the approved pin, clean tree/secrets/email checks, applicable D10/D11 authority, documented rights, exact package inventory and a green tested `main` commit. Do not rewrite published history. [Release checks](ops/RELEASE-OPS.md) |
