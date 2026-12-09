---
phase: 58-rebuild-and-re-derive-the-module-objective-case
plan: '01'
subsystem: module-objective-case
tags: [beacon-catch, libretro, objective-case, source-derived-ids, p2-census, handoff-ledger, wrapper]
requires:
  - fixtures/FX-beacon-catch-1 (authored source and listing, unchanged)
  - data/scenarios/beacon-catch-objective.ivss (unchanged)
  - data/profiles/intv-2609-ntsc-family-p1.json
  - runner/frame_export.c (the one palette)
  - tools/pcm/ivs_refpcm.c (the reference PCM converter)
  - host/libretro/ivs_libretro.c (the module ABI seams)
provides:
  - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-P2-CENSUS.md (census, executed-rewrite record, owner packet)
  - data/expected/libretro-objective.ids (38 source-cited witness rows, digest-frozen)
  - tests/ivs_libretro_probe.c (new --mode objective)
  - tests/libretro-objective.sh (standalone wrapper, four subcommands)
affects:
  - .planning/PROJECT.md (rewrite row)
  - data/expected/handoffs.ids and its five control mirrors
  - tools/check/steps/claims.sh
  - .planning/milestones/v0.17.0-phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md (appended)
  - .planning/milestones/v0.17.0-phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-VALIDATION.md (appended)
tech-stack:
  added: []
  patterns:
    - source-cited witness ids file with a strict typed row reader in C
    - separate objective observer; geometry and frames*2 validated before indexing
    - frozen-order judge printing every predicate plus `first`
    - copied per-child watchdog with parent-initialised state under set -u
    - synthetic-report self-control (judge must fail in both directions)
key-files:
  created:
    - .planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-P2-CENSUS.md
    - data/expected/libretro-objective.ids
    - tests/libretro-objective.sh
  modified:
    - .planning/PROJECT.md
    - data/expected/handoffs.ids
    - tools/check/steps/claims.sh
    - tools/check/controls/_good/tree/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids
    - .planning/milestones/v0.17.0-phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md
    - .planning/milestones/v0.17.0-phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-VALIDATION.md
    - tests/ivs_libretro_probe.c
decisions:
  - id: D58-01
    summary: The opening records act is the first commit of the phase; the P2 census records four token/short-SHA pairs, reachability, one relative path and a description only, and the owner packet names the three lawful dispositions.
  - id: D58-02
    summary: Every witness value in data/expected/libretro-objective.ids is re-derived from the authored fixture/listing, the unchanged IVSS, the profile, the palette and the converter, cited file:line in the header, and frozen before the first run.
  - id: D58-03
    summary: The committed --mode objective compares observations against the ids file only, validates geometry and audio extent before indexing, and reports liveness, delivery, initial, catcher-move, beacon-move, score, pcm-prescore, pcm-tone and pcm-stereo in the frozen order.
  - id: D58-04
    summary: The standalone wrapper initialises rc/hung/wdbad in the parent (fixing the Phase 57 subshell defect), copies the watchdog, and keeps the case out of the fast gate.
metrics:
  duration: ~55m
  completed: 2026-12-09
status: complete
actuals:
  tokens: 15992
  tasks: 3
  commits: 3
  plan_head_before: cc2ed803
  plan_head_after: 8535d50d
---

# Phase 58 Plan 01: Rebuild and Re-derive the Module Objective Case Summary

The opening records act is committed, the Beacon Catch witness is re-derived from project-authored
source into a digest-frozen ids file, and the committed probe gains a bounded `--mode objective`
driven by a standalone wrapper whose `set -u` exit path is self-controlled.

## What was done

1. **Committed the opening records act first.** Updated the `PROJECT.md` rewrite row to
   `Status 2026-12-09: executed` with the executed facts (local `git filter-repo`, all-branch and
   `main` force-push after temporarily lifting ruleset `28169379` and classic protection, both
   restored, post-rewrite tip `f7d934b2`, two named backups). Created `58-P2-CENSUS.md` with the
   four `hygiene-history-home-path` token/short-SHA pairs (`50a2e75893`, `1742dc1c27`, `0f82586a87`,
   `39858f8414`), the pre-rewrite reachability note, the one historical relative path
   (`47-UI-REVIEW.md`), the current-tree-clean and archived-copy-clean notes, the main-only subset
   distinction, the executed-rewrite record and the owner packet with the three lawful
   dispositions. Added `H18-1 handed-off evidence: none` to the ledger and registered it in the
   claims step (`handoffs=12`) and all five control mirrors. Appended citation and supersession
   notes to the frozen Phase 57 records without editing their bytes.

2. **Re-derived and froze the witness.** Wrote `data/expected/libretro-objective.ids` (38 rows:
   schedule, counts, geometry, 14 XRGB slot pixels, PCM windows, key ordinals), every value cited
   to the authored fixture/listing, the unchanged IVSS, the profile, `runner/frame_export.c` or
   `tools/pcm/ivs_refpcm.c` in the header. Committed it before any run; SHA-256
   `a55f94a8183f95821560a289b45c3579ac13027c18e062c79d0f35d5e686a242`. Added `--mode objective`
   with `--objective-ids` and `--objective-role` to the probe: geometry and `frames*2` extent are
   validated before any index, the C embeds no expected value and reads no Phase 57 record, and the
   judge prints every predicate plus `first` in the frozen order.

3. **Committed the standalone wrapper.** `tests/libretro-objective.sh` provides `positive`,
   `controls`, `corrupted` and `self-control`, copies the runner-process watchdog (armed before the
   run, marker before TERM, child reaped, 15 s bound), and initialises `rc`/`hung`/`wdbad` in the
   parent so no parent-read variable is assigned in a subshell. `beacon-stall` builds the scratch
   `beacon_to_bottom:` `MVII #1, R2` -> `CLRR R2` cart from the authored source and refuses
   unchanged bytes; the corrupted stand-ins edit scratch ids copies only.

## Verification

- Task 1: `git diff --check HEAD^..HEAD`, the census greps (four pairs, one path, reachability,
  three dispositions, no absolute home path), the `H18-1` row in the ledger and five mirrors, and
  `claims.sh` printing `handoffs=12` — all pass.
- Task 2: `cmake --build --preset dev --target ivs_libretro_probe` clean under `-Werror`; 38 ids
  rows; every citation grep; the probe references no Phase 57 receipt.
- Task 3: `sh -n` and `dash -n` clean; `sh tests/libretro-objective.sh self-control` exits 0; the
  case is absent from `runner-process.ids`.
- End-to-end smoke (dev preset, build-tree module/images): `positive result=pass first=none` with
  observed slot pixels matching the ids tuples, `pcm-prescore=0`, `pcm-tone-high=8858`,
  `pcm-tone-low=-1147`, call-5 global range 4,005-4,805, 8 runs/polls/video callbacks/audio batches,
  6,408 audio frames, `memory_view=0`. All four controls reject at their named predicates;
  `video-blank` keeps `pcm_tone=1`, `audio-blank` keeps every video predicate. Both corrupted
  stand-ins reject at exactly `initial` and `pcm-tone` with every other predicate still passing.

## Deviations from Plan

### Auto-fixed / documented issues

**1. [Observation - precondition wording] `.planning/STATE.md` was pre-modified alongside `state.json`**
- **Found during:** Task 1 precondition check.
- **Issue:** The precondition says the only pre-existing unstaged file is `.planning/state.json`,
  but `.planning/STATE.md` was also modified by the orchestrator.
- **Fix:** Treated `STATE.md` like `state.json` (orchestrator-owned) and staged neither. No tracked
  content was affected.

**2. [Observation - self-control count] The plan says "eight expectations" but enumerates nine**
- **Found during:** Task 3 wrapper design.
- **Issue:** The enumerated self-control set is one all-pass positive, four correctly rejecting
  controls and four failing stand-ins (9 checks), while the prose says eight.
- **Fix:** Implemented the enumerated behaviour (the all-pass baseline plus four controls plus four
  failing stand-ins) and printed `controls=4 stand-ins=4` (the eight discriminations) alongside the
  baseline. The self-control exits 0 only when every check holds.

## Auth gates

None.

## Known Stubs

None. No production, authored-source, IVSS, profile, palette or converter file was modified. The
module and `.info` stay build-only and uninstalled. Generated `.ivsc`/`.exec` images, captures and
scratch dirs stayed in the build tree or a per-task `mktemp -d`.

## Threat Flags

None beyond the plan's threat model (T-58-01, T-58-02, T-58-06, T-58-07). The census carries no
matched text, absolute home path or personal name; the ids digest is verified by the wrapper before
the first child; callback geometry and audio extent are validated before indexing; the watchdog and
`mktemp -d` scratch root bound the children.

## Self-Check: PASSED

- FOUND: `.planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-P2-CENSUS.md`
- FOUND: `data/expected/libretro-objective.ids`
- FOUND: `tests/libretro-objective.sh`
- FOUND: `tests/ivs_libretro_probe.c` (`--mode objective`)
- FOUND: `0a298adc` (opening records act)
- FOUND: `61b25760` (objective probe mode and ids)
- FOUND: `8535d50d` (standalone wrapper)
