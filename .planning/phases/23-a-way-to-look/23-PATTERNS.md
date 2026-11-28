# Phase 23: A Way to Look — Pattern Map

**Mapped:** 2026-11-28
**Tree:** `d545b25b` (three docs commits on `fc2a6ee6`; no code has moved)
**Files analyzed:** 33 (8 created, 25 modified)
**Analogs found:** 33 / 33 — every file has a committed, tracked analog; this phase invents no
mechanism.

Read alongside `23-CONTEXT.md` (the frozen decisions) and `23-RESEARCH.md` (the measurements).
Every path below is **git-tracked source**; no `build/` or `refs/` mirror is named.

---

## File Classification

### Created

| New File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `docs/presenting.md` | docs / frozen policy page | prose (oracle read by an id) | `docs/inspection.md` | exact |
| `tools/present/CMakeLists.txt` | build config | configure-time | `tools/inspect/CMakeLists.txt` | exact |
| `tools/present/present.c` | controller (CLI + host policy) | request-response, file-I/O | `tools/inspect/inspect.c` | exact |
| `tools/present/present_run.c` | service (drive the machine, capture) | batch / streaming capture | `runner/exec.c` + `tools/inspect/inspect_trace.c` | role-match |
| `tools/present/present.h` | header (internal seam) | — | `runner/frame_export.h`, `tools/pcm/ivs_refpcm.h` | role-match |
| `data/rights/presented-owner-art.json` | data / policy row | — | `data/rights/inspection-output.json` | exact |
| `tools/check/controls/c-build-unlisted-present-source/` | control dir (CHECK/EXPECT/overlay) | gate control | `tools/check/controls/c-build-unlisted-flatwrap-source/` | exact |
| `tools/check/controls/rights-presented-owner-art/` | control dir | gate control | `tools/check/controls/rights-naming/` | exact |
| `tools/check/controls/_good/tree/tools/present/good.c` | toy fixture (control tree) | — | `tools/check/controls/_good/tree/tools/inspect/good.c` | exact |

### Modified

| Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `CMakeLists.txt` | build config | — | its own `tools/inspect` line, `CMakeLists.txt:47-49` | exact |
| `tests/CMakeLists.txt` | suite registration | — | its own `runner-process` registration, `:758-763` | exact |
| `tests/runner-process-tap.sh` | test driver | process-level | its own `inspect.neg.*` cases, `:3293-3356` | exact |
| `data/expected/tests/runner-process.ids` | inventory | — | own tail (`inspect.*` lines) | exact |
| `tools/check/steps/pkg-install.sh` | gate step | in-step selftest | its own `inspect-absent` case, `:683-692` | exact |
| `data/expected/pkg-selftests.ids` | inventory | — | own last line (`inspect-absent`) | exact |
| `tools/check/steps/release-assets.sh` | gate step | synthetic-archive case | its own `inspect-unlisted-member`, `:202-217` | exact |
| `data/expected/release-assets-selftests.ids` | inventory | — | own last line (`inspect-unlisted-member`) | exact |
| `tools/check/steps/c-build.sh` | gate step | sources-list compare | own `tools/inspect` loop item, `:54-58` | exact |
| `data/expected/controls/runner-hygiene.ids` | inventory | — | own last line (`c-build-unlisted-flatwrap-source`) | exact |
| `data/expected/controls/rights.ids` | inventory | — | own last line (`rights-naming-ledger-pages`) | exact |
| `data/expected/rights.ids` | inventory | — | own sorted list (`inspection-output` position) | exact |
| `data/rights/*.json` (none edited) / `docs/RIGHTS.md` | data + docs | — | own `## How this is checked` | exact |
| `tools/check/rights-lib.cmake` | gate lib | naming scan | own `set(pages …)` + comment block, `:409-424` | exact |
| `tools/check/files.cmake` | gate lib | header prose | own `:21-23` sentence | exact |
| `tools/check/integrity.cmake` | gate lib | SPDX/ASCII scope | own alternation, `:84` | exact |
| `tools/check/controls/_good/tree/CMakeLists.txt` | toy build config | — | own eight `file(WRITE …)` lines | exact |
| `data/expected/important-gates.ids` | registry | — | own `source-verdict-disposition-vocab` row shape | exact |
| `data/expected/important-gates-count.ids` | registry count | — | own `gates 160` / `lines 435` | exact |
| `.planning/REQUIREMENTS.md` (toy pair too) | requirement record | — | the `source-verdict-disposition-vocab` flip | exact |
| `docs/handoffs.md`, `docs/owner-images.md` | docs | — | own falsified sentences (`:173-174`, `:86`) | exact |
| `tools/pcm/ivs_refpcm.h`, `tools/pcm/CMakeLists.txt` | docs-comment | — | own `WHERE IT LIVES` paragraph (`h:13-15`, `txt:3-4`) | exact |
| `runner/frame_export.h` | docs-comment | — | own `:2-8` sentence | exact |

---

## Pattern Assignments

### `docs/presenting.md` (docs page, frozen oracle)

**Analog:** `docs/inspection.md` (441 lines) — the previous page-before-code phase's oracle.

**Ordering discipline** (`docs/inspection.md:10-14`) — copy the *claim*, not the words:

```markdown
This page is the oracle of plan 18-01. It is committed before any path under `tools/inspect/` exists, and
the ordering is the whole of its evidentiary value: the command surface, the record fields, the report keys,
the refusal tokens, the liveness guards and the disassembly corpus are frozen here first, so a later plan
implements them rather than inventing them while implementing.
```

Phase 23's version names `plan 23-01`, `tools/present/`, and the five frozen contents of ROADMAP
criterion 1.

**Section order** (`docs/inspection.md` headings, measured):
`# … / ## What it is built on / ## Command surface / ## Refusal tokens / ## Liveness guards /
## Rights / ## What this instrument is not / ## Amendments`.
The two ids that read this page depend on exactly two heading pairs:
`sed -n '/^## Refusal tokens/,/^## Liveness guards/p'` (`tests/runner-process-tap.sh:3609-3610`), so
`## Refusal tokens` must come **before** `## Liveness guards` and the token block must hold nothing
else of the shape `` `present-…` ``.

**Token block shape** (`docs/inspection.md:193-218`) — three entries for this phase:

```markdown
## Refusal tokens

Three tokens, each as the first text on its own line, with the condition that raises it and the boundary
that must still be accepted.

`present-output-tree`
An output whose physical parent lies inside the work tree and not under `refs/` is refused, whatever the
spelling of the path - literal, with `..`, or through a symlink. An output outside the tree, and any path
under `refs/`, is accepted.

`present-output-exists`
A path that exists is refused, a dangling symlink included, and the refused invocation leaves the existing
path byte-identical. A path that does not exist is created exclusively.

`present-output-extension`
[the third, with its positive boundary: a name ending `.ppm` or `.wav` is accepted]
```

**Rights paragraph** (`docs/inspection.md:235-244`) — same shape, but this phase's row is
`presented-owner-art` and the two extensions `ppm`/`wav` are **already** in
`tools/check/binary-ext.txt` and `.gitignore`, so the paragraph says so and adds nothing.

**Amendments section** (`docs/inspection.md:255-263`) — append-only, because the freeze check is a
byte-prefix comparison.

**The tripwire that will bite** (`tools/check/steps/text.sh:44-47`): the claim-word regex is
`supports|compatible|passes|accurate|verified|runs|plays|playable|looks|sounds`, word-bounded,
case-insensitive, on every line, waived only by `[claim:CL-NNNN]` or `[nc]` **on the same line**.
`docs/inspection.md` avoids all ten words (0 hits, 0 `[nc]`); the page must too, or carry `[nc]`.
`the operator preview palette, not STIC colour data` is safe; `a person looks at the picture` is a
finding. Also: the page must **cite** `docs/presentation.md` clauses 2 and 5 rather than restate
them (research §9) — and must not spell `presented-art` / `presented-frame`, which are refused
spellings once the row lands (`tools/check/rights-lib.cmake:450` scopes `docs/` pages by name).

---

### `tools/present/CMakeLists.txt` (build config)

**Analog:** `tools/inspect/CMakeLists.txt` (34 lines) — copy verbatim, four edits.

**The pattern** (source `tools/inspect/CMakeLists.txt:22-40`):

```cmake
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

**The four edits for `ivs_present`:**

1. `IVS_INSPECT_SOURCES` → `IVS_PRESENT_SOURCES present.c present_run.c` **plus**
   `"${PROJECT_SOURCE_DIR}/runner/frame_export.c"`.
2. Link line → `PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san` — **no** `ivs_runner_lib`, **no**
   `ivs_core_internal` (the whole point of the phase; research §4).
3. Compile definition → `"IVS_PRESENT_TREE_ROOT=\"${PROJECT_SOURCE_DIR}\""`.
4. The writer loops over the **relative** sources only, so `tools/present/present.c` and
   `tools/present/present_run.c` are listed but `runner/frame_export.c` is not (it is already in
   `ivs-runner-sources.txt`; a duplicate would make `c-build` see the same tracked path twice, which
   `comm` tolerates but the intent does not). The header comment must state why.

`OUTPUT_NAME ivs-present`, no `install(TARGETS …)` anywhere — the absence is checked by
`pkg-install` (see below).

**Register it** in `CMakeLists.txt` after `add_subdirectory(tools/inspect)` (`CMakeLists.txt:47-49`):

```cmake
# Inspection instrument (Phase 18, plan 18-02, TOOL-02, TOOL-09): build-only executable ivs-inspect, no
# install rule, so it is never shipped and the installed prefix keeps its eleven paths.
add_subdirectory(tools/inspect)
```

---

### `tools/present/present.c` (controller; CLI + host policy)

**Analog:** `tools/inspect/inspect.c` (1343 lines). Read the four ranges below; do not read the rest.

**a. Header comment + naming discipline** (`tools/inspect/inspect.c:1-78`). The specific sentences
to mirror:

- `:1-6` — the frozen page wins over the file: *"Where this file's prose and that page disagree, the
  page wins."*
- `:29-33` — the output policy paragraph: physical parent vs the configure-time root, the `refs/`
  exception, `lstat`, exclusive create, *"The core never sees a path"*.
- `:49-53` — exit statuses and the token-literal rule: each token is a **standalone double-quoted
  literal** because the coverage id extracts them with
  `grep -h -o -E '"inspect-[a-z-]+"'`; Phase 23's id uses `'"present-[a-z-]+"'`.
- `:55-62` — naming discipline: the directory is inside the rights naming scope, so the row's refused
  spellings never appear here. This phase's row tokens are `presented-art` and `presented-frame`;
  the tool says *"a presented picture or sound"* and *"the operator preview palette"*.
- The palette label is **mandatory** here too (CONTEXT: *"it carries that label in the page and in
  the tool's own header comment"*). Copy the sentence from `runner/frame_export.h:3-8`:
  *"The palette is the operator preview palette, not STIC colour data"*.

**b. Exit codes and token table** (`tools/inspect/inspect.c:96-124`) — copy the shape:

```c
/* Exit statuses of the frozen page. */
#define IX_EXIT_OK 0
#define IX_EXIT_REFUSED 1
#define IX_EXIT_ERROR 2
...
static const char ix_tok_output_tree[] = "inspect-output-tree";
static const char ix_tok_output_exists[] = "inspect-output-exists";
...
/* The outcome of the output policy, in the frozen order: the tree, then existence, then the exclusive
 * create. IX_OPEN_REFUSED_TREE and IX_OPEN_REFUSED_EXISTS carry the caller's token; IX_OPEN_ERROR is a
 * file error with no token. */
#define IX_OPEN_OK 0
#define IX_OPEN_REFUSED_TREE 1
#define IX_OPEN_REFUSED_EXISTS 2
#define IX_OPEN_ERROR 3
```

Phase 23 adds a fifth status to that enum family: `PR_OPEN_REFUSED_EXTENSION`, and a third token
literal `present-output-extension`. The refusal *order* is the CONTEXT's, not `inspect.c`'s:
CI → arguments → containment → extension → existence → bounds.

**c. Usage + refusal printers** (`tools/inspect/inspect.c:162-197`) — copy exactly:

```c
static int ix_usage(void)
{
  size_t i;
  (void)fprintf(stderr, "ivs-inspect: usage error\n");
  for (i = 0u; i < sizeof ix_help_lines / sizeof ix_help_lines[0]; i++) {
    (void)fputs(ix_help_lines[i], stderr);
  }
  return IX_EXIT_ERROR;
}

/* One stderr line, prefixed and carrying the token; nothing on stdout. */
static int ix_refuse(const char *token, const char *detail)
{
  (void)fprintf(stderr, "ivs-inspect: %s: %s\n", token, detail);
  return IX_EXIT_REFUSED;
}
```

**d. Containment + existence + exclusive create** (`tools/inspect/inspect.c:296-372`) — copy
**verbatim in behaviour**, renaming `ix_` → `pr_`, `IX_PATH_MAX` → `PR_PATH_MAX`,
`IVS_INSPECT_TREE_ROOT` → `IVS_PRESENT_TREE_ROOT`:

```c
static int ix_inside_tree(const char *out, char *detail, size_t cap)
{
  char root[IX_PATH_MAX];
  char dir[IX_PATH_MAX];
  char phys[IX_PATH_MAX];
  char *slash;
  size_t rootlen;

  if (realpath(IVS_INSPECT_TREE_ROOT, root) == NULL) {
    (void)snprintf(detail, cap, "cannot resolve the work-tree root %s", IVS_INSPECT_TREE_ROOT);
    return -1;
  }
  if (strlen(out) >= sizeof dir) { /* detail: the output path is too long */ return -1; }
  (void)memcpy(dir, out, strlen(out) + 1u);
  slash = strrchr(dir, '/');
  if (slash == NULL) { (void)memcpy(dir, ".", 2u); }
  else if (slash == dir) { dir[1] = '\0'; }
  else { *slash = '\0'; }
  if (realpath(dir, phys) == NULL) {
    (void)snprintf(detail, cap, "cannot resolve the output directory %s", dir);
    return -1;
  }
  rootlen = strlen(root);
  if (strcmp(phys, root) != 0 && !(strncmp(phys, root, rootlen) == 0 && phys[rootlen] == '/')) {
    return 0;                                   /* outside the tree: accepted */
  }
  if (strcmp(phys + rootlen, "/refs") == 0 || strncmp(phys + rootlen, "/refs/", 6u) == 0) {
    return 0;                                   /* the ignored refs/ exception */
  }
  return 1;                                     /* inside and not under refs/ */
}
```

```c
  /* lstat, not stat: a dangling symlink is a path that exists, and the page refuses it. */
  if (lstat(out, &sb) == 0) {
    (void)snprintf(detail, cap, "the output %s already exists", out);
    return IX_OPEN_REFUSED_EXISTS;
  }
  *f = fopen(out, "wbx");
  if (*f != NULL) { *created = 1; return IX_OPEN_OK; }
  if (errno == EEXIST) { /* the same REFUSED_EXISTS, from the race */ }
```

Note the three properties this buys and that a hand-rolled `strncmp` would not: a literal, a `..`
spelling and a symlink to an in-tree directory all get **one** answer, and an **unresolvable parent
is a refusal**, never a blind write (CONTEXT's `present-output-tree` wording).

**e. CI refusal, `disc-sweep`-shaped.** The shell precedent is
`tools/disc-sweep.sh:46`:

```sh
die() { printf 'disc-sweep: %s\n' "$1" >&2; exit 2; }
[ -z "${CI:-}" ] && [ -z "${GITHUB_ACTIONS:-}" ] || die 'refusing to run in CI (CI or GITHUB_ACTIONS is set): owner images are never used there'
```

In C this is the **first** statement of `main`, before any `getenv` of anything else:

```c
  if (getenv("CI") != NULL || getenv("GITHUB_ACTIONS") != NULL) {
    (void)fprintf(stderr, "ivs-present: refusing to run in CI (CI or GITHUB_ACTIONS is set): "
                          "owner images are never used there\n");
    return PR_EXIT_ERROR;
  }
```

(exit 2, one line, no token — the same class as `ix_usage`.)

**f. Removal by (dev, ino) identity.** The runner's rule, `runner/hostio.h:61-66`: keep the
`struct stat` from the create and `unlink` only when `lstat` still reports the same
`st_dev`/`st_ino`. Copy the *rule*; `hostio.c` is not linkable and `hostio.h` is an internal header
the limb may not include.

**g. `--help` and the surface id.** `docs/inspection.md:47-50`'s counterpart: `--help` names the
six options (`--exec --grom --cart --frames --frame-out --audio-out`), prints no token, exits 0; a
positional argument is a usage error (exit 2, no token). The `present.surface` id compares the
`present-[a-z-]+` literals in `tools/present/*.c` against the page's token block **in both
directions**, exactly as `inspect.surface` does (`tests/runner-process-tap.sh:3609-3620`).

---

### `tools/present/present_run.c` (service; drive + capture)

**Analog:** `runner/exec.c` — but only three narrow ranges, because `exec.c` is a runner-internal TU
behind `ivs_runner_lib`. **Do not link it.** The file is a pattern source, not a dependency.

**a. Buffer sizing** (`runner/exec.c:950-990`, `ex_plan_buffers`):

```c
  uint64_t slots = x->slice_ticks / info->nominal_frame_ticks + 1u;
  per[0] = info->video_bytes_per_frame;
  per[1] = info->audio_bytes_per_frame;
  for (size_t i = 0u; i < 3u; i++) {
    uint64_t n = i == 0u ? slots + (uint64_t)info->video_slack_frames : slots;
    need[i] = per[i] * n;
    ...
  }
```

For `present` there is **no slice**: the CONTEXT's run-loop decision is one frame per call
(`target = now + nominal_frame_ticks`), where the published rule
(`core/include/ivs/ivs_run.h:177-183`) collapses to `slots = 1`, so:

```c
  size_t vid_cap = (size_t)info.video_bytes_per_frame * (1u + (size_t)info.video_slack_frames);
  size_t aud_cap = (size_t)info.audio_bytes_per_frame;                 /* (1 + 0) slots at 1 frame per call */
```

Both derived **from `ivs_info`**, never a literal 159×96 — research Pitfall 1 and the
`ivs_run.h:166-201` capacity rule. `video_slack_frames` is 1 on this profile, so `vid_cap` is two
slots.

**b. The last delivered frame** (`runner/exec.c:1239-1258`) — copy the idiom:

```c
      if (x->vid_buf != NULL) {
        /* Whole slots, never more than the capacity: the chain re-hash reads what the core delivered (D-16). */
        size_t vgot = rep.video_bytes_written > x->vid_cap ? x->vid_cap : (size_t)rep.video_bytes_written;
        ...
        if (x->host->write_frame_ppm != NULL && x->vid_slot_bytes != 0u && x->vid_slot_bytes <= IVS_RUNNER_VIDEO_SLOT_MAX &&
            vgot >= x->vid_slot_bytes) {
          /* The last whole slot of this slice is the last frame delivered so far. */
          memcpy(x->last_slot, x->vid_buf + (vgot / x->vid_slot_bytes - 1u) * x->vid_slot_bytes, x->vid_slot_bytes);
          x->have_last_slot = 1;
        }
```

`present_run.c` keeps the **most recent** whole slot in a `PR_SLOT_MAX` buffer instead of routing it
to a callback (`ivs_info.video_slot_bytes` + `video_header_bytes` come from `ivs_info`). The
32-byte header is `IVS_FRAME_HEADER_BYTES` (`core/include/ivs/ivs_machine.h:113-131`); the plane
starts at `slot + IVS_FRAME_HEADER_BYTES`. The header's be32 `index` is the cross-check that the
slot is a frame, never a re-derivation of it.

**c. The converters** (`runner/exec.c:1376-1400`, `ex_frame_ppm`) and
(`runner/exec.c:1109-1110`, `ivs_refpcm_init`):

```c
  bound = ivs_frameppm_bound(x->vid_width, x->vid_height);
  if (bound == 0u || bound > sizeof x->ppm ||
      ivs_frameppm_convert(x->last_slot + IVS_FRAME_HEADER_BYTES, x->vid_width, x->vid_height, x->ppm, sizeof x->ppm, &written) !=
          IVS_FRAMEPPM_OK) {
    /* frame-ppm-convert harness failure */
  }
```

```c
    if (ivs_refpcm_init(&x->rp, info->crystal_hz_num, info->crystal_hz_den, info->audio_sample_ticks, x->wav_rate) !=
        IVS_REFPCM_OK) { ... }
```

`present_run.c` calls `ivs_refpcm_init(…, info.crystal_hz_num, info.crystal_hz_den,
info.audio_sample_ticks, IVS_REFPCM_RATE_48000)` once after `ivs_machine_info`, then
`ivs_refpcm_feed` per delivered audio block into a PCM buffer sized by
`ivs_refpcm_out_bound(state, nsamples)`, then `ivs_refpcm_wav_header(hdr, 48000, total_frames)` once
at the end.

**d. The load/reset/info sequence.** The roles are
`IVS_KIND_EXEC` / `IVS_KIND_GROM` / `IVS_KIND_CARTRIDGE` (`core/include/ivs/ivs_machine.h:43-45`),
and the role→kind table `exec.c:106` is the one to read, not to copy:
`{IVS_KIND_EXEC, IVS_KIND_GROM, IVS_KIND_CARTRIDGE}`. Storage first
(`ivs_machine_storage_requirements` `:329`, `ivs_machine_create` `:340`), then
`ivs_machine_load(m, kind, bytes, len, NULL, &lr)` (`:394`), then
`ivs_machine_reset(m, IVS_RESET_POWER_ON)`, then `ivs_machine_info(m, &info)`, then the loop. A load
refusal is exit 2 with the load report's `reason` in the detail — never a token.

**e. Halt is a stop, not a refusal** (research Pitfall 3). Do **not** set
`IVS_RUN_F_STOP_ON_HALT` (`core/include/ivs/ivs_run.h:139`); a halted CPU still steps, machine time
still advances and frame events still complete. A zero-filled EXEC halts on its first instruction,
which is exactly criterion 2's fixture.

**f. Bounds, never truncation (D-21).** Two constants checked **before the first write**:
`PR_FRAMES_MAX` and `PR_BYTES_MAX` per output. A passing cap is a **harness failure** (exit 2 with a
detail, no token), and the partial file is removed by `(st_dev, st_ino)` identity — the shape
`ex_frame_ppm` uses for `frame-ppm-out-max-bytes` (`runner/exec.c:1389-1392`).

**g. Write both files once, at the end.** No `write_at`, no seek, no read-back hash — research
anti-pattern 2. The limb knows its total frame count up front.

---

### `tools/present/present.h` (header)

**Analog:** `runner/frame_export.h:1-33` (the pure-module header) and `tools/pcm/ivs_refpcm.h:1-113`
(the stateful-module header).

**The pattern** (`runner/frame_export.h:9-32`):

```c
#ifndef IVS_RUNNER_FRAME_EXPORT_H
#define IVS_RUNNER_FRAME_EXPORT_H

#include <stddef.h>
#include <stdint.h>

#define IVS_FRAMEPPM_OK 0
...
#endif
```

Phase 23's header holds only the cross-TU seam CONTEXT decided on: a `pr_run_request` struct (the
three image paths, the frame count, the two output paths), a `pr_run_result` (bytes written per
output, total PCM frames, a detail buffer) and the two entry points, plus the reason enum. It carries
the same **palette label** sentence the page and `present.c` carry, and it is **not** an installed
header — `pkg-install`'s `prefix-files=11` and the `pkg-header-diff` rule are what keep it in the
build tree.

**Departure from the `tools/inspect` precedent, and why:** `tools/inspect/CMakeLists.txt:17-20`
says it deliberately has *no* header ("a header would be a fourth file the two-source split
refuses"). Phase 23 has four files by CONTEXT (`present.c`, `present_run.c`, `present.h`, writer),
so the header is the decision and not an accident — the plan should record that the departure is
recorded rather than silent.

---

### `data/rights/presented-owner-art.json` (data row)

**Analog:** `data/rights/inspection-output.json` — the same class of artifact, one phase earlier.

**Verbatim shape** (`data/rights/inspection-output.json`):

```json
{
  "id": "inspection-output",
  "item": "an inspection trace or disassembly dump",
  "disposition": "owner-local-only",
  "source": null,
  "taken": "nothing",
  "tokens": ["trace-file", "disassembly-dump", "inspection-dump"],
  "note": "Owner-local only: ... Nothing is taken by this phase: ..."
}
```

Phase 23's row, per CONTEXT: `"id": "presented-owner-art"`, `"item": "a presented picture or sound
of an owner run"`, `"disposition": "owner-local-only"`, `"source": null`, `"taken": "nothing"`,
`"tokens": ["presented-art", "presented-frame"]`. The `note` must say what the item is, where it may
be written, that it is never committed as a golden/fixture/CI artifact/claim artifact, and that
nothing is taken.

**Three things move in the same commit or none of them do (W12):**

1. the row file;
2. `data/expected/rights.ids` — one sorted line `presented-owner-art` (between `libretro-abi`… no:
   alphabetical, so after `mattel-patent-graphics-de3248224` and before `rendered-frame`);
3. `docs/RIGHTS.md` — a row whose `item` phrase is **verbatim** the `item` above
   (`rights-doc-row` compares the phrase, not the id).

**Two stale sentences the same commit corrects** (research §2, §7):
`docs/RIGHTS.md:91` says *"seven pinned operator pages"* and lists seven; `tools/check/files.cmake:21-23`
says *"one of the six pinned operator pages"*. The code has **ten**; this phase makes **eleven**.
Correct both to eleven, in this commit.

**Verified zero at HEAD** (research Specifics, and re-verifiable):
`presented-art` and `presented-frame` read 0 hits over the current 205-file scope. `preview` reads 5
(`docs/handoffs.md`, `runner/frame_export.c`, `runner/frame_export.h`, `runner/ivs_runner.h`,
`runner/main.c`) — which is why no token contains `preview`.

---

### `tools/check/rights-lib.cmake` (the naming limb's page list)

**Analog:** its own `set(pages …)` block, `tools/check/rights-lib.cmake:409-423`.

```cmake
  set(pages "README.md" "docs/running.md" "docs/owner-images.md" "docs/packaging.md"
            "docs/diagnostics.md" "docs/RIGHTS.md" "docs/handoffs.md"
            "docs/stic/source-ledger.md" "docs/stic/source-forms.md"
            "docs/stic/second-reader-protocol.md")
```

Add `"docs/presenting.md"` (eleven), with a comment in the block's own established voice: which plan
widened it, the measured hit count before the widening (0 for every refused and owner-local token),
and that the widening is shown live by a control. **This file is itself inside the scanned scope** —
so the comment must not spell `presented-art` or `presented-frame` (the block's own comment at
`:412-413` says exactly this: *"This comment does not spell the token, because this file is itself
inside the scanned scope."*).

The code-prefix regex at `:449` needs **no edit**: `^(core/src/|runner/|tools/|host/)` already
covers `tools/present/`, with `^tools/check/controls/` excluded — which is what lets a control plant
the spelling.

**The scope number the plan prints** is recomputed, not quoted: 4 prefixes (195 tracked files after
the controls exclusion) + 11 pages = **206**, not the scoping's 193/194 (research §1).

---

### `tools/check/integrity.cmake` (SPDX/ASCII scope)

**Analog:** its own alternation, `tools/check/integrity.cmake:83-85`:

```cmake
     OR p MATCHES "^runner/.*[.](c|h|sh|cmake)$" OR p MATCHES "^tools/(pack|cart|pcm|asm|bench|flatwrap|inspect)/.*[.](c|h)$")
```

Add `present` to that alternation. Without it, `tools/present/*.c` is outside the SPDX and non-ASCII
rules (research Pitfall 9). This is a **scope widening, not a new check** — the same edit plan 18-02
made for `inspect`, and the mechanisms stay proved by the committed controls
(`data/expected/controls/runner-hygiene.ids`: `integrity-missing-spdx-tools-c`,
`integrity-non-ascii-runner`, …).

Every new source needs `/* SPDX-License-Identifier: MIT */` on line 1 and ASCII only.

---

### `tools/check/steps/c-build.sh` (the sources-list step)

**Analog:** its own module loop, `tools/check/steps/c-build.sh:48-52`:

```sh
for mod in '^core/.*[.]c$ ivs-core-sources.txt' '^runner/.*[.]c$ ivs-runner-sources.txt' \
  '^tools/pack/.*[.]c$ ivs-pack-sources.txt' '^tools/pcm/.*[.]c$ ivs-pcm-sources.txt' \
  '^tools/asm/.*[.]c$ ivs-asm-sources.txt' '^tools/bench/.*[.]c$ ivs-bench-sources.txt' \
  '^tools/flatwrap/.*[.]c$ ivs-flatwrap-sources.txt' '^tools/inspect/.*[.]c$ ivs-inspect-sources.txt'; do
```

Append `'^tools/present/.*[.]c$ ivs-present-sources.txt'`. Also extend the header comment
(`c-build.sh:5-16`) with the new list name and the new control name, and note that the control tree
writes a **ninth** list.

**Feed it from CMake:** `tools/present/CMakeLists.txt`'s writer (Pattern above) produces
`build/dev/ivs-present-sources.txt`; nothing else reads it.

---

### `tools/check/controls/c-build-unlisted-present-source/` (control dir)

**Analog:** `tools/check/controls/c-build-unlisted-flatwrap-source/` — three files, 12 lines total.

```
c-build-unlisted-present-source/
├── CHECK          →  c-build
├── EXPECT         →  FAIL c-build-unlisted-source: tools/present/extra.c
└── overlay/tools/present/extra.c
```

Verbatim analog (`CHECK`/`EXPECT` of `c-build-unlisted-flatwrap-source`):

```
c-build
FAIL c-build-unlisted-source: tools/flatwrap/extra.c
```

**And the toy tree must carry the ninth list**, or the control cannot fire
(`tools/check/controls/_good/tree/CMakeLists.txt:10-17`):

```cmake
file(WRITE "${CMAKE_BINARY_DIR}/ivs-inspect-sources.txt" "tools/inspect/good.c\n")
```

add

```cmake
file(WRITE "${CMAKE_BINARY_DIR}/ivs-present-sources.txt" "tools/present/good.c\n")
```

plus the toy source `tools/check/controls/_good/tree/tools/present/good.c` (a one-line C file with
the SPDX line, mirroring `_good/tree/tools/inspect/good.c`), and update that file's header comment
("the eight lists" → "the nine lists").

**Register the control** as the last line of `data/expected/controls/runner-hygiene.ids`, with a
comment in that file's voice (`# Plan 23-xx (TOOL-10): tools/present joins …`).

---

### `tools/check/controls/rights-presented-owner-art/` (control dir)

**Analog:** `tools/check/controls/rights-naming/` — `CHECK`, `EXPECT`, `FORBID`, `overlay/`.

The analog's shape:

```
CHECK   →  files
EXPECT  →  FAIL rights-token: toy-image runner/planted_open.c
           FAIL rights-pinned-stale: grom-image tools/nowhere.sh
FORBID  →  rights-token: toy-image core/src/common/planted_pinned.h
           rights-pinned-malformed
           rights-pinned-inventory-missing
```

Phase 23's version plants **this phase's own row and scope**:

- `overlay/data/rights/presented-owner-art.json` — a toy copy carrying `presented-owner-art` /
  `presented-frame` (the toy tree's ledger is a different ledger;
  `_good/tree/data/rights/` holds `toy-*.json` and its `data/expected/rights.ids` is its own
  membership baseline);
- `overlay/data/expected/rights.ids` — the toy baseline plus the new id;
- `overlay/docs/RIGHTS.md` — the row, so `rights-doc-row` stays satisfiable;
- `overlay/tools/present/planted.c` — the refused spelling, inside the code prefix;
- `EXPECT` — `FAIL rights-token: presented-art tools/present/planted.c`;
- `FORBID` — the same token under `core/src/`, plus `rights-pinned-stale`, `rights-doc-row`,
  `rights-id-missing`, `rights-id-extra` (research's declared `FORBID` set).

The `FORBID` direction is load-bearing in the analog's own words: a rule that ignored the pin, or a
rule that silently dropped a bad line, would print the forbidden finding and fail for the wrong
reason instead of passing.

Register as the last line of `data/expected/controls/rights.ids`.

---

### `tests/runner-process-tap.sh` — the six ids

**Analog:** `runner-process.inspect.neg.inspect-output-tree`
(`tests/runner-process-tap.sh:3293-3330`). This is the closest possible match: three spellings of an
in-tree path refused, then the `refs/` positive that must succeed, with a probe-path reset between
limbs.

**The shape to copy** (condensed from `:3293-3330`):

```sh
# runner-process.inspect.neg.inspect-output-tree: the three spellings of the frozen page - the literal path, a
# path through `..`, and a path through a symlink to a directory inside the tree - each refused with exit 1, an
# empty stdout, exactly one stderr line and no file left; then the positive beside it, the same write under the
# ignored refs/, which must be accepted. The probe path is removed at the start of every limb, because a leftover
# file would turn the next limb into an exists refusal and the case would pass for the wrong reason.
: > "$tmp/why"
ok=1
if [ -z "$inspect" ]; then
  ok=0; why inspect-missing 'the ninth argument (ivs_inspect) is missing: the output policy cannot be run'
else
  mkdir -p "$root/build" "$root/refs" "$tmp/ix/linkdir" || exit 1
  ln -sfn "$root/build" "$tmp/ix/linkdir/inside" || exit 1
  _i=0
  for _p in "$root/build/inspect-probe.ivst" "$root/tools/../build/inspect-probe.ivst" \
            "$tmp/ix/linkdir/inside/inspect-probe.ivst"; do
    _i=$((_i + 1))
    rm -f "$root/build/inspect-probe.ivst" "$root/tools/../build/inspect-probe.ivst"
    run_one "$tmp" "ix-tree-$_i" "$inspect" trace "$scen/diag-boot-pass.ivss" --content-dir "$content" --out "$_p"
    [ "$rc" -eq 1 ] || { ok=0; why output-tree "spelling $_i ($_p) exited $rc, expected 1"; }
    [ ! -s "$tmp/runs/ix-tree-$_i.out" ] || { ok=0; why output-tree "spelling $_i ($_p) printed on stdout"; }
    grep -q -F -e 'ivs-inspect: inspect-output-tree: ' "$tmp/runs/ix-tree-$_i.err" \
      || { ok=0; why output-tree "spelling $_i ($_p) did not refuse with the tree token: $(sed -n '1p' "$tmp/runs/ix-tree-$_i.err")"; }
    [ "$(grep -c . "$tmp/runs/ix-tree-$_i.err")" -eq 1 ] \
      || { ok=0; why output-tree "spelling $_i ($_p) printed more than one stderr line"; }
    [ ! -e "$root/build/inspect-probe.ivst" ] || { ok=0; why output-tree "spelling $_i ($_p) left a file behind"; }
  done
  # ... then the positive: rm -f "$root/refs/inspect-probe.ivst"; run_one ... --out "$root/refs/..."; [ "$rc" -eq 0 ]
fi
result runner-process.inspect.neg.inspect-output-tree
```

**Phase 23 replaces the `trace` invocation with the tool's own six-option surface**, on the
zero-filled fixtures the suite already makes (`tests/runner-process-tap.sh:2103-2104`):

```sh
# or_img <path> <bytes>: a project-made zero-filled file.
or_img() { dd if=/dev/zero of="$1" bs="$2" count=1 2> /dev/null || exit 1; }
...
or_img "$sr/data/own/e.bin" 8192
or_img "$sr/data/own/g.bin" 2048
```

so each present id runs:

```sh
run_one "$tmp" present-tree-1 "$present" --exec "$tmp/pr/e.bin" --grom "$tmp/pr/g.bin" \
  --frames 2 --frame-out "$root/build/present-probe.ppm" --audio-out "$root/refs/present-probe.wav"
```

`8192` bytes is exactly `IVS_RUNNER_CAP_EXEC` / the EXEC size and `2048` exactly the GROM size
(`core/include/ivs/ivs_machine.h:220-221`), so a zero-filled `dd` file loads. **Two** files are
needed per invocation because the tool always writes both outputs; the positive `refs/` limb is the
one that must exit 0 and leave both files non-empty.

**The six ids** (research A1; the frozen cost table priced four):

| id | limb |
|---|---|
| `runner-process.present.neg.present-output-tree` | three spellings refused (literal, `..`, symlink) **+** the `refs/` positive writing both files, asserting only the PPM `P6` header / exact `ivs_frameppm_bound` size and the WAV `RIFF`/rate/`44 + 2n` length |
| `runner-process.present.neg.present-output-exists` | an existing file outside the tree refused and left **byte-identical** (`cmp` against a `cp`-made `.before`), then a fresh path that *is* created |
| `runner-process.present.neg.present-output-extension` | `.txt`, `.PPM` (case), `` (none) each refused; `.ppm`/`.wav` accepted |
| `runner-process.present.surface` | `--help` names the six options and prints no token; a positional argument exits 2 with a usage line; the token sets compare **both** directions |
| `runner-process.present.link-closure` | `nm` over `$present` has no `ivs_runner_*`; the same predicate **fires** on `$ivs_run`; it stays quiet on `$flatwrap`; the symbol set is non-empty and holds ≥1 `ivs_` name |
| `runner-process.present.d31-non-regression` | the posture pin re-read, the four behaviour ids' conditions restated, `frame-ppm-user-content` before `ex_create` in `runner/exec.c` |

**The `exists` limb's `cmp`** (`tests/runner-process-tap.sh:3347`):

```sh
  cmp -s "$tmp/ix/exists.ivst" "$tmp/ix/exists.before" \
    || { ok=0; why output-exists "the refused run changed the file it refused to overwrite"; }
```

**The surface limb's token extraction** (`tests/runner-process-tap.sh:3609-3620`) — copy with the
prefix changed to `present-` and the counts updated:

```sh
  # The extraction. `-h` is load-bearing: grep -o prints the file name before each match when its argument
  # list holds more than one file ... so without it every token would read `tools/present/present.c:…`.
  sed -n '/^## Refusal tokens/,/^## Liveness guards/p' "$root/docs/presenting.md" \
    | grep -o -E 'present-[a-z-]+' | sort -u > "$tmp/pr.doc.tokens"
  grep -h -o -E '"present-[a-z-]+"' "$root"/tools/present/*.c | tr -d '"' | sort -u > "$tmp/pr.src.tokens"
  comm -13 "$tmp/pr.doc.tokens" "$tmp/pr.src.tokens" > "$tmp/pr.undoc.tokens"   # prints but undocumented
  comm -23 "$tmp/pr.doc.tokens" "$tmp/pr.src.tokens" > "$tmp/pr.unprinted.tokens" # documented but unprintable
```

`tools/present/` holds **three** `.c`-family files but only **two** `.c` sources; the glob is
`tools/present/*.c`, which is what the analog uses.

**The link-closure predicate** — copy `tools/check/core-symbols.sh:100-105`'s `norm()` verbatim
because `nm -g` on a Darwin executable hides static-archive symbols (research Pitfall 8):

```sh
norm() {
  awk -v darwin="$darwin" '
    NF < 2 { next }
    $1 ~ /:$/ { next }
    { n = $1; sub(/@.*/, "", n); if (darwin && n ~ /^_/) n = substr(n, 2); if (n != "") print n }'
}
```

Read **all** symbols (`nm` without `-g`). `tools/check/host-symbols.sh` **cannot** be reused
verbatim: its export limb is pinned to the shim's nine names and its palette limb refuses
`palette|rgb|ppm|framepreview` (`tools/check/host-symbols.sh:139-142`), which would fire on
`ivs_frameppm_palette` on GNU ELF and not on Darwin — a platform-split verdict (research §4,
reported as a deviation with the measurement).

**The trap** must also cover the new probe paths, exactly as the analog's trap does
(`tests/runner-process-tap.sh:184`):

```sh
trap 'rm -rf "$tmp"; rm -f "$root/build/inspect-probe.ivst" "$root/refs/inspect-probe.ivst"' EXIT
```

add the two `.ppm` and two `.wav` probe paths. A rights-bearing `.ppm` left in `refs/` or `build/`
survives both `git ls-files` and `hygiene --tree`, because the extension is ignored — which is why
the trap is not optional.

**Argument plumbing** — three edits, all in the same commit:

- `tests/runner-process-tap.sh:132` — `[ "$#" -ge 4 ] && [ "$#" -le 9 ]` → `-le 10`;
- `:139-141` — a tenth `present_arg=${10:-}` and the `abs_file`/`-x` validation block, copied from
  the `inspect` block at `:152-156`;
- `tests/CMakeLists.txt:758-762` — a tenth `"$<TARGET_FILE:ivs_present>"`, with a comment sentence
  appended to `:756-757`'s paragraph and `ivs_present` added to the `add_test` dependency set if the
  registration lists targets explicitly.

**Inventory**: six new lines in `data/expected/tests/runner-process.ids`, sorted, appended after the
`inspect.*` block, in the same commit (`tests-inventory` compares both directions,
`tools/check/steps/tests-inventory.sh:8-22`).

---

### `tools/check/steps/pkg-install.sh` + `data/expected/pkg-selftests.ids`

**Analog:** the `inspect-absent` case, `tools/check/steps/pkg-install.sh:683-692`:

```sh
    inspect-absent)
      # The inspection tool (plan 18-02, TOOL-02, D-52) is a NON-member in the same sense: its own target, no install
      # rule, outside the eleven-path prefix. The eleven-path inventory is what makes its absence a check rather than a
      # statement - a future install(TARGETS ivs_inspect ...) fails here first, by name, before it can reach a release.
      cp -R "$pb" "$d/prefix" || { detail="copy"; return 1; }
      mkdir -p "$d/prefix/bin" && printf 'x\n' > "$d/prefix/bin/ivs-inspect"
      if check_inventory "$d/prefix" > "$d/out"; then detail="inventory passed"; return 1; fi
      grep -q -x -F -e '-- FAIL pkg-inventory-extra: bin/ivs-inspect' "$d/out" \
        || { detail="no pkg-inventory-extra: bin/ivs-inspect"; return 1; }
      ;;
```

Phase 23's `present-absent` is a **structural copy** with `ivs-present` in place of `ivs-inspect` and
a comment naming THIS phase's target. Add the case to the doc header block
(`pkg-install.sh:70-72`) in the same voice. `data/expected/pkg-install-files.ids` **does not move**:
still **11** — that is the whole point, and the case is what makes the absence a check.

One line in `data/expected/pkg-selftests.ids`, after `inspect-absent`, with a comment in that file's
voice.

---

### `tools/check/steps/release-assets.sh` + `data/expected/release-assets-selftests.ids`

**Analog:** `inspect-unlisted-member`, `tools/check/steps/release-assets.sh:202-217`:

```sh
    inspect-unlisted-member)
      # The build-only inspection tool is not a release member (plan 18-02, TOOL-02, D-52): an extensionless
      # bin/ivs-inspect the list does not name is refused by the existing extra-member limb, with no new rule,
      # control or step. The negative limb is what makes the reading falsifiable: the binary rule is
      # extension-only (`k >= 2` needs a dot in the base name), so it cannot see this member at all, and a run
      # that reported either of those two tokens passed for a reason other than the one this case names.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a bin/ivs-inspect \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a
      wantfail "$c" 'release-assets-extra-member: bin/ivs-inspect' || return 1
      if grep -q -e 'release-assets-binary-member' -e 'release-assets-missing-member' "$tmp/$c/lib.out"; then
        detail="the extension rule saw the extensionless member, or a listed path went missing"
        return 1
      fi
      ;;
```

Phase 23's `present-unlisted-member`: identical, `bin/ivs-present`. **The negative limb is not
decoration** — the binary rule needs a dot (`k >= 2`, `tools/check/release-assets.sh:205`), so a run
that reported either other token passed for a reason other than the one the case names. Add the doc
line to `tools/check/steps/release-assets.sh:22-27`'s case list and one inventory line to
`data/expected/release-assets-selftests.ids`.

---

### The five registry rows (`important-gates` + the toy pair + `REQUIREMENTS.md`)

**Analog:** the `important-gates-count` row and its comment block,
`data/expected/important-gates.ids` tail:

```
# The phase-22 security audit (SECURITY.md F-05, T-22-16's completeness half) appends one row under ONE
# new gate name for the registry's own count: `gates` and `lines` were printed and compared to nothing,
# so deleting a `VID-09` row left `gates=156 lines=429` at rc 0. ...
important-gates-count control important-gates-count-stale VID-09
```

**Row shape:** `<slug> <kind> <id> <requirement>`, where `<kind>` is one of the existing gate names
(`runner-process`, `pkg-install`, `release-assets`, `c-build`, `manifests` — research A2 says these
are reusable, so `gates` stays **160** and only `lines` moves 435 → 440).

**The step refuses both directions** (`tools/check/steps/important-gates.sh:66-70` (the rule), `:139` (the token)): a row naming a
**Pending** requirement, and a **Complete** requirement with no row. So in **one** commit: the five
rows, `data/expected/important-gates-count.ids`'s `lines` value, the toy registry pair, the toy
count, and the `TOOL-10` flip in `.planning/REQUIREMENTS.md`. The gate shapes for that commit:
plans 14-04 through 22-03 all used it.

**Recompute both tokens from the step's own pass line in that commit** — never quote
`gates=160 lines=435` from this document.

---

### The stale-sentence edits (one commit, W17/A5)

| File | Sentence today | What it becomes |
|---|---|---|
| `tools/pcm/ivs_refpcm.h:13-15` | *"linked only by the runner's operator-side `--audio-wav` and by suite runner"* | adds `tools/present`'s WAV limb |
| `tools/pcm/CMakeLists.txt:3-4` | same sentence | same |
| `runner/frame_export.h:2-8` | *"for an operator who wants to look at a frame (`ivs-run --frame-ppm`)"* | a second consumer; **the "never evidence" clause stays and stays true** |
| `docs/handoffs.md:173-174` | *"the route writes no file of what the images caused"* / *"The picture and the sound can only be judged through a frontend that presents them"* | the presented limb is the exception; the judgement is still never evidence |
| `docs/owner-images.md:86` | the same claim, one sentence | same |

`docs/handoffs.md` and `docs/owner-images.md` are both inside the naming-limb page set and inside
the `text` step's claim-word scan — so every appended sentence must avoid
`runs|plays|looks|sounds|passes|verified|accurate|compatible|supports|playable` or carry `[nc]`.

---

## Shared Patterns

### Authentication / authorisation
**Not applicable.** The limb has no network, no account, no session. Its threat model is
*"an accident that puts a rights-bearing derived file into a tracked path or a shipped artifact"*
(research §Security Domain). The refusal surface **is** the access control.

### Error handling and refusal reporting
**Source:** `tools/inspect/inspect.c:96-124, 192-197`.

```c
  /* Exit statuses of the frozen page. */
#define IX_EXIT_OK 0        /* the work is done */
#define IX_EXIT_REFUSED 1   /* a named refusal: one stderr line `<tool>: <token>: <detail>`, nothing on stdout, no file left */
#define IX_EXIT_ERROR 2     /* a usage or file error: one stderr line, no token */

/* One stderr line, prefixed and carrying the token; nothing on stdout. */
static int ix_refuse(const char *token, const char *detail)
{
  (void)fprintf(stderr, "ivs-inspect: %s: %s\n", token, detail);
  return IX_EXIT_REFUSED;
}
```

**Apply to:** `present.c` (all three tokens), `present_run.c` (harness failures are exit 2 with a
detail and no token — the D-21 rule: *"a passing cap is a harness failure"*).

### Input validation
**Source:** `tools/inspect/inspect.c:199-220` (`ix_hex4`, one small predicate per argument) plus the
`ix_usage()` shape at `:173-181`.

**Apply to:** the six options. Every argument validated **before any write**; a positional argument
is a usage error; the order is CI → arguments → containment → extension → existence → bounds. The
only *content* validator is `ivs_machine_load`, which validates before the first write
(`core/include/ivs/ivs_machine.h:376-394`).

### POSIX-in-a-tool
**Source:** `tools/inspect/inspect.c:63-79` — `#define _POSIX_C_SOURCE 200809L` and the include
block (`errno.h fcntl.h inttypes.h stdint.h stdio.h stdlib.h string.h sys/stat.h unistd.h`).

**Apply to:** both `tools/present/*.c`. `runner-scan` confines POSIX to `runner/hostio.c` and
**does not scan `tools/`** (`tools/check/steps/runner-scan.sh:7-9`), so the `_POSIX_C_SOURCE`
define is correct here and is not a `runner-scan-posix-define` finding.

### The "never evidence" clause
**Source:** `runner/frame_export.h:3-8` and `docs/presentation.md` clause 5.

> The palette is the operator preview palette, not STIC colour data … The exported file is never
> evidence: no golden, claim, digest, CI upload or test reads it, and a viewer's judgement is never a
> test.

**Apply to:** the page, `present.c`'s header comment, `present.h`, and every id — **no id may read a
pixel, a sample or a hash of either output.** The only permitted readings are the two the criteria
name: the PPM's `P6` header and exact `ivs_frameppm_bound` size, the WAV's `RIFF`/rate/`44 + 2n`
length, and non-emptiness.

---

## No Analog Found

None. Every file this phase creates or modifies has a committed, tracked precedent — which is the
phase's own thesis (research §Summary: *"every mechanism it needs already exists in the tree"*).

The three items that are genuinely **new relative to their analog** (and so must be reasoned about,
not copied) are recorded here rather than in a "no analog" table:

| Item | Why it is not a copy | Where the rule comes from |
|---|---|---|
| the `present-output-extension` token | no `inspect` subcommand is extension-constrained | CONTEXT + `tools/check/binary-ext.txt` (ppm/wav already listed) |
| the link-closure `nm` predicate | `host-symbols.sh` is shim-specific and platform-split (research §4, measured) | `tools/check/core-symbols.sh:100-105`'s `norm()`, read **without** `-g` |
| the two bounds (frames, bytes) | `ivs-run`'s bounds are option-driven (`--video-out-max-bytes`); this limb's are constants | D-21 (`a bound, never a truncation`) via `runner/exec.c:1389-1392` |

---

## Metadata

**Analog search scope:** `tools/`, `runner/`, `tests/`, `data/`, `docs/`, root `CMakeLists.txt` —
C17/CMake/POSIX shell only, no framework directories.

**Files scanned:** ~40 reads/greps across 24 directories; 8 analogs read in full or in
non-overlapping targeted ranges (`tools/inspect/CMakeLists.txt`, `tools/inspect/inspect.c`
`1-80`/`270-390`, `tools/disc-sweep.sh` `1-90`, `runner/frame_export.h`, `tools/pcm/ivs_refpcm.h`,
`tools/check/steps/c-build.sh`, `tools/check/steps/release-assets.sh` `1-60`/`150-235`,
`docs/inspection.md` `1-40`/`193-263`).

**Early stop:** 3–5 strong analogs reached at `tools/inspect/` (the build-only second binary),
`runner/exec.c` (the run loop and the slot idiom), `tools/inspect/inspect.c` (the containment pair)
and the `inspect-absent`/`inspect-unlisted-member` control pair. No further search performed.

**Tracked-source gate (#3645):** every analog path named above was verified with
`git ls-files -- <path>` and printed a non-empty result. No `.gsd/capabilities/<id>/` mirror path,
no `build/` path and no `refs/` path is named as an analog.

**Pattern extraction date:** 2026-11-28
