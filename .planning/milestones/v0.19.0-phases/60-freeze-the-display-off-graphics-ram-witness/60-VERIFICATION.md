---
phase: 60-freeze-the-display-off-graphics-ram-witness
verified: 2026-12-09T23:20:00Z
status: passed
score: 5/5 roadmap success criteria verified (GRAM-01, GRAM-02 satisfied)
covered_files: [".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-01-PLAN.md", ".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-01-SUMMARY.md", ".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-02-PLAN.md", ".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-02-SUMMARY.md", ".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-03-PLAN.md", ".planning/phases/60-freeze-the-display-off-graphics-ram-witness/60-03-SUMMARY.md", "data/expected/diag-mutations-gram.ids", "data/expected/fixtures.ids", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/listings.ids", "data/expected/runner-scenarios.ids", "data/expected/tests/asm.ids", "data/expected/tests/pack.ids", "data/expected/tests/runner-process.ids", "data/expected/tests/stic.ids", "data/scenarios/diag-gram-1-pass.ivss", "data/scenarios/diag-gram-1-twin-drop.ivss", "docs/video/diag-gram-1-derivation.md", "fixtures/FX-diag-gram-1/diag-gram-1-twin.asm", "fixtures/FX-diag-gram-1/diag-gram-1-twin.listing.txt", "fixtures/FX-diag-gram-1/diag-gram-1.asm", "fixtures/FX-diag-gram-1/diag-gram-1.listing.txt", "fixtures/FX-diag-gram-1/manifest.json", "tests/runner-process-tap.sh", "tests/stic/stic_disc.c", "tools/pack/CMakeLists.txt"]
covered_digest: "v4:sha256:0adde9728e7985e3225a8915199927ee191771d10fd220c00425120377361f25"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 60: Freeze the Display-Off Graphics-RAM Witness Verification Report

**Phase Goal:** Freeze a project-authored witness that reproduces, on the old core, the dropped graphics-RAM write that hides playfield geometry: a GRAM card written while the display latch is clear and past the modeled graphics-memory window, with its expected backing and blocked-write counter frozen before any run and a display-on out-of-window twin control; or record a bounded no-reproduction.
**Verified:** 2026-12-09T23:20:00Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths (ROADMAP Success Criteria)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Committed project-authored diagnostic ROM + IVSS scenario + rights-clean manifest writes a GRAM card out-of-window display-off, strobes, draws a BACKTAB card; backing bytes and blocked-write counter frozen before the first run | ✓ VERIFIED | `fixtures/FX-diag-gram-1/{diag-gram-1.asm,diag-gram-1-twin.asm,.listing.txt,manifest.json}` exist and are project-authored; derivation commit `a06c9559` (16:52) precedes the first-run commit `6622f518` (17:00). Derivation freezes `mem 38D0 == 0080`, `blocked-write counter == 1`, pixels, `halted`, `mem 02F0 == 03C5`. All manifest digests recompute (asm `7438897…`, listing `f83e0dc…`, twin `7d5e553…`/`5bfb1b3…`, `LICENSE aeb83b5…`) |
| 2 | Display-on out-of-window twin control performs the same write with the display on, isolating the defect to display-off + out-of-window | ✓ VERIFIED | `data/scenarios/diag-gram-1-twin-drop.ivss` asserts `frame 0 displayed == yes` (line 23) and passes exit 0: `mem 38D0 == 0000` at 60,736; `FFFF` at 75,000; both pixels background; halt/marker present. The vacuous-control defect (CR-01) is closed in the committed file by `90c93b8d` |
| 3 | On the old core the raw frame and a `mem` observation show the card absent and the drop recorded at the split gate (mechanism, not only symptom) | ✓ VERIFIED | Positive scenario exits 10 guest-fail with `assert=1 line=19 mem 38D0 == 0080 got 0000` at 60,736 ticks. In-process `stic.disc.gram-store` (ok 113) records shipped both-drop (backing `0x0000`, blocked 1) AND the open-while-blank divergence (counter 0, store still `0x0000`) — the D60-08 mechanism |
| 4 | First disagreeing layer recorded in order: gate state, blocked-write counter, GRAM word, row latch, rendered pixel | ✓ VERIFIED | `docs/video/diag-gram-1-derivation.md` §(d) and §(f) name the order and identify the GRAM word as the first runner-observable disagreement |
| 5 | Owner-local observation recorded as a lead with `evidence: none`, never project evidence | ✓ VERIFIED | Derivation §(e) records counts/flags only, names no title, no bytes/digests/captures/paths; explicitly `evidence: none` per D60-09 |

**Score:** 5/5 roadmap success criteria verified; GRAM-01 and GRAM-02 satisfied.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `fixtures/FX-diag-gram-1/diag-gram-1.asm` | Positive guest (contract 1, $38D0=$0080 frame 0, $0020+$0200=$08D1 frame 1, marker, HLT+TSTR) | ✓ VERIFIED | Headers present (`# id/kind/profile/window/entry/stack`); assembles; listing regenerates byte-identically (asm suite green) |
| `fixtures/FX-diag-gram-1/diag-gram-1-twin.asm` | Display-on twin, extra frame-0 strobe | ✓ VERIFIED | Same headers; assembles; listing byte-identical |
| `fixtures/FX-diag-gram-1/diag-gram-1.listing.txt`, `diag-gram-1-twin.listing.txt` | Committed, regenerable listings | ✓ VERIFIED | `ctest -R '^asm$'` green; `pack` green; digests match manifest |
| `fixtures/FX-diag-gram-1/manifest.json` | Rights-clean recipe (original-source, ivs_asm+ivs_pack, digests, MIT, author-attested, release-allowed) | ✓ VERIFIED | All digests recompute; `redistributable: yes`; `allowed_use [local-test, ci, repo, release]`; `derived_from: []` |
| `docs/video/diag-gram-1-derivation.md` | Frozen expectations + layer order, committed before first run | ✓ VERIFIED | Contains all frozen literals; commit `a06c9559` predates the run commit `6622f518` |
| `data/scenarios/diag-gram-1-pass.ivss` | Positive scenario with both stops + halted stop + asserts | ✓ VERIFIED | Exits 10 guest-fail with the pinned expect-detail |
| `data/scenarios/diag-gram-1-twin-drop.ivss` | Display-on twin with drop-pole asserts | ✓ VERIFIED | Exit 0, all 8 asserts pass |
| `data/expected/diag-mutations-gram.ids` | Three mutation controls, explicit from-words | ✓ VERIFIED | From-words 500E=0080, 5016=0020, 5019=00D1 match `ivs_pack --dump-words`; all three mutants green (`ok 58/59/60`) |
| `tests/stic/stic_disc.c` | `stic.disc.gram-store` + dead stand-in judge | ✓ VERIFIED | `ok 113 stic.disc.gram-store`, `ok 114 stic.judge.disc-gram-store-dead`; reads `mem.gram[]` and `blocked_writes` |
| `tools/pack/CMakeLists.txt` | Two IVSC rules wired into `ivs_images` | ✓ VERIFIED | `IVS_DIAG_GRAM_1_*` and `IVS_DIAG_GRAM_1_TWIN_*` rules; both in the `ivs_images ALL` dependency list |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `diag-gram-1.listing.txt` | `tools/pack/CMakeLists.txt` | `ivs_pack --ivsc` rule in `ivs_images` | ✓ WIRED | Both image rules present; clean build produces both IVSCs |
| `data/expected/fixtures.ids` | `manifest.json` | `FX-diag-gram-1` row | ✓ WIRED | Line 15 |
| `data/expected/listings.ids` | both listings | cart rows | ✓ WIRED | Lines 12-13 |
| `data/expected/diag-mutations-gram.ids` | `tests/runner-process-tap.sh` | sibling mutant loop calling `run_mutant` | ✓ WIRED | Lines 1564-1601; ids `runner-process.mutant.GRAM-*` green |
| `tests/stic/stic_disc.c` | `core/src/memmap/memsys.c` / `machine_bus.c` | store path vs counter path | ✓ WIRED | Guard reads raw backing + counter; divergence observed |

### Data-Flow Trace (Level 4)

Not applicable in the renderer sense — this phase freezes a diagnostic witness whose outputs are asserted memory/flag values, verified directly by the runner and the in-process case, not a UI data flow.

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Positive witness reproduces the drop | `build/dev/runner/ivs-run --content-dir build/dev/images data/scenarios/diag-gram-1-pass.ivss` | exit 10, `assert=1 line=19 mem 38D0 == 0080 got 0000` | ✓ PASS |
| Display-on twin passes with drop poles | `... diag-gram-1-twin-drop.ivss` | exit 0; mem 0000/FFFF; frame 0+1 displayed; pixels 0/0; halted | ✓ PASS |
| In-process stored-word + counter | `ctest -R '^stic$'` | `ok 113`, `ok 114` | ✓ PASS |
| Runner scenarios + mutants | `ctest -R '^runner-process$'` | 53.6 s, pass; scenarios `ok 39/40`, mutants `ok 58/59/60` | ✓ PASS |
| Listing regeneration | `ctest -R '^(asm|pack)$'` | both pass | ✓ PASS |
| Full gate | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420` | ✓ PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| GRAM-01 | 60-01, 60-02 | Project-authored guest writes out-of-window display-off, strobes, references card; fails old core, passes on fix | ✓ SATISFIED | Positive guest + scenario committed, rights-clean, exits 10 on old core (fix pass is Phase 61's contract) |
| GRAM-02 | 60-01, 60-02, 60-03 | First disagreeing layer recorded in order; bounded no-reproduction if it passes | ✓ SATISFIED | Layer order in derivation §(d)/§(f); Exit A reproduced (not Exit B); in-process counter/store divergence recorded |

No orphaned requirement IDs: REQUIREMENTS.md maps exactly GRAM-01 and GRAM-02 to Phase 60, both claimed by plans and satisfied.

### Anti-Patterns Found

No blockers or debt markers (`TBD`/`FIXME`/`XXX`) in phase-modified files; the `mktemp …XXXXXX` hits in `runner-process-tap.sh` are tmpdir templates, not debt markers.

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `docs/video/diag-gram-1-derivation.md` | 149 | §(d) item 1 still says store stamp "tick 18,344" while §(b)/§(c)/§(f) use 18,392 (review WR-04) | ⚠️ Warning | Documentation inconsistency; asserted values unaffected (scenarios assert gate-boundary ticks 60,736/75,000, not these stamps) |
| `docs/video/diag-gram-1-derivation.md` | 91-107 | Timing table has unexplained ~8-cycle gaps; not fully recomputable from stated cycle rules (WR-04) | ⚠️ Warning | Undermines the document's "hand-derived/recomputable" claim, but the frozen expectation values are correct and margins are thousands of ticks |
| `docs/video/diag-gram-1-derivation.md` | 134,154,198 | Says the counter is read through `ivs_machine_stic_state`, while `stic_disc.c` reads `im->stic.blocked_writes` and `im->mem.gram[]` directly (WR-03) | ⚠️ Warning | Same value as the public state seam (`machine_inspect.c:141`), but the derivation misdescribes the measurement seam |
| `docs/video/diag-gram-1-derivation.md` | 128 | Parenthetical "both gates open" at 60,736 is inaccurate — only the graphics-memory gate is open (IN-01) | ℹ️ Info | Cosmetic; the assert itself is correct |

These are documentation-accuracy warnings in the oracle document. They do not fail any must-have truth: the frozen expectation values, the Exit A determination, and every asserted behavior are verified against the running code. They are recorded here so Phase 61 (which will lean on this derivation) repairs the text rather than treating the numbers as authoritative.

### Human Verification Required

None. Every claim in this phase is deterministic and machine-asserted (runner exits, `assert mem`/`pixel`/`displayed`, in-process case). The owner-local BurgerTime lead is `evidence: none` and is not project evidence; nothing in the phase depends on it. No visual, real-time, or external-service judgment is required to accept the phase goal.

### Gaps Summary

No gaps. The phase took Exit A: the project-authored display-off out-of-window GRAM write is dropped on the old core, reproduced deterministically by the committed positive scenario (`mem 38D0 == 0080 got 0000` at 60,736 ticks), while the display-on twin passes with the drop poles. The in-process `stic.disc.gram-store` records the counter/store divergence (shipped: both drop; open-while-blank alternate: counter open, store still drops), and its dead stand-in judge proves the guard is non-vacuous. The three named mutant controls are wired into runner-process and each first-fails the clause named in its row for Exit A. No core, profile, or policy change landed (the diff since the phase began touches only fixtures, docs, scenarios, inventories, tests, and the pack CMake rules). The frozen derivation was committed (a06c9559) before the first run (6622f518). Remaining items are non-blocking documentation-accuracy warnings in the derivation (WR-03/WR-04/IN-01), which do not affect the frozen values or the reproduced behavior.

---

_Verified: 2026-12-09T23:20:00Z_
_Verifier: Claude (gsd-verifier)_
