---
phase: 61-unify-the-gate-and-implement-blank-display-ownership
plan: 01
subsystem: core/stic, core/memmap, core/machine, profile generation
tags: [stic, gating, gram, profile, generator, determinism]
requires:
  - "cmake/IvsSticTable.cmake (the profile generator owns the selector)"
  - "core/src/stic/stic_events.c (the single gate timeline)"
  - "data/profiles/intv-2609-ntsc-family-p1.json (stic.access_gating_when_off)"
provides:
  - "IVS_STIC_OPEN_WHILE_BLANK selector 3 and its profile selection"
  - "a generator closed set: open-while-blank -> 3, grom-read-while-blank -> 2, all else refused"
  - "GMEM_CLOSE keeps the graphics gate open for a blank frame; REG_CLOSE keeps the timeline"
  - "one effective gate observed by the blocked counter, the effect and the store"
affects:
  - "data/profile-dependents.json policy-refused pointer"
  - "plans 61-02 (re-derived expectations) and 61-04 (digests/goldens)"
tech-stack:
  added: []
  patterns:
    - "the STIC timeline is the only gate writer; the memory system observes one flag"
key-files:
  created: []
  modified:
    - cmake/IvsSticTable.cmake
    - core/src/stic/stic_params.h
    - core/src/stic/stic_events.c
    - core/src/machine/machine_bus.c
    - core/src/memmap/memsys.c
    - data/profiles/intv-2609-ntsc-family-p1.json
    - data/profile-dependents.json
decisions:
  - "D61-02: open-while-blank is the shipped policy; the graphics gate stays open for a blank frame"
  - "D-88 grom-read-while-blank retained as the strict test alternate, subsumed by the shipped policy"
  - "selector 0 (both gates open while blank) stays test-only; no profile selects it"
metrics:
  duration: "~25 minutes"
  completed: 2026-12-09
status: complete
actuals:
  tokens: 4600
  tasks: 2
  commits: 2
plan_head_before: c240d2b73db645f2f5327671c93bf7ef01e1b675
plan_head_after: 840893bee24516b7b963d9f96074dd9c3d19b343
---

# Phase 61 Plan 01: Unify the Gate and Implement Blank-Display Ownership Summary

The display-off out-of-window GRAM store now lands through one effective gate: the profile selects `open-while-blank` (selector 3), the timeline keeps the graphics gate open for a frame whose display latch is clear, and the counter, effect and store all read the same `mem.gate_open` value with the counter-only bypass removed.

## What changed

- **Selector and generator** — `IVS_STIC_OPEN_WHILE_BLANK` (3) added beside the strict `IVS_STIC_BLANK_GROM_READ` (2); selector 0 documented as the test-only broad alternate. The generator's `st_policy` single-value check became a closed-set reader: `open-while-blank` -> 3, `grom-read-while-blank` -> 2, any other value refused on one line that names both accepted values.
- **Profile** — `stic.access_gating_when_off` is now `open-while-blank`; `decision` records D-88 as subsumed with `grom-read-while-blank` as the strict alternate, and the note states the blank-frame rule, the unchanged display-on windows and the register-gate timeline.
- **Timeline** — `GMEM_CLOSE` closes the graphics gate only when the display latch is set or the selector is neither 3 nor 0 (fail closed otherwise); `REG_CLOSE` keeps the timeline and only selector 0 leaves the register gate open while blank. `windows_active` is still decided from the latch.
- **Bus and memory** — deleted the selector-0 local-open block in `machine_bus.c`; the D-88 branch now documents selector 2 as its only applicable policy. Added `ivs_mm_gate_open` and routed both `ivs_mm_region_read` and `ivs_memsys_write` through it.
- **Ledger pointer** — repointed the `stic.access_gating_when_off` policy-refused row in `data/profile-dependents.json` at the new refusal line (`:390`), which names both accepted values.

## Verification

- `cmake --preset dev && cmake --build --preset dev` — pass.
- `build/dev/runner/ivs-run ... diag-gram-1-pass.ivss` — exit 0; all asserts pass, including `mem 38D0 == 0080` at 60,736 and `frame 1 pixel 0 0 == 1`.
- `build/dev/runner/ivs-run ... diag-gram-1-twin-drop.ivss` — exit 0; `mem 38D0 == 0000` at 60,736, `FFFF` at 75,000, both probe pixels background — the display-on window was not widened.
- `ctest --preset dev -R '^stic-table$'` — pass (generator still accepts the profile and fails closed on geometry).
- Generated selector read from the build tree: `.access_gating_when_off = 3u`.
- `grep -c ivs_mm_gate_open core/src/memmap/memsys.c` = 4 (definition, read use, write use, header comment).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - missing critical functionality] Repointed the profile-dependents evidence line**
- **Found during:** Task 1
- **Issue:** The `stic.access_gating_when_off` policy-refused row cited `cmake/IvsSticTable.cmake:375 value=grom-read-while-blank`; the generator edit moved that refusal to line 390, and the `profile-dependents-policy` check requires the cited line to hold the refusal call and the value token.
- **Fix:** Updated the row's `evidence` and `note` to `:390`, which names both accepted values.
- **Files modified:** data/profile-dependents.json
- **Commit:** a5a964e9

### Deferred to later plans (by design)

- The STIC expectation suite (`stic.window.gmem-edges`, `stic.blocked.gram-write`, `stic.disc.gram-store`, …) still encodes the old policy and is re-derived in plan 61-02; it was not run as part of this plan's verify.
- Snapshot literals, runner goldens, the `runner-scenarios.ids` outcome for `diag-gram-1-pass` (`guest-fail 10` -> `pass 0`) and the scenario `# expect-detail` retirement are plan 61-03/61-04 (D61-05, D61-06).

## Known Stubs

None.

## Threat Flags

None — the diff touches only the policy selector, the timeline gate and the gate accessor; no new endpoint, auth path, file access or trust boundary.

## Self-Check: PASSED

- `cmake/IvsSticTable.cmake`, `core/src/stic/stic_params.h`, `core/src/stic/stic_events.c`, `core/src/machine/machine_bus.c`, `core/src/memmap/memsys.c`, `data/profiles/intv-2609-ntsc-family-p1.json`, `data/profile-dependents.json` exist and are committed.
- Commits a5a964e9 and 840893be are ancestors of HEAD.
