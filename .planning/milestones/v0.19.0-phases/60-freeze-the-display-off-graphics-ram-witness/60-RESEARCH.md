# Phase 60 Research — Display-Off Graphics-RAM Witness

**Phase:** 60
**Date:** 2026-12-09
**Tier:** project synthesis from four advisory reports plus a local
reproduction. The owner-local commercial run is a lead, not evidence. The
modeled window lengths and the gating policy remain `unknown-default-chosen`
(C1, C2, C94); D10 measurement is the resolver.

## Mechanism (what the code does)

- `FRAME_START` opens both gates at frame-relative tick 0
  (`core/src/stic/stic_events.c:54-66`).
- `REG_CLOSE` closes the register gate at tick 8,000; `GMEM_CLOSE` closes the
  graphics-memory gate at tick 15,120, unconditionally, every frame
  (`core/src/stic/stic_events.c:67-73`; generated schedule in
  `build/release/core/gen/ivs_stic_params.inc:20-22`).
- The gate decision is split. `ivs_machine_bus` computes a local `open` for the
  blocked counter and effects (`core/src/machine/machine_bus.c:84-107`), while
  the actual store is gated separately by `m->gate_open[r->gate]` in
  `core/src/memmap/memsys.c:282-301`.
- The `stic.access_gating_when_off = 0` alternate ("windows open while the
  display is off") only affects the counter/effects; the store still drops.
  The shipped profile selects `grom-read-while-blank` (2), and the generator
  refuses any other value (`cmake/IvsSticTable.cmake:375-382`;
  `data/profiles/intv-2609-ntsc-family-p1.json:1414-1423`).
- The renderer reads GRAM through the pure backing accessor
  `ivs_memsys_stic_gfx_byte_internal` (`core/src/memmap/memsys.c:479-484`), so a
  dropped store is invisible to the renderer; the card renders as its
  background only.
- `ivs_machine_peek` is gate-sensitive: it reads the backing word when the gate
  is open and the undriven fill when it is closed. This makes `assert mem` a
  two-limb observation.

## Witness design (input to the planner)

The exact program is the executor's to write; this is the frozen design intent.

- Boot through the project boot stub contract 1 (`FX-boot-stub`, `J $5000`,
  interrupts off), like `fixtures/FX-diag-stic-1`.
- Force Foreground/Background mode with a write to `$0021` (a write selects
  FGBG; a read selects Color Stack) during initialization.
- **Positive write:** in frame 0, with no strobe (display latch clear), delay
  past the modeled graphics-memory window (3,780 CPU cycles; the generated
  `gmem_window_ticks` is 15,120 master ticks), then write one GRAM card. The
  recommended card is 26 at `$38D0` (card 26 × 8 = 208; `$3800 + 208`), row 0
  byte `$0080` (bit 7 set = leftmost pixel foreground), rows 1–7 zero.
- **Display and reference:** wait to frame 1, strobe `$0020` inside the
  register window, and write BACKTAB word 0 at `$0200` = `$08D1`
  (bit 11 set = GRAM, card 26, foreground 1, background 0). The row-0 fetch is
  later in the frame, so the word is seen.
- **End marker:** after frame 1 ends (tick 119,472), write `$02F0 = $03C5`,
  then `HLT` with a `TSTR R0` follower so the halt is stable.
- **Twin control:** the same program with the display enabled before the
  out-of-window write. The write must remain dropped; the counter must move.

### Hand-derived expectations (freeze before the first run)

- Frame 1 `displayed == yes`.
- Frame 1 pixel (0,0) == 1 (foreground); pixel (1,0) == 0 (background).
- `mem 38D0 == 0080` at a stop inside frame 2's open window (e.g.
  `run-to 60736 ticks`).
- `mem 38D0 == FFFF` after `GMEM_CLOSE` (e.g. `run-to 75000 ticks`) — the
  gate-sensitivity limb.
- `halted == yes`; `mem 02F0 == 03C5` — liveness.
- Old-core positive: the card is absent and the pixel is background; the
  blocked-write counter moves by the expected number.
- Old-core twin: the same drop, proving the display-off condition is the
  discriminator only after the fix.

These values were verified against the observation mechanics on the current
build: `assert mem 3800 == 00FF` passes at ticks 10,000 and 60,736 (open
window), and `assert mem 3800 == FFFF` passes at 20,000 and 75,000 (closed
gate). `assert mem` uses `ivs_machine_peek`, so it cannot be a raw-backing
shortcut.

## Fixture and manifest recipe

- Source: `fixtures/FX-diag-gram-1/diag-gram-1.asm`; generated listing
  committed unedited.
- Manifest `FX-diag-gram-1`: `kind: original-source`, `recipe.tool: ivs_asm`,
  tool version and digest of `tools/asm/asm.c`, tool licence MIT, command
  `ivs_asm …; ivs_pack --ivsc … build/<preset>/images/diag-gram-1.ivsc`,
  sources with digests, outputs with digest and size, licence MIT,
  licence-evidence text hash, copyright, no notices, redistributable yes,
  allowed use local-test/ci/repo/release, rights review author-attested.
- Add the fixture id to `data/expected/fixtures.ids`; add the image rule to
  `tools/pack/CMakeLists.txt` and the `ivs_images` target; add the scenario to
  `data/expected/runner-scenarios.ids`.
- Use `ivs_asm`, not as1600/libasm: it is in-tree, MIT, and already the recipe
  tool for `diag-stic-2` and Lamp Tone. No GPL path, no new dependency.

## Validation Architecture

### Test layers

1. **Local scratch (no commit):** a throwaway scenario and the built image to
   confirm the drop and the gate-sensitivity limbs before freezing anything.
   One `ivs-run` scenario is ~0.06 s.
2. **Fast PR gate (commit):** one scenario `diag-gram-1-pass` in the existing
   `runner-process` suite, plus an in-process case in the `stic` suite that
   asserts the stored GRAM word, not only the counter. Both are inside the
   existing `c-tests` step; no new CI job, no new dependency.
3. **Deep/scheduled:** none required for this phase. The owner-local
   BurgerTime replay stays manual and is never CI.

### Dimensions and failure modes

| Dimension | Command | Fails when |
|---|---|---|
| Fixture regeneration | `ivs_asm fixtures/FX-diag-gram-1/diag-gram-1.asm …` then compare listing digest | non-zero exit, or the listing differs from the committed digest |
| Positive case (old core) | `ivs-run --content-dir build/<preset>/images data/scenarios/diag-gram-1-pass.ivss` | outcome `pass` (expected on the old core is a fail naming the missing card/pixel); on the fixed core it must be `pass` |
| Twin control | same scenario family with the display-on variant | the twin passes on the old core when it should drop, or drops after the fix when it should keep its expected behavior |
| Gate sensitivity | `assert mem 38D0 == 0080` at 60,736 and `== FFFF` at 75,000 | either limb flips |
| Liveness | `assert halted == yes`; `mem 02F0 == 03C5` | the program stops or the marker is absent |
| Existing suites | `ctest --preset dev -R '^(stic|video|runner-process)$'` | any previously green case fails for an unrelated reason |
| Full gate | `sh tools/gate.sh` | any failure; the new case must not add a CI lane |

### Named controls to add with the witness

- **Dropped-write mutant:** patch the GRAM write value or address; the memory
  and pixel assertions must fail.
- **Stall:** patch the strobe or the loop to `HLT`; `displayed` and the pixel
  must fail.
- **Wrong card:** reference card 27 in BACKTAB while writing card 26; the pixel
  must stay background.
- **Still gated:** after the fix, a write outside the window with the display
  on must still drop; the twin control is the guard against simply disabling
  gating.

### Shared-misreading risk

The same author writes the program, the card rules, the expected pixels and the
core. Mitigate by hand-deriving the pixel before the run (bit 7 leftmost, set =
foreground; card 26 at `$38D0`; BACKTAB `$08D1`), committing the derivation
before the run, and keeping the claim tier `original-diagnostic` /
`source-expectation`, provisional. `assert mem` (memory system + gate) and the
rendered pixel (renderer backing accessor) exercise different paths; agreement
is stronger than one observation but still same-core, not an independent oracle.

## Commands

```sh
cmake --preset dev && cmake --build --preset dev
build/dev/tools/asm/ivs_asm fixtures/FX-diag-gram-1/diag-gram-1.asm fixtures/FX-diag-gram-1/diag-gram-1.listing.txt
build/dev/tools/pack/ivs_pack --ivsc fixtures/FX-diag-gram-1/diag-gram-1.listing.txt build/dev/images/diag-gram-1.ivsc
build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/diag-gram-1-pass.ivss
IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'
sh tools/gate.sh
```

## Risks

- The authored guest may pass on the old core if its write lands in the window
  or the display state is not what the design assumes. Exit B is the honest
  outcome; do not tune the guest to force a failure.
- The window lengths and the gating policy are unknown defaults; the witness
  proves the chosen policy is followed, not that it matches hardware.
- Do not let a title observation, digest or capture enter the tree.
- Do not widen the window or special-case a card; those belong to Phase 61 and
  must be evidence-driven.
