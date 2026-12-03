# Phase 39: Isolate the Black Frames - Context

**Gathered:** 2026-12-02
**Status:** Ready for planning

<domain>
## Phase Boundary

Use one bounded, rights-clean project-authored playback path to check whether a black frame appears in raw core output or only in the Libretro adapter callback. Start with the existing 13-frame Lamp Tone idle scenario. At each aligned frame checkpoint, record guest progress, frame event tick and index, display state, raw pixels, and callback geometry and pixels. Treat the intentionally undisplayed startup frame as expected. If the symptom is not reproduced, record the exact tested boundary and the next discriminating observation; if a cause is reproduced, keep the diagnosis and fix within its smallest supported boundary.

This phase does not retest owner-held EXEC/GROM or commercial images, measure physical hardware, or claim what a frontend displayed after its callback. The previous Executive boot fault and project-authored picture evidence remain historical inputs; this phase does not reopen their fixes.

</domain>

<decisions>
## Implementation Decisions

### Probe Input and Bounds
- Reuse `data/scenarios/demo-lamp-tone-idle.ivss` and its project-authored Lamp Tone content as the stand-in; create no new committed fixture for this investigation.
- Observe the scenario's complete 13-frame stream, within the runner's 16-frame capture limit.
- Treat frame 0's undisplayed state as the expected startup baseline; evaluate frames 1 through 12 as active display frames.
- Keep the reproduction boundary limited to the authored guest and its software execution path; do not infer commercial-title, physical-console, or monitor behavior.

### Observation and Attribution
- Record one row per delivered raw slot with guest progress, event tick, frame index, displayed flag, and expected raw pixel probes.
- Join each Libretro callback to its raw slot by ordinal, and require one callback per slot; the callback carries no tick or frame index.
- Record callback width, height, pitch, and converted pixel probes separately from raw core values.
- Use expected marker pixels and explicit display state for each active frame; aggregate color counts and repeated hashes are insufficient to detect a single blank frame.

### Failure Controls and Outcome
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

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/scenarios/demo-lamp-tone-idle.ivss` already captures frames 0–12 and checks guest progress, displayed state, selected hashes, marker pixels, frame count, PSG output, and audio.
- `core/include/ivs/ivs_run.h` exposes the STIC state report; each raw frame slot also carries its frame index, event tick, and displayed flag.
- `host/libretro/ivs_libretro.c` converts each slot to callback pixels. The callback exposes geometry and pitch but no core frame index or tick.
- The existing `runner-process` test builds the project-authored Lamp Tone cartridge and exercises Libretro callbacks. `tests/ivs_libretro_probe.c` counts colors across the run, so it can miss one blank frame between active frames.

### Established Patterns
- Use the existing `runner-process` path for integration evidence and keep one-off probes, generated images, traces, and captures in a mode-restricted task temporary directory.
- Require exact positive observations and liveness before comparisons; pass and fail stand-ins through the same judge.
- Keep raw core observations, adapter callbacks, and any later host presentation as separate layers.

### Integration Points
- Core frame slots and STIC state are the raw observation seam.
- The Libretro `video_refresh` callback is the adapter boundary; pair its output to a raw slot by ordinal and verify the counts before comparing pixels.
- The existing runner scenario and `runner-process` build artifacts provide the bounded authored input; no new gate inventory is required for this throwaway diagnosis.

</code_context>

<specifics>
## Specific Ideas

The existing report says the Phase 36 loaded-GROM exception fixed the earlier boot-path corruption and Phase 37 observed a project-authored nonblank frame. Keep those as prior evidence, not proof of this phase's result. A clean Libretro callback still cannot establish what RetroArch or a physical display later presented.

</specifics>

<deferred>
## Deferred Ideas

Only investigate downstream frontend presentation if a reproducible callback-to-display boundary is supplied; any handoff remains subject to the existing evidence ledger and rights limits.

</deferred>
