---
id: SEED-261204-pqj
status: dormant
planted: 2026-12-04
planted_during: "v0.12.0 MAME Playability Reference, after upstream scope was frozen"
trigger_when: "At the first milestone opening after v0.12.0 closes, and whenever host input or controller UX is scoped"
scope: "Medium: game-aware keyboard, Xbox and PlayStation defaults for an initial popular-title set, with optional on-screen help and user remapping; confirm phase shape during upstream scoping"
---

# Make Intellivision games pick-up-and-play

## Why this matters

**Owner direction, 2026-12-04.** The Intellivision's disc, keypad and three side buttons are unfamiliar to players using a modern controller. Game-specific overlay cards supplied the missing labels on the original hardware. The owner had trouble starting BurgerTime and wants popular games to feel immediately playable with a laptop keyboard, Xbox pad or PS5 DualSense, without having to translate keypad numbers by hand.

## When to surface

**Trigger.** Bring this seed into the first milestone opening after the frozen v0.12.0 MAME Playability Reference is completed. Revisit it sooner only if an approved scope change explicitly adds host/controller usability.

## Initial title priorities

Start with **BurgerTime** and **Defender**, as requested by the owner. For the next eight profiles, use a ranked shortlist informed by several different sources rather than presenting one list as universal consensus: **Atlantis, River Raid, Pitfall!, Pole Position, Commando, Mouse Trap, Astrosmash, and Bump 'N' Jump**. All are in the owner's current playlist. The underlying comparisons and source links are in [the controller UX research note](../research/controller-defaults-ux.md).

## Desired player experience

- Loading a supported game selects a documented, game-specific default for keyboard, Xbox-style controllers and PlayStation/DualSense controllers.
- Labels explain game actions (for example, *pepper*, *fire*, or *smart bomb*) instead of requiring the player to memorize keypad numbers.
- An optional, easy-to-toggle controls card or controller diagram shows the current game's actions and the player's device bindings. Decide separately whether a touch-input overlay is useful; an informational guide for a physical controller is not the same feature as a touchscreen controller.
- Players can customize a game's mapping and restore its recommended default without changing other games.

## Scope and boundaries

**Recommendation for scoping:** keep game-specific action names, device translation and help presentation in the host/frontend layer; preserve the deterministic core's generic disc, keypad and side-button signals. Key profiles by verified cartridge identity and variant, not filename alone. Treat manuals, scans and overlay art as rights-bearing: record source/provenance, and create original diagrams rather than copying art unless use is documented as permitted.

Start with the first ten titles above, then decide how to expand coverage from measured player value and reliable control data. The current v0.12.0 scope is frozen and remains unchanged by this seed.

## Breadcrumbs

- [Controller defaults UX research](../research/controller-defaults-ux.md)
- [Current libretro input table](../../data/expected/libretro-input.ids)
- [Libretro adapter contract](../../docs/libretro.md)
- [Existing playability feedback seed](SEED-261202-0ih-playability-feedback-loop.md)
