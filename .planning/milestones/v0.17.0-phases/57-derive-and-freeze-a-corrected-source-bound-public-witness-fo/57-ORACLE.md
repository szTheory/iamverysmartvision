# Phase 57 feasibility oracle

**Status:** frozen before the first positive module session
**Derived from commit:** `0a61a742fa99444d38544d7457030a1da83d6a3b`
**Profile:** `intv-2609-ntsc-family-p1`
**Observation boundary:** ordinary dynamic-module load; input, video (XRGB8888) and PCM
public callbacks only. The module exposes no memory view (`retro_get_memory_data` returns
NULL and `retro_get_memory_size` returns zero for every id;
`host/libretro/ivs_libretro.c:1175-1193`). No RAM/debug callback, serialized-state read,
hidden counter, or callback/run/input count is used as objective proof.

Every expected value below is traced to an opened source, listing, IVSS, profile, palette or
converter line. The Phase 56 capture is cited only to explain the prior failure; it never sets
an expected value.

## The derivation in one paragraph

Phase 56's schedule was one `retro_run` call early. The adapter samples input at the start of
`retro_run` and queues an event at that same machine tick
(`host/libretro/ivs_libretro.c:756-787`); the core applies an event before the first CPU unit
whose start tick is at or after the event tick
(`core/src/machine/machine_bound.c:667-671`; `core/src/machine/machine_input.c:218-234`).
The guest's one-service-per-frame ISR is triggered by INTRM at the start of the same frame and
runs within the first few CPU units of the call
(`core/src/stic/stic_events.c:54-73`; `core/src/stic/stic_lines.c:12-43`). An input offered at
run ordinal `k` is therefore consumed by the **frame-k** ISR, not the frame-(k+1) ISR. Phase 56
offered KEY_3 at run 1 and KEY_9 at run 3; both were consumed one frame too early, which erased
the slot-1 catcher-top cell and made the KEY_9 press miss the score comparison. The correction
is the smallest source-consistent shift: offer KEY_3 at run 2 (release at run 3) and KEY_9 at
run 4 (release at run 5), with runs 0, 1, 6 and 7 neutral.

## Authored guest behavior (source and listing)

The program is a one-service-per-frame ISR entered at `$5004`
(`fixtures/FX-beacon-catch-1/beacon-catch.asm:54-56`; listing line 36). Each service writes `R0`
to `$0020`/`$0021`, increments `V_PROGRESS`, counts down a three-frame tone, reads port 0 at
`$01FE`, selects the catcher lane from KEY_1/KEY_3, counts a fresh KEY_9 press, then moves the
beacon on a fixed three-frame phase and redraws the catcher (`beacon-catch.asm:54-196`).

Fixed BACKTAB cells (`beacon-catch.asm:27-32`): `CATCH_TOP $027C` (row 6, column 4),
`CATCH_BOTTOM $02A4` (row 8, column 4), `BEACON_TOP $0283` (row 6, column 11),
`BEACON_BOTTOM $02AB` (row 8, column 11), `SCORE_CELL $024B` (row 3, column 15),
`TITLE_CELL $0218` (row 1, column 4). Init copies 88 glyph words to GRAM at `$3808`, clears
state, sets the initial beacon `(88,48)`, and writes the title and start marker last
(`beacon-catch.asm:198-257`). Init does **not** draw the catcher or beacon; the first ISR does.

Glyph rows are 8x8 with bit 7 leftmost (`beacon-catch.asm:259-272`;
`core/src/stic/stic_cards.c:96-104`). Catcher card 9 row 0 is `$0018` (x offsets 3 and 4);
beacon card 10 row 0 is `$0018`; score card 11 row 0 is `$0018`; title H card 8 row 0 is
`$0082` (x offsets 0 and 6). BACKTAB decode in Foreground/Background mode is `fg = w & 7`,
`card = (w >> 3) & 0x3F`, bit 11 selects GRAM (`core/src/stic/stic_cards.c:6-11,60-68`), so
`$084C` is GRAM card 9 color 4, `$0855` is GRAM card 10 color 5, and `$085E` is GRAM card 11
color 6.

## Frame, slot and input-application semantics

- **Frame length:** `4 ticks/CPU cycle x 57 cycles/scanline x 262 scanlines = 59,736 ticks`
  (`data/profiles/intv-2609-ntsc-family-p1.json:80-82,116-127`; `nominal_frame_ticks` in
  `core/include/ivs/ivs_machine.h`).
- **Slot:** one slot per FRAME_END, written with `tick = E_k` and `index = frames completed
  before this one`; a frame contains the accesses stamped strictly below `E_k`
  (`core/src/stic/stic_frame.c:384-418`).
- **Adapter run:** `retro_run` reads `now`, samples input, sets
  `target = now + 59,736` and `IVS_RUN_F_STOP_ON_FRAME`, runs at most one frame, then delivers
  one video callback and one audio batch (`host/libretro/ivs_libretro.c:735-800`). Run ordinal
  `k` therefore delivers slot `k`; the first call delivers startup slot 0 at tick 59,736.
- **Input application:** the run loop applies every event with `at_tick <= unit_start` before
  that unit (`core/src/machine/machine_bound.c:667-671`;
  `core/src/machine/machine_input.c:218-234`); the adapter queues the event at
  `at_tick = now`, the call's entry tick (`host/libretro/ivs_libretro.c:388-436`).
- **Startup slot 0:** the init copy loop plus fixed init pushes EIS past frame 0's INTRM
  window, so no ISR runs in frame 0 and slot 0 is the display-off border fill (index 0 ->
  `0x00000000`). Slot 0 is a diagnostic only and is **never** an objective predicate.

## Input identities (unambiguous bit and word)

`data/expected/input-bits.ids` gives KEY_3 bit 2 and KEY_9 bit 8 (these are the bit indices
Phase 56 recorded as "masks 02/08"). `data/expected/libretro-input.ids` maps KEY_3 to joypad A
and KEY_9 to joypad L3. The adapter controller word is the bit value itself:
`IVS_CTRL_KEY_3 = 1u << 2 = 0x00000004` and `IVS_CTRL_KEY_9 = 1u << 8 = 0x00000100`.

The guest port byte is the profile's `ground-union` model: idle `$FF` XOR the control's line
mask (`data/profiles/intv-2609-ntsc-family-p1.json` `input.control.key_3` lines `$21`,
`input.control.key_9` lines `$24`, `input.line_model` `ground-union`, `input.line_idle` `$FF`),
so KEY_3 reads `$FF ^ $21 = $DE` and KEY_9 reads `$FF ^ $24 = $DB`, matching
`data/scenarios/beacon-catch-objective.ivss:11-13`.

## Corrected frame-call input schedule (frozen)

Offer each event at the run call that spans the frame whose ISR should consume it. The call
starts are the frame boundaries `S_k = k x 59,736`; the guest-side consumer is the frame-k ISR.
Rows are zero-based; every run is bounded to exactly eight calls.

| Run ordinal | Call start (ticks) | Offered port 0 | Adapter controller word | Guest-side effect |
|---:|---:|---|---:|---|
| 0 | 0 | neutral `$FF` | 0 | init + wait; no ISR; startup slot 0 undrawn |
| 1 | 59,736 | neutral `$FF` | 0 | frame-1 ISR: catcher top (lane 0), beacon top (lane 0) |
| 2 | 119,472 | KEY_3 `$DE` | `0x00000004` | frame-2 ISR: catcher lane 1; erase top, draw bottom |
| 3 | 179,208 | neutral `$FF` | 0 | frame-3 ISR: beacon phase 3 -> lane 1, draw bottom; score still 0 |
| 4 | 238,944 | KEY_9 `$DB` | `0x00000100` | frame-4 ISR: fresh press, catcher=1, beacon=1 -> score `$085E`, tone=3, amp C=15 |
| 5 | 298,680 | neutral `$FF` | 0 | frame-5 ISR: tone 3->2; score persists; PCM 4,292/4,295 witnesses |
| 6 | 358,416 | neutral `$FF` | 0 | frame-6 ISR: tone 2->1; beacon phase 3 -> lane 0, draw top |
| 7 | 418,152 | neutral `$FF` | 0 | frame-7 ISR: tone 1->0 -> amp C=0; final score cell, beacon top, catcher bottom |

This maps the authored IVSS's mid-frame inputs (`KEY_3` at 100,000 -> frame 2; release at
160,000 -> frame 3; `KEY_9` at 220,000 -> frame 4; release at 280,000 -> frame 5;
`data/scenarios/beacon-catch-objective.ivss:74-77`) onto runs 2-5 one-for-one. The
`suppressed-action` control keeps the KEY_3 press/release and offers neutral at runs 4-5.

## Palette mapping (XRGB8888)

`runner/frame_export.c:12-15` is the one palette; the adapter packs
`(r << 16) | (g << 8) | b` (`host/libretro/ivs_libretro.c:468-474`):

| Index | RGB bytes | XRGB8888 | Used by |
|---:|---|---:|---|
| 0 | 0,0,0 | `0x00000000` | background, display-off border, erased cells |
| 3 | 204,136,34 | `0x00CC8822` | title glyphs (color 3) |
| 4 | 34,136,34 | `0x00228822` | catcher (color 4) |
| 5 | 34,170,170 | `0x0022AAAA` | beacon (color 5) |
| 6 | 170,34,170 | `0x00AA22AA` | score (color 6) |

Pixel coordinates are `x = 8 x column + glyph offset`, `y = 8 x row`; the selected glyph pixel
is offset 3 for the catcher, beacon and score glyphs; the title H pixel is column 15 offset 0
`(120,8)`. The blank value 255 maps to `0x00FF00FF`, but the published 159 columns contain no
blank value in this fixture; display-off frames use border index 0.

## Corrected XRGB witness (frozen, zero-based slots)

| Slot | Pixel `(x,y)` | Palette index | Expected XRGB8888 | What it proves |
|---:|---|---:|---:|---|
| 1 | catcher top `(35,48)` | 4 | `0x00228822` | initial catcher, lane 0 |
| 1 | beacon top `(91,48)` | 5 | `0x0022AAAA` | initial beacon, lane 0 |
| 2 | catcher top `(35,48)` | 0 | `0x00000000` | catcher left the top cell |
| 2 | catcher bottom `(35,64)` | 4 | `0x00228822` | catcher moved to lane 1 |
| 2 | beacon top `(91,48)` | 5 | `0x0022AAAA` | beacon has not moved yet |
| 3 | beacon top `(91,48)` | 0 | `0x00000000` | beacon left the top cell |
| 3 | beacon bottom `(91,64)` | 5 | `0x0022AAAA` | beacon moved to lane 1 |
| 3 | score cell `(123,24)` | 0 | `0x00000000` | no score yet |
| 4 | score cell `(123,24)` | 6 | `0x00AA22AA` | first score frame |
| 4 | beacon bottom `(91,64)` | 5 | `0x0022AAAA` | beacon still lane 1 |
| 7 | score cell `(123,24)` | 6 | `0x00AA22AA` | score persists |
| 7 | beacon top `(91,48)` | 5 | `0x0022AAAA` | beacon returned to lane 0 |
| 7 | catcher bottom `(35,64)` | 4 | `0x00228822` | catcher stayed lane 1 |
| 7 | title H `(120,8)` | 3 | `0x00CC8822` | static title sanity (diagnostic, not an objective predicate) |

Every value traces to `beacon-catch.asm:27-32,259-272` (cells/glyphs),
`beacon-catch.asm:116,165,184` (the `$085E`/`$0855`/`$084C` words),
`core/src/stic/stic_cards.c:6-11,60-68,96-104` (decode), and `runner/frame_export.c:12-15`
(palette). The unchanged IVSS asserts the same scene indices at
`data/scenarios/beacon-catch-objective.ivss:104-107,117-120,137-145`.

## Corrected PCM witness (frozen)

The adapter feeds the core's 4-byte level cells (A, B, C, 0) to `ivs_refpcm` at 48,000 Hz
(`host/libretro/ivs_libretro.c:485-527`). The converter has an implicit silent lead cell,
rounds the box filter half up, and carries a one-pole DC state with coefficient `32763/32768`
(`tools/pcm/ivs_refpcm.c:9-18,78-93,125-141`; `tools/pcm/ivs_refpcm.h:22-47`). Each call
produces exactly 801 stereo frames; the global sample ranges are unchanged by input timing
(call 5 covers 4,005-4,805).

| Global index | Run | Tick interval (ticks) | Expected mono value | Stereo |
|---:|---:|---|---:|---|
| 3,190 | 3 | ~[237,891, 237,965) | exactly `0` (before score onset) | `(0,0)` |
| 4,292 | 5 | `[320070.982, 320145.556)` | `8738 ... 8958` (swept 8838-8858, +/-100) | left = right |
| 4,295 | 5 | `[320294.703, 320369.278)` | `-1267 ... -1047` (swept -1167 to -1147, +/-100) | left = right |

The PSG tone is a free-running square wave: mixer `$0038` enables tone C
(`beacon-catch.asm:231-232`), fine C period 16 and coarse C 0 are installed at init
(`beacon-catch.asm:236-239`), and the first tone edge is step 4096 (65,536 ticks), then every
16 steps (256 ticks) (`data/scenarios/beacon-catch-objective.ivss:30-40`). The score writes
amplitude 15 at frame 4 and the three-frame countdown writes amplitude 0 at frame 7, both
inside the authored bounds (`<=240,584` and `<=418,748`). The ranges were independently
reproduced by simulating `ivs_refpcm`'s exact integer algorithm over the source-derived level
stream, sweeping the score-write start over `[238944, 240584]` in 4-tick steps; the +/-100
tolerance covers the whole sweep. The batch size must be 801 and the global range 4,005-4,805
for the call that carries indices 4,292/4,295.

## Frozen session matrix and judge predicate order

All sessions use a fresh child process, fresh dynamic-module handle, machine load,
input/callback state and the same 8-call bound. The same judge reports offered input, callback
delivery, video content and PCM content as separate named findings. Counts and input
observations satisfy liveness/schedule only and never a content predicate. The fixed child
watchdog is 15 seconds, armed before the run, writes its timeout marker before TERM, and is
stopped and reaped after the child; watchdog self-control is required before the positive.

Judge predicate order: **liveness/bounds -> delivery -> slot-1 initial -> slot-2 catcher-move
-> slot-3 beacon-move -> slot-4/7 score -> PCM (prescore 3,190 == 0, tone 4,292 in
[8738,8958] and 4,295 in [-1267,-1047], stereo equality last)**. This order makes
`beacon-stall` fail at movement and `suppressed-action` fail at score, so the two controls are
distinguishable.

| Mode | Cartridge and schedule | Required independent observations | Expected judge result |
|---|---|---|---|
| `positive` | Manifested original image; corrected schedule above | 8 input polls/runs/video callbacks/audio batches; slot-1 initial; slot-2 catcher-move; slot-3 beacon-move; slot-4/7 score; PCM 3,190 = 0, 4,292 and 4,295 in range, stereo equal | Accept all objective predicates |
| `suppressed-action` | Original image; KEY_3 as above; KEY_9 withheld (neutral at runs 4-5) | Input delivery and callbacks live; slot-1/2/3 movement passes; score pixel absent; score-tone PCM absent | Reject at the score predicate while movement remains live |
| `beacon-stall` | Scratch-only `beacon-frozen` variant: at `beacon_to_bottom:`, replace the unique `MVII #1, R2` with `CLRR R2`; positive schedule | Input delivery, run calls and callbacks live; slot-2 catcher-move passes; slot-3 beacon-bottom marker absent and beacon top remains; later score/audio fields recorded separately | Reject first at the slot-3 beacon-move predicate, before score is considered |
| `video-blank` | Original image and schedule; after real callback validation/counting, blank only the observer's recorded video payload | All delivery counts live; video content predicates fail; PCM score signature still passes | Reject video content only |
| `audio-blank` | Original image and schedule; after real callback validation/counting, blank only the observer's recorded PCM payload | All delivery counts live; video movement/score predicates pass; PCM signature fails | Reject audio content only |

The `beacon-frozen` mutation is the existing unique recipe (`tests/runner-process-tap.sh:891-902`;
selector `beacon_to_bottom:` + `MVII  #1, R2` -> `CLRR  R2`, listing lines 163-165). It keeps
guest execution, input and callbacks live while holding the beacon in lane 0. It replaces the
unobservable hidden `V_PROGRESS` counter mutation.

## Repository and artifact identities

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
| `tools/pcm/ivs_refpcm.h` | `7bd14bcad50aed3ab90f11beeb264f1a6e58aa48d1f1899a97e844cf8383cb1c` |

The disposable build is a sanitized Ninja tree (the `dev` preset values):

```sh
cmake -S . -B "$phase57_scratch/build" -G Ninja \
  -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_BUILD_TYPE=Debug \
  -DCMAKE_C_FLAGS_DEBUG='-O1 -g' -DIVS_SAN=ON -DIVS_WERROR=ON \
  -DIVS_FAULT_CONTROLS=ON
cmake --build "$phase57_scratch/build" \
  --target ivs_retro_libretro ivs_libretro_probe ivs_images --parallel 4
```

The dynamic build-only module is `host/ivs_retro_libretro.dylib`. The generated
`images/beacon-catch.ivsc` and the synthetic `images/boot-stub-2.exec` come from the build
tree. A private scratch system directory contains only `exec.bin` copied from
`boot-stub-2.exec`; the missing optional `grom.bin` is supplied by the module as its documented
in-memory zero GROM (`FX-boot-stub-2` is a synthetic test image, never EXEC firmware). The call
order is callback registration, XRGB8888 acceptance, ordinary `retro_load_game`, eight bounded
`retro_run` calls, `retro_unload_game`, `retro_deinit`, `dlclose`. Loading powers on/resets the
machine; the schedule begins immediately after ordinary load.

## Source references

- Adapter lifecycle, sampling, frame target, output callbacks and memory API:
  `host/libretro/ivs_libretro.c` (`retro_load_game`, `retro_run`, `lr_deliver_video`,
  `lr_deliver_audio`, `retro_get_memory_data/size`).
- Frame reset/event/index/slot semantics: `core/src/stic/stic_frame.c`,
  `core/src/stic/stic_events.c`, `core/src/stic/stic_lines.c`, `core/src/stic/stic_regs.c`,
  `core/src/machine/machine_bound.c`, `core/src/machine/machine_input.c`.
- Input mapping: `data/expected/input-bits.ids`, `data/expected/libretro-input.ids`.
- Guest service, KEY_3/KEY_9 edges, beacon lane turn, score marker and tone:
  `fixtures/FX-beacon-catch-1/beacon-catch.asm` and its manifested listing.
- Authored scenario timing and pixel/PSG expectations:
  `data/scenarios/beacon-catch-objective.ivss`.
- Profile clock, frame phase, video geometry and PSG parameters:
  `data/profiles/intv-2609-ntsc-family-p1.json`.
- XRGB palette: `runner/frame_export.c`; PCM algorithm: `tools/pcm/ivs_refpcm.c` and
  `tools/pcm/ivs_refpcm.h`.
- Disposable build recipe and mutation: `tests/runner-process-tap.sh` (`beacon-frozen` at
  `beacon_to_bottom:`); module/probe targets `host/CMakeLists.txt`, `tests/CMakeLists.txt`.

## Correction note (appended 2026-12-09, Phase 58)

The `ticks_per_cpu_cycle` value 4 used above is cited to
`data/profiles/intv-2609-ntsc-family-p1.json:87-95` (value 4, `tag: inference`,
conflict C8, decision D2). This note is appended, not an edit: the original
frozen bytes of this oracle remain exactly as frozen before the first positive
module session, and the Phase 57 receipt's `oracle_sha256` in `57-FEASIBILITY.md`
refers to the pre-append content, so this file's digest is not claimed unchanged.
