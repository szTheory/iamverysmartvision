---
id: SEED-261204-q8m
status: dormant
planted: 2026-12-04
planted_during: "v0.12.0 MAME Playability Reference, after upstream scope was frozen"
trigger_when: "Immediate roadmap retriage requested by the owner on 2026-12-04"
scope: "Medium: reproduce and diagnose reported BurgerTime missing scene geometry and flicker, then add rights-safe frame-level regression evidence for the confirmed cause"
audit_acknowledged:
  milestone: v0.12.0
  at: 2026-12-05
  status: dormant
---

# Investigate BurgerTime scene rendering and flicker

## Why this matters

**Owner report, 2026-12-04; not independently reproduced.** The owner's RetroArch capture of BurgerTime appears to omit most of the platforms and ladder structure visible in the longplay comparison. The owner also reports flicker before gameplay starts and around the player's death, while normal play looked stable. These symptoms make the game look incomplete and leave open whether the cause is emulation output, host presentation, game state, or expected hardware behavior.

## When to surface

**Owner priority, 2026-12-04.** Scope visible gameplay repair before further controller usability work. The missing ladders prevented the owner from seeing when the chef was on a ladder and made normal movement restrictions look like bad controls.

## Scope estimate

**Medium.** First capture a deterministic reproduction and identify the affected video path. Compare raw core frames separately from host presentation so missing STIC output can be distinguished from scaling or display artifacts. Confirm whether the reported flicker is authentic timing behavior or an emulator defect. Add a compact frame-level regression fixture or trace for the confirmed cause; use only ROMs and visual references whose local use and provenance are documented.

## Evidence and unknowns

- Owner-provided BurgerTime gameplay capture shows large black areas and missing level geometry compared with the owner's [longplay reference](https://www.youtube.com/watch?v=XMmMgEHdw9U).
- The owner reports a flickering display before starting the game and around death; they did not notice flicker during ordinary play.
- The MIT Press book *Intellivision*, chapter 4, identifies the original ladder segment as a static background card and describes its blue rungs against black. That narrows the missing geometry investigation to the background data path without identifying where it failed. [Book discussion and figure](https://www.intellivision.us/intvlibrary/Intellivision_Book.pdf#page=143)
- RetroArch's local log identified the regular BurgerTime entry and IVS 0.7.1. Inspection of the owner's running frontend also showed the symptom. The raw core frame, exact cartridge revision, deterministic trigger and authentic transition behavior have not been established.
- The attached conversation images are evidence supplied by the owner; no copyrighted game image or ROM has been copied into the repository.

## Guardrails

- Keep deterministic raw core video separate from host scaling, window presentation, and display timing.
- Do not assume every visible flicker is a bug; compare against a documented hardware or trusted emulator reference before changing behavior.
- Prefer generated test programs, traces, and rights-cleared fixtures. Do not commit or redistribute BurgerTime ROMs, scans, or copied game artwork.
- Scope and execution authority come from the active milestone records.

## Breadcrumbs

- STIC frame/event rendering: [`core/src/stic/stic_frame.c`](../../core/src/stic/stic_frame.c), [`core/src/stic/stic_events.c`](../../core/src/stic/stic_events.c), [`core/src/stic/stic_lines.c`](../../core/src/stic/stic_lines.c), [`core/src/stic/stic_mob.c`](../../core/src/stic/stic_mob.c)
- Video notes and existing frame-level evidence: [`docs/video/`](../../docs/video/), [`data/video/`](../../data/video/), [`tests/video/`](../../tests/video/)
- RetroArch host adapter: [`host/libretro/ivs_libretro.c`](../../host/libretro/ivs_libretro.c)
