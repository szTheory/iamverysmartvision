# Phase 56 feasibility oracle

**Status:** frozen before the first positive module session
**Frozen from commit:** `2e298461e4ff43a938a38cd3822a20b3a0432251`
**Profile:** `intv-2609-ntsc-family-p1`
**Observation boundary:** ordinary dynamic-module load; input/video/PCM public callbacks only

## Build and input identities

The tested base is the committed phase branch at the frozen commit above. The build
used a disposable Ninja tree with the `dev` preset values (`Debug`, `-O1 -g`,
`IVS_SAN=ON`, `IVS_WERROR=ON`, `IVS_FAULT_CONTROLS=ON`, install libdir `lib`):

```sh
cmake -S . -B "$phase56_scratch/build" -G Ninja \
  -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_C_FLAGS_DEBUG='-O1 -g' -DIVS_SAN=ON -DIVS_WERROR=ON \
  -DIVS_FAULT_CONTROLS=ON
cmake --build "$phase56_scratch/build" \
  --target ivs_retro_libretro ivs_libretro_probe ivs_images --parallel 4
```

The registered `runner-process` CTest command resolves target paths from this
tree. The dynamic build-only module is
`host/ivs_retro_libretro.dylib` (SHA-256
`9950acccbe2458153b1a324d89f1c070092837f7d5843f4c625091c110c249f0`); the
existing frontend probe is `tests/ivs_libretro_probe` (SHA-256
`85e2dcf808de2193823a3f57113a9458581a6e1b3ae3b3189fdd99b9cc375e75`). The
manifested build-only content is `images/beacon-catch.ivsc` (SHA-256
`53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0`) and the
synthetic `images/boot-stub-2.exec` (SHA-256
`a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660`). No
rights-bearing firmware or media is used.

Manifest inputs and source identities:

| Input | SHA-256 |
|---|---|
| `fixtures/FX-beacon-catch-1/manifest.json` | `748ef9d91ab7d5d4d951ebc2f31fa4161321e479b1cc86e67267b04e2c69625c` |
| `fixtures/FX-beacon-catch-1/beacon-catch.asm` | `3e4ea43f4310a9db541d9be4a69e0ed47c4c5ba1fdf8de7c5eb955f244b9f4dc` |
| `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | `8645a43a940305f3bab6ce26ca2168e85ba03a0b03d5bf2feeb9a786c41580ca` |
| `fixtures/FX-beacon-catch-scenario-1/manifest.json` | `05aa55d3492d63f4d6876977c04d3ceabef0347b94db94f8890a6ec8a006dee0` |
| `data/scenarios/beacon-catch-objective.ivss` | `632fb4103c0a26838aa652867bb1405d52b1240ad2f23510d13b9d8fc4b06dfd` |
| `fixtures/FX-boot-stub-2/manifest.json` | `0d058568fa4e2af7011bb57c6dfc449d2fe5b8600c0d3a2188b012fb63ce3690` |
| `fixtures/FX-boot-stub-2/boot-stub-2.asm` | `6453b3e688237e2a3c8081cb3c4fe3c25b4b7344042b760c88a2bb6f2369b67b` |
| `fixtures/FX-boot-stub-2/boot-stub-2.listing.txt` | `7dcc555283a7ea01afd98f8a5df3b400b337409d1a939d175c5eceed3d1e50cf` |
| `data/profiles/intv-2609-ntsc-family-p1.json` | `40804196534844d264d0bbd3fc967ac8f3ce62a63c880b018ad2bbfec4dd94fc` |
| `host/libretro/ivs_libretro.c` | `8dec49d6a0624716acbf19626e52605b10c30553daf3d68a975b1d0b8b3a617a` |
| `runner/frame_export.c` | `d4ac03783e820f7fee74e7a66e66669f8121ec5d5c155efbbabe7b122a9c8419` |
| `tools/pcm/ivs_refpcm.c` | `6e3fe064d7dbd45fc5890b0e56913d8a50bdac8e853f1bf9a1a07cee0b217dd6` |

The module runs with a non-null ordinary `.ivsc` path and the fake frontend's
system-directory callback. A private scratch system directory contains only the
generated synthetic `exec.bin`; the missing optional `grom.bin` is supplied by
the module as its documented in-memory zero GROM. The call order is callback
registration, XRGB8888 acceptance, ordinary `retro_load_game`, bounded runs,
`retro_unload_game`, `retro_deinit`, and `dlclose`. Loading powers on/resets the
machine. A separate `retro_reset` is available only while loaded and resets
machine time, pending input, and the PCM converter; the schedule below begins
immediately after ordinary load. Missing content/system paths and an unsupported
pixel format are named load refusals, and any refusal in these sessions is an
infrastructure failure. The module exposes no memory view (`retro_get_memory_data`
is null and `retro_get_memory_size` is zero); the probe does not call RAM,
debug, serialization, or internal-core APIs.

## Frame and input schedule

The selected profile has 59,736 master ticks per frame, 4 ticks per CPU cycle,
16 ticks per PSG sample, and frame phase 0. Power-on resets machine time and
STIC frame index to zero. `retro_run` samples input at its current `time_ticks`,
sets the target one frame ahead, and requests `IVS_RUN_F_STOP_ON_FRAME`; the
next frame event therefore ends the call. Starting at tick 0, each call emits
exactly one completed slot. The first call emits startup frame slot 0 at tick
59,736; it is not a separate callback before the schedule. Run-call ordinal and
zero-based slot index are the same for all eight calls. Slot `n` ends at
`(n + 1) × 59,736`; no call after ordinal 7 is allowed.

The frontend offers the profile's neutral/rest state except for the presses
below. `KEY_3` maps to joypad A (id 8), and `KEY_9` maps to joypad L3 (id 14).
The adapter polls once at the start of every run and queries two analog axes
plus 15 mapped joypad buttons (17 input-state calls per run). Only changed
controller words create scheduled events. The rows are zero-based:

| `retro_run` ordinal | Input sampled at call start | Call end / slot | Guest-side boundary |
|---:|---|---:|---|
| 0 | tick 0, neutral | S1 = 59,736 / slot 0 | Startup slot; no objective evidence |
| 1 | S1 = 59,736, KEY_3 down | S2 = 119,472 / slot 1 | S2 reads KEY_3; catcher selects lane 1 |
| 2 | S2 = 119,472, KEY_3 released | S3 = 179,208 / slot 2 | Neutral preserves catcher; phase 3 turns beacon to lane 1 |
| 3 | S3 = 179,208, KEY_9 down | S4 = 238,944 / slot 3 | S4 reads fresh KEY_9 after the S3 beacon turn |
| 4 | S4 = 238,944, KEY_9 released | S5 = 298,680 / slot 4 | Score remains once-only; release closes the edge |
| 5 | S5 = 298,680, neutral | S6 = 358,416 / slot 5 | Tone remains in its source-derived window |
| 6 | S6 = 358,416, neutral | S7 = 418,152 / slot 6 | Tone remains within its source-derived window |
| 7 | S7 = 418,152, neutral | S8 = 477,888 / slot 7 | Tone expires by tick 418,748; final bounded state and score marker |

This schedule shifts the authored IVSS changes to the preceding available
`retro_run` boundaries without changing which guest service consumes each
transition: KEY_3 is offered after S1 and read at S2; KEY_9 is offered after
the S3 lane turn and read at S4. KEY_9 is released at S4 after that fresh press
has been consumed. The schedule is fixed for every mode except suppressed
action, which keeps the KEY_3 press/release and offers neutral at ordinals 3–4.

## Callback cardinality and video predicates

Every session is bounded to eight `retro_run` calls. At each call, the expected
order is one input poll and its state queries, one video refresh, and one audio
batch callback. The video callback must provide non-null XRGB8888 data at
159 × 96 pixels with pitch 636 bytes (`159 × 4`); each dimension, pitch, and
extent is checked before indexing. The adapter delivers one slot per completed
frame, converts palette entries through the shared `runner/frame_export.c`
palette, and uses `0x00RRGGBB` words.

The source-authored frame assertions and shared palette produce these exact
pixel expectations; callback/slot ordinals are zero-based:

| Slot | Pixel | Palette index | Expected XRGB8888 |
|---:|---|---:|---:|
| 1 | beacon top `(91,48)` | 5 | `0x0022AAAA` |
| 1 | catcher top `(35,48)` | 4 | `0x00228822` |
| 2 | catcher bottom `(35,64)` | 4 | `0x00228822` |
| 2 | beacon top `(91,48)` | 5 | `0x0022AAAA` |
| 3 | beacon bottom `(91,64)` | 5 | `0x0022AAAA` |
| 3 | score cell `(123,24)` before score display | 0 | `0x00000000` |
| 7 | score cell `(123,24)` | 6 | `0x00AA22AA` |

The early movement predicate requires the bottom marker at slot 3. The later
score predicate requires palette index 6 at the score cell in slot 7. The
pre-existing source scenario checks the same frame-1/frame-2 movement and
frame-7 score coordinates. Callback counts,
geometry, offered inputs, and run counts establish liveness/schedule only; they
cannot satisfy either objective predicate.

## PCM conversion and tone predicate

The adapter emits the PSG stream through the shared integer `ivs_refpcm`
converter at 48,000 Hz. For this profile, a core level cell is 16 ticks ×
48,000 units and each output window is 3,579,545 units. An output sample `j`
covers `[j × 3,579,545 / 48,000, (j + 1) × 3,579,545 / 48,000)` master ticks.
The converter begins with its implicit silent cell, rounds the box-filter result
half-up, applies the specified carried DC recurrence with coefficient
32763/32768, and retains that state across calls. The module duplicates each
mono output sample into equal left/right stereo values and calls the batch
callback once with the produced frame count; if a feed produces zero, the
adapter returns successfully without invoking the callback. This schedule
predeclares no zero-output batch.

At call end `k × 59,736`, the PSG has emitted `floor(k × 59,736 / 16)` level
cells. Including the initial silent cell, the converter has completed 801 × k
output windows. Therefore each call produces exactly 801 stereo frames, with
these global sample ranges:

| Run ordinal | Core level cells | PCM frames | Global PCM indices |
|---:|---:|---:|---|
| 0 | 3,733 | 801 | 0–800 |
| 1 | 3,734 | 801 | 801–1,601 |
| 2 | 3,733 | 801 | 1,602–2,402 |
| 3 | 3,734 | 801 | 2,403–3,203 |
| 4 | 3,733 | 801 | 3,204–4,004 |
| 5 | 3,734 | 801 | 4,005–4,805 |
| 6 | 3,733 | 801 | 4,806–5,606 |
| 7 | 3,734 | 801 | 5,607–6,407 |

The guest writes fixed amplitude 15 to channel C after scoring and disables
the tone at the source-derived end of its three-frame window. Mixer `0x0038`
enables tone C. With sample period 16 ticks, period-zero 4096, and fine-C period
16 installed before the first tone edge, the first edge is step 4096 (65,536
ticks), followed by an edge every 16 steps (256 ticks). The source-derived PSG
level is C=15 at tick 320,000 and C=0 at 320,256; the amplitude write occurs
after S4=238,944 and no later than 240,584, and shutoff is no later than
418,748. The selected output windows are well inside those intervals and are
produced in zero-based run ordinal 5:

| PCM index | Stereo frame offset in call 5 | Exact time interval (ticks) | Source level interval | Predicted mono output range |
|---:|---:|---|---|---:|
| 4,292 | 287 | `[320070.982, 320145.556)` | C=15 | 8,838–8,858 |
| 4,295 | 290 | `[320294.703, 320369.278)` | C=0 | −1,167 to −1,147 |

These ranges come from the converter's source algorithm, not a captured module
output: the DC state was simulated from reset while sweeping every 4-tick
score-write start from 238,944 through 240,584, then applying the tone's
source-derived phase. The judge allows ±100 around the swept extrema:
`pcm[4292]` must be 8,738–8,958 and `pcm[4295]` must be −1,267 to −1,047;
both stereo channels must match exactly. In the same call, batch size must be
801 and the global sample range 4,005–4,805. Before score onset, `pcm[3190]`
is exactly zero. All PCM samples are collected/validated before observer-side
blanking; counts and callback delivery remain independent of content.

## Frozen session matrix

All sessions use a fresh child process, dynamic module handle, machine load,
input/callback state, and bounded schedule. The same comparator reports offered
input, input callback delivery, run calls, video callback geometry/content,
and PCM callback cardinality/content as separate fields. The fixed child
watchdog is 15 seconds (at most the existing `runner-process` default of 60
seconds); it must arm before a run, write its timeout marker before TERM, and be
stopped and reaped after the child. Watchdog self-control is required before
the positive command. Any timeout, unarmed watchdog, crash, load refusal,
malformed receipt, incomplete callback, invalid geometry/size, or unexpected
callback count is infrastructure failure.

| Mode | Cartridge and schedule | Required independent observations | Expected judge result |
|---|---|---|---|
| `positive` | Manifested original image; schedule above | 8 input polls/runs/video callbacks/audio batches; video liveness; slot-3 movement; slot-7 score pixel; PCM indices 4,292 and 4,295 in range | Accept all objective predicates |
| `suppressed-action` | Original image; KEY_3 as above; KEY_9 withheld (neutral at ordinals 3–4) | Input delivery and callbacks live; slot-3 movement passes; score pixel and score-tone content absent | Reject score objective while earlier movement remains live |
| `beacon-stall` | Scratch-only `beacon-frozen` source variant: at `beacon_to_bottom:`, replace the unique `MVII #1, R2` with `CLRR R2`; offer the positive schedule | Input delivery, run calls and callbacks live; slot-3 bottom marker absent and top marker remains; record later score/audio fields separately | Reject first at the earlier movement predicate, before score is considered |
| `video-blank` | Original image and positive schedule; after real callback validation/counting, blank only the observer's recorded video payload | All delivery counts live; video content predicates fail; PCM score signature still passes | Reject video content only |
| `audio-blank` | Original image and positive schedule; after real callback validation/counting, blank only the observer's recorded PCM payload | All delivery counts live; video movement/score predicates pass; PCM signature fails | Reject audio content only |

The source mutation is the existing unique `beacon-frozen` recipe from
`tests/runner-process-tap.sh`; it keeps guest execution, input, and callbacks
live while holding the beacon in lane 0. It replaces the unobservable hidden
`V_PROGRESS` counter mutation. No RAM/debug interface, real media, recurring
test source, or production source is used. The positive is the only module
session permitted before this file's commit and digest are bound into the
feasibility record; the four controls run only after a positive pass.

## Source references

- Adapter lifecycle, sampling, frame target, output callbacks, and memory API:
  `host/libretro/ivs_libretro.c` (`retro_load_game`, `retro_reset`, `retro_run`,
  `lr_deliver_video`, `lr_deliver_audio`, `retro_get_memory_data/size`) and
  `host/libretro/ivs_libretro.h`.
- Frame reset/event/index/slot semantics: `core/src/machine/machine_run.c`,
  `core/src/stic/stic.h`, `core/src/stic/stic_frame.c`,
  `core/src/stic/stic_events.c`, and `core/include/ivs/ivs_run.h`.
- Input mapping: `data/expected/libretro-input.ids` and
  `data/expected/input-bits.ids`.
- Guest service, KEY_3/KEY_9 edges, beacon lane turn, score marker, and tone:
  `fixtures/FX-beacon-catch-1/beacon-catch.asm` and its manifested listing.
- Authored scenario timing and pixel/PSG expectations:
  `data/scenarios/beacon-catch-objective.ivss`.
- Profile clock, frame phase, video geometry, and PSG parameters:
  `data/profiles/intv-2609-ntsc-family-p1.json`.
- XRGB palette: `runner/frame_export.c`; PCM algorithm and DAC table:
  `tools/pcm/ivs_refpcm.h` and `tools/pcm/ivs_refpcm.c`.
- Build-only dynamic-module target and manifest recipes:
  `host/CMakeLists.txt`, `tools/pack/CMakeLists.txt`, and the fixture manifests
  listed above.
