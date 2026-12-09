# Hand derivation of the program `ivs-diag-gram-1`

Plan 60-01 of Phase 60 ("Freeze the Display-Off Graphics-RAM Witness"). This file is the oracle of
the display-off Graphics-RAM witness. It is committed **before the first run** of the guest: the two
expected values below and the layer order are hand-derived from the card rules and the modeled frame
timeline, never read back from the core, a listing or a test result. The later scratch observation is
appended as section (f) and changes no value of sections (a) to (e).

Scope rules carried from `60-CONTEXT.md` and the plan:

- D60-01 project-authored only. The guest contains no commercial ROM, EXEC/GROM image, capture,
  digest, path, frame or title-derived expectation. It is built with the in-tree `ivs_asm` and
  `ivs_pack` (MIT); no new dependency.
- D60-04 expectations frozen first. The expected GRAM backing word, the blocked-write counter, the
  displayed flag and one foreground and one background pixel are written down here before any run.
- D60-05 reproduce or falsify. The guest, its delay and its addresses are fixed by this derivation;
  they are never tuned to force a failure.
- D60-09 rights boundary. The owner-local commercial run is a lead with `evidence: none`, never a
  fixture, oracle, golden or claim.
- D60-10 no scope creep. This plan freezes the witness and localizes the drop; it fixes nothing,
  widens no window and changes no policy.

## (a) The guest and the card rules

The guest is an original CP1610 cartridge program, entered through the project boot stub **contract
1** (`fixtures/FX-boot-stub/boot-stub.listing.txt`: reset at `$1000`, `J $5000`, interrupts disabled by
`DIS`, stack pointer `R6 = $0340`, wall window `$1000-$101F`). It is entered at `$5000` with every
register zero (the reset zero-fills the register file) and runs with the zero graphics ROM and profile
`intv-2609-ntsc-family-p1`.

1. **Mode.** A write of `R0` (zero) to `$0021` selects Foreground/Background mode. The value is
   ignored; a *write* selects Foreground/Background and a read would select Color Stack.
2. **The card.** In frame 0, with no `$0020` strobe (the display latch is clear), the guest delays
   past the modeled graphics-memory window and writes one GRAM card: card 26, row 0. Card 26 starts at
   `$3800 + 26 * 8 = $3800 + $00D0 = $38D0`. The row-0 byte is `$0080`: bit 7 is the leftmost pixel
   and a set bit is a foreground pixel, so pixels `(0,0)` of the card are foreground and `(1,0)` to
   `(7,0)` are background; rows 1 to 7 are never written and stay zero (background).
3. **The reference.** In frame 1 the guest strobes the display by writing `$0020` inside the register
   window, then writes BACKTAB word 0 at `$0200` = `$08D1`. `$08D1` is `0000 1000 1101 0001`: bit 11
   selects GRAM, bits 8..3 hold card 26 (`$1A`), bits 2..0 hold foreground color 1, and bits 13..12
   are background color 0. BACKTAB word 0 covers card cell row 0, column 0, plane `x = 0..7`,
   `y = 0..7`, so with the card present the published plane shows foreground color 1 at `(0,0)` and
   background color 0 at `(1,0)`.
4. **Liveness.** After frame 1 ends the guest writes the marker `$03C5` to `$02F0`, then `HLT` with a
   `TSTR R0` follower so the halt is stable (the HLT latch is evaluated after the following
   interruptible instruction).

The twin `diag-gram-1-twin` performs the same card write **with the display enabled before the
out-of-window write**: it strobes `$0020` immediately after the `$0021` write and before the first
delay, and repeats the frame-1 `$0020` strobe (the frame that carries the BACKTAB reference must itself
be displayed; one strobe displays one frame). The twin is the display-on control: under the intended
policy the out-of-window card write is still dropped, so the twin keeps card 26 absent and both probe
pixels background, before and after the Phase 61 fix.

## (b) Timing (project cycle model, from the GI CP-1600 manual tables)

Frame length is 59,736 master ticks (14,934 CPU cycles of 4 ticks). Frame 0 spans ticks `[0, 59,736)`
and frame 1 spans `[59,736, 119,472)`. Per frame the timeline opens the register gate and the
graphics-memory gate at the frame start, closes the register gate at tick 8,000 (cycle 2,000), closes
the graphics-memory gate at tick 15,120 (cycle 3,780) and takes the row-0 latch at tick 15,392
(cycle 3,848). A store's stamp is its unit start plus its access offset in cycles times 4 ticks; an
access at or after a close tick is blocked (step first, then act).

Base cycles used (the modeled counts; `MVO` direct writes at access offset 6 cycles):

| Step | Cycles |
|---|---|
| Reset entry | 5 |
| Boot stub `B`, `DIS`, `MVII`, `J` | 9 + 4 + 8 + 12 = 33 |
| `MVO R0, $0021` / `$0020` / `$38D0` / `$0200` / `$02F0` (direct write) | 11 each |
| `MVII #imm, R` | 8 |
| `SDBD` then `MVII #imm, R` | 4 + 10 = 14 |
| `DECR R` | 6 |
| `BNZE` taken / not taken | 9 / 7 |
| `B` taken | 9 |
| `HLT` / `TSTR R0` | 4 / 6 |

A counted delay `MVII #N, R1; loop: DECR R1; BNZE loop` takes `8 + 6N + 9(N-1) + 7 = 15N + 6`
cycles. The guest reaches `init` after the boot stub (38 cycles) and `B init` (9), at cycle 47.

**Positive (`diag-gram-1`), cycle and tick stamps:**

| Step | Unit start | Stamp (cycles) | Stamp (ticks) |
|---|---|---|---|
| `MVO R0, $0021` | 47 | 53 | 212 |
| delay N=300 (`4,506` cycles) ends | 66 | — | — |
| `MVII #$0080, R0` ends | 4,572 | — | — |
| `MVO R0, $38D0` (frame 0, display off) | 4,580 | **4,586** | **18,344** |
| delay N=721 (`10,821`) ends | 4,599 | — | — |
| `MVO R0, $0020` (frame 1 register window) | 15,420 | **15,426** | **61,704** |
| `SDBD; MVII #$08D1, R0` ends | 15,431 | — | — |
| `MVO R0, $0200` (BACKTAB word 0) | 15,445 | **15,451** | **61,804** |
| delay N=963 (`14,451`) ends | 15,464 | — | — |
| `MVII #$03C5, R0` ends | 29,915 | — | — |
| `MVO R0, $02F0` (marker) | 29,923 | **29,929** | **119,716** |
| `HLT`, `TSTR R0`, then stop | 29,934 | — | — |

The out-of-window store at tick 18,344 is inside frame 0 and past the graphics-memory close at tick
15,120 (the stamp is strictly greater), so under the shipped policy it is blocked and dropped. The
display strobe at tick 61,704 is inside frame 1's register window `[59,736, 67,736)`. The BACKTAB
store at tick 61,804 lands before frame 1's row-0 latch at tick 75,128. The marker at tick 119,716
lands after frame 1 ends at tick 119,472.

**Twin (`diag-gram-1-twin`):** the extra `$0020` after `$0021` ends at cycle 69 (stamp cycle 64 =
tick 256, register gate open) and shifts the rest by 11 cycles: the out-of-window card store at cycle
4,597 = tick 18,388 (still blocked), the frame-1 strobe at cycle 15,437 = tick 61,748 (in window), the
BACKTAB store at tick 61,848, and the marker at tick 119,760 (after frame 1). Frame 0 of the twin is
displayed (latch set); frame 0 of the positive is not.

## (c) Frozen expectations (hand-derived before the first run)

Positive, expected correct behaviour (the post-fix target):

- frame 0 displayed == no; frame 1 displayed == yes
- pixel (0,0) == 1 (foreground, bit 7 of card-26 row 0)
- pixel (1,0) == 0 (background)
- mem 38D0 == 0080 at run-to 60736 ticks (frame 1 open window, both gates open)
- mem 38D0 == FFFF at run-to 75000 ticks (frame 1 after the graphics-memory close; the
  gate-sensitivity limb)
- blocked-write counter == 1 (the single out-of-window GRAM store at `$38D0` is the only blocked
  write; the `$0021` write and the in-window `$0020` strobe are not blocked, and BACKTAB stores are
  not gated; the counter is read by 60-03's in-process `stic.disc.gram-store` through
  `ivs_machine_stic_state`, not by the runner)
- halted == yes; mem 02F0 == 03C5 (liveness)

Twin, expected behaviour before and after the fix (the display-on control must not change):

- frame 0 displayed == yes; frame 1 displayed == yes
- mem 38D0 == 0000 at run-to 60736 ticks (the out-of-window write stays dropped)
- mem 38D0 == FFFF at run-to 75000 ticks
- blocked-write counter == 1; halted == yes; mem 02F0 == 03C5
- pixel (0,0) == 0 and pixel (1,0) == 0 (card absent, background shows)

## (d) Layer order of the first disagreement (D60-07)

The phase must name the first disagreeing layer in this fixed order, not the loudest symptom:

1. **Gate state.** At the positive store's stamp (tick 18,344) the graphics-memory gate is closed
   (frame 0, past tick 15,120) while the display latch is clear. This is the condition, not a
   measured value.
2. **Blocked-write counter.** Deferred to 60-03: the runner report does not expose
   `blocked_writes`. 60-03's in-process `stic.disc.gram-store` reads it through
   `ivs_machine_stic_state`.
3. **GRAM word.** `assert mem 38D0` at run-to 60736 ticks reads the backing through the gate-sensitive
   `ivs_machine_peek`; a kept write reads `0080`, a dropped write reads `0000`.
4. **Row latch.** Frame 1's row-0 latch is taken at tick 75,128; an absent card leaves the latch
   without card 26's set pixel.
5. **Rendered pixel.** Frame 1 pixel (0,0) is foreground 1 with the card and background 0 without it.

**The two limbs of D60-08.**

- Shipped policy (`stic.access_gating_when_off = grom-read-while-blank`): the counter and the store
  both drop. The counter is incremented from the machine-bus gate decision and the store is dropped
  by the separate memory-system gate, and both are closed at the same instant.
- The `open-while-blank` alternate (`access_gating_when_off = 0`, a policy the profile generator
  refuses): the counter/effects limb reports open (no blocked count) while the store still drops,
  because the store path checks only `m->gate_open[r->gate]`. Recording both limbs names the mechanism,
  not only the symptom.

## (e) Evidence boundary (D60-09)

The owner-local headless run of a commercial title is a **lead with `evidence: none`**: gameplay
BACKTAB references GRAM cards 26 to 39, GRAM holds only card 4, and a diagnostic build that allows
graphics-memory writes with the display latch clear fills GRAM and renders the ladders. The
root-cause trace counts 2,449 of 6,173 GRAM writes outside the modeled window in frames 2 to 8, with
the display latch clear, and frame-9 `$0020` strobes outside the register window. These are counts
and flags only: no bytes, digests, captures, paths or title-derived expectations enter this record,
the repository, CI or a release. VIS-02 and VIS-03 remain deferred under their existing gates.
Nothing here is a claim about a console; the window lengths and the gating policy stay
`unknown-default-chosen` (C94), and D10 measurement is the resolver.
