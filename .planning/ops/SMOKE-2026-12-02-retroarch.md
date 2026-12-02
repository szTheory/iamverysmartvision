# Smoke test: a real RetroArch loading the module, and what a commercial cartridge does

**What this is.** The first time a real frontend loaded this project's libretro module. It is a smoke test
performed by the orchestrator on 2026-12-02 at `bcee59f7` with **RetroArch 1.22.2** (macOS, Metal/Vulkan) and
the release-built `build/release/host/ivs_retro_libretro.dylib`. It closes nothing and it changes no count: the
handoff row `H30-1` stays as recorded, because what it asks for is not what this run settled.

**Rights.** The system images and the cartridges used here are the operator's own files, unpacked into
`refs/ra/` under the repository's ignored `/refs/` path. Nothing of them is committed, copied into `docs/`,
quoted, digested into a tracked file or shipped in a release asset. The record below names cartridges by title
because a reader needs to know which ones were tried; it carries no byte, no digest and no path inside the
tree.

## What was done

The module and its metadata were copied into a private cores directory, the operator's `exec.bin` (8192 B) and
`grom.bin` (2048 B) into a private system directory, and a cartridge into the project's own `.ivsc` container
at `$5000` by a throwaway wrapper (4096 words, every word inside 10 bits). RetroArch was started from the CLI:

```
RetroArch -c refs/ra/ra.cfg -L refs/ra/cores/ivs_retro_libretro.dylib refs/ra/content/astrosmash.ivsc --verbose
```

## What held

| observation | evidence |
|---|---|
| RetroArch resolved and `dlopen`ed the module by path | `[Core] Loading dynamic libretro core from: …/ivs_retro_libretro.dylib`, `[Core] Version de l'API libretro: 1, Compilé avec l'API: 1` |
| the module answered `retro_get_system_av_info` | `[Core] Geometry: 159x96, Aspect: 1.656, FPS: 59.92, Sample rate: 48000.00 Hz` |
| the module asked for the frontend's system directory and got it | `[Environ] GET_SYSTEM_DIRECTORY: "<the private system dir>"` |
| the named zero-GROM substitution fires on a real frontend's log channel | `[libretro WARN] ivs: grom.bin absent: substituted a 2048-byte zero GROM made in memory…` (the run with no `grom.bin`) |
| frames run | `sample(1)` of the live process shows `retro_run` on the stack |
| the picture path works end to end | a `SCREENSHOT` through RetroArch's UDP command interface returns a PNG whose 159x96 frame carries the project's own content correctly: the `lamp-tone` cartridge renders its two bars, 2 distinct colours |
| `retro_serialize` works through a real frontend | a `SAVE_STATE` command writes `save/ivs/astrosmash.state` (1112 B) |
| a real cartridge is accepted and the machine runs it | the runner reports `slot.exec.status ok` (8192 B), `slot.grom.status ok` (2048 B), `slot.cart.status ok` (8256 B), `outcome pass`, `cpu.run_state running`, `cpu.fault_reason none`, 2,000,020 ticks |

The last row was measured with the project's own runner against the same three images, because the module
writes no file and the runner reports what the machine did.

## What did not hold

**Two commercial cartridges load, execute and draw nothing.** Astrosmash and Armor Battle both run to 600
frames (10 s) with no fault, and the frame is a single colour — black — in the runner's own PPM as well as in
RetroArch's screenshot. The audio the run produces is silent (0 non-zero bytes in 144,204 WAV frames).

**What this is not.** It is not an adapter defect and not a video-conversion defect: the same module renders
the project's own content correctly through the same frontend, so the `retro_video_refresh` path, the
index-to-XRGB conversion and the palette are all working. It is the machine's fidelity against software this
project has never claimed to run.

**What is established and what is not.** Established: the EXEC is mapped (`$1000` reads `0004`, its own first
word) and the cartridge is mapped (`$5000` reads `0098`, its own first word); the GROM is installed (changing
it moves `digest.images`); and the GROM region reads the undriven fill at `$3000-$37FF`, which is the region's
own `gate=gmem` rule in `data/memmap/intv-2609-ntsc-family-p1.literal.txt` and not a missing image. **Not
established: why nothing is drawn.** No committed scenario exercises the real EXEC or a real GROM - every one
of them uses `content exec boot-stub-2` and `content grom zero-grom` - so this is the first observation of that
path at all, and it is one observation, not a diagnosis.

## What it means for the record

- `H30-1` asked whether a real frontend loads the module. **It does**, with its geometry, its system directory,
  its named substitution, its frames, its video, its snapshot and its log channel all exercised by RetroArch.
  The row still says `evidence: none` because the row is about a person's check and this run is the
  orchestrator's; the next milestone should read this file and decide whether to close it.
- **The project's posture is unchanged and now measured**: no claim is minted, nothing at `measured-hardware`,
  and "runs Intellivision games" remains a label this tree has not earned. A cartridge loading and executing is
  not a cartridge being played.
- **The next milestone has a real target it did not have before**: commercial software boots the machine and
  draws nothing, with a reproducible harness (three operator images, one `.ivsc` wrapper, one runner scenario,
  one RetroArch launch) that needs no rights-bearing byte in the tree to re-run.

## Reproducing it

`refs/ra/` holds the private layout (`README.md`, `run.sh`, `mkivsc.py`, `ra.cfg`) and is ignored by git. The
module is rebuilt by `cmake --build build/release --target ivs_retro_libretro` and copied in by hand; the
container is made by `./mkivsc.py "<cart>.int" 5000 content/<name>.ivsc`. RetroArch's command interface is
**UDP** on 55355 - a TCP probe connects to nothing, which is what cost this run its first hour.

## The diagnostic spike: where the real EXEC stops

Run after the smoke test, with a throwaway program that links the release static core and samples
`ivs_machine_cpu_state`, `ivs_machine_stic_state` and `ivs_machine_peek` between `ivs_machine_run` calls
(source kept out of the tree; `refs/ra/diag/`). It answers the question the smoke test raised and stops there:
**it localizes the fault, it does not explain it.**

**What the machine does.** With the operator's `exec.bin`, `grom.bin` and an Astrosmash `.ivsc`:

| ticks | PC | what it means |
|---|---|---|
| 0 - 142,752 | `$1000`-`$1F79` | the EXEC boots and runs its own code; the words it executes are the EXEC's own |
| ~142,972 | **`$02D3`** | **system RAM** (`$0200-$035F`), not code |
| ~142,996 | `$05A8` | undriven (`$0360-$0FFF`), reads `FFFF` |
| ~143,028 and for ever after | `$FA55` | the cart window `$4000-$FFFF`, but outside the one installed segment, so it reads `FFFF` |

From `$143,028` the CPU bounces between `$05A8` and `$FA55`, executing `FFFF` as instructions, for the rest of
the run. `cpu.run_state` stays `running` and `cpu.fault_reason` stays `none` throughout, which is why the
runner reports a clean pass: **executing garbage is not a fault in this core.**

**The state at the transfer.** Registers at `$142,972`, when the PC is already in RAM:

```
pc=02D3  sp=02FF  intr=0  r0=000A r1=0000 r2=0010 r3=5054 r4=02E8 r5=1F7C
```

`r3 = $5054` is the cartridge's entry point, computed correctly. `r5 = $1F7C` is a return address in the EXEC.
So the EXEC reached the last step of its boot - it knows where the cartridge starts - and then transferred
control to **`$02D3` instead of `$5054`**.

**The instruction stream at that point** (`exec.bin` at `$1F78`, read at the correct byte offset):

```
1F78: 0200 0004 0100 02D3
```

and `$02D3` is exactly the *value* of the word at `$1F7B`. The transfer therefore lands on a word of the EXEC's
own instruction stream treated as an address, which is the signature of an **indirect jump through a register
that holds a data word rather than a pointer** - or of a jump-family decode that builds its target from the
wrong pair of decle bits. Which of the two is not established here.

**Why the screen is black, mechanically.** `ivs_stic_state` reports `regs[0x20] = 0` for every sample of every
run, while `frame_index` advances normally. `$0020` is the STIC's display-enable register
(`data/stic/intv-2609-ntsc-family-p1.regmap.literal.txt:60`), and the EXEC never writes it, because it never
gets past the transfer above. The STIC is producing frames with the display off, which is a black frame that is
not an error. This also explains the silent audio: nothing the machine does reaches the PSG.

**What this rules out.** Not the adapter, not the video conversion, not the `.ivsc` container (the cart's own
first words read back correctly at `$5000`), not the EXEC image (all 4096 words compare equal to the file), not
the GROM (installed; `digest.images` moves with it), and not the system directory. The failure is inside the
CPU's execution of the EXEC's boot, at one control transfer.

**The next step this hands over.** A CPU-level vector test for the exact sequence at `$1F78-$1F7C` with
`R3 = $5054` and `R5 = $1F7C`: the core must transfer to `$5054`. If it transfers to `$02D3`, the bug is in the
jump's decode or in the indirect form; if it transfers correctly in isolation, the register was corrupted
earlier and the search moves back up the boot. Either way it is a test the project's existing `cp1610` vector
machinery can hold, and it needs no rights-bearing byte in the tree.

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
