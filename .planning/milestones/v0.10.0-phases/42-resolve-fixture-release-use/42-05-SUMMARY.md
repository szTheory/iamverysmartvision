---
phase: 42-resolve-fixture-release-use
plan: "05"
subsystem: controls, registries
tags: [important-gates, toy-controls, negative-controls]
requires:
  - phase: 42-03
    provides: PKG-07 good-tree row and 60/72 count
  - phase: 42-04
    provides: PKG-07 mirrored across the bad-requirement and uncovered-requirement overlays
provides:
  - PKG-07 mirrored in the uncovered-gate and unknown-ID overlays
  - Existing unknown-gate and unknown-ID refusals remain active with recomputed pins
affects: [important-gates-controls, registry-counts]
tech-stack:
  added: []
  patterns: [mirror-shared-toy-row, recompute-overlay-counts]
key-files:
  created:
    - .planning/phases/42-resolve-fixture-release-use/42-05-SUMMARY.md
  modified:
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
decisions:
  - Reuse the existing toy-libretro gate and append the shared PKG-07 row after each registry's existing rows.
  - Recompute each overlay's gate and row counts independently, preserving its existing mutation and line positions.
requirements-completed: [PKG-07]
coverage:
  - id: D1
    description: The Phase 42 exit evidence satisfies PKG-07 across rights, control, inventory, and source-build checks.
    requirement: PKG-07
    verification:
      - kind: integration
        ref: "42-VERIFICATION.md: all seven observable truths; manifests and negative controls pass"
        status: pass
      - kind: e2e
        ref: "42-VALIDATION.md: integrated candidate 97c3df56, full clean-checkout gates, and source-route rehearsal"
        status: pass
    human_judgment: false
metrics:
  duration: 3m 57s
  completed: 2026-12-03
status: complete
actuals:
  tokens: 1322
  tasks: 2
  commits: 2
commits: 2
plan_head_before: d3cf092ab0779743991a121a18fea60f4b368da1
plan_head_after: 7de03550a5d72e096951e23163ee991ccdb52526
---

# Phase 42 Plan 05: Preserve uncovered and unknown-ID controls Summary

**The uncovered-gate and unknown-ID overlay families now share the PKG-07 toy row, with their existing refusal findings preserved.**

Execution started from `d3cf092ab0779743991a121a18fea60f4b368da1` on `gsd/phase-42-resolve-fixture-release-use`.

## Recomputed overlay counts

| Overlay | Before | After | Focused runner |
|---|---:|---:|---|
| `important-gates-uncovered-gate` | 60 gates / 70 rows | 60 / 71 | Passed in task 1 (`controls=2/2`). |
| `important-gates-unknown-id` | 60 gates / 72 rows | 60 / 73 | Passed in task 1 (`controls=2/2`). |
| `important-gates-unknown-id-phase5` | 60 gates / 72 rows | 60 / 73 | Passed in task 2 (`controls=2/2`). |
| `important-gates-unknown-id-phase6` | 60 gates / 72 rows | 60 / 73 | Passed in task 2 (`controls=2/2`). |

Each before/after count was recomputed from its own overlay registry. The existing `toy-libretro` gate count stays unchanged. The new row was appended so all line-specific EXPECT checks retain their prior positions; the control EXPECT, FORBID, and DEVIATION files stayed unchanged.

## Outcome and verification

- Added `toy-libretro control toy-control PKG-07` to each assigned overlay and recomputed each independent count pin.
- Both focused runs passed the relevant negative controls and `_good/important-gates`: task 1 `controls=2/2`, task 2 `controls=2/2`.
- `git diff --check` passed for both task commits.
- Task-owned copied trees, inventories, logs, and temporary directories were removed by traps. No task-owned process or Docker resource remains. No physical or third-party/owner ROM use occurred; no UAT was needed.

## Task commits

| Task | Commit | Result |
|---|---|---|
| Task 1 | `58807461` | Mirror PKG-07 in the uncovered-gate and general unknown-ID controls. |
| Task 2 | `7de03550` | Mirror PKG-07 in the phase 5 and phase 6 unknown-ID controls. |

## Deviations from Plan

None. Each control retained its existing negative mechanism and declared difference.

No new gate, control ID, fault, golden, package, binary, or CI lane was added. The initial combined Wave 1 verification passed on `cc27e0e01b86e0d6efe6e3cdef2c12ee0e85782b`; it is retained as historical evidence in `42-VALIDATION.md`. Final post-CR-01 revalidation passed on `d8f830273b6a2163cdc709817e9495022d96cfae` and is recorded below.

## Combined phase verification

- `sh` and `dash` gates passed 38/38 steps and 420/420 controls on the same committed tree; their final pass lines were byte-identical.
- The Ubuntu gate, both Act dry runs, explicit tree hygiene, and the cold committed source-route rehearsal all passed. Source archive membership was complete and the extracted runner matched the existing golden.
- The exact timings, workflow shape, per-tree counts, and cleanup record are in `42-VALIDATION.md`.

## Self-Check: PASSED

- All four assigned overlays list PKG-07 with their existing `toy-libretro` mechanism.
- Both task commits are ancestors of current `HEAD`: `58807461` and `7de03550`.

## Phase-level verification correction

The first combined gate found machine-specific home and scratch paths in the Phase 42 planning artifacts. Replaced them with environment-neutral execution guidance and a generic cleanup note in documentation-only commit `cc27e0e0`; focused hygiene checks and the full combined validation passed afterward.

## Post-CR-01 combined revalidation

The final implementation candidate is `d8f830273b6a2163cdc709817e9495022d96cfae`. The earlier `09540f1735a601a059e1462964debeda4ee6259b` candidate stopped at the integrity preflight because the malformed-path regression used a `+` character forbidden by the independent path-charset rule. Commit `d8f83027` moved the test payload to charset-valid `fixtures/payload.txt` and updated the two existing controls plus this review-fix record; it added no new control or inventory item. Focused integrity, both controls, and diff-check passed before the fresh combined run.

On a fresh detached clone at `d8f83027`, the `sh` and `dash` gates passed 38/38 steps and 420/420 controls (143.79 s and 153.43 s); their final pass summaries were byte-identical. Explicit tree hygiene passed for 3,524 files. The Ubuntu gate passed with 38/38 steps, 420/420 controls, and 588 seconds gate time; both Act dry runs passed. The cold source-route rehearsal completed with equal 10,419,746-byte source archives, 124/124 golden comparisons from a 131-line report, and `rehearse: ok`.

The Ubuntu helper itself printed exit 0 and its full PASS summary. Its outer zsh command could not write the separate status sidecar because `status` is a read-only zsh special parameter; the sidecar was recorded from the helper's explicit exit line, and no rerun was needed. The helper removed its named container and volume. Final details, measured critical path, rights note, and cleanup evidence are in `42-VALIDATION.md`. No physical or third-party/owner ROM was used, and no Phase 43 work was started.
