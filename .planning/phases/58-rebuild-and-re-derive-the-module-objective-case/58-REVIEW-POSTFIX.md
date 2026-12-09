---
phase: 58-rebuild-and-re-derive-the-module-objective-case
reviewed: 2026-12-09T15:57:25Z
depth: quick
files_reviewed: 4
files_reviewed_list:
  - tests/ivs_libretro_probe.c
  - tests/libretro-objective.sh
  - docs/handoffs.md
  - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md
findings:
  critical: 0
  warning: 1
  info: 0
  total: 1
status: issues_found
---

# Phase 58: Post-fix Code Review

**Reviewed:** 2026-12-09T15:57:25Z
**Depth:** quick
**Files Reviewed:** 4 (the three fix files plus the receipt the WR-01 fix invalidates)
**Status:** issues_found

## Summary

Re-review of the CR-01/WR-01/WR-02 fixes at `7fdcd976`, `e26f3cbf` and `e2122f18`. The three
requested confirmations all hold:

1. **CR-01 (confirmed).** `obj_load_coords` now takes `width`/`height` and refuses
   `x >= width || y >= height` at load time, before any callback buffer is indexed
   (`tests/ivs_libretro_probe.c:1689-1713`). The call site passes `(unsigned)width_v,
   (unsigned)height_v` (`:1816`), the same values later stored in `obj_width`/`obj_height`, so the
   loader check and the `on_video` geometry gate agree. Tracing the read path: the read only runs
   when the delivered `width`/`height` equal `obj_width`/`obj_height` and `pitch >= 636`
   (`:257`), and the committed ids pins `width 159`, `height 96`, `pitch-min 636`, so every
   in-range `(x,y)` stays inside a `96 * 636` buffer. The fix closes the reported out-of-bounds
   read; the built artifact `build/dev/tests/ivs_libretro_probe` still builds and matches the
   post-fix digest `67f514ef…c16c2f`.
2. **WR-01 (confirmed).** `precheck` now uses `cmake -E sha256sum "$ids" | awk '{print $1}'`
   (`tests/libretro-objective.sh:327`). I ran it: it prints
   `a55f94a8183f95821560a289b45c3579ac13027c18e062c79d0f35d5e686a242`, which is the digest the
   receipt and `IVS_OBJECTIVE_IDS_SHA256` declare, and `sh -n` passes.
3. **WR-02 (confirmed).** `docs/handoffs.md:284-299` now carries
   `## H18-1: the P2 published-occurrence disposition`. Its content matches the ledger row
   (`H18-1 handed-off evidence: none`) and the owner packet's `## Owner packet: the three lawful
   dispositions` in `58-P2-CENSUS.md`; every row of `data/expected/handoffs.ids` now has a section.

One records-integrity defect remains: the WR-01 fix changed the wrapper but the phase receipt still
declares the pre-fix wrapper digest and states the wrapper is unchanged. Details below. No new
Critical finding. The five Info items (`IN-01`..`IN-05`) from `58-REVIEW.md` remain out of fix scope
and are not re-listed here.

## Warnings

### WR-03: The receipt still declares the pre-fix wrapper digest and says the wrapper is unchanged

**File:** `.planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md:241`
(also `:22`, `:343`)
**Issue:** WR-01 (`e26f3cbf`) edited `tests/libretro-objective.sh`. The receipt still records
`Wrapper SHA-256: 6c0ab90e12c1367c5d59a3ce7a14a2203b4d13a67cf8e655f6bd973fc5f51181` and calls it
"unchanged from the plan 02 binding" (`:241`), while the current file hashes to
`e354170910db7d1fe6baa61dbf4d28ebb78598c33aa3ea60d377f497f2cf6116`. The appended post-review note
(`:343`) likewise says "The ids (`a55f94a8…86a242`), wrapper, module and images are unchanged by
the fix." The CR-01 note was correctly appended with the probe's new digest, but the wrapper change
WR-01 introduced in the same fix round was not disclosed, so the receipt's digest-binding claim for
the wrapper is now false. A later milestone that trusts the receipt's "unchanged" assertion would
attribute the recorded evidence to a wrapper that is no longer the one on disk. The fixer's own
`58-REVIEW-FIX.md` "Notes for the orchestrator" flags only the probe hashes as stale, so the wrapper
omission is not caught elsewhere.
**Fix:** Append a note to `58-RECEIPT.md` (do not rewrite the frozen plan-02 binding) recording the
WR-01 change, the current wrapper digest `e3541709…2cf6116`, and that the re-run evidence was
produced by the wrapper with that digest — the same way the CR-01 note records the post-fix probe
digests. If the receipt must remain strictly digest-accurate to a single run, re-run the evidence and
re-bind.

---

_Reviewed: 2026-12-09T15:57:25Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: quick_
