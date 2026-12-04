---
phase: 43-make-a-moving-object-measurable
plan: "05"
subsystem: controls, registries
tags: [PLAY-03, important-gates, runner-process, test-inventory]

requires:
  - phase: 43-01
    provides: Fresh dev and release runner-process evidence for the objective and its three suppression cases.
  - phase: 43-02
    provides: Phase 5 and Phase 6 requirement-refusal mirrors.
  - phase: 43-03
    provides: Uncovered-gate and unknown-ID refusal mirrors.
  - phase: 43-04
    provides: Phase 7 uncovered-requirement refusal mirror.
provides:
  - PLAY-03 marked complete against the existing runner-process judge and gate.
  - Main registry pinned at 173 names and 513 rows.
  - Good-tree and stale-count mirrors reconciled with their intended refusal.
affects: [runner-process, important-gates, phase-43-verification]

actuals:
  tokens: 603.50
  tasks: 3
  commits: 4
commits: 4
plan_head_before: 2938bef2522eb1483abf6e7ad87338dc86142463
plan_head_after: 4e5d400ad84d96fd1db6541ec2120f5cf9db102b

tech-stack:
  added: []
  patterns:
    - Recompute each registry pin from its own file.
    - Keep the stale-count overlay one row below its inherited good-tree pin.

key-files:
  created: []
  modified:
    - .planning/REQUIREMENTS.md
    - .planning/phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md
    - .planning/phases/43-make-a-moving-object-measurable/43-03-SUMMARY.md
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - data/expected/listings.ids
    - data/expected/tests/asm.ids
    - data/expected/tests/pack.ids
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-count-stale/EXPECT
    - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids

key-decisions:
  - Use the existing listing, asm, and pack inventories for the build-only generated objective listing.
  - Complete PLAY-03 after the main mapping, all control mirrors, and both preset gates pass.

requirements-completed: [PLAY-03]
coverage:
  - id: D1
    description: PLAY-03 maps to the named runner-process judge and passes the complete two-preset gate.
    requirement: PLAY-03
    verification:
      - kind: integration
        ref: "sh tools/check/run-controls.sh with all ten Phase 43 controls; controls=10/10 at 4e5d400ad84d96fd1db6541ec2120f5cf9db102b"
        status: pass
      - kind: e2e
        ref: "sh tools/gate.sh and dash tools/gate.sh at 4e5d400ad84d96fd1db6541ec2120f5cf9db102b; identical gate: PASS lines"
        status: pass
      - kind: integration
        ref: "build/gate/dev/runner-process.txt and build/gate/release/runner-process.txt"
        status: pass
    human_judgment: false

duration: 41min 40s
completed: 2026-12-04
status: complete
---

# Phase 43 Plan 05: Make a Moving Object Measurable Summary

**PLAY-03 now resolves through the named runner-process judge, reconciled at 173/513 with all ten controls and both preset gates passing.**

## Performance

- **Duration:** 41 minutes 40 seconds
- **Started:** 2026-12-04T05:40:34Z
- **Completed:** 2026-12-04T06:22:14Z
- **Tasks:** 3
- **Files modified:** 14

## Accomplishments

- Completed PLAY-03 with the exact row `runner-process mutant runner-process.judge.mob-collision-objective PLAY-03` and the existing important-gates checker.
- Reconciled the main registry at 173 unique names and 513 rows. Both good-tree requirement records accept PLAY-03 at 60/73; the stale overlay remains 60/72 with no local pin and preserves its expected 72-versus-73 refusal.
- Passed all ten Phase 43 controls without changing their intended refusals.
- Preserved the authored listing in the build tree and registered its existing asm and pack checks. This adds three existing-suite IDs and changes the measured suite total to 5,188 expected, 5,182 executed, six skipped, and zero missing.
- Fresh dev and release runner artifacts show 2/2 input events consumed, guest MOB1 X 60→44, matching displayed-frame pixels, collision 0→2, and score 0→1. The same judge rejects response suppression at 2.9, rendered-motion suppression at 2.13, and collision-to-score suppression at 3.20.
- The frozen entry differential remains historical retention evidence; D10 and D11 stay outside this plan's acceptance.

## Verification Results

- Task 1 good-tree checker: passed at 60 names / 73 rows.
- Task 2 focused good-tree and stale-count control: passed, controls=1/1.
- Task 3 main important-gates checker: passed at 173 names / 513 rows.
- After each planned task commit, the dev runner-process sample passed 1/1: 41.59s, 43.33s, and 39.80s.
- After the integration correction, the dev asm and pack suites passed 2/2, and the tree and history hygiene checks passed.
- The integrated Phase 43 control run passed 10/10.
- Both full gates passed on verified commit 4e5d400ad84d96fd1db6541ec2120f5cf9db102b; their pass lines were byte-identical.
- Fresh runner-process TAP outputs: build/gate/dev/runner-process.txt and build/gate/release/runner-process.txt. The generated reports are build/gate/dev/runner/mob-collision-objective.report and build/gate/release/runner/mob-collision-objective.report.

```text
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=162 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=11 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=413 source=292 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=13 second-read=13/13 scanned=887 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3545 binaries-listed=0 rights-pinned=5/5 terms=9 doc-files=68 profile-keys=155 goldens=29 reports=33 host-dependent=3 release-only=2 mode=tree hygiene-files=3545 hygiene-selftest=3/3 history-commits=1 gates=173 lines=513 input-rows=31 input-policies=11 input-profile-fields=31 files=3545 listings=9 listing-words=1997 manifests=15 effective-yes=12 effective-no=3 rights=24 rights-cleared=3 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=142 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=68/68 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=15/15 runner-files=18 cases=14 sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57 state-rows=88 state-cuts=18 tests-expected=5188 tests-executed=5182 tests-skipped=6 tests-missing=0 docs=69 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

## Task Commits

1. **Task 1: Accept PLAY-03 in both good-tree requirement records** — `5394e238` (fix).
2. **Task 2: Keep the stale overlay one row short of its inherited pin** — `58f4bd2a` (fix).
3. **Task 3: Close PLAY-03 beside its existing gate row and pin** — `47e33fbb` (fix).
4. **Integrated gate correction:** Register the generated listing with the existing asm and pack inventories — `4e5d400a` (fix).

Execution started at `2938bef2522eb1483abf6e7ad87338dc86142463`; the verified implementation commit is `4e5d400ad84d96fd1db6541ec2120f5cf9db102b`.

## Files Created/Modified

- .planning/REQUIREMENTS.md — PLAY-03 checkbox, completion trace, and evidence links.
- data/expected/important-gates.ids and data/expected/important-gates-count.ids — named judge mapping and derived pin.
- tools/check/controls/_good/tree/.planning/REQUIREMENTS.md and its milestone mirror — accepted PLAY-03 records.
- tools/check/controls/_good/tree/data/expected/important-gates.ids and important-gates-count.ids — 60/73 good-tree mapping.
- tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids and EXPECT — retained 72/73 mismatch.
- data/expected/listings.ids, data/expected/tests/asm.ids, and data/expected/tests/pack.ids — existing checks for the build-only listing.
- 43-01-SUMMARY.md and 43-03-SUMMARY.md — removed literal temporary-directory paths rejected by hygiene.

## Decisions Made

- Keep the generated listing build-only and connect it to the existing listing, asm, and pack checks.
- Mark PLAY-03 complete only after the real registry mapping and integrated gate evidence agreed.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Register the generated objective listing in existing suites**

- **Found during:** Integrated verification.
- **Issue:** The existing asm suite discovers every fixture assembly source, and the pack suite checks each registered listing. The new source builds its listing in each preset build tree, but the listing and suite inventories lacked entries, so the full gate failed.
- **Fix:** Added the build/dev listing path and one asm ID plus two pack IDs to the existing inventories. The listing remains build-only. The measured total is 5,188 expected executions, up from the plan's 5,182.
- **Files modified:** data/expected/listings.ids, data/expected/tests/asm.ids, data/expected/tests/pack.ids.
- **Verification:** Dev asm and pack suites passed 2/2; the final sh and dash gates passed with zero missing tests.
- **Committed in:** `4e5d400a`.

**2. [Rule 3 - Blocking] Remove temporary-directory paths from prior summaries**

- **Found during:** Integrated verification.
- **Issue:** The tree and history hygiene checks rejected literal temporary-directory examples in the 43-01 and 43-03 summaries.
- **Fix:** Reworded the examples without changing their cleanup evidence.
- **Files modified:** .planning/phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md, .planning/phases/43-make-a-moving-object-measurable/43-03-SUMMARY.md.
- **Verification:** Both hygiene checks passed, and the full gates passed.
- **Committed in:** `4e5d400a`.

**Total deviations:** 2 auto-fixed blocking integration issues.
**Impact on plan:** The correction adds three IDs to existing suites; it adds no gate step, gate name, control, fault, golden, dependency, or installed artifact.

## Issues Encountered

The first full gate exposed the missing suite inventory entries and the hygiene findings described above. The initial dash retry also found the prior task-owned build/gate results directory; after preserving and clearing that output, dash passed with the same summary line as sh.

## Cleanup

After the required state helper calls, the task-owned scratch directory and saved state.json snapshot were removed. The generated Finder metadata was removed; final build/gate reports remain available for verification.

## User Setup Required

None — no external configuration is required.

## Next Phase Readiness

PLAY-03 is complete and the five Phase 43 plans are ready for phase-level verification. The dev and release runner reports from the verified commit are preserved under build/gate. D10 physical measurement and D11 owner-local image runs remain unperformed and outside this phase's acceptance.

---
*Phase: 43-make-a-moving-object-measurable*
*Plan: 05*
*Completed: 2026-12-04*

## Self-Check: PASSED

- Summary exists at the scoped phase path.
- All four task commits are ancestors of the verified implementation commit.
- The measured plan commit count is four.
- The modified-file scan found no stub patterns.

