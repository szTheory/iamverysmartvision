# Hand derivation of the programs `strobe-limbs` and `pad-echo`

Plan 112-01 of Phase 112 ("Qualify the references"), requirements REF-01 and REF-02. This file is the
oracle of the two authored guests in `fixtures/FX-diag-strobe-1/`. It is committed **before either source is
assembled or executed** (D60-04): every offset, `displayed` flag and probe pixel below is hand-counted from
the printed cycle table and the profile's frame timeline, never read back from the core, a listing or a
probe row. No owner image, no title name and no title count enters this file.

Scope:

- **Project-authored only (D11).** Both guests are original CP1610 cartridge programs built by the in-tree
  `ivs_asm` and `ivs_pack` (MIT), written from the CPU manual and the project's own guests. They contain no
  EXEC, GROM or cartridge content, no glyph, tune, picture or text, no EXEC call and no graphics-ROM read.
- **Reproduce or falsify (D60-05).** The delay counts and addresses are fixed by this arithmetic; they are
  never tuned against a result.
- **No default moves.** No profile field and no core file is changed.

## (a) The two guests

Both are entered through the project boot stub, contract 2: reset entry at `$5000`, interrupt entry at
`$5004`, interrupts re-armed each frame, no `HLT`. Profile `intv-2609-ntsc-family-p1`, zero graphics ROM.

**Initialization (frame 0).** Clear the 240 BACKTAB words, zero the guest's variables, wait 500 iterations
and execute `EIS`, so frame 0 gets no interrupt, no strobe, and is not displayed.

**`strobe-limbs`.** One interrupt routine per frame:

1. writes border colour 1 to `$002C`, so a blank frame and a displayed frame differ even if a graphics
   RAM write is refused;
2. selects Foreground/Background mode with a write to `$0021`;
3. writes graphics RAM card 0 row 0 (`$3800`) with `$0080`;
4. clears the previous card word and writes `$0802` (GRAM card 0, foreground 2, background 0) to BACKTAB
   row 0, column = limb;
5. waits a first delay chosen by the limb, writes the display strobe `$0020` once, waits a second delay;
6. advances the block counter (8 frames per limb) and the limb counter (0 to 4), drops the return word and
   executes `EIS`.

Frame `f >= 1` therefore uses limb `((f - 1) div 8) mod 5`, a period of 40 frames.

**`pad-echo`.** Its routine writes the strobe first, then repeats steps 1 to 3, writes the card word at
BACKTAB row 0, column 0, reads the controller port `$01FE` and writes eight BACKTAB words at `$0214` to
`$021B` (row 1, columns 0 to 7): `$0802` for a set bit of the low byte and 0 for a clear bit, bit 0 in
column 0. It then waits 500 iterations and re-arms.

## (b) The five strobe offsets

"ISR entry" is the unit start of the first instruction at `$5004`. Offsets are CPU cycles from it.

The profile records a register window of 2,000 cycles (alternate 2,900) and a graphics-memory window of
3,780 cycles, each counted from the frame start. The five offsets are placed against those three recorded
values and nothing else:

| Limb | Target offset | Placement |
|---|---|---|
| 0 | about 1,000 | inside the shortest register window |
| 1 | about 2,500 | between the two register-window figures |
| 2 | about 3,300 | between 2,900 and 3,780 |
| 3 | about 5,000 | past every recorded window value |
| 4 | about 10,000 | in the middle of active display |

## (c) Cycle table and interrupt entry

The printed counts carried by the core's decode table, as in `docs/video/diag-flicker-1-derivation.md`:

| Step | Cycles |
|---|---|
| `MVI` direct read | 10 |
| `MVO` direct write (access offset 6) | 11 |
| `MVI@` / `MVO@` indirect | 8 / 9 |
| `MVII` / `ADDI` / `ANDI` / `CMPI` (immediate) | 8 |
| `SDBD` then `MVII #imm, R` | 4 + 10 = 14 |
| `MOVR` / `ADDR` / `CLRR` / `INCR` / `DECR` / `SARC` | 6 |
| `B` taken | 9 |
| conditional branch taken / not taken | 9 / 7 |
| `EIS` | 4 |
| Interrupt entry (INTAK, DW, IAB) | 9 |
| Stub `JD $5004` | 12 |

The idle loop is `B idle`, so an open boundary comes every 9 cycles. With the line sampling lag, ISR entry
falls between frame cycle 21 and frame cycle 30, nominal **29**.

A counted delay `loop: DECR R2; BNZE loop` entered with `R2 = N` costs `15N - 2` cycles.

## (d) `strobe-limbs`: from ISR entry to the strobe stamp

| Instruction | Cycles | Offset at its end |
|---|---|---|
| `MVI V_LIMB, R1` | 10 | 10 |
| `MVII #1, R0` | 8 | 18 |
| `MVO R0, $002C` | 11 | 29 |
| `MVO R0, $0021` | 11 | 40 |
| `SDBD; MVII #$3800, R4` | 14 | 54 |
| `MVII #$0080, R0` | 8 | 62 |
| `MVO@ R0, R4` (card row) | 9 | 71 |
| `MVI V_PREV, R4` | 10 | 81 |
| `ADDI #$0200, R4` | 8 | 89 |
| `CLRR R0` | 6 | 95 |
| `MVO@ R0, R4` (clear previous word) | 9 | 104 |
| `MVO R1, V_PREV` | 11 | 115 |
| `MOVR R1, R4` | 6 | 121 |
| `ADDI #$0200, R4` | 8 | 129 |
| `SDBD; MVII #$0802, R0` | 14 | 143 |
| `MVO@ R0, R4` (card word) | 9 | 152 |
| `SDBD; MVII #tpre, R4` | 14 | 166 |
| `ADDR R1, R4` | 6 | 172 |
| `MVI@ R4, R2` (first delay count N) | 8 | 180 |
| delay | 15N - 2 | 178 + 15N |
| `MVO R0, $0020`, write access at offset 6 | | **stamp 184 + 15N** |

The path is the same for every limb, and no instruction on it branches on the limb. No bus grant can fall
before a stamp: a grant occurs only in a frame whose strobe was accepted, and then the first one is at
frame cycle 3,791, after the only accepted stamp.

| Limb | N | Stamp, cycles from ISR entry | Stamp frame cycle, nominal (entry 29) | Range (entry 21 to 30) | At the 2,000 close |
|---|---|---|---|---|---|
| 0 | 54 | **994** | 1,023 | 1,015 to 1,024 | accepted |
| 1 | 154 | **2,494** | 2,523 | 2,515 to 2,524 | blocked |
| 2 | 208 | **3,304** | 3,333 | 3,325 to 3,334 | blocked |
| 3 | 321 | **4,999** | 5,028 | 5,020 to 5,029 | blocked |
| 4 | 654 | **9,994** | 10,023 | 10,015 to 10,024 | blocked |

## (e) The second delay and the re-arm

On the path with no counter wrap, `EIS` starts `292 + 15(N + M)` cycles after ISR entry, where `M` is the
second delay count: 215 + 15N + 15M to the end of the second delay, then `MVI`, `INCR`, `CMPI`, `BNZE`
taken, `MVO`, `MVI`, `INCR`, `MVO`, `DECR R6` = 77 cycles.

| Limb | M | `EIS` start, cycles from ISR entry |
|---|---|---|
| 0 | 624 | 10,462 plus the bus grants, about 11,490 |
| 1 | 593 | 11,497 |
| 2 | 539 | 11,497 |
| 3 | 426 | 11,497 |
| 4 | 93 | 11,497 |

Limb 0 is the displayed limb on this profile: nine bus grant windows (first at frame cycle 3,791, then
every 912, each held 114) fall before its re-arm and add about 1,030 cycles. That figure is approximate, as
it depends on where each grant meets an instruction. A frame that advances the limb takes up to 42 cycles
longer; that path is after the strobe, so no stamp moves. Every `EIS` lands after the interrupt level has
dropped (frame cycle 3,791) and before the next frame (14,934), with room left for all 13 grant windows.

**Initialization.** `init` is reached at cycle 47; `CLRR` and four `MVO` end at 97; two `MVII` at 113; the
clear loop (240 iterations of 24 cycles, less 2) at 5,871; `MVII #500` at 5,879; the wait (7,498) at 13,377.
The first `EIS` therefore starts at cycle 13,377 of frame 0, after the frame-0 level and before frame 1.

## (f) Frozen expectations

**`strobe-limbs`**, frames 1 to 80:

- frame `f` is displayed exactly when `((f - 1) div 8) mod 5 = 0`: frames 1 to 8 and 41 to 48 are
  `displayed`, every other frame from 1 to 80 is blank; frame 0 is blank;
- a displayed frame has the card pixel, colour 2, at card plane (0,0) of the card in column = limb index
  (published plane `x = 8 * limb`, `y = 0`); on this profile the displayed limb is 0, so plane (0,0) reads
  **2** and plane (1,0) reads **0**;
- a blank frame after the first interrupt is the border colour everywhere, so plane (0,0) reads **1**.

**`pad-echo`**, profile as above:

- every frame from 1 on is displayed; frame 0 is not;
- plane (0,0) reads **2**;
- card row 1 is published plane rows 16 to 31. Plane (`8c`, 16) reads **2** when bit `c` of the port byte is
  set and **0** when it is clear;
- the idle port reads `$FF`: columns 0 to 7 are all 2. With `KEY_1` the port reads `$7E`: columns 1 to 6 are
  2, columns 0 and 7 are 0.

## (g) Evidence boundary

These are predictions about these authored guests on the fixed profile: which swept strobes the core
accepts, and what the echo guest shows. They measure no console, choose no window length and classify no
title. C1 and C83 stay open.
