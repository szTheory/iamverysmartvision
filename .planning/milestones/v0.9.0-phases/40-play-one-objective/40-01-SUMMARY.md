---
phase: 40-play-one-objective
plan: "01"
subsystem: testing
tags: [intellivision, cp1610, ivss, fixture-provenance]
requires: []
provides:
  - Source-built Beacon Catch cartridge and bounded one-catch IVSS schedule
  - Independent program and scenario manifests with reproducible assembly registration
affects: [40-02, 41]
actuals:
  tokens: 10108.5
  tasks: 2
  commits: 3
plan_head_before: 88c47f3a8212555494cd46fb16cfa9a8440d1196
plan_head_after: 847bc79e4a1bd24aeebb3384c693c3f7f3d635d3
tech-stack:
  added: []
  patterns:
    - Committed source and exact generated listing build an image only under the preset build tree.
    - The IVSS schedule has its own recipe-null provenance manifest, separate from program source.
key-files:
  created:
    - data/scenarios/beacon-catch-objective.ivss
    - fixtures/FX-beacon-catch-1/beacon-catch.asm
    - fixtures/FX-beacon-catch-1/beacon-catch.listing.txt
    - fixtures/FX-beacon-catch-1/manifest.json
    - fixtures/FX-beacon-catch-scenario-1/manifest.json
  modified:
    - tools/pack/CMakeLists.txt
    - data/expected/fixtures.ids
    - data/expected/listings.ids
    - data/expected/tests/asm.ids
key-decisions:
  - "Keep the authored program and IVSS schedule in separate manifests; the direct schedule has recipe: null."
  - "Keep packed IVSC output in build/<preset>/images and judge state, input, raw video, PSG writes, and raw audio separately."
requirements-completed: [PLAY-02]
coverage:
  - id: D1
    description: "A player moves the catcher, catches the moving beacon once, sees the score marker, and triggers a short raw PSG tone in a bounded run."
    requirement: PLAY-02
    verification:
      - kind: e2e
        ref: "build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/beacon-catch-objective.ivss"
        status: pass
    human_judgment: false
  - id: D2
    description: "Program and scenario provenance validate, and the tracked listing regenerates byte for byte from the assembly source."
    requirement: PLAY-02
    verification:
      - kind: unit
        ref: "tools/check/steps/manifests.sh; tools/check/steps/listing.sh; tools/check/steps/files.sh"
        status: pass
      - kind: integration
        ref: "ctest --preset dev -R '^asm$' (asm.regen-ivs-beacon-catch-1)"
        status: pass
    human_judgment: false
duration: 19min
completed: 2026-12-02
status: complete
---

# Phase 40 Plan 40-01: Play one bounded catch through the source-built runner Summary

**Beacon Catch now builds from authored CP-1610 source and proves one timed catch, visible score, and a bounded PSG tone through the headless runner.**

## Performance

- **Duration:** 19 min
- **Started:** 2026-12-02T20:14:56-05:00
- **Completed:** 2026-12-02T20:34:14-05:00
- **Tasks:** 2
- **Files modified:** 9 plan-owned files

## Accomplishments

- Added the playable Beacon Catch assembly and exact generated listing. `ivs_images` packs `beacon-catch.ivsc` into `build/<preset>/images`; no image was added to version control.
- Added one bounded IVSS schedule with four distinct controller events, named state checkpoints, raw video marker predicates, PSG log predicates, and aligned raw audio samples.
- Added separate author-attested MIT manifests for the program and schedule, registered both fixture roles, and added byte-for-byte assembler regeneration coverage.

## Pre-run Derivation and Final Freeze

The final schedule digest was frozen as `1fd9df4ed2990e991f447e2a0347289ed353560e407b80bab9c2ca92c7cf56f1` before the successful direct run. It uses the profile's 59,736 master ticks per frame and 16-tick sample period. Events at 100,000/160,000/220,000/280,000 ticks select lane 1, release, press KEY_9 as the beacon arrives in lane 1, then release. The final 520,000-tick checkpoint lies after S8=477,888 and before S9=537,624, preserving the derived progress=8 and beacon-lane=0 state. The five run-to stops have actual overshoots 12, 20, 24, 28, and 28 ticks; the static CP-1610 bound is 56 ticks.

The final committed source, listing, and schedule hashes are respectively `75d709f8a5768e8c0d7135e940bee682d5b208f2c97cc64630d13b57bd9bd901`, `85965808410293a644a9fa6e818abaf00669ff8fca8fae83526d47af7b75fab4`, and `1fd9df4ed2990e991f447e2a0347289ed353560e407b80bab9c2ca92c7cf56f1`. The build-tree image was 850 bytes with SHA-256 `eb20435990aface1e8074f1d4724c40aa88007832a46742246bbeaf921d7b2a0`.

## Verification Results

- `cmake --build --preset dev --target ivs_asm ivs_run ivs_images` — passed; the source-built image was regenerated after the final source correction.
- Direct post-commit IVSS run — `outcome pass`; 56 assertions passed, 4/4 input events were consumed, video delivered 8 slots (startup slot 0 plus captured frames 1–7), raw audio delivered 32,501 samples, and the PSG log contained 8 records.
- Guest state reached one score and remained stable after release. The score write was recorded at PSG address 13/value `000F`/`cpu-write`; the shutoff was address 13/value `0000`/`cpu-write`. The derived sample at tick 320,000 read channel C=15; tick 480,000 read silence. These are separate report observations, not image/audio digests used as predicates.
- The visible catcher marker, moving beacon markers, final H title pixel at `(120,8)`, and score marker at `(123,24)` all passed. The distinct title and score pixels are assertions 55 and 56.
- Manifests preflight — `manifests=13`, `effective-yes=10`, `effective-no=3`, `rights=24`, `rights-cleared=3`. Listing preflight — 8 listings and 1,779 words. Files preflight — 3,471 listed paths and zero binaries.
- `ctest --preset dev -R '^asm$'` — passed: 57 executed, 0 skipped, 0 failed; `asm.regen-ivs-beacon-catch-1` passed.

## Pinned-Base Scope Check

The counts below were recomputed over noncomment inventory rows and compared with pinned base `60ac58b6d52d0125a5103892a871b191e44aedbe`. Protected inventories and `tools/check/controls` match that base exactly; the existing files preflight found no binary additions.

| Measure | Pinned base | After 40-01 |
|---|---:|---:|
| Gate-step IDs / registered controls / fault rows | 38 / 420 / 238 | 38 / 420 / 238 |
| Golden files / installed package files / listed binaries | 29 / 11 / 0 | 29 / 11 / 0 |
| Important-gate IDs / active rows | 173 / 511 | 173 / 511 |
| Claims (provisional / established) / handoffs | 29 (28 / 1) / 11 | 29 (28 / 1) / 11 |
| Fixture manifests / listing IDs | 11 / 7 | 13 / 8 |
| Assembler IDs / runner-process IDs | 56 / 193 | 57 / 193 |
| Registered runner scenarios / scenario pairs | 36 / 4 | 36 / 4 |
| Total test IDs / expected two-preset executions | 2,585 / 5,170 | 2,586 / 5,172 |

Only the planned two fixture manifests, one listing ID, and one assembler regeneration ID were added. Plan 40-02 remains responsible for registering the runner-process scenario and running the full dev/release gate.

## Task Commits

1. **Task 1: Play one bounded catch through the source-built runner path** — `f6736b77` (`feat`).
2. **Task 2: Make the playable fixture reproducible from tracked sources** — `d9c95f96` (`chore`).
3. **Task 1 correctness fix: render all twelve title cells and assert the final H** — `847bc79e` (`fix`).

The GSD documentation commit records this summary and the associated roadmap/state/requirement progress.

## Decisions Made

- Keep the source/listing and IVSS schedule in separate manifest records; the directly authored schedule has no build recipe.
- Keep generated images under the preset build tree and judge guest state, scheduled input, raw video, PSG writes, and raw audio through separate predicates.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Encode title cell words within the assembler's literal-data range**
- **Found during:** Task 1
- **Issue:** The assembler rejected title cell words above `$03FF`.
- **Fix:** Store card/color values below `$0400` in the table and add the GRAM select bit with an explicit SDBD immediate during initialization.
- **Files modified:** `fixtures/FX-beacon-catch-1/beacon-catch.asm`, `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt`
- **Verification:** Listing generation, build, direct scenario, and assembler suite passed.
- **Committed in:** `f6736b77`.

**2. [Rule 1 - Incorrect timing/capture checkpoint] Keep the settled state and delivered frame range consistent**
- **Found during:** Task 1
- **Issue:** The first bounded trace stopped after S9 and observed progress 9; after moving the final stop to S8, frame 8 had not yet been delivered.
- **Fix:** Source-level frame arithmetic set the stop to 520,000 between S8 and S9, limited capture to frames 1–7, accounted for startup slot 0, and moved the late title/score predicates to a delivered frame. No expected value was copied from runner output.
- **Files modified:** `data/scenarios/beacon-catch-objective.ivss`
- **Verification:** The re-frozen 56-assertion scenario passed with video count 8 and the derived S8 state.
- **Committed in:** `f6736b77`.

**3. [Rule 1 - Title rendering bug] Write the final H cell**
- **Found during:** Final source review after Task 2
- **Issue:** The title table had twelve cells but the initialization loop wrote eleven.
- **Fix:** Set the loop count to twelve and point the independent title assertion at the final H glyph. Refreshed the source/listing and scenario manifest digests.
- **Files modified:** `fixtures/FX-beacon-catch-1/beacon-catch.asm`, `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt`, `data/scenarios/beacon-catch-objective.ivss`, both fixture manifests.
- **Verification:** Post-commit direct run passed all 56 assertions, including H pixel `(120,8)` and separate score pixel `(123,24)`; manifests/listing/files preflights and all 57 assembler tests passed.
- **Committed in:** `847bc79e`.

**Total deviations:** 3 auto-fixed (Rule 1: 2; Rule 3: 1). No scope expansion.

## Next Phase Readiness

Plan 40-02 can now consume the committed source, listing, two manifest records, and frozen IVSS stand-ins. Their exact one-value edits and expected finding/assertion sets are recorded in the IVSS comments. No manual UI or physical-console step is needed. The full dev/release gate is still pending Plan 40-02, so the phase-level PLAY-02 requirement remains Active until that plan finishes.

## Self-Check: PASSED

- Summary and all nine plan-owned source/provenance files exist.
- Task commits `f6736b77`, `d9c95f96`, and `847bc79e` are ancestors of the current branch head.
- Final source, listing, and IVSS hashes match their committed manifest records.

---
*Phase: 40-play-one-objective*
*Completed: 2026-12-02*
