# v0.7.0 "Playable through Frontends" — the frozen milestone scope

**Opened:** 2026-11-30, immediately after v0.6.0 closed and archived.
**Chosen by:** the owner's direction of 2026-11-30 ("it shouldn't be hard for us to get this working
with RetroArch"), captured as `.planning/seeds/frontend-adapters.md`. The milestone-choice fan-out was
therefore **collapsed by an owner decision**, not skipped: the seed carries the direction, the measured
precedent and the two decisions, and the upstream scoping pass
(`.planning/research/v0.7.0-scoping-frontends.md`) turns it into the phase shape below.
**Obeyable set:** `.planning/ops/GUARDRAILS-v0.7.md` (this file is the *what*, that file is the *how*).

---

## Why this milestone

The core is already the shape a libretro core wants: bytes in, bytes out, no file I/O, no host policy,
`IVS_RUN_F_STOP_ON_FRAME` + frame events, a fixed framebuffer slot, IVSN snapshot bytes and a
deterministic digest chain. `host/libretro_shim.h` already exports nine entry points — deliberately
project-shaped, and it says so in its own header ("PROJECT-AUTHORED … NEVER COMPATIBLE"). What is
missing is a **conforming** adapter, a **content story** that never embeds a rights-bearing byte, and
a **harness** that is independent of the adapter's author.

The owner's own two cores supply the measured precedent: a 543-line adapter against a 5,718-line
harness (NES), a 1,692-line adapter against a 3,646-line harness plus a BIOS fault matrix (7800), a
`.info` file **under test**, and a documented adapter spec with an explicit *unmeasured* list. The
lesson is uniform: **the adapter is thin, the harness is the artifact**, and no ports framework, no
vtables and no dependency injection appear in either. That is also this project's constraint: an
interface seam inside the core would break the digests, the snapshot literals and `goldens=29`.

## The phase shape (numbering continues at 30)

| # | Phase | Requirement | One line |
|---|---|---|---|
| **30** | The Owed First Phase | `TOOL-14` (restored) + `EV-11` | Two records book it: D-76 restores the per-family separability sweep as "the next milestone's first phase", and the v0.6.0 close §8 books the history-pin regeneration there too. It is not a frontend phase and it is not optional. |
| **31** | A Conforming Core and Its Metadata | `FE-01` | The `MODULE` target over the unchanged static core, the `retro_*` surface, the project-authored ABI declaration, the export/import/shape pins, the 31-bit input mapping, `retro_serialize*` over IVSN, and the `.info` under test. |
| **32** | The Content Envelope and the Fake Frontend | `FE-02` | The system-directory envelope (EXEC + GROM from the frontend's system directory, cartridge from the content path), the named refusal matrix with per-case interposition counts, the full fake frontend, and `docs/libretro.md`. |
| **33** | The Second Frontend, the Doc and the Close | `FE-03` | A bounded read of LibFuturo's interface and licence **before** any use, the recorded decision, the unmeasured list, the `H30-1` handoff row, and the close. **Droppable** (C8) if its interface has no public description: the decision then lands in the opening commit as an `[UNK]`. |

**Cost:** **≈3.95 hosted cpu-s of the 5.6 hard ceiling** (70.5 %, room 1.65), measured per unit and
priced per phase in the scoping record §2.3. No lever is taken at the opening; the three pre-committed
levers are named with their measured savings if a phase's own measurement needs one.

## Frozen decisions

- **D-77 — the milestone is the conforming core, not a second adapter.** `PROJECT.md` D-13 already
  gates a LibFuturo adapter on "a real consumer exists", and none does. The bounded read is still worth
  one rights row and one decision line, because the owner's condition ("only if its interface warrants
  one") deserves a record rather than a shrug.
- **D-78 — the content envelope: the cartridge is the content, EXEC and GROM come from the frontend's
  system directory, nothing is embedded.** Every absence is refused by name. `supports_no_game =
  "false"`, because the core refuses a zero-length cartridge (`core/src/content/ivsc.c:84`) and
  embedding one is D-72's shape; the distributable path is a **project-authored content triple**
  (scoping §3.4), not a no-content path.
- **D-35/D-48/D-49 carried:** the module and the `.info` are **build-only and non-members**. The
  installed package stays eleven files; the release ships the static package and the source archive.
- **The `.info` is a claim surface.** Every key is committed data, parsed and compared at gate time; no
  key may carry a compatibility word, a percentage, an owner image name or digest, or a version the
  build did not produce. `savestate_features = "deterministic"` is earned by the core; **state
  portability across core versions is not claimed** (IVSN is exact-build).
- **No claim is minted.** An adapter passing its own harness is not a compatibility claim; the claim
  ledger stays `claims=29 provisional=28` with its condition on the same line (W14′).

## What it refuses

A vendored `libretro.h` or any copied constant table; a `docs/formats/` page for the `.info`; a
real-RetroArch lane **in the gate** (it needs a GUI — it is a handoff row with a gate-checkable
precondition, W27); a screenshot comparison as a phase exit; a second frontend adapter; an embedded
EXEC, GROM, cartridge or palette; any owner image, EXEC, GROM or commercial cartridge in a tracked path
or a case; a cartridge importer (`.rom`, `.bin`+`.cfg` — D-16/D-47); run-ahead, rewind, netplay,
overlays, remapping UI or shaders; a new gate step, fault, golden or control.

## Verification strategy

| layer | where | why |
|---|---|---|
| the export set, in both directions | gate (`host-symbols.sh` + `data/expected/libretro-symbols.ids`) | the linker is the only judge that cannot be talked round |
| the ABI **shape** (sizes, offsets, enum values) | gate (`libretro-abi-shape`) | a names-only pin is not a conformance check (W24) |
| the import set | gate (`libretro-imports allowed=<n> outside=0`) | a module that imports more than it should is a leak |
| the 31-bit input table | gate (`mapped=31/31 unmapped=0`) | totality, with `unmapped: <reason>` a legal recorded answer (I17) |
| the refusal matrix | gate, per case, with its own `intercepted=<n>` | a case that intercepted nothing must fail, not pass (W25) |
| the `.info` keys | gate (`libretro-info keys=<n>/<n> unknown=0`) | the metadata is a claim surface (W26) |
| savestate round-trip and determinism | gate | IVSN bytes out, bytes back, same digest |
| a real RetroArch session | **handoff row `H30-1`, `evidence: none`** | needs a GUI; its precondition is gate-checked so it cannot rot (W27) |
| the history pin | `review`, incremental from a pinned baseline (W28) | 5,114 local cpu-s; the container is history-blind |

## Risks, named

1. **The harness is the schedule.** Both precedents say the fake frontend costs 5–10× the adapter. If a
   phase is cut for time, cut the *decision* phase (33), never the harness.
2. **`retro_run(void)` against an absolute tick target.** The adapter must run to the next frame event;
   a frame-counted stop cannot reproduce a run that ends mid-frame — the shim's own header says why.
3. **The rights surface is narrow and must stay narrow.** No EXEC, no GROM, no cartridge, no palette,
   no vendored header, and no `.info` key naming an owner image.
4. **The cost is a ceiling, not a prediction.** Each phase re-prices at its own start commit; the close
   recomputes from its four terms.

## Definition of done

A printed comparison a stranger can check: the four phase exits in the table above, `handoffs 9 → 10`
with its precondition gate-checked, `pkg-install-files=11` and `binaries-listed=0` unmoved, both shells
byte-identical, the container gate run with its log copied first, the tree clean, and the milestone
close written as the state a stranger can verify — with the release decision one recomputed line.
