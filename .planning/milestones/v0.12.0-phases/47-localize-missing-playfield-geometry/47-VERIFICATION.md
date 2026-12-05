---
phase: 47-localize-missing-playfield-geometry
verified: 2026-12-05T06:00:02Z
status: passed
score: 4/4 must-haves verified
covered_files:
  - .planning/phases/47-localize-missing-playfield-geometry/47-01-PLAN.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-01-SUMMARY.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-ORACLE.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-RESULT.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-SECURITY.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-UI-REVIEW.md
  - .planning/phases/47-localize-missing-playfield-geometry/47-VALIDATION.md
  - core/src/stic/stic_cards.c
  - core/src/stic/stic_events.c
  - core/src/stic/stic_frame.c
  - data/golden/diag-stic-fgbg-pass.expect
  - data/scenarios/diag-stic-fgbg-pass.ivss
  - data/video/frames/F-D1.frame
  - docs/libretro.md
  - docs/video/diag-stic-1-derivation.md
  - fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm
  - host/libretro/ivs_libretro.c
  - tests/ivs_libretro_probe.c
  - tests/stic/stic_fetch.c
  - tests/video/video_card.c
covered_digest: "v4:sha256:debcd7597ba80d8334655505632644a9a86ce43db48cabcade58eb5a5ddb9c72"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 47: Localize Missing Playfield Geometry Verification Report

**Phase Goal:** Determine where the reported kind of visual loss first arises, with a falsifiable witness or a specific evidence gap.
**Verified:** 2026-12-05T06:00:02Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | Record the symptom provenance, available authored fixtures, hypotheses and predicted divergence points before testing. | ✓ VERIFIED | [47-ORACLE.md](47-ORACLE.md) records the BurgerTime report as unverified, names the project-authored baseline and uncovered nonzero-GROM path, and freezes predictions across guest timing, display/mode, row latch/card, composition, native slot, callback, and host presentation. Git history confirms oracle commit `e04ff117` precedes the later result commits; the report records the paired-control contingency as frozen before that run. |
| 2 | Exercise a bounded authored background scene that separates guest timing, fetch/composition, and video delivery, with independent expected pixels and live guest/frame evidence. | ✓ VERIFIED | The oracle specifies hand-derived asymmetric GROM/GRAM samples, frame checkpoints, a 260,000-tick limit, 10-second scenario limit, 30-second process watchdog, and four-slot capture bound. [47-RESULT.md](47-RESULT.md) records the baseline and paired-run values, progress markers, BACKTAB words, displayed frames, target assertion totals, and native/callback observations. Source reads confirm scheduled BACKTAB row latching in `core/src/stic/stic_events.c`, rendering from latches in `core/src/stic/stic_frame.c`, the existing CI zero-GROM assumption in `core/src/stic/stic_cards.c`, and callback palette conversion/submission in `host/libretro/ivs_libretro.c`. |
| 3 | An omitted background pattern is rejected while guest progress, sprite pixels and delivery stay live; a frozen guest marker is rejected by the same judge. | ✓ VERIFIED | The oracle freezes both controls and their predictions. The result records six GROM foreground failures with the other 29 assertions passing; the stalled control rejects marker `02F1` while its other nine early assertions, displayed frame and sprite sample pass. The callback omission and no-callback/NULL-data stand-ins are also reported. |
| 4 | Record the earliest supported mismatch or bounded evidence gap, its reopening condition, and the original-title disposition. | ✓ VERIFIED | The result states that no authored guest, latch, card, composition, native-slot, or callback mismatch was reproduced; it explicitly leaves BurgerTime and host presentation unverified and specifies the rights-cleared raw observation, exact profile/content revision, operation/input, and frame sequence needed to reopen. It keeps transition flicker separate and does not activate Phases 48 or 49. |

**Score:** 4/4 truths verified (0 present, behavior-unverified)

### Evidence Limitation

The task-owned probe scripts, raw runner/callback reports, generated cartridge/GROM, and frame captures were removed during the planned scratch cleanup. The committed [47-RESULT.md](47-RESULT.md) and [47-VALIDATION.md](47-VALIDATION.md) retain scalar outcomes and named failures, but this verifier did not independently reproduce those runs or inspect the deleted raw reports. The verdict verifies the durable evidence record and its consistency with the frozen predicates and tracked source; it does not claim a fresh runtime test.

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `.planning/phases/47-localize-missing-playfield-geometry/47-ORACLE.md` | Pre-run hypotheses, independent expected pixels, bounds and controls | ✓ VERIFIED | Exists and is substantive; the expected pixel table, execution limits, control predictions and pre-run contingency are explicit. |
| `.planning/phases/47-localize-missing-playfield-geometry/47-RESULT.md` | Bounded localization or evidence gap, observations, controls and reopening condition | ✓ VERIFIED | Exists and is substantive; it separates guest/native/callback/presentation evidence, records named control outcomes, and states what would reopen the work. |

The artifact query reported 2/2 present and without stub issues. These are evidence documents, so runtime import checks and rendered-data flow do not apply; their cross-document links are assessed below.

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `data/scenarios/diag-stic-fgbg-pass.ivss` | `data/golden/diag-stic-fgbg-pass.expect` | Replay the existing F-D1 predicates for the static baseline | ✓ WIRED | The scenario names the golden expectation and the same assertion inventory; the GSD key-link query verified the reference. |
| `47-ORACLE.md` | `47-RESULT.md` | Compare measured canonical/control outcomes to frozen predicates and record oracle precedence | ✓ WIRED (manual) | The automated direction-sensitive scan reports the target is not named in the oracle source. The evidence relationship is recorded in the reverse direction: RESULT links to ORACLE, applies its frozen samples to the positive/negative outcomes, and records the oracle commit. The oracle and result commits are ancestors of the current phase tip. |

## Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| Phase oracle/result documents | Recorded scalar observations | Authored runner and callback observations described in the committed result | Historical results are recorded; raw reports were intentionally removed | N/A — no phase UI or dynamic application component is delivered |

The host frontend is a separate, explicitly unobserved boundary. No claim is made that RetroArch or any other host GUI displayed the authored scene.

## Behavioral Spot-Checks

| Behavior | Command | Recorded result | Status |
|---|---|---|---|
| Static baseline and F-D1 predicates | `sh "$IVS_PHASE47_TMP/probe.sh" baseline` | 47-RESULT records 25/25 assertions, one delivered 159×96 frame, and the F-D1 hash. | RECORDED PASS; not rerun |
| Paired witness and negative controls | `sh "$IVS_PHASE47_TMP/probe.sh" witness` | 47-RESULT records 35/35 positive assertions, six named GROM omission failures with other assertions live, and the stalled-marker rejection with nine early assertions live. | RECORDED PASS; not rerun |
| Result/report reconciliation | `sh "$IVS_PHASE47_TMP/probe.sh" verify-result` | 47-VALIDATION records the reconciliation check as passing. | RECORDED PASS; not rerun |
| Callback path | Scratch adaptation of `tests/ivs_libretro_probe.c` | 47-RESULT records five callbacks, 18 positive sample checks, and six omission mismatches while callback liveness checks pass. | RECORDED PASS; not rerun |

The scratch probe source and raw outputs are unavailable after planned cleanup. These rows report the committed historical evidence, not verifier-run commands. No suite or application was launched for this verification.

## Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| Static baseline | `sh "$IVS_PHASE47_TMP/probe.sh" baseline` | 25/25 and one delivered frame are recorded in 47-RESULT.md and 47-VALIDATION.md. | Recorded PASS; probe/raw report removed as planned |
| Paired witness | `sh "$IVS_PHASE47_TMP/probe.sh" witness` | Positive 35/35, omission control's six named failures, and stalled-marker rejection are recorded in 47-RESULT.md and 47-VALIDATION.md. | Recorded PASS; probe/raw report removed as planned |
| Result reconciliation | `sh "$IVS_PHASE47_TMP/probe.sh" verify-result` | Pass is recorded in 47-VALIDATION.md. | Recorded PASS; probe/raw report removed as planned |

The documented probe path was task-scratch-only and the plan required its removal after results were recorded. No conventional tracked `probe-*.sh` path was substituted, and no probe was rerun.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| VIS-01 | 47-01-PLAN.md | Localize the reported geometry loss with a permitted bounded witness or document the attempted boundary, evidence gap and reopening condition. | ✓ SATISFIED | The plan's only requirement ID matches the active requirement. The result records the bounded authored no-reproduction finding, controls, separate BurgerTime disposition, and reopening evidence. REQUIREMENTS.md marks VIS-01 complete and maps it to Phase 47. |

No additional requirement IDs are mapped to Phase 47 without a plan. VIS-02 and VIS-03 are conditional requirements mapped to Phases 48 and 49 with explicit activation gates; they are not orphaned Phase 47 requirements and remain deferred.

## Test Quality Audit

| Test Evidence | Linked Requirement | Disabled | Circular | Assertion Level | Verdict |
|---|---|---:|---:|---|---|
| `data/scenarios/diag-stic-fgbg-pass.ivss` and matching golden file | VIS-01 | No disabled patterns found | No expected-value writer found in linked tracked test sources | Value-level: guest words, exact pixels, frame hash and delivery count | PASS as recorded in 47-RESULT.md |
| Scratch paired IVSS/probe and callback adaptation | VIS-01 | Source no longer available for a fresh scan | Expected samples are independently listed in the frozen oracle; raw source/output are no longer available | Value-level outcomes are recorded, including exact named negative-control failures | PARTIAL audit due planned scratch cleanup; results are retained in 47-RESULT.md/47-VALIDATION.md |
| `tests/stic/stic_fetch.c`, `tests/video/video_card.c`, `tests/ivs_libretro_probe.c` | Supporting coverage | No disabled patterns found | No expected-value generation was found in the scanned tracked sources | Value/behavior assertions in existing source; no suite rerun | PASS as supporting source evidence, not a fresh result |

No test-quality blocker was found. The raw scratch evidence limitation is recorded above rather than treating the result summary as a fresh test execution.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| `.planning/ROADMAP.md` | 109, 126, 133–134 | `TBD` plan/progress entries | ℹ️ Info | These entries are in the explicitly deferred Phase 48/49 rows and are tied to their named activation conditions. They do not leave a Phase 47 artifact or requirement unfinished. |

No source/runtime files changed in the phase range. No stubs, empty implementations, unresolved implementation placeholders, or unreferenced debt markers were found in the Phase 47 evidence artifacts.

## Decision Coverage

The decision-coverage query returned: “No trackable decisions in CONTEXT.md.” The context contains reversible witness/scope choices and agent discretion, with no unresolved owner decision lost from the result. Gate result: 0/0 trackable decisions; non-blocking.

## Human Verification Required

None to accept this phase's evidence-gap outcome. The original BurgerTime scene and host GUI presentation remain human/rights-bound evidence limits, explicitly unverified and not represented as passing. The result names the permitted observation needed to reopen title localization and the separate frontend comparison needed to inspect host presentation. No owner action is needed to complete this authored investigation.

## Gaps Summary

No blocking gaps found. The phase goal explicitly allows a specific evidence gap when permitted authored routes do not reproduce the reported defect. The report records the authored boundaries that were exercised, the control outcomes, the unobserved title and host-presentation boundaries, and precise reopening conditions. The scratch-only runtime outcomes are retained as scalar historical evidence; they were not freshly reproduced in this verification.

---
_Verified: 2026-12-05T06:00:02Z_
_Verifier: the agent (gsd-verifier)_
