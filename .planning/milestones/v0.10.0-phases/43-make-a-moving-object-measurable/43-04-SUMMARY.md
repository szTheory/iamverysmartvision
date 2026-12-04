---
phase: 43-make-a-moving-object-measurable
plan: "04"
subsystem: testing
tags: [important-gates, registry-controls, PLAY-03]
requires:
  - phase: 43-01
    provides: Project-authored moving-object objective and PLAY-03 witness inputs
provides:
  - Phase 7 uncovered-requirement overlay mirrors PLAY-03 while preserving the SCN-01 refusal
affects: [43-05, important-gates-controls]
actuals:
  tokens: 270.25
  tasks: 1
  commits: 1
tech-stack:
  added: []
  patterns: [append-only-control-registry-mirror, independently-recomputed-overlay-pin]
key-files:
  created:
    - .planning/phases/43-make-a-moving-object-measurable/43-04-SUMMARY.md
  modified:
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
key-decisions:
  - Append the PLAY-03 toy row after the existing rows and reuse the existing toy-libretro gate.
  - Keep PLAY-03 Active until plan 43-05 adds the main registry evidence and completes the requirement.
requirements-completed: []
coverage:
  - id: D1
    description: Phase 7 coverage control retains its SCN-01 uncovered-gate refusal after the PLAY-03 row is covered.
    verification:
      - kind: integration
        ref: "sh tools/check/run-controls.sh with important-gates-req-uncovered-phase7"
        status: pass
    human_judgment: false
duration: 11m 24s
completed: 2026-12-04
status: complete
commits: 1
plan_head_before: 80cee70bd44208a3d6748cddce10d26f02ee08ba
plan_head_after: b46d51aff8fbf6536f8ebfa70a4337cb6995a891
---

# Phase 43 Plan 04: Keep the Phase 7 uncovered-requirement refusal live Summary

**The Phase 7 toy registry now includes PLAY-03 and retains its original SCN-01 uncovered-gate refusal, pinned at 59 names and 72 rows.**

Execution started from `80cee70bd44208a3d6748cddce10d26f02ee08ba`; the task-owned registry files matched planning baseline `5ab10b5b1104b6fa488e6cf8c48d2b49b2118b74`.

## Recomputed overlay counts

| Overlay | Before | After |
|---|---:|---:|
| `important-gates-req-uncovered-phase7` | 59 names / 71 rows | 59 names / 72 rows |

The row was appended byte-for-byte after all existing entries. `CHECK`, `EXPECT`, `FORBID`, and `DEVIATION` were unchanged. The existing `important-gates-uncovered-gate: SCN-01` refusal remains the expected finding.

## Verification

- The exact old-plus-one comparison passed, and the local count pin was recomputed from its own registry as 59/72.
- The focused control runner accepted `_good/important-gates`, matched the Phase 7 control's existing refusal, and reported `controls=1/1`.
- The documented dev quick sample initially exposed that standalone CTest does not set `IVS_TEST_OUT_DIR`; this prevented the pre-existing libretro AV-info comparison from reading its runner report. Re-running the same sample with `IVS_TEST_OUT_DIR` and `IVS_TEST_NONCE` set as `tools/check/steps/c-tests.sh` does passed: the dev build had no work and `runner-process` passed 1/1 in 38.90 seconds. The Phase 43 MOB scenario and judge also passed.
- `git diff --check` passed. Focused-control and CTest scratch outputs were removed after use.

## Task Commit

| Task | Commit | Result |
|---|---|---|
| Task 1 | `b46d51af` | Append PLAY-03 and update the Phase 7 overlay count pin. |

## Requirement bookkeeping

PLAY-03 remains Active because this plan preserves one control mirror; plan 43-05 owns the main registry row and final implementation evidence. No main requirement status was advanced.

## Deviations from Plan

None in implementation. The quick sample was run with the gate environment variables after the standalone command showed why its runner report directory must be provided.

## Issues Encountered

None remain. The initial standalone CTest failure was resolved by supplying the output directory and nonce that the full gate sets for the same suite.

## Next Phase Readiness

Plan 43-05 can now add the corresponding main registry and finish the remaining requirement mirrors. This plan introduced no gate name, checker surface, dependency, or compatibility claim.

## Self-Check: PASSED

- The summary and both modified overlay files exist.
- Commit `b46d51af` is an ancestor of `HEAD`.
- The overlay recount remains 59 names / 72 rows.

---
*Phase: 43-make-a-moving-object-measurable*
*Completed: 2026-12-04*

