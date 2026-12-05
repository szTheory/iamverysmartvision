# Requirements: iamverysmartvision

**Milestone:** v0.14.0 MAME Playability Reference

**Defined:** 2026-12-05

**Scope:** [frozen context](milestones/v0.14.0-CONTEXT.md) and
[execution guardrails](ops/GUARDRAILS-v0.14.md)

## Active requirement

- [x] **ORACLE-05 — Prove a Permitted MAME 0.289 Route.** Establish whether
  the exact, source-pinned MAME 0.289 candidate can run the existing
  project-authored Beacon Catch fixture with its committed logical-input
  schedule, guest-sampled inputs, live guest progress and named semantic
  observations. Resolve the exact source identity and review applicable source,
  file-notice and dependency terms before checkout or build. Use only the
  project-authored boot stub, Beacon Catch source and committed IVSS schedule;
  keep candidate source, build, conversion and raw output in one task-owned
  temporary directory. A go requires a bounded repeatable route, `V_PROGRESS=8`
  and a single judge that accepts the positive run while rejecting a
  live frozen-progress stand-in and a live `KEY_9`-suppressed stand-in. A
  candidate-specific no-go is an acceptable exit when it records the first
  supported blocker and exact reopening condition. No result generalizes to
  another MAME revision or emulator.
  *Exit evidence* — Exact source pin and preflight disposition; observed guest
  input bytes and sample ticks; semantic progress/checkpoint observations;
  bounded run and control outcomes or a clearly evidenced earlier refusal;
  task-owned process and temporary-tree cleanup. No compatibility claim,
  hardware qualification or title result follows from this requirement.
  *Completed evidence* — Phase 53 closed as a verified bounded no-go: the
  configuration-specific executable source/object/link and dependency closure,
  including installed SDL path terms, was unresolved before checkout/build.
  [Verification](phases/53-prove-a-permitted-mame-0-289-route/53-VERIFICATION.md)
  records the first blocker, reopening evidence, frozen expectations, not-run
  controls, and cleanup disposition.

## Conditional requirement

- [ ] **ORACLE-04 — Compare Beacon Catch.** Activate only after ORACLE-05's
  Phase 53 route and controls are verified `GO`. Before paired runs, freeze the
  candidate/build/model, media roles, input mapping and timing, common semantic
  observations, ordering and tolerances. Use the same comparison judge for a
  live positive pair, frozen-progress control and live input-suppression
  control. Compare semantic observations first; compare raw video/audio only
  where both sides expose equivalent signals with a justified frozen mapping
  and tolerance. Record unavailable channels as unavailable and disagreements
  as investigation leads. A Phase 53 no-go drops Phase 54 before planning and
  leaves ORACLE-04 deferred under its existing reopening condition.
  *Exit evidence* — Frozen protocol, paired scalar observations, availability
  and control outcomes, plus a narrow comparison result. Agreement is not a
  correctness oracle; mismatch is not proof which implementation is wrong.
  *Reopening condition* — Preserve the condition in [v0.11.0 accepted debt](milestones/v0.11.0-ACCEPTED-DEBT.md), carried by [v0.12.0 accepted debt](milestones/v0.12.0-ACCEPTED-DEBT.md): a permitted independent candidate must accept the committed input schedule and expose the required guest observations on project-authored media, or an independently reproducible equivalent must fit the frozen rights boundary. For this MAME route, D-106 additionally requires exact preflight closure, a verified go, and both live controls before comparison.

## Traceability

| Requirement | Phase | Activation | Exit evidence | Status |
|---|---|---|---|---|
| ORACLE-05 | 53 — Prove a Permitted MAME 0.289 Route | Required | Supported go or first-blocker candidate-specific no-go, with pin, rights disposition and reversal condition; [verified no-go evidence](phases/53-prove-a-permitted-mame-0-289-route/53-VERIFICATION.md) | Complete — verified bounded no-go |
| ORACLE-04 | 54 — Compare Beacon Catch | Conditional on verified Phase 53 go | Frozen paired observations with live positive and same-judge negative controls; otherwise remains deferred under the existing reopening condition | Deferred |

## Deferred and excluded

- **VIS-02** — Restore localized BurgerTime geometry only after a permitted
  witness shows the failure under live progress and a same-judge test rejects
  both omission and stall.
- **VIS-03** — Resolve separate transition flicker only with a permitted
  before/during/after sequence, independent expected display/frame behavior,
  and live controls.
- **Controller usability** — Keep the controller seed deferred until
  representative gameplay geometry is readable and title/profile/input
  behavior can be independently checked.
- **Package, claim and release changes** — No new claim, compatibility label,
  gate, test ID, fault, golden, dependency, package member, version, tag or
  release is in scope. P2, D10, D11 and rights/package-readiness gates remain
  unchanged.
- **Alternative emulator, commercial title, owner-held media, original
  EXEC/GROM or third-party reference material** — Not authorized by this
  milestone. A different candidate needs a later scope amendment and its own
  preflight.

*Last updated: 2026-12-05 at milestone opening. Phase execution has not started.*
