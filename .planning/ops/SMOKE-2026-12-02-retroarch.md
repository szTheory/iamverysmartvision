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
| Project-made image | Lamp Tone displayed two colours through the module. |
| Operator inputs | Astrosmash and Armor Battle. |

H30-1 records the owner's separate visual check. The frontend and
runner observations above were made by the orchestrator.

## Early boot trace

The headless probe found a transfer into RAM followed by execution
over undriven reads. Phase 34 tested the call independently and
corrected the initial diagnosis.

### Phase 34 correction

The isolated project-authored CP-1610 vector confirmed that the call
reached its encoded RAM target, saved the return address in R5 and
preserved R3. It uses General Instrument's jump encoding in the
CP-1600 User's Manual, Fig. 3.3.5 and the jump table.

The trace localized the cause to a graphics-memory read blocked while
the display latch was clear. The read fed the RAM producer. A bounded
scratch comparison reached display-enable when that surface served
the loaded graphics-ROM read. The permanent behavior, original
regression and measured release-core latch are in the Phase 36 record.

The live display latch is the observable for BOOT-02. The STIC's
`$0020` write is a strobe and its stored register view remains zero.

### Phase 38 rights disposition

The older public note included a short excerpt transcribed from the
operator's EXEC and exact private setup details. The current record
retains the diagnostic observations and removes that material from
the source archive's input. The existing published history is
preserved. Operator image files, digests and derived outputs stay
outside the artifact.
