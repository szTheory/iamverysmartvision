---
phase: 42-resolve-fixture-release-use
fixed_at: 2026-12-04T07:49:54Z
review_path: .planning/phases/42-resolve-fixture-release-use/42-REVIEW.md
iteration: 2
findings_in_scope: 2
fixed: 2
skipped: 0
status: all_fixed
---

# Phase 42: Code Review Fix Report

**Latest fix:** `a006d4adf4891134dee5ed4845b69bf5e5bce438` on 2026-12-04. **Earlier fix:** `09540f1735a601a059e1462964debeda4ee6259b` on 2026-12-03.

## Fixed Issues

### CR-01: Invalid fixture paths bypass source-release authorization

**Files modified:** `tools/check/manifests.cmake`, `tools/check/files.cmake`, `tools/check/controls/manifests-unknown-committed/EXPECT`, `tools/check/controls/manifests-unknown-committed/overlay/fixtures/payload.txt`, `tools/check/controls/files-unlisted-fixture-file/EXPECT`, `tools/check/controls/files-unlisted-fixture-file/MAKE`.

**Applied fix:** Paths rooted at `fixtures/` that do not match `fixtures/<id>/<relative-path>` now produce named failures in both the release-rights selector and fixture-file inventory. Existing controls exercise the charset-valid malformed path `fixtures/payload.txt` and retain their previous findings. No control ID or gate was added.

**Code-fix commit:** `09540f1735a601a059e1462964debeda4ee6259b`.

### CR-02: Fixture output can be anchored to a different manifest directory

**Files modified:** `tools/check/manifests.cmake` and the existing `manifests-output-anchor` control.

**Applied fix:** Replaced fixture-ID regular-expression interpolation with a literal prefix search while retaining the separate `data/` output allowance. The existing control now includes `FX-a.b` claiming `fixtures/FX-axb/payload.txt`, while the destination manifest lists that path as a notice/support file. The control requires `manifest-format: FX-a.b/outputs/path`; no control ID or gate was added.

**Code-fix commit:** `a006d4adf4891134dee5ed4845b69bf5e5bce438`.

## Verification

- CR-01 focused controls passed; direct manifest and file-inventory checks produced the expected malformed-path refusals while retaining prior findings.
- The CR-02 output-anchor control failed before the fix because the exact refusal was absent, then passed after the fix (`controls=1/1`). A direct pre-fix reproduction confirmed that the destination support-path listing passed while the release-rights join accepted the dotted-ID mismatch.
- `git diff --check` passed.
- Final `sh tools/gate.sh` and `dash tools/gate.sh` passed on `a006d4adf4891134dee5ed4845b69bf5e5bce438`: 38/38 steps, 420/420 controls, 5,188 expected tests, 5,182 executed, six intentionally skipped, and zero missing. Gate times were 136 s and 132 s; final result lines matched byte-for-byte.

_Fixer: orchestrator under autonomous owner authorization._
