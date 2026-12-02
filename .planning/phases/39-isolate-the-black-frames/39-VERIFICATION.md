---
phase: 39-isolate-the-black-frames
verified: 2026-12-02T23:12:41Z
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
covered_digest: "v4:sha256:864d56aa6457119c7ffe6aac5dafefaf65f68d9e9a513aa3bf4ea01584550e27"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: "5/5 must-haves verified"
  gaps_closed:
    - "The adapter recorder now bounds its exact 13-call retro_run loop with SIGALRM; the same-loop hang stand-in exited 124 with the watchdog marker before the outer five-second KILL timeout."
  gaps_remaining: []
  regressions: []
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
---

# Phase 39: Isolate the Black Frames Verification Report

**Phase Goal:** Determine whether one bounded intermittent black-frame symptom occurs in raw machine output or only in host presentation, and record the smallest supported cause without widening the fix.

**Verified:** 2026-12-02T23:12:41Z  
**Status:** passed  
**Re-verification:** Yes — after the watchdog follow-up

## Goal Achievement

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A bounded 13-frame authored run records guest progress, raw frame metadata/pixels, and adapter callback observations at matching frame ordinals. | ✓ VERIFIED | Four retained `run.*` directories each contain 13 guest checkpoints, 13 raw slots, and 13 callbacks. The fresh watchdog-enabled `run.el7oym/observations.tsv` records target/sample ticks, raw event tick/index/display, raw markers, callback ordinal/drive call/layout, and converted markers. The raw slots are 198,848 bytes and callbacks are 794,056 bytes. Runner and callback streams come from equivalent deterministic executions and are joined by ordinal after each stream has exactly 13 records; they are not a simultaneous capture from one execution. |
| 2 | Callback pixels are copied during callback delivery, and ordinal comparison waits until the progress, raw-slot, and callback counts each equal 13. | ✓ VERIFIED | `capture.c` validates pointer, dimensions, and byte pitch, then copies rows inside `on_video`; `judge.c` rejects mismatched raw, progress, or callback counts before ordinal comparison. The fresh live callback output contains 13 copied records. This establishes the authored adapter boundary only. |
| 3 | One judge accepts the live stream and rejects missing, blank, frozen, or altered observations for the intended predicates. | ✓ VERIFIED | Three same-judge control sets each use a live accepted stream for positive-before/after rows. All nine negative cases per set fail with the intended predicate: missing/all-missing/truncated raw slots, blank active raw plane, flipped display flag, frozen guest counter, missing callback, altered callback marker, and invalid pitch with an absent pointer. |
| 4 | The outcome records either a reproduced cause with pre-fix evidence or bounded non-reproduction with the tested boundary and a concrete reversal observation. | ✓ VERIFIED | The retained report identifies the project-authored idle scenario, profile, runner/raw and adapter callback boundaries, and records no mismatch across the 13-frame path. It names a rights-cleared repeatable occurrence with the callback receipt and same-occurrence frontend presentation result as the next discriminating observation. It does not claim a real frontend displayed the callback. |
| 5 | If a CP-1610 instruction-sequence fault reproduces, its independently derived red vector is committed alone before the fix and is an ancestor of the fix. | ✓ VERIFIED — condition not triggered | No CP-1610 instruction-sequence fault reproduced in the bounded authored path, so no vector or fix was required. The phase delta from the recorded source baseline contains planning records only; no CPU or adapter implementation change was made. |
| 6 | The recorder’s 13-call adapter loop has a liveness guard, and a stand-in proves that the internal guard fires before the outer process timeout. | ✓ VERIFIED | `capture.c` arms a 10-second SIGALRM around the exact 13-call loop; the stand-in blocks in that same loop under a one-second alarm. `controls.watchdog.txehf8/result.txt` records exit 124, and `stderr.txt` contains `capture-watchdog-expired`; `probe.sh` supplied an independent `timeout --signal=KILL 5s` outer bound. The terminal watchdog ledger row is `pass`, exit 124. |

**Score:** 6/6 truths verified (0 present, behavior-unverified).

## Evidence Reviewed

The retained task evidence is under `/private/tmp/ivs-v0.9.0-autonomous.zWLyTp/phase39/`. I inspected the updated `probe.sh`, `capture.c`, and `judge.c`, all four `run.*` directories, all three `controls.*` directories, the watchdog control, manifests, ledger, and final verification records. I did not execute a new probe or test, per the explicit verification instruction.

- All eight run/control/watchdog `manifest.sha256` files passed `shasum -a 256 -c` during this review.
- All four raw-slot captures have SHA-256 `59292f6e66ea44325f19379a00c3de37270964501bf2d66c4302beed1a577a94`; all four callback captures have SHA-256 `f8c3ed75c5aa7c6cacc3b75dd62829ae0dffbbc1cc594012a085b9b6cca3b5b5`. The source IVSS digest in each run is `d5c5c4f90aafb577ddbe0f5475d391c0c1dcf60d8e22c2be653f9a262bc99462`.
- In the accepted run, guest samples at `10,000 + 59,736k` targeted ticks were observed at ticks 10,024 through 726,860. Raw frame slots have indices 0–12 and event ticks 59,736 through 776,568. Frame 0 is undisplayed with zero-valued marker probes; frames 1–12 are displayed, show progress counter 1–12, and contain the expected two nonzero raw marker pixels and converted adapter pixels at every row.
- The run report records `outcome pass`, `exit.code 0`, 13 video frames, and the expected 159×96 geometry. The fake frontend selected XRGB8888, declined duplicate frames, and the module log records the absent on-disk GROM and in-memory zero-GROM substitution.
- The raw marker expectations are supported by the pre-existing authored idle scenario and F-S1 derivation. They are suitable to detect an active blank frame in this scoped test; agreement between this project core and its adapter is not independent hardware-accuracy evidence.

### First-run calibration and record caveats

The first run's original `observations.tsv` predates the judge calibration: it lacks the separate target-tick column, and its original verdict compared sample tick 10,024 directly to target tick 10,000. The retained `judge-rechecks.tsv` records that immutable run as accepted with the calibrated judge. Its raw slots, runner report, and callback bytes hash-match the later accepted runs, so the initial false deviation does not change the bounded finding. The original TSV remains in its original format and is not treated as calibrated output.

`evidence/runs.tsv` still contains two malformed/orphan rows (a timestamp-only started row and a hash-only terminal row). The four named observation runs, three control sets, and watchdog stand-in have valid terminal records; every run/control directory has a validating manifest. The ledger remains imperfect, but these rows do not erase or alter the underlying evidence.

The final invariant comparison has an empty normalized diff. The only post-baseline tracked additions recorded by the task evidence are `39-01-SUMMARY.md` and `39-SECURITY.md`; no paths were removed. The original and follow-up invariant-content hashes match (`4f73494b6de66bdb3827e8aa189c69aa9d18533cdb20ee4b952d96f0ae8c63ad`). The saved final judge output accepts `run.el7oym`; the final result record and ledger show four observations, three passing control sets, and one passing watchdog stand-in.

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `.planning/phases/39-isolate-the-black-frames/39-01-SUMMARY.md` | Bounded PLAY-01 finding and evidence limits | ✓ VERIFIED | Substantive summary; its claims were checked against the retained captures, manifests, controls, task-local C sources, and project source. |
| `/private/tmp/ivs-v0.9.0-autonomous.zWLyTp/phase39/probe.sh`, `capture.c`, `judge.c` | Task-local capture, decoder, and same-judge controls | ✓ VERIFIED | Non-stub source implements bounded runner capture, callback snapshotting, exact count gates, per-frame assertions, and negative controls. It remains outside tracked project paths. |
| `evidence/run.*`, `evidence/controls.*`, and watchdog control | Captures, reports, hashes, negative controls, and liveness result | ✓ VERIFIED | Four run manifests, three control manifests, and one watchdog manifest validate; raw and callback files have the expected complete sizes and repeatable hashes. |

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `data/scenarios/demo-lamp-tone-idle.ivss` | `runner/main.c` | IVSS checkpoint derivative and bounded `--video-raw` | WIRED | The task script derives the temporary scenario from the tracked IVSS and invokes the built `ivs-run` with it. `runner/main.c` loads/parses the supplied scenario and writes raw slots through `--video-raw`; the retained IVSR identifies `demo-lamp-tone-idle` and reports 13 frames. The generic key-link query did not find a literal source reference, so this link was verified by direct source and execution trace. |
| `core/src/stic/stic_frame.c` | `host/libretro/ivs_libretro.c` | Indexed frame slot and XRGB8888 conversion to callback | WIRED | STIC delivery writes the tick/index/geometry/display header and raw plane. The adapter consumes each slot, converts palette indices to XRGB8888, and calls `video_refresh`; the fake frontend captured each callback's dimensions, pitch, ordinal, and pixels. The callback exposes no frame tick/index, so the report uses ordinal pairing only after exact counts. |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| `raw.ivsr` | Guest memory and sample tick | Live runner execution of the derived authored IVSS | Yes — per-step values and `got` fields are emitted by the run | ✓ FLOWING |
| `raw-slots.bin` | Slot tick/index/display and indexed pixels | Core STIC delivery through runner `--video-raw` | Yes — 13 complete, bounded slots from the runner | ✓ FLOWING |
| `callbacks.bin` | Copied XRGB8888 pixels and callback layout | Live project Libretro-shaped module callbacks | Yes — 13 callbacks captured during `retro_run` calls | ✓ FLOWING |

## Behavioral Spot-Checks

No new behavioral command was run during this review, as instructed. These rows describe the retained execution evidence, not a fresh verifier run.

| Behavior | Retained command | Result | Status |
|---|---|---|---|
| Capture the authored stream | `probe.sh observe` (four run directories) | Each run has 13 checkpoints, 13 raw slots, and 13 copied callbacks; the final run with the watchdog-enabled recorder is accepted by the calibrated judge. | Retained PASS; not re-run |
| Exercise same-judge failure controls | `probe.sh controls` (three control directories) | Each set has a live positive before/after and nine negative predicates that fail with the expected first diagnostic. | Retained PASS; not re-run |
| Prove adapter-loop liveness | `probe.sh watchdog` | Same-loop hang stand-in exits 124 with the internal marker before the independent five-second KILL timeout. | Retained PASS; not re-run |
| Check final bounded outcome and invariants | `probe.sh verify-result` | The final record accepts the latest run and reports four observations, three control sets, one watchdog stand-in, and unchanged normalized invariants. | Retained PASS; not re-run |

## Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| Phase 39 task-local observation, controls, watchdog, and result check | `probe.sh observe`, `probe.sh controls`, `probe.sh watchdog`, `probe.sh verify-result` | Retained outputs and direct capture/control files reviewed; all eight manifests independently checked in this review. No probe was re-executed under the explicit no-new-probes instruction. | Historical evidence reviewed; not re-run |

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PLAY-01 | `39-01-PLAN.md` | Localize a recurring black-frame symptom without confusing machine output and host presentation; if absent, preserve tested boundary and reversal evidence. | ✓ SATISFIED | Four authored-path runs, per-frame raw/progress/callback records, three same-judge control sets with nine negative cases each, a verified callback-loop watchdog, and a concrete same-occurrence callback/frontend reversal observation. No owner or commercial image was used. |

**Orphaned requirements:** None. PLAY-01 is the only requirement mapped to Phase 39.

### Decision Coverage

The decision-coverage query found no trackable decisions in `39-CONTEXT.md`; it returned `honored: 0`, `total: 0`, `not_honored: []`. This check does not affect the phase status.

## Test Quality Audit

| Test/evidence source | Linked requirement | Active / skipped | Circular | Assertion level | Verdict |
|---|---|---:|---|---|---|
| Task-local C capture and judge | PLAY-01 | 9 negative controls in each of 3 sets; 0 skipped | No — live captures are judged against the prior scenario/derivation markers; synthetic expected rows are not used by the retained control sets, which name live runs as their source. | Per-frame value and failure-predicate assertions | PASS on retained outputs; not re-run |
| Task-local SIGALRM watchdog stand-in | PLAY-01 liveness guard | 1 same-loop hang control; 0 skipped | No — the stand-in enters the same loop as the measured adapter calls, and the task harness checks its internal exit marker and status. | Exit 124 and watchdog marker before outer KILL timeout | PASS on retained output; not re-run |

The marker oracle is a project-authored derivation, not an independent console or emulator oracle. That is adequate for detecting blank frames in this authored software path, but it cannot establish hardware accuracy or downstream display behavior. No registered test was disabled or added by this phase.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| `evidence/runs.tsv` | 3, 5 | Malformed/orphan audit rows | Warning | The four observation runs, three control sets, watchdog record, and all eight directory manifests remain intact; the append-only ledger is less clean than the individual evidence directories. |

No unreferenced `TBD`, `FIXME`, or `XXX` debt markers, empty implementations, or placeholder implementations were found in the phase summary or task-local probe/judge sources. The temporary C files are not tracked implementation files.

## Human Verification Required

None for this phase's bounded software-path acceptance. The evidence stops at the project adapter callback by design; it does not establish what a real frontend, monitor, or physical console presented. A later frontend-specific report needs a rights-cleared, repeatable occurrence with both the callback receipt and the corresponding presentation result for that same occurrence.

## Gaps Summary

No must-have failed. The bounded result is non-reproduction for the project-authored Lamp Tone idle stream across guest progress, raw STIC slots, and the project's Libretro-shaped callback. The watchdog warning from the first review is resolved by the 10-second recorder alarm and same-loop stand-in; the malformed/orphan ledger rows remain a nonblocking evidence-hygiene warning. The evidence ends at the authored adapter callback and makes no claim about real frontend presentation or physical hardware behavior.

---

_Verified: 2026-12-02T23:12:41Z_  
_Verifier: the agent (gsd-verifier)_
