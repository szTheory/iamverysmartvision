---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
plan: 03
subsystem: tests/runner, data/scenarios, docs/video, data ledgers
tags: [stic, gating, gram, runner-process, oracle, policy]
requires:
  - "plan 61-01: the shipped open-while-blank policy (selector 3) and the single effective gate"
  - "plan 61-02: the re-derived STIC expectations and the corrected INV-2 replay"
provides:
  - "diag-gram-1-pass registered pass 0 with no expect-detail and no guest-fail registration"
  - "four re-derived GRAM controls registered in the existing runner-process lane"
  - "derivation section (g), C94, STIC-R20 and the profile ledger recording open-while-blank and the D-88 subsumption"
affects:
  - "plan 61-04: the stale params-digest literal (`data/expected/ivsn-literals.ids`) keeps runner-process.libretro.state red; 61-04 owns that literal and the snapshot/golden reconciliation"
tech-stack:
  added: []
  patterns:
    - "a control clause is re-derived from the policy and the timeline, never copied from a run"
key-files:
  modified:
    - data/scenarios/diag-gram-1-pass.ivss
    - data/scenarios/diag-gram-1-twin-drop.ivss
    - data/expected/runner-scenarios.ids
    - data/expected/diag-mutations-gram.ids
    - data/expected/tests/runner-process.ids
    - docs/video/diag-gram-1-derivation.md
    - data/discrepancies.json
    - data/stic/rules.json
    - data/profile-dependents.json
decisions:
  - "D61-05: diag-gram-1-pass is the post-fix positive witness (pass 0); the twin stays the display-on still-gated control"
  - "GRAM-STALL first fails the gate-sensitivity limb (mem 38D0 == FFFF) because a blank frame 1 keeps the graphics gate open at 75,000; GRAM-WRONG-CARD first fails the rendered pixel (frame 1 pixel 0 0 == 1)"
  - "IN-01 withdrawn: both gates are open at 60,736 (frame 1 start 59,736, REG_CLOSE 67,736, GMEM_CLOSE 74,856)"
  - "D-88 is subsumed for the shipped profile; grom-read-while-blank (selector 2) remains the strict test alternate"
metrics:
  duration: "~45 minutes"
  completed: 2026-12-09
status: complete
actuals:
  tokens: 6550
  tasks: 2
  commits: 2
  plan_head_before: 70d1f1fedcd98fdf5aad906e492b8b8ecc6bf66b
  plan_head_after: 9a5b5494025572a06ed2779fba233e2fa389590d
---

# Phase 61 Plan 03: Flip the Witness and Re-derive the Gate Policy Summary

The display-off GRAM witness is flipped to its post-fix pass: the blank frame 0 keeps the graphics gate open under the
shipped `open-while-blank` policy, the out-of-window store lands, and the four controls now discriminate four distinct
clauses. The derivation, C94, STIC-R20 and the profile ledger record the same policy and withdraw the mistaken Phase 60
IN-01 warning.

## What changed

- **Positive witness (`diag-gram-1-pass.ivss`)** — removed the `# expect-detail:` line and rewrote the header as the
  post-fix witness: the blank-display out-of-window store lands, so all eight frozen asserts hold. The eight assert
  lines and their stop ticks are unchanged.
- **Registration (`runner-scenarios.ids`)** — the row is now `diag-gram-1-pass 0 pass deterministic run -`; the twin
  stays `0 pass`. The Exit-A comment block is replaced with the post-fix statement.
- **Controls (`diag-mutations-gram.ids`)** — re-derived for the fixed core: GRAM-DROPPED keeps `mem 38D0 == 0080`
  (wrong byte `0040`); GRAM-STALL now `mem 38D0 == FFFF` (a blank frame 1 keeps the graphics gate open, so 75,000 still
  reads `0080`); GRAM-WRONG-CARD now `frame 1 pixel 0 0 == 1` (card 26 lands, BACKTAB names empty card 27); the new
  GRAM-STILL-GATED patches `5003 0021 -> 0020` (frame-0 strobe makes the store display-on and still dropped) and fails
  `mem 38D0 == 0080` with got `0000`. The header records the reasoning for each moved clause.
- **Inventories (`tests/runner-process.ids`)** — the scenario comment is updated and `runner-process.mutant.GRAM-STILL-GATED`
  is added beside the other GRAM rows.
- **Derivation (`diag-gram-1-derivation.md`)** — added section (g), the Phase 61 re-derivation: frame 0's clear latch
  keeps the graphics gate open so the tick-18,392 store lands and the backing reads `0080`; at 60,736 both gates are
  open (REG_CLOSE 67,736, GMEM_CLOSE 74,856); the 61,752 strobe arms frame 1 so 75,000 reads `FFFF`; the positive
  counter is 0 and the twin's is 1. It states D-88's subsumption and the strict selector-2 alternate, and records the
  content-agnostic card-31 row-5 `$002A` witness. It repairs WR-04 (18,392 stamp), WR-03 (raw `mem.gram[]`/`blocked_writes`
  seam vs the runner's peek path) and the bus-grant caveat, and withdraws IN-01 with the arithmetic.
- **Policy ledgers** — C94's `default_policy` is `open-while-blank` with the re-derived resolvers/evidence and the IN-01
  withdrawal; STIC-R20's `statement` names whole-frame graphics-memory access, the register-gate timeline and the strict
  alternate, with the re-derived case names added; the `profile-dependents.json` row cites `:390 value=open-while-blank`
  (both accepted values on the refusal line) and notes the closed set now has two accepted members.

## Verification

- `cmake --preset dev && cmake --build --preset dev` — pass.
- `build/dev/runner/ivs-run ... diag-gram-1-pass.ivss` — exit 0, `outcome pass`; all eight asserts pass, including
  `mem 38D0 == 0080` at 60,736 and `frame 1 pixel 0 0 == 1`.
- `build/dev/runner/ivs-run ... diag-gram-1-twin-drop.ivss` — exit 0, `outcome pass`; backing `0000` at 60,736 and
  `FFFF` at 75,000, both probe pixels background — the display-on window was not widened.
- `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` — the four GRAM controls pass:
  `ok runner-process.mutant.GRAM-DROPPED`, `.GRAM-STALL`, `.GRAM-WRONG-CARD`, `.GRAM-STILL-GATED`. Measured wall time
  51.74 s (the suite ran 206 executed / 3 skipped / 2 failed).
- `python3 -I` parse of `data/discrepancies.json`, `data/stic/rules.json`, `data/profile-dependents.json` — pass; the
  profile's `stic.access_gating_when_off.value` is `open-while-blank`.
- Acceptance greps: the `diag-gram-1-pass 0 pass deterministic run -` row exists; `# expect-detail:` count is 0.

## Deviations from Plan

### Deferred to later plans (by design)

- **The runner-process suite is not fully green: `runner-process.libretro.state` and `runner-process.libretro.cases`
  fail.** Root cause is the stale `params-digest-sha256` literal in `data/expected/ivsn-literals.ids`: the libretro state
  probe reads it and compares the snapshot's `[120,152)` bytes to it, and plan 61-01's selector move (2 -> 3) moved the
  parameter digest. This is the literal reconciliation the plan explicitly assigns to 61-04 ("the regenerated
  `params-digest-sha256`, `stepped-snapshot-sha256` and `cut-snapshot-sha256.*` literals ... make `sh tools/gate.sh`
  PASS"). No file this plan edited feeds that probe, and this plan forbids regenerating snapshot literals or re-blessing
  a golden. `libretro.cases` is the view that fails only because `libretro.state` printed no token; both clear when 61-04
  regenerates the literal.

## Known Stubs

None.

## Threat Flags

None — the diff touches scenarios, inventories, the derivation and policy ledgers only; no endpoint, auth path, file
access pattern or state schema is added. The four controls are content-agnostic address/immediate patches from the
committed listing, and the owner-local lead stays `evidence: none`.

## Self-Check: PASSED

- All nine listed files exist and are committed.
- Commits `5c0c8984` and `9a5b5494` are ancestors of HEAD; `70d1f1fe..HEAD` is two commits.
- No snapshot literal, golden, digest, behavior or display-on window was changed.
