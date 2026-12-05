---
id: SEED-261204-q8m
status: dormant
planted: 2026-12-04
planted_during: "v0.12.0 MAME Playability Reference, after upstream scope was frozen"
trigger_when: "At the first milestone opening after v0.12.0 closes, when emulator video fidelity, STIC output, or frame timing is scoped"
scope: "Medium: reproduce and diagnose reported BurgerTime missing scene geometry and flicker, then add rights-safe frame-level regression evidence for the confirmed cause"
---

# Investigate BurgerTime scene rendering and flicker

## Why this matters

**Owner report, 2026-12-04; not independently reproduced.** The owner's RetroArch capture of BurgerTime appears to omit most of the platforms and ladder structure visible in the longplay comparison. The owner also reports flicker before gameplay starts and around the player's death, while normal play looked stable. These symptoms make the game look incomplete and leave open whether the cause is emulation output, host presentation, game state, or expected hardware behavior.

## When to surface

**Trigger.** Bring this seed into the first milestone opening after the frozen v0.12.0 MAME Playability Reference is completed, when the upstream scope includes video fidelity, STIC rendering, or frame timing.

## Scope estimate

**Medium.** First capture a deterministic reproduction and identify the affected video path. Compare raw core frames separately from host presentation so missing STIC output can be distinguished from scaling or display artifacts. Confirm whether the reported flicker is authentic timing behavior or an emulator defect. Add a compact frame-level regression fixture or trace for the confirmed cause; use only ROMs and visual references whose local use and provenance are documented.

## Evidence and unknowns

- Owner-provided BurgerTime gameplay capture shows large black areas and missing level geometry compared with the owner's [longplay reference](https://www.youtube.com/watch?v=XMmMgEHdw9U).
- The owner reports a flickering display before starting the game and around death; they did not notice flicker during ordinary play.
- No local reproduction, raw-frame capture, ROM identity check, or independent assessment of authentic BurgerTime hardware behavior has been performed yet.
- The attached conversation images are evidence supplied by the owner; no copyrighted game image or ROM has been copied into the repository.

## Guardrails

- Keep deterministic raw core video separate from host scaling, window presentation, and display timing.
- Do not assume every visible flicker is a bug; compare against a documented hardware or trusted emulator reference before changing behavior.
- Prefer generated test programs, traces, and rights-cleared fixtures. Do not commit or redistribute BurgerTime ROMs, scans, or copied game artwork.
- The current v0.12.0 scope remains frozen; this seed does not authorize implementation in that milestone.

## Breadcrumbs

- STIC frame/event rendering: [`core/src/stic/stic_frame.c`](../../core/src/stic/stic_frame.c), [`core/src/stic/stic_events.c`](../../core/src/stic/stic_events.c), [`core/src/stic/stic_lines.c`](../../core/src/stic/stic_lines.c), [`core/src/stic/stic_mob.c`](../../core/src/stic/stic_mob.c)
- Video notes and existing frame-level evidence: [`docs/video/`](../../docs/video/), [`data/video/`](../../data/video/), [`tests/video/`](../../tests/video/)
- RetroArch host adapter: [`host/libretro/ivs_libretro.c`](../../host/libretro/ivs_libretro.c)
