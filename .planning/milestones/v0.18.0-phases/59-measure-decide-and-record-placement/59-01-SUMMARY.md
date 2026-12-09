---
phase: 59-measure-decide-and-record-placement
plan: "01"
subsystem: testing
tags: [measurement, matched-ab, libretro-objective, value-gate, ci-cost]

requires:
  - phase: 58
    provides: the committed module objective case, wrapper and source-derived id file
provides:
  - the committed 59-MEASUREMENT.md with 14 raw matched-A/B pairs and derived medians
  - the file-derived last-five hosted window (gate_s/cpu_s/total_s) and cpu_s threshold
  - the 1.675 hosted projection from the larger median d_cpu
  - the named value mutation diff, mutated-run actual lines, and the byte-identical restore proof
affects: [59-02]

actuals:
  tokens: 3525
  tasks: 3
  commits: 3

tech-stack:
  added: []
  patterns: [matched A/B with alternating arms on one shell/host/nonce, command-derived medians]

key-files:
  created:
    - .planning/phases/59-measure-decide-and-record-placement/59-MEASUREMENT.md
  modified: []

key-decisions:
  - "The hosted medians are derived from the last five data rows of .planning/ci-runs.tsv at execution time (gate_s 191, cpu_s 561, total_s 199; threshold 5.61), superseding the CONTEXT's illustrative 179/466/169 (threshold 4.66)."
  - "The prescribed Phase 56-class adapter input-sampling shift is not a distinct value witness: the existing runner-process.libretro.* cases already fail it, and the objective case's first failing predicate is liveness, not initial/beacon-move."

patterns-established:
  - "Matched A/B: base = focused runner-process suite alone; base+case = same suite then the standalone wrapper positive/controls/corrupted in the same shell, fresh IVS_TEST_OUT_DIR, IVS_TEST_NONCE=none, alternating arm order across 7 pairs per preset."

requirements-completed: []  # COV-05 is not closed by this plan alone; Plan 59-02 renders the decision.

coverage:
  - id: D1
    description: "Committed measurement file with 7 dev and 7 release alternating raw pairs, derived medians/maxima, file-derived hosted window/threshold, and 1.675 projection"
    requirement: COV-05
    verification:
      - kind: other
        ref: "Task 2 verify (derived-block and projection recompute) — exit 0"
        status: pass
    human_judgment: false
  - id: D2
    description: "Named value mutation recorded with mutated-run lines and a byte-identical adapter restore"
    requirement: COV-05
    verification:
      - kind: other
        ref: "Task 3 verify — structurally complete but the failed=0 / initial|beacon-move expectations do not hold"
        status: fail
    human_judgment: true
    rationale: "The prescribed mutation is already caught by existing suite cases and fails at liveness; the value gate is not met and Plan 59-02 must record the honest decision."

duration: ~45min
completed: 2026-12-09
status: complete
---

# Phase 59 Plan 01: Measure, Decide and Record Placement (measurement) Summary

**Fourteen alternating matched-A/B pairs across dev and release with command-derived medians, a file-derived hosted window, and a value-mutation run that found the prescribed mutation is already caught by the current suite.**

## Performance

- **Tasks:** 3 of 3 executed (Task 3's automated verify does not pass by design; see Issues)
- **Files modified:** 1 (`59-MEASUREMENT.md`)
- **Plan head before:** `f9f60dfb1ef50edb2ab4476e71383ca7cc7ed872`

## Task Commits

1. **Task 1: One dev matched pair, protocol recorded** - `7c93d7f0` (docs)
2. **Task 2: dev/release A/B, derived medians, hosted window, projection** - `145dc908` (docs)
3. **Task 3: named value mutation and value-gate finding** - `f4f98042` (docs)

## Measured results (all command-derived)

- Raw pairs: 7 `dev` + 7 `release`, arm order alternating; each arm's suite summary
  `# suite=runner-process executed=200 skipped=3 failed=0`; all 14 case arms printed the seven
  expected verdicts (positive pass; four control rejects; two corrupted rejects).
- Derived medians (4th of 7 sorted) / maxima (7th):
  - `dev`: median `d_real` **1.74**, max `d_real` **3.24**, median `d_cpu` **2.01**
  - `release`: median `d_real` **0.40**, max `d_real` **0.85**, median `d_cpu` **0.33**
  - `max_d_real_pooled` **3.24**
- Hosted (last five `ci-runs.tsv` rows): `gate_s` **191.00**, `cpu_s` **561.00**, `total_s`
  **199.00**, `cpu_s` threshold **5.61** — supersedes the CONTEXT's 179/466/169/4.66.
- Projection (larger median `d_cpu` 2.01 × 1.675): `projected_gate_s` **3.37**,
  `projected_cpu_s` **3.37**, `projected_total_s` **202.37**.

## Value mutation (finding)

- Mutation applied exactly once and never committed; adapter restored byte-identically
  (`restore-proof: git diff --exit-code -- host/libretro/ivs_libretro.c exit=0`); dev module
  rebuilt.
- Mutated suite did **not** pass: `# suite=runner-process executed=200 skipped=3 failed=5`,
  exit **8**. Five pre-existing cases fail it: `runner-process.libretro.lamp-tone-no-content`,
  `.lamp-tone-content-reload`, `.input-drive`, `.state`, `.cases`.
- Mutated case: `positive result=wrong` and the probe's first failing predicate is **liveness**,
  not `initial`/`beacon-move`.
- Consequence: the frozen value gate ("current suite passes, new case fails, distinct") is **not
  met** by this mutation. Plan 59-02 must record `declared-not-run` on this evidence, or the
  owner revisits the mutation choice; this plan does not alter the mutation to force a pass.

## Deviations from Plan

None in execution mechanics. The plan anticipated the Task 3 finding ("this task's verify is
designed to fail in that case") and the actual lines were recorded verbatim rather than forced.

## Issues Encountered

1. **Value gate not met (Task 3).** The plan's premise that the current suite does not drive the
   module `retro_run` sampling seam is false: `runner-process.libretro.*` cases exercise it and
   fail the mutation. The objective case fails earlier at `liveness`. Recorded honestly; no
   predicate, control or mutation was weakened.
2. **Cost-gate max pair Δ exceeds 3.0 s on dev.** `max_d_real dev` = 3.24 s (> the 3.0 s max-pair
   threshold), while the median 1.74 s passes. The excess is suite-runner jitter (identical suite
   arms differed by ~2.3 s on the loaded laptop), not the case's own ~0.3–0.8 s wrapper cost.
   Plan 59-02 must weigh this against the frozen rule; it is not smoothed or discarded here.

## Open Items for Plan 59-02

- Apply the frozen rule to the derived rows and record each threshold met/not (the value gate is
  not met; the dev max-pair Δ is 3.24 s).
- The hosted medians and `cpu_s` threshold in `59-MEASUREMENT.md` are authoritative and supersede
  the CONTEXT illustrative figures.
- If the decision is `declared-not-run`, register nothing; if a different valid mutation is
  chosen, that is a new decision, not a rerun of this one.

## Next Phase Readiness

The measurement artifact is committed and Plan 02 can apply the pre-committed rule from derived
values. The adapter source is clean at HEAD, no suite/inventory/source file changed, and the dev
build is restored.

---
*Phase: 59-measure-decide-and-record-placement*
*Completed: 2026-12-09*
