---
phase: 55-launch-a-project-owned-demo-without-content
plan: '03'
subsystem: emulator-host
tags: [libretro, no-content, metadata, demo, packaging]
requires:
  - phase: 55-launch-a-project-owned-demo-without-content
    provides: exact-NULL generated Lamp Tone launch, direct reload, and build-tree metadata template
provides:
  - True runtime SET_SUPPORT_NO_GAME announcement observed before initialization
  - Generated .info metadata pinned true beside the build-only module
  - Consumer documentation and registered evidence for DEMO-01 through DEMO-03
affects: [DEMO-01, DEMO-02, DEMO-03, libretro, important-gates]
actuals:
  tokens: 2726.75
  tasks: 3
  commits: 4
plan_head_before: 2603355a1e747b9936950fcab050c88ffc59bcf0
plan_head_after: f3e648fa898cecc8c089a9d21de3d6847e057544
commits: 4
tech-stack:
  added: []
  patterns:
    - Send the ABI capability only through retro_set_environment and verify its bool before init or load
    - Track frontend metadata as a template and consume the generated same-stem build-tree copy
    - Register evidence through existing runner-process judges and important-gates
key-files:
  created:
    - .planning/phases/55-launch-a-project-owned-demo-without-content/deferred-items.md
  modified:
    - host/libretro/ivs_libretro.c
    - host/libretro/ivs_libretro.h
    - host/libretro/ivs_retro_libretro.info.in
    - tests/ivs_libretro_probe.c
    - data/expected/libretro-info.ids
    - docs/libretro.md
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md
key-decisions:
  - Call SET_SUPPORT_NO_GAME with a true bool from retro_set_environment, and observe it before retro_init in the dynamic probe.
  - Keep both the module and generated .info build-only; the source archive contains only the tracked template.
  - Reuse existing runner judges and gate steps, with no package, release, version, tag, claim, or CI changes.
requirements-completed: [DEMO-01, DEMO-02, DEMO-03]
coverage:
  - id: D1
    description: The real module advertises no-content support before init and the exact-NULL Lamp Tone lifecycle produces bounded input-sensitive output.
    requirement: DEMO-01
    verification:
      - kind: integration
        ref: ctest --preset dev -R '^runner-process$' with IVS_TEST_OUT_DIR set; runner-process.libretro.lamp-tone-no-content
        status: pass
      - kind: integration
        ref: ctest --preset dev; 22 of 22 tests passed
        status: pass
    human_judgment: false
  - id: D2
    description: Generated demo fixtures and in-memory zero GROM launch without file or system-directory access; the same judge rejects injected access.
    requirement: DEMO-02
    verification:
      - kind: integration
        ref: runner-process.libretro.lamp-tone-no-files and runner-process.judge.libretro-demo-access
        status: pass
    human_judgment: false
  - id: D3
    description: Ordinary IVSC reloads, named refusals, metadata pins, source archive membership, and exact staged install membership remain covered.
    requirement: DEMO-03
    verification:
      - kind: integration
        ref: runner-process.libretro.lamp-tone-content-reload, runner-process.judge.libretro-refusal-matrix, and runner-process.judge.libretro-info
        status: pass
      - kind: other
        ref: git archive HEAD -- host/libretro; one .info.in template and no runtime pair members
        status: pass
      - kind: other
        ref: tools/gate.sh pkg-install exact inventory comparison
        status: pass
    human_judgment: false
duration: 35m 35s
completed: 2026-12-07
status: complete
---

# Phase 55 Plan 03: Launch a Project-Owned Demo Without Content Summary

**The build-only libretro module now advertises true no-content support, pins its generated frontend metadata to that behavior, and documents the synthetic Lamp Tone launch.**

## Performance

- **Duration:** 35 minutes 35 seconds
- **Started:** 2026-12-07T02:03:45Z
- **Completed:** 2026-12-07T02:39:20Z
- **Tasks:** 3
- **Files modified:** 10

## Accomplishments

- Added `IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME = 18`; `retro_set_environment` now sends a real true `bool`. The dynamic probe records exactly one valid true announcement before `retro_init`, then exercises the same exact-NULL launch and reload.
- Set `supports_no_game` true in the generated `.info` template and its existing expected-value pin. All other metadata pins remain unchanged; the live metadata judge passed all 17 keys with no unknown keys.
- Documented the generated module and `.info` pair in the preset build tree, the fixture provenance, first-joypad controls, and the synthetic evidence limits. Kept both artifacts out of install and release inventories.
- Registered DEMO-01/02/03 against existing output, access, refusal, and metadata judges. Recomputed the important-gates inventory to 175 gate names and 517 rows, then marked all three requirements complete.

## TDD Evidence

- **RED:** Before changing the module callback, the focused runner's `runner-process.libretro.lamp-tone-no-content` target failed because it observed zero `SET_SUPPORT_NO_GAME` announcements before init. The TAP classifier returned `RED_EVIDENCE_OK`; the only other failed TAP item was the dependent `runner-process.libretro.cases` view, while ordinary content reload and all unrelated runner cases passed. The complete record is retained at `.gsd/tdd-evidence/55-03/probe-red.json`.
- **GREEN:** After implementation, the focused runner passed with `IVS_TEST_OUT_DIR` set. The callback report, exact-NULL reload, ordinary reload, metadata pin, and existing refusal controls passed.
- **Refactor:** None was needed.

## Verification

- `cmake --build --preset dev` passed.
- Focused `runner-process` passed after implementation and again after the documentation task. The existing AV case requires `IVS_TEST_OUT_DIR`; the report directories were task-owned temporary paths.
- Wave-boundary `ctest --preset dev --output-on-failure` passed **22/22** tests in 54.04 seconds.
- `tools/check/steps/important-gates.sh` passed with `gates=175 lines=517`; matching named output tokens were observed for demo output, file access, refusal matrix, and metadata.
- The source archive from the committed tree contained exactly one `host/libretro/ivs_retro_libretro.info.in` and zero `.info`, `.so`, or `.dylib` runtime members.
- The gate's staged install inventory check passed with the existing exact inventory; the module and runtime `.info` remain absent from install membership.
- `sh tools/gate.sh` ran all producers and controls, including the updated registry and install checks, but returned **FAIL (36/38 steps)** on two pre-existing hygiene checks. The text scan, important-gates, build, CTest, and package/install checks passed. Details are in `deferred-items.md`.
- Product diff inspection confirmed no install or release rules, package inventory, version, tag, claim ledger, CI lane, or gate step changed.

## Task Commits

1. **Task 55-03-01 RED** — `33c167e9` (`test(55-03): add failing test for no-game capability advertisement`)
2. **Task 55-03-01 GREEN** — `48a5c830` (`feat(55-03): advertise no-game support and pin metadata`)
3. **Task 55-03-02** — `57f50200` (`docs(55-03): document no-content demo and build artifacts`)
4. **Task 55-03-03** — `f3e648fa` (`docs(55-03): register demo evidence and complete requirements`)

## Files Created/Modified

- `host/libretro/ivs_libretro.h`, `host/libretro/ivs_libretro.c`, and `tests/ivs_libretro_probe.c` — define, send, and observe the true capability before initialization.
- `host/libretro/ivs_retro_libretro.info.in` and `data/expected/libretro-info.ids` — align generated metadata and its pin.
- `docs/libretro.md` — show the build-tree pair, demo route, fixtures, controls, and evidence scope.
- `data/expected/important-gates.ids`, `data/expected/important-gates-count.ids`, and `.planning/REQUIREMENTS.md` — register exercised controls, pin measured counts, and complete the three requirement statuses together.
- `deferred-items.md` — record unrelated pre-existing hygiene findings from the local gate.

## Decisions Made

- The capability callback is installed and checked before `retro_init`, matching the ABI's `retro_set_environment` lifecycle requirement.
- The generated `.info` remains a build-tree sibling. The tracked source artifact is the `.info.in` template.
- The phase reuses existing runner judges and gate steps; it adds no install/release membership or compatibility claims.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Updated the metadata explanation alongside the truthful capability value.**
- **Found during:** Task 55-03-01
- **Issue:** The template comment said no-content support was false because an empty cartridge is refused; that explanation became false after the generated demo path was added in 55-02.
- **Fix:** Updated the comment to describe the exact-NULL generated-demo path while changing only the `supports_no_game` metadata value.
- **Files modified:** `host/libretro/ivs_retro_libretro.info.in`
- **Verification:** Metadata checker passed all 17 pinned keys; the real module's callback and exact-NULL launch passed.
- **Committed in:** `48a5c830`

**2. [Rule 3 - Blocking check] Added the project non-claim annotation to the demo capability sentence.**
- **Found during:** Task 55-03-02
- **Issue:** The text scanner treated the word `supports` as an untagged claim word.
- **Fix:** Added `[nc]` on the same line and reran the text step successfully.
- **Files modified:** `docs/libretro.md`
- **Verification:** `-- text pass docs=69 claim-refs=27`; the full gate's text step passed.
- **Committed in:** `57f50200`

**Total deviations:** 2 auto-fixed (Rule 1, Rule 3)
**Impact on plan:** Documentation and metadata now agree with the tested behavior; no product or release scope was added.

## Issues Encountered

- The first focused GREEN run omitted `IVS_TEST_OUT_DIR`; the existing AV comparison then failed because it had no runner report. Rerunning the same suite with a task-owned report directory passed.
- The full local gate reports pre-existing absolute GSD references in phase plan documents and a pre-existing history hygiene finding. These are outside this plan's product changes and are recorded in `deferred-items.md`.

## User Setup Required

None.

## Cleanup

- Removed task-owned `/tmp/g55-03-*` build, report, registry, and archive scratch directories. Temporary archive and text-check directories were removed by their traps.
- Retained the classifier-validated RED record under the ignored `.gsd/tdd-evidence/55-03/` directory as required TDD evidence.
- All tool-managed CTest and gate sessions exited. The sandbox denied OS process listing (`ps: operation not permitted`); no Docker or external GUI process was started.
- Verified one worktree, no stashes, no remaining task scratch directories, and only the pre-existing dirty `.planning/config.json` and `.planning/state.json` remain uncommitted.

## Next Phase Readiness

DEMO-01, DEMO-02, and DEMO-03 are complete and their evidence is registered. Phase-level verification and review can proceed; the existing gate hygiene findings remain deferred.

## Self-Check: PASSED

- Summary file exists at the scoped phase path.
- All four task commits are ancestors of the current HEAD.
- The only unrelated dirty files are the pre-existing `.planning/config.json` and `.planning/state.json`.
