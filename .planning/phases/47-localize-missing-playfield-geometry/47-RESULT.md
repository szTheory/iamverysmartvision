# Phase 47: Bounded Geometry Finding

**Verdict:** The authored FGBG scene and its consumer callback pass the frozen pixel oracle. The omitted-pattern and stalled-progress controls fail for their named predicates. No relevant geometry defect was reproduced, so the evidence does not activate a repair.

## Symptom and scope

The reported symptom was visible sprites with difficult-to-read BurgerTime platform and ladder geometry. The title, exact media revisions, operation, and raw failing frame remain unverified. This result qualifies only the project-authored scenes and paths below; it does not establish title compatibility.

## Source and oracle provenance

The static baseline used `data/scenarios/diag-stic-fgbg-pass.ivss`, its matching golden file, and the project-authored F-D1 frame derivation. The paired scene was generated in scratch from `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm`; it added BACKTAB words `020B`/`0A14`, a solid GRAM card, and a 2,048-byte generated GROM with the authored eight-byte card-1 pattern `80 42 24 18 20 02 81 00` at offset 8. The expected pixels and cycle/tick limits are frozen in [47-ORACLE.md](47-ORACLE.md). The initial oracle commit `e04ff1172b83b77324314ef1d6d25a5a51d20acf` precedes the baseline and is an ancestor of the measured run; its omission contingency was appended before the paired scene was run.

All runner executions used the Release preset, project assembler and packer, the same generated IVSS for positive and controls, neutral input, a 260,000-tick runner cap, a 10,000 ms scenario wall cap, a 30-second process watchdog, and four captured slots (61,184-byte maximum). Only report scalars are retained here; generated firmware, cartridge, GROM, frame captures and raw reports stayed in task scratch and are removed after the summary records verification.

## Observed results

| Route | Expected | Observed |
|---|---|---|
| Existing FGBG baseline | 25 existing assertions pass, with a delivered frame | 25/25 pass; one 159×96 frame, 15,296 video bytes, frame hash `86b80eb73c51152ac252a1bbebcc86ead4535ac9ebdbf2a346bd8bf1b0383596` |
| Paired authored scene | Guest progress, BACKTAB stores, frames 1 and 3, sprite and GROM/GRAM samples pass | 35/35 pass; marker `02F1=0002` at tick 150,020 and `02F1=0004` at tick 260,020; `0254=020B`, `0255=0A14`; frames 1 and 3 displayed; four slots delivered (61,184 bytes); sprite sample `(58,40)=5` |
| GROM omission | Only GROM foreground samples fail while progress and other pixels stay live | Exactly six failures: `(32,32)`, `(34,36)`, `(38,37)` in frames 1 and 3, expected index 3 and observed background index 1. The six GROM clear-bit samples, four GRAM samples, sprite, markers, display and four-slot count pass; 29/35 assertions pass. |
| Stalled progress | Early marker rejects; early frame and sprite observations remain live | Marker assertion 1 fails (`02F1` expected 2, got 0); the other nine early assertions pass, including both BACKTAB words, displayed frame 1 and sprite sample. The runner stops at this failure; terminal-step assertions are `not-run`. Two frames (30,592 bytes) were delivered. |

The positive guest observation overshot each requested tick by 20 ticks, matching the runner report. The frozen row-4 fetch prediction was tick 89,720 for frame 1; slot 1 and slot 3 end at ticks 119,472 and 238,944. No latch or composition drill-down was needed because all hand-derived native pixels matched in both displayed frames. The controls show the judge detects an omitted observed feature and rejects a frozen guest while preserving independent live signals.

## Callback and presentation boundary

The existing Release-built libretro module used the same generated cartridge and project-authored system files. A scratch adaptation of `tests/ivs_libretro_probe.c` called `retro_run` five times and read samples inside each callback's lifetime. The positive delivered five non-null callbacks at 159×96 with pitch at least 636; the callback judge matched all 18 samples at ordinals 1 and 3. The XRGB values follow the project's single preview-palette conversion: indices 1, 3, 4 and 5 map to `002222AA`, `00CC8822`, `00228822` and `0022AAAA` respectively. This is a preview conversion, not a hardware color claim. The same callback judge rejected its no-callback and NULL-data stand-ins.

With only the eight generated GROM pattern bytes zeroed, the callback delivered the same five live frames and rejected exactly the six GROM foreground samples: expected `00CC8822`, got `002222AA`. Both GRAM pixels, clear-bit pixels, sprite pixel, callback count, dimensions, pitch and pointer checks remained valid. Thus the adapter conversion/submission path did not reproduce the reported loss for this authored scene.

Host presentation remains unobserved. RetroArch was already open at its main menu in the user's session; it was left untouched. A separate bounded `RetroArch --help` attempt returned no output before its isolated process-group wrapper terminated it, so no second frontend session was started. A future presentation check needs a separate task-local frontend instance, the same authored cartridge and system files, and a comparison of its displayed output against these callback samples. No application preference or running session was changed.

## Disposition and reopening condition

This is a bounded no-reproduction result for the authored static and moving scenes. It names no failing guest, row-latch, card, composition, native-slot, or callback boundary. The distinct transition-flicker report was not exercised; a steady scene gives no transition basis. Under the frozen activation rule, Phase 48 is deferred because no relevant failing geometry witness was found, and Phase 49 is deferred because no permitted deterministic transition sequence with independent expected frames was available. Neither conditional requirement is marked complete.

Reopen geometry localization with a permitted, rights-cleared raw title observation or another deterministic witness that shows the suspected missing geometry on an exact profile, with its matching content revision, operation/input, and frame sequence. Include enough guest progress and frame observations to tell whether the discrepancy begins before the row latch, in card/composition, in slot delivery, or at the consumer. Reopen transition work separately with a permitted before/during/after sequence and an independent display-state and frame-cadence expectation. BurgerTime behavior remains unverified; no owner action is needed to complete this authored investigation.
