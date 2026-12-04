---
phase: 43-make-a-moving-object-measurable
plan: "02"
subsystem: controls, registries
tags: [important-gates, toy-controls, negative-controls]

# Dependency graph
requires:
  - phase: 43-01
    provides: Authored moving-object objective and runner-process evidence for the PLAY-03 integration
provides:
  - PLAY-03 mirrored in both Phase 5 and Phase 6 bad-requirement controls, with original line-specific refusals intact
  - PLAY-03 mirrored in both Phase 5 and Phase 6 uncovered-requirement controls, with the named uncovered findings intact
affects: [important-gates-controls, registry-counts, "Phase 43 integration"]

# Tech tracking
tech-stack:
  added: []
  patterns: [append-only-toy-registry-mirror, per-overlay-count-recomputation]

key-files:
  created: []
  modified:
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids

key-decisions:
  - Append the same PLAY-03 toy row after existing rows so line-number expectations do not move.
  - Recompute every overlay's count pin from that overlay's own registry; the reused toy-libretro name leaves each unique-name count unchanged.

patterns-established:
  - Extend accepted requirements in each registry overlay without changing its declared malformed or uncovered row.
  - Derive each local gates/lines pin from its own non-comment registry rows.

requirements-completed: []

# Actuals use chars/4 over the eight realized registry and pin diffs; PLAY-03 remains Active until plan 43-05 closes the integrated evidence.
actuals:
  tokens: 1342
  tasks: 2
  commits: 2
commits: 2
plan_head_before: e40bb05122c8177f3242a3a54c35fb9510a1ee44
plan_head_after: 27bfb568c827cc11cabca353c0fc61dce3eca221

# Metrics
duration: 22min
completed: 2026-12-03
status: complete

# Coverage metadata
coverage:
  - id: D1
    description: "The two malformed-requirement overlays include PLAY-03 and retain their original invalid-row findings."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "Focused run-controls sample for important-gates-bad-req-phase5 and important-gates-bad-req-phase6"
        status: pass
    human_judgment: false
  - id: D2
    description: "The Phase 5 and Phase 6 uncovered-requirement overlays include PLAY-03 and retain AUD-02 and VID-06 findings."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "Focused run-controls sample for important-gates-req-uncovered-phase5 and important-gates-req-uncovered-phase6"
        status: pass
    human_judgment: false
---

# Phase 43 Plan 02: Keep Requirement-Refusal Controls Active Summary

**All four Phase 5 and Phase 6 requirement overlays now include the PLAY-03 row while preserving their original malformed-row or uncovered-gate findings.**

## Performance

- **Duration:** 22 minutes
- **Started:** 2026-12-04T04:23:49Z
- **Completed:** 2026-12-04T04:45:34Z (23:45 EST on 2026-12-03)
- **Tasks:** 2
- **Files modified:** 8

Execution started at `e40bb05122c8177f3242a3a54c35fb9510a1ee44` on `gsd/phase-43-make-a-moving-object-measurable`. The eight task-owned files matched planning baseline `5ab10b5b1104b6fa488e6cf8c48d2b49b2118b74` before editing.

## Recomputed overlay counts

| Overlay | Before | After | Preserved finding |
|---|---:|---:|---|
| `important-gates-bad-req-phase5` | 60 gates / 73 rows | 60 / 74 | `important-gates-unknown-id: line 19` |
| `important-gates-bad-req-phase6` | 60 gates / 73 rows | 60 / 74 | `important-gates-unknown-id: line 24` |
| `important-gates-req-uncovered-phase5` | 60 gates / 71 rows | 60 / 72 | `important-gates-uncovered-gate: AUD-02` |
| `important-gates-req-uncovered-phase6` | 59 gates / 71 rows | 59 / 72 | `important-gates-uncovered-gate: VID-06` |

Each appended registry matches its planning-base bytes plus one `toy-libretro control toy-control PLAY-03` row. Each pin was recomputed from that registry. The added row uses an existing name, so the distinct accepted-name counts stay 60, 60, 60, and 59 respectively. CHECK, EXPECT, and DEVIATION files were unchanged.

## Verification

- Task 1's scoped control run passed `_good/important-gates` and both original bad-requirement refusals (`controls=2/2`).
- Task 2's scoped control run passed `_good/important-gates` and both named uncovered-requirement refusals (`controls=2/2`).
- After Task 1, `cmake --build --preset dev` and the `runner-process` CTest passed in 41.68 seconds.
- After Task 2, the same dev sample passed in 44.76 seconds.
- `tools/check/run-controls.sh` passed a shell syntax check, and `git diff --check` passed. No full wave gate was due at this plan boundary; plan 43-05 owns the integrated wave verification.

## Task commits

1. **Task 1: Keep the two bad-requirement refusals live** — `494ba6d0` (`fix`).
2. **Task 2: Keep the Phase 5 and Phase 6 uncovered-requirement refusals live** — `27bfb568` (`fix`).

The commits are measured from the persisted plan ledger: two commits from `e40bb05122c8177f3242a3a54c35fb9510a1ee44` through `27bfb568c827cc11cabca353c0fc61dce3eca221`.

## Deviations from Plan

None. Both tasks followed the append-only registry and per-overlay count plan.

## Issues Encountered

The first Task 2 verification wrapper ran under zsh and stopped on zsh's positional-argument splitting before the control runner started. A read-only comparison confirmed each tracked registry had exactly one PLAY-03 row; the focused check was rerun under Bash without changing those files and passed.

## Cleanup and next-plan readiness

Quick-run scratch and logs were removed by traps. The final hygiene scan found two leftover scratch directories from the interrupted zsh wrapper; they were inspected and removed, while the pre-existing entry-probe directory was left untouched. Both CTest processes exited. The four overlays are ready for the remaining Phase 43 registry mirrors. PLAY-03 remains Active until plan 43-05 closes the integrated requirement evidence; D10 and D11 remain outside this plan.

## Self-Check: PASSED

- The summary and all eight task-owned overlay files exist.
- Task commits `494ba6d0` and `27bfb568` are ancestors of the plan head, and the persisted ledger measures two task commits.
- Each registry has exactly one appended PLAY-03 row and each pin matches its local registry. The config diff is unchanged; the state.json values were restored to the orchestrator-recorded content, and neither file is staged.
