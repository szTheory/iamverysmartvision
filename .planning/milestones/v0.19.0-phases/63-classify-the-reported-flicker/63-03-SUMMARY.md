---
phase: 63-classify-the-reported-flicker
plan: 03
subsystem: testing
tags: [libretro-shim, host-adapter, pixel-equality, f-s1, same-judge-control]

requires:
  - phase: 63-classify-the-reported-flicker
    plan: 01
    provides: the authored steady idle stream and its registry rows this plan reuses as the delivery substrate
provides:
  - tests/host/ivs_host_harness.c --expect-frame <path> and --flip-pixel <path> <frame> <x> <y> modes with one shared bounded F-S1 parser and delivery counters
  - runner-process.host.delivery-1to1: every delivered XRGB word of all 13 frames equals the hand-derived F-S1 plane through ivs_frameppm_palette
  - runner-process.judge.host-delivery-1to1: the same equality fails at exactly frame 6, x 51, y 35 (plane index 1 vs shifted index 2)
  - runner-process.judge.host-delivery-malformed-plane: a corrupted plane is refused with the named frame-plane line and exit 1
affects: [63-04, 63-05]

actuals:
  tokens: 3710
  tasks: 2
  commits: 2
  plan_head_before: 728f1723
  plan_head_after: 0d24ea09

tech-stack:
  added: []
  patterns:
    - "The equality judge is proven able to fail by shifting exactly one coordinate's expected index by (index + 1) % 16, so palette membership still passes and only equality fails"
    - "A bounded text parser fails closed: exactly 96 rows, 160 symbols of 0-9A-F with a required cut-off '-', and a named fail line on any deviation"

key-files:
  created: []
  modified:
    - tests/host/ivs_host_harness.c
    - tests/runner-process-tap.sh
    - data/expected/tests/runner-process.ids

key-decisions:
  - "Both equality modes take the plane PATH (not a repo-relative literal) and the same empty-poll drive, so a scratch cwd cannot break resolution and the six-event pass script never reaches the idle stream."
  - "Frame 0 (display-off) is compared against index 0 at every position; frames 1-12 use the F-S1 index; the 160th cut-off symbol is required and never compared, so the published width stays 159."
  - "The equality verdict (delivery.equal) is printed only after host.frames == 13 is required, so a run that delivered nothing cannot pass on a comparison of nothing."

patterns-established:
  - "Adapter-fidelity proof: compare the delivered XRGB words against ivs_frameppm_palette of the expected INDEX8 plane, distinct from rendering correctness."
  - "Same-judge control by single-coordinate shift, mirroring the palette-membership loop so failure is attributable to equality alone."

requirements-completed: [FLK-03]

coverage:
  - id: D1
    description: "The host harness compares every delivered XRGB word for all 13 frames against ivs_frameppm_palette of the F-S1 plane (frame 0 all-zero, frames 1-12 F-S1) and requires 13 callbacks before reporting equality."
    requirement: FLK-03
    verification:
      - kind: integration
        ref: "IVS_TEST_OUT_DIR=build/dev/runner ctest --preset dev -R '^runner-process$' (runner-process.host.delivery-1to1: frames 13, delivery.frames 13, delivery.checked 13, delivery.equal 1)"
        status: pass
    human_judgment: false
  - id: D2
    description: "A first mismatch reports frame/x/y/index/expected/got and exits nonzero; the --flip-pixel control fails at exactly frame 6, x 51, y 35 while palette membership passes."
    requirement: FLK-03
    verification:
      - kind: integration
        ref: "runner-process.judge.host-delivery-1to1 (fail delivery.mismatch frame 6 x 51 y 35 index 1 expected aa2222 got 2222aa, exit 1)"
        status: pass
    human_judgment: false
  - id: D3
    description: "A truncated or corrupted expected plane is refused with the named frame-plane fail line and exit 1, not accepted and not failing for another reason."
    requirement: FLK-03
    verification:
      - kind: integration
        ref: "runner-process.judge.host-delivery-malformed-plane (a copy of F-S1 with one plane-row symbol removed: fail frame-plane, exit 1)"
        status: pass
    human_judgment: false
---

# Phase 63 Plan 03: Core-to-Host 1:1 Delivery Summary

One-liner: the host harness now compares every delivered XRGB word of the steady Lamp Tone idle stream for all 13 frames against the hand-derived F-S1 plane through the one project palette, and a committed same-judge control proves that equality can fail at a named coordinate.

## Objective

Prove one-to-one core-to-host delivery over the existing steady Lamp Tone idle stream: every delivered frame and pixel equals the hand-derived F-S1 plane through the project palette, and a committed flip control proves the equality judge can fail at a named coordinate. This localizes any future flicker to the host adapter when the core side is independently steady (FLK-03, D-103). It is adapter fidelity (INDEX8 plane to callback XRGB), not rendering correctness.

## Tasks

### Task 1 — --expect-frame and the 13-frame F-S1 equality

- Added `HARNESS_MODE_EXPECT` and a bounded F-S1 parser (`parse_expected_plane`) over a shared `read_path` helper: skip to the line `plane`, require exactly 96 rows, each 160 symbols of `0-9A-F` with the last a required `-`, store the first 159 hex digits as palette indices. Any deviation is `fail frame-plane` and exit 1.
- In `on_video`, after the existing palette-membership loop, compared each delivered word against `ivs_frameppm_palette(expected index)`: index 0 at every position for frame 0, the F-S1 symbol for frames 1-12. First mismatch reports `delivery.mismatch frame <f> x <x> y <y> index <i> expected <e> got <g>` and exits 1.
- Shared the empty-poll drive and the zero-events check with the equality mode, so the pass script's six events never reach the idle stream.
- Added `runner-process.host.delivery-1to1` (requires frames 13, delivery.frames 13, delivery.checked 13, delivery.equal 1) and `runner-process.judge.host-delivery-malformed-plane` (corrupted copy refused) to `tests/runner-process-tap.sh`, with both ids registered.

### Task 2 — --flip-pixel same-judge control and its case

- Wired `HARNESS_MODE_FLIP` (`--flip-pixel <path> <frame> <x> <y>`): the same shared parser and empty drive, the same empty-input path, but at exactly the named coordinate the expected index becomes `(plane index + 1) % 16`. Palette membership is still evaluated on the real delivered word, so it passes and only the equality judge fails. Coordinate range is validated (frame 1-12, x 0-158, y 0-95) as a usage refusal.
- Added `runner-process.judge.host-delivery-1to1`: run `--flip-pixel "$root/data/video/frames/F-S1.frame" 6 51 35`, require a nonzero exit with `fail delivery.mismatch frame 6 x 51 y 35 index 1 expected <e> got <g>`; an exit 0 is judge-vacuous and a failure elsewhere is judge-wrong-reason. Registered the id.

## Verification

- `IVS_TEST_OUT_DIR=build/dev/runner ctest --preset dev -R '^runner-process$'` — passed (22nd test, ~44 s), all three new ids emitted `ok` (#152, #153, #154), `failed=0`.
- `ctest --preset dev -R '^(harness|asm|pack)$'` — passed.
- The flip run directly: `fail delivery.mismatch frame 6 x 51 y 35 index 1 expected aa2222 got 2222aa`, exit 1 (palette membership passed, equality failed at exactly the named seat).
- The malformed run directly: `fail frame-plane a plane row does not hold 160 symbols`, exit 1.

## Deviations from Plan

### Auto-fixed Issues

None.

### Process notes

- **Flip mode folded into Task 1's commit.** The plan asked Task 1 to declare `HARNESS_MODE_FLIP` and Task 2 to wire it. The flip parser/equality was implemented together with `--expect-frame` (one shared code path) and committed in Task 1; Task 2's commit adds only the tap case and the id. The final state matches the plan's artifacts: both modes, three cases, three ids. No file was left uncommitted.

## Threat Flags

None — the harness reads only the project's own lamp-tone.ivsc, boot-stub-2.exec, zero GROM and F-S1; it opens no owner image, host clock, window or presentation path (T-63-07/08/09 mitigated by the bounded parser and the single-coordinate shift).

## Self-Check: PASSED

- FOUND: tests/host/ivs_host_harness.c (--expect-frame, --flip-pixel)
- FOUND: tests/runner-process-tap.sh (three host cases)
- FOUND: data/expected/tests/runner-process.ids (three ids)
- FOUND: commit 2f0b7521 (Task 1)
- FOUND: commit 0d24ea09 (Task 2)
