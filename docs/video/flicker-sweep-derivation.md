# Hand derivation of the program `flicker-sweep`

Plan 92-01 of Phase 92 ("Flicker probe packet"), requirement PRB-01. This file is the oracle of the
authored strobe-offset guest `fixtures/FX-flicker-sweep-1/flicker-sweep.asm`. It is committed
**before the guest is assembled or executed once** (D60-04): every offset in the table below is
hand-derived from the same frame timeline and the same printed cycle table the
`docs/video/diag-flicker-1-derivation.md` page carries, never read back from the core, a listing or a
probe row. No owner image, no title name and no title count enters this file.

Scope rules carried from `92-CONTEXT.md` and the phase guardrails:

- **Project-authored only (D11).** The guest is an original CP1610 cartridge program built by the
  in-tree `ivs_asm` and `ivs_pack` (MIT). It contains no EXEC/GROM/cartridge content, no glyph, tune,
  picture or text, no EXEC call and no graphics-ROM read. It reads no controller port: there is no
  selector and no input at all.
- **Oracle first (D60-04).** The offsets are written down here before any byte is assembled or any
  frame is produced. No frame hash is an expectation; a hash would be repeatability only.
- **Reproduce or falsify (D60-05).** The delay counts and addresses below are fixed by this
  arithmetic; they are never tuned against a probe row.
- **No title claim (D-103).** This derivation names a mechanism at the register-window close. It says
  nothing about any title, and no count here is a title count.
- **No default moves.** Neither the profile nor any core field is changed: the probe exercises the
  shipped `reg_window_cpu_cycles` and records what this authored guest does with it.

## (a) The guest, the card and the one strobe per frame

The guest is entered through the project boot stub, contract 2, at `$5000` with the zero graphics ROM
and the profile `intv-2609-ntsc-family-p1`. It writes one GRAM card row and one BACKTAB word in
frame 0, as `flicker-vbl` does, so a frame whose display was armed shows a foreground pixel and a
frame whose display was not armed shows the border fill. The rendered colour is not an expectation
here; the probe reads the frame slot's displayed flag only.

1. **The card.** Graphics RAM card 0 row 0 is `$3800 + 0 * 8 = $3800`, written with `$0080`: bit 7 is
   the leftmost card pixel and a set bit is foreground. Rows 1 to 7 are never written and stay zero.
2. **The reference.** BACKTAB word 0 at `$0200` is written with `$0802` = GRAM select, card 0,
   foreground colour 2, background colour 0.
3. **Frame 0 is the arming frame.** The reset entry is `B init`; `init` writes the mode selector
   `$0021`, the card row, the BACKTAB word, then joins `wait`. The counted `wait` is longer than the
   frame-0 interrupt level's lifetime, so the first `EIS` lands after that level has dropped and frame
   0 gets no interrupt. No strobe is written in frame 0, so frame 0 is not displayed.
4. **One strobe per frame from frame 1 on.** From frame 1 the reset is repeated by one interrupt
   routine per frame (contract 2). The routine increments the frame counter `$02F1`, executes a nested
   counted delay whose outer count is the new frame number, writes `$0020` once, then returns to
   `wait` and re-arms. One strobe arms one frame; there is no selector, so the guest has one limb.
5. **No input, no halt.** The guest reads no controller port and never halts; the idle loop after
   each `EIS` is `B idle`.

## (b) The frame timeline (unchanged from the diag-flicker-1 page)

Frame length is 59,736 master ticks (14,934 CPU cycles of 4 ticks). Frame `k` spans ticks
`[S_k, S_(k+1))` with `S_k = 59,736 k`. Per frame the timeline opens the register gate at the frame
start and closes it at tick 8,000 (frame cycle 2,000). A store's stamp is its unit start plus its
access offset in CPU cycles times 4 ticks; a `$0020` write arms the display only when the register
gate is open at the stamp, and the tie rule applies an event whose tick is at or below the stamp
first, so an access stamped at or after the close tick is blocked.

Base cycles are the printed counts of the core's decode table, the same table the diag-flicker-1
page reproduces:

| Step | Cycles |
|---|---|
| `MVI` direct read | 10 |
| `INCR` / `DECR` | 6 |
| `MVO` direct write (access offset 6) | 11 |
| `MOVR` register to register | 6 |
| `MVII #imm, R` | 8 |
| `BNZE` taken / not taken | 9 / 7 |
| `J` (three words) | 12 |
| Interrupt entry (INTAK, DW, IAB) | 9 |
| Stub `JD $5004` | 12 |
| `EIS` | 4 |

## (c) The component table and the law

The interrupt phase is bounded: the idle loop `B idle` starts a unit every 9 cycles, so the first
open boundary after the frame-1 level rises accepts the interrupt between frame cycle 9 and frame
cycle 18 after the level; add the 9-cycle entry and the 12-cycle `JD` and the routine starts between
frame cycles 21 and 30, nominal **29**. That 9-cycle phase is the accept-phase bound carried through
this page, `accept-phase-cycles = 9`.

The routine's components to the strobe stamp, nominal:

| Component | Cycles |
|---|---|
| Interrupt entry | 9 |
| Stub `JD $5004` | 12 |
| `MVI $02F1, R0` | 10 |
| `INCR R0` | 6 |
| `MVO R0, $02F1` | 11 |
| `MOVR R0, R2` | 6 |
| **Subtotal, routine start to the delay** | **54** |
| Nested delay, one outer iteration (below) | 111 |
| Strobe write and its acceptance phase, nominal | about 12 |
| **Base to the frame-1 stamp: 54 + 12 + 111** | **177** |

The strobe write is the `MVO R0, $0020`; its access offset is 6 cycles and the remaining ~6 cycles
are the acceptance phase already counted in the bound, so the component row is stated as about 12.

**The nested counted delay.** With `N = INNER = 6`:

- one inner pass is `MVII #6, R1; inner: DECR R1; BNZE inner`, which is `15N + 6 = 96` cycles to the
  final not-taken `BNZE` (`8 + 6N + 9(N - 1) + 7`);
- each outer iteration adds `DECR R2` 6 and `BNZE outer` 9, and the last adds 7 instead of 9, so one
  outer iteration costs `step = 15N + 21 = 111` cycles (the ±2 from the final not-taken branch is
  inside the 9-cycle phase bound);
- `R2` holds the new frame number `f`, so the delay costs `f * 111` cycles.

Therefore the strobe stamp offset from the frame start is

`offset(f) = 54 + 111 f + 12 = 177 + (f - 1) * 111` cycles, for `f >= 1`.

The register gate closes at frame cycle 2,000; a stamp at or after it is blocked. Frame 0 is not
swept: it is the arming frame.

## (d) The frozen 18-row table

Frozen before the first assembly. `offset` is the nominal frame-cycle stamp; `gate` is the decision
at the 2,000-cycle close.

| Frame `f` | `offset(f)` (cycles) | Gate decision |
|---|---|---|
| 1 | 177 | accepted |
| 2 | 288 | accepted |
| 3 | 399 | accepted |
| 4 | 510 | accepted |
| 5 | 621 | accepted |
| 6 | 732 | accepted |
| 7 | 843 | accepted |
| 8 | 954 | accepted |
| 9 | 1,065 | accepted |
| 10 | 1,176 | accepted |
| 11 | 1,287 | accepted |
| 12 | 1,398 | accepted |
| 13 | 1,509 | accepted |
| 14 | 1,620 | accepted |
| 15 | 1,731 | accepted |
| 16 | 1,842 | accepted |
| 17 | 1,953 | accepted |
| 18 | 2,064 | blocked at the close |

**Prediction: exactly one transition.** Frames 1 to 17 stamp before the 2,000-cycle close and are
displayed; frame 18 stamps after it and is blank. The 9-cycle phase bound does not blur it: frame 17
is at most `1,953 + 9 = 1,962 < 2,000`, and frame 18 is at least `2,064 - 9 = 2,055 >= 2,000`. The
table and the single transition are a prediction about this authored guest and this profile only.

## (e) What the three-frame probe prints

The probe reports the frame slot's displayed flag. For the first three frames of this guest:

- frame 0: **not displayed** (arming frame, no strobe delivered before the frame ends);
- frame 1: **displayed** (stamp 177, inside the gate);
- frame 2: **displayed** (stamp 288, inside the gate).

A probe row that differs is a disagreement: the layer order below names where to look first.

## (f) Layer order of the first disagreement

1. **Gate state.** The stamp of the `$0020` write compared with `[S_k, S_k + 8,000)`. A write at or
   after the close tick has a closed gate; this is a condition, not a measured value.
2. **Display latch.** An accepted strobe sets the latch; a blocked one does not.
3. **Frame word.** The frame slot's displayed flag is the latch decision; a blank frame's slot still
   exists.
4. **Guest timing.** If the gate and the latch agree with this page but the row disagrees, the first
   suspect is the source's cycle shape (the delay counts), then the page.
5. **Probe plumbing.** Only then the image, the probe arguments or the profile.

## (g) Evidence boundary

This derivation predicts what this authored guest and the fixed profile produce: the per-frame
displayed flags at the swept strobe offsets, with one transition between frames 17 and 18. It is a
mechanism witness, not a title witness. It does not measure the console, does not choose a different
window length or gating policy (`unknown-default-chosen`, C94), tunes no default and classifies no
title: C1 stays open and the probe output under `refs/` is a lead, never evidence.
