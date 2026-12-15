# Controls and quick start

The libretro core's controls card. The README inside the player archive carries the same card.
The system files and the cartridge wrapper it names are described in [libretro.md](libretro.md) and
in that README. No sentence here is an observation of a device or a frontend. [nc]

## Quick start

1. Put `exec.bin` and `grom.bin` in the frontend's system directory.
2. Wrap your own cartridge dump with `ivs_flatwrap`.
3. Launch the `.ivsc` file with this core.

START sends ENTER and the keypad keys are on the buttons. The `ivs_start_button` option chooses
what START sends.

## Default scheme (ivs_dpad_first: disabled)

```text
RetroPad control     Control it gives
B                    KEY 1
Y                    KEY 2
A                    KEY 3
X                    KEY 4
L                    KEY 5
R                    KEY 6
L2                   KEY 7
R2                   KEY 8
L3                   KEY 9
R3                   KEY 0
SELECT               KEY CLEAR
START                KEY ENTER
D-pad UP             SIDE TOP
D-pad LEFT           SIDE LOWER LEFT
D-pad RIGHT          SIDE LOWER RIGHT
D-pad DOWN           nothing
Left stick           the 16 disc directions: N NNE NE ENE E ESE SE SSE S SSW SW WSW W WNW NW NNW
Right stick          nothing
```

## D-pad-first scheme (ivs_dpad_first: enabled)

```text
RetroPad control     Control it gives          With SELECT held
D-pad                8 disc directions: N NE E SE S SW W NW
Left stick           the 16 disc directions, while the D-pad is neutral
Y                    SIDE TOP                  KEY 2
B                    SIDE LOWER LEFT           KEY 1
A                    SIDE LOWER RIGHT          KEY 3
X                    KEY CLEAR                 KEY 4
L                    KEY 5                     KEY 5
R                    KEY 6                     KEY 6
L2                   KEY 7                     KEY 7
R2                   KEY 8                     KEY 8
L3                   KEY 9                     KEY 9
R3                   KEY 0                     KEY 0
START                KEY ENTER                 KEY ENTER
SELECT               the key layer while held, no control of its own
A non-neutral D-pad replaces the stick's disc, and opposite D-pad directions cancel.
```

## Options

```text
ivs_start_button: enter|key-1|key-2|key-3 (default enter)
ivs_disc_mode: 16-way|8-way (default 16-way)
ivs_disc_deadzone: 8192|4096|12288|16384 (default 8192)
ivs_dpad_first: disabled|enabled (default disabled)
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
  default scheme as well.
- Remaps live in config/remaps/ivs/ under the frontend's configuration directory, and the
  shipped files carry no stick entry.
- A file written by the earlier remap generator under remaps/ is not read by the frontend and
  can be deleted.
