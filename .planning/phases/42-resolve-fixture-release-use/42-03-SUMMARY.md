---
phase: 42-resolve-fixture-release-use
plan: "03"
subsystem: requirements, registries, controls
tags: [important-gates, registry-counts, negative-controls]
requires:
  - phase: 42-02
    provides: reviewed release permissions for all nine selected fixture outputs
provides:
  - PKG-07 registered under the existing release-posture gate and missing-release control
  - Good-tree accepted requirements and per-tree count pins mirrored for PKG-07
  - Stale-count control remains one row behind its inherited good-tree pin
affects: [important-gates, toy-controls, requirement-traceability]
tech-stack:
  added: []
  patterns: [recompute-counts-per-tree, reuse-registered-mechanisms]
key-files:
  created:
    - .planning/phases/42-resolve-fixture-release-use/42-03-SUMMARY.md
  modified:
    - .planning/phases/42-resolve-fixture-release-use/42-03-PLAN.md
    - .planning/REQUIREMENTS.md
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-count-stale/EXPECT
decisions:
  - Reuse the existing `release-posture` gate and `manifests-unknown-committed` control; add no gate or control ID.
  - Recompute main, good-tree, and stale-overlay registry counts independently; preserve the stale one-row mismatch.
metrics:
  duration: 11m 54s
  completed: 2026-12-03
status: complete
actuals:
  tokens: 3159
  tasks: 3
  commits: 4
commits: 4
plan_head_before: abcf172394358e5ad85bdde875b1ac2e0e64935e
plan_head_after: b4f95fa30f165eb13db06d4b1848fd1f85ed7eee
---

# Phase 42 Plan 03: Register PKG-07 source release evidence Summary

**PKG-07 now resolves through the existing `release-posture` mechanism across the project registry and the good-tree mirror, while the stale-count negative remains exactly one row behind.**

Execution started from `abcf172394358e5ad85bdde875b1ac2e0e64935e` on `gsd/phase-42-resolve-fixture-release-use`.

## Recomputed registry results

| Tree | Before this plan | After this plan | Result |
|---|---:|---:|---|
| Main `data/expected/important-gates.ids` | 173 gates / 511 rows | 173 / 512 | `important-gates.sh` passed with `gates=173 lines=512`. |
| Good control tree | 60 gates / 71 rows | 60 / 72 | Its checker passed with `gates=60 lines=72`. |
| `important-gates-count-stale` overlay | 60 gates / 70 rows | 60 / 71 | It inherits the good-tree pin of 60 / 72, so the expected one-row mismatch is 71 versus 72. |

Each count was recomputed from its own registry with the same non-comment row and unique gate-name rule. The PKG-07 rows reused `release-posture` and `toy-libretro`; the gate counts did not move. The stale overlay has no count file of its own, and its `DEVIATION` remains unchanged.

## Outcome and verification

- Added `release-posture control manifests-unknown-committed PKG-07` to the main registry. The requirement was already checked and marked Complete at the start of this plan; its traceability evidence now points to the exact registry row, checker, missing-release control, and the Phase 42 final evidence record planned in `42-05-SUMMARY.md`.
- Added `toy-libretro control toy-control PKG-07` to the good tree and stale-count overlay, and added the requirement row to both good-tree requirement records.
- Recomputed the main pin to 173/512 and the good-tree pin to 60/72. Replaced a stale current-count description in the good-tree count file with its recomputed 60/72 result.
- The main and good-tree important-gates checks passed. The stale-count runner passed `controls=1/1`, including both the positive `_good/important-gates` and the `important-gates-count-stale` control.
- A first main-check invocation from the plan text failed before running because `FILELIST` was not set. A corrected run supplied the ordinary tracked-plus-untracked list. Plan correction `1d4c4735` makes both task checks create and trap their own list files; the good-tree check uses sorted relative paths from that tree.
- Task scratch lists and copied trees were removed by traps. No task-owned process or Docker resource remains. No physical or third-party/owner ROM use occurred; no UAT was needed.

## Task commits

| Task | Commit | Result |
|---|---|---|
| Plan correction | `1d4c4735` | Supply required `FILELIST` inputs and trapped temp lists to the main and good-tree registry checks. |
| Task 1 | `6354fbfc` | Register PKG-07 against the existing missing-release control and recompute main count. |
| Task 2 | `92fab678` | Mirror PKG-07 in both good-tree requirement files and its registry; recompute its count and description. |
| Task 3 | `b4f95fa3` | Update stale overlay and exact one-row mismatch expectation. |

## Deviations from Plan

- The plan's Task 1 and Task 2 automated commands omitted their required `FILELIST` input. The first Task 1 attempt failed early with `FILELIST is not set`; corrected the plan commands to construct trapped, tree-appropriate lists and reran both checks successfully (`1d4c4735`).
- The requirement checkbox and Traceability status were already Complete before Task 1, having been updated in Plan 42-02. Kept the truthful status and updated the evidence pointer in the same registry commit rather than creating a redundant status edit.

No new gate, control ID, fault, golden, package, binary, or CI lane was added.

## Self-Check: PASSED

- The main row, the two good-tree requirement rows, and both toy registry rows are present.
- All four plan commits are ancestors of current `HEAD`: `1d4c4735`, `6354fbfc`, `92fab678`, and `b4f95fa3`.
