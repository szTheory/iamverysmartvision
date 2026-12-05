# Phase 53: Prove a Permitted MAME 0.289 Route - Research

**Researched:** 2026-12-05
**Domain:** Exact-source emulator feasibility, software notices, and guest-observable verification
**Confidence:** MEDIUM

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- Carry forward v0.14.0 D-106 and the frozen milestone context and guardrails without amendment. Phase 54 remains conditional on every Phase 53 go condition and both controls passing.
- Resolve the official `mame0289` tag, full tag object and peeled commit, then review the exact executable's source, notices, bundled code, system libraries, dependencies, and available host tools before checkout or build. Stop before checkout/build if any applicable term or dependency is unclear or restricted.
- Use only the project-authored boot stub, Beacon Catch source, and committed IVSS schedule. Keep any source, build, conversion, configuration, logs, and raw outputs inside one task-owned temporary directory. Do not install globally, change system packages, patch MAME, add dependencies, use owner-held or third-party media, or try another candidate.
- Preserve guest input samples `$DE`, `$FF`, `$DB`, `$FF` at ticks 119472, 179208, 238944, and 298680; progress 0/2/3/5/8 at ticks 40000/150000/200000/340000/520000; named semantic checkpoints; a 10-second scenario limit; and a 60-second outer watchdog.
- If runtime is permitted, use one live positive route and the same judge for a frozen-progress control and a live `KEY_9`-suppressed control. If an earlier blocker prevents runtime, mark both controls not run with that blocker.
- Keep the conclusion specific to this source pin and authored fixture. Retain only allowed scalar provenance and observations, stop task-owned processes, remove the temporary directory, and verify cleanup.

### the agent's Discretion
The exact read-only source inspection, already-installed tooling checks, and scratch-only probe implementation are at the agent's discretion within the frozen scope. Any uncertainty at a listed stop boundary is a refusal to proceed, not permission to infer or substitute.

### Deferred Ideas (OUT OF SCOPE)
Phase 54 comparison is deferred unless Phase 53 is a verified go. VIS-02, VIS-03, controller work, title investigation, core repairs, other emulator candidates, recurring CI, public claims, packaging, and releases remain outside this phase under their existing gates.
</user_constraints>

Source: [53-CONTEXT.md](53-CONTEXT.md#L14-L57), copied verbatim from `## Implementation Decisions`, `## the agent's Discretion`, and `## Deferred Ideas`.

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| ORACLE-05 | Establish whether the exact, source-pinned MAME 0.289 candidate can run the existing project-authored Beacon Catch fixture with its committed logical-input schedule, guest-sampled inputs, live guest progress and named semantic observations. Resolve the exact source identity and review applicable source, file-notice and dependency terms before checkout or build. Use only the project-authored boot stub, Beacon Catch source and committed IVSS schedule; keep candidate source, build, conversion and raw output in one task-owned temporary directory. A go requires a bounded repeatable route, `V_PROGRESS=8` and a single judge that accepts the positive run while rejecting a live frozen-progress stand-in and a live `KEY_9`-suppressed stand-in. A candidate-specific no-go is an acceptable exit when it records the first supported blocker and exact reopening condition. No result generalizes to another MAME revision or emulator. | Fresh official tag/object/commit verification, exact-tag license and target-source inspection, build-closure stop finding, installed-tool inventory, and a bounded guest-observation/control plan. Current evidence supports a pre-runtime stop until the selected executable's complete source, notices, dependency terms, and SDL path are closed. |

**Exit evidence:** Exact source pin and preflight disposition; observed guest input bytes and sample ticks; semantic progress/checkpoint observations; bounded run and control outcomes or a clearly evidenced earlier refusal; task-owned process and temporary-tree cleanup. No compatibility claim, hardware qualification or title result follows from this requirement. [VERIFIED: REQUIREMENTS.md](../../v0.14.0-REQUIREMENTS.md#L26-L30)
</phase_requirements>

## Summary

The active `STATE.md` independently says Phase 53 has not started and no MAME source checkout, build, runtime, or independent MAME evidence exists. No checkout, build, install, or MAME runtime was performed during this research. [VERIFIED: STATE.md](../../../STATE.md#L27), [VERIFIED: this research session]

**Research disposition: stop before MAME checkout/build.** The official `mame0289` ref was freshly re-resolved to annotated tag object `d0b7160e54874fa58f553614db373d73100d5ecb`, peeling to commit `f34f02505e32c1993c6a782b6814232cbfc74e36`; GitHub reports the annotated tag signature as verified. This proves the frozen candidate identity, not permission to use or redistribute its resulting executable. [VERIFIED: official GitHub ref and tag API](https://api.github.com/repos/mamedev/mame/git/ref/tags/mame0289) ([tag object](https://api.github.com/repos/mamedev/mame/git/tags/d0b7160e54874fa58f553614db373d73100d5ecb))

The exact-tag `COPYING` describes MAME as a whole as GPL and says individual files may have less restrictive header notices. The selected Intellivision driver, cartridge/controller path, and inspected direct support files declare BSD-3-Clause. However, no configuration-specific source/object list or linked-library manifest was produced. Official build docs describe subset-source discovery, conditional optional modules, and switches choosing system or bundled libraries. The installed SDL entry is `sdl2-compat`; its precise relation and terms for the MAME macOS build have not been reviewed. These gaps leave the full executable notice and dependency closure unresolved, so the phase's frozen stop rule applies before source checkout or build. [VERIFIED: exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18), [VERIFIED: selected target source](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L1-L3), [CITED: MAME 0.289 build options](https://docs.mamedev.org/initialsetup/compilingmame.html#useful-options)

Source inspection does establish a plausible authored-only path for a later permitted attempt: the project's stub is an 8192-byte test substitute; MAME's Intellivision target declares an `exec.bin` region of size `0x2000`; and the exact-tag loader continues after warnings. MAME's raw `.bin` fallback assumes one `0x2000` chunk at `0x5000` and interleaves each low/high byte into its internal representation. None of this proves the stub boots or that the project's `.ivsc` image maps correctly. Those are secondary runtime gates after rights/dependency closure. The current controls are therefore **not run**, with the dependency-closure blocker recorded as their reason. [VERIFIED: boot-stub manifest](../../../../fixtures/FX-boot-stub-2/manifest.json#L64), [VERIFIED: MAME Intellivision driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L549-L552), [VERIFIED: MAME cart loader](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp#L286-L315), [VERIFIED: MAME ROM-load result handling](https://github.com/mamedev/mame/blob/mame0289/src/emu/romload.cpp#L661-L679)

**Primary recommendation:** Plan a bounded preflight disposition first. Keep the candidate-specific no-go at the unresolved full build/link closure unless that exact closure, all applicable notices/terms, and the installed SDL path can be established from the pinned source and authoritative records without checking out or building MAME. If it closes, use only an ephemeral MAME 0.289 Lua harness and the existing authored fixture/schedule, with the same judge and both live controls. [VERIFIED: frozen stop and controls](53-CONTEXT.md#L18-L22), [VERIFIED: v0.14.0 guardrails](../../../ops/GUARDRAILS-v0.14.md#L20-L25)

## Exact-tag Rights and Dependency Preflight

| Evidence inspected | Exact finding | Scope and limit |
|--------------------|---------------|-----------------|
| MAME `mame0289/COPYING` | The file says: “MAME as a whole is made available under the terms of the GNU General Public License.” It states that individual source files can carry less restrictive header notices and includes third-party license text for components such as Asio, SoftFloat, and FLAC. [VERIFIED: exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18), [VERIFIED: third-party notices](https://github.com/mamedev/mame/blob/mame0289/COPYING#L58-L95) | This establishes top-level distribution terms and that component notices exist. It does not identify every component actually linked into the selected build. |
| Intellivision driver | Header is exactly `// license:BSD-3-Clause`. [VERIFIED: `intv.cpp` header](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L1-L1) | Applies to this source file, not the executable as a whole. |
| Cartridge/controller path | Headers are exactly `// license:BSD-3-Clause` in `src/devices/bus/intv/slot.cpp` and `src/devices/bus/intv_ctrl/handctrl.cpp`. [VERIFIED: `slot.cpp` header](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp#L1-L1), [VERIFIED: `handctrl.cpp` header](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp#L1-L1) | Covers selected image/controller files only. |
| Other inspected exact-tag source samples | Headers are exactly `// license:BSD-3-Clause` in `cp1610.cpp`, `stic.cpp`, `ay8910.cpp`, `ecs.cpp`, `voice.cpp`, `ctrl.cpp`, and generic `slot.cpp`. [VERIFIED: CP1610](https://github.com/mamedev/mame/blob/mame0289/src/devices/cpu/cp1610/cp1610.cpp#L1-L1), [STIC](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/stic.cpp#L1-L1), [AY8910](https://github.com/mamedev/mame/blob/mame0289/src/devices/sound/ay8910.cpp#L1-L1), [ECS](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/ecs.cpp#L1-L1), [voice](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/voice.cpp#L1-L1), [controller interface](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/ctrl.cpp#L1-L1), [generic slot](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/generic/slot.cpp#L1-L1) | These inspected files are not presented as the generated target object list or complete source closure; inclusion in the exact executable remains unverified. |
| Build/dependency choices | Official MAME 0.289 docs describe `SOURCES` subset builds, dependency discovery that may need manually listed extra files, optional modules, SDL paths, and `USE_SYSTEM_LIB_*` choices between system and source-bundled libraries. [CITED: subset build](https://docs.mamedev.org/initialsetup/compilingmame.html#including-subsets-of-supported-systems), [CITED: options and system libraries](https://docs.mamedev.org/initialsetup/compilingmame.html#useful-options) | No exact configuration/object/link manifest exists in this research. The package's own terms and the actual SDL/framework path remain part of the unresolved closure. |

**Current blocker and reversal evidence:** The full configuration-specific executable closure remains unclear; this is the first applicable stop, so no source checkout/build or runtime is permitted. Reopen only when a complete exact-tag source/object and link-dependency inventory, every applicable bundled/system component license and notice, the SDL package/path terms, and the available host-tool/resource plan are reviewed and recorded without using checkout/build as a discovery step. [VERIFIED: GUARDRAILS-v0.14.md](../../../ops/GUARDRAILS-v0.14.md#L20-L25), [VERIFIED: milestone context](../../v0.14.0-CONTEXT.md#L85-L92)

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|--------------|----------------|-----------|
| Exact MAME source, build, and terms preflight | Host tooling / source policy | — | The decision is about a pinned native executable and its complete linked/source closure; rights and dependency terms gate acquisition/build. [VERIFIED: phase contract](53-CONTEXT.md#L18-L19) |
| Logical input timing | MAME host-side Lua harness | Emulated input ports | MAME Lua can set/clear emulated input fields; the hand-controller device maps keypad 3 and 9 into controller values. A scheduled field change still must be observed in guest memory. [CITED: Lua input fields](https://docs.mamedev.org/luascript/ref-input.html#io-port-field), [VERIFIED: exact-tag hand controller](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp#L19-L36) |
| Progress and semantic state | Emulated guest memory, sampled by Lua | One phase-local judge | Lua exposes address-space reads, while the committed objective defines the expected guest bytes, progress values, and semantic checkpoints. [CITED: Lua memory access](https://docs.mamedev.org/luascript/ref-mem.html#address-space), [VERIFIED: committed IVSS](../../../../data/scenarios/beacon-catch-objective.ivss#L78-L145) |
| Raw video/audio observations | MAME emulated screen/sound APIs | Host presentation telemetry | MAME 0.289 Lua can read emulated screen pixels and receive sound samples; these values must remain distinct from guest progress and host window state. Do not interpret channel agreement as correctness. [CITED: screen pixel access](https://docs.mamedev.org/luascript/ref-devices.html#screen-device), [CITED: sound callback](https://docs.mamedev.org/luascript/ref-common.html#emulator-interface), [VERIFIED: project observation rule](../../../ops/GUARDRAILS-v0.14.md#L7-L9) |
| Scenario acceptance and negative controls | Phase-local single judge | Temporary candidate output | The same judge must accept a positive run and reject frozen-progress and `KEY_9`-suppressed live runs; if preflight stops first, both are marked not run. [VERIFIED: frozen contract](53-CONTEXT.md#L20-L22) |

## Project Constraints (from AGENTS.md)

- Keep deterministic machine behavior separate from host filesystem, wall clock, controller discovery, presentation, audio devices, and storage policy; specify state ownership, timing, bounds, outputs, lifecycle, and refusal effects. [VERIFIED: AGENTS.md:74-77]
- Keep guest progress, logical input, raw video, raw audio, and host presentation as separate observations; a repeated digest establishes repeatability only. [VERIFIED: AGENTS.md:78-81]
- Keep the dependency tree small; any dependency must serve a concrete capability with justified maintenance cost. [VERIFIED: AGENTS.md:82-83]
- Treat binaries and EXEC/GROM images as rights-bearing; do not commit or redistribute without documented permission; record provenance, recipe, hashes, license, notices, and allowed use. A hash is identity evidence, not rights evidence. [VERIFIED: AGENTS.md:84-87]
- Distinguish source observations, executed results, inference, recommendation, and unknowns. Code presence or prior reports are not fresh test results. [VERIFIED: AGENTS.md:88-90]
- Use throwaway verification outside CI unless a distinct recurring failure justifies CI, and provide live negative controls for checks that could pass vacuously. Clean task-owned temporary files and processes before handoff. [VERIFIED: AGENTS.md:14-24,31-35]
- Phase-specific guardrails additionally forbid unapproved media, global/system installs, MAME patches, persistent gates/claims/dependencies, and any retry or hosted build after a local resource cap. [VERIFIED: GUARDRAILS-v0.14.md:39-43,76-88,120-131]

## Standard Stack

### Core

| Component | Version / pin | Purpose | Why this is the standard |
|-----------|---------------|---------|--------------------------|
| MAME source candidate | `mame0289`; tag object `d0b7160e54874fa58f553614db373d73100d5ecb`; commit `f34f02505e32c1993c6a782b6814232cbfc74e36` | The only emulator candidate authorized for this phase. Do not acquire/build while closure is open. [VERIFIED: official tag ref/API](https://api.github.com/repos/mamedev/mame/git/ref/tags/mame0289) | This pin is locked by CONTEXT; alternatives are out of scope. Its tag-object verification is valid, but source identity is not a rights grant. [VERIFIED: phase contract](53-CONTEXT.md#L18-L19) |
| MAME Intellivision target | Exact tag above; machine `intv` | CP1610/STIC/controller/cartridge emulation route. The driver uses CP1610 at `XTAL(3'579'545)/4`, configures STIC, two hand-controller ports, AY8914, and a cartridge slot. [VERIFIED: exact-tag driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L442-L480) | This is the selected exact-tag driver in the frozen route, not a generic recommended target. |
| MAME Lua scripting API | MAME 0.289 bundled API | Drive emulated input fields at scheduled emulated times and inspect guest memory; sample raw screen/audio only as separate channels. [CITED: Lua interface](https://docs.mamedev.org/luascript/index.html), [CITED: Lua 0.289 API](https://docs.mamedev.org/luascript/ref-common.html) | It avoids a new project dependency and supports an ephemeral observer, but the Lua API is explicitly not declared stable; pin the docs and runtime to 0.289. [CITED: API stability note](https://docs.mamedev.org/luascript/index.html#introduction) |

### Supporting tools and libraries

| Component | Observed version | Purpose / status |
|-----------|------------------|------------------|
| Apple clang / Xcode | Apple clang 21.0.0; Xcode 26.6 build 17F113 | Installed compiler and Apple SDK. Official MAME 0.289 docs require C++20 and support Clang 13 or later; these version strings meet the documented version floor, but do not prove the target builds. [VERIFIED: host probe 2026-12-05], [CITED: build requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#all-platforms) |
| macOS | 26.6.2, build 25G83 | Installed OS; official macOS instructions specify 14.5 or later. [VERIFIED: host probe 2026-12-05], [CITED: MAME macOS requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) |
| GNU Make / Python 3 | GNU Make 3.81; Python 3.15.2 | Installed build tools; MAME docs require Python 3. [VERIFIED: host probe 2026-12-05], [CITED: MAME macOS requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) |
| SDL discovery | `pkg-config sdl2` reports 2.32.70; Homebrew lists `sdl2-compat 2.32.70` | An SDL-compatible system entry is available. The exact package terms and whether this package is acceptable for the selected MAME macOS build remain unreviewed, so it is not cleared as a dependency. [VERIFIED: host probe 2026-12-05], [CITED: MAME macOS SDL requirement](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) |
| MAME candidate executable | Not found via `command -v mame` or `command -v mame0289` | No existing installed candidate can be used; do not substitute another binary/candidate. [VERIFIED: host probe 2026-12-05] |

### Alternatives considered

| Instead of | Could use | Tradeoff |
|------------|-----------|----------|
| Full MAME build | The same exact candidate built with `SOURCES=src/mame/mattel/intv.cpp`, a phase-local subtarget, and `REGENIE=1` after preflight clearance | Official docs support building a system subset, but the generated source and link closure still must be enumerated and reviewed; subset selection does not clear bundled or linked dependencies. Do not run before closure is resolved. [CITED: MAME subset-build docs](https://docs.mamedev.org/initialsetup/compilingmame.html#including-subsets-of-supported-systems) |

**Installation:** None. The frozen phase prohibits installing packages or changing system packages. The task uses already-installed tools only. [VERIFIED: 53-CONTEXT.md:19]

**Package Legitimacy Audit:** Not applicable: no package installation or project dependency is authorized. Do not add an install step. [VERIFIED: 53-CONTEXT.md:19, GUARDRAILS-v0.14.md:39-43]

## Architecture Patterns

### System architecture

```mermaid
flowchart LR
  A[Exact tag + notices + dependency review] -->|closed| B[Single task-owned temporary tree]
  A -->|unclear or restricted| X[Stop before checkout/build; record blocker]
  B --> C[Authored stub + Beacon Catch source + IVSS schedule]
  C --> D[Temporary MAME-compatible cartridge conversion, if required]
  D --> E[MAME 0.289 intv target]
  E --> F[Lua coroutine: emulated-time input + guest reads]
  F --> G[Scalar observations: guest, video, audio, host]
  G --> H[One judge]
  H --> I[Positive route accepted]
  H --> J[Frozen-progress control rejected]
  H --> K[KEY_9-suppressed control rejected]
  X --> L[Controls recorded not run]
  I --> M[Stop processes; delete temp tree; verify cleanup]
  J --> M
  K --> M
```

The candidate source, build, converted input, script, configuration, logs, and raw output belong in one task-owned temporary directory outside the repository. An unclear/restricted term or dependency stops before checkout/build; a later runtime blocker is recorded without extending the scope. [VERIFIED: 53-CONTEXT.md:18-22; GUARDRAILS-v0.14.md:20-43]

### Recommended temporary structure

```text
<one-task-owned-temp-dir>/
├── source/        # Only after the exact source/notice/dependency closure clears
├── build/         # Disposable MAME output; resource cap set before starting
├── fixture/       # Authored stub and Beacon Catch-derived files only
├── script/        # Version-pinned temporary Lua observer/driver
├── runs/          # Positive and two live-control scalar records
└── result/        # Only allowed scalar provenance and observations
```

This describes runtime layout only; the research itself did not create this directory or any candidate files. [VERIFIED: 53-CONTEXT.md:19,22]

### Pattern 1: Rights and dependency preflight is an execution gate

**What:** Reconfirm the official tag and object; read exact-tag `COPYING`, selected target/support notices, and every source/dependency/system-library term selected by the exact build configuration. Record what is reviewed and what remains unknown before any source checkout or build. [VERIFIED: 53-CONTEXT.md:18, GUARDRAILS-v0.14.md:20-25]

**When to use:** Before source acquisition/build, whenever license, use, notice, dependency, or host-tool closure might affect authorization. The current research is stopped at this gate. [VERIFIED: GUARDRAILS-v0.14.md:76-78]

**Exact source evidence:** The exact tag's `COPYING` says MAME as a whole is under GNU GPL, and that individual files may have less restrictive header licenses; the selected target sources reviewed here declare BSD-3-Clause. The exact-tag `COPYING` also contains notices for bundled components, so a driver-file header alone cannot clear a built executable. [VERIFIED: exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18), [VERIFIED: Intellivision driver header](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L1-L3), [VERIFIED: controller and slot headers](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp#L1-L3)

### Pattern 2: Drive and observe in emulated time

**What:** Use a temporary MAME 0.289 autoboot script. Schedule logical input from `emu.wait` in a coroutine using `emu.attotime.from_ticks`; use MAME's input field `set_value`/`clear_value` API; independently read the guest address space at the frozen sample/progress ticks. The current MAME target routes the right and left controller devices through AY8914 ports, and hand-controller keypad 3 and 9 are mapped input fields; runtime introspection should establish exact absolute port tags before scheduling. [CITED: attotime constructors](https://docs.mamedev.org/luascript/ref-core.html#attotime), [CITED: wait coroutine rule](https://docs.mamedev.org/luascript/ref-common.html#emulator-interface), [CITED: input field API](https://docs.mamedev.org/luascript/ref-input.html#io-port-field), [VERIFIED: exact-tag controller wiring](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L465-L473), [VERIFIED: keypad mapping](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp#L19-L36)

**Illustrative API shape (not executed):**

```lua
-- Run inside a coroutine under the pinned MAME 0.289 Lua API.
local wait_for_ticks = function(delta_ticks, clock_hz)
    return emu.wait(emu.attotime.from_ticks(delta_ticks, clock_hz))
end

wait_for_ticks(delta_ticks, clock_hz)
selected_field:set_value(1)
-- Read guest memory and record scalar observations here.
selected_field:clear_value()
```

The exact port tag, master clock input, event offsets, and guest memory space must be bound to the quoted project/MAME source values and verified at runtime. `emu.wait` from a non-coroutine callback raises an error; a wait may return false if the emulation ends or loads a saved state. [CITED: MAME Lua API](https://docs.mamedev.org/luascript/ref-common.html#emulator-interface), [VERIFIED: phase schedule](53-CONTEXT.md#L20-L21)

### Pattern 3: Keep the raw channels separate

Use the committed guest memory predicates for input/progress/semantic acceptance. If a Lua screen object can be identified, read scalar pixels at the already frozen coordinates and record the returned value format; do not interpret RGB values as palette indices without a justified mapping. If a sound callback is enabled, record its samples separately from guest PSG/register state. Treat the host window/presentation as its own observation. Missing channel data is `unavailable`, not a match. [CITED: screen pixel format](https://docs.mamedev.org/luascript/ref-devices.html#screen-device), [CITED: sound callback](https://docs.mamedev.org/luascript/ref-common.html#emulator-interface), [VERIFIED: guardrail](../../../ops/GUARDRAILS-v0.14.md#L7-L9)

### Anti-patterns to avoid

- Treating the verified tag, a BSD driver notice, a file hash, or a loader warning as a complete permission/notice decision. Each proves something narrower. [VERIFIED: exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18)
- Treating a scheduled host field change or visible window as proof that the guest sampled the expected byte or advanced. Read the guest's own memory and progress. [VERIFIED: GUARDRAILS-v0.14.md:108-125]
- Treating a raw `.ivsc` file as MAME `.bin` without format/address/byte-order evidence. [VERIFIED: project IVSS declares `.ivsc`](../../../../data/scenarios/beacon-catch-objective.ivss#L64-L77), [VERIFIED: exact-tag raw BIN fallback](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp#L286-L315)
- Saving or inspecting title/reference screenshots or unapproved ROM/EXEC/GROM data. The only permitted content is the authored test fixture and its committed schedule. [VERIFIED: 53-CONTEXT.md:19; GUARDRAILS-v0.14.md:39-43]

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---------|-------------|-------------|-----|
| CP1610/STIC/controller/cartridge emulation | A parallel custom emulator or project-core adapter | The exact pinned MAME 0.289 `intv` target, only after preflight closes | This phase is specifically testing that one external candidate and is not authorized to change the project core. [VERIFIED: 53-CONTEXT.md:18-22] |
| Scheduled input and guest-state observation | A host-clock loop or hand-written CPU simulation | Pinned MAME Lua emulated-time waits, input fields, and address-space reads | These official APIs operate on emulated time and guest state without adding a dependency. [CITED: MAME Lua API](https://docs.mamedev.org/luascript/index.html) |
| Fixture source/boot data | A real or third-party EXEC, GROM, commercial game image, or borrowed capture | Only the project-authored boot stub, Beacon Catch source, and committed IVSS schedule | These are the only permitted fixture inputs; the boot stub is expressly not the real EXEC. [VERIFIED: 53-CONTEXT.md:19; boot-stub manifest](../../../../fixtures/FX-boot-stub-2/manifest.json#L64) |
| Equivalence claim | A repeated hash or host-window check | One guest-based judge plus live positive and named negative controls | Repeatability is not accuracy; controls must fail for their named reasons while unrelated execution remains live. [VERIFIED: AGENTS.md:78-81; GUARDRAILS-v0.14.md:108-125] |

**Key insight:** MAME's official scripting API already supplies the timing, input, memory, screen, and sound seams needed for a small phase-local observer. The main risk is not implementing those APIs; it is clearing the exact executable closure before acquiring/building the candidate and proving the authored image's mapping in the guest. [CITED: MAME Lua 0.289 reference](https://docs.mamedev.org/luascript/index.html), [VERIFIED: preflight gap in this research]

## Common Pitfalls

### Pitfall 1: Confusing source identity with rights

**What goes wrong:** The verified tag or the selected driver's BSD header is treated as permission for a compiled binary.
**Why it happens:** `COPYING` is explicit that MAME overall is GPL and that file-level notices can differ.
**How to avoid:** Review exact target and transitive source plus every selected bundled/system dependency and notice before checkout/build; stop if any term is unclear.
**Warning signs:** No generated/config-specific object and link list; a dependency appears only in linker output; SDL mode/package remains unspecified. [VERIFIED: exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18), [CITED: build switches](https://docs.mamedev.org/initialsetup/compilingmame.html#libraryframework-locations)

### Pitfall 2: Reading an EXEC checksum warning as boot evidence

**What goes wrong:** The authored 8 KiB stub is presumed to be a compatible real EXEC because the loader continues.
**Why it happens:** The exact-tag `intv` ROM declaration expects a named `exec.bin` with size `0x2000` and known hashes; loader source continues after warnings but warns that the machine might not run correctly.
**How to avoid:** Name the artifact only as a temporary test substitute; then require guest progress and all frozen assertions in a live run. Never claim EXEC compatibility.
**Warning signs:** Only a successful ROM-load message, advancing clock, or open window is observed. [VERIFIED: ROM declaration](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L549-L552), [VERIFIED: loader warning behavior](https://github.com/mamedev/mame/blob/mame0289/src/emu/romload.cpp#L661-L679), [VERIFIED: stub notice](../../../../fixtures/FX-boot-stub-2/manifest.json#L64)

### Pitfall 3: Guessing the cartridge conversion

**What goes wrong:** The project's committed `beacon-catch.ivsc` bytes are passed directly as MAME `.bin`, or address/word order is assumed.
**Why it happens:** MAME's raw `.bin` fallback assumes one `0x2000` chunk at `0x5000` and writes alternating source bytes into internal low/high lanes. The project schedule names `.ivsc`, not `.bin`.
**How to avoid:** Read the authored packer/format recipe and MAME exact-tag loader before implementing a scratch-only converter; verify length, address, interleave and guest-visible entry points using scalar observations. If any part remains unsupported, stop at that boundary.
**Warning signs:** Conversion was chosen by extension or file size only. [VERIFIED: exact-tag loader](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp#L286-L315), [VERIFIED: committed schedule](../../../../data/scenarios/beacon-catch-objective.ivss#L64-L77)

### Pitfall 4: Confusing host input with guest input

**What goes wrong:** A Lua setter or scheduled key press is reported as an observed guest byte.
**Why it happens:** The MAME device mapping uses keypad fields and the game reads the emulated controller; a host event is upstream of the guest read.
**How to avoid:** Set the exact MAME keypad field at each frozen event, then independently sample the guest `V_PORT` state at its frozen tick and require the expected byte sequence. Record both event and guest sample.
**Warning signs:** Pass conditions use only the Lua setter log, port field state, or wall clock. [VERIFIED: hand-controller map](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp#L19-L36), [VERIFIED: expected guest values and sample ticks](53-CONTEXT.md#L20-L21)

### Pitfall 5: Assuming MAME Lua time, pixels, and audio are the same signal as the project runner

**What goes wrong:** A floating-point seconds wait, host presentation pixel, or mixed sound sample is compared directly to project master ticks, palette codes, or PSG registers.
**Why it happens:** MAME documents attotime and screen pixels, but pixel results may be palette indices or packed RGB, and its sound callback emits sample vectors.
**How to avoid:** Use `attotime.from_ticks` at the target's verified clock; validate target tags/widths at runtime; preserve channel and pixel format; compare only predicates whose signal mapping is justified in advance. Treat unsupported channels as unavailable.
**Warning signs:** Tolerance is widened to hide a mapping mismatch or host display state is used as guest progress. [CITED: MAME attotime](https://docs.mamedev.org/luascript/ref-core.html#attotime), [CITED: screen pixels](https://docs.mamedev.org/luascript/ref-devices.html#screen-device), [VERIFIED: frozen timing and channel constraints](../../v0.14.0-CONTEXT.md#L102-L125)

### Pitfall 6: Forgetting that the Lua API can change

**What goes wrong:** A script written against an unpinned/latest API is used to interpret a 0.289 run.
**Why it happens:** MAME states the Lua API is not yet stable.
**How to avoid:** Use exact 0.289 reference pages, introspect the target at runtime, and keep the script temporary. A mismatch is a candidate-specific blocker, not a reason to switch revisions. [CITED: Lua API stability](https://docs.mamedev.org/luascript/index.html#introduction)

## Bounded Verification Plan

1. Re-resolve `refs/tags/mame0289`, annotated object, peeled commit, and signature; save only scalar identity/provenance. Confirm the expected official identity above. [VERIFIED: tag API](https://api.github.com/repos/mamedev/mame/git/tags/d0b7160e54874fa58f553614db373d73100d5ecb)
2. Before checkout/build, enumerate and review the exact selected target's source/header notice closure, bundled modules, selected system libraries/frameworks, dependency terms, notices, and already-installed host tools. If closure is still unclear/restricted, record this first blocker and its reversal evidence; no checkout/build/runtime follows. [VERIFIED: frozen guardrail](../../../ops/GUARDRAILS-v0.14.md#L20-L25)
3. Only after closure clears, define a task-owned temporary directory outside the repository, a build/resource cap, and the existing 10-second scenario plus 60-second outer watchdog. The host has 68 GiB free on a volume at 97% capacity and no measured MAME build size; pick a conservative local cap from an evidence-backed estimate before source acquisition/build. Do not auto-retry, use a hosted build, or install anything. [VERIFIED: host `df` probe 2026-12-05], [VERIFIED: guardrail](../../../ops/GUARDRAILS-v0.14.md#L39-L43)
4. Use only the authored boot stub, Beacon Catch source, and IVSS schedule. If a converter is required, test its source/length/address/interleave mapping inside the temp tree and confirm no third-party data is present. Do not read or acquire real EXEC/GROM/title media. [VERIFIED: 53-CONTEXT.md:19; IVSS input/content declarations](../../../../data/scenarios/beacon-catch-objective.ivss#L64-L77)
5. On one positive candidate run, reproduce the committed logical schedule exactly: `input at_tick=100000 c0=KEY_3 c1=0x0`, `input at_tick=160000 c0=0x0 c1=0x0`, `input at_tick=220000 c0=KEY_9 c1=0x0`, `input at_tick=280000 c0=0x0 c1=0x0`. Record those scheduled field changes separately from guest input observations: expect guest bytes `$DE`, `$FF`, `$DB`, `$FF` at ticks `119472`, `179208`, `238944`, `298680`; require progress `0/2/3/5/8` at ticks `40000/150000/200000/340000/520000`; and assert the named semantic predicates in the committed IVSS. Stop at 10 emulated seconds or 60 wall seconds, whichever bound closes first. [VERIFIED: exact scheduled events, samples, and progress](../../../../data/scenarios/beacon-catch-objective.ivss#L74-L100), [VERIFIED: context limits](53-CONTEXT.md#L20-L21), [VERIFIED: semantic predicates](../../../../data/scenarios/beacon-catch-objective.ivss#L78-L145)
6. Use the same judge and same execution route for the two live controls: one freezes guest progress while keeping unrelated execution active; the other suppresses only `KEY_9` while preserving the other scheduled input. Each must be rejected for its named reason. If step 2, 3, or 4 stops the route before runtime, mark both controls `not run` and name the preceding blocker. [VERIFIED: frozen controls](53-CONTEXT.md#L21-L22), [VERIFIED: v0.14 guardrails](../../../ops/GUARDRAILS-v0.14.md#L108-L125)
7. Record raw video pixels, raw audio samples, and host presentation separately from guest state; missing data remains unavailable. Retain only allowed scalar evidence. Stop candidate processes, remove the entire temp tree, and verify cleanup. No screenshots/raw images, persistent tests, compatibility claims, or Phase 54 comparison are produced. [VERIFIED: guardrail](../../../ops/GUARDRAILS-v0.14.md#L39-L43), [VERIFIED: 53-CONTEXT.md:22]

## Environment Availability

| Dependency/tool | Required by | Available | Version / evidence | Fallback |
|-----------------|-------------|-----------|--------------------|----------|
| macOS + Xcode | Native MAME build | ✓, documented floor met by reported versions | macOS 26.6.2; Xcode 26.6; official docs require macOS 14.5+ and Xcode 16.2+. Exact target build not tested. [VERIFIED: host probe], [CITED: official requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) | None needed for minimum-version check; build compatibility remains unproven. |
| C++20 compiler/runtime | MAME build | ✓, reported compiler exceeds documented Clang version floor | Apple clang 21.0.0 arm64; docs support Clang 13+ with C++20. No compile probe was run. [VERIFIED: host probe], [CITED: official requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#all-platforms) | None without system change; actual target remains unproven. |
| `make` | MAME build | ✓ | GNU Make 3.81. [VERIFIED: host probe] | — |
| Python 3 | MAME build scripts | ✓ | Python 3.15.2; MAME macOS docs require Python 3. [VERIFIED: host probe], [CITED: official requirements](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) | — |
| Git and curl | Pin/source inspection | ✓ | Git 2.41.0; curl 8.7.1. [VERIFIED: host probe] | — |
| SDL 2 | MAME macOS build | Present but not cleared | `pkg-config` and Homebrew report `sdl2-compat 2.32.70`; MAME docs require SDL 2.0.14+ and describe SDL2.framework on macOS. Package license/implementation fit is unreviewed. [VERIFIED: host probe], [CITED: official requirement](https://docs.mamedev.org/initialsetup/compilingmame.html#apple-macos) | No install permitted. If the existing package cannot be reviewed/used, stop and record the blocker. |
| MAME 0.289 executable | Runtime | ✗ | Neither `mame` nor `mame0289` is discoverable on PATH. [VERIFIED: host probe] | Build only after full preflight closure. No alternate candidate is allowed. |
| Qt 6 development libraries | Optional debugger | ✗ via `pkg-config Qt6Core` | Qt6Core not discoverable. MAME docs identify Qt debugger as optional; leave it disabled. [VERIFIED: host probe], [CITED: optional build flag](https://docs.mamedev.org/initialsetup/compilingmame.html#optional-features) | Do not install; debugger is unnecessary for this route. |
| Build memory/CPU | Build resource cap | Unknown | `sysctl` inventory was denied; available RAM/CPU count was not observed. Disk probe shows 68 GiB free and 97% volume capacity. [VERIFIED: host probe] | Do not infer a safe parallelism/build cap; acquire an evidence-based resource estimate before any later build. |

**Missing dependencies with no fallback:** The MAME candidate binary is absent, but building it is contingent on preflight closure; do not install a binary or select another candidate. The exact SDL package/terms and full configuration-specific source/link dependency closure are unresolved, so checkout/build is currently blocked. [VERIFIED: host probe and research disposition]

**Missing dependencies with fallback:** Qt debugger is absent but optional and is not required; omit it. [CITED: MAME optional features](https://docs.mamedev.org/initialsetup/compilingmame.html#optional-features)

## Validation Architecture

### Test framework

| Property | Value |
|----------|-------|
| Framework | One phase-local Lua observer plus one deterministic same-judge validator; no framework install. [CITED: MAME Lua API](https://docs.mamedev.org/luascript/index.html) |
| Config file | None in the repository; all script/config/output files are temporary and candidate-specific. [VERIFIED: 53-CONTEXT.md:19,42] |
| Quick run command | Not available before preflight and build. After closure, a temporary MAME invocation uses the exact 0.289 `intv` target and documented `-autoboot_script <temp-script>` option; validate other invocation options from the pinned binary's own help before running. [CITED: command-line option](https://docs.mamedev.org/commandline/commandline-all.html#scripting-options) |
| Full suite command | Same bounded positive route and two control invocations through the same judge; no existing MAME test suite covers this cross-emulator objective. [VERIFIED: 53-CONTEXT.md:21] |

### Requirement-to-check map

| Requirement behavior | Check type | Automation/evidence | File exists? |
|----------------------|------------|---------------------|--------------|
| Exact official source pin and legal/dependency closure | Preflight review | Read-only tag/API/notice/dependency inventory; no runtime command. Stop at first unresolved term/closure. | Research evidence exists; full executable closure does not. |
| Guest input samples and timed progress/checkpoints | Bounded runtime | Temporary Lua coroutine schedules emulated input and samples guest memory at exact schedule ticks; same judge consumes scalar output. Must observe all expected guest bytes and `V_PROGRESS=8`. | Existing project IVSS expectations exist; MAME harness does not. |
| Positive and two negative controls | Integration/negative-control run | Run the same judge on the live positive, live frozen-progress, and live `KEY_9`-suppressed route. Each negative must fail for its named reason. If pre-runtime blocker, both are explicitly not run. | The phase context names no MAME-specific harness; create only in task temp if closure clears. [VERIFIED: 53-CONTEXT.md:32-43] |
| 10-second/60-second bounds and cleanup | Process/smoke gate | Enforce scenario bound plus outer wall watchdog, terminate candidate, delete temp tree, verify absent. | Existing limits are frozen; candidate process/temp tree not created. |
| Raw video/audio/host presentation | Separate observations | Sample only channels exposed by the candidate; record signal and mapping. Missing values are `unavailable`, not agreement. | No MAME observations yet. |

**Sampling rate:** No per-commit or CI test. Run only after candidate preflight and a declared local resource cap; run the cheap source/schedule/manifest consistency checks before any permitted longer build/runtime. The positive plus controls are one bounded phase verification, not recurring CI. [VERIFIED: AGENTS.md:14-24; GUARDRAILS-v0.14.md:108-125]

**Wave 0 gaps:** No persistent test framework, test ID, CI lane, fixture, or dependency is authorized. The temporary harness and judge are phase-local verification artifacts and must be removed. [VERIFIED: 53-CONTEXT.md:42; GUARDRAILS-v0.14.md:126-131]

## Security Domain

`security_enforcement` is enabled in `.planning/config.json` (`true` at line 49). [VERIFIED: .planning/config.json:49]

OWASP ASVS 5.0.0 is the current stable release consulted here; its chapter names include V2 Authentication, V3 Session Management, V4 Access Control, V5 Validation, Sanitization and Encoding, and V6 Stored Cryptography. [CITED: OWASP ASVS 5.0.0](https://asvs.owasp.org/), [CITED: OWASP category list](https://devguide.owasp.org/en/03-requirements/05-asvs/)

### Applicable ASVS categories

| ASVS category | Applies | Standard control for this local phase |
|---------------|---------|--------------------------------------|
| V2 Authentication | No | No user/account authentication flow is introduced. |
| V3 Session Management | No | No application sessions or persistent service. |
| V4 Access Control | No | No multi-user product endpoint; local file scope is governed by temp-tree confinement. |
| V5 Validation, Sanitization and Encoding | Yes | Accept only authored fixture/schedule paths; validate converter output size/address and script inputs; quote paths and reject extra media. |
| V6 Stored Cryptography | No | No cryptographic data store or new cryptographic operation; use exact source identity hash/signature as provenance only, never as rights evidence. |

These category dispositions follow the phase boundary: a local native-emulator route, with no application authentication/session/API and only authored fixture inputs. [VERIFIED: 53-CONTEXT.md](53-CONTEXT.md#L9-L22)

### Known threat patterns

| Pattern | STRIDE | Mitigation |
|---------|--------|------------|
| Shell/path injection or accidental external-media pickup | Tampering / Information disclosure | Use one task-owned temp root, pass paths as separate quoted arguments, validate fixture provenance, and never consume extra search paths. |
| Vacuous judge or host-only false pass | Spoofing / Tampering | Require guest memory/progress observations and live controls through the same judge. |
| Runaway build/runtime or disk exhaustion | Denial of service | Set resource cap and watchdog before execution; no retry after cap; stop processes and remove temp tree. |
| Misstated permission or compatibility | Repudiation / Elevation of claims | Retain exact tag/notice evidence, distinguish verified/cited/assumed/unknown, and limit any result to this pin and authored fixture. |

These are phase-scoped controls recommended from the project evidence and stop rules; they do not add a persistent security feature or alter the MAME candidate. [VERIFIED: AGENTS.md](../../../../AGENTS.md#L72-L90), [VERIFIED: GUARDRAILS-v0.14.md](../../../ops/GUARDRAILS-v0.14.md#L20-L43)

## State of the Art

For the frozen 0.289 candidate, MAME's built-in Lua reference exposes emulated-time waits, address-space reads, input-field overrides, screen-pixel inspection, and sound sample callbacks. MAME also states that its Lua API is not declared stable, so the harness must use the exact 0.289 API and stay temporary. No later MAME API or candidate is in scope. [CITED: MAME 0.289 Lua interface](https://docs.mamedev.org/luascript/index.html), [CITED: exact-version API reference](https://docs.mamedev.org/luascript/ref-common.html)

## Code Examples

**Subset-build shape (not run; only after the closure above clears):**

```sh
make SUBTARGET=<phase-local-subtarget> SOURCES=src/mame/mattel/intv.cpp REGENIE=1
```

MAME's official guide supports `SOURCES=<driver>` and `REGENIE=1`; the phase-local subtarget is a placeholder, not a frozen discrete value. A subset build still needs its generated dependency and notice closure reviewed. [CITED: MAME subset-build instructions](https://docs.mamedev.org/initialsetup/compilingmame.html#including-subsets-of-supported-systems)

**Runtime entry (schematic only; no command ran):**

```sh
<mame-0.289-binary> intv -autoboot_script <task-temp-script.lua>
```

The official CLI documents `-autoboot_script` as a Lua script run after machine boot. Other target options, including how the temporary cartridge is supplied, must be confirmed from the pinned binary's own help after preflight; do not infer or add them now. [CITED: MAME scripting option](https://docs.mamedev.org/commandline/commandline-all.html#scripting-options)

## Assumptions Log

| # | Claim needing confirmation | Section | Risk if wrong |
|---|----------------------------|---------|---------------|
| A1 | The exact selected MAME 0.289 build can be fully enumerated for source, bundled modules, linked system libraries/frameworks, and notices before checkout/build. [ASSUMED] | Summary; preflight | If false, the frozen stop remains; no MAME source acquisition/build is authorized. |
| A2 | Installed `sdl2-compat 2.32.70` is usable in the documented macOS build path and its license/notices are acceptable for the intended local use. [ASSUMED] | Standard Stack; Environment | If false or unclear, record an SDL-specific blocker; no install or system change is allowed. |
| A3 | The project's `.ivsc` cartridge can be converted to the exact-tag raw `.bin` loader format while preserving MAME address mapping and word byte order. [ASSUMED] | Pitfall 3 | A bad conversion can boot no code or produce misleading guest observations; no run may be called a go. |
| A4 | The authored 8192-byte boot stub executes under the MAME target after being supplied as the target's named `exec.bin`. Loader warning behavior alone does not establish this. [ASSUMED] | Pitfall 2 | The route may stop at startup or guest-progress failure; no real EXEC substitution is allowed. |
| A5 | A target-version Lua coroutine can set the exact controller input field and sample the needed guest RAM at the frozen ticks without changing execution semantics. [ASSUMED] | Pattern 2 | Input/progress evidence may be unavailable; host setter logs cannot substitute. |
| A6 | MAME raw pixel/audio samples can be mapped to the committed IVSS signal semantics without relying on host presentation. [ASSUMED] | Pattern 3 | Record those channels unavailable; do not weaken or reinterpret the guest-state predicate. |
| A7 | The host has enough memory and disk headroom for a bounded target-specific build. [ASSUMED] | Environment | Disk space is 68 GiB free, but build size/RAM are unmeasured; choose no cap until a defensible estimate is available. |

## Gated Questions — Closed for the Current Preflight Branch

1. **Can the exact configuration-specific source and link closure be reviewed completely before checkout/build?**
   - **Current branch disposition:** BLOCKING and unresolved. This is the first applicable stop and closes the current Phase 53 branch as a candidate-specific no-go; do not acquire, checkout, build, or run MAME to discover the closure.
   - **Reopen condition:** Before any checkout/build, review a complete exact-tag/configuration source/object/link inventory, every applicable bundled and system library license/notice/use term, the actual installed SDL package/framework path and terms, and the available host-tool/resource plan.
   - What we know: Exact-tag `COPYING`, selected Intellivision/controller/CPU/STIC source notices, official build options, and the host inventory have been reviewed. The docs show system-vs-bundled choices and optional modules; no exact object/link manifest exists in this research. [VERIFIED: exact-tag sources and MAME build docs]
   - What's unclear: Every actual source file, bundled component, system library/framework, notice obligation, and the terms for the selected SDL path.
   - Recommendation: Keep the candidate stopped until a complete exact-tag/configuration closure and notice/terms record is supported. If it cannot be completed without checkout/build, record the first candidate-specific no-go and its precise reopening condition.

2. **Does the existing authored image have an exact MAME cartridge recipe?**
   - **Current branch disposition:** GATED and not run; closed for this no-go branch because question 1 blocks checkout/build and runtime. Keep the format, conversion, address, and byte order unknown; do not resolve by substituting media.
   - **Reopen condition:** Only after question 1 clears in a separately resumed Phase 53 route attempt, derive and verify a scratch-only conversion from project-authored format source and guest observations.
   - What we know: The IVSS uses `beacon-catch.ivsc`; MAME accepts raw `.bin` and applies a defined default mapping only to a `0x2000` image. [VERIFIED: IVSS](../../../../data/scenarios/beacon-catch-objective.ivss#L64-L77), [VERIFIED: MAME loader](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp#L286-L315)
   - What's unclear: Whether `.ivsc` can be converted to the loader's raw format, whether its bytes are interleaved as expected, and how the generated cart bytes enter at MAME `0x5000`.
   - Recommendation: Only after legal/dependency closure, derive a scratch-only conversion from authored format source and validate address/byte order with guest observations; otherwise stop without substituting media.

3. **Can a Lua observer bind exact controller tags and guest memory at the required ticks?**
   - **Current branch disposition:** GATED and not run; closed for this no-go branch because question 1 blocks checkout/build and runtime. Keep runtime tags, guest reads, and semantic observations untested.
   - **Reopen condition:** Only after question 1 clears in a separately resumed Phase 53 route attempt, inspect the pinned runtime and prove guest-sampled input, progress, semantic state, and same-judge controls.
   - What we know: MAME Lua 0.289 documents emulated-time waits, I/O field set/clear, and address-space reads; exact-tag driver source connects two controller devices to AY8914 inputs. [CITED: Lua input/memory APIs](https://docs.mamedev.org/luascript/index.html), [VERIFIED: driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp#L465-L473)
   - What's unclear: Runtime absolute tags, word addressing details, and whether the driver can observe the project's semantic state without altering it.
   - Recommendation: Use a temporary introspection probe only after closure; require guest-sampled `V_PORT`/progress values and the frozen live controls before a go.

4. **Are raw signal and host-presentation mappings available for this target?**
   - **Current branch disposition:** GATED and not run; closed for this no-go branch because question 1 blocks checkout/build and runtime. Raw video, audio, and host-presentation mappings remain unavailable evidence.
   - **Reopen condition:** Only after question 1 clears in a separately resumed Phase 53 route attempt, inspect each exposed channel independently; unsupported mappings remain unavailable.
   - What we know: MAME 0.289 Lua can sample screen pixel values and sound callback vectors. [CITED: screen API](https://docs.mamedev.org/luascript/ref-devices.html#screen-device), [CITED: sound API](https://docs.mamedev.org/luascript/ref-common.html#emulator-interface)
   - What's unclear: Whether returned video values match the IVSS palette predicates, whether raw audio samples align with project PSG observations, and what scalar host-presentation telemetry is available.
   - Recommendation: Keep each signal separate and record unsupported mappings as unavailable; they do not excuse any missing required guest input/progress/semantic observation.

## Sources

### Primary (HIGH confidence)

- Official MAME GitHub API tag ref and annotated tag object: [ref](https://api.github.com/repos/mamedev/mame/git/ref/tags/mame0289), [object](https://api.github.com/repos/mamedev/mame/git/tags/d0b7160e54874fa58f553614db373d73100d5ecb); independently re-resolved with `git ls-remote` during this research. [VERIFIED: official GitHub API]
- Exact tag `mame0289` `COPYING`: [license overview and GPL statement](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18); third-party license/notices begin in the same file. [VERIFIED: official exact-tag source]
- Exact-tag selected sources: [Intellivision driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp), [cartridge loader](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp), [hand controller](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp), [CP1610](https://github.com/mamedev/mame/blob/mame0289/src/devices/cpu/cp1610/cp1610.cpp), [STIC](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/stic.cpp), [ROM loader](https://github.com/mamedev/mame/blob/mame0289/src/emu/romload.cpp). These are selected/direct-path samples, not a completed whole-executable source closure. [VERIFIED: official exact-tag files]
- Project-owned `AGENTS.md`, phase 53 `CONTEXT.md`, active `REQUIREMENTS.md`, `STATE.md`, `.planning/AUTONOMY.md`, `.planning/ops/GUARDRAILS-v0.14.md`, and the existing boot-stub/scenario manifests and IVSS. See inline repository path/line citations. [VERIFIED: opened in this session]
- Host tool and disk probes collected on 2026-12-05; no MAME checkout/build/install or runtime was performed. [VERIFIED: host probe]

### Official documentation (MEDIUM confidence)

- [MAME 0.289 compiling guide](https://docs.mamedev.org/initialsetup/compilingmame.html) — C++20/Clang requirements, macOS prerequisites, subset builds, optional modules, and system/bundled library choices. [CITED: docs.mamedev.org]
- [MAME 0.289 Lua scripting interface](https://docs.mamedev.org/luascript/index.html), [attotime](https://docs.mamedev.org/luascript/ref-core.html#attotime), [input fields](https://docs.mamedev.org/luascript/ref-input.html#io-port-field), [memory spaces](https://docs.mamedev.org/luascript/ref-mem.html#address-space), [screen device](https://docs.mamedev.org/luascript/ref-devices.html#screen-device) — script, emulated-time, input, guest-memory, video, and audio surfaces. [CITED: docs.mamedev.org]
- [MAME 0.289 scripting command-line option](https://docs.mamedev.org/commandline/commandline-all.html#scripting-options) — run an autoboot Lua script after machine boot. [CITED: docs.mamedev.org]

## Metadata

**Confidence breakdown:**
- Candidate identity and selected-source observations: HIGH — official GitHub ref/tag API and exact-tag source files were read directly.
- Standard stack/build configuration: MEDIUM — official 0.289 build docs and host probes are available, but no exact target object/link manifest was generated.
- Architecture and Lua seams: HIGH — target source and versioned official Lua references document the proposed observation mechanisms.
- License/dependency closure: LOW / unresolved — selected file notices are not the full executable closure; this is the current stop blocker.
- Runtime behavior and cartridge conversion: LOW / untested — no checkout/build/runtime occurred, per the frozen preflight boundary.

**Research date:** 2026-12-05
**Valid until:** Recheck the official ref and host/build environment immediately before any later authorized phase execution; the frozen pin should not be changed.
