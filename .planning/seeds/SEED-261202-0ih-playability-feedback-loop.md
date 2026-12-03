---
id: SEED-261202-0ih
status: dormant
planted: 2026-12-02
planted_during: "After v0.8.0 The Real Executive (software v0.7.0)"
trigger_when: "At the next milestone opening, and when later milestones touch playability, input, video, audio, tests, or CI"
scope: "One playable fixture, an independent comparison path, and a small set of repeatable regression checks"
audit_acknowledged:
  milestone: v0.9.0
  at: 2026-12-03
  status: dormant
---

# Make playability measurable with lightweight tests

## Why this matters

**Owner direction, 2026-12-02.** Prioritize the gap between loading a cartridge and
playing it. Automate repeatable feedback as early as possible, with few GUI
steps and a cheap local loop that matches CI. Keep manual smoke tests available
for symptoms and judgments automation cannot yet resolve. Use original games or
redistributable homebrew as reusable test content. Compare the same behavior
against mature, independently implemented Intellivision emulators.

## When to surface

**Trigger.** Bring this seed into the very next milestone's roadmap refresh and
upstream scoping. Use it again when later work changes guest progress, input,
video, audio, or verification. Treat the owner's automation preference as settled.

## Evidence to carry forward

| Case | What is known |
|---|---|
| Atlantis | The owner reached gameplay and reported intermittent flicker and audio that sounded okay. A separate normal-speed RetroArch replay recorded patterned interruptions in the core's video, usually individual black frames between frames with graphics. The recording has varying audio with no digital clipping. One live still showed fast-forward active, and the separate recording reproduced black frames without that setting. |
| Astrosmash | The owner reported flicker and stutter. A local RetroArch replay captured frames repeatedly switching between game graphics and a flat fill. Display timing at the monitor remains unmeasured. |
| Defender | The owner saw recognizable graphics and flicker and thought audio sounded okay. The original keyboard profile reversed vertical disc directions. The local shared `ivs` profile was corrected and RetroArch loaded it. Physical-key gameplay after reload remains a separate check. |
| Thunder Castle | The owner heard music, saw flicker, and then got a black screen with a hum. Scripted input using the start sequence reproduced a persistent black picture with a short repeating tone followed by a constant PCM value. Idle also eventually went black. |
| Beauty and the Beast / Donkey Kong | Both cartridges loaded at the adapter boundary and stopped delivering new frames early. The owner reported a grey screen for the first and black with no audio for the second. Donkey Kong's emitted audio samples were silent. |
| Centipede | The owner saw the score and heard game audio but did not see enemies. A local scripted run produced graphics and audio. Enemy visibility needs its own check. |

The owner-local cartridges, system images, screenshots, recordings, and replays
are private investigation inputs. This table records behavior only. Each
symptom needs a distinguishing check. The current results leave open whether
any two symptoms share a cause.

## First slice for scoping

1. **Reproduce and localize one recurring failure.** Start with the intermittent
   black video frames, which already have both a human report and a raw-frame
   observation. Trace display enable and frame publication alongside machine
   progress, input, and audio. Turn the smallest proven cause into a test that
   fails on the old behavior and passes with the fix. Track boot stops and
   missing moving objects separately.
2. **Exercise a small playable program from boot through an objective.** Start
   from the existing original diagnostics and assembler. Prefer a tiny
   project-authored program with a visible title, controllable object, another
   moving object, a scored action or collision, and a sound. Track source and
   recipe, generate the ROM at build time, and feed a bounded logical input
   sequence. Assert that guest state and the separate video and audio outputs
   each progressed. Include an input-sensitive checkpoint and a negative control
   that would fail if the machine stopped, an object disappeared, or an input was
   ignored. Choose which predicates belong in the first slice from the observed
   fault.
3. **Run the same small fixture through independent emulators.** Evaluate jzIntv
   and MAME as candidates. Pin the reference version, model, firmware role,
   cartridge mapping, input timing, and observation points. Compare agreed
   behavior at those points, with documented tolerances for differences in host
   output. Keep reference disagreement visible. Agreement between this core's
   runner and its RetroArch adapter tests integration. Agreement with an
   independent emulator supplies separate evidence. Hardware conclusions still
   need hardware evidence.
4. **Keep the regular check cheap.** Reuse the local runner and current CI gate
   where possible. Put only a bounded, high-signal regression in the fast PR
   path, with a measured runtime and a meaningful failure control. Use local or
   scheduled runs for slower comparisons as the evidence and cost warrant.
   Retain a manual smoke row only where tooling cannot make the judgment.

## Fixture and evidence policy

- Prefer project-authored source fixtures that build with the existing tools.
  A homebrew candidate needs documented rights for the exact CI use, a license
  and notices, a reproducible recipe, and pinned identities. Apply the project
  fixture-manifest and gate rules when selecting it.
- Keep owner-local firmware, commercial images, and their captures outside Git
  and CI. Reproduce the behavior with a committed original vector when those
  inputs reveal a fault. A matching digest establishes identity.
- Separate guest progress, logical input, video, audio, and host presentation.
  Treat repeats as repeatability evidence, and attach provenance to any claim
  about expected behavior.

## Breadcrumbs

- [Prior boot investigation](../ops/SMOKE-2026-12-02-retroarch.md) and
  [v0.8.0 closure](../milestones/v0.8.0-MILESTONE-CLOSE.md)
- [Rolling roadmap](../ROADMAP.md) mid-horizon rows on the next real-content
  cause and a playable original program
- [Diagnostics and Lamp Tone](../../docs/diagnostics.md) and
  [fixture manifests](../../docs/fixture-manifest.md)
- [Shift-left, CI cost and rights policy](../AUTONOMY.md) and
  [current guardrails](../ops/GUARDRAILS-v0.8.md)
- [jzIntv project](https://github.com/jenergy/jzIntvImGui) and
  [MAME Intellivision driver](https://github.com/mamedev/mame/blob/master/src/mame/mattel/intv.cpp).
  Reference versions and fixture support are scoping work.
- [Atlantis recording attributed to original hardware](https://www.youtube.com/watch?v=_mCJhCkYJjc).
  A frame-level comparison is still pending.
