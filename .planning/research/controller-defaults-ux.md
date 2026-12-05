# Research: Intellivision game controls that feel familiar

**Researched:** 2026-12-04  
**Use:** Future milestone input, after the frozen v0.12.0 MAME Playability Reference scope. This note does not amend v0.12.0 or authorize autonomous execution.  
**Overall confidence:** MEDIUM. Emulator mechanics are documented by first-party sources; popularity lists use different datasets and are prioritization signals, not a canonical ranking.

## Recommendation

**[REC]** Build a small, rights-safe library of per-game control profiles in the host/frontend layer. Keep the deterministic machine core's disc, keypad and side-button signals generic. For each supported title, translate named game actions (for example, *move*, *pepper*, *fire*, *smart bomb*, *start*, *select player*) into those logical signals, then provide device profiles for keyboard, Xbox-style pads and PlayStation/DualSense pads. Let users override a title's profile and reset it to the recommended default.

Provide two complementary views: (1) a short, on-demand “Controls” card showing the actual keyboard/controller mapping for the selected game; and (2) optionally, a keypad/controller diagram that shows the title's function labels. A physical controller needs an informational overlay; a touchscreen overlay is a separate interactive input surface. Make the helper toggleable and keep it clear of important gameplay. Avoid teaching users raw keypad numbers where a game action name is known.

**[INF]** This is a host/product feature rather than emulated hardware behavior. It can read the loaded content identity and its profile, then present a friendly map without changing how the guest machine sees a controller. Profiles should be keyed by a verified cartridge identity plus variant, not only a filename, because names can differ and variants can have different controls.

## What existing products do

| Product/source | Observed pattern | Relevance |
|---|---|---|
| RetroArch | Core remaps change what a core receives; it supports saving a remap for one game. Its overlay format describes transparent images, input hitboxes, optional per-button images and multiple switchable overlays. | Use per-game mappings as a proven precedent. RetroArch overlays primarily serve touch/mouse input; an informational diagram for a physical DualSense is a different job. [Input and Controls](https://docs.libretro.com/guides/input-and-controls/), [Input Overlays](https://docs.libretro.com/development/retroarch/input/overlay/) |
| MAME 0.289 | General input assignments coexist with assignments for the currently running system. Its configuration system supports per-game and per-system settings. | Keep global device bindings separate from title-specific control semantics. [MAME UI: Configuring inputs](https://docs.mamedev.org/usingmame/ui.html#configuring-inputs), [Multiple Configuration Files](https://docs.mamedev.org/advanced/multiconfig.html) |
| Intellivision Sprint (Atari) | Atari advertises 92 redesigned overlays across 45 built-in games; the box lists 96 single-sided overlays. | The source console's own usability solution was game-specific labeling on the controller. Replacing that cue is central to “pick up and play.” Do not copy Atari/Mattel overlay artwork without permission. [Atari product page](https://atari.com/pages/intellivision-sprint) |

## Game priority from rankings and the owner's library

There is no single “everyone's top 10.” Three public lists disagree because they use different evidence: converted magazine review scores, weighted user ratings, and a separate aggregate ranking. The historical magazine dataset has 168 scores over 87 games, but ranks only 27 games with at least three reviews. Use overlap to choose an initial usability batch, not to claim objective quality.

| Candidate in owner's playlist | Historical magazine list | IGDB list | Game Ranks list | Priority note |
|---|---:|---:|---:|---|
| BurgerTime! | 4 | 2 | 2 | Clear cross-list signal; owner is trying it now. |
| Atlantis | 9 | 4 | 6 | Appears in all three top tens. |
| River Raid | — | 1 | 4 | High in both user/aggregate lists. |
| Pitfall! | — | 3 | 1 | High in both user/aggregate lists. |
| Pole Position | — | 7 | 3 | High in both user/aggregate lists. |
| Commando | — | 5 | 5 | High in both user/aggregate lists. |
| Mouse Trap | — | 6 | 9 | High in both user/aggregate lists. |
| Astrosmash | — | — | 7 | Strongly ranked in one list; good variety candidate. |
| Bump 'N' Jump | — | 11 | 10 | Near the top ten in both user/aggregate lists. |
| Defender | — | — | — | Include in the first batch because the owner explicitly requested it; rankings are not a reason to defer it. |

The owner's playlist contains all ten titles above, including distinct original and hack/variant entries where noted. `Advanced D&D - Treasure of Tarmin` is also present, but should not be silently treated as *Advanced Dungeons & Dragons Cartridge* (often called *Cloudy Mountain*) from the ranking lists; that is a different title. The recommended first usability batch is therefore BurgerTime and Defender first, followed by the other eight titles above. Ranking sources: [magazine-review scores](https://neurocontrarian.github.io/game-mag-ratings/best/intellivision.html), [IGDB weighted ratings](https://www.igdb.com/top-100/games/platform/intellivision), and [Game Ranks](https://gameranks.gg/rankings/platforms/best-intellivision-games).

## Known control semantics for the first two profiles

- **[OBS] BurgerTime:** the scanned Mattel manual describes four-way disc movement, any side button for pepper (usable while moving), speed choices at the title screen, a one/two-player choice, then ENTER to begin. The extracted text for the player-choice key is OCR-noisy; verify that one key from the page image or a legal local copy before freezing a profile. [Manual transcription/scan](https://manualzz.com/doc/11832884/mattel-electronics-burgertime-video-game-instruction-manual). A separate contemporary instruction guide should resolve the exact player-selection sequence before it is made machine-readable.
- **[OBS] Defender:** the Atarisoft manual says the disc moves up/down/right/left, either lower action button fires missiles, and either top action button detonates a smart bomb. [Manual transcription/scan](https://manuals.plus/m/769d6656b373782873404ea63b484d870928854545a3f9372947ed1de2d730da).
- **[REC] First-pass DualSense feel:** left stick for movement; Cross as the primary action (pepper/fire); Circle or Triangle for secondary actions such as smart bomb; Options for Enter/start; map title-screen keypad choices to easy-to-reach face/shoulder buttons and show their labels in the controls card. These are proposals until exercised in-game and should be separately chosen for each game.

## Project boundary and risks

- **[OBS]** The current project pins one generic libretro controller table in `data/expected/libretro-input.ids`: keypad keys, 16-way disc directions and three side controls map to abstract RetroPad inputs. It is not a title/action database. RetroArch supplies the physical-controller-to-RetroPad layer.
- **[INF]** Adding names such as “pepper” or “smart bomb” to the deterministic machine core would mix game interpretation with hardware input. Keep those names in host-facing content profiles; leave `IVS_CTRL_*` and machine input timing as the lower-level signals.
- **[REC]** Store only concise functional control labels/mappings plus provenance and confidence. Treat game manuals, scanned overlays and overlay art as rights-bearing under the project policy. Do not commit or ship scans or copied artwork without documented permission; prefer original generic controller drawings populated from verified facts.
- **[REC]** Make device labels truthful: “Cross” for DualSense, the corresponding named button for Xbox, and keyboard keys for desktop. Autoconfiguration identifies hardware; the game profile explains the role of each button. Keep user remaps local and distinguish defaults from user overrides.
- **[UNK]** Exact best mappings for the rest of the first batch remain to be derived from each game's correct manual/overlay and confirmed against the actual cartridge variant. A game title/ranking list alone is not sufficient evidence for its control layout.

## Sources and evidence notes

- Libretro, [Input and Controls](https://docs.libretro.com/guides/input-and-controls/) and [Input Overlays](https://docs.libretro.com/development/retroarch/input/overlay/) — current first-party frontend documentation.
- MAME, [MAME's User Interface](https://docs.mamedev.org/usingmame/ui.html) and [Multiple Configuration Files](https://docs.mamedev.org/advanced/multiconfig.html) — current versioned documentation (0.289 at retrieval).
- Atari, [Intellivision Sprint product page](https://atari.com/pages/intellivision-sprint) — first-party product description.
- Ranking sources above — secondary datasets with different methodologies; use for prioritization only.
- Mattel BurgerTime and Atarisoft Defender manuals above — original manual content hosted by third-party repositories; factual consultation only, no assets copied.
