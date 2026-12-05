---
id: SEED-261204-pqj
status: dormant
planted: 2026-12-04
planted_during: "v0.12.0 MAME Playability Reference, after upstream scope was frozen"
trigger_when: "When the reported gameplay geometry is visible again and the milestone opening can scope controller usability"
scope: "Medium: game-aware keyboard, Xbox and PlayStation defaults for an initial popular-title set, with optional on-screen help and user remapping; confirm phase shape during upstream scoping"
audit_acknowledged:
  milestone: v0.12.0
  at: 2026-12-05
  status: dormant
---

# Make Intellivision games pick-up-and-play

## Why this matters

**Owner direction, 2026-12-04.** The Intellivision's disc, keypad and three side buttons are unfamiliar to players using a modern controller. Game-specific overlay cards supplied the missing labels on the original hardware. The owner had trouble starting BurgerTime and wants popular games to feel immediately playable with a laptop keyboard, Xbox pad or PS5 DualSense, without having to translate keypad numbers by hand.

## When to surface

**Owner priority, 2026-12-04.** Defer controller presets and the player selection redesign until gameplay visuals are materially better. Use the [BurgerTime graphics seed](SEED-261204-q8m-burgertime-graphics-fidelity.md) for the visible blocker and revisit this seed once representative gameplay geometry is visible again.

## Initial title priorities

Start with **BurgerTime** and **Defender**, as requested by the owner. For the next eight profiles, use a ranked shortlist informed by several different sources rather than presenting one list as universal consensus: **Atlantis, River Raid, Pitfall!, Pole Position, Commando, Mouse Trap, Astrosmash, and Bump 'N' Jump**. All are in the owner's current playlist. The underlying comparisons and source links are in [the controller UX research note](../research/controller-defaults-ux.md).

## Desired player experience

- Loading a supported game selects a documented, game-specific default for keyboard, Xbox-style controllers and PlayStation/DualSense controllers.
- Labels explain game actions (for example, *pepper*, *fire*, or *smart bomb*) instead of requiring the player to memorize keypad numbers.
- An optional, easy-to-toggle controls card or controller diagram shows the current game's actions and the player's device bindings. Decide separately whether a touch-input overlay is useful; an informational guide for a physical controller is not the same feature as a touchscreen controller.
- Players can customize a game's mapping and restore its recommended default without changing other games.

## What the BurgerTime setup exposed

**Owner preference, 2026-12-04.** The D-pad should feel natural in a game with four-way movement. Offer the left stick as a second way to move where the host supports both, with up and down matching the screen. Keep movement and pepper on separate controls.

**Owner verification, 2026-12-04.** D-pad Up and Down worked after the corrected remap loaded. Choosing one or two players still felt counterintuitive. Horizontal motion was difficult to interpret while the chef was on an invisible ladder. Full four-way movement, stick direction, pepper and the start sequence still need explicit qualification when this work resumes.

**Observed in RetroArch 1.22.2 with IVS 0.7.1.** RetroArch can report that it loaded a remap even when it ignores the individual entries. The first profile used unprefixed button names, leaving D-pad Up, Left and Right assigned to the Intellivision side buttons. The owner reported pepper on D-pad presses and reversed vertical movement on the stick. The corrected profile for the original BurgerTime maps D-pad buttons to signed left-stick axes, swaps the stick's vertical signs to match IVS, and maps the south face button (Cross on DualSense, A on Xbox layout) and right trigger to pepper. The replacement file was loaded in RetroArch. Physical checks on DualSense and Xbox are separate evidence. [RetroArch remap loader](https://github.com/libretro/RetroArch/blob/v1.22.2/configuration.c)

**Acceptance for future profiles.** Check the exact cartridge variant, the active profile and the effective inputs the installed frontend sends. For BurgerTime, verify all four D-pad and stick directions, verify direction presses do not spend pepper, and verify pressing the primary action spends one pepper. Confirm that a fresh launch selects the profile and that a player can start from the title screen without knowing keypad numbers. Reuse this check for Defender with its own actions, then apply it to the rest of the shortlist.

## Scope and boundaries

**Recommendation for scoping:** keep game-specific action names, device translation and help presentation in the host/frontend layer; preserve the deterministic core's generic disc, keypad and side-button signals. Key profiles by verified cartridge identity and variant, not filename alone. Treat manuals, scans and overlay art as rights-bearing: record source/provenance, and create original diagrams rather than copying art unless use is documented as permitted.

Start with the first ten titles above, then decide how to expand coverage from measured player value and reliable control data.

## Breadcrumbs

- [Controller defaults UX research](../research/controller-defaults-ux.md)
- [Current libretro input table](../../data/expected/libretro-input.ids)
- [Libretro adapter contract](../../docs/libretro.md)
- [Existing playability feedback seed](SEED-261202-0ih-playability-feedback-loop.md)
