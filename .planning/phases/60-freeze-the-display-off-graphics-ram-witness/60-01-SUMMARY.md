---
phase: 60-freeze-the-display-off-graphics-ram-witness
plan: 01
subsystem: video
tags: [stic, gram, graphics-ram, diag-gram-1, ivs_asm, ivs_pack, witness]

requires:
  - phase: 59
    provides: the boot stub contract 1 and the STIC frame timeline the witness spins against
provides:
  - the project-authored display-off GRAM witness (diag-gram-1) and its display-on twin
  - the frozen hand derivation with the pre-run expectations and layer order
  - the old-core scratch determination Exit A (drop reproduced, no tuning)
  - the rights-clean fixture manifest, listings and build-graph registration
affects: [61, 62, 63]

actuals:
  tokens: 9381
  tasks: 2
  commits: 3
  plan_head_before: 0b1fafe601f0daf47cdc3d1560d5ce0c57812145
  plan_head_after: b7af14f06aaee35752116efd3dea0ff40efd1244

tech-stack:
  added: []
  patterns: [display-off out-of-window GRAM witness, display-on twin control, frozen derivation before the first run]

key-files:
  created:
    - fixtures/FX-diag-gram-1/diag-gram-1.asm
    - fixtures/FX-diag-gram-1/diag-gram-1-twin.asm
    - fixtures/FX-diag-gram-1/diag-gram-1.listing.txt
    - fixtures/FX-diag-gram-1/diag-gram-1-twin.listing.txt
    - fixtures/FX-diag-gram-1/manifest.json
    - docs/video/diag-gram-1-derivation.md
  modified:
    - data/expected/fixtures.ids
    - data/expected/listings.ids
    - data/expected/tests/asm.ids
    - data/expected/tests/pack.ids
    - tools/pack/CMakeLists.txt

key-decisions:
  - "Exit A: the old core drops the display-off out-of-window GRAM write; the positive fails the frozen mem 38D0 == 0080 assert with got 0000."
  - "The GRAM address is loaded with SDBD + MVII into R2 and stored with MVO@, because the direct address word is a 10-bit decle."
  - "Defer the blocked-write counter to 60-03's in-process stic.disc.gram-store; the runner report does not expose it."
  - "The twin's frame-0 display adds STIC bus-grant steals, so its halt lands later; only the observation bound was widened."

patterns-established:
  - "Witness freeze: commit the hand derivation before the first run, then append the scratch observation without editing a frozen value."

requirements-completed: [GRAM-01, GRAM-02]

coverage:
  - id: D1
    description: "Positive display-off GRAM witness committed and assembled"
    requirement: GRAM-01
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^asm$' (asm.regen-diag-gram-1)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Frozen derivation predates the first run and names the layer order"
    requirement: GRAM-02
    verification:
      - kind: other
        ref: "docs/video/diag-gram-1-derivation.md sections (c) and (d); commit a06c9559 precedes the first run"
        status: pass
    human_judgment: true
    rationale: "Whether the pre-run derivation is genuinely independent of the run is a judgment the verifier must confirm by reading the commit order."
  - id: D3
    description: "Old-core scratch determination (Exit A) recorded without tuning"
    requirement: GRAM-02
    verification:
      - kind: e2e
        ref: "ivs-run throwaway scenario: mem 38D0 == 0080 got 0000 at 60736; observation scenario passes with 0000"
        status: pass
    human_judgment: false
  - id: D4
    description: "Rights-clean manifest, listings and build rows; clean dev build produces both IVSCs"
    requirement: GRAM-01
    verification:
      - kind: unit
        ref: "manifests.cmake and listing.sh pass; ctest -R '^pack$' passes; build/dev/images/diag-gram-1{,-twin}.ivsc produced"
        status: pass
    human_judgment: false

duration: 14min
completed: 2026-12-09
status: complete
---

# Phase 60 Plan 01: Freeze the Display-Off Graphics-RAM Witness Summary

**Authored the project-owned display-off GRAM witness and its display-on twin, froze the hand derivation before the first run, and reproduced the dropped out-of-window write on the old core (Exit A)**

## Performance

- **Duration:** 14 min
- **Started:** 2026-12-09T21:50:24Z
- **Completed:** 2026-12-09T22:04:47Z
- **Tasks:** 2
- **Files modified:** 11

## Accomplishments
- The positive guest writes GRAM card 26 row 0 (`$38D0 = $0080`) in frame 0 with the display latch clear and past the modeled graphics-memory window, strobes `$0020` inside frame 1's register window, and references the card from BACKTAB word 0 (`$0200 = $08D1`); it marks `$02F0 = $03C5` and halts.
- The display-on twin performs the same out-of-window write with the display enabled before it (and keeps the frame-1 strobe), isolating the display-off condition.
- `docs/video/diag-gram-1-derivation.md` was committed (a06c9559) before the first run with the frozen expectations and the layer order; the scratch observation was appended as section (f) without editing a frozen value.
- Exit A is established honestly: the positive fails the frozen `mem 38D0 == 0080` at 60,736 ticks with `got 0000`, the first runner-observable disagreeing layer is the GRAM word, and the twin drops on the old core as its own frozen expectation.
- The fixture is rights-clean (MIT, author-attested, release-allowed), both listings are byte-regenerable, and `ivs_images` produces both IVSCs in a clean dev build.

## Task Commits

Each task was committed atomically:

1. **Task 1: Author the witness programs and the frozen derivation, then scratch-reproduce the drop** - `a06c9559` + `6622f518` (docs, feat)
2. **Task 2: Freeze the listings and manifest, register the fixture** - `b7af14f0` (feat)

**Plan metadata:** docs commit appended after this SUMMARY (see final metadata commit).

## Files Created/Modified
- `fixtures/FX-diag-gram-1/diag-gram-1.asm` - the positive guest (boot stub contract 1)
- `fixtures/FX-diag-gram-1/diag-gram-1-twin.asm` - the display-on twin control
- `fixtures/FX-diag-gram-1/diag-gram-1.listing.txt`, `diag-gram-1-twin.listing.txt` - generated listings, committed unedited
- `fixtures/FX-diag-gram-1/manifest.json` - rights-clean recipe (ivs_asm + ivs_pack, digests, MIT, author-attested)
- `docs/video/diag-gram-1-derivation.md` - frozen expectations, timing, layer order, D60-08 limbs, observation
- `data/expected/fixtures.ids`, `data/expected/listings.ids`, `data/expected/tests/asm.ids`, `data/expected/tests/pack.ids` - exact inventory rows
- `tools/pack/CMakeLists.txt` - both IVSC image rules and the `ivs_images` dependencies

## Decisions Made
- Exit A, not Exit B: the positive guest does not pass on the old core; the drop is reproduced.
- The GRAM store uses `SDBD; MVII #$38D0, R2; MVO@ R0, R2` because the direct address word is a 10-bit decle; timing was recomputed before the first run.
- The blocked-write counter expectation (1) is frozen in the derivation but deferred to 60-03's in-process `stic.disc.gram-store`, which reads it through `ivs_machine_stic_state`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Direct `MVO` to `$38D0` was refused by `ivs_asm`**
- **Found during:** Task 1 (authoring the guests)
- **Issue:** `ivs_asm` refuses `MVO R0, $38D0` (`asm-direct-range`: direct address above 03FF), because the direct address word is a 10-bit decle.
- **Fix:** Loaded the GRAM address with `SDBD; MVII #$38D0, R2` and stored with `MVO@ R0, R2`; recomputed the stamp table (indirect writes stamp at offset 4) and recorded the pre-run correction in the derivation. Frozen expectation values did not change.
- **Files modified:** both `.asm` sources, `docs/video/diag-gram-1-derivation.md`
- **Verification:** both sources assemble and pack; the derivation states the correction predates the first run.
- **Committed in:** `6622f518` (Task 1 commit)

---

**Total deviations:** 1 auto-fixed (blocking)
**Impact on plan:** Necessary to assemble at all; no scope change, no guest tuning, no expectation change.

## Issues Encountered
- The modeled CPU does not advance in pure instruction cycles: the STIC bus windows cost grant/release units, so the guest stops later than a naive cycle count (positive halt at 125,436 ticks; twin at 131,196 because its displayed frame 0 adds windows). This is expected deterministic bus timing, not a guest defect. The positive's frozen stops (60,736 and 75,000) stay clear of the drift; the twin's throwaway observation bound was widened to 160,000 ticks for the read only. No guest value changed.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- Exit A is recorded: Phases 61-63 stay live.
- The unfixed split remains visible: under the shipped policy the counter and the store both drop; the `open-while-blank` alternate would have the counter report open while the store still drops (D60-08).
- The in-process `stic.disc.gram-store` case (60-03) must read both `mem.gram[]` and `stic.blocked_writes`; the runner cannot observe the counter.

## Self-Check: PASSED

- All six created files exist; commits a06c9559, 6622f518 and b7af14f0 are ancestors of HEAD.
- `ctest --preset dev -R '^(asm|pack)$'` passes; the manifests and listing checkers pass; a clean dev build produces both IVSCs.

---
*Phase: 60-freeze-the-display-off-graphics-ram-witness*
*Completed: 2026-12-09*
