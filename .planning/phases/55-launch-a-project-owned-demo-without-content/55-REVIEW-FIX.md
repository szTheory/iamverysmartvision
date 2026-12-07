---
phase: 55-launch-a-project-owned-demo-without-content
fixed_at: 2026-12-07T03:23:42Z
review_path: .planning/phases/55-launch-a-project-owned-demo-without-content/55-REVIEW.md
iteration: 1
findings_in_scope: 4
fixed: 4
skipped: 0
status: all_fixed
---

# Phase 55: Code Review Fix Report

**Fixed at:** 2026-12-07T03:23:42Z
**Source review:** `.planning/phases/55-launch-a-project-owned-demo-without-content/55-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 4
- Fixed: 4
- Skipped: 0

## Fixed Issues

### WR-01: No-game environment command is missing from the ABI shape pin

**Files modified:** `tests/ivs_libretro_shape.c`, `data/expected/libretro-abi-shape.ids`
**Commit:** `85502e359f9f87d6f712556307baf2cd6e8a7a51`
**Applied fix:** Added `IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME` to the shape probe and appended the independent expected value `18` in emitted order. Existing expected rows and comments remain unchanged; a dated note records the new 62-row total and explains why the value must be independent of the header.

### WR-02: Probe cannot accept dash-prefixed relative paths

**Files modified:** `tests/ivs_libretro_probe.c`, `tests/runner-process-tap.sh`, `data/expected/tests/runner-process.ids`
**Commit:** `e63ed62d84f47610b7e31ec8dc4515614278b419`
**Status:** fixed and verified by the full automated suite
**Applied fix:** Added the explicit `<module> -- <system dir> <cart path>` form while preserving the existing positional form. Added a watchdog-bounded runner-process case that supplies dash-prefixed relative paths for both system directory and cartridge and requires the live probe to load the cartridge and deliver at least two frames.

### IN-01: Metadata template claims CMake does not name the runtime file

**Files modified:** `host/libretro/ivs_retro_libretro.info.in`
**Commit:** `c3834f1bca32c199bc42dcbf8b24b1a7894c2ed2`
**Applied fix:** Clarified that CMake intentionally copies the tracked template beside the module in the build tree, while install, package and release inventories establish that the generated metadata is not distributed.

### IN-02: Environment callback comments still say the module issues four commands

**Files modified:** `tests/ivs_libretro_probe.c`, `tests/ivs_libretro_refusals.c`
**Commit:** `475326333c010e7301e7678c3da3c6bc42383688`
**Applied fix:** Updated the dynamic probe comment to describe all five commands. Clarified that the refusal harness answers the four commands its cases need and returns unsupported for `SET_SUPPORT_NO_GAME`.

## Verification

All checks ran in the main checkout because `workflow.use_worktrees` is `false`.

- WR-01: rebuilt `ivs_libretro_shape`; `tools/check/libretro-shape.sh` passed with `62/62` rows.
- WR-02: `sh -n tests/runner-process-tap.sh` passed; rebuilt `ivs_libretro_probe`; ran the live probe with a 15-second timeout from a scratch directory using `-libretro-path-sys` and `-libretro-path-cart.ivsc`. It delivered two frames through the supplied paths.
- IN-01: re-read the changed template comment, checked the CMake `configure_file` declaration and distribution inventories, and ran `git diff --check`.
- IN-02: rebuilt `ivs_libretro_probe` and `ivs_libretro_refusals`; `git diff --check` passed.
- Post-fix full dev suite: `ctest --preset dev --output-on-failure` passed 22/22 in 57.29 seconds; `runner-process` passed in 40.90 seconds and includes the dash-path case.
- Post-fix local gate: `sh tools/gate.sh` passed all 38 steps and 420 controls, including the independent ABI shape check, runner cases, hygiene checks, important-gates inventory, and staged install check.
- Portable `$HOME` references in the phase plans and relative links in the UI review resolved the earlier tree-hygiene failures. `sh tools/check/steps/hygiene.sh` and `hygiene-history.sh` both passed after that cleanup.

---

_Fixed: 2026-12-07T03:23:42Z_  
_Fixer: the agent (gsd-code-fixer)_  
_Iteration: 1_
