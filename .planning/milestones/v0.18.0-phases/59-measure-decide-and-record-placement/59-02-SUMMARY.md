---
phase: 59-measure-decide-and-record-placement
plan: '02'
subsystem: testing
tags: [placement-decision, measurement, important-gates, requirements, declared-not-run, cov-05]

requires:
  - phase: 59-measure-decide-and-record-placement
    provides: The Plan 01 matched A/B raw rows, derived medians, hosted window, projection and value-mutation evidence
  - phase: 58-rebuild-and-re-derive-the-module-objective-case
    provides: The committed local module objective case, oracle, digest-bound receipt, witness ids and controls
provides:
  - The threshold-by-threshold rule application (Value/Cost/Durability each met or not) in 59-MEASUREMENT.md
  - The D59-01 delegated decision row in PROJECT.md that supersedes D57-06's local-only placement
  - COV-05 Complete in REQUIREMENTS.md with a matching important-gates exclusion row
  - The declared-not-run record that registers nothing and keeps the case local/scheduled
affects:
  - Phase 60 and later milestones that may revisit the placement with a distinct suite-missing mutation and a sub-3.0 s max pair delta

actuals:
  tokens: 3343
  tasks: 3
  commits: 3

tech-stack:
  added: []
  patterns:
    - Apply a frozen placement rule threshold by threshold from recorded derived rows, never typed figures
    - A failed gate produces declared-not-run and an important-gates exclusion row, never a weaker case

key-files:
  created:
    - .planning/phases/59-measure-decide-and-record-placement/59-02-SUMMARY.md
  modified:
    - .planning/phases/59-measure-decide-and-record-placement/59-MEASUREMENT.md
    - .planning/PROJECT.md
    - .planning/REQUIREMENTS.md
    - data/expected/important-gates-excluded.ids

key-decisions:
  - "Declared-not-run: the Value gate is not met (the named adapter mutation is suite-covered and the case fails first at liveness), and the Cost gate is not met (pooled max pair delta 3.24 s > 3.0 s; projected gate delta 3.37 s > 2.0 s); Durability is met"
  - "Nothing is registered: no inventory row, no `# -- libretro-objective` token, no suite wiring, no provenance file, no registry row"
  - "COV-05 is Complete through the exclusion ledger, in the same commit as the exclusion row"

patterns-established:
  - "D59-01 decision row: figures copied from the derived block, declared-not-run names the failing thresholds and the reversal evidence"

requirements-completed: [COV-05]

coverage:
  - id: D1
    description: "Rule applied threshold by threshold with each of Value, Cost and Durability recorded met or not, and the D59-01 row appended to PROJECT.md superseding D57-06"
    requirement: COV-05
    verification:
      - kind: unit
        ref: "bash /tmp/verify59-01.sh (Task 1 verify: recomputes every derived median/max/pooled/hosted/threshold/projection and the D59-01 figures clause)"
        status: pass
    human_judgment: false
  - id: D2
    description: "COV-05 Complete in both REQUIREMENTS.md places with a matching important-gates exclusion row; both sh and dash gates green at gates=175 lines=517 tests-expected=5202"
    requirement: COV-05
    verification:
      - kind: integration
        ref: "sh tools/gate.sh && dash tools/gate.sh (both gate: PASS, tests-missing=0)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The four promotion controls recorded as not-applicable because no case is registered"
    requirement: COV-05
    verification:
      - kind: other
        ref: "bash /tmp/verify59-03.sh (Task 3 verify: Promotion controls section present, exclusion row present, case id absent)"
        status: pass
    human_judgment: false

duration: 55min
completed: 2026-12-09
status: complete
---

# Phase 59 Plan 02: Measure, Decide and Record Placement Summary

**Applied the pre-committed placement rule to the Phase 59 matched A/B and recorded declared-not-run: the value and cost gates failed, so the Phase 58 module objective case stays local/scheduled with nothing registered.**

## Performance

- **Duration:** 55 min
- **Completed:** 2026-12-09
- **Tasks:** 3
- **Files modified:** 4

## Accomplishments

- Applied the frozen placement rule (`v0.18.0-CONTEXT.md`, `GUARDRAILS-v0.18.md` guardrail 7) threshold by threshold from the Plan 01 derived rows, recording `Value: not-met`, `Cost: not-met`, `Durability: met`.
- Appended the `D59-01` delegated decision row to `PROJECT.md`, superseding `D57-06`'s local-only placement, with a `figures:` clause copied from the derived block and concrete reversal evidence.
- Flipped `COV-05` to Complete in both `REQUIREMENTS.md` places in the same commit as its `important-gates-excluded.ids` row, and registered nothing: no inventory row, `# -- libretro-objective` token, suite wiring, provenance file or registry row.
- Recorded the Plan 01 Task 3 assumption correction (the adapter mutation is suite-covered, which is itself the value-gate finding) as an appended note without rewriting any recorded row.
- Both `sh tools/gate.sh` and `dash tools/gate.sh` stay `gate: PASS` at `gates=175 lines=517 tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0`.

## Task Commits

Each task was committed atomically:

1. **Task 1: Apply the frozen rule and record the D59-01 decision row** - `ae114d79` (docs)
2. **Task 2: Record the declared-not-run exclusion, flip COV-05, run the full gate** - `1df7f7ef` (docs)
3. **Task 3: Record the non-promotion for the declared-not-run branch** - `71a12ad3` (docs)

## Gate results

```
sh   tools/gate.sh  (real 140.58 s): gate: PASS ... gates=175 lines=517 ... tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0
dash tools/gate.sh  (real 146.23 s): gate: PASS ... gates=175 lines=517 ... tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0
```

## Measured figures (from 59-MEASUREMENT.md derived block)

`median_d_real_dev=1.74 median_d_real_release=0.40 max_d_real_dev=3.24 max_d_real_release=0.85
median_d_cpu_dev=2.01 median_d_cpu_release=0.33 hosted_cpu_s_median=561.00 cpu_s_threshold=5.61
projected_gate_s=3.37 projected_cpu_s=3.37 projected_total_s=202.37`

## Decision outcomes

- **Outcome:** `declared-not-run`.
- **Value: not-met** — the named adapter input-sampling mutation is already caught by five existing `runner-process.libretro.*` cases (`mutated-suite-result failed=5`, `mutated-suite-exit 8`); the case's first failing predicate is `liveness`, not `initial`/`beacon-move`.
- **Cost: not-met** — `max_d_real_pooled=3.24` > 3.0 and `projected_gate_s=3.37` > 2.0; medians within bound. The excess is suite-runner jitter, not the case's ~0.3–0.8 s cost, and the frozen rule is applied as written.
- **Durability: met** — case, oracle, receipt, ids and controls committed and the case can fail.
- **Registration:** none. Exclusion row: `COV-05 value_gate_not_met_mutation_suite_covered_and_cost_gate_max_pair_delta_exceeds_threshold_case_stays_local_nothing_registered`. No provenance file exists.

## Promotion controls (declared-not-run)

All four (`tests-missing`, `tests-unlisted`, `judge-wrong-reason`, `libretro-cases`) are recorded
`not-applicable: no case is registered`, cited against the COV-05 exclusion row and the unchanged
gate figures.

## Files Created/Modified

- `.planning/phases/59-measure-decide-and-record-placement/59-MEASUREMENT.md` — rule application, decision, full-gate record, plan-assumption correction and promotion-control non-promotion.
- `.planning/PROJECT.md` — the `D59-01` delegated decision row superseding `D57-06`.
- `.planning/REQUIREMENTS.md` — `COV-05` Complete in the checklist and traceability table.
- `data/expected/important-gates-excluded.ids` — the `COV-05` exclusion row.
- `.planning/phases/59-measure-decide-and-record-placement/59-02-SUMMARY.md` — this summary.

## Decisions Made

- The evidence forced `declared-not-run`: the value and cost gates failed on their own terms; the thresholds were not gamed, the mutation was not substituted, and nothing was re-measured to chase a pass.
- The case stays local/scheduled and registers nothing; COV-05 is Complete through the exclusion ledger so the important-gates step stays green in both directions.

## Deviations from Plan

None - plan executed exactly as written. The declared-not-run branch is a named, valid exit the plan anticipated.

## Issues Encountered

None.

## Next Phase Readiness

- The placement decision is durable and the tree is green under both shell dialects.
- A future admission would need a distinct mutation the current suite does not fail (case rejects at `initial`/`beacon-move`) AND a matched A/B whose pooled max pair delta is ≤ 3.0 s and projected `gate_s` ≤ 2.0 s, e.g. re-measured on an unloaded host.
- STATE.md and ROADMAP.md updates are owned by the orchestrator and were not written here.

---
*Phase: 59-measure-decide-and-record-placement*
*Completed: 2026-12-09*

## Self-Check: PASSED

- `59-02-SUMMARY.md` exists; `PROJECT.md` carries the `D59-01` row; `important-gates-excluded.ids` carries the `COV-05` row; `REQUIREMENTS.md` marks COV-05 Complete.
- Commits `ae114d79`, `1df7f7ef`, `71a12ad3` and the summary commit are ancestors of HEAD; `.planning/state.json` was never staged.
