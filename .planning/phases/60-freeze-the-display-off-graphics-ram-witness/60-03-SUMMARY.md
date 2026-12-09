---
phase: 60-freeze-the-display-off-graphics-ram-witness
plan: 03
subsystem: video
tags: [stic, gram, graphics-ram, split-gate, d60-08, witness, judge]

requires:
  - phase: 60
    plan: 01
    provides: the frozen derivation, the sprite rule (D60-08 split gate) and the Exit A determination
provides:
  - the in-process stored-word case stic.disc.gram-store that reads BOTH the raw GRAM backing and stic.blocked_writes
  - the open-while-blank divergence recorded as the mechanism (counter open, store still dropped)
  - the dead stand-in judge stic.judge.disc-gram-store-dead that proves the guard is not vacuous
affects: [61, 63]

actuals:
  tokens: 4309
  tasks: 2
  commits: 2
  plan_head_before: b99f50e7fc44ea4a66a48bf995a407315d3a2f24
  plan_head_after: 04156c101df7cee1b59fbdcdb7930e81663cfb39

tech-stack:
  added: []
  patterns: [stored-word observation reading the raw backing beside the counter, split-gate divergence as the mechanism]

key-files:
  created: []
  modified:
    - tests/stic/stic_disc.c
    - data/expected/tests/stic.ids

key-decisions:
  - "The store carries the nonzero value $0080 so a served store is distinguishable from the power-on-zeroed backing (0x0000) a dropped store leaves; a served $0000 would be indistinguishable."
  - "The positive write is stamped PAST gmem_window_ticks and below frame_ticks (the opposite of G2), asserted relationally from the profile's own gmem_window_ticks, frame_ticks and ticks_per_cpu_cycle."
  - "Under the shipped policy the store and the counter both drop (backing 0x0000, blocked 1); under the open-while-blank alternate the counter opens (0) while the store still drops (0x0000) — the D60-08 divergence recorded as the mechanism."

patterns-established:
  - "A stored-word guard reads the raw backing (mem.gram[]) beside the counter, because the counter path in machine_bus.c and the store path in memsys.c are two separate gates."

requirements-completed: [GRAM-02]

coverage:
  - id: D1
    description: "stic.disc.gram-store observes the stored backing and blocked_writes under shipped and open-while-blank policies"
    requirement: GRAM-02
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^stic$' (stic.disc.gram-store, ok 113)"
        status: pass
    human_judgment: false
  - id: D2
    description: "The dead stand-in judge proves the guard is not vacuous and fails for the right limbs"
    requirement: GRAM-02
    verification:
      - kind: unit
        ref: "ctest --preset dev -R '^stic$' (stic.judge.disc-gram-store-dead, ok 114)"
        status: pass
    human_judgment: false

duration: 7min
completed: 2026-12-09
status: complete
---

# Phase 60 Plan 03: Freeze the Display-Off Graphics-RAM Witness Summary

**Added the in-process stored-word witness `stic.disc.gram-store` and its dead stand-in judge, closing the observation gap where `stic_disc.c` G2 asserted only the blocked-write counter and the D60-08 counter/store divergence was invisible**

## Performance

- **Duration:** 7 min
- **Tasks:** 2
- **Files modified:** 2

## Accomplishments
- `stic.disc.gram-store` writes a NONZERO word (`$0080`) to GRAM card 26 row 0 (`$38D0`, `gram[208]`) with the display latch clear and the store stamped PAST the graphics-memory window (the opposite of G2, whose write is short of it). It reads BOTH the raw `mem.gram[]` backing and `stic.blocked_writes`, so the counter/store divergence is observable.
- Under the shipped policy both limbs drop: the backing stays the power-on-zeroed `0x0000` and `blocked_writes == 1`. Under the open-while-blank alternate (`access_gating_when_off == 0`) the counter reports open (`blocked_writes == 0`) while the store still drops (backing `0x0000`) — the D60-08 divergence recorded as the mechanism, not the symptom.
- The replay helpers `sd_replay_one`/`sd_replay`/`sd_observe_x` gained a write-value parameter; the existing `$0020` callers pass `0`, so their behaviour is unchanged, while the GRAM store carries `$0080` through `ivs_machine_bus`.
- `stic.judge.disc-gram-store-dead` runs the same guard on a committed in-window stand-in: the store is served (backing `$0080`) and no blocked write is counted (`0`), so the guard fails on both shipped limbs at once; the judge is red if the guard passes (vacuous) or fails for any other reason.
- `ctest --preset dev -R '^stic$'` is green with both new ids (ok 113, ok 114).

## Task Commits

Each task was committed atomically:

1. **Task 1: Add the stored-word case and the write-value replay plumbing** — `2d0f5041` (feat)
2. **Task 2: Add the dead stand-in judge and register the case table** — `04156c10` (feat)

## Files Created/Modified
- `tests/stic/stic_disc.c` — the `sd_prog_gram_store` / `sd_prog_gram_store_dead` guests, `sd_observe_gram_store`, `sd_guard_gram_store`, `sd_gram_store_case`, `sd_judge_gram_store_dead`, the value-parameter plumbing, and the two case-table rows.
- `data/expected/tests/stic.ids` — +2 ids (`stic.disc.gram-store`, `stic.judge.disc-gram-store-dead`) with provenance comments.

## Decisions Made
- The store value is `$0080`, not `$0000`: a served zero would be indistinguishable from the zeroed backing a dropped store leaves. The replay carries it through `ivs_machine_bus` so the memsys store path writes it.
- The stamp relation is asserted as `stamp > gmem_window_ticks`, `stamp < frame_ticks`, and `cycle > gmem_window_ticks / ticks_per_cpu_cycle` — never a tick literal, and deliberately the inverse of G2's `stamp < gmem_window_ticks`.
- The guard reads the raw `mem.gram[]` backing beside the counter because the store path (`m->gate_open[r->gate]` in memsys.c) and the counter path (the local `open` in machine_bus.c) are two separate gates — the source of the D60-08 divergence.

## Deviations from Plan

None - plan executed exactly as written. The two tasks map to two commits; the dead stand-in's stamp check is intentionally not in the guard (it lives in the positive case) so the judge can observe the both-limb failure rather than a BROKEN stamp, exactly as the plan described.

## Threat Surface Notes
- T-60-07 (repudiation): the guard reads both the stored backing and the counter, and the stand-in judge proves it can fail for the right limbs.
- T-60-08 (tampering): the write stamp is asserted in relation to the profile's `gmem_window_ticks`, `frame_ticks` and `ticks_per_cpu_cycle`, never a host clock or a literal tick.
- T-60-09 (information disclosure): project-authored machine words only; no commercial content, digest, capture or title-derived value enters the suite.

## Known Stubs
None.

## Self-Check: PASSED

- `tests/stic/stic_disc.c` and `data/expected/tests/stic.ids` modified; both new ids present exactly once in the inventory.
- Commits `2d0f5041` and `04156c10` are ancestors of HEAD.
- `ctest --preset dev -R '^stic$'` passes; `stic.disc.gram-store` (ok 113) and `stic.judge.disc-gram-store-dead` (ok 114) both green.

---
*Phase: 60-freeze-the-display-off-graphics-ram-witness*
*Completed: 2026-12-09*
