# Phase 50: Gate a New BurgerTime Witness - Pattern Map

**Mapped:** 2026-12-05  
**Files analyzed:** 7 record surfaces (4 phase-scoped, 3 close/status surfaces)  
**Analogs found:** 7 / 7

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `.planning/REQUIREMENTS.md` (VIS-04 traceability row) | record / requirements | file-I/O | `.planning/milestones/v0.12.0-REQUIREMENTS.md` | role-match |
| `.planning/phases/50-gate-a-new-burgertime-witness/50-RESULT.md` | record / evidence result | file-I/O | `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-REFERENCE.md`; `.planning/milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-RESULT.md` | role-match |
| `.planning/phases/50-gate-a-new-burgertime-witness/50-VERIFICATION.md` | record / verification report | file-I/O | `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-VERIFICATION.md`; `.planning/milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-VERIFICATION.md` | role-match |
| `.planning/phases/50-gate-a-new-burgertime-witness/50-01-SUMMARY.md` | record / plan summary | file-I/O | `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-01-SUMMARY.md`; `.planning/milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-01-SUMMARY.md` | role-match |
| `.planning/ROADMAP.md` and `.planning/STATE.md` (phase status and retained deferrals) | record / project status | file-I/O | `.planning/milestones/v0.12.0-ROADMAP.md`; `.planning/milestones/v0.12.0-MILESTONE-CLOSE.md` | role-match |
| `.planning/milestones/v0.13.0-MILESTONE-AUDIT.md` and `...-MILESTONE-CLOSE.md` (if milestone close follows Phase 50) | record / milestone close | file-I/O | `.planning/milestones/v0.12.0-MILESTONE-AUDIT.md` and `.planning/milestones/v0.12.0-MILESTONE-CLOSE.md` | role-match |

The Phase 50 context is available; there is no Phase 50 `RESEARCH.md` in the active directory. The listed close artifacts are downstream candidates, not new phase evidence. All cited analog paths were confirmed by `git ls-files` as tracked source records.

## Pattern Assignments

### `.planning/REQUIREMENTS.md` — VIS-04 traceability row (record, file-I/O)

**Analog:** `.planning/REQUIREMENTS.md` and archived `.planning/milestones/v0.12.0-REQUIREMENTS.md`.

The active register already provides the intended row shape (`.planning/REQUIREMENTS.md:18-22`):

```markdown
| Requirement | Phase | Activation | Exit evidence | Status |
|---|---|---|---|---|
| VIS-04 | 50 — Gate a New BurgerTime Witness | Required | Frozen permitted witness and its controls, or bounded no-go with exact reopening condition | Pending |
```

Carry the existing either/or exit evidence through the status update. A bounded no-go can satisfy VIS-04 only when it records the repository evidence boundary and a concrete reopening condition; do not convert VIS-02/VIS-03 into completed requirements merely because Phase 50 is complete.

### `50-RESULT.md` — rights/evidence no-go (record, file-I/O)

**Primary analog:** `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-REFERENCE.md`.

Phase 44 separates what the inspected evidence establishes from what remains untested (`44-REFERENCE.md:23`):

```text
This is a source-level no-go, not a runtime result. No jzIntv build, launch,
guest execution, elapsed probe measurement, bounded liveness check, semantic
observation, or raw A/V comparison occurred.
```

Its reversal condition is explicit and controls the deferral (`44-REFERENCE.md:27-29`):

```text
Reopen the comparison only when a permitted independent candidate accepts
tick-scheduled logical input and exposes the required guest observations using
project-authored media ... Phase 45 and ORACLE-04 are deferred until that
reversal condition is met.
```

For Phase 50, state that the no-go is limited to project records reviewed; absence of a qualifying record is not proof that no route exists elsewhere. Keep the rights refusal and the evidence gap distinct. Reopening requires documented permission covering the witness and retention of its expected geometry, an exact privacy-safe revision/profile, frozen operation and frame ordinals, an independent geometry oracle, bounded guest/output liveness, and same-judge omission and stall controls. Do not record owner media, paths, captures, raw frames, audio, logs, or media-derived hashes.

**Boundary analog:** Phase 47 verification preserves the distinction between authored-scene results and title behavior (`47-VERIFICATION.md:106-108`, `132-138`):

```text
The result records the bounded authored no-reproduction finding ... and reopening evidence.
VIS-02 and VIS-03 ... remain deferred.
The original BurgerTime scene and host GUI presentation remain ... explicitly unverified.
```

### `50-VERIFICATION.md` — goal-backward evidence report (record, file-I/O)

**Analog:** `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-VERIFICATION.md`.

The report’s criteria/evidence table distinguishes a no-go pass from runtime claims (`44-VERIFICATION.md:29-34`):

```markdown
| Criterion | Result | Evidence |
|---|---|---|
| Candidate identity, license review, and build prerequisites are recorded | PASS | ... |
| The source-level failure is specific and does not claim a runtime probe | PASS | ... |
| The no-go includes a reversal condition and Phase 45 is removed before planning | PASS | ... |
```

Use the same explicit outcome vocabulary: documentary checks may pass while the title witness remains unavailable. Mark runtime probes and controls “not run / not applicable” for this record-only no-go rather than implying they passed. Map VIS-04 to its actual result; mark VIS-02/VIS-03 deferred with their separate activation conditions. Phase 47’s verification also states that historical scratch results are not fresh reruns (`47-VERIFICATION.md:85-100`, `132-138`).

### `50-01-SUMMARY.md` — plan completion summary (record, file-I/O)

**Analog:** `.planning/milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-01-SUMMARY.md` (closest record-only no-go summary); `.planning/milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-01-SUMMARY.md` (conditional deferrals).

Phase 44 records its deliverable and boundary without a runtime claim (`44-01-SUMMARY.md:64-76`):

```markdown
- Recorded the exact ... source-level input-interface blocker, and reversal condition ...
- Removed ... scratch. No emulator build, launch, guest run, runtime observation, or source asset was produced.
- **Project gate:** Not run; this phase changed documentation only ...
- **Runtime probe:** Not run; the no-go was established by source inspection before build or launch.
```

Phase 47’s summary records deferred follow-on work and keeps BurgerTime unverified (`47-01-SUMMARY.md:32-38`, `116-122`). Keep the same separation in Phase 50: identify the no-go record, traceability update, actual checks performed, and deferred gates; do not summarize absent evidence as a product result.

### `.planning/ROADMAP.md`, `.planning/STATE.md`, and milestone close records (record, file-I/O)

**Analog:** `.planning/milestones/v0.12.0-MILESTONE-AUDIT.md`, `.planning/milestones/v0.12.0-MILESTONE-CLOSE.md`, and `.planning/milestones/v0.12.0-ROADMAP.md`.

The v0.12 close preserves incomplete requirements as deferred and links each to evidence (`v0.12.0-MILESTONE-CLOSE.md:25-42`):

```markdown
The milestone audit found VIS-01 satisfied and VIS-02/VIS-03 incomplete because
their activation gates were not met ... without changing the deferred
requirements to complete.
```

It records reopening gates separately (`v0.12.0-MILESTONE-CLOSE.md:60-73`); its roadmap uses named conditional gates (`v0.12.0-ROADMAP.md:31-36`). Apply that structure if Phase 50’s no-go is carried into milestone deferrals: keep each deferred item unchecked, state the missing evidence and exact reopen condition, and link to the Phase 50 result. Follow the v0.12 state reconciliation precedent when updating phase position; do not create a milestone close before its audit/close workflow.

## Shared Patterns

### Evidence boundaries

- Mark repository observations, owner reports, inference, recommendation, and unknowns distinctly. State the scope of the no-go as “no qualifying route is documented in the reviewed project records,” not “no permitted route exists.”
- Keep authored Phase 47 scenes and informal owner feedback separate from title-specific evidence. Repeated or synthetic evidence cannot establish BurgerTime compatibility.
- Record documentary status only. No title run, media inspection, retention, or new runtime verification is authorized by this Phase 50 context.

### Rights and reopening

- The commercial-ROM rights refusal applies to cartridge bytes and derived hashes. Do not weaken it by inferring permission from availability, a local path, or a hash.
- Reopening is conjunctive: permission for the exact witness and oracle retention; a privacy-safe exact profile/revision; frozen operation/frame schedule; independent expected geometry; bounded live guest/output; and same-judge omission and stall controls.
- Preserve VIS-02 geometry repair and VIS-03 transition investigation as distinct deferred work. Do not infer a transition sequence from the steady-play geometry question.

## No Analog Found

No runtime implementation or persistent test file is in scope. The closest patterns are records, requirement traceability, and milestone close artifacts only.

## Metadata

**Analog search scope:** Active Phase 50 context and requirements; v0.11 Phase 44 no-go records; v0.12 Phase 47 result, verification, summary, requirements, roadmap, audit, and close records.  
**Tracked-source gate:** All named analogs checked with `git ls-files`; tracked.  
**Pattern extraction date:** 2026-12-05
