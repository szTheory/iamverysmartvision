# Durable knowledge index (the project's second brain)

Purpose: an agent landing cold in this repository must be able to find every
durable decision, rule and lesson in one hop, and must never re-litigate
something already settled. **If you are about to ask the owner a question, check
this index first.**

## Standing policy (read before doing anything)

| File | Holds |
|---|---|
| `AGENTS.md` | Project instructions: owner direction, workflow, engineering and evidence rules, the milestone ritual pointer |
| `.planning/AUTONOMY.md` | Owner delegation, the discuss fan-out protocol, the verification protocol (shift left), the CI-efficiency rule, **green-locally-before-push**, **branch-history hygiene before first push**, **process/container/resource cleanup (`ivs-<purpose>`)**, the release/CD flow, the hygiene check, the milestone ritual, local CI replay (`act`, `tools/gate-linux.sh`) |
| `.planning/ops/MILESTONE-RITUAL.md` | The six-step ritual every new milestone runs: refresh rolling roadmap → inspect → fan out → upstream scoping pass → freeze and run → one command; plus the mandatory clean-state close |
| [Playfield visual guardrails](GUARDRAILS-v0.12-visual.md) | Archived v0.12.0 evidence, rights, consumer checks, and conditional-repair gates. |
| [v0.17.0 execution guardrails](GUARDRAILS-v0.17.md) | **Closed 2026-12-08.** Beacon Catch module-integration boundary, safe v0.16 prerequisite, frame-schedule feasibility gate, callback-content oracle and live controls, project-fixture rights, build-only packaging, and close conditions. |
| [v0.20.0 execution guardrails](GUARDRAILS-v0.20.md) | **Active 2026-12-10.** Host-layer-only boundary, rights-row-before-read, ES-DE/RetroArch authored fragments and installer, firmware/analog/descriptor/aspect pins, fail-closed release provenance, owner handoffs and the droppable Deck-controls phase. |
| [Phase 56 feasibility no-go](../phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-NO-GO.md) | PLAY-04 is deferred after the frozen positive missed its slot-1 catcher-top XRGB marker; Phase 56 is de-scoped, controls are unrun, and re-entry requires a corrected source-derived public witness. |
| [v0.16.0 execution guardrails](GUARDRAILS-v0.16.md) | Archived no-content synthetic demo boundary, test-only entry gate, project-fixture rights, no-filesystem rule, liveness and negative controls, preserved ordinary-content contract, and build-only packaging. |
| [v0.14.0 execution guardrails](GUARDRAILS-v0.14.md) | Archived MAME 0.289 source/rights preflight, authored Beacon Catch boundary, Phase 53/54 activation, guest-evidence controls, cleanup, and preserved P2/D10/D11/VIS/controller gates. |
| [v0.15.0 execution guardrails](GUARDRAILS-v0.15.md) | Archived project-owned diagnostic coverage audit, Phase 54/conditional 55 activation, source-derived oracle and live-falsifier requirements, IVSC/IVSS boundary, optional owner smoke, rights and cleanup. |
| [v0.13.0 execution guardrails](GUARDRAILS-v0.13.md) | Archived visual-witness gate, phase activation, owner-feedback boundary, rights and closeout rules. |
| `.planning/ops/GUARDRAILS-v0.12.md` | Preserved guardrails for the displaced MAME proposal. |
| `.planning/ops/GUARDRAILS-v0.11.md` | Superseded by v0.12.0; carries prior evidence, rights, fixture, live-falsifier and D-86 rules by citation, with its candidate decision retained as history. |
| `.planning/ops/GUARDRAILS-v0.10.md` | **v0.10.0 close record.** Carries v0.9 rows by citation and adds W36 (source-archive fixture permission is joined and live) and W37 (dynamic MOB work must prove a distinct collision-to-progress gap). Includes the conditional Phase 43 drop rule, phase bounds and opening invariant counts. |
| `.planning/ops/GUARDRAILS-v0.9.md` | **Superseded 2026-12-03, kept as recorded.** Carries v0.8 rows by citation and added W33 (playability predicates need independent observations and a live falsifier), W34 (black-frame work stays within its reproduced boundary), W35 (pin independent comparisons before interpretation), and A19 (tracked source/IVSS schedule; generated images stay build-only). Its opening counts and phase acceptance applied to Phases 39–41 only. |
| `.planning/ops/GUARDRAILS-v0.8.md` | **Superseded 2026-12-02, kept as recorded.** Carries W1–W32, I12–I18, C8–C10, R9–R19 and A12–A18; D-86 retired the hosted budget, checkpoint and per-phase cost apparatus, leaving one row per hosted run and one review above 300 seconds. |
| `.planning/ops/GUARDRAILS-v0.7.md` | **Superseded 2026-12-02, kept as recorded.** Its rows carry forward and bind where `GUARDRAILS-v0.8` cites them.
| `.planning/ops/GUARDRAILS-v0.6.md` | **Superseded 2026-11-30, kept as recorded.** Its rows carry forward and bind where `GUARDRAILS-v0.7` cites them.  The v0.5 rows W1–W13, W15–W17, I1–I11, R1–R8 and A1–A6 carried forward by citation; W14 superseded by W14′ (a claim line carries its condition); the new W18 (a retarget reads a ledger row, not a search), W19 (a prediction precedes its measurement and the falsifier is a count legal in both directions), W20 (the variant profile lives in a scratch root; liveness is measured, not accepted), W21 (a directory reader stats before it opens), W22 (every rule row states `gate`, `review` or `none` with a pointer), W23 (a blank is a refusal, never agreement); I12–I14, C5–C7, R9–R16 and the five atomic commit shapes A7–A11; the retarget checklist, the tier ceilings, a measurement milestone's definition of done, the discuss/verify boilerplate, the opening acts, the close-state checklist and the clean-state order |
| `.planning/ops/GUARDRAILS-v0.5.md` | **Superseded 2026-11-28, kept as recorded.** Its W1–W13, W15–W17, I1–I11, R1–R8 and A1–A6 rows carry forward and bind where `GUARDRAILS-v0.6` cites them; W14 is superseded by W14′; its v0.5 milestone rules are archived with the milestone |
| `.planning/ops/GUARDRAILS-v0.4.md` | **Superseded 2026-11-27, kept as recorded.** Its W1–W10 rows carry forward and bind where `GUARDRAILS-v0.5` cites them; W1's last two clauses are superseded for the display-path fields only by W1′ (D-60) |
| `.planning/ops/GUARDRAILS-v0.3.md` | **Superseded 2026-11-26, kept as recorded.** Its V1–V10 rows carry forward and still bind where `GUARDRAILS-v0.4` cites them; V11 is spent (the ten D-09-06 mechanisms closed at the v0.3.0 close) |
| `.planning/ops/GUARDRAILS-v0.2.md` | **Superseded 2026-11-26, kept as recorded.** Its R-rows are cited by `GUARDRAILS-v0.3` V5/V7 and still bind where cited |
| `.planning/ops/EXEC-RULES.md` | What an executor may and may not do (no `gh`, no tags, never stage orchestrator state) |
| `.planning/ops/RELEASE-OPS.md` | The release step order and the checks P1–P8, and (item i) **the release version is derived from the last published one, never from the milestone label** (D-80) |
| `.planning/ops/PLAN-LESSONS.md` | Numbered planning lessons 1–32; cite them by number in plans |
| `.planning/ops/verify-push.sh` | Helper for the verification-push shape |

## Project state (the current truth)

| File | Holds |
|---|---|
| `.planning/PROJECT.md` | What this is, Core Value, requirements by state, constraints, the Decision Register (owner decisions, delegated decisions, recommendations, open questions) |
| `.planning/REQUIREMENTS.md` | **Active v0.20.0 set:** ESDE-01..03, DESC-01..04, REL-01..04, DECK-01..02 (DECK droppable). The v0.19.0 set is archived at `milestones/v0.19.0-REQUIREMENTS.md`; VIS-02/VIS-03, independent comparison, broader controller work, and release remain separately gated. |
| `.planning/milestones/v0.20.0-UPSTREAM-SCOPE.md` | Frozen five-point upstream contract for v0.20.0: four phases (64–67) plus a close checkpoint, gate cost, rights/packaging, verification and reversal triggers. |
| `.planning/milestones/v0.17.0-CONTEXT.md`, `v0.17.0-DISCUSSION-LOG.md`, and `v0.17.0-UPSTREAM-SCOPE.md` | Frozen module-driven Beacon Catch objective choice and upstream scoping pass; exact phase boundary, gate, evidence, rights, packaging, and downstream rules. Closed 2026-12-08. |
| `.planning/milestones/v0.17.0-MILESTONE-AUDIT.md`, `v0.17.0-ACCEPTED-DEBT.md`, and `v0.17.0-MILESTONE-CLOSE.md` | v0.17.0 close records: 1/1 requirement and 1/1 in-scope phase verified, 6/6 integration links and 1/1 flow complete, no critical gaps; accepted debt for the disposable gate, wrapper defect, citation imprecision, draft validation and the release gates; `verified_closeout` with 5 carried-forward suppressions. |
| `.planning/milestones/v0.16.0-CONTEXT.md`, `v0.16.0-DISCUSSION-LOG.md`, and `v0.16.0-UPSTREAM-SCOPE.md` | Frozen no-content demo choice and five-point upstream scoping pass; exact phase boundary, entry gate, evidence, rights, packaging, and downstream rules. |
| `.planning/milestones/v0.14.0-CONTEXT.md` | Frozen v0.14.0 MAME Playability Reference choice, opening evidence, Phase 53/54 contracts, rights and verification boundaries. |
| `.planning/milestones/v0.14.0-DISCUSSION-LOG.md` | Four-lens choice synthesis, split recommendation and auto-selection rationale for v0.14.0. |
| `.planning/milestones/v0.12.0-REQUIREMENTS.md` | Closed v0.12.0 traceability: VIS-01 complete as an evidence-gap result; VIS-02 and VIS-03 deferred under their activation conditions. |
| `.planning/ROADMAP.md` | The rolling roadmap: near / mid / long horizons, plus the archived milestone detail |
| `.planning/STATE.md` | Frontmatter state, current position, releases, accumulated context |
| `.planning/MILESTONES.md` | What shipped, per milestone, with the key accomplishments |
| `.planning/RETROSPECTIVE.md` | What worked, what was inefficient, patterns, key lessons, cross-milestone trends, and **"Carried Into the Next Milestone"** |
| `.planning/CI-EFFICIENCY.md` | Append-only hosted-run log and the current D-86 rule: keep one row per hosted run; review a run once if `total_s` exceeds 300 seconds. No budget, checkpoint or per-phase cost line. |
| `.agents/skills/ops-hygiene/SKILL.md` | **The discoverable entry point for subagents.** Local-first before any push (`gate.sh` under both shells, `hygiene.sh`, `gate-linux.sh`, `act` for workflow shape), cheap consistency checks before long suites, the post-run CI efficiency review, `ivs-<purpose>` container naming and removal, and the process/temp-tree cleanup checklist. Adds no rule of its own: it points at `AUTONOMY.md` section 4 and section 9 |
| `.planning/ci-runs.tsv` | The machine-readable hosted rows the cost rule is computed from |
| `.planning/ops/SMOKE-2026-12-02-retroarch.md` | **The evidence v0.8.0 starts from.** A real RetroArch loading the module (what held), three commercial cartridges drawing nothing (what did not), and the diagnostic spike that localized the fault to one control transfer at `$1F78-$1F7C` with the registers on record |
| [Playability feedback seed](../seeds/SEED-261202-0ih-playability-feedback-loop.md) | Standing owner direction. Beacon Catch and the moving-object regression exist; MAME feasibility is a later roadmap candidate. |
| [BurgerTime graphics fidelity](../seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md) | Owner report and local frontend observation of missing ladders/platforms, separate report of transition flicker, and owner priority for visual repairs. |
| [Controller defaults](../seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) | Owner-confirmed vertical D-pad movement, unresolved player selection, and the verified remap format. Reopen game profiles once gameplay visuals are materially better. |
| `.planning/milestones/<version>-*/` | Archived phases, requirements, roadmap, context and close record for a closed milestone |
| [v0.15.0 milestone context](../milestones/v0.15.0-CONTEXT.md) and [choice log](../milestones/v0.15.0-DISCUSSION-LOG.md) | Closed v0.15.0 diagnostic-audit scope, exact blockers, opening evidence, phase sequence, and auto-selected recommendation. |
| `.planning/research/v0.15.0-choice-*.md` and `v0.15.0-scoping-*.md` | Four choice lenses and five distinct upstream scoping decisions for the closed v0.15.0 milestone. |
| `.planning/research/v0.15.0-coverage-to-oracle-audit.md` | Bounded audit of candidate test gaps, existing fixture coverage, and why Phase 54 must perform the systematic pass. |
| [Playfield Visual Fidelity scope](../milestones/v0.12.0-visual-CONTEXT.md) | Closed v0.12.0 upstream scope, with the [choice synthesis](../milestones/v0.12.0-visual-DISCUSSION-LOG.md). |
| [Displaced MAME proposal](../milestones/v0.12.0-CONTEXT.md) | Historical v0.12.0 proposal, source/license boundaries and deferred reversal rules. Its discussion and five scoping records retain their original paths. |
| `.planning/milestones/v0.11.0-CONTEXT.md` | Archived v0.11.0 upstream choice, opening counts, phase shape, delegated decisions, rights boundaries, and no-go/reversal rules. |
| `.planning/milestones/v0.11.0-DISCUSSION-LOG.md` | Four-lens milestone-choice synthesis, primary-source observations, alternatives and adversarial pass. |
| `.planning/milestones/v0.11.0-scoping-*.md` | The five frozen v0.11.0 upstream scoping outputs: phase decomposition, gate/evidence, rights/format, verification, and guardrails/autonomy. |
| `.planning/milestones/v0.10.0-CONTEXT.md` | Frozen upstream artifact for the closed milestone: phase shape, decisions, verification, opening counts, risks and refusals. |
| `.planning/milestones/v0.10.0-DISCUSSION-LOG.md` | v0.10.0 milestone-choice fan-out, alternatives, adversarial lens findings and auto-selected recommendation. |
| `.planning/milestones/v0.10.0-scoping-*.md` | The five frozen v0.10.0 upstream scoping outputs (phase decomposition, gate cost, rights/format/packaging, verification, guardrails/autonomy). |
| `.planning/milestones/v0.16.0-MILESTONE-CLOSE.md` | Latest GSD close, Phase 55 evidence, incremental P2 findings, and the release decision; public integration remains pending the sanitized branch check. |
| `.planning/milestones/v0.17.0-CONTEXT.md`, `v0.17.0-DISCUSSION-LOG.md`, and `v0.17.0-UPSTREAM-SCOPE.md` | Current milestone decision, phase boundary, operational prerequisite, verification contract, rights/format policy, and downstream guardrails. |
| `.planning/research/v0.17.0-choice-*.md` and `v0.17.0-scoping-*.md` | Full four-lens milestone-choice fan-out and separate five-point upstream scoping evidence for v0.17.0. |
| `.planning/milestones/v0.16.0-ACCEPTED-DEBT.md` | v0.16.0 P2 history findings, focused-runner latency, and carried D10/D11, rights and package gates. |
| `.planning/milestones/v0.15.0-MILESTONE-CLOSE.md` | v0.15.0 close record, including the bounded diagnostic no-go, reconciled debt, and `READY, NOT PUBLISHED: blocked by P2` release decision. |
| `.planning/milestones/v0.12.0-MILESTONE-CLOSE.md` | v0.12.0 close record and its `NOT READY, NOT PUBLISHED` software-release decision. |
| `.planning/milestones/v0.12.0-ACCEPTED-DEBT.md` | VIS-02/VIS-03 activation gates, unverified BurgerTime/GUI observations, and preserved ORACLE-04/05 reversal conditions. |
| `.planning/milestones/v0.13.0-CONTEXT.md` and `v0.13.0-DISCUSSION-LOG.md` | Frozen milestone goal, opening evidence, auto-selected scope, phase shape, and decision rationale. |
| `.planning/research/v0.13.0-scoping-*.md` | Five frozen upstream notes: phase decomposition, gate/evidence, rights/format, verification, and downstream guardrails. |
| `data/claims.json` | The claim ledger: every claim with its profile, evidence tier, artifact and standing |
| `data/discrepancies.json` | Conflicts and pinned defaults with their resolvers |
| `data/expected/important-gates.ids` | The registry that ties each requirement to a mechanism that cannot pass vacuously |
| `data/expected/handoffs.ids` | Items only a human can judge (D10, D11, H7-1/H7-2 look and listen) — never evidence, never citable by a claim |

## Rules of the second brain

1. **Write it once, then cite it.** A rule that exists in two places will drift;
   put it in one file and reference it by path and section.
2. **Label the claim.** `[OBS]` observed in the repo, `[INF]` inference,
   `[REC]` recommendation, `[UNK]` unknown. Owner decisions, delegated
   decisions, recommendations and open questions stay in separate tables in
   `PROJECT.md` so a recommendation is never mistaken for a decision.
3. **Recompute figures, never quote them.** Cost medians, counts and coverage
   are derivable from committed files. A quoted figure that disagrees with the
   file is a defect; record the correction where the stale figure lives.
4. **Archives are append-only.** A correction to a frozen oracle or an archived
   record is an appended note with its own commit, never an edit of the frozen
   line.
5. **Close the loop.** A lesson becomes a check, a control, a guardrail row or a
   ledger entry — otherwise it will recur. "We learned X" with no mechanism is
   not a lesson, it is a note.
