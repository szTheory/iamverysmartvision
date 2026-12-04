# Requirements: iamverysmartvision

**Milestone:** v0.11.0 Independent Playability Reference  
**Defined:** 2026-12-04  
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified “it runs Intellivision games” label.  
**Scope:** `.planning/milestones/v0.11.0-CONTEXT.md`; **guardrails:** `.planning/ops/GUARDRAILS-v0.11.md`.

The completed v0.10.0 set is archived at `.planning/milestones/v0.10.0-REQUIREMENTS.md`. Earlier sets are archived under `.planning/milestones/`.

## Active requirements

### Independent reference feasibility

- [x] **ORACLE-03** — Determine whether a permitted, pinned independent emulator can run the project-authored Beacon Catch objective. First review and record the exact candidate source revision and license. Use project-authored boot and cartridge media, deterministic input, bounded guest progress, and named semantic observations. A go must establish a repeatable route and state the candidate, build, model, media role, input mapping and exposed observations. A no-go must identify the candidate-specific missing condition and the evidence that would reverse it. Do not repeat the Phase 41 PATH lookup as new evidence. Keep source, binaries, generated media, logs and captures inside one task-owned temporary directory; do not install globally or put these materials in Git, CI, the package or release.
  *Exit evidence* — A go includes the attempted project-authored route, bounded liveness and named observations. A no-go identifies the exact candidate pin and license review, the first missing prerequisite with source-backed evidence, and the reversal condition without implying a runtime probe. In either case, temporary resources and task-owned processes are removed before handoff and no compatibility claim is added. See [Phase 44 reference decision](phases/44-prove-a-permitted-reference-route/44-REFERENCE.md).

### Conditional independent comparison

- [ ] **ORACLE-04** — If Phase 44 establishes a permitted route, compare frozen Beacon Catch semantic checkpoints between this project and that independent candidate using deterministic, synchronized input. Before comparison, pin the candidate/version/model, media role, input mapping and timing, observation definitions, and tolerances. Preserve machine progress, logical input, raw video, raw audio and host presentation as distinct observations; report unavailable observations and disagreements without treating either implementation as the correctness oracle. A Phase 44 no-go defers this requirement with the observed reason and reversal condition before Phase 45 planning.
  *Exit evidence* — Machine-readable paired observations and a concise disagreement report come from a bounded live run with both an explicit liveness guard and a same-judge must-fail semantic control. A dead run or a comparison judge that accepts the stand-in cannot pass. The result remains local exploratory evidence and adds no compatibility claim.
  *Current status* — Deferred before Phase 45 planning: the pinned jzIntv interfaces inspected for Phase 44 provide no tick-scheduled logical-controller input. Reopen when a permitted candidate accepts the committed schedule and exposes the required guest observations on project-authored media, or when an independently reproducible equivalent route stays within the frozen rights boundary. See [Phase 44 reference decision](phases/44-prove-a-permitted-reference-route/44-REFERENCE.md).

## Traceability

| Requirement | Phase | Status | Evidence |
|---|---|---|---|
| ORACLE-03 | Phase 44 — Prove a Permitted Reference Route | Complete (no-go) | Candidate-specific source-level no-go and reopening condition in [44-REFERENCE.md](phases/44-prove-a-permitted-reference-route/44-REFERENCE.md); no runtime probe claimed. |
| ORACLE-04 | Phase 45 — Compare the Authored Objective (conditional) | Deferred | No tick-scheduled controller input in the pinned candidate interfaces; reopen only under the condition recorded in [44-REFERENCE.md](phases/44-prove-a-permitted-reference-route/44-REFERENCE.md). |

## Out of scope for v0.11.0

| Refused | Why |
|---|---|
| Phase 45 after a Phase 44 no-go | The comparison cannot proceed without a permitted, repeatable independent route; defer ORACLE-04 with the observed reason and reversal condition. |
| Commercial titles, owner-held EXEC/GROM, restricted firmware, or third-party reference media | D11 remains a hard stop; this scope permits only project-authored media. |
| Physical measurement or hardware qualification | D10 remains a hard stop; software agreement is not hardware accuracy evidence. |
| New compatibility claim, compatibility label, golden, gate step, CI lane, installed artifact or release | D-98 keeps this work local and exploratory; no distinct recurring failure class and useful recurring-check cost have been established. |
| Global installation, system-package changes, emulator source as a project dependency, or reference assets in Git/CI/package/release | D-97 confines any source build and generated output to a task-owned temporary directory. |
| Published-history rewrite or software release | P2 remains an independent release blocker; this milestone does not rewrite already-published history. |

*Last updated: 2026-12-04 after Phase 44's source-level no-go.*
