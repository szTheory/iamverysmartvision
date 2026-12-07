---
phase: 55-launch-a-project-owned-demo-without-content
plan: "01"
subsystem: testing
tags: [libretro, ctest, runner-process, xrgb8888, no-content]

requires: []
provides:
  - Test-only output and no-file judges with live ordinary-content baseline evidence
affects: [phase-55-plan-02, DEMO-01, DEMO-02, DEMO-03]

actuals:
  tokens: 11286
  tasks: 2
  commits: 2
commits: 2
plan_head_before: ae5509fc9229ca325c5cadc83337b7a94f42153d
plan_head_after: 7d97acdec3908c55680a12332fb783a8d4de6c76

tech-stack:
  added: []
  patterns:
    - Shared pitch-aware callback judge for ABI-shaped stand-ins and the live ordinary module
    - Independent file-call and frontend system-directory counters with named negative controls

key-files:
  created: []
  modified:
    - tests/ivs_libretro_probe.c
    - tests/ivs_libretro_refusals.c
    - tests/runner-process-tap.sh
    - data/expected/tests/runner-process.ids

key-decisions:
  - Keep adapter source and module metadata unchanged until the test-only feasibility gate passes.
  - Record exact-NULL after-unload lifecycle behavior separately from the fresh-load named refusal.

patterns-established:
  - Positive and negative frontend observations run through the existing runner-process watchdog.
  - Evidence tokens follow each accepted libretro TAP result so the existing cases view can measure coverage.

requirements-completed: []
coverage:
  - id: D1
    description: The existing runner judges positive and negative output/access controls and the unchanged ordinary module's Lamp Tone witness.
    verification:
      - kind: integration
        ref: "IVS_TEST_OUT_DIR=<task-owned temp dir> ctest --preset dev -R '^runner-process$'"
        status: pass
      - kind: integration
        ref: "IVS_TEST_OUT_DIR=<task-owned temp dir> ctest --preset dev"
        status: pass
    human_judgment: false

duration: 43m 26s
completed: 2026-12-06
status: complete
---

# Phase 55 Plan 01: Test-Only No-Content Feasibility Summary

**The existing fake frontend and source-included harness distinguish Lamp Tone output, input response, and no-file refusals without production edits.**

## Performance

- **Duration:** 43m 26s
- **Started:** 2026-12-07T00:32:08Z
- **Completed:** 2026-12-07T01:15:34Z
- **Tasks:** 2
- **Files modified:** 4 plan-scoped test files
- **Focused runner:** 34.90 seconds for the final passing `runner-process` CTest
- **Wave suite:** 52.11 seconds; all 22 CTest tests passed

## Gate Disposition

**PASS.** The output and access judges accept the positive witnesses and reject every specified negative control for its named reason. The unchanged module passes the ordinary Lamp Tone oracle, and a fresh exact-NULL launch reaches the current named refusal. No `55-NO-GO.md` was created; Plan 55-02 may proceed.

## Accomplishments

- Added a bounded, pitch-aware output observer shared by the positive stand-in and live ordinary module. It checks 159×96 geometry, exact XRGB samples, idle and held witnesses, KEY_1 sampling, and no more than eleven callbacks.
- Proved the output judge accepts the padded-pitch positive stand-in and rejects blank, suppressed-video, and stuck-idle controls as `libretro-demo-output-blank`, `libretro-demo-output-missing`, and `libretro-demo-output-input-transition`.
- Proved the zero-access judge accepts 0 file calls / 0 directory queries and rejects an intercepted stat (1 call) and an independent system-directory query (1 query).
- Proved the ordinary project IVSC launch through the unchanged module: 11 callbacks, four KEY_1 samples, idle samples `002222AA,002222AA,00000000`, held samples `00AA2222,002222AA,00000000`, one system-directory query, and the existing missing-GROM log.
- Proved a non-null game with a null path keeps the exact `no content path was named` refusal with 0 intercepted file calls, 0 directory queries, and 0 video callbacks.
- Recorded fresh-load exact-NULL fail-first evidence: the current module refuses with `no content path was named`, 0 directory queries, no firmware-path log, and no video callback.

## Direct Reload Baseline for Plan 55-02

The probe performs ordinary load, eleven runs, unload, then an exact-NULL load in the same module session after one `retro_init()`. The unchanged adapter currently returns `retro_init has not created an instance` on that post-unload call, before it reaches the no-content path check. This is distinct from the fresh-load exact-NULL refusal above. Plan 55-02 must make unload followed by another load work without a second `retro_init()` and then pass the same output judge for the exact-NULL run.

## Task Commits

1. **Task 1: Establish the test-only feasibility gate** — `5e643b95` (`test`)
2. **Task 2: Prove the live observer through the unchanged adapter** — `7d97acde` (`test`)

## Files Created/Modified

- `tests/ivs_libretro_probe.c` — shared callback judge, stand-ins, live ordinary and exact-NULL observation modes.
- `tests/ivs_libretro_refusals.c` — separate system-directory counter and source-included null-path refusal observer.
- `tests/runner-process-tap.sh` — watchdog-backed judge, null-path, ordinary-output, and fail-first baseline cases.
- `data/expected/tests/runner-process.ids` — ordered evidence IDs and behavior descriptions.

## Verification

- `sh -n tests/runner-process-tap.sh` — passed.
- `git diff --check` — passed.
- `cmake --build --preset dev` — passed.
- `IVS_TEST_OUT_DIR=<task-owned temp dir> ctest --preset dev -R '^runner-process$'` — passed in 34.90 seconds.
- `IVS_TEST_OUT_DIR=<task-owned temp dir> ctest --preset dev` — passed, 22/22 tests, in 52.11 seconds.
- `host/libretro/ivs_libretro.c` and the module metadata remained byte-identical to the plan base.
- Task-owned temporary output directories were removed after each run; no disposable test tree remains.

## Deviations from Plan

### Scoped TDD applicability limitation

Both tasks create the observer and negative-control harness that constitute the test itself. Before that harness exists, invocations can fail only on missing CLI/setup behavior, which the canonical TDD rules classify as invalid RED evidence. No RED claim is made. The planned positive and negative controls, ordinary live oracle, and exact-NULL baselines were used as the acceptance evidence instead.

### Auto-fixed Issues

**1. [Rule 1 - Bug] Kept the libretro case evidence token in the required format**
- **Found during:** Task 2
- **Issue:** The ordinary live witness token initially omitted the `# --` prefix, so the existing `libretro-cases` view rejected it as missing.
- **Fix:** Emit the complete token immediately after the passing TAP result.
- **Files modified:** `tests/runner-process-tap.sh`
- **Verification:** The focused runner and full CTest suite passed after the correction.
- **Committed in:** `7d97acde`

## Issues Encountered

- The focused runner also compares module AV information against a runner report, so a direct invocation without `IVS_TEST_OUT_DIR` cannot satisfy its existing setup. The final focused and full-suite runs used a task-owned temporary output directory, which was removed afterward.
- The existing unload path destroys the module instance; the exact observed post-unload refusal is recorded above for Plan 55-02. No adapter change was allowed in this test-only plan.

## Requirements Status

`DEMO-01`, `DEMO-02`, and `DEMO-03` remain pending. This plan proves the test route and records baseline behavior; it does not ship the no-content demo or complete those phase requirements.

## Known Stubs

None. The new empty/null arguments are used only to issue the exact-NULL test request; they are not UI placeholders or unconnected production data.

## Threat Flags

None. The changes add test observers around existing callback, file, and environment seams and introduce no production endpoint or trust boundary.

## Self-Check: PASSED

The summary file exists, both task commits are ancestors of HEAD, and `git diff --check` reported no whitespace errors.
