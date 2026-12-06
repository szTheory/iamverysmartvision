# Phase 53 Result: MAME 0.289 and Authored Beacon Catch

Outcome: bounded early refusal (no-go)

- **Source pin: mame0289 / d0b7160e54874fa58f553614db373d73100d5ecb / f34f02505e32c1993c6a782b6814232cbfc74e36**

## Scope and evidence limits

[OBS] This result records the official MAME 0.289 pin's source/notice and host inventory review from [Phase 53 research](53-RESEARCH.md), with the route decision in [53-ROUTE.md](53-ROUTE.md). The project-authored boot stub is a test-only substitute, not a real EXEC ([manifest](../../../../fixtures/FX-boot-stub-2/manifest.json)). The authored Beacon Catch source ([manifest](../../../../fixtures/FX-beacon-catch-1/manifest.json)) and committed [scenario manifest](../../../../fixtures/FX-beacon-catch-scenario-1/manifest.json) define the permitted fixture roles. The committed [IVSS scenario](../../../../data/scenarios/beacon-catch-objective.ivss) is the source for the frozen schedule and expected observations.

[OBS] The first blocker is the unresolved exact executable source/object/link and dependency closure, including the installed SDL path terms. The route stopped before checkout/build, so none of the MAME observations below were collected.

## Frozen expectations, not candidate observations

| Observation | Frozen expectation | Candidate observation |
|---|---|---|
| Scheduled logical input events | `KEY_3` at tick 100000; release at 160000; `KEY_9` at 220000; release at 280000 | Not collected; no candidate runtime |
| Expected guest input samples | 119472=`$DE`; 179208=`$FF`; 238944=`$DB`; 298680=`$FF` | Unavailable; no guest samples |
| Expected `V_PROGRESS` | 40000=0; 150000=2; 200000=3; 340000=5; 520000=8 | Unavailable; no progress observations |
| Named semantic predicates | `V_CATCHER`, `V_BEACON_LANE`, `V_ACTIONS`, `V_SCORE`, and `V_TONE`, as defined by the authored source and committed IVSS assertions | Unavailable; no semantic observations |
| Scenario and process bounds | Repeatability criterion; 10-second scenario limit; 60-second outer watchdog | Untested; no run started |

Scheduled host events are distinct from guest-sampled input. The expected schedule, guest bytes, progress checkpoints, semantic predicates, and time limits remain contract values; they are not MAME results. See the [IVSS scenario](../../../../data/scenarios/beacon-catch-objective.ivss), [scenario fixture manifest](../../../../fixtures/FX-beacon-catch-scenario-1/manifest.json), and [authored symbol definitions](../../../../fixtures/FX-beacon-catch-1/beacon-catch.asm).

## Route and controls

Positive route: not run — unresolved exact executable closure

Frozen-progress control: not run — unresolved exact executable closure

KEY_9-suppressed control: not run — unresolved exact executable closure

Each live run was blocked because the unresolved source/object/link and dependency closure prevents permitted checkout/build/runtime. The controls do not count as agreement or as passed negative controls.

| Evidence channel | Status | Reason |
|---|---|---|
| Guest input samples | Unavailable | Candidate runtime was blocked before checkout/build |
| Progress and semantic observations | Unavailable | Candidate runtime was blocked before checkout/build |
| Raw video | Unavailable | Candidate runtime was blocked before checkout/build |
| Raw audio | Unavailable | Candidate runtime was blocked before checkout/build |
| Host presentation | Unavailable | Candidate runtime was blocked before checkout/build |

## Cleanup and conclusion

Candidate scratch tree: never created

Candidate process: never started

No MAME source checkout, build, conversion, installation, or runtime was attempted. Task 1 created no candidate or documentary scratch resources; there was no task-owned candidate resource to remove.

[INF] The candidate-specific route is a bounded early refusal because exact executable terms and dependencies were not fully closed before checkout/build. Cartridge conversion, guest observations, semantics, raw signals, and controls remain untested. The result says nothing about other MAME revisions or emulators.

[REC] Reopen only after the [pre-checkout evidence](53-ROUTE.md#reopening-evidence) is complete; the downstream technical questions remain gated.

[UNK] Whether this exact candidate can run the authored objective, accept its input schedule, or expose the required observations remains unknown.
