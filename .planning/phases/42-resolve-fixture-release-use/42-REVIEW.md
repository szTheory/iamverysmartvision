---
phase: 42-resolve-fixture-release-use
reviewed: 2026-12-03T23:43:16Z
depth: standard
files_reviewed: 13
files_reviewed_list:
  - tools/check/controls/_good/tree/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-derived-from-unknown/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-recipe-source-digest/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-unknown-committed/EXPECT
  - tools/check/controls/manifests-unknown-committed/overlay/data/expected/fixtures.ids
  - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/manifest.json
  - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/payload.txt
  - tools/check/manifest-lib.cmake
  - tools/check/manifests.cmake
  - tools/check/run-controls.sh
  - tools/check/steps/manifests.sh
  - tools/check/files.cmake
findings:
  critical: 1
  warning: 0
  info: 0
  total: 1
  necessity: 0
status: issues_found
---

# Phase 42: Code Review Report

**Reviewed:** 2026-12-03T23:43:16Z
**Depth:** standard
**Files Reviewed:** 13
**Status:** issues_found

## Summary

The Phase 42 release-use checker and its existing control path are understandable and fail closed for selected paths. One blocker remains: the selector ignores tracked files under `fixtures/` whenever the first directory name does not match its restricted fixture-ID regex. The existing `files.cmake` fixture limb uses the same restriction and also skips those paths, so an unmanifested text asset can enter the source archive without the new release authorization check.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: BLOCKER — Invalid fixture paths bypass source-release authorization

**Classification:** BLOCKER
**File:** `tools/check/manifests.cmake:111-113`

**Issue:** `check_release_selection()` iterates every path from `SOURCE_FILELIST`, but immediately continues when a path does not match `^fixtures/([A-Za-z0-9._-]+)/(.+)$`. For example, a tracked text file at `fixtures/vendor copy/payload.txt` is not added to `selected` and therefore receives no owner, effective-rights, or `allowed_use.release` check. `manifest_load_all()` also recognizes manifests only under the same restricted directory pattern (`tools/check/manifest-lib.cmake:192`), and the existing fixture-file limb in `tools/check/files.cmake:154-179` likewise skips such paths. No later check requires arbitrary text files in the source archive to have a fixture manifest. This leaves a direct path around the new Phase 42 gate: the file is included by the tracked source archive but has no release authorization record.

**Fix:** In `check_release_selection()`, do not silently continue for paths under the `fixtures/` prefix that fail the canonical `fixtures/<id>/<relative-path>` shape; emit a named failure. Extend the existing fixture-file check to reject the same malformed paths so the unlisted-fixture invariant is not bypassed independently. Add a negative case to the existing manifests control with a tracked `fixtures/vendor copy/payload.txt` path and require the manifests step to fail for the malformed/unowned path; add or extend an existing files control to prove `files.cmake` rejects it as well. Keep the control inventory and unique gate count unchanged.

---

_Reviewed: 2026-12-03T23:43:16Z_
_Reviewer: the agent (gsd-code-reviewer)_
_Depth: standard_
