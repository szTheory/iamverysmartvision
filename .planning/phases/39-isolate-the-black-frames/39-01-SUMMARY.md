---
phase: 39-isolate-the-black-frames
plan: "01"
subsystem: testing
tags: [C17, CMake, IVSS, Libretro, raw-video]

requires: []
provides:
  - Bounded PLAY-01 finding across guest progress, raw frame slots, and the project adapter callback
  - Same-judge falsifier evidence for missing, blank, frozen, altered, and invalid-layout observations
affects: [phase-40-play-one-objective]

actuals:
  tokens: 3815
  tasks: 3
  commits: 0
plan_head_before: f926c50d659d1cc6cd6f1c3ca78735a630778807
plan_head_after: f926c50d659d1cc6cd6f1c3ca78735a630778807

tech-stack:
  added: []
  patterns:
    - Temporary C17 capture and judge at the runner raw-slot and Libretro callback seams
    - Pair callbacks by ordinal only after exact raw and callback counts agree

key-files:
  created:
    - .planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md
  modified:
    - .planning/ROADMAP.md
    - .planning/REQUIREMENTS.md
    - .planning/STATE.md

key-decisions:
  - "Keep product code unchanged because the bounded authored path did not reproduce a guest/raw/callback mismatch."
  - "Treat frame 0 as an undisplayed startup baseline with init marker 0000; expect marker 03C5 from frame 1."

requirements-completed: [PLAY-01]

coverage:
  - id: D1
    description: "Bounded guest, raw-slot, and callback observation with intended same-judge negative controls"
    requirement: PLAY-01
    verification:
      - kind: integration
        ref: "/private/tmp/ivs-v0.9.0-autonomous.zWLyTp/phase39/probe.sh observe; three complete runs recorded"
        status: pass
      - kind: integration
        ref: "/private/tmp/ivs-v0.9.0-autonomous.zWLyTp/phase39/probe.sh controls; two control sets recorded"
        status: pass
      - kind: integration
        ref: "/private/tmp/ivs-v0.9.0-autonomous.zWLyTp/phase39/probe.sh verify-result"
        status: pass
    human_judgment: false

duration: 42min
completed: 2026-12-02
status: complete
---

# Phase 39 Plan 01: Isolate the Black Frames Summary

**Four bounded captures matched across guest progress, raw slots, and copied adapter callbacks; the authored path did not reproduce a black-frame mismatch.**

## Performance

- **Duration:** 42 minutes
- **Started:** 2026-12-02T21:36:13Z
- **Completed:** 2026-12-02T22:18:30Z
- **Tasks:** 3
- **Tracked files changed:** 4, including this summary and planning bookkeeping

## Accomplishments

- Captured the project-authored Lamp Tone idle scenario over 13 frames from source commit f926c50d659d1cc6cd6f1c3ca78735a630778807, using profile intv-2609-ntsc-family-p1, a runner ceiling of 806,568 ticks, a 10,000 ms wall limit, and a 198,848-byte raw-output cap. Runs were run.xRux0x, run.TUDNYJ, and run.0pmY2y. Each produced 13 guest checkpoints, raw slots, and copied callback records. All three raw-slot files had SHA-256 59292f6e66ea44325f19379a00c3de37270964501bf2d66c4302beed1a577a94; all three callback files had SHA-256 f8c3ed75c5aa7c6cacc3b75dd62829ae0dffbbc1cc594012a085b9b6cca3b5b5.
- Checkpoints targeted 10,000 + 59,736k ticks for k=0..12; observed progress samples ranged from 10,024 through 726,860 ticks. Raw slot events covered ticks 59,736 through 776,568 with indices 0..12. Frame 0 was undisplayed with zero-valued marker pixels in both observations. Frames 1–12 advanced the guest counter from 1 through 12, reported init marker 03C5, were displayed, and matched the three raw marker expectations (1, 1, 0) and adapter preview values (0x002222AA, 0x002222AA, 0x00000000). Callback geometry was 159×96 with 636-byte pitch; rows were paired to raw slots by ordinal after both counts equaled 13.
- Both control runs accepted the live stream before and after nine negative controls. Missing or truncated raw streams failed their count/structure checks; blank raw pixels, a flipped display flag, frozen guest progress, a missing callback, an altered callback marker, and invalid callback pitch each failed on the intended predicate. Invalid pitch was exercised with an absent pixel pointer, and the judge rejected it without dereferencing it.
- Recomputed before/after manifests were identical: 38 gate steps, 420 controls, 238 faults, 29 goldens, 11 package-prefix files, zero listed binaries, 173 gates across 511 rows, 2,585 test IDs / 5,170 expected executions, 29 claims (28 provisional, one established), and 11 handoffs. Tracked file checks passed with 3,456 files and all five pinned-rights entries present.

## Observation Boundary

The tested path was the project-authored Lamp Tone idle IVSS with generated project-authored images, profile intv-2609-ntsc-family-p1, the project runner's raw video slots, and a separately loaded project Libretro module driven by an idle fake frontend. The callback provides no frame index or tick, so attribution is by ordinal after exact count checks. This does not show what a real frontend displayed and does not test owner-held or commercial images, physical hardware, or a real title.

The first run's original temporary judge verdict was measured-deviation: it expected init marker 03C5 at frame 0. The authored derivation places marker storage later in startup; the frame-0 checkpoint is at target tick 10,000 and was sampled at 10,024, before that store. The task-local judge was calibrated to expect 0000 at frame 0 and 03C5 from frame 1. The original capture was preserved and re-read without modification: it then passed, as did the tracer rerun and final fresh capture. The evidence therefore supports bounded non-reproduction for this authored path; it does not explain an occurrence on a different input or after the frontend callback.

The next discriminating observation is a rights-cleared, repeatable occurrence with both the callback receipt and the frontend presentation result recorded for that same occurrence. If the callback is already black, compare it with the guest and raw witnesses before tracing any later layer.

## Verification

- Task 39-01-01: observe ran for the first capture, tracer rerun, and final capture. The tracer rerun and final capture were accepted; the preserved first capture was accepted by the calibrated read-only recheck.
- Task 39-01-02: controls ran twice; each set contained positive-before/after checks and nine intended negative controls.
- Task 39-01-03: verify-result passed with 3 observation runs, 2 control sets, final accepted result, and unchanged invariant manifests.
- A fresh Release configure took 0.32 seconds and building ivs_run, ivs_retro_libretro, and ivs_images took 0.92 seconds. Observation and control durations are recorded in runs.tsv at one-second timestamp resolution; each capture completed within one second and each control invocation completed within the same timestamp second.
- The full sh/dash gate suites were not run because this was the investigation-only branch with no tracked product or vector change. The plan's task-local checks and file-derived invariant comparison passed.

## Task Commits

No task-level repository commits were needed: the capture, judge, controls, generated images, and evidence remained in task-owned scratch. The final planning metadata commit is recorded in the executor receipt.

## Files Created or Modified

- .planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md — bounded finding, evidence limits, verification results, and invariant arithmetic.
- .planning/ROADMAP.md — phase 39 plan progress.
- .planning/REQUIREMENTS.md — PLAY-01 traceability.
- .planning/STATE.md — execution position and session records.

## Decisions Made

- Keep the core and adapter unchanged because the complete authored streams agreed after the judge's startup expectation was corrected.
- Record frame 0 as the expected undisplayed startup baseline, not as an active frame.
- Keep the result scoped to the authored software path; a clean callback alone cannot establish downstream frontend presentation.

## Deviations from Plan

### Task-local judge calibration

- **Found during:** Task 39-01-01
- **Issue:** The initial judge expected init marker 03C5 at the frame-0 sample, before the authored program stores it.
- **Adjustment:** Calibrated the scratch-only judge to expect 0000 at frame 0 and 03C5 from frame 1, and retained target and actual progress sample ticks separately.
- **Evidence:** The immutable first capture passed the calibrated read-only recheck; two subsequent fresh captures passed; the original verdict and capture remain recorded separately.
- **Tracked product change:** None.

### Requirement status helper did not accept the active row

- **Found during:** Plan bookkeeping
- **Issue:** requirements.mark-complete left PLAY-01 unchanged because the traceability row was Active, a status the helper does not advance.
- **Adjustment:** After confirming the non-reproduction exit evidence above, updated both the requirement checkbox and traceability status to Complete with the summary as evidence.
- **Verification:** The checkbox and row both read complete; the GSD update-plan-progress command reports one plan and one summary.
- **Tracked product change:** None.

**Total deviations:** 3, limited to task-local measurement, workflow metadata, and a verifier-requested liveness control. No product scope was added.

## Issues Encountered

The first judge verdict reflected its startup expectation rather than a guest/raw/callback mismatch. Source derivation and repeated measurements resolved that discrepancy without changing product code.

## Verification Follow-up 2026-12-02

The phase verifier found that the adapter recorder had no watchdog around its 13 `retro_run` calls, despite the plan requiring a task-local watchdog and project policy requiring a stand-in that confirms the liveness guard expires when a call stalls. The scratch-only recorder now arms a 10-second SIGALRM around that loop. A task-local hang stand-in waits in the same loop with a 1-second deadline; it exited 124 with the watchdog marker before an independent 5-second KILL timeout. No task process remained.

A new bounded observation (`run.el7oym`) passed with the watchdog-enabled recorder. A third live control set passed all nine existing negative controls, and the watchdog stand-in passed. The final result check reports four complete observation runs, three same-judge control sets, one watchdog stand-in, and accepted final evidence. Each run/control manifest validates; the raw and callback hashes match the earlier captures.

The original evidence baseline predates two allowed planning records: this summary and 39-SECURITY.md. The follow-up result check confirms exactly those two tracked paths were added, none were removed, and all other invariant counts and content hashes match the original baseline. The run ledger still contains two malformed/orphan rows, but each actual capture and control has its own intact terminal record and validated directory manifest.

No product source, fixture, dependency, or release artifact changed. The updated evidence remains in task-owned scratch for the verifier's refreshed report; cleanup follows after process inventory.

## User Setup Required

None.

## Next Phase Readiness

The refreshed 6/6 phase report is passed. Remove task-owned scratch only after the report and process inventory are confirmed; a later frontend-specific black-frame report needs a same-occurrence callback receipt and frontend presentation result before it can be localized past the adapter.

## Phase Exit Line

steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0  
gates=173 lines=511 claims=29 provisional=28 established=1 handoffs=11  
tests-expected=5170 tests-executed=not-run tests-skipped=not-run tests-missing=not-assessed  
invariants-before=steps 38; controls 420; faults 238; goldens 29; prefix-files 11; binaries 0; gates 173/511; tests 2585/5170; claims 29 (28 provisional, 1 established); handoffs 11; rights 24 (3 cleared, 5 pinned)  
invariants-after=steps 38; controls 420; faults 238; goldens 29; prefix-files 11; binaries 0; gates 173/511; tests 2585/5170; claims 29 (28 provisional, 1 established); handoffs 11; rights 24 (3 cleared, 5 pinned)  
invariants-unchanged=yes  
black-frame=bounded non-reproduction on project-authored 13-frame Lamp Tone idle guest/raw/adapter path; no frontend presentation result  
objective=not-this-phase  
reference=not-this-phase  
operator-only observations=not-performed: no real frontend or physical-console result was supplied

## Self-Check: PASSED

- Summary file exists and records four observation runs, three control sets, the watchdog hang control, the corrected first-run recheck, and invariant arithmetic.
- The task-local verify-result command passed; all eight run/control manifests validate.
- No task-level repository commits were expected; the plan base remained f926c50d659d1cc6cd6f1c3ca78735a630778807 before the planning metadata commit.
- The refreshed phase verifier report passed all six must-haves; scratch cleanup follows process inventory.

---
*Phase: 39-isolate-the-black-frames*
*Completed: 2026-12-02*
