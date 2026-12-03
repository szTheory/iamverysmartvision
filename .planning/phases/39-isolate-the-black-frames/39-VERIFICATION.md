---
phase: 39-isolate-the-black-frames
verified: 2026-12-03T08:46:44Z
status: passed
score: "6/6 must-haves verified"
covered_files:
  - .planning/phases/39-isolate-the-black-frames/39-01-PLAN.md
  - .planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md
  - .planning/phases/39-isolate-the-black-frames/39-SECURITY.md
  - .planning/phases/39-isolate-the-black-frames/39-VALIDATION.md
  - core/src/stic/stic_frame.c
  - data/scenarios/demo-lamp-tone-idle.ivss
  - data/video/frames/F-S1.frame
  - docs/video/demo-lamp-tone-1-derivation.md
  - host/libretro/ivs_libretro.c
  - host/libretro/ivs_libretro.h
  - runner/exec.c
  - runner/frame_export.c
  - runner/main.c
covered_digest: "v4:sha256:16025d76534129eb3168c1dc6559817a7c2942b30412204f283034ca51317733"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: "6/6 must-haves verified"
  gaps_closed: []
  gaps_remaining: []
  regressions: []
advisory: []
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 39: Isolate the Black Frames Verification Report

**Phase Goal:** Determine whether one bounded intermittent black-frame symptom occurs in raw machine output or only in host presentation, and record the smallest supported cause without widening the fix.

**Verified:** 2026-12-03T08:46:44Z  
**Status:** passed  
**Re-verification:** Yes — refreshed the stale fingerprint and checked the current source tree. Prior task-local run evidence was not re-executed during this refresh.

## Goal Achievement

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The authored idle run records guest progress, raw frame index/display/pixels, and adapter callback output across startup frame 0 and active frames 1–12, or shows exactly where an observation fails. | ✓ VERIFIED | The prior verifier directly inspected four retained observation runs: each had 13 guest checkpoints, 13 raw slots, and 13 copied callbacks. The current source still wires the authored IVSS through runner scenario parsing, raw-slot output, and the adapter callback path. The task-local run directories were removed after verification as planned; this refresh did not rerun the probe. |
| 2 | Callback pixels are copied during callback delivery, and raw/callback streams are paired by ordinal only after both exact counts equal 13. | ✓ VERIFIED | The prior verifier inspected the temporary recorder and judge, including callback-time row copies and exact-count checks before ordinal pairing. Current adapter code converts each delivered slot synchronously before invoking the registered video callback. The recorder source was task-local and is no longer present after cleanup. |
| 3 | The same judge accepts a live stream and rejects missing, blank, frozen, and altered observations for the intended predicates. | ✓ VERIFIED | The prior verifier inspected three same-judge control sets, each with a live positive before and after its negative cases; all nine intended negative predicates failed with the expected diagnostic. This refresh did not recreate or rerun those controls. |
| 4 | The outcome records either a reproduced cause with pre-fix evidence or bounded non-reproduction with its tested boundary and a concrete observation that could reverse the finding. | ✓ VERIFIED | The current summary records bounded non-reproduction on the project-authored Lamp Tone idle path and names a rights-cleared same-occurrence callback receipt plus frontend presentation result as the next discriminating observation. The report does not claim that a real frontend displayed the callback. |
| 5 | If a CP-1610 instruction-sequence defect reproduces, its independently derived red vector is committed alone before the fix and is an ancestor of the fix. | ✓ VERIFIED — condition not triggered | The recorded probe outcome had no reproduced CPU instruction-sequence fault. The Phase 39 execution commit contains planning records, not CPU or adapter implementation changes, so no vector or fix branch was required. |
| 6 | The recorder's 13-call adapter loop has an internal liveness guard, and a same-loop stand-in proves it fires before the outer process timeout. | ✓ VERIFIED | The prior verifier inspected the watchdog-enabled recorder and stand-in result: the stand-in exited 124 with the internal marker before the independent five-second KILL bound. The probe and result files were task-local and were removed after cleanup; this refresh did not rerun them. |

**Score:** 6/6 truths verified (0 present, behavior-unverified).

## Evidence Reviewed

I read the phase plan, summary, requirements, prior verification, security record, and current validation record. I also inspected the current scenario, its derivation, STIC frame delivery, runner raw-video wiring, and Libretro adapter conversion. These source paths remain substantive and connected:

- The scenario parser in runner/main.c reads the supplied IVSS, and the runner's --video-raw output is connected to the core's video-slot writer in runner/exec.c.
- core/src/stic/stic_frame.c writes the frame header (tick, index, geometry, display flag) and indexed pixel rows.
- host/libretro/ivs_libretro.c consumes those slots in retro_run, converts palette indices to XRGB8888, and synchronously calls the registered video callback.
- The authored scenario asserts frame 0 is undisplayed and frames 1 and 12 are displayed. Its derivation documents the startup timing and marker expectations. These project-authored expectations are not an independent hardware oracle.

The prior verification records direct inspection of the four run directories, three control sets, watchdog control, manifests, and final result before task-owned scratch cleanup. The current workspace no longer contains that temporary recorder or its capture directories. I treat the run/control results below as historical execution evidence from that prior inspection, not as a new run or a fresh test result. No rights-bearing image, owner image, or commercial cartridge was used; this phase makes no hardware-accuracy claim and performs no comparison against another emulator.

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| .planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md | Bounded PLAY-01 finding and evidence limits | ✓ VERIFIED | Present and substantive. Its reported outcome is cross-checked against current scenario/source wiring and the prior verification's recorded inspection of the task-local outputs. |
| data/scenarios/demo-lamp-tone-idle.ivss and docs/video/demo-lamp-tone-1-derivation.md | Project-authored bounded path and expected startup/display behavior | ✓ VERIFIED | Current files identify the idle scenario, 13-frame capture, 806568-tick bound, frame display assertions, and derivation. |
| core/src/stic/stic_frame.c, runner/exec.c, runner/main.c | Raw machine video slot creation and bounded raw output | ✓ VERIFIED | Current code writes frame metadata/pixels, passes completed slots to the runner host callback, and connects --video-raw to a bounded private output file. |
| host/libretro/ivs_libretro.c and host/libretro/ivs_libretro.h | Adapter conversion and host callback boundary | ✓ VERIFIED | Current code converts indexed slot pixels to XRGB8888 and invokes the registered callback with dimensions and byte pitch. |
| Task-local recorder, judge, captures, controls, and watchdog output | Temporary verification material | Not retained after cleanup | The prior verifier inspected these before cleanup. They are not current-tree artifacts and were not recreated for this refresh; the plan calls for task-owned temporary material to be removed after use. |

## Key Link Verification

The generic key-link query found no literal source references for either target and returned 0/2. I traced both links manually through current code.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| data/scenarios/demo-lamp-tone-idle.ivss | runner/main.c | IVSS parsing and bounded --video-raw | WIRED | runner/main.c reads and parses the supplied scenario, attaches the --video-raw host writer, and runner/exec.c writes completed core slots through that callback. The scenario's capture and frame assertions are the inputs for the bounded run. |
| core/src/stic/stic_frame.c | host/libretro/ivs_libretro.c | Indexed slot delivery and XRGB8888 callback conversion | WIRED | STIC delivery writes each indexed frame slot; retro_run receives the completed bytes, lr_deliver_video converts each palette index, and the registered video callback receives the converted frame. Callback metadata has no slot index or tick, so the phase pairs streams by ordinal only after exact count checks. |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| Raw runner report | Guest progress and sample ticks | Bounded execution of the authored IVSS | Yes, in the inspected historical run records | ✓ FLOWING |
| Raw frame slots | Tick, index, display state, indexed pixels | STIC frame delivery through runner --video-raw | Yes, current source produces slots; historical runs recorded 13 | ✓ FLOWING |
| Adapter callbacks | XRGB8888 pixels, geometry, pitch, callback ordinal | Current Libretro slot conversion and synchronous callback; historical capture copied rows during delivery | Yes, historical runs recorded 13 copied callbacks | ✓ FLOWING |

## Behavioral Spot-Checks

No new behavioral command was run during this fingerprint refresh. The commands and outcomes below are historical execution evidence that the prior verifier inspected; they are not fresh results.

| Behavior | Retained command | Result | Status |
|---|---|---|---|
| Capture the authored stream | Task-local probe observe mode, four run directories | Each inspected run had 13 checkpoints, raw slots, and callbacks; the watchdog-enabled result was accepted by the calibrated judge. | Historical PASS; not rerun |
| Exercise same-judge failure controls | Task-local probe controls mode, three control directories | Each inspected set had live positives and nine negative predicates with the expected first diagnostic. | Historical PASS; not rerun |
| Prove adapter-loop liveness | Task-local probe watchdog mode | Same-loop stand-in exited 124 with the internal watchdog marker before the independent outer timeout. | Historical PASS; not rerun |
| Check bounded result and invariants | Task-local probe verify-result mode | The inspected result accepted the latest observation, reported four observations, three control sets, one watchdog stand-in, and unchanged normalized invariants. | Historical PASS; not rerun |

## Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| Phase 39 task-local observation, controls, watchdog, and result check | Task-local probe observe, controls, watchdog, and verify-result modes | Prior verification inspected the retained outputs and manifests. The task-local files were later removed during cleanup. This refresh did not execute the probe. | Historical evidence reviewed; not rerun |

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PLAY-01 | 39-01-PLAN.md | Localize a recurring black-frame symptom without confusing machine output and host presentation; when it is absent in isolation, record the tested boundary and reversal observation. | ✓ SATISFIED | Bounded authored-path observations and same-judge controls were inspected during the prior verification. Current sources still expose the raw-slot and adapter callback boundaries. The next discriminating observation requires a rights-cleared repeatable occurrence with both callback and frontend presentation results. |

**Orphaned requirements:** None. PLAY-01 is the only requirement declared by the Phase 39 plan and the only requirement mapped to Phase 39 in REQUIREMENTS.md.

### Decision Coverage

The decision-coverage query found no trackable decisions in 39-CONTEXT.md. It returned honored 0, total 0, and no unhonored decisions. This does not affect phase status.

## Test Quality Audit

| Test/evidence source | Linked requirement | Active / skipped | Circular | Assertion level | Verdict |
|---|---|---:|---|---|---|
| Task-local recorder and judge | PLAY-01 | Nine negative predicates in each of three control sets; zero skipped | No — prior verification records that controls used live accepted observations and did not substitute synthetic expected rows for execution evidence | Per-frame values, exact stream counts, and intended failure predicates | Historical PASS; not rerun |
| Task-local SIGALRM watchdog stand-in | PLAY-01 liveness guard | One same-loop hang control; zero skipped | No — prior verification records the stand-in blocking in the measured loop and checking its own timeout marker and status | Exit 124 and marker before outer timeout | Historical PASS; not rerun |

The project-authored marker derivation is suitable for detecting blank frames in this bounded software path. It is not independent console or emulator evidence. No registered test was disabled or added by this phase.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| None | — | No blocker debt marker or user-visible stub found in the current source paths | — | The grep hits for return-null are validation/error and lookup paths; they do not represent empty implementations. |

## Human Verification Required

None for the bounded software-path acceptance. A real frontend, monitor, or physical-console presentation is outside this phase's tested boundary and is not inferred from callback evidence.

## Gaps Summary

No must-have failed. The bounded historical result is non-reproduction for the project-authored Lamp Tone idle stream across guest progress, raw STIC slots, and the project's Libretro-shaped callback. Current source inspection confirms the raw and adapter paths remain connected. The temporary probe outputs are not retained after planned cleanup, so this refresh does not present them as freshly executed. The evidence ends at the adapter callback and makes no claim about a real frontend presentation, physical hardware behavior, hardware accuracy, or agreement with another emulator.

---

_Verified: 2026-12-03T08:46:44Z_  
_Verifier: the agent (gsd-verifier)_

