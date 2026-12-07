# Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module - Context

**Gathered:** 2026-12-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Prove one project-authored Beacon Catch catch/score objective through the actual build-only libretro module's ordinary content path. The phase first derives and freezes a separate frame-aligned input schedule and objective-specific XRGB pixel and converted PCM predicates, then runs a bounded test-only feasibility gate with a positive case and live same-judge controls before adding recurring test coverage or changing production code. Preserve Phase 55's exact-null demo, filesystem and ordinary-content lifecycle/refusal contracts. If the public callback seam cannot reach and distinguish the objective with its controls, record `56-NO-GO.md` and drop the phase before implementation.

</domain>

<decisions>
## Implementation Decisions

### Runtime and test seam
- Exercise the actual dynamically loaded build-tree module through the existing fake frontend and ordinary file-backed content route; keep the module and generated `.info` build-only. **Reversibility:** reversible — test harness changes can be adjusted or removed without changing the module's public contract.
- Use only manifested project-authored Beacon Catch source/scenario and the synthetic boot stub if the merged content route requires it. Keep generated images and trial output in the build tree or task scratch. The stub is not EXEC firmware.

### Schedule and callback oracle
- Derive a new frame-call schedule from the current module's sampling and one-frame `retro_run` semantics; do not replay the existing mid-frame IVSS input times. Reconfirm first-call alignment, callback block semantics, frame deadline, XRGB marker and score-tone PCM signature from current source and conversion rules before the first positive run. Candidate six calls and previously recorded tick boundaries remain candidates until that derivation is frozen. **Reversibility:** reversible — the schedule and predicates are test-only and can be revised before recurring coverage is committed.
- Judge frontend-offered input, callback delivery, pixel content and PCM content as separate observations. Require one common bounded judge to accept the positive objective and reject the suppressed-action, objective-progress-stall, video-omission/blanking and audio-omission/blanking controls in fresh module sessions. The objective-progress control freezes the beacon lane transition and must fail an earlier XRGB movement marker while execution and callbacks remain live.

### Feasibility and scope
- Keep feasibility ahead of edits to recurring tests and production code. If a bounded positive and live controls cannot be derived and observed through public callbacks, write `56-NO-GO.md` with the missing witness and exact reopening evidence; do not add a RAM/debug API or weaken the objective.
- Treat XRGB and PCM as module callback output only. Make no accuracy, title-support, physical display/audio, hardware, GUI, package, release, version, tag or claim-tier assertion. No human UAT is part of this machine-judged phase.

### Decided autonomously
- [Runtime and test seam] Q: "Which consumer path should exercise the module?" → Selected: "Reuse the current dynamically loaded fake frontend and ordinary content route" — this is bounded test code and does not alter the module contract.
- [Schedule and callback oracle] Q: "How should module input timing relate to the existing IVSS schedule?" → Selected: "Derive separate frame-call transitions from the merged module and guest source" — the schedule is a local test artifact and can be regenerated before its first positive run.
- [Schedule and callback oracle] Q: "What evidence can establish the guest objective without a memory view?" → Selected: "Predeclared callback pixels and converted PCM, judged separately from offered input and callback delivery" — the predicates remain test-only and can be corrected before recurring use.
- [Feasibility and scope] Q: "When may recurring tests or production code change?" → Selected: "Only after the test-only feasibility gate passes" — the phase scope makes this ordering explicit and no production change is needed to decide feasibility.

</decisions>

## Amendment (2026-12-07): Observable objective-progress control

The original `progress_step` mutation freezes only the hidden `$02F1` `V_PROGRESS` counter. The authored program does not use that counter to control movement, scoring, display, or sound, and the module exposes no memory view (`retro_get_memory_data` returns null and `retro_get_memory_size` returns zero). That variant cannot be rejected through the allowed public callback observations. Use the existing scratch-only `beacon-frozen` source variant instead: change the unique `MVII #1, R2` under `beacon_to_bottom:` to `CLRR R2`. It keeps the module and guest callbacks live while preventing the source-derived beacon lane/y transition, which the same XRGB judge can reject before the score predicate. This changes the control implementation only; the positive objective, four controls, public observation boundary, rights limits, and no-production-debug constraint remain unchanged.

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/ivs_libretro_probe.c` dynamically loads the module, registers fake frontend callbacks, offers ordinary content and records video/audio/input observations. Its existing input mode proves only offered bits reach an input state row; its generic frame mode and audio counter do not yet prove Beacon Catch semantics.
- `tests/runner-process-tap.sh` and `data/expected/tests/runner-process.ids` hold the recurring runner-process integration cases and their named controls.
- `fixtures/FX-beacon-catch-1/beacon-catch.asm`, its manifested listing, and `data/scenarios/beacon-catch-objective.ivss` contain the authored guest behavior and source-derived pixel/PSG observations.

### Established Patterns
- `host/libretro/ivs_libretro.c:retro_run` samples changed logical input at the current machine tick, runs at most one frame, then delivers converted XRGB video and converted 48 kHz stereo PCM through callbacks.
- The public module has no RAM view (`retro_get_memory_data` is null and `retro_get_memory_size` is zero); serialized state or callback counts cannot stand in for guest objective evidence.
- The existing IVSS input events are mid-frame. Its documented frame length, profile mapping and source derivation are inputs to a new frame-aligned schedule, not a schedule to copy.

### Integration Points
- Retarget all paths and loader behavior against the module on the green v0.16-integrated `main` base: ordinary content uses a file path plus system-directory EXEC; an absent GROM is substituted in memory. Use the manifested synthetic boot stub only if that actual path requires it.
- Extend the existing dynamic fake frontend if the feasibility probe demonstrates value; keep throwaway captures, mutations and reports under a per-task scratch directory or build tree.

</code_context>

<specifics>
## Specific Ideas

Freeze the schedule and callback expectations before running the first positive case. Use the score marker and score-tone signature only after deriving the exact module callback representation. Keep the positive and controls bounded by the existing runner-process watchdog and preserve its self-control.

</specifics>

<deferred>
## Deferred Ideas

BurgerTime visual work, independent-emulator comparison, commercial-title support, controller usability, production debug/memory surfaces, package/install work, new CI lanes, release/version/tag changes, hardware qualification, and claim-ledger changes remain outside Phase 56 under the frozen v0.17 scope.

</deferred>
