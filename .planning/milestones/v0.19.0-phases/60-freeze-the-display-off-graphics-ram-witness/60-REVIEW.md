---
phase: 60-freeze-the-display-off-graphics-ram-witness
reviewed: 2026-12-09T23:06:28Z
depth: standard
files_reviewed: 19
files_reviewed_list:
  - data/expected/diag-mutations-gram.ids
  - data/expected/fixtures.ids
  - data/expected/listings.ids
  - data/expected/runner-scenarios.ids
  - data/expected/tests/asm.ids
  - data/expected/tests/pack.ids
  - data/expected/tests/runner-process.ids
  - data/expected/tests/stic.ids
  - data/scenarios/diag-gram-1-pass.ivss
  - data/scenarios/diag-gram-1-twin-drop.ivss
  - docs/video/diag-gram-1-derivation.md
  - fixtures/FX-diag-gram-1/diag-gram-1-twin.asm
  - fixtures/FX-diag-gram-1/diag-gram-1-twin.listing.txt
  - fixtures/FX-diag-gram-1/diag-gram-1.asm
  - fixtures/FX-diag-gram-1/diag-gram-1.listing.txt
  - fixtures/FX-diag-gram-1/manifest.json
  - tests/runner-process-tap.sh
  - tests/stic/stic_disc.c
  - tools/pack/CMakeLists.txt
findings:
  critical: 1
  warning: 5
  info: 4
  total: 10
  necessity: 0
status: issues_found
---

# Phase 60: Code Review Report

**Reviewed:** 2026-12-09T23:06:28Z
**Depth:** standard
**Files Reviewed:** 19
**Status:** issues_found

## Summary

Phase 60 freezes a project-authored CP1610 display-off GRAM witness (`diag-gram-1`), a display-on
twin (`diag-gram-1-twin`), the two runner scenarios, three program mutations, and a new in-process
STIC case (`stic.disc.gram-store`) plus its judge. I re-ran the artifacts on the current build and
they behave exactly as the inventory claims:

- Both listings regenerate byte-for-byte from their `.asm` sources via the built `ivs_asm`.
- The manifest's `outputs` digests/sizes and `recipe.sources` digests match the committed files
  (`diag-gram-1.asm 7438897…`, listing `f83e0dc…`; twin `.asm 7d5e553…`, listing `5bfb1b3…`; `LICENSE aeb83b5…`).
- `diag-gram-1-pass` exits 10 guest-fail with the exact `expect-detail` (`assert=1 line=19 mem 38D0 == 0080 got 0000`);
  `diag-gram-1-twin-drop` exits 0.
- All three mutants first fail at `mem 38D0 == 0080 got 0000`, as the `.ids` rows state.
- The two new STIC cases run and pass (`stic.disc.gram-store`, `stic.judge.disc-gram-store-dead`),
  and the fixture/gate/listing inventories recompute (`gates=175`, `lines=521`, stic ids `114`).

The fixture is rights-clean (no commercial bytes, digests, paths or title-derived values; original
source, MIT, author-attested) and no core/policy source was touched, so no fix or window widening
was smuggled in. The substantive problems are in the *evidence design*: the display-on twin's
scenario never asserts its defining condition, and it weakens the frozen memory value; the frozen
derivation's timing table and its own section (d) are internally inconsistent; and the derivation
describes the in-process observable as read through `ivs_machine_stic_state` while the code reads
internal structs directly. None of these changes the current gate result, but they weaken exactly the
property this phase exists to freeze, which matters because Phase 61 will lean on it.

## Critical Issues

### CR-01: The display-on twin can pass while display-off — its defining assertion is absent

**File:** `data/scenarios/diag-gram-1-twin-drop.ivss:18-25`
**Issue:** The twin exists to prove that the *display-on* out-of-window GRAM write is still dropped, so
that the drop is localized to "display off **and** out of window". The frozen derivation freezes
`frame 0 displayed == yes` for the twin (`docs/video/diag-gram-1-derivation.md:139`), but the committed
scenario never asserts it. Its complete displayed/pixel coverage is:

```
assert mem 38D0 != 0080      (line 18)
assert frame 1 displayed == yes   (line 24)
assert frame 1 pixel 0 0 == 0     (line 25)
```

I confirmed with the real runner that `frame 0 displayed == yes` *is* observable for this scenario
(`capture video 0 3` delivers the display-off frame 0 in slot 0) and currently passes. I also
confirmed the failure mode the omission hides: if the twin's early `$0020` strobe were dropped
(i.e. frame 0 ran display-off), every committed assert would still pass — `mem 38D0` is `0000`
either way on the drop policy, frame 1 is displayed by its own re-strobe, the marker and halt are
unchanged. The twin would then be indistinguishable from the positive (display-off) witness and
would no longer isolate the display-off condition. This is a control that can pass vacuously on its
own predicate, which is the one thing a phase whose whole deliverable is evidence must not ship.
**Fix:** Add the frozen condition to the scenario, e.g. after `capture video 0 3`:

```
assert frame 0 displayed == yes
```

and keep the existing asserts. It passes on the current `capture video 0 3` run (verified). The
display-off positive should likewise carry its frozen opposite (see WR-02).

## Warnings

### WR-01: Twin asserts `!= 0080` instead of the frozen `== 0000`, and its comment/registry claim an Exit-B landing the derivation forbids

**File:** `data/scenarios/diag-gram-1-twin-drop.ivss:18`
**Issue:** The frozen twin expectation is `mem 38D0 == 0000` at 60,736 ticks
(`docs/video/diag-gram-1-derivation.md:140`), but the committed scenario asserts the strictly weaker
`mem 38D0 != 0080`. I verified that `== 0000` passes on the current core (a copy of the scenario with
`== 0000` exits 0), so nothing forced the weaker form. `!= 0080` accepts `0040`, `FFFF`, or any other
wrong value, so a regression that served the twin's out-of-window write with a wrong byte would pass.

The scenario comment (`:6-8`) and `data/expected/tests/runner-process.ids:151-154` go further and
claim that "under Exit B … the same write lands with the positive and the two drop poles become
`mem 38D0 == 0080` and `frame 1 pixel 0 0 == 1`; the outcome stays pass under both exits". That
contradicts the authoritative derivation, which explicitly says the twin's out-of-window write "is
still dropped … before and after the Phase 61 fix" (`:48-53`, `:137-143`): the intended Phase 61 fix
relents only for display-off, so the twin must stay `0000`. As written, the committed asserts are
*not* exit-agnostic — under a landing twin they fail — so the "stays pass under both exits" claim is
false for the committed file as well as contradicted by the oracle.
**Fix:** Assert the frozen value `assert mem 38D0 == 0000` and correct the comments to state the
twin stays dropped before and after the fix (the Phase 61 fix opens display-off only). Remove the
Exit-B "twin lands" wording, or move any such hypothetical to a clearly-marked future note that does
not describe the committed scenario.

### WR-02: Positive scenario omits the frozen `frame 0 displayed == no` (and the twin omits `pixel (1,0) == 0`)

**File:** `data/scenarios/diag-gram-1-pass.ivss:25-27`
**Issue:** The frozen positive expectation is "frame 0 displayed == no; frame 1 displayed == yes"
(`docs/diag-gram-1-derivation.md:125`), but the scenario asserts only `frame 1 displayed == yes`
(line 25) plus the two pixels. `frame 0 displayed == no` is observable (I confirmed it passes on the
current positive run) and is the condition that makes the write a display-off write. Because this
scenario is the explicit *post-fix pass target* (§(c) "expected correct behaviour"), a Phase 61 change
that also wrongly armed frame 0 would still leave the scenario green. The twin similarly omits the
frozen `pixel (1,0) == 0` (`:143`).
**Fix:** Add `assert frame 0 displayed == no` to the positive (and `assert frame 1 pixel 1 0 == 0`
to the twin) so the scenario carries every frozen value it can observe.

### WR-03: The frozen derivation says the blocked counter is read through `ivs_machine_stic_state`, but the code reads internal structs

**File:** `tests/stic/stic_disc.c:1297-1319`, `docs/video/diag-gram-1-derivation.md:133-134,151-153,197-199`
**Issue:** The derivation states three times that 60-03's `stic.disc.gram-store` reads `blocked_writes`
"through `ivs_machine_stic_state`", and the family header (stic_disc.c:16-20) says the registered
observable is "machine state, read at the machine-state seam (`ivs_machine_stic_state`) … never a
pixel". The committed case instead reads `im->stic.blocked_writes` and `im->mem.gram[SD_GRAM_STORE_INDEX]`
directly (`sd_observe_gram_store`, stic_disc.c:1315-1316). The counter value is the same as
`ivs_machine_stic_state` would report (`machine_inspect.c:141`), but the evidence record misdescribes
how the observable was obtained, and the new case quietly breaks the family's stated seam discipline.
For a phase whose claim is an independently-derived witness, an oracle that misstates its own
measurement seam is a real evidence defect.
**Fix:** Either read the counter through `ivs_machine_stic_state` (and the GRAM word through
`ivs_machine_peek` at a gate-open instant, as the runner does), or correct the derivation (all three
passages) and the file header to say the backing `mem.gram[]` and `stic.blocked_writes` are read
directly with a stated justification.

### WR-04: The frozen timing table does not reconcile, and section (d) retains a superseded stamp

**File:** `docs/video/diag-gram-1-derivation.md:91-107,150`
**Issue:** The "hand-derived" positive table cannot be recomputed from its own cycle rules: there are
unexplained 8-cycle gaps between consecutive instructions (e.g. `SDBD; MVII #$38D0` "ends" 4,572 but
the following `MVII #$0080` "ends" 4,586 — 14 cycles later, though `MVII #imm` is 8 cycles; and
`MVII #$0080` ends 4,586 while `MVO@` "unit start" is 4,594 — an 8-cycle gap with no instruction).
The stamp chain is therefore off by ~8 cycles from the row after `MVII #$0080` onward. Separately,
section (d) item 1 states the store stamp is "tick 18,344", a value that belongs to the superseded
direct-`MVO` model (it is the figure in the original oracle commit `a06c9559`); sections (b), (c) and
(f) use 18,392. The committed tests are unaffected — the scenarios assert gate-boundary ticks
(60,736 / 75,000), not these derived stamps, and the out-of-window/in-window conclusions have
thousands of ticks of margin — but AGENTS.md's "recompute, never quote" and the document's own
"hand-derived, committed before the first run" claim are undermined when the numbers do not add up.
**Fix:** Recompute the table with the stated per-instruction counts (or correct the labels/gaps) and
change section (d) item 1 from 18,344 to 18,392, so the oracle is internally reproducible.

### WR-05: The twin's frame-1 re-strobe has very little margin before the register-window close once frame-0 display stalls are counted (inference)

**File:** `docs/video/diag-gram-1-derivation.md:115-119`, `data/scenarios/diag-gram-1-twin-drop.ivss:24`
**Issue:** The derivation computes the twin's frame-1 strobe at tick 61,796 from pure instruction
cycles, ignoring the bus stalls its *display-on frame 0* introduces (the derivation itself notes
elsewhere that a displayed frame steals bus windows, §(f)). I measured the twin/positive halt delta
with the real runner: 131,196 − 125,436 = 5,760 ticks, which is the twin's extra frame-0 display-on
stall total. Adding that to the pure strobe offset (61,796, i.e. 2,060 ticks into frame 1) puts the
twin's frame-1 strobe at roughly tick 67,556, against a register-window close at 67,736 — about 180
ticks (≈45 CPU cycles) of margin. The scenario currently passes (`frame 1 displayed == yes`), so this
is not a present failure, but it means a small change to the stall model (exactly the kind Phase 61
may make) could push the twin's re-strobe out of the register window, turn frame 1 display-off, and
flip the control red for a timing reason rather than a gate reason. The figure above is an inference
from the measured halt delta, not a direct strobe-tick trace.
**Fix:** Move the twin's frame-1 re-strobe earlier in frame 1 (shorten the `dly1` count) so it has a
wide window margin, or measure the actual strobe tick with `ivs-inspect trace` and record the margin
explicitly. Until then, note the fragility beside the twin's timing claim.

## Info

### IN-01: "both gates open" at 60,736 is wrong — only the graphics-memory gate is open

**File:** `docs/video/diag-gram-1-derivation.md:128`
**Issue:** The frozen positive line reads "mem 38D0 == 0080 at run-to 60736 ticks (frame 1 open window,
**both gates open**)". At tick 60,736 the register gate has been closed since tick 8,000; only the
graphics-memory gate (which is the one that matters for `$38D0`) is open. The assertion itself is
correct; the parenthetical is not.
**Fix:** Change to "the graphics-memory gate open (frame 1 window)".

### IN-02: Section (e) keeps quantitative observations from an owner-local commercial run in the committed oracle

**File:** `docs/video/diag-gram-1-derivation.md:173-181`
**Issue:** Section (e) records specific counts (2,449 of 6,173 GRAM writes in frames 2-8, frame-9
`$0020` strobes) attributed to "the owner-local headless run of a commercial title". No bytes,
digests, captures or paths are included, and the record labels the run `evidence: none` per D60-09,
so this is not the rights contamination the phase guards against. But it does bind the committed
witness record to an unverifiable, rights-bearing artifact; if the policy intent is that such leads
stay in the owner ledger, the derivation is the wrong place for the numbers.
**Fix:** Consider moving the counts to the owner-local lead record and leaving only "a lead exists,
evidence: none" in the committed derivation, or confirm in the record that committing the counts is
intended under D60-09.

### IN-03: `stic.disc.gram-store`'s open-while-blank limb pins the current split-gate defect

**File:** `tests/stic/stic_disc.c:1354`
**Issue:** The `open` limb requires `open->blocked == 0 && open->word == 0x0000`, i.e. the current
implementation's split gate (counter open, store still dropped) under `access_gating_when_off = 0`.
That is the D60-08 mechanism record the derivation asks for, so it is deliberate; but it is
implementation-coupled and, like the positive scenario flipping to pass, must be revised in Phase 61
when the split gate is fixed. Worth marking so Phase 61 does not mistake it for a hardware invariant.
**Fix:** No change now; add a one-line "revised by Phase 61 when the split gate is unified" note beside
the limb (the test already carries the D60-08 rationale).

### IN-04: The positive's `run-to 130000 stop halted` has ~4.5k ticks of margin over the observed halt

**File:** `data/scenarios/diag-gram-1-pass.ivss:22`
**Issue:** The positive halts at tick 125,436 (measured), and the scenario stops at 130,000 ticks with
`stop halted`, leaving ~4,564 ticks (~1,141 CPU cycles). The current Phase 61 change (serve the
display-off store) should not alter displayed-frame stalls, so this is likely safe, but the bound is
tight for a scenario whose whole job after Phase 61 is to reach `halted`. If a fix changes stall
accounting, the step would stop at `target`, not `halted`, and turn the row into a timeout rather
than a pass.
**Fix:** No change required now; if Phase 61 touches stall accounting, raise the bound or document the
measured halt tick beside the `run-to`.

---

_Reviewed: 2026-12-09T23:06:28Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
