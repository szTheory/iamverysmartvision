# Phase 43: Make a Moving Object Measurable - Research

**Researched:** 2026-12-03  
**Domain:** Deterministic emulator integration evidence through the existing IVSS `runner-process` path  
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

## Implementation Decisions

### Cross-layer witness
- **D-01:** Carry the frozen `PLAY-03` witness through implementation: assert consumed scheduled input and guest-state response; distinct MOB coordinates and corresponding raw pixels at two displayed checkpoints; nonzero STIC collision; and a later guest objective result. The same judge must reject a collision-to-progress suppression stand-in while input and visible motion stay live. Its input and visibility assertions must also fail when the guest response or rendered motion is suppressed. **Auto-selected from the frozen milestone acceptance and passing entry probe.**
- **D-02:** Use the existing `runner-process` CTest in development and release presets, the 60-second watchdog and at most 16 captured frames. Register one scenario and one `runner-process.judge.<slug>` ID (four expected executions across the presets), and add `PLAY-03` under the existing `runner-process` gate name. **Auto-selected from the frozen milestone scope.**

### Rights and evidence
- **D-03:** Use original project source and IVSS schedule with separate fixture manifests as needed; record MIT evidence, source/recipe/output digests and author attestation before the first committed run. Build generated cartridge images locally; do not commit them. **Auto-selected from W37, the fixture policy and the passing probe.**
- **D-04:** Reconcile the main important-gates registry and count expectation, all ten control-overlay registries and their count files, and both good-tree requirement records/count file with the new `PLAY-03` row. Recompute each value from its own file. Keep D10 and D11 unperformed and outside the exit criteria. **Auto-selected from the frozen bookkeeping and hard stops.**

### the agent's Discretion
- No unresolved owner preference remains after the milestone scope and entry differential. Research and planning may choose the concrete assembly, inventory slug, and same-judge stand-in construction, provided they preserve D-01 through D-04 and the listed guardrails.

### Deferred Ideas (OUT OF SCOPE)
None — discussion stayed within the frozen Phase 43 scope. Independent emulator comparison remains gated in the mid-horizon roadmap; D10 physical measurement and D11 owner-local image runs remain unperformed.
</user_constraints>

The locked decisions and discretion statement above are copied from the phase context. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:20-53] The deferred-idea statement is copied from the phase context. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:138-145]

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PLAY-03 | If the pre-planning differential proves a distinct failure class, a project-authored objective crosses logical input, guest response, visible STIC MOB motion, collision observation and guest progress through the existing `runner-process` path. Require consumed input plus guest-state change, different MOB coordinates with corresponding raw pixels at two displayed checkpoints, a nonzero collision observation, and a later objective result. A same-judge stand-in preserves input and visible motion while suppressing collision-to-progress and must fail for that result. Keep the fixture rights-cleared, within the runner's watchdog and 16-frame capture limit. | Existing IVSS assertions, runner-process judge/negative-control pattern, fixture provenance manifests and `PLAY-03` registry pattern supply the implementation seams; frozen entry evidence establishes the retained differential. [VERIFIED: .planning/REQUIREMENTS.md:20-21; docs/runner.md:49-89; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:17-44] |
</phase_requirements>

## Summary

Plan one original, rights-cleared cartridge objective and one IVSS scenario using the existing `runner-process` CTest. Reuse its real-runner harness and same-judge negative-control structure to establish input consumption, a guest response, changed MOB coordinates, matching raw pixels on displayed frames, collision, and later progress. Keep the change in the existing runner, fixture, test-ID, scenario-ID, important-gate and requirement-mirror paths; do not add a package, test suite, CI lane, gate step, control ID, fault, golden, or installed artifact. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14; tests/CMakeLists.txt:758-787]

The entry probe already demonstrated the frozen distinction and its targeted stand-in. Treat that as recorded evidence, not a fresh implementation result. The phase exit still requires the `runner-process` CTest result in both dev and release presets plus reconciled inventories and registry counts. Generated cart images belong under the build tree and must not be committed. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:17-44; tools/pack/CMakeLists.txt:100-122]

**Primary recommendation:** implement the witness as one IVSS scenario and one `runner-process.judge.<slug>` case; make the same judge prove every live predicate and reject the collision-to-progress suppression stand-in, then update only the frozen existing inventory and registry mirrors. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:17-37; tests/runner-process-tap.sh:982-1075]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Scheduled input and guest-state response | API / Backend | — | The IVSS runner schedules logical input and asserts guest memory at bounded run-to checkpoints. |
| STIC MOB movement, collision, raw-frame observations | API / Backend | — | Deterministic runner observations expose guest memory and captured raw frame pixels; no host presentation is needed. |
| Fixture provenance and generated image | Database / Storage | — | Tracked assembly/manifests are source evidence; generated cartridge images remain local build outputs. |
| Test and gate inventories | API / Backend | — | Existing CTest and shell inventory/check steps own execution and registry reconciliation. |

This responsibility mapping follows the runner’s separation of scheduled inputs, guest asserts and raw video from the process-test and registry layers. [VERIFIED: docs/runner.md:49-89,218-223; tests/CMakeLists.txt:779-787]

## Standard Stack

### Core

| Library / Tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| IVSS scenario runner | `ivss 1` format | Deterministic schedule, guest assertions, and raw-video capture | Existing runner contract supports all required observations with a maximum 16-frame capture. |
| CMake / CTest | CMake minimum `3.25`; local CMake `4.4.3`, CTest `4.4.3` | Existing dev/release build and `runner-process` test | Repository presets already build and run the same process suite in both configurations. |
| POSIX shell runner harness | `sh` | Drives real `ivs-run`, judges reports, and checks negative controls | Existing `tests/runner-process-tap.sh` is the registered process-level test. |

The runner contract’s exact literals include `ivss 1`, `capture video <first> <count>`, `run-to <n> ticks|cpu-cycles|frames`, `assert frame <n> pixel <x> <y> ==|!= <0..15|blank>`, and `input at_tick=<n>|at_cycle=<n> c0=<names|0xHEX> c1=<names|0xHEX>`. It caps capture at `16` frames. [VERIFIED: docs/runner.md:49-89]

The preset file declares `"cmakeMinimumRequired": { "major": 3, "minor": 25, "patch": 0 }`, generator `"Ninja"`, and preset names `"dev"` and `"release"`; these are the repository values behind the CMake table. [VERIFIED: CMakePresets.json:2-50]

### Supporting

| Library / Tool | Version | Purpose | When to Use |
|----------------|---------|---------|-------------|
| `ivs_asm` / `ivs_pack` | Existing project tools; no new version selection | Build project-authored source into local cartridge image | Use the existing `ivs_images` build target; keep generated output in `${CMAKE_BINARY_DIR}/images`. |
| Fixture manifest format | Existing repository schema | Record authorship, permission, source/recipe/output digests | Add or extend manifest records for the authored source and IVSS schedule. |
| Existing inventory checkers | Existing scripts | Reconcile test IDs, scenario IDs, gate rows, requirements and counts | Run as part of the existing full gate after implementation. |

These supporting tools, build paths and manifest fields are existing project contracts. [VERIFIED: tools/pack/CMakeLists.txt:2-6,100-122; docs/fixture-manifest.md:14-39; tools/check/steps/tests-inventory.sh:3-19]

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Existing IVSS/runner-process flow | A new test harness or gate step | Out of frozen scope and duplicates the runner boundary already required by `PLAY-03`. |
| Raw pixels plus guest memory assertions | A new video golden | Goldens and new control surfaces are explicitly excluded; the existing pixel predicates directly test the moving object. |

These alternatives are excluded by the frozen phase boundary. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14; .planning/REQUIREMENTS.md:20-21]

**Installation:** None. This phase adds no external package or dependency. Existing compiler, CMake, Ninja, and project build tools are already present in the observed environment; do not add installation work. [VERIFIED: CMakePresets.json:2-50]

## Project Constraints (from AGENTS.md)

These constraints carry into planning and execution. [VERIFIED: AGENTS.md:9-98]

- Aim for a high-quality, accurate emulator; treat this narrow delivery as sequencing, not a cap on the project. Reuse sibling-project lessons only when hardware assumptions, interfaces, performance limits, gates and licenses actually apply here.
- Automate repeatable verification early; keep test inventories exact, missing evidence visible, and negative controls meaningful. Shift left across integration, seams, end-to-end, smoke and installed-consumer behavior; reserve people for judgments tools cannot make. Do not make throwaway verification a CI obligation. Every new equivalence/round-trip check needs a liveness guard and a stand-in proving it fails. Record genuinely unjudgeable items as `evidence: none` and do not re-ask them later.
- Keep local fast checks aligned to PR gates. Add CI only for a distinct recurring failure at useful cost; inspect measured time/cost after CI and reproduce CI locally first. Name and remove task-owned containers/images/volumes; stop all processes and clean temporary trees and connections before handoff.
- For every new milestone, follow `.planning/ops/MILESTONE-RITUAL.md`. At milestone close keep `main` green with the push run recorded, leave no dirty worktree or stashes and one worktree, triage PRs/issues, update roadmap/lessons, apply rulesets or record that they were not applied, reconcile records, and leave one release-decision line. Target a release from the exact tested commit when rights, readiness, qualification and authority allow it. Read `.planning/ops/INDEX.md` before asking a question already settled in project records.
- Recompute counts and coverage from committed files. Proceed autonomously on reversible work; stop only at the material boundaries in `.planning/AUTONOMY.md`, including rights, publication, physical qualification and explicit safety stops.
- Keep deterministic machine behavior separate from filesystem, clocks, physical discovery, presentation, audio devices and storage policy. Keep machine time, logical input, raw video, raw audio and host presentation distinct. Repeated hashes show repeatability, not accuracy; shared-core agreement is not independent evidence.
- Prefer a small dependency tree. Treat ROMs, diagnostics, firmware, manuals and other third-party material as rights-bearing; do not redistribute without documented permission. Preserve source, recipe, hashes, license, notices and allowed-use evidence. A hash identifies bytes; it does not grant rights.
- Label owner decisions, observations, historical reports, executed results, inference, recommendations and unknowns separately. Code presence and old reports do not establish a fresh test result.
- Honor the kickoff boundary: read the bootstrap notes before project initialization; GSD owns formal project, requirements, roadmap and state setup, and bootstrap is not implementation time.

## Architecture Patterns

### System Architecture Diagram

```text
Project-authored assembly + IVSS schedule + rights manifest
                    │ local build (`ivs_images`)
                    ▼
         generated cart image under build tree
                    │ scenario entry to existing test
                    ▼
    runner-process harness ──► real `ivs-run` process
                    │            │
                    │     scheduled input / bounded run-to
                    │            ▼
                    │   guest state + STIC collision + raw frames
                    │            │
                    ▼            ▼
               same judge compares live predicates and stand-ins
                    │
                    ▼
existing CTest result → test/scenario inventories → important-gate registry
```

This keeps test execution, guest observations, raw video and bookkeeping in their established seams. The phase is not a frontend or host-presentation change. [VERIFIED: docs/runner.md:218-223; tests/CMakeLists.txt:779-787; tests/runner-process-tap.sh:258-280]

### Recommended Project Structure

Extend only the established locations: authored source and its manifest under a new fixture directory; IVSS scenario and scenario manifest under their corresponding fixture/scenario locations; a built image under the preset build tree; one scenario inventory row; one test inventory row; and the existing important-gate and good-tree requirement mirrors/count pins. `tests/CMakeLists.txt` already registers the single `runner-process` CTest, so it should not gain a new suite. [VERIFIED: tests/CMakeLists.txt:779-787; docs/runner.md:222; data/expected/tests/runner-process.ids:491-493]

### Pattern 1: One scenario and same-judge negative control

**What:** Add one scheduled IVSS scenario and one judge ID to the existing process test. The judge runs the positive source and a source-level stand-in that leaves input and motion live but suppresses the collision-to-progress transition. It also verifies that suppressed guest response or rendered motion breaks the corresponding liveness predicate.

**When to use:** This phase only; it is the frozen `PLAY-03` witness. Keep each observation source explicit: input report, guest memory, collision register and raw frame pixels.

**Example:** `docs/runner.md` defines the exact syntax: `input at_tick=<n>|at_cycle=<n> c0=<names|0xHEX> c1=<names|0xHEX>`, `run-to <n> ticks|cpu-cycles|frames`, `capture video <first> <count>`, `assert mem <AAAA> ==|!= <HHHH>`, `assert frame <n> displayed ==|!= yes|no`, and `assert frame <n> pixel <x> <y> ==|!= <0..15|blank>`. The frozen calibration uses the exact profile and checkpoints quoted below. [VERIFIED: docs/runner.md:66-83; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:17-31]

> `Profile: intv-2609-ntsc-family-p1, 59,736 master ticks per frame.`  
> `Input events were KEY_3 at tick 160,000 and neutral at tick 220,000.`  
> `The IVSS scenario captured frames 1–4 and stopped at 150,000, 260,000, and 320,000 ticks.`

The source says the first stop observed `MOB1 X=60, collision=0, score=0`; the middle stop observed `MOB1 X=44, collision=2`; and the final stop observed `MOB1 X=44, collision=2, score=1`. It also reports frame 1 pixel `(58,40)=5`, and frame 3 pixels `(42,40)=5` and `(58,40)=1`. These are calibration observations, not a correctness oracle or a human-visible emulator accuracy claim. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:17-31]

### Pattern 2: Rights-evidenced, build-only fixture

Keep authored source and manifests in version control; generate image bytes locally. Existing fixture manifests record `tool`, `tool_version`, `tool_sha256`, `tool_licence`, `command`, source paths/digests, output path/digest/size, license evidence, rights review and allowed use. The existing manifest example records `"tool": "ivs_asm"`, `"tool_version": "ivs_asm 1"`, `"tool_licence": "MIT"`, and a command passing the generated output under `build/<preset>/images/`. [VERIFIED: docs/fixture-manifest.md:14-39; fixtures/FX-beacon-catch-1/manifest.json:14-24]

The fixture contract requires effective redistributability for committed files and an explicit allowed-use authorization. Do not infer permission from a digest; D-03's author attestation and license evidence must cover the actual source and schedule. A generated, uncommitted image must remain untracked. [VERIFIED: docs/fixture-manifest.md:41-63, 69-71]

### Anti-Patterns to Avoid

- **New gate/test lane:** the same `runner-process` CTest is required in both presets; a parallel gate duplicates an existing boundary and is out of scope.
- **Single-channel evidence:** a score assertion alone does not establish consumed input, visible movement or collision. Keep each required predicate in its own observation channel.
- **Vacuous negative control:** the stand-in must preserve input and visible motion while breaking only progress; otherwise it does not isolate the targeted transition.
- **Generated or third-party fixture committed:** keep generated images under `build/`; phase content must be original and rights-cleared.
- **Treat probe as implementation evidence:** the entry report is historical calibration. The phase must execute the existing process test from both presets after implementation.

These anti-patterns follow the frozen acceptance and local fixture/runner contracts. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:17-37; docs/runner.md:218-223; docs/fixture-manifest.md:56-71]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Deterministic input, bounded execution, guest assertions and video capture | A bespoke runner or schedule parser | Existing IVSS parser/executor and `runner-process` harness | It already owns report semantics, run bounds, input consumption and raw frame predicates. |
| Negative-control proof | A second judge with a different assertion list | Same judge against the positive and mutated source | Shared predicates establish that the targeted suppressed transition is what fails. |
| Fixture rights bookkeeping | A new licensing convention or a bare digest file | Existing fixture manifest schema and manifest checker | It validates permission, provenance, source and output digests. |
| Registry counting | Hand-edited expected numbers | Existing count files and their checkers, recomputed from each registry | Project policy requires each value to derive from its own file. |

**Key insight:** this phase’s value is the cross-layer witness at the real runner boundary. Reusing the established runner and judge keeps the evidence narrow and comparable to the frozen entry differential. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14; docs/runner.md:218-223]

## Common Pitfalls

### Pitfall 1: Proving the end score without proving the chain

**What goes wrong:** A positive final score can conceal an unconsumed input event, no visual movement, or collision that was never observed.  
**Why it happens:** Guest state, input reports, collision memory and pixels are separate observation channels.  
**How to avoid:** Keep explicit assertions for input consumption and guest response, MOB coordinates, displayed raw pixels at both checkpoints, collision, and later objective progress. Exercise guest-response and rendered-motion suppression paths against the liveness predicates, plus the required collision-to-progress stand-in.  
**Warning signs:** Only the final score is checked; the stand-in removes input or motion as well as progress. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:17-23; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:32-44]

### Pitfall 2: Captured pixels do not prove a displayed moving object

**What goes wrong:** Pixel tests pass for a frame that was never displayed or for the wrong coordinate/frame.  
**Why it happens:** IVSS records frame slots separately from the displayed flag, and a MOB has a coordinate offset relative to its plane pixels.  
**How to avoid:** Assert the displayed flag for the selected frames and bind each guest coordinate to its corresponding raw pixel at both checkpoints. Keep the capture count within the runner cap.  
**Warning signs:** One pixel only; no `displayed` assertion; guest coordinate and pixel refer to different checkpoints. [VERIFIED: docs/runner.md:77-81; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:17-31]

### Pitfall 3: Rights or generated artifacts enter the tracked set

**What goes wrong:** A locally generated image is committed, or permission is assumed from a matching digest.  
**Why it happens:** Recipe outputs are easy to confuse with authored inputs; a hash identifies bytes but does not authorize use.  
**How to avoid:** Record evidence in the fixture manifests and build images under the preset build directory. Confirm tracked paths against the manifest output list and use the existing manifest checker.  
**Warning signs:** New binary under a fixture directory, `refs/` or an output without effective permission. [VERIFIED: docs/fixture-manifest.md:56-71; tools/pack/CMakeLists.txt:100-122]

### Pitfall 4: Inventory edits drift from their source records

**What goes wrong:** Test and important-gate inventory sets or counts stop matching their registry/requirement files.  
**Why it happens:** A changed row is copied to mirrors by hand without recomputing each set.  
**How to avoid:** Update the matching existing row in every required registry and count each count file from its own population; run the existing tests-inventory and important-gates checkers.  
**Warning signs:** Expected count increments are guessed or a good-tree requirement mirror lacks `PLAY-03`. [VERIFIED: tools/check/steps/tests-inventory.sh:3-19; tools/check/steps/important-gates.sh:177-187,243-265]

## Code Examples

The safe implementation pattern is data-driven: use IVSS directives already accepted by the runner, keep the scenario and generated image paths inside their existing fixture/build locations, and run the existing same-judge cases. Relevant exact directive forms are quoted in the Standard Stack and Pattern sections above. The frozen schedule values are quoted in Pattern 1; do not change them without re-freezing and retaining the same differential before the first runner invocation. [VERIFIED: docs/runner.md:49-89; .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:126-134; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:19-25]

```text
ivss 1
id <scenario-id>
profile <profile-id>
content cart <repository-relative-path>
input at_tick=<tick> c0=<names-or-hex> c1=<names-or-hex>
capture video <first-frame> <count>
run-to <absolute-tick> ticks
assert mem <address> == <word>
assert frame <frame> displayed == yes
assert frame <frame> pixel <x> <y> == <color>
```

This is a shape example, not a new accepted scenario. The existing IVSS grammar and runner contract own every directive and bound above. [VERIFIED: docs/runner.md:49-89]

## State of the Art

| Existing low-level and Beacon Catch checks | Add the frozen runner-process cross-layer witness | Phase 43’s frozen acceptance | The entry differential records that existing checks pass while the targeted same-judge objective rejects collision-to-progress suppression. |

**Deprecated/outdated:** No deprecated library or API is proposed; this is a scoped extension of existing IVSS and `runner-process` behavior. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14]

The phase scope makes no external API or presentation layer part of the acceptance; treat the table as the current Phase 43 framing, not a general emulator design claim. [VERIFIED: .planning/ROADMAP.md:121-148; .planning/REQUIREMENTS.md:20-21; .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:46-53]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| CMake and CTest | Existing two-preset build/test flow | ✓ | 4.4.3 | — |
| Ninja | CMake preset generator | ✓ | 1.13.2 | — |
| C compiler | Existing native targets | ✓ | Apple clang 21.0.0 | — |
| POSIX shell | Existing runner and gate scripts | ✓ | `sh` available | — |
| Node.js | GSD tooling / commit command only | ✓ | 26.10.0 | — |

These are local availability observations from version probes; they do not mean a phase test was run. No missing external dependency was identified. Existing `build/dev` and `build/release` directories exist, but verify successful fresh builds and process runs as phase evidence rather than inferring readiness from directory presence. [VERIFIED: local `cmake --version`, `ctest --version`, `ninja --version`, compiler and runtime probes; CMakePresets.json:2-50]

**Missing dependencies with no fallback:** None identified. **Missing dependencies with fallback:** None identified.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Existing CMake/CTest plus TAP-producing `tests/runner-process-tap.sh` |
| Config file | `CMakePresets.json` |
| Quick run command | `cmake --build --preset dev && ctest --preset dev -R runner-process` — focused process-suite check after a dev build |
| Full suite command | `sh tools/gate.sh` |

The existing test registration is `add_test(NAME runner-process COMMAND sh "${CMAKE_SOURCE_DIR}/tests/runner-process-tap.sh" ...)`. The CTest helper already uses `cmake --build --preset "$preset"` and `ctest --preset "$preset"`; the dev preset has `"name": "dev"`. The full gate builds and runs both presets and checks inventories. The runner-process scenario inventory must gain one case row and its judge ID; the scenario registry must point to the IVSS input. [VERIFIED: tests/CMakeLists.txt:779-787; tools/check/steps/c-tests.sh:86-130; CMakePresets.json:13-23,35-44; data/expected/tests/runner-process.ids:488-493]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PLAY-03 | Positive bounded scenario proves consumed input, guest response, two distinct displayed MOB/pixel observations, nonzero collision and later progress; same judge rejects the targeted suppression stand-in and catches missing guest response/rendered motion. | Process integration + negative controls | `sh tools/gate.sh` | Yes — extend `tests/runner-process-tap.sh` and its existing inventory; no new test suite. |

### Inventory Checks

Run the existing full gate after registering the scenario and judge. Its `c-tests` step builds and starts CTest for both presets, writes per-preset suite result files and `ctest -N` lists, then `tests-inventory` compares every suite/result ID in both presets and rehashes recorded source files. The important-gates checker derives covered requirements from the Complete rows, checks row identities and validates recorded counts; update the good-tree mirrors and all applicable overlay fixtures with the new requirement row. [VERIFIED: tools/check/steps/c-tests.sh:86-130; tools/check/steps/tests-inventory.sh:3-19,34-53; tools/check/steps/important-gates.sh:177-187,243-322]

The checker builds its accepted requirement set from rows whose status is literally `Complete`; add the `PLAY-03` gate row and mark the requirement `Complete` in the main and both good-tree requirement records only when its exit evidence is present. [VERIFIED: tools/check/steps/important-gates.sh:177-187; .planning/REQUIREMENTS.md:20-21]

The current main count file literally contains `gates 173` and `lines 512`; the Phase 43 roadmap criterion says the main registry goes “(512 to 513)” and “stays at 173 gate names.” Use those as consistency anchors, but recompute from the edited registry instead of copying counts. [VERIFIED: data/expected/important-gates-count.ids:166-167; .planning/ROADMAP.md:149-154]

### Wave 0 Gaps

None — existing test infrastructure covers the required process boundary. The phase adds data and cases to existing runner/fixture/inventory patterns and must not add a CTest suite or CI lane. No tests were run during this research task.

## Security Domain

The active config contains `"security_enforcement": true` and `"security_asvs_level": 1`. [VERIFIED: .planning/config.json:49-51]

The category applicability judgments below are limited to the frozen phase scope and are not a formal security review. [ASSUMED]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V1 Encoding and Sanitization | Yes, narrowly | Use existing scenario/manifest parsing and path validation; do not introduce shell evaluation of manifest data. |
| V2 Validation and Business Logic | Yes, narrowly | Preserve bounded schedule, run-to and capture validation; assert the acceptance transition and refusal behavior. |
| V5 File Handling | Yes, narrowly | Keep generated cartridge images under the build directory and ensure fixture paths, manifest entries and digests agree. |
| V3 Web Frontend Security | No | No web frontend or browser input is added. |
| V4 API and Web Service | No | No network API or service boundary is added. |
| V6 Authentication | No | No user or service authentication is added. |
| V7 Session Management | No | No session or credential state is added. |
| V8 Authorization | No | No account authorization boundary is added. |
| V11 Cryptography | No new control | Digests are provenance/integrity checks only; do not treat them as rights or an accuracy claim. |

The V1/V2/V5 applicability is limited to fixture and scenario inputs handled by existing components. OWASP ASVS 5.0.0 labels these categories “Encoding and Sanitization,” “Validation and Business Logic,” and “File Handling.” [CITED: https://raw.githubusercontent.com/OWASP/ASVS/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv] The runner and fixture docs establish the existing validation and path/digest contracts. [VERIFIED: docs/runner.md:49-89; docs/fixture-manifest.md:14-39,56-71]

### Known Threat Patterns for this phase

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malformed scenario or fixture paths escaping their intended root | Tampering | Reuse existing IVSS and manifest validation; use repository-relative, validated paths. |
| Unbounded schedule or capture work | Denial of service | Preserve the existing 60-second watchdog and 16-frame capture bound. |
| Unauthorized image bytes accidentally entering the source archive | Information disclosure | Build generated output locally; require manifest evidence and existing release-use checks for committed bytes. |

These threat mappings are scoped to the fixture, schedule and bounded runner process described in the phase contract. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14; docs/fixture-manifest.md:56-71; docs/runner.md:65-89]

## Package Legitimacy Audit

Not applicable: no external package is recommended or installed for this phase. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:7-14]

## Temporary Outputs and Cleanup

- `ivs_images` writes generated images under the preset build directory’s `images` path. Keep those bytes untracked; remove only phase-owned generated outputs after their required checks have consumed them, and do not wipe shared build trees. [VERIFIED: tools/pack/CMakeLists.txt:2-6,100-122]
- The process harness creates a `runner-process-tap.*` temporary directory and removes it in its EXIT trap. The CTest step writes results under `build/gate/<preset>` and creates a temporary `c-tests.*` directory; `tests-inventory` creates and removes its own `tests-inventory.*` directory. Preserve gate result files until inventory and gate checks finish. [VERIFIED: tests/runner-process-tap.sh:258-269,277-280; tools/check/steps/c-tests.sh:25-27,86-130; tools/check/steps/tests-inventory.sh:27-35]
- The full gate recreates `build/gate` for each run. Before running it, account for any pre-existing gate evidence there; after the run, keep only evidence needed for the handoff and remove phase-owned temporary files and logs. Ensure all background CTest processes have exited before handoff. [VERIFIED: tools/gate.sh:98-107; tools/check/steps/c-tests.sh:104-133; AGENTS.md:25-35]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Interpret D-04 as requiring all ten overlay registry rows and nine local count pins, while preserving the `important-gates-count-stale` control’s missing local pin and adjusting its `EXPECT` discrepancy. | Open Questions | Literal application of the context phrase to the special stale-count overlay could erase its live negative-control design or leave the overlay runner inconsistent. |
| A2 | The category applicability table is a scope judgment: V1/V2/V5 apply narrowly to existing scenario/fixture handling; V3/V4/V6/V7/V8 are non-applicable because the phase adds no frontend, API, authentication, session or account-authorization behavior. | Security Domain | If implementation scope expands, reassess applicable controls before planning locks them. |

## Open Questions

1. **How should D-04’s “all ten control-overlay registries and their count files” be read for the deliberate stale-count control?** [ASSUMED]
   - What we know: the Phase 42 pattern document says update all ten overlay registries, update the nine existing overlay count files, and preserve `important-gates-count-stale` without a count file; its expected mismatch remains the negative control. The Phase 42 plan also describes the missing local pin as intentional. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-PATTERNS.md:25,149; .planning/phases/42-resolve-fixture-release-use/42-03-PLAN.md:99-108]
   - What's unclear: the Phase 43 context says “all ten control-overlay registries and their count files,” and `.planning/ops/GUARDRAILS-v0.10.md` says to update all ten overlay registries and their own count files. This wording conflicts with the established special-control structure. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:43-47; .planning/ops/GUARDRAILS-v0.10.md:30]
   - Recommendation: preserve the Phase 42 control design: update all ten registries, recompute the nine local count pins, and adjust the stale-count `EXPECT` while retaining the one-line discrepancy. Keep this interpretation explicit in the plan so the checker remains meaningful; the upstream owner/context record should be reconciled if the literal wording was intended to change that established control.

**Confirmed scope boundary (not an open item):** The recorded entry differential passed; D10 physical measurement and D11 owner-local EXEC/GROM runs remain unperformed and outside exit criteria. Do not run or claim either as phase evidence. [VERIFIED: .planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md:5-13,46-53; .planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md:43-47,138-145]

## Sources

### Primary (HIGH confidence)

- `.planning/phases/43-make-a-moving-object-measurable/43-CONTEXT.md` — frozen scope, decisions, discretion and deferrals.
- `.planning/MILESTONE-CONTEXT.md` — milestone-wide gate delta, fixture-rights policy, verification strategy and downstream guardrails.
- `.planning/REQUIREMENTS.md` — `PLAY-03` retention gate and exit evidence.
- `.planning/phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md` — recorded positive and same-judge negative differential; historical evidence only.
- `docs/runner.md` — IVSS grammar, assertion semantics, frame limits and process-test boundary.
- `docs/fixture-manifest.md` and Beacon Catch manifests — fixture rights, recipe and digest contract and existing project-authored examples.
- `tests/runner-process-tap.sh`, `tests/CMakeLists.txt`, `data/expected/runner-scenarios.ids`, `data/expected/tests/runner-process.ids`, `data/expected/important-gates.ids`, and `tools/check/steps/*` — process judge, inventory and count patterns.
- `CMakePresets.json`, `tools/pack/CMakeLists.txt`, `.planning/ops/GUARDRAILS-v0.10.md`, and `AGENTS.md` — build presets, local output path, phase constraints and project rules.

### Secondary (MEDIUM confidence)

- [OWASP Application Security Verification Standard 5.0.0](https://asvs.owasp.org/) and [official category list](https://raw.githubusercontent.com/OWASP/ASVS/v5.0.0/5.0/docs_en/OWASP_Application_Security_Verification_Standard_5.0.0_en.csv) — names of applicable ASVS categories.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing runner, CTest and project build patterns were read from source.
- Architecture: HIGH — the proposed flow maps to the existing IVSS, process harness and registries.
- Pitfalls: HIGH — drawn from frozen acceptance and explicit runner/manifest contracts.
- Security applicability: MEDIUM — official ASVS category names verified; applicability is a scope judgment.

**Research date:** 2026-12-03  
**Valid until:** 2027-01-02 (stable repository patterns; recheck upstream context if it changes)
