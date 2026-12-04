---
phase: 43-make-a-moving-object-measurable
reviewed: 2026-12-04T06:51:32Z
depth: standard
files_reviewed: 38
files_reviewed_list:
  - data/expected/fixtures.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/listings.ids
  - data/expected/runner-scenarios.ids
  - data/expected/tests/asm.ids
  - data/expected/tests/pack.ids
  - data/expected/tests/runner-process.ids
  - data/scenarios/mob-collision-objective.ivss
  - fixtures/FX-mob-collision-objective-1/manifest.json
  - fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm
  - fixtures/FX-mob-collision-scenario-1/manifest.json
  - tests/runner-process-tap.sh
  - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
  - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
  - tools/pack/CMakeLists.txt
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 43: Code Review Report

**Reviewed:** 2026-12-04T06:51:32Z  
**Depth:** standard  
**Files Reviewed:** 38  
**Status:** issues_found

## Summary

Reviewed the 38 explicitly scoped implementation files, including the nested `.planning` fixture data. The authored objective, CMake wiring, registry additions, and count pins match the planned changes. One warning remains: the runner judge does not pin the canonical profile and input schedule, so those parts of the witness can drift without the suite detecting it.

## Warnings

### WR-01: Judge does not pin the canonical input schedule

**File:** `tests/runner-process-tap.sh:1120-1131`
**Issue:** `mob_collision_positive_source` compares only the 21 assertion bodies. The scenario's profile and input events are currently set to `intv-2609-ntsc-family-p1` and KEY_3/neutral at ticks 160000/220000 (`data/scenarios/mob-collision-objective.ivss:14,20-21`), but the judge never checks those lines. Its report checks only that two events were consumed and that the checkpoint assertions passed. Moving the events to different ticks, or changing the profile while preserving those outcomes, can therefore leave the new judge green despite violating the frozen schedule contract.
**Fix:** Extend the source check to pin the profile and exact input event lines (and the capture range if it is part of the frozen contract), or validate a normalized schedule against an independent expected record.

---

_Reviewed: 2026-12-04T06:51:32Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_
