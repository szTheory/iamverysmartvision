---
phase: 57-derive-and-freeze-a-corrected-source-bound-public-witness-fo
plan: '01'
subsystem: feasibility-gate
tags: [beacon-catch, libretro, xrgb, pcm, source-derived-oracle, feasibility-gate]
requires:
  - .planning/phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-NO-GO.md (reopening condition)
  - fixtures/FX-beacon-catch-1 (authored source and listing, unchanged)
  - data/scenarios/beacon-catch-objective.ivss (unchanged)
  - data/profiles/intv-2609-ntsc-family-p1.json
provides:
  - .planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md (frozen corrected schedule and XRGB/PCM witness)
  - .planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md (digest-bound verdict, feasibility_status: passed)
  - PLAY-04 fulfilled
affects:
  - .planning/ROADMAP.md
  - .planning/REQUIREMENTS.md
  - .planning/STATE.md
tech-stack:
  added: []
  patterns:
    - source-derived oracle (never capture-retrofitted)
    - freeze-before-run commit and SHA-256 binding
    - one bounded judge with separate offered-input, delivery, video and PCM findings
    - fresh-session same-judge controls
key-files:
  created:
    - .planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md
    - .planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md
  modified:
    - .planning/ROADMAP.md
    - .planning/REQUIREMENTS.md
    - .planning/STATE.md
decisions:
  - id: D57-01
    summary: Phase 56 failed by an input-timing off-by-one-frame, not a pixel, palette, slot or emulator defect; the corrected schedule offers KEY_3 at run 2 and KEY_9 at run 4.
  - id: D57-02
    summary: The frozen witness is slot-1 (35,48)=0x00228822 and (91,48)=0x0022AAAA; slot-2 catcher-move; slot-3 beacon-move; slot-4/7 score 0x00AA22AA; PCM 3,190=0, 4,292 in [8738,8958], 4,295 in [-1267,-1047], stereo equal.
  - id: D57-03
    summary: One bounded ordinary-content positive passed every predicate, and the four same-judge controls each rejected exactly their named predicate with liveness and the unaffected lane live; feasibility_status: passed, PLAY-04 fulfilled.
  - id: D57-04
    summary: Phase 57 stays in progress at 1/2 because 57-02's preservation/hygiene verification remains; the gate outcome and PLAY-04 fulfillment are recorded without falsely marking the phase complete.
metrics:
  duration: ~8m
  completed: 2026-12-08
status: complete
actuals:
  tokens: 9536
  tasks: 3
  commits: 5
  plan_head_before: 0a61a742fa99444d38544d7457030a1da83d6a3b
  plan_head_after: b31e4a39f5c84c6f1d1ccd4e583460b8b2502352
---

# Phase 57 Plan 01: Corrected Source-Bound Beacon Catch Witness Summary

The corrected one-frame input schedule and source-bound XRGB/PCM witness passed one bounded
ordinary-content positive and all four same-judge controls, fulfilling deferred PLAY-04.

## What was done

1. **Froze and bound the oracle.** Authored `57-ORACLE.md` from the Phase 57 research, not from
   any capture: the corrected schedule (run 0 neutral, run 1 neutral, run 2 KEY_3 port `$DE` /
   word `0x04`, run 3 neutral, run 4 KEY_9 port `$DB` / word `0x100`, run 5 neutral, runs 6-7
   neutral), the exact XRGB table, the PCM ranges, the control matrix, the judge predicate order
   and every input/build identity. Committed it and bound its commit `06a960d1` and SHA-256
   `5cd404ee...` in `57-FEASIBILITY.md` before any module session.

2. **Built the disposable comparator and ran one positive.** Configured a sanitized Ninja tree
   (Debug, `-O1 -g`, `IVS_SAN=ON`, `IVS_WERROR=ON`, `IVS_FAULT_CONTROLS=ON`) and built
   `ivs_retro_libretro`, `ivs_libretro_probe`, `ivs_images`, `ivs_asm` and `ivs_pack`. Wrote a
   scratch-only fake frontend with the frozen schedule and one judge, compiled clean under
   `-Werror`, ASan and UBSan. Hashed the driver source/capture, wrapper and executable, and
   committed the binding before the run. Ran exactly one bounded positive (8 calls, armed 15 s
   watchdog, no timeout marker): full acceptance of every predicate. Slot-1 initial
   `0x00228822`/`0x0022AAAA`; slot-2 catcher-move; slot-3 beacon-move; slot-4/7 score
   `0x00AA22AA`; PCM 3,190 = 0, 4,292 = 8,858, 4,295 = -1,147; stereo equal; 8 polls, 8 runs,
   8 video callbacks, 8 audio batches of 801 frames.

3. **Ran the four controls and resolved feasibility.** With the positive accepted, four
   fresh-session controls used the same judge and bounds. `suppressed-action` rejected at
   `score`; `beacon-stall` (scratch-only `beacon_to_bottom:` `MVII #1, R2` -> `CLRR R2`) rejected
   at `beacon-move`; `video-blank` rejected at `initial` while PCM passed; `audio-blank` rejected
   at `pcm-tone` while video passed. Every control kept liveness and delivery live. Set
   `feasibility_status: passed`, moved PLAY-04 from deferred to fulfilled, recorded the gate
   outcome in ROADMAP, and reconciled STATE.

## Deviations from Plan

### Auto-fixed / documented issues

**1. [Rule 1 - Bug, disposable harness] Wrapper `positive` exit-code path referenced an unbound variable**
- **Found during:** Task 2, after the single positive returned its verdict.
- **Issue:** The frozen `feasibility.sh` `positive` subcommand captured `run_mode` in a command
  substitution, so `hung`/`wdbad` were set in the subshell and unbound in the parent under
  `set -u`; the wrapper exited 1 after the driver had already printed `result=pass first=none`.
- **Fix:** The positive verdict is valid and was not retried (the constraint is exactly one
  positive). The wrapper file and its frozen SHA-256 were left unchanged, so the pre-run digest
  binding still describes the executed wrapper. The `controls` subcommand does not read that
  variable and ran correctly against the same frozen driver.
- **Files modified:** none (documented in `57-FEASIBILITY.md`).

**2. [Deviation - Roadmap reconciliation] Phase 57 left in progress rather than marked complete**
- **Found during:** Task 3 disposition.
- **Issue:** The plan's Task 3 action says "mark Phase 57 complete in ROADMAP", but the phase has
  a second plan (`57-02`) that records Phase 55 preservation and repo hygiene and is blocked on
  57-01.
- **Fix:** Recorded the gate pass, PLAY-04 fulfillment and 57-01 completion, and set Phase 57 to
  in-progress (1/2) so 57-02 remains runnable and the roadmap is not falsely complete. The gate
  outcome is explicit in the Phase 57 section.
- **Files modified:** `.planning/ROADMAP.md`.

## Auth gates

None.

## Known Stubs

None. No production, authored-source, IVSS, profile, palette, converter or recurring-test file was
modified. The disposable driver, build tree, generated images, captures and logs were removed at
handoff.

## Threat Flags

None beyond the plan's threat model. The digest binding, callback geometry validation, 15-second
watchdog and scratch-only mutation were all exercised; no new network, auth, file-access or schema
surface was introduced.

## Self-Check: PASSED

- FOUND: `.planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md`
- FOUND: `.planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md`
- FOUND: `.planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-01-SUMMARY.md`
- FOUND: `06a960d1` (oracle freeze)
- FOUND: `eb4ae782` (oracle digest binding)
- FOUND: `e8883a55` (comparator hash binding)
- FOUND: `1aac193d` (positive verdict)
- FOUND: `b31e4a39` (controls and disposition)
- `feasibility_status` = `passed`
