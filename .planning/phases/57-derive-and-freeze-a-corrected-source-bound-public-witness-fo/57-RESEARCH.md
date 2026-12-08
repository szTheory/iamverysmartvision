# Phase 57: Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch - Research

**Researched:** 2026-12-08
**Domain:** Source-derived libretro callback witness (STIC/XRGB, PSG/PCM) and one bounded feasibility gate
**Confidence:** HIGH for the source derivation (every value traced to an opened source file); MEDIUM for the
not-yet-run positive and controls (the derivation predicts them, but only a fresh run decides).

## Summary

Phase 56 failed because its input schedule was **one `retro_run` call early**, not because of a wrong pixel
coordinate, a wrong palette word, a wrong callback slot, or an emulator defect. The module samples frontend input
at the start of `retro_run` and queues an event at that same machine tick
(`host/libretro/ivs_libretro.c:756-787`). The core applies an event **before the first CPU unit whose start tick is at
or after the event tick** (`core/src/machine/machine_bound.c:667-671`; `core/src/machine/machine_input.c:218-234`).
The guest's one-service-per-frame ISR is triggered by INTRM at the start of the same frame and runs within the first
few CPU units of the call (`core/src/stic/stic_events.c:54-73`; `core/src/stic/stic_lines.c:12-43`). Therefore an
input offered at run ordinal `k` is consumed by the **frame-k** ISR, not by the frame-(k+1) ISR that Phase 56's
oracle assumed (`56-ORACLE.md:84-100`). KEY_3 offered at run 1 moved the catcher to lane 1 in frame 1, erasing the
slot-1 catcher-top cell, while the beacon was still at the top; KEY_9 offered at run 3 was read before that same
ISR's beacon turn, so the score comparison failed and the later release meant no fresh press ever scored. That single
timing error explains every observed Phase 56 miss: slot-1 catcher-top `0x00000000`, slot-7 score `0x00000000`, and
PCM indices 3,190/4,292/4,295 all `(0,0)` (`56-NO-GO.md:34-54`; `56-FEASIBILITY.md:55-74`).

The correction is the smallest source-consistent shift: offer KEY_3 at run 2 (release at run 3) and KEY_9 at run 4
(release at run 5), with runs 0, 1, 6 and 7 neutral. That maps each authored mid-frame input in
`data/scenarios/beacon-catch-objective.ivss:74-77` onto the run call that begins the frame whose ISR consumes it, and
reproduces the unchanged objective's frame content exactly. The frozen witness becomes: slot 1 catcher-top
`(35,48)=0x00228822` (palette 4) and beacon-top `(91,48)=0x0022AAAA` (palette 5); slot 2 catcher-bottom
`(35,64)=0x00228822` with catcher-top `(35,48)=0x00000000`; slot 3 beacon-bottom `(91,64)=0x0022AAAA` with
beacon-top `(91,48)=0x00000000` and score cell `(123,24)=0x00000000`; slot 4/7 score cell `(123,24)=0x00AA22AA`
(palette 6); and PCM indices 3,190 = 0, 4,292 in `[8738, 8958]`, 4,295 in `[-1267, -1047]`, stereo channels equal.
I independently re-ran the reference converter's integer algorithm from `tools/pcm/ivs_refpcm.c` against the
source-derived PSG level stream and reproduced the oracle's exact ranges (8,838–8,858 and −1,167 to −1,147), so the
PCM witness survives the schedule shift unchanged.

**Primary recommendation:** Freeze the corrected schedule and witness above in a committed `57-ORACLE.md`, bind its
commit and SHA-256 and the disposable comparator's hashes before any run, then run exactly one 8-call ordinary-content
positive. Only on a positive pass, run the four controls (suppressed action, `beacon-frozen` source variant, video
blanking, audio blanking) through the same judge. Do not touch the unchanged IVSS, the authored source, production
code, or recurring tests to make the gate pass; if the positive fails, record a new bounded `57-NO-GO.md` and leave
PLAY-04 deferred.

## User Constraints (governing)

Phase 57 has no `57-CONTEXT.md`; the ROADMAP phase text and the v0.17 guardrails are the governing constraints, and
the de-scoped Phase 56 context's locked decisions still apply because Phase 57 supersedes Phase 56 without changing
its boundary.

### Locked Decisions

- **ROADMAP Phase 57 goal (verbatim, `.planning/ROADMAP.md:57-74`):** derive and explain why Phase 56's slot-1
  catcher-top pixel `(35,48)` read `0x00000000` instead of `0x00228822`; freeze a corrected public XRGB/PCM witness
  with an exact pixel coordinate, palette word and bounded callback slot for initial catcher and beacon movement,
  plus re-frozen later score pixels and PCM samples; bind the frozen oracle and disposable comparator by commit and
  digest before any run; run one bounded ordinary-content positive with separate offered-input, callback, XRGB and
  PCM observations; only if it passes, run the four controls and show the same judge rejecting each while unaffected
  outputs and the run/callback liveness checks pass; no RAM/debug API or hidden-counter observation; reopens
  deferred PLAY-04 only if the positive passes; otherwise record a new bounded no-go.
- **Unchanged inputs (v0.17 guardrails 4, 9, 10):** keep `data/scenarios/beacon-catch-objective.ivss` unchanged; use
  only manifested project-authored `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, and `FX-boot-stub-2` when the
  content path requires it; keep generated `.ivsc`/`.exec`, mutations, captures, logs and scratch system directories
  in the build tree or a disposable task scratch root; do not track or package them.
- **Public observation boundary (guardrail 6):** the module exposes no memory view
  (`retro_get_memory_data` null, `retro_get_memory_size` zero; `host/libretro/ivs_libretro.c:1175-1193`). Do not add a
  RAM/debug callback and do not use serialized state, input bits, callback counts or run counts as guest-objective
  proof. Callback counts are liveness only.
- **One bounded judge (guardrail 7):** the positive and controls use fresh module sessions, the same bounded judge,
  and separate named predicates for offered input, callback delivery, pixel content and PCM content. Require (a) an
  accepted positive catch/score objective, (b) live suppressed action with movement but no score, (c) a
  `beacon-frozen` stall that fails the earlier XRGB movement marker with callbacks live, and (d) video and audio
  blanking controls that fail their respective content predicate while the other lane stays live. Keep the existing
  `runner-process` watchdog and its self-control.
- **Test-only feasibility first (guardrail 5):** do not edit recurring test paths or production code to establish
  feasibility. The module and `.info` stay build-only, uninstalled and outside release assets (guardrail 11). No new
  CI lane by default (guardrail 12).
- **Rights (guardrail 9):** project-authored bytes only; no owner, commercial, third-party or external-emulator
  content or code; the boot stub is a synthetic test image, never EXEC firmware.
- **No human UAT:** the phase is machine-judged (guardrail 8); no GUI, physical display/audio, hardware or title claim.

### Claude's Discretion

No separate discretion area is recorded. The derivation, schedule, comparator structure and control recipes below
are recommendations; the exact scratch file names, build directory and watchdog wrapper are implementation choices
as long as the frozen values and the public boundary are preserved.

### Deferred Ideas (OUT OF SCOPE)

BurgerTime visual work, independent-emulator comparison (ORACLE-04), commercial-title support, controller
usability, production debug/memory surfaces, package/install work, new CI lanes, release/version/tag changes,
hardware qualification, claim-ledger changes, and any change to the existing Beacon Catch IVSS or authored source.

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PLAY-04 | Drive and observe one project-authored Beacon Catch catch/score objective through the dynamically loaded module's ordinary content route, with a frozen frame-aligned input schedule and separately judged movement/score XRGB and score-tone PCM, plus a same-judge live suppressed-action, beacon-stall, video-blank and audio-blank control set. | Sections **The Derivation** (schedule, slot mapping, XRGB witness, PCM witness) and **Control Matrix** give the exact corrected values; **Validation Architecture** gives the commands. |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Guest behavior derivation (lanes, action edge, score, tone) | Planning artifact (`57-ORACLE.md`) | Authored source/listing | The oracle is derived from `beacon-catch.asm` + listing + IVSS + profile; no runtime capture sets expectations. |
| Frame/slot and input-application mapping | Core (STIC timeline + run/input seam) | Host adapter (call-start sampling) | The core decides when an event applies and when a frame completes; the adapter only samples at call start. |
| XRGB witness | Host adapter + shared palette | Core (palette indices) | The core emits index bytes; `runner/frame_export.c` maps index → XRGB; the adapter packs the word. |
| PCM witness | Host adapter + `tools/pcm/ivs_refpcm.c` | Core (PSG level stream) | The core emits 4-byte level cells; the adapter converts to 48 kHz mono and duplicates to stereo. |
| Judge / comparator | Disposable test harness | — | Public callbacks only; separate offered-input, delivery, video and audio fields; no RAM/debug. |
| Controls | Scratch source mutation + harness | — | `beacon-frozen` variant from the existing recipe; observer-side blanking after real callback validation. |

## Standard Stack

### Core

| Library / tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| C17 + CMake | CMake 4.4.3 local, floor 3.25 | Build the disposable module/probe tree | Existing project build; no new dependency. |
| Ninja | 1.13.2 | Build executor | Existing `dev` preset. |
| Apple clang | 21.0.0 | Compiler with ASan/UBSan | Existing `IVS_SAN=ON`, `-Werror` build. |
| CTest | 4.4.3 | Run the existing `runner-process` regression | Existing suite; no new CTest case until the gate passes. |
| `sh` watchdog (`tests/runner-process-tap.sh` pattern) | existing | Bound each child process | Reuse `run_one`/watchdog self-control; 15 s child bound. |
| `shasum -a 256` | macOS built-in | Bind oracle/comparator by digest | Phase 56 pattern; no dependency. |
| `dlopen`/`dlsym` | macOS | Load the build-only module | Existing `ivs_libretro_probe` route. |

### Supporting

| Item | Purpose | When to Use |
|------|---------|-------------|
| `host/libretro/ivs_libretro.c` | Ordinary content load, `retro_run`, XRGB/PCM callbacks | Every session; unchanged. |
| `runner/frame_export.c` (`ivs_frameppm_palette`) | The one index → XRGB palette | Deriving and judging every pixel word. |
| `tools/pcm/ivs_refpcm.c` (`ivs_refpcm_init/feed`) | The one PSG-level → PCM converter | Deriving and judging every PCM sample. |
| `tests/ivs_libretro_probe.c` | Fake frontend analog (callbacks, ordinary load) | Scratch copy with a feasibility-only mode. |
| `tests/runner-process-tap.sh:891-902` | `beacon_make_source_variant` and `beacon-frozen` recipe | The beacon-lane freeze control. |
| `ivs_asm` / `ivs_pack` | Manifested fixture recipe | Rebuild the canonical `.ivsc` and the mutated control image. |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Scratch copy of `ivs_libretro_probe.c` | Edit the recurring probe directly | Violates the test-only-feasibility-first rule; edit recurring code only after the gate passes. |
| Source-derived PCM simulation | Captured module PCM | A capture cannot set the oracle; it is only a comparison. |
| `beacon-frozen` source variant | `V_PROGRESS` counter mutation | The counter is unobservable through the null memory API; it cannot fail a public predicate. |

**Installation:** none. No package is added by this phase.

## Package Legitimacy Audit

No external packages are installed by this phase. The audit is **not applicable**: the work uses the existing C
build, the existing dynamic module, the existing probe target, the existing reference PCM converter and the existing
shell watchdog. No new dependency, package member, version, tag or release asset is added (guardrails 11–12).

## Architecture Patterns

### System Architecture Diagram

```text
authored source + listing ──┐
unchanged IVSS ─────────────┼──> source derivation ──> frozen 57-ORACLE.md (commit + SHA-256)
selected profile ───────────┤                              │
frame-export palette ───────┤                              │ bound before any run
ivs_refpcm algorithm ───────┘                              v
                                              disposable comparator (source + executable SHA-256)
                                                           │
frontend offer (run ordinal) ──> module retro_run ──> core frame k ──> one video callback (slot k)
                                        │                  └──────> one audio batch (801 frames)
                                        v
                          offered-input / delivery / XRGB / PCM observations
                                        │
                                        v
                                 one bounded judge ──> positive verdict
                                        │
                          pass only ────┴──> four fresh-session controls ──> phase verdict
```

### Pattern 1: Source-bound derivation, not capture retrofit

**What:** Every expected pixel, palette word, slot and PCM sample is derived from the authored source/listing, the
unchanged IVSS, the selected profile, the shared palette and the converter algorithm. The Phase 56 capture is used
only to explain the failure, never to set an expected value.
**When to use:** All of `57-ORACLE.md`.
**Why:** The no-go record explicitly requires this (`56-NO-GO.md:71-90`); a capture-derived oracle would make the
gate circular.

### Pattern 2: One judge, separate observations

**What:** One comparator reports `offered-input`, `callback-delivery`, `video-content` and `pcm-content` as separate
named findings. Liveness counts cannot satisfy a content predicate; content predicates cannot establish liveness.
**When to use:** Positive and all four controls.
**Why:** Guardrail 7; the Phase 56 run proved delivery while failing content, so conflating them would hide the
distinction.

### Pattern 3: Freeze-before-run binding

**What:** Commit `57-ORACLE.md`, record its commit and SHA-256, then freeze the comparator source, capture
implementation, wrapper and executable by SHA-256 before the positive. Any later change invalidates the binding.
**When to use:** Before the first positive session.
**Why:** Phase 56's `56-FEASIBILITY.md:10-52` is the pattern; it makes the verdict attributable to the exact contract.

### Pattern 4: Frame-call input schedule from the ISR consumer, not from tick arithmetic

**What:** Choose the run ordinal whose frame's ISR should consume each authored input; offer the input at that run's
start. Do not copy the IVSS mid-frame tick values into the module schedule.
**When to use:** Building the corrected schedule.
**Why:** This is the exact error that caused Phase 56 (see below).

### Anti-Patterns to Avoid

- **Offering an input at the run boundary of the frame *before* the intended consumer.** The event applies before that
  frame's ISR; this is the Phase 56 failure.
- **Using the Phase 56 capture as the expected oracle.** It records the failure, not the objective.
- **Adding a RAM/debug API or reading serialized state to prove progress.** Forbidden by the guardrails.
- **Editing the recurring probe/runner/CMake before the gate passes.** The gate is test-only and disposable.
- **Treating callback counts, input bits or run counts as objective evidence.** They are liveness only.
- **Comparing raw scenario palette indices to XRGB words.** Derive through `ivs_frameppm_palette`.

## The Derivation: Why Phase 56 Failed and What the Corrected Witness Is

### 1. Authored guest behavior (source and listing)

The program is a one-service-per-frame ISR entered at `$5004` (`fixtures/FX-beacon-catch-1/beacon-catch.asm:54-56`;
listing line 36). Each service:

1. Writes `R0` to `$0020` (the display-enable strobe) and `$0021` (mode select), then increments `V_PROGRESS`
   (`beacon-catch.asm:55-60`; the strobe effect is `arm` and the mode effect is `mode_fgbg` in
   `data/profiles/intv-2609-ntsc-family-p1.json:1229-1237`; applied by `core/src/stic/stic_regs.c:61-76`).
2. Counts down a three-frame tone (`beacon-catch.asm:62-72`).
3. Reads port 0 at `$01FE`, masks the low byte, and selects the catcher lane: KEY_1 (`lines $81`) → lane 0, KEY_3
   (`lines $21`) → lane 1, no direction key preserves the lane (`beacon-catch.asm:74-92`; profile
   `input.control.key_1`/`key_3`; `data/expected/input-bits.ids` gives KEY_3 bit 2 and KEY_9 bit 8).
4. Counts a fresh KEY_9 press (`lines $24`) only when it was not held last frame; if `V_SCORE` is 0 and
   `V_CATCHER == V_BEACON_LANE`, it writes score 1, writes `$085E` to the score cell, sets `V_TONE=3`, and writes
   amplitude 15 to PSG channel C (`beacon-catch.asm:94-124`).
5. Erases the previous beacon cell, advances a fixed three-frame phase, toggles the beacon lane on the third frame,
   and draws `$0855` at the selected beacon cell (`beacon-catch.asm:126-166`).
6. Erases the previous catcher cell, selects lane 0 (`CATCH_TOP $027C`) or lane 1 (`CATCH_BOTTOM $02A4`), and draws
   `$084C` (`beacon-catch.asm:168-185`).

The cells are fixed BACKTAB addresses (`beacon-catch.asm:27-32`): `CATCH_TOP $027C` (row 6, column 4),
`CATCH_BOTTOM $02A4` (row 8, column 4), `BEACON_TOP $0283` (row 6, column 11), `BEACON_BOTTOM $02AB` (row 8, column
11), `SCORE_CELL $024B` (row 3, column 15), `TITLE_CELL $0218` (row 1, column 4). Init copies 88 glyph words to GRAM
at `$3808` (cards 1–11), clears state, sets the initial beacon `(88,48)`, sets `V_BEACON_ADDR=$0283` and
`V_CATCH_ADDR=$027C`, writes the title, and writes the start marker last (`beacon-catch.asm:198-257`). Init does
**not** draw the catcher or beacon; the first ISR does.

The glyphs are 8×8, bit 7 is the leftmost pixel (`beacon-catch.asm:259-272`; the renderer confirms
`bit = (byte >> (7 - x)) & 1` in `core/src/stic/stic_cards.c:96-104`). The catcher card 9 row 0 is `$0018`
(bits 4 and 3 set → x offsets 3 and 4); the beacon card 10 row 0 is `$0018`; the score card 11 row 0 is `$0018`.
The title H card 8 row 0 is `$0082` (x offsets 0 and 6).

BACKTAB decode (Foreground/Background mode, `core/src/stic/stic_cards.c:6-11,60-68`): `fg = w & 7`,
`card = (w >> 3) & 0x3F`, bit 11 selects GRAM. Thus `$084C` = GRAM card 9, color 4; `$0855` = GRAM card 10,
color 5; `$085E` = GRAM card 11, color 6. The background bits are all 0 for these words, so non-glyph pixels are
index 0.

### 2. Frame, slot and input-application semantics (the decisive source facts)

- **Frame length:** `4 ticks/CPU cycle × 57 cycles/scanline × 262 scanlines = 59,736 ticks`
  (`data/profiles/intv-2609-ntsc-family-p1.json:87,116,126`; `nominal_frame_ticks` in
  `core/include/ivs/ivs_machine.h:149`).
- **Frame events:** FRAME_START at 0, REG_CLOSE at 2,000 cycles (8,000 ticks), GMEM_CLOSE at 3,780 cycles
  (15,120 ticks), ROW_FETCH(i) at `3,791 + i×912 + 57` cycles, FRAME_END at 59,736 ticks
  (`data/profiles/intv-2609-ntsc-family-p1.json:1284,1294,1314,1344,1354,1384`; generated per
  `cmake/IvsSticTable.cmake:705-721`; applied by `core/src/stic/stic_events.c:40-105`).
- **Display latch:** FRAME_START clears `display_latch` each frame; GMEM_CLOSE sets `windows_active` from it; the
  `$0020` write arms it (`core/src/stic/stic_events.c:54-73`; `core/src/stic/stic_regs.c:61-76`). The strobe must
  land before REG_CLOSE.
- **Slot:** one slot per FRAME_END, written with `tick = E_k` and `index = frames completed before this one`; the
  frame contains the accesses stamped strictly below `E_k` (`core/src/stic/stic_frame.c:384-418`).
- **Adapter run:** `retro_run` reads `now`, samples input, sets `target = now + 59,736` and
  `IVS_RUN_F_STOP_ON_FRAME`, runs at most one frame, then delivers one video callback and one audio batch
  (`host/libretro/ivs_libretro.c:735-800`). Run ordinal `k` therefore delivers slot `k`; the first call delivers the
  startup slot 0 at tick 59,736.
- **Input application:** the run loop applies every event with `at_tick <= unit_start` before that unit
  (`core/src/machine/machine_bound.c:667-671`; `core/src/machine/machine_input.c:218-234`). The adapter queues the
  event at `at_tick = now`, the call's entry tick (`host/libretro/ivs_libretro.c:388-436`).
- **Interrupt timing:** INTRM is asserted for `rel < 3,791 cycles` (15,164 ticks) from each frame start
  (`core/src/stic/stic_lines.c:12-43`; profile `stic.irq_low_cpu_cycles`). The guest is idle with interrupts enabled
  after its wait loop, so it takes the interrupt within the first few CPU units of the frame; the ISR's input read
  happens early in that ISR.
- **Startup slot 0:** the init copy loop is ~2,814 CP-1610 cycles and the fixed init through the fine-C write is at
  most 3,138 cycles (`data/scenarios/beacon-catch-objective.ivss:30-33`); the ISR-end wait loop is
  `WAIT_COUNT=300` iterations of DECR (6 cycles) + BNZE taken (9 cycles) = ~4,500 cycles
  (`beacon-catch.asm:48,187-196`; decoder base cycles `core/src/cpu/cp1610_decode.c:47,93`). EIS therefore lands
  around 30,000 ticks, after frame 0's 15,164-tick INTRM window, so no ISR runs in frame 0 and slot 0 is the
  display-off border fill (index 0 → `0x00000000`). The first service is frame 1.

### 3. Root cause of the slot-1 catcher-top failure

Phase 56 offered KEY_3 at run 1 (`56-ORACLE.md:86-89`), i.e. at the frame-1 start. The event applied before the
frame-1 ISR, so the ISR read KEY_3 and moved the catcher to lane 1 **in frame 1**:

- It erased `CATCH_TOP $027C` and drew `$084C` at `CATCH_BOTTOM $02A4`.
- It drew the beacon at `BEACON_TOP $0283` because the beacon phase was only 1.
- The row-6 fetch (at frame start + 37,280 ticks) saw the erased catcher top and the beacon top; the row-8 fetch saw
  the catcher bottom. Both writes are far earlier than the fetches.

Slot 1 therefore read `(35,48)=0x00000000` and `(91,48)=0x0022AAAA`, exactly the Phase 56 observation
(`56-NO-GO.md:34-42`). The beacon word `0x0022AAAA` is the proof that the coordinate `(91,48)`, the palette
(index 5), the slot and the converter were all correct; only the catcher's **state** was wrong because the input was
consumed one frame early. The same capture's slot-2 catcher-bottom `0x00228822` and slot-3 beacon-bottom
`0x0022AAAA` are the later frames of the same early-move timeline.

This is an **input-timing / off-by-one-frame mismatch**, not a wrong coordinate, not a wrong palette word, not a
wrong slot, and not a genuine emulator defect. The source-consistent fix is to offer KEY_3 at run 2, so the frame-2
ISR consumes it and frame 1 keeps the initial catcher at the top.

### 4. Root cause of the absent score and PCM

Phase 56 offered KEY_9 at run 3 (`56-ORACLE.md:89-90`), i.e. at the frame-3 start. The frame-3 ISR read the fresh
press **before its own beacon turn** (the score block is at `beacon-catch.asm:94-124`, the turn at
`beacon-catch.asm:126-166`). At that instant `V_CATCHER=1` and `V_BEACON_LANE=0`, so the comparison failed. The
release at run 4 then meant no fresh press ever occurred while the lanes matched, so the score cell was never
written and the amplitude was never raised. Slot 7's score cell stayed `0x00000000` and PCM indices 3,190, 4,292 and
4,295 stayed silent, exactly the Phase 56 observation (`56-NO-GO.md:43-46`). The absent PCM is a **consequence of
the absent score**, not an audio-delivery defect; the 8 audio batches of 801 frames were live.

The source-consistent fix is to offer KEY_9 at run 4, so the frame-4 ISR reads the fresh press after the frame-3
turn, when both lanes are 1.

### 5. Palette mapping

`runner/frame_export.c:12-15` (verbatim):

```c
static const uint8_t fp_palette[IVS_FRAMEPPM_PALETTE_ENTRIES][3] = {
    {0u, 0u, 0u},       {34u, 34u, 170u},   {170u, 34u, 34u},   {204u, 136u, 34u},  {34u, 136u, 34u},   {34u, 170u, 170u},
    {170u, 34u, 170u},  {221u, 221u, 51u},  {85u, 85u, 85u},    {102u, 102u, 238u}, {238u, 102u, 102u}, {255u, 187u, 102u},
    {102u, 204u, 102u}, {102u, 238u, 238u}, {238u, 102u, 238u}, {255u, 255u, 255u}, {255u, 0u, 255u}};
```

The adapter packs `(rgb[0] << 16) | (rgb[1] << 8) | rgb[2]` (`host/libretro/ivs_libretro.c:468-474`). Therefore:

| Index | RGB bytes | XRGB8888 | Used by |
|---:|---|---:|---|
| 0 | 0,0,0 | `0x00000000` | background, display-off border, erased cells |
| 3 | 204,136,34 | `0x00CC8822` | title glyphs (color 3) |
| 4 | 34,136,34 | `0x00228822` | catcher (color 4) |
| 5 | 34,170,170 | `0x0022AAAA` | beacon (color 5) |
| 6 | 170,34,170 | `0x00AA22AA` | score (color 6) |

The blank value 255 maps to entry 16 (`255,0,255` → `0x00FF00FF`), but the published 159 columns contain no blank
value in this fixture; display-off frames use the border index 0, not 255.

### 6. Corrected input schedule

Offer each event at the run call that spans the frame whose ISR should consume it. The call starts are the frame
boundaries `S_k = k × 59,736` (plus a few ticks of unit overshoot; the event applies before the first unit either
way). The guest-side consumer is the frame-k ISR, not frame k+1.

| Run ordinal | Call start (ticks) | Offered port 0 | Adapter controller word | Guest-side effect |
|---:|---:|---|---|---|
| 0 | 0 | neutral `$FF` | 0 | init + wait; no ISR; startup slot 0 undrawn |
| 1 | 59,736 | neutral `$FF` | 0 | frame-1 ISR: catcher top (lane 0), beacon top (lane 0) |
| 2 | 119,472 | KEY_3 `$DE` | `IVS_CTRL_KEY_3 = 1u<<2 = 0x00000004` | frame-2 ISR: catcher lane 1; erase top, draw bottom |
| 3 | 179,208 | neutral `$FF` | 0 | frame-3 ISR: beacon phase 3 → lane 1, draw bottom; score still 0 |
| 4 | 238,944 | KEY_9 `$DB` | `IVS_CTRL_KEY_9 = 1u<<8 = 0x00000100` | frame-4 ISR: fresh press, catcher=1, beacon=1 → score `$085E`, tone=3, amp C=15 |
| 5 | 298,680 | neutral `$FF` | 0 | frame-5 ISR: tone 3→2; score persists; PCM 4,292/4,295 witnesses |
| 6 | 358,416 | neutral `$FF` | 0 | frame-6 ISR: tone 2→1; beacon phase 3 → lane 0, draw top |
| 7 | 418,152 | neutral `$FF` | 0 | frame-7 ISR: tone 1→0 → amp C=0; final score cell, beacon top, catcher bottom |

Port bytes: ground-union idle `$FF` XOR the control line mask (`data/profiles/intv-2609-ntsc-family-p1.json:595-596`
`"input.control.key_3": {"lines": "$21"}`, `:655-656` `"input.control.key_9": {"lines": "$24"}`;
`:885-887` `"input.line_model": "ground-union"`, `:895-896` `"input.line_idle": "$FF"`), so KEY_3 →
`$FF ^ $21 = $DE` and KEY_9 → `$FF ^ $24 = $DB`, matching `data/scenarios/beacon-catch-objective.ivss:11-13`.

The Phase 56 record's "held-input masks `02`/`08`" (`56-NO-GO.md:51`) match the **bit indices** (2 and 8) from
`data/expected/input-bits.ids`, not the controller masks. The actual controller words are `0x04` and `0x100`; record
those, and the guest port bytes `$DE`/`$DB`, in the new oracle so the observation is unambiguous.

Why the shift is exactly one call: an event at run-k start is applied before the first unit of frame k, and the
frame-k ISR runs in the first few units of that frame. There is no way to place a mid-frame event through this
adapter's ordinary `retro_run` (input is sampled only at call start), so the only source-consistent schedule is to
choose the run ordinal whose frame is the intended consumer. The corrected schedule maps the authored IVSS's
mid-frame inputs (`KEY_3` at 100,000 → frame 2; release at 160,000 → frame 3; `KEY_9` at 220,000 → frame 4; release
at 280,000 → frame 5; `data/scenarios/beacon-catch-objective.ivss:74-77`) onto runs 2–5 one-for-one.

### 7. Corrected XRGB witness

Pixel coordinates: screen `x = 8×column + glyph offset`, `y = 8×row`; the selected glyph pixel is offset 3 for the
catcher, beacon and score glyphs (bit 7 is leftmost; row 0 `$18` sets offsets 3 and 4). The title H pixel is
column 15 offset 0 (`(120,8)`).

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
| 7 | title H `(120,8)` | 3 | `0x00CC8822` | static title sanity (not an objective predicate) |

Every value traces to `beacon-catch.asm:27-32,259-272` (cells/glyphs), `beacon-catch.asm:116,165,184`
(the `$085E`/`$0855`/`$084C` words), `core/src/stic/stic_cards.c:6-11,60-68,96-104` (decode), and
`runner/frame_export.c:12-15` (palette). The unchanged IVSS asserts the same scene indices at
`data/scenarios/beacon-catch-objective.ivss:104-107,117-120,137-145`.

The "initial catcher and beacon movement" witnesses are therefore: slot 1 `(35,48)=0x00228822` and
`(91,48)=0x0022AAAA`; first catcher movement slot 2 `(35,64)=0x00228822` with `(35,48)=0x00000000`; first beacon
movement slot 3 `(91,64)=0x0022AAAA` with `(91,48)=0x00000000`.

### 8. Corrected PCM witness

The PSG is driven by a free-running tone counter: mixer `$0038` enables tone C (`beacon-catch.asm:231-232`), fine C
period 16 and coarse C 0 are installed at init (`beacon-catch.asm:236-239`), and the first tone edge is step 4096
(65,536 ticks), then every 16 steps (256 ticks) (`data/scenarios/beacon-catch-objective.ivss:30-40`). The score
writes amplitude 15 at frame 4 (~240,200 ticks) and the three-frame countdown writes amplitude 0 at frame 7
(~418,350 ticks), both inside the authored bounds (≤240,584 and ≤418,748).

The adapter feeds the core's 4-byte level cells (A, B, C, 0) to `ivs_refpcm` at 48,000 Hz
(`host/libretro/ivs_libretro.c:485-527`). The converter has an implicit silent lead cell, rounds the box filter half
up, and carries a one-pole DC state with coefficient `32763/32768` (`tools/pcm/ivs_refpcm.c:9-18,78-93,125-141`).
Each call produces exactly 801 stereo frames; the global sample ranges are unchanged by input timing (call 5 covers
4,005–4,805).

| Global index | Run | Tick interval (ticks) | Expected mono value | Stereo |
|---:|---:|---|---:|---|
| 3,190 | 3 | ~[237,891, 237,965) | exactly `0` (before score onset) | `(0,0)` |
| 4,292 | 5 | `[320070.982, 320145.556)` | `8738 … 8958` (swept 8838–8858, ±100) | left = right |
| 4,295 | 5 | `[320294.703, 320369.278)` | `-1267 … -1047` (swept −1167 to −1147, ±100) | left = right |

I independently simulated the converter's exact integer algorithm (lead cell, box filter, DC recurrence, saturating
store) against the source-derived level stream (C = 15 while the tone step is high and amplitude is on, else 0),
sweeping the score-write start over `[238944, 240584]` in 4-tick steps. The simulation reproduced the oracle's
extrema exactly: `pcm[4292] = 8838…8858`, `pcm[4295] = -1167…-1147`, `pcm[3190] = 0`. The corrected score write
(~240,200, from the ISR instruction path at `beacon-catch.asm:94-124`) is inside that sweep, so the re-frozen ranges
above are the same as Phase 56's and do not need new tolerances. The batch size must be 801 and the global range
4,005–4,805 for call 5.

### 9. Control matrix

All sessions use a fresh child process, dynamic module handle, machine load, input/callback state and the same
8-call bound. The same judge reports offered input, input delivery, run calls, video geometry/content and PCM
cardinality/content as separate fields. The fixed child watchdog is 15 seconds, armed before the run, writes its
timeout marker before TERM, and is stopped and reaped after the child; watchdog self-control is required before the
positive.

| Mode | Cartridge and schedule | Required independent observations | Expected judge result |
|---|---|---|---|
| `positive` | Manifested original image; corrected schedule above | 8 input polls/runs/video callbacks/audio batches; video liveness; slot-1 initial catcher/beacon; slot-2 catcher movement; slot-3 beacon movement; slot-4/7 score pixel; PCM 3,190 = 0, 4,292 and 4,295 in range | Accept all objective predicates |
| `suppressed-action` | Original image; KEY_3 as above; KEY_9 withheld (neutral at runs 4–5) | Input delivery and callbacks live; slot-1/2/3 movement passes; score pixel absent; score-tone PCM absent | Reject at the score predicate while movement remains live |
| `beacon-stall` | Scratch-only `beacon-frozen` variant: at `beacon_to_bottom:`, replace the unique `MVII #1, R2` with `CLRR R2`; positive schedule | Input delivery, run calls and callbacks live; slot-2 catcher movement passes; slot-3 beacon-bottom marker absent and beacon top remains; record later score/audio fields separately | Reject first at the earlier beacon-movement predicate, before score is considered |
| `video-blank` | Original image and schedule; after real callback validation/counting, blank only the observer's recorded video payload | All delivery counts live; video content predicates fail; PCM score signature still passes | Reject video content only |
| `audio-blank` | Original image and schedule; after real callback validation/counting, blank only the observer's recorded PCM payload | All delivery counts live; video movement/score predicates pass; PCM signature fails | Reject audio content only |

The `beacon-frozen` mutation is the existing unique recipe (`tests/runner-process-tap.sh:891-902`; the selector is
`beacon_to_bottom:` + `MVII  #1, R2` → `CLRR  R2`, listing line 163–165). It keeps guest execution, input and
callbacks live while holding the beacon in lane 0. It replaces the unobservable hidden `V_PROGRESS` counter mutation.

Judge predicate order matters: liveness/bounds → slot-1 initial catcher/beacon → slot-2 catcher movement → slot-3
beacon movement → slot-4/7 score → PCM. This ordering makes `beacon-stall` fail at movement and `suppressed-action`
fail at score, so the two controls are distinguishable.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Palette index → XRGB | A second palette or a hard-coded word table | `ivs_frameppm_palette` in `runner/frame_export.c` | The tree has one palette and one converter; a second copy can drift. |
| PSG level → PCM | A new resampler/filter | `ivs_refpcm_init/feed` in `tools/pcm/ivs_refpcm.c` | The reference converter is the pinned algorithm; a hand-rolled filter changes the witness. |
| Guest progress observation | A RAM/debug callback or serialized-state read | Public XRGB/PCM callbacks | Forbidden by the guardrails; the module exposes no memory view. |
| Frame schedule by trial | Captured-output tuning | Source derivation from the run/input seam + ISR timing | A capture cannot set the oracle; this is exactly the Phase 56 error. |
| Source variant assembly | A new assembler/packer | `ivs_asm` + `ivs_pack` manifested recipe; `beacon_make_source_variant` | The recipe and mutation are already pinned and tested. |
| Process bounding | A new watchdog | `tests/runner-process-tap.sh` `run_one` pattern | The existing watchdog and self-control are proven. |

**Key insight:** This phase's value is the *derivation*, not new code. Every expected value must be traceable to an
opened source file; the disposable comparator only compares.

## Common Pitfalls

1. **Off-by-one-frame input offering.** An event at run-k start is consumed by the frame-k ISR. Phase 56 offered
   KEY_3 at run 1 and KEY_9 at run 3 and expected frame 2 and frame 4 consumers. Offer KEY_3 at run 2 and KEY_9 at
   run 4. Warning sign: slot-1 catcher-top `0x00000000` while beacon-top `0x0022AAAA`.
2. **Score read before the beacon turn.** The score block precedes the beacon turn in the same ISR; a KEY_9 press
   first seen at the turn frame cannot score. Offer it at the next frame (run 4). Warning sign: slot-3 score `0` and
   slot-7 score `0` with the beacon bottom present.
3. **Startup slot 0 expected to be drawn.** The init + 300-iteration wait loop pushes EIS past frame 0's 15,164-tick
   INTRM window; slot 0 is the display-off border fill (`0x00000000`). Do not use it as an objective witness.
4. **Strobe after REG_CLOSE.** The display latch is cleared each frame and the `$0020` write must land before 8,000
   ticks. A late ISR cannot arm the frame; the frame is the border fill.
5. **Palette blank value confusion.** Index 255 maps to `0x00FF00FF`, but display-off frames use the border index 0
   (black), and the published 159 columns do not contain 255 in this fixture.
6. **PCM index/carry confusion.** Sample indices are global across calls; the converter carries DC state and has an
   implicit silent lead cell. A per-call index or a fresh converter per call gives different values.
7. **Audio batch assumptions.** Each call produces exactly 801 stereo frames here; a zero-output feed would invoke
   no callback, but this schedule predeclares no zero-output batch.
8. **Score-tone model.** The tone is a square wave (high/low every 16 steps = 256 ticks), not a constant DC level;
   the DC blocker shapes the samples. Compare against the derived ranges, not a single constant.
9. **Capture retrofit.** The Phase 56 capture is evidence of the failure, not the expected oracle. Do not copy its
   slot-1/7 values into the new contract.
10. **Control-order confusion.** Check movement before score so `beacon-stall` (movement failure) is distinguished
    from `suppressed-action` (score failure). Blanking controls must still pass liveness and the other output lane.

## Code Examples

### Corrected schedule (frozen values)

```text
run 0  neutral   frame 0  startup slot 0, undrawn (0x00000000)
run 1  neutral   frame 1  catcher top (35,48)=0x00228822, beacon top (91,48)=0x0022AAAA
run 2  KEY_3     frame 2  catcher top (35,48)=0x00000000, catcher bottom (35,64)=0x00228822
run 3  neutral   frame 3  beacon top (91,48)=0x00000000, beacon bottom (91,64)=0x0022AAAA, score (123,24)=0
run 4  KEY_9     frame 4  score (123,24)=0x00AA22AA, tone amp C=15
run 5  neutral   frame 5  tone 3->2, pcm[4292] high, pcm[4295] low
run 6  neutral   frame 6  tone 2->1, beacon turns back to lane 0
run 7  neutral   frame 7  tone 1->0 (amp C=0), score (123,24)=0x00AA22AA, beacon top (91,48)=0x0022AAAA
```

### Judge skeleton (one comparator, separate findings)

```c
/* liveness first; counts never satisfy a content predicate */
if (runs != 8 || polls != 8 || video_callbacks != 8 || audio_batches != 8) return "liveness";
if (bad_geometry || outside_callbacks || malformed_audio) return "delivery";
/* video content, earlier movement before score */
if (slot[1].px(35,48) != 0x00228822u || slot[1].px(91,48) != 0x0022AAAAu) return "initial";
if (slot[2].px(35,64) != 0x00228822u || slot[2].px(35,48) != 0x00000000u) return "catcher-move";
if (slot[3].px(91,64) != 0x0022AAAAu || slot[3].px(91,48) != 0x00000000u) return "beacon-move";
if (slot[4].px(123,24) != 0x00AA22AAu || slot[7].px(123,24) != 0x00AA22AAu) return "score";
/* PCM content */
if (pcm[3190] != 0) return "pcm-prescore";
if (pcm[4292] < 8738 || pcm[4292] > 8958 || pcm[4295] < -1267 || pcm[4295] > -1047) return "pcm-tone";
if (stereo_l[4292] != stereo_r[4292] || stereo_l[4295] != stereo_r[4295]) return "pcm-stereo";
return NULL;
```

### Beacon-stall mutation (existing recipe)

```sh
# tests/runner-process-tap.sh:891-902
beacon_make_source_variant beacon-frozen beacon-freeze
# beacon_to_bottom:  MVII  #1, R2  ->  CLRR  R2
```

## Runtime State Inventory

Not applicable: Phase 57 is a derivation + disposable feasibility gate, not a rename/refactor/migration. The only
persistent state is the committed planning artifact (`57-ORACLE.md`) and the concise feasibility/no-go record; all
generated images, scratch builds, captures and logs stay in the build tree or a disposable task scratch root and are
removed before handoff (guardrail 10).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| CMake | Configure/build the disposable tree | ✓ | 4.4.3 | — |
| Ninja | Build executor | ✓ | 1.13.2 | — |
| Apple clang | ASan/UBSan build | ✓ | 21.0.0 | Homebrew LLVM if needed |
| CTest | Existing `runner-process` regression | ✓ | 4.4.3 | — |
| `shasum` | Oracle/comparator digests | ✓ | macOS built-in | `cmake -E sha256sum` |
| `mktemp` | Scratch root | ✓ | macOS built-in | — |
| `dlopen`/`dlsym` | Dynamic module load | ✓ | macOS | — |

**Missing dependencies with no fallback:** none identified.
**Missing dependencies with fallback:** none.

## Validation Architecture

> `workflow.nyquist_validation` is `true` in `.planning/config.json`, so this section is included.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Existing CMake + CTest; disposable shell driver; no new framework or dependency |
| Config file | `tests/CMakeLists.txt` (existing `runner-process` registration) |
| Quick run command | `sh "$phase57_scratch/feasibility.sh" positive` (scratch driver; created and frozen before the run) |
| Controls command | `sh "$phase57_scratch/feasibility.sh" controls` (only after a positive pass) |
| Full regression | `ctest --preset dev -R '^runner-process$' --output-on-failure` |
| Full gate | `sh tools/gate.sh` followed by `dash tools/gate.sh` |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|--------------|
| PLAY-04 | Frozen schedule reaches the objective; the same judge accepts the positive and rejects suppressed action, beacon stall, video blank and audio blank with liveness live | Integration feasibility | `sh "$phase57_scratch/feasibility.sh" positive`; then `... controls` | ❌ Wave 0 (disposable, scratch-only) |
| PLAY-04 (static) | Every oracle value traces to source; schedule maps to the IVSS consumer | Static derivation review | Inspect `57-ORACLE.md` against the cited lines; `git diff --check` | ❌ Wave 0 (artifact) |
| Phase 55 preservation | Exact-null Lamp Tone, no-file-access, ordinary-content lifecycle/refusal | Integration regression | `ctest --preset dev -R '^runner-process$' --output-on-failure` | ✅ existing |
| Repo hygiene | No production/recurring-test edits; scratch removed | Static | `git status --porcelain`; `test -s` on the verdict record; `sh -n` on the wrapper | ✅ existing |

### Sampling Rate

- **Before the positive:** `sh -n` the wrapper; verify the oracle commit/SHA-256 and comparator hashes; run watchdog
  self-control (quiet stop + one-second expiry with marker-before-TERM and reap).
- **Positive:** one child, 8 calls, 15-second bound. On failure, record the first failed predicate and stop.
- **Controls:** only after the positive; four fresh children, same judge, 15-second bound each.
- **Before `$gsd-verify-work`:** full `runner-process` and both gate forms green; the Phase 55 cases unchanged.

### Wave 0 Gaps

- [ ] `.planning/phases/57-.../57-ORACLE.md` — the frozen corrected schedule, XRGB/PCM witness and control matrix,
      derived from the cited source lines.
- [ ] `$phase57_scratch/feasibility.sh` and the scratch driver/capture implementation — disposable, hashed before the
      positive, removed at handoff.
- [ ] `$phase57_scratch/build/` — disposable sanitized Ninja build (`Debug`, `-O1 -g`, `IVS_SAN=ON`, `IVS_WERROR=ON`,
      `IVS_FAULT_CONTROLS=ON`), matching the Phase 56 recipe (`56-ORACLE.md:14-21`).
- [ ] No recurring test/CMake/probe edit until the gate passes; if it passes, a later phase decides recurring
      coverage and cost.

## Security Domain

> `security_enforcement` is enabled (`security_asvs_level: 1`), so this section is included.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No identity or session in this test seam. |
| V3 Session Management | no | No session state. |
| V4 Access Control | no | Local disposable test; no authorization boundary. |
| V5 Input Validation | yes | Validate every callback's width/height/pitch/extent before indexing; `memcpy` unaligned pixel words; check `frames × 2` and buffer bounds before the audio loop; reject malformed geometry/size as an infrastructure finding. |
| V6 Cryptography | yes (integrity only) | SHA-256 (`shasum -a 256` or `cmake -E sha256sum`) binds the oracle and comparator; no confidentiality or authentication claim. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malformed video callback (wrong pitch/size) → out-of-bounds read | Tampering / DoS | Check `width==159`, `height==96`, `pitch>=636` before indexing; refuse and record. |
| Malformed audio batch (huge/zero extent) | DoS | Validate the batch frame count and global range before indexing; return the consumed count. |
| Untrusted content path / FIFO block | DoS | The module stats before opening (`host/libretro/ivs_libretro.c:269-329`); the test uses only manifested project-authored files in a `mktemp` scratch dir. |
| Leftover child process / hung module | DoS | Armed 15-second watchdog, marker before TERM, reap; self-control before the positive. |
| Digest mismatch / edited oracle after the run | Tampering | Commit and hash the oracle and comparator before the positive; verify the digests in the verdict record. |
| Path injection into scratch commands | Tampering | Quote paths; use `mktemp -d`; never `eval` untrusted values. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The first guest service is frame 1 (slot 0 is undrawn) because EIS lands after frame 0's 15,164-tick INTRM window. | Derivation §2 | Low: the slot-1..7 witness is unaffected; only the explanation of slot 0 changes. |
| A2 | The frame-4 score write lands inside the Phase 56 sweep `[238944, 240584]`, so the PCM ranges are unchanged. | Derivation §8 | If it lands outside, re-sweep the converter over the actual write tick; the source algorithm is unchanged. |
| A3 | The four controls behave as the matrix predicts in fresh sessions. | Control Matrix | If a control cannot fail its named predicate while liveness passes, record a no-go; do not weaken the judge. |
| A4 | The Phase 56 "held-input masks 02/08" are bit indices, not controller masks. | Derivation §6 | Low: the new oracle records both the bit index and the actual `0x04`/`0x100` word and `$DE`/`$DB` port byte, so the ambiguity is removed. |

## Open Questions (RESOLVED)

1. **Will the corrected positive pass?**
   - What we know: every derived value is consistent with the source, the unchanged IVSS, the palette and the
     converter; the Phase 56 miss is fully explained by the one-call input shift.
   - What is unclear: only a fresh run decides; the module could still have an unrelated defect.
   - Recommendation: freeze and run the positive exactly as derived; if it fails, record the first failed predicate
     and a new no-go, do not retrofit the expectation.
   - Resolution: decided by the bounded run. The plan freezes the source-derived oracle and runs exactly one
     ordinary-content positive through public callbacks; a full acceptance fulfills PLAY-04, and any failed predicate
     records a new bounded no-go with no oracle retrofit. Nothing remains open here.

2. **Exact score-write tick within the sweep.**
   - What we know: the ISR path to `MVO R2, SCORE_CELL` is ~300 cycles (~1,200 ticks) after the frame-4 start, so
     ~240,150–240,250, inside `[238944, 240584]`.
   - What is unclear: the exact tick depends on the interrupt-entry latency and the branch path; the ±100 PCM
     tolerance covers it.
   - Recommendation: keep the frozen ranges; optionally record the observed score tick as a diagnostic, not as an
     oracle input.
   - Resolution: resolved by the frozen ±100 PCM tolerance, which covers the entire sweep `[238944, 240584]`, so the
     exact tick need not be pinned. The observed score tick is recorded as a diagnostic only, never as an oracle input.

3. **Whether to record the slot-0 content.**
   - What we know: slot 0 is the display-off border fill; it is not an objective witness.
   - What is unclear: whether the comparator should assert it is all-zero as a startup sanity check.
   - Recommendation: record it as a diagnostic only; do not make it a positive predicate.
   - Resolution: resolved. Slot 0 is recorded as a diagnostic border-fill note only and is never an objective
     predicate.

## Sources

### Primary (HIGH confidence — opened this session)

- `fixtures/FX-beacon-catch-1/beacon-catch.asm` (lines 13-32, 48, 54-196, 198-277) and
  `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` (lines 32-331).
- `fixtures/FX-beacon-catch-1/manifest.json` (project-authored, MIT, manifested recipe).
- `data/scenarios/beacon-catch-objective.ivss` (lines 1-147; inputs 74-77, frame asserts 104-146).
- `data/profiles/intv-2609-ntsc-family-p1.json` (crystal 77, ticks 87, scanlines 116, cycles/line 126,
  input controls 595/655, input model 885-896, PSG 925/935/1117, STIC effects 1229, STIC windows 1284-1384,
  video 1454-1504).
- `data/expected/input-bits.ids` (KEY_3 bit 2, KEY_9 bit 8); `data/expected/libretro-input.ids`
  (KEY_3 → joypad A, KEY_9 → joypad L3).
- `host/libretro/ivs_libretro.c` (269-329 stat-before-open, 388-436 sampling, 440-480 video, 485-527 audio,
  735-800 run, 1175-1193 no memory view).
- `core/src/machine/machine_bound.c` (223-235 limit, 633-702 event application/step);
  `core/src/machine/machine_input.c` (218-248 apply_due).
- `core/src/stic/stic_events.c` (40-105), `core/src/stic/stic_frame.c` (384-507),
  `core/src/stic/stic_lines.c` (12-43), `core/src/stic/stic_regs.c` (30-76),
  `core/src/stic/stic_cards.c` (6-11, 60-68, 96-104).
- `runner/frame_export.c` (12-15 palette, 42-49 lookup).
- `tools/pcm/ivs_refpcm.c` (9-18 DAC/DC, 78-93 emit, 125-141 feed) and `tools/pcm/ivs_refpcm.h` (22-47).
- `tests/ivs_libretro_probe.c` (90-254 callback observers, 1274-1432 demo judge/run, 1591-1641 load/register).
- `tests/runner-process-tap.sh` (348-368 `run_one`, 891-902 `beacon_make_source_variant`).
- `cmake/IvsSticTable.cmake` (62-63 event table, 705-721 generation).
- Phase 56 records: `56-NO-GO.md` (34-90), `56-FEASIBILITY.md` (10-74), `56-ORACLE.md` (66-214),
  `56-CONTEXT.md` (13-38), `56-RESEARCH.md` (47-181), `56-VALIDATION.md` (16-68).
- Governing: `.planning/ROADMAP.md:41-80`, `.planning/REQUIREMENTS.md:13-65`, `.planning/STATE.md:1-30`,
  `.planning/ops/GUARDRAILS-v0.17.md:1-80`, `.planning/milestones/v0.17.0-CONTEXT.md:7-67`.

### Secondary (MEDIUM confidence)

- None required for the derivation; the source files above are authoritative for this phase.

### Tertiary (LOW confidence)

- None. The only unrun predictions are the control outcomes (Assumption A3), which the phase exists to test.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — existing tools verified locally (CMake 4.4.3, Ninja 1.13.2, Apple clang 21.0.0, CTest 4.4.3).
- Architecture: HIGH — every frame/slot/input/palette/PCM rule was read in the cited source file.
- Pitfalls: HIGH — the Phase 56 failure is reproduced by the source-derived off-by-one-frame model; the PCM ranges
  were independently re-simulated from the converter algorithm.

**Research date:** 2026-12-08
**Valid until:** 30 days for the source-derived values (stable tree); re-derive if the profile, palette, converter,
run/input seam or authored source changes.

## RESEARCH COMPLETE

**Phase:** 57 - Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch
**Confidence:** HIGH for the source derivation; MEDIUM for the not-yet-run positive/controls.

**Key findings:**
- Phase 56's failure is an input-timing off-by-one-frame error: an event at run-k start is consumed by the frame-k
  ISR, so KEY_3 at run 1 moved the catcher in frame 1 (erasing slot-1 catcher-top) and KEY_9 at run 3 was read
  before the beacon turn (so it never scored).
- The corrected schedule is KEY_3 at run 2, KEY_9 at run 4 (releases at runs 3 and 5), with runs 0/1/6/7 neutral.
- The corrected witness: slot 1 `(35,48)=0x00228822`, `(91,48)=0x0022AAAA`; slot 2 `(35,64)=0x00228822`,
  `(35,48)=0`; slot 3 `(91,64)=0x0022AAAA`, `(91,48)=0`, score `0`; slot 4/7 score `0x00AA22AA`; PCM 3,190 = 0,
  4,292 ∈ [8738, 8958], 4,295 ∈ [-1267, -1047], stereo equal.
- The PCM ranges were independently reproduced by simulating `ivs_refpcm` from its source algorithm; the score write
  stays inside the same sweep window.
- No emulator defect is implicated; the beacon's correct palette word and the later movement pixels rule out a
  coordinate/palette/slot/converter error.

**File created:** `~/projects/iamverysmartvision/.planning/phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-RESEARCH.md`

**Ready for planning:** Yes. The planner can freeze `57-ORACLE.md` from the tables above, then create the disposable
comparator and the positive/controls sequence.
