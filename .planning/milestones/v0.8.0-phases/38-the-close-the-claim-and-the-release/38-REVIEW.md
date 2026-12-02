---
phase: 38-the-close-the-claim-and-the-release
reviewed: 2026-12-02T09:59:50Z
depth: standard
files_reviewed: 12
files_reviewed_list:
  - .planning/ops/SMOKE-2026-12-02-retroarch.md
  - .planning/milestones/v0.8.0-phases/34-the-control-transfer/34-VERIFICATION.md
  - .planning/milestones/v0.8.0-phases/38-the-close-the-claim-and-the-release/38-01-PLAN.md
  - .planning/milestones/v0.8.0-phases/38-the-close-the-claim-and-the-release/38-CONTEXT.md
  - .planning/milestones/v0.8.0-phases/38-the-close-the-claim-and-the-release/38-DISCUSSION-LOG.md
  - CHANGELOG.md
  - core/include/ivs/ivs.h
  - data/expected/pkg-consumer.golden
  - docs/packaging.md
  - host/libretro/ivs_retro_libretro.info
  - tests/installed-consumer/CMakeLists.txt
  - tests/machine/machine_create.c
findings:
  critical: 1
  warning: 2
  info: 0
  total: 3
  necessity: 0
status: issues_found
---

# Phase 38: Code Review Report

**Reviewed:** 2026-12-02T09:59:50Z  
**Depth:** standard  
**Files Reviewed:** 12  
**Status:** issues_found

## Summary

The six planned version carriers agree on 0.7.0, the prior 0.6.0 release section is preserved, and the claims ledger is unchanged with one marker-delimited table in the new section. The current smoke note still contains operator-derived content results and detailed trace outputs, contrary to the rights disposition and the source-archive statement. The packaging guide also has a stale live version rule and an incomplete save-compatibility amendment. The native and Ubuntu gates were not run as requested.

## Critical Issues

### CR-01: Operator-derived results remain in the source-archive note

**Severity:** BLOCKER  
**File:** `.planning/ops/SMOKE-2026-12-02-retroarch.md:15,22-54`  
**Issue:** The note still records results from operator-supplied content and detailed trace/comparison outputs, although its rights disposition says that operator material and outputs were removed. This conflicts with D-83 and the Phase 38 redaction scope, and makes the new release's statement that the archive contains project-authored material inaccurate.
**Fix:** Remove the operator-content result and operator-trace output values from the current note. Keep the project-authored diagnosis and bounded comparison at a level that does not reproduce operator outputs or identifying data, retain the synthetic regression evidence, and make the release rights paragraph match the resulting archive.

## Warnings

### WR-01: Packaging guide still documents the 0.6 consumer request

**Severity:** WARNING  
**File:** `docs/packaging.md:83`  
**Issue:** The live version rule says `find_package(ivs 0.6)` accepts 0.6.x and refuses 0.7, while the package and consumer have moved to 0.7. Readers following this page will request the incompatible minor version.
**Fix:** Update the example and compatibility sentence to the 0.7 request, stating that it accepts 0.7.x and rejects other minor lines.

### WR-02: Save-state amendment omits the compatibility outcome

**Severity:** WARNING  
**File:** `docs/packaging.md:214-219`  
**Issue:** The amendment says the graphics-ROM policy changes the profile parameter digest used for restore, but does not state that snapshots from the earlier profile are refused or that they must be recreated. The 0.7.0 changelog states that behavior, but the technical packaging explanation does not fully describe the changed IVSN restore contract.
**Fix:** State that the changed profile digest causes earlier-profile snapshots to fail restore with a parameter mismatch, with no migration, and that consumers must create snapshots with the corrected build.

---

_Reviewed: 2026-12-02T09:59:50Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_

## Resolution

The source note now retains the project-authored control, the names
of the two operator inputs, and the diagnostic conclusions. The
earlier trace values and private setup remain outside the candidate
archive. The packaging guide uses the current minor request and
states the previous-profile restore refusal and new-save requirement.
