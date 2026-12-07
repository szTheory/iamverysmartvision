# Phase 55: Launch a Project-Owned Demo Without Content - Context

**Gathered:** 2026-12-06
**Status:** Ready for planning

<domain>
## Phase Boundary

Let the existing build-only libretro module start a synthetic Lamp Tone demo when a frontend launches it without content. The normal IVSC content path remains content-driven. This phase changes neither the core, installed package, release assets, software version, claims, nor compatibility evidence.

</domain>

<decisions>
## Implementation Decisions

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

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `host/libretro/ivs_libretro.c` owns the adapter, its content loader, frame delivery, lifecycle, and input/audio setup.
- `tests/ivs_libretro_probe.c` dynamically loads the module and supplies frontend callbacks; `tests/ivs_libretro_refusals.c` source-includes the adapter and interposes `stat`/`fopen`/read calls.
- The `FX-boot-stub-2` and `FX-demo-lamp-tone-1` manifests allow project, CI, and release use of their authored sources; generated images stay in the build tree.
- `docs/video/demo-lamp-tone-1-derivation.md` carries the expected Lamp Tone frame and pixel values.

### Established Patterns
- `tools/check/runner-process-tap.sh` applies bounded process execution and same-judge negative controls to the dynamically loaded frontend probe.
- `data/expected/libretro-info.ids`, `data/expected/tests/runner-process.ids`, and `data/expected/important-gates.ids` pin metadata and non-vacuous test coverage.
- The module's current unload path destroys its machine; a direct reload is not presently demonstrated. The Libretro lifecycle guide says unloading must allow another load, so the plan must test the direct sequence and preserve ordinary-content behavior.

### Integration Points
- Adapter load branch and generated module inputs: `host/libretro/ivs_libretro.c` and `host/CMakeLists.txt`.
- Dynamic fake frontend, source-level file-access instrumentation, test runner and inventories: `tests/ivs_libretro_probe.c`, `tests/ivs_libretro_refusals.c`, `tests/runner-process-tap.sh`, and the `data/expected/` registries.
- Metadata and consumer documentation: `host/libretro/ivs_retro_libretro.info`, `data/expected/libretro-info.ids`, and `docs/libretro.md`.

</code_context>

<specifics>
## Specific Ideas

Use the already-derived Lamp Tone callback samples, not a generic distinct-color check. Keep the boot stub explicitly identified as a project test stub, not Mattel EXEC firmware. Follow the normal libretro `retro_load_game(NULL)` route and test direct unload/reload.

</specifics>

<deferred>
## Deferred Ideas

No new ideas were added. A real RetroArch GUI smoke remains optional supplemental evidence under the frozen scope; BurgerTime repair, independent emulators, controller-profile changes, package work, and releases remain outside this phase.

</deferred>
