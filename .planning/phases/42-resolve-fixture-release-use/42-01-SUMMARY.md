---
phase: resolve-fixture-release-use
plan: "01"
subsystem: testing
tags: [cmake, cmake-script, posix-shell, fixture-manifest, source-archive]
requires: []
provides:
  - Tracked archive selection is joined to committed fixture output owners and explicit release use.
  - The existing manifest controls prove empty, unmapped, ambiguous, untracked-rights, and missing-release refusals.
affects: [release, manifest-gate, fixture-controls]
actuals:
  tokens: 3871.25
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 79078c4ec28d43e2c2019ce207d8c1b53eec691d
plan_head_after: 19022d206436fb0b5ac95c0a45fc4bf28b5c04b9
tech-stack:
  added: []
  patterns:
    - Keep ordinary, tracked source archive, and synthetic control-tree path lists separate.
    - Join selected output paths to tracked committed manifests before checking effective rights.
key-files:
  created:
    - tools/check/controls/manifests-unknown-committed/overlay/data/expected/fixtures.ids
    - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/manifest.json
    - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/payload.txt
  modified:
    - tools/check/manifests.cmake
    - tools/check/manifest-lib.cmake
    - tools/check/steps/manifests.sh
    - tools/check/run-controls.sh
    - tools/check/controls/_good/tree/fixtures/FX-good/manifest.json
    - tools/check/controls/manifests-derived-from-unknown/overlay/fixtures/FX-good/manifest.json
    - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-good/manifest.json
    - tools/check/controls/manifests-recipe-source-digest/overlay/fixtures/FX-good/manifest.json
    - tools/check/controls/manifests-unknown-committed/EXPECT
    - .planning/phases/42-resolve-fixture-release-use/42-01-PLAN.md
key-decisions: []
patterns-established:
  - Source archive rights use an exact tracked-path set and a registry reloaded only from tracked manifests.
  - A missing-release negative uses an effective-yes committed output beside the retained unknown-rights refusal.
requirements-completed: []
coverage:
  - id: D1
    description: The manifests preflight requires a nonempty tracked selection and verifies exact committed output ownership, effective rights, and explicit release use.
    requirement: PKG-07
    verification:
      - kind: integration
        ref: "sh tools/check/steps/manifests.sh: authorized positive and empty-selection refusal"
        status: pass
      - kind: integration
        ref: "scratch manifest cases: unmapped, ambiguous, data output, untracked output, and untracked derived dependency"
        status: pass
      - kind: integration
        ref: "staged Git index without HEAD: manifests step"
        status: pass
    human_judgment: false
  - id: D2
    description: The effective-yes missing-release stand-in fails for its exact output path while the original unknown-rights finding remains live.
    requirement: PKG-07
    verification:
      - kind: integration
        ref: "sh tools/check/run-controls.sh: 14 manifests-step controls"
        status: pass
      - kind: integration
        ref: "isolated stand-in: sole missing-release finding, then pass after adding release with unchanged selection and bytes"
        status: pass
    human_judgment: false
duration: 22min
completed: 2026-12-03
status: complete
---

# Phase 42 Plan 01: Manifest Source Release Gate Summary

**The manifests preflight now joins tracked source-archive fixture outputs to committed owners with effective rights and explicit release use.**

## Performance

- **Duration:** 22 minutes
- **Started:** 2026-12-03T21:51:37Z (first recorded task action)
- **Completed:** 2026-12-03T22:13:31Z
- **Tasks:** 3/3
- **Files modified:** 13
- **Execution comparison HEAD:** `79078c4ec28d43e2c2019ce207d8c1b53eec691d`
- **Phase-pattern baseline:** `d15af6ebf0008d7da91f4eb19c0a20166913bab1`

## Accomplishments

- Kept the normal gate's tracked-plus-untracked `FILELIST`, the tracked Git-index `SOURCE_FILELIST`, and each synthetic control tree's file list distinct.
- Added a fail-closed, nonempty source-output selection with exact owner joins, effective-rights checks, and explicit `allowed_use.release` enforcement.
- Preserved the existing manifest mutations and added one effective-yes missing-release stand-in to the existing unknown-committed control.
- Confirmed the normal wrapper works from a staged Git index before a commit exists.

## Verification Evidence

- The pre-change red probe showed the copied known-good tree incorrectly passed when its source list omitted the only output. After implementation, that input fails with `manifest-release-selection-empty` while the authorized positive passes.
- Scratch cases passed for an unmapped fixture path, a tracked `data/` output, ambiguous owners, an untracked derived-rights dependency, and excluding an untracked output from the source selection.
- The staged-index/no-HEAD wrapper case passed. `sh -n` passed for both modified shell entry points.
- The focused manifests harness passed all 14 controls, including `_good/manifests`, both rights controls, and `manifests-unknown-committed`.
- With the original unknown-rights manifest restored in scratch, the missing-release stand-in produced exactly one finding for `fixtures/FX-committed-missing-release/payload.txt`. Adding `release` to that scratch manifest made the same selected paths and payload bytes pass.

## Task Commits

1. **Task 1: Wire one authorized fixture through source selection and the manifests preflight** — `ca044014` (`feat`)
2. **Task 2: Keep each existing FX-good mutation specific** — `bbc95d7d` (`fix`)
3. **Task 3: Extend the existing control with a distinct missing-release output** — `32ac3661` (`test`)

**Plan correction:** `19022d20` updates the focused control expectation to the measured inventory.

## Files Created/Modified

- `tools/check/manifests.cmake` and `tools/check/manifest-lib.cmake` — tracked source selection, owner joins, and rights enforcement.
- `tools/check/steps/manifests.sh` and `tools/check/run-controls.sh` — source-list handoff from Git and synthetic control trees.
- Existing and new manifest control inputs — authorized positive, preserved mutations, and the missing-release falsifier.
- `42-01-PLAN.md` — corrected the focused control count from 12 to 14 after recomputing each first-line `CHECK` value.

## Decisions Made

D-94 remains the policy source. This plan added no new owner decision and did not change source archive membership.

## Deviations from Plan

### Focused control inventory count

The plan expected `controls=12/12`, but the current inventory contains 14 controls whose first `CHECK` line is `manifests`, including `rights-cleared-basis` and `rights-ledger`. All 14 were run; the plan's expected count was corrected in a separate documentation commit.

## Issues Encountered

A scratch runner setup initially copied trailing-slash control paths as a shared `overlay` directory, and a zsh status-variable collision stopped the wrapper command after its run. I corrected the scratch setup and reran the focused suite; the final run exited zero with `controls=14/14`. The initial state file lacked the labeled plan position and progress lines required by the GSD updater; I inserted those fields, then the updater advanced to plan 2 and recomputed progress from disk.

## User Setup Required

None.

## Next Phase Readiness

Plan 42-02 must review the existing authorship evidence for all nine output paths before any real fixture permission changes. The source release remains unverified until all five plans and the committed-tree combined validation pass. This plan used no physical hardware, owner-held ROMs, or third-party ROMs; no human UAT is needed for the automated behavior.

## Scratch Cleanup

The Plan 42-01 scratch trees and logs under `/private/tmp/g42-v010-phase.sBLszf/` were removed after their results were recorded here.

## Self-Check: PASSED

The summary file exists, and all three task commits plus the plan-count correction are ancestors of the recorded plan head.
