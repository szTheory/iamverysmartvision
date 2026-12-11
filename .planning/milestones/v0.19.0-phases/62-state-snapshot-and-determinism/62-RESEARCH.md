# Phase 62: State, Snapshot and Determinism - Research

**Researched:** 2026-12-09
**Domain:** C17 / CMake / CTest test-only evidence extension in an existing emulator (`iamverysmartvision`)
**Confidence:** HIGH (all code structure, API signatures, field names, line ranges and ledger formats were read from source this session; the fan-out decisions in CONTEXT.md are locked input)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

#### INV-2 and snapshot round-trip
- Extend the existing `state.restore.roundtrip-fixed-point` case (do not add a new id). At the `SU_BOOT_UNITS` (5000, ~173,352 ticks) cut, assert before save: `access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK`, `stic.display_latch == 0`, `stic.event_index` past the frame's `IVS_STIC_EV_GMEM_CLOSE`, and `mem.gate_open[IVS_MEMSYS_GATE_GMEM] == 1`. After restore assert the target again holds `gate_open[GMEM] == 1` and `display_latch == 0`; the existing whole-instance + nine-digest comparison and 400-unit continuation already prove equality with the uninterrupted run.
- Add an inline same-judge must-fail on that same cut snapshot: copy it, write `mem.gate_open[2] = 0`, reseal, and require `ivs_machine_snapshot_restore` to refuse with `IVS_E_MALFORMED` and reason 79. This is the old unconditional-close state refused by the corrected INV-2 through the public API.
- Do not edit `machine_snapshot_restore.c` or redo `state.restore.invariants-hold-reachable`; Phase 61-02 already corrected both the event replay and the top-of-clock mirror. Add the optional display-on discrimination guard (`HP-FRAME-MID`, latch 1) only if it stays a few lines.

#### Digest, golden and benchmark verification
- Treat criterion 2 as verification-and-record only: no literal or golden regeneration, no new digest machinery. Phase 61-04 regenerated every moved value and the gate is green.
- Record the existing non-vacuity chain for `mem.gate_open`: `machine.digest.coverage` (every instance byte in exactly one hashed row), `machine.digest.sensitivity-mem` (mutating each MEM row moves the MEM digest; the named fault `DIGEST_SKIPS_RAM` makes it the must-fail id), `state.sweep.row-omission` (the row at `HP-RESETPEND` diverges behaviourally), and the schema pin in `data/state/schema.literal.txt`.
- Run and record: `ctest --preset dev -R '^(state|machine|bench)$'`, the same under `release`, `ivs-bench --verify-only` in both presets, and `sh tools/gate.sh`. Record the determinism ids `state.cut.fixed-point-and-canonical`, `state.cut.slicing-independent`, `state.save.canonical-stream-literal`, `state.restore.poisoned-target-equals-source`, `state.cut.cpu-points`/`stic-points`/`device-points`, `machine.digest.stepped-literals`, `machine.digest.cpu-images-unchanged`, `run.slice.*`, `run.diag.slice`, `run.diag.repeat`, plus the `golden` step's dev-vs-release byte equality.
- Performance evidence is one informational measured release `ivs-bench` run against the committed `data/bench/baseline-darwin-arm64.tsv`, labelled non-idle. Do not commit a new baseline, threshold or comparator; restate Phase 61's O(1) argument (policy applied once per frame at `REG_CLOSE`/`GMEM_CLOSE`, per-access path still one array lookup).

#### Liveness stand-in (old unconditional close)
- Add `stic.judge.disc-gram-store-old-close` to `tests/stic/stic_disc.c`. It runs the same authored GRAM witness as `stic.disc.gram-store` (`sd_prog_gram_store_to` with the same value/address) under a stack copy of the generated STIC row with `access_gating_when_off = IVS_STIC_BLANK_GROM_READ` (selector 2). Selector 2 is the exact pre-Phase-61 shipped policy and closes the graphics gate at `GMEM_CLOSE` as the removed unconditional close did.
- Assertions: the witness stores exactly once at a measured stamp `> gmem_window_ticks` and `< frame_ticks`; under selector 2 `word == 0` and `blocked == 1`; report `judge-vacuous` if the old-close limb still lands (`word == value && blocked == 0`), and `judge-wrong-reason` for any other outcome. Optionally observe the shipped selector-3 limb in the same function so the contrast is local.
- Register the id in `data/expected/tests/stic.ids`. When GRAM-06 is marked Complete, add `stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06` to `data/expected/important-gates.ids` and move `lines` 524 -> 525 in `data/expected/important-gates-count.ids` (`gates` stays 175). No new named fault and no new CI lane.

#### Shared constants (frame length and GRAM base)
- Add `machine.stic.params.shared-constants` to `tests/machine/machine_stic_params.c` and register it in `data/expected/tests/machine.ids`. Derive the frame length from the registry primitives, not from `sp->frame_ticks`: `F = ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame` via `ivs_profile_get(0)`, assert `F == 59736` and `p->frame_ticks == F`. Derive the GRAM base by scanning the read view with `ivs_memsys_describe` for the first address whose `phys == IVS_MEMSYS_PHYS_GRAM`, and assert `0x3800`. The not-found fallback is the negative control.
- Derive the duplicated input literals where the diff stays bounded: replace `SC_FRAME` with a `sc_frame_ticks()` helper (refactor the `sc_ends[]` static initializer to frames/ticks), define `VM_F` from the profile's `frame_ticks`, replace `VF_GRAM_BASE` and the raw `0x3800` guest addresses with a `vf_gram_base()` helper, consolidate the per-file `59736` macros onto `VM_F`, and make `HARNESS_FPS_DEN` equal `HARNESS_NOMINAL_FRAME_TICKS`.
- Record as deliberate, with a one-line reason each: the state boundary-probe ticks (`59735`/`59736`/`119472`), the `video_delay`/`video_slot` assertion literals (tripwires), the hand-written memmap expected table (it judges the generated decode), the STIC opcode words (the test's independent oracle), and the runner/installed-consumer/psg/run literals that already carry their own derivations. If the bounded derivation grows past the named sites, the planner may stop at the one new check plus the deliberate-literal record; the one check is mandatory.

#### Scope, rights and registration
- Test-only change. No core behavior change, no new dependency, no new CI lane, no host clock, no claim, release or package change, and no title-derived expectation.
- Do not re-bless a golden without an independent expectation. GRAM-06 is marked Complete only after all the evidence above is green in the same change.
- The owner-local BurgerTime observation stays a lead with `evidence: none`.

### Claude's Discretion
- Exact internal structure of the `sc_frame_ticks()` / `sc_ends[]` refactor (frames-plus-tail vs. another representation), as long as the derived values equal the current constants and the static initializer compiles.
- Whether to add the optional `HP-FRAME-MID` display-on discrimination guard, subject to staying a few lines.
- Whether the bounded input-literal derivations (VM_F, VF_GRAM_BASE, per-file 59736 macros, HARNESS_FPS_DEN) all land in this phase; the one mandatory new check may stand alone if the diff grows too far.

### Deferred Ideas (OUT OF SCOPE)
- Flicker classification, the display-on out-of-window census and core-vs-host delivery belong to Phase 63.
- The owner checkpoint D-110 (re-run BurgerTime on the installed post-fix core) stays a lead with `evidence: none`.
- A dedicated selector-2 blank-GROM-read test is a residual gap; it is unchanged old behavior and out of GRAM-06 scope.
- Consolidating every remaining `59736` literal outside the named sites, if the bounded derivation is chosen.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| GRAM-06 | The digest-asserted benchmark and the snapshot/digest checks pass; no determinism or performance regression. | The snapshot round-trip gate-open guard + inline INV-2 must-fail (structured below) prove snapshot equality with the fix's added `mem.gate_open` state; the liveness stand-in (`stic.judge.disc-gram-store-old-close`) makes the fix non-vacuous; `machine.stic.params.shared-constants` removes the duplicated literals; and the verification-and-record command set below re-runs the digest-asserted benchmark, cut/slice determinism ids and the full gate with no golden regeneration. |

## Summary

Phase 62 is a test-only evidence phase over a green Phase 61 gate. It adds no core behavior: it extends the existing snapshot round-trip case with an explicit gate-open guard and an inline INV-2 must-fail, adds one STIC liveness judge that pins the removed unconditional close, and adds one machine-suite derivation check for the duplicated frame-length and GRAM-base literals. Everything else is verification-and-record: the Phase 61-04 regenerated literals/goldens are inputs, not to be re-blessed.

The three touch points are narrow and already have their machinery in place. `rs_roundtrip_fixed_point` (`tests/state/state_restore.c:1269`) already runs the `SU_BOOT_UNITS` blank cut; `sd_prog_gram_store_to` / `sd_observe_gram_store` (`tests/stic/stic_disc.c:1319`, `:1375`) already replay the GRAM witness under a stack-copied row; `msp_unit_conversion` (`tests/machine/machine_stic_params.c:40`) already derives the frame length from the registry primitives. The work is composing these into three new assertions plus the exact same-commit ledger moves.

**Primary recommendation:** implement the three named checks exactly as CONTEXT locks them, register the ids and the important-gates row in the same commit as the `GRAM-06` Complete flip, and run the full verification set (dev + release + bench verify-only + measured release + `sh tools/gate.sh`) with zero golden/literal regeneration.

## Architectural Responsibility Map

This is a single-tier C test-build change; the table names where each capability's evidence lives, for planner task placement.

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Snapshot round-trip gate-open guard + INV-2 must-fail | Test source (`tests/state/state_restore.c`) | Core API (`ivs_machine_snapshot_restore`, `ivs_snap_inv2`) | The invariant is enforced in core; the test observes it through the public restore call |
| Old-close liveness judge | Test source (`tests/stic/stic_disc.c`) + `data/expected/tests/stic.ids` | Generated STIC row (stack copy) | The policy is a generated table value; the test perturbs a copy, never the shipped row |
| Shared-constant derivation | Test source (`tests/machine/machine_stic_params.c`) | Registry (`ivs_profile_get`) + generated memmap decode (`ivs_memsys_describe`) | The test derives from the two independent sources the core also reads |
| Determinism/golden/bench record | CTest presets + `ivs-bench` + `tools/gate.sh` | `data/bench/baseline-darwin-arm64.tsv` | No code; the evidence is the recorded run output |

## Standard Stack

This phase installs nothing and adds no dependency. The entire stack is the existing project build.

### Core (existing, unchanged)
| Tool | Version (from repo) | Purpose |
|------|---------------------|---------|
| C17 + CMake presets `dev`/`release` | repo `CMakePresets.json` (base/dev/release; dev/release build+test presets) | Build and test |
| CTest | CMake-bundled | Suite runner (`add_test(NAME machine/stic/state/bench …)` in `tests/CMakeLists.txt:133,322,447,732`) |
| `ivs_tests_stic`, `ivs_tests_machine`, `ivs_tests_state` | build-tree binaries (`build/dev/tests/`) | Per-suite executables; `--only <id>` runs one case |
| `ivs-bench` | `build/dev/tools/bench/ivs-bench` (also `build/release/...`) | Digest-asserted benchmark; `--verify-only` verifies against the committed golden before timing |
| `tools/gate.sh` | repo | The full local fast gate (`steps=38`, `controls=420`, `faults=238`, `goldens=29`, `gates=175 lines=524` at Phase 61 end) |

### Supporting
| Asset | Path | Purpose |
|-------|------|---------|
| Committed benchmark baseline | `data/bench/baseline-darwin-arm64.tsv` | One informational measured run is compared to it; never an assertion |
| Workload table / goldens | `data/bench/workloads.tsv`, `data/golden/*.digests` | `ivs-bench --verify-only` verifies each workload's digest |
| Content dir for bench | `build/dev/images` (dev), `build/release/images` (release) — set as `IVS_IMAGES_DIR` | Passed as `--content-dir` |

### Package Legitimacy Audit
Not applicable — no external package, library or dependency is added or changed. The phase is test-source + ledger edits only (`[VERIFIED: repo tree, no package installs]`).

**Installation:** none.

## Architecture Patterns

### Exact code structure and line ranges the phase touches (read this session)

**`tests/state/state_restore.c`**
- `rs_roundtrip_fixed_point` — `:1269-1318`. Cuts array `:1271` (`{0u, 1u, 100u, 3333u, SU_BOOT_UNITS, 9999u}`), builds `src`/`dst` with `su_boot_stepped`, snapshots `s1` `:1289`, and has the `cuts[c] == SU_BOOT_UNITS` literal check at `:1293-1296`. Whole-instance compare `rs_same_instance` `:1305,:1308,:1311`; the 400-unit continuation `:1310`.
- `rs_roundtrip_top_of_clock` — `:1142-1262`; already reads `((const struct ivs_machine *)src.m)->stic.display_latch` (`:1168`) and mirrors INV-2 for `REG_CLOSE`/`GMEM_CLOSE` (`:1190-1204`).
- `rs_snap_put` — `:1122-1133`; writes a big-endian value into a STATE row of a snapshot buffer at the position `su_row_pos` gives. Use `rs_snap_put(buf, "mem.gate_open", IVS_MEMSYS_GATE_GMEM, 1u, 0u)` to flip gate 2 (the top-of-clock code already calls it with width `1u` per gate element, `:1217-1220`).
- `rs_same_instance` — `:1106-1118` (9 digests + whole byte compare).
- Case table entry — `:1775` (`state.restore.roundtrip-fixed-point`); no id changes.

**`tests/state/state_util.h` / `.c`**
- `SU_BOOT_UNITS 5000u` — `state_util.h:20`; `SU_BOOT_WORDS 23u` `:19`.
- `SU_IMG_*` `:24-27`; `su_boot_new` `:31`; `su_boot_stepped` `:34`.
- `su_reseal(uint8_t *snap, size_t n)` — `state_util.h:82`; impl `state_util.c:141-144` (recomputes the SHA-256 trailer).
- `SC_FRAME 59736u` — `state_util.h:208`. Used at `state_progs.c:137-153` (static initializer), `state_fuzz.c:2078,2080,2086-2088`, `state_cut.c:181`.
- `sc_end` / `sc_ends[]` / `sc_cut_end` — `state_progs.c:130-165`. **`sc_ends[]` is a `static const` initializer (`:135`) — a function call cannot be used there; this is the refactor's one structural constraint.**

**`tests/stic/stic_disc.c`**
- GRAM constants and witness `sd_prog_gram_store_to` — `:1296-1326` (`SD_GRAM_STORE_ADDR 0x38D0u`, `SD_GRAM_STORE_INDEX (26*8)`, `SD_GRAM_STORE_VALUE 0x0080u`, `SD_GRAM_STORE_DELAY 300u`).
- `sd_measure` / `sd_measure_at` (stamp composition) — `:153-206`; `sd_hits` `:135-141`.
- `sd_replay_one` — `:226-243`; `sd_replay` `:249-259`.
- `sd_gram_obs { uint16_t word; uint32_t blocked; }` — `:1343-1346`.
- `sd_observe_gram_store(q, h, store_addr, store_value, store_index, inject_arm, o)` — `:1375-1398`; `q` is the stack-copied row used by the bus wrapper.
- `sd_guard_gram_store(...)` — `:1408-1441`; positive case `sd_gram_store_case` `:1486-1489`; the existing dead judge `sd_judge_gram_store_dead` `:1505-1527`.
- Row-copy precedents: `sd_row_wide` `:67-85` (copies `*q = *p`, moves one field), `sd_row_gating_open` `:643-647`, `sd_cell` `:1058-1097`.
- Case table — `:1531-1549`; append the new id there.

**`tests/machine/machine_stic_params.c`**
- Includes already in scope: `"ivs/ivs.h"`, `"ivs/ivs_machine.h"`, `"memmap/memsys.h"`, `"stic/stic_params.h"` — `:14-19`. So `ivs_profile_get`, `ivs_memsys_describe`, `IVS_MEMSYS_PHYS_GRAM`, `IVS_MEMSYS_VIEW_R`, `IVS_STIC_OPEN_WHILE_BLANK` are all available.
- `msp_unit_conversion` — `:40-69`; already computes `frame = tpc * cpu_cycles_per_scanline * scanlines_per_frame` (`:55`) and asserts `p->frame_ticks == frame` (`:57`). The new check generalises this to a literal `59736` and a GRAM-base scan.
- Case table — `:252-261`; append the new id.

**`tests/video/video_cases.h`** — `VF_GRAM_BASE 0x3800u` `:157`; `VM_F 59736u` `:193`; `VM_TOTAL (3u * VM_F + 4000u)` `:194`. `VM_F` is used only in runtime expressions (`video_delay.c:331,423,432,434`; `video_mob.c:885,895,897,965,968`), never a static initializer. Raw `0x3800` guest addresses also appear at `video_mob.c:923` and `video_collision.c:169,774`.

**Per-file `59736` macros (bounded-derivation candidates):** `video_stop.c:14` `VT_E`; `video_collision.c:18` `VK_F`; `video_cstack.c:23` `VCS_E0`; `video_slice.c:14` `VS_F`; `video_buffers.c:14` `VB_F`; `video_fgbg.c:23` `VF_E0`; `run_stub2.c:57` `RS2_FRAME_TICKS`; `run_diag_stic.c:53` `DS_E0`; `run_info.c:64` `RI_NOMINAL_FRAME_TICKS`. Each was checked: used only in runtime expressions/checks, not array sizes or static initializers.

**`tests/host/ivs_host_harness.c`** — `HARNESS_NOMINAL_FRAME_TICKS 59736u` `:70`, `HARNESS_FPS_DEN 59736u` `:74`. This file **dlopens the shim and is not linked against the core** (`:57-60` comment), so it cannot call `ivs_profile_get`; the correct local move is `#define HARNESS_FPS_DEN HARNESS_NOMINAL_FRAME_TICKS`, and the `59736` stays a deliberate literal whose derivation is stated field-for-field at `:63`.

### API signatures and field names (verified this session)

- `const ivs_profile_desc *ivs_profile_get(uint32_t index)` — `core/src/memmap/memsys.h:213`.
- `ivs_profile_desc` fields used: `uint16_t ticks_per_cpu_cycle`, `uint16_t cpu_cycles_per_scanline`, `uint16_t scanlines_per_frame` — `memsys.h:178,186,187` (`[VERIFIED: core/src/memmap/memsys.h:178-187]`, verbatim quote below).
- `const ivs_stic_params *ivs_stic_params_get(uint32_t profile)` — `stic_params.h:179`; fields `uint32_t frame_ticks` (`:59`), `uint32_t gmem_window_ticks` (`:65`), `uint32_t access_gating_when_off` (`:106`).
- Selectors: `#define IVS_STIC_BLANK_GROM_READ 2u` and `#define IVS_STIC_OPEN_WHILE_BLANK 3u` — `stic_params.h:24-25`.
- `int ivs_memsys_describe(uint32_t profile, uint32_t view, uint16_t addr, ivs_memsys_desc *out)` — `memsys.h:297`. `ivs_memsys_desc { const char *phys_name; uint8_t phys; uint8_t device; uint8_t impl; uint8_t gate; uint16_t mirror_words; uint16_t reserved; }` — `memsys.h:201-209`.
- `#define IVS_MEMSYS_PHYS_GRAM 7u` — `memsys.h:94`; `#define IVS_MEMSYS_VIEW_R 1u` — `memsys.h:97`; `#define IVS_MEMSYS_GATE_GMEM 2u` — `memsys.h:79`.
- `IVS_API ivs_status ivs_machine_snapshot_restore(ivs_machine *m, const uint8_t *buf, uint64_t len, ivs_snapshot_report *rep)` — `core/include/ivs/ivs_state.h:201`.
- `#define IVS_REASON_SNAP_INVARIANT 79u` (MALFORMED) — `ivs_state.h:72`; `ivs_snapshot_report.reason` is `uint32_t` at struct offset 4 — `ivs_state.h:93-94`.
- `struct ivs_machine` exposes `mem.gate_open[4]` and `stic.display_latch`, `stic.event_index`; `mem.gate_open` is `uint8_t[4]` by gate (`memsys.h:112`).

### Verbatim discrete-value quotes (source-of-truth, read this session)

> `core/src/memmap/memsys.h:178` — `uint16_t ticks_per_cpu_cycle; /* master ticks per CPU cycle (D2, plan 03-12); nonzero */`
> `core/src/memmap/memsys.h:186` — `uint16_t scanlines_per_frame;     /* nominal frame timebase (D-06, D-09, plan 04-09); nonzero */`
> `core/src/memmap/memsys.h:187` — `uint16_t cpu_cycles_per_scanline; /* nominal; nonzero; never a frame event */`
> `core/src/memmap/memsys.h:94` — `#define IVS_MEMSYS_PHYS_GRAM 7u`
> `core/src/memmap/memsys.h:97` — `#define IVS_MEMSYS_VIEW_R 1u`
> `core/src/memmap/memsys.h:79` — `#define IVS_MEMSYS_GATE_GMEM 2u`
> `core/src/stic/stic_params.h:24` — `#define IVS_STIC_BLANK_GROM_READ 2u /* stic.access_gating_when_off: grom-read-while-blank (the strict historical policy) */`
> `core/src/stic/stic_params.h:25` — `#define IVS_STIC_OPEN_WHILE_BLANK 3u /* stic.access_gating_when_off: open-while-blank (the shipped policy; the graphics gate stays open for a frame whose display latch is clear) */`
> `core/include/ivs/ivs_state.h:72` — `#define IVS_REASON_SNAP_INVARIANT 79u            /* MALFORMED: a derived invariant of the state does not hold */`

### Pattern 1: gate decision is post-catch-up, timeline-owned: this is why the judge works

`ivs_machine_bus` (`core/src/machine/machine_bus.c:81-99`) stamps the access, calls `ivs_stic_catch_up(c->stic, &c->m->stic, &c->m->mem, at, …)` at the access stamp (`:85`), then reads `c->m->mem.gate_open[gate]` (`:88`). "The gate decision is one value, `mem.gate_open[gate]` after catch-up: the timeline is its only owner" (`:33-34`). Therefore replaying the recorded GRAM store at its own stamp under a selector-2 copy of the row makes `GMEM_CLOSE` fire first and close the graphics gate — the store drops and counts. Under selector 3 the gate stays open and the store lands. This is exactly the `stic.judge.disc-gram-store-old-close` mechanism; no new machinery is needed.

### Pattern 2: a guard must show both limbs (non-vacuity)

The project rule (AGENTS.md; CONTEXT "Established Patterns"): every equivalence/round-trip check gets a liveness guard and a committed stand-in proving the guard can fail. Phase 62's stand-in is the selector-2 replay: if the old close ever lands the store (`word == value && blocked == 0`), the judge reports `judge-vacuous`; any other unexpected outcome is `judge-wrong-reason`.

### Anti-Patterns to Avoid
- **Re-blessing a golden:** do not touch `data/expected/ivsn-literals.ids`, `data/golden/*.digests`, `data/stic/rules.json` or `data/profile-dependents.json`. Phase 61-04 is the last regeneration; Phase 62 is verification-and-record (CONTEXT locked).
- **Editing the shipped generated STIC row:** the judge must stack-copy it (`*q = *p; q->access_gating_when_off = 2u;`), like `sd_row_gating_open`. Editing the profile/global makes the matrix unreproducible.
- **Circular derivation:** do not derive the frame length from `sp->frame_ticks`; derive from `ivs_profile_get(0)` primitives. Deriving from the generator output is circular (CONTEXT locked).
- **Function call in a static initializer:** `sc_ends[]` is `static const`; `sc_frame_ticks()` cannot appear there.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Defining the old-close state | A new policy field or a test-only selector | `q->access_gating_when_off = IVS_STIC_BLANK_GROM_READ` (2) on a stack copy | Selector 2 *is* the exact pre-Phase-61 shipped policy (`stic_params.h:24`) |
| Recomputing a snapshot trailer after mutating a byte | A local SHA-256 | `su_reseal(buf, n)` | One implementation; `state_util.c:141` |
| Finding the GRAM base | A hardcoded `0x3800` in the new check | Scan `ivs_memsys_describe(0, IVS_MEMSYS_VIEW_R, addr, &d)` for `d.phys == IVS_MEMSYS_PHYS_GRAM` | It judges the generated decode independently |
| Deriving the frame length | A copy of `59736` in the new check | `ivs_profile_get(0)` primitives | Independent of the STIC generator |
| Writing the invariant-refusal expectation | A bespoke check | Public `ivs_machine_snapshot_restore` + `rep.reason == IVS_REASON_SNAP_INVARIANT` | The invariant is enforced in core, observed through the API |

## Common Pitfalls

### Pitfall 1: `sc_ends[]` is a static initializer
**What goes wrong:** replacing `SC_FRAME` with a function call inside `sc_ends[]` fails to compile ("initializer element is not constant").
**Why:** `static const sc_end sc_ends[]` at `state_progs.c:135`.
**How to avoid:** change `sc_end` to store a frame multiplier plus a tail (e.g. `{ "HP-STEAL-A", 4u, 0u }`, `{ "HP-SDBD", 0u, 1000u }`, `{ "HP-HLT", 1u, 10264u }`) and compute `frames * sc_frame_ticks() + tail` in `sc_cut_end` (`state_progs.c:156-165`). Current values: `4*59736`, `2*59736`, `HP-SDBD 1000`, `HP-HLT/HP-HALTED 70000 = 1*59736+10264`, `HP-FAULTED 1540`.
**Warning signs:** a compile error at the initializer; or values drifting from the current literals.

### Pitfall 2: the bench content dir differs per preset
**What goes wrong:** running `ivs-bench` with the wrong `--content-dir` refuses workloads/exit 14.
**How to avoid:** dev → `--content-dir build/dev/images`; release → `--content-dir build/release/images` (the CTest bench passes `IVS_IMAGES_DIR`, `tests/CMakeLists.txt:733`). `--root` defaults to cwd; pass `.` explicitly.
**Warning signs:** `ivs-bench:` one-line stderr, exit 14/15.

### Pitfall 3: adding a test id without the same-commit ledger move
**What goes wrong:** `faults-verdict.sh` requires each fault's per-suite result file to list *exactly* the ids of `data/expected/tests/<suite>.ids` (`tools/check/steps/faults-verdict.sh:14-15,53-54`). `tests-inventory.sh` derives `tests-expected` from the same files. Adding a case to the binary without adding its id (or vice versa) is a gate finding.
**How to avoid:** add `machine.stic.params.shared-constants` to `data/expected/tests/machine.ids` and `stic.judge.disc-gram-store-old-close` to `data/expected/tests/stic.ids` in the same commit as the case code.
**Warning signs:** `fault-list-mismatch`, `tests-missing`, `tests-executed != tests-expected`.

### Pitfall 4: the important-gates row and GRAM-06 Complete are a two-way constraint
**What goes wrong:** `important-gates.sh` derives its must-be-covered set from the traceability table's `Complete` rows and refuses both directions (unknown id before the flip; complete-uncovered after it without the row). Adding `stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06` before the requirement is `Complete` is `important-gates-unknown-id`; flipping GRAM-06 without the row is `important-gates-complete-uncovered`.
**How to avoid:** in one commit, add the row to `data/expected/important-gates.ids`, move `lines` 524→525 in `data/expected/important-gates-count.ids` (recomputed with the header awk, never hand-incremented), and flip `REQUIREMENTS.md` `GRAM-06` to `[x]`/`Complete`.
**Warning signs:** `important-gates-unknown-id`, `important-gates-complete-uncovered`, `important-gates-count-stale`.

### Pitfall 5: assuming `ivs_memsys_describe` refuses unmapped addresses
**What goes wrong:** stopping the scan or treating a non-OK return as "not found".
**Reality (verified):** `ivs_memsys_describe` returns `IVS_OK` for every address in a valid profile/view (`memsys.c:568-595`); an unmapped address decodes to `phys = IVS_MEMSYS_PHYS_UNDRIVEN (0)`. The scan over `0..0xFFFF` is safe; the "not found" fallback is a deliberate negative control, not an error path.
**Warning signs:** a scan that never terminates or a test that treats `IVS_OK` as failure.

### Pitfall 6: cost of a per-access describe scan in `vf_gram_base()`
**What goes wrong:** scanning 65,536 addresses on every poke/render call is slow.
**How to avoid:** cache the derived base in a function-local `static uint32_t` (tests are not under `c-purity`, which scans core and runner sources only); or derive once per test. If this grows past the bounded sites, CONTEXT permits stopping at the mandatory `machine.stic.params.shared-constants` check plus the deliberate-literal record.

### Pitfall 7: `ivs_host_harness.c` cannot derive from the core
**What goes wrong:** trying to call `ivs_profile_get` / `ivs_stic_params_get` in `tests/host/ivs_host_harness.c`.
**Reality:** it dlopens the shim and is deliberately not linked against `ivs_core` (`:57-60`). The correct move is the local `HARNESS_FPS_DEN == HARNESS_NOMINAL_FRAME_TICKS` consolidation; the `59736` stays a stated, field-for-field deliberate literal.

## Code Examples

### 1. Round-trip gate-open guard + inline INV-2 must-fail (inside `rs_roundtrip_fixed_point`, in the `cuts[c] == SU_BOOT_UNITS` branch)

```c
if (cuts[c] == SU_BOOT_UNITS) {
  const struct ivs_machine *im = (const struct ivs_machine *)src.m;
  const ivs_stic_params *sp = ivs_stic_params_get(st_profile_index());
  uint8_t bad[IVS_SNAPSHOT_MAX_BYTES];
  ivs_ms_inst tgt;
  su_rep rep;
  /* pre-save: the fix's added state — blank frame, past this frame's GMEM_CLOSE, graphics gate open */
  ST_REQ(ok, sp != NULL && sp->access_gating_when_off == IVS_STIC_OPEN_WHILE_BLANK);
  ST_REQ(ok, im->stic.display_latch == 0u);
  ST_REQ(ok, im->mem.gate_open[IVS_MEMSYS_GATE_GMEM] == 1u);
  /* event_index past this frame's GMEM_CLOSE: derive the event tick and compare to (time_ticks mod frame_ticks) */
  /* (the exact predicate is the planner's: scan sp->event_kind for IVS_STIC_EV_GMEM_CLOSE and compare ticks) */
  /* the existing literal check, unchanged */
  ivs_sha256_digest(s1, n1, got);
  ST_REQ(ok, memcmp(got, want, 32u) == 0);
  /* inline same-judge must-fail: the old unconditional-close state is refused by the corrected INV-2 */
  memcpy(bad, s1, n1);
  ST_REQ(ok, rs_snap_put(bad, "mem.gate_open", IVS_MEMSYS_GATE_GMEM, 1u, 0u));
  su_reseal(bad, n1);
  ST_CHECK(su_boot_new(&tgt, SU_IMG_ALL, 1, 0x33u));
  memset(rep.b, 0xA5, sizeof rep.b);
  rep.r.struct_size = SU_CALLER;
  ST_REQ(ok, ivs_machine_snapshot_restore(tgt.m, bad, n1, &rep.r) == IVS_E_MALFORMED);
  ST_REQ(ok, rep.r.reason == IVS_REASON_SNAP_INVARIANT);
  ivs_ms_free(&tgt);
}
```

Note: the post-restore `gate_open[GMEM]==1` / `display_latch==0` assertions are already implied by `rs_same_instance` after the restore at `:1305`; if a direct read is wanted, read `((const struct ivs_machine *)dst.m)->…` before the 400-unit continuation.

### 2. Old-close liveness judge (`tests/stic/stic_disc.c`, appended near the GRAM family)

```c
/* stic.judge.disc-gram-store-old-close: the selector-2 (pre-fix shipped) policy closes the graphics gate at
 * GMEM_CLOSE, so the same authored out-of-window blank store that lands under selector 3 (stic.disc.gram-store)
 * must drop here (word 0, counter 1). If it lands, the "old close" is not the old close and the judge is
 * vacuous; any other outcome is the wrong reason. */
static int sd_judge_gram_store_old_close(void)
{
  const ivs_stic_params *p = ivs_stic_params_get(SC_PROFILE);
  ivs_stic_params old;
  uint16_t w[SC_PROG_MAX];
  size_t n = sd_prog_gram_store_to(w, SD_GRAM_STORE_VALUE, SD_GRAM_STORE_ADDR);
  sd_hits h;
  sd_gram_obs o;
  SC_CHECK(sd_measure(w, n, SD_WRITES, SD_GRAM_STORE_ADDR, p->frame_ticks, &h) && h.n == 1u);
  SC_CHECK(h.stamp[0] > (uint64_t)p->gmem_window_ticks && h.stamp[0] < (uint64_t)p->frame_ticks);
  old = *p;
  old.access_gating_when_off = IVS_STIC_BLANK_GROM_READ; /* selector 2: the exact pre-Phase-61 shipped policy */
  memset(&o, 0, sizeof o);
  SC_CHECK(sd_observe_gram_store(&old, &h, SD_GRAM_STORE_ADDR, SD_GRAM_STORE_VALUE,
                                 (uint32_t)SD_GRAM_STORE_INDEX, 0u, &o));
  if (o.word == SD_GRAM_STORE_VALUE && o.blocked == 0u) {
    ivs_test_diag("judge-vacuous: the old close landed the store (word %04X blocked %u)", (unsigned)o.word, (unsigned)o.blocked);
    return IVS_TEST_FAIL;
  }
  if (!(o.word == 0u && o.blocked == 1u)) {
    ivs_test_diag("judge-wrong-reason: word %04X blocked %u", (unsigned)o.word, (unsigned)o.blocked);
    return IVS_TEST_FAIL;
  }
  return IVS_TEST_PASS;
}
```

Register `{"stic.judge.disc-gram-store-old-close", sd_judge_gram_store_old_close, NULL}` in `ivs_stic_disc_cases[]` (`:1531`).

### 3. Shared-constants derivation (`tests/machine/machine_stic_params.c`)

```c
/* machine.stic.params.shared-constants: the frame length the tests hardcode is the registry product, and the
 * GRAM base they hardcode is the first read-view address the generated decode maps to physical GRAM. */
static int msp_shared_constants(void)
{
  const ivs_profile_desc *d = ivs_profile_get(0u);
  const ivs_stic_params *p = ivs_stic_params_get(0u);
  uint64_t f;
  uint32_t addr;
  int found = 0;
  IVS_CHECK(d != NULL && p != NULL);
  f = (uint64_t)d->ticks_per_cpu_cycle * (uint64_t)d->cpu_cycles_per_scanline * (uint64_t)d->scanlines_per_frame;
  IVS_CHECK(f == 59736u);
  IVS_CHECK(p->frame_ticks == f);
  for (addr = 0u; addr <= 0xFFFFu && !found; addr++) {
    ivs_memsys_desc desc;
    IVS_CHECK(ivs_memsys_describe(0u, IVS_MEMSYS_VIEW_R, (uint16_t)addr, &desc) == IVS_OK);
    if (desc.phys == IVS_MEMSYS_PHYS_GRAM) {
      IVS_CHECK(addr == 0x3800u);
      found = 1;
    }
  }
  IVS_CHECK(found); /* the negative control: a decode with no GRAM fails the check, not silently passes */
  return IVS_TEST_PASS;
}
```

## Runtime State Inventory

Not a rename/refactor/migration phase; no stored data, live service config, OS registration, secret or build artifact carries a renamed string. **Nothing found in every category — verified by inspection of the phase scope (test-only).**

## State of the Art

Not applicable — this phase introduces no new technology or version. The relevant "state of the art" is internal: the open-while-blank policy (selector 3) is the shipped Phase 61 policy; selector 2 is retained only as a stack-copy alternate.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The `SU_BOOT_UNITS` cut's `stic.event_index` is past frame 2's `GMEM_CLOSE` (context states ~173,352 ticks, GMEM_CLOSE at 134,592). | Code Examples 1 | Pre-save assertion fails; planner must derive the predicate from `sp->event_tick` rather than assume |
| A2 | Adding `stic.judge.disc-gram-store-old-close` is covered by existing allowed prefix `stic.judge.disc-` for the three disc-touching faults (`STIC_WINDOW_OFF_BY_ONE`, `STIC_ALIAS_NOT_HOOKED`, `STIC_MODE_SWITCH_OUTSIDE_WINDOW`). | Pitfalls 3 | If a fault makes the new judge fail without the prefix → `fault-collateral`; add the prefix |
| A3 | `machine.stic.params.shared-constants` is not a must-fail id in any fault and passes under all machine faults (it creates no instance and reads only the registry/decode). | Pitfalls 3 | If it fails under `STIC_TABLE_SHORT`, allowed prefix `machine.` already covers it; otherwise extend that row |
| A4 | The `sc_ends[]` refactor can preserve exact values with a frames-plus-tail representation. | Pitfall 1 | If not, keep `sc_ends[]` literals and confine `SC_FRAME` derivation to the runtime uses (`state_fuzz.c`, `state_cut.c`) |
| A5 | One informational measured release `ivs-bench` run is acceptable against a non-idle host and no baseline commit is needed. | CONTEXT locked | None — locked decision |

## Open Questions (RESOLVED)

1. **Exact `event_index` predicate for the pre-save assertion.**
   - What we know: `sp->event_kind[]` carries `IVS_STIC_EV_GMEM_CLOSE` and `event_tick[]` its offset; `im->stic.event_index` is the next event cursor.
   - What's unclear: whether the cleanest assertion is "the GMEM_CLOSE event index for this frame is `< event_index`" or "the GMEM_CLOSE tick offset `< (time_ticks % frame_ticks)`".
   - Recommendation: derive in-test from `sp` (find the GMEM_CLOSE event index, compare to `im->stic.event_index`) rather than hardcode a number; a mismatch is a diagnostic, not a re-blessed literal.
   - **RESOLVED (62-01 task 1):** scan `sp->event_kind[]` for `IVS_STIC_EV_GMEM_CLOSE`, assert `im->stic.event_index` is past that index, and derive the frame-relative tick as `rem = ((im->time_ticks - sp->frame_phase_ticks) % sp->frame_ticks)` before comparing it to `sp->event_tick[gmem_idx]` — event ticks count from `S_k = frame_phase_ticks + k * frame_ticks` (`core/src/stic/stic_params.h:12-14`), so the phase subtraction mirrors `rs_roundtrip_top_of_clock` (`tests/state/state_restore.c:1172-1174`). No tick or event index is hardcoded.

2. **Whether the optional `HP-FRAME-MID` display-on guard fits "a few lines".**
   - Recommendation: add only if it reuses the hard-point snapshot machinery without new structure; otherwise skip (CONTEXT permits).
   - **RESOLVED (not required):** the plan omits the optional `HP-FRAME-MID` guard. CONTEXT's INV-2 decision makes it conditional on staying a few lines; the mandatory blank-cut guard plus inline must-fail already discharge SC1, so it is not added (62-01 task 1's scope).

3. **How far the bounded input-literal derivation proceeds.**
   - Recommendation: do the mandatory `machine.stic.params.shared-constants` first; then `SC_FRAME`→`sc_frame_ticks()` (the only structural risk) and `HARNESS_FPS_DEN`; the per-file `59736` macros and `VF_GRAM_BASE`/raw `0x3800` are optional if the diff stays reviewable.
   - **RESOLVED (62-02 task 2 bounds the derivations):** `machine.stic.params.shared-constants` (62-01 task 3) plus `SC_FRAME`→`sc_frame_ticks()` (62-02 task 1), `VM_F`→`vf_frame_ticks()`, `VF_GRAM_BASE`→`vf_gram_base()`, and `HARNESS_FPS_DEN`→`HARNESS_NOMINAL_FRAME_TICKS` (62-02 task 2). The named per-file `59736` macros (`VT_E`, `VS_F`, `VK_F`, `VCS_E0`, `VB_F`, `VF_E0`, and the inline value at `video_buffers.c:424`) are recorded as deliberate with a one-line reason rather than consolidated, and no literal outside the named sites is derived in this phase.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| CMake + presets `dev`/`release` | Build | ✓ (repo presets; Phase 61 built both) | repo `CMakePresets.json` | — |
| C17 compiler | Build | ✓ | system (Phase 61 green) | — |
| `build/dev/images`, `build/release/images` | `ivs-bench --content-dir` | ✓ after configure/build | `IVS_IMAGES_DIR` | build the preset first |
| `ivs_tests_{stic,machine,state}` | Suite runs | ✓ (`build/dev/tests/`) | build-tree | — |
| `ivs-bench` | Determinism bench | ✓ (`build/dev/tools/bench/ivs-bench`) | build-tree | — |
| `sh tools/gate.sh` | Full gate | ✓ | repo | — |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none (all present once the two presets are configured and built).

## Validation Architecture

`workflow.nyquist_validation` is `true` (`.planning/config.json:25`), so this section is required.

### Test Framework
| Property | Value |
|----------|-------|
| Framework | CTest + in-repo C case harness (`ivs_test_case`/`IVS_TEST_PASS`; per-suite executables) |
| Config file | `tests/CMakeLists.txt` (`add_test(NAME machine/stic/state/bench …)`) |
| Quick run command | `ctest --preset dev -R '^(state|stic|machine)$'` or `build/dev/tests/ivs_tests_stic --only <id>` |
| Full suite command | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev` then `sh tools/gate.sh` |

### Phase Requirements → Test Map (success criteria ↔ observable checks)
| Req / SC | Behavior | Test Type | Automated Command | File Exists? |
|----------|----------|-----------|-------------------|--------------|
| SC1 (INV-2 survives restore) | Extended `state.restore.roundtrip-fixed-point`: pre-save gate-open + inline `IVS_E_MALFORMED`/reason 79 | unit (snapshot) | `build/dev/tests/ivs_tests_state --only state.restore.roundtrip-fixed-point` | ✅ exists; extend `state_restore.c:1269` |
| SC2 (digests/goldens incl. `mem.gate_open`) | Determinism ids + bench verify + gate with no regression | suite + bench | `ctest --preset dev -R '^(state|machine|bench)$'`; same `--preset release`; `build/dev/tools/bench/ivs-bench --verify-only --root . --content-dir build/dev/images`; `sh tools/gate.sh` | ✅ existing |
| SC2 (non-vacuity chain recorded) | `machine.digest.coverage`, `machine.digest.sensitivity-mem` (fault `DIGEST_SKIPS_RAM`), `state.sweep.row-omission`, `data/state/schema.literal.txt` | unit | included in `ctest --preset dev -R '^machine$'` / `^state$` | ✅ existing |
| SC3 (sliced-run equality, reset/power-on) | `state.cut.slicing-independent`, `state.cut.fixed-point-and-canonical`, `state.cut.cpu/stic/device-points`, `run.slice.*`, `run.diag.slice`, `run.diag.repeat` | unit/integration | `ctest --preset dev -R '^(state|run)$'`; recorded in the SUMMARY | ✅ existing |
| SC3 (liveness stand-in, old close) | `stic.judge.disc-gram-store-old-close` refuses the vacuous limb | unit (judge) | `build/dev/tests/ivs_tests_stic --only stic.judge.disc-gram-store-old-close` | ❌ new — Wave 0 file edit + `stic.ids` row |
| SC3 / note (shared constants) | `machine.stic.params.shared-constants` derives `59736` and `0x3800` | unit | `build/dev/tests/ivs_tests_machine --only machine.stic.params.shared-constants` | ❌ new — Wave 0 file edit + `machine.ids` row |

### Must-fail / negative controls (each makes its guard falsifiable)
| Control | Proves | Expected |
|---------|--------|----------|
| Inline `mem.gate_open[GMEM]=0` snapshot at the blank cut | INV-2 refuses the old unconditional-close state | `IVS_E_MALFORMED`, `rep.reason == 79` |
| `stic.judge.disc-gram-store-old-close` under selector 2 | The positive blank-limb assertion is non-vacuous | old-close limb drops (`word 0, blocked 1`); if it lands → `judge-vacuous` |
| `machine.stic.params.shared-constants` not-found fallback | The GRAM-base derivation is falsifiable | `found` false → check fails, not silently passes |
| Existing `DIGEST_SKIPS_RAM` fault | `machine.digest.sensitivity-mem` truly catches a skipped MEM row incl. `mem.gate_open` | fault detected (`must-fail` id) |

### Sampling Rate
- **Per task commit:** `ctest --preset dev -R '^(state|stic|machine)$'` plus the specific `--only` id.
- **Per wave merge:** `ctest --preset dev` and `ctest --preset release`; `ivs-bench --verify-only` in both presets.
- **Phase gate:** full `ctest` dev+release, the one informational measured release `ivs-bench` run, and `sh tools/gate.sh` green (`PASS steps=38/38 controls=420/420 … gates=175 lines=525` after the GRAM-06 row) before `/gsd-verify-work`.

### Wave 0 Gaps
- [ ] `tests/state/state_restore.c` — extend `rs_roundtrip_fixed_point` with the gate-open guard + inline INV-2 must-fail (no new id).
- [ ] `tests/stic/stic_disc.c` — add `sd_judge_gram_store_old_close` + case-table entry; `data/expected/tests/stic.ids` row.
- [ ] `tests/machine/machine_stic_params.c` — add `msp_shared_constants` + case-table entry; `data/expected/tests/machine.ids` row.
- [ ] `data/expected/important-gates.ids` + `data/expected/important-gates-count.ids` (`lines` 524→525) + `REQUIREMENTS.md` GRAM-06 Complete — one commit.
- [ ] Optional bounded derivations (`sc_frame_ticks()`, `VM_F`, `VF_GRAM_BASE`/`vf_gram_base()`, per-file macros, `HARNESS_FPS_DEN`) + a deliberate-literal record.

## Security Domain

`security_enforcement` is true (`.planning/config.json:49`). The change is test-source and ledger edits with no new endpoint, auth path, file access or trust boundary. `[VERIFIED: phase scope — no core behavior change]`

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | — |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes (indirect) | The snapshot reader/restore validators are already fuzzed and gate-checked; this phase adds tests around them, not new parsers |
| V6 Cryptography | no (no new crypto) | Trailer/SHA-256 reused via `su_reseal`; no hand-rolled digest |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| A malformed/forged snapshot mutating the instance before validation | Tampering | `state.restore.atomic-every-refusal` (poisoned targets) — unchanged, still green |
| An invariant that a snapshot can silently violate | Tampering | Inline INV-2 must-fail (this phase) rejects the old-close state with reason 79 |
| A vacuous test passing a broken policy | Repudiation (evidence integrity) | selector-2 stand-in judge (`judge-vacuous`/`judge-wrong-reason`) |

## Sources

### Primary (HIGH confidence — read this session)
- `tests/state/state_restore.c` (`:1106-1133`, `:1142-1262`, `:1269-1318`, `:1775`)
- `tests/state/state_util.h` (`:19-34`, `:82`, `:208`), `tests/state/state_util.c` (`:88-98`, `:141-144`)
- `tests/state/state_progs.c` (`:130-165`)
- `tests/stic/stic_disc.c` (`:67-85`, `:153-259`, `:1294-1326`, `:1343-1441`, `:1505-1549`)
- `tests/machine/machine_stic_params.c` (`:14-69`, `:252-261`)
- `tests/video/video_cases.h` (`:157`, `:189-197`); per-file macros in `video_stop.c`, `video_collision.c`, `video_cstack.c`, `video_slice.c`, `video_buffers.c`, `video_fgbg.c`, `run_stub2.c`, `run_diag_stic.c`, `run_info.c`
- `tests/host/ivs_host_harness.c` (`:57-74`)
- `core/src/memmap/memsys.h` (`:79`, `:94`, `:97`, `:112`, `:171-219`, `:295-297`); `core/src/memmap/memsys.c:568-595`
- `core/src/stic/stic_params.h` (`:24-25`, `:56-166`, `:179`)
- `core/include/ivs/ivs_state.h` (`:60-105`, `:201`)
- `core/src/machine/machine_bus.c` (`:25-41`, `:81-99`)
- `data/expected/tests/{stic,machine,state}.ids`, `data/expected/important-gates.ids` (`:1277`), `data/expected/important-gates-count.ids` (tail `gates 175`/`lines 524`), `data/expected/faults/{stic,machine,state}.ids`, `data/state/schema.literal.txt:18`
- `tools/check/steps/faults-verdict.sh` (`:9-23`, `:45-56`)
- `.planning/REQUIREMENTS.md` (`:17`, `:57`), `.planning/phases/62-…/62-CONTEXT.md`
- `.planning/phases/61-…/61-02-SUMMARY.md`, `61-04-SUMMARY.md`

### Secondary (MEDIUM confidence)
- Phase 61 summaries' recorded green figures (`gate: PASS steps=38/38 controls=420/420`, `gates=175 lines=524`) — re-derive by running the gate, never quote.

## Metadata

**Confidence breakdown:**
- Code structure / line ranges / API signatures: HIGH — every item read from the source this session.
- Ledger mechanics (same-commit, counts): HIGH — read from the step scripts and current files.
- The INV-2 cut predicate and optional derivations: MEDIUM — the mechanism is verified; exact predicate wording and diff size are the planner's to settle.

**Research date:** 2026-12-09
**Valid until:** 2027-01-08 (stable internal test code; re-read line ranges if Phase 62 planning is delayed past the next merge)
