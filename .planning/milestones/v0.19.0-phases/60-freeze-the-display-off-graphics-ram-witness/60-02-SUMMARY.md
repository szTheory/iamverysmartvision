---
phase: 60-freeze-the-display-off-graphics-ram-witness
plan: 02
subsystem: video
tags: [stic, gram, graphics-ram, diag-gram-1, runner-process, mutant, witness]

requires:
  - phase: 60
    plan: 01
    provides: the authored diag-gram-1 positive and display-on twin images, their listings and the frozen derivation with the Exit A determination
provides:
  - the positive diag-gram-1-pass runner scenario, exit-keyed to Exit A, with the first failing assert pinned from the actual run
  - the display-on twin diag-gram-1-twin-drop scenario with drop-polarity asserts and outcome pass
  - the three named GRAM mutant controls (dropped-write, stall, wrong card) wired into runner-process
affects: [61, 63]

actuals:
  tokens: 3435
  tasks: 2
  commits: 2
  plan_head_before: ac5a406bb1deed6f3fcfe5215f16f62d21edbeda
  plan_head_after: 6d4e63132ec31306ee0227d4d862fd8c0115a19f

tech-stack:
  added: []
  patterns: [exit-keyed runner scenario, first-failing-assert expect-detail, explicit from-word mutant inventory, split-gate drop dominating the store layer]

key-files:
  created:
    - data/scenarios/diag-gram-1-pass.ivss
    - data/scenarios/diag-gram-1-twin-drop.ivss
    - data/expected/diag-mutations-gram.ids
  modified:
    - data/expected/runner-scenarios.ids
    - data/expected/tests/runner-process.ids
    - tests/runner-process-tap.sh

key-decisions:
  - "The positive scenario is keyed to Exit A: guest-fail 10, with `# expect-detail: assert=1 line=19 mem 38D0 == 0080 got 0000` pinned from the actual run (the open 60,736 gate reads the zeroed backing)."
  - "Under Exit A the split-gate drop dominates the store layer, so all three mutants first fail `mem 38D0 == 0080`; the three-way discrimination (mem / displayed / pixel) is deferred to the Phase 61 landing core (GRAM-05)."
  - "The twin's halt lands later than the positive's (131,196 vs 125,436 ticks) because its frame 0 is displayed and takes STIC bus windows, so the twin's halted bound is 140,000 ticks while the positive's is 130,000."

patterns-established:
  - "A witness scenario names its first failing assert in an `# expect-detail:` header line pinned from the actual run, not a guessed value."

requirements-completed: [GRAM-01, GRAM-02]

coverage:
  - id: D1
    description: "Positive diag-gram-1-pass scenario committed, registered, and reproducing the drop with the first failing assert named"
    requirement: GRAM-01
    verification:
      - kind: unit
        ref: "IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$' passes; ivs-run gives exit 10, detail assert=1 line=19 mem 38D0 == 0080 got 0000"
        status: pass
    human_judgment: false
  - id: D2
    description: "Display-on twin diag-gram-1-twin-drop scenario committed and green under the recorded Exit A"
    requirement: GRAM-02
    verification:
      - kind: unit
        ref: "ivs-run exit 0; runner-process.scenario.diag-gram-1-twin-drop passes in the suite"
        status: pass
    human_judgment: false
  - id: D3
    description: "Three named mutant controls actually first-fail the clause named in their row for the recorded exit"
    requirement: GRAM-02
    verification:
      - kind: unit
        ref: "manual ivs_pack --patch builds + ivs-run confirm each of GRAM-DROPPED, GRAM-STALL, GRAM-WRONG-CARD exits 10 with detail assert=1 line=19 mem 38D0 == 0080 got 0000"
        status: pass
    human_judgment: false

duration: 10min
completed: 2026-12-09
status: complete
---

# Phase 60 Plan 02: Freeze the Display-Off Graphics-RAM Witness Summary

**Committed the diag-gram-1 positive and display-on twin runner scenarios and the three named GRAM mutant controls, all keyed to the 60-01 Exit A determination and green in the runner-process suite**

## Performance

- **Duration:** 10 min
- **Tasks:** 2
- **Files modified:** 6

## Accomplishments
- `diag-gram-1-pass.ivss` transcribes the frozen derivation verbatim (mem 38D0 == 0080 at 60,736; mem 38D0 == FFFF at 75,000; halted; marker; frame 1 displayed; pixel (0,0) == 1; pixel (1,0) == 0) and reproduces the drop: guest-fail 10 with the first failing assert pinned as `assert=1 line=19 mem 38D0 == 0080 got 0000` from the actual run.
- `diag-gram-1-twin-drop.ivss` performs the same out-of-window write with the display enabled and asserts the drop poles under Exit A (`mem 38D0 != 0080`, `frame 1 pixel 0 0 == 0`), passing 0 under the recorded exit.
- `diag-mutations-gram.ids` carries GRAM-DROPPED (500E 0080→0040), GRAM-STALL (5016 0020→0022) and GRAM-WRONG-CARD (5019 00D1→00D9) with explicit from-words; a sibling mutant loop wires them into runner-process.
- `runner-process` passes on the dev preset (`ctest --preset dev -R '^runner-process$'`, 45.9 s), with the two new scenario rows and three new mutant ids.

## Task Commits

Each task was committed atomically:

1. **Task 1: Commit the positive and twin scenarios and register them** - `f13ab2ad` (feat)
2. **Task 2: Add the three named mutant controls** - `6d4e6313` (feat)

## Files Created/Modified
- `data/scenarios/diag-gram-1-pass.ivss` - the positive scenario, exit-keyed with the pinned `# expect-detail:`
- `data/scenarios/diag-gram-1-twin-drop.ivss` - the display-on twin, drop-polarity asserts
- `data/expected/diag-mutations-gram.ids` - the three mutant rows with from-words and exit-keyed clauses
- `data/expected/runner-scenarios.ids` - +2 scenario rows
- `data/expected/tests/runner-process.ids` - +2 scenario ids, +3 mutant ids
- `tests/runner-process-tap.sh` - the two-image copy-list entry and the GRAM mutant loop

## Decisions Made
- All three mutants are keyed to Exit A. Because the split-gate drop dominates the store/backing layer on the old core, each first fails `mem 38D0 == 0080` at the open 60,736 gate with got 0000. The three-way discrimination (`mem 38D0 == 0080`, `frame 1 displayed == yes`, `frame 1 pixel 0 0 == 1`) is recorded in the inventory comment as the Exit B / post-fix (GRAM-05) behaviour and is not claimed for the old core.
- The twin's halted bound is 140,000 ticks (its halt is at 131,196) while the positive's is 130,000 (halt at 125,436); the differing bound follows the documented displayed-frame bus-window drift and is a bound, not a tuned assert.

## Deviations from Plan

None - plan executed exactly as written. The positive's `# expect-detail:` line number was pinned from the actual first run (line=19, got 0000) exactly as the plan directed.

## Threat Surface Notes
- T-60-04 (repudiation): every control names its first-failing clause; each mutant row carries an explicit from-word checked against `ivs_pack --dump-words` before patching.
- T-60-05 (information disclosure): project-authored content only (boot-stub, zero-grom, the project image); capture holds frames in memory, no raw output written.
- T-60-06 (tampering): the two run-to stops (60,736 and 75,000) are fixed machine-tick literals; the scenarios are `deterministic`.

## Self-Check: PASSED

- `data/scenarios/diag-gram-1-pass.ivss`, `data/scenarios/diag-gram-1-twin-drop.ivss` and `data/expected/diag-mutations-gram.ids` exist.
- Commits `f13ab2ad` and `6d4e6313` are ancestors of HEAD.
- `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` passes; the three mutants each first-fail `mem 38D0 == 0080` on the old core.

---
*Phase: 60-freeze-the-display-off-graphics-ram-witness*
*Completed: 2026-12-09*
