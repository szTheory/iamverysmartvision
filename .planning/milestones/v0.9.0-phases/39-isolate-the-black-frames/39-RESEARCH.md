# Phase 39: Isolate the Black Frames — Research

**Researched:** 2026-12-02  
**Domain:** Intellivision core video publication, guest progress, and project-authored Libretro-shaped callback observation  
**Confidence:** HIGH for source boundaries; MEDIUM for task-local probe design

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### Probe Input and Bounds
- Reuse `data/scenarios/demo-lamp-tone-idle.ivss` and its project-authored Lamp Tone content as the stand-in; create no new committed fixture for this investigation.
- Observe the scenario's complete 13-frame stream, within the runner's 16-frame capture limit.
- Treat frame 0's undisplayed state as the expected startup baseline; evaluate frames 1 through 12 as active display frames.
- Keep the reproduction boundary limited to the authored guest and its software execution path; do not infer commercial-title, physical-console, or monitor behavior.

#### Observation and Attribution
- Record one row per delivered raw slot with guest progress, event tick, frame index, displayed flag, and expected raw pixel probes.
- Join each Libretro callback to its raw slot by ordinal, and require one callback per slot; the callback carries no tick or frame index.
- Record callback width, height, pitch, and converted pixel probes separately from raw core values.
- Use expected marker pixels and explicit display state for each active frame; aggregate color counts and repeated hashes are insufficient to detect a single blank frame.

#### Failure Controls and Outcome
- Exercise missing-frame, blank-active-frame, frozen-progress, and altered-or-missing-callback stand-ins through the same local judge that evaluates the positive stream.
- Keep the probe and its outputs task-local; do not add a gate step, CI case, control, fault, screenshot golden, dependency, or compatibility claim.
- If no symptom reproduces, report the exact project-authored path and next discriminating observation without changing the core.
- If a CP-1610 instruction-sequence fault reproduces, commit its independently derived failing vector alone before the fix, then prove the red commit is an ancestor of the fix under W29.

### Decided autonomously
- [Probe Input and Bounds] Q: "Which project-authored input should bound the check?" → Selected: "Reuse the 13-frame Lamp Tone idle scenario." — It is reversible to change the local probe input and avoids introducing fixture and rights policy.
- [Probe Input and Bounds] Q: "How many frames should the task-local capture inspect?" → Selected: "Inspect the existing complete 13-frame stream, below the 16-frame cap." — The capture count is a local probe parameter.
- [Probe Input and Bounds] Q: "How should the first undisplayed frame be interpreted?" → Selected: "Keep frame 0 as the expected startup baseline and inspect frames 1–12 as active frames." — This follows the existing scenario contract and is cheap to revise if its derived expectations change.
- [Probe Input and Bounds] Q: "Should the probe create a new fixture?" → Selected: "No; use the existing authored fixture and keep all new probe material temporary." — The probe can be removed without migrating a tracked fixture contract.
- [Observation and Attribution] Q: "How should raw slots and frontend callbacks be paired?" → Selected: "Join them by ordinal and require a one-to-one count." — The callback API has no frame index or tick, so the pairing rule is local to this probe.
- [Observation and Attribution] Q: "Which synchronized values should each raw-slot row contain?" → Selected: "Guest progress, event tick, frame index, display flag, and expected pixel probes." — This extends only the task-local report shape.
- [Observation and Attribution] Q: "Which callback values should be recorded separately?" → Selected: "Callback ordinal, geometry, pitch, and matching converted pixel probes." — This is a reversible diagnostic output choice.
- [Observation and Attribution] Q: "What should distinguish an active valid frame from a blank one?" → Selected: "Use derived marker-pixel expectations and the displayed flag for each active frame." — The expectations can be regenerated from project-authored output without changing a public contract.
- [Failure Controls and Outcome] Q: "Which failure stand-ins should exercise the same judge?" → Selected: "Missing frame, blank active frame, frozen guest progress, and missing or altered callback." — These are temporary inputs to the local judge and can be adjusted without changing CI.
- [Failure Controls and Outcome] Q: "What should happen if the authored path does not reproduce the symptom?" → Selected: "Record bounded non-reproduction and the next discriminating observation; do not change the core." — This is already the frozen phase outcome and avoids speculative code changes.
- [Failure Controls and Outcome] Q: "What ordering applies if a CPU instruction sequence is implicated?" → Selected: "Land an independently derived red vector by itself before any fix and prove ancestry." — This applies existing W29 and can be reversed only with stronger evidence and a recorded scope change.
- [Failure Controls and Outcome] Q: "Should this probe become a permanent gate?" → Selected: "No; retain no new gate or golden unless recurring value is demonstrated and a retirement is named." — The task-local probe can be discarded without a CI or inventory migration.

### the agent's Discretion
All reversible probe implementation details are resolved above; no additional product or interface preference is open.

### Deferred Ideas (OUT OF SCOPE)
Only investigate downstream frontend presentation if a reproducible callback-to-display boundary is supplied; any handoff remains subject to the existing evidence ledger and rights limits.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PLAY-01 | A recurring black-frame symptom is localized without confusing machine output with host presentation. Use a bounded, project-authored probe to identify whether the failure is present in raw core video, guest progress, or only in host presentation. If the symptom cannot be reproduced in isolation, record the tested path, evidence and the next discriminating observation instead of widening the fix. If a CP-1610 instruction-sequence defect is reproduced, commit a failing vector by itself before the fix under W29. No owner image or commercial cartridge is a gate input. | Existing authored scenario, raw-slot layout, STIC state, adapter callback contract, per-frame progress derivation, and same-judge stand-in strategy. [VERIFIED: .planning/REQUIREMENTS.md:12-15] |
</phase_requirements>

## Summary

The tree already has a bounded, rights-clean authored Lamp Tone idle scenario. It captures the startup-to-active stream, checks guest state and selected raw pixels, and supplies project-authored cartridge input. [VERIFIED: data/scenarios/demo-lamp-tone-idle.ivss:11-39] Raw core slots carry a tick, index, geometry, display flag, and indexed plane. The project adapter converts each slot and invokes a callback with pixels, geometry, and byte pitch, but that callback has no slot index or tick. [VERIFIED: core/src/stic/stic_frame.c:411-418; host/libretro/ivs_libretro.h:151-153; host/libretro/ivs_libretro.c:435-477]

**Primary recommendation:** Keep raw core and callback observations in separate records for the same authored, input-free path. Capture raw slots plus guest progress, then drive the project adapter and snapshot every callback immediately. Pair by ordinal only after requiring equal counts; validate each active frame's display state and marker pixels, then run the positive stream and each mutation through one judge. This ends at the adapter callback and cannot establish what a later frontend or display rendered. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-34; host/libretro/ivs_libretro.h:6-8,151-153]

The callback buffer is reused, callback pitch is bytes per row, and conversion uses the project's preview palette. Copy each plane during the callback, validate geometry and pitch before reading, and label converted values as adapter output rather than STIC colors. [VERIFIED: host/libretro/ivs_libretro.c:435-477; host/libretro/ivs_libretro.h:151-153; runner/frame_export.c:2-3,11-15]

**Source boundary:** The module header says it is “PROJECT-AUTHORED and LIBRETRO-SHAPED, NEVER COMPATIBLE.” Do not describe this as a test of RetroArch or another real frontend. [VERIFIED: host/libretro/ivs_libretro.h:6-8]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Guest progress and raw slot publication | Core / runner | — | Core owns machine time/state; runner exposes slots and scenario checkpoints. [VERIFIED: core/include/ivs/ivs_run.h:68-124,331-357; runner/ivs_runner.h:67-106] |
| Index-plane to callback-pixel conversion | Host adapter | Core raw slots | Adapter consumes each slot and calls the project callback after conversion. [VERIFIED: host/libretro/ivs_libretro.c:435-477] |
| Per-frame judgment and falsifiers | Task-local verification | Runner and adapter | A local judge compares observations and rejects missing, blank, frozen, or altered values; policy forbids a new registered gate/control here. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-34; .planning/ops/GUARDRAILS-v0.9.md:60-65] |
| Later frontend drawing or physical display | External presentation | — | Callback delivery ends at the callback boundary; downstream display is deferred absent a reproducible callback-to-display observation. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:9-11,83-86; docs/libretro.md:14-15] |

### Data flow

``mermaid
flowchart LR
  A[Authored IVSS and content] --> B[Core execution]
  B --> C[Guest state checkpoints]
  B --> D[Raw frame slots]
  D --> E[Raw-slot judge]
  D --> F[Project adapter conversion]
  F --> G[video_refresh callback]
  G --> H[Immediate callback snapshot]
  H --> I[Ordinal join and local judge]
  E --> I
  I --> J[Bounded cause or non-reproduction report]
  G -. not observed here .-> K[Later frontend/display]
``

Callback receipt is not evidence that the frontend later drew the frame. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:9-11,83-86; host/libretro/ivs_libretro.h:151-153]

## Standard Stack

### Core

| Existing component | Version / contract | Purpose | Why use it |
|--------------------|--------------------|---------|-------------|
| C project and CMake | C17; CMake minimum 3.25 | Disposable adapter harness or local judge if needed | Existing project build; no package is needed. [VERIFIED: CMakeLists.txt:3-4,20,23-25] |
| IVSS scenario runner | Increasing absolute run-to checkpoints, frame assertions, bounded video capture | Reuse authored scenario for core observations | Binds project content, expected pixels, display state, and bounded stream. [VERIFIED: runner/ivs_runner.h:67-106; data/scenarios/demo-lamp-tone-idle.ivss:11-39] |
| Project Libretro-shaped module | Callback receives data, width, height, and pitch | Observe adapter conversion and callback delivery | Selected boundary, not compatibility with another frontend. [VERIFIED: host/libretro/ivs_libretro.h:6-8,151-153] |

### Supporting

| Component | Purpose | When to use |
|-----------|---------|-------------|
| Existing build-tree runner and module | Project-owned executable/module artifacts and generated content | Reuse if built; otherwise build existing targets using the configured CMake preset. Add no install/dependency surface. [VERIFIED: CMakeLists.txt:3-4; docs/libretro.md:3-7,19-27] |
| Task-owned temporary directory | Derived scenario, probe, captures, report, and mutations | Use for this throwaway investigation and clean up before handoff. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34; .planning/milestones/v0.9.0-scoping-5-guardrails-autonomy.md:13-18] |

### Alternatives Considered

| Instead of | Could use | Tradeoff |
|------------|-----------|----------|
| Reuse authored IVSS path | New committed fixture or owner/commercial image | Outside locked scope; adds rights or fixture policy not needed here. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-22,30-34] |
| Compare raw slots with adapter callbacks | Treat callback receipt as proof of display | Callback lacks index/tick and says nothing about frontend drawing. [VERIFIED: host/libretro/ivs_libretro.h:151-153; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28] |

**Installation:** None; no package or dependency is required. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

## Package Legitimacy Audit

Not applicable; this phase installs no package or dependency. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

## Architecture Patterns

### Recommended Project Structure

Keep phase-only material in one task-owned temp directory: disposable scenario/driver, harness/checker, raw slot capture, callback snapshots, judge output, and stand-ins. Do not create tracked fixtures, tests, gates, controls, faults, goldens, or dependency records for this probe. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-34; .planning/ops/GUARDRAILS-v0.9.md:62-65]

### Pattern 1: One row per raw slot

Record slot ordinal, guest progress observation, event tick, frame index, displayed flag, and named raw-index probes. Keep callback measurements separate in a table keyed by callback ordinal. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28]

The slot header holds end tick, frame index, width, height, display flag, and reserved word, followed by the indexed plane. The runner chain checker validates continuity, geometry, flags, pixels, and tick spacing; marker assertions are still needed to catch a blank active frame. [VERIFIED: core/src/stic/stic_frame.c:411-418; runner/runner_vchain.h:2-14]

**Progress sampling:** The derivation says frames last 59,736 ticks, the guest frame counter after an interrupt equals that frame number, and a sample must be at least 10,000 ticks into the frame to rely on the value. Use one in-frame guest checkpoint per observed frame in a disposable scenario variant or driver, then associate it to the raw slot by ordinal. Do not change the committed IVSS file. [VERIFIED: docs/video/demo-lamp-tone-1-derivation.md:22-30; runner/ivs_runner.h:67,96-106; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-28]

**Existing markers:** The idle literal uses raw index 1 inside both lamp rows and index 0 outside them. The current scenario checks frame 6 at (51,35), (107,59), and (50,45); the derivation says idle frames 1, 6, and 12 share that literal. Extend marker expectations to every active frame rather than relying on aggregate colors or selected hashes. [VERIFIED: docs/video/demo-lamp-tone-1-derivation.md:283-310; data/scenarios/demo-lamp-tone-idle.ivss:33-39]

### Pattern 2: Snapshot and ordinal-join callbacks

Count every callback, validate data/layout before reading, and copy pixels immediately. Join copied callback rows to raw rows by ordinal only after verifying one callback per slot. The adapter reuses its XRGB buffer; callback pitch is bytes per row and the callback has no tick or frame index. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28; host/libretro/ivs_libretro.h:151-153; host/libretro/ivs_libretro.c:435-477]

| Raw-slot row | Callback row |
|---|---|
| ordinal; guest progress; event tick; frame index; displayed flag; raw marker coordinates and indices | callback ordinal; width; height; pitch; copied converted marker values; callback-present status |

This task-local report shape follows the locked context; it is not a new public schema. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28]

### Pattern 3: Positive case and falsifiers through one judge

Accept the expected authored stream, then reject one mutation at a time: remove a raw slot; replace an active marker with black/blank data; freeze guest progress; omit a callback; or alter a callback marker/geometry/pitch. Each control should fail for its intended reason through the same assertion path. Keep all controls task-local. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:28-34; .planning/ops/GUARDRAILS-v0.9.md:22-30,62-65]

### Anti-Patterns to Avoid

- **Aggregate distinct-color counts as a per-frame predicate:** current callback probe accumulates distinct words across the run, so one blank active frame can hide among other colored frames. Check display and markers for each active frame. [VERIFIED: tests/ivs_libretro_probe.c:120-160; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28]
- **Repeated hashes as accuracy evidence:** hashes support repeatability only; this phase needs direct progress, display, and marker observations. [VERIFIED: AGENTS.md:78-81; .planning/ops/GUARDRAILS-v0.9.md:22-30]
- **Callback receipt as frontend display:** this project adapter callback is the measured boundary, not a later presentation observation. [VERIFIED: host/libretro/ivs_libretro.h:6-8,151-153; docs/libretro.md:14-15]
- **Palette values as STIC colors:** frame export calls its palette arbitrary preview policy, not STIC color data. [VERIFIED: runner/frame_export.c:2-3,11-15]
- **CP-1610 fix before fault isolation:** if reproduced, commit the independently derived red vector alone before the fix under W29. [VERIFIED: .planning/ops/GUARDRAILS-v0.9.md:13-16,27-30; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Authored guest input and idle picture | New fixture or duplicate schedule | Existing scenario and project content | Frozen scope reuses it; IVSS is the sole committed logical schedule. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-22; .planning/milestones/v0.9.0-CONTEXT.md:66-74] |
| Slot structure and baseline checks | New capture format or permanent golden | Existing raw slot format, runner chain checks, and scenario assertions | Runner checks structure; local probe adds per-frame semantic observations. [VERIFIED: runner/runner_vchain.h:2-14; runner/ivs_runner.h:84-94] |
| Hardware color or frontend appearance | Hardware interpretation from adapter palette | Keep raw indices and converted callback values separate; stop at callback | Palette is preview policy and no downstream display boundary is supplied. [VERIFIED: runner/frame_export.c:2-3,11-15; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:9-11,83-86] |

**Key insight:** Keep machine progress, raw core slots, and converted callback buffers as separate observations. Callback has no timestamp/index and frontend presentation is downstream, so make each source and join rule explicit. [VERIFIED: AGENTS.md:74-81; host/libretro/ivs_libretro.h:151-153; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-28]

## Project Constraints (from AGENTS.md)

- Aim for an accurate, useful Intellivision emulator; this narrow phase is sequencing, not a permanent ceiling. [VERIFIED: AGENTS.md:9-13]
- Separate deterministic machine behavior from filesystem, wall clock, controller discovery, presentation, audio devices, and storage policy; keep progress, input, raw video/audio, and host presentation distinct. [VERIFIED: AGENTS.md:74-81]
- Repeated hashes establish repeatability, not accuracy; shared-core agreement is not an independent oracle. [VERIFIED: AGENTS.md:78-81]
- Do not transfer sibling projects' hardware assumptions, APIs, budgets, gates, or licenses. [VERIFIED: AGENTS.md:11-13]
- Automate trustworthy verification early, use meaningful negative controls and liveness guards, keep throwaway verification local, and add CI only for distinct recurring failures at useful cost. [VERIFIED: AGENTS.md:14-24]
- Keep local fast path aligned with its gate; clean up task-owned processes, temp trees, and resources before handoff. [VERIFIED: AGENTS.md:25-35]
- Check the durable index before re-asking settled decisions and record decisions with the change. [VERIFIED: AGENTS.md:54-57; .planning/ops/INDEX.md:1-16]
- Recompute file-derived counts instead of copying stale figures. [VERIFIED: AGENTS.md:58-60]
- Proceed on reversible work; stop for unresolved rights, physical qualification, publication, or explicit safety boundaries. [VERIFIED: AGENTS.md:61-70]
- Do not commit/redistribute rights-bearing binaries or images without documented permission; a hash does not establish rights. [VERIFIED: AGENTS.md:84-90]
- Distinguish owner decisions, source observations, historical reports, executed results, inference, recommendation, and unknowns. [VERIFIED: AGENTS.md:88-90]

## Common Pitfalls

### Pitfall 1: Missing one black frame
Aggregate color diversity or selected hashes may pass while an active frame is blank. Current callback colors accumulate across the run; scenario hashes and markers cover selected frames only. Check display and named markers at every active slot and require the full slot count. [VERIFIED: tests/ivs_libretro_probe.c:120-160; data/scenarios/demo-lamp-tone-idle.ivss:33-39; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-31]

### Pitfall 2: Confusing raw and converted pixels
The adapter expands raw indices through the project palette into XRGB words. Define raw-index and converted-pixel expectations separately; label preview RGB as adapter output, not STIC data. [VERIFIED: host/libretro/ivs_libretro.c:461-475; runner/frame_export.c:2-3,11-15]

### Pitfall 3: Inferring display from callback receipt
The callback provides a pointer and layout, not evidence of later drawing. State the observed boundary and leave downstream presentation unknown without a supplied callback-to-display observation. [VERIFIED: host/libretro/ivs_libretro.h:151-153; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:9-11,83-86]

### Pitfall 4: Stale or malformed callback buffer
The adapter reuses its XRGB buffer and pitch is in bytes. Copy inside the callback after validating dimensions, pitch, and bounded size; never retain the pointer. [VERIFIED: host/libretro/ivs_libretro.c:435-477; host/libretro/ivs_libretro.h:151-153]

## Code Examples

Callback supplies data, width, height, and pitch; pitch is bytes per row. Callback count and ordinal are task-local data, not callback parameters. [VERIFIED: host/libretro/ivs_libretro.h:151-153]

``c
on_video(data, width, height, pitch):
    ordinal = callback_count
    validate_geometry_and_pitch(width, height, pitch)
    snapshot = copy_rows_now(data, width, height, pitch)
    record_callback(ordinal, width, height, pitch, snapshot)
    callback_count += 1

after_run:
    require(callback_count == raw_slot_count)
    compare_callbacks_to_raw_slots_by_ordinal()
    judge_active_display_and_marker_probes()
    judge_guest_progress_liveness()
``

This is task-local pseudocode, not current repository API. Its fields and join rule follow locked decisions. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-31]

## State of the Art

| Inadequate observation | Phase 39 observation | Practical effect |
|------------------------|----------------------|------------------|
| Aggregate callback colors across a run | Copied callback pixels and ordinal rows | Isolates one blank active callback. [VERIFIED: tests/ivs_libretro_probe.c:120-160; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:24-31] |
| Callback success as displayed output | Stop at adapter callback and mark downstream presentation unobserved | Avoids claiming an unobserved frontend or physical display result. [VERIFIED: host/libretro/ivs_libretro.h:151-153; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:9-11] |

No library or package upgrade is needed. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | A disposable harness/checker is the lowest-cost way to collect per-callback snapshots and same-judge mutations while reusing the module. | Standard Stack / Architecture | Existing non-invasive probe mode may already provide all rows. |
| A2 | Raw slots and callbacks will be collected in equivalent runs and aligned by ordinal because callback lacks frame id/tick and does not expose raw slot bytes. | Summary / Architecture | A task-local one-run seam may provide stronger alignment; absent that, report paired runs, not same-run capture. |

These are implementation recommendations; no probe or negative control has been run. [ASSUMED]

## Resolved Research Questions

1. **Can raw slot bytes and adapter callbacks be read through one existing supported, non-invasive adapter seam?**
   - **Answer:** No existing supported seam is available. The runner exposes raw slot bytes through its operator-only `--video-raw` output (`runner/main.c:111-117, 986`); the project adapter owns its raw `video_buf` in private module state and converts it before invoking the public callback, whose signature has no slot bytes, frame index, or tick (`host/libretro/ivs_libretro.c:121-140, 158, 435-477, 748-793`; `host/libretro/ivs_libretro.h:151-153`). Combining both observations inside one run would require adding instrumentation or reaching into private adapter implementation state, neither of which is an existing supported seam.
   - **Planning resolution:** Use two equivalent runs of the same deterministic authored scenario: runner raw slots and per-checkpoint guest progress in one, adapter callbacks in the other. Join by ordinal only after both counts are exactly 13. Describe this as paired-run ordinal alignment, never timestamp synchronization. A mismatch between runs remains an observation boundary until reproduced and isolated; it does not alone prove which component caused it. [VERIFIED]
2. **What next observation could distinguish a non-reproducing authored path from a later frontend/display symptom?**
   - **Answer:** No same-occurrence callback-to-frontend presentation observation has been supplied, and the project callback exposes pixels/layout only. This phase ends at that callback boundary. [VERIFIED: `host/libretro/ivs_libretro.h:151-153`; `.planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:83-86`]
   - **Planning resolution:** If the authored path does not reproduce, report the precise scenario/build/profile and observations. The next discriminating observation is a rights-cleared reproducible occurrence with both callback receipt and the corresponding frontend presentation result captured for that same occurrence. Do not infer title, frontend, monitor, or physical-console behavior from the authored callback result. [VERIFIED: `.planning/REQUIREMENTS.md:14-15`; `.planning/ops/GUARDRAILS-v0.9.md:27-30`]

## Environment Availability

| Dependency | Required by | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| C compiler | Existing C project / possible local harness | Yes | Apple clang 21.0.1 (local probe) | — |
| CMake | Existing project build | Yes | 4.4.3 (local probe) | — |
| Ninja | Existing dev preset | Yes | 1.13.2 (local probe) | Configured generator only |

These are environment observations; no build was run to verify target artifacts. Keep scratch/captures in a task-specific temp directory and clean them before handoff. [VERIFIED: local version probes, 2026-12-02; .planning/milestones/v0.9.0-scoping-5-guardrails-autonomy.md:13-18]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | CTest with repository CMake presets |
| Config file | Root CMakeLists.txt and CMake presets |
| Quick run command | No registered Phase 39 command; use the task-local probe/judge |
| Full suite command | ctest --preset dev; this phase does not need a new CI gate |

The repository developer loop is cmake --preset dev && cmake --build --preset dev && ctest --preset dev. No research tests were executed. [VERIFIED: CMakeLists.txt:3-4]

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PLAY-01 | Raw slots include per-frame guest progress, tick/index/display, and markers | Task-local integration probe | Phase plan supplies disposable runner/harness command | No; task-local |
| PLAY-01 | Adapter emits one geometry/pitch-valid callback per raw ordinal with converted markers | Task-local adapter probe | Same disposable harness/judge | Module/probe exist; per-frame judge does not |
| PLAY-01 | Missing frame, blank-active frame, frozen progress, and missing/altered callback fail for intended predicate | Same-judge controls | Feed each disposable stand-in through same judge | No; task-local |

Existing runner-process CTest builds and drives the module and probe, but the callback probe aggregates color words across the run. Keep the stronger diagnosis probe local; do not register a new gate step/control. [VERIFIED: tests/CMakeLists.txt:759-799; tests/ivs_libretro_probe.c:120-160; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

### Sampling Rate
- Per task commit: run the bounded local probe and same-judge stand-ins when implementation is planned.
- Per wave merge: no new registered wave gate; retain only phase evidence.
- Phase gate: bounded reproduced cause with pre-fix evidence, or bounded non-reproduction with boundary and reversal/next-observation record. [VERIFIED: .planning/REQUIREMENTS.md:14-15; .planning/ops/GUARDRAILS-v0.9.md:27-30]

### Wave 0 Gaps
None in the shared framework. The phase needs disposable probe code/report and mutations, not a permanent fixture or gate. [VERIFIED: .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:30-34]

## Security Domain

Security enforcement is enabled and ASVS level 1 is configured. This is a local C probe over bounded, project-authored input; no authentication, session, access-control, or cryptographic feature is in scope. [VERIFIED: .planning/config.json:49-51; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:18-34]

### Applicable ASVS Categories

OWASP's official ASVS page and Developer Guide provide current version and category taxonomy. Validation and bounded memory reads are relevant to this local callback probe; this applicability is an inference from phase scope. [CITED: https://asvs.owasp.org/; https://devguide.owasp.org/en/03-requirements/05-asvs/]

| ASVS Category | Applies | Standard control |
|---------------|---------|------------------|
| V2 Authentication | No | No accounts or authentication path in the local probe. [ASSUMED] |
| V3 Session Management | No | No user session state in scope. [ASSUMED] |
| V4 Access Control | No | No authorization boundary in the task-local probe. [ASSUMED] |
| V5 Validation, Sanitization and Encoding | Yes | Validate dimensions, pitch, size arithmetic, slot bounds, and callback count before reading/comparing. [ASSUMED] |
| V6 Stored Cryptography | No | Probe adds no cryptographic storage. [ASSUMED] |

### Known Threat Patterns for the local C harness

| Pattern | STRIDE | Mitigation |
|---------|--------|------------|
| Invalid geometry/pitch or overflow causes out-of-bounds reads | Denial of service / integrity | Validate bounds/arithmetic before copying; copy only declared rows. [ASSUMED] |
| Stale callback pointer read after next frame | Integrity | Snapshot during callback because adapter reuses its buffer. [VERIFIED: host/libretro/ivs_libretro.c:457-475] |
| Missing/overlong stream accepted as success | Integrity / denial of service | Bound frame count, require exact count, exercise missing-frame stand-in through same judge. [VERIFIED: runner/ivs_runner.h:84-106; .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md:20,24-31] |

## Sources

### Primary (HIGH confidence)
- .planning/phases/39-isolate-the-black-frames/39-CONTEXT.md — fixture, bounds, observations, pairing, stand-ins, and limits.
- .planning/REQUIREMENTS.md and .planning/ROADMAP.md — PLAY-01 wording and exit.
- .planning/ops/INDEX.md, .planning/milestones/v0.9.0-CONTEXT.md, .planning/ops/GUARDRAILS-v0.9.md, and frozen scoping docs 1–5 — milestone rules, W29/W33/W34, local-probe, and rights constraints.
- AGENTS.md — engineering, evidence, rights, and cleanup constraints.
- data/scenarios/demo-lamp-tone-idle.ivss, docs/video/demo-lamp-tone-1-derivation.md, data/video/frames/F-S1.frame — fixture and derived idle-frame expectations.
- core/include/ivs/ivs_run.h, core/src/stic/stic_frame.c, runner/ivs_runner.h, runner/runner_vchain.h, runner/main.c — state, grammar, slot format, checks, and raw capture behavior.
- host/libretro/ivs_libretro.h, host/libretro/ivs_libretro.c, runner/frame_export.c, tests/ivs_libretro_probe.c, tests/CMakeLists.txt — callback, conversion, buffer lifetime, aggregate probe, and existing integration path.

### Secondary (MEDIUM confidence)
- OWASP ASVS official page and OWASP Developer Guide — current version and category taxonomy. [CITED: https://asvs.owasp.org/; https://devguide.owasp.org/en/03-requirements/05-asvs/]

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing C17/CMake/runner/module sources are explicit; no package is needed.
- Architecture: HIGH — raw slot and callback boundaries are explicit in source and locked context.
- Pitfalls: HIGH — aggregate probe behavior, buffer reuse, and missing callback timestamp/index are explicit.
- Task-local harness design: MEDIUM — both observation sources are clear, but a single-run raw-to-callback seam was not established; paired runs are the safe default assumption.

**Research date:** 2026-12-02  
**Valid until:** 2027-01-01 for repository architecture; re-check environment/tool versions at planning/execution.

