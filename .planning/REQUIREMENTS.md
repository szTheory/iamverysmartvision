# Requirements: iamverysmartvision

**Milestone:** v0.13.0 BurgerTime Visual Recheck and Localization
**Defined:** 2026-12-05
**Scope:** [Frozen context](milestones/v0.13.0-CONTEXT.md) and [guardrails](ops/GUARDRAILS-v0.13.md)

## Active requirements

- [x] **VIS-04** — Establish a decision-ready route for the reported BurgerTime
  visual behavior. If a permitted deterministic title witness can be used,
  freeze its exact profile/revision, repeatable input and frame schedule,
  independent expected geometry, guest-progress liveness, and same-judge
  omission and stall controls before interpreting output. Otherwise record the
  evidence or rights gap and the precise condition that would reopen
  localization. Synthetic results and owner-only visual impressions do not
  establish title compatibility.

## Traceability

| Requirement | Phase | Activation | Exit evidence | Status |
|---|---|---|---|---|
| VIS-04 | 50 — Gate a New BurgerTime Witness | Required | Frozen permitted witness and its controls, or bounded no-go with exact reopening condition | Complete (bounded no-go); [result](phases/50-gate-a-new-burgertime-witness/50-RESULT.md), [verification](phases/50-gate-a-new-burgertime-witness/50-VERIFICATION.md) |

## Deferred and excluded

- **VIS-02** — Geometry repair remains conditional on a permitted witness that
  reproduces the missing feature while guest progress is live and the same
  judge rejects omission and stall controls.
- **VIS-03** — Transition flicker remains conditional on a separate permitted
  before/during/after sequence with independent expected display state and
  frame behavior.
- **Controller usability** — Reopen the
  [controller defaults seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md)
  after representative gameplay geometry is readable.
- **ORACLE-04/05** — Keep independent-reference feasibility conditions in the
  [v0.11.0 accepted-debt record](milestones/v0.11.0-ACCEPTED-DEBT.md) and
  [displaced MAME proposal](milestones/v0.12.0-CONTEXT.md).
- Owner-image evidence, physical qualification, third-party media in shared
  artifacts, title compatibility claims, package expansion and publication
  remain outside this milestone; D10, D11, rights and P2 boundaries continue
  to apply.
