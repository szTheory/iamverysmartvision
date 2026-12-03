# Milestone discussion log — v0.9.0

**Date:** 2026-12-02 · **Decision:** choose the next milestone under delegated autonomy. This record preserves the fan-out, alternatives and auto-selection required by `.planning/AUTONOMY.md` §2 and `.planning/ops/MILESTONE-RITUAL.md` §3.

## Candidates considered

| Candidate | Why it was plausible | Disposition |
|---|---|---|
| A second frontend adapter, physical-pad mapping and savestate restart work | Prior RetroArch smoke observations exposed host questions | Defer: no new named consumer/user need; physical checks remain human-only and the seed's strongest gap is guest playability. |
| Broad commercial-title black-screen/flicker/audio fixes | Several private/local title observations exist | Defer broad work: separate symptoms may have separate causes, private images cannot be the gate oracle, and no cause should be patched without a controlled reproducer. Take one recurring black-frame symptom only. |
| D10 hardware measurement kit | Would resolve longstanding physical questions | Defer: D10 is an owner/hardware hard stop and no physical commitment exists. Keep hardware claims outside this milestone. |
| One authored objective, one bounded black-frame investigation and a reference feasibility check | Matches the open playability seed and can use existing source/runner seams | **Select**: all four decision lenses converged; it creates repeatable evidence while keeping unknowns and rights limits explicit. |

## Milestone-choice fan-out

| Lens | Recommendation and adversarial check |
|---|---|
| Product / integration | Build one small project-authored playable objective and keep the feedback loop short. A synthetic fixture does not solve commercial compatibility or frontend UX; keep those outside the claim. |
| Technical / architecture | Separate raw core output from host presentation before fixing anything. If raw frames are continuous but the host goes black, redirect to the host seam; do not alter unresolved STIC rules to make the symptom disappear. |
| QA / evidence | Keep input, guest progress, raw video, raw audio and host presentation independent. Every new predicate needs positive evidence, a liveness guard, and a must-fail stand-in. |
| Rights / security / DevOps | Use project-authored source and IVSS schedules; avoid private bytes and captures. Keep reference comparison local unless its setup is rights-clean, pinned and repeatable. |

**Auto-selection:** v0.9.0 “The Playability Feedback Loop.” More candidate research would not change this ranking: the open seed already names the first slice and the main constraints (synthetic fixture, independent comparison, cheap check, manual-only judgments) are resolved by existing policy and the scoping fan-out.

## Separate five-point upstream scoping fan-out

| Point | Frozen answer | Artifact |
|---|---|---|
| Phase decomposition | 39 Isolate the Black Frames → 40 Play One Objective → 41 Compare and Close the Loop; all required | `research/v0.9.0-scoping-1-phase-decomposition.md` |
| Gate cost/evidence | Use existing `runner-process`/`c-tests`; no new gate step or golden; recompute counts; local reference first | `research/v0.9.0-scoping-2-gate-cost.md` |
| Rights/format/packaging | IVSS is the canonical schedule; IVSL remains operator-only; generated artifacts stay build-only; no restricted firmware/emulator binaries | `research/v0.9.0-scoping-3-rights-format-packaging.md` |
| Verification | Separate machine observations; exact liveness/must-fail pairs; MAME feasibility stays local | `research/v0.9.0-scoping-4-verification.md` |
| Guardrails/autonomy | Recompute and assert invariants; preserve D10/D11 hard stops; correct the stale CI budget description; use §7 close checklist | `research/v0.9.0-scoping-5-guardrails-autonomy.md` |
