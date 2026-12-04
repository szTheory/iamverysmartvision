---
phase: 42-resolve-fixture-release-use
fixed_at: 2026-12-03T23:49:31Z
review_path: .planning/phases/42-resolve-fixture-release-use/42-REVIEW.md
iteration: 1
findings_in_scope: 1
fixed: 1
skipped: 0
status: all_fixed
---

# Phase 42: Code Review Fix Report

**Fixed at:** 2026-12-03T23:49:31Z
**Source review:** `.planning/phases/42-resolve-fixture-release-use/42-REVIEW.md`
**Iteration:** 1

## Fixed Issues

### CR-01: Invalid fixture paths bypass source-release authorization

**Files modified:** `tools/check/manifests.cmake`, `tools/check/files.cmake`, `tools/check/controls/manifests-unknown-committed/EXPECT`, `tools/check/controls/manifests-unknown-committed/overlay/fixtures/payload.txt`, `tools/check/controls/files-unlisted-fixture-file/EXPECT`, `tools/check/controls/files-unlisted-fixture-file/MAKE`

**Applied fix:** Paths rooted at `fixtures/` that do not match `fixtures/<id>/<relative-path>` now produce named failures in both the release-rights selector and the fixture-file inventory. The two existing negative controls use the charset-valid malformed path `fixtures/payload.txt` to exercise that refusal and retain their previous expected findings. No control ID, gate step, unique gate name, or inventory row was added.

**Fix status:** Fixed; the focused same-checker controls below prove malformed paths fail in both affected checker paths while preserving the existing refusals. Full combined validation passed on committed candidate `d8f83027` (see `42-VALIDATION.md`); the GSD goal-backward verifier remains pending.

**Code-fix commit:** `09540f1735a601a059e1462964debeda4ee6259b`. The malformed-path regression now uses the charset-valid `fixtures/payload.txt` stand-in; its follow-up fixture correction is recorded in the Phase 42 revalidation evidence.

## Verification

Verification ran in the main checkout with task-owned scratch under `/private/tmp`:

- Focused `run-controls.sh` pass: `_good/files` and `_good/manifests` passed; both existing negative controls passed; `controls=2/2`.
- Direct `manifests` step on the malformed-path fixture produced `manifest-release-fixture-path-invalid` and retained the original unknown-rights and missing-release findings.
- Direct `files` step produced `files-fixture-path-invalid` and retained `files-unlisted-fixture-file` for the original negative.
- `git diff --check` passed. The data inventories are unchanged.

_Fixer: gsd-code-fixer_
_Iteration: 1_
