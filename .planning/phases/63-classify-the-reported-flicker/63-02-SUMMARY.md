---
phase: 63-classify-the-reported-flicker
plan: 02
subsystem: testing
tags: [cp1610, stic, register-window, access-gating, judge, named-faults]

requires:
  - phase: 63
    plan: 01
    provides: docs/video/diag-flicker-1-derivation.md, the five limb relations and the authored strobe guests
provides:
  - tests/stic/stic_access.c stic.window.reg-edges, the five register-window limbs at frame 1 with blocked counters and latch
  - tests/stic/stic_access.c stic.judge.reg-window-edges, the same-helper control under the test-only broad alternate (selector 0)
  - data/expected/tests/stic.ids two rows; data/expected/faults/stic.ids two allowed-prefix additions
affects: [63-03, 63-05]

actuals:
  tokens: 3530
  tasks: 2
  commits: 3
  plan_head_before: 835eaaf9fba1d13e431338dc2e42000665efb3bc
  plan_head_after: abe347192af64f76711900369cc2f41e73b4bd6d

tech-stack:
  added: []
  patterns:
    - "Every limb stamp is a relation to frame_ticks and reg_window_ticks; the only numeric constants in the helper are the 4-tick stride and the $0020 address"
    - "One helper runs the five limbs under a supplied parameter row; the shipped case passes the generated row and the judge passes a stack copy with one field moved"

key-files:
  created: []
  modified:
    - tests/stic/stic_access.c
    - data/expected/tests/stic.ids
    - data/expected/faults/stic.ids

key-decisions:
  - "The five limbs are observed by one helper, sa_window_reg_edges_observe, which sa_bus_params lets run under either the generated row or a stack copy; the judge and the positive case share the exact code path."
  - "The judge re-reads the shipped row first and requires blocked/accepted/accepted/blocked/blocked, so a stack copy leaking into the generated row is judged judge-wrong-reason rather than passing."
  - "The new judge id is added to the allowed-failure prefixes of STIC_WINDOW_OFF_BY_ONE and STIC_MODE_SWITCH_OUTSIDE_WINDOW because it detects both faults legitimately; stic.window.reg-edges was already covered by the stic.window. prefix."

requirements-completed: []

coverage:
  - id: C1
    description: "An in-process case exercises all five register-window limbs of frame 1 with blocked counters and the display latch, every stamp a relation to the profile's frame_ticks and reg_window_ticks."
    requirement: FLK-02
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^stic$' (stic.window.reg-edges, TAP ok)"
        status: pass
    human_judgment: false
  - id: C2
    description: "A same-helper judge moves only access_gating_when_off to 0 on a stack copy and requires the three blocked limbs to become accepted while the two accepted limbs stay accepted; the shipped row is re-asserted unchanged."
    requirement: FLK-02
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^stic$' (stic.judge.reg-window-edges, TAP ok)"
        status: pass
      - kind: integration
        ref: "sh tools/gate.sh (PASS steps=38/38, faults=238/238, tests-missing=0)"
        status: pass
    human_judgment: false

duration: 25min
completed: 2026-12-10
status: complete
---

# Phase 63 Plan 02: The register-window edges and their judge

**The five register-window limbs are asserted in-process at exact profile relations — blocked, accepted, accepted, blocked, blocked with counters 1,0,0,1,1 — and a committed same-helper judge proves the before-open blocked pole moves under the test-only broad alternate, giving FLK-02 a judge-shaped id.**

## Performance

- **Duration:** ~25 min (one full gate run after one registration fix)
- **Tasks:** 2
- **Files modified:** 3
- **Commits:** 3

## Accomplishments

- `stic.window.reg-edges` drives one `$0020` write of value 0 through the machine bus at `S - 4`, `S`, `S + W - 4`, `S + W` and `S + W + 4` (`S = frame_ticks`, `W = reg_window_ticks`), resetting the machine per limb. The observed order is blocked, accepted, accepted, blocked, blocked with `blocked_writes` 1,0,0,1,1 and `display_latch` 0,1,1,0,0; the write-only `$0020` backing stays 0 at every limb.
- `stic.judge.reg-window-edges` runs the same helper under a stack copy of the generated row with `access_gating_when_off = 0`. The before-open, at-close and after-close limbs move to accepted (latch 1, blocked 0) while at-open and last-inside stay accepted; the shipped row is re-read first and must remain the shipped sequence. The literal tokens `judge-vacuous` and `judge-wrong-reason` carry the failure vocabulary.
- Both ids are registered in `data/expected/tests/stic.ids` in the same commits as their code. The stic TAP inventory is 118 expected and 118 executed with no missing or extra id.
- The full gate passes: `steps=38/38`, `faults=238/238`, `tests-missing=0`, `gates=175`, `lines=525` (the important-gates row for FLK-02 is left to the later registration plan).

## Task Commits

1. **Task 1:** `286d2531` (feat) — `sa_bus_params` seam, `sa_window_reg_edges_observe`, `stic.window.reg-edges`, registry row.
2. **Task 2:** `5dc92f60` (feat) — `sa_judge_reg_window_edges`, `stic.judge.reg-window-edges`, registry row.
3. **Registration fix:** `abe34719` (fix) — the new judge id in two named-fault allowed-failure prefixes.

## Files Created/Modified

- `tests/stic/stic_access.c` — the `sa_bus_params` seam (so a limb can run under a supplied parameter row), the shared five-limb helper, the positive case and the same-helper judge.
- `data/expected/tests/stic.ids` — `stic.window.reg-edges` and `stic.judge.reg-window-edges` with their family comments.
- `data/expected/faults/stic.ids` — `stic.judge.reg-window-edges` added to the allowed-failure prefixes of `STIC_WINDOW_OFF_BY_ONE` and `STIC_MODE_SWITCH_OUTSIDE_WINDOW`.

## Decisions Made

- One helper is the single source of limb arithmetic; the judge differs only in the parameter row it supplies, so a divergence between the positive case and its control is not possible.
- The judge treats a moved shipped row as `judge-wrong-reason`, which is the direct guard against a stack-copy write-through (threat T-63-05).
- `access_gating_when_off = 0` is the only field moved; no profile selects selector 0, and `ivs_stic_params.h` names it the test-only broad alternate.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking issue] Named-fault verdict registry needed the new judge id**
- **Found during:** the first full gate run (attempt 1 of 2)
- **Issue:** `faults-verdict` failed with `fault-wrong-reason: STIC_WINDOW_OFF_BY_ONE stic.judge.reg-window-edges` and the same for `STIC_MODE_SWITCH_OUTSIDE_WINDOW`. The new judge legitimately detects both faults (the off-by-one does not apply `FRAME_START` at the at-open stamp; the mode-switch fault arms the latch through a closed gate), but its id was not in those faults' allowed-failure prefixes.
- **Fix:** added `stic.judge.reg-window-edges` to the allowed prefixes of both faults. `stic.window.reg-edges` was already covered by the existing `stic.window.` prefix.
- **Files modified:** `data/expected/faults/stic.ids`
- **Verification:** the second full gate run passes `steps=38/38`, `faults=238/238`.
- **Committed in:** `abe34719`

---

**Total deviations:** 1 auto-fixed (Rule 3)
**Impact on plan:** None on the case behavior; the plan's file list omitted a registration the gate requires for any new id that a named fault moves. The addition makes the fault coverage explicit and stronger, not weaker.

## Issues Encountered

The first gate run failed only on the two named-fault verdicts; the dev and release CTest suites were already green. Both were resolved by the one registry edit above.

## User Setup Required

None — no external service configuration, no dependency and no CI lane. Nothing is installed.

## Next Phase Readiness

`stic.judge.reg-window-edges` is the judge-shaped id the important-gates registry can resolve for FLK-02; plan 63-05 adds the `stic-windows mutant … FLK-02` row. FLK-02's guest-side evidence (plan 63-01) and in-process edge/judge evidence (this plan) are both complete.

---

*Phase: 63-classify-the-reported-flicker*
*Completed: 2026-12-10*

## Self-Check: PASSED

All three modified files exist and all three commits are ancestors of HEAD.
