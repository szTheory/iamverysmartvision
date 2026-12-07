---
phase: 55-launch-a-project-owned-demo-without-content
reviewed: 2026-12-07T03:10:45Z
depth: standard
files_reviewed: 16
files_reviewed_list:
  - data/expected/tests/runner-process.ids
  - tests/ivs_libretro_probe.c
  - tests/ivs_libretro_refusals.c
  - tests/runner-process-tap.sh
  - host/libretro/ivs_libretro.c
  - host/CMakeLists.txt
  - tests/CMakeLists.txt
  - host/libretro/ivs_retro_libretro.info.in
  - data/expected/rights-pinned.ids
  - tools/check/libretro-info.sh
  - docs/handoffs.md
  - host/libretro/ivs_libretro.h
  - data/expected/libretro-info.ids
  - docs/libretro.md
  - data/expected/important-gates.ids
  - data/expected/important-gates-count.ids
findings:
  critical: 0
  warning: 2
  info: 2
  total: 4
  necessity: 0
status: issues_found
---

# Phase 55: Code Review Report

**Reviewed:** 2026-12-07T03:10:45Z  
**Depth:** standard  
**Files Reviewed:** 16  
**Status:** issues_found

## Summary

The adapter's exact-NULL branch, ordinary content path, reload lifecycle, generated fixture wiring, metadata handoff, and runner observations were reviewed against the Phase 55 contract. I found two warnings: the new environment command is not covered by the ABI value pin, and the probe's argument parsing rejects valid paths beginning with `-`. Two stale comments also need correction. No critical issue was found; no tests were run during this read-only review.

## Narrative Findings (AI reviewer)

### Warnings

#### WR-01: No-game environment command is missing from the ABI shape pin

**Severity:** WARNING  
**File:** `host/libretro/ivs_libretro.h:129`  
**Issue:** `IVS_RETRO_ENVIRONMENT_SET_SUPPORT_NO_GAME` is a new ABI value, but `tests/ivs_libretro_shape.c:121-126` and `data/expected/libretro-abi-shape.ids:77-80` still cover only four environment commands. The dynamic fake frontend switches on the same header constant as the module, so that integration check would still pass if the numeric value drifted away from the frontend ABI value. The current value is 18, but this newly exposed ABI boundary is not independently pinned.  
**Fix:** Add the command to the shape probe and its expected rows with the independent expected value `18`; update the command-count comments and keep the shape comparison live.

#### WR-02: Probe cannot accept dash-prefixed relative paths

**Severity:** WARNING  
**File:** `tests/ivs_libretro_probe.c:1470-1477`  
**Issue:** The parser decides that `argv[2]` is an option whenever it starts with `-`, and separately rejects a dash-prefixed `argv[3]`. A valid relative system directory or content filename such as `-fixtures` or `-cart.ivsc` is therefore parsed as an option and cannot be passed to the live probe. Current runner invocations use absolute paths, so they avoid this edge case.  
**Fix:** Add an explicit `--` path delimiter or parse the positional path pair by mode without using the first character of a path to distinguish it from an option.

### Info

#### IN-01: Metadata template claims CMake does not name the runtime file

**Severity:** INFO  
**File:** `host/libretro/ivs_retro_libretro.info.in:2-6`  
**Issue:** The comment says non-membership can be checked because no non-comment line in `host/CMakeLists.txt` names the `.info`. The new `configure_file` call names the template and generated `.info` at `host/CMakeLists.txt:103-104`, so that stated check is now false even though the generated file remains build-only.  
**Fix:** Clarify that CMake intentionally names the build-tree copy, while install/package and release inventories prove the artifact is not distributed.

#### IN-02: Environment callback comments still say the module issues four commands

**Severity:** INFO  
**File:** `tests/ivs_libretro_probe.c:347`; `tests/ivs_libretro_refusals.c:217-218`  
**Issue:** The module now issues five environment commands, including `SET_SUPPORT_NO_GAME`, but both callback comments still describe four. The probe handles the fifth command, while the source-included access harness intentionally returns unsupported for it, so the comments no longer accurately describe either callback's behavior.  
**Fix:** Update the probe comment to say five commands; describe the refusal harness as handling the subset it needs and explicitly note that it ignores the capability command.

---

_Reviewed: 2026-12-07T03:10:45Z_  
_Reviewer: the agent (gsd-code-reviewer)_  
_Depth: standard_
