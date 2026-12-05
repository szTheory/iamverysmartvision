# Requirements: iamverysmartvision

**Milestone:** v0.12.0 Playfield Visual Fidelity

**Defined:** 2026-12-04

**Scope:** [Context](milestones/v0.12.0-visual-CONTEXT.md) and [execution guardrails](ops/GUARDRAILS-v0.12-visual.md)

## Active requirements

- [x] **VIS-01** — Localize the missing geometry. Start from the BurgerTime symptom and establish the first failing boundary with a permitted, bounded deterministic witness. Separate guest writes or progress, STIC table and card data, native frame pixels, submitted pixels and host presentation. Use an independently derived expected observation and report the control outcomes. If no permitted witness reproduces a relevant defect, record the attempted boundary, missing evidence and reopening condition.

## Conditional requirements

- [ ] **VIS-02** — Restore the affected graphics behavior (conditional). Fix the isolated mechanism only after VIS-01 produces a relevant failing witness. Demonstrate the expected geometry or delivery on the corrected build, and show the same judge rejects a live scene missing the target feature and a stalled scene. Exercise the exact build through the existing consumer seam that crosses the changed boundary. Identify whether the result covers an authored path or the original reported scene.
- [ ] **VIS-03** — Resolve separate transition flicker (conditional). After the geometry outcome, investigate title/start and death/respawn separately from steady gameplay. Proceed only with a deterministic permitted sequence and independent evidence distinguishing expected blanks from unintended frame loss or presentation flicker. Fix the demonstrated defect and check surrounding frames, or record the supported expected behavior. An inconclusive check leaves the report open.

## Traceability

| Requirement | Phase | Activation | Exit evidence | Status |
|---|---|---|---|---|
| VIS-01 | 47 — Localize Missing Playfield Geometry | Required | Bounded failing witness and named boundary, or documented evidence gap and reopening condition | Complete |
| VIS-02 | 48 — Restore and Verify Playfield Geometry | VIS-01 localizes a relevant defect | Independently expected geometry, same-judge must-fail controls and consumer verification | Deferred — no relevant failing witness |
| VIS-03 | 49 — Resolve Transition Flicker | Geometry outcome recorded and a distinct transition can be judged | Bounded frame sequence with independent expectation, or a recorded deferral if the gate fails | Deferred — no judgeable transition |

## Deferred and excluded

- **VIS-02 and VIS-03 conditional requirements.** They remain incomplete and deferred. Reopen VIS-02 with a permitted deterministic witness that reproduces the geometry failure under live progress; reopen VIS-03 with a separate permitted transition sequence and independent expected display/frame behavior.
- **MAME feasibility and independent Beacon Catch comparison.** ORACLE-05 is parked with the [displaced scope](milestones/v0.12.0-CONTEXT.md). ORACLE-04 keeps its [accepted-debt reversal condition](milestones/v0.11.0-ACCEPTED-DEBT.md).
- **Modern controller profiles and player selection.** Resume under the [controller seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) after representative gameplay geometry is visible.
- **Owner EXEC/GROM runs, physical qualification, third-party media or derived art in shared artifacts, title-specific compatibility claims, packaging expansion and software publication.** Existing D10, D11, rights and P2 boundaries govern this work.
