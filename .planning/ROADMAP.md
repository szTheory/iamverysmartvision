# Roadmap: iamverysmartvision

## Milestones

- 🚧 **v0.17.0 Libretro Gameplay Integration** — Phase 56 is queued behind safe v0.16 integration. [Frozen context](milestones/v0.17.0-CONTEXT.md) · [Upstream scope](milestones/v0.17.0-UPSTREAM-SCOPE.md) · [Execution guardrails](ops/GUARDRAILS-v0.17.md)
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

**Operational prerequisite.** Use the v0.16 sanitized snapshot route, verify
the exact snapshot and history range, pass the required PR gate, merge to green
`main`, and record the exact push run before creating the Phase 56 branch or
starting phase execution. [v0.16 milestone close](milestones/v0.16.0-MILESTONE-CLOSE.md)

### Phase Checklist

- [ ] **Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module** - Drive and observe one catch/score objective through the ordinary content route.

### Phase Details

### Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module

**Goal**: A consumer can drive one project-authored Beacon Catch objective through the dynamically loaded, build-only libretro module and observe the catch and score in its video and audio callbacks.
**Depends on**: Nothing
**Requirements**: PLAY-04
**Success Criteria** (what must be TRUE):

1. A fresh module session loads the generated Beacon Catch cartridge through the public ordinary-content route. Under fixed frame and process bounds, the same judge accepts the frozen schedule's movement and catch/score pixels and separately accepts the predeclared score-tone PCM signature. The evidence records offered input, callback delivery, video pixels, and PCM separately.
2. In fresh bounded sessions, the same judge rejects the suppressed-action control at the score objective while callbacks and pre-action movement remain live, and rejects the scratch-only objective-progress stall (the beacon lane transition is frozen) at the earlier XRGB movement marker while `retro_run` and callbacks remain live.
3. The same judge rejects independent video and audio observation omissions or blanking at their respective content predicates while the other objective output remains live.
4. Phase 55's exact-null Lamp Tone launch, no-file-access proof, ordinary-content lifecycle, and refusal checks continue to pass. The module and `.info` stay build-only and outside installation and release assets.

**Plans**: 2 plans

- [ ] 56-01-PLAN.md — Freeze the callback oracle and resolve test-only feasibility with live controls.
- [ ] 56-02-PLAN.md — After a recorded pass, integrate the recurring runner and verify regressions and cost.

**Test-only feasibility gate.** Retarget against the actual merged module.
Keep the committed Beacon Catch IVSS unchanged. Before the first positive run,
derive and freeze a distinct frame-aligned input schedule, objective deadline,
expected video pixels, score-tone PCM signature, and tolerances. Derive the
event boundaries and frame cap from the actual callback semantics. The
proposed boundaries and six calls are candidates. Before editing recurring
tests or production code, demonstrate the bounded objective and live controls
through the public module. The objective-progress stand-in freezes the beacon
lane transition, not the hidden `$02F1` counter, because the module exposes no
memory view and that counter does not affect callback output. Use only
manifested project-authored fixtures,
including the synthetic boot stub if required. Keep generated images and
trial outputs in the build tree or task scratch.

**Execution and exit.** If feasibility fails, record the missing witness and
exact reopening evidence in `56-NO-GO.md` and drop the phase before
implementation. If feasibility passes, record the machine-judged evidence in
`56-VERIFICATION.md`. Keep production behavior unless a necessary module defect
is independently demonstrated. The evidence uses the public callbacks and
excludes RAM/debug inspection, accuracy or title claims, hardware or GUI
qualification, and human handoff. Packaging, software versions, tags, releases,
and the claim ledger stay outside scope. Measure the case and full
`runner-process` with controls before considering promotion into the existing
fast gate. A new CI lane is outside the default scope.
[Execution guardrails](ops/GUARDRAILS-v0.17.md)

### Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 56. Prove Beacon Catch Through the Dynamically Loaded Module | 0/2 | Not started | - |

## Rolling Roadmap [REC]

Re-triaged 2026-12-07. This recommendation register follows the selected
v0.17.0 scope and keeps each later candidate behind its named evidence, rights,
consumer, cost, or authority gate.

| Horizon | Priority | Candidate | Gate |
|---|---:|---|---|
| Near | 1 | Phase 56: prove one Beacon Catch objective through the dynamically loaded module. | First integrate v0.16 safely to green `main`; then freeze a new frame-aligned schedule and callback-content oracle before implementation, with a bounded positive run and live suppressed-input, beacon-movement-stall, and output-omission controls. [Context](milestones/v0.17.0-CONTEXT.md) · [Upstream scope](milestones/v0.17.0-UPSTREAM-SCOPE.md) |
| Mid | 1 | Establish a permitted deterministic BurgerTime witness for the reported missing geometry (VIS-02). | Before repair, establish permission to use and retain the expectation, a privacy-safe exact profile and revision, a frozen operation/input schedule and frame ordinals, independent expected geometry, bounded live guest progress and output, and one judge that accepts the live case and rejects omission and stall controls. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 2 | Investigate transition flicker as a separate visual behavior (VIS-03). | Require a permitted before/during/after sequence with independent expected display state and frames, plus live controls that reject an extra blank/drop and a stalled transition. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) |
| Mid | 3 | Compare the project-authored Beacon Catch objective with an independent emulator (ORACLE-04). | A permitted pinned candidate must accept the committed schedule and expose bounded guest observations on project-authored media, or an independently reproducible equivalent must fit the rights boundary. MAME 0.289 also needs exact source/object/link/SDL closure before checkout/build, then a verified go and both live controls. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Long | 1 | Extend accurate, deterministic machine behavior and lightweight playability feedback. | New diagnostics need an independently supported uncovered behavior for the exact profile, a frozen bounded observation and a same-judge live failure control. Recurring playability checks need a distinct objective and measured value; D10 authority gates physical measurement. [Diagnostic debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. | A real consumer gates a second adapter. Installed-consumer evidence gates packaging. Title claims require independent evidence for the exact profile, applicable D11 authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Reassess software release readiness, currently blocked by P2 and the standing rights and qualification gates. | Require history findings equal the approved pin, clean tree/secrets/email checks, applicable D10/D11 authority, documented rights, exact package inventory and a green tested `main` commit. Do not rewrite published history. [Release checks](ops/RELEASE-OPS.md) |
