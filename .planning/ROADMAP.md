# Roadmap: iamverysmartvision

## Milestones

- ⏸ **v0.18.0 Durable Objective Coverage** — In progress; Phase 58 rebuilds and re-derives the module objective case (COV-01..04, P2-01..02) and Phase 59 measures and decides placement (COV-05). [Context](milestones/v0.18.0-CONTEXT.md) · [Upstream scope](milestones/v0.18.0-UPSTREAM-SCOPE.md) · [Guardrails](ops/GUARDRAILS-v0.18.md) · [Requirements](REQUIREMENTS.md)
- ✅ **v0.17.0 Libretro Gameplay Integration** — Closed 2026-12-08; Phase 57's corrected public-witness gate passed and PLAY-04 is fulfilled. Phase 56 is a preserved bounded no-go. Software release remains withheld by P2 and the other release gates. [Archive](milestones/v0.17.0-ROADMAP.md) · [Requirements](milestones/v0.17.0-REQUIREMENTS.md) · [Audit](milestones/v0.17.0-MILESTONE-AUDIT.md) · [Close](milestones/v0.17.0-MILESTONE-CLOSE.md) · [Accepted debt](milestones/v0.17.0-ACCEPTED-DEBT.md) · [Phase records](milestones/v0.17.0-phases/)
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

<details open>
<summary>🚧 v0.18.0 Durable Objective Coverage — in progress</summary>

- [x] Phase 58: Rebuild and Re-derive the Module Objective Case — commit the records act, then a committed source-derived case (one positive + four controls + a corrupted-expectation stand-in, with the `set -u` wrapper defect fixed) (completed 2026-12-09)
- [x] Phase 59: Measure, Decide and Record Placement — matched alternated cost, the pre-committed rule, and a new decision row that supersedes D57-06 (completed 2026-12-09)

### Phase 58: Rebuild and Re-derive the Module Objective Case

**Goal:** Convert the passed but disposable v0.17 Phase 57 module-driven Beacon Catch witness into a committed, source-derived, reproducible case: commit the opening records act (the P2 census, the `57-ORACLE.md` citation note, and the `57-VALIDATION.md` reconcile), reconstruct the driver and wrapper as committed reviewed test source, re-derive every expected value from project-authored source before the first run, run one positive and four fresh-session controls, add the corrupted-expectation stand-in, and fix the `set -u`/subshell wrapper defect.
**Depends on:** Nothing
**Requirements:** COV-01, COV-02, COV-03, COV-04, P2-01, P2-02
**Success Criteria** (what must be TRUE):
  1. Committed opening-records artifacts exist: a P2 census with tokens, short SHAs and path reachability only (no matched text, no absolute path) that distinguishes main-only from all-refs and names the four findings and their one archived file; an owner packet stating each finding's lawful disposition and exact consequence without performing a history action; and the appended `57-ORACLE.md` citation note and the `57-VALIDATION.md` reconcile.
  2. A committed `--mode objective` case in the existing committed libretro probe, plus a committed witness ids file, re-derives every expected value from project-authored source (fixture/listing, unchanged IVSS, profile, palette, converter) with file:line citations, and the witness is frozen with a digest before the first run.
  3. A printed receipt shows one bounded ordinary-content positive accepting every XRGB/PCM predicate, and four fresh-session controls (suppressed action, beacon stall, video blank, audio blank) each rejecting exactly its named predicate with liveness and the unaffected lane live.
  4. A corrupted-expectation stand-in (a scratch copy of the witness with one value changed) fails at exactly the named predicate while the remaining predicates pass, proving the comparator reads expectations rather than echoing observations.
  5. The wrapper exits zero on a synthetic all-pass report and non-zero on a forced rejection under `set -u`, fixing the Phase 57 exit-code defect.
**Plans:** 3/3 plans complete
Plans:
**Wave 1**
- [x] 58-01-PLAN.md — Commit the opening records act, re-derive the witness ids from source, add `--mode objective`, and commit the standalone wrapper

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 58-02-PLAN.md — Run the bounded positive, four fresh-session controls and two corrupted-expectation stand-ins, then finalize the digest-bound receipt

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 58-03-PLAN.md — Prove the wrapper exit code under `set -u` and confirm the existing suite and local gate stay green

### Phase 59: Measure, Decide and Record Placement

**Goal:** Measure the case and the full `runner-process` suite in matched alternated conditions (both dev and release presets, warm trees, at least seven alternating pairs, including controls), apply the pre-committed placement rule in v0.18.0-CONTEXT.md, and commit a new decision row that supersedes D57-06's local-only choice — naming the recurring home or recording `declared-not-run` with its reason. A local-only outcome is a named, valid exit.
**Depends on:** Phase 58
**Requirements:** COV-05
**Success Criteria** (what must be TRUE):
  1. A committed measurement table records the matched A/B cost (base vs base+case, both presets, warm trees, same shell and nonce, at least seven alternating pairs) for the new case and the full `runner-process` suite, reporting the focused-runner delta, `gate_s` and `cpu_s`.
  2. A committed decision row supersedes D57-06 and names the recurring home with the measured cost, the retained predicate and controls, and the reversal evidence — or records `declared-not-run` with its reason; either outcome is a named, valid exit.
  3. The pre-committed rule's three conditions are each recorded met or not — value (a named mutation the current suite passes and the case fails, with both lines committed), cost (within the stated thresholds), durability (committed, able to fail, source-derived, nothing dropped) — and the case is registered as a regression guard named to its XRGB/PCM callback-content boundary, or the non-promotion is recorded.
**Plans:** 2/2 plans complete
Plans:
**Wave 1**
- [x] 59-01-PLAN.md — Measure the matched dev/release A/B and prove the named value mutation

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 59-02-PLAN.md — Apply the frozen rule, record D59-01, and register the case or record declared-not-run

</details>

<details>
<summary>✅ v0.17.0 Libretro Gameplay Integration — closed 2026-12-08</summary>

- [x] Phase 57: Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch — completed 2026-12-08 (2/2 plans; verification passed 11/11)
- Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module — de-scoped 2026-12-07 (bounded no-go; preserved history)

</details>

<details>
<summary>✅ v0.16.0 No-Content Libretro Demo — closed 2026-12-07</summary>

- [x] Phase 55: Launch a Project-Owned Demo Without Content — completed 2026-12-07 (3/3 plans; verification passed 7/7)

</details>

<details>
<summary>✅ v0.15.0 Project-Owned Diagnostic Coverage — closed 2026-12-06</summary>

- [x] Phase 54: Audit diagnostic coverage and independent oracles — completed 2026-12-06 (2/2 plans; verification passed 10/10)

</details>

## Rolling Roadmap [REC]

Re-triaged 2026-12-08 for v0.18.0. Near is the active milestone; mid keeps the
BurgerTime visual, independent-comparison and controller-usability candidates;
long keeps the standing intent. Every row names the gate that releases it.

| Horizon | Priority | Candidate | Gate |
|---|---:|---|---|
| Near | 1 | v0.18.0 Durable Objective Coverage — convert the passed Phase 57 module-driven Beacon Catch witness into a committed, source-derived durable case and decide its placement (in progress). | Active; run under the [frozen context](milestones/v0.18.0-CONTEXT.md) and [upstream scope](milestones/v0.18.0-UPSTREAM-SCOPE.md). A rebuild that cannot reproduce the frozen predicate and four controls exits a bounded no-go; placement follows the pre-committed rule. Mints no claim and changes no package or release member. |
| Mid | 1 | Establish a permitted deterministic BurgerTime witness for the reported missing geometry (VIS-02). | Before repair, establish permission to use and retain the expectation, a privacy-safe exact profile and revision, a frozen operation/input schedule and frame ordinals, independent expected geometry, bounded live guest progress and output, and one judge that accepts the live case and rejects omission and stall controls. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 2 | Investigate transition flicker as a separate visual behavior (VIS-03). | Require a permitted before/during/after sequence with independent expected display state and frames, plus live controls that reject an extra blank/drop and a stalled transition. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) |
| Mid | 3 | Compare the project-authored Beacon Catch objective with an independent emulator (ORACLE-04). | A permitted pinned candidate must accept the committed schedule and expose bounded guest observations on project-authored media, or an independently reproducible equivalent must fit the rights boundary. MAME 0.289 also needs exact source/object/link/SDL closure before checkout/build, then a verified go and both live controls. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 4 | Reopen game-aware keyboard and controller defaults (CTRL-01 / controller usability). | Reopen only after representative gameplay geometry is readable (VIS-02/VIS-03) and the core's generic disc/keypad/side-button signals stay unchanged; defaults must be keyed to verified cartridge identities. [Controller seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) |
| Long | 1 | Extend accurate, deterministic machine behavior and lightweight playability feedback. | New diagnostics need an independently supported uncovered behavior for the exact profile, a frozen bounded observation and a same-judge live failure control. Recurring playability checks need a distinct objective and measured value; D10 authority gates physical measurement. [Diagnostic debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. | A real consumer gates a second adapter. Installed-consumer evidence gates packaging. Title claims require independent evidence for the exact profile, applicable D11 authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Reassess software release readiness, currently blocked by P2 and the standing rights and qualification gates. | Require history findings equal the approved pin, clean tree/secrets/email checks, applicable D10/D11 authority, documented rights, exact package inventory and a green tested `main` commit. The owner authorized a one-time history rewrite and force-push on 2026-12-08; any further history action remains owner-only, and the release check must be re-run after the rewrite. [Release checks](ops/RELEASE-OPS.md) |
