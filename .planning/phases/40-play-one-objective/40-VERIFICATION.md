---
phase: 40-play-one-objective
verified: 2026-12-03T09:28:40Z
status: passed
score: "10/10 must-haves verified"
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
  - tests/CMakeLists.txt
  - tests/asm-tap.sh
  - tests/runner-process-tap.sh
  - tools/pack/CMakeLists.txt
covered_digest: "v4:sha256:0ee903f137ebfd01b154832d0bafbb9d6b6241df932334e701259887673e0b85"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: "10/10 must-haves verified"
  gaps_closed: []
  gaps_remaining: []
  regressions: []
advisory: []
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 40: Play One Objective Verification Report

**Phase Goal:** Build one original objective-driven program and prove that bounded logical input causes guest progress, a visible moving object, raw video and digital audio through the existing runner seam.

**Verified:** 2026-12-03T09:28:40Z
**Status:** passed
**Re-verification:** Yes — refreshed because the prior report's covered-input fingerprint no longer matched `data/expected/important-gates-excluded.ids`.

## Re-verification Scope

This refresh read both Phase 40 plans and summaries, the current requirement ledger and prior report, the Phase 39 refreshed verification, and the current source and runner wiring. Both plans declare only PLAY-02. REQUIREMENTS.md maps PLAY-02 to Phase 40 and has no other Phase 40 requirement row, so there are no orphaned plan or traceability requirements.

Current-tree checks in this refresh:

- GSD artifact checks passed for all 5 Plan 40-01 artifacts and all 3 Plan 40-02 artifacts.
- The source, generated listing and IVSS SHA-256 values match their separate manifests. The current dev image exists only under the ignored build tree.
- The canonical IVSS was executed through the current dev runner. All 60 assertions passed; the report shows four scheduled inputs consumed, progress 8, score 1, eight delivered video slots, ten PSG records, 32,501 raw samples, channel C=15 at tick 320,000, and silence at ticks 320,256 and 480,000.
- The current PLAY-02 exclusion row is present in the important-gate ledger. The refreshed Phase 41 verification records the current important-gates check passing with 173 gates and 511 lines.

Retained test evidence, not rerun as part of this refresh:

- The Phase 41 refreshed verification records the named `asm` and `runner-process` CTest cases passing in both dev and release, after its final record update.
- That verification also records the sh and dash local gates and the Ubuntu local gate passing 38/38. These broader gates were not rerun here.
- Phase 40's 40-02 summary records the post-fix runner-process suite and same-judge failure matrix, including 191 executed cases, 3 expected operator-content skips and zero failures. Those stand-ins were not rerun here.

A dev `runner-process` CTest rerun was attempted with a 10-second bound and task-local output. The bound expired while the test was still running (exit 124); this is recorded as SKIP, not as a test failure or a fresh pass. The most recent completed dev/release runner-process evidence remains the Phase 41 regression result above. This refresh did not alter product code or commit changes.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The project builds Beacon Catch from original assembly, an exact regenerated listing and the existing packer, with a title and distinct catcher and moving beacon roles. | ✓ VERIFIED | Current source/listing/manifests pass the artifact checks and hashes agree. The source ID resolves through listings.ids; asm-tap.sh assembles it and compares the generated listing byte-for-byte. CMake packs that listing into build/<preset>/images/beacon-catch.ivsc. |
| 2 | The sole committed IVSS schedule has bounded, strictly increasing input and named checkpoints for pre-input, movement, pre-catch, catch and settled state. | ✓ VERIFIED | The four event ticks are 100,000, 160,000, 220,000 and 280,000; the schedule stops at 520,000 ticks with a 10,000 ms wall bound. The fresh run reports input.events=4 and input.consumed=4 and passes all checkpoint assertions. |
| 3 | Guest progress and lane state respond to input; a fresh action press scores once when the lanes match and changes the visible score marker. | ✓ VERIFIED | The fresh run advances progress from 0 to 8, changes catcher lane after KEY_3, reaches V_SCORE=1 at the catch checkpoint, and passes the score pixel assertion. The source checks a fresh KEY_9 press and compares guest-owned lanes before scoring. |
| 4 | The bounded run proves a visible moving object in raw frames, an expected marker in each captured frame, and no more than 16 delivered slots. | ✓ VERIFIED | The fresh report passes all seven captured-frame marker assertions, including the beacon at distinct coordinates and the catcher/title/score pixels. It reports eight delivered slots, including startup, within the 16-slot limit. |
| 5 | The catch produces PSG writes and a synthesized nonzero raw audio sample, followed by silence. | ✓ VERIFIED | The fresh report observes ten PSG records, the score-on and shutoff writes, C=15 at tick 320,000, C=0 at 320,256, and silence at 480,000. The corrected mixer setting enables tone C rather than accepting a nonzero DC pulse. |
| 6 | Separate source and scenario manifests record provenance and rights; generated image output stays in the build tree or test scratch. | ✓ VERIFIED | Both manifests match the current source/listing/schedule hashes and record project authorship and allowed use. CMake directs the image to the preset build tree; the current dev image is ignored under build/ and is not tracked. |
| 7 | Both presets run the source-built scenario through runner-process and report input, guest state, raw video, PSG writes and raw audio. | ✓ VERIFIED | Current dev direct execution passes. The retained Phase 41 regression record reports the named runner-process test passing in dev and release; the preset test registration passes each build's image directory into the existing TAP harness. |
| 8 | Title and visible score stand-ins fail independently through the same judge. | ✓ VERIFIED | The harness edits only the title or score pixel expectation and requires exactly assertion 58 or 59 to fail while the counterpart passes. The post-fix stand-in matrix is retained in the Phase 40 summary; the latest recorded runner-process CTest passed in both presets. |
| 9 | Same-judge false-pass controls reject missing or ignored input, frozen progress or motion, blank display, mistimed action, missing PSG activity and silent or missing audio. | ✓ VERIFIED | The current harness contains report-field and real-run variants with named failure sets. The Phase 40 summary records their intended failures; the retained current-tree Phase 41 dev/release runner-process result passes. |
| 10 | The existing gate and protected inventories reconcile with the pinned base. | ✓ VERIFIED | The refreshed Phase 41 verification records sh, dash and Ubuntu local gates passing 38/38 with 5,178 expected tests, 5,172 executed, 6 expected skips and none missing. Its important-gates check also passes against the current ledger. This refresh did not rerun those gates. |

**Score:** 10/10 truths verified (0 present, behavior-unverified)

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `fixtures/FX-beacon-catch-1/beacon-catch.asm` | Original guest state machine, title, roles and PSG feedback | ✓ VERIFIED | Substantive input, movement, scoring, drawing and PSG logic; source hash matches the program manifest. |
| `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | Exact assembler output consumed by the image build | ✓ VERIFIED | Listing hash matches the manifest; the registered assembler case regenerates and byte-compares it. |
| `fixtures/FX-beacon-catch-1/manifest.json` | Program/listing provenance, build recipe, rights and digests | ✓ VERIFIED | Source and listing size/hash entries match current files; recipe names ivs_asm and ivs_pack. |
| `fixtures/FX-beacon-catch-scenario-1/manifest.json` | Scenario authorship, rights and output digest | ✓ VERIFIED | Scenario hash and size match the current IVSS; the directly authored schedule records recipe: null. |
| `data/scenarios/beacon-catch-objective.ivss` | Canonical bounded input schedule and observed predicates | ✓ VERIFIED | The fresh run passes the schedule's 60 assertions through ivs-run. |
| `tests/runner-process-tap.sh` | Canonical scenario and live same-judge stand-ins | ✓ VERIFIED | Registered scenario invokes the real runner and asserts named failure sets for program and report variants. |
| `data/expected/runner-scenarios.ids` | Deterministic scenario registration | ✓ VERIFIED | Contains beacon-catch-objective with expected pass and exit 0. |
| `data/expected/tests/runner-process.ids` | Inventory result for the scenario | ✓ VERIFIED | Contains runner-process.scenario.beacon-catch-objective; the harness emits one result per registry row. |

Plan artifact queries: 5/5 passed for 40-01 and 3/3 passed for 40-02.

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `fixtures/FX-beacon-catch-1/beacon-catch.asm` | `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | Source ID, listings.ids and asm regeneration case | ✓ WIRED | The generic link query did not resolve this indirect path. Manual trace confirms the source ID maps to the listing, and asm-tap.sh assembles, compares bytes, and compares packed words. |
| `tools/pack/CMakeLists.txt` | `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | ivs_images custom command and ivs_pack --ivsc | ✓ WIRED | The query confirms the listing reference; the generated IVSC is a dependency of ivs_images under the preset image directory. |
| `data/scenarios/beacon-catch-objective.ivss` | `tools/pack/CMakeLists.txt` | Scenario cart name and preset image directory | ✓ WIRED | The literal query missed the dynamic filename. The IVSS names beacon-catch.ivsc, CMake writes that filename, and runner-process stages the preset image before invoking ivs-run. |
| `tests/runner-process-tap.sh` | `data/scenarios/beacon-catch-objective.ivss` | Registry row, check_scenario and Beacon-specific judge | ✓ WIRED | The harness reads each scenario ID, resolves data/scenarios/$id.ivss, invokes the real runner, and calls beacon_case for this ID. |
| `data/expected/runner-scenarios.ids` | `data/expected/tests/runner-process.ids` | Dynamic TAP result and test inventory | ✓ WIRED | The loop emits runner-process.scenario.$id and the inventory contains the Beacon Catch result ID. |

The literal key-link query verified 1/3 links in 40-01 and 0/2 in 40-02 because the unverified links are dynamic. Source tracing confirms all five links; none is orphaned.

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| IVSS and runner-process report | Guest state, consumed input, raw pixels, PSG log and audio samples | The real runner consumes the committed schedule and build-tree cartridge; the report records guest memory, raw frame slots, PSG writes and synthesized samples. The fresh run produced nonempty live values in each domain. | Yes | ✓ FLOWING |

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Canonical input-driven objective and raw observations | `build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/beacon-catch-objective.ivss` | Fresh run exited 0; 60 assertions passed, 4/4 inputs consumed, progress 8, score 1, video slots 8, PSG records 10 and audio samples 32,501. | ✓ PASS |
| Current dev runner-process suite | `IVS_TEST_OUT_DIR=<task temp> gsd-tools run-with-timeout 10 -- ctest --preset dev -R '^runner-process$'` | Timed out at the 10-second bound while still running; no test verdict was produced. | ? SKIP |
| Current-tree dev/release regression suites | Phase 41 refreshed verification records `asm` and `runner-process` CTest passing in both presets after its final record update. | Retained prior result; not rerun by this refresh. | ✓ PASS (retained evidence) |
| Current-tree full local gate | Phase 41 refreshed verification records sh and dash gate plus Ubuntu local gate, all 38/38. | Retained prior result; not rerun by this refresh. | ✓ PASS (retained evidence) |

## Probe Execution

Not applicable. Neither Phase 40 plan nor summary declares a probe path, and no conventional tests/probe-*.sh file was found.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PLAY-02 | 40-01-PLAN.md and 40-02-PLAN.md | Project-authored source and bounded logical input reach an objective with guest progress, moving raw video, PSG activity, delivered digital audio and live same-judge failure controls. | ✓ SATISFIED | Current source and runner behavior are verified; retained dev/release suite results cover the stand-ins. Both plans declare PLAY-02, and REQUIREMENTS.md maps no other requirement to Phase 40. |

### Decision Coverage

The decision-coverage query found no trackable decisions in 40-CONTEXT.md (honored 0, total 0).

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None | — | No actionable debt markers, placeholders, empty implementations or console-only handlers. Matches on XXXXXX were mktemp templates, not XXX debt markers. |

## Human Verification Required

None. The phase's acceptance criteria are machine-observable input, guest state, raw pixels, PSG writes and digital samples. Subjective listening quality and physical-console behavior are outside this phase's scope.

## Gaps Summary

All four roadmap success criteria and all ten plan truths are covered. The current source-driven scenario passes its full assertion set. Same-judge controls and both-preset regression results are retained from the latest completed phase verification; the bounded CTest rerun in this refresh did not finish and is not counted as a fresh result. No implementation gap or human decision remains.

---

_Verified: 2026-12-03T09:28:40Z_  
_Verifier: the agent (gsd-verifier)_

