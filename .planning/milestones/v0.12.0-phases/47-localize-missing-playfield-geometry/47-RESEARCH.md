<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

- [Witness and scope] Q: "What authored scene should anchor the investigation?" → Selected: "Use the existing FGBG diagnostic as a baseline and add only a bounded authored witness where a live hypothesis is not covered." — it is isolated to project-owned test fixtures and has no public contract impact.
- [Observation seams] Q: "Which observations should localize the first failing boundary?" → Selected: "Start with guest state, exact native pixels and frame delivery; drill down through existing STIC/video tests, and observe callback pixels only when the native frame passes." — the observation order can be changed by editing the phase plan without data migration.
- [Oracle and activation] Q: "What evidence is enough to judge the synthetic mechanism and activate follow-on phases?" → Selected: "Use frozen exact pixel/frame expectations plus live omission and stall controls; require a localized defect for Phase 48 and a separate judgeable transition for Phase 49." — these are phase-local acceptance choices and do not assert commercial compatibility.

### the agent's Discretion

Choose the exact authored scene layout, target coordinates, marker representation and minimal internal probe after source inspection. Keep every expected value fixed before its measured run and preserve an explicit no-reproduction route.

### Deferred Ideas (OUT OF SCOPE)

- Reproducing or qualifying the original BurgerTime scene remains separate owner-local evidence under D11 and applicable content rights.
- Start/death transition flicker remains a distinct conditional investigation; do not infer its cause from a steady-play witness.
- Controller-profile usability and the displaced MAME comparison remain outside this phase.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| VIS-01 | “VIS-01 — Localize the missing geometry. Start from the BurgerTime symptom and establish the first failing boundary with a permitted, bounded deterministic witness. Separate guest writes or progress, STIC table and card data, native frame pixels, submitted pixels and host presentation. Use an independently derived expected observation and report the control outcomes. If no permitted witness reproduces a relevant defect, record the attempted boundary, missing evidence and reopening condition.” [VERIFIED: .planning/REQUIREMENTS.md:11] | Existing IVSS assertions and hand-derived FGBG frame provide the baseline; this research maps the guest→STIC→native-frame path, identifies where existing STIC/video tests narrow the result, and defines when to inspect callback delivery or record a gap. |
</phase_requirements>

# Phase 47: Localize Missing Playfield Geometry — Research

**Researched:** 2026-12-04
**Domain:** Deterministic emulator video diagnosis and observation seams
**Confidence:** MEDIUM

## Summary

[OBS][VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:9-10] The phase asks for a bounded project-authored scene that identifies the earliest video boundary disagreeing with an independent expectation, or a specific evidence gap. The reported BurgerTime symptom directs the investigation; it has not been reproduced from permitted raw-frame evidence. The requirement is explicitly VIS-01 [VERIFIED: .planning/REQUIREMENTS.md:11-13].

[OBS][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:35-40] The frozen route starts with the existing FGBG diagnostic and its derivation, uses a guest progress marker plus bounded frames for a live case, freezes expected pixels and bounds before measurement, and adds a callback observation only if the native frame passes. The current diagnostic is static and one-frame, so it is a baseline rather than a live timing witness: its source says `capture video 0 1` and `run-to 150000 ticks stop halted` [VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:11-18].

**Primary recommendation:** [REC] First replay and understand the existing authored FGBG baseline and hand derivation. Then choose the smallest authored guest program that gives a visible marker and stable target geometry across a bounded sequence; independently derive its exact target pixels before running it. Judge guest state and native frame delivery first, use existing row-fetch/card tests only to narrow a mismatch, and inspect the libretro callback only after native pixels pass. Do not infer a BurgerTime fix from synthetic success.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Guest writes and progress | Guest program + deterministic runner | CPU/memory core | Guest markers and table writes establish what the guest produced before STIC fetch; runner assertions can observe guest memory and stop state. [VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:18-29; docs/runner.md:66-70] |
| Row latch and card fetch | STIC event/fetch core | Memory backing access | Scheduled row events copy BACKTAB words into row latches; `tests/stic/stic_fetch.c` isolates schedule and post-latch writes. [VERIFIED: core/src/stic/stic_events.c:21-24,74-82; tests/stic/stic_fetch.c:77-118,149-179] |
| Card decode and composition | STIC card/frame renderer | MOB overlay | The frame path decodes latched card rows and composes object overlays; with reset MOB state the card row remains the card layer. [VERIFIED: core/src/stic/stic_frame.c:16-22; core/src/stic/stic_frame.c:115-156] |
| Native frame delivery | Core video slot and runner capture | Public core consumer | Frame slots are completed at the STIC frame-end event and the scenario runner can assert delivered frame pixels and counts. [VERIFIED: core/src/stic/stic_events.c:84-104; docs/runner.md:77-82] |
| Submitted libretro pixels | Libretro adapter callback | Native core video | This boundary is relevant only if native frame pixels pass and callback delivery remains suspect; the existing probe checks callback liveness and global pixel diversity, not the target geometry. [VERIFIED: tests/ivs_libretro_probe.c:89-95,1371-1401] |
| Frontend presentation | Local host/frontend | Libretro callback | A callback observation says what was submitted, not what RetroArch displayed. A presentation check is a separate, permitted local observation. [VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:32-40; .planning/ops/GUARDRAILS-v0.12-visual.md:7-12] |

## Project Constraints (from AGENTS.md)

- [REC][VERIFIED: AGENTS.md:3-13] Treat project-owned records as current policy and dated bootstrap notes as research input; aim for a high-quality emulator and reuse sibling-project lessons only after checking that hardware assumptions, APIs, performance budgets and licenses apply here.
- [REC][VERIFIED: AGENTS.md:14-24] Automate repeatable checks early, preserve exact test inventories, use negative controls, and give each new equivalence or round-trip check a liveness guard with a stand-in that proves the guard can fail.
- [REC][VERIFIED: AGENTS.md:25-35] Keep local verification aligned with the fast PR gate, add CI checks only for distinct recurring failures at useful cost, run cheap consistency checks before long suites, use `ivs-<purpose>` for any Docker resource, and clean up task-owned processes, temporary trees and connections.
- [REC][VERIFIED: AGENTS.md:54-70; .planning/AUTONOMY.md:36-45] Do not re-ask decisions already recorded in `.planning/ops/INDEX.md`; record decisions with their evidence in the same commit. Follow the project autonomy policy while preserving its hard stops for rights, private paths, physical measurement and owner-held files.
- [REC][VERIFIED: AGENTS.md:74-90] Keep deterministic machine behavior separate from host presentation; treat progress, raw video, and host presentation as distinct observations. A repeatable hash is not an accuracy oracle, shared-core agreement is not independent evidence, and rights-bearing material must not enter shared artifacts without documented permission.
- [REC][VERIFIED: AGENTS.md:30-35; .planning/AUTONOMY.md:140-168] Keep throwaway probes local unless they catch a distinct recurring failure at useful cost; clean up temporary files and any processes started by the work. Record any evidence only a human can judge as a handoff, not a compatibility pass.

## Standard Stack

### Core

| Existing component | Version | Purpose | Why use it |
|--------------------|---------|---------|------------|
| IVSS scenario runner | Existing project implementation | Guest state, bounded frame capture, exact index-pixel predicates and frame delivery assertions | The scenario grammar already supports the required black-box path and avoids a new harness. It bounds `capture video` to a finite frame window and rejects missing captures. [VERIFIED: docs/runner.md:66-82] |
| STIC C test suites | Existing project implementation | Drill into row latching and card decode after the end-to-end witness finds a mismatch | Existing CTest registrations are `add_test(NAME stic COMMAND ivs_tests_stic)` and `add_test(NAME video COMMAND ivs_tests_video)`. [VERIFIED: tests/CMakeLists.txt:318-323,358-363] |
| Libretro probe | Existing project implementation | Inspect submitted callback frames only when native output passes | Current probe requires callback frame delivery and non-null pixels, then checks distinct pixel words across the stream; it does not inspect a target rectangle. [VERIFIED: tests/ivs_libretro_probe.c:89-95,1371-1401] |

### Supporting

| Component | Purpose | When to use |
|-----------|---------|-------------|
| Hand-derived frame and card derivation docs | Independent expected pixel/index values | Freeze new expected values before the measured run, following the existing derivation pattern. [VERIFIED: docs/video/frame-derivations.md:1-14; docs/video/diag-stic-1-derivation.md:3-6,101-110] |
| Existing guest mutation and runner controls | Demonstrate that the judge detects a changed guest/card/frame predicate | Reuse an existing control where it exercises the new predicate; otherwise author a same-judge omission and liveness control. [VERIFIED: data/expected/diag-mutations-stic.ids:40-46; .planning/ops/GUARDRAILS-v0.12-visual.md:7-11] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Scenario runner first | Direct STIC unit tests first | Unit tests can localize row/card behavior but do not establish the guest's write timing or the end-to-end frame boundary. Use them only as drill-down evidence. [VERIFIED: tests/stic/stic_fetch.c:77-118; tests/video/video_card.c:1-6] |
| Exact target-pixel predicates | Whole-frame hash or global color diversity alone | Hash detects a changed frame but not why geometry is absent; color diversity can pass with the target region missing. Keep either only as a supporting repeatability/diversity check. [VERIFIED: docs/runner.md:78-82; tests/ivs_libretro_probe.c:89-95,1371-1401] |

**Installation:** No external package installation is recommended for this phase. [REC]

## Architecture Patterns

### Proposed Investigation Sequence

1. **Review the current baseline and freeze the source expectation.** Inspect the existing scenario, golden predicate, frame derivation and relevant STIC sources. The opening scope explicitly starts here and says to freeze the source and expected pixels before measurement. [REC][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:35-40]
2. **Choose only the smallest uncovered authored witness.** Reuse the FGBG scene where it covers the live hypothesis. If it does not, add project-authored geometry and a guest progress marker, then bound the frames needed to show the target and marker. Keep expected coordinates, color indices, frame IDs and the initial state in the derivation before running it. Do not invent those values in the plan before inspecting the source and fixture. [REC][VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:19-24; .planning/milestones/v0.12.0-visual-CONTEXT.md:27-40]
3. **Judge guest state and native output together.** Assert the guest marker/table state, displayed flag, frame count and exact target pixels in the same bounded scenario. Include a same-judge geometry-omission control that fails while marker/frame liveness stays true, plus a stalled/non-producing control that fails the liveness predicate. [REC][VERIFIED: .planning/ops/GUARDRAILS-v0.12-visual.md:7-11; docs/runner.md:66-82,104-108]
4. **Drill down only at the first suspect seam.** If guest state is wrong, localize the guest write/timing issue. If final memory is right but row contents differ, use `tests/stic/stic_fetch.c`; if fetch is right but native pixels differ, use `tests/video/video_card.c` and frame composition source. This avoids paying for probes unrelated to the observed mismatch. [REC][VERIFIED: tests/stic/stic_fetch.c:77-118,149-179; tests/video/video_card.c:1-6; core/src/stic/stic_frame.c:93-156]
5. **Compare callback pixels only after native pixels pass.** Extend the existing callback probe with the frozen target predicate only if the adapter remains suspect. If callback pixels also pass and frontend presentation remains in question, make a separate permitted local observation; do not call callback data a RetroArch observation. [REC][VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:19-24; .planning/milestones/v0.12.0-visual-CONTEXT.md:38-40]
6. **Close with one of two outcomes.** Name the earliest reproducible mismatch and its control results, or record the attempted boundaries, missing evidence and condition that would reopen the work. Synthetic success never upgrades to a BurgerTime qualification. [REC][VERIFIED: .planning/REQUIREMENTS.md:11-13; .planning/ops/GUARDRAILS-v0.12-visual.md:9-12]

### System Architecture Diagram

```mermaid
flowchart LR
  G[Authored guest program] --> W[Guest writes and progress marker]
  W --> L[Scheduled STIC row latch]
  L --> C[Card decode and row composition]
  C --> N[Native frame slot and exact pixel judge]
  N -->|first mismatch| R[Record earliest failing boundary]
  N -->|passes, callback still suspect| A[Libretro callback pixel judge]
  A -->|mismatch| R
  A -->|passes, presentation is in scope| H[Permitted local frontend observation]
  H --> R
```

[OBS][VERIFIED: core/src/stic/stic_events.c:14-31,74-104; core/src/stic/stic_frame.c:16-22] The source labels the event boundaries `FRAME_START`, `ROW_FETCH(i)` and `FRAME_END`; its comments say `ROW_FETCH(i) ... copies the 20 BACKTAB words of card row i into row_latch[i]` and `FRAME_END ... completes the frame`. The frame renderer consumes row latches, decodes cards, and composes moving objects. Those labels and mechanisms are the source-grounded sequence to inspect.

### Recommended Project Structure

Keep any phase-local witness beside the current IVSS scenario and its authored expected-frame/derivation artifacts; keep row-fetch and card-renderer drill-downs in the existing `tests/stic` and `tests/video` suites; use the existing `tests/ivs_libretro_probe.c` only for the callback boundary. [REC][VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:11-18; docs/video/diag-stic-1-derivation.md:1-5; tests/CMakeLists.txt:318-363; tests/ivs_libretro_probe.c:50-51]

### Pattern 1: End-to-end witness, then seam drill-down

**What:** [REC] Start with the runner-visible guest state, exact native pixels, displayed-frame state, and frame count. If the first mismatch appears in BACKTAB/row state, use the existing STIC fetch suite; if it appears after correct fetch but before expected native pixels, use the card/frame renderer suite. Only inspect callback pixels after native output passes.

**When to use:** When locating the first boundary for authored scene geometry. This order follows the locked observation decision [VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:19-24].

**Example observation set:** `assert mem <marker> == <expected>`, `assert frame <n> displayed == yes`, `assert frame <n> pixel <x> <y> == <index>`, and `assert video count == <count>`. The runner grammar defines these observation forms and finite frame capture [VERIFIED: docs/runner.md:69-82]. Freeze actual marker, coordinates, expected index and frame count in the authored derivation before running the witness; this report intentionally does not invent them. [REC]

### Pattern 2: Discriminate source selection only when it is live

**What:** [REC] The existing diagnostic writes project-authored GRAM cards—the derivation says `GRAM bytes` and labels them `project-authored geometric shapes`—but loads `content grom zero-grom`; its frame expectation therefore exercises GRAM patterns while zero GROM cards render as background. These exact source phrases appear in `docs/video/diag-stic-1-derivation.md:30-39`, and the scenario contains `content grom zero-grom` [VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:14-18]. The card renderer states `The graphics ROM is the zero image in every CI run` [VERIFIED: core/src/stic/stic_cards.c:23-26]. If source selection or GROM reads become a supported live hypothesis, add only a small project-authored nonzero source-selection pattern with independently derived output, under the frozen scope. Do not use an actual GROM image. [VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:27-33]

**When to use:** Only if code inspection and the baseline expose a concrete card-source/GROM hypothesis that the GRAM-only pixels cannot distinguish. Keep such a probe throwaway unless it catches a distinct recurring defect at useful cost. [REC][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:27-30; .planning/AUTONOMY.md:140-159]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|------------|-------------|-----|
| Bounded guest execution and capture | A separate custom runner | Existing IVSS scenario path | It already bounds video capture and has guest-memory, frame-pixel, display and count assertions. [VERIFIED: docs/runner.md:66-82] |
| STIC row timing isolation | A new bespoke event simulator | `tests/stic/stic_fetch.c` cases | It already checks rows at schedule, latched versus not-yet-latched rows, and writes after a row fetch. [VERIFIED: tests/stic/stic_fetch.c:77-118,149-179] |
| Card output oracle | A screenshot or expected hash copied from the core | Hand-derived card/frame predicates | Existing derivations were written before the core and identify bit/pixel rules; same-core agreement is not an independent comparison. [VERIFIED: docs/video/frame-derivations.md:1-14] |

**Key insight:** Keep one small guest-level witness as the judge of the complete path. Internal probes answer *where* only after that witness identifies which boundary failed; they cannot substitute for guest write/timing evidence. [INF][VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:19-24; tests/stic/stic_fetch.c:91-115]

## Common Pitfalls

### Pitfall 1: Treating the existing static diagnostic as a timing witness

**What goes wrong:** It can establish its fixed guest writes and first native frame, but it cannot prove live geometry across a sequence or a transition. [INF][VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:17-29; .planning/milestones/v0.12.0-visual-CONTEXT.md:35-40]

**How to avoid:** Add a guest progress marker and a bounded multi-frame authored sequence only if a live timing hypothesis requires it. Require marker progress and delivered frame count in the same judge; a live CPU alone is not progress. [REC][VERIFIED: docs/runner.md:104-108]

### Pitfall 2: Stopping at the guest's final BACKTAB words

**What goes wrong:** A correct final memory word does not prove the row latch saw it before the scheduled fetch. Fetch events take a time-specific snapshot, and a write after a row was latched does not change that row. [VERIFIED: core/src/stic/stic_events.c:21-24,74-82; tests/stic/stic_fetch.c:149-175]

**How to avoid:** Compare guest write/progress and exact frame output first; if timing remains ambiguous, use the existing latch-schedule and post-latch write cases to isolate the fetch seam. Do not add internal logging that changes timing unless the existing observation is insufficient. [REC]

### Pitfall 3: Passing a global callback diversity check while target geometry is absent

**What goes wrong:** The current libretro probe counts distinct 32-bit pixel words across the full stream, so unrelated colored pixels satisfy its diversity condition. It does not assert the geometry's target coordinates. [VERIFIED: tests/ivs_libretro_probe.c:89-95,1371-1401]

**How to avoid:** If the native frame passes and the adapter is the live suspect, add an exact per-frame callback predicate for the already-frozen target region, along with callback count/null-pixel liveness. Do not claim that this observes RetroArch presentation. [REC][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:38-40]

### Pitfall 4: Calling synthetic success a BurgerTime fix

**What goes wrong:** The authored witness validates only the exercised project-authored mechanism; it does not reproduce or qualify the original title. [VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:9,50-59; .planning/ops/GUARDRAILS-v0.12-visual.md:9-12]

**How to avoid:** Report the synthetic mechanism and original-title evidence separately. Keep the no-reproduction route open with the missing evidence and reopening condition. [REC]

## Code Examples

Existing runner forms suitable for the witness include `capture video <first> <count>`, `assert mem <AAAA> == <HHHH>`, `assert frame <n> pixel <x> <y> == <0..15|blank>`, `assert frame <n> displayed == yes`, and `assert video count == <n>` [VERIFIED: docs/runner.md:68-82]. The exact syntax and bounds are documented there; select actual marker and pixel values only after deriving them from the authored guest and card rules.

Existing row-fetch tests use a pair of patterns and inspect which scheduled rows latched each pattern; the test comments say `rows 0..5 fetched the old words, rows 6..11 are still to come` and later `rows 0..5 kept what they fetched, rows 6..11 fetched the words written after row 5` [VERIFIED: tests/stic/stic_fetch.c:99-114]. Reuse the seam behavior; do not copy internal test setup as evidence of guest-visible progress.

## State of the Art

| Previous/weak observation | Phase 47 observation | Consequence |
|---------------------------|----------------------|-------------|
| Stable frame hash or whole-stream color count | Exact independently derived pixels in the target region plus guest/frame liveness | Distinguishes missing geometry while preserving repeatability evidence as supporting only. [VERIFIED: docs/runner.md:78-82; tests/ivs_libretro_probe.c:89-95] |
| Infer frontend appearance from callback data | Keep native pixels, submitted callback pixels, and host presentation separate | Add frontend observation only when that boundary is the live suspect and permission allows it. [VERIFIED: .planning/ops/GUARDRAILS-v0.12-visual.md:7-12] |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| — | No implementation assumptions are locked here; the exact scene, coordinates and marker remain research-time discretion and must be frozen in the plan before measurement. | Architecture Patterns | The planner must select concrete derived values and controls before executing the witness. [VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:23-24] |

## Open Questions

1. **Which layer first diverges for the reported commercial scene?** [RESOLVED FOR PLANNING][UNK][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:9-11]
   - What we know: Existing authored tests exercise FGBG/color-stack rendering, row fetch, frame delivery and moving objects, but not the commercial scene. [OBS][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:9-11]
   - What's unclear: The failing operation, exact raw frame sequence, and exact title/cartridge/firmware revisions. [OBS][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:11]
   - Planning resolution: The title-specific layer remains unknown and is not a Phase 47 plan-time blocker. The plan starts with the bounded authored witness, reports the earliest supported boundary or a precise gap, and keeps the original-title observation unverified. Reopen title-specific work only with permitted owner-local evidence and the applicable rights disposition. [REC][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:7-11,42-46]

2. **Does the existing GRAM witness cover the live card-source hypothesis?** [RESOLVED FOR PLANNING][UNK]
   - What we know: The baseline uses authored GRAM patterns and a zero-filled GROM. [OBS][VERIFIED: data/scenarios/diag-stic-fgbg-pass.ivss:14-18; docs/video/diag-stic-1-derivation.md:30-39]
   - Planning resolution: The existing GRAM witness alone does not cover the GROM fetch path. The plan treats that as a live source-selection hypothesis, pairs one project-authored nonzero GROM card with a GRAM pattern, and freezes expected pixels before measurement. The observed result can still show that the authored witness does not reproduce a relevant defect. [REC][VERIFIED: .planning/milestones/v0.12.0-visual-CONTEXT.md:27-30]

## Environment Availability

Step 2.6 skipped: this phase is a source and local deterministic-test investigation. It introduces no external services, runtimes or package dependency. [REC]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Existing CTest/CMake suites; dev preset |
| Config file | `CMakePresets.json` |
| Quick run command | `ctest --preset dev -R '^(stic|video)$'` |
| Full suite command | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev` |

The `stic` and `video` tests are registered with those names [VERIFIED: tests/CMakeLists.txt:318-323,358-363]. The full developer loop is recorded verbatim as `cmake --preset dev && cmake --build --preset dev && ctest --preset dev` [VERIFIED: CMakeLists.txt:1-4]. Do not run this during research; use it during implementation when the phase plan calls for verification. [REC]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| VIS-01 | Existing authored guest baseline and newly selected witness must assert guest marker/state, frame liveness, exact target pixels and controls. | Runner end-to-end plus same-judge negative controls | Run the scenario through the existing CTest `runner-process` integration test or the gate; run `ctest --preset dev -R '^(stic|video)$'` only for seam drill-down. The integration registration begins `add_test(NAME runner-process` [VERIFIED: tests/CMakeLists.txt:758-787]. | Baseline exists; phase-specific witness/controls are plan work. |
| VIS-01 | Callback target geometry is checked only if native frame passes and callback delivery is still a suspect. | Adapter seam | Existing runner-process callback path, with an exact target predicate if needed. | Existing callback probe exists; target-specific predicate is not established by its current global diversity check. [VERIFIED: tests/CMakeLists.txt:752-786; tests/ivs_libretro_probe.c:89-95,1371-1401] |

### Sampling Rate

- **Per task commit:** Run the smallest affected CTest suite and the authored scenario's runner-process check.
- **Per wave merge:** Run the local gate after cheap consistency checks, following project policy.
- **Phase gate:** Report the earliest reproducible mismatch or the exact boundary/evidence gap and reopening condition; no title claim from a synthetic witness.

### Wave 0 Gaps

- No framework installation is needed. The new authored witness and its same-judge omission/liveness controls are phase implementation, not pre-implementation framework setup. [REC][VERIFIED: .planning/config.json:49-51; .planning/AUTONOMY.md:140-159]

## Security Domain

Configuration states `"security_enforcement": true` and `"security_asvs_level": 1` [VERIFIED: .planning/config.json:49-51]. The phase adds no authentication, session, network service, cryptography or external dependency. [REC]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|------------------|
| V2 Authentication | No | No authentication change in phase scope. |
| V3 Session Management | No | No session boundary in phase scope. |
| V4 Access Control | No | No access-control change in phase scope. |
| V5 Input Validation | Yes | Keep scenario/frame capture bounds in the existing IVSS parser and runner; reject out-of-range frame/pixel predicates. [VERIFIED: docs/runner.md:77-80] |
| V6 Cryptography | No | No cryptographic change; hashes remain repeatability/integrity observations, not accuracy evidence. [VERIFIED: docs/runner.md:78-82] |

### Known Threat Patterns for the phase

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Unbounded scenario execution or frame capture | Denial of Service | Preserve runner bounds, require explicit finite capture, and pair run bounds with progress/liveness assertions. [VERIFIED: docs/runner.md:66,77,104-108] |
| Accidental inclusion of ROMs, firmware or private captures | Information Disclosure / rights exposure | Use project-authored fixtures only; preserve owner-local path and output refusals. [VERIFIED: .planning/ops/GUARDRAILS-v0.12-visual.md:8-12; AGENTS.md:84-87] |

## Sources

### Primary (HIGH confidence for project behavior)

- `47-CONTEXT.md`, `.planning/REQUIREMENTS.md`, frozen milestone scope and visual execution guardrails — decisions, requirement boundary, witness strategy and rights/presentation constraints.
- `data/scenarios/diag-stic-fgbg-pass.ivss`, `docs/video/diag-stic-1-derivation.md`, `docs/video/frame-derivations.md` — existing guest scenario and independently derived baseline expectation.
- `core/src/stic/stic_events.c`, `core/src/stic/stic_frame.c`, `core/src/stic/stic_cards.c` — row-latch, frame delivery, card decode and composition path.
- `tests/stic/stic_fetch.c`, `tests/video/video_card.c`, `tests/ivs_libretro_probe.c`, `tests/CMakeLists.txt` — existing seam coverage and callback probe limits.
- `docs/runner.md` — bounded scenario and exact frame assertion grammar.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing runner and CTest seams were inspected in source.
- Architecture: HIGH — source documents the row/event/frame path and existing observation layers.
- Pitfalls: MEDIUM — source-grounded for synthetic coverage; the original reported title behavior remains unobserved.

**Research date:** 2026-12-04
**Valid until:** 2027-01-03 for these stable in-repo seams; refresh if the frozen scope or source paths change.

**Explicit limit:** A synthetic witness can localize only the authored mechanism it exercises. It does not reproduce or qualify BurgerTime; title-specific evidence remains owner-local and subject to the project's rights and D11 boundaries. [VERIFIED: .planning/phases/47-localize-missing-playfield-geometry/47-CONTEXT.md:50-59; .planning/ops/GUARDRAILS-v0.12-visual.md:9-12]
