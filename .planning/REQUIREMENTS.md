# Requirements: iamverysmartvision

**Milestone:** v0.12.0 MAME Playability Reference  
**Defined:** 2026-12-04  
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified “it runs Intellivision games” label.  
**Scope:** .planning/milestones/v0.12.0-CONTEXT.md; **guardrails:** .planning/ops/GUARDRAILS-v0.12.md.

The v0.11.0 requirements are archived at .planning/milestones/v0.11.0-REQUIREMENTS.md. ORACLE-04 was deferred there and is reopened here only conditionally.

## Active requirements

### Independent reference feasibility

- [ ] **ORACLE-05** — Determine whether the pinned MAME 0.289 candidate can run the project-authored Beacon Catch objective with the committed tick-scheduled input and named guest observations using a permitted media route. Review exact source identity and license/notices before source checkout/build. A go requires bounded guest liveness, guest-consumed scheduled input, and named semantic values. A no-go names the first source-backed missing prerequisite and its reversal condition. Keep candidate source, build and generated/runtime artifacts in a task-owned temporary directory and remove them before handoff; no compatibility claim is added.
  *Exit evidence* — A go records the full source SHA, license review, model/media roles, exact input ticks, guest samples, progress and same-judge liveness/semantic must-fail controls. A no-go records only what was actually inspected and does not imply a runtime attempt if none occurred.

### Conditional independent comparison

- [ ] **ORACLE-04** — If Phase 45 establishes a permitted MAME route, compare frozen Beacon Catch semantic checkpoints between this project and that pinned candidate using the committed deterministic input schedule. Freeze source/build/model, media roles/mapping, input timing, observation definitions and tolerances before the run. Keep machine progress, logical input, semantic guest state, raw video, raw audio and host presentation separate. Report unavailable observations and disagreement without treating either implementation as the correctness oracle. If Phase 45 is a no-go, defer this requirement with the observed reason and reversal condition before planning Phase 46.
  *Exit evidence* — Paired machine-readable semantic observations and a concise disagreement report from bounded live runs, with a liveness guard and a same-judge must-fail semantic control. Compare raw video/audio only when both sides expose comparable raw channels. No compatibility claim or CI lane is added.
  *Current status* — Conditional on Phase 45 go; otherwise remains deferred under the v0.11.0 accepted-debt reversal condition.

## Traceability

| Requirement | Phase | Status | Evidence |
|---|---|---|---|
| ORACLE-05 | Phase 45 — Prove a Permitted MAME Route | Pending | Full pin/license decision and bounded go or candidate-specific no-go |
| ORACLE-04 | Phase 46 — Compare Beacon Catch (conditional) | Conditional | Only planned after a Phase 45 go; if Phase 45 is a no-go, defer with the observed reason and reversal condition |

## Out of scope for v0.12.0

| Refused | Why |
|---|---|
| Another emulator build or comparison after an early MAME no-go | At most one plausible alternative gets source-only triage; any build requires a recorded scope amendment. |
| Commercial titles, owner-held EXEC/GROM, restricted firmware or third-party reference media | D11 and rights policy remain hard stops; use project-authored media only. |
| Physical measurement or hardware qualification | D10 remains a hard stop; software agreement does not establish hardware accuracy. |
| New compatibility claim, label, gate step, test ID, fault, golden, CI lane or package member | No distinct recurring regression class and useful recurring-check cost have been established. |
| Emulator source, binary, generated media, logs, captures or raw output in Git/CI/package/release | Keep all candidate and runtime artifacts in one task-owned temporary directory. |
| Published-history rewrite or software release | P2 remains a separate blocker; published-history rewrite requires owner direction. |

*Last updated: 2026-12-04 after the v0.12.0 upstream scoping pass.*
