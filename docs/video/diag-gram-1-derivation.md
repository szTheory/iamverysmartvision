# Hand derivation of the program `ivs-diag-gram-1`

Plan 60-01 of Phase 60 ("Freeze the Display-Off Graphics-RAM Witness"). This file is the oracle of
the display-off Graphics-RAM witness. It is committed **before the first run** of the guest: the two
expected values below and the layer order are hand-derived from the card rules and the modeled frame
timeline, never read back from the core, a listing or a test result. The later scratch observation is
appended as section (f) and changes no value of sections (a) to (e). Section (g) is the Phase 61
re-derivation from the selected `open-while-blank` policy: it supersedes the pre-fix description in
(a) to (f) without changing the frozen assert positions.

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
register zero (the reset zero-fills the register file) and executes with the zero graphics ROM and profile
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

Base cycles used (the modeled counts; `MVO` direct writes at access offset 6 cycles, `MVO@` indirect
writes at access offset 4 cycles):

| Step | Cycles |
|---|---|
| Reset entry | 5 |
| Boot stub `B`, `DIS`, `MVII`, `J` | 9 + 4 + 8 + 12 = 33 |
| `MVO R0, $0021` / `$0020` / `$0200` / `$02F0` (direct write) | 11 each |
| `MVII #imm, R` | 8 |
| `SDBD` then `MVII #imm, R` | 4 + 10 = 14 |
| `MVO@ R0, R2` (indirect write) | 9 |
| `DECR R` | 6 |
| `BNZE` taken / not taken | 9 / 7 |
| `B` taken | 9 |
| `HLT` / `TSTR R0` | 4 / 6 |

The GRAM address `$38D0` is above the 10-bit direct-address field the direct rows carry, so the guest
loads it with `SDBD; MVII #$38D0, R2` and stores with `MVO@ R0, R2` (stamp at unit start plus 4
cycles), not with a direct `MVO`. A counted delay `MVII #N, R1; loop: DECR R1; BNZE loop` takes
`8 + 6N + 9(N-1) + 7 = 15N + 6` cycles. The guest reaches `init` after the boot stub (38 cycles) and
`B init` (9), at cycle 47.

This section was corrected once, **before the first run and before any listing was committed**: the
first commit had assumed a direct `MVO` to `$38D0`, which `ivs_asm` refuses because the direct
address word is a 10-bit decle; the indirect form is now named above. No run, listing or test result
informed the correction; the frozen expectation values of section (c) did not change.

**Positive (`diag-gram-1`), cycle and tick stamps:**

| Step | Unit start | Stamp (cycles) | Stamp (ticks) |
|---|---|---|---|
| `MVO R0, $0021` | 47 | 53 | 212 |
| delay N=300 (`4,506` cycles) ends | 66 | — | — |
| `SDBD; MVII #$38D0, R2` ends | 4,572 | — | — |
| `MVII #$0080, R0` ends | 4,586 | — | — |
| `MVO@ R0, R2` (frame 0, display off) | 4,594 | **4,598** | **18,392** |
| delay N=721 (`10,821`) ends | 4,603 | — | — |
| `MVO R0, $0020` (frame 1 register window) | 15,432 | **15,438** | **61,752** |
| `SDBD; MVII #$08D1, R0` ends | 15,443 | — | — |
| `MVO R0, $0200` (BACKTAB word 0) | 15,457 | **15,463** | **61,852** |
| delay N=963 (`14,451`) ends | 15,468 | — | — |
| `MVII #$03C5, R0` ends | 29,927 | — | — |
| `MVO R0, $02F0` (marker) | 29,935 | **29,941** | **119,764** |
| `HLT`, `TSTR R0`, then stop | 29,946 | — | — |

The out-of-window store at tick 18,392 is inside frame 0 and past the graphics-memory close at tick
15,120 (the stamp is strictly greater), so under the shipped policy it is blocked and dropped. The
display strobe at tick 61,752 is inside frame 1's register window `[59,736, 67,736)`. The BACKTAB
store at tick 61,852 lands before frame 1's row-0 latch at tick 75,128. The marker at tick 119,764
lands after frame 1 ends at tick 119,472.

**Twin (`diag-gram-1-twin`):** the extra `$0020` after `$0021` ends at cycle 69 (stamp cycle 64 =
tick 256, register gate open) and shifts the rest by 11 cycles: the out-of-window card store at cycle
4,609 = tick 18,436 (still blocked), the frame-1 strobe at cycle 15,449 = tick 61,796 (in window), the
BACKTAB store at tick 61,896, and the marker at tick 119,808 (after frame 1). Frame 0 of the twin is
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

1. **Gate state.** At the positive store's stamp (tick 18,392) the graphics-memory gate is closed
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

## (f) Scratch observation on the old core (appended after the first run)

The two assembled images (`build/dev/images/diag-gram-1.ivsc`, `diag-gram-1-twin.ivsc`) were run once
each through the in-tree dev runner with a throwaway, uncommitted scenario: boot stub contract 1, the
zero graphics ROM, the cartridge, `capture video 0 10`, and run-to stops at 60,736 and 75,000 ticks
followed by a run-to with `stop halted`. The observation is recorded here; it changed no guest, no
delay and no address (D60-05), and no scenario or golden is committed.

**Determination: Exit A (the drop is reproduced).** The positive case fails the frozen expectation
`mem 38D0 == 0080` at 60,736 ticks with `got 0000`: the display-off out-of-window card write is
dropped. The first runner-observable disagreeing layer is the GRAM word; the layer order observed is:

1. **Gate state.** The store's computed stamp is tick 18,392, past the frame-0 graphics-memory close
   at 15,120, with the display latch clear. This is the cause; it is not a runner value.
2. **Blocked-write counter.** Not exposed by the runner. Deferred to 60-03's in-process
   `stic.disc.gram-store`, which reads `blocked_writes` through `ivs_machine_stic_state`; the frozen
   expectation is 1 (the only out-of-window store).
3. **GRAM word.** `mem 38D0` at 60,736 ticks reads `0000` on the old core (expected `0080`). This is the
   first measured disagreement. At 75,000 ticks it reads `FFFF` as expected (the closed-gate undriven
   fill), so the gate-sensitivity limb is confirmed.
4. **Row latch.** Frame 1's row-0 latch is taken at tick 75,128 with card 26 absent.
5. **Rendered pixel.** Frame 1 pixel (0,0) reads 0 (background) and (1,0) reads 0, not the expected 1
   and 0. Frame 0 is not displayed; frame 1 is displayed. The marker `mem 02F0 == 03C5` and
   `halted == yes` are observed, so the guest is live and reaches its end.

The twin (display on before the out-of-window write) shows the same drop on the old core, which is its
frozen expectation: `mem 38D0` is `0000` at 60,736 and `FFFF` at 75,000, both probe pixels are 0, frame 0
and frame 1 are displayed, the marker is `03C5` and the CPU halts. The display-off condition is therefore
not yet a discriminator on the old core — both limbs drop — which is exactly the split-gate defect the
later phases address. Because the twin's frame 0 is displayed, its frame-0 row fetches also take the
STIC bus windows, so the twin's halt lands later (131,196 ticks) than the positive's (125,436 ticks);
the observation bound was widened for that read only, and no guest value changed.

No tuning was performed. Exit B (a bounded no-reproduction) was not taken: the positive guest does not
pass on the old core.

## (g) Phase 61 re-derivation from the selected policy

Sections (a) to (f) are the pre-fix record: they document the old-core drop (Exit A) and the narrow
`grom-read-while-blank` policy that was shipped when they were written. Section (g) is the Phase 61
re-derivation (GRAM-05, D61-05). It is derived from the selected policy and the frame timeline, not
copied from a run. The frozen assert positions of section (c) do not change; section (g) explains
why they now all hold.

**Selected policy (D61-02; D-88 subsumed).** The profile `intv-2609-ntsc-family-p1` selects
`stic.access_gating_when_off = open-while-blank` (the generator's selector 3). Under it the display
latch owns the graphics gate: with the latch clear the graphics-memory gate stays open for the whole
frame, so the CPU retains graphics-memory access (GROM reads, GRAM reads and GRAM writes) for a
blank frame; with the display enabled the existing windows apply unchanged. The register gate keeps
the timeline: it still closes at REG_CLOSE regardless of the display latch. The strict
`grom-read-while-blank` selector (2) remains the test alternate; it closes the graphics gate at
GMEM_CLOSE and serves a blank GROM read by the narrow D-88 branch, which is exactly the rule the
shipped policy subsumes. Selector 0 (both gates open while blank) stays test-only.

**Positive (`diag-gram-1-pass`).** Frame 0's display latch is clear, so the graphics-memory gate
stays open for all of frame 0, and the store to `$38D0` stamped at tick **18,392** (unit start
4,594 plus the 4-cycle `MVO@` access offset, times 4 ticks) is served; the backing reads `$0080`.
At 60,736 ticks frame 1 is only 1,000 ticks old and still blank, and **both** gates are open: frame 1
starts at 59,736, the register gate closes at REG_CLOSE 67,736 and the graphics gate at GMEM_CLOSE
74,856. The backing therefore reads `$0080` at 60,736, as asserted. The frame-1 strobe at tick
61,752 arms the display, so by 75,000 the graphics gate has closed and the backing reads the
undriven fill `$FFFF`. The blocked-write counter is **0**: the single out-of-window store was served,
and the `$0021` write, the in-window `$0020` strobe and the BACKTAB stores are not gated.

**Twin (`diag-gram-1-twin-drop`, the still-gated control).** The twin arms the display in frame 0
(the extra `$0020` at tick 256), so the display latch is set when the same out-of-window store is
stamped at tick 18,436; the store is blocked and counted. The backing reads `$0000` at 60,736 and
`$FFFF` at 75,000, both probe pixels are background, and the counter is **1**. This is the proof
that the fix did not widen the display-on window: the policy changes only what a blank frame
permits, and the twin's frame is not blank.

**D-88 subsumption.** Because a blank frame now keeps the whole graphics gate open, a blank GROM
read is served by the open gate rather than by D-88's special case. D-88's narrow GROM-only rule is
therefore subsumed for the shipped profile; the strict selector 2 keeps that rule as the test
alternate, and the re-derived cases `stic.window.gmem-edges`, `stic.blocked.gram-write`,
`stic.disc.gram-store` and `stic.boot.grom-read-while-blank` exercise both limbs.

**Content-agnostic.** The second card witness is derived from the card formula, not from content:
card 31 row 5 is `$3800 + 31 * 8 + 5 = $38FD`, behaves as GRAM backing index 253, and stores
`$002A`. No commercial title, byte, digest, capture or path enters this derivation.

**Repairs to the pre-fix record (WR-03, WR-04, IN-01).**

- **Store stamp (WR-04).** The store stamp is tick 18,392 in every section; section (d)'s "18,344"
  is corrected here and in place. The small gaps in the section (b) table are the documented
  bus-grant drift; the asserted gate boundaries are thousands of ticks away, so the frozen assert
  positions are unaffected.
- **Measurement seam (WR-03).** The in-process `stic.disc.gram-store` measures the raw
  `im->mem.gram[]` backing and `im->stic.blocked_writes` directly; the runner's `assert mem` reads
  the gate-sensitive `ivs_machine_peek` path. Both observe the same effective gate, but they are
  different seams and the derivation should not describe the in-process counter as going through
  `ivs_machine_stic_state`.
- **IN-01 withdrawn.** The original section (c) parenthetical that both gates are open at 60,736 is
  correct. The Phase 60 verification's claim that only the graphics-memory gate is open there is
  mistaken: 60,736 is only 1,000 ticks into frame 1, before REG_CLOSE at 67,736, so the register
  gate is still open too. This withdrawal annotates the record; the frozen value `$0080` is not
  edited.

**Owner-local lead unchanged (D60-09).** The owner-local observation remains a lead with
`evidence: none`: counts and flags only, no title, byte, digest, capture or path, and no claim about
a console. The window lengths and the gating policy remain `unknown-default-chosen` (C94) until the
D10 physical probe.
