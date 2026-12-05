# Phase 47 authored geometry oracle

**Status:** frozen before measurement. This record applies to the existing FGBG baseline and the bounded paired witness below. Expected pixels come from the project-authored card words and pattern bytes, the recorded profile and the pre-existing F-D1 card rules; they are not read from renderer output. The profile/rule lineage remains provisional as stated by the source records.

## Reported symptom and scope

The owner reported that BurgerTime gameplay sprites appeared while much of the platform and ladder geometry was missing, making ladder position difficult to read. This is a report directing the investigation, not a raw-frame reproduction. The title, exact media revisions and failing operation remain unverified. No commercial image, borrowed emulator code or third-party graphics are part of this witness. Results below qualify only the exercised project-authored scene.

## Starting evidence and uncovered source

- `data/scenarios/diag-stic-fgbg-pass.ivss`, its matching `data/golden/diag-stic-fgbg-pass.expect`, `data/video/frames/F-D1.frame`, and `docs/video/diag-stic-1-derivation.md` provide the pre-existing FGBG expectation. The baseline checks its guest words, one displayed frame, exact pixels, hand-derived frame hash and delivered-frame count.
- `data/scenarios/diag-stic-cstack-pass.ivss` preserves the existing Color Stack contrast. `tests/stic/stic_fetch.c` covers scheduled row latching and post-fetch writes; `tests/video/video_card.c` covers card decoding. Neither existing static FGBG nor moving-object witness selects nonzero GROM: both name `zero-grom`, and the card renderer describes the CI GROM as zero-filled (`core/src/stic/stic_cards.c`).
- The uncovered source hypothesis is therefore a live graphics-ROM card lookup and its composition alongside project-authored GRAM, not a claim that the core already fails. The paired witness gives GROM card 1 a hand-authored asymmetric pattern and places a solid GRAM card 2 beside it.

## Boundaries and predicted divergence

The observation order is guest write/progress and mode/display state → row fetch and card source → composition → native frame slot → callback submission. Host presentation is a separate observation.

| Boundary | Prediction if it is the first mismatch |
|---|---|
| Guest write or timing | At the early checkpoint the frame marker or either BACKTAB word differs; a correct final word alone does not prove when row 4 saw it. A late store can leave an earlier frame wrong and a later one correct. |
| Display/mode | The frame display flag is false or the word is decoded outside FGBG. The ISR's display and mode stores are recorded separately from the card expectation. |
| Row latch/card source | Guest words are correct, but frame 1's row-4 pixels disagree with the word and selected source. The scheduled row-4 fetch is cycle `3,848 + 4 × 912 = 7,496` in a frame, or tick 29,984. Frame 1's corresponding fetch is at tick 89,720; a later memory read is not evidence of the latched word. |
| Composition | The source bytes and row word predict the frozen pixels, but native pixels differ; the sprite reference pixel separates object composition from the two background cells. |
| Native slot | Guest state and target pixels disagree only at delivered slot/display/count. Slot 1 ends at tick 119,472; slot 3 ends at tick 238,944 on the selected profile. |
| Callback submission | Native index pixels pass but the exact callback XRGB values at the same target coordinates do not. This is a later boundary and does not say what a frontend displayed. |

The core's row-fetch event copies the 20 BACKTAB words into the row latch, and the frame path renders from those latches. The existing fetch tests are the first internal drill-down if the end-to-end witness fails. A correct native slot followed by callback mismatch points to the adapter conversion/submission seam; matching callback values still leaves host presentation unobserved.

## Paired witness: inputs and independent expected pixels

The source is a scratch-derived copy of `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm`, with its authored object patterns retained. After `backtab_loop`, store `020B` at BACKTAB `0254` (row 4, column 4) and `0A14` at `0255` (row 4, column 5). The fixture copies 16 GRAM bytes; change its count to 24 and append eight `$00FF` rows, making card 2 solid while cards 0 and 1 continue to supply the two object shapes. The separate generated GROM image is 2,048 zero bytes except card 1 at byte offset 8: `80 42 24 18 20 02 81 00`.

The existing profile is `intv-2609-ntsc-family-p1`: one frame is 59,736 master ticks; the published plane is 159 × 96 indices; card cell `(r,c)` starts at `(8c,8r)`; pattern bit 7 is the leftmost pixel. Under the FGBG rule, `020B` selects GROM card 1, foreground 3, background 1. `0A14` selects GRAM card 2, foreground 4, background 1. Thus the following are hand-derived before the run:

| Frame-relative sample | Pattern source | Expected index | Derivation |
|---|---|---:|---|
| `(32,32)` | GROM card 1, row 0 `80` | 3 | leftmost set bit |
| `(39,32)` | GROM card 1, row 0 `80` | 1 | rightmost clear bit |
| `(34,36)` | GROM card 1, row 4 `20` | 3 | bit 5 set at local x=2 |
| `(37,36)` | GROM card 1, row 4 `20` | 1 | asymmetric local x=5 is clear |
| `(38,37)` | GROM card 1, row 5 `02` | 3 | bit 1 set at local x=6 |
| `(33,37)` | GROM card 1, row 5 `02` | 1 | asymmetric local x=1 is clear |
| `(40,32)` | GRAM card 2, row 0 `FF` | 4 | every pattern bit set |
| `(47,39)` | GRAM card 2, row 7 `FF` | 4 | every pattern bit set |

Assert these eight pixels in both frames 1 and 3. This spans three GROM pattern rows and two GRAM rows, distinguishes set from clear bits in asymmetric rows, and distinguishes the adjacent ROM and RAM card sources. The original object remains on row 6; its known neutral-input reference sample `(58,40)` is index 5 in both frames.

The initial guest scene starts through the project `boot-stub-2` contract with neutral input. The moving-object fixture initializes the marker and object positions, fills BACKTAB with zero, writes the two new words, then waits for frame service. The fixed stores add 19 cycles for `MVII #020B` plus `MVO`, and 25 cycles for the SDBD-prefixed `MVII #0A14` plus `MVO`. Extending the copy loop adds eight iterations at a conservative 32 cycles each (`MVI@` 8 + `MVO@` 9 + `DECR` 6 + taken `BNZE` at most 9). The total added initialization bound is 300 guest cycles, or 1,200 master ticks. The complete authored initialization is bounded below 8,000 cycles from the listed instruction counts and branch maxima; this is well before frame 1's row-4 fetch at cycle 22,430. The scenario does not rely on frame 0 row 4.

## Identical judge, controls and execution bounds

One IVSS file is used unchanged by all three runs. It captures slots 1–4 (a four-frame capture, at most 61,184 bytes under the runner's slot bound), checks marker 2 at 150,000 ticks and marker 4 at 260,000 ticks, checks the two BACKTAB words at the early checkpoint, checks displayed slots 1 and 3, and requires four delivered slots by the terminal checkpoint. It checks the unchanged sprite reference and all 16 target pixels above. The runner receives `--max-ticks 260000` and `--wall-timeout-ms 10000`; the scenario also declares the 10,000 ms wall cap. The standalone process wrapper has a separate 30 second watchdog. No raw frame, screenshot, or generated binary is retained in the repository.

1. **Positive:** run the generated project-authored cartridge with the specified nonzero GROM pattern. Expected result: all guest, display, delivery, sprite, GROM and GRAM assertions pass.
2. **Geometry omission:** zero only the eight bytes at GROM card 1's offset. The same guest and IVSS remain unchanged. Expected result: only the named GROM foreground assertions fail with background index 1; GROM clear-bit, GRAM, marker, display/count and sprite assertions stay live and pass.
3. **Progress liveness:** replace only `INCR R0` in the fixture's `V_FRAME` update with same-width `TSTR R0`. Keep the same IVSS, cart content otherwise identical, GROM and input. Expected result: the early marker-2 assertion rejects the run while delivered frame 1 and the sprite reference remain present and correct; the marker remains 0.

Tool errors, missing or truncated reports, timeouts, missing frame capture, and unclassified outcomes are invalid evidence, not a measured divergence. A valid `guest-fail` against a frozen pixel or guest predicate is a measured divergence and must be reported by its exact assertion.

## Downstream interpretation

If the positive witness fails, first use the guest state and target pixels to select the earliest seam; use existing STIC/video tests only where they can resolve that seam. If native pixels pass, inspect callback pixels with the same authored content and target positions. Do not repair behavior in this phase. If all authored checks pass, report a bounded no-reproduction outcome and state what permitted raw observation would reopen the title investigation. BurgerTime compatibility remains unverified. Do not infer a separate transition-flicker basis from this steady scene.

The initial baseline oracle is the commit that adds this file before its baseline run; its hash and ancestry will be recorded with the results. Any derivation correction is appended with a new freeze before the affected measurement; the initial oracle is never rewritten to match observed output.

## Appended pre-run contingency for the paired omission control

This addition is frozen after the baseline and before any paired-scene run. The initial oracle freeze is commit `e04ff1172b83b77324314ef1d6d25a5a51d20acf`; this appendix preserves its expectations.

If the positive scene already fails one or more frozen GROM foreground samples while the dedicated GRAM samples pass, the omitted-feature control will zero only the eight generated GRAM card-2 bytes at offsets 16–23. It will leave the GROM source, first 16 GRAM object bytes, guest image and shared IVSS judge unchanged. The predicted additional control failures are exactly the GRAM foreground samples `(40,32)` and `(47,39)` in frames 1 and 3, expected index 4 but now background index 1. The guest markers, display flags, delivered-frame count and sprite reference remain live. Existing GROM mismatches in that run are recorded separately from the new GRAM omission effect. This contingency makes the control remove an observed feature without tuning the positive expectation.
