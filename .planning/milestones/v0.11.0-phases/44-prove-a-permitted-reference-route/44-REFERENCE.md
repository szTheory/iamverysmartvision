# Phase 44 Reference Route Decision

**Date:** 2026-12-04
**Outcome:** No-go for the pinned candidate, based on source inspection.
**Execution status:** No build, launch, guest run, or runtime probe was performed; no runtime evidence exists.

## Candidate and license

The candidate was FujiNetWIFI/jzIntv at immutable source commit [`fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700`](https://github.com/FujiNetWIFI/jzintv/commit/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700). The pinned [`COPYING.txt`](https://github.com/FujiNetWIFI/jzintv/blob/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700/COPYING.txt) is GNU GPL version 2; the pinned [README](https://github.com/FujiNetWIFI/jzintv/blob/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700/README.md) describes GPL v2-or-later. Under the existing D-97 owner direction, a local-only build after pin and license review was permitted. No build was needed for the source-level decision.

The README lists a C/C++ toolchain and SDL2 development files as build prerequisites. The host has Apple Clang, Xcode, SDL2 2.32.70, and `sdl2-config`; no package was installed. These are inspected prerequisites only, not a successful build result.

The README says ordinary operation needs EXEC, GROM, and game images, and identifies stock images as copyrighted and excluded. No stock, embedded mini, owner-held, or other third-party firmware or media was used. The project-authored boot stub and zero-GROM stand-in are not proof of standard firmware compatibility; no boot/cart inputs were generated or tested.

## Failed prerequisite

At the pinned source, the documented `--gui-mode` stdin handler in [`src/jzintv.c`](https://github.com/FujiNetWIFI/jzintv/blob/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700/src/jzintv.c) accepts pause, quit, and reset. The [debugger guide](https://github.com/FujiNetWIFI/jzintv/blob/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700/doc/jzintv/debugger.txt) describes run/step, breakpoints, state inspection, and scripts of debugger commands. The [usage source](https://github.com/FujiNetWIFI/jzintv/blob/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700/src/cfg/usage.c) documents keyboard/controller bindings and input devices. These inspected interfaces provide no tick-scheduled logical-controller event feed; the documented keyboard/controller path is interactive host input.

That missing deterministic input interface is the first specific failed prerequisite. The committed [`beacon-catch-objective.ivss`](../../../data/scenarios/beacon-catch-objective.ivss) requires KEY_3 at 100,000 ticks, neutral at 160,000, KEY_9 at 220,000, and neutral at 280,000. Its named guest samples are at 119,472 / 179,208 / 238,944 / 298,680 ticks, with expected port bytes `$DE` / `$FF` / `$DB` / `$FF`. Interactive key presses do not demonstrate delivery at those emulated ticks.

## Probe boundary and limits

This is a **source-level no-go**, not a runtime result. No jzIntv build, launch, guest execution, elapsed probe measurement, bounded liveness check, semantic observation, or raw A/V comparison occurred. Therefore custom boot/GROM acceptance, cartridge mapping, guest-state access, repeatability, and raw video/audio availability remain untested. The source inspection supports only the missing-interface finding.

The current bounded PATH eligibility check found neither `mame` nor `mame64`. This only closes the frozen conditional pre-existing-executable check; Phase 41's prior MAME finding remains historical and is not presented as new emulator evidence. No global search or installation was performed.

## Reversal condition

Reopen the comparison only when a permitted independent candidate accepts tick-scheduled logical input and exposes the required guest observations using project-authored media, or when an independently reproducible alternative route supplies equivalent evidence within the frozen rights boundary. A source patch or project-linked injector would change the frozen scope and needs a new scope decision. Phase 45 and ORACLE-04 are deferred until that reversal condition is met.

The task-owned sparse source checkout and research scratch were removed before handoff. No source, binary, generated media, log, or capture was added to the repository, CI, package, or release.
