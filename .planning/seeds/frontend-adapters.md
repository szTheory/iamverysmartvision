# Seed — Playable through frontends (libretro, and a second frontend if its interface warrants one)

**Captured:** 2026-11-30, owner direction ("it shouldn't be hard for us to get this working with
RetroArch"), after v0.6.0 closed. **Status:** seed, not a milestone. This is the upstream input for the
next milestone's opening ritual (`.planning/ops/MILESTONE-RITUAL.md`), not a decision.

## Why this is small work now

The core is already the shape a libretro core wants: bytes in, bytes out, no file I/O, no host policy,
`IVS_RUN_F_STOP_ON_FRAME` + frame events (so `retro_run(void)` is "run to the next frame event"), a
fixed 32-byte header + 15,296-byte framebuffer slot, IVSN snapshot bytes, and a deterministic digest
chain. `host/libretro_shim.h` already exports nine entry points; two of them are deliberately
project-shaped (`retro_load_game` takes three byte spans; `retro_run` takes an absolute tick target).

**Precedent from the owner's own cores, measured 2026-11-30:**

| | the owner's NES core (`nesturbator`) | the owner's Atari 7800 core (`muhtari`) |
|---|---|---|
| adapter | `libretro/libretro.c` — **543 lines** | `libretro/libretro.c` — 1692 lines (15 controller devices) |
| conformance harness | `tests/libretro/libretro_host.c` — **5718 lines** | `tests/libretro/host.c` 3646 + `bios.c` 3646-ish + `observe.c` |
| real-frontend lane | `tests/retroarch/run_retroarch.cmake` — 1211 lines, hosted-only, **screenshot byte-equal to the runner's frame**, plus save / savestate / run-ahead lanes | — |
| core target | `add_library(... MODULE libretro.c)`, `PREFIX ""`, macOS `.dylib` note | same shape |
| metadata under test | `libretro/nesturbator_libretro.info`: `savestate_features = "deterministic"`, `supports_no_game = "true"`, `is_experimental = "true"` | `.info` + `docs/libretro.md` (458 lines of adapter spec, with an explicit "unmeasured" list) |
| system-file faults | — | `tests/libretro/bios.c`: a fault matrix over the load path — `ABSENT / TRUNCATED / OVERSIZED / BAD_VECTOR / READ_ERROR / OPEN_ERROR / NONREGULAR / CLOSE_ERROR` + Windows types, "all images generated in memory", "no test hooks in the shipped module" |

Three lessons fall out of that table, and they are the whole design:

1. **The adapter is thin; the harness is ten times the adapter.** No ports framework, no vtables, no
   dependency injection. One C file over the core's own API. Keep the hexagonal *vocabulary* (core =
   domain, host shim = port, libretro/`ivsl`/a second frontend = adapters) as a paragraph in the
   milestone context, and put the effort into the harness. **Do not put an interface seam inside the
   core** — it would break the digests, the snapshot literals and `goldens=29`, and R9/D-67 already
   refused a params-injection seam for exactly that reason.
2. **The `.info` file is a claim surface.** `savestate_features = "deterministic"` is what unlocks
   RetroArch run-ahead and our core genuinely qualifies — but IVSN is *exact-build, not archival*, so
   the metadata must not claim state portability across core versions.
3. **The no-content path is what makes a core distributable.** muhtari starts with no content and shows
   a built-in test card. We have the same asset: the project boot stub through the EXEC slot. So
   `supports_no_game = "true"` + a project test card is the distributable path, while real play needs
   the owner's EXEC/GROM (D11, a hard stop).

## The two decisions the milestone must take (they are not code)

**A. The content envelope.** RetroArch hands a core one path (or one buffer with `need_fullpath=false`);
we need EXEC (8 KiB) + GROM (2 KiB) + a cartridge. The clean answer, and the one muhtari uses for BIOS:
**the cartridge is the content; EXEC/GROM come from the frontend's system directory** (or an explicit
path), refused by name when absent / truncated / oversized / non-regular — never embedded, so the core
stays distributable and no rights-bearing byte enters the repository. `supports_no_game` covers the
zero-content path. A single-file container that *embeds* the system images is refused (D-72's shape).

**B. LibFuturo.** Unknown interface. If it is a libretro *frontend*, the one conforming adapter serves
it and there is nothing extra to build. If it is a library API, it is a second port with its own
adapter. **Read its interface and its licence before borrowing anything** — AGENTS.md forbids
transferring a sibling's hardware assumptions, APIs, performance budgets, stale gates or licences, and
a sibling's interface is not evidence about ours.

## Slices (two phases, in this order)

**Slice 1 — the conforming core and its metadata.**
- `libretro/` (or `host/adapters/libretro/`): a `MODULE` target over the unchanged static core,
  `PREFIX ""`, `.dylib` on macOS; the whole `retro_*` surface the frontend actually calls
  (`retro_init/deinit`, `retro_api_version`, `retro_get_system_info/av_info`, `retro_set_*_callback`,
  `retro_load_game/unload`, `retro_run`, `retro_serialize*`, `retro_reset`, `retro_get_region`,
  `retro_get_memory_*` if we expose any). `retro_run(void)` runs to the next frame event.
- Input: `RETRO_DEVICE_JOYPAD` + `RETRO_DEVICE_SUBCLASS` selections with input descriptors refreshed on
  load and on device selection; **a missing callback leaves input neutral, never pressed** (our W23 rule
  applied to the frontend). 16-way disc, 12-key keypad, 2 fire buttons, 2 ports.
- `.info` under test: `supports_no_game = "true"`, `savestate_features = "deterministic"`,
  `is_experimental = "true"` while the compatibility story is narrow.
- Palette/`av_info` geometry from the profile's own 159×96 raw framebuffer; no palette in the core.

**Slice 2 — the content policy, the harness and the doc.**
- The system-image fault matrix (muhtari's `bios.c` shape): absent / truncated / oversized /
  non-regular / read-error, generated in memory, refused by name with a typed reason.
- A **fake frontend** conformance harness: drives the real adapter, asserts the callbacks, the frame
  geometry, the input mapping, the savestate round-trip, and every refusal. This is where the work is.
- `docs/libretro.md`: the adapter spec — controls table, device mapping, what is **unmeasured**, and the
  content story. muhtari's 458-line doc is the shape.
- A **real-RetroArch lane**, hosted only: run the built core, compare a screenshot to the runner's own
  frame byte-for-byte. It needs a GUI session, so by this project's CI rule it is a hosted/handoff lane
  and **never a gate step**; the gate gets the fake frontend.

## Guardrails this milestone inherits (do not re-litigate)

- **No third-party byte in a tracked path** (R3/D-72): the adapter embeds no EXEC, no GROM, no
  libretro header, no vendored palette. `host/libretro_shim.h`'s "PROJECT-AUTHORED … NEVER COMPATIBLE"
  sentence is the precedent for how to say this.
- **No new gate step, fault or golden** unless it catches a distinct recurring failure at a useful cost
  (I1 and AUTONOMY §4); `steps=38`, `controls=420`, `goldens=29` are the current budget.
- **Evidence tiers**: an adapter passing its own harness is not a compatibility claim. A "runs games"
  claim needs the profile + tier + artifact triple, and D10/D11 stay unreached.
- **Cost**: price from the plan's own start commit against the 5.6 ceiling's successor rule; a real
  RetroArch lane is hosted-only and charged to the handoff rows, not to the gate.

## What would make this bigger than two slices (name it early, do not discover it late)

- If the second frontend's interface is *not* libretro-shaped, it is a second adapter plus its own
  harness — roughly the same work again, and a milestone of its own.
- If a cartridge importer is needed (`.rom`, `.bin`+`.cfg`), that is D-cart's deferred work and a
  separate phase: our content is the project's IVSC container today.
