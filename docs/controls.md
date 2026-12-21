# Controls and quick start

The libretro core's controls card. The README inside the player archive carries the same card.
The system files and the cartridge wrapper it names are described in [libretro.md](libretro.md) and
in that README. No sentence here is an observation of a device or a frontend. [nc]

## Quick start

1. Put `exec.bin` and `grom.bin` in the frontend's system directory.
2. Wrap your own cartridge dump with `ivs_flatwrap`.
3. Launch the `.ivsc` file with this core.

START sends ENTER.

Hold SELECT and the south face button for one player, or SELECT and the north face button for two, then press START.

Hold SELECT for the keypad layer.

The frontend's Controls screen maps a physical button to each position; its restore-default action returns the bindings to this card.

A saved ivs_dpad_first=disabled option is reported in the frontend's log.

A per-content .opt replaces the global option values for that content; deleting config/ivs/<content stem>.opt restores them.

## Keypad-first scheme (ivs_dpad_first: disabled)

```text
RetroPad position    Control it gives
south face button    KEY 1
west face button     KEY 2
east face button     KEY 3
north face button    KEY 4
left shoulder        KEY 5
right shoulder       KEY 6
left trigger         KEY 7
right trigger        KEY 8
left stick click     KEY 9
right stick click    KEY 0
select button        KEY CLEAR
start button         START (ENTER)
D-pad up             ACTION 3
D-pad left           ACTION 1
D-pad right          ACTION 2
D-pad down           nothing
Left stick           the 16 disc directions: N NNE NE ENE E ESE SE SSE S SSW SW WSW W WNW NW NNW
Right stick          nothing
```

## D-pad-first scheme (ivs_dpad_first: enabled)

```text
RetroPad position    Control it gives          With SELECT held
D-pad                8 disc directions: N NE E SE S SW W NW
Left stick           the 16 disc directions, while the D-pad is neutral
north face button    ACTION 3                  KEY 2
south face button    ACTION 1                  KEY 1
east face button     ACTION 2                  KEY 3
west face button     KEY CLEAR                 KEY 4
left shoulder        KEY 5
right shoulder       KEY 6
left trigger         KEY 7
right trigger        KEY 8
left stick click     KEY 9
right stick click    KEY 0
start button         START (ENTER)
select button        the keypad layer while held, no control of its own
A non-neutral D-pad replaces the stick's disc, and opposite D-pad directions cancel.
```

## Actions

```text
ACTION 1             south face button
ACTION 2             east face button
ACTION 3             north face button
START (ENTER)        start button
KEYPAD LAYER (HOLD)  hold SELECT
```

## Options

```text
ivs_start_button: enter|key-1|key-2|key-3 (default enter)
ivs_disc_mode: 16-way|8-way (default 16-way)
ivs_disc_deadzone: 8192|4096|12288|16384 (default 8192)
ivs_dpad_first: enabled|disabled (default enabled)
A key-1, key-2 or key-3 START role exchanges the two controls: START gives that key, and the
button that gave the key gives ENTER.
Under D-pad-first, ENTER moves to SELECT plus that key's button.
```

## Two controllers

RetroPad 1 drives controller word 0 and RetroPad 2 drives controller word 1. Each uses the same
mapping and the same options.

## Notes

- The D-pad reaches 8 directions; 16 need the stick.
- A D-pad that cancels to neutral leaves the stick in charge of the disc.
- Releasing SELECT while a button stays held changes what that button sends.
- A frontend setting that copies the stick onto the D-pad would press side buttons in the
  keypad-first scheme as well.
- Remaps live in config/remaps/ivs/ under the frontend's configuration directory, and the
  shipped files carry no stick entry.
- A file written by the earlier remap generator under remaps/ is not read by the frontend; the
  generator reports it by name, and --migrate backs it up, compares it and removes it.
