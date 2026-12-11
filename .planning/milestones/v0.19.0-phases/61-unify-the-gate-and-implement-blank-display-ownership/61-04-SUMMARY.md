---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
plan: 04
subsystem: tests/state, data/golden, data/expected, tested ledgers
tags: [stic, gating, gram, digest, golden, determinism, gate]
requires:
  - "plan 61-01: selector 3 (open-while-blank) and the single effective gate"
  - "plan 61-02: the re-derived STIC expectations and the corrected INV-2 replay"
  - "plan 61-03: the post-fix GRAM witness and the four discriminating controls"
provides:
  - "the regenerated params-digest, stepped-snapshot and three cut-snapshot literals with their classification"
  - "the three policy-moved runner goldens regenerated from their own # scenario: headers"
  - "the refreshed pkg-consumer golden and the reconciled STIC/faults/profile/important-gates ledgers"
  - "a green state suite, digest-asserted benchmark and sh tools/gate.sh PASS steps=38/38"
affects:
  - "Phase 62 verifies the deeper state properties on a green gate rather than rescuing a red one"
tech-stack:
  added: []
  patterns:
    - "a regenerated literal is a reviewed diff classified against an independent expectation, never a copy of a failing run"
    - "each golden is regenerated with the scenario named by its own # scenario: header, never the file stem"
key-files:
  created: []
  modified:
    - data/expected/ivsn-literals.ids
    - tests/state/state_literal.c
    - data/golden/diag-ctrl-psg-pass.digests
    - data/golden/diag-stic-cstack-pass.digests
    - data/golden/diag-stic-fgbg-pass.digests
    - data/expected/pkg-consumer.golden
    - data/profile-dependents.json
    - data/stic/rules.json
    - data/expected/faults/stic.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/intel/EMULATOR-LESSONS.md
decisions:
  - "the parameter digest moved by construction: only ivs_stic_table_digest changes (the generated .access_gating_when_off selector 2 -> 3); the memmap, PSG and controller body digests are unchanged and the preimage framing stays"
  - "the stepped stand-in snapshot is a blank cut (header digest and mem.gate_open bytes change); the three pinned hard-point cuts are display-on (header digest only), per docs/state/hard-points.md"
  - "no runner golden outside the mem/composite consequence moved; the plan's predicted diag-cpu-1/diag-input-pass/timeout-budget rows did not move at all"
metrics:
  duration: "~26 minutes"
  completed: 2026-12-09
status: complete
actuals:
  tokens: 4209
  tasks: 1
  commits: 1
  plan_head_before: f46e2cf19a67738b34da9f762a17bd744d8b19da
  plan_head_after: dc613e4bb9a82cec56007a5becf1179f8a3fd2ec
---

# Phase 61 Plan 04: Reconcile the Policy-Moved Goldens and Literals Summary

Every runner golden and snapshot literal that Phase 61's policy change moved is
regenerated with an independent classification, and the whole local gate is green
at Phase 61 end (`gate: PASS steps=38/38 controls=420/420`). The parameter digest
and its three snapshot-consequence literals are pinned after a selector-only move;
three runner goldens move only on `digest.mem`/`digest.composite`; the installed
consumer golden and the STIC/faults/profile/important-gates ledgers are reconciled.

## Classification (independent expectation before regeneration)

- **Parameter digest** — the generated STIC table's
  `.access_gating_when_off = 3u` (read from `build/dev/core/gen/ivs_stic_params.inc`),
  and the profile diff of plan 61-01 touched only that field's `value` plus the
  `decision`/`note`/`resolving_evidence` strings, which the STIC row text does not
  include (verified in `cmake/IvsSticTable.cmake`: the body text carries
  `${gating_selector}u` only). So only `ivs_stic_table_digest` changes; the memmap,
  PSG and controller body digests are unchanged. Recomputing the SHA-256 preimage
  outside the test from the four generated body digests gave
  `c82e4dbf…a368c5`, which the test then printed on its own — the two agree.
- **Runner goldens** — three moved, each only on `digest.mem` and
  `digest.composite`, the accepted policy consequence (`mem.gate_open` is a `mem`
  row and the composite frames it):
  `diag-ctrl-psg-pass`, `diag-stic-cstack-pass`, `diag-stic-fgbg-pass`. Each was
  regenerated with its own `# scenario:` producer (same stem) and re-diffed to
  exactly those two keys. The other thirteen `.digests` goldens are unchanged;
  in particular the plan's predicted `diag-cpu-1` (← `diag-boot-pass`),
  `diag-input-pass` and `timeout-budget` rows did not move.
- **Snapshot literals** — `stepped-snapshot-sha256` is a **blank** cut: the
  stand-in boot program writes only PSG and RAM and never strobes `$0020`, so its
  snapshot differs in the 32-byte header parameter digest **and** the
  `mem.gate_open` bytes. `cut-snapshot-sha256.hp-frame-mid`, `.hp-latch` and
  `.hp-mob` are **display-on** cuts (`stic.display_latch == 1` in every
  hard-point predicate), so only the header parameter digest changed. No section
  offset, section length, `header-prefix-hex` or trailer value moved.

## What changed

- **`data/expected/ivsn-literals.ids`** — `params-digest-sha256` →
  `c82e4dbf…a368c5`; `stepped-snapshot-sha256` → `ee34440e…d5245`; the three
  `cut-snapshot-sha256.*` rows → `fd0eef71…4309`, `de7d5bc1…25ce`,
  `ca929275…50d0`. The four-body-digest preimage rebuild assertion stays.
- **`tests/state/state_literal.c`** — `state.literal.params-digest` now prints the
  actual digest on mismatch (the same hex diagnostic pattern as
  `state.save.canonical-stream-literal`), so the literal is reproducible.
- **Three runner goldens** — regenerated with
  `build/dev/runner/ivs-run --update-golden data/golden/<id>.digests data/scenarios/<scenario>.ivss`.
- **`data/expected/pkg-consumer.golden`** — refreshed from
  `build/gate/pkg-consumer.txt`: `ctrl.digest.mem`/`.composite`,
  `stic.digest.mem`/`.composite`, and `stic.stic-state … gmem-window=0 -> 1` (the
  blank frame keeps the graphics gate open). Everything else byte-identical.
- **Ledgers** — repointed `stic.late_grant`, `video.display_off_fill` and
  `video.last_card_column_drop` in `data/profile-dependents.json` to
  `cmake/IvsSticTable.cmake:376/392/393` (the refusal lines the plan-01 edit moved);
  changed STIC-R20's `tests` to the family prefixes `stic.blocked.`/`stic.disc.`;
  registered GRAM-03/04/05 in `data/expected/important-gates.ids` (lines 521 -> 524,
  gates stay 175) with the heavy-touch count file updated; allowed the
  `stic.blocked.` collateral for `STIC_WINDOW_OFF_BY_ONE`; and redacted the one
  `the owner projects directory` home path in `.planning/intel/EMULATOR-LESSONS.md`.

## Verification

- `cmake --preset dev && cmake --build --preset dev` — pass.
- `ctest --preset dev -R '^state$'` — `suite=state executed=61 skipped=0 failed=0`.
- `ctest --preset dev -R '^bench$'` — `suite=bench executed=11 skipped=0 failed=0`;
  all four `bench.verify.*` workloads verify the committed digest before timing.
- `sh tools/gate.sh` — `gate: PASS steps=38/38 controls=420/420`, `faults=238/238`,
  `pkg-selftest=22/22`, `goldens=29`, `gates=175 lines=524`, `gate-time total=208`.
- O(1) argument unchanged: the policy decision is applied at `REG_CLOSE`/`GMEM_CLOSE`
  once per frame; the access path is still one array lookup, so the per-access cost
  did not move. No new dependency, lane or host clock entered the core.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - the plan's `files_modified` was a low-confidence projection]**
- **Found during:** Task 1, golden diff.
- **Issue:** The plan predicted `diag-cpu-1`, `diag-input-pass`,
  `diag-ctrl-psg-pass` and `timeout-budget` would move. Direct-run diffs showed
  only `diag-ctrl-psg-pass`, `diag-stic-cstack-pass` and `diag-stic-fgbg-pass`
  move, and only on `digest.mem`/`digest.composite`; the other three are byte-equal.
- **Fix:** Regenerated only the three that actually moved; recorded the non-moves in
  the SUMMARY rather than re-blessing unchanged goldens.

**2. [Rule 3 - blocking gate failures owed by the Phase 61 policy change]**
- **Found during:** First `sh tools/gate.sh` (FAIL 30/38).
- **Issue:** Seven of the eight failing steps were direct consequences of plans
  61-01/02/03 that only the "make the full gate green" outcome could close:
  profile-dependents generator line pointers, STIC-R20 non-family test ids, the
  three GRAM requirements newly Complete but unregistered, the installed-consumer
  golden carrying the moved digests, the fault's collateral prefix for the
  re-derived `stic.blocked.counters`, and the pre-existing home-path leak that the
  gate's own hygiene step flags.
- **Fix:** Reconciled each against the same policy/generator explanation as the
  goldens; no behavior, STIC table value or state row was edited to make a value fit.
- **Files modified:** the ledger files listed above.

## Known Stubs

None.

## Threat Flags

None — the diff touches literals, goldens, test observability and inventory
ledgers only; no endpoint, auth path, file access pattern or state schema is added.
No package, release or claim changed; the owner-local observation stays
`evidence: none`.

## Self-Check: PASSED

- All twelve modified files exist and are committed in `dc613e4b`.
- `ctest -R '^state$'`, `ctest -R '^bench$'` and `sh tools/gate.sh` are green.
- `plan_head_before..HEAD` is one task commit; the three regenerated goldens
  re-diff to exactly the classified rows.
