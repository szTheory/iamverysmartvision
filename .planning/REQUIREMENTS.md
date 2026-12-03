# Requirements: iamverysmartvision

**Milestone:** v0.9.0 The Playability Feedback Loop
**Defined:** 2026-12-02
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified “it runs Intellivision games” label.
**Scope:** `.planning/milestones/v0.9.0-CONTEXT.md`; **guardrails:** `.planning/ops/GUARDRAILS-v0.9.md`.

The v0.8.0 set is archived at `.planning/milestones/v0.8.0-REQUIREMENTS.md` (5/5 Complete). Earlier milestone sets are archived under `.planning/milestones/`.

## Active requirements

### Black-frame investigation

- [x] **PLAY-01** — **A recurring black-frame symptom is localized without confusing machine output with host presentation.** Use a bounded, project-authored probe to identify whether the failure is present in raw core video, guest progress, or only in host presentation. If the symptom cannot be reproduced in isolation, record the tested path, evidence and the next discriminating observation instead of widening the fix. If a CP-1610 instruction-sequence defect is reproduced, commit a failing vector by itself before the fix under W29. No owner image or commercial cartridge is a gate input.
  *Exit evidence:* a reproducible smallest cause plus its pre-fix failure, or a bounded non-reproduction finding with the observed raw/host boundary and reversal evidence.

### Authored objective

- [x] **PLAY-02** — **A project-authored program reaches one input-driven objective with bounded guest progress, video and sound.** Build the small original program from committed source and recipe. It must show a title, a controllable object, another moving object, a scored action/objective and sound. A committed `.ivss` scenario supplies bounded logical input. At named checkpoints, assert that the guest received the input and changed state, the objective progressed, the object moved and remained visible in raw frames, and digital audio was emitted. Each predicate has a positive-observation/liveness guard and a must-fail stand-in through the same assertion path. Keep the captured frame count within the runner's 16-frame bound and use the existing `runner-process` test path.
  *Exit evidence:* the scenario reaches its declared objective within its tick/wall bounds; state, consumed input, raw pixels/video, PSG records and raw audio are reported separately; each claimed failure mode rejects its stand-in.

### Independent comparison and close

- [x] **ORACLE-02** — **An independent emulator comparison is either made reproducible or its infeasibility is recorded precisely.** First test MAME as a local candidate, then consider another candidate only on evidence. Before comparison, freeze emulator/version, model, firmware role, cartridge mapping, input timing, semantic observation points and tolerances. Use only project-authored fixture bytes; keep captures and emulator-specific payloads outside tracked/release paths. If a candidate cannot run the fixture with a rights-clean, bounded, repeatable setup, record the failed boundary and reversal condition. Comparison agreement is independent evidence, not proof of physical hardware behavior or a new claim.
  *Exit evidence:* `41-REFERENCE.md` records that MAME and jzIntv executables were unavailable on this machine's `PATH`, no comparison ran, the unresolved boot/input/observation questions, and the reversal condition for a pre-existing pinned candidate. This is a candidate-specific no-go, not a universal infeasibility claim.

- [x] **EV-12** — **The milestone closes with recomputed traceability and reconciled evidence.** Complete requirements from phase-produced evidence, keep the claim ledger unchanged unless a separately authorized evidence tier applies (none is in this scope), disposition every handoff accurately, preserve the invariant package surface, and meet the clean-state conditions in `.planning/ops/MILESTONE-RITUAL.md` §7. No hosted CPU budget or phase cost line is introduced.
  *Exit evidence:* traceability rows agree with phase summaries; current state and archived roadmap are reconciled; the release decision is one recomputed line. The close record documents the green main baseline and its push row, publication, CI review, repository hygiene and one newly acknowledged dormant seed.

## Traceability

| Requirement | Phase | Status | Evidence |
|---|---:|---|---|
| PLAY-01 | 39 | Complete | 39-01-SUMMARY.md records bounded non-reproduction across guest progress, raw slots, and adapter callback, plus the same-occurrence frontend observation needed to reverse the finding |
| PLAY-02 | 40 | Complete | `40-02-SUMMARY.md` records the project-authored IVSS runner case reaching its objective and asserting input, guest state, moving object, raw video and digital audio with live negative controls |
| ORACLE-02 | 41 | Complete | [.planning/phases/41-compare-and-close-the-loop/41-REFERENCE.md](phases/41-compare-and-close-the-loop/41-REFERENCE.md) records the MAME-specific local no-go, jzIntv not evaluated, no comparison run, unresolved runtime boundaries and the reversal condition |
| EV-12 | 41 | Complete | [v0.9.0 milestone close](milestones/v0.9.0-MILESTONE-CLOSE.md) reconciles the green main baseline, archived records, requirements, release decision and clean-state conditions |

## Out of scope for v0.9.0

| Refused | Why |
|---|---|
| Any commercial-title compatibility claim, percentage or hardware-accuracy claim | D10/D11 remain hard stops; this milestone's original fixture and independent candidate cannot qualify those claims |
| Broad title-by-title black screen, flicker, audio or keyboard investigations | Symptoms may have distinct causes; only one recurring black-frame path is in scope |
| Owner/private EXEC/GROM, commercial image, screenshot, recording or derived capture in Git or CI | R3, D11 and current fixture rights policy |
| Committed `.ivsl`, a duplicate schedule, an operator-format importer, or new game-image reader | IVSS already expresses scheduled input; IVSL remains operator-produced; R19 |
| MAME/jzIntv code or binaries, emulator captures as golden, private firmware in CI | Rights, packaging and observation-boundary rules |
| A new CI step, golden, fault or control without a named retirement | I18 and GUARDRAILS-v0.9 |
| A scheduled/PR emulator lane before a pinned, recurring, rights-clean value is demonstrated | AUTONOMY §3; local throwaway check first |
| Frontend UX/input remapping, savestate restart, a second adapter, installed host, or package surface change | No named consumer/need; outside the selected guest-playability slice |
| Physical measurement or owner-local use of real EXEC/GROM as acceptance | D10 and D11 remain unperformed and are not milestone exit criteria |
