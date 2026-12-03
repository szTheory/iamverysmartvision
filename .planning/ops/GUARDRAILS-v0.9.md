# Guardrails v0.9.0 — The Playability Feedback Loop

**Status:** current, 2026-12-02. Supersedes `GUARDRAILS-v0.8.md` as the current milestone set; its rows carry forward by citation.
**Scope:** Phases 39–41 and every agent working on v0.9.0.
**Companion:** `.planning/milestones/v0.9.0-CONTEXT.md`; requirements in `.planning/REQUIREMENTS.md`.

Do not re-ask an owner question already answered by `.planning/AUTONOMY.md`, this file, or `.planning/ops/INDEX.md`. Recompute every figure from its source file. Milestone-choice decisions are delegated under the owner authorization in AUTONOMY §1.

## 1. Carried and new rules

### 1.1 Carried forward by citation

| Rows | Source | Application |
|---|---|---|
| W1–W32, I12–I18, C8–C10, R9–R19, A12–A18 | `.planning/ops/GUARDRAILS-v0.8.md` and its cited predecessors | Bind in full. In particular: W29 red vector before a localized CPU fix; W30 synthetic gate oracle/no operator image input; W31 measured guest state; W32 before/after invariant assertions; I18 named retirement for new step/fault/golden/control; C10 retired by D-86; R19 rights-first/build-only/non-member format policy. |
| W27 and handoff rules | `.planning/ops/GUARDRAILS-v0.7.md` §1 and AUTONOMY §3 | GUI-dependent or subjective evidence is a ledger row with `evidence: none`; it is not a phase exit. Mark unperformed work `not-performed`. |
| R3 and fixture policy | `.planning/PROJECT.md`, `docs/fixture-manifest.md` | Rights-cleared source and explicit allowed use before content enters CI or release. Private and commercial material stays out of tracked paths. |
| AUTONOMY §2–4 and MILESTONE-RITUAL §5–7 | `.planning/AUTONOMY.md`, `.planning/ops/MILESTONE-RITUAL.md` | Fan out material decisions, shift verification left, inspect every hosted run, and close in the required reconciled state. |

### 1.2 New rules for v0.9.0

**W33 — a playability predicate requires independent observations and a live falsifier.**
*Rule:* scheduled input consumption is not guest response; absence of a fault is not progress; a repeated digest is not accuracy. Every claimed predicate reports its guest-side state and relevant input/video/audio observation separately. It has a positive-observation guard and a must-fail stand-in exercised through the same judge.
*Discharge:* **existing `runner-process` gate path** — the scenario report has named, nonempty expected observations, and each frozen stand-in fails for its intended predicate.
*Reversal:* a future project-owned judge proves the exact predicate is independently covered by an existing live mechanism; retire this row only in a same-commit evidence update.

**W34 — an intermittent black-frame investigation does not widen beyond its reproduced boundary.**
*Rule:* record whether the black frame exists in raw machine output or only after host presentation, along with guest/frame progress. If it cannot be reproduced by a bounded project-authored case, record the tested boundary and next discriminating observation; do not claim a fix or patch a broader title path. If the defect is a CP-1610 instruction sequence, W29 applies unchanged.
*Discharge:* **review and existing runner/vector evidence** — the finding names the smallest reproducer, layer and reversal, or explicitly records bounded non-reproduction.
*Reversal:* a controlled, repeatable reproducer supplies new evidence for a narrower fix.

**W35 — an independent emulator comparison is pinned before it is interpreted.**
*Rule:* before a reference run, record the implementation/version, model, firmware role, cartridge mapping, logical input timing, observation points and tolerances. Compare semantic observations; host-rendered output is not the project's raw machine plane. Missing observations or a changed expected value must be rejected by the comparison judge. Agreement is not hardware qualification.
*Discharge:* **review/local report** — a versioned comparison record or a candidate-specific no-go with its exact failed boundary and reversal condition.
*Reversal:* a candidate or test seam changes enough to require a newly pinned protocol.

**A19 — the project-authored source and IVSS scenario are the tracked fixture; generated emulator images are build-only.** The scenario is the sole logical-input schedule; no duplicate committed IVSL is created. Separate fixture manifests identify source, recipe and allowed use. Revisit only if IVSS cannot represent or translate a required event without losing its meaning, and record the policy amendment before adding a format.

### 1.3 Invariants and opening counts

The opening counts are `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `prefix-files=11`, and `binaries-listed=0`. They must remain unchanged across each phase under I18/W32 unless a named retirement is committed at the same boundary. The opening registries also read `gates=173`, `lines=511`, `tests=2585` IDs (5,170 expected across dev/release), and `claims=29` (`provisional=28`, `established=1`). Recompute from files at every phase boundary; these latter counts are not assumed invariants.

## 2. Phase plan and exit block

Each phase plan pins its start commit and states relevant starting counts, predicted deltas and arithmetic. Each summary includes actual before/after counts and file-derived results. No cost budget, checkpoint word or per-phase cost line is permitted (D-86).

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=<n> lines=<n> claims=<n> provisional=<n> established=<n> handoffs=<n>
tests-expected=<n> tests-executed=<n> tests-skipped=<n> tests-missing=0
invariants-before=<values> invariants-after=<values> invariants-unchanged=yes|<named retirement>
black-frame=<reproduced layer/cause | bounded non-reproduction finding | not-this-phase>
objective=<scenario result | not-this-phase>
reference=<pinned comparison result | candidate-specific no-go | not-this-phase>
operator-only observations=<performed | not-performed: reason | none this phase>
```

Never quote a result from another summary. `operator-only observations` must not turn owner-held images, physical testing, subjective sound, or GUI use into an automated acceptance requirement.

## 3. Phase-specific acceptance bounds

| Phase | Bound |
|---|---|
| 39 — Isolate the Black Frames | Use a task-owned bounded probe and project-authored stand-in. Separate guest progress, frame index, display state, raw pixels and host output. If a CPU sequence is implicated, land the red vector by itself before the fix. Remove temporary traces/captures afterward. |
| 40 — Play One Objective | Use existing `runner-process`/`c-tests`; no new gate step. Bound tick and wall time and capture no more than the runner's 16-frame limit. Require input consumption **and** guest state change, objective progress, moving-object state plus pixels, and PSG activity plus delivered raw samples. Exercise ignored-input, frozen-progress/object, blank-frame and missing-audio stand-ins through the same assertion path. |
| 41 — Compare and Close the Loop | Local, throwaway reference work only. Freeze the comparison protocol before its first run. Use project-authored bytes and a rights-clean setup; do not vendor/install/ship emulator code or firmware. If infeasible, print the precise failed requirement and reversal; no CI lane or claim follows. |

## 4. Refusals

| Refusal | Reason |
|---|---|
| Owner/private EXEC/GROM, commercial ROMs, screenshots, recordings or derived captures in Git, gate inputs, CI or claims | R3, D11, W30 |
| Committed IVSL or duplicate event schedule | D-91 and A19; IVSS is canonical and IVSL remains operator-produced |
| MAME/jzIntv binaries or source, third-party firmware, screenshots as golden, emulator dependency or emulator CI lane | Rights, packaging and unproven recurring value |
| A new gate step/fault/golden/control without a named retirement | I18 |
| A playability pass based on input consumption alone, no fault alone or repeat hashes alone | W33 |
| A widened fix without a reproducer, or a hardware conclusion from a software/reference run | W34/W35; D10/D11 remain hard stops |
| New host UI, remapping, savestate restart, second adapter, installed host, or prefix change | Outside selected guest-playability slice |
| Any cost budget/checkpoint apparatus | D-86; only the hosted row and single 300-second review survive |

## 5. Close order

Follow `.planning/ops/MILESTONE-RITUAL.md` §7. Keep `main` green at the merge commit with the push run recorded; one clean worktree and no stashes or stray branches; PRs/issues dispositioned; read back active rulesets or record a reason they were not applied; reconcile requirements, STATE, archived roadmap/context, CI rows, retrospective, accepted debt and every handoff; correct stale facts; and record one recomputed release-decision line. Release version derives from the last published software version, not v0.9.0.
