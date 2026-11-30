# Phase 31: A Conforming Core and Its Metadata - Context

**Gathered:** 2026-11-30
**Status:** Ready for planning

<domain>
## Phase Boundary

A conforming libretro core exists as a **build-only `MODULE` target over the unchanged static core**:
the whole `retro_*` surface, a **project-authored** ABI declaration, the export set and the import set
pinned in both directions from committed ids files, the ABI **shape** (sizes, offsets, enum values)
pinned in a second file and compared by a case, the **31 controller bits** each mapped or declared
`unmapped: <reason>`, `retro_serialize*` over IVSN, and the `.info`'s rights row. The module is
non-installed and non-shipped. This phase does **not** deliver the content envelope, the fake frontend,
`docs/libretro.md` or the frontend decision — those are Phases 32 and 33.

**The exit a stranger can check** (`ROADMAP.md` Phase 31): `libretro-abi exported=25/25 extra=0
missing=0`, `libretro-imports allowed=<n> outside=0`, `libretro-abi-shape <n>/<n>`,
`libretro-input mapped=31/31 unmapped=0`, and the module dlopens and runs one frame.

</domain>

<decisions>
## Implementation Decisions

### The adapter contract (locked by the frozen upstream records, not re-decided here)
- The exported set is generated from `data/expected/libretro-symbols.ids` and checked against it **in
  both directions**; the import set from `data/expected/libretro-imports.ids`; the shape from
  `data/expected/libretro-abi-shape.ids` — three files, and a run that compares one to itself cannot
  pass (**W24**, and W24's liveness clause is why the shape pin is a separate file). — **Reversibility:** one-way — these are the milestone's public contract; a later change is a coordinated
  edit of the ids file, the registry rows, the eleven toy mirrors and the harness cases.
- **A names-only pin may not be described as an ABI conformance check** (W24). The plan's prose and the
  SUMMARY must keep the two claims apart.
- **No vendored `libretro.h` and no copied constant table** (R17). The declaration is project-authored;
  every constant it carries is one this project states and can defend, not one transcribed.
- **No interface seam inside the core** (R9, cited by `GUARDRAILS-v0.7` §1.1). The `MODULE` is a build
  target over the same objects the runner links; the core gains no callback, no sink and no option bag.
- The `MODULE`, the `.info` and their harness are **non-members**: `pkg-install-files.ids` stays **11**,
  `binaries-listed=0`, no release asset, no install rule anywhere (**I16**).
- **The gate shape does not move**: `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
  `controls=420`, `claims=29 provisional=28` (**I15**). The declared deltas are `handoffs 9 → 10` (33),
  `tests-expected +N×2` (the new `runner-process.libretro.*` ids across the two presets) and
  `gates`/`lines` `+k`, recomputed at the plan's own start commit and never incremented.
- **The input table is total** (**I17**): every one of the 31 bits in `data/expected/input-bits.ids` is
  either mapped by the committed mapping table or declared `unmapped: <reason>`, `mapped + unmapped =
  31` is printed, and a bit that is neither is refused by name.
- **The atomic shape is A12**: one commit carrying the `MODULE` target, the project-authored ABI
  header, the three ids files, the linker export-list generation, the `runner-process` pin cases and
  their `judge` stand-ins, the registry rows, the eleven toy mirrors, `data/rights/libretro-core-info.json`
  and its `docs/RIGHTS.md` row. A listed name the object does not export and an export the list does not
  carry are each a red gate, and neither half may land alone. — **Reversibility:** one-way — a split
  commit leaves the gate able to pass on half a contract.

### The `.info` boundary between Phase 31 and Phase 32
- **The `.info` file, its key pin (`data/expected/libretro-info.ids`) and its parse-and-compare case
  are A13's and land in Phase 32**; Phase 31 lands the **rights row** that the artifact will need, so
  the rights record precedes the artifact. The ROADMAP's Phase 31 goal sentence ("the `.info` under
  test") is read as naming the obligation the phase must make possible; the test itself is Phase 32's
  exit token `libretro-info keys=<n>/<n> unknown=0` (**W26**). Recorded here so the planner does not
  duplicate the artifact across the two phases. — **Reversibility:** costly — two phases would each
  claim the same file, and the second would silently re-pin the first.

### Cost (binding on the plan, from the Phase 30 checkpoint)
- **The milestone has 0.98 hosted cpu-s of room left** and Phase 31's frozen price is 1.63, so this
  phase's plan **prices from its own start commit** and takes a lever rather than assuming room.
- **Lever 1 is a binding constraint here** (`STATE.md`, Phase 30 checkpoint decision): any in-step case
  this phase adds must either run **in-process** (no child spawn per case) or be priced at the measured
  spawn cost — **0.219 local cpu-s per `profile` case, 0.158 per readiness case**. The plan states which
  it chose and why, and the case count is bounded by the registry rows it actually needs.

### Decided autonomously
- [Harness] Q: "Where do the three pin cases live?" → Selected: "inside the existing `runner-process` suite as new ids, not as a new step" — cheap to undo: an ids line and its registry row.
- [Harness] Q: "How does the module get dlopened for the one-frame case?" → Selected: "the existing `host-symbols.sh` + a `judge` case that dlopens the built artifact, reusing the shim's mechanism" — cheap to undo: one case body.
- [Naming] Q: "What are the new count tokens called?" → Selected: "`libretro-abi`, `libretro-imports`, `libretro-abi-shape`, `libretro-input`, as the ROADMAP and W24/I17 already spell them" — cheap to undo: a token rename inside one step.
- [Layout] Q: "Where does the adapter source live?" → Selected: "`host/libretro/` beside the existing build-only host, outside `core/`" — cheap to undo: a directory move with no published consumer.
- [Build] Q: "Which preset builds the module?" → Selected: "the existing dev preset gains a `MODULE` target; no new preset" — cheap to undo: a target, not a configuration.
- [Data] Q: "How is the 31-bit mapping table stored?" → Selected: "one committed ids file in the project's existing `data/expected/*.ids` shape, read by the case that prints `mapped + unmapped`" — cheap to undo: a data file and its reader.

### Claude's Discretion
The plan may choose the internal shape of the ABI declaration (one header or a header plus an inline
table), the exact `judge` case bodies, and the wording of the refusal tokens, provided each refusal is
named, reachable, and has a committed stand-in that shows it can fire.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/check/host-symbols.sh` — already takes an ids pair and prints `host-symbols-missing` /
  `host-symbols-extra` / `host-symbols-import`; the new pins call it with a second pair rather than
  writing a second script (the scoping record's §4.2).
- `data/expected/tests/runner-process.ids` — the suite the three new pin cases join, and the file that
  already records the `host-symbols-missing` demonstration.
- `host/libretro_shim.h` and `host/CMakeLists.txt` — the build-only host and the fake-frontend harness;
  the palette rule ("one palette in the tree, never in `core/`") is `host/CMakeLists.txt:21`.
- `runner/frame_export.c` — compiled into the adapter, not the core.
- `data/expected/input-bits.ids` — the 31-bit inventory I17 counts against.
- `tools/check/controls/` — the 420 controls and the eleven toy registries the A12 commit must mirror.

### Established Patterns
- Every count names the file it counts and is recomputed, never incremented.
- Every mechanism ships three artifacts: the check, a committed stand-in showing it can fail, and a
  liveness guard proving the comparison is not self-referential.
- Shell files are `sh -n` **and** `dash -n` clean; the gate is byte-identical under both shells after
  the three timing families are normalised.
- Records are appended to, never rewritten: a superseded claim keeps its text and gains a dated note.

### Integration Points
- The `MODULE` links the same objects the runner links; it must not add an install rule, a release
  asset or a `pkg-install-files.ids` row.
- The pin cases join `runner-process`, whose ids live in `data/expected/tests/runner-process.ids` and
  whose counts move `tests-expected` by the new id count × the two presets.
- The registry rows join `data/expected/important-gates.ids` with their eleven toy mirrors and the
  matching `important-gates-count.ids` pins, all in the A12 commit.
- The rights row joins `data/rights/` and `docs/RIGHTS.md`; the `.info` it covers lands in Phase 32.

</code_context>

<specifics>
## Specific Ideas

- The exit token string is spelled in the ROADMAP and must be printed as written:
  `libretro-abi exported=25/25 extra=0 missing=0`, `libretro-imports allowed=<n> outside=0`,
  `libretro-abi-shape <n>/<n>`, `libretro-input mapped=31/31 unmapped=0`.
- The one genuinely new stand-in this phase owes is the **shape** pin's: two fields swapped in the
  expectation must be refused as `libretro-abi-shape-stale`, because the export set cannot see a
  layout change (`v0.7.0-scoping-frontends.md` §4.2).
- The 25-entry `retro_*` surface is the number the record carries; the plan recomputes it from the ids
  file it writes rather than quoting it.

</specifics>

<deferred>
## Deferred Ideas

- The content envelope, the refusal matrix, the fake frontend and `docs/libretro.md` — Phase 32.
- The LibFuturo decision, `H30-1` and the unmeasured list — Phase 33.
- A real-RetroArch lane in the gate — refused at review (R17); it is `H30-1`'s handoff row in Phase 33.
- Any second frontend adapter — refused (R17) and deferred by D13.

</deferred>

---

## Appended 2026-11-30, at planning (the planner's two boundary resolutions, recorded so the records agree)

**1. The one-frame case reads `exec.bin`, so this phase implements the happy read.** ROADMAP criterion
(3) ("the module dlopens and runs one frame") and this file's "does not deliver the content envelope"
cannot both hold as written: a frame needs a system image. Phase 31 therefore implements the **happy
path only** — the `exec.bin` read from `RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY`, and the absent-`grom.bin`
zero substitution **logged by name** (`v0.7.0-scoping-frontends.md` §3.4) — while Phase 32 keeps the six
named refusals, the per-case `intercepted` counts, the firmware declarations and the full frontend. The
sentence in this file's `<domain>` is read with that qualification; the plan's `<context>` states it and
the probe case's own comment repeats it.

**2. The input mapping table is this phase's, not Phase 32's.** `GUARDRAILS-v0.7` §1.4's A13 row still
lists "the input mapping table + the `mapped+unmapped=31` case", but Phase 32's exit line carries no
`libretro-input` token while I17 and the ROADMAP's Phase 31 exit both do. The more specific pair
(`I17` + the ROADMAP exit line) wins, so `data/expected/libretro-input.ids` and its totality case land
in Phase 31; the A13 row gets an appended note in plan 31-03 rather than an edit of the frozen record.
