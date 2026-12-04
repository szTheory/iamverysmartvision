---
phase: 42-resolve-fixture-release-use
plan: "04"
subsystem: controls, registries
tags: [important-gates, toy-controls, negative-controls]
requires:
  - phase: 42-03
    provides: PKG-07 row and recomputed good-tree registry pin
provides:
  - PKG-07 mirrored across phase 5, 6, and 7 bad-requirement and uncovered-requirement overlays
  - Existing registry refusals remain live with independently recomputed per-overlay pins
affects: [important-gates-controls, registry-counts]
tech-stack:
  added: []
  patterns: [mirror-shared-toy-row, preserve-declared-overlay-drift]
key-files:
  created:
    - .planning/phases/42-resolve-fixture-release-use/42-04-SUMMARY.md
  modified:
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
decisions:
  - Append the shared PKG-07 toy row after existing registry rows so line-specific control expectations remain stable.
  - Recompute each overlay's gate and row count independently and preserve its existing declared mutation.
metrics:
  duration: 4m 04s
  completed: 2026-12-03
status: complete
actuals:
  tokens: 1683.5
  tasks: 3
  commits: 3
commits: 3
plan_head_before: c1ed864e34fb4b72651df1c241f43367aafe11e4
plan_head_after: 4591a5331b81029df3fb447b66d1d96fb6d089d7
---

# Phase 42 Plan 04: Preserve registry refusal overlays Summary

**Five existing phase 5, 6, and 7 overlays now share the PKG-07 toy row while each retains its original registry defect.**

Execution started from `c1ed864e34fb4b72651df1c241f43367aafe11e4` on `gsd/phase-42-resolve-fixture-release-use`.

## Recomputed overlay counts

| Overlay | Before | After | Focused runner |
|---|---:|---:|---|
| `important-gates-bad-req-phase5` | 60 gates / 72 rows | 60 / 73 | Passed in task 1 (`controls=2/2`). |
| `important-gates-bad-req-phase6` | 60 gates / 72 rows | 60 / 73 | Passed in task 1 (`controls=2/2`). |
| `important-gates-req-uncovered-phase5` | 60 gates / 70 rows | 60 / 71 | Passed in task 2 (`controls=2/2`). |
| `important-gates-req-uncovered-phase6` | 59 gates / 70 rows | 59 / 71 | Passed in task 2 (`controls=2/2`). |
| `important-gates-req-uncovered-phase7` | 59 gates / 70 rows | 59 / 71 | Passed in task 3 (`controls=1/1`). |

Every pair was counted from its own overlay registry. The reused `toy-libretro` gate leaves each unique-name total unchanged. The new row follows the previous rows, so existing line-specific EXPECT checks retain their positions. Each control's `EXPECT`, `FORBID`, and `DEVIATION` stayed unchanged.

## Outcome and verification

- Added `toy-libretro control toy-control PKG-07` to each assigned overlay and recomputed that overlay's count pin from its own registry.
- Ran the existing controls in isolated scratch copies with the updated good tree. Task 1 passed `controls=2/2`, Task 2 passed `controls=2/2`, and Task 3 passed `controls=1/1`; each run also passed `_good/important-gates`.
- `git diff --check` passed for every task's overlay registry and pin changes.
- The task-owned scratch trees and logs were removed by traps. No task-owned process or Docker resource remains. No physical or third-party/owner ROM use occurred; no UAT was needed.

## Task commits

| Task | Commit | Result |
|---|---|---|
| Task 1 | `ee86cfaf` | Mirror PKG-07 in the phase 5 and phase 6 bad-requirement controls. |
| Task 2 | `b97c6855` | Mirror PKG-07 in phase 5 and phase 6 uncovered-requirement controls. |
| Task 3 | `4591a533` | Mirror PKG-07 in the phase 7 uncovered-requirement control. |

## Deviations from Plan

None. Each overlay retained its prior failure mechanism and declared deviation.

No threat surface was added.

## Self-Check: PASSED

- All five assigned overlays list PKG-07 with their existing `toy-libretro` mechanism.
- All three task commits are ancestors of current `HEAD`: `ee86cfaf`, `b97c6855`, and `4591a533`.
