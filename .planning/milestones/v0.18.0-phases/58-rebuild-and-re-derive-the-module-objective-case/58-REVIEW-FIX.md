---
phase: 58-rebuild-and-re-derive-the-module-objective-case
fixed_at: 2026-12-09T15:52:02Z
review_path: .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-REVIEW.md
iteration: 1
findings_in_scope: 3
fixed: 3
skipped: 0
status: all_fixed
---

# Phase 58: Code Review Fix Report

**Fixed at:** 2026-12-09T15:52:02Z
**Source review:** `.planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 3 (Critical + Warning)
- Fixed: 3
- Skipped: 0

The five Info findings (IN-01..IN-05) and the one necessity item (IN-05) were out of
scope for this run (`fix_scope: critical,warning`) and remain in `58-REVIEW.md`.

## Fixed Issues

### CR-01: Out-of-bounds read from unvalidated objective coordinate rows

**Files modified:** `tests/ivs_libretro_probe.c`
**Commit:** `7fdcd976`
**Applied fix:** `obj_load_coords` now takes the frame `width`/`height` and refuses any
`x,y` tuple outside them at load time, before any callback buffer is indexed. The call
site passes `(unsigned)width_v, (unsigned)height_v`, the same values later stored in
`obj_width`/`obj_height`, so the loader check and the `on_video` geometry check agree.
The frozen coordinates (all within 159x96) are unchanged.

**Verification:**
- Tier 2: `cmake --build build/dev --target ivs_libretro_probe` compiled and linked with
  no warnings.
- Positive regression: `sh tests/libretro-objective.sh positive ...` still prints
  `positive result=pass first=none`, rc 0.
- Negative control for the fix: a scratch ids copy with `slot1-catcher-top 1000,1000,0x00228822`
  now prints `-- FAIL libretro-objective-ids: 'slot1-catcher-top' coordinate 1000,1000 is
  outside 159x96` and exits 1, instead of reading past the buffer.

### WR-01: `shasum -a 256` diverges from the tree's `cmake -E sha256sum` convention

**Files modified:** `tests/libretro-objective.sh`
**Commit:** `e26f3cbf`
**Applied fix:** The `precheck` digest step is now
`_have=$(cmake -E sha256sum "$ids" | awk '{print $1}')`, matching the rest of the tree.
Verified the printed digest is byte-identical to `shasum -a 256` for the committed ids
file (`a55f94a8...86a242`).

### WR-02: `H18-1` has no packet in `docs/handoffs.md`

**Files modified:** `docs/handoffs.md`
**Commit:** `e2122f18`
**Applied fix:** Appended an `## H18-1: the P2 published-occurrence disposition` section
that points to the owner-packet section of `58-P2-CENSUS.md` and states the three lawful
dispositions and the decision-register evidence. It records honestly that this row is a
decision, not a measurement, so it names no command, artefact or digest. `H18-1` remains
`handed-off evidence: none` in the ledger.

## Verification environment

`workflow.use_worktrees` is `false` in this repository, so the fixes were applied and
committed in the **main checkout**, not an isolated worktree. The verification commands
above ran in that same main checkout against `build/dev` artifacts.

## Notes for the orchestrator / human

- **Receipt hashes are now stale.** `58-RECEIPT.md` records `probe_source_sha256` and
  `probe_executable_sha256` for the pre-fix probe. The CR-01 source edit changes both.
  They were intentionally left untouched: rewriting them would claim the recorded
  evidence run used a probe it did not, and the user scoped this pass to the probe build
  and `self-control`, not a full evidence regeneration. If the receipt must stay
  digest-accurate, re-run the full evidence and update the hashes, or add an appended
  note recording the post-review source change.
- The frozen witness values, predicate order, liveness bound, tolerances and four
  controls were not changed. The case was not registered in the fast gate. No generated
  content was tracked.

---

_Fixed: 2026-12-09T15:52:02Z_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
