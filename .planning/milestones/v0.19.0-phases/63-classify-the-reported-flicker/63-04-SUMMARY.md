---
phase: 63-classify-the-reported-flicker
plan: 04
subsystem: testing
tags: [video-suite, classifier, decision-rule, judges, flicker]

requires:
  - phase: 63
    provides: the hand-derived displayed vectors of the authored flicker guests (plan 63-01) that the classifier's schema names
provides:
  - tests/video/video_flicker.c, a pure vector-in/verdict-out flicker classifier
  - video.flicker.steady, the steady positive asserting pattern BCCC and flags none
  - video.judge.flicker-{extra-blank,dropped-frame,stalled-transition}, three controls that reject exactly their named flag
  - the sixteenth video-suite family and its four ids
affects: [63-05]

actuals:
  tokens: 3295
  tasks: 2
  commits: 2
  plan_head_before: 70b1b4c48f5f3d9a2d8e9b1ee7d83696098793f7
  plan_head_after: 458b60e48cfa3f7bd0e53fc8c1ba89df4bbeb652

tech-stack:
  added: []
  patterns:
    - "Pure vector-in/verdict-out classifier: fixed 64-entry arrays, a count-reject guard, no allocation and no file I/O"
    - "A judge runs the uncorrupted control first, then requires exactly its named flag; judge-vacuous and judge-wrong-reason are the literal failure tokens"

key-files:
  created:
    - tests/video/video_flicker.c
  modified:
    - tests/video/video_cases.h
    - tests/video/video_main.c
    - tests/CMakeLists.txt
    - data/expected/tests/video.ids

key-decisions:
  - "The classifier rejects a count above 64 before any array read; the bounded arrays and the count guard together close the out-of-range read path (T-63-10)."
  - "Each judge asserts the uncorrupted steady vector reports flags none before judging its corrupted vector, so a passing classifier is known to be live (T-63-11)."
  - "match is set only when an expected vector is supplied and every observed index agrees; the flags are a bitmask, one named bit per index rule."
  - "The flicker family is the sixteenth and last video section; no second family and no new add_test are added, so the suite stays within VIDEO_MAX_SECTIONS 16."

requirements-completed: []

coverage:
  - id: D1
    description: "A pure classifier maps an observed vector and an optional expected vector to counts, runs, transitions, first/last/terminal blank, a compact B/C/M pattern, a match verdict and named flags, with no allocation and no file I/O."
    requirement: FLK-04
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^video$' (video.flicker.steady)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Each of the three named controls is rejected by exactly its named flag after the uncorrupted control passes."
    requirement: FLK-04
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^video$' (video.judge.flicker-extra-blank, video.judge.flicker-dropped-frame, video.judge.flicker-stalled-transition)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The video suite stays within VIDEO_MAX_SECTIONS 16 with the flicker family as the sixteenth and only new family; the four ids are registered."
    requirement: FLK-04
    verification:
      - kind: integration
        ref: "sh tools/gate.sh (PASS steps=38/38, tests-missing=0)"
        status: pass
    human_judgment: false

duration: 25min
completed: 2026-12-10
status: complete
---

# Phase 63 Plan 04: The pure flicker classifier and its three named controls

**A bounded vector-in/verdict-out classifier turns a per-frame displayed vector into counts, runs, transitions and named flags, and its steady positive plus three judges make the decision rule executive and non-vacuous without adding a scenario, a dependency or a CI lane.**

## Performance

- **Duration:** ~25 min
- **Tasks:** 2
- **Files modified:** 5

## Accomplishments

- `tests/video/video_flicker.c` is a pure classifier over a fixed 64-entry observed vector and an optional expected vector. It reports `frames`, `blank`, `content`, `missing`, `blank_runs`, `content_runs`, `transitions`, `first_blank`, `last_blank`, `terminal_blank`, a NUL-terminated per-frame `pattern` (B/C/M), `match` and a `flags` bitmask. A count above 64 is refused before any array read; there is no allocation and no file I/O.
- The decision rule is applied per index in the fixed order: missing expected content -> `dropped-frame`; blank expected content with no later expected content -> `stalled-transition`; blank expected content with later expected content -> `extra-blank`; content expected blank -> `unexpected-content`; otherwise none.
- `video.flicker.steady` asserts the steady vector `blank,content,content,content` yields frames 4, blank 1, content 3, transitions 1, terminal-blank 0, pattern `BCCC`, match 1 and flags none.
- The three judges build `content,blank,content` / `content,missing,content` / `content,blank,blank` against their expected vectors and require exactly `extra-blank`, `dropped-frame` and `stalled-transition` respectively, each after the uncorrupted steady control reports flags none.
- The flicker family is wired as the sixteenth video section through the `video_cases.h` extern pair, one `video_add` call and one `IVS_VIDEO_TEST_SOURCES` entry; all four ids are registered in `data/expected/tests/video.ids` in their commits.

## Task Commits

1. **Task 1:** `918bffad` (feat) — the classifier, the steady positive, the suite wiring and `video.flicker.steady`.
2. **Task 2:** `458b60e4` (feat) — the three named judges and the three judge ids.

## Files Created/Modified

- `tests/video/video_flicker.c` — the classifier, the steady positive, the control helper, the flag helper and the three judges.
- `tests/video/video_cases.h` — the `ivs_video_flicker_cases` / `_count` extern pair.
- `tests/video/video_main.c` — the sixteenth `video_add` call.
- `tests/CMakeLists.txt` — `video/video_flicker.c` in `IVS_VIDEO_TEST_SOURCES` (no new `add_test`).
- `data/expected/tests/video.ids` — four flicker ids with their plan comments.

## Decisions Made

- `first_blank`/`last_blank` are indices with `-1` when no blank exists; `terminal_blank` is the one-past-the-end predicate. This matches the schema names and gives the judges exact integers.
- `match` is meaningful only when `has_expected` is set; without an expected vector it stays 0 and no flags are computed.
- FLK-04 remains Pending in `REQUIREMENTS.md`: the important-gates rows for the three judge ids are added by plan 63-05 alongside the decision record, and a Complete requirement with no row would fail `important-gates-complete-uncovered`. The evidence here is the executable controls; the registration that makes FLK-04 complete lands with 63-05.

## Deviations from Plan

None - plan executed exactly as written.

## Issues Encountered

None. The dev and release `video` suites pass, and the full local gate is green (`steps=38/38`, `tests-missing=0`).

## User Setup Required

None - no external service configuration required. No package is installed, no new dependency or CI lane is added, and no scenario runtime is added.

## Next Phase Readiness

The classifier and its three controls are ready for plan 63-05 to cite: the decision record can reference `video.judge.flicker-*` for the three named controls, and the important-gates rows and the FLK-04 completion land there.

---
*Phase: 63-classify-the-reported-flicker*
*Completed: 2026-12-10*

## Self-Check: PASSED

All five files exist, both task commits (`918bffad`, `458b60e4`) are ancestors of HEAD, and the video suite passes on the dev and release presets.
