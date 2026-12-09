---
phase: 58-rebuild-and-re-derive-the-module-objective-case
reviewed: 2026-12-09T15:46:17Z
depth: standard
files_reviewed: 12
files_reviewed_list:
  - tests/ivs_libretro_probe.c
  - tests/libretro-objective.sh
  - data/expected/libretro-objective.ids
  - data/expected/handoffs.ids
  - data/expected/important-gates-excluded.ids
  - tools/check/steps/claims.sh
  - tools/check/steps/important-gates.sh
  - tools/check/controls/_good/tree/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids
  - tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids
findings:
  critical: 1
  warning: 2
  info: 5
  total: 8
  necessity: 1
status: issues_found
---

# Phase 58: Code Review Report

**Reviewed:** 2026-12-09T15:46:17Z
**Depth:** standard
**Files Reviewed:** 12
**Status:** issues_found

## Summary

The phase adds `--mode objective` to the libretro probe (C), a standalone `/bin/sh` wrapper that drives
it under a per-child watchdog, a source-cited witness ids file, the `H18-1` handoff row across the
claims step and its five control mirrors, and the `COV-01..04`/`P2-01..02` exclusions plus a widened
Complete-id regex in `important-gates.sh`.

I verified the mechanical changes against the tree: `sh tools/check/steps/claims.sh` prints
`handoffs=12` at rc 0; `sh tools/check/steps/important-gates.sh` prints `gates=175 lines=517` at rc 0;
the only ids newly matched by the widened regex are `P2-01`/`P2-02`, both Complete and excluded; the
five handoff mirrors each carry the full 12-id set and the `claims-handoff-row` control correctly
stops at grammar before the row-set check; the ids file has 38 data rows; the wrapper passes
`sh -n`/`dash -n` and its `self-control` exits 0. The `title` field being a printed diagnostic and not
a predicate, and the `controls=4 stand-ins=4` self-control stat, are both documented as intentional in
`58-01-PLAN.md:223,260` and are not findings.

One memory-safety defect (an unchecked coordinate read), two consistency/traceability warnings, and
five low-severity quality items remain. Necessity was assessed against
`~/.claude/gsd-core/references/necessity-review.md`; one Info-level necessity item is recorded below.

## Critical Issues

### CR-01: Out-of-bounds read from unvalidated objective coordinate rows

**File:** `tests/ivs_libretro_probe.c:264-270` (read) and `tests/ivs_libretro_probe.c:1689-1717` (loader)
**Issue:** `on_video` reads a pixel at the ids-named coordinate with
`base + (size_t)y * pitch + (size_t)x * sizeof(uint32_t)`, but the only bounds check before the read is
on `width`, `height` and `pitch` (line 257). The coordinate `x`/`y` values come from the
`--objective-ids` file (`obj_tuple`, lines 1610-1640) and are validated only as unsigned decimals
(`px > UINT_MAX`), never against `obj_width`/`obj_height`. A row such as
`slot1-catcher-top 1000,1000,0x0` therefore reads far past the 159x96 buffer. This contradicts the
code's own comment ("Refuse BEFORE indexing: a wrong width, height or pitch is a delivery finding,
never a read") and the defensive pattern the existing `anchor_input`/`mode_state` code uses for
snapshot offsets. The committed wrapper pins the ids file's SHA-256 (`precheck`), which protects the
committed case, but the probe is a standalone artifact that any caller can point at an edited ids file.
**Fix:** Validate the tuple against the frame at load time, e.g. in `obj_load_coords` after
`obj_tuple`/`obj_slot_of`:
```c
if (x >= obj_width || y >= obj_height) {
  printf("-- FAIL libretro-objective-ids: '%s' coordinate %u,%u is outside %ux%u\n",
         key, x, y, obj_width, obj_height);
  return 0;
}
```
(or bounds-check in the `on_video` read before the `memcpy`).

## Warnings

### WR-01: `shasum -a 256` diverges from the tree's `cmake -E sha256sum` convention

**File:** `tests/libretro-objective.sh:327`
**Issue:** `_have=$(shasum -a 256 "$ids" | awk '{print $1}')` uses `shasum`, a Perl-shipped tool that
is not guaranteed on a minimal Linux host. Every other digest in the tree uses `cmake -E sha256sum`
(e.g. `tools/check/steps/state.sh:413`, `tools/check/steps/pkg-install.sh:261`,
`tools/check/libretro-shape.sh:116`, `tools/owner-run.sh:61`). The phase is local-only, but Phase 59
owns placement; if this case is registered in the Linux CI lane the digest step can fail with an empty
string and a misleading `ids digest  != <hex>` message.
**Fix:**
```sh
_have=$(cmake -E sha256sum "$ids" | awk '{ print $1 }')
```
(or fall back: `_have=$( (cmake -E sha256sum "$ids" 2>/dev/null || shasum -a 256 "$ids") | awk '{print $1}')`).

### WR-02: `H18-1` has no packet in `docs/handoffs.md`, which declares itself the packet for every row

**File:** `data/expected/handoffs.ids:52`
**Issue:** `docs/handoffs.md:3` states it "is the packet for the human-only items of
`data/expected/handoffs.ids`: for every row of that ledger it gives the exact command, the artefact
path and the deterministic identities", and `data/expected/handoffs.ids:22-23` tells later milestones
to "open the packet in docs/handoffs.md". `H18-1` is added to the ledger but has no section in
`docs/handoffs.md` (`grep -n H18-1 docs/handoffs.md` returns nothing); its procedure lives in
`58-P2-CENSUS.md` (per `58-CONTEXT.md:18`). A later milestone following the ledger/page will look in
the wrong place.
**Fix:** Add an `## H18-1: ...` section to `docs/handoffs.md` that points to the packet in
`58-P2-CENSUS.md` (with the three lawful dispositions), or amend the ledger/page wording so the
H18-1 row names its packet location explicitly.

## Info

### IN-01: Dead `found` variable in the wrapper

**File:** `tests/libretro-objective.sh:59-60`
**Issue:** `found=0` is initialised and `why()` sets `found=1`, but no code reads `found`. (The `found`
at line 294 is awk's own local variable inside `beacon_edit_after_label` and is unrelated.) The
variable is dead state.
**Fix:** Remove `found=0` and the `found=1` assignment from `why()`.

### IN-02: Stale counts and mode list in headers/comments

**File:** `tests/ivs_libretro_probe.c:19-60`; `data/expected/handoffs.ids:24`; `data/expected/important-gates-excluded.ids:24`; `tools/check/steps/important-gates.sh:28`; `tools/check/steps/claims.sh:34`
**Issue:** Several comments now contradict the code, against the project's own "recompute, never
quote" rule:
- The probe header says "THE FOUR MODES (plan 32-01)" and "Exit 0 only when the mode's own verdict
  holds"; `--mode objective` is a fifth mode that intentionally exits 0 on a `reject` verdict
  (`58-01-PLAN.md:225`), so the stated exit contract is false for it and the mode is undocumented in
  the header (only in `usage()`).
- `handoffs.ids:24` says "The five ids are five rows" (the ledger now holds twelve).
- `important-gates-excluded.ids:24` says "the file holds nineteen rows" (now 26);
  `important-gates.sh:28` says "the twelve requirements it lists" (now 26).
- `claims.sh:34` says "The eight ids the project's own records already use" (now twelve).
**Fix:** Update each count/phrase to the current value (or to a "see the file" phrasing), and add the
fifth mode plus its role-based exit semantics to the probe header.

### IN-03: Wrapper hardcodes schedule counts the ids file also pins

**File:** `tests/libretro-objective.sh:183-195`
**Issue:** `require_counts` hardcodes `runs=8 polls=8 video_callbacks=8 audio_batches=8
audio_frames=6408 memory_view=0`, while `data/expected/libretro-objective.ids` pins the same values.
The witness file's header says it "is the only expectation source the committed probe reads", which is
true for the probe but not for the wrapper; a schedule change that updates the ids (and its digest)
without updating this list makes `positive` fail for a reason unrelated to the artifact.
**Fix:** Read the counts from the ids file in the wrapper, or add a comment that these are frozen
schedule invariants kept deliberately in sync with the ids.

### IN-04: A wrong-geometry delivery can be reported as `first=liveness` rather than `first=delivery`

**File:** `tests/ivs_libretro_probe.c:255-271` and `tests/ivs_libretro_probe.c:1869-1879`
**Issue:** A frame with wrong width/height/pitch sets `invalid_obj_geometry`, which also skips the
generic distinct-word scan. If every one of the eight frames has wrong geometry, `counts.distinct`
stays 0, so `liveness` (which requires `distinct >= distinct-words-min`) fails before `delivery`
(which owns `bad_geometry`). The probe then prints `first=liveness`, contrary to the inline comment
"a wrong width, height or pitch is a delivery finding". The committed controls never exercise a
geometry failure, so this misattribution is untested.
**Fix:** Either count distinct words for geometry-rejected frames (safe only after the buffer is
validated) or exclude `distinct` from the liveness predicate and keep it under `delivery`, so a
geometry fault is attributed to `delivery`.

### IN-05: Redundant `end == NULL` checks after `strtoul`/`strtol` (necessity)

**File:** `tests/ivs_libretro_probe.c:1562-1563`, `:1582`, `:1601`, `:1623`, `:1629`
**Category:** necessity
**Issue:** `end` is passed by address to `strtoul`/`strtol`, which always writes the address of the
first unconverted character; it never stores `NULL`. The `end == NULL` disjuncts (e.g.
`if (end == v || end == NULL || *end != '\0')`) can therefore never be true and defend against a
state the C standard rules out. This is an impossible-state guard, harmless but dead.
**Fix:** Drop `end == NULL` from the conditions; the `end == v` (no conversion) and `*end != '\0'`
(trailing junk) tests already cover every real failure.

---

_Reviewed: 2026-12-09T15:46:17Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
