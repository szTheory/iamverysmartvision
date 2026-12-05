---
phase: 47-localize-missing-playfield-geometry
plan: '01'
subsystem: testing
tags: [stic, ivss, video, libretro, evidence]
requires: []
provides:
  - Frozen authored FGBG baseline and paired geometry witness.
  - Bounded no-reproduction result with native and callback controls.
affects: [VIS-02, VIS-03, visual-roadmap]
actuals:
  tokens: 5635
  tasks: 3
  commits: 5
  plan_head_before: b7104aa79751784ebe34d25979174d38ac1a55b7
  plan_head_after: bde131eb78439b7fc643cfcae81e6dfb0af9aecb
tech-stack:
  added: []
  patterns:
    - Freeze independently derived pixels before measurement and reuse the same assertions for controls.
    - Read callback pixels within callback lifetime and use missing-callback and NULL-data liveness stand-ins.
key-files:
  created:
    - .planning/phases/47-localize-missing-playfield-geometry/47-ORACLE.md
    - .planning/phases/47-localize-missing-playfield-geometry/47-RESULT.md
    - .planning/phases/47-localize-missing-playfield-geometry/47-01-SUMMARY.md
  modified:
    - .planning/phases/47-localize-missing-playfield-geometry/47-VALIDATION.md
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
key-decisions:
  - VIS-01 closes with a bounded authored evidence gap; title-specific behavior remains unverified.
  - Defer Phase 48 because no relevant geometry failure was reproduced.
  - Defer Phase 49 because no separate judgeable transition sequence was available.
patterns-established:
  - Use authored asymmetric GROM and GRAM patterns to separate source, clear bits, progress, and sprite delivery.
  - Compare native and callback pixels before drawing conclusions about host presentation.
requirements-completed: [VIS-01]
coverage:
  - id: D1
    description: Bounded authored geometry evidence, no-reproduction disposition, and reopening condition.
    requirement: VIS-01
    verification:
      - kind: integration
        ref: 'sh "$IVS_PHASE47_TMP/probe.sh" verify-result'
        status: pass
      - kind: other
        ref: 'sh tools/gate.sh and dash tools/gate.sh; byte-identical results'
        status: pass
    human_judgment: false
duration: 54min
completed: 2026-12-05
status: complete
---

# Phase 47 Plan 01: Localize Missing Playfield Geometry Summary

**The authored geometry witness and its controls pass at the native and callback seams; no relevant failure was found to repair.**

## Performance

- **Duration:** 54 minutes.
- **Started:** 2026-12-04T23:26:30-05:00 (task scratch initialization).
- **Completed:** 2026-12-05T00:19:38-05:00.
- **Tasks:** 3.
- **Phase deliverable files:** 3.

## Accomplishments

- Froze expectations before measurement and replayed the existing baseline at 25/25 assertions.
- The paired authored scene passed 35/35 assertions; the GROM omission failed exactly six target assertions, and the stalled control failed its early progress marker while preserving early frame signals.
- The Release libretro module delivered five live callbacks; positive target samples passed and the omitted GROM pattern produced exactly the expected six XRGB mismatches.
- Recorded the bounded no-reproduction outcome and completed VIS-01. No source or runtime behavior changed.

## Task Commits

1. **Task 1: Freeze hypotheses and replay baseline** — `e04ff1172b83b77324314ef1d6d25a5a51d20acf`.
2. **Task 2: Run paired witness and controls** — `31ad42c97a24822fdebea431f1856791c49a69ea` (oracle contingency frozen before the witness).
3. **Task 3: Record the boundary result** — `46dc4d089bca4152001316373b63b7980536254a`, `a853af1c88ee9218b91cbd5cd13a4980afa8a4cd`, and `bde131eb78439b7fc643cfcae81e6dfb0af9aecb`.

## Verification

- Baseline: 25/25 pass, one 159×96 frame, 15,296 video bytes, F-D1 frame hash matched.
- Paired scene: 35/35 pass; markers were 2 at tick 150,020 and 4 at tick 260,020; BACKTAB `020B`/`0A14`, displayed slots 1 and 3, sprite sample and four-slot count matched.
- GROM omission: six foreground failures at `(32,32)`, `(34,36)`, `(38,37)` in frames 1 and 3; the other 29 assertions passed.
- Stalled control: marker `02F1` expected 2, got 0; the other nine early assertions passed, and the runner stopped before terminal assertions.
- Callback positive: five non-null 159×96 callbacks, pitch ≥636 and 18 target checks passed. Callback omission rejected the same six GROM foreground pixels; GRAM, sprite and liveness checks passed.
- `probe.sh verify-result`: PASS. `git diff --check` and tree hygiene passed; hygiene checked 3,605 files and self-test 3/3.
- Both shell gates passed with identical lines. Inventory deltas between the two shell runs were zero; tests-missing was 0, with 5,188 expected, 5,182 executed, and 6 skipped.

Exact gate line shared by `sh` and `dash`:

```text
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=173 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=11 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=413 source=292 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=13 second-read=13/13 scanned=887 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3605 binaries-listed=0 rights-pinned=5/5 terms=9 doc-files=68 profile-keys=155 goldens=29 reports=33 host-dependent=3 release-only=2 mode=tree hygiene-files=3605 hygiene-selftest=3/3 history-commits=1 gates=173 lines=513 input-rows=31 input-policies=11 input-profile-fields=31 files=3605 listings=9 listing-words=1997 manifests=15 effective-yes=12 effective-no=3 rights=24 rights-cleared=3 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=142 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=68/68 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=15/15 runner-files=18 cases=14 sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57 state-rows=88 state-cuts=18 tests-expected=5188 tests-executed=5182 tests-skipped=6 tests-missing=0 docs=69 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

- **Linux workflow replay:** Not run; this local plan required the macOS `sh` and `dash` gates and did not start hosted CI.

## Deviations

**1. [Rule 3 - GSD completion format] Aligned requirements metadata with the GSD completion command.**
- **Found during:** Post-plan state update.
- **Issue:** `requirements.mark-complete VIS-01` returned `not_found` because the requirement ID was bolded together with its title and the traceability table had no `Status` cell.
- **Fix:** Made each requirement ID a standalone bold token, added the status column, and moved VIS-02/VIS-03 to the conditional section. The GSD command then marked VIS-01 complete in both required surfaces; conditional requirements remain deferred.
- **Files modified:** `.planning/REQUIREMENTS.md`.
- **Verification:** `requirements.mark-complete` returned `marked_complete: [VIS-01]` and `write_set_complete: true`.

The optional GUI check was not a plan deviation: the plan permits recording an unobserved presentation seam when no permitted check can answer it. RetroArch was already open in the user's session, so it was left untouched. The bounded `--help` attempt was only a command-flag feasibility probe, not a plan verification, and its isolated process exited without output; the result records the needed comparison.

## Issues Encountered

- Scratch report parsing initially assumed assertion numbering reset per step; it was corrected for the runner's global numbering and then passed.
- Host GUI presentation remains unobserved; no project content was loaded into the user's open session.

## Next Phase Readiness

Phase 48 is deferred until a permitted deterministic witness reproduces a relevant geometry failure. Phase 49 is deferred until a separate permitted transition sequence has independent frame and display expectations. BurgerTime remains unverified; no owner action is needed now.

## Cleanup

Task-owned scratch was removed after the verification results were recorded here; the scratch path is absent. Shared `build/dev` and `build/release` caches and the user's open RetroArch session were left untouched. The orchestrator scratch directory remains available for final cleanup.

## Self-Check: PASSED (rechecked after cleanup)

All three phase artifacts and this summary exist; each of the five measured plan commits is an ancestor of HEAD; task-owned scratch is absent.

