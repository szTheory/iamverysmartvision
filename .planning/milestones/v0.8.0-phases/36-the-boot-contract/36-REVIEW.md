---
phase: 36-the-boot-contract
reviewed: 2026-12-02T07:01:00Z
depth: standard
files_reviewed: 39
files_reviewed_list:
  - cmake/IvsSticTable.cmake
  - core/src/machine/machine_bus.c
  - core/src/machine/machine_inspect.c
  - core/src/memmap/memsys.c
  - core/src/memmap/memsys.h
  - core/src/stic/stic_params.h
  - data/discrepancies.json
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/ivsn-literals.ids
  - data/expected/tests/stic.ids
  - data/profile-dependents.json
  - data/profiles/intv-2609-ntsc-family-p1.json
  - data/stic/rules.json
  - tests/machine/machine_stic_params.c
  - tests/run/run_observe.c
  - tests/stic/stic_access.c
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
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 36: Code Review Report

**Reviewed:** 2026-12-02T07:01:00Z
**Depth:** standard
**Files Reviewed:** 39
**Status:** issues_found

## Summary

Reviewed the Phase 36 implementation, profile and test changes, including the gate inventory fixtures. The loaded-GROM exception is limited to closed-window reads with the latch clear, and the code preserves ordinary memory decoding, fill/width behavior, peek purity and blocked handling for active display and other gated accesses. One warning remains: two nearby contract comments still describe the old selector and gating behavior. No tests or gates were run in this review; the native full gates are running separately.

## Warnings

### WR-01: Update the display-gating contract comments

**File:** `core/src/machine/machine_bus.c:28-30`; `tests/machine/machine_stic_params.c:224-226`
**Severity:** WARNING
**Issue:** The bus-wrapper overview still says every access to a closed gate is blocked, despite the new loaded-GROM exception at `machine_bus.c:86-90`. The machine-parameter test comment still says both display selectors are 0/1, while the accepted generated GROM policy is selector 2 at `machine_stic_params.c:226`. These comments contradict the behavior and assertion immediately beside them, which can mislead follow-up changes to the gate path.
**Fix:** Update the bus overview to state the narrow blank-display loaded-GROM read exception. Update the test comment to distinguish selector 2 (the generated policy) from selector 0 (the test-only experimental alternate) and the 0/1 latch selector.

---

_Reviewed: 2026-12-02T07:01:00Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_

## Resolution

WR-01 was addressed in the bus overview and parameter-test comments.
The focused machine and STIC suites passed after the comments changed.
