---
phase: 62-state-snapshot-and-determinism
reviewed: 2026-12-09T00:00:00Z
depth: standard
files_reviewed: 14
files_reviewed_list:
  - tests/state/state_restore.c
  - tests/stic/stic_disc.c
  - tests/machine/machine_stic_params.c
  - data/expected/tests/stic.ids
  - data/expected/tests/machine.ids
  - tests/state/state_util.h
  - tests/state/state_util.c
  - tests/state/state_progs.c
  - tests/video/video_cases.h
  - tests/video/video_mob.c
  - tests/video/video_collision.c
  - tests/host/ivs_host_harness.c
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
findings:
  critical: 0
  warning: 1
  info: 5
  total: 6
  necessity: 0
status: issues_found
---

# Phase 62: Code Review Report

**Reviewed:** 2026-12-09
**Depth:** standard
**Files Reviewed:** 14
**Status:** issues_found

## Summary

Phase 62 is a test-only phase: it strengthens `state.restore.roundtrip-fixed-point`
with a blank/post-GMEM_CLOSE gate-open guard plus an inline must-fail, adds
`stic.judge.disc-gram-store-old-close` (a selector-2 liveness judge), adds
`machine.stic.params.shared-constants`, turns the state/video/host frame length and
the video GRAM base into derived relations, and registers GRAM-06. No core code,
golden or dependency changed.

I traced each new guard through the code under test rather than accepting the
pass claim. The two new safety-critical constructs are sound:

- **The blank-cut guard (`tests/state/state_restore.c:1293-1344`)** cannot pass
  vacuously. The positive restore of `s1` (graphics gate = 1) would be refused if
  the core still used the old INV-2 predicate, and the inline must-fail (gate
  mutated to 0, resealed, expected `IVS_E_MALFORMED` / reason 79) would be
  accepted by the old predicate. The two limbs fail in the two opposite
  directions, so a predicate or profile-selector regression is caught either way. I
  confirmed the constants (`IVS_REASON_SNAP_INVARIANT` = 79,
  `IVS_MEMSYS_GATE_GMEM` = 2, `IVS_STIC_OPEN_WHILE_BLANK` = 3) and the
  `ivs_snap_inv2` gmem rule the guard mirrors.
- **The selector-2 old-close judge (`tests/stic/stic_disc.c:1534-1559`)** is
  non-vacuous: for a *write*, selector 2 closes the graphics gate at GMEM_CLOSE
  with no D-88 escape (that branch is read-only), so the measured store drops
  (`word 0, blocked 1`); the positive `stic.disc.gram-store` under selector 3 lands
  it. I confirmed `ivs_machine_bus` catches the STIC up to the access stamp before
  deciding the gate, so `sd_observe_gram_store` needs no explicit catch-up and the
  replayed store is genuinely gated.

The new form-length/GRAM-base derivations in the video and state suites are correct
in value. The ledger is consistent: I recomputed the registry with the
important-gates header command and got `gates=175 lines=525`, matching
`important-gates-count.ids`; the new mutant id resolves uniquely in
`data/expected/tests/stic.ids`; GRAM-06 is `Complete` in REQUIREMENTS.md with its
new row.

No critical (BLOCKER) issues found. The findings below are a latent
divide-by-zero introduced by turning `SC_FRAME` into a function (WARNING) and five
quality / robustness observations (INFO). The tree has no configured build, so the
review is static; I did not execute the suites.

## Warnings

### WR-01: `sc_frame_ticks()` can return 0, and `SC_FRAME` is a divisor at two call sites

**File:** `tests/state/state_util.c:146-153` (callers `tests/state/state_cut.c:181`, `tests/state/state_fuzz.c:2078-2088`)
**Issue:** The phase replaced the literal `#define SC_FRAME 59736u` with
`#define SC_FRAME sc_frame_ticks()` (`tests/state/state_util.h:210-211`).
`sc_frame_ticks()` returns `0u` when `ivs_profile_get(st_profile_index())` is `NULL`
— i.e. when the registered profile id is not in the registry (`st_profile_index()`
then returns `ivs_profile_count()`). Two existing callers divide by `SC_FRAME`
(`state_cut.c:181` `tick / SC_FRAME`, and `state_fuzz.c:2078` and `:2080`
`... / SC_FRAME`). With the old literal those divisions were unconditionally safe;
now a misconfigured build (profile missing or mis-registered) reaches integer
division by zero — undefined behaviour / a crash of the whole test executable
rather than a named failure. The old constant could not have this failure mode, so
this is a regression introduced by the derivation change. It is unlikely to be
reached in a correct build, but the function's own comment documents the `0` return
as an expected outcome the callers must handle, and they do not.
**Fix:** Make the derivation fail closed, e.g. assert the profile exists once (a
setup case already assumes it) or have `sc_frame_ticks()` return a sentinel that
callers check, and guard the division sites:
```c
uint64_t f = sc_frame_ticks();
if (f == 0u) { /* diagnostic: the registered profile is absent */ return 0; }
```
Alternatively keep a compile-time `#define SC_FRAME 59736u` for the divisor sites
and use the derived value only where the derivation is the point.

## Info

### IN-01: `vf_gram_base()` / `vf_frame_ticks()` return 0 silently; the negative control lives in another executable

**File:** `tests/video/video_cases.h:161-182`
**Issue:** `vf_gram_base()` returns `0u` when the read-view decode maps no address to
physical GRAM (the `scanned=1` path leaves `base=0`), and `vf_frame_ticks()` returns
`0u` when `ivs_stic_params_get(0u)` is `NULL`. These values feed authored guest
addresses (`vf_gram_base() + 8*card + y` in `video_mob.c:923`,
`video_collision.c:169,774`) and run lengths (`VM_F`/`VM_TOTAL`). The dedicated
liveness/negative-control check, `machine.stic.params.shared-constants`, lives in
the *machine* executable (`tests/machine/machine_stic_params.c`), not in the video
executable that consumes the helper, so within the video suite a broken decode
degrades to a guest writing to address `0x0000` (the STIC register area) and a
later, misleading render/mismatch diagnostic rather than a clear "the decode maps
no GRAM". This cannot produce a false green — the video families' own non-vacuity
assertions (e.g. `vm_slice_invariant`'s F-M3 pixel probes) fail — but it is a
weaker failure mode than the project's "each derivation has a guard and a
stand-in" rule would prefer, and the guard and its control are split across two
binaries.
**Fix:** Have `vf_gram_base()` / `vf_frame_ticks()` assert non-zero (or return a
distinguishable failure) where they are first used in the video suite, or add a
`video.*` case that pins `vf_gram_base() == 0x3800 && vf_frame_ticks() == 59736` in
the video executable. (Low priority; no false pass today.)

### IN-02: Derivation helpers hardcode registry index 0 while the state derivation uses `st_profile_index()`

**File:** `tests/video/video_cases.h:161-165,166-182`; `tests/machine/machine_stic_params.c:273-274`
**Issue:** `sc_frame_ticks()` (`tests/state/state_util.c:146`) derives through
`st_profile_index()` (robust to registry order), but `vf_frame_ticks()`,
`vf_gram_base()` and `msp_shared_constants()` all index the tables with the literal
`0u` (`ivs_stic_params_get(0u)`, `ivs_profile_get(0u)`). This is harmless today
because `SC_PROFILE` is `0u` (`tests/stic/stic_cases.h:26`) and exactly one profile
is registered, but it is an inconsistent convention: the *same* derivation is
index-robust in one file and index-fixed in three. `msp_shared_constants` also
duplicates the frame-length relation already asserted for every profile by
`msp_unit_conversion` (`:69-71`); its only new content is the literal pins and the
GRAM scan.
**Fix:** Use `st_profile_index()` (or `SC_PROFILE`, documented as the index) in the
video helpers and in `msp_shared_constants`, so a future registry-order change moves
all derivations together. Keep the literal pins.

### IN-03: `HARNESS_FPS_DEN` is a dead macro

**File:** `tests/host/ivs_host_harness.c:74`
**Issue:** The phase changed this line to `#define HARNESS_FPS_DEN
HARNESS_NOMINAL_FRAME_TICKS`, but the macro is never referenced: the fps assertion
(`:412`) and the printed `av_info.fps_den` (`:425`) both use `av.nominal_frame_ticks`
directly. It was already defined-but-unused before this phase; the edit keeps it
dead. No warning fires (unused macros are not diagnosed), so it will persist.
**Fix:** Delete the macro, or use it in the assertion/print so the line is
load-bearing.

### IN-04: The deliberate-literals inventory is not exhaustive

**File:** `tests/machine/machine_stic_params.c:21-33`
**Issue:** The new comment asserts "The literals that remain are deliberate, each
with its one-line reason" and enumerates "the seven per-file frame literals
(VT_E, VS_F, VK_F, VCS_E0, VB_F, VF_E0) and the inline 59736u at
video_buffers.c:424". That enumeration covers the video families but omits the
inline `59736u` at `tests/video/video_mob.c:758` (`ivs_stic_frame_deliver(...,
59736u)`) and the state literals at `tests/state/state_save.c:864`
(`3u * 59736u + 4000u`) and `tests/state/state_invariants.c:180`. A reader trusting
the "seven ... and the inline" wording would believe the list is complete.
**Fix:** Add the omitted literal sites to the enumeration (or reword to "the
remaining literals include ...", making clear the list is representative).

### IN-05: GRAM-06's registered mechanism proves the gating fix's liveness, not the requirement's stated determinism/performance claim

**File:** `data/expected/important-gates.ids:1286-1288`
**Issue:** The only important-gates row for GRAM-06 is
`stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06`. GRAM-06's stated
claim (`.planning/REQUIREMENTS.md`) is "the digest-asserted benchmark and the
snapshot/digest checks pass; no determinism or performance regression." The
selector-2 old-close judge proves the *GRM access-gating* fix is non-vacuous — it
exercises neither the benchmark nor the snapshot/digest determinism checks. The
phase's actual determinism evidence (the strengthened
`state.restore.roundtrip-fixed-point` guard and `machine.stic.params.shared-constants`)
is not the registered row. The row is defensible as the phase's "liveness stand-in"
(the roadmap's Phase 62 line lists one), and the important-gates step only checks
set membership, not semantics, so the gate is green; but the row registers a
mechanism that does not exercise the requirement's own claim.
**Fix:** (Judgment call, not a code defect.) Either point the GRAM-06 row at a
mechanism that exercises the determinism claim, or record in the row's comment why
the liveness stand-in is the chosen evidence for this phase-level requirement, so a
future reader does not assume the determinism checks are covered by this row.

---

_Reviewed: 2026-12-09_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
