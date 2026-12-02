# Milestone context: v0.9.0 “The Playability Feedback Loop”

**Frozen upstream artifact.** Written 2026-12-02 under `.planning/ops/MILESTONE-RITUAL.md`. The milestone-choice fan-out and separate five-point upstream scoping pass are recorded here and in `.planning/MILESTONE-DISCUSSION-LOG.md`; detailed outputs are under `.planning/research/v0.9.0-scoping-*.md`.

**Owner direction:** the open seed `.planning/seeds/SEED-261202-0ih-playability-feedback-loop.md` says to prioritize the gap between loading and playing, automate repeatable feedback early, use a small authored program and compare it with an independent emulator. The owner has already delegated routine milestone choices to researched recommendations (`.planning/AUTONOMY.md` §1–2). The seed is the trigger and scope input, not an instruction to broaden compatibility claims.

## 1. Why this milestone, and what it is

### Opening state

| Observation | Value | Source and limit |
|---|---|---|
| v0.8.0 complete | Published software v0.7.0 from tested commit `d519c27`; v0.8.0 is archived | `.planning/milestones/v0.8.0-MILESTONE-CLOSE.md`; this milestone opening does not rerun that gate |
| Repeat black frames | A local RetroArch report records black frames between graphics during normal-speed replay; a separate Astrosmash replay alternates graphics and flat fill | `.planning/ops/SMOKE-2026-12-02-retroarch.md` and seed. These are software-path observations; monitor timing is unmeasured |
| Current demo gap | `demo-lamp-tone-pass` proves input, guest progress, video, PSG writes and sampled audio, but has no moving object or objective | Source and scenario in the current tree |
| Existing seam | `ivs-run` supports bounded scheduled input, guest state, frame/pixel, PSG/audio assertions, tick/wall caps; `runner-process` is already a CTest under `c-tests` | `docs/runner.md`, `docs/formats/ivsl-v1.md`, and existing inventories |
| Claims | 29 total: 28 provisional, 1 established | Recomputed from `data/claims.json`; this milestone mints no claim |
| Gate registry | `steps=38`, `controls=420`, `faults=238`, `goldens=29`; `gates=173`, `lines=511` | Recomputed from `data/expected/` registries |
| Package boundary | 11 installed files and no listed binary | `data/expected/pkg-install-files.ids` and files registry; remains fixed |
| Test inventory | 2,585 IDs; 5,170 expected executions across dev and release presets | Recomputed from `data/expected/tests/*.ids` |
| Handoffs | 11 ledger rows | Recomputed from `data/expected/handoffs.ids`; H31-1 remains unperformed with `evidence: none` |
| Hosted CI | 153 recorded rows; last-five medians: build 37s, test 127s, gate 163s, total 185s, cpu 462s; no recorded total exceeds 300s | Recomputed from `.planning/ci-runs.tsv`; the last three totals are 176s, 170s and 185s |
| Existing requirement coverage | v0.8.0 archive has 5/5 requirements Complete | `.planning/milestones/v0.8.0-REQUIREMENTS.md` |

The last hosted release run is green on the artifact commit. No project tests or emulators were run for this milestone opening. The `.planning/ops/INDEX.md` description of a CI budget is stale relative to D-86 and will be corrected in the opening commit.

### Goal

Close one small part of the playability feedback loop: isolate a recurring black-frame symptom; create one bounded, original objective-driven program with input, guest progress, raw video and raw audio observations; and check agreed behavior against an independent emulator if a rights-clean, repeatable path can be established.

This scope does not promise a commercial-title fix, hardware accuracy, a frontend feature, or a compatibility claim. If an observation cannot be reproduced or a reference cannot run without restricted firmware, record that result and its reversal condition rather than widening the milestone.

## 2. Milestone-choice fan-out and auto-selection

Four decision lenses converged on the seed-matched slice. The full synthesis and alternatives are in `.planning/MILESTONE-DISCUSSION-LOG.md`.

| Lens | Finding |
|---|---|
| Product / integration | One original objective-driven program and a cheap repeatable check addresses the loading-to-playing gap. Defer commercial-title diagnosis and new host behavior. |
| Technical / architecture | First separate raw core output from host presentation; do not alter unknown STIC behavior just to make a replay look better. Follow a controlled reproducer to its smallest cause. |
| QA / evidence | Keep machine state, input, raw video, raw audio and host presentation separate. A positive case, liveness guard and must-fail stand-in are needed for each promised behavior. |
| Rights / security / operations | Use only project-authored sources and build outputs. IVSS can carry the input schedule. Keep emulator comparison local until version, rights, boot and timing are proven. |

**Auto-selected: v0.9.0 “The Playability Feedback Loop.”** It is the smallest scope that covers the open seed's three dependent decisions while producing observable evidence. The frontend input/savestate idea is parked behind a named consumer and user-impact evidence; broad commercial compatibility is gated by owner-held files and rights; D10 hardware qualification remains a hard stop.

## 3. Frozen upstream scoping pass

This is a separate pass from the milestone-choice fan-out. The five implementation-ready outputs are frozen in `research/v0.9.0-scoping-1-phase-decomposition.md` through `-5-guardrails-autonomy.md`.

### 3.1 Phase sequence

| Phase | Name | Required exit |
|---|---|---|
| 39 | Isolate the Black Frames | Bounded reproduction or precise non-reproduction; distinguish raw machine video from host presentation and identify the smallest supported cause. If a CP-1610 instruction-sequence defect reproduces, land its red vector in its own commit before the fix (W29). |
| 40 | Play One Objective | One original program has a title, controllable object, second moving object, a scored objective and sound. Bounded IVSS input reaches a guest-side state change; named checkpoints assert progress, input, raw pixels/video and digital audio separately, with must-fail controls and liveness guards. |
| 41 | Compare and Close the Loop | Run a pinned independent implementation against semantic checkpoints if a rights-clean, bounded, repeatable setup exists; otherwise record the candidate's specific no-go/unknown and reversal. Reconcile requirements and records without a new claim. |

All three phases are required; none is droppable. Phase 39 bounds later work. Phase 40 provides the canonical, project-authored oracle. Phase 41 tests independence and records the outcome even when the comparator is infeasible.

### 3.2 Gate and evidence

Use existing `runner-process`/`c-tests` inventories. Do not add a gate step or output golden. Any new control, fault, golden or step requires a named retirement under I18. Keep every predicate live: input consumption plus guest response; bounded progress; moving object state and pixel; nonblank marker in each observed frame; PSG record plus delivered samples. Each predicate has a must-fail stand-in through the same judge. Keep the captured frame window at or below the runner's 16-frame limit and use its existing watchdog.

The independent emulator check starts local and throwaway. Only promote it to a recurring CI lane after a pinned setup demonstrates distinct recurring value at a measured, useful cost. No hosted CPU budget or per-phase cost line is allowed; retain one row per hosted run and the single review above 300 seconds.

### 3.3 Rights, format and packaging

IVSS is the canonical committed input schedule. IVSL remains operator-produced and no `.ivsl` is committed. Give the authored program and scenario separate fixture manifests and recipes; keep generated cartridge/reference payloads and captures out of tracked paths and release assets. Use only project-authored bytes for any reference feasibility probe. No owner firmware, commercial images, derived captures, emulator code or emulator binaries enter the repository or CI.

MAME is the first feasibility candidate because its documented scripting APIs may support input and observation. Its ability to boot this fixture without restricted firmware and align scheduled input is **[UNK]**. jzIntv remains a candidate if a bounded deterministic stimulus/observation route is demonstrated. If no candidate is acceptable, record the specific limitation; do not make comparison a gate or a claim.

### 3.4 Verification

Phase 39 uses a task-owned local probe to localize frame publication versus host presentation. Phase 40 uses the existing real runner process and file-derived scenario expectations. Phase 41 freezes version, model, firmware role, cartridge mapping, input timing, observation points and tolerances before comparing. Missing observations and changed expectations must be rejected for their intended reason. Manual judgments remain ledger rows with `evidence: none`, never phase exits.

### 3.5 Autonomous downstream guardrails

For each phase, pin its start commit and recompute relevant counts from their source files; declare predicted deltas; assert unchanged invariants before and after. Do not revive the retired cost apparatus. The full plan checklist, definition of done and close reconciliation are in `.planning/research/v0.9.0-scoping-5-guardrails-autonomy.md` and `.planning/ops/GUARDRAILS-v0.9.md`.

## 4. Frozen delegated decisions

| Decision | Frozen choice | Reversal evidence |
|---|---|---|
| D-89 | Select v0.9.0 “The Playability Feedback Loop”: one black-frame isolation investigation, one original bounded objective fixture, and an independent comparison feasibility/reconciliation. No compatibility claim or hardware qualification is minted. Delegated under owner authorization 2026-11-09. | A controlled result showing the symptom is outside this machine/host path, or a material scope change that cannot be handled by a bounded finding; revise through a recorded scope amendment rather than widening silently. |
| D-90 | Required sequence is Phase 39 isolate, Phase 40 objective fixture, Phase 41 independent comparison and close. All are required; an infeasible comparator is a recorded phase outcome, not a reason to claim success or skip reconciliation. | Evidence before planning that an upstream phase is unnecessary or a phase boundary cannot produce its stated evidence; record a scoped amendment before affected work. |
| D-91 | IVSS scenario input lines are the sole committed logical schedule. IVSL remains operator-only; no IVSL policy change or duplicate schedule is made. | IVSS cannot encode a needed event and no build-only translation preserves its meaning; any amendment must explicitly replace the IVSL rule and include a must-fail control. |
| D-92 | MAME is the first bounded reference candidate; comparison is local and exploratory, not CI. Pin the candidate environment and semantic observations before use. If no rights-clean, repeatable comparator exists, record unresolved status and reversal evidence. | A bounded probe demonstrates another candidate is more reproducible or independent, or MAME requires restricted firmware/unstable host behavior for the fixture. Re-evaluate candidate selection before planning Phase 41. |

## 5. Risks and refusals

| Risk | Mitigation |
|---|---|
| The commercial black-frame report cannot be reproduced with the original fixture | Keep the result bounded; report which layer was observed and the smallest non-reproduction. Do not widen into a commercial-title patch. |
| The objective passes because the runner accepted input but the guest ignored it | Require event consumption and a guest-side state change; include a no-input/ignored-input stand-in. |
| A blank frame or frozen object hides behind a repeated digest | Assert marker pixels and object state at named frames; include blank/frozen stand-ins and exact frame-count liveness. |
| MAME cannot boot or accept scheduled input without restricted firmware | Record the candidate's bounded no-go and reversal. Do not vendor a dependency, put firmware in CI, or substitute an unsupported claim. |
| Host output is mistaken for machine output | Keep raw core observations separate from host capture; use semantic checkpoints and explicit tolerance. |

Refuse: a commercial compatibility claim; a forced fix when no cause reproduces; use of owner/private images or firmware as gate input; committed IVSL; MAME/jzIntv binaries, source, captures or firmware in the product/repository; a screenshot golden; a new gate step/control/golden without retirement; a CI emulator lane before proven value; new host/UI/input-mapping/savestate features; changes to the 11-file install surface; any cost budget; and D10/D11 work.

## 6. Current-milestone artifacts

- Requirements: `.planning/REQUIREMENTS.md` (`PLAY-01`, `PLAY-02`, `ORACLE-02`, `EV-12`).
- Rolling roadmap: `.planning/ROADMAP.md`.
- Guardrails: `.planning/ops/GUARDRAILS-v0.9.md`.
- Discussion: `.planning/MILESTONE-DISCUSSION-LOG.md`.
- Scoping evidence: `.planning/research/v0.9.0-scoping-*.md`.
- Current project state: `.planning/STATE.md` (updated with the installed GSD CLI).
