---
phase: 41-compare-and-close-the-loop
plan: "01"
subsystem: evidence
tags: [reference, requirements, milestone-close]
requires:
  - phase: 40-play-one-objective
    provides: Project-authored Beacon Catch source and IVSS objective scenario
provides:
  - Candidate-specific MAME no-go record with reversal conditions
  - Reconciled phase inventories and milestone-close handoff
affects: [v0.9.0-milestone-close]
plan_head_before: 31202be084b9e8d2e40d82a18d4d62c33c3567c5
plan_head_after: 7090a72de555728f3b8086d51a07b0532481f8ce
commits: 2
actuals:
  tokens: 4076
  tasks: 2
  commits: 2
tech-stack:
  added: []
  patterns:
    - Keep candidate availability observations separate from runtime and semantic comparison evidence
key-files:
  created:
    - .planning/phases/41-compare-and-close-the-loop/41-01-SUMMARY.md
  modified:
    - .planning/REQUIREMENTS.md
    - .planning/phases/41-compare-and-close-the-loop/41-REFERENCE.md
    - .planning/phases/41-compare-and-close-the-loop/41-CONTEXT.md
    - .planning/phases/41-compare-and-close-the-loop/41-DISCUSSION-LOG.md
    - .planning/phases/41-compare-and-close-the-loop/41-RESEARCH.md
    - data/expected/important-gates-excluded.ids
key-decisions:
  - "Complete ORACLE-02 from the candidate-specific no-go record; keep the independent comparison unresolved."
  - "Keep EV-12 Active until milestone-close evidence is reconciled."
requirements-completed: [ORACLE-02]
requirements-pending: [EV-12]
duration: 16min
completed: 2026-12-02
status: complete
---

# Phase 41 Plan 01: Compare and Close the Loop Summary

**The local MAME feasibility check produced a candidate-specific no-go; this phase reconciles its evidence while leaving the independent comparison and milestone close unresolved.**

## Accomplishments

- Recorded the 2026-12-02 MAME-first availability check in [41-REFERENCE.md](41-REFERENCE.md). `mame`, `mame64`, and `jzintv` were not found on `PATH`; the named repository search found no candidate launcher. The check did not scan outside `PATH` and the named project paths.
- Recorded firmware-free boot, runtime version/model, cartridge mapping, logical-input timing, semantic observations, and tolerance agreement as untested or unknown. jzIntv was not evaluated as a fallback because no bounded deterministic route was demonstrated. No emulator process ran and no reference comparison occurred.
- Linked ORACLE-02 to the candidate-specific record and completed its documentary exit. Added the paired `ORACLE-02 close_record_only_candidate_specific_no_go_report_and_reversal` exclusion. Linked PLAY-02 to the Phase 40 runner-process evidence and added `PLAY-02 gate_machinery_self_evidence_beacon_catch_suite_scenario_embeds_live_negative_controls`; no gate or test inventory was added.
- Kept EV-12 unchecked and Active. Its evidence pointer now targets this summary, and **EV-12 remains active until the milestone close** is reconciled by the orchestrator.

## Reconciled Evidence

The pinned comparison base is Phase 40 completion `5dcd566b7b4aa02cf33c34e176d786e18e4541b4`. Counts below were recomputed from the listed registries and source files. The protected-path diff against that base passed with no changes, so the before and after totals match. `FILELIST` for the files check was refreshed after this summary existed.

| Measure | Before | After | Evidence source |
|---|---:|---:|---|
| Step IDs / control IDs | 38 / 420 | 38 / 420 | `data/expected/gate-steps/*.ids`; `data/expected/controls/*.ids` |
| Fault rows | 238 | 238 | `data/expected/faults/*.ids` |
| Tracked golden files / package-prefix paths | 29 / 11 | 29 / 11 | `data/golden`; `data/expected/pkg-install-files.ids` |
| Listed binaries | 0 | 0 | refreshed files step |
| Distinct active important-gate IDs / rows | 173 / 511 | 173 / 511 | `data/expected/important-gates.ids` |
| Claims (provisional / established) | 29 (28 / 1) | 29 (28 / 1) | `data/claims.json` |
| Handoff rows | 11 | 11 | `data/expected/handoffs.ids` |
| Test IDs / expected dev+release executions | 2,589 / 5,178 | 2,589 / 5,178 | `data/expected/tests/*.ids`; inventory only |
| Documentary exclusions | 15 | 17 | `data/expected/important-gates-excluded.ids`; EV-12 adds an 18th only at close |

The active step, control, fault, test, important-gate, claims, handoff, package-prefix, golden, checker, and CI paths have no content differences from the pinned base. The summary file is the only new phase record after the Task 1 reference report. The rights inventory remains at five pinned entries.

Every handoff row remains unchanged with `evidence: none`; these are ledger dispositions, not phase results:

| IDs | Disposition | Evidence |
|---|---|---|
| H7-1, H7-2, H8-3, H16-1, H16-2, H16-3, H30-1 | handed-off | none |
| D10, D11, D10-VID-08, H31-1 | not-performed | none |

`docs/handoffs.md` contains packets for these IDs, and the latest milestone context still records H31-1 as not performed. No handoff status or evidence changed in this phase. Phase 39's bounded non-reproduction and Phase 40's Beacon Catch objective results remain historical evidence from their respective summaries; neither was rerun here.

## Guardrail Exit Block

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=511 claims=29 provisional=28 established=1 handoffs=11
tests-expected=5178 tests-executed=not-run tests-skipped=not-run tests-missing=not-run controls-executed=not-run
invariants-before=steps 38; controls 420; faults 238; goldens 29; prefix-files 11; binaries 0; gates 173/511; tests 2589/5178; claims 29 (28 provisional, 1 established); handoffs 11; rights 5 pinned
invariants-after=steps 38; controls 420; faults 238; goldens 29; prefix-files 11; binaries 0; gates 173/511; tests 2589/5178; claims 29 (28 provisional, 1 established); handoffs 11; rights 5 pinned
invariants-unchanged=yes
black-frame=not-this-phase
objective=not-this-phase
reference=candidate-specific no-go; no comparison run; independent comparison unresolved
operator-only observations=not-performed: no owner-local or physical result supplied
```

The test figure is expected inventory across two presets, not execution. Runtime tests, skipped/missing tests, controls, black-frame probes, the objective scenario, and reference comparisons were not run in this documentary phase.

## Verification

- At plan start, `sh tools/check/steps/files.sh` passed: `tracked=3482 binaries-listed=0 rights-pinned=5/5`. After writing this summary, the refreshed files check passed with `tracked=3483 binaries-listed=0 rights-pinned=5/5`.
- The post-summary `sh tools/check/steps/claims.sh` passed with `claims=29 provisional=28 handoffs=11`.
- The post-summary `sh tools/check/steps/important-gates.sh` passed with `gates=173 lines=511`. This confirms the two documentary exclusions reconcile with the existing verifier. No new gate was created.
- The pinned protected-path comparison exited 0 and `git diff --check 5dcd566b7b4aa02cf33c34e176d786e18e4541b4` passed. The EV-12 guard accepted the Active row and rejected a temporary Complete-row stand-in.
- Temporary check contents were trapped in task-owned directories under `/private/tmp` and removed on shell exit. No emulator, build, full gate, or hosted check ran.

## Milestone-Close Handoff

The orchestrator owns the close and must reconcile the full milestone record before EV-12 changes status. The close record still needs the green `main` merge commit and recorded push run; PR and issue triage; active ruleset readback or a reason for non-application; clean `main` worktree, one-worktree/no-stash/no-stray-branch state; CI efficiency review; reconciled requirements, STATE, archived roadmap/context, CI rows, retrospective lessons, accepted debt, and every handoff; a stale-fact sweep; and one recomputed release-decision line.

This phase does not establish main-green, release readiness, publication, or milestone closure. When the close record is reconciled, the orchestrator may mark EV-12 Complete, append `EV-12 milestone_close_record_only` in that same close boundary, and rerun the existing important-gates consistency check. The owner acts only if the orchestrator encounters a material close blocker; until then, the orchestrator continues the close work.

## Task Commits

- `edafb0512cc78ddf7d8db90b725a773acc2be513` — `docs(41-01): record MAME candidate no-go`
- `7090a72de555728f3b8086d51a07b0532481f8ce` — `docs(41-01): keep EV-12 pending close evidence`

## Deviations from Plan

### Formatting cleanup for the pinned diff check

`git diff --check 5dcd566b7b4aa02cf33c34e176d786e18e4541b4` found five trailing-space lines in phase context, discussion, research, and reference records. Removed trailing whitespace and separated the adjacent metadata lines with blank lines. This was whitespace-only, touched only those four phase documents, and the pinned diff check passed afterward. The cleanup is in the Task 2 commit.

## Self-Check: PASSED

- The summary exists and contains the candidate-specific no-go, inventory reconciliation, exact handoff dispositions, and EV-12 close conditions.
- Both task commits are ancestors of the current branch: `edafb0512cc78ddf7d8db90b725a773acc2be513` and `7090a72de555728f3b8086d51a07b0532481f8ce`.
- Post-summary files, claims, important-gates, protected-path, whitespace, and EV-12 mutation-guard checks passed.
