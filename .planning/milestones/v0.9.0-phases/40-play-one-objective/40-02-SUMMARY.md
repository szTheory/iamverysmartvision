---
phase: 40-play-one-objective
plan: "02"
subsystem: testing
tags: [intellivision, cp1610, ivss, runner-process, negative-controls]
requires:
  - phase: 40-01
    provides:
      - Authored Beacon Catch program, generated listing, fixture manifests, and frozen IVSS schedule.
provides:
  - Beacon Catch runner-process result with live input, guest-state, raw-video, PSG, and raw-audio observations in dev and release.
  - Same-judge report and program stand-ins for the planned playability predicates.
  - Reconciled test inventories and W32 counts for the Phase 40 exit.
affects: [41]
actuals:
  tokens: 10749.75
  tasks: 2
  commits: 2
plan_head_before: 52e15ed91f421b020b3fa31ba0b192625b2ac0e3
plan_head_after: 984494eb3736c54283d7f1d4db388573fd7ef479
tech-stack:
  added: []
  patterns:
    - The existing runner-process TAP judge exercises the canonical IVSS scenario and each isolated stand-in under its current watchdog.
    - Preset-neutral test IDs describe CTest results shared by dev and release.
key-files:
  created:
    - .planning/phases/40-play-one-objective/40-02-SUMMARY.md
  modified:
    - tests/runner-process-tap.sh
    - data/expected/runner-scenarios.ids
    - data/expected/tests/runner-process.ids
    - data/expected/tests/pack.ids
    - data/expected/important-gates-excluded.ids
    - .planning/phases/39-isolate-the-black-frames/39-01-PLAN.md
    - .planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md
    - .planning/phases/39-isolate-the-black-frames/39-SECURITY.md
    - .planning/phases/39-isolate-the-black-frames/39-VERIFICATION.md
    - .planning/phases/40-play-one-objective/40-01-PLAN.md
    - .planning/phases/40-play-one-objective/40-02-PLAN.md
    - .planning/phases/40-play-one-objective/40-RESEARCH.md
key-decisions:
  - "Keep the new case in runner-process and use its existing judge and 60-second process watchdog for program variants."
  - "Add two unique preset-neutral pack IDs for the new build-only image; each is expected once in dev and once in release."
  - "Keep PLAY-02 Active and Phase 40 In Progress until the execute-phase verifier and required post-phase gates pass."
requirements-completed: []
coverage:
  - id: D1
    description: "The canonical Beacon Catch scenario passes through runner-process in both presets with separate live observations."
    requirement: PLAY-02
    verification:
      - kind: integration
        ref: "sh tools/gate.sh (dev and release CTest, runner-process case, report comparison)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Same-judge stand-ins independently reject missing/ignored input, frozen progress or beacon, wrong title or score pixels, suppressed display, mistimed action, missing PSG write, and absent or silent audio."
    requirement: PLAY-02
    verification:
      - kind: integration
        ref: "ctest --preset dev -R '^runner-process$' -V; sh tools/gate.sh"
        status: pass
    human_judgment: false
  - id: D3
    description: "The full gate inventories reconcile with W32 and all protected counts remain stable."
    verification:
      - kind: integration
        ref: "sh tools/gate.sh; tools/check/steps/tests-inventory.sh"
        status: pass
    human_judgment: false
duration: 46min
completed: 2026-12-02
status: complete
---

# Phase 40 Plan 40-02: Durable Beacon Catch runner evidence Summary

**The existing runner-process case now accepts the canonical Beacon Catch run and rejects each planned false-positive stand-in in dev and release.**

## Performance

- **Duration:** approximately 46 minutes; the first task log was recorded at 21:01 EST on 2026-12-02.
- **Completed:** 2026-12-02 21:41 EST.
- **Tasks:** 2.
- **Task commits:** 2, measured from the persisted plan ledger.
- **Files changed:** 15 committed plan and required reconciliation files; the pre-existing `.planning/state.json` was left unstaged.
- **Measured diff scale:** 42,999 changed diff characters / 4 = 10,749.75 tokens. This covers the two task commits before the summary and GSD metadata commit.

## Accomplishments

- Registered `beacon-catch-objective` in the existing `runner-process` TAP path. The single case publishes one positive result and diagnostic comments for each stand-in in each preset.
- Exercised framed report stand-ins and real source/IVSS variants through the same report guards, runner process, verdict framing, and judge. Title and score pixel variants remain distinct and each failed only its intended assertion.
- Kept the positive report available for the existing dev/release comparison. The full gate confirmed the Beacon Catch report bodies match after `host.calls` lines are removed.
- Reconciled the preset-neutral pack inventory and the gate's existing planning hygiene/close-record records without adding a gate step, control, fault, golden, package, binary, or dependency.

## Canonical Fixture and Positive Observations

The tracked scenario is `data/scenarios/beacon-catch-objective.ivss` (SHA-256 `632fb4103c0a26838aa652867bb1405d52b1240ad2f23510d13b9d8fc4b06dfd`). It is paired with `fixtures/FX-beacon-catch-1/beacon-catch.asm` (SHA-256 `3e4ea43f4310a9db541d9be4a69e0ed47c4c5ba1fdf8de7c5eb955f244b9f4dc`), its exact generated listing (SHA-256 `8645a43a940305f3bab6ce26ca2168e85ba03a0b03d5bf2feeb9a786c41580ca`), and the separate program and scenario provenance manifests. The scenario manifest records `recipe: null`; generated IVSC output remains build-only.

| Observation domain | Executed result |
|---|---|
| Run bound | IVSS final stop at 520,000 master ticks; `wall-timeout-ms 10000`; existing `run_one` 60-second watchdog retained. |
| Logical input | Four scheduled events at 100,000, 160,000, 220,000, and 280,000 ticks; `input.events=4`, `input.consumed=4`. |
| Guest state | The guest reached progress 8 and score 1; the score remained stable after release. The catcher/beacon state and score write were asserted independently. |
| Raw video | Eight delivered slots: startup slot 0 plus captured frames 1–7, within the 16-frame runner limit. Moving beacon markers, catcher marker, late title pixel `(120,8)=3`, and score pixel `(123,24)=6` passed separately. |
| PSG writes | Ten PSG log records. The catch wrote address 13/value `000F` from `cpu-write`; the shutoff wrote address 13/value `0000`. |
| Delivered raw audio | 32,501 samples. At tick 320,000 channel C was 15; at tick 320,256 channel C was 0; at tick 480,000 all channels were silent. |
| Host presentation | Not observed by this runner check. |
| Operator-only observations | None this phase. |

The original IVSS expectations were frozen before the successful direct scenario in Plan 40-01. Code review later found that the source disabled channel C's tone generator, so the nonzero sample at tick 320,000 represented a DC level rather than a tone. Commit `f21dea85` enables and programs channel C and adds the tick-320,256 transition assertion. Its expected value was derived from the PSG divider cadence before rerunning the positive case; the same-judge control changes the mixer back to tone-disabled and fails only this new assertion.

## Same-Judge Stand-In Results

The positive `runner-process.scenario.beacon-catch-objective` result passed in dev and release. Both TAP outputs recorded the positive counts and the intended stand-in failure sets below. Program variants ran with isolated content/report paths and the existing watchdog; report variants were framed and checked by the same field predicates. Post-fix focused `runner-process` CTest passed with 191 executed, 3 expected skips, and 0 failures. The assembler regeneration check passed 1/1 in 5.19 seconds.

| Stand-in | Exact intended finding or failed assertions |
|---|---|
| Missing `input.events` field | `input-events-missing` |
| `input.consumed=3` with four scheduled events | `input-consumed-mismatch` |
| Zero delivered audio samples | `audio-samples-not-positive` |
| Input ignored | `2.14` |
| Progress frozen | `2.12` |
| Beacon frozen | `4.27, 4.28, 4.30, 4.31, 4.32, 4.33, 4.35` |
| Wrong title glyph color | `5.58`; score assertion `5.59` passed |
| Wrong visible score-marker color | `5.59`; title assertion `5.58` passed |
| Display strobe suppressed | `5.54, 5.55` |
| Mistimed action | `4.30, 4.31, 4.32, 4.33`; the action was polled and held through the later catch window |
| PSG write suppressed | `4.31, 4.32, 4.33` |
| Silent tone | `4.32, 4.33`, with guest progress still successful |
| Tone generator disabled while amplitude is nonzero | `5.60` only; scratch IVSS updates the mixer-log expectation to `$003C`, and the canonical tone transition assertion still detects the DC output (`failures=5.60`) |

Every real variant exited as `guest-fail` with exit 10, the named assertion detail, and its exact planned failure set. The title/score counterpart assertions and other assertions reached in their checkpoint passed. The full gate reported the same TAP case in both presets; each runner-process suite had 191 executed, 3 expected operator-content skips, and zero failures.

## Gate and W32 Reconciliation

Cheap preflight checks passed before the full gate: manifests `13` (`10` effective yes, `3` effective no; `24` rights rows, `3` cleared), listings `8` / `1,786` words, and files `3,474` / `0` listed binaries. After CR-01 was fixed, the sh-invoked gate completed in 172 seconds (CTest 54 seconds) and the dash-invoked gate completed in 276 seconds (CTest 77 seconds); both reported `gate: PASS steps=38/38`. The gates report each preset passed; they do not retain individual per-preset CTest wall times.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=511 claims=29 provisional=28 established=1 handoffs=11
tests-expected=5178 tests-executed=5172 tests-skipped=6 tests-missing=0
invariants-before=38/420/238;29/11/0;173/511;29(28/1)/11 invariants-after=38/420/238;29/11/0;173/511;29(28/1)/11 invariants-unchanged=yes
black-frame=not-this-phase
objective=beacon-catch-objective pass in dev and release; input=4/4; progress=8; score=1; video-slots=8; psg-records=10; raw-audio-samples=32501; channel-C=15@320000,0@320256,0@480000
reference=not-this-phase
operator-only observations=none this phase
```

| Measure | Pinned base `60ac58b6d52d0125a5103892a871b191e44aedbe` | After Phase 40 Plan 40-02 |
|---|---:|---:|
| Gate-step IDs / registered controls / fault rows | 38 / 420 / 238 | 38 / 420 / 238 |
| Golden files / installed package files / listed binaries | 29 / 11 / 0 | 29 / 11 / 0 |
| Important-gate IDs / active rows | 173 / 511 | 173 / 511 |
| Claims (provisional / established) / handoffs | 29 (28 / 1) / 11 | 29 (28 / 1) / 11 |
| Fixture manifests / listing IDs | 11 / 7 | 13 / 8 |
| Assembler IDs / runner-process IDs | 56 / 193 | 57 / 194 |
| Runner scenarios / scenario pairs | 36 / 4 | 37 / 4 |
| Total test IDs / expected two-preset executions | 2,585 / 5,170 | 2,589 / 5,178 |

The only differences in the protected counts are the two Phase 40 fixture manifests, one listing, one assembler-regeneration ID, one runner-process scenario ID, and two pack-result IDs. Each ID is expected once in both presets. The two pack cases already existed as generated CTest results for the build-only Beacon Catch image; adding their names to the preset-neutral `pack.ids` inventory reconciled four dev/release result occurrences without adding tests. The protected gate-step, control, fault, important-gate, golden, package, and control directories match the pinned base. The separate `important-gates-excluded.ids` row is a close-record disposition and does not change the active important-gate inventory.

## Necessary Reconciliation Deviations

**1. Added the two preset-neutral Beacon Catch pack IDs.**

- **Found during:** Task 2 full-gate inventory check.
- **Issue:** The new build-only image caused the existing pack suite to publish `pack.words-ivs-beacon-catch-1` and `pack.trailer-ivs-beacon-catch-1` in each preset; the prior inventory omitted them.
- **Fix:** Added the two unique IDs to `data/expected/tests/pack.ids`. No CTest registration or test was added.
- **Verification:** The inventory step passed with `tests-expected=5178`, `tests-executed=5172`, `tests-skipped=6`, and `tests-missing=0`; the final full gate passed.
- **Commit:** `984494eb`.

**2. Redacted private planning paths and recorded the Phase 39 diagnostic as close-record-only.**

- **Found during:** First Task 2 full-gate run.
- **Issue:** `hygiene` reported private paths in seven Phase 39/40 planning records; `important-gates` reported the completed Phase 39 `PLAY-01` diagnostic as both `complete-uncovered` and `uncovered-gate`.
- **Fix:** The orchestrator removed private home/scratch paths from four Phase 39 artifacts and three Phase 40 planning records, then recorded `PLAY-01` as `close_record_only` in the existing exclusion ledger. No history was rewritten and no active gate was added or removed.
- **History finding detail:** The initial log retained only the synthetic ID prefix `68b82bf243`. A reproduction preserved full mapping `522a322836744455802e33aeaee1f451af87f8c0 → hygiene-history-home-path`. `hygiene-history.sh` builds a throwaway repository containing one commit from the current file list and calls `hygiene.sh --history` without `--since`; that mode scans `--all` over that one-commit snapshot, not the real branch history or an incremental range. The matching lines were the installed-GSD absolute paths in the two Phase 40 plan execution-context blocks. The path cleanup removed them; the final gate passed `hygiene` and `hygiene-history` with `history-commits=1`.
- **Verification:** The final full gate passed all 38 steps, including `important-gates`.
- **Commit:** `984494eb`.

## Decisions Made

- Keep the objective in the existing `runner-process` path and preserve its 60-second watchdog.
- Keep state, scheduled input, raw video, PSG writes, and delivered raw audio as distinct observations.
- Leave PLAY-02 Active and the Phase 40 roadmap checkbox open until the execute-phase verifier and required post-phase gates pass.

## Task Commits

1. **Task 1: Run the canonical case and its intended failures in runner-process** — `f75a92ec` (`feat`).
2. **Task 2: Verify both presets and reconcile Phase 40 evidence** — `984494eb` (`fix`; includes the inventory and gate-hygiene reconciliations).
3. **Review correction CR-01** — `f21dea85` (`fix`; synthesize a channel C tone and discriminate it from DC output).

The GSD summary/STATE/ROADMAP metadata commit is separate from these task commits.

## Verification Boundary and Cleanup

The post-fix targeted process test, assembler regeneration check, and both full dev/release gate shells passed. Both full gates reported 38/38 steps, 420 controls, 5,178 expected tests, 5,172 executed, 6 skipped, and 0 missing. The final plan bookkeeping records the position as ready for phase verification; it does not close PLAY-02 or mark Phase 40 verified. The execute-phase verifier and required post-phase gates remain the next workflow step.

## Post-Review Correction

The first code review found CR-01: channel C had a nonzero amplitude but its tone generator was disabled, so one nonzero raw sample did not establish a synthesized tone. The correction in `f21dea85` enables the channel C tone generator, sets its period, adds a second waveform sample, and adds the tone-disabled same-judge negative control. The corrected canonical run reports C=15 at tick 320,000 and C=0 at tick 320,256; the negative control fails only assertion 5.60. The post-fix code review is clean, and the security audit reports all seven threats closed. See `40-REVIEW.md`, `40-REVIEW-DISPOSITION.md`, and `40-SECURITY.md` for the durable review and security records.

The gate's dev/release report-body comparison completed before cleanup. Task-owned process sessions exited; task scratch variants, reports, and logs were removed after retaining the observed values and failure matrix above. No generated image or binary was added to Git.

## Self-Check: PASSED

- This summary exists at the planned phase path.
- Task commits `f75a92ec` and `984494eb` are ancestors of the current branch head.
- The shell syntax check for tests/runner-process-tap.sh and `git diff --check` passed; no placeholder/TODO stub markers were found in the changed scenario files.
- The pre-existing `.planning/state.json` remains unstaged.
