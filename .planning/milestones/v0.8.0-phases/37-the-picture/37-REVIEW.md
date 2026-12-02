---
phase: 37-the-picture
reviewed: 2026-12-02T07:37:01Z
depth: standard
files_reviewed: 34
files_reviewed_list:
  - data/expected/handoffs.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/tests/runner-process.ids
  - docs/handoffs.md
  - tests/runner-process-tap.sh
  - tools/check/controls/_good/tree/data/expected/handoffs.ids
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids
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
  - tools/check/steps/claims.sh
findings:
  critical: 0
  warning: 1
  info: 1
  total: 2
  necessity: 0
status: issues_found
---

# Phase 37: Code Review Report

**Reviewed:** 2026-12-02T07:37:01Z  
**Depth:** standard  
**Files Reviewed:** 34  
**Status:** issues_found

## Summary

Reviewed the runner-process picture judge, the handoff checker, and the associated gate inventories, control fixtures, and handoff text. The color parser validates the complete P6 payload and the one-colour negative limb; the gate and handoff inventory changes are consistent. One reporting defect drops the new scalar from the retained TAP artifact, and a nearby checker comment still describes the pre-H31-1 row count. No tests or suites were run as part of this review.

## Warnings

### WR-01: Picture diagnostics bypass the retained TAP report

**File:** `tests/runner-process-tap.sh:1909-1917`
**Issue:** These `printf` calls write directly to stdout before the script emits its TAP header and case results. The script later builds `$tmp/tap` from `$tmp/results` and copies that buffer to `IVS_TEST_OUT_DIR`, so the positive scalar and negative-control diagnostic are missing from the retained `runner-process.txt` evidence and appear out of order in stdout.
**Fix:** Append the diagnostics to `$tmp/results` after `result runner-process.judge.picture-nonblank`, following the existing buffered comment pattern (for example the boot-transfer comment at line 1686), instead of printing them directly.

## Info

### IN-01: Handoff ID comment reports the old set size

**File:** `tools/check/steps/claims.sh:39-43`
**Issue:** The comment says Phase 33 made the pinned handoff set ten rows, but the changed `HANDOFF_IDS` now also includes H31-1, making the current set eleven rows. This can mislead future updates to the ledger pins.
**Fix:** Extend the comment to describe H31-1 and state the current 11-row count.

---

_Reviewed: 2026-12-02T07:37:01Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_

## Resolution

The picture diagnostics now enter the TAP results buffer and travel
with the saved suite report. The handoff comment reflects the added
operator-local visual row.
