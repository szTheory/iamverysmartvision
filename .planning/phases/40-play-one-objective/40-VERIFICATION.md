---
phase: 40-play-one-objective
verified: 2026-12-03T03:56:30Z
status: passed
score: 10/10 must-haves verified
covered_files:
  - .planning/phases/40-play-one-objective/40-01-PLAN.md
  - .planning/phases/40-play-one-objective/40-01-SUMMARY.md
  - .planning/phases/40-play-one-objective/40-02-PLAN.md
  - .planning/phases/40-play-one-objective/40-02-SUMMARY.md
  - data/expected/fixtures.ids
  - data/expected/important-gates-excluded.ids
  - data/expected/listings.ids
  - data/expected/runner-scenarios.ids
  - data/expected/tests/asm.ids
  - data/expected/tests/pack.ids
  - data/expected/tests/runner-process.ids
  - data/scenarios/beacon-catch-objective.ivss
  - fixtures/FX-beacon-catch-1/beacon-catch.asm
  - fixtures/FX-beacon-catch-1/beacon-catch.listing.txt
  - fixtures/FX-beacon-catch-1/manifest.json
  - fixtures/FX-beacon-catch-scenario-1/manifest.json
  - tests/runner-process-tap.sh
  - tools/pack/CMakeLists.txt
covered_digest: "v4:sha256:3278e378a3dae08bec7da343ad95adb837cd6c63bc43056614dbf0db5c1dd294"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 40: Play One Objective Verification Report

**Phase Goal:** Build one original objective-driven program and prove that bounded logical input causes guest progress, a visible moving object, raw video and digital audio through the existing runner seam.

**Verified:** 2026-12-03T03:56:30Z  
**Status:** passed  
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The committed assembly, generated listing, packer recipe and fixture manifests build an original playable title with a controllable catcher, a moving beacon, a scored catch and a PSG tone. | ✓ VERIFIED | The assembly initializes original glyphs and scene state, polls the controller, advances the beacon, scores once, updates the score cell and starts a three-service tone. CMake builds the cartridge into the preset image directory. The assembler test regenerates the committed listing byte-for-byte; both manifest digests match current files. |
| 2 | The single committed IVSS schedule uses bounded, ordered logical input and named checkpoints to prove consumed input, input-dependent guest state, progress and the one-catch objective. | ✓ VERIFIED | The scenario schedules four strictly increasing events at 100,000, 160,000, 220,000 and 280,000 ticks, checks pre-input, movement, pre-catch, catch and settled states, and stops at 520,000 ticks with a 10,000 ms wall limit. Dev and release reports both show input.events=4, input.consumed=4, progress 8 and score 1. |
| 3 | Guest state advances on service updates; a fresh action press scores only when the catcher and beacon lanes match, and the visible score marker changes. | ✓ VERIFIED | Assembly compares the two guest lane words, increments score once, writes the score cell and guards further scoring after score 1. The canonical run reaches score 1; the mistimed-action stand-in preserves input polling but fails the score and dependent PSG predicates. Score remains 1 after release. |
| 4 | Named raw-frame checks prove the catcher and beacon move and remain visible, each captured frame has its expected marker, and capture stays within the 16-frame limit. | ✓ VERIFIED | The scenario captures frames 1–7 and reports 8 delivered slots including startup slot 0. It checks a catcher lane change, beacon state and matching pixels across frames, a distinct title glyph and score pixel, and a marker/display assertion for every captured frame. Both preset reports pass. |
| 5 | The catch produces PSG register activity and a synthesized, delivered raw tone, with initial and post-shutoff silence. | ✓ VERIFIED | The corrected source sets mixer $0038 (tone C enabled, noise C disabled), programs fine C period 16 and keeps the three-frame amplitude envelope. The scenario asserts the score and shutoff writes, C=15 at tick 320,000, C=0 at tick 320,256 and silence at tick 480,000. The phase derivation accounts for the reset counter's initial period-zero reload at tick 16. The same-judge tone-disabled variant preserves the amplitude pulse but fails only the transition assertion. |
| 6 | Program and schedule provenance is separate and explicit, and generated cartridge/output files stay in build or test scratch. | ✓ VERIFIED | The program manifest records source/listing hashes, assembler/packer recipe, MIT author attestation and allowed uses; the scenario manifest records the IVSS digest and recipe: null. Hash/size records match current files. CMake directs the image to build/<preset>/images; the full gate reports zero listed binaries and no package-surface change. |
| 7 | Both presets execute the live Beacon Catch case through the existing runner-process path and report machine state, input, raw video, PSG writes and raw audio separately. | ✓ VERIFIED | The runner-scenarios registry drives the real scenario loop and the runner-process CTest receives each preset's image directory. Fresh dev and release reports both pass, with 4/4 input events, 8 video slots, 10 PSG records and 32,501 raw audio samples. |
| 8 | The title and visible score predicates have separate same-judge stand-ins; each fails only its own assertion while its counterpart passes. | ✓ VERIFIED | Both preset TAP outputs record title failure 5.58 alone and score-marker failure 5.59 alone. The unchanged counterpart assertion remains live at each shared checkpoint. |
| 9 | Every claimed input, progress, motion, frame, objective, PSG and audio predicate rejects a named false-pass stand-in through the same judge. | ✓ VERIFIED | Both preset outputs record intended failure sets for missing input fields, reduced consumption, ignored input, frozen progress/beacon, wrong title/score pixels, suppressed strobe, mistimed action, suppressed PSG write, silent amplitude and tone-disabled DC output. Real variants reach their named guest-fail assertion; report-field variants reach their intended field guards. |
| 10 | The established full gate passes and all protected inventory surfaces reconcile with the pinned base. | ✓ VERIFIED | Post-fix sh tools/gate.sh and dash tools/gate.sh both report 38/38 steps. The refreshed summary records 420 controls, 238 fault rows, 29 goldens, 11 installed package files, zero binaries, 5,178 expected tests, 5,172 executed, 6 expected skips and zero missing tests; protected counts match the pinned base. |

**Score:** 10/10 truths verified (0 present, behavior-unverified)

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| fixtures/FX-beacon-catch-1/beacon-catch.asm | Original playable guest state machine, title, roles and PSG feedback | ✓ VERIFIED | Substantive assembly initializes the scene, handles both catcher lanes, advances the beacon independently, scores once and shuts off the tone after its defined envelope. Its source ID matches the listing registry and assembler test. |
| fixtures/FX-beacon-catch-1/beacon-catch.listing.txt | Exact assembler output consumed by the existing IVSC build | ✓ VERIFIED | asm.regen-ivs-beacon-catch-1 assembles the source from the project root and byte-compares against this tracked listing; the post-fix assembler check passed. The pack target consumes it. |
| fixtures/FX-beacon-catch-1/manifest.json | Program/listing provenance, recipe, rights and digest | ✓ VERIFIED | Manifest preflight passed; recorded source/listing sizes and SHA-256 values match current bytes. |
| fixtures/FX-beacon-catch-scenario-1/manifest.json | Schedule authorship, rights and output digest | ✓ VERIFIED | Manifest preflight passed; output digest and byte length match the current IVSS, and the directly authored schedule correctly records recipe: null. |
| data/scenarios/beacon-catch-objective.ivss | Canonical bounded schedule and frozen predicates | ✓ VERIFIED | Substantive scenario contains the four-event objective, distinct state/frame/audio checks, 60 assertions, pre-run timing derivation and stand-in edits. It passes in both presets. |
| tests/runner-process-tap.sh | Live canonical case and same-judge false-pass stand-ins | ✓ VERIFIED | The active Beacon case runs the actual runner with the existing watchdog, isolated images/reports and exact failure-set checks; dev/release TAP output shows the positive result and each intended variant. |
| data/expected/runner-scenarios.ids | Deterministic scenario row for both presets | ✓ VERIFIED | Contains the deterministic Beacon Catch row; the runner-process scenario loop consumes this registry. |
| data/expected/tests/runner-process.ids | One inventory result for the scenario | ✓ VERIFIED | Contains runner-process.scenario.beacon-catch-objective; inventory checks pass against the result emitted by the scenario loop. |

The GSD artifact query passed 5/5 Plan 40-01 artifacts and 3/3 Plan 40-02 artifacts with no issues.

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| fixtures/FX-beacon-catch-1/beacon-catch.asm | fixtures/FX-beacon-catch-1/beacon-catch.listing.txt | ivs_asm and asm.regen-ivs-beacon-catch-1 byte comparison | ✓ WIRED | tests/asm-tap.sh reads the assembly ID, resolves the listing from data/expected/listings.ids, regenerates it, compares bytes and packs both word streams. The registered CTest case passed. |
| tools/pack/CMakeLists.txt | fixtures/FX-beacon-catch-1/beacon-catch.listing.txt | Image custom command and ivs_pack --ivsc | ✓ WIRED | IVS_BEACON_CATCH_LISTING feeds the custom command, whose output is IVS_BEACON_CATCH_IVSC; ivs_images depends on that output. |
| data/scenarios/beacon-catch-objective.ivss | tools/pack/CMakeLists.txt | Scenario cart name and preset image directory | ✓ WIRED | The IVSS names beacon-catch.ivsc; CMake builds that filename into IVS_IMAGES_DIR; tests/CMakeLists.txt passes that directory to runner-process, which stages the image for the scenario. |
| tests/runner-process-tap.sh | data/scenarios/beacon-catch-objective.ivss | runner-scenarios.ids, check_scenario, run_one, judge and IVSS assertions | ✓ WIRED | The registered ID selects data/scenarios/$id.ivss, is run by the real process, and triggers Beacon-specific same-judge checks. The process case passed in both presets. |
| data/expected/runner-scenarios.ids | data/expected/tests/runner-process.ids | One dynamic TAP result per scenario row | ✓ WIRED | The loop emits runner-process.scenario.$id; the inventory has the matching Beacon ID and tests-inventory/full-gate checks pass. |

The literal-reference helper misses several dynamic links. Manual tracing follows the registry-driven IDs and CMake image-directory argument through the test process; those links are present and exercised.

## Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| IVSS scenario and runner-process report | Guest state, input counts, frame pixels, PSG records, audio levels | The tracked schedule drives the source-built image through real ivs-run; the report reads live guest/device observations, not a static report or mock. Report-field stand-ins are isolated and test only their corresponding guards. | Yes | ✓ FLOWING |

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Canonical objective and same-judge stand-ins | Post-fix ctest --preset dev -R '^runner-process$'; full gate in dev and release | 191 runner-process cases executed, 3 expected skips, 0 failures in the focused run. Both preset reports show the canonical case passing and each stand-in failing only its named assertion/field. | ✓ PASS |
| PSG transition is a tone, not a DC pulse | Fresh build/gate/dev and build/gate/release runner reports; tone-disabled variant in runner-process | Both real reports show C=15 at 320,000 and C=0 at 320,256; the amplitude-pulse/tone-disabled variant fails only assertion 5.60. | ✓ PASS |
| Movement and polling continue after the objective | Bounded scratch IVSS with KEY_1 at tick 340,000 and release at 400,000; build/dev/runner/ivs-run with the scratch scenario | Exit 0; all 7 scratch assertions passed: 6/6 scheduled events consumed, score stayed 1, catcher moved to lane 0, the post-score port read returned neutral, and frame 6 showed the catcher at (35,48). Scratch directory was removed. | ✓ PASS |
| Source regeneration and fixed-surface gate | ctest --preset dev -R '^asm$'; sh tools/gate.sh; dash tools/gate.sh | Assembler regeneration passed. Both full gate shells passed 38/38 steps with zero missing tests; detailed counts are in the refreshed 40-02 summary. | ✓ PASS |

## Probe Execution

Not applicable. This phase introduces no migration/tooling probe and declares no probe-*.sh command.

## Test Quality Audit

| Test File | Linked Requirement | Active | Skipped | Circular | Assertion Level | Verdict |
|---|---|---|---|---|---|---|
| tests/runner-process-tap.sh | PLAY-02 | Beacon case active in dev and release | 0 linked skips | No; expected outputs are frozen in the IVSS and same-judge stand-ins do not generate them | Behavioral | PASS |
| tests/asm-tap.sh | PLAY-02 | Source/listing regeneration case active | 0 | No; temporary output is compared with the committed listing and is not written as expected data | Exact-value byte comparison | PASS |

No disabled tests, circular expected-value writers or insufficient assertions were found in the requirement-linked tests. Test inventory skips are the three unrelated operator-content scenarios, not the Beacon case.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PLAY-02 | 40-01 and 40-02 | Project-authored source and recipe reach a bounded input-driven objective with guest state, moving raw video, PSG activity and delivered raw audio; every predicate has a live rejecting stand-in in the existing runner-process path. | ✓ SATISFIED | Current source/listing/manifests and canonical IVSS, both preset runner reports, same-judge failure matrix, and both post-fix full gate runs. No other requirement maps to Phase 40; none is orphaned. |

### Decision Coverage

No trackable decisions in 40-CONTEXT.md (honored=0, total=0).

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None found in the phase implementation or requirement-linked test files | — | No debt markers, placeholder implementations, disabled tests or circular expected-value writers. |

## Human Verification Required

None. The phase acceptance surface is headless guest state, raw pixels, PSG writes and digital samples. Subjective listening and physical-console behavior are explicitly outside scope.

## Review and Security Gates

- The refreshed post-fix code review is clean; CR-01 is recorded as fixed in 40-REVIEW-DISPOSITION.md.
- The post-fix security audit closed all 7 threats with threats_open: 0.
- The prior-phase regression gate found no persistent Phase 39 test/spec paths; its task-local probes had been removed, so the gate was a documented no-op.
- No verification overrides were applied, no behavior-dependent truth remains untested, and no deferred gap requires Phase 41.

## Gaps Summary

All four roadmap success criteria and all plan must-haves are verified. The source-built program reaches its input-driven catch objective, raw video/audio observations are live, and same-judge controls reject the former DC false positive as well as the other planned false passes. Both preset reports and both full gate shells pass. No gaps remain.

---

_Verified: 2026-12-03T03:56:30Z_  
_Verifier: the agent (gsd-verifier)_

