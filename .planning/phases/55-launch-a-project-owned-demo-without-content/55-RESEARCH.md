# Phase 55: Launch a Project-Owned Demo Without Content - Research

**Researched:** 2026-12-06
**Domain:** C17 libretro adapter, generated emulator fixtures, lifecycle and test evidence
**Confidence:** MEDIUM

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

### Entry gate
- Begin with a test-only feasibility gate using the current runner-process route and source-included access harness. Do not change the module until the gate demonstrates that null-content startup, bounded expected output, live progress or input response, no filesystem access, and the required must-fail controls can be judged. If the existing route cannot judge this contract, stop before module implementation and record a bounded no-go with exact reopening evidence.
- Existing coverage does not yet demonstrate the null-content contract. The research review found reusable seams in the dynamic probe and source-included refusal harness, but this remains an inference until the test-only gate passes.

### No-content machine setup
- Give only an exact `game == NULL` request the demo path, before reading `game->path` or querying a system directory. Build the machine from generated `FX-boot-stub-2` and `FX-demo-lamp-tone-1` assets and the existing in-memory zero-GROM setup.
- The branch must not query, open, stat, or log user content, `exec.bin`, or `grom.bin` paths. A non-null game with a null path keeps its existing named refusal.
- Keep the ordinary IVSC path and its firmware requirements, visible missing-GROM substitution, named refusals, and successful load behavior.

### Output and verification
- Exercise the built module through the dynamically loaded fake frontend. In a finite run, check callback geometry, named Lamp Tone pixel samples from the existing derivation, and a live guest-progress marker or input-sensitive output.
- The same output judge must reject a blanked or missing-output stand-in. Prove the no-file-access judge can fail on an injected access attempt; count frontend system-directory queries as well as the module's filesystem calls.
- Cover unload followed directly by another load and run, without relying on a second `retro_init()`. Keep the existing ordinary-content refusal matrix and add regression coverage for any shared lifecycle change.
- Callback and pixel evidence describes this project-authored synthetic demo only. It is not independent accuracy, title, real EXEC/GROM, hardware, or host-presentation evidence. Do not add an audio-accuracy gate.

### Metadata, documentation, and packaging
- Set module and pinned metadata `supports_no_game` to true only with the passing null-content behavior test; retain every other metadata pin.
- Document the demo, fixture provenance, and limits in the existing libretro documentation. Keep the module and `.info` in the build tree only and absent from install and release inventories.
- Use existing test and important-gate registries and the current gate. Add no dependency, CI lane, package/install rule, release asset, version/tag, or claim movement.

### Decided autonomously
- [Entry gate] Q: "When can the module change begin?" → Selected: "Only after a test-only feasibility gate passes" — the sequence can be adjusted before production code changes.
- [Test route] Q: "Where should recurring checks live?" → Selected: "Extend the existing dynamically loaded fake frontend and source-included access harness" — this reuses the current gate path and is easy to reorganize before the tests are pinned.
- [Demo inputs] Q: "How should the demo source its machine images?" → Selected: "Use the existing manifested project fixtures as build-generated inputs" — generated build inputs can be changed without a persisted file-format or public API migration.

### the agent's Discretion
- Choose internal helper names and the smallest test/build wiring that meets the frozen contract. No new dependency, gate lane, package surface, or user-visible feature may be added.

### Deferred Ideas (OUT OF SCOPE)

No new ideas were added. A real RetroArch GUI smoke remains optional supplemental evidence under the frozen scope; BurgerTime repair, independent emulators, controller-profile changes, package work, and releases remain outside this phase.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| DEMO-01 | A frontend can load the build-only module without a content path and receive a bounded Lamp Tone demonstration through the normal video and input callbacks. The result shows live output from the project-owned generated fixture; it makes no real-game, EXEC/GROM or hardware claim. [VERIFIED: .planning/REQUIREMENTS.md:10-14] | Dynamic fake frontend, finite run, expected callback geometry and derived pixel samples, live input/progress observation, same-judge missing/blank negative control. |
| DEMO-02 | The demo path runs from generated FX-boot-stub-2 and FX-demo-lamp-tone-1 assets, uses the existing in-memory zero-GROM setup, and performs no content or system-directory file access. Its file-access negative control fails the same judge if an access is attempted. [VERIFIED: .planning/REQUIREMENTS.md:15-19] | Existing generated image targets and C-include generation seam; source-included file wrappers plus frontend system-directory query count and injected-access control. |
| DEMO-03 | The ordinary IVSC path retains its existing firmware and content requirements, named refusals, lifecycle behavior and metadata pins other than the truthful supports_no_game value. Existing refusal cases remain covered. [VERIFIED: .planning/REQUIREMENTS.md:20-23] | Preserve ordinary-content success/refusal cases, fix unload/reload ownership, pin the changed metadata value and retain all other metadata assertions. |
</phase_requirements>

## Summary

Phase 55 adds a no-content route to the existing build-only C adapter. The normal content route already distinguishes the cartridge path, required EXEC and optional in-memory zero-GROM substitution; keep that route intact and dispatch an exact null game request before touching its path or asking the frontend for a system directory. Build the demonstration from the two manifested project fixtures and generated build-tree inputs. [VERIFIED: .planning/phases/55-launch-a-project-owned-demo-without-content/55-CONTEXT.md:20-23; host/libretro/ivs_libretro.c:942-958,1018-1029; tools/pack/CMakeLists.txt:30-55,90-100]

The test-only feasibility gate is a hard sequence boundary: first prove the existing runner-process and source-included harness can judge accepted output, reject blank/missing output, detect injected filesystem access, and count system-directory queries. Existing tests do not yet prove the null-content behavior. Only after this judgeability gate passes should the module change; if the existing route cannot support it, record the bounded no-go and reopening evidence. [VERIFIED: .planning/phases/55-launch-a-project-owned-demo-without-content/55-CONTEXT.md:16-18; .planning/ops/GUARDRAILS-v0.16.md:36-39]

The lifecycle needs explicit repair and regression coverage. Libretro's core development guide says unloading must free game-specific state while permitting another retro_load_game(); current retro_unload_game() calls a teardown that also frees instance storage, and a later load refuses because no machine exists. Test direct unload → load → run without another retro_init(), then retain ordinary-content lifecycle and refusal coverage. [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)] [VERIFIED: host/libretro/ivs_libretro.c:246-264,925-928,1129-1132]

**Primary recommendation:** Gate the production change on a test-only positive/negative feasibility demonstration; then embed generated fixture bytes, implement a dedicated null-content branch, preserve initialized machine storage across unload, and pin all proof in the existing runner-process suite and important-gates registry. No new dependency, CI lane, install surface, release artifact, version/tag or accuracy claim is in scope. [VERIFIED: .planning/phases/55-launch-a-project-owned-demo-without-content/55-CONTEXT.md:16-18,31-34; .planning/ops/GUARDRAILS-v0.16.md:10-32]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Null-content load and lifecycle | API / Backend | — | The libretro module owns load dispatch, machine state and callback delivery. [VERIFIED: host/libretro/ivs_libretro.c:908-950,1129-1132] |
| Generated fixture construction and embedding | API / Backend | — | CMake and ivs_pack generate source-derived images in the build tree; the module consumes generated bytes, not runtime paths. [VERIFIED: tools/pack/CMakeLists.txt:30-55,90-100,138-140; tests/CMakeLists.txt:168-178] |
| Output, input and no-file evidence | Browser / Client | API / Backend | The fake frontend supplies callbacks and judges module output; source-included instrumentation observes module file calls. [VERIFIED: tests/ivs_libretro_probe.c:120-162,264-300; tests/ivs_libretro_refusals.c:14-32,177-188,217-248] |
| Capability metadata | API / Backend | — | The module's adjacent .info file advertises the capability and an expected-value file pins it. Official Libretro guidance places supports_no_game in the core info file. [CITED: [Libretro CLI Guide](https://docs.libretro.com/guides/cli-intro/)] [VERIFIED: host/libretro/ivs_retro_libretro.info:42-51; data/expected/libretro-info.ids:76-87] |

## Standard Stack

### Core

| Library / Tool | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| C | C17 | Adapter, fake frontend, source-included harness | Project CMake says “set(CMAKE_C_STANDARD 17)”, “set(CMAKE_C_STANDARD_REQUIRED ON)”, and “set(CMAKE_C_EXTENSIONS OFF)”. [VERIFIED: CMakeLists.txt:23-25] |
| CMake | Minimum 3.25.0; local 4.4.3 | Configure module and generated fixture wiring | Preset says “"cmakeMinimumRequired": { "major": 3, "minor": 25, "patch": 0 }”; local cmake --version reported 4.4.3. [VERIFIED: CMakePresets.json:1-3; local command, 2026-12-06] |
| Ninja | Local 1.13.2 | Existing preset build generator | Base preset says “"generator": "Ninja"”; local ninja --version reported 1.13.2. [VERIFIED: CMakePresets.json:4-10; local command, 2026-12-06] |
| Existing libretro-shaped C ABI | Project declaration; external frontend contract | Dynamic module entry points and callbacks | Adapter declarations live in host/libretro/ivs_libretro.h; official Libretro docs supply lifecycle expectations. Do not vendor or add an API package. [VERIFIED: docs/libretro.md:24-27; host/libretro/ivs_libretro.h:220-298] [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)] |

### Supporting

| Tool | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| CMake / CTest presets | Local 4.4.3 | Existing dev build and registered tests | Use dev preset for the adapter-focused runner-process route, then the full suite. [VERIFIED: CMakePresets.json:13-22,35-52; local command, 2026-12-06] |
| Project ivs_pack | In-repository tool | Generate fixture images and C includes from build outputs | Use for module inputs; the tree already generates ivs_images.inc from build-generated images. [VERIFIED: tests/CMakeLists.txt:168-178] |
| act | Local 0.2.99 | Optional local CI workflow-shape replay | Not needed because the frozen scope adds no workflow lane or step. [VERIFIED: local act --version, 2026-12-06; 55-CONTEXT.md:31-34] |

### Alternatives Considered

No alternative library, frontend framework or test runner is needed or permitted by the frozen scope. Extend the current dynamically loaded fake frontend and source-included access harness, keeping the tests in the existing runner-process route. [VERIFIED: .planning/phases/55-launch-a-project-owned-demo-without-content/55-CONTEXT.md:36-42; tests/CMakeLists.txt:779-787,811-833]

**Installation:** None. The module is build-only. Host CMake says “NO INSTALL RULE for this target either”; preserve that property and keep the adjacent .info out of package/release inventories. [VERIFIED: host/CMakeLists.txt:81-100; 55-CONTEXT.md:31-34]

## Package Legitimacy Audit

Not applicable: the phase explicitly forbids new dependencies, and the recommended stack uses existing CMake targets and project-owned tools. There are no external package names to audit or install. [VERIFIED: .planning/phases/55-launch-a-project-owned-demo-without-content/55-CONTEXT.md:31-34]

## Architecture Patterns

### System Architecture Diagram

~~~mermaid
flowchart TD
  subgraph Build["Build tree"]
    Boot["FX-boot-stub-2 source"]
    Lamp["FX-demo-lamp-tone-1 source"]
    Pack["Project assembler and packer"]
    Embed["Generated C include"]
    Boot --> Pack
    Lamp --> Pack
    Pack --> Embed
  end

  Frontend["Fake libretro frontend"] --> Init["retro_init once"]
  Init --> Load{"retro_load_game request"}
  Load -->|exact null game| Demo["Generated boot stub + Lamp Tone + in-memory zero GROM"]
  Load -->|named content| Ordinary["Existing IVSC + firmware path"]
  Embed --> Demo
  Demo --> Reset["Power-on reset"]
  Reset --> Run["Bounded retro_run frames"]
  Frontend -->|input callbacks| Run
  Run --> Pixels["Palette conversion and video callback"]
  Pixels --> Judge["Geometry + named samples + liveness"]
  Judge --> Blank["Blank/missing output must fail same judge"]
  Demo --> Unload["retro_unload_game"]
  Unload --> Keep["Keep instance storage ready for another load"]
  Keep --> Load
  Unload --> Deinit["retro_deinit releases instance storage"]
  Load -.->|no system-directory query on null path| Frontend
  Demo -.->|no content or firmware filesystem calls| Files["Filesystem"]
  Ordinary --> Files
~~~

Generated targets already place “boot-stub-2.exec” and “lamp-tone.ivsc” under the build tree. A neighboring CMake rule invokes “ivs_pack --c-include” and names “ivs_images.inc”. Add the two sources to a generated include consumed by the module; do not runtime-read those files or commit generated binaries. [VERIFIED: tools/pack/CMakeLists.txt:30-55,90-100,138-140; tests/CMakeLists.txt:168-178; fixtures/FX-boot-stub-2/manifest.json:48-64; fixtures/FX-demo-lamp-tone-1/manifest.json:48-64]

### Recommended Project Structure

~~~
host/
├── CMakeLists.txt                 # Build-only module and generated input dependency
└── libretro/
    ├── ivs_libretro.c             # Exact null dispatch, load and lifecycle ownership
    ├── ivs_libretro.h             # Existing project-authored ABI declarations
    └── ivs_retro_libretro.info    # Capability metadata
tests/
├── CMakeLists.txt                 # Existing probe/harness targets and runner-process wiring
├── ivs_libretro_probe.c           # Dynamic fake frontend, callback and output judge
└── ivs_libretro_refusals.c        # Source-included filesystem-call instrumentation
data/expected/
├── libretro-info.ids              # Metadata pin
├── tests/runner-process.ids       # Positive cases and same-judge controls
└── important-gates.ids            # Requirement-to-mechanism coverage
docs/
└── libretro.md                    # Demo provenance, setup and evidence limits
~~~

These are the existing integration files for the module, generated images, probe, refusal harness and metadata. The list describes expected planning ownership, not completed implementation. [VERIFIED: 55-CONTEXT.md:49-63; host/CMakeLists.txt:83-100; tests/CMakeLists.txt:779-787,811-839]

### Pattern 1: Gate harness judgeability before adapter changes

**What:** Add only test/build wiring first. Prove the existing runner-process route can accept a positive ABI-shaped demonstration and reject a blank/no-frame stand-in through the same output comparator. Prove the no-file comparator rejects one deliberately injected access. Keep the production adapter unchanged during this gate. [REC; basis: frozen entry gate in 55-CONTEXT.md:16-18]

**When to use:** First task. If either judge cannot distinguish its positive path from its negative control, stop before editing the adapter and record the missing observation and reopening evidence. [VERIFIED: .planning/ops/GUARDRAILS-v0.16.md:36-39]

**Boundary:** A test-only stand-in proves judge liveness; it does not prove that the shipped module starts, draws or avoids file access. Only later execution of the built module can establish those observations. [REC; basis: 55-CONTEXT.md:16-18,25-29]

### Pattern 2: Branch on exact null game before path or environment access

**What:** Split the current compound null check so an exact null game selects generated demo bytes before dereferencing game->path or requesting the system directory. Preserve the named refusal for a non-null game with a null path. Current source says `if (game == NULL || game->path == NULL)` and logs “no content path was named”. [VERIFIED: host/libretro/ivs_libretro.c:942-949]

**When to use:** Only for a no-content request. Ordinary IVSC loads remain on the existing file-backed path. Official CLI guidance associates supports_no_game with the core info file and content-free core start. [CITED: [Libretro CLI Guide](https://docs.libretro.com/guides/cli-intro/)] [VERIFIED: host/libretro/ivs_libretro.c:942-958]

### Pattern 3: Keep game unload distinct from core deinitialization

**What:** On unload, clear game state while preserving or recreating the machine in storage allocated during init. Reserve freeing that backing storage for deinitialization. Current helper comment says “Destroys the machine and frees the instance storage”; retro_unload_game calls it directly. [VERIFIED: host/libretro/ivs_libretro.c:246-264,1129-1132]

**Why:** The Libretro development guide states unload frees game-related state and should allow another retro_load_game(), while retro_deinit() frees init-owned state. Test init, load, run, unload, load, run, unload, deinit; do not call init between unload and reload. [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)]

### Anti-Patterns to Avoid

- **Generic distinct-color counts as the demo oracle:** Current dynamic probe counts arbitrary distinct XRGB words, so a wrong image can pass its current frame check. Require expected geometry and derivation samples plus a same-judge blank/missing-frame control. [VERIFIED: tests/ivs_libretro_probe.c:122-161; data/expected/tests/runner-process.ids:357-366]
- **Counting only intercepted libc calls through the dynamic module:** Existing test docs explain that the dlopen module binds these calls to libc, bypassing the source-included wrappers. Keep interception in the source-included harness and count frontend system-directory queries separately. [VERIFIED: tests/CMakeLists.txt:776-786; tests/ivs_libretro_refusals.c:14-32,177-188]
- **Treating the test boot stub as real EXEC firmware:** Its manifest explicitly calls it a project boot stub, not an EXEC. Keep docs, labels and output claims synthetic. [VERIFIED: fixtures/FX-boot-stub-2/manifest.json:64; .planning/ops/GUARDRAILS-v0.16.md:13-14]
- **Changing metadata before behavior is pinned:** The current metadata says supports_no_game = "false"; change it and its pin only after the null path passes. Official docs put this declaration in the core info file. [VERIFIED: host/libretro/ivs_retro_libretro.info:42-51; data/expected/libretro-info.ids:76-87] [CITED: [Libretro CLI Guide](https://docs.libretro.com/guides/cli-intro/)]
- **Letting demo assets escape the build tree:** Fixture manifests say generated images remain in the build tree; do not commit image outputs or add module install/release membership. [VERIFIED: fixtures/FX-boot-stub-2/manifest.json:64; fixtures/FX-demo-lamp-tone-1/manifest.json:64; host/CMakeLists.txt:81-100]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Fixture source to module bytes | Runtime file search or a second asset pipeline | Existing ivs_pack build-generated image and C-include path | Generated build outputs are an existing pattern; runtime reads violate the no-filesystem contract. [VERIFIED: tools/pack/CMakeLists.txt:30-55,90-100,138-140; tests/CMakeLists.txt:168-178] |
| Pixel palette | A second palette or hard-coded copy | Existing ivs_frameppm_palette converter | The adapter already maps frame indices through the operator palette and fills the callback buffer from it. [VERIFIED: host/libretro/ivs_libretro.c:435-475; runner/frame_export.c:11-15,42-49] |
| File-call oracle | dlopen interposition or a new mocking dependency | Existing source-included refusal harness | It includes the adapter behind fopen/fread/fclose/stat wrappers because dynamic loading bypasses them. [VERIFIED: tests/ivs_libretro_refusals.c:14-32,177-188; tests/CMakeLists.txt:776-786] |
| CTest / CI integration | A new suite or workflow lane | Existing runner-process CTest and its registries | Frozen scope requires the current gate and no new lane unless it cannot expose the recurring contract. [VERIFIED: tests/CMakeLists.txt:779-787; 55-CONTEXT.md:31-34] |

**Key insight:** The hard work is trustworthy observability: the same output judge must accept the named demo and refuse a blank stand-in, while the file-access judge observes both adapter calls and frontend system-directory requests. Existing seams make a new library unnecessary, but the test-only gate must prove they compose before adapter changes. [VERIFIED: tests/ivs_libretro_probe.c:120-161,264-300; tests/ivs_libretro_refusals.c:14-32,217-248; 55-CONTEXT.md:16-18,25-29]

## Common Pitfalls

### Pitfall 1: Start implementation before the feasibility gate

**What goes wrong:** The module changes before the output or no-file checker is shown to fail on its negative controls. **Why it happens:** Existing probe modes test content-backed launches; none asks the module to load a null game. **How to avoid:** Make the first plan task test-only and record a bounded no-go if accepted and rejected paths are not distinguishable. **Warning signs:** A new null branch exists before blank-output and injected-file-access controls pass. [VERIFIED: tests/ivs_libretro_probe.c:1174-1177; 55-CONTEXT.md:16-18]

### Pitfall 2: Direct reload fails after unload

**What goes wrong:** A frontend unloads and loads again, but retro_load_game refuses because the machine pointer is null. **Why it happens:** retro_unload_game calls lr_teardown_machine, which destroys the machine and frees instance storage. **How to avoid:** Separate game unload from instance teardown and test direct unload→load→run with one init. **Warning signs:** The reload test calls retro_init a second time or only tests a second load while a game is already loaded. [VERIFIED: host/libretro/ivs_libretro.c:246-264,925-928,1129-1132] [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)]

### Pitfall 3: A passing frame count hides the wrong picture

**What goes wrong:** The adapter emits nonblank but wrong frames and still passes. **Why it happens:** Current probe checks non-null frames and distinct words, not specific geometry or Lamp Tone pixels. **How to avoid:** Use derivation frame-6 positions, translate expected indices through the current palette mapping, and include a background sample plus blank-output negative control. **Warning signs:** Acceptance checks mention only callback count or color diversity. [VERIFIED: tests/ivs_libretro_probe.c:122-161; docs/video/demo-lamp-tone-1-derivation.md:20,412-422; host/libretro/ivs_libretro.c:465-475]

### Pitfall 4: A zero file count misses system-directory coupling

**What goes wrong:** The demo issues GET_SYSTEM_DIRECTORY but module file wrappers still report zero. **Why it happens:** Frontend environment callbacks are separate from fopen/stat. **How to avoid:** Count this callback and require zero during null load; also require zero source-included file calls and prove one injected attempt fails the same judge. **Warning signs:** Only the adapter's filesystem wrappers are asserted. [VERIFIED: tests/ivs_libretro_probe.c:264-284; tests/ivs_libretro_refusals.c:217-248; 55-CONTEXT.md:25-29]

### Pitfall 5: Shared lifecycle edits regress real content

**What goes wrong:** Demo reload works but ordinary IVSC refusal state or successful loads change. **How to avoid:** Preserve ordinary success/refusal cases and missing-GROM substitution regressions after shared teardown changes. Keep non-null game with null path on its current named-refusal path. [VERIFIED: host/libretro/ivs_libretro.c:942-949,1018-1040; data/expected/libretro-refusals.ids:43-49; .planning/ops/GUARDRAILS-v0.16.md:18-20]

### Pitfall 6: The demo becomes an accuracy or product claim

**What goes wrong:** Synthetic callback evidence is presented as real-game, firmware, hardware or host-frontend accuracy. **How to avoid:** Describe only a project-authored demo; keep the boot stub explicitly “not an EXEC”, add no claim-ledger movement and do not add an audio-accuracy gate. A same-core output test is not independent accuracy evidence. [VERIFIED: .planning/ops/GUARDRAILS-v0.16.md:13-14,27-29; 55-CONTEXT.md:25-34]

## Code Examples

### Direct unload/reload test sequence

The project header declares the following entry points verbatim: “IVS_API void retro_init(void);”, “IVS_API void retro_deinit(void);”, “IVS_API void retro_run(void);”, “IVS_API int retro_load_game(const ivs_retro_game_info *game);”, and “IVS_API void retro_unload_game(void);”. [VERIFIED: host/libretro/ivs_libretro.h:225-230,265-266,286-298]

The official lifecycle contract permits a later load after unload. Exercise that boundary without reinitializing:
The current source guard is “if (game == NULL || game->path == NULL)”; the test sequence below uses the exact null-game case from that guard. [VERIFIED: host/libretro/ivs_libretro.c:942-945]

~~~c
retro_init();
assert(retro_load_game(NULL));
retro_run();
retro_unload_game();
assert(retro_load_game(NULL)); /* no retro_init between unload and load */
retro_run();
retro_unload_game();
retro_deinit();
~~~

This is a test sketch, not executed evidence. Current adapter frees backing storage during unload, and a subsequent load refuses when libretro.machine == NULL. [VERIFIED: host/libretro/ivs_libretro.c:246-264,925-928,1129-1132] [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)]

### Expected callback samples

The derivation states “(159 x 96 positions)” and pins “assert frame 6 pixel 51 35 == 1”, “assert frame 6 pixel 107 59 == 1”, and “assert frame 6 pixel 50 45 == 0”. [VERIFIED: docs/video/demo-lamp-tone-1-derivation.md:20,419-421] Palette source values include “{0u, 0u, 0u}, {34u, 34u, 170u}, {170u, 34u, 34u}”; adapter conversion uses “((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2]”. [VERIFIED: runner/frame_export.c:11-15; host/libretro/ivs_libretro.c:465-475]

The checker should honor callback pitch and assert:

| Observation | Derived plane value | Expected XRGB word |
|-------------|---------------------|--------------------|
| Frame 6, (51, 35) | palette index 1 | 0x002222AA |
| Frame 6, (107, 59) | palette index 1 | 0x002222AA |
| Frame 6, (50, 45) | palette index 0 | 0x00000000 |
| Every callback | geometry 159 x 96 | Validate width/height and pitch |

The XRGB words are arithmetic derived from the quoted palette entries and conversion expression; they are not observed runtime output. The first two points are lamp samples and the third is a background control. [INF; inputs: docs/video/demo-lamp-tone-1-derivation.md:20,419-421; runner/frame_export.c:11-15; host/libretro/ivs_libretro.c:465-475]

For liveness, prefer an input-sensitive frame observation: the checked table maps “IVS_CTRL_KEY_1 joypad:0:B mapped”. Pin the exact sampled frame/pixel transition from the existing derivation or guest scenario; do not substitute audio amplitude or an unbounded run. [VERIFIED: data/expected/libretro-input.ids:36-47; 55-CONTEXT.md:25-29]

## State of the Art

| Old approach | Current approach | When changed | Impact |
|--------------|------------------|--------------|--------|
| Report no-content capability as false and refuse game == NULL with the generic no-path message. | Exercise the no-content route and advertise supports_no_game only after its null-load test passes. | Phase 55 plan; not implemented yet. Current source quotes supports_no_game = "false" and if (game == NULL || game->path == NULL). | Metadata and behavior must agree; retain the named refusal when game is non-null and path is null. [VERIFIED: host/libretro/ivs_retro_libretro.info:42-51; data/expected/libretro-info.ids:85; host/libretro/ivs_libretro.c:942-949] |
| Tear down machine storage on every unload. | Keep core instance state available after game unload so a frontend can load again; free init-owned state on deinit. | Official Libretro lifecycle documentation; current adapter does not satisfy it. | Add direct unload→load coverage without another init and preserve ordinary-content regressions. [VERIFIED: host/libretro/ivs_libretro.c:246-264,1129-1132] [CITED: [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/)] |

**Deprecated/outdated:**
- Generic nonblank/different-color output is too weak for this phase; use derived sample positions and geometry. [VERIFIED: tests/ivs_libretro_probe.c:122-161; 55-CONTEXT.md:25-27]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A test-only ABI stand-in can be routed through the existing dynamic probe and same output judge without changing the production adapter. [ASSUMED] | Architecture Patterns / feasibility gate | The first gate may need a smaller harness-only extension or show this route is not judgeable; do not begin adapter work until there is a concrete positive/negative result. |

## Resolved Input Observation

- The dynamic probe pins Lamp Tone's first port-0 lamp at `(51,35)`. The authored `demo-lamp-tone-idle` frame 6 puts palette index 1 there, which maps to XRGB `0x002222AA`. The authored `demo-lamp-tone-pass` frame 3, following port-0 `KEY_1`, puts index 2 there, which maps to `0x00AA2222`. Joypad port 0 button `B` maps to `KEY_1`, which clears bits 0 and 7. The lamp at `(51,35)` observes bit 7. [SOURCE: docs/video/demo-lamp-tone-1-derivation.md:18-20,328,375,419; data/expected/libretro-input.ids:36; data/input/intv-2609-ntsc-family-p1.literal.txt:50; runner/frame_export.c:12-15]
- Plan 55-01 samples at the 11th callback after seven idle and four held-input calls. This is a bounded harness scheduling choice. The authored oracle supplies the before and after values under its own schedule. Task 55-01-02 measures the harness checkpoint through the unchanged adapter on ordinary content before any adapter edits. [PLANNED]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| CMake | Configure/build | Yes | 4.4.3 | — |
| CTest | Existing suite | Yes | 4.4.3 | — |
| Ninja | Existing build presets | Yes | 1.13.2 | — |
| C compiler | Adapter and harness | Yes | Apple clang 21.0.0 | — |
| act | Optional CI shape replay | Yes | 0.2.99 | Not needed; no CI lane is in scope. |
| RetroArch | Optional supplemental GUI smoke | No, not found on PATH | — | Skip; GUI smoke is optional and cannot gate the phase. |

Versions came from local --version probes on 2026-12-06. No tests, builds, GUI sessions, package installs or CI runs were performed for this research. RetroArch absence does not block the fake-frontend gate. [VERIFIED: local command probes, 2026-12-06; .planning/ops/GUARDRAILS-v0.16.md:33-35]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | CMake/CTest; C17 test executables |
| Config file | CMakePresets.json |
| Quick run command | cmake --build --preset dev && ctest --preset dev -R '^runner-process$' |
| Full suite command | ctest --preset dev |
| Full local project gate | sh tools/gate.sh |

The existing runner-process CTest invokes the process tap with the libretro module, dynamic probe and source-included refusal harness. Current probe usage requires a module, system directory and cart path and offers frame, av, input and state modes; there is no null-game mode today. [VERIFIED: tests/CMakeLists.txt:779-787; tests/ivs_libretro_probe.c:1174-1177; CMakePresets.json:13-22,39-52]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| DEMO-01 | Null load, geometry and named pixels, finite run, live input/progress; same judge rejects missing/blank output | Dynamic integration + judge negative control | ctest --preset dev -R '^runner-process$' | Partial: dynamic probe and runner-process route exist; no no-content acceptance or judge control. [VERIFIED: tests/ivs_libretro_probe.c:1174-1177; 55-CONTEXT.md:16-18] |
| DEMO-02 | Generated fixture path, zero file calls and frontend system-directory queries; injected access rejected | Source-included seam + dynamic integration | ctest --preset dev -R '^runner-process$' | Partial: file wrappers exist; add null-path counts and query count. [VERIFIED: tests/ivs_libretro_refusals.c:14-32,177-188; tests/ivs_libretro_probe.c:278-284] |
| DEMO-03 | Direct unload→load→run without second init; normal IVSC success/refusal and metadata pins remain | Dynamic integration + refusal/metadata regression | ctest --preset dev -R '^runner-process$' | Partial: normal route and refusal matrix exist; direct unload/reload does not. The current metadata row is “supports_no_game false true|false”. [VERIFIED: data/expected/tests/runner-process.ids:397-425; data/expected/libretro-info.ids:76-87; host/libretro/ivs_libretro.c:1129-1132] |

### Sampling Rate

- Per task commit: run affected runner-process CTest after cheap consistency checks.
- Per wave merge: run the full ctest --preset dev suite.
- Phase gate: run the project's full local gate and review the changed test inventory and negative controls.

These are planning commands, not executed research evidence. CMake presets define dev build/test presets; project scope requires cheap checks before the full gate and no new CI lane. [VERIFIED: CMakePresets.json:13-22,39-45; .planning/milestones/v0.16.0-UPSTREAM-SCOPE.md:22-33,80-82]

### Wave 0 Gaps

- [ ] Test-only feasibility gate: show a positive demo-shaped callback passes the same output judge and a blank/missing output stand-in fails it.
- [ ] Extend fake frontend with bounded null-load mode and count system-directory callback queries.
- [ ] Extend source-included harness to assert no module file calls for null mode and demonstrate the same judge rejects one injected attempt.
- [ ] Add direct unload→load test with one retro_init, then run ordinary-content lifecycle/refusal regressions.
- [ ] Add test and judge IDs to data/expected/tests/runner-process.ids and requirement coverage to data/expected/important-gates.ids; stay in the existing suite.
- [ ] Update metadata pin and documentation only after the behavior test passes.

The feasibility gate must be first and test-only; if it fails, do not proceed into module implementation. [VERIFIED: 55-CONTEXT.md:16-18; .planning/ops/GUARDRAILS-v0.16.md:36-39]

## Security Domain

Security enforcement is enabled and configured ASVS level is 1; config says “"security_enforcement": true” and “"security_asvs_level": 1”. [VERIFIED: .planning/config.json:49-51]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | No | No authentication surface in this local adapter behavior. |
| V3 Session Management | No | No user session/cookie surface. |
| V4 Access Control | No | No multi-user authorization surface. |
| V5 Input Validation | Yes | Check exact null/non-null request shape before dereference; retain bounded ordinary path reads and named refusals. [VERIFIED: host/libretro/ivs_libretro.c:942-958,969-998] |
| V6 Cryptography | No | No cryptographic behavior is introduced. |

### Known Threat Patterns for the C Adapter

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Accidental content/system path query on no-content launch | Information disclosure / Tampering | Branch before path or environment access; count callback queries and intercepted file calls. [VERIFIED: host/libretro/ivs_libretro.c:942-958; tests/ivs_libretro_probe.c:278-284; tests/ivs_libretro_refusals.c:177-188] |
| File access through FIFO or other non-regular content path | Denial of service | Preserve stat-before-open validation and existing refusal matrix. [VERIFIED: host/libretro/ivs_libretro.c:266-267,969-978; data/expected/libretro-refusals.ids:43-49] |
| Use-after-free or failed reload from conflating game unload with instance deinit | Denial of service | Keep storage alive for initialized core across unload; test direct reload and cleanup. [VERIFIED: host/libretro/ivs_libretro.c:246-264,1129-1132] |
| Wrong output accepted because judge only sees nonblank data | Tampering | Pin geometry and derived pixel samples; include same-judge blank-output control. [VERIFIED: tests/ivs_libretro_probe.c:122-161; docs/video/demo-lamp-tone-1-derivation.md:20,419-422] |

## Project Constraints (from AGENTS.md)

- Keep the broader goal a high-quality Intellivision emulator; a narrow phase is sequencing, not a permanent goal limit. Do not transfer sibling-project hardware assumptions, APIs, budgets or licenses. [VERIFIED: AGENTS.md:9-13]
- Shift repeatable checks left; keep inventories exact; use self-failing negative controls and liveness guards; prefer automated integration/seam/end-to-end checks; avoid human UAT where tools can judge. Throwaway checks need not enter CI. [VERIFIED: AGENTS.md:14-24]
- Keep local fast checks aligned with the PR gate; add CI only for a distinct recurring failure at useful cost. Replay CI locally before hosted minutes, review measured cost, name Docker resources ivs-<purpose>, and clean task processes/temp resources. [VERIFIED: AGENTS.md:25-35]
- Do not re-ask choices recorded in the durable index. Recompute coverage/counts from source inventories. [VERIFIED: AGENTS.md:54-60]
- Proceed autonomously on reversible work; stop at unresolved rights, external publication, physical qualification or another explicit boundary, applying the more specific autonomy record where it governs. [VERIFIED: AGENTS.md:61-70]
- Keep deterministic machine behavior separate from filesystem, wall clock, physical device discovery, presentation, audio devices and storage policy. Keep machine progress, input, raw video/audio and host presentation distinct; repeated hashes establish repeatability, not accuracy. [VERIFIED: AGENTS.md:72-81]
- Keep dependencies small. Treat ROMs, firmware, manuals, overlays and third-party material as rights-bearing; document source, recipe, hashes, license, notices and allowed use. A hash alone does not establish rights. [VERIFIED: AGENTS.md:82-87]
- Label decisions, source observations, history, executed tests, inference, recommendation and unknown separately; source presence or an old report is not a fresh run. [VERIFIED: AGENTS.md:88-90]
- This phase is not a new milestone/bootstrap. Upstream ritual and scope are already recorded; do not repeat kickoff or start an out-of-scope phase. [VERIFIED: .planning/milestones/v0.16.0-UPSTREAM-SCOPE.md:3-15; .planning/STATE.md:24-29]

## Sources

### Primary (HIGH confidence)

- host/libretro/ivs_libretro.c — current null-path refusal, file-backed ordinary route, storage teardown, callback conversion and unload behavior.
- tests/ivs_libretro_probe.c, tests/ivs_libretro_refusals.c, tests/CMakeLists.txt — dynamic frontend and source-included filesystem instrumentation.
- tools/pack/CMakeLists.txt, tests/CMakeLists.txt, fixture manifests — generated fixture/C-include wiring and project rights records.
- docs/video/demo-lamp-tone-1-derivation.md, runner/frame_export.c — authored pixel oracle and callback palette mapping.
- Phase 55 CONTEXT, REQUIREMENTS, ROADMAP, v0.16 CONTEXT and UPSTREAM-SCOPE, GUARDRAILS-v0.16, AUTONOMY, ops INDEX — frozen choices, requirements, verification, rights, package and workflow boundaries.

### Secondary (MEDIUM confidence)

- [Libretro Core Development Overview](https://docs.libretro.com/development/cores/developing-cores/) — lifecycle: init establishes core state; unload frees game-specific state and should permit another load; deinit frees init-owned state.
- [Libretro CLI Guide](https://docs.libretro.com/guides/cli-intro/) — supports_no_game is advertised in the core info file; a frontend can expose “Start Core”.
- Local environment probes on 2026-12-06 — CMake, CTest, Ninja, Apple Clang and act versions; RetroArch was not found on PATH. This establishes local command availability only.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — verified against project build declarations and local tool versions.
- Architecture: HIGH for current source structure; MEDIUM for the proposed null path because it is not implemented or run.
- Pitfalls: HIGH — source-level lifecycle mismatch, probe limits and official lifecycle docs agree.
- Phase outcome: MEDIUM — this is planning research, not an execution report; no tests or builds were run.

**Research date:** 2026-12-06
**Valid until:** 2027-01-05 (stable C/build and Libretro lifecycle guidance; refresh if adapter/API changes)
