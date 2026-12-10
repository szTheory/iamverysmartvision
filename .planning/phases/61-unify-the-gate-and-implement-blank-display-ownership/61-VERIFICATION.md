---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
verified: 2026-12-09T22:15:00Z
status: passed
score: 17/17 must-haves verified
covered_files:
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-01-PLAN.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-01-SUMMARY.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-02-PLAN.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-02-SUMMARY.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-03-PLAN.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-03-SUMMARY.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-04-PLAN.md
  - .planning/phases/61-unify-the-gate-and-implement-blank-display-ownership/61-04-SUMMARY.md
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
covered_digest: "v4:sha256:e4f12104f2f9702527ec1ed5e3e49f848915e2bd19568c4b41da8eea72e5c2eb"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 61: Unify the Gate and Implement Blank-Display Ownership Verification Report

**Phase Goal:** Replace the split gate with one effective gate that the blocked-write counter, the effect and the store path all observe; close gates only when the display latch is set for the frame (or reflect `windows_active`), add the `open-while-blank` policy value and profile field, and regress the fix content-agnostically.
**Verified:** 2026-12-09T22:15:00Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | One effective gate: the blocked-write counter, the access effect and the memory store all observe the same `mem.gate_open[gate]` | ✓ VERIFIED | `machine_bus.c:88` reads `c->m->mem.gate_open[gate]` for the counter/effect; `memsys.c:204-207` returns the same array through `ivs_mm_gate_open`, used by both `ivs_mm_region_read` (line 218) and `ivs_memsys_write` (line 310). No local override remains. |
| 2 | The selector-0 counter-only bypass is gone; selecting `open-while-blank` lands the store, not merely zeros the counter | ✓ VERIFIED | The bypass block is absent from `machine_bus.c`; selector 0's "open while blank" is now written by the timeline in `stic_events.c:77,86-89`. `diag-gram-1-pass` reads `mem 38D0 == 0080` at 60,736 on the raw backing. |
| 3 | A GRAM word written with the display off and latch clear, past the graphics close, lands (backing `$0080`, counter 0) end-to-end | ✓ VERIFIED | Ran `ivs-run data/scenarios/diag-gram-1-pass.ivss`: exit 0, all 8 asserts pass, including `mem 38D0 == 0080` at 60,736 and `frame 1 pixel 0 0 == 1`. |
| 4 | The graphics gate closes only when the display latch is set for the frame (or a non-shipped selector); a blank frame leaves it open to the frame end | ✓ VERIFIED | `stic_events.c:81-90`: closes when `display_latch != 0` or the selector is neither `open-while-blank` (3) nor 0; `windows_active` is still set from the latch. `stic.events.edges` proves the gate open at GMEM_CLOSE and at `frame_ticks-1` while blank, and closed under strict selector 2. |
| 5 | The register gate keeps the timeline; only test-only selector 0 leaves it open while blank | ✓ VERIFIED | `stic_events.c:73-80`; `stic.events.edges` asserts the register edge is unchanged and independent of the latch. |
| 6 | The display-on window is NOT widened: an out-of-window write with the display on is still blocked and counted | ✓ VERIFIED | Twin scenario exits 0 with `mem 38D0 == 0000` at 60,736, `FFFF` at 75,000, both probe pixels background. `stic.window.gmem-edges` display-on limb asserts block at the close with `blocked_writes == 1`; `stic.blocked.gram-write` asserts the display-on store drops; `sd_guard_gram_store` asserts the armed limb drops with counter 1. |
| 7 | The `open-while-blank` policy value and profile field are added and selected (generated selector 3) | ✓ VERIFIED | `stic_params.h:25` defines `IVS_STIC_OPEN_WHILE_BLANK 3u`; profile `stic.access_gating_when_off.value == "open-while-blank"`; generated `build/dev/core/gen/ivs_stic_params.inc:31` carries `.access_gating_when_off = 3u`. |
| 8 | The generator refuses every value outside the closed set and names both accepted values | ✓ VERIFIED | `cmake/IvsSticTable.cmake:385-390`: `open-while-blank`→3, `grom-read-while-blank`→2, else `st_fail("value '${gating_off}' is not 'open-while-blank' or 'grom-read-while-blank' ...")`. `ctest -R '^stic-table$'` is inside the green gate. |
| 9 | The fix is content-agnostic: a second, different card number and byte pattern lands; no card/title/pattern is special-cased | ✓ VERIFIED | `stic.disc.gram-store-second-card` derives card 31 row 5 `$38FD`, backing 253, value `$002A` from the GRAM formula and asserts the same guard lands it. The core change is a latch/selector rule only. |
| 10 | `stic.window.gmem-edges` and `stic.blocked.gram-write` are re-derived with independent, parameter-relative rationale | ✓ VERIFIED | `tests/stic/stic_access.c:227-309` uses relations to `p->gmem_window_ticks` / `access_strobe_ticks`; blank limb proves landing below/at/after the close with counter 0, display-on limb proves block at the close with counter 1. No tick literal; no assertion relaxed. |
| 11 | D-88 (`grom-read-while-blank`) is recorded as subsumed; STIC-R20 and C94 record the selected policy | ✓ VERIFIED | `data/stic/rules.json` STIC-R20 statement names whole-frame blank graphics access and the strict alternate; `data/discrepancies.json` C94 `default_policy` is `open-while-blank` with the Phase 61 re-derived resolvers; `docs/video/diag-gram-1-derivation.md` section (g) states the subsumption. |
| 12 | G2 is strengthened to observe the store, not only the counter | ✓ VERIFIED | `tests/stic/stic_disc.c:620,665-704`: G2 writes stored register `$0018`; `sd_guard_g2` reads `r.regs[SD_G2_ADDR]` for both the shipped (backing 0, counter 1) and selector-0 (backing value, counter 0) limbs; `sd_guest.addr` drives the measure/replay so the sweep stays green. |
| 13 | The authored witness and its four controls (dropped, stall, wrong card, still gated) are registered in an existing suite with measured runtime | ✓ VERIFIED | `data/expected/diag-mutations-gram.ids` declares four distinct clauses; `data/expected/tests/runner-process.ids:201-204` registers them. Ran the suite: `ok 58 GRAM-DROPPED`, `59 GRAM-STALL`, `60 GRAM-WRONG-CARD`, `61 GRAM-STILL-GATED`; 43.95 s in the existing runner-process lane, no new CI lane or dependency. `diag-gram-1-pass` is registered `0 pass` and its `# expect-detail:` line is gone. |
| 14 | INV-2 and its duplicate top-of-clock replay state the same latch/selector rule and both state cases pass | ✓ VERIFIED | `machine_snapshot_restore.c:518-538` and `tests/state/state_restore.c:1168-1205` mirror the timeline. Ran `state.restore.invariants-hold-reachable` (23 programs, 411,075 boundaries, no INV-2 violation) and `state.restore.roundtrip-fixed-point` — both pass. Refusal rows for gate 0 closed, gate 3 open, cursor ahead/behind remain. |
| 15 | The policy is a pure function of machine time, the display latch and the event cursor; no host clock, filesystem, allocation or new dependency enters the core | ✓ VERIFIED | `ivs_stic_catch_up` reads only phase, frame index, event index, latch and the profile selector. No dependency or build-file change; the gate's purity/hygiene steps pass. |
| 16 | Every moved runner golden and snapshot literal is classified; only policy-explained rows move | ✓ VERIFIED | Diff shows three goldens moved only on `digest.mem`/`digest.composite`; `pkg-consumer.golden` moved on the same plus `stic.stic-state … gmem-window=0→1`. The profile diff touches only `stic.access_gating_when_off`'s value and prose, so only the STIC table body digest (which carries the selector) moves; `params-digest-sha256` and the snapshot literals were regenerated and `state.literal.params-digest` still rebuilds the preimage. No layout offset or section length moved. |
| 17 | The owner-local observation stays a lead with `evidence: none`; no commercial content, digest, capture or path; no dependency, release or claim change | ✓ VERIFIED | Derivation section (g) and every SUMMARY keep the lead at `evidence: none`; the only home-path edit is a redaction; the full gate reports `binaries-listed=0`, `rights-pinned=5/5`, `hygiene-files=3834`. |

**Score:** 17/17 truths verified

### Deferred Items

None within this phase's goal. GRAM-06 (digest-asserted benchmark and snapshot/digest checks with no determinism/performance regression) is the Phase 62 requirement, and Phase 62's Goal explicitly owns the deeper state reconciliation; the benchmark is green here but is not a Phase 61 must-have.

### Advisory (New Scope, Unevidenced)

None.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `core/src/stic/stic_events.c` | Single policy-bearing gate transition at REG_CLOSE/GMEM_CLOSE | ✓ VERIFIED | Exists, substantive, is the only writer of `mem.gate_open` via `ivs_memsys_set_gate_internal`. |
| `cmake/IvsSticTable.cmake` | Closed-set selector: `open-while-blank`→3, `grom-read-while-blank`→2, else refused | ✓ VERIFIED | Exists; refusal line names both values; generated include confirms 3. |
| `core/src/machine/machine_bus.c` | Counter and effect read `mem.gate_open`; counter-only bypass removed | ✓ VERIFIED | Reads the array; no local `open = 1` override. |
| `core/src/memmap/memsys.c` | Read and store paths through one explicit gate accessor | ✓ VERIFIED | `ivs_mm_gate_open` used at lines 218 and 310. |
| `core/src/stic/stic_params.h` | `IVS_STIC_OPEN_WHILE_BLANK` selector constant | ✓ VERIFIED | Defined as 3. |
| `data/profiles/intv-2609-ntsc-family-p1.json` | `stic.access_gating_when_off.value = open-while-blank` with decision/note | ✓ VERIFIED | Parses; value, decision and note present; C94 conflict retained. |
| `tests/stic/stic_access.c` | Re-derived gmem edges and blocked gram-write with display-on control | ✓ VERIFIED | Both limbs present; relations to profile parameters. |
| `tests/stic/stic_events.c` | Re-derived register/graphics edges and reset-cursor | ✓ VERIFIED | Display-on arm, blank arm, strict selector-2 arm. |
| `tests/stic/stic_disc.c` | Blank-lands/display-on-drops guard, non-vacuous judge, second card, G2 store observation | ✓ VERIFIED | Replays the guest's own arm; judge fails on the lands limb; card 31 case; G2 reads `$0018` backing. |
| `core/src/machine/machine_snapshot_restore.c` | Policy-aware INV-2 gate replay | ✓ VERIFIED | Consults restored latch and selector; comment matches behaviour. |
| `tests/state/state_restore.c` | Mirrored top-of-clock gate replay | ✓ VERIFIED | Captures the base latch; same rule; case passes. |
| `data/expected/ivsn-literals.ids` | Regenerated parameter digest and snapshot literals | ✓ VERIFIED | Values match the SUMMARY; state suite green. |
| `data/golden/*.digests` | Regenerated policy-moved goldens | ✓ VERIFIED | Three goldens move only on mem/composite. |
| `docs/video/diag-gram-1-derivation.md` | Section (g) post-fix re-derivation, D-88 subsumption, IN-01 withdrawal | ✓ VERIFIED | Present with arithmetic; WR-03/WR-04 repairs. |
| `docs/state/hidden-state-checklist.md` | New timeline rule, selector 0 test-only | ✓ VERIFIED | Row and narrative updated (including the strict selector condition). |
| `data/stic/rules.json`, `data/discrepancies.json`, `data/profile-dependents.json` | Policy records | ✓ VERIFIED | Parse; STIC-R20 and C94 state the selected policy. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `data/profiles/...json` | `core/src/stic/stic_params.h` | value → generated selector 3 → `IVS_STIC_OPEN_WHILE_BLANK` | ✓ WIRED | Generated include line 31 carries `= 3u`; `machine_stic_params` asserts the constant. |
| `core/src/stic/stic_events.c` | `core/src/memmap/memsys.c` | GMEM_CLOSE leaves `IVS_MEMSYS_GATE_GMEM` open while blank → store accessor sees it | ✓ WIRED | `stic_events.c:86-89` writes the flag; `memsys.c:310` consumes it. |
| `core/src/machine/machine_bus.c` | `core/src/memmap/memsys.c` | same `mem.gate_open[gate]` drives counter, effect and store | ✓ WIRED | `machine_bus.c:88`; store via `ivs_mm_gate_open`. |
| `data/expected/diag-mutations-gram.ids` | `tests/runner-process-tap.sh` | mutant loop judges the named first-failing clause | ✓ WIRED | All four mutants reported ok. |
| `data/scenarios/diag-gram-1-pass.ivss` | `data/expected/runner-scenarios.ids` | id row changes to `pass 0` | ✓ WIRED | Row present; scenario passes. |
| `docs/video/diag-gram-1-derivation.md` | `data/discrepancies.json`, `data/stic/rules.json` | same policy and D-88 subsumption | ✓ WIRED | Both records carry `open-while-blank` and the subsumption. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `machine_bus.c` | `open` | `mem.gate_open[gate]` after `ivs_stic_catch_up` | Yes — frame events write it | ✓ FLOWING |
| `memsys.c` read/store | `gate_open[gate]` | `ivs_mm_gate_open` | Yes | ✓ FLOWING |
| `diag-gram-1-pass` | `mem 38D0` backing | Guest store through the bus → GRAM backing | Yes — reads `0080` | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Blank-display out-of-window store lands | `build/dev/runner/ivs-run ... diag-gram-1-pass.ivss` | exit 0; `mem 38D0 == 0080`; pixel foreground | ✓ PASS |
| Display-on twin still drops | `build/dev/runner/ivs-run ... diag-gram-1-twin-drop.ivss` | exit 0; `0000` at 60,736, `FFFF` at 75,000, both pixels background | ✓ PASS |
| STIC suite (re-derived expectations) | `ctest --preset dev -R '^stic$'` | 1/1 passed | ✓ PASS |
| Machine suite (selector assertion) | `ctest --preset dev -R '^machine$'` | 1/1 passed | ✓ PASS |
| INV-2 reachability | `ivs_tests_state --only state.restore.invariants-hold-reachable` | ok; 411,075 boundaries, no violation | ✓ PASS |
| Top-of-clock replay | `ivs_tests_state --only state.restore.roundtrip-fixed-point` | ok | ✓ PASS |
| Witness + four controls | `IVS_TEST_OUT_DIR=... ctest -R '^runner-process$'` | 1/1 passed in 43.95 s; the four GRAM mutants ok | ✓ PASS |
| Full local gate | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420`, faults=238/238, gates=175 lines=524, goldens=29 | ✓ PASS |

### Probe Execution

Not applicable — the phase declares no probe scripts and is not a migration/tooling phase.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| GRAM-03 | 61-02 | Content-agnostic fix; second card number and byte pattern pass | ✓ SATISFIED | `stic.disc.gram-store-second-card` (card 31 row 5, `$38FD`, `$002A`) passes; core change is latch/selector only. |
| GRAM-04 | 61-02 | `stic.window.gmem-edges` and `stic.blocked.gram-write` re-derived with independent rationale; a control proves display-on out-of-window writes remain blocked | ✓ SATISFIED | Both cases re-derived with parameter relations and explicit display-on limbs; the twin scenario and `sd_guard_gram_store` armed limb are the end-to-end controls; the registered gate row was repointed to `stic.judge.disc-gram-store-dead` (review WR-01 closed). |
| GRAM-05 | 61-03, 61-04 | Authored witness and its four controls registered in an existing suite with measured runtime; no new CI lane or dependency | ✓ SATISFIED | `diag-gram-1-pass` registered pass 0; four mutants in `runner-process` (43.95 s); no build/lane/dependency change. |

No orphaned or unaccounted IDs: GRAM-01/02 are the completed Phase 60 requirements; GRAM-06 is mapped to Phase 62 by REQUIREMENTS.md and is explicitly outside this phase. All three Phase 61 IDs are declared in plan frontmatter and satisfied.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| — | — | None | — | No `TBD`/`FIXME`/`XXX`/`TODO` debt markers in modified implementation files; no stub returns, placeholder handlers or hardcoded-empty rendering paths introduced. The `$XXXX` grep hits in `IvsSticTable.cmake` are hex-word documentation, not debt markers. |

The two review warnings and three info items were closed in commit `ec9bece6` (repointed GRAM-04 to the store-observing judge, corrected both `stic.ids` comment blocks, sharpened the INV-2 and checklist prose, and corrected the stale D-88 comments).

### Human Verification Required

None. Every truth is backed by an executed automated check, and the owner-local BurgerTime observation is deliberately a lead with `evidence: none` under D61-07 rather than a required verification step.

### Gaps Summary

No gaps. The split gate is replaced by one effective gate (`mem.gate_open`) observed identically by the blocked-write counter, the access effect and the store; the `open-while-blank` policy value and profile field are present and selected; the display-on windows are provably unwidened; the fix is content-agnostic; INV-2 and its mirror agree; the goldens and literals moved only on the classified policy consequence; and the full local gate is green.

---

_Verified: 2026-12-09T22:15:00Z_
_Verifier: Claude (gsd-verifier)_
