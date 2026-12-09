---
phase: 58-rebuild-and-re-derive-the-module-objective-case
plan: '03'
subsystem: module-objective-case
tags: [beacon-catch, libretro, objective-case, wrapper-exit-code, preservation, gate, requirements, receipt]
requires:
  - tests/libretro-objective.sh (committed wrapper, unchanged)
  - tests/runner-process-tap.sh and data/expected/tests/runner-process.ids (unchanged)
  - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md (plan 02 binding and results)
provides:
  - the wrapper exit-code proof under set -u (sh and dash)
  - the runner-process preservation result and both gate pass lines
  - COV-01..04 and P2-01..02 Complete flips plus their exclusion rows
affects:
  - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md (appended self-control and preservation sections)
  - .planning/REQUIREMENTS.md (six Complete flips)
  - data/expected/important-gates-excluded.ids (six exclusion rows)
  - tools/check/steps/important-gates.sh (P2-NN derive-regex fix)
tech-stack:
  added: []
  patterns:
    - synthetic self-control run under both sh and dash under set -u
    - requirement flip and its exclusion row in one commit
    - preservation run compared to a byte-identical pre-phase baseline
key-files:
  created: []
  modified:
    - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md
    - .planning/REQUIREMENTS.md
    - data/expected/important-gates-excluded.ids
    - tools/check/steps/important-gates.sh
decisions:
  - id: D58-08
    summary: The wrapper self-control exits 0 under both sh and dash with rc, hung and wdbad initialised in the parent, so the Phase 57 exit-code defect is absent; no wrapper change was needed.
  - id: D58-09
    summary: The runner-process suite is green at its pre-phase baseline (200 executed, 3 skipped, 0 failed) and both gate dialects end gate: PASS with steps=38/38 controls=420/420 faults=238/238 goldens=29 and tests-expected=5202 unchanged and handoffs=12; the case stays local.
  - id: D58-10
    summary: COV-01..04 and P2-01..02 are Complete with one exclusion row each; the important-gates derive regex was widened to [A-Z][A-Z0-9]*-[0-9]+ so P2-NN ids are derived (Rule 1), keeping gates/lines at 175/517.
metrics:
  duration: ~30m
  completed: 2026-12-09
status: complete
actuals:
  tokens: 3600
  tasks: 2
  commits: 2
  plan_head_before: 1b0ffe9bc062abda8d343bcf180f72cf667345ce
  plan_head_after: e1bc5ce70102bd5bd5daf40bd85a5c3963901cea
---

# Phase 58 Plan 03: Wrapper Exit-Code Proof and Preservation Summary

The committed wrapper exits 0 under `sh` and `dash` on the synthetic all-pass set and makes
the judge fail on every forced rejection under `set -u`, the `runner-process` suite stays
green at its pre-phase baseline with the four Phase 55 ordinary-content cases unchanged, and
both gate dialects end `gate: PASS` with unchanged invariant counts while the case remains
local for Phase 59.

## What was done

1. **Proved the wrapper exit code under `set -u`.** Ran `sh tests/libretro-objective.sh
   self-control` and `dash tests/libretro-objective.sh self-control`; both exited `0` and
   printed `self-control result=pass forced-exit=1 case=runner-process.libretro.objective
   controls=4 stand-ins=4`. Inspected `run_one` (lines 102-125): `rc`, `hung` and `wdbad`
   are initialised in the parent (103-105) and assigned in the function body, never inside
   `$(...)` or a subshell, so the Phase 57 `hung`-in-a-command-substitution defect is absent
   and no wrapper change was needed. Appended the `## Wrapper self-control — exit-code proof
   (plan 03)` section (command, exact result line, both shell exit values, the four
   forced-rejection stand-ins and the unchanged wrapper SHA-256 `6c0ab90e…`). Commit
   `07ee37ac`.

2. **Confirmed preservation and closed the receipt.** Ran the `runner-process` suite:
   `100% tests passed out of 1`, suite summary `executed=200 skipped=3 failed=0` — the
   pre-phase baseline, since `tests/runner-process-tap.sh`, `tests/CMakeLists.txt` and
   `data/expected/tests/runner-process.ids` are byte-identical to the pre-phase HEAD
   `81f74528…`. The four Phase 55 ordinary-content cases are `ok` (`null-path-refusal`,
   `lamp-tone-no-content`, `lamp-tone-no-files`, `lamp-tone-content-reload`) and no `not ok`
   line exists. Ran `sh tools/gate.sh` (128 s) and `dash tools/gate.sh` (130 s); both ended
   `gate: PASS` with `steps=38/38 controls=420/420 faults=238/238 goldens=29`,
   `tests-expected=5202` and `gates=175 lines=517` unchanged, `handoffs=12` (pre-phase
   baseline 11; `H18-1` landed in plan 01) and `docs=69`. Flipped COV-01..04 and P2-01..02 to
   `Complete` in `.planning/REQUIREMENTS.md` and added one exclusion row per requirement to
   `data/expected/important-gates-excluded.ids` in the same commit. Appended the
   `## Preservation and local gate` receipt section. Commit `e1bc5ce7`.

## Verification

- Task 1: `sh` and `dash` self-control both exit 0 with `self-control result=pass`; the
  receipt carries `self-control result=pass` and the forced-rejection evidence.
- Task 2: the suite exits 0 with `executed=200 skipped=3 failed=0`; both gates end
  `gate: PASS` with no `-- FAIL` lines; all six `^COV-01 ` … `^P2-02 ` exclusion greps match;
  `| COV-01 | Phase 58 | Complete` is present; the objective case id and the
  `-- libretro-objective` suite token are absent from `data/expected/tests/runner-process.ids`.
- `important-gates` passes at `gates=175 lines=517`; `git ls-files -- '*.ivsc' '*.exec'` is
  empty.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The `important-gates` derive regex dropped `P2-NN` requirements**
- **Found during:** Task 2, when the P2-01/P2-02 exclusion rows read
  `important-gates-excluded-stale`.
- **Issue:** `tools/check/steps/important-gates.sh` derived its `Complete` set with
  `[A-Z]+-[0-9]+`, which does not match an id with a digit before the hyphen (`P2-01`). A
  Complete P2 requirement could therefore be neither covered nor recorded as excluded, and
  any P2 exclusion row was stale — inconsistent with the ledger's own malformed-row grammar
  `^[A-Z][A-Z0-9]*-[0-9][0-9]*$`, which already accepts `P2-01`.
- **Fix:** Widened the derive regex to `[A-Z][A-Z0-9]*-[0-9]+`. Every existing id has a
  letter-only prefix, so all existing controls and rows still match; only `P2-01`/`P2-02`
  newly enter the derived set, and both are excluded. No registry count moves.
- **Files modified:** `tools/check/steps/important-gates.sh`.
- **Commit:** `e1bc5ce7`.

### Scope Notes

**2. [Orchestrator scope] `STATE.md` and `ROADMAP.md` were not updated by this plan**
- The plan's task 2 action says to update `ROADMAP.md`, `REQUIREMENTS.md` and `STATE.md`
  through the plan-complete mechanism. The dispatch instruction states the orchestrator owns
  the `STATE.md` and `ROADMAP.md` writes and that `.planning/state.json` must never be staged.
  Those two files were therefore left to the orchestrator; `REQUIREMENTS.md`, the exclusion
  ledger and the receipt are committed here. `.planning/STATE.md` and `.planning/state.json`
  remain unstaged.

**3. [Observation] `handoffs` was already 12 at HEAD**
- The plan text says the ledger "holds eleven rows at HEAD, so twelve after" the `H18-1`
  row. `H18-1` landed in plan 01 (`0a298adc`), so the ledger already held twelve rows at this
  plan's start. The gate reports `handoffs=12`; the `11 -> 12` movement is relative to the
  pre-phase baseline, not to this plan's starting HEAD. Recorded in the receipt.

**4. [Formatting] The receipt already had a plan-02 `## Wrapper self-control` section**
- To avoid a duplicate heading, the plan-03 proof was appended as `## Wrapper self-control —
  exit-code proof (plan 03)`, carrying the command, both shell exit values, the
  forced-rejection evidence and the wrapper digest. No existing receipt content was edited.

## Auth gates

None.

## Known Stubs

None. No production, probe, wrapper, ids file or suite file was modified; the only code change
is the `important-gates` checker regex. Generated build outputs and gate temp directories
stayed under `build/` or a `mktemp -d` root and were removed; nothing is tracked.

## Threat Flags

None beyond the plan's threat model (T-58-05, T-58-10, T-58-11). The self-control runs the
synthetic reports through the same judge the real runs use under both shells; the preservation
run uses the unchanged probe and module and retired no callback case; the copied armed
watchdog, marker-before-TERM and reap bounded every child, and the checker change is a
widening that leaves every existing control's id match unchanged.

## Self-Check: PASSED

- FOUND: `.planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-RECEIPT.md`
- FOUND: `07ee37ac` (wrapper self-control proof)
- FOUND: `e1bc5ce7` (preservation, gate, requirement flips and exclusion rows)
- CONFIRMED: `-- important-gates pass gates=175 lines=517`
- CONFIRMED: `git ls-files -- '*.ivsc' '*.exec'` is empty
- CONFIRMED: `runner-process.libretro.objective` absent from `data/expected/tests/runner-process.ids`
