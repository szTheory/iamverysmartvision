---
phase: 43-make-a-moving-object-measurable
fixed_at: 2026-12-04T06:58:33Z
review_path: .planning/phases/43-make-a-moving-object-measurable/43-REVIEW.md
iteration: 1
findings_in_scope: 1
fixed: 1
skipped: 0
status: all_fixed
---

# Phase 43: Code Review Fix Report

**Fixed at:** 2026-12-04T06:58:33Z  
**Source review:** `.planning/phases/43-make-a-moving-object-measurable/43-REVIEW.md`  
**Iteration:** 1

**Summary:**
- Findings in scope: 1
- Fixed: 1
- Skipped: 0

## Fixed Issues

### WR-01: Judge does not pin the canonical input schedule

**Files modified:** `tests/runner-process-tap.sh`  
**Commit:** `6bf146ed`  
**Applied fix:** Added an exact predicate for the canonical profile, capture range, and both input event lines. Four bounded source mutations change each directive independently and must be rejected by that predicate; they run inside the existing `runner-process.judge.mob-collision-objective` case.

## Verification

`sh -n tests/runner-process-tap.sh` and `git diff --check -- tests/runner-process-tap.sh` passed in the main checkout (`workflow.use_worktrees=false`). Runner-process gates and full suites were not run in this fixer pass; the orchestrator will run them after this commit.

---

_Fixed: 2026-12-04T06:58:33Z_  
_Fixer: the agent (gsd-code-fixer)_  
_Iteration: 1_
