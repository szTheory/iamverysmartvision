---
phase: 62-state-snapshot-and-determinism
plan: 02
subsystem: testing
tags: [derivation, shared-constants, important-gates, gram, determinism, benchmark]

# Dependency graph
requires:
  - phase: 62-state-snapshot-and-determinism
    provides: the GRAM-06 evidence from 62-01 (the blank-cut round-trip guard, the selector-2 old-close judge and the shared-constants check), which this plan registers and discharges
  - phase: 61-blank-display-graphics-bus-gating-fix
    provides: the shipped open-while-blank policy and the regenerated goldens/literals (61-04)
provides:
  - the state suite's frame length as a registry-derived relation (sc_frame_ticks) with every cut end tick unchanged
  - the video and host frame/GRAM constants derived (vf_frame_ticks, vf_gram_base, HARNESS_FPS_DEN) and the remaining literals recorded as deliberate
  - GRAM-06 Complete, with its important-gates row and the recomputed count (gates 175, lines 525) in one commit
affects: [63 flicker classification]

# Actuals (#2632) — pairs with the plan's `estimate` to calibrate future estimates.
# Same estimateTokens scale (chars/4 over the realized diff), never a harness token count.
actuals:
  tokens: 3263        # ~13,054 diff chars / 4
  tasks: 3
  commits: 3

tech-stack:
  added: []
  patterns:
    - "A shared test constant is a relation to the registry/generated decode, never a copied literal"
    - "A literal that must stay is a deliberate record: named site, one-line reason"

key-files:
  created: []
  modified:
    - tests/state/state_util.h
    - tests/state/state_util.c
    - tests/state/state_progs.c
    - tests/video/video_cases.h
    - tests/video/video_mob.c
    - tests/video/video_collision.c
    - tests/host/ivs_host_harness.c
    - tests/machine/machine_stic_params.c
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md

key-decisions:
  - "sc_frame_ticks derives from ivs_profile_get primitives, not the STIC table's frame_ticks (deriving from the generator output would be circular)"
  - "sc_ends[] holds only integer frames + tails; sc_cut_end computes frames * sc_frame_ticks() + tail at run time, keeping every prior end tick numerically identical"
  - "vf_gram_base scans the read view for the first phys == IVS_MEMSYS_PHYS_GRAM and caches it in a function-local static (the video tests are not under c-purity)"
  - "The seven per-file inline frame literals stay as deliberate local restatements rather than being threaded through VM_F; the bounded derivation stops at the shared macros"

patterns-established:
  - "Derive-or-record: derive the duplicated constant where the diff stays bounded, otherwise name the site and its reason in one place"

requirements-completed: [GRAM-06]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The state suite's frame length is the registry product and every cut end tick is unchanged (the state suite, its cut/poisoned-target cases, is green)"
    requirement: GRAM-06
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^state$'"
        status: pass
    human_judgment: false
  - id: D2
    description: "The video and host frame/GRAM constants are derived relations and the remaining literals are recorded deliberate; video and machine suites and the host harness build are green"
    requirement: GRAM-06
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^(video|machine)$'"
        status: pass
    human_judgment: false
  - id: D3
    description: "GRAM-06 is Complete with a covering important-gates row, a recomputed count (gates 175, lines 525), and the full verification set (dev/release ctest, bench --verify-only both presets, one measured release run, sh tools/gate.sh) green"
    requirement: GRAM-06
    verification:
      - kind: gate
        ref: "sh tools/gate.sh"
        status: pass
    human_judgment: false

# Metrics
duration: 12min
completed: 2026-12-09
plan_head_before: f99c5a58b6b0199d408e5d3eb206d2ddbc12a0d8
plan_head_after: 9a50216d9f8afed359d5a8c51c762f3a3f01c42a
status: complete
---

# Phase 62 Plan 02: State, Snapshot and Determinism — derive the shared constants and discharge GRAM-06

**The duplicated frame-length and GRAM-base constants are now derived relations (state and video) or recorded deliberate literals (the seven per-file frame macros and the fixed-point tripwires), and GRAM-06 is Complete with its important-gates row, the recomputed count (gates 175, lines 525) and the full verification set green — with no core behavior change, no golden or literal regenerated, and no new dependency or CI lane.**

## Tasks completed

1. **Derive the state suite's frame length from the registry** (`tests/state/state_util.h`, `state_util.c`, `state_progs.c`, commit `465cc216`). `sc_frame_ticks()` returns `ticks_per_cpu_cycle * cpu_cycles_per_scanline * scanlines_per_frame` from `ivs_profile_get(st_profile_index())` (0 when the profile is absent); `SC_FRAME` expands to it and is used only in runtime expressions. `sc_end` became `{ cut; frames; tail; }`, `sc_ends[]` holds only integer multipliers, and `sc_cut_end` computes `frames * sc_frame_ticks() + tail` with no function call in the static initializer. Every prior end tick is numerically unchanged (HP-HLT/HALTED = 1 * 59736 + 10264 = 70000; the four-frame cuts = 4 * 59736; etc.). State suite green.

2. **Derive the video and host frame constants and record the deliberate literals** (`tests/video/video_cases.h`, `video_mob.c`, `video_collision.c`, `tests/host/ivs_host_harness.c`, `tests/machine/machine_stic_params.c`, commit `9621172e`). Added `vf_frame_ticks()` (the profile's `frame_ticks`) and `vf_gram_base()` (first read-view address the generated decode maps to `IVS_MEMSYS_PHYS_GRAM`, cached in a function-local static). `VM_F` → `vf_frame_ticks()`, `VF_GRAM_BASE` → `vf_gram_base()`, `VM_TOTAL` shape unchanged. The raw `0x3800` guest addresses in `video_mob.c` and `video_collision.c` now go through `vf_gram_base()`. `HARNESS_FPS_DEN` → `HARNESS_NOMINAL_FRAME_TICKS`, leaving one stated 59736 derivation. Added a "Deliberate literals" block naming the state probe ticks, video_delay/video_slot tripwires, the hand-written memmap expected table, the STIC opcode words, the runner/installed-consumer/psg/run literals, and the seven per-file/inline frame literals (VT_E, VS_F, VK_F, VCS_E0, VB_F, VF_E0, and video_buffers.c:424) with their one-line reasons. Video and machine suites and the host harness build green.

3. **Mark GRAM-06 Complete with its gate row and run the full verification set** (`data/expected/important-gates.ids`, `data/expected/important-gates-count.ids`, `.planning/REQUIREMENTS.md`, commit `9a50216d`). Appended `stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06` (the `stic-disc` gate already exists, so `gates` stays 175); recomputed the count with the header's awk command → `gates 175`, `lines 525`, and wrote both data lines from that output (never hand-incremented); flipped the GRAM-06 checkbox to `[x]` and the traceability row to Complete in the same commit. No fault-collateral was reported, so no `data/expected/faults/*.ids` cell was touched.

## Full verification set (all green)

| Command | Result |
|---------|--------|
| `cmake --preset dev && cmake --build --preset dev` | OK |
| `cmake --preset release && cmake --build --preset release` | OK |
| `ctest --preset dev -R '^(state\|machine\|bench\|run)$'` | 4/4 passed (5.11 s) |
| `ctest --preset release -R '^(state\|machine\|bench\|run)$'` | 4/4 passed (2.41 s) |
| `build/dev/tools/bench/ivs-bench --verify-only --root . --content-dir build/dev/images` | all 4 workloads `verified`, exit 0 |
| `build/release/tools/bench/ivs-bench --verify-only --root . --content-dir build/release/images` | all 4 workloads `verified`, exit 0 |
| `build/release/tools/bench/ivs-bench --root . --content-dir build/release/images` (measured) | exit 0, no `ivs-bench:`/`bench-refuse` on stderr |
| `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 ... gates=175 lines=525` |

### Determinism ids and chains (each exercised and passing)

All run under `ctest --preset dev -R '^(state|machine|run)$'` (dev and release, both green):

| Id | Result |
|----|--------|
| `state.cut.fixed-point-and-canonical` | ok |
| `state.cut.slicing-independent` | ok |
| `state.save.canonical-stream-literal` | ok |
| `state.restore.poisoned-target-equals-source` | ok |
| `state.cut.cpu-points` / `state.cut.stic-points` / `state.cut.device-points` | ok / ok / ok |
| `machine.digest.stepped-literals` | ok |
| `machine.digest.cpu-images-unchanged` | ok |
| `run.slice.*` (11 cases incl. `run.slice.halt.single`, `run.slice.fault.seeded`, `run.slice.edges`) | ok |
| `run.diag.slice` | ok |
| `run.diag.repeat` | ok |

`mem.gate_open` non-vacuity chain:

| Link | Result |
|------|--------|
| `machine.digest.coverage` (every instance byte in exactly one hashed row) | ok |
| `machine.digest.sensitivity-mem` (each MEM row moves the MEM digest; fault `DIGEST_SKIPS_RAM` is its must-fail id) | ok (faults=238/238 in the gate) |
| `state.sweep.row-omission` (the row at HP-RESETPEND diverges behaviourally) | ok |
| `data/state/schema.literal.txt` (the schema pin) | present, pinned by the gate |

### Goldens: dev-vs-release byte equality

`sh tools/gate.sh` golden step: `-- golden pass goldens=29 reports=35 host-dependent=3 release-only=2`, with the `golden-dev-release-diff` control green — the step compares the dev and release golden output byte for byte. No golden or literal file was regenerated by this plan.

### Measured release benchmark (informational, non-idle)

Host is not idle; these numbers are recorded, not gated. No baseline, threshold or comparator was committed.

| Workload | realtime_x | ns_per_guest_cycle | thr_frames_per_s |
|----------|-----------|--------------------|------------------|
| bench-lamp-idle | 80.091 | 13.95 | 4799.23 |
| bench-lamp-input | 71.429 | 15.64 | 4280.21 |
| bench-lamp-cold | 57.873 | 19.31 | 3338.90 |
| bench-lamp-snapshot | 74.581 | 14.98 | 4469.11 |

Phase 61's O(1) argument is unchanged: the open-while-blank policy is applied once per frame at `REG_CLOSE`/`GMEM_CLOSE`, and the per-access path is still one array lookup.

## Deviations from Plan

None — the plan executed exactly as written. `git diff --stat` over the plan's three commits touches only the named test files, the two gate ledgers and REQUIREMENTS.md. No golden or literal was regenerated; no core behavior, dependency or CI lane changed.

## Known Stubs

None.

## Threat Flags

None — test-source and ledger edits only; no new network, auth, file-access or schema surface.

## Requirement status

GRAM-06 is Complete: its important-gates row (`stic-disc mutant stic.judge.disc-gram-store-old-close GRAM-06`), the recomputed `lines` 524 → 525, and the REQUIREMENTS.md flip landed in one commit (`9a50216d`), and the gate re-derived the accepted set and count (`gates=175 lines=525`) with no golden or literal regeneration.

## Flagged assumption (carried from the plan)

`GRAM-06-probe` is an unresolved spec-less edge probe; this plan closes GRAM-06 only by the named evidence set above and the full gate. The absence of a finer probe resolution remains an open verification risk.

## Self-Check

- FOUND: tests/state/state_util.h, state_util.c, state_progs.c
- FOUND: tests/video/video_cases.h, video_mob.c, video_collision.c
- FOUND: tests/host/ivs_host_harness.c
- FOUND: tests/machine/machine_stic_params.c
- FOUND: data/expected/important-gates.ids, data/expected/important-gates-count.ids
- FOUND: 465cc216, 9621172e, 9a50216d (all ancestors of HEAD)

## Self-Check: PASSED
