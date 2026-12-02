# RetroArch smoke and Executive boot diagnosis

The orchestrator ran RetroArch 1.22.2 on macOS on 2026-12-02 at
`bcee59f7`, using the release-built `ivs_retro_libretro` module. The
operator supplied local system and cartridge images. The project-made
Lamp Tone program was the control for the display path.

## Smoke observations

| Check | Observed result |
|---|---|
| Load and frontend configuration | RetroArch loaded the module, received a 159 by 96 frame, 59.92 Hz, and 48000 Hz mono audio, and supplied a system directory. |
| Missing graphics ROM | The named zero-GROM fallback issued its warning through RetroArch. |
| Project-made image and state | Lamp Tone displayed two colours through the module. RetroArch completed its save-state command. |
| Operator content on the opening tree | Astrosmash and Armor Battle loaded. The preview stayed one colour through the bounded run. The reported CPU state remained running. |

H30-1 records the owner's separate visual check. The frontend and
runner observations above were made by the orchestrator.

## Early boot trace

The headless probe followed the EXEC into a RAM routine and then saw
execution over undriven reads. The probe read CPU and STIC state
between units. Passing the load checks and reporting no CPU fault
coexisted with a uniform screen. Phase 34 tested the call independently
and corrected the initial diagnosis.

### Phase 34 correction

The executed call begins at `$1F79`. The isolated CP-1610 step took 12 CPU
cycles, reached the encoded target `$02D3`, saved `$1F7C` in `R5`, and
preserved `R3=$5054`. The same state appeared in the operator trace.
General Instrument's jump encoding makes the immediate RAM target and saved
return address the expected result (CP-1600 User's Manual, Fig. 3.3.5 and
the jump table).

At tick 134872 the instruction at `$1F44` attempted a graphics-memory read
with the display latch clear and the graphics-memory gate closed. The
blocked-read counter increased and the operand was undriven. The store at
`$1F4B` wrote the resulting instruction word to `$02D3` at tick 135092.
At tick 142972 the jump arrived there. Executing the RAM word then took
the PC to `$05A8`.

In a temporary comparison, serving a CPU graphics-ROM read during the
display-off interval cleared that read's blocked and undriven observations.
The run then set the display latch at tick 299572, frame 5. The baseline
reached neither the sampled cartridge entry nor a set display latch within
2,000,000 ticks. The comparison stopped at the first set latch, before
proving a cartridge entry or a picture. Phase 36 owns the permanent
behavior and its regression.

`$0020` is a strobe. The stored register view `regs[0x20]` reads zero
even after a successful strobe. The observable for BOOT-02 is
`ivs_stic_report.display_latch`.

### Phase 38 rights disposition

The older public note included a short excerpt transcribed from the
operator's EXEC and exact private setup details. The current record
retains the diagnostic observations and removes that material from
the source archive's input. The existing published history is
preserved. Operator image files, digests and derived outputs stay
outside the artifact.
