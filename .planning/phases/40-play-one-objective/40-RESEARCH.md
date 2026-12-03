# Phase 40: Play One Objective - Research

**Researched:** 2026-12-02  
**Domain:** Original Intellivision cartridge assembly, bounded IVSS input, and process-level emulator verification  
**Confidence:** HIGH for project seams and verification; MEDIUM for the yet-to-be-derived game schedule and expected values

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Gameplay loop and feedback
- Delegated product decision, auto-selected from the advisor comparison under `.planning/AUTONOMY.md` §1–2: make the authored title **Beacon Catch**. The player moves a catcher between two lanes and presses an action when a moving beacon reaches the selected lane; one successful catch advances the score to the declared one-catch objective and emits a short project-generated PSG tone. Keep graphics original and geometric; use no third-party artwork, glyphs, music or firmware.
- Prefer a guest-owned lane/action/score state machine over STIC collision flags as the objective oracle. It keeps the objective semantics observable in guest state and pixels, and avoids making Phase 41 depend on collision behavior that is outside this objective.
- Keep the title visible in the playable scene; do not add a separate menu or attract flow. The runner starts directly in the bounded scenario and can observe the title, input response and objective in one trace.

### Fixture and verification boundary
- IVSS is the only committed logical-input schedule. Keep the original program fixture and scenario fixture in separate manifests with explicit recipes and permissions. Build packed images and any reference-emulator payloads only under build or per-task temporary directories.
- Put repeatable runner coverage in the existing `runner-process` / `c-tests` path. Do not add a gate step, output golden, fault, control or compatibility claim; any proposed registered mechanism needs a named retirement under I18.
- For each claimed predicate, keep the accepting observation, a liveness guard and its same-judge must-fail stand-in. In particular, input consumption must be paired with guest response; visible movement with changed object state and pixel probes; every captured frame with a nonblank marker; and sound with both a PSG record and delivered raw samples.
- Keep machine progress, consumed logical input, guest state, raw frame slots/pixels, PSG records, delivered raw audio and any later host presentation as distinct observations. Capture at most 16 frames and use the existing runner watchdog.

### the agent's Discretion
- Exact assembly layout, source/listing generation details, memory addresses, graphics patterns, input bytes/ticks, object coordinates, checkpoint values, audio sample positions and tick/wall bounds are implementation choices. Freeze exact expected predicates before the first fixture run, using the existing runner and fixture conventions.

### Deferred Ideas (OUT OF SCOPE)

None — discussion stayed within the phase boundary.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PLAY-02 | A project-authored program reaches one input-driven objective with bounded guest progress, video and sound. Build the small original program from committed source and recipe. It must show a title, a controllable object, another moving object, a scored action/objective and sound. A committed `.ivss` scenario supplies bounded logical input. At named checkpoints, assert that the guest received the input and changed state, the objective progressed, the object moved and remained visible in raw frames, and digital audio was emitted. Each predicate has a positive-observation/liveness guard and a must-fail stand-in through the same assertion path. Keep the captured frame count within the runner's 16-frame bound and use the existing `runner-process` test path. | Existing `ivs_asm`/`ivs_pack` build path, IVSS runner assertions, file-derived fixture/listing/scenario inventories, and the real-process `runner-process` CTest provide the implementation and validation seams. The stand-in/liveness matrix and constraints below close the planned evidence gaps. |
</phase_requirements>

## Summary

[OBS] Phase 40 has a frozen, narrow gameplay loop: Beacon Catch moves a catcher between two lanes, times one action against a moving beacon, scores one catch, and emits a synthesized PSG blip. The objective oracle belongs to guest state; host presentation and STIC collision state are not substitutes. [INF] This loop can be represented with a small guest state machine and independently observed runner predicates without adding a frontend or package.

[OBS] The project already has a complete authored-program path: committed assembly source and generated listing, an `ivs_pack` build output, IVSS scheduled input and assertions, and a real-process test through `runner-process`. Existing repository policy requires the new source and scenario to have separate rights records, keeps packed images and captures out of tracked/release paths, and forbids a new gate step, output golden, fault, control or compatibility claim. [REC] Keep Phase 40 within that path and put the acceptance case and its stand-ins inside the existing runner-process test seam.

**Primary recommendation:** derive and freeze the Beacon Catch state table, IVSS schedule, checkpoint values, and one same-judge falsifier per claimed predicate before the first run; then add the source-built image and authored scenario to the existing fixture, listing and runner-process inventories.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Lane, action, beacon, score and objective state | Native emulator guest program | Emulator core | The cartridge owns game semantics; the selected oracle is guest memory/state, not host interpretation or STIC collision flags. |
| Logical input schedule and run bounds | Runner / host harness | Native emulator core | IVSS schedules input and bounds the run; the core receives input through its existing API. |
| Raw video and digital sound generation | Native emulator core | Runner / host harness | The core produces raw frame slots and audio samples; the runner captures and asserts them. |
| Predicate judgment and negative controls | Existing `runner-process` / `c-tests` path | CTest inventory | The process-level suite judges the real `ivs-run` report and test-owned stand-ins. |
| Host presentation, storage service, browser or frontend UI | — | — | No host presentation, persistence service or UI is added in this phase. |

## Standard Stack

### Core

| Component | Version / form | Purpose | Why Standard |
|-----------|----------------|---------|--------------|
| Project mini-assembler `ivs_asm` | `ivs_asm 1` | Assemble the committed `.asm` source into a committed listing. | Existing original programs use the same source-of-truth and byte-equality convention. |
| Project packer `ivs_pack` | Existing CMake target | Build the listing into a build-tree IVSC cartridge image. | Existing `ivs_images` target packs all project-authored cartridges into the preset image directory. |
| IVSS v1 | Existing scenario format | Define content roles, bounded input, captures and machine assertions. | IVSS is the frozen canonical input schedule and `ivs-run` already interprets it. |
| `ivs-run` | Existing runner | Create one fresh machine, run the scenario, and report input/state/video/PSG/audio observations. | The runner already exposes the exact process boundary and observations required by PLAY-02. |
| `runner-process` / `c-tests` | Existing CTest + shell TAP suite | Run the real runner, check report predicates, and inventory the result in dev and release presets. | It is the frozen phase test path; no new CTest test or gate step is needed. |

### Supporting

| Component | Version / form | Purpose | When to Use |
|-----------|----------------|---------|-------------|
| Fixture manifest checker | Existing `manifests` step | Validate provenance, recipe/source digests, allowed use, outputs and rights metadata. | Register both authored program material and the IVSS scenario separately. |
| Assembly regeneration case | Existing `asm.regen-*` pattern | Reassemble `.asm` and compare its listing byte-for-byte with the committed listing. | Add one row for the new source to the existing listings inventory. |
| Temporary test workspace | Existing `runner-process-tap.sh` lifecycle | Hold packed mutants, reports and scenario variants for the test only. | Keep generated cartridges/captures out of the repository and remove scratch state on exit. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Guest-owned lane/action/score state | STIC MOB collision flags | Collision flags add hardware assumptions and couple the objective to Phase 41 feasibility; the selected state oracle is smaller and more direct. |
| Existing `runner-process` | A new gate step, test runner or frontend | Adds registered surface and maintenance without a new evidence boundary; explicitly outside the frozen scope. |
| IVSS as the schedule | A committed IVSL file or duplicate schedule | Breaks D-91/A19 canonical-input policy and risks event drift. |

**Installation:** None. No external package is selected or needed for this phase.

**Package legitimacy audit:** Not applicable; no package-manager dependency is introduced.

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  A[Committed guest .asm source] --> B[ivs_asm]
  B --> C[Committed generated listing]
  C --> D[ivs_pack in preset build]
  D --> E[Build-tree IVSC image]
  F[Committed IVSS schedule and assertions] --> G[runner-process TAP case]
  E --> G
  G --> H[ivs-run on a fresh machine]
  H --> I[Scheduled logical input]
  I --> J[Guest lane/action/score state machine]
  J --> K{Objective reached?}
  K -->|no| L[Guest state + raw frame slots + PSG/audio observations]
  K -->|yes| L
  L --> M[IVSS predicates and liveness checks]
  M --> N[Accepting observation]
  M --> O[Same-judge must-fail stand-in]
```

### Recommended Project Structure

```text
fixtures/
├── FX-<program-id>/                 # authored assembly, generated listing, source manifest
└── FX-<scenario-id>/                # separate scenario manifest
data/scenarios/<scenario-id>.ivss    # the one committed IVSS schedule
data/expected/
├── fixtures.ids                     # both fixture manifest IDs
├── listings.ids                     # source/listing registration
├── runner-scenarios.ids             # scenario process-test registration
└── tests/
    ├── asm.ids                      # listing regeneration case
    └── runner-process.ids           # real-runner case
```

[REC] Keep the `.asm` as the source of truth, commit the generated listing, and build only the packed `.ivsc` under `build/<preset>/images`. Add a separate manifest for the `.ivss` under the existing fixture-manifest system. **Recipe caveat:** the manifest schema supports `recipe: null` for material that is authored and not built, while the checker currently registers build-tool recipes only for `ivs_asm` and `ivs_pack`. The planner should preserve the separate scenario manifest and record its authorship/permissions; do not invent a scenario-generator tool solely to create a non-null recipe. If “separate recipes” is intended to require a generator, that would be a new tool/checker scope and needs parent-level resolution before planning it.

### Pattern 1: Source-built guest fixture

**What:** Commit authored assembly source, its generated listing and a manifest with source/tool digests. Pack the listing into the normal build image directory.

**When to use:** The objective program is project-authored and should be reproducible from source without checking in a binary image.

**Example:** `tools/pack/CMakeLists.txt` has the existing `IVS_LAMP_TONE_LISTING` → `IVS_LAMP_TONE_IVSC` custom command and includes that output in `ivs_images` (lines 89–112). Add the Beacon Catch image beside that pattern and add the file to the runner test's temporary content copy list (`tests/runner-process-tap.sh:291-293`). The existing assembler is already passed into the runner-process test as a target path (`tests/CMakeLists.txt:779-786`). [OBS]

### Pattern 2: IVSS observations with independent liveness

**What:** Put the scheduled input and assertions in one authored IVSS file. Assert guest state and input consumption separately from raw frame, PSG-log and delivered-audio evidence.

**When to use:** A guest does not halt at the objective and the harness must prove a bounded, observable outcome.

**Example forms from the runner contract:**

```text
capture video <first> <count>
capture psglog
capture audio
input at_tick=<n> c0=<names|0xHEX> c1=<names|0xHEX>
run-to <n> ticks
assert mem <AAAA> == <HHHH>
assert frame <n> pixel <x> <y> == <0..15|blank>
assert psglog count == <n>
assert audio emitted == <n>
```

[OBS] [VERIFIED: `docs/runner.md:66-84`] The runner defines the directive forms verbatim: “`run-to <n> ticks|cpu-cycles|frames [stop target|halted|faulted]`”; “`input at_tick=<n>|at_cycle=<n> c0=<names|0xHEX> c1=<names|0xHEX>`”; “`capture video <first> <count>`”; “`assert mem <AAAA> ==|!= <HHHH>`”; “`assert frame <n> pixel <x> <y> ==|!= <0..15|blank>`”; “`assert psglog count ==|!= <n>`”; “`assert audio emitted ==|!= <n>`.” The placeholders above are not expected values; freeze all chosen addresses, ticks, coordinates, colors, audio sample positions and run bounds before the first execution.

### Anti-Patterns to Avoid

- **Use runner input consumption alone as proof of playability:** the runner can consume an event even if guest logic ignores it; assert the post-input guest state as well.
- **Use a repeat hash as accuracy evidence:** repeatability is useful but does not prove that the objective or pixels are correct.
- **Use a screenshot, converted WAV or host output as raw machine evidence:** keep raw video slots/pixels and delivered raw audio separate from any host presentation.
- **Use STIC collision state as the score oracle:** keep the one-catch score in the guest-owned state machine.
- **Commit packed images, captures or a duplicate IVSL schedule:** build or generate them in build/task scratch only.
- **Turn a stand-in into a new gate control/fault:** exercise each predicate's stand-in through the existing runner-process assertion/judge path and do not add a registered mechanism without an I18 retirement.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Scenario parser or runner | A second IVSS reader, custom runner, or output parser for the game | Existing `ivs-run` and `runner-process-tap.sh` | They already own parsing, bounds, process watchdog, report framing and predicate judgments. |
| Cartridge packer | A custom cartridge encoder or committed packed image | `ivs_pack --ivsc` in the existing build target | The project tool already writes the established IVSC image format into the build tree. |
| Listing regeneration | Hand-edit listing bytes independently of the source | `ivs_asm` plus the `asm.regen-*` byte-equality case | A committed listing that drifts from source is a known avoidable failure. |
| PSG mixing or audio export | A second audio mixer, waveform converter or subjective-sound gate | Assert the runner's PSG log and delivered raw samples independently | The requirement is digital emission; the existing report already distinguishes writes and delivered samples. |
| Objective oracle | An STIC collision oracle or report-hash-only judge | Guest-owned state plus separately asserted raw pixels/audio | This avoids coupling game semantics to an unrelated hardware claim and closes vacuous-pass paths. |

**Key insight:** Keep the objective semantics in guest state and use the runner only as a bounded observer. Independent evidence comes from the combination of guest state, consumed logical input, raw video and digital audio, with a same-judge falsifier for each claimed predicate.

## Common Pitfalls

### Pitfall 1: The harness accepts an input that the program ignores

**What goes wrong:** The runner reports all scheduled events consumed, but the lane/action/score state never changes.  
**Why it happens:** Harness-level event delivery and guest-level response are different observations.  
**How to avoid:** Require both consumed-event evidence and a guest state transition; run an ignored-action/read stand-in through the same assertions.  
**Warning signs:** Input count rises while lane, action marker or score remains at its initial value. [OBS] [REC: `.planning/ops/GUARDRAILS-v0.9.md` W33 and section 3]

### Pitfall 2: Frame timing makes the expected checkpoint early

**What goes wrong:** The scenario checks a frame before the guest has polled the scheduled action or before the scene change is rendered.  
**Why it happens:** Frame-polled programs observe an event later than the event's schedule tick.  
**How to avoid:** Place events away from frame boundaries and each other; choose the checkpoint only after guest state and pixels can reflect the event. The Lamp Tone convention says a frame-polled event in frame `j` is visible in frame `j + 1` or later, and uses frame assertions at least two frames after the changing event (`docs/runner.md:103-109`). Treat that as a conservative timing precedent, not a required Beacon Catch schedule.  
**Warning signs:** The IVSS schedule puts an event at/after the last `run-to` bound or asserts the change in the event frame. [OBS] [REC]

### Pitfall 3: A blank or frozen frame passes a sparse visual check

**What goes wrong:** The object appears at a single checkpoint or the image hash repeats, while an intermediate frame is blank or the guest object never moved.  
**Why it happens:** A few endpoint checks cannot prove each captured frame carries the object marker.  
**How to avoid:** Assert object coordinates at multiple checkpoints, assert corresponding marker pixels, assert a nonblank marker in every captured frame, require the expected frame count, and include frozen-object and blank-frame stand-ins. Keep the entire capture window within the runner limit. [OBS] [VERIFIED: `docs/runner.md:77-90`; `.planning/ops/GUARDRAILS-v0.9.md:65`]

### Pitfall 4: PSG activity is mistaken for delivered sound

**What goes wrong:** A PSG write is present but no audio samples are delivered, or a nonempty stream is silent at the named point.  
**Why it happens:** The register-write log and audio sample stream are separate output channels.  
**How to avoid:** Require a matching PSG record plus nonzero delivered raw samples and assert the selected channel levels at a valid sample position. The runner requires audio assertion ticks to align to the reported sample period; do not use host-rendered playback as a substitute. [OBS] [VERIFIED: `docs/runner.md:72-77,135-140`]

### Pitfall 5: A canned animation scores without the action

**What goes wrong:** The program reaches “caught” after a timer even if the player never presses at the beacon.  
**Why it happens:** A positive case alone cannot distinguish input-sensitive objective logic from a scripted animation.  
**How to avoid:** Include a mistimed/removed-action stand-in; it must fail the score/objective assertion through the same judge. Keep the one committed IVSS schedule canonical and make any test-only variant in the existing per-case scratch directory.

### Pitfall 6: Generated test artifacts survive a run

**What goes wrong:** Packed mutant images, reports or captures remain in the work tree or task scratch.  
**Why it happens:** This suite runs real processes and creates temporary content.  
**How to avoid:** Follow the suite's existing `mktemp`/EXIT-trap lifecycle; do not create global persistent outputs. Its watchdog defaults to 60 seconds and terminates a hung runner (`tests/runner-process-tap.sh:14-15,259-272`). [OBS] [VERIFIED: `tests/runner-process-tap.sh:14-15,259-272`]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Infer a successful objective from no fault, an input count or a repeated output digest | Require guest-side progress plus separate input/video/audio observations and liveness/falsifier pairs | v0.9.0 guardrail W33 | The check proves that the objective happened and each evidence path was live, without implying hardware accuracy. |

**Deprecated/outdated:** No deprecated library or external API is introduced. In this project, a new phase must not fall back to a hash-only or input-consumed-only playability claim.

## Phase Baseline and Predicted Deltas

**Pinned base:** `60ac58b6d52d0125a5103892a871b191e44aedbe`. [OBS] The code, fixture, test and inventory paths inspected for this research have no diff from that base; subsequent commits are planning/context records. The active worktree has the pre-existing `.planning/state.json` modification and it is outside the requested output.

**Recomputed baseline:**

| Measure | Baseline | Source of truth |
|---------|----------|-----------------|
| Gate steps | 38 | 38 active IDs across `data/expected/gate-steps/*.ids` |
| Gate control directories | 420 | 420 directories in `tools/check/controls/`, excluding the `_good` fixture directory |
| Fault rows | 238 | 238 active rows across `data/expected/faults/*.ids` |
| Tracked golden files | 29 | 12 `.expect` + 16 `.digests` + 1 other golden under `data/golden/` |
| Installed package files | 11 | `data/expected/pkg-install-files.ids` |
| Tracked binaries listed by files step | 0 | `tools/check/files.cmake` derives this from tracked files and effective manifest outputs; guardrail opening invariant is zero |
| Test IDs | 2,585 | Active rows across `data/expected/tests/*.ids` |
| Expected test executions | 5,170 | 2,585 IDs × dev/release presets |
| `runner-process` IDs | 193 | `data/expected/tests/runner-process.ids` |
| Runner scenarios | 36 | `data/expected/runner-scenarios.ids` |
| Scenario-pair rows | 4 | `data/expected/scenario-pairs.ids` |
| Fixture manifest IDs | 11 | `data/expected/fixtures.ids` |
| Listing rows | 7 | `data/expected/listings.ids` |
| Claims / handoffs | 29 / 11 | `data/expected/claims.ids` / `data/expected/handoffs.ids` |

The v0.9 guardrails freeze steps, controls, faults, goldens, package-file count and binary count. Keep all of those unchanged; specifically do not add a gate step, control, fault, golden, or installed file. [OBS: `.planning/ops/GUARDRAILS-v0.9.md:38-49`; counts recomputed from registries above]

**Predicted minimal delta, assuming negative stand-ins execute inside the new TAP result:**

| File / inventory | Expected delta | Reason |
|------------------|----------------|--------|
| New program fixture directory: authored source, generated listing and manifest | +3 tracked files | Same manifest/source/listing pattern as `FX-demo-lamp-tone-1`. |
| New separate scenario fixture manifest and committed IVSS file | +2 tracked files | The scenario is its own authored fixture and needs a distinct rights record. |
| `data/expected/fixtures.ids` | 11 → 13 IDs | One program fixture and one scenario fixture. |
| `data/expected/listings.ids` | 7 → 8 rows | One source/listing registration. |
| `data/expected/tests/asm.ids` | +1 ID | Existing regeneration suite discovers each fixture `.asm` and requires an `asm.regen-<source-id>` inventory entry. |
| `tools/pack/CMakeLists.txt` | Add one build-tree image output | Add packed image to existing `ivs_images` target; never track the image. |
| `data/scenarios/<id>.ivss` and scenario manifest | +1 canonical input schedule | Use IVSS only; no committed IVSL or alternate input file. |
| `data/expected/runner-scenarios.ids` | 36 → 37 rows | Register the positive process scenario for both presets. |
| `data/expected/tests/runner-process.ids` | 193 → 194 IDs | One process case, whose body should also exercise the stand-ins through the same judge. |
| `tests/runner-process-tap.sh` | Add image staging and objective judgment | Reuse the existing script, scratch directory, watchdog and TAP result. No CTest registration change is needed. |
| `data/expected/tests/*.ids` | 2,585 → at least 2,587 IDs; 5,170 → at least 5,174 expected runs | One assembler-regeneration ID plus one runner scenario ID, each in dev and release. Separate stand-in result IDs, if selected, add two expected executions per ID. |
| `data/expected/scenario-pairs.ids` | No change required | Use a test-local mutant/stand-in in the existing case unless a cross-scenario relation is independently needed. |
| Gate/control/fault/golden/install registries | No change | Frozen scope explicitly forbids those additions. |

These are planned deltas, not current edits. Exact file names and IDs remain implementation choices. If the test mechanism splits each falsifier into its own TAP ID, recompute the final inventory count rather than keeping the minimum estimate.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | CTest + the existing shell TAP suites; CMake presets `dev` and `release` |
| Config file | `CMakePresets.json`; `tests/CMakeLists.txt` registers `runner-process` |
| Quick run command | After the matching preset is built: `ctest --preset dev -R '^runner-process$'` and `ctest --preset release -R '^runner-process$'` |
| Full suite command | `sh tools/gate.sh` (rebuilds and runs the existing suites in dev and release presets) |

[OBS] [VERIFIED: `CMakePresets.json:1-52`] The preset declares `"cmakeMinimumRequired": { "major": 3, "minor": 25, "patch": 0 }`, uses Ninja, and provides `dev`/`release` configure, build and test presets. [OBS] [VERIFIED: `tests/CMakeLists.txt:779-787`] `add_test(NAME runner-process ...)` calls `tests/runner-process-tap.sh` with the existing `ivs-run`, `ivs_pack`, images directory and `ivs_asm` target paths. No new CTest test name or installed-consumer replay is required.

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PLAY-02 | Source/listing stays reproducible; listing corresponds byte-for-byte to committed source. | Source/build seam | `ctest --preset dev -R '^asm$'` | Existing suite; new source/listing entry required. |
| PLAY-02 | Bounded IVSS schedule reaches one input-sensitive catch objective; state/input/frame/PSG/audio values are independently present. | Process integration | `ctest --preset dev -R '^runner-process$'` and release equivalent | Existing CTest; new scenario/test rows and image staging required. |
| PLAY-02 | Each claimed predicate has a liveness guard and same-judge stand-in that fails for the intended reason. | In-process/process negative control within existing TAP case | Same `runner-process` command | Existing judge lifecycle; phase-specific stand-in implementation is new. |
| PLAY-02 | New source/scenario manifest fields, rights and output digests are internally consistent. | Gate consistency | `sh tools/gate.sh` (includes `manifests`, `listing`, `files`, `c-tests`, `tests-inventory`) | Existing gate; new manifest and inventory rows required. |

### Sampling Rate

- **Per task:** Run the relevant fast consistency or targeted CTest after the files it depends on exist; do not treat an unbuilt/stale runner as evidence.
- **Per phase integration:** Run the targeted process suite for both presets and the source regeneration case.
- **Phase gate:** Run the normal local gate before phase close. Keep the fast path aligned with the project gate; no new step is added.

### Wave 0 Gaps

- [ ] Author the Beacon Catch source, hand-derived expectation notes, generated listing and source manifest.
- [ ] Author one bounded IVSS scenario and its separate scenario manifest; settle the recipe representation against the existing manifest schema before implementation.
- [ ] Register the source/listing, both fixture manifests, scenario and runner-process test; add the packed image to `ivs_images` and the runner test's temporary image copy list.
- [ ] Freeze exact event ticks, guest checkpoints, pixel probes, PSG/audio predicates, bounds and stand-in mutations before the first fixture run.

No new test framework, CTest registration, gate step or package installation is needed. These are phase deliverables, not missing project infrastructure.

## Security Domain

`workflow.security_enforcement` is enabled and `security_asvs_level` is 1 in `.planning/config.json`. This is local authored content and a bounded runner scenario; there is no user authentication, session, authorization or cryptographic feature.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | No authentication surface in this phase. |
| V3 Session Management | No | No session lifecycle in this phase. |
| V4 Access Control | No | No multi-user or authorization boundary is added. |
| V5 Input Validation | Yes | Reuse the existing IVSS parser; keep the schedule within its syntax, count, tick and capture bounds. Do not add a custom parser. |
| V6 Cryptography | No | No new cryptographic operation or secret is added. Existing digest reporting is not an authentication mechanism. |

### Known Threat Patterns for native C runner / authored fixture

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Invalid or out-of-bound scenario values | Tampering / denial of service | Use the existing parser and bounds, keep `run-to` finite, use the existing 60-second process watchdog, and require missing observations to fail. |
| Temporary generated image or capture left in shared tree | Information disclosure / rights leakage | Keep generated outputs in build or per-test temp paths; clean test-owned temp paths in the existing EXIT trap; do not put private/third-party bytes in fixtures. |
| Fixture manifest claims redistribution without evidence | Information disclosure / supply chain | Use a project-authored source, explicit manifest outputs/allowed-use, license evidence and author-attested review; do not copy third-party glyphs, firmware or art. |

## Environment Availability

No new external service or dependency is required. The existing CMake/CTest build tools are available; this was a version probe only, not a configure, build or test.

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| CMake | Existing dev/release preset builds | ✓ | 4.4.3 (project preset minimum 3.25) | — |
| CTest | Existing `runner-process` and suite runs | ✓ | 4.4.3 | — |
| Ninja | Preset generator | ✓ | 1.13.2 | Use only if project preset generator changes. |
| C compiler | Existing C core/build targets | ✓ | Apple clang 21.0.0 | — |

No external packages, emulator binaries, firmware, graphics ROM or commercial image is required for Phase 40. Phase 41's MAME path remains a separate local feasibility question.

## Requirement-ID Extraction Issue

[OBS] `node .../gsd-tools.cjs query init.plan-phase 40` currently returns `phase_req_ids: "PLAY-02."`; the canonical requirement is `PLAY-02` in `.planning/REQUIREMENTS.md:19,35`. `ROADMAP.md:436` contains the punctuation in the Markdown line `**Requirements:** PLAY-02.`. The installed GSD parser at `~/.codex/gsd-core/bin/lib/init.cjs:962-971` extracts that field, strips brackets, splits commas and trims whitespace, but does not strip a final sentence period. [OBS] [VERIFIED: `init.cjs:962-971`] The relevant code is: “`reqLine.replace(/[\[\]]/g, '').split(',').map((s) => s.trim()).filter(Boolean).join(', ')`”.

[INF] This is a planning/coverage hazard, not a missing requirement: planner instructions use `phase_req_ids` as the source-audit requirement list, and canonical plan metadata must reference `PLAY-02`. If the trailing dot is copied into the requirement ID, it will not match the canonical requirement row and can create a false missing-coverage result or invalid plan metadata.

[REC] Keep the frozen ROADMAP and requirement scope untouched during Phase 40 planning. Normalize the extracted label against `.planning/REQUIREMENTS.md` and use the canonical ID `PLAY-02` in plan frontmatter and the source audit; record that the init field was punctuation-corrupted. Fix the root cause later through the authorized GSD runtime maintenance path by making requirement-list token extraction remove terminal sentence punctuation without changing actual IDs. Do not add a fake `PLAY-02.` requirement or mutate the roadmap as a workaround. No GSD parser fix was made in this research task.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| — | No unverified factual assumption is used. Exact gameplay values remain marked `[UNK]` below and must be derived/frozen before first execution. | — | — |

## Open Questions

1. **What exact state layout, schedule and checkpoints make one catch unambiguous?**
   - What we know: Beacon Catch, one catch, two lanes, guest-owned state, a moving beacon, PSG blip and all observation classes are locked.
   - What's unclear: Exact assembly, memory words, input bytes/ticks, positions, pixel probes, PSG records, sample ticks and tick/wall bounds.
   - Recommendation: Hand-derive the state transition and expected predicates in a short project-owned derivation note before writing the assembly; freeze the IVSS and all stand-in mutations before the first run. [UNK] [REC]

2. **How should a directly authored scenario's “recipe” be represented?**
   - What we know: A separate scenario manifest is locked. The fixture-manifest schema says `recipe` may be null for material that is not built (`docs/fixture-manifest.md:23`), while the currently registered build recipe tools are only `ivs_asm` and `ivs_pack` (`tools/check/manifests.cmake:42-45`).
   - What's unclear: Whether the frozen phrase “separate manifests with explicit recipes” means scenario authoring provenance in its manifest or requires a generated scenario artifact.
   - Recommendation: Treat the `.ivss` as directly authored, give it its own rights manifest, and do not add a generator or checker tool solely to synthesize it. If a non-null executable recipe is a hard interpretation, surface that conflict to the parent before expanding scope. [OBS] [UNK] [REC]

3. **Can MAME run the fixture in a repeatable, rights-clean way?**
   - What we know: Phase 41 may try it first under D-92, and only with pinned environment/input/observations; no Phase 40 result establishes that it works.
   - What's unclear: Booting the project-authored fixture without restricted firmware and aligning the scheduled input.
   - Recommendation: Leave it [UNK] for Phase 40; Phase 41 records a bounded feasibility result or a precise no-go. [OBS] [UNK] [REC]

## Sources

### Primary (HIGH confidence)

- `.planning/phases/40-play-one-objective/40-CONTEXT.md` — locked game loop, phase boundary, test/evidence rules and implementation discretion.
- `.planning/REQUIREMENTS.md:19,35` and `.planning/ROADMAP.md:432-443` — canonical PLAY-02 requirement and phase goal/criteria.
- `.planning/ops/GUARDRAILS-v0.9.md:20-49,63-66` — W33, A19, invariant counts and Phase 40 acceptance boundary.
- `.planning/research/v0.9.0-scoping-2-gate-cost.md` through `-5-guardrails-autonomy.md` — runner seam, rights/format boundary, verification design, and downstream execution guardrails.
- `docs/runner.md:49-90,99-109,218-232` — IVSS syntax, timing/capture limits, and real-process runner test behavior.
- `fixtures/FX-demo-lamp-tone-1/lamp-tone.asm` and `manifest.json` — existing source-of-truth and rights/recipe precedent.
- `data/scenarios/demo-lamp-tone-idle.ivss` — state/frame/PSG/audio assertion example, read as syntax precedent only.
- `fixtures/FX-diag-stic-2/diag-stic-2.asm`, `manifest.json`, `data/scenarios/diag-stic2-mob-pass.ivss`, and `docs/video/diag-stic-2-derivation.md` — raw pixel observation precedent and explicit source-tier limit for MOB expectations.
- `tests/runner-process-tap.sh`, `data/expected/tests/runner-process.ids`, `data/expected/runner-scenarios.ids`, `data/expected/scenario-pairs.ids` — existing process judge and source inventories.
- `tools/pack/CMakeLists.txt`, `tests/CMakeLists.txt`, `tests/asm-tap.sh`, `docs/fixture-manifest.md`, `tools/check/manifests.cmake` — build, regeneration, fixture and rights seams.
- `AGENTS.md` and `.agents/skills/ops-hygiene/SKILL.md` — project evidence, rights and clean-up constraints.
- Installed GSD source `~/.codex/gsd-core/bin/lib/init.cjs:962-971` and read-only `init.plan-phase 40` output — requirement-token extraction issue.

### Secondary (MEDIUM confidence)

- `.planning/MILESTONE-CONTEXT.md` and `.planning/MILESTONE-DISCUSSION-LOG.md` — frozen D-89 to D-92 context and advisor-selected gameplay loop.

### Tertiary (LOW confidence)

- None. No external hardware compatibility claim or MAME capability claim was used as a Phase 40 fact.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing project build and runner sources directly show the tools, target and syntax.
- Architecture: HIGH — context fixes guest state ownership and repository code separates the runner from core execution.
- Pitfalls: HIGH — runner documentation and v0.9 guardrails directly identify input, liveness, frame, audio and rights boundaries.
- Exact game values / scenario recipe interpretation: MEDIUM — the first must be derived before execution; the latter is ambiguous between frozen wording and the existing manifest schema.

**Research date:** 2026-12-02  
**Valid until:** 2027-01-01 for the repository seams; recheck the GSD extraction behavior if the installed runtime changes.

**Execution boundary:** No build or test was run during research. CMake/CTest/Ninja/compiler availability was checked by printing version strings only.
