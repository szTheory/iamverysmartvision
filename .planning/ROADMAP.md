# Roadmap: iamverysmartvision

## Overview

Build a high-quality, accurate and useful Intellivision emulator around one
deterministic machine core. Bind each compatibility statement to an exact
profile and independent evidence. Keep guest progress, logical input, raw
video, raw audio and host presentation independently observable.

v0.11.0 tests whether an independent emulator can run the project-authored
Beacon Catch objective through a permitted, repeatable route. That result
determines whether the milestone proceeds to a comparison. Detailed milestone
records are archived under `.planning/milestones/`.

## Milestones

- 🚧 **v0.11.0 Independent Playability Reference** — Phase 44 required, Phase 45 conditional. [Frozen scope](milestones/v0.11.0-CONTEXT.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Phases 42–43, closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md) · [Close](milestones/v0.10.0-MILESTONE-CLOSE.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Phases 39–41, closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md) · [Close](milestones/v0.9.0-MILESTONE-CLOSE.md)
- ✅ **v0.8.0 The Real Executive** — Phases 34–38, closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Phases 30–33, closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Phases 25–29, closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Phases 21–24, closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Phases 17–20, closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Phases 13–16, closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Phases 9–12, closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Phases 1–8, closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Near — active milestone [REC]

Beacon Catch and the moving-object regression already provide authored
playability checks. The independent comparison moves from the mid horizon
into this milestone as the outstanding work from the [playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md).

| Priority | Phase | Gate |
|---:|---|---|
| 1 | 44 — Prove a Permitted Reference Route | A reviewed source pin and license precede the local probe. A go requires repeatable authored boot and cartridge media, deterministic input, bounded guest progress and named semantic observations. Any no-go names the candidate, failed prerequisite and reversal evidence. |
| 2 | 45 — Compare the Authored Objective | A Phase 44 go is required before planning. A candidate-specific no-go removes Phase 45 from the active queue and defers its requirement with the observed reason and reversal condition. |

## Mid — candidate milestones [REC]

| Priority | Candidate | Direction | Gate |
|---:|---|---|---|
| 1 | P2 history hygiene | Resolve the private-path findings reachable through the merged PR history before another software release. | `sh tools/release-readiness.sh --history` must show no unresolved new findings. Any rewrite of published history requires explicit owner direction. [v0.10.0 close](milestones/v0.10.0-MILESTONE-CLOSE.md) |
| 2 | Real-title input and progression | Isolate a specific title's stop, missing object or audio issue. | D11 owner-local EXEC/GROM evidence, rights review for the specific use and a controlled reproducer are required for the title under test. |
| 3 | Physical display and input qualification | Resolve selected STIC and controller questions on named hardware. | D10 owner physical measurements and a validated instrument are required before hardware qualification. |

## Long — standing intent and explicit non-goals [REC]

| Priority | Standing intent | Gate |
|---:|---|---|
| 1 | An accurate, deterministic machine core with a narrow headless interface, separately observable input, guest progress, raw video and raw audio, and exact-build snapshots. | Bounded tests with live failure controls establish behavior for the exact profile. D10 physical measurements gate hardware-accuracy claims. |
| 2 | Reproducible host integration and useful, evidence-bound compatibility statements. | Installed-consumer evidence gates host integration. Each commercial compatibility statement requires its own evidence on an exact profile and the applicable D11 and rights disposition. |
| 3 | Redistributable releases of project-authored material from a verified commit. | P2 history hygiene, documented permission for each included artifact and release readiness on the exact tested commit gate publication. |

Unqualified compatibility labels and bundling unapproved ROMs, firmware,
captures or emulator source are out of scope. Repeatability and shared-core
agreement provide integration evidence. Compatibility claims require
independent evidence tied to the exact profile.

## Archived phase summaries

<details>
<summary>✅ v0.10.0 Visible Objects, Measurable Playability (Phases 42–43) — closed 2026-12-04</summary>

- [x] Phase 42: Resolve Fixture Release Use — PKG-07 complete; cold source archive route and release permission checks passed.
- [x] Phase 43: Make a Moving Object Measurable — PLAY-03 complete; input, visible motion, collision and guest progress observed through runner-process.

Full details: [v0.10.0 roadmap archive](milestones/v0.10.0-ROADMAP.md). Requirement traceability: [v0.10.0 requirements archive](milestones/v0.10.0-REQUIREMENTS.md). The close records the P2 release blocker and carried seed.

</details>

<details>
<summary>✅ v0.9.0 The Playability Feedback Loop (Phases 39–41) — closed 2026-12-03</summary>

- [x] Phase 39: Isolate the Black Frames — bounded black-frame non-reproduction across guest progress, raw video and host presentation.
- [x] Phase 40: Play One Objective — authored Beacon Catch objective with bounded input, guest state, visible raw frames and digital audio.
- [x] Phase 41: Compare and Close the Loop — candidate-specific MAME no-go recorded; jzIntv not evaluated and no comparison run.

Full details: [v0.9.0 roadmap archive](milestones/v0.9.0-ROADMAP.md). Final traceability: [v0.9.0 requirements archive](milestones/v0.9.0-REQUIREMENTS.md).

</details>

## v0.11.0 — Independent Playability Reference

The [milestone context](milestones/v0.11.0-CONTEXT.md) and [guardrails](ops/GUARDRAILS-v0.11.md)
govern both phases. Work stays local and exploratory. D10 physical measurements,
D11 owner-local EXEC/GROM, the P2 release blocker and the no-PII rule remain in
force. The scope excludes compatibility claims or labels, CI lanes, gate
steps, fault or control IDs, goldens, package changes and release artifacts.

### Phases

- [ ] **Phase 44: Prove a Permitted Reference Route** - Establish a repeatable independent route for Beacon Catch or record a candidate-specific no-go.
- [ ] **Phase 45: Compare the Authored Objective** - Compare frozen Beacon Catch observations only after a Phase 44 go.

### Phase Details

### Phase 44: Prove a Permitted Reference Route

**Goal**: A maintainer can tell whether a pinned independent emulator can run
Beacon Catch with permitted media and enough observable behavior to compare.

**Depends on**: Nothing

**Requirements**: ORACLE-03

**Success Criteria** (what must be TRUE):

1. The decision record identifies the candidate, exact source pin and license
   review outcome, and the build prerequisites. Where a source pin or license
   cannot be established, the record names the specific refusal. It evaluates
   jzIntv first. A MAME fallback requires a permitted pre-existing executable
   and an authored-media route. The decision cites a bounded feasibility probe
   or a specific failed prerequisite beyond Phase 41's executable lookup. Any
   probe records the local elapsed time.
2. Before the probe runs, its protocol identifies the executable and model,
   the project-authored boot and cartridge media and their roles, the mapping
   and timing of the committed IVSS schedule, the named guest checkpoint and
   applicable tolerances. On a go, repeated bounded runs reach that checkpoint,
   demonstrate that the input was consumed and produced a guest response, and
   identify the semantic observations available for comparison.
3. A no-go names the candidate, the exact failed prerequisite, the evidence
   for the failure and what would reopen the route. With no permitted route,
   it triggers the Phase 45 deferral before planning begins.
4. The record confirms that any jzIntv source build used the reviewed revision
   in a task-owned temporary directory with existing system packages, and
   that attempted runs used only project-authored media. Before handoff,
   task-owned processes and connections are closed and the checkout, build,
   generated media, logs and captures are removed. Only permitted provenance
   and the minimum necessary scalar evidence are retained.

**Plans**: TBD

### Phase 45: Compare the Authored Objective

**Goal**: A maintainer can inspect where the two software implementations
agree, disagree or lack comparable observations for the authored objective.

**Depends on**: Phase 44

**Requirements**: ORACLE-04

**Entry gate**: Plan this phase only after a Phase 44 go. If Phase 44 closes
with a candidate-specific no-go, remove Phase 45 before planning and defer
ORACLE-04 with the observed reason and reversal condition.

**Success Criteria** (what must be TRUE):

1. The frozen protocol identifies the candidate version, executable and
   model, boot and cartridge media roles and mapping, deterministic input
   timing, common checkpoints and tolerances before the comparison runs.
2. Both runs reach the named guest-progress checkpoints within their
   bounds and show that the synchronized input is live. An early-stop
   stand-in fails the liveness guard. The same comparison judge also rejects
   a semantic stand-in that preserves earlier live checkpoints and changes
   the targeted result.
3. The local report provides machine-readable paired values and tolerances
   alongside disagreements and refusals for missing required observations.
   It keeps logical input, guest progress, raw video, raw audio and host
   presentation distinct, and compares raw outputs only where both sides
   expose comparable data. Agreement and disagreement are reported as
   exploratory software observations.
4. The handoff records the minimum authorized scalar evidence and protocol
   provenance. Task-owned processes, connections, captures and temporary
   materials are gone, and no reference source, binary or generated output
   enters Git, CI, the package or a release.

**Plans**: TBD

### Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 44. Prove a Permitted Reference Route | 0/TBD | Ready for discussion | — |
| 45. Compare the Authored Objective | 0/TBD | Conditional on Phase 44 go | — |
