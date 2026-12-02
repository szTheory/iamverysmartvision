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
