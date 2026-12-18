# Hand derivation of the programs `flicker-vbl` and `flicker-edge`

Plan 63-01 of Phase 63 ("Classify the Reported Flicker"), requirement FLK-02, decision D-111. This file
is the oracle of the two authored strobe guests. It is committed **before the first run** of either
guest (D60-04): every expected `displayed` flag and probe pixel below is hand-derived from the frame
timeline and the card rules, never read back from the core, a listing or a test result. No owner image,
no title name and no title count enters this file; the reported title is `SEED-261204-q8m` and its
classification stays `unknown` (D11).

Scope rules carried from `63-CONTEXT.md`, `63-RESEARCH.md` and D-111:

- **Project-authored only (D11).** Both guests are original CP1610 cartridge programs built by the
  in-tree `ivs_asm` and `ivs_pack` (MIT). They contain no EXEC/GROM/cartridge content, no glyph, tune,
  picture or text, no EXEC call and no graphics-ROM read. Each reads the controller port `$01FE` once
  in its initialization: that is the only outside input, and it selects which limb to exercise.
- **Expectations frozen first (D60-04).** The four `displayed` vectors and the four per-frame probe
  pixels are written down here before any source is assembled or any scenario is executed. No frame hash is
  an expectation; a hash would be repeatability only.
- **Reproduce or falsify (D60-05).** The delays and addresses below are fixed by this arithmetic; they
  are never tuned against a run.
- **No title claim (D-103, D-111).** This derivation names a mechanism at the register-window edges.
  It says nothing about any title, and no count here is a title count.

## (a) The two guests, the selector, the card and the pixel rules

Both guests are entered through the project boot stub at `$5000` with the zero graphics ROM and the
profile `intv-2609-ntsc-family-p1`. Each writes one GRAM card row and one BACKTAB word in frame 0, so a
frame whose display was armed shows a foreground pixel at plane `(0,0)`, and a frame whose display was
not armed shows the display-off border fill.

1. **The card.** Graphics RAM card 0 row 0 is `$3800 + 0 * 8 = $3800`, written with `$0080`: bit 7 is
   the leftmost card pixel and a set bit is a foreground pixel, so card pixel `(0,0)` is foreground and
   card pixels `(1,0)` to `(7,0)` are background. Rows 1 to 7 are never written and stay zero.
2. **The reference.** BACKTAB word 0 at `$0200` is written with `$0802` = `0000 1000 0000 0010`: bit
   11 selects GRAM, bits 8..3 hold card 0, bits 2..0 hold foreground color 2, and bits 13..12 hold
   background color 0. BACKTAB word 0 covers card cell row 0, column 0, plane `x = 0..7`, `y = 0..7`.
   With the card present, a displayed frame therefore shows foreground index **2** at `(0,0)` and
   background index **0** at `(1,0)`; a display-off frame is the border fill, border color register
   `$2C` = 0, so `(0,0)` reads **0**.
3. **The selector.** Both guests read port 0 (`$01FE`) once, keep the low byte, and select a limb; any
   other value behaves as the steady limb. The four scenarios set the low byte with the scenario word
   `c0`: no input reads `FF` (steady), `KEY_1` reads `7E` (skip), `KEY_2` reads `BE` (late) and
   `KEY_3` reads `DE` (early) — the same controller words `diag-stic-2` uses.
4. **`flicker-vbl` (contract 2, interrupt-driven).** Reset entry at `$5000`, interrupt entry at
   `$5004`, interrupts re-armed, no `HLT`. Frame 0 writes the card and the BACKTAB word, stores the
   selector at `$02F2`, then arms after the counted wait described in (b); frame 0 is therefore not
   displayed. From frame 1 on, one interrupt routine executes per frame, increments the frame counter at
   `$02F1`, and writes `$0020` inside the register window. In skip mode (`7E`) the routine omits the
   strobe on frame 2 only. One strobe arms one frame (`display_latch_cleared_each_frame = 1`).
5. **`flicker-edge` (contract 1, non-interrupt).** Reset entry at `$5000`, no interrupt routine.
   Frame 0 writes the card and the BACKTAB word. A counted delay then places one `$0020` write at the
   selected frame-1 limb: late `S_1 + reg_window_ticks`, early `S_1 - 4`. Both are blocked, so frame 1
   is blank. A second counted delay places an accepted `$0020` write inside frame 2's register window
   (about cycle 991 of frame 2), so frame 2 is displayed. A third delay then reaches `HLT` / `TSTR R0`,
   and the CPU halts; the stable follower makes `halted == yes` deterministic. The steady limb writes
   its first strobe inside frame 1's register window (about cycle 572), so it displays frames 1 and 2.
6. **Counting.** The register gate is `[S_k, S_k + reg_window_ticks)` with `S_k = k * frame_ticks`. The
   shipped profile has `frame_ticks = 59,736` (14,934 CPU cycles of 4 ticks) and
   `reg_window_ticks = 8,000` (2,000 CPU cycles). An access stamp is the unit start plus the access
   offset in CPU cycles times 4 ticks plus `access_strobe_ticks` (0); every stamp is a multiple of 4
   ticks. The tie rule applies an event whose tick is at or below the stamp before the access acts, so
   an access stamped exactly at a close tick is blocked and the last accepted tick is 4 below it.

**The five register-window limbs, named by relation to `frame_ticks` and `reg_window_ticks`:**

| Limb | Relation | At `k = 1` (ticks) | Gate decision |
|---|---|---|---|
| before open | `S_k - 4` | 59,732 | blocked (frame `k-1`'s register gate is closed) |
| at open | `S_k` | 59,736 | accepted (`FRAME_START` opens the gate at this tick) |
| last inside | `S_k + reg_window_ticks - 4` | 67,732 | accepted |
| at close | `S_k + reg_window_ticks` | 67,736 | blocked (the `REG_CLOSE` event applies first) |
| after close | `S_k + reg_window_ticks + 4` | 67,740 | blocked |

The **early scenario is the before-open blocked limb** (`S_1 - 4`, vector `no, no, yes`). Its accepted
twin is a distinct limb, the **last-inside** one (`S_1 + 7996`, vector `no, yes, yes`); that twin and
the at-open and after-close limbs are exercised in-process by `stic.window.reg-edges` in plan 63-02,
because the runner report has no blocked-write key and the early scenario's displayed vector is masked
(the blocked write leaves the frame blank exactly as a missing write would). The late scenario is the
at-close limb (vector `no, no, yes`); the in-process blocked counter, not the displayed vector,
separates it from the early limb. This resolves the CONTEXT's ambiguous "early twin is accepted"
wording: the early write is blocked; the accepted twin is the last-inside limb.

## (b) Timing (project cycle model, from the GI CP-1600 manual tables)

Frame length is 59,736 master ticks (14,934 CPU cycles of 4 ticks). Frame `k` spans ticks
`[S_k, S_(k+1))` with `S_k = 59,736 k`; frame 0 spans `[0, 59,736)`. Per frame the timeline opens the
register gate and the graphics-memory gate at the frame start, closes the register gate at tick 8,000
(cycle 2,000), closes the graphics-memory gate at tick 15,120 (cycle 3,780) — deciding `windows_active`
from the display latch and, with the latch clear under `open-while-blank`, keeping the graphics gate
open for the whole frame — fetches row 0 at tick 15,392 (cycle 3,848) and completes the frame at
`S_(k+1)`. A store's stamp is its unit start plus its access offset in cycles times 4 ticks; a `$0020`
write arms the display only when the register gate is open at the stamp.

Base cycles used (the modeled counts; `MVO` direct writes at access offset 6 cycles, `MVO@` indirect
writes at access offset 4 cycles). These are the printed counts the core's decode table carries;
`SDBD` costs 4 and adds 2 to the following external-reference instruction, so `SDBD; MVII` is 14.

| Step | Cycles |
|---|---|
| Reset entry | 5 |
| Boot stub `B`, `DIS`, `MVII`, `J` | 9 + 4 + 8 + 12 = 33 |
| `B init` (taken) | 9 |
| `MVO R0, $0021` / `$0020` / `$0200` / `$02F2` (direct write) | 11 each |
| `MVI $01FE, R` (direct read) | 10 |
| `MVII #imm, R` | 8 |
| `ANDI` / `CMPI` (immediate) | 8 |
| `SDBD` then `MVII #imm, R` | 4 + 10 = 14 |
| `MVO@ R0, R2` (indirect write) | 9 |
| `INCR` / `DECR` | 6 |
| `BNZE` taken / not taken | 9 / 7 |
| `BZE` taken / not taken | 9 / 7 |
| `B` taken | 9 |
| `NOP` | 6 |
| `EIS` | 4 |
| Interrupt entry (INTAK, DW, IAB) | 9 |
| `JD $5004` (jump-and-disable) | 12 |
| `HLT` / `TSTR R0` | 4 / 6 |

A counted delay `MVII #N, R1; loop: DECR R1; BNZE loop` takes `8 + 6N + 9(N-1) + 7 = 15N + 6` cycles
from the `MVII` to the end of the final (not-taken) `BNZE`. A path is padded with whole instructions
(`NOP`, `MVII #0, R`, `B` to the next label) so a delay ends on the required cycle; padding is part of
the arithmetic below, not a tuning knob.

### `flicker-edge` (contract 1) — the edge limbs

The guest reaches `init` at cycle 47 (5 reset + 33 stub + 9 `B init`). Initialization and dispatch:

| Step | Unit start | Cycles | Ends |
|---|---|---|---|
| `MVO R0, $0021` | 47 | 11 | 58 (stamp 53 = tick 212) |
| `MVI $01FE, R1` | 58 | 10 | 68 |
| `ANDI #$00FF, R1` | 68 | 8 | 76 |
| `SDBD; MVII #$3800, R2` | 76 | 14 | 90 |
| `MVII #$0080, R0` | 90 | 8 | 98 |
| `MVO@ R0, R2` (GRAM card 0 row 0) | 98 | 9 | 107 (stamp 102 = tick 408) |
| `SDBD; MVII #$0802, R0` | 107 | 14 | 121 |
| `MVO R0, $0200` (BACKTAB word 0) | 121 | 11 | 132 (stamp 127 = tick 508) |
| `CMPI #$00BE, R1` | 132 | 8 | 140 |
| `BZE late` taken / not taken | 140 | 9 / 7 | late starts 149 / next 147 |
| (`early`) `CMPI #$00DE, R1` | 147 | 8 | 155 |
| (`early`) `BZE early` taken | 155 | 9 | early starts 164 |
| (`steady`) `B steady` taken | 162 | 9 | steady starts 171 |

The two frame-0 stores are inside frame 0 with the display latch clear, so the shipped
`open-while-blank` policy serves the GRAM store (its stamp 102 is far below the graphics close at
15,120; the gate stays open for the blank frame regardless) and the BACKTAB store is not gated. The two
stores are complete before frame 0's row latch would matter, and frame 0 is never displayed.

**Late limb (`BE`, at close).** Two `NOP` (12 cycles) reach 161 and the `SDBD` of the 16-bit count
costs 4; `SDBD` then `MVII #1117, R1` plus the loop costs `15 * 1117 + 12 = 16,767` cycles from the
`SDBD`, so the `MVO R0, $0020` unit starts at cycle **16,928** and its access stamp is
`16,928 + 6 = 16,934` cycles = **tick 67,736 = S_1 + 8,000**. `REG_CLOSE`
(frame 1's event at 67,736) is applied first by the tie rule, the register gate is closed at the stamp,
the write is blocked, the display latch stays clear, and frame 1 is blank.

**Early limb (`DE`, before open).** One `NOP` (6 cycles) reaches 170; `SDBD` then `MVII #983, R1` plus
the loop costs `15 * 983 + 12 = 14,757` cycles from the `SDBD`, so the `MVO R0, $0020` unit starts at
cycle **14,927** and its stamp is `14,927 + 6 = 14,933` cycles = **tick 59,732 = S_1 - 4**. Frame 0's register gate
closed at tick 8,000, so the write is blocked; `FRAME_START` of frame 1 clears the latch at 59,736 and
frame 1 is blank.

**Steady limb (default).** `MVII #0, R2` (8 cycles) pads from 171 to 179; `MVII #1021, R1` at 179; the
delay is `15,321`, so the frame-1 `MVO R0, $0020` unit starts at cycle **15,500** and its stamp is
15,506 cycles = tick 62,024, inside frame 1's register window `[59,736, 67,736)` (frame cycle 572). The
write is accepted, frame 1 is displayed, and frame 2 is displayed by the next strobe.

**The accepted frame-2 strobe (all three limbs).** After the frame-1 write the guest delays to an
accepted `$0020` write inside frame 2's register window, then to `HLT`:

| Path | From | Pad | `MVII` / delay | Frame-2 `MVO` start | Stamp (ticks) |
|---|---|---|---|---|---|
| late | cycle 16,939 | `B late2` (9) | `#927`, 13,911 (plain) | 30,859 | 123,460 (frame-2 cycle 991) |
| early | cycle 14,938 | `B early2` (9) | `#1060`, 15,912 (`SDBD`) | 30,859 | 123,460 (frame-2 cycle 991) |
| steady | cycle 15,511 | `MVII #0, R2` (8) | `#965`, 14,481 (plain) | 30,000 | 120,024 (frame-2 cycle 138) |

Each stamp is inside frame 2's register window `[119,472, 127,472)`; the write arms frame 2's display,
which `GMEM_CLOSE` (tick 134,592) turns into `windows_active = 1`, so frame 2 is displayed at
`S_3 = 179,208`.

**The halt.** After the frame-2 write the guest delays to `HLT` at cycle **45,991** = tick **183,964**
(late and early: `MVI $0200, R0` (10) plus `MVII #1007, R1` and a 15,111-cycle delay; steady: a
`MVII #0, R2` (8) pad, then `SDBD; MVII #1064, R1` and a 15,972-cycle delay). `HLT` sets the stop latch
and is not interruptible; `TSTR R0` executes and the CPU halts at the next open boundary. The pure stamp
19,756 ticks into frame 3 is deliberately placed there, not at frame 2's end: in a **displayed** frame
the STIC's bus windows (first at frame cycle 3,791, then every 912 cycles for 114 cycles, 13 per frame)
stall the CPU by up to about 116 CPU cycles each, and grants only ever *add* machine time. The halt
therefore lies strictly inside frame 3 in every case: its pure time 183,964 exceeds `S_3` by 4,756
ticks and the total grant time of frame 2 is far below the 55,000 ticks to `S_4 = 238,944`. The exact
halt tick is **not** a frozen value; the frozen facts are that frame 2 is delivered before the halt and
that the halt is an `CPU_HALTED` stop after the last captured frame. The late and early scenarios
therefore run to **4 frames with `stop halted`** (the halt happens before `S_4`, so frame 3 is not
delivered and exactly three frames are captured). A `run-to 3 frames` bound would exit on the target
before the halt, which is a target stop and not the intended `CPU_HALTED`; the later bound is the
correct form for a halt that cannot be placed at the target boundary itself under bus-grant stalls.

**Correction, before the first run (D60-04).** A count above the 10-bit immediate range (`$03FF`)
needs `SDBD`, which the assembler enforces; `SDBD; MVII #N` costs 6 more cycles than a plain `MVII #N`
(`15N + 12` from the `SDBD` rather than `15N + 6` from the `MVII`). The first draft of this section used
plain `MVII` for the three large counts (1117, 983 and 1064). This section was corrected once, before
any edge source or listing was committed and before any run of `flicker-edge` (the steady `flicker-vbl`
run is unaffected: its counts are below the range): the pads and one frame-2 stamp changed, and
**no frozen value of section (c) changed**.

### `flicker-vbl` (contract 2) — the interrupt entry

The initialization reaches `init` at cycle 47 and continues to the arming wait:

| Step | Unit start | Cycles | Ends |
|---|---|---|---|
| `MVO R0, $0021` | 47 | 11 | 58 |
| `SDBD; MVII #$3800, R2` | 58 | 14 | 72 |
| `MVII #$0080, R0` / `MVO@ R0, R2` | 72 | 8 / 9 | 80 / 89 (stamp 84 = tick 336) |
| `SDBD; MVII #$0802, R0` | 89 | 14 | 103 |
| `MVO R0, $0200` | 103 | 11 | 114 |
| `MVI $01FE, R1` / `ANDI #$00FF, R1` | 114 | 10 / 8 | 124 / 132 |
| `MVO R1, $02F2` (selector) | 132 | 11 | 143 |
| `B wait` | 143 | 9 | 152 |
| `MVII #500, R1` | 152 | 8 | 160 |
| counted delay (N = 500) | 160 | 7,506 | 7,666 |
| `EIS` | 7,666 | 4 | 7,670 |
| `B idle` | 7,670 | 9 | loops |

The first `EIS` starts at cycle 7,666 (frame 0), after the frame-0 interrupt level has dropped (the
level is held 3,791 cycles from the frame start) and far inside the documented re-arm band
`[3,777, 14,930]`; frame 0 gets no interrupt and is not displayed.

The idle loop is `B idle` (9 cycles), so unit starts repeat every 9 cycles. At frame 1 the level rises
at cycle 14,934; the first open boundary whose line sample is in frame 1 accepts the interrupt (the
exact boundary is the 9-cycle phase after cycle 14,934, about cycle 14,941), the entry unit is 9 cycles
and the stub's `JD $5004` is 12, so the routine starts about **cycle 14,963**. The routine executes before
the first bus window of the frame (frame cycle 3,791), so the strobe is never stalled:

| Routine step | Cycles | Frame-1 unit start / stamp |
|---|---|---|
| `MVI $02F2, R1` / `MVI $02F1, R0` | 10 / 10 | 14,963 → 14,973 → 14,983 |
| `INCR R0` / `MVO R0, $02F1` | 6 / 11 | 14,989 → 15,000 |
| steady: `CMPI #$007E, R1` / `BNZE stb` | 8 / 9 | 15,008 → 15,017 |
| steady: `MVO R0, $0020` | 11 (offset 6) | unit start **15,017**, stamp **15,023** (frame cycle 89) |
| skip, non-2: `BNZE` not taken / `CMPI #2` / `BZE` not taken | 7 / 8 / 7 | strobe unit start 15,030, stamp 15,036 |
| skip, frame 2: `BZE` taken | 9 | no strobe (`nostb` at 15,032) |

Every strobe is stamped within the first ~102 cycles of the frame, before the register gate closes at
frame cycle 2,000, so the acceptance is exact and does not depend on later grants. After the strobe the
routine re-arms (`DECR R6`, `J wait`, N = 500, `EIS`); the `EIS` starts about cycle 22,560 (frame cycle
~7,626), inside the band, after the level dropped at frame cycle 3,791. Frame 1 is displayed. Frames 2
and 3 repeat: steady strobes every frame; skip mode omits the strobe on frame 2 only (the frame counter
`$02F1` reads 2), so frame 2 is blank and frame 3 is displayed. The guest never halts.

## (c) Frozen expectations (hand-derived before the first run)

All four scenarios capture video in memory only; none writes raw output and none names `content user`.
A "displayed" value is the frame slot's `IVS_FRAME_F_DISPLAYED` flag; a pixel is plane `(x, y)` of the
published 159 x 192 plane, one row per television line (the positions asserted below are (0,0), which the
192-row publication leaves unchanged).

**`diag-flicker-1-steady`** (`flicker-vbl`, no input, `$01FE` low byte `FF`, capture 0 4, run-to 4
frames):

- `displayed`: frame 0 **no**, frame 1 **yes**, frame 2 **yes**, frame 3 **yes**
- pixel `(0,0)`: frame 0 **0**, frame 1 **2**, frame 2 **2**, frame 3 **2**
- `halted == no`; `video count == 4`

**`diag-flicker-1-skip`** (`flicker-vbl`, `input at_tick=0 c0=KEY_1`, `$01FE` low byte `7E`, capture 0
4, run-to 4 frames):

- `displayed`: frame 0 **no**, frame 1 **yes**, frame 2 **no**, frame 3 **yes**
- pixel `(0,0)`: frame 0 **0**, frame 1 **2**, frame 2 **0**, frame 3 **2**
- `halted == no`; `video count == 4`

**`diag-flicker-1-late`** (`flicker-edge`, `input at_tick=0 c0=KEY_2`, `$01FE` low byte `BE`, capture 0
3, run-to 4 frames stop halted):

- the frame-1 `$0020` write is stamped at `S_1 + 8,000` = tick 67,736 (at close, blocked)
- `displayed`: frame 0 **no**, frame 1 **no**, frame 2 **yes**
- pixel `(0,0)`: frame 0 **0**, frame 1 **0**, frame 2 **2**
- `halted == yes`; `video count == 3`

**`diag-flicker-1-early`** (`flicker-edge`, `input at_tick=0 c0=KEY_3`, `$01FE` low byte `DE`, capture 0
3, run-to 4 frames stop halted):

- the frame-1 `$0020` write is stamped at `S_1 - 4` = tick 59,732 (before open, blocked)
- `displayed`: frame 0 **no**, frame 1 **no**, frame 2 **yes**
- pixel `(0,0)`: frame 0 **0**, frame 1 **0**, frame 2 **2**
- `halted == yes`; `video count == 3`

**`diag-flicker-1-edge-steady`** (`flicker-edge`, no input, `$01FE` low byte `FF`, capture 0 3, run-to 4 frames
stop halted):

- the frame-1 `$0020` write is stamped inside the register window (tick 62,024, at `S_1 + 2,288`, accepted) and
  the frame-2 write at tick 120,024 (inside `[S_2, S_2 + 8,000)`, accepted)
- `displayed`: frame 0 **no**, frame 1 **yes**, frame 2 **yes**
- pixel `(0,0)`: frame 0 **0**, frame 1 **2**, frame 2 **2**
- `halted == yes`; `video count == 3`

This steady limb is the dispatch fall-through the late and early scenarios never reach: a selector that is
neither `BE` nor `DE` displays frames 1 and 2, so a regression that routed every selector to a blocked limb (or
dropped the steady branch) is caught by a vector the edge scenarios cannot produce.

The late and early vectors are identical; only the in-process `stic.window.reg-edges` blocked counter
(plan 63-02) separates the at-close limb from the before-open limb. No scenario asserts a blocked
count and no scenario asserts a frame hash.

## (d) Layer order of the first disagreement

When a run disagrees, the first disagreeing layer is named in this fixed order, not the loudest symptom:

1. **Gate state.** The stamp of the write compared with `[S_k, S_k + reg_window_ticks)`. A write at or
   after the close tick (or below the open tick) has a closed gate; this is a condition, not a measured
   value.
2. **Blocked-write counter.** Not exposed by the runner report. Plan 63-02's in-process
   `stic.window.reg-edges` reads `im->stic.blocked_writes` through the `sa_bus` seam at each of the five
   limbs; the early and late scenarios are indistinguishable here only because both are blocked
   (counter 1) — the counter is what separates the early limb from the last-inside accepted twin.
3. **Display latch.** An accepted strobe sets `im->stic.display_latch`; a blocked one does not, so the
   latch stays clear for the frame.
4. **Frame word.** `windows_active` is decided at `GMEM_CLOSE` from the latch; the frame slot's
   `displayed` flag is that decision. A blank frame's slot still exists; it is not "missing".
5. **Rendered pixel.** A displayed frame shows foreground 2 at `(0,0)`; a blank frame shows border 0.

## (e) Evidence boundary

This derivation proves what the authored guests and the fixed profile produce: the displayed vectors
above at the exact register-window limbs, with one content-versus-border pixel per frame. It is a
mechanism witness, not a title witness. It does not measure the console, does not choose a different
window length or gating policy (`unknown-default-chosen`, C94), and does not classify the reported
title: the per-title table is the owner's act (handoff H63-1, `not-performed` in this phase) and the
title classification is `unknown` until that table exists. The register-window policy that the
in-process edge test can move (`access_gating_when_off = 0`, the test-only broad alternate) is exercised
only inside plan 63-02's test, never by these scenarios and never by a profile change.

## (e) Expected per-frame blocked-write counts (Phase 89, FLK-06)

Added 2026-12-17, derived from sections (a) and (b) and frozen before the counting probe was written. A frame's count is
the number of STIC writes refused by a closed gate between the end of the previous frame and the end of this one.

| Run | Frame 0 | Frame 1 | Frame 2 | Frame 3 |
|---|---|---|---|---|
| `flicker-edge`, late (`KEY_2`) | blank, 0 | blank, 1 | content, 0 | not delivered (halt), 0 |
| `flicker-edge`, early (`KEY_3`) | blank, 1 | blank, 0 | content, 0 | not delivered (halt), 0 |
| `flicker-vbl`, skip (`KEY_1`) | blank, 0 | content, 0 | blank, 0 | content, 0 |
| `flicker-vbl`, steady | blank, 0 | content, 0 | content, 0 | content, 0 |

The late and the skip run each show a blank frame and differ in its count. The early write is stamped at `S_1 - 4`, so
it counts in frame 0, one frame before the blank it causes: read a nonzero count together with the following frame. A
nonzero count is a lead, not proof of a dropped strobe, because the counter covers every refused STIC write.
