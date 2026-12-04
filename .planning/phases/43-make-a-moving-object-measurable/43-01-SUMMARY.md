---
phase: 43-make-a-moving-object-measurable
plan: "01"
subsystem: testing
tags: [cp1610, stic-mob, ivss, runner-process, ctest, fixture-manifests]

# Dependency graph
requires:
  - phase: 42-resolve-fixture-release-use
    provides: Rights-cleared fixture manifest conventions and source archive permissions
provides:
  - Original two-MOB collision objective with an input schedule and raw-pixel predicates
  - Build-only source assembly and IVSC in both preset image trees
  - Same-judge response, rendering, and score suppressions in runner-process
affects: [Phase 43 registry integration, runner-process inventory]

# Actuals (#2632), measured over the realized task diff (25,998 chars / 4).
actuals:
  tokens: 6500
  tasks: 2
  commits: 2
commits: 2
plan_head_before: 269138d377ada7fb0bff19391e542883aab6d731
plan_head_after: 8ecf7c4e78ba9f0a666da5a6e860cfcc9e8cc211

# Tech tracking
tech-stack:
  added: []
  patterns:
    - Build the cartridge from tracked source into the preset build tree using existing assembler and packer targets
    - Reuse one canonical scenario for the positive run and isolated source-only negative controls

key-files:
  created:
    - fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm
    - fixtures/FX-mob-collision-objective-1/manifest.json
    - data/scenarios/mob-collision-objective.ivss
    - fixtures/FX-mob-collision-scenario-1/manifest.json
  modified:
    - data/expected/fixtures.ids
    - tools/pack/CMakeLists.txt
    - tests/runner-process-tap.sh
    - data/expected/runner-scenarios.ids
    - data/expected/tests/runner-process.ids

key-decisions:
  - "Keep the selected profile and runner unchanged; its MOB-X read mask is zero, so guest RAM records the low byte of the exact X word written and raw pixels independently prove rendered movement."
  - "Keep the objective's source and schedule as the only committed fixture outputs; generate listings, cartridges, reports, and stand-ins in build or task scratch directories."

patterns-established:
  - "Each source stand-in changes one unique assembly line, rebuilds through the project tools, and must produce different packed bytes."
  - "The negative judge compares complete assertion status sets, including later not-run assertions, as well as outcome, exit, input liveness, and frame counts."

# PLAY-03 remains Active until the Phase 43 registry completion boundary (43-05).
requirements-completed: []
coverage:
  - id: D1
    description: "A rights-cleared authored MOB objective records input response, guest position, collision, score, and displayed raw pixels."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "runner-process scenario mob-collision-objective; dev and release CTest"
        status: pass
    human_judgment: false
  - id: D2
    description: "The same runner path rejects isolated input-response, rendered-motion, and collision-to-score suppressions."
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "runner-process judge mob-collision-objective; dev and release TAP evidence"
        status: pass
    human_judgment: false

# Metrics
duration: 42min
completed: 2026-12-03
status: complete
---

# Phase 43 Plan 01: Make a Moving Object Measurable Summary

**An authored CP-1610 MOB collision objective now builds in both presets and proves input, movement, collision, and score through the existing process suite.**

## Performance

- **Duration:** 42 minutes
- **Started:** 2026-12-04T03:31:34Z
- **Completed:** 2026-12-04T04:13:04Z (23:13:04 EST on 2026-12-03)
- **Tasks:** 2
- **Files modified:** 9

## Accomplishments

- Added a project-authored two-object cartridge and canonical IVSS schedule for profile `intv-2609-ntsc-family-p1`. It consumes KEY_3 and neutral input (2/2 events), records guest MOB1 X changing from 60 to 44, observes C0 changing from 0 to 2, and records score 0 to 1. Raw pixels show color 5 at `(58,40)` on displayed frame 1 and `(42,40)` on frame 3, with color 1 at the old position on frame 3.
- Added separate author-attested MIT manifests for the assembly and schedule. Manifest preflight passed with 15 manifests, 12 effective-yes, 3 effective-no, and 24 rights rows (3 cleared).
- Added the existing `ivs_images` build rule to assemble and pack the tracked source into each preset's `images` directory. The runner-process judge uses the exact positive report and three isolated source changes; all three packed images differed from the canonical image.
- Recorded inventory deltas: fixtures 13 → 15 manifests; scenarios 37 → 38; runner-process IDs 194 → 196; total expected IDs 2,589 → 2,591 per preset (5,178 → 5,182 across dev and release). The 22-suite inventory retained all prior rows, with no new skips or removals.

## Verification Results

- **Task 1 fresh direct run:** passed with exit 0, 2/2 input events consumed, five video slots, all 21 assertions passing at 150,000, 260,000, and 320,000 ticks. Manifest preflight passed.
- **Task 1 post-commit dev sample:** runner-process passed in 34.54 seconds.
- **Task 2 dev:** `cmake --preset dev`, full dev build, and runner-process passed in 35.74 seconds. Scenario and judge TAP IDs appeared once; response suppression failed only 2.9 (`0000`), rendering suppression failed only 2.13 (`1`), and score suppression failed only 3.20 (`0000`).
- **Task 2 release:** `cmake --preset release`, full release build, and runner-process passed in 19.21 seconds with the same positive and negative results.
- **Post-commit dev quick sample:** runner-process passed in 42.60 seconds; both new TAP IDs and all three named failure comments were present.
- Inventory comparison against the frozen Phase 43 baseline found only the planned scenario row and two planned runner-process IDs. `sh -n tests/runner-process-tap.sh` and `git diff --check` passed.
- The generated listing, IVSC, reports, and variant files stayed under preset build directories or task-local temporary scratch. The full wave gate is run by the phase orchestrator after integration.

## Task Commits

1. **Task 1: Run the authored input-to-collision objective on the real runner** — `2281f9ad` (`feat`)
2. **Task 2: Exercise the positive objective and three suppressions in the existing process suite** — `8ecf7c4e` (`feat`)

## Files Created/Modified

- `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm` — original CP-1610 program with independent input-response, movement, collision, and score paths.
- `fixtures/FX-mob-collision-objective-1/manifest.json` — author attestation, tool recipe, digests, and allowed uses for the cartridge source.
- `data/scenarios/mob-collision-objective.ivss` — fixed input times, checkpoints, guest state assertions, and raw-pixel assertions.
- `fixtures/FX-mob-collision-scenario-1/manifest.json` — separate source and rights record for the hand-authored scenario.
- `data/expected/fixtures.ids`, `data/expected/runner-scenarios.ids`, and `data/expected/tests/runner-process.ids` — fixture and test inventory additions.
- `tools/pack/CMakeLists.txt` — per-preset assembly and packing command.
- `tests/runner-process-tap.sh` — positive report checks, three source stand-ins, exact failure/status checks, and named TAP evidence.

## Decisions Made

- The selected profile's MOB-X read mask is zero. The objective stores the low byte of the exact outgoing X register word in guest RAM; the independently asserted raw frame pixels prove that the object was actually drawn at both positions.
- Preserve the existing profile, runner, frame capture range, and 60-second watchdog. Keep generated images and all stand-ins out of tracked fixtures.
- Leave PLAY-03 Active; plans 43-02 through 43-05 own the registry integration and requirement completion boundary.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Preserve the planned MOB coordinate observable under the profile's zero read mask**
- **Found during:** Task 1
- **Issue:** Reading MOB1-X under the selected profile did not return its written coordinate because the register read mask is zero.
- **Fix:** Store the low byte of the exact outgoing X word in `V_MOB1_X`; retain raw displayed-frame pixels as an independent render observation.
- **Files modified:** `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm`, `data/scenarios/mob-collision-objective.ivss`
- **Verification:** The fixed assertions pass at both positions, and the rendering-suppressed image fails only assertion 2.13 while coordinate and collision predicates remain live.
- **Committed in:** `2281f9ad`

**2. [Rule 1 - Bug] Correct the flat-field background color bit**
- **Found during:** Task 1
- **Issue:** The initial BACKTAB word selected color zero rather than the planned flat color 1.
- **Fix:** Set the background color bit in the BACKTAB word to produce color 1.
- **Files modified:** `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm`
- **Verification:** The original run reports the expected old-position pixel as color 1 and the object pixels as color 5.
- **Committed in:** `2281f9ad`

**Total deviations:** 2 auto-fixed (one blocking implementation adjustment, one correctness fix). Both preserve the frozen profile and acceptance assertions.

## Issues Encountered

- A bare `ctest --preset dev -R runner-process` invocation lacked `IVS_TEST_OUT_DIR`; two existing report-handoff checks therefore failed. Re-running with a unique task-owned output directory passed. The Phase 43 runs used that required environment variable in both presets.
- The assembler rejects absolute input/output paths. The CMake rule invokes it from the repository root with relative source and build-tree output paths, matching its CLI contract.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

The source-built objective, positive process run, and three same-judge suppressions are ready for the remaining Phase 43 registry plans and the orchestrator's full-wave gate. No manual verification is assigned to this plan. PLAY-03 remains Active until its registry completion boundary.

---
*Phase: 43-make-a-moving-object-measurable*
*Plan: 01*
*Completed: 2026-12-03*

## Self-Check: PASSED

- Summary file exists at the plan output path.
- Both task commits are ancestors of the current plan head.
- Commit count and plan head fields match the persisted plan ledger.
