# Phase 23: A Way to Look — Research

**Researched:** 2026-11-28
**Domain:** a build-only, operator-local presentation limb for an emulator (C17, CMake, POSIX, sh-based gate)
**Tree:** `fc2a6ee6dba0c3e62ba2441fb1421644354eecf6`, clean, `sh tools/gate.sh` run in this session:
`gate: PASS steps=38/38 … faults=238/238 … goldens=29 … prefix-files=11 … rights=20 rights-cleared=1
rights-pinned=4/4 … claims=29 provisional=28 handoffs=9 … tracked=3034 … gates=160 lines=435 …
tests-expected=5114 tests-executed=5108 tests-skipped=6 … docs=67 doc-files=66 pkg-selftest=21/21
release-selftest=13/13 … gate-time total=82`
**Confidence:** HIGH on mechanism, HIGH on the API and converter contracts, MEDIUM on three
scope/price figures the frozen scoping states differently from the tree (reported, not reconciled).

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**The limb's boundary**
- One separate binary `ivs-present` (target `ivs_present`) under `tools/present/`, build-only, no install rule, its own sources-list writer for `c-build` — **Reversibility:** costly — the name is cited by `pkg-install`, `release-assets`, the rights naming limb and the sources list, so renaming it is a coordinated four-file change, and making it installed would move `prefix-files` 11 → 12 and open the whole W10 chain (D-49).
- It links **no** runner code and no internal header: it sizes buffers from `ivs_info`, runs `ivs_machine_run` with video and audio buffers, and converts with the two pure helpers `ivs_frameppm_convert` and `ivs_refpcm` (`ivs_refpcm_feed` + `ivs_refpcm_wav_header`). — **Reversibility:** one-way — a limb that links the runner can reach the runner's own export callbacks for owner content, which contradicts `runner/ivs_runner.h`'s documented "never for a scenario that names owner content"; that is the D-31 regression K3 says to stop on, not to reprice.
- No scenario argument and no scenario parser: `--exec --grom [--cart] --frames <n> --frame-out <path> --audio-out <path>`, and a positional argument is a usage error. — **Reversibility:** costly — the surface is frozen by `docs/presenting.md`, which is committed before the tool exists, so a later surface change is a recorded deviation from the phase's own oracle.

**The output files and their bounds**
- At most two operator-named files per invocation, each named on the command line, with **no directory option**: one `.ppm` and one `.wav`. — **Reversibility:** costly — a directory option would make "an option that accepts any path" the thing the containment limb exists to refuse.
- The picture is the operator preview palette, **not** STIC colour data, and it carries that label in the page and in the tool's own header comment. — **Reversibility:** one-way — a palette presented as STIC colour data would be a claim about display colour that no evidence in this project supports (D-8's index plane is the evidence; a hue is not).
- A picture or a sound a person judges is never evidence: no golden, claim, digest, CI upload or test reads either file. — **Reversibility:** one-way — the first test that reads a presented file converts an operator's judgement into an oracle, which is lesson 34's fourth shape.

**The refusal surface**
- Three tokens, each beside its positive: `present-output-tree` (physical parent inside the work tree and not under `refs/`, whatever the spelling — literal, `..`, symlink; an unresolvable parent refuses), `present-output-exists` (a path that exists, dangling symlink included, left byte-identical), `present-output-extension` (any name not ending `.ppm` or `.wav`). — **Reversibility:** costly — the tokens are the refusal contract the ids assert by exact text.
- `CI`/`GITHUB_ACTIONS` set is refused before anything else, `disc-sweep`-shaped. — **Reversibility:** reversible in principle, kept because it is the same rule the project already applies to every owner-image tool.
- Bounds are a **bound, never a truncation** (D-21): a byte cap per output and a frame-count cap, and a passing cap is a harness failure, with the file removed by device and inode identity. — **Reversibility:** reversible — two constants.
- No new binary extension, no `binary-ext.txt` line, no `.gitignore` line: `ppm` and `wav` are already binary-by-name and already ignored, so the extension limb exists to stop an output being given a **text** extension and staged as text. — **Reversibility:** costly — adding an extension or an ignore line moves three mechanisms that are counted (`binaries-listed`, `hygiene-files`).

**Rights, by name**
- One new row `data/rights/presented-owner-art.json`: `disposition: owner-local-only`, `source: null`, `taken: "nothing"`, tokens `["presented-art", "presented-frame"]`, `item: "a presented picture or sound of an owner run"`. It reuses none of `rendered-frame` (a page render), `save-state` (state) or `inspection-output` (a trace). — **Reversibility:** costly — the tokens are scanned by the naming limb over four prefixes and eight pages (194 files), and `rights.ids`, `docs/RIGHTS.md` and `rights-pinned` 4/4 move in the same commit or not at all.
- The row, `rights.ids`, `docs/RIGHTS.md` and the naming limb's widened scope land in **one** commit; `rights-pinned` stays 4/4. — **Reversibility:** one-way — a rights row committed after the bytes it governs is the rights-before-bytes inversion W12 exists to prevent.

**The D-31 non-regression proof**
- Four limbs, all already committed, must be shown green **and** the diff empty: the posture pin (`runner-process.record.command-line`, both blocks naming exactly the five options and no log option), the behaviour ids (`frame-ppm-refused-user-content` and `refuse-user.{audio-raw,psg-log-out,audio-wav}`), all three user roles (`cart-user.*`), and `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` empty. `runner/exec.c`'s `frame-ppm-user-content` guard stays before `ex_create`. — **Reversibility:** one-way — a weakened refusal is K3, a stop, not a reprice.
- The link closure is mechanical: `tools/check/host-symbols.sh` on the built artifact shows no `ivs_runner_*` import, with a stand-in that links the runner and is rejected. — **Reversibility:** costly — it is the only static fact that keeps the limb from becoming a second route into the runner's export callbacks.

**Packaging and counts**
- `data/expected/pkg-install-files.ids` stays **11** with a `pkg-install` selftest asserting the binary is absent; one `release-assets` case (`present-unlisted-member`) refuses an extensionless `bin/ivs-present` archive member and requires the two negative limbs not to fire. — **Reversibility:** costly — an installed or archived binary is the one outcome that turns a look limb into a shipped host.
- `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9` and the claim count of the exit the tree is in (`claims=29`, `provisional=28` — the tree is in **Exit B**) all hold. Zero new steps, faults or goldens: every capability is an id inside a suite that already runs, a control directory, an in-step selftest, or a registry row. — **Reversibility:** costly — the count-gate contract (D-56) makes a moved count a planning defect.

### Claude's Discretion
None — the owner delegated no question to discretion in this phase; every recorded answer came from a frozen upstream record (D-62, the scoping §3 rows, the ROADMAP criteria) or from the reversible-technical block above.

### Deferred Ideas (OUT OF SCOPE)
- **Input driving** ("an operator wants to drive the run"): deferred with that reversal condition. This phase presents a run, it does not play one.
- **A `.wav` rate option, a still-frame index option, a frame strip or a multi-frame picture**: not in the frozen surface; a later milestone re-opens the page if an operator asks.
- **A presented file as a handoff row**: rejected — `H16-2` already covers the look act and `handoffs` stays 9.
- **`ivs-present` in the release archive or the installed prefix**: refused by name in this phase; a shipped host remains D-49's reversal and an owner decision.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| TOOL-10 | A person can see and hear their own content's run through one documented, build-only, operator-local command; at most two operator-named files; refuses a work-tree output (except under ignored `refs/`), an existing path, and any extension but `.ppm`/`.wav`; never installed and never a release member; links no runner code so the runner's six derived-art refusals stay byte-identical; output is a rights-bearing operator-local artifact with its own row; a look or a listen is never evidence | §1 the build-only second-binary precedent; §2 the public core API surface a second `main` needs; §3 the two pure converters and what `tools/present` must link; §4 the link-closure predicate (and why `host-symbols.sh` cannot be pointed at the artifact verbatim); §5 the containment/existence/extension surface and the exact code shape to copy from `tools/inspect/inspect.c`; §6 the `runner-process` process-id shape and the zero-filled-image construction; §7 the rights row, the naming limb and its real scope; §8 the page-before-code ancestry probe; §9 the counts to hold; §10 the inventories each new id must enter, in the same commit |
</phase_requirements>

## Summary

The phase is **fully precedented**: every mechanism it needs already exists in the tree, and the
research question is not "what should we build" but "which committed file do we copy, and which
count does that move". A build-only second binary is the `tools/inspect/` pattern (own
`CMakeLists.txt`, own sources-list writer, no install rule, one `pkg-install` selftest, one
`release-assets` case). The output policy is `tools/inspect/inspect.c`'s `ix_inside_tree` +
`ix_open_output` pair, verbatim in behaviour: physical-parent resolution against a
configure-time tree root, `refs/` exception, `lstat` existence test, exclusive create. The
conversion is `runner/frame_export.c` (pure, and already compiled into a second target by
`tests/CMakeLists.txt:744`) plus `tools/pcm`'s `ivs_refpcm`. The test shape is
`runner-process.inspect.neg.*`, which already does exactly what criterion 2 asks: three
spellings of an in-tree path refused, then the positive write under `refs/` that must succeed.

Three findings change the plan materially, and all three are reported rather than reconciled:

1. **`tools/check/host-symbols.sh` cannot be pointed at the present artifact.** Its export limb
   compares the object's exported set against `data/expected/host-symbols.ids` in both
   directions, and its palette limb refuses any exported name matching
   `palette|rgb|ppm|framepreview` — and `ivs-present` necessarily defines
   `ivs_frameppm_palette` because it compiles `runner/frame_export.c`. Measured: on Darwin the
   linker localizes a static-archive symbol into the executable (`nm -g` on `build/dev/runner/ivs-run`
   shows **zero** `ivs_` names) while on GNU ELF the same symbols stay global, so the palette limb
   would fire on the Ubuntu leg and not on macOS — a platform-split verdict. The link closure must
   be a self-contained `nm` predicate over **all** symbols (normalized as `core-symbols.sh` does),
   which is platform-independent because it only asks whether any name begins `ivs_runner_`.
2. **The scope figures in the frozen scoping are stale.** The naming scope at `fc2a6ee` is
   **205 files** (195 under the four prefixes minus `tools/check/controls/`, plus 10 pages), not
   the 193 the scoping quotes, and **10 pages**, not seven: phases 21 and 22 each widened the page
   set. Adding `docs/presenting.md` makes it **11 pages / 206 files**. `docs/RIGHTS.md:91` still
   says "seven pinned operator pages" and `tools/check/files.cmake:22` still says "six", so the
   same commit that widens the scope must correct both sentences to eleven.
3. **The priced unit count is below what the criteria require.** The frozen cost table prices
   "4 process ids 0.40"; the ROADMAP criteria plus N5 need **six** ids (three refusals, one
   link-closure, one D-31 non-regression, one surface/usage). At the frozen 0.10 per process id
   that is 0.60, and the recomputed phase line is ≈1.345 hosted cpu-s against the frozen 1.335 —
   inside the 25 percent reprice threshold, so no reprice, but the plan must print the recomputed
   line rather than quote 1.135 or 1.335.

**Primary recommendation:** build `tools/present/` as a three-source target that compiles
`runner/frame_export.c` **directly** (never `ivs_runner_lib`), link `ivs_core` + `ivs_refpcm`,
copy `tools/inspect/inspect.c`'s `ix_inside_tree`/`ix_open_output` pair for the three refusals,
write both outputs once at the end of the run (buffer the PPM and the PCM; never `write_at`), and
put every new capability in an id or control that already runs — `runner-process.present.*`,
`pkg-install`'s `present-absent`, `release-assets`' `present-unlisted-member`, `c-build`'s
`c-build-unlisted-present-source`, `files`' `rights-presented-owner-art`.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Drive the machine (load, reset, run in unit steps) | **API/backend** — `core`'s public API (`ivs_machine_load/reset/run/info`) | — | The core owns all machine state; the limb only calls it. `runner/exec.c`'s machine drive is not reusable: it lives behind `ivs_runner_lib` and its state is static inside that library (`tools/inspect/inspect_trace.c:11-16`). |
| Size video/audio buffers | **API/backend** — the capacity rule in `ivs_run.h` read from `ivs_info` | — | The rule is published (`ivs_run.h:166-201`); hard-coding 159×96 or a slot size would be a second truth. |
| Convert one index plane to a picture | **Static library / pure function** — `runner/frame_export.c` compiled into the target | — | Pure, no I/O, no allocation; already compiled into a second target by `tests/CMakeLists.txt:744`. |
| Convert the PSG level stream to PCM + WAV header | **Static library** — `tools/pcm`'s `ivs_refpcm` | — | Pure integer module, its own static target, no install rule. |
| Decide whether an output path may be written | **Host/CLI layer** — `tools/present/present.c` | — | A host policy: it needs the physical filesystem and a configure-time tree root, both of which the core is forbidden to touch (D-01). |
| Write the two files | **Host/CLI layer** — POSIX in `tools/present/present.c` | — | `runner/hostio.c` is not linkable (it is a `main`-side TU of `ivs-run`, `runner/CMakeLists.txt:33-36`) and is an internal header the limb may not include. |
| Refuse in CI | **Host/CLI layer** — first check in `main` | — | Same rule and same order as `tools/disc-sweep.sh:46`. |
| Record the rights posture | **Data / policy** — `data/rights/presented-owner-art.json` + `rights.ids` + `docs/RIGHTS.md` | `files` step's naming limb | The ledger answers "may this be named/shipped"; the naming limb refuses the spellings inside the code prefixes and the operator pages. |
| Prove absence from the package and the archive | **Gate (existing steps)** — `pkg-install` selftest, `release-assets` case | — | Both mechanisms already exist; each is one new case name in an existing inventory. |
| Prove the link closure | **Test suite (process level)** — `runner-process` | — | The suite already receives the built binaries as `$<TARGET_FILE:…>` arguments and already runs `nm`-based checks (`runner-process.host.exports`). |

## Standard Stack

No new dependency. The phase adds **one internal CMake target** and **zero external packages**.

### Core
| Component | Version | Purpose | Why standard here |
|---|---|---|---|
| `ivs_core` (internal static target) | API 0.4.0 (`core/include/ivs/ivs.h:23-25`) | machine, load/validate, run, info | the only published machine surface; `[VERIFIED: core/include/ivs/ivs.h:23-25]` `#define IVS_API_VERSION_MAJOR 0u` / `_MINOR 4u` / `_PATCH 0u` |
| `ivs_refpcm` (internal static target, `tools/pcm`) | in-tree, no version | dense PSG levels → signed 16-bit PCM + 44-byte WAV header | pure integer, already a separate static target with no install rule `[VERIFIED: tools/pcm/CMakeLists.txt:15-25]` `add_library(ivs_refpcm STATIC ${IVS_PCM_SOURCES})` |
| `runner/frame_export.c` (compiled **into** the target, not linked from a library) | in-tree | index plane → binary PPM (P6, maxval 255) | pure; the precedent for compiling it into a non-runner target already exists `[VERIFIED: tests/CMakeLists.txt:744]` `add_executable(ivs_host_harness host/ivs_host_harness.c "${PROJECT_SOURCE_DIR}/runner/frame_export.c")` |
| C17 + POSIX in one TU | preset flags | `realpath`, `lstat`, `fopen("wbx")`, `unlink` | `tools/inspect/inspect.c` is the precedent for POSIX in a `tools/` binary; `runner-scan` confines POSIX to `runner/hostio.c` and does **not** scan `tools/` `[VERIFIED: tools/check/steps/runner-scan.sh:7-9]` "Scope: every FILELIST path runner/**/*.c and runner/**/*.h that exists" |

### Supporting
| Component | Purpose | When to use |
|---|---|---|
| `ivs_warnings`, `ivs_san` | the project's warning set and the sanitizer runtime | link both, as `ivs_inspect` does `[VERIFIED: tools/inspect/CMakeLists.txt:31]` `target_link_libraries(ivs_inspect PRIVATE ivs_runner_lib ivs_core ivs_core_internal ivs_warnings ivs_san)` |
| `nm` (`${NM:-nm}`) | the link-closure predicate | the same tool `host-symbols.sh` and `pkg-install` already use |
| `dd if=/dev/zero` | the zero-filled EXEC/GROM the ids run on | the existing construction `[VERIFIED: tests/runner-process-tap.sh:2103-2104]` `or_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }` |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|---|---|---|
| compiling `runner/frame_export.c` into `ivs_present` | link `ivs_runner_lib` | **refused**: it is the D-31 regression (K3). It would also import 24 `ivs_runner_*` symbols, measured on `build/dev/runner/ivs-run` and `build/dev/tools/inspect/ivs-inspect` in this session |
| a fifth `ivs-inspect` subcommand | extend the instrument | **refused by the frozen page**: "One binary, `ivs-inspect`, with four subcommands and no fifth name. A fifth name is a usage error, never a quiet alias." `[VERIFIED: docs/inspection.md:49-50]` |
| a sixth `ivs-run` derived-art option | extend the runner | **refused**: `runner-process.record.command-line` pins the two owner-content blocks to exactly five option names, and a sixth option *outside* the blocks would pass the posture pin while being the first derived-art output the posture does not name |
| a shell wrapper around `ivs-run` | `tools/owner-run.sh` shape | **refused**: `ivs-run` refuses every derived-art option for a scenario naming owner content (`runner/main.c:764-768`), so a wrapper cannot write the files without a sixth option; and a wrapper that passed an owner path as a *non-user* scenario would defeat D-31's whole posture |
| `runner/hostio.c`'s create/write/remove | reuse the runner's I/O | **refused**: `hostio.h` is a runner-internal header; the limb links no runner code and includes no internal header |

**Installation:** none. The phase adds no package, no archive, no shared object, no installed file.

**Version verification:** nothing to verify against a registry — the phase adds no external
package. The one version that *could* move is the software version (see "Where the frozen scoping
and the current tree disagree", item 6).

## Package Legitimacy Audit

**Not applicable — this phase installs no external package.** It adds one in-tree CMake target
(`ivs_present`) built from four in-tree sources plus one existing in-tree TU. No `npm`/`PyPI`/
`crates` name enters the tree, so the legitimacy gate has no input. `[VERIFIED: CMakeLists.txt:33-54]`
the eight existing `add_subdirectory` calls are all in-tree directories; the phase adds a ninth of
the same kind.

| Package | Registry | Age | Downloads | Source Repo | Verdict | Disposition |
|---|---|---|---|---|---|---|
| — (none) | — | — | — | — | — | — |

**Packages removed due to [SLOP] verdict:** none.
**Packages flagged as suspicious [SUS]:** none.

## Architecture Patterns

### System Architecture Diagram

```
argv ──► present.c ────────────────────────────────────────────────────────────────┐
          │ 1. CI refusal      (CI | GITHUB_ACTIONS set)            exit 2, 1 line  │
          │ 2. argument parse  (only the six frozen options)        exit 2, usage  │
          │ 3. containment     physical parent vs IVS_PRESENT_TREE_ROOT            │
          │                    └─ inside tree and not under refs/ → present-output-tree
          │ 4. extension       last dot suffix ∈ {.ppm,.wav}        → present-output-extension
          │ 5. existence       lstat() == 0 (dangling link counts)  → present-output-exists
          │ 6. bounds          frame cap, byte caps                 → harness failure  │
          ▼                                                                          │
   present_run.c ──► ivs_machine_storage_requirements / create                        │
          │          ivs_machine_load(EXEC), (GROM), ([CARTRIDGE])                     │
          │          ivs_machine_reset(POWER_ON)                                       │
          │          ivs_machine_info  ──► video_format, video_width/height,           │
          │                               video_slot_bytes, video_bytes_per_frame,     │
          │                               video_slack_frames, nominal_frame_ticks,     │
          │                               audio_format, audio_sample_bytes,            │
          │                               audio_sample_ticks, crystal_hz_num/den       │
          │          loop: ivs_machine_run(target = now + nominal_frame_ticks)         │
          │                 video buffer ──► last whole slot = vid_buf +               │
          │                                  (written/slot_bytes - 1)*slot_bytes       │
          │                 audio buffer ──► ivs_refpcm_feed(&st, …) ──► int16 PCM     │
          ▼                                                                          │
   convert + write (once, at the end)                                                │
     plane  = slot + IVS_FRAME_HEADER_BYTES (32)                                      │
     ppm    = ivs_frameppm_convert(plane, w, h, buf, cap, &written)                    │
     wav    = ivs_refpcm_wav_header(hdr, 48000, frames) || pcm                         │
     write both with one exclusive create each; remove by (dev,ino) on any failure     │
          │                                                                          │
          └──► exit 0, nothing on stdout, one line per refusal on stderr ◄────────────┘
```

### Recommended Project Structure
```
tools/present/
├── CMakeLists.txt      # target ivs_present, OUTPUT_NAME ivs-present, no install rule,
│                       # IVS_PRESENT_TREE_ROOT="${PROJECT_SOURCE_DIR}", sources-list writer
├── present.c           # CLI, CI refusal, containment/existence/extension, exclusive create,
│                       # removal by device+inode identity, the three tokens
├── present_run.c       # storage, load, reset, info, the unit-step loop, slot + PCM capture
└── present.h           # the two entry points and the run request struct
```

### Pattern 1: the build-only second binary (`tools/inspect` verbatim)
**What:** its own `add_executable`, `OUTPUT_NAME` hyphenated, `INTERPROCEDURAL_OPTIMIZATION OFF`,
`LINKER_LANGUAGE C`, no `install(TARGETS …)` anywhere, plus a sources-list writer that the
`c-build` step compares against the tracked sources.
**When to use:** always, for a tool that must exist in the build and never in the package.
**Example:**
```cmake
# Source: tools/inspect/CMakeLists.txt:22-40 (the pattern to copy)
set(IVS_INSPECT_SOURCES inspect.c inspect_trace.c inspect_dis.c)
add_executable(ivs_inspect ${IVS_INSPECT_SOURCES})
set_target_properties(ivs_inspect PROPERTIES OUTPUT_NAME ivs-inspect INTERPROCEDURAL_OPTIMIZATION OFF
  LINKER_LANGUAGE C)
target_link_libraries(ivs_inspect PRIVATE ivs_runner_lib ivs_core ivs_core_internal ivs_warnings ivs_san)
target_compile_definitions(ivs_inspect PRIVATE "IVS_INSPECT_TREE_ROOT=\"${PROJECT_SOURCE_DIR}\"")
set(listed "")
foreach(src IN LISTS IVS_INSPECT_SOURCES)
  string(APPEND listed "tools/inspect/${src}\n")
endforeach()
file(WRITE "${CMAKE_BINARY_DIR}/ivs-inspect-sources.txt.tmp" "${listed}")
file(COPY_FILE "${CMAKE_BINARY_DIR}/ivs-inspect-sources.txt.tmp" "${CMAKE_BINARY_DIR}/ivs-inspect-sources.txt"
  ONLY_IF_DIFFERENT)
```
For `ivs_present` the link line is `PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san` and the
source list additionally carries `"${PROJECT_SOURCE_DIR}/runner/frame_export.c"`, which the writer
must **not** list (it is a `runner/` path, already covered by `ivs-runner-sources.txt`).

### Pattern 2: the containment/existence/extension decision, in this order
**What:** resolve the tree root physically, resolve the output's *physical parent*, compare, allow
`refs/`, then `lstat` for existence, then create exclusively.
**When to use:** every output the limb writes, before anything is created.
**Example:**
```c
/* Source: tools/inspect/inspect.c:294-335 (ix_inside_tree) and :337-375 (ix_open_output) */
if (realpath(IVS_PRESENT_TREE_ROOT, root) == NULL) { /* detail: cannot resolve the root */ return -1; }
/* dir = out's parent; "." when no '/', "/" when the slash is first */
if (realpath(dir, phys) == NULL) { /* an unresolvable parent is a refusal, never a blind write */ return -1; }
rootlen = strlen(root);
if (strcmp(phys, root) != 0 && !(strncmp(phys, root, rootlen) == 0 && phys[rootlen] == '/')) return 0;
if (strcmp(phys + rootlen, "/refs") == 0 || strncmp(phys + rootlen, "/refs/", 6u) == 0) return 0;
return 1;
...
if (lstat(out, &sb) == 0) return REFUSED_EXISTS;      /* a dangling symlink is a path that exists */
f = fopen(out, "wbx");                                 /* the exclusive create */
```

### Pattern 3: the delivered frame and the audio stream
**What:** a run call delivers whole slots into the caller's video buffer and whole 4-byte samples
into the audio buffer; the *last delivered frame* is the last whole slot of the buffer.
**Example:**
```c
/* Source: runner/exec.c:1239-1258 — the last whole slot of this call */
size_t vgot = rep.video_bytes_written > vid_cap ? vid_cap : (size_t)rep.video_bytes_written;
if (vgot >= info.video_slot_bytes) {
  memcpy(last_slot, vid_buf + (vgot / info.video_slot_bytes - 1u) * info.video_slot_bytes, info.video_slot_bytes);
}
/* Source: runner/exec.c:1385 — the plane is the slot past its 32-byte header */
ivs_frameppm_convert(last_slot + IVS_FRAME_HEADER_BYTES, vid_width, vid_height, ppm, sizeof ppm, &written);
```

### Anti-Patterns to Avoid
- **Linking `ivs_runner_lib` "just for the converter".** It imports 24 `ivs_runner_*` symbols and
  makes `write_frame_ppm` reachable, which contradicts `runner/ivs_runner.h`'s "never for a
  scenario that names owner content". Compile the TU instead.
- **`write_at` / read-back hashing for the WAV.** The runner needs it because it streams PCM as it
  goes. The limb knows its total frame count up front, so it can size the PCM buffer exactly and
  write header+PCM once. One write path, no seek, no read-back.
- **A `--out-dir` option.** The containment rule exists to refuse "an option that accepts any
  path"; a directory option reintroduces exactly that.
- **Re-deriving the frame geometry.** `video_width`/`video_height`/`video_slot_bytes` come from
  `ivs_info`; a literal 159×96 is a second truth and would survive a profile change.
- **Reading the output in any test.** Not even "the file is bigger than 0" beyond the positive
  limbs the criteria already name; and never a pixel value, a hash or a digest.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| index plane → PPM | a new PPM writer | `ivs_frameppm_convert` (`runner/frame_export.c`) | it already encodes P6, the size line, the blank sentinel and the 17-entry palette; a second writer is a second palette |
| PSG levels → PCM | a resampler | `ivs_refpcm_init/feed/out_bound` | the exact rational box filter + DC block is subtle; the module is `static`, pure and already tested |
| WAV header | a RIFF writer | `ivs_refpcm_wav_header` | 44 bytes, mono/16-bit/rate, one pure call |
| "is this path inside the tree?" | a `strncmp` on the string | `realpath` of the parent + `realpath` of the root | a literal, a `..` spelling and a symlink must all get one answer; string prefixes get three |
| exclusive create | `open(O_CREAT\|O_WRONLY)` | `fopen(path, "wbx")` or `O_CREAT\|O_EXCL` | without `O_EXCL` a race truncates an existing file, which is the `present-output-exists` refusal inverted |
| removing a failed output | `unlink(path)` | `lstat` compare `(st_dev, st_ino)` against the create-time identity, then `unlink` | a file replaced or linked in meanwhile must never be removed (`runner/hostio.h:61-65`) |
| the link closure | a `grep` of the source for `ivs_runner_` | `nm` over the built artifact | a source grep cannot see a transitive link; the artifact is the fact |

**Key insight:** every hard part of this limb already has a committed, tested implementation in the
tree, and each of them is reachable **without** the runner library — which is the whole point of
the phase.

## Common Pitfalls

### Pitfall 1: the video buffer capacity rule is not `bytes_per_frame × frames`
**What goes wrong:** the run call refuses `BUFFER_TOO_SMALL` (reason 41) for a buffer sized to the
frame count alone.
**Why it happens:** the published rule adds a slack term:
`required = video_bytes_per_frame × (floor(D / F) + 1 + video_slack_frames)`
`[VERIFIED: core/include/ivs/ivs_run.h:178-183]` "required = video_bytes_per_frame * (floor(D / F) + 1 + video_slack_frames)".
`video_slack_frames` is 1 on this profile.
**How to avoid:** size per call, from `ivs_info`, exactly as `runner/exec.c:952-990` does; or run
one frame per call (`target = now + nominal_frame_ticks`), where the rule collapses to two slots.
**Warning signs:** `run-refused status=IVS_E_BUFFER_TOO_SMALL reason=41`.

### Pitfall 2: `audio_bytes_per_frame` is not "one sample"
**What goes wrong:** assuming 1 sample per frame, or `4 × frames`.
**Why it happens:** the per-frame audio size includes a slack of `ceil(U / P) + 1` samples
`[VERIFIED: core/include/ivs/ivs_run.h:199-201]` "The per-frame size includes a slack of ceil(U / P) + 1 samples".
**How to avoid:** read `audio_bytes_per_frame` and apply the same `(D / F + 1)` factor.

### Pitfall 3: a zero-filled EXEC halts immediately
**What goes wrong:** the tool treats `IVS_STOP_CPU_HALTED` as an error and refuses to write.
**Why it happens:** word `$0000` is `HLT`, so a zero-filled EXEC halts on its first instruction —
which is exactly the fixture the ids are required to use ("zero-filled files the test makes").
**How to avoid:** do **not** set `IVS_RUN_F_STOP_ON_HALT`; a halted CPU still steps, machine time
still advances, frame events still complete and the PSG is still caught up, so frames and silent
samples are delivered. Treat a stop reason as a stop, never as a refusal.
**Warning signs:** an id that writes no file on a zero-filled image.

### Pitfall 4: the container gate is history-blind, so the ancestry proof cannot be a gate step
**What goes wrong:** the plan tries to make `git merge-base --is-ancestor` a gate case.
**Why it happens:** `tools/gate-linux.sh` runs `git init -q && git add -A` inside the container
(`.planning/research/v0.5.0-scoping-1-phase-decomposition.md:§1`), and `hygiene-history` builds a
throwaway one-commit repo `[VERIFIED: tools/check/steps/hygiene-history.sh:32-50]`.
**How to avoid:** the ancestry proof is a **verify-block probe** on committed shas, exactly as
plan 18-01 wrote it `[VERIFIED: .planning/milestones/v0.4.0-phases/18-the-inspection-surface/18-01-PLAN.md:327-343]`.
**Warning signs:** a plan that claims criterion 1 is discharged by the gate.

### Pitfall 5: the claim-word tripwire fires on ordinary prose about a picture
**What goes wrong:** `text-claim-untagged` on `docs/presenting.md`.
**Why it happens:** the `text` step matches, case-insensitively and word-bounded,
`supports|compatible|passes|accurate|verified|runs|plays|playable|looks|sounds` on every line of
`docs/**/*.md` and waives only `[claim:CL-NNNN]` or `[nc]` on the same line
`[VERIFIED: tools/check/steps/text.sh:44-47]`.
**How to avoid:** write the page without those words where possible (as `docs/inspection.md` did:
zero hits, zero `[nc]`), and put `[nc]` on every line that needs one (as `docs/presentation.md`
does: three). "a person looks at the picture" is a finding.
**Warning signs:** `-- FAIL text-claim-untagged: docs/presenting.md:<n>`.

### Pitfall 6: the naming limb will refuse the row's own tokens if the page or the tool spells them
**What goes wrong:** `rights-token: presented-art docs/presenting.md`.
**Why it happens:** `docs/presenting.md` becomes a scanned page and `tools/present/` is inside the
`tools/` prefix, while the new row's tokens are refused spellings
`[VERIFIED: tools/check/rights-lib.cmake:425-428, 449]`.
**How to avoid:** the page and the tool talk about "a presented picture or sound" and "the operator
preview palette"; the two tokens appear only in `data/rights/presented-owner-art.json`, which is
outside every scanned prefix. Measured in this session over the current 205-file scope:
`presented-art` 0 hits, `presented-frame` 0 hits, `preview` 5 hits
(`docs/handoffs.md`, `runner/frame_export.c`, `runner/frame_export.h`, `runner/ivs_runner.h`,
`runner/main.c`) — which is why anything containing `preview` was rejected as a token.
**Warning signs:** `-- FAIL rights-token: presented-… <path>`.

### Pitfall 7: the `important-gates` step refuses a row naming a Pending requirement
**What goes wrong:** the registry rows land before TOOL-10 is flipped, and the gate fails.
**Why it happens:** `[VERIFIED: tools/check/steps/important-gates.sh:68-70]` "this step refuses a
row naming a Pending requirement and refuses a Complete requirement with no row, so the two
directions move together".
**How to avoid:** the registry rows, the `important-gates-count.ids` update, the toy registry line,
the toy count update and the `REQUIREMENTS.md` flip land in **one** commit (the shape plans 14-04
through 22-03 all used).
**Warning signs:** `-- FAIL important-gates-unknown-id: line <n>` on the row, or
`important-gates-count-stale: gates`.

### Pitfall 8: `nm -g` on a Darwin executable sees nothing
**What goes wrong:** the link-closure id passes vacuously on macOS.
**Why it happens:** measured this session — `nm -P -g --defined-only build/dev/runner/ivs-run`
returns exactly one line, `__mh_execute_header T 100000000 0`; the static-archive symbols are
**localized** (`t _ivs_runner_execute`), so `-g` hides them. On GNU ELF they stay global.
**How to avoid:** read **all** symbols (`nm` without `-g`), normalize with the project's `norm()`
recipe (skip `<2` fields, skip `:`-terminated headers, strip `@ver`, strip one Darwin `_`), and
assert a **liveness guard** — the artifact's symbol set must be non-empty and must contain at least
one `ivs_` name of its own.

### Pitfall 9: a new `tools/` directory silently leaves the SPDX/ASCII rule
**What goes wrong:** `tools/present/*.c` is outside `integrity`'s C pattern, so an SPDX-less or
non-ASCII source is never caught.
**Why it happens:** the pattern is an explicit alternation
`[VERIFIED: tools/check/integrity.cmake:84]` `OR p MATCHES "^runner/.*[.](c|h|sh|cmake)$" OR p MATCHES "^tools/(pack|cart|pcm|asm|bench|flatwrap|inspect)/.*[.](c|h)$"`.
**How to avoid:** add `present` to the alternation in the same commit, as plan 18-02 did for
`inspect`.

## Code Examples

### The two pure converters' exact contracts
```c
/* Source: runner/frame_export.h:20-32 */
#define IVS_FRAMEPPM_PALETTE_ENTRIES 17u   /* 0..15 colours, then the blank value */
size_t ivs_frameppm_bound(uint32_t width, uint32_t height);        /* exact byte count, SIZE_MAX if it does not fit */
int    ivs_frameppm_palette(uint32_t i, uint8_t rgb[3]);           /* 1 on success, 0 out of range */
int    ivs_frameppm_convert(const uint8_t *plane, uint32_t width, uint32_t height,
                            uint8_t *out, size_t cap, size_t *written);
/* errors: IVS_FRAMEPPM_OK 0, _E_ARG 1, _E_SPACE 2, _E_PIXEL 3 */
/* For 159 x 96: 3 + 3 + 1 + 2 + 1 + 4 + 159*96*3 = 45806 bytes. */
```
```c
/* Source: tools/pcm/ivs_refpcm.h:52-61, 83-111 */
#define IVS_REFPCM_RATE_48000 48000u
#define IVS_REFPCM_WAV_HEADER_BYTES 44u
int    ivs_refpcm_init(ivs_refpcm_state *st, uint64_t crystal_num, uint64_t crystal_den,
                       uint32_t sample_period_ticks, uint32_t rate);
size_t ivs_refpcm_out_bound(const ivs_refpcm_state *st, size_t nsamples);
int    ivs_refpcm_feed(ivs_refpcm_state *st, const uint8_t *levels, size_t nsamples,
                       int16_t *out, size_t out_capacity, size_t *produced);
int    ivs_refpcm_wav_header(uint8_t out[44], uint32_t rate, uint64_t nframes);
/* errors: OK 0, E_ARG -1, E_SPACE -2, E_LEVEL -3 */
```
`ivs_refpcm_init` is called with the profile's `crystal_hz_num`/`crystal_hz_den`,
`audio_sample_ticks` and 48000 — exactly the runner's call `[VERIFIED: runner/exec.c:1109-1110]`.
`ivs_refpcm_feed` takes the *dense* buffer (4 bytes per sample: A, B, C, 0) and returns int16
frames; the tool must therefore keep the level bytes and the PCM frames in separate buffers.

### The frame slot, byte for byte
```c
/* Source: core/include/ivs/ivs_machine.h:113-131 */
#define IVS_OUTPUT_FORMAT_INDEX8_FRAMES_V1 2u
#define IVS_FRAME_HEADER_BYTES 32u
#define IVS_FRAME_F_DISPLAYED 1u
#define IVS_PIXEL_BLANK 0xFFu
#define IVS_PIXEL_COLOR_MAX 15u
/*   offset 0   be64 tick     machine tick of the frame event the slot belongs to
 *   offset 8   be64 index    frame index, counted from reset
 *   offset 16  be32 width    positions per row
 *   offset 20  be32 height   rows
 *   offset 24  be32 flags    bit 0 (IVS_FRAME_F_DISPLAYED)
 *   offset 28  be32 reserved written 0
 * then height rows of width bytes, row-major from the top-left, one byte per position. */
```
A delivered frame is identified by its position in the buffer and cross-checked by the header's
`index`; the last delivered frame is the last whole slot (`vgot / slot_bytes - 1`), and the plane
starts at `slot + IVS_FRAME_HEADER_BYTES`.

### The posture pin the D-31 id must not weaken
```sh
# Source: tests/runner-process-tap.sh:1392-1409 (runner-process.record.command-line)
_b1=$(grep -n -F -e 'if (frame_ppm_path != NULL || video_raw_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
_b2=$(grep -n -F -e 'if (audio_raw_path != NULL || psg_log_path != NULL || audio_wav_path != NULL) {' "$root/runner/main.c" | sed -n 's/:.*//p')
# … then: _o1 must equal '--frame-ppm --video-raw ' and _o2 '--audio-raw --audio-wav --psg-log-out ',
# and neither block may name --record-input or --replay-input.
```
`frame-ppm-user-content` is at `runner/exec.c:1541` and `ex_create` at `runner/exec.c:1542`
`[VERIFIED: runner/exec.c:1539-1542]` — the ordering criterion 3 names is **not currently
asserted by any id** (measured: `grep -rn "ex_create" tests/ tools/ data/expected/` returns only a
comment in `data/expected/host-imports.ids:7`), so the D-31 id adds a genuinely new static fact.

## State of the Art

| Old approach | Current approach | When changed | Impact |
|---|---|---|---|
| a screenshot as evidence of a machine | the index plane, the digest chain and hand-derived frames; a person's look is a handoff row | D-08/D-13/D-17, re-frozen as policy | `docs/presentation.md` clause 3 and clause 5 are the standing rule |
| a fifth `ivs-inspect` subcommand for frames | a separate build-only binary | D-62, 2026-11-27 | `docs/inspection.md:49-50` stays true |
| "owner content may never be rendered" (a misreading of D-31) | "a derived file of owner content may exist only outside every tracked path, and an option that accepts any path cannot guarantee that" | recorded in the CONTEXT and W17 | `ivs-inspect` already proves the exception for a trace; this limb is the same class |

**Deprecated/outdated:**
- `tools/pcm/ivs_refpcm.h:13-15` and `tools/pcm/CMakeLists.txt:3-4` both say the library is
  "linked only by the runner's operator-side `--audio-wav` and by suite runner". Linking it from
  `tools/present` makes both sentences false; they must be corrected in the same commit.
- `runner/frame_export.h:2-8` describes the export as the runner's `--frame-ppm` only; a second
  consumer makes the sentence incomplete (the "never evidence" clause stays true and stays).
- `tools/check/files.cmake:22` ("one of the six pinned operator pages") and `docs/RIGHTS.md:91`
  ("seven pinned operator pages", listing seven) are both stale against the code's ten; the
  widening commit corrects both to eleven.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Six process ids are needed, not the four the frozen cost table prices (0.40 → 0.60), so the phase line recomputes to ≈1.345 hosted cpu-s | §9, Validation Architecture | The plan prints a stale price and the checkpoint word is wrong. Mitigation: the plan prints its own recomputed line from `.planning/ci-runs.tsv` at its start commit (I4/I5) |
| A2 | The registry rows can reuse the existing gate names `runner-process`, `pkg-install`, `release-assets`, `c-build`, `manifests`, so `gates` stays 160 and only `lines` moves (+5 → 440) | §9 | `gates` moves and the count expectation (`data/expected/important-gates-count.ids`) needs a second line changed. Mitigation: the plan recomputes both tokens from the step's own pass line in the same commit |
| A3 | `docs/presenting.md` moves `docs` 67 → 68 and `doc-files` 66 → 67 | §9 | A different count moves. Mitigation: same — recompute from the pass line, never quote |
| A4 | The `text` step will fire on ordinary prose unless `[nc]` is used; `docs/inspection.md` avoided the ten words entirely | Pitfall 5 | The page is refused and must be edited (a new commit, and for a frozen page an *appended* amendment) |
| A5 | A zero-filled EXEC halts at its first instruction and frames are still delivered without `IVS_RUN_F_STOP_ON_HALT` | Pitfall 3 | The positive limb writes no frame and the id fails. Mitigation: the plan runs the tool by hand on a `dd`-made image before writing the id (a throwaway probe, not a committed case) |

**If this table were empty:** every claim in this research was verified or cited.

## Open Questions (RESOLVED)

1. **How does a second `main` get the runner's converters without linking the runner?**
   *Resolved:* compile `runner/frame_export.c` into the target — the tree already does this for
   `ivs_host_harness` `[VERIFIED: tests/CMakeLists.txt:744]` — and link `ivs_refpcm`, a separate
   static target with no install rule `[VERIFIED: tools/pcm/CMakeLists.txt:15-25]`.

2. **Can `tools/check/host-symbols.sh` be the link-closure check, as the frozen scoping says?**
   *Resolved: no, not verbatim, and the reason is measured.* Its export limb compares against the
   shim's own nine-name pin in both directions, and its palette limb refuses exported names
   matching `palette|rgb|ppm|framepreview` `[VERIFIED: tools/check/host-symbols.sh:139-142]`;
   `ivs-present` defines `ivs_frameppm_palette`. Measured: `nm build/dev/tools/inspect/ivs-inspect`
   contains `ivs_frameppm_palette` once and 24 `ivs_runner_*` symbols; `nm -g` on a Darwin
   executable shows none of them. **Recommendation:** a self-contained predicate in the case
   runner over `nm` (all symbols, normalized) plus the shim's own import discipline cited, not
   reused. The plan records this as a deviation from the scoping's sentence with this measurement
   as its reason.

3. **What is the stand-in that proves the predicate can fail?**
   *Resolved:* the artifact that links the runner is already in the suite's hands — `$ivs_run` is
   argument 2 of `tests/runner-process-tap.sh` and `$inspect` (which links `ivs_runner_lib`) is
   argument 9. Measured this session: `ivs-run` and `ivs-inspect` each carry 24 `ivs_runner_*`
   symbols; `ivs_flatwrap`, a build-only tool that does not link the runner, carries 0. The case
   asserts the predicate fires on `$ivs_run`, does not fire on `$present`, and does not fire on
   `$flatwrap` — a positive, a negative and a second negative, all free.

4. **Does the limb need a `.gitignore` line or a `binary-ext.txt` line?**
   *Resolved: no.* `/refs/`, `*.wav`, `*.ppm` and `*.vraw` are already ignored
   `[VERIFIED: .gitignore:2,18,20,21]`, and `wav`, `ppm`, `vraw`, `ivst` are already binary by name
   `[VERIFIED: tools/check/binary-ext.txt:45-49]`.

5. **Where does the new id inventory line have to land?**
   *Resolved: in the same commit as the case.* `tests-inventory` requires each suite's result id set
   to equal `data/expected/tests/<suite>.ids` in both directions
   `[VERIFIED: tools/check/steps/tests-inventory.sh:8-22]`, and the control runner finds a control
   by directory and by its line in `data/expected/controls/*.ids`
   `[VERIFIED: tools/check/run-controls.sh:4-8]`.

6. **Is the version bumped in this phase?**
   *Resolved: not by the phase's criteria; it is a release-time act.* The milestone context says
   the software version is "0.5.0 if released (a minor bump under D-30 only if a new build-only
   target ships, which Phase 23 is)", but no Phase 23 criterion names a version, and `W10`'s
   release text is Phase 24's close. **Recommendation:** the plan states explicitly that the
   version macros stay `0.4.0` in this phase and that the bump is Phase 24's release decision;
   leaving it implicit is how a `release-version-skew` finding appears at the wrong phase.

7. **What exactly must the page say, and in what order?**
   *Resolved:* the five frozen contents of criterion 1, in `docs/inspection.md`'s shape — command
   surface, refusal tokens with their positive boundaries, liveness guards, rights, "what this is
   not", and an append-only `## Amendments` section — because a later id extracts the token block
   between two headings (`sed -n '/^## Refusal tokens/,/^## Liveness guards/p'`,
   `[VERIFIED: tests/runner-process-tap.sh:3609-3610]`).

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| `cmake` ≥ 3.25 | the new target, `file(COPY_FILE …)` | ✓ | (gate asserts it: `tools/gate.sh:80-81`) | — |
| `ninja` | presets | ✓ | (gate asserts it) | — |
| C17 compiler | the target | ✓ | `cc=AppleClang` in the pass line | the container leg's GCC |
| `nm` | the link-closure predicate | ✓ | `${NM:-nm}`; measured in this session | — |
| `dd` | the zero-filled fixtures | ✓ | POSIX | `head -c N /dev/zero` |
| `realpath(3)`, `lstat(3)`, `fopen("wbx")` | containment/existence | ✓ | POSIX.1-2008 | — |
| `git` | the ancestry verify-block probe only | ✓ | — | — |
| `docker` | **not this phase** (W16 is Phase 24) | ✓ (`docker info` rc 0 per the frozen scoping) | — | `not run` is Phase 24's line, not this phase's |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

## Validation Architecture

`workflow.nyquist_validation` is not `false` in `.planning/config.json` (the key is absent), so this
section is present. **Every capability lands as an id, a control, an in-step selftest or a registry
row inside a suite that already runs. Zero new gate steps, zero new faults, zero new goldens.**

### Test Framework
| Property | Value |
|----------|-------|
| Framework | `ctest` + the project's TAP shell suites + the `tools/gate.sh` step/control runner |
| Config file | `tests/CMakeLists.txt` (suite registration), `tools/gate.sh` (step order), `tools/check/run-controls.sh` (controls) |
| Quick run command | `cmake --build --preset dev --target ivs_present && sh tests/runner-process-tap.sh "$PWD" build/dev/runner/ivs-run build/dev/tools/pack/ivs-pack build/dev/images Debug build/dev/tools/flatwrap/ivs_flatwrap build/dev/host/libivs_retro.so build/dev/tests/ivs_host_harness build/dev/tools/inspect/ivs-inspect build/dev/tools/present/ivs-present` (one suite, one preset) |
| Full suite command | `sh tools/gate.sh` (measured this session: `gate-time total=82`, `gate-cpu user=148.91 sys=145.27`) |

### Phase Requirements → Test Map
| Req ID | Criterion | Behavior | Test Type | Automated Command / mechanism | File Exists? |
|--------|-----------|----------|-----------|-------------------------------|--------------|
| TOOL-10 | 1 | the page exists, is added by exactly one commit, `tools/present/` is absent at that commit, and the doc commit is an ancestor of the first tool commit | verify-block probe (not a gate step — the container is history-blind) | `git log --diff-filter=A --format=%H -- docs/presenting.md` → exactly one sha; `git ls-tree -r --name-only <sha> \| grep -c '^tools/present/'` → 0; `git merge-base --is-ancestor <doc> <first tool commit>` → 0; byte-prefix freeze: `head -c $(wc -c < <doc>:docs/presenting.md) docs/presenting.md \| cmp - <doc>:docs/presenting.md` | ❌ Wave 0 — the page itself (plan 23-01) |
| TOOL-10 | 2 | three refusals each beside its positive: `present-output-tree` (literal, `..`, symlink), `present-output-exists` (byte-identical), `present-output-extension`; positive = the `refs/` write that must succeed | process ids | `runner-process.present.neg.present-output-tree` (+ positive `refs/` write inside the same id), `.present.neg.present-output-exists`, `.present.neg.present-output-extension` | ❌ Wave 1 (`tools/present/*`, 3 ids in `data/expected/tests/runner-process.ids`) |
| TOOL-10 | 2 | the run itself: two files written from a zero-filled EXEC+GROM, the PPM's `P6` header and exact bound, the WAV's `RIFF`/rate/44+2n length — **headers and lengths only, never a pixel, a sample or a hash** | process id | folded into `runner-process.present.neg.present-output-tree`'s positive limb (one launch, both files) | ❌ Wave 1 |
| TOOL-10 | 3 | the artifact carries no `ivs_runner_*` symbol; the same predicate fires on `$ivs_run` and stays quiet on `$flatwrap`; `nm` output non-empty and carries at least one `ivs_` name (liveness) | process id | `runner-process.present.link-closure` | ❌ Wave 1 |
| TOOL-10 | 3 | the two owner-content blocks name exactly the five options; `frame-ppm-user-content` precedes `ex_create` in `runner/exec.c` | process id (static source assertions) | `runner-process.present.d31-non-regression` | ❌ Wave 1 |
| TOOL-10 | 3 | `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` is empty | verify-block probe | one command in the plan's verify block | ❌ Wave 1 (verify) |
| TOOL-10 | 3 | a positional argument is a usage error; `--help` names the six options and prints no token; every token the tool can print is named in the page's block and vice versa | process id | `runner-process.present.surface` | ❌ Wave 1 |
| TOOL-10 | 4 | the rights row parses, is in `rights.ids`, its `item` is verbatim in `docs/RIGHTS.md`, `rights-pinned` stays 4/4, and the two tokens are refused where planted | `manifests` + `files` steps, one control | `rights-presented-owner-art` control (`CHECK files`; `EXPECT FAIL rights-token: presented-art tools/present/…`; `FORBID rights-pinned-stale`, `rights-doc-row`, `rights-id-missing`, `rights-id-extra`) | ❌ Wave 1 |
| TOOL-10 | 5 | the binary is absent from the 11-file prefix | `pkg-install` in-step selftest | `present-absent` (a planted `bin/ivs-present` in a copy of the installed prefix → `pkg-inventory-extra: bin/ivs-present`) | ❌ Wave 1 (`data/expected/pkg-selftests.ids`) |
| TOOL-10 | 5 | the binary is absent from a release archive | `release-assets` case | `present-unlisted-member` (an extensionless `bin/ivs-present` the list does not name → `release-assets-extra-member: bin/ivs-present`, with `FORBID`-equivalent negative limbs for `-binary-member` and `-missing-member`) | ❌ Wave 1 (`data/expected/release-assets-selftests.ids`) |
| TOOL-10 | 5 | the new sources are compiled and listed | `c-build` control | `c-build-unlisted-present-source` (overlay `tools/present/extra.c` → `FAIL c-build-unlisted-source: tools/present/extra.c`) | ❌ Wave 1 (`data/expected/controls/runner-hygiene.ids`) |
| TOOL-10 | 5 | no frame/audio/trace artifact is tracked; no new extension, no new ignore line | `files`, `release-assets`, `hygiene` | `git ls-files \| grep -E '\.(ppm\|wav\|vraw\|ivst)$'` empty; `binaries-listed=0` | ✅ existing |
| TOOL-10 | 5 | `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28` hold | the gate's own pass line | `sh tools/gate.sh` — token-by-token comparison against the plan's predicted string | ✅ existing |

### Sampling Rate
- **Per task commit:** `cmake --build --preset dev --target ivs_present` + the one affected suite
  (`sh tests/runner-process-tap.sh …` for a present id, `sh tools/check/run-controls.sh` for a
  control) + the cheap consistency steps (`files`, `manifests`, `integrity`, `important-gates`).
- **Per wave merge:** `sh tools/gate.sh`, both shells sequentially and compared (lesson 33).
- **Phase gate:** the full suite green before `/gsd:verify-work`, plus the two verify-block probes
  (ancestry, `git diff -- runner/`) whose results are recorded in the phase's VERIFICATION.

### Wave 0 Gaps
- [ ] `docs/presenting.md` — the page itself, frozen alone in wave 1 (plan 23-01). Nothing else in
      the phase may exist in that commit.
- [ ] `tools/present/{CMakeLists.txt,present.c,present_run.c,present.h}` — wave 2.
- [ ] `data/expected/tests/runner-process.ids` — 6 new ids, same commit as their cases.
- [ ] `data/expected/pkg-selftests.ids`, `data/expected/release-assets-selftests.ids`,
      `data/expected/controls/runner-hygiene.ids`, `data/expected/controls/rights.ids` — one new
      case/control name each, same commit.
- [ ] `data/rights/presented-owner-art.json` + `data/expected/rights.ids` + `docs/RIGHTS.md` +
      `tools/check/rights-lib.cmake`'s page list — one commit (W17/A5).
- [ ] `tools/check/controls/_good/tree/CMakeLists.txt` (ninth `file(WRITE …)`) +
      `tools/check/controls/_good/tree/tools/present/good.c`.
- [ ] `data/expected/important-gates.ids` (+ `important-gates-count.ids`) and the toy registry pair
      + the toy `.planning/REQUIREMENTS.md` — one commit, together with the TOOL-10 flip.
- [ ] `tools/check/integrity.cmake`'s C pattern gains `present`.
- Framework install: none — `ctest`, the TAP suites and the gate already exist.

### Latency notes
- Each new process id launches the tool once (or three times for the three spellings), on a run of
  one or two frames: ~60 k machine ticks per frame, i.e. microseconds of emulated work plus process
  start. The `IVS_RUNNER_PROCESS_TIMEOUT` default of 60 s is never approached.
- The PPM bound for 159×96 is 45,806 bytes and the WAV for two frames is well under 100 kB, so the
  byte caps are not a runtime factor; they exist to make a runaway run a harness failure rather
  than a disk event.
- The two new controls and the two in-step selftests add no build: the control runner copies
  `_good/tree` and runs one step; the selftests run one `check_inventory` over a copy.

## Security Domain

`security_enforcement` is enabled (absent in `.planning/config.json` = enabled), so this section is
required. The limb's whole security story is a **rights** story, not a network/authentication one:
it has no network, no authentication, no session, no cryptography and no untrusted peer. Its
adversary model is "an accident that puts a rights-bearing derived file into a tracked path or into
a shipped artifact".

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | — |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes | every argument validated before any write; the refusal order is CI → arguments → containment → extension → existence → bounds; `ivs_machine_load` is the only content validator and it validates before the first write `[VERIFIED: core/include/ivs/ivs_machine.h:376-394]` |
| V6 Cryptography | no | the limb computes no digest; it must not (a digest of an owner file is a claim about identity, and `docs/RIGHTS.md` permits one only as a recorded fact) |
| V12 Files and Resources | yes | exclusive create (`O_EXCL`/`"wbx"`), physical-parent containment, removal by `(st_dev, st_ino)` identity, byte and frame caps that refuse rather than truncate |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| a derived file of owner content committed to the tree | Information disclosure | containment refusal + `binary-ext.txt` (ppm/wav already listed) + `.gitignore` (already ignored) + `files-unlisted-binary` controls |
| the limb becoming a second route into the runner's export callbacks | Elevation of privilege | link closure: the artifact carries no `ivs_runner_*` symbol; the D-31 posture pin and behaviour ids stay byte-identical |
| a shipped host by accident | Information disclosure / Tampering | `pkg-install-files.ids` stays 11 with `present-absent`; one `release-assets` case refuses the archive member |
| symlink/`..` escape from the containment rule | Tampering | `realpath` of the *parent*, not the string; an unresolvable parent is a refusal |
| truncating an existing operator file | Tampering / Denial of service | `lstat` then exclusive create; the refused run leaves the file byte-identical (asserted by `cmp`) |
| a runaway run filling the disk | Denial of service | a frame-count cap and a byte cap per output, checked **before** the first write; a passing cap is a harness failure; the partial file is removed by identity |
| an owner image reaching CI | Information disclosure | `CI`/`GITHUB_ACTIONS` refused first; the ids run on `dd`-made zero-filled files only |

## Where the frozen scoping and the current tree disagree

Reported, not reconciled. Each item names the frozen sentence, the measured fact, and the cost.

1. **The naming scope's size and page count.** Frozen (`v0.5.0-scoping-3` §3.1): "four path
   prefixes … plus **`docs/presenting.md`** as a deliberate diff (8 pages, 194 files)". Measured at
   `fc2a6ee`: 4 prefixes (195 files after the `tools/check/controls/` exclusion) + **10** pages =
   **205** files; with `docs/presenting.md` → **11 pages, 206 files**. Phases 21 and 22 each added a
   page to the set (`docs/stic/source-ledger.md`, `docs/stic/source-forms.md`,
   `docs/stic/second-reader-protocol.md` — the last two additions are documented in
   `[VERIFIED: tools/check/rights-lib.cmake:410-424]`). Cost: the plan quotes 206, not 194, and the
   commit corrects two stale sentences (item 2).
2. **Two stale page-count sentences.** `[VERIFIED: docs/RIGHTS.md:91]` "… and additionally on seven
   pinned operator pages, which are `README.md`, `docs/running.md`, `docs/owner-images.md`,
   `docs/packaging.md`, `docs/diagnostics.md`, `docs/handoffs.md` and this page." and
   `[VERIFIED: tools/check/files.cmake:21-23]` "or one of the six pinned operator pages". The code
   has ten; the widening makes eleven. Phase 21's defect-1 correction fixed `host/` but not the
   page count.
3. **The priced unit count.** Frozen (`v0.5.0-scoping-4` §6): "23 | 4 process ids 0.40 … **1.135**";
   the milestone context prices the phase at **1.335**. The criteria need six ids (0.60). Recomputed
   line: 6 × 0.10 + 2 controls × 0.31 + 2 in-step selftests × 0.05 + 5 registry rows × 0.005 =
   **1.345** hosted cpu-s — +0.75 percent over the milestone's 1.335 and +18.5 percent over the
   scoping's 1.135, both inside the 25 percent reprice threshold. The plan prints its own
   recomputation at its start commit (I4/I5) and does not quote either number as authority.
4. **`host-symbols.sh` as the link-closure mechanism.** Frozen: "The link closure is mechanical:
   `tools/check/host-symbols.sh` on the built artifact shows no `ivs_runner_*` import". Measured:
   the script's export limb is pinned to the shim's nine names and its palette limb would fire on
   the present artifact's own `ivs_frameppm_palette` on GNU but not on Darwin. This is a **deviation
   with a measurement**, and the plan records it as such rather than silently substituting.
5. **The `binary-ext.txt` size.** Frozen (`v0.5.0-scoping-3` §1): "34 extensions". Measured:
   **33** non-comment entries (`wav`, `ppm`, `vraw`, `ivst` among them). Comment-only consequence;
   no record should quote the number.
6. **The software version.** The milestone context says "0.5.0 if released (a minor bump under D-30
   only if a new build-only target ships, which Phase 23 is)". No Phase 23 criterion names it, and
   `core/include/ivs/ivs.h:23-25` still reads `0.4.0`. The plan must say so explicitly (see Open
   Question 6) or the bump lands by accident in a phase whose verify block predicts `0.4.0`.
7. **Two stale sentences the frozen W17 set does not name.** `tools/pcm/ivs_refpcm.h:13-15` and
   `tools/pcm/CMakeLists.txt:3-4` say `ivs_refpcm` is linked only by the runner library and by
   suite runner; `runner/frame_export.h:2-8` describes one consumer. All three become incomplete or
   false. W17 lists "the `docs/runner.md` sentence change" but not these; the plan adds them to the
   A5 commit.
8. **`docs/runner.md`'s stale sentence is already gone.** The scoping's stale-text item 3 quotes
   "the only way anyone sees the owner's own run today is the untracked `refs/probe/probe.c`"; that
   sentence does not exist in `docs/runner.md` at `fc2a6ee` (measured: no occurrence of "untracked"
   in `docs/*.md`). The two sentences that **do** exist and that this phase falsifies are
   `[VERIFIED: docs/handoffs.md:173-174]` ("the route writes no file of what the images caused" and
   "The picture and the sound can only be judged through a frontend that presents them") and
   `[VERIFIED: docs/owner-images.md:86]` (the same claim in one sentence).
9. **`docs/presentation.md` already exists and is outside the naming scope.** The phase's page is
   `docs/presenting.md`; the tree already carries a frozen six-clause palette policy at
   `docs/presentation.md`, and that page is **not** in the naming limb's page set. Two consequences:
   the new page must cite it rather than restate it (clause 2 already carries the
   "not STIC colour data" label and clause 5 the "words a person uses … are never evidence"
   sentence), and a plan that adds `docs/presentation.md` to the page set would be a *second*
   widening with its own control — out of scope for this phase, reported for the next audit.

## Sources

### Primary (HIGH confidence — read in this session, quoted verbatim above)
- `core/include/ivs/ivs_machine.h` — the output formats, the frame-slot layout, `ivs_info` v1–v4, the load/run refusal reasons.
- `core/include/ivs/ivs_run.h` — the run request/report, the capacity rules, the audio/PSG-log layouts.
- `core/include/ivs/ivs.h` — the API version macros.
- `runner/frame_export.h`, `runner/frame_export.c` — the PPM contract, the 17-entry palette, the bound formula.
- `tools/pcm/ivs_refpcm.h`, `tools/pcm/CMakeLists.txt` — the PCM/WAV contract and the target's own sentence.
- `runner/exec.c` — `ex_plan_buffers`, the last-whole-slot idiom, the `frame-ppm-user-content` guard's position.
- `runner/CMakeLists.txt`, `CMakeLists.txt`, `tests/CMakeLists.txt` — the target graph, the registration of `runner-process` and its nine arguments.
- `tools/inspect/CMakeLists.txt`, `tools/inspect/inspect.c` — the build-only second binary and the containment/existence implementation.
- `tools/check/host-symbols.sh`, `data/expected/host-symbols.ids`, `data/expected/host-imports.ids`, `tools/check/core-symbols-allow.txt` — the export/import contracts and why they are shim-specific.
- `tests/runner-process-tap.sh` — `record.command-line`, `operator.frame-ppm-refused-user-content`, `refuse-user.*`, `inspect.neg.*`, `inspect.surface`, `host.exports`.
- `tools/check/release-assets.sh`, `tools/check/steps/release-assets.sh`, `tools/check/steps/pkg-install.sh`, `tools/check/steps/c-build.sh`, `tools/check/steps/tests-inventory.sh`, `tools/check/steps/important-gates.sh`, `tools/check/steps/integrity.sh`/`integrity.cmake`.
- `tools/check/rights-lib.cmake`, `tools/check/files.cmake`, `data/rights/*.json`, `data/expected/rights.ids`, `data/expected/rights-pinned.ids`, `docs/RIGHTS.md`.
- `tools/disc-sweep.sh`, `tools/check/steps/hygiene-history.sh`, `tools/check/run-controls.sh`.
- `docs/inspection.md`, `docs/presentation.md`, `docs/handoffs.md`, `docs/owner-images.md`.
- `.planning/milestones/v0.4.0-phases/18-the-inspection-surface/18-01-PLAN.md` — the page-before-code verify block.
- `.planning/MILESTONE-CONTEXT.md`, `.planning/research/v0.5.0-scoping-{1,3,4}.md`, `.planning/ops/GUARDRAILS-v0.5.md`, `.planning/ROADMAP.md:379-419`, `.planning/REQUIREMENTS.md`, `.planning/phases/23-a-way-to-look/23-CONTEXT.md`.

### Secondary (MEDIUM confidence)
- The measured gate pass line at `fc2a6ee` (this session, `sh tools/gate.sh`): every count in this
  document that is not read from a file directly is read from that line.
- The `nm` measurements on `build/dev/**` (this session): 24 `ivs_runner_*` symbols in `ivs-run` and
  `ivs-inspect`, 0 in `ivs_flatwrap`, 1 `ivs_frameppm_palette` in `ivs-inspect`, 0 `ivs_` names
  under `nm -g` on a Darwin executable.

### Tertiary (LOW confidence)
- The prediction that `gates` stays 160 and `lines` moves 435 → 440 (A2). Derived from the row
  shapes of the existing registry, not from a run.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — every component is an in-tree target or a POSIX call, each read this session with its line range.
- Architecture: HIGH — the containment, the slot idiom, the capacity rule and the converter contracts are all committed code with a second consumer precedent.
- Pitfalls: HIGH for 1–3, 5–9 (measured or read); MEDIUM for 4 (the container's history-blindness is from the frozen scoping, not re-measured here).
- Counts and price: MEDIUM — the counts are recomputed from a real gate run at `fc2a6ee`; the price is arithmetic over the frozen unit table and is flagged A1/A2/A3.

**Research date:** 2026-11-28
**Valid until:** 30 days for the mechanism; 7 days for every count (they move with each commit).
