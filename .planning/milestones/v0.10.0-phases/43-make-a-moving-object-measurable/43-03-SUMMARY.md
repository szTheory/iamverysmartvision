---
phase: 43-make-a-moving-object-measurable
plan: "03"
subsystem: controls, registries
tags: [important-gates, toy-controls, negative-controls]

# Dependency graph
requires:
  - phase: 43-02
    provides: PLAY-03 mirrored in bad-requirement and uncovered-requirement overlays
provides:
  - PLAY-03 mirrored in the uncovered-gate and general unknown-ID overlays with their original findings preserved
  - PLAY-03 mirrored in the Phase 5 and Phase 6 unknown-ID overlays with their original findings preserved
affects: [important-gates-controls, registry-counts, "Phase 43 integration"]

# Actuals (#2632)
actuals:
  tokens: 3183
  tasks: 2
  commits: 2
commits: 2
plan_head_before: 97500ff70cd9028ad3bb6f4c2011eb36282f123e
plan_head_after: 6785438857fca3ee0a61015b6053339418d7d038

# Tech tracking
tech-stack:
  added: []
  patterns: [append-only-toy-registry-row, derive-each-overlay-count-from-source]

key-files:
  created:
    - .planning/phases/43-make-a-moving-object-measurable/43-03-SUMMARY.md
  modified:
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids

key-decisions: []
requirements-completed: []

coverage:
  - id: D1
    description: "The uncovered-gate and general unknown-ID controls include PLAY-03 while preserving their named refusals."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "Focused run-controls checks for important-gates-uncovered-gate and important-gates-unknown-id; aggregate controls=4/4"
        status: pass
    human_judgment: false
  - id: D2
    description: "The Phase 5 and Phase 6 unknown-ID controls include PLAY-03 while preserving their named refusals."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "Focused run-controls checks for important-gates-unknown-id-phase5 and important-gates-unknown-id-phase6; aggregate controls=4/4"
        status: pass
    human_judgment: false

# Metrics
duration: 18min
completed: 2026-12-04
status: complete
---

# Phase 43 Plan 03: Preserve Uncovered and Unknown-ID Controls Summary

**All four remaining PLAY-03 overlay registries now preserve their prior refusal findings with independently derived count pins.**

## Performance

- **Duration:** 18 minutes
- **Started:** 2026-12-04T04:53:20Z
- **Completed:** 2026-12-04T05:11:36Z
- **Tasks:** 2
- **Files modified:** 8

Execution started at `97500ff70cd9028ad3bb6f4c2011eb36282f123e` on `gsd/phase-43-make-a-moving-object-measurable`. The eight task paths matched planning baseline `5ab10b5b1104b6fa488e6cf8c48d2b49b2118b74` before editing.

## Recomputed overlay counts

| Overlay | Before | After | Preserved finding |
|---|---:|---:|---|
| `important-gates-uncovered-gate` | 60 gates / 71 rows | 60 / 72 | `important-gates-uncovered-gate: PKG-04` |
| `important-gates-unknown-id` | 60 gates / 73 rows | 60 / 74 | `important-gates-unknown-id: fault NO_SUCH_FAULT` |
| `important-gates-unknown-id-phase5` | 60 gates / 73 rows | 60 / 74 | `important-gates-unknown-id: control NO_SUCH_CONTROL_P5` |
| `important-gates-unknown-id-phase6` | 60 gates / 73 rows | 60 / 74 | `important-gates-unknown-id: control NO_SUCH_CONTROL_P6` |

Each final registry exactly matches its planning-base bytes plus `toy-libretro control toy-control PLAY-03`. Existing invalid mechanism rows, their line numbers, and all control expectation records remain intact. Each count pin was checked against its own overlay.

## Verification results

- Task 1 focused controls passed `_good/important-gates` and both original refusals (`controls=2/2`).
- Task 2 focused controls passed `_good/important-gates` and both original Phase 5/6 refusals (`controls=2/2`).
- The combined four-control check passed all originals and `_good/important-gates` (`controls=4/4`); all four registries matched exact append-only deltas and their local pins.
- After Task 1, the dev build completed and `runner-process` CTest passed in 45.67 seconds with `IVS_TEST_OUT_DIR` set to an isolated scratch output directory. After Task 2, the same sample passed in 42.91 seconds.
- The bare quick command first failed two existing libretro report checks because `IVS_TEST_OUT_DIR` was unset. The project `c-tests` step documents and supplies this variable; rerunning with the documented environment passed. The new Phase 43 scenario and judge passed in the initial run.
- `git diff --check` passed. The full wave gate is owned by plan 43-05.

## Task commits

1. **Task 1: Keep uncovered-gate and unknown-ID refusals live** — `5582d0ff` (`fix`).
2. **Task 2: Keep the Phase 5 and Phase 6 unknown-ID refusals live** — `67854388` (`fix`).

The persisted plan ledger measures two task commits from `97500ff70cd9028ad3bb6f4c2011eb36282f123e` through `6785438857fca3ee0a61015b6053339418d7d038`.

## Deviations from Plan

The quick CTest command was run as written. Its first invocation lacked the existing harness's `IVS_TEST_OUT_DIR`, so two unrelated libretro report checks failed; using an isolated output directory, as the project `c-tests` step does, made the same dev sample pass after both task commits. No implementation scope changed.

## Decisions Made

None — applied the existing Phase 43 D-04 mirror and count rules. PLAY-03 remains Active until the integrated evidence and main registry boundary in plan 43-05.

## Cleanup and next-plan readiness

Both CTest sessions and all focused control runners exited. Task-owned output was held in a per-task temporary directory until the self-check, then removed. No full gate, container, physical measurement, or owner-local ROM run was performed. These four overlays are ready for the remaining Phase 43 mirror work.

## Self-Check: PASSED

- The summary and all eight task-owned overlay files exist.
- Task commits `5582d0ff` and `67854388` are ancestors of the plan head; the persisted ledger measures two task commits.
- Each registry has exactly one appended PLAY-03 row, each pin matches its local count, and the combined control run passed `4/4`.
- The stub scan and `git diff --check` passed. `.planning/state.json` still exactly matches its pre-helper snapshot; `.planning/config.json` and `.planning/state.json` remain unstaged.

---
*Phase: 43-make-a-moving-object-measurable*
*Plan: 03*
*Completed: 2026-12-04*
