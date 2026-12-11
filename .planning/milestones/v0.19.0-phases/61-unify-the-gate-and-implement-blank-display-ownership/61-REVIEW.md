---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
reviewed: 2026-12-09T12:00:00Z
depth: standard
files_reviewed: 33
files_reviewed_list:
  - cmake/IvsSticTable.cmake
  - core/src/machine/machine_bus.c
  - core/src/machine/machine_snapshot_restore.c
  - core/src/memmap/memsys.c
  - core/src/stic/stic_events.c
  - core/src/stic/stic_params.h
  - data/discrepancies.json
  - data/expected/diag-mutations-gram.ids
  - data/expected/faults/stic.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/ivsn-literals.ids
  - data/expected/pkg-consumer.golden
  - data/expected/runner-scenarios.ids
  - data/expected/tests/runner-process.ids
  - data/expected/tests/stic.ids
  - data/golden/diag-ctrl-psg-pass.digests
  - data/golden/diag-stic-cstack-pass.digests
  - data/golden/diag-stic-fgbg-pass.digests
  - data/profile-dependents.json
  - data/profiles/intv-2609-ntsc-family-p1.json
  - data/scenarios/diag-gram-1-pass.ivss
  - data/scenarios/diag-gram-1-twin-drop.ivss
  - data/stic/rules.json
  - docs/state/hidden-state-checklist.md
  - docs/video/diag-gram-1-derivation.md
  - tests/machine/machine_stic_params.c
  - tests/state/state_literal.c
  - tests/state/state_restore.c
  - tests/stic/stic_access.c
  - tests/stic/stic_disc.c
  - tests/stic/stic_events.c
  - tests/stic/stic_peek.c
findings:
  critical: 0
  warning: 2
  info: 3
  total: 5
  necessity: 0
status: issues_found
---

# Phase 61: Code Review Report

**Reviewed:** 2026-12-09T12:00:00Z
**Depth:** standard
**Files Reviewed:** 33
**Status:** issues_found

## Summary

The core policy change is sound and, against the actual source, genuinely single-source. The effective
gate is the one `mem.gate_open[]` array: `ivs_stic_catch_up` (GMEM_CLOSE / REG_CLOSE) is its only
writer, `machine_bus.c` reads `gate_open[gate]` for the blocked counter and the effect path, and
`ivs_memsys_read`/`ivs_memsys_write` read the same flag through the new `ivs_mm_gate_open` helper.
The removed selector-0 local override in `machine_bus.c` closes the exact counter-vs-store divergence
D60-08 recorded, because selector 0's "open while blank" is now expressed in the timeline itself, so
the memory system observes it too. The display-on window is not widened: with the latch set,
GMEM_CLOSE closes the graphics gate at `gmem_window_ticks` for every selector that matters, and the
twin scenario / `sa_blocked_gram_write` / the `sd_guard_gram_store` "display-on" limb all prove the
out-of-window GRAM store still drops and counts.

The re-derived expectations are relations to profile fields (`gmem_window_ticks`,
`reg_window_ticks`, `frame_ticks`, `ticks_per_cpu_cycle`, `access_strobe_ticks`), not tick literals,
and the bipolar controls (blank lands / display-on drops) are non-vacuous. The scenario witness is
the same frozen assert set as Phase 60, now passing; the `diag-gram-1-*` mutations were re-keyed to
four distinct, still-failing clauses. The INV-2 gate replay in `machine_snapshot_restore.c` was
correctly extended to consult the restored latch and selector, and `rs_roundtrip_top_of_clock` mirrors
it exactly. The moved goldens move only on `digest.mem`/`digest.composite` (and `stic.stic-state`
`gmem-window`), which is the correct blast radius for a `mem.gate_open` change; the parameter digest
and snapshot literals are classified against an independent preimage in `61-04-SUMMARY.md`. No host
clock, randomness, file IO, static mutable state, or new dependency entered the core. No rights-bearing
bytes enter the second-card witness (card 31 / value `$002A` are formula-derived). Important-gates
counts recompute correctly (524 non-comment lines, 175 distinct gate names).

Two quality/governance defects remain (both documentation/ledger-accuracy, not runtime): the GRAM-04
important-gate row cites a register-only judge that cannot detect a widened display-on graphics window,
and two test-id ledger comments still describe the pre-Phase-61 behavior (the phase inverted it).

## Warnings

### WR-01: GRAM-04's registered gate cannot detect the regression it claims to cover

**File:** `data/expected/important-gates.ids:1283`
**Issue:** The Phase 61 row `stic-disc mutant stic.judge.blocked-write-applied GRAM-04` points GRAM-04
at a judge whose only access is a **STIC register** write: `tests/stic/stic_judge.c:42-81` writes
`0x0018` at `gmem_window_ticks + 100`, so it is decided purely by the **register** gate and never
exercises the graphics-memory gate or the display-on state. GRAM-04 requires "a control proves writes
outside the window with the display on remain blocked", and its two named re-derived tests are
`stic.window.gmem-edges` and `stic.blocked.gram-write`, neither of which is registered. A regression
that widened only the graphics-memory display-on window (e.g. a wrong GMEM_CLOSE branch) would leave
`stic.judge.blocked-write-applied` green, so the registry would report GRAM-04 covered while it is not.
This row also reuses a test already mapped to VID-01 at `data/expected/important-gates.ids:245`.
**Fix:** Repoint GRAM-04 at a control that actually watches the graphics gate with the display on. The
existing `stic.judge.disc-gram-store-dead` is the right shape: its display-on limb
(`sd_guard_gram_store`'s `on` branch in `tests/stic/stic_disc.c`) goes red (DROPS bit) if the
out-of-window store is served with the display armed. If a row may not repeat GRAM-03's judge, register
the twin scenario `runner-process.scenario.diag-gram-1-twin-drop` as the display-on control instead.
Example row:
```
stic-disc mutant stic.judge.disc-gram-store-dead GRAM-04
```
(or a twin-scenario control row), and update the Phase 61 explanatory comment at lines 1278-1281 so it
no longer calls the register judge the display-on drop control.

### WR-02: Test-id ledger comments still describe the pre-Phase-61 behavior

**File:** `data/expected/tests/stic.ids:131-140`
**Issue:** Two comment blocks documenting the changed controls were not reconciled by plan 61-04 and now
describe the *opposite* of what the tests do:
- Lines 131-133: `stic.disc.gram-store` is still documented as "the shipped both-drop policy and the
  open-while-blank alternate (counter open, store still dropped) are both recorded." After Phase 61 the
  shipped policy **is** open-while-blank (the store **lands**, counter 0), and the second limb is the
  display-armed store that drops and counts — not "counter open, store still dropped" (that was the
  D60-08 divergence the phase removed).
- Lines 138-140: `stic.judge.disc-gram-store-dead` is still documented as "The write is stamped
  **inside** the graphics-memory window, so the store is served (backing `$0080`) and no blocked write
  is counted (0)". The stand-in was changed to `sd_prog_gram_store_armed` (out of window, display armed
  first), so the store **drops** (backing 0) and is counted (1); the judge is red if the guard accepts
  a guest that armed the display itself.

Because these `#` lines are the human contract for the controls (and are not covered by the gate
counts or `faults-verdict`), the ledger now actively misdescribes the semantics a maintainer relies on.
**Fix:** Rewrite both blocks to the new semantics:
```
# ... A nonzero GRAM store is stamped past the graphics-memory window with the display latch clear.
# Under the shipped open-while-blank policy the store LANDS (backing == value, counter 0); with the
# display armed inside the register window the same store DROPS (backing 0) and is counted (1).
stic.disc.gram-store
...
# ... The stand-in arms the display itself ($0020 inside the register window) before its out-of-window
# store, so the store drops on the blank limb too; the judge is red if the guard accepts that guest or
# fails for a reason other than the lands limb.
stic.judge.disc-gram-store-dead
```

## Info

### IN-01: INV-2's "latch only changes inside the register window" premise is false for selector 0

**File:** `core/src/machine/machine_snapshot_restore.c:484-490,524-535`
**Issue:** The corrected INV-2 comment justifies using the restored `display_latch` for every close by
stating "it only changes inside the register window, so it is the same before and after every event
below a mid-frame cursor." That holds for selectors 2 and 3 (the shipped profile), because REG_CLOSE
always closes the register gate there. It does **not** hold for the test-only selector 0 the code also
implements: under selector 0 REG_CLOSE leaves the register gate open while the latch is clear, so a
`$0020` write after GMEM_CLOSE can set the latch *after* the graphics gate decision. A hypothetical
selector-0 snapshot whose cursor is past GMEM_CLOSE would then be replayed with the wrong latch at
REG_CLOSE/GMEM_CLOSE. This is unreachable through `ivs_machine_snapshot_restore` (the probe's selector
comes from the registry profile, which the generator constrains to 2 or 3), so it is not a shipped bug —
but the code and comment claim a property the selector-0 branch does not have.
**Fix:** Either drop the selector-0 clause from INV-2 and document that a snapshot can only ever carry
the registry selector, or make the replay track the latch-change point explicitly instead of assuming
the final latch applies to every close.

### IN-02: Hidden-state checklist omits the strict-selector close condition

**File:** `docs/state/hidden-state-checklist.md:65,124`
**Issue:** Both edited rows say GMEM_CLOSE "closes the graphics gate only when the display latch is set".
That is correct for the shipped open-while-blank selector (3), but the strict `grom-read-while-blank`
selector (2) also closes it with the latch clear (`stic_events.c:86-89`). The checklist is about the
shipped machine's hidden state, so this is imprecise rather than wrong; still, the code path it
describes has two close conditions and the prose names one.
**Fix:** "…closes the graphics gate when the display latch is set, or under the strict selector (2)
regardless of the latch."

### IN-03: Stale D-88 / "past both windows" comments after the policy move

**File:** `tests/stic/stic_access.c:13-14`; `tests/stic/stic_judge.c:34`
**Issue:** Minor stale documentation from the policy flip: `stic_access.c`'s family header still says a
blank GROM read is "served while blank, including after the graphics-memory edge (D-88)", but under the
shipped selector it is served by the open graphics gate and the D-88 branch is unreachable (as the same
file states at line 255). `stic_judge.c`'s `sj_blocked_write_applied` comment calls its stamp "past both
windows", but under open-while-blank the graphics gate is open there (latch clear); only the register
window is closed, which is what blocks the `0x0018` write.
**Fix:** Adjust both comments to say "served by the open graphics gate" and "past the register window
(the graphics gate is open on a blank frame)".

---

## Verification Notes

- No BLOCKER found: the counter, effect and store observe one `gate_open[]` value; the display-on
  graphics window is unchanged; no determinism, rights or scope contamination was introduced.
- The moved runner goldens were checked to move only on `digest.mem`/`digest.composite` (plus the
  `stic.stic-state … gmem-window=0→1` line), matching the `mem.gate_open` row; the parameter-digest
  move follows only from the generated `access_gating_when_off = 3u` body field.
- `diag-gram-1-pass` reuses the identical frozen assert set from Phase 60 (only its outcome/comment
  changed), so the pass flip is not a relaxed expectation; the four GRAM mutations each fail a distinct
  clause (wrong byte, blank-frame gate-sensitivity, wrong card, display-on still-gated).
- `data/expected/important-gates-count.ids` was independently recomputed: 524 non-comment lines, 175
  distinct gate names, both matching the file.

---

_Reviewed: 2026-12-09T12:00:00Z_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
