# Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module - Research

**Researched:** 2026-12-07  
**Domain:** C libretro adapter integration and callback-based gameplay evidence  
**Confidence:** HIGH for source behavior; MEDIUM for objective feasibility, not yet executed

## User Constraints

### Locked Decisions

DATA_1C7E4B9A_START
#### Runtime and test seam
- Exercise the actual dynamically loaded build-tree module through the existing fake frontend and ordinary file-backed content route; keep the module and generated `.info` build-only. **Reversibility:** reversible — test harness changes can be adjusted or removed without changing the module's public contract.
- Use only manifested project-authored Beacon Catch source/scenario and the synthetic boot stub if the merged content route requires it. Keep generated images and trial output in the build tree or task scratch. The stub is not EXEC firmware.

#### Schedule and callback oracle
- Derive a new frame-call schedule from the current module's sampling and one-frame `retro_run` semantics; do not replay the existing mid-frame IVSS input times. Reconfirm first-call alignment, callback block semantics, frame deadline, XRGB marker and score-tone PCM signature from current source and conversion rules before the first positive run. Candidate six calls and previously recorded tick boundaries remain candidates until that derivation is frozen. **Reversibility:** reversible — the schedule and predicates are test-only and can be revised before recurring coverage is committed.
- Judge frontend-offered input, callback delivery, pixel content and PCM content as separate observations. Require one common bounded judge to accept the positive objective and reject the suppressed-action, objective-progress-stall, video-omission/blanking and audio-omission/blanking controls in fresh module sessions.

#### Feasibility and scope
- Keep feasibility ahead of edits to recurring tests and production code. If a bounded positive and live controls cannot be derived and observed through public callbacks, write `56-NO-GO.md` with the missing witness and exact reopening evidence; do not add a RAM/debug API or weaken the objective.
- Treat XRGB and PCM as module callback output only. Make no accuracy, title-support, physical display/audio, hardware, GUI, package, release, version, tag or claim-tier assertion. No human UAT is part of this machine-judged phase.

#### Decided autonomously
- [Runtime and test seam] Q: "Which consumer path should exercise the module?" → Selected: "Reuse the current dynamically loaded fake frontend and ordinary content route" — this is bounded test code and does not alter the module contract.
- [Schedule and callback oracle] Q: "How should module input timing relate to the existing IVSS schedule?" → Selected: "Derive separate frame-call transitions from the merged module and guest source" — the schedule is a local test artifact and can be regenerated before its first positive run.
- [Schedule and callback oracle] Q: "What evidence can establish the guest objective without a memory view?" → Selected: "Predeclared callback pixels and converted PCM, judged separately from offered input and callback delivery" — the predicates remain test-only and can be corrected before recurring use.
- [Feasibility and scope] Q: "When may recurring tests or production code change?" → Selected: "Only after the test-only feasibility gate passes" — the phase scope makes this ordering explicit and no production change is needed to decide feasibility.
DATA_1C7E4B9A_END

### the agent's Discretion

No separate discretion area is recorded in the phase context. Recommendations below preserve its locked decisions.

### Deferred Ideas (OUT OF SCOPE)

DATA_72D3A604_START
BurgerTime visual work, independent-emulator comparison, commercial-title support, controller usability, production debug/memory surfaces, package/install work, new CI lanes, release/version/tag changes, hardware qualification, and claim-ledger changes remain outside Phase 56 under the frozen v0.17 scope.
DATA_72D3A604_END

## Phase Requirements

DATA_48B6D21F_START
**PLAY-04:** A fresh module session loads the generated Beacon Catch cartridge through the public ordinary-content route. Under fixed frame and process bounds, the same judge accepts the frozen schedule's movement and catch/score pixels and separately accepts the predeclared score-tone PCM signature. The evidence records offered input, callback delivery, video pixels, and PCM separately. In fresh bounded sessions, the same judge rejects the suppressed-action control at the score objective while callbacks and pre-action movement remain live, and rejects a scratch-only beacon-lane stall at the earlier XRGB movement marker while `retro_run` and callbacks remain live. The same judge rejects independent video and audio observation omissions or blanking at their respective content predicates while the other objective output remains live. Phase 55's exact-null Lamp Tone launch, no-file-access proof, ordinary-content lifecycle, and refusal checks continue to pass. The module and `.info` stay build-only and outside installation and release assets.
DATA_48B6D21F_END

## Summary

Use the existing fake frontend to drive the actual dynamically loaded module through its ordinary file-backed content path. The module samples logical input at the start of `retro_run`, advances one frame, converts video to XRGB and PSG levels through the reference PCM converter, then reports both through frontend callbacks. [VERIFIED: `host/libretro/ivs_libretro.c:735-800`; `host/libretro/ivs_libretro.c:438-527`]

Before any positive run, freeze a new frame-call schedule, objective pixels after adapter conversion, PCM signature after conversion, tolerances, and fixed frame/process bounds. Only then run a disposable test-only feasibility gate with the positive and fresh-session controls. Add recurring test coverage only after that gate passes; make no production-module edits for feasibility. [VERIFIED: `56-CONTEXT.md:20-26`; `ROADMAP.md:57-62`]

**Primary recommendation:** derive the schedule from `retro_run` and the guest source, and derive both callback predicates from their existing converter implementations. Reuse the existing CMake `runner-process` route and watchdog for the future recurring case; keep pre-gate probe code, generated images, and trial output disposable. [VERIFIED: `tests/CMakeLists.txt:758-800`; `tests/ivs_libretro_probe.c:1399-1432`]

## Source Observations

- **Input/frame cadence:** each loaded `retro_run` reads current module time, samples frontend input, and submits a stop-on-frame request targeting one nominal frame later; it then delivers the outputs from that run. Input changes are queued at the current machine tick. [VERIFIED: `host/libretro/ivs_libretro.c:388-436`; `host/libretro/ivs_libretro.c:735-800`]
- **Ordinary content route:** the module requires a non-null content path and a frontend system directory. It reads the cartridge from the path, reads `exec.bin` from that directory, and substitutes an absent `grom.bin` with an in-memory zero image. Other GROM read failures are refusals. [VERIFIED: `host/libretro/ivs_libretro.c:997-1142`]
- **Video callback representation:** the adapter removes the frame header, maps each indexed pixel through its shared palette, packs RGB bytes into a 32-bit XRGB word, and calls the frontend with the frame dimensions and byte pitch. [VERIFIED: `host/libretro/ivs_libretro.c:438-480`]
- **Audio callback representation:** the adapter feeds PSG level samples into `ivs_refpcm_feed`. If the frontend provides the batch callback, it duplicates each converted mono value into left/right interleaved samples, calls the batch callback once with the produced frame count, and treats a short return as failure. A run that converts no output invokes no audio callback. [VERIFIED: `host/libretro/ivs_libretro.c:483-527`]
- **No memory observation:** the public memory-data entry point returns null and the memory-size entry point returns zero for every region. The guest objective therefore needs separate visual and audio callback predicates; callback counts alone only establish delivery. [VERIFIED: `host/libretro/ivs_libretro.c:1175-1193`; `56-CONTEXT.md:44-47`]
- **Probe/harness seam:** `ivs_libretro_probe` uses `dlopen`, resolves the module’s entry points, registers frontend callbacks, and can load ordinary content. Its generic audio callbacks currently count frames without retaining sample values; the existing bounded demo judge checks Lamp Tone pixels and input transition, not Beacon Catch semantics. [VERIFIED: `tests/ivs_libretro_probe.c:242-254`; `tests/ivs_libretro_probe.c:1287-1321`; `tests/ivs_libretro_probe.c:1591-1641`; `tests/ivs_libretro_probe.c:1830-1889`]
- **Test registration:** CMake registers `runner-process` as the CTest owner of the dynamic probe cases; the probe target links the dynamic-loader library and does not link the machine core. This gives the phase an existing harness boundary without a new CTest suite. [VERIFIED: `tests/CMakeLists.txt:758-800`]
- **Guest objective source:** the scenario describes a one-frame guest service, lane selection, a fresh action press that scores only when the catcher and beacon lanes match, and source-derived video/PSG assertions. The assembly implements that logic and writes the score marker and PSG amplitude from the guest. [VERIFIED: `data/scenarios/beacon-catch-objective.ivss:1-17`; `data/scenarios/beacon-catch-objective.ivss:108-120`; `fixtures/FX-beacon-catch-1/beacon-catch.asm:54-123`]

The existing IVSS is a core-runner scenario with tick-based inputs; those transitions are not the module’s frame-polled schedule:

DATA_91B70CF2_START
input at_tick=100000 c0=KEY_3 c1=0x0
input at_tick=160000 c0=0x0 c1=0x0
input at_tick=220000 c0=KEY_9 c1=0x0
input at_tick=280000 c0=0x0 c1=0x0
DATA_91B70CF2_END

The score objective uses source-derived pixel and PSG evidence, but the module exposes converted callbacks. The schedule, target callback frame, XRGB palette value, PCM sample window/signature, callback-block expectation, tolerances, and maximum frame count remain to be derived and frozen before the first positive module run. The candidate tick boundaries and call cap in planning records are not accepted values. [VERIFIED: `data/scenarios/beacon-catch-objective.ivss:108-120`; `56-CONTEXT.md:20-22`]

## Implementation Patterns

1. **Retarget the ordinary path.** Load the generated Beacon Catch `.ivsc` by its file path and place the project’s synthetic boot stub in the frontend-provided system directory only if the merged module path needs it. Leave GROM absent if the existing in-memory substitute suffices. Keep generated images and scratch systems in the build tree or task scratch. [VERIFIED: `host/libretro/ivs_libretro.c:1033-1135`; `56-CONTEXT.md:49-51`]
2. **Freeze before running.** From the exact module, profile, IVSS derivation, and guest source, derive the module-call-to-input table, first-call/frame alignment, objective deadline, movement and catch/score pixel predicates after XRGB conversion, PCM signature after the existing converter, tolerances, and bounds. Preserve the IVSS unchanged. No positive run may precede this frozen contract. [VERIFIED: `56-CONTEXT.md:20-25`; `ROADMAP.md:59-61`]
3. **Use one judge across fresh sessions.** Keep offered input, callback delivery, pixel content, and PCM content as separate observations. Accept only the positive objective; reject live suppressed-action, scratch-only beacon-lane-stall, video omission/blanking, and audio omission/blanking controls for their named predicate. The beacon stall must fail the earlier XRGB movement marker, retain live callbacks and remain distinct from suppressed action, which preserves movement and fails only at score. Preserve the other output lane where required. [VERIFIED: `56-CONTEXT.md:20-25`; `ROADMAP.md:59-61`]
4. **Gate recurring edits.** Run the disposable feasibility probe before editing `tests/ivs_libretro_probe.c`, the recurring `runner-process` shell/inventory path, or `host/libretro/ivs_libretro.c`. On failure, record `56-NO-GO.md` with missing witness and reopening evidence and stop the phase. On success, place the recurring case under the existing `runner-process` CTest, without adding a new suite by default. [VERIFIED: `56-CONTEXT.md:24-26`; `tests/CMakeLists.txt:758-800`]

### Data flow

```mermaid
flowchart LR
  F[Fake frontend: content path and system directory] --> L[Module ordinary loader]
  L -->|cartridge + EXEC; missing GROM substituted in memory| M[Loaded guest machine]
  I[Frame-call input table] --> S[retro_run samples current input]
  S --> M
  M -->|indexed video + PSG levels| C[Adapter conversion]
  C -->|XRGB frame callback| V[Pixel predicate]
  C -->|converted stereo PCM callback| A[PCM predicate]
  V --> J[One bounded judge]
  A --> J
  I --> J
  J -->|positive and controls| R[Feasibility verdict]
```

### Recommended project structure

Keep the future recurring case with `tests/ivs_libretro_probe.c`, invoke it from `tests/runner-process-tap.sh`, and register its case/control IDs in the existing runner-process inventory. Keep the feasibility-only driver and all generated content/captures under a task scratch directory or build tree; do not add a CTest suite or CI lane by default. [VERIFIED: `tests/CMakeLists.txt:758-800`; `56-CONTEXT.md:39-51`]

## Pitfalls

- **Replaying IVSS tick transitions:** `retro_run` samples at a frame-call boundary. Convert the guest’s expected action timing into discrete calls; do not copy the core scenario’s mid-frame timestamps. [VERIFIED: `host/libretro/ivs_libretro.c:735-800`; `data/scenarios/beacon-catch-objective.ivss:64-77`]
- **Treating input/callback counts as gameplay:** the module has no RAM view, and the existing probe’s input mode establishes only that offered bits reach an input row. Require guest-specific movement/catch pixels and score-tone PCM. [VERIFIED: `host/libretro/ivs_libretro.c:1175-1193`; `56-CONTEXT.md:39-47`]
- **Comparing the wrong representation:** scenario pixel values are indexed colors, while the frontend receives palette-converted XRGB. The scenario’s PSG levels are converted and duplicated into stereo PCM; derive expectations from the adapter path rather than comparing raw scenario values to callback bytes. [VERIFIED: `host/libretro/ivs_libretro.c:438-527`; `data/scenarios/beacon-catch-objective.ivss:108-120`]
- **Assuming fixed callback blocks:** a frame call may produce no audio callback when the converter emits no samples, and output is delivered as a batch when that callback is installed. Freeze sample-window/block expectations from source semantics before choosing the frame cap. [VERIFIED: `host/libretro/ivs_libretro.c:492-520`]
- **Using the demo test as the objective oracle:** Phase 55’s bounded judge observes Lamp Tone’s pixels and input transition; it does not prove Beacon Catch movement, catch, or score tone. Add that semantic judge only after feasibility succeeds. [VERIFIED: `tests/ivs_libretro_probe.c:1287-1321`; `tests/ivs_libretro_probe.c:1830-1889`]
- **Adding a production observation API:** memory callbacks intentionally expose no region. A RAM/debug API or weakened oracle would change the boundary instead of proving the existing public seam. [VERIFIED: `host/libretro/ivs_libretro.c:1175-1193`; `56-CONTEXT.md:24-26`]

## Validation Architecture

### Test framework

| Property | Value |
|----------|-------|
| Framework | Existing CMake + CTest registration; no new framework or dependency |
| Config file | `tests/CMakeLists.txt` |
| Focused command | `ctest --test-dir build/<preset> -R '^runner-process$' --output-on-failure` (proposed; not run) |
| Fast local gate | `sh tools/gate.sh` and `dash tools/gate.sh` after the focused case (proposed; not run) |

CMake already registers one `runner-process` CTest that receives the built module and `ivs_libretro_probe` as target paths; the probe target uses the dynamic loader and remains separate from the module. Reuse that registration for the recurring case rather than adding another CTest suite. [VERIFIED: `tests/CMakeLists.txt:758-800`]

### PLAY-04 test map

| Requirement | Behavior | Test type | Planned command / file |
|-------------|----------|-----------|------------------------|
| PLAY-04 | Through a fresh dynamically loaded session and ordinary content load, accept the frozen movement/catch/score pixel and converted PCM predicates, then reject all frozen live controls with separate named findings. | Integration, positive plus negative controls | Scratch feasibility driver first; after feasibility passes, `runner-process` via `tests/runner-process-tap.sh` and the existing `ivs_libretro_probe` target. |
| Phase 55 preservation | Existing exact-null, no-file-access, ordinary-content lifecycle and refusal checks remain covered. | Integration regression | Existing `runner-process` CTest. |

The probe currently supplies the dynamic module callbacks and ordinary content entry path, while its audio callbacks only count frames and its demo judge only checks Lamp Tone output. Add Beacon Catch PCM capture and its objective-specific judge only after the scratch gate succeeds. [VERIFIED: `tests/ivs_libretro_probe.c:242-254`; `tests/ivs_libretro_probe.c:1287-1321`; `56-CONTEXT.md:39-51`]

### Test-first and fail-first order

1. Freeze the frame-call schedule, objective-specific converted XRGB and PCM expectations, tolerances, and frame/process bounds before the first positive run. The current tick-based IVSS events are not the module schedule. [VERIFIED: `56-CONTEXT.md:20-22`; `56-CONTEXT.md:55-58`]
2. Use a disposable test-only driver for feasibility. Keep the positive and suppressed-action, beacon-lane-stall, video-omission/blanking, and audio-omission/blanking sessions fresh and under the same judge. Require the beacon-lane stall to fail the earlier movement predicate with callbacks live; require each output omission to fail its named content predicate while the other output lane stays live. [VERIFIED: `56-CONTEXT.md:20-25`]
3. If the feasibility gate passes, add the recurring test-first case to the existing `runner-process` path; retain live stand-ins so each predicate demonstrates it can fail before relying on the positive. Do not edit production code to establish feasibility. If the gate fails, record `56-NO-GO.md` and stop. [VERIFIED: `56-CONTEXT.md:24-26`; `tests/CMakeLists.txt:758-800`]

Keep the existing process watchdog and its self-control for bounded executions. The research pass did not run the focused CTest, either shell gate, a build, or an emulator. [VERIFIED: `56-CONTEXT.md:55-58`]

### Wave 0 gaps

- A disposable feasibility driver and frozen callback oracle are not part of this research artifact; derive and exercise them only after the phase starts from the approved base.
- No new framework installation is indicated.
- No recurring Beacon Catch module case should be registered until the feasibility gate passes.

No new CI lane is warranted by default. Promote the case only after measuring it and the full `runner-process` cost in matched conditions, without weakening the objective predicate, liveness checks, or controls. [VERIFIED: `56-CONTEXT.md:62-65`; `ROADMAP.md:80-87`]

## Assumptions Log

| # | Claim | Risk if wrong |
|---|-------|---------------|
| A1 | A disposable probe can drive the existing public module and record enough per-call observations to run the feasibility judge without production changes. [ASSUMED] | If the seam is insufficient, stop and write the no-go; do not add a debug API or commit recurring coverage. |

## Execution-Time Questions Assigned to the Feasibility Gate

These values are intentionally not claimed as known at planning time. The planning decision is complete: Plan 56-01 must resolve them from the current source and public callback semantics before any positive execution, and must record a no-go before implementation if any cannot be resolved or distinguished. The three uncertainties are therefore executable gate checks, not unanswered planning choices.

| Question | Planned resolution | Stop condition |
|----------|-------------------|----------------|
| Which `retro_run` call first samples input at the intended guest service point after ordinary load/reset? | Derive the call-to-guest-service alignment from the actual load/reset path, frame semantics, boot-stub contract and guest source; freeze the input table in `56-ORACLE.md`. | If the alignment cannot be derived before a positive run, record no-go and the missing source evidence. |
| Which exact converted XRGB pixel(s) and PCM window distinguish score, and what callback block/carry behavior applies? | Derive expected words, sample window, tolerance and last allowed call from the shared palette, PCM converter and authored guest timing; do not use captures to define expectations. | If the callback representation cannot be predicted before a positive run, record no-go with the missing conversion rule or observable. |
| Can one bounded judge reject every required control while callbacks remain live and the other output lane remains valid? | Use the frozen predicate matrix for suppressed action, the source-mutated beacon-lane stall, video blanking and audio blanking in fresh sessions. | Any control that cannot fail its named predicate for the expected reason is a no-go; do not weaken the oracle. |

## Control amendment (2026-12-07): Observable objective-progress falsifier

The earlier `progress_step` mutation freezes only `$02F1` (`V_PROGRESS`). That
counter does not drive the guest's beacon movement, score, pixels, or sound, and
the dynamic module exposes no RAM view, so this control has no public callback
failure predicate. Use the already-authored `beacon-frozen` variant instead:
replace the unique `MVII #1, R2` below `beacon_to_bottom:` with `CLRR R2` in a
scratch copy. It leaves input, guest frame execution, and callback delivery
live while the source-derived earlier beacon movement marker is missing. The
suppressed-action, video-blanking, and audio-blanking controls remain separate
and unchanged. [VERIFIED: `fixtures/FX-beacon-catch-1/beacon-catch.asm:145-147`;
`tests/runner-process-tap.sh:900-901`;
`host/libretro/ivs_libretro.c:1175-1193`]

## Sources

- Phase constraints and decisions: `.planning/phases/56-prove-beacon-catch-through-the-dynamically-loaded-module/56-CONTEXT.md`.
- Phase success criteria: `.planning/ROADMAP.md` Phase 56 section.
- Public adapter: `host/libretro/ivs_libretro.c`.
- Dynamic fake frontend: `tests/ivs_libretro_probe.c`.
- Existing CTest route: `tests/CMakeLists.txt`.
- Guest scenario and source: `data/scenarios/beacon-catch-objective.ivss`, `fixtures/FX-beacon-catch-1/beacon-catch.asm`.

**Research date:** 2026-12-07  
**Validation status:** source inspection only; no build, test, emulator run, or generated content was used.
