# Phase 32: The Content Envelope and the Fake Frontend — Research

**Researched:** 2026-12-01
**Start commit:** `dc0344c643f054b3371c3e6587b98237bc03a278` (`git rev-parse HEAD`, clean tree)
**Domain:** a C libretro-shaped adapter's content envelope, its refusal matrix, a dlopen fake frontend,
and one frontend-facing metadata file — no new dependency, no new format, no library to choose.
**Confidence:** HIGH on everything read out of this tree; MEDIUM on the two mechanisms that must be
measured before they are written (the read-error limb's portability, the `.info` key spellings).

## Summary

Phase 32 is a **measurement-and-mechanism** phase, not a design phase: `32-CONTEXT.md` froze every
decision, and the tree already carries the shape each deliverable copies. The work is (a) replacing the
adapter's `int + too_long + not_regular` reader with a typed outcome and a reason-printing `refuse:`
block, (b) one new translation unit that **includes** the adapter and interposes `fopen`/`fread`/
`fclose`/`stat` as function-like macros so the shipped module stays byte-identical, (c) extending the
existing dlopen probe with `--mode frame|av|input|state`, (d) one tracked `.info` plus a committed key
pin plus a checker, and (e) one Markdown page that joins the rights naming scan. Four exit tokens, two
judge ids, eight new test ids, and five counts that move — every one of them arithmetic over a named
file, none of them quoted.

**Primary recommendation:** plan three plans in two waves — **32-01 wave 1** (the envelope: typed
reader, matrix TU, probe modes, all four new `libretro.*` C-side ids and their judge), **32-02 wave 2**
(the metadata: `.info`, pin, checker, two cases, the `libretro-cases` view), **32-03 wave 2** (the page,
the rights widening 11 → 12, and the records). Wave 2's two plans are deliberately file-disjoint
(`tests/**` versus `docs/**` + `tools/check/rights-lib.cmake`), because every libretro case lives in the
one 4,993-line `tests/runner-process-tap.sh` and two parallel plans editing it is a merge conflict the
wave model cannot absorb.

## User Constraints (from CONTEXT.md)

### Locked Decisions

**The refusal matrix (A13, W25, C5)**
- The six counted classes are `FE-02`'s enumeration: absent, truncated, oversized, non-regular, read
  error, wrong signature. `open error` is **not** a seventh counted class; it is a named string the typed
  reader produces and is exercised as a second limb of the read-error case, so no named string is untested
  and `named=6/6` counts `FE-02`'s own list.
- The interposition is one new TU that includes the adapter, and the adapter gains zero lines.
  `tests/ivs_libretro_refusals.c` includes `<stdio.h>` and `<sys/stat.h>` first, defines counting
  wrappers, defines **function-like** macros `fopen`, `fread`, `fclose` and `stat`, then `#include`s
  `host/libretro/ivs_libretro.c`, then `#undef`s. `stat` is renamed only as a function-like macro so
  `struct stat` is untouched. The shipped `MODULE` compiles the identical bytes: no `#ifdef`, no hook, no
  test macro. — **Reversibility:** one-way.
- The matrix is a separate statically-linked binary; the dlopen probe keeps the artifact-level limbs.
  A dlopened DSO binds `fopen`/`stat` to libc/libSystem, so counting through `dlopen` would print
  `intercepted=0` for every case. — **Reversibility:** costly; lever **L2 is unavailable for
  correctness**.
- The adapter's reader becomes a typed outcome (`OK / ABSENT / NOT_REGULAR / OPEN / IO / TOO_LONG`)
  instead of the current `int + too_long + not_regular`. The `refuse:` block prints the core's own reason
  for the kind that failed, resolved from `data/expected/api-reasons.ids`; a reason the adapter cannot
  produce is never invented (it prints `IVS_REASON_<n>`). `the content path is not a regular file` is
  **kept verbatim** because the Phase 31 FIFO limb greps it. — **Reversibility:** costly.
- `IVS_REASON_IMAGE_LONG` (22) and `IVS_REASON_TOO_LARGE` (2) are unreachable through this adapter —
  the adapter's cart cap equals `IVS_IVSC_MAX_BYTES` and the exec cap is `8192 + 1`, so `lr_read_file`'s
  `too_long` fires before the core ever sees an over-length image. An expectation row naming an
  unreachable reason is a case that can never fire. — **Reversibility:** costly.

**The fake frontend and the case inventory**
- The fake frontend is the existing dlopen probe extended with `--mode frame|av|input|state`, default
  `frame`, so today's invocation and `--refuse-format` stay byte-identical. It keeps linking **no core**
  and including **only the declaration**. No second dlopen binary. — **Reversibility:** costly.
- The 31-bit input matrix is driven **through the module**: restore a neutral snapshot, press one row,
  run one frame, serialize, require the snapshot to differ; repeat for all 31 rows. The record says only
  "the bit reached `obs.input.words`" and never a guest semantic. — **Reversibility:** costly.
- `libretro-state` proves `roundtrip=1 determinism=1 cross-build=refused` with a **liveness clause**
  (`S1 != S2`) and a **flipped-byte refusal** at the params digest whose reason is resolved from
  `api-reasons.ids`. — **Reversibility:** costly.
- `libretro-cases=<n>/<n>` is a view of two existing refusals, never a third inventory. `<n>` is the
  count of `^runner-process\.libretro\.` ids in `data/expected/tests/runner-process.ids`; the numerator is
  how many of them produced an `ok` result **followed by at least one `# -- libretro` line**; the id that
  prints the token is excluded from its own denominator **by name**, one literal, stated in the case's
  comment. — **Reversibility:** costly.
- A stand-in that proves a rule is a `judge` id; a liveness clause that proves a comparison is not
  self-referential is a limb of its own case. So `runner-process.judge.libretro-refusal-matrix` and
  `runner-process.judge.libretro-info` are judge ids; the smaller liveness clauses stay inside their
  cases. Each judge id declares its **complete** finding-token set, and a stand-in rejected for a third
  reason is `judge-wrong-reason`. — **Reversibility:** costly.
- Criterion 5 ("the harness is independent of the adapter's author") is discharged by expectations that
  predate the harness: `data/expected/ivsn-literals.ids`, `api-reasons.ids`, `input-bits.ids`, the
  runner's own `video.geometry` for the same profile, and the `data/golden/*` digests. The honest
  residual is stated in the record: agreement between two project artifacts is
  `deterministic-repeatability`, **not** an independent oracle. — **Reversibility:** costly.

**The `.info` and its parse**
- `host/libretro/ivs_retro_libretro.info`, stem equal to the module's `OUTPUT_NAME`, **tracked, never
  installed, no release asset** (I16). — **Reversibility:** one-way.
- `display_version` is checked against the built artifact's own answer, not a hand-typed cell. The probe
  gains one `-- libretro-system-info name=<n> version=<v>` line (a limb of the existing
  `libretro.frame` id, so no new spawn and no new id), and the checker compares the `.info` cell to it.
  The pin's cell is the metavariable `@version`, substituted from the header the build reads. The built
  version is **0.5.0**, not the milestone label. — **Reversibility:** costly.
- **Seventeen keys**, each with a closed value vocabulary, in `data/expected/libretro-info.ids`; no key
  name appears in the checker (it reads keys from the pin only). Two deltas from the scoping table are
  **appended notes, never edits**: `supported_extensions` is the file's field name while
  `valid_extensions` is the struct member, and `database` is **omitted**. — **Reversibility:** costly.
- `savestate = "true"` is a required key and `savestate` is an `owner-local-only` token scanned inside
  `host/`, so the file needs **one appended `data/expected/rights-pinned.ids` pair**. `savestate_features`
  does not fire: the boundary class contains `_`. — **Reversibility:** costly.
- `docs/libretro.md` joins the rights naming page set 11 → 12, and `rights-naming-ledger-pages` gains an
  overlay planting a refused spelling in the new page. The control id, the finding token and
  `controls=420` are unmoved. — **Reversibility:** costly.

**`docs/libretro.md`**
- Written complete in Phase 32, including the unmeasured list; Phase 33 appends at most one line under
  an `## Amendments` section. — **Reversibility:** costly.
- The page states no count literal. It names `data/claims.json` and the token the claims step prints.
- Twelve sections in `docs/presenting.md`'s order: intro, built on, controls table, device mapping,
  content story, refusals, the metadata file, snapshots are exact-build, what is unmeasured, claims, what
  this page is not, amendments. It names `H30-1` **by id only** and edits neither `docs/handoffs.md` nor
  `docs/RIGHTS.md`. — **Reversibility:** costly.
- What it may not state: a compatibility result, a picture or sound judgement, an owner image name or
  digest, a percentage, a game or cartridge name, a version the build did not produce, or any sentence
  about another frontend's behaviour.

**Cost and the lever (binding on the plan)**
- **No lever is taken.** The whole pre-committed set (L1 + L2 + L3 = 1.25 hosted) is 42 % of a breach
  that already exists and cannot close it. **L2 would make W25 unprovable** (the interposition would sit
  in the binary that `dlopen`s the module, where `intercepted` prints 0). **L1** costs the release preset's
  proof that the module links under `-O2`. **L3** makes a W26 failure indistinguishable from a C1 failure.
- The phase prices twice and prints both. The plan **measures the first three children** and stops
  pricing if the median exceeds `0.10` local cpu-s, printing the ratio beside the frozen term.
- The checkpoint prints `lever-required` plus the arithmetic and the one reprice decision the owner owes
  at the close. The ceiling is not re-priced mid-phase (D-58).

### Claude's Discretion
The plan may choose: the `--mode` names and the dispatch shape; the exact refusal strings beyond the two
a case greps (`the content path is not a regular file`, the grom.bin substitution line); the `.info`'s
ordering and comment style; the `libretro-info.ids` allowed-set separator; the snapshot-restore helper's
shape; the twelve sections' exact headings; and the number and grouping of cases — provided each token is
printed from counters a reader can see, each stand-in declares its **complete** finding-token set, and
**no case can pass on a comparison of nothing**.

### Deferred Ideas (OUT OF SCOPE)
- The LibFuturo bounded read, the second-frontend decision, the `SRC-` id and rights row, `H30-1`, the
  handoff precondition case, and the milestone close — Phase 33 (`A14`), droppable by C8.
- A real-RetroArch lane in the gate (R17); it is `H30-1`'s handoff row.
- A screenshot comparison (R17).
- A cartridge importer (`.rom`, `.bin` + `.cfg`) — D-16/D-47.
- `supports_no_game = "true"` — C9.
- A vendored `libretro.h`, a copied constant table, or a `docs/formats/` page for the `.info` — R17/R13.
- Run-ahead, rewind, netplay, overlays, remapping UI, shaders.
- Re-pricing the 5.6 ceiling — an owner act (D-58).

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FE-02 | the content envelope is the cartridge, with EXEC and GROM read from the frontend's system directory and nothing embedded; every absence (absent, truncated, oversized, non-regular, read error, wrong signature) is refused by name and each fault case prints the calls it actually interposed; a fake frontend drives the real adapter end to end (callbacks, geometry, the 31-bit input matrix, the savestate round-trip and its determinism, every refusal); `docs/libretro.md` documents the controls, the content story and what is unmeasured | §2 (matrix), §3 (modes), §4 (`.info`), §5 (page), §6 (wiring), §7 (decomposition) |

**Appended note on FE-02's own text (a defect to record, not to edit).** `FE-02` says "every absence
(absent, truncated, oversized, non-regular, read error, wrong signature)". Only **absent** and
**non-regular** are absences of a *path*; truncated, oversized and wrong-signature are the **core's**
refusals of a readable file, and read error is the reader's. The requirement's word "absence" is doing
double duty for "a load that must be refused". This phase reads it as **six refusal classes**, which is
what the exit token `named=6/6` counts and what `32-CONTEXT.md` froze; the plan's `<objective>` should
say so in one sentence rather than let a reader conclude three of the six are mis-classified.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Reading `exec.bin` / `grom.bin` from `GET_SYSTEM_DIRECTORY` | the adapter (`host/libretro/ivs_libretro.c`) | — | the frontend hands a directory name; only the module may open it (W21, R9) |
| Reading the cartridge from the content path | the adapter | — | `need_fullpath = true` is the contract that makes the path the module's to open |
| Refusing each class **by name** | the adapter (the string) + the case (the comparison) | — | the artifact must produce the string; the case must be able to see it vanish |
| Counting interposed stdio/stat calls | the **test TU** (`tests/ivs_libretro_refusals.c`), never the adapter | — | a hook in the artifact changes the shipped bytes and its digest surface (W24/W25) |
| Naming the core's refusal reason | the **core** (`ivs_load_report.reason`) | the adapter prints the number; the case resolves it | a reason the adapter invents is a reason nothing pinned |
| Geometry, fps, sample rate | the adapter (`retro_get_system_av_info`) | the **runner** as the independent reader | the runner's `video.geometry` for the same profile predates the adapter |
| The 31-bit input drive | the adapter (the sampler) | the probe presses through the module's own state callback | a claim about `obs.input.words` is an IVSN row, never a guest semantic |
| Snapshot round-trip, determinism, cross-build refusal | the adapter (`retro_serialize*`) | `data/expected/ivsn-literals.ids` as the size/header oracle | the literals were hand-derived before any serializer existed |
| The `.info`'s key set and values | the **pin** (`data/expected/libretro-info.ids`) | the checker (`tools/check/libretro-info.sh`) | the file is data; the pin is the claim surface (W26) |
| The page's controls / content story | `docs/libretro.md` | the rights naming scan + the claim tripwire | a page outside the scan is the F-08/F-04 shape |

## 1. The files this shape touches, and the existing analog for each

`[VERIFIED: ls / read of each path at dc0344c6]`

| New or edited file | Analog already in the tree | What the analog gives the plan |
|---|---|---|
| `tests/ivs_libretro_refusals.c` **(new)** | `tests/ivs_libretro_input.c` | the exact `#include "libretro/ivs_libretro.c"` recipe, the `-- libretro-*` pass-line + `-- FAIL <token>: …` shape, the "the module's own bytes, nothing restated" comment discipline |
| `tests/CMakeLists.txt` **(edit)** | the `ivs_libretro_input` target, lines 806-811 | the include-dirs set (`host`, `host/libretro`, `${PROJECT_BINARY_DIR}/host`, `runner`, `core/include`), the `IVS_RETRO_BUILD_VERSION` compile definition, the `$<TARGET_OBJECTS:ivs_host_frame_export>` link |
| `data/expected/libretro-refusals.ids` **(new)** | `data/expected/libretro-input.ids` | one data row per case, a header that states the grammar and every token, a count printed from the file's own rows |
| `data/expected/libretro-state.ids` **(new)** | `data/expected/ivsn-literals.ids` | hand-derived `<key> <value>` literals with the derivation written in the header |
| `host/libretro/ivs_libretro.c` **(edit)** | its own `lr_read_file` / `lr_stat_kind` / `refuse:` block | the stat-before-open guard, the one-byte-over cap, the `committed` bitmask rollback |
| `tests/ivs_libretro_probe.c` **(edit)** | itself (`on_environment`, `on_log`, `print_levels`) | the six callbacks, the `LOG:` echo, the `-- libretro-*` line discipline, `--refuse-format` |
| `tools/check/libretro-info.sh` **(new)** | `tools/check/libretro-input.sh` and `tools/check/libretro-shape.sh` | stat-before-open, `awk` inside the script (lever 1), the `-- FAIL <token>: <text>` vocabulary, the pass line |
| `data/expected/libretro-info.ids` **(new)** | `data/expected/libretro-abi-shape.ids` (a value pin) + `libretro-input.ids` (a closed vocabulary) | the two-direction comparison and the "a key outside the pin is refused" rule |
| `host/libretro/ivs_retro_libretro.info` **(new)** | no in-tree analog | the version cell's source is `CMakeLists.txt`'s `project()` chain (W10) |
| `tests/runner-process-tap.sh` **(edit)** | its own libretro block, lines 2956-3700 | `run_one`, `result`, `why`, `self_control_run`, the `# -- <token>` line written immediately after `result` |
| `data/expected/tests/runner-process.ids` **(edit)** | lines 332-403 | one block per id with its token, its limbs and its stand-in named in the comment |
| `data/expected/important-gates.ids` + `-count.ids` + 11 toy registries + 10 toy count files **(edit)** | plan 31-03's own commit | the recompute command in the count file's header, the toy-mirror rule |
| `data/expected/rights-pinned.ids` **(edit)** | its four existing pairs | the `<token> <path>` grammar and the stale-pin rule |
| `docs/libretro.md` **(new)** | `docs/presenting.md` (section order) and `docs/handoffs.md`'s opening (names the token, not the number) | the two negative sections that make a page safe |
| `tools/check/rights-lib.cmake` **(edit)** | its own "Eleven pages since plan 23-02" paragraph and `set(pages …)` | the widening paragraph that must not spell a refused token, and the `rights-naming-ledger-pages` overlay that proves the new scope live |
| `tools/check/controls/rights-naming-ledger-pages/{overlay/docs/libretro.md,EXPECT}` **(new/edit)** | the four existing overlay pages and their four EXPECT lines | one planted spelling per page, one EXPECT line per page, `controls=420` unmoved |

**A finding the plan must not discover late.** Two of the six existing `libretro.*` ids print **no**
`# -- libretro` token: `result runner-process.libretro.refusals` and
`result runner-process.libretro.input-bindings` are each followed by a blank line, not a token
`[VERIFIED: tests/runner-process-tap.sh:3478-3479 and :3564-3565]`. `libretro-cases`'s numerator requires
an `ok` result **followed by** at least one `# -- libretro` line, so as the tree stands the view would
read `3/5` (or `3/11` after the new ids). 32-01 must therefore give both ids a token — `refusals` gets
the phase's own `# -- libretro-refusals named=6/6 intercepted=<n>`, and `input-bindings` gets
`# -- libretro-input-bindings rows=<n> probes=<n> ok=<n>` — before `libretro-cases` can be `n/n`. This
is the "one failure the inventory cannot see" the view exists for, found one phase early.

## 2. The refusal matrix: the concrete design

### 2.1 The six counted classes, their limbs, and their expectations

`data/expected/libretro-refusals.ids` — **four columns**, one row per **limb**:

```
<class> <limb> <expected-calls> <expected-text>
```

- `class` — one of exactly six names: `absent`, `truncated`, `oversized`, `non-regular`, `read-error`,
  `wrong-signature`. `named=6/6` is the count of **distinct classes** for which at least one limb was
  judged named, printed beside the pin's own distinct-class count (`6`) so the denominator is the file's.
- `limb` — `absent`, `short`, `over`, `dir`, `io`, `open`, `magic`; `read-error` carries **two** limbs
  (`io`, `open`), which is the CONTEXT's frozen reading of "`open error` is a second limb of the
  read-error case".
- `expected-calls` — the number of interposed calls **on the planted path**, never a total (§2.3).
- `expected-text` — the substring the module's own log line must carry, or `-` where the class is named
  by the core's reason instead.

Predicted content (the plan re-derives the counts from the adapter's own control flow at its start
commit; these are the values the flow yields today):

| class | limb | planted condition | reader outcome | expected-calls | expected-text |
|---|---|---|---|---|---|
| absent | absent | no file at the content path | `ABSENT` | 1 (`stat`) | `the content path could not be read` (or the plan's new absent string) |
| non-regular | dir | a **directory** at the content path | `NOT_REGULAR` | 1 (`stat`) | `the content path is not a regular file` **(verbatim)** |
| read-error | open | a regular file, `fopen` interposed to return NULL | `OPEN` | 2 (`stat`, `fopen`) | the plan's open string |
| read-error | io | a regular file, the stream's read fails (`ferror` set) | `IO` | 4 (`stat`, `fopen`, `fread`, `fclose`) | the plan's io string |
| truncated | short | a 0-byte or short `ivsc` | `OK`, then the **core** refuses | 4 | `the core refused one of the three images` + `IVS_REASON_1` |
| oversized | over | `131257` bytes at the content path | `TOO_LONG` | 4 | `the content is larger than the container maximum` |
| wrong-signature | magic | a regular file whose first 8 bytes are not the IVSC magic | `OK`, then the **core** refuses | 4 | `the core refused one of the three images` + `IVS_REASON_3` |

`[VERIFIED: host/libretro/ivs_libretro.c — lr_read_file's four call sites and the refuse: block]` the
counts follow from the control flow: `ABSENT`/`NOT_REGULAR` return before `fopen`; `OPEN` returns after
`fopen` with no `fread`; `IO` closes the stream before returning; `OK` is one of each. `[VERIFIED:
core/include/ivs/ivs_machine.h:238-242,259-260]` `IVS_REASON_TRUNCATED` is 1, `IVS_REASON_TOO_LARGE` is
2, `IVS_REASON_MAGIC` is 3, `IVS_REASON_IMAGE_SHORT` is 21, `IVS_REASON_IMAGE_LONG` is 22. `[VERIFIED:
data/expected/api-reasons.ids]` 82 data rows, so the case can resolve a number to a name without
inventing one.

**Why `IVS_REASON_TOO_LARGE` (2) and `IVS_REASON_IMAGE_LONG` (22) are unreachable** — recomputed from
the source rather than quoted: the cartridge call is `lr_read_file(game->path, cart,
IVS_LIBRETRO_CART_MAX_BYTES=131256, …)` and the exec call is `lr_read_file(exec_path, exec,
IVS_LIBRETRO_EXEC_BYTES=8192, …)`, and `lr_read_file` reads `cap + 1` bytes and sets `too_long` when
`n > cap`. So a file one byte over either cap is refused by the **adapter**, before any
`ivs_machine_load` sees it. An expectation row naming 2 or 22 would be a case that can never fire —
CONTEXT's frozen reasoning, confirmed at the source.

### 2.2 The interposing TU

`tests/ivs_libretro_refusals.c`, in this order (the order is load-bearing, not style):

```c
/* 1. the real headers FIRST, so the function-like macros below never rewrite a declaration */
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

/* 2. the counters, the planted path, and the two failure modes */
static unsigned calls_planted;   /* wrapper calls whose path IS the planted path */
static unsigned calls_total;     /* every wrapper call, printed for the reader */
static const char *planted;      /* this case's content path */
static int fail_open;            /* 1: fopen returns NULL          (the OPEN limb) */
static int fail_read;            /* 1: fopen returns an unreadable stream (the IO limb) */

/* 3. the wrappers, defined BEFORE the macros so their own names are never rewritten */
static FILE *wrap_fopen(const char *p, const char *m) { … }
static size_t wrap_fread(void *b, size_t s, size_t n, FILE *f) { … }
static int wrap_fclose(FILE *f) { … }
static int wrap_stat(const char *p, struct stat *sb) { … }

/* 4. FUNCTION-LIKE macros only: `struct stat sb;` must survive untouched */
#define fopen(p, m)     wrap_fopen((p), (m))
#define fread(b, s, n, f) wrap_fread((b), (s), (n), (f))
#define fclose(f)       wrap_fclose((f))
#define stat(p, sb)     wrap_stat((p), (sb))

/* 5. the module's own bytes, unmodified, with no #ifdef and no hook */
#include "libretro/ivs_libretro.c"

/* 6. undef, so the rest of this file calls the real functions */
#undef fopen
#undef fread
#undef fclose
#undef stat
```

`[VERIFIED: tests/ivs_libretro_input.c:34-37]` the include-the-adapter recipe; `[VERIFIED:
host/libretro/ivs_libretro.c:35,38]` the adapter includes `<stdio.h>` and `<sys/stat.h>` itself, which is
exactly why step 1 must come first — the second include is a no-op under the guard, so the macros never
reach a declaration.

**The one mechanism that must be measured before it is written: the `IO` limb.** `lr_read_file` decides
"read error" by `ferror(f) != 0`, and a wrapper for `fread` cannot set a stream's error indicator from
outside. The only portable route is to hand the adapter a **real `FILE *` whose read genuinely fails**.
Three candidates, in the order this research recommends them:

1. `wrap_fopen` returns `fmemopen(buf, n, "w")` for the `io` limb — a write-only memory stream, so the
   real `fread` fails and the real `ferror` reports it. POSIX-2008, no filesystem, no permissions, no
   root-user caveat. **`[ASSUMED]`** — the exact `ferror` behaviour of a write-only `fmemopen` stream is
   a libc detail this research did not run.
2. A fifth function-like macro over `ferror`. This **deviates from CONTEXT's frozen four-macro list** and
   needs an appended note, but it is deterministic on both gate platforms.
3. If neither holds: the `io` limb is dropped and the read-error class is discharged by the `open` limb
   alone, **recorded as a deviation** — `FE-02`'s "read error" is then narrower than its words, which is
   a sentence the owner must be able to read.

**Wave-0 obligation:** 32-01's first task measures candidate 1 on this host **and** in the Ubuntu
container (`tools/gate-linux.sh`, W16) and prints the result before the case is written. A mode-000 file
is **not** an acceptable substitute: the container gate may run as root, where permissions are ignored.

### 2.3 Counting per path, not per run

The count must be **calls on the planted path**, not the run's total. Reason, recomputed from the
adapter: for `truncated`, `oversized` and `wrong-signature` the content read **succeeds**, so the adapter
then reads `exec.bin` and stats `grom.bin` — a whole-run total would be 9 for those three and 1 or 4 for
the others, and every expectation would move the day the firmware read changes. Per-path counting makes
each expectation a statement about **the path the case planted the fault at**, which is exactly what
W25's liveness clause is about ("a case that intercepted nothing fails instead of passing on a real
read"). `calls_total` is still printed beside it, so a reader sees both.

### 2.4 The binary's own liveness clause, and the `--misplant` stand-in

The matrix binary refuses **itself** when a case's per-path count is 0 — a case that planted a fault at a
path the adapter does not open has proved nothing:

```
-- FAIL libretro-refusals-nothing: case=<class>/<limb> intercepted=0
```

`--misplant` moves one case's planted path to a sibling the adapter never names, which is W25's stand-in
verbatim: the run must report `intercepted=0` and be **refused**, not passed.

### 2.5 The per-case line and the phase token

Each case prints one line to stdout, and the case's `LOG:` echo carries the module's own text:

```
-- libretro-refusals case=<class>/<limb> named=<0|1> intercepted=<n> total=<m> reason=<IVS_REASON_n|->
```

The **harness** compares `intercepted` to the pin's `expected-calls` and the `LOG:` text to
`expected-text`, and resolves `reason=<n>` against `data/expected/api-reasons.ids`. Two programs read the
count (the binary counts, the shell compares) — that is the liveness clause, and it is the
`libretro-log-levels.ids` pattern exactly `[VERIFIED: tests/runner-process-tap.sh:3383-3388 and :3458-3468]`.

One spawn, six classes, seven limbs. The `libretro.refusal-matrix` case prints the phase's token from its
own counters:

```
# -- libretro-refusals named=6/6 intercepted=<sum of the per-limb counts>
```

`named` is the count of distinct class names whose every limb was judged; the denominator `6` is the
pin's distinct-class count, recomputed by the case (`awk` over column 1, `sort -u`, `grep -c .`), so a
pin that lost a class fails instead of shrinking quietly.

### 2.6 The adapter edits (exactly two, both in `retro_load_game` and its helpers)

1. **The typed reader.** Replace

   ```c
   static int lr_read_file(const char *path, uint8_t *buf, size_t cap, size_t *len, int *too_long, int *not_regular)
   ```

   with a `typedef enum { LR_OK, LR_ABSENT, LR_NOT_REGULAR, LR_OPEN, LR_IO, LR_TOO_LONG } lr_read;` and
   `static lr_read lr_read_file(const char *path, uint8_t *buf, size_t cap, size_t *len);`. The four
   call sites (`game->path`, `exec_path`, `grom_path`) become a `switch` on the outcome. The
   `grom.bin` branch keeps its three-way meaning: `LR_OK` uses the bytes, `LR_NOT_REGULAR` refuses by
   name, and **`LR_ABSENT` alone** substitutes the in-memory zero GROM and logs it — an `LR_OPEN` or
   `LR_IO` at `grom.bin` must be a refusal, not a substitution, or a substitution nobody can see becomes
   a default.
2. **The reason-printing `refuse:` block.** `ivs_load_report rep` already carries `reason`
   `[VERIFIED: core/include/ivs/ivs_machine.h:318-325]`. The block prints

   ```
   retro_load_game refused: the core refused one of the three images (IVS_REASON_<n>)
   ```

   with `<n>` the number the core reported, **never a name the adapter invents**. The case resolves the
   number to a name through `data/expected/api-reasons.ids`. `IVS_REASON_NONE` (0) prints `IVS_REASON_0`
   and is itself a finding.

**Strings that must not change:** `the content path is not a regular file` (grepped by the Phase 31 FIFO
limb at `tests/runner-process-tap.sh:3443`) and the `grom.bin absent` substitution line (grepped by the
`named_grom` limb of the probe). Both are one-way in practice: a rename is a coordinated edit of the
reader, the case, the probe and the doc.

### 2.7 The judge stand-in limbs (`runner-process.judge.libretro-refusal-matrix`)

Each limb runs a **scratch** fixture and declares its **complete** finding-token set, so a rejection for a
third reason is `judge-wrong-reason` (WR-02) `[VERIFIED: tests/runner-process-tap.sh:3117-3150 — the
self_control_run contract]`:

| limb | fixture | declared set (exactly) |
|---|---|---|
| `libretro-refusals-nothing` | the binary with `--misplant` | `libretro-refusals-nothing` |
| `libretro-refusals-count` | a scratch copy of the pin with one `expected-calls` moved by one | `libretro-refusals-count` |
| `libretro-refusals-text` | a scratch copy of the pin with one `expected-text` replaced | `libretro-refusals-text` |

The three are different mechanisms, which is why they are three limbs: the first proves the **count** can
be zero and zero is refused, the second proves the **comparison** is live, the third proves the **name** is
compared and not merely printed. A single limb would let one token hide another.

## 3. The fake frontend's modes

`tests/ivs_libretro_probe.c` gains `--mode <m>` in argv[4..], default `frame`. `argc` stays 4 or 5 today
and becomes 4..6; `--refuse-format` keeps its meaning in every mode. The probe keeps **linking no core**
and **including only `libretro/ivs_libretro.h`** `[VERIFIED: tests/ivs_libretro_probe.c:32-40 — six libc headers plus `libretro/ivs_libretro.h`, and no
core header]`.

| mode | what it asserts | printed line | independent reader |
|---|---|---|---|
| `frame` (default) | today's six limbs, unchanged, **plus** one new line from `retro_get_system_info` | `-- libretro-system-info name=<n> version=<v>` | the `.info` checker compares `display_version` to `<v>`; `<n>` must equal the pin's `corename`/`display_name` decision |
| `av` | `retro_get_system_av_info` after a load | `-- libretro-av base=<w>x<h> max=<w>x<h> aspect=<a> fps=<f> rate=<r>` | the runner's own `video.geometry` for the same profile, read out of `IVS_TEST_OUT_DIR/runner/demo-lamp-tone-pass.report` |
| `input` | 31 rows driven through the module | `-- libretro-input-drive rows=<n> moved=<n> bytes=<b>` | the mapping table (`data/expected/libretro-input.ids`) and `input-bits.ids`'s own row count |
| `state` | round-trip, determinism, cross-build refusal | `-- libretro-state roundtrip=1 determinism=1 cross-build=refused frames=<k> bytes=<n> reason=<IVS_REASON_n>` | `data/expected/ivsn-literals.ids` (`total-bytes`, `header-prefix-hex`) and `api-reasons.ids` |

### 3.1 `--mode av`

`video.geometry` is a real report key, printed as `<width>x<height>` `[VERIFIED:
runner/report.c:23,140]`, and the pass scenario's report is already left in
`IVS_TEST_OUT_DIR/runner/demo-lamp-tone-pass.report` by this suite `[VERIFIED:
tests/runner-process-tap.sh:260-263]`. The comparison is therefore between **the adapter's answer** and
**the runner's observation of the same profile**, two programs, no new pin.

`fps` and `rate` have **no second reader** in this tree. The case requires both to be finite and strictly
positive (a liveness clause: a `0.0` from an unloaded module cannot pass) and `docs/libretro.md`'s
`## What is unmeasured` names that fact. A pin in `libretro-state.ids` would be a second copy of a number,
not an oracle, and this phase's discipline is that a pin is never described as a check.

### 3.2 `--mode input` — the 31-bit drive

For each data row of `data/expected/libretro-input.ids` (31 rows, `[VERIFIED: the file's own
`awk '!/^#/ && NF'`]`):

1. `retro_unserialize` the **neutral** snapshot (taken once after load, before any frame);
2. press exactly that row — a `joypad:<port>:<BUTTON>` row makes the state callback answer 1 for that
   `(port, IVS_RETRO_DEVICE_JOYPAD, 0, id)` and 0 for everything else; an `analog:<port>:left:<sx>:<sy>`
   row makes it answer the two axis values whose ratio falls in that row's class (the probe derives them
   from the row's own `sx`/`sy`/class columns, exactly as `tests/ivs_libretro_input.c` derives its probe
   magnitudes — **the magnitudes are test inputs, never a pinned copy of the artifact**);
3. `retro_run()` once;
4. `retro_serialize` into a scratch buffer and compare to the neutral bytes;
5. count the row as **moved** when the bytes differ.

The assertion is only "the pressed bit reached `obs.input.words`", which is an IVSN state row, so a
pressed bit is observable in `retro_serialize` bytes. **No guest semantic is claimed**, which is the
CONTEXT's frozen boundary and the reason this is not a compatibility claim.

`rows` is the table's own data-row count and `moved` must equal it; the case compares `rows` to
`input-bits.ids`'s own count (31), so a table that shrank cannot agree with itself. The mapping file's
path is an **argument** to the probe (a target-path-style contract, never a sibling-directory guess,
T-31-10's rule), and the probe parses only the two token grammars the file's header states.

**`bytes`** is the serialized length, compared to `data/expected/ivsn-literals.ids`'s `total-bytes`
(4299) `[VERIFIED: the file's `total-bytes 4299` row]` — an oracle hand-derived on paper before any
serializer existed. That single comparison is what makes every byte comparison in this mode anchored
outside the adapter.

### 3.3 `--mode state`

```
load → run K → S1 → run K → S2      require S1 != S2        (liveness: a constant serializer cannot pass)
restore S1 → run K → S3             require S3 == S2        (determinism)
restore S1 → serialize S4           require S4 == S1        (round-trip)
flip one byte in the params-digest field → retro_unserialize must return 0, and the log must carry
                                     IVS_REASON_<n>; the case requires <n> to be a SNAP_* row of
                                     api-reasons.ids                    (cross-build refusal)
```

`K` and the params-digest offset are **committed data**, not typed literals:
`data/expected/libretro-state.ids` with `<key> <value>` rows (`frames`, `params-digest-offset`,
`expected-reason`). The offset's derivation belongs in that file's header, on paper, from
`docs/formats/ivsn-v1.md`: the header is 24 fixed bytes, then 32 schema-digest, then 64 profile-id, then
**32 parameter-digest at offset 120** `[CITED: data/expected/ivsn-literals.ids's header comment: "24 fixed
bytes + 32 schema digest + 64 profile id + 32 parameter digest + 3 x 40 slot records + 32 composite
digest + 7 x 44 section entries" = 612]`.

The probe **verifies the derivation instead of trusting it**, with the two literals that already exist:
it requires its snapshot's length to equal `total-bytes` and its first 24 bytes to equal
`header-prefix-hex` (`894956534E0D0A1A00010000000010CB0000000100000007`, which itself encodes
`total_bytes = 0x10CB = 4299`). If either fails, the offset is meaningless and the mode says so by name.
**`[ASSUMED]`** — that the params digest at offset 120 is the field `IVS_REASON_SNAP_PROFILE_PARAMS`
(74) reports on; the plan confirms it by requiring the observed reason to be **one of** the `SNAP_*` rows
the pin names, and records which one was observed.

**Why a new ids file and not an appended key in `ivsn-literals.ids`:** that file is a **frozen oracle**
(W9/I9: a correction is an appended note with its own commit). The `state` gate step reads only its
`schema-digest-sha256` line `[VERIFIED: tools/check/steps/state.sh:409]`, so an appended key would
probably survive — but "probably" is not a reason to touch a frozen oracle when a new small ids file
costs nothing and is not a new gate step, fault, golden or control (I15 unmoved).

## 4. The `.info`: path, keys, pin, checker, version, rights

### 4.1 Path and packaging

`host/libretro/ivs_retro_libretro.info`. The stem equals the module's `OUTPUT_NAME`
`[VERIFIED: host/CMakeLists.txt — set_target_properties(ivs_retro_libretro … OUTPUT_NAME
ivs_retro_libretro PREFIX "")]`, which is C7's "core/info stems agree". **Tracked, never installed, no
release asset** (I16): no install rule, no `pkg-install-files.ids` row (`prefix-files=11` unmoved), no
`release-assets` entry, `binaries-listed=0` unmoved.

### 4.2 The seventeen keys, with their derivation

The count is arithmetic, not a preference. The scoping table lists **17** data rows `[CITED:
.planning/research/v0.7.0-scoping-frontends.md §3.3]`: `need_fullpath`, `block_extract`,
`valid_extensions`, `savestate`, `savestate_features`, `libretro_saves`, `memory_descriptors`,
`core_options`, `disk_control`, `supports_no_game`, `is_experimental`, `manufacturer`, `systemname`,
`database`, `corename`, `display_name`, `authors`. Two frozen deltas: `valid_extensions` →
**`supported_extensions`** (the file's field name, not the struct member) and `database` **omitted**
(nothing in this tree names a content database, and W26 forbids a claim the tree cannot print). Add
**`display_version`**, which §3.5 requires and the table does not list. `17 − 1 + 1 = 17`.

| # | key | value | why the tree can print it |
|---|---|---|---|
| 1 | `display_name` | `ivs` | a project name only; AGENTS.md forbids the console brand in a product name |
| 2 | `authors` | `ivs` | the same rule |
| 3 | `corename` | `ivs` | the same rule; the **file stem** carries the module identity, not this field |
| 4 | `manufacturer` | the hardware vendor, factually | scoping §3.3: these describe the hardware, which every core names, and the brand word already appears factually in `data/sources.json` |
| 5 | `systemname` | the console name, factually | as above |
| 6 | `supported_extensions` | `ivsc` | IVSC v1 is the one content format (`docs/formats/ivsc-v1.md`) |
| 7 | `savestate` | `true` | `core/include/ivs/ivs_state.h`'s snapshot API is exported and used |
| 8 | `savestate_features` | `deterministic` | the core reads no wall clock; `--mode state` proves save→run→restore→run reproduces bytes. **Not** a portability word: a snapshot from another build is refused at the params digest |
| 9 | `libretro_saves` | `false` | no battery, no persistence |
| 10 | `memory_descriptors` | `false` | `retro_get_memory_data/size` return NULL/0 for all four ids |
| 11 | `core_options` | `false` | no options this milestone (an option would be a new claim surface) |
| 12 | `disk_control` | `false` | no disk |
| 13 | `supports_no_game` | `false` | C9: a zero-length cartridge is refused at `core/src/content/ivsc.c:84` |
| 14 | `is_experimental` | `true` | the compatibility story is narrow by construction |
| 15 | `block_extract` | `false` | nothing is extracted |
| 16 | `need_fullpath` | `true` | the module opens the cartridge path; the core takes bytes |
| 17 | `display_version` | the built version (`0.5.0` today) | `retro_get_system_info`'s `library_version` = `IVS_RETRO_BUILD_VERSION` = `PROJECT_VERSION` |

**`[ASSUMED]` — the exact spelling of each key.** Nothing in this tree commits the `.info` field names.
The rights row `libretro-core-info.json` names `SRC-libretro-api-docs`
(`https://docs.libretro.com/development/cores/developing-cores/`) as the page where "the field names of
this file are described" `[VERIFIED: data/rights/libretro-core-info.json, data/sources.json's
SRC-libretro-api-docs row]`, but **no spelling is committed anywhere** and this session read no network
page. The 17 spellings above are training knowledge. Consequences, stated honestly:

- a wrong spelling **cannot fail this gate** — the pin is the only place a spelling enters, and the
  `libretro-info-unknown` limb only refuses a key the *pin* does not carry;
- the artifact is a **non-member** (never installed, never a release asset), so a wrong spelling is a
  recorded, cheap-to-fix defect in this repository and not a shipped one;
- the fix is one line in the pin and one in the file, in one commit — so this is **cheap to reverse**
  even though it is **expensive to detect**;
- the plan must record the `[ASSUMED]` block in the pin's header **with the source row and its read
  date**, so a later reader can check 17 spellings in one place. `docs/libretro.md`'s
  `## What is unmeasured` names it too.

Also **not carried**: the scoping record's `[REC]` firmware declarations (`firmware0_file`/`_opt`, …)
`[CITED: §3.4]`. They are not in §3.3's table, and adding them would move the key count off 17. The
consequence is real and must be recorded: without a firmware declaration the frontend cannot tell the
user which file is missing before the core refuses. The plan records this as an **appended note** under
the 17-key decision (never an edit), naming the reversal: 7 more keys and a new key count.

### 4.3 The pin, the checker, and the version cross-check

`data/expected/libretro-info.ids` — three columns, one row per key:

```
<key> <expected-value> <allowed-vocabulary>
```

- `expected-value` is the exact cell the file must carry, **or the metavariable `@version`**;
- `allowed-vocabulary` is `-` for a free-text key, or a `|`-separated closed set (e.g.
  `true|false`, `deterministic`). The separator is the plan's choice (discretion).
- the pin's **data-row count is the pair count**: `keys=<n>/<n>` is rows matched / rows in the pin, and a
  vocabulary that lost a word fails rather than shrinking quietly (W26's liveness clause).

`tools/check/libretro-info.sh <info> <pin> <header> <built-version>` — one child per preset, `awk` inside
the script (lever 1, the `libretro-input.sh` shape `[VERIFIED: tools/check/libretro-input.sh:1-36]`):

- **stat before open** on the `.info` (W21) and refuse a non-regular one by name;
- **no key name appears in the script**: it reads keys from the pin only — the
  `libretro-import-denies.ids` rule that the judging source never transcribes the data it judges;
- **blank detection by the row's own separator runs**, never a whitespace split, so `key = ""` and
  `key =` are both `libretro-info-blank` and a blank middle cell is visible (W23);
- `@version` is substituted from the **header** the build reads
  (`core/include/ivs/ivs.h`'s `IVS_API_VERSION_*`, the same chain `CMakeLists.txt`'s `project()` reads
  `[VERIFIED: CMakeLists.txt:5-20]`), and the resulting value must equal **both** the file's cell and the
  fourth argument, which is the probe's own `-- libretro-system-info version=<v>`. **Three readers** — an
  awk over a header, the tracked file, and the built artifact — so a run cannot agree with itself;
- tokens: `libretro-info-missing`, `-blank`, `-unknown`, `-value`, `-version`, `-duplicate`,
  `-inventory-missing`, `-inventory-empty`;
- pass line: `-- libretro-info keys=<n>/<m> unknown=0`.

**The word rules live in the vocabulary, not in `text.sh`.** The claim tripwire scans only
`README.md`, `CHANGELOG.md` and `docs/**/*.md` `[VERIFIED: tools/check/steps/text.sh:25-31]` — the `.info`
is **not** scanned by it. So W26's "no compatibility word, no percentage, no owner image name or digest"
limb is discharged by the pin's closed vocabulary: a compatibility word is simply not in any allowed set,
and is `libretro-info-value` by name. This is a correction to a plausible misreading of the CONTEXT: the
tripwire protects `docs/libretro.md`, and the pin protects the `.info`.

### 4.4 The rights pin pair

`data/rights/save-state.json` is `owner-local-only` with tokens `save-state` and `savestate`
`[VERIFIED: python3 json load over data/rights/*.json]`, and the naming limb scans `host/`
`[VERIFIED: tools/check/rights-lib.cmake:459-460 — the code prefixes are core/src/, runner/, tools/, host/]`.
The match is character-bounded: `(^|[^A-Za-z0-9_-])token([^A-Za-z0-9_-]|$)`
`[VERIFIED: tools/check/rights-lib.cmake:483]`, so

- `savestate = "true"` **fires** (space before, space after) → needs a pin pair;
- `savestate_features = "deterministic"` **does not fire** (`_` is a member of the boundary class)
  → CONTEXT's claim, confirmed at the regex.

One appended pair in `data/expected/rights-pinned.ids`, with its own justification line in that file's
header style: `savestate host/libretro/ivs_retro_libretro.info`. `rights-pinned` moves **4 → 5** (the
stat is `rights-pinned=<matched>/<total>` `[VERIFIED: tools/check/files.cmake:31]`). A pair that stops
occurring is `rights-pinned-stale`, a **failure** — so deleting it later is a behaviour change with its
own diff.

**A trap the plan must avoid:** `docs/libretro.md` joins the same scan in §5. If the page transcribes the
key table it spells `savestate` and needs a **second** pair (`rights-pinned` 4 → 6, contradicting
CONTEXT's frozen 5). The frozen design therefore requires the page to **name
`data/expected/libretro-info.ids`** and not transcribe the keys — which is also the
recompute-never-quote discipline. State this as a hard constraint in the plan, not as a hope.

## 5. `docs/libretro.md` and the rights naming page widening

### 5.1 The twelve sections

In `docs/presenting.md`'s order `[VERIFIED: docs/presenting.md's `^## ` headings: What it is built on,
Command surface, Refusal tokens, Liveness guards, Rights, What this limb is not, Amendments]`, adapted to
a build-only, never-installed artifact:

1. (intro, untitled) — what this page is, that the artifact is build-only and never installed, and that
   the claim state is read from `data/claims.json` and the claims step's own token
2. `## What it is built on`
3. `## Controls` — the 31 bits, pointing at `data/expected/libretro-input.ids` and
   `data/expected/input-bits.ids` (names the files, states no count)
4. `## The device mapping` — one joypad port, the left analog pair, and that a frontend's own remapping
   decides which physical control reaches which id (`H30-1`, **by id only**)
5. `## The content story` — the cartridge is the content path; `exec.bin` and `grom.bin` come from the
   frontend's system directory; the absent-`grom.bin` zero substitution is logged by name; nothing is
   embedded
6. `## Refusals` — the six classes and the two verbatim strings; the reason numbers resolve through
   `data/expected/api-reasons.ids`
7. `## The metadata file` — the `.info`'s path, its stem agreement with the module, and that its keys are
   pinned in `data/expected/libretro-info.ids` (**no transcription**)
8. `## Snapshots are exact-build` — a snapshot from another build is refused at the params digest; the
   round-trip and determinism the harness proves, and what it does not
9. `## What is unmeasured` — no real frontend has loaded this module; no picture or sound judgement
   exists; the `.info` key spellings are an assumption against the cited source; the two timing values
   have no second reader
10. `## Claims` — one paragraph, naming `data/claims.json` and the token, stating that this phase mints
    nothing (W14′)
11. `## What this page is not` — not a compatibility claim, not a handoff packet, not evidence
12. `## Amendments` — empty (Phase 33 may append at most one line)

**Hard constraints on the text.** No count literal anywhere (recompute-never-quote). No occurrence of
either snapshot-rights token (the scan is now watching this page). No claim word without a claim tag or
`[nc]` on the same line — the tripwire's list is `supports|compatible|passes|accurate|verified|runs|plays|playable|looks|sounds`
`[VERIFIED: tools/check/steps/text.sh:46-51]`, and the word "runs" is on it, which makes "the module runs
a frame" a **finding** unless the line carries `[nc]`. That is the single most likely way this page takes
the gate red, and it is worth one sentence in the plan's task.

### 5.2 The widening 11 → 12, with its control overlay

`tools/check/rights-lib.cmake`'s `set(pages …)` gains `"docs/libretro.md"` and a **"Twelve pages since
Phase 32"** paragraph in the same style as the eleven before it `[VERIFIED: rights-lib.cmake:403-442]`.
The paragraph must **not spell either refused token** — the file is itself inside the scanned scope
(`tools/`, minus `tools/check/controls/`), which is why the eleven existing paragraphs describe the rule
without spelling it.

The control `rights-naming-ledger-pages` gains:

- `tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md` — a page carrying the same
  planted refused spelling the four existing overlays carry (`toy-image`, the toy tree's refused token);
- one new line in its `EXPECT`: `FAIL rights-token: toy-image docs/libretro.md`.

`controls=420` is unmoved (one control id, one more limb), the finding token is unmoved, and the
`_good` tree needs nothing: `rights_scan_naming` skips a page that does not exist
`[VERIFIED: rights-lib.cmake:471-473 — if(NOT EXISTS "${ROOT}/${p}") continue]`, which is exactly why the
**overlay file is the proof** that the new page is in scope. Without it the widening would be silent.

## 6. Build wiring, and every count that moves with its file and its arithmetic

All figures below are recomputed at `dc0344c6`; the plan recomputes each at **its own** start commit.

### 6.1 The wiring

| where | change |
|---|---|
| `tests/CMakeLists.txt` | one `add_executable(ivs_libretro_refusals ivs_libretro_refusals.c $<TARGET_OBJECTS:ivs_host_frame_export>)`, the `ivs_libretro_input` include-dirs set, the `IVS_RETRO_BUILD_VERSION` definition, and `ivs_core ivs_refpcm ivs_warnings ivs_san` |
| `tests/CMakeLists.txt` | the `runner-process` `add_test` gains a **fifteenth** argument `$<TARGET_FILE:ivs_libretro_refusals>` |
| `tests/runner-process-tap.sh` | `[ "$#" -ge 4 ] && [ "$#" -le 14 ]` → `-le 15`; the `usage` string; a `refusals_arg=${15:-}` block validated with the **execute-bit** rule (the ninth/tenth/twelfth/thirteenth-argument rule) |
| `host/CMakeLists.txt` | **no change at all** — the `.info` is not a build input and the reader edit is in the `.c`; this is worth stating so a later reader does not add a `configure_file` |
| `tools/gate.sh` | **no change** — no new step (I15) |

### 6.2 The counts

| token | at `dc0344c6` | after | file it is recomputed from | arithmetic |
|---|---|---|---|---|
| `tests-expected` | **5144** | **5160** | `data/expected/tests/*.ids` × 2 presets | `awk '!/^#/ && NF' data/expected/tests/*.ids \| wc -l` = **2572**; `2572 × 2 = 5144`; `+8 ids × 2 = +16` → `2580 × 2 = 5160` |
| `gates` | **171** | **173** | `data/expected/important-gates.ids` | two new gate **names** (`libretro-refusals`, `libretro-info`), one `mutant` row each → `171 + 2` |
| `lines` | **502** | **504** | the same file | `502 + 2` rows |
| `docs` | **68** | **69** | `git ls-files \| grep -E '^(README\.md\|CHANGELOG\.md\|docs/.*\.md)$'` | `68 + 1` (`docs/libretro.md`) |
| `doc-files` (glossary) | same scan | `+1` | `tools/check/steps/glossary.sh:46` | recomputed by that step, not asserted |
| `rights-pinned` | **4/4** | **5/5** | `data/expected/rights-pinned.ids` | `4 + 1` pair |
| `keys` (the `.info` token) | 0 (no file) | **17** | `data/expected/libretro-info.ids` | the pin's data rows |
| `tests` / `runner-process.ids` rows | **182** | **190** | `data/expected/tests/runner-process.ids` | `182 + 8` |

**Unmoved and printed** (I15/I16): `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
`controls=420`, `binaries-listed=0`, `handoffs=9`, `claims=29 provisional=28`,
`rights=22 rights-cleared=2`.

**The toy mirrors move in the same commit.** Eleven toy registries and ten toy count files, each
recomputed from **its own** tree with the command in `important-gates-count.ids`'s header, plus the toy
requirement records gaining `FE-02` as `Complete` (the plan 31-03 shape). The
`important-gates-count-stale` control carries no count file, so **both** sides of its EXPECT literal move
by two and their difference stays 1.

**The eight new ids**, exactly the CONTEXT's list:
`runner-process.libretro.refusal-matrix`, `runner-process.judge.libretro-refusal-matrix`,
`runner-process.libretro.av-info`, `runner-process.libretro.input-drive`,
`runner-process.libretro.state`, `runner-process.libretro.info`,
`runner-process.judge.libretro-info`, `runner-process.libretro.cases`.

### 6.3 `libretro-cases=<n>/<n>`, counted from two files

- **denominator**: `awk '!/^#/ && NF { print $1 }' data/expected/tests/runner-process.ids |
  grep -c '^runner-process\.libretro\.'` **minus one**, the printer excluded **by name** with one literal
  in the case's comment (`runner-process.libretro.cases`). Judge ids do **not** match the pattern
  (`runner-process.judge.libretro-*` starts with `runner-process.judge.`), so they are outside the
  denominator by the regex, not by a second exception.
- **numerator**: over `$tmp/results`, the count of those ids whose result line is `ok` **and** whose next
  line begins `# -- libretro`.

At `dc0344c6`: 6 ids match `[VERIFIED: grep -c]`. After this phase: `6 + 5 (32-01) + 3 (32-02) = 14`;
denominator `14 − 1 = 13`; the numerator must be 13, which requires the two token-less existing ids
(§1) to gain tokens. **The plan recomputes both at its own start commit and prints both numbers**; the
case must also require the id set in the results to equal the id set in the file, so a case that stopped
running is `libretro-cases-missing` here as well as `tests-missing` in the inventory.

**Appended 2026-12-01, at planning (a correction to the figure above; the figure itself is not edited).** The
arithmetic `6 + 5 (32-01) + 3 (32-02) = 14`, denominator `14 − 1 = 13`, is **superseded by 12 and 11**, and
the reason is the regex the same paragraph states: `runner-process.judge.libretro-refusal-matrix` and
`runner-process.judge.libretro-info` begin `runner-process.judge.`, so they do **not** match
`^runner-process[.]libretro[.]` and are outside the denominator — and outside the numerator with them. The
five ids 32-01 adds are therefore **four** counted (`libretro.refusal-matrix`, `libretro.av-info`,
`libretro.input-drive`, `libretro.state`) plus one judge, and the three 32-02 adds are **two** counted
(`libretro.info`, `libretro.cases`) plus one judge: `6 + 4 + 2 = 12`, denominator `12 − 1 = 11`, numerator
`11`. Measured on the committed inventory at the planning commit: `182` rows of which `6` match the pattern,
so the plan's own re-measure after 32-01 (`187` rows, `10` matching) and after 32-02 (`190` rows, `12`
matching) are the figures to reconcile against. The plans carry 12/11; this note is why, and it is an
**append** — the paragraph above keeps the figure it was written with, per W9/I9.

## 7. The three-plan / two-wave decomposition and the A13 boundary

### 7.1 The plans

| plan | wave | depends_on | owns | tokens it prints | ids it adds |
|---|---|---|---|---|---|
| **32-01** The envelope and the matrix | 1 | — | `host/libretro/ivs_libretro.c`, `tests/ivs_libretro_refusals.c`, `tests/ivs_libretro_probe.c`, `data/expected/libretro-refusals.ids`, `data/expected/libretro-state.ids`, `tests/CMakeLists.txt`, `tests/runner-process-tap.sh`, `data/expected/tests/runner-process.ids`, `data/expected/important-gates.ids` + count + 11 toy registries + 10 toy count files + toy requirement records | `libretro-refusals`, `libretro-state`, `libretro-av`, `libretro-input-drive` | 5 (`refusal-matrix`, `judge.refusal-matrix`, `av-info`, `input-drive`, `state`) |
| **32-02** The metadata file | 2 | 32-01 | `host/libretro/ivs_retro_libretro.info`, `data/expected/libretro-info.ids`, `tools/check/libretro-info.sh`, `tests/runner-process-tap.sh`, `data/expected/tests/runner-process.ids`, `data/expected/rights-pinned.ids`, `data/expected/important-gates.ids` + count + toy mirrors | `libretro-info`, `libretro-cases` | 3 (`info`, `judge.info`, `cases`) |
| **32-03** The page and the widening | 2 | 32-01 | `docs/libretro.md`, `tools/check/rights-lib.cmake`, `tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md`, that control's `EXPECT`, and the phase records (`REQUIREMENTS.md`, `ROADMAP.md`'s correction and status, `STATE.md`) | none (the page states no token) | 0 |

**Why 32-02 and 32-03 are wave-2 siblings and not siblings of 32-01.** Both must run **after** 32-01
because the page describes a matrix and a state mode that do not exist yet, and the `libretro-cases` view
can only be `n/n` once every counted id exists. Their file sets are disjoint on purpose: 32-02 owns the
`tests/**` and `data/expected/**` libretro surface, 32-03 owns `docs/**` and `tools/check/rights-lib.cmake`.
**Two parallel plans editing `tests/runner-process-tap.sh` would conflict**; that single file is why the
wave shape is 1 + 2 rather than 2 + 1.

**Deviation to record:** Phase 31 ran waves 1/2/3 (one plan per wave). Phase 32's CONTEXT says "two
waves", and the decomposition above honours it. If the executor finds the wave-2 pair is not in fact
file-disjoint, the honest move is a wave-3 for 32-03 with a recorded deviation, **not** a same-commit
merge of two plans' edits to one file.

### 7.2 The A13 atomic boundary

A13's row lists the whole content envelope `[VERIFIED: GUARDRAILS-v0.7.md §1.4]`. Phase 31 discharged
A12 across **three** plans and three commits, so A13's list is likewise discharged across 32-01/02/03 —
with one binding rule that is not negotiable: **each plan's commit carries the check, its committed
stand-in, its registry row, its ids row and its toy mirrors together.** §1.4's own sentence is the rule:
"A commit that carries the left column of W24–W28 and not its partners is a stop, not a re-bless." So:

- 32-01 must not land `runner-process.libretro.refusal-matrix` without
  `runner-process.judge.libretro-refusal-matrix` and the `libretro-refusals` registry row;
- 32-02 must not land `libretro.info` without `judge.libretro-info` and the `libretro-info` registry row;
- neither plan may land a case whose stand-in is deferred to the next plan (I7).

**A13's appended note already reconciles one item**: the input mapping table and the
`mapped+unmapped=31` case landed in **Phase 31** under A12, so Phase 32 owes neither, and `data/expected/libretro-input.ids`
is **read** here (by `--mode input`) but never edited.

## 8. The verification strategy

### 8.1 What the gate prints

The four exit tokens, each from counters a reader can see, each on a `# -- ` line immediately after its
case's `result` line (invisible to `tests-inventory`, whose parser skips `^#`
`[VERIFIED: tests/runner-process-tap.sh:138-150]`):

```
# -- libretro-refusals named=6/6 intercepted=<sum of the seven limbs' per-path counts>
# -- libretro-cases=<numerator>/<denominator>
# -- libretro-info keys=<n>/<n> unknown=0
# -- libretro-state roundtrip=1 determinism=1 cross-build=refused
```

and, un-moved beside them, the W14′ condition on the same line as any claim sentence the phase prints:
`claims=29 provisional=28` — an adapter passing its own harness is not a compatibility claim.

### 8.2 The plan's own verify command

The GUARDRAILS §4.2 block, verbatim, in every plan:

```sh
cd "$(git rev-parse --show-toplevel)" && git rev-parse HEAD && \
sh tools/gate.sh | tail -1 && dash tools/gate.sh | tail -1 && \
sh tools/hygiene.sh --tree | tail -1 && sh tools/hygiene.sh --history | grep -c '^-- FAIL'
```

plus, per plan: 32-01 adds `grep -x -F -e '# -- libretro-refusals named=6/6 …'` and the state token out of
`build/gate/<preset>/runner-process.txt`; 32-02 adds the `.info` and `libretro-cases` tokens; 32-03 adds
`grep -c '^-- FAIL'` on the container log copied **first** (W16, lesson 18) and the widened control's own
`run-controls.sh` line.

Two shell facts to write into the plan so the executor does not lose an hour:

- **the two gate runs are sequential, never concurrent** (lesson 33): both write `build/`, and a
  concurrent pair reports a red result that belongs to the harness.
- on this host `sh` is bash 3.2 and `dash` is at `/bin/dash` but **not on `PATH`** `[VERIFIED: `command -v
  dash` empty, `/bin/dash` present]`; the `dash` limb is therefore run as `dash tools/gate.sh` only if
  `PATH` includes `/bin`, otherwise `/bin/dash tools/gate.sh`, and the container leg
  (`tools/gate-linux.sh`) is where the GNU/dash substance is proved.

### 8.3 What is handed off

| item | owner | evidence |
|---|---|---|
| a real frontend loading this module (`H30-1`) | Phase 33's handoff row, `evidence: none` | the gate proves the **precondition** (export set, `.info` parses, stems agree); it never proves the session |
| the ceiling decision (reprice or record as over) | the owner, at the milestone close | one line naming both figures, printed at 32-02's checkpoint |
| the `.info` key spellings | a reader against `SRC-libretro-api-docs` | the pin's `[ASSUMED]` block with the source row and read date |

### 8.4 Cost: price from this start commit, print both figures

The frozen figure is **1.19 hosted** (21.3 % of a ceiling already breached: the milestone stands at
**8.56 of 5.6**, room −2.96 `[VERIFIED: .planning/STATE.md:44 and ROADMAP.md:408 — 4.62 + 3.94 = 8.56]`).
The measured re-price is dominated by **child spawns**, not TU compiles — the cause that made Phase 30
4.4× and Phase 31 2.4× their frozen price. Concretely, this phase's spawn count per preset per shell:

| spawn group | count | note |
|---|---|---|
| the matrix binary | **1** | six classes and seven limbs in one process, resetting with `retro_deinit` between cases |
| the matrix judge limbs | **3** | `--misplant`, a mutated-count pin, a mutated-text pin |
| the probe, `--mode frame` | 1 | existing |
| the probe, `--refuse-format` | 1 | existing |
| the probe, `--refuse-fifo` | 1 | existing (artifact-level limb) |
| the probe, `--mode av` / `input` / `state` | **3** | one each |
| `libretro-info.sh` | **1** | one child, awk inside |
| the `libretro-cases` view | **0** | pure shell over `$tmp/results` |

`1 + 3 + 3 + 3 + 1 = 11` new children per preset per shell, against Phase 30's measured
**0.158-0.219 local cpu-s per spawn** `[VERIFIED: .planning/CI-EFFICIENCY.md:2460-2464]`. That is the
arithmetic the plan must actually measure, because a naive `11 × 0.19 × 2 presets × 1.675 ≈ 7.0 hosted`
would be a **6× overrun of the frozen 1.19**. The plan therefore:

1. **measures the first three children** (`/usr/bin/time -p`, three alternated runs) and prints the median
   before pricing anything;
2. **stops pricing** and prints `lever-required` with the ratio if the median exceeds **0.10 local cpu-s**;
3. prefers the in-process shape wherever it is honest (the matrix is **one** spawn, not seven; the cases
   view is **zero**), which is this phase's only real lever and it is a design choice, not a priced lever;
4. prints the checkpoint's one line naming all four terms, both medians, and the cumulative figure beside
   the milestone figure.

**If the measured figure overruns**, the levers are already refused by CONTEXT, so the plan's job is to
hand the owner one line, not to weaken evidence: `lever-required` is the word, and D-58 makes 5.6 a
standing constant.

## 9. Risks and one-way doors, with reversibility

| # | risk / door | reversibility | the mechanism that keeps it visible |
|---|---|---|---|
| 1 | a test hook inside the adapter (an `#ifdef`, a `test` macro, a function pointer) | **one-way** | the shipped `MODULE` must compile identical bytes; the include shape is what keeps the digest/pin surface still (W24) |
| 2 | merging the matrix into the dlopen probe | **costly** | a dlopened DSO binds `fopen`/`stat` to libc, so `intercepted` prints 0 and W25 becomes unprovable — L2 is unavailable *for correctness*, not merely expensive |
| 3 | the `.info` key spellings (`[ASSUMED]`, 17 of them) | **cheap to reverse, expensive to detect** | the pin is the only place a spelling enters; the artifact is a non-member, so a wrong spelling is a repo defect, not a shipped one |
| 4 | `display_version` typed as a literal instead of `@version` | **costly** | a literal drifts on the next version bump and the pin would agree with itself |
| 5 | installing or shipping the `.info` | **one-way** | moves `prefix-files=11`, needs D-49's owner instruction |
| 6 | renaming a log string a case greps | **costly** | `the content path is not a regular file` is grepped by the Phase 31 FIFO limb; the substitution line by the probe's `named_grom` |
| 7 | an expectation row naming an unreachable reason (2, 22) | **costly** | a permanently green case — verified unreachable at the source in §2.1 |
| 8 | `libretro-cases` stricter or weaker than the inventory | **costly** | it is the phase's exit token; the denominator is the ids file's own count and the printer is excluded by one literal |
| 9 | the page transcribing counts or the key table | **costly** | a count literal rots the day the file changes; transcribing `savestate` needs a second rights pair and breaks CONTEXT's frozen 5 |
| 10 | a page outside the naming scan | **costly** | F-08/F-04's shape; the widening plus its overlay is the mechanism |
| 11 | the `IO` limb's portability (`fmemopen(…,"w")` vs a fifth `ferror` macro) | **cheap to reverse, expensive to discover late** | Wave-0 measurement on both platforms before the case is written; a `mode-000` file is not a substitute because the container may run as root |
| 12 | two wave-2 plans colliding on `tests/runner-process-tap.sh` | **cheap to avoid, costly to repair** | the file-disjoint split in §7.1 |
| 13 | re-pricing the 5.6 ceiling | **one-way** | D-58: an owner act, handed over at the close as one line |
| 14 | the pin's `@version` resolving from a *different* chain than the build's | **costly** | three readers (§4.3): the header awk, the file, the built artifact's own answer |

## 10. Don't hand-roll

| problem | don't build | use instead | why |
|---|---|---|---|
| interposing stdio to count calls | a hook, a `#ifdef`, a function-pointer seam, a linker wrap | function-like macros over one including TU | a wrap changes the shipped bytes and its digest surface; the include shape does not |
| a `.info` parser | a C parser, a yaml/json shim, a `docs/formats/` page | `awk` inside one shell script, keys read from the pin | the frontend's own parser is the reader; a page for its schema is R13's refusal |
| a second snapshot serializer oracle | a new golden | `data/expected/ivsn-literals.ids`'s `total-bytes` and `header-prefix-hex` | hand-derived before any serializer existed — the one oracle in this tree that predates the thing it judges |
| a geometry pin | a new ids file of widths and heights | the runner's own `video.geometry` for the same profile | a pin is a second copy of a number, the report is an observation |
| a refusal-reason name table in the adapter | a `const char *` array of 82 strings | print `IVS_REASON_<n>`; the case resolves it | a transcribed table is a second copy of a committed fact (the `libretro-import-denies.ids` rule) |
| a per-case total | one run total per case | per-path counts | a total moves whenever an unrelated read is added (§2.3) |

## 11. Common pitfalls

**11.1 The macros must not reach a declaration.** If `#include <stdio.h>` comes *after* the
`#define fopen(…)`, every prototype becomes garbage and the compiler reports a wall of errors that look
like the adapter's fault. Include first, define second, include the adapter third, `#undef` fourth.

**11.2 `struct stat` and a function-like macro.** `#define stat(p, sb)` is safe; `#define stat wrap_stat`
would rewrite `struct stat sb;` into `struct wrap_stat sb;`. The function-like form is not style, it is the
only correct form.

**11.3 A dlopened DSO ignores your wrappers.** This is why the matrix is statically linked and the probe is
not — and why any later attempt to "simplify" by merging them silently prints `intercepted=0`.

**11.4 A `mode-000` file is not a read error.** It is `EACCES` at `fopen`, which is the **open** limb, and
as root it is not even that. The container gate may run as root.

**11.5 A FIFO in the matrix would hang the whole binary.** The non-regular limb in the matrix uses a
**directory** (stat says not-regular, nothing blocks); the FIFO limb stays in the probe, where the suite's
watchdog and the probe's own monotonic clock bound it.

**11.6 `text.sh`'s claim words include "runs".** A page sentence like "the module runs a frame" is
`text-claim-untagged` unless it carries `[claim:CL-NNNN]` or `[nc]` on the same line.

**11.7 The rights scan reads the *page*, not the intent.** `docs/libretro.md` joins the scan in the same
commit it is written; spelling either snapshot token there is a red gate, and the file that widens the
scan (`tools/check/rights-lib.cmake`) is itself inside the scan.

**11.8 The `.info` is not claim-scanned.** The claim tripwire scans `docs/**/*.md`, README and CHANGELOG
only. W26's word rules must live in the pin's closed vocabulary, or nothing checks them.

**11.9 `libretro-cases` can be silently stricter.** If the numerator is "ids whose next line is
`# -- libretro`", then adding a token to a case is what makes the view pass — and removing one later turns
the phase red for a reason that is not a defect. Say so in the case's comment: the token is part of the
case's contract, not decoration.

**11.10 A `@version` in the tracked file is unparseable.** The metavariable belongs in the **pin**; the
tracked `.info` must carry a literal a frontend can read.

## 12. Code examples

### 12.1 The typed reader's shape (the adapter's only structural edit)

```c
/* The six outcomes of one bounded read. ABSENT and NOT_REGULAR are the two a caller must distinguish from
 * every other failure: an absent grom.bin is a substitution, a non-regular one is a refusal. OPEN and IO are
 * distinct because a frontend user needs to know whether the path could not be opened or could not be read. */
typedef enum lr_read {
  LR_OK, LR_ABSENT, LR_NOT_REGULAR, LR_OPEN, LR_IO, LR_TOO_LONG
} lr_read;

static lr_read lr_read_file(const char *path, uint8_t *buf, size_t cap, size_t *len)
{
  FILE *f;
  size_t n;
  int is_regular = 0;
  *len = 0u;
  if (!lr_stat_kind(path, &is_regular)) { return LR_ABSENT; }
  if (!is_regular) { return LR_NOT_REGULAR; }
  f = fopen(path, "rb");
  if (f == NULL) { return LR_OPEN; }
  n = fread(buf, 1u, cap + 1u, f);
  if (ferror(f) != 0) { (void)fclose(f); return LR_IO; }
  (void)fclose(f);
  if (n > cap) { return LR_TOO_LONG; }
  *len = n;
  return LR_OK;
}
```

### 12.2 The reason-printing `refuse:` block

```c
refuse:
  /* the number the CORE reported, never a name this adapter invents: the case resolves it through
   * data/expected/api-reasons.ids, so an invented reason cannot pass */
  {
    char why[64];
    (void)snprintf(why, sizeof why, "the core refused one of the three images (IVS_REASON_%u)",
                   (unsigned)rep.reason);
    lr_log(IVS_RETRO_LOG_ERROR, "retro_load_game refused", why);
  }
```

### 12.3 The `libretro-cases` view (pure shell, no spawn)

```sh
# denominator: the ids file's own count of libretro.* ids, minus the one id that PRINTS this token,
# excluded by name: runner-process.libretro.cases
# numerator: how many of them produced an `ok` result immediately followed by a `# -- libretro` line
_d=$(awk '!/^#/ && NF && $1 ~ /^runner-process[.]libretro[.]/ { print $1 }' "$root/data/expected/tests/runner-process.ids" \
     | grep -c .)
_n=$(awk '
  /^ok [0-9]+ runner-process[.]libretro[.]/ { id = $3; getline nxt; if (nxt ~ /^# -- libretro/) seen[id] = 1; next }
  { next }
  END { n = 0; for (i in seen) n++; print n }' "$tmp/results")
```

## 13. Environment availability

| dependency | required by | available | version | fallback |
|---|---|---|---|---|
| `cmake` | every preset | ✓ | 4.4.3 | — |
| Apple clang | dev + release presets | ✓ | 21.0.0 (clang-2100.1.1.101) | — |
| `awk` | every checker | ✓ | one-true-awk 20200816 | — |
| `git` | hygiene, records | ✓ | 2.41.0 | — |
| `mkfifo` | the FIFO limb | ✓ | (BSD, via `sh`) | — |
| `sh` | the gate's first shell | ✓ | bash 3.2.57 | — |
| `dash` | the gate's second shell | ✓ at `/bin/dash`, **not on `PATH`** | — | invoke by absolute path, or rely on the container leg |
| `docker` | `tools/gate-linux.sh` (W16) | ✓ | client 29.5.2 | a visible `not run: <reason>`, never a pass |
| `fmemopen` | the `IO` limb's candidate 1 | ✓ on Darwin ≥ 10.13 / glibc ≥ 2.22 | — | a fifth `ferror` macro, or the recorded deviation (§2.2) |
| a network page read | the `.info` key spellings | ✗ | — | the pin's `[ASSUMED]` block + the cited source row; the artifact is a non-member |

**Missing with no fallback:** none.
**Missing with a fallback:** the network read (§4.2) and `dash` on `PATH`.

## 14. Validation architecture

**Test framework:** none of its own — the project's gate is the framework. `sh tools/gate.sh` runs 38
steps, 29 of them preflight; `ctest` drives the suites; `runner-process` is the one suite this phase
extends.

| property | value |
|---|---|
| framework | the project gate (`tools/gate.sh`) + ctest, presets `dev` and `release` |
| config file | `CMakePresets.json` (presets `dev`, `release`); no per-suite config file |
| quick run | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev -R runner-process --output-on-failure` |
| full suite | `sh tools/gate.sh` then `dash tools/gate.sh` (**sequential**, lesson 33), then `sh tools/gate-linux.sh` |

| REQ | behaviour | test type | automated command | exists? |
|---|---|---|---|---|
| FE-02 | each of the six classes refused by name, each printing its own interposed count | integration (one spawn, seven limbs) | `ctest --preset dev -R runner-process` then `grep 'libretro-refusals' build/gate/dev/runner-process.txt` | ❌ wave 1 (32-01) |
| FE-02 | the read-error class's `open` and `io` limbs are both exercised | integration | the same case | ❌ wave 1 |
| FE-02 | geometry equals the runner's own observation for the same profile | integration | the same, plus `grep '^video.geometry ' "$IVS_TEST_OUT_DIR/runner/demo-lamp-tone-pass.report"` | ❌ wave 1 |
| FE-02 | all 31 bits move the snapshot | integration | the same | ❌ wave 1 |
| FE-02 | round-trip, determinism, cross-build refusal | integration | the same | ❌ wave 1 |
| FE-02 | the `.info`'s 17 keys parse and compare; unknown = 0 | integration | the same, plus `sh tools/check/libretro-info.sh …` | ❌ wave 2 (32-02) |
| FE-02 | `display_version` equals the built artifact's answer | integration | the same | ❌ wave 2 |
| FE-02 | `libretro-cases` view equals the inventory | integration | the same | ❌ wave 2 |
| FE-02 | the page is inside the naming scan | unit (control) | `sh tools/check/run-controls.sh rights-naming-ledger-pages` | ❌ wave 2 (32-03) |

**Sampling rate:** per task commit — the quick run; per wave merge — the full gate under both shells;
phase gate — the full suite plus the container leg green before `/gsd:verify-work`.

**Wave-0 gaps:** `tests/ivs_libretro_refusals.c`, `tools/check/libretro-info.sh`,
`data/expected/libretro-refusals.ids`, `data/expected/libretro-info.ids`,
`data/expected/libretro-state.ids`, and the `IO`-limb portability measurement. No framework install: the
gate exists.

## 15. Security domain

`security_enforcement` is `true` `[VERIFIED: .planning/config.json:49]`.

| ASVS category | applies | standard control |
|---|---|---|
| V2 Authentication | no | no principal exists |
| V3 Session management | no | no session |
| V4 Access control | no | no authorisation surface |
| V5 Input validation | **yes** | every path is statted before it is opened (W21/W25); every read is capped one byte above the size the core accepts; a path longer than `IVS_LIBRETRO_PATH_MAX` is a named refusal, never a truncation; the `.info` is parsed against a closed vocabulary (W23/W26) |
| V6 Cryptography | no (never hand-rolled) | the only digests are the core's own IVSN trailer and the schema digest, both already implemented and pinned |

| threat pattern | STRIDE | mitigation in this phase |
|---|---|---|
| a blocking read on a FIFO, device or socket path | Denial of service | stat-before-open, refuse non-regular by name, under a second — proved at **artifact** level by the probe's FIFO limb and at **source** level by the matrix's `non-regular` case |
| an unbounded read (a huge or streaming source) | Denial of service | the one-byte-over cap on all three reads; `TOO_LONG` is a named refusal |
| a path-traversal or directory walk | Information disclosure | `data/expected/libretro-imports.ids` bounds the module's whole filesystem surface to `fopen`/`fread`/`fclose`/`stat`/`ferror`; no `opendir`/`readdir` may be added (the deny list) |
| a metadata file that makes a claim the tree cannot print | Repudiation | W26: closed vocabulary, `unknown=0`, blank refused, version cross-checked against the built artifact |
| a test seam that changes the shipped artifact | Tampering | the include shape, not a hook; the export/import/shape pins are unchanged by this phase |
| an owner image or rights-bearing byte reaching a tracked path | Information disclosure | nothing is embedded (D-78/R18); the only new tracked binary-free files are text; the rights scan gains a page and a pin pair |

## 16. Assumptions log

| # | claim | section | risk if wrong |
|---|---|---|---|
| A1 | The 17 `.info` key **spellings** are as tabulated (`need_fullpath`, `supported_extensions`, `is_experimental`, …). Nothing in this tree commits them; the cited source page was not read in this session. | §4.2 | the file parses in the gate and not in a frontend; cheap one-line fix, but the metadata is useless until fixed |
| A2 | `fmemopen(buf, n, "w")` yields a stream whose `fread` sets `ferror`, on both gate platforms. | §2.2 | the `io` limb needs the fifth macro or a recorded deviation |
| A3 | The params digest sits at header offset 120 and its corruption is what `IVS_REASON_SNAP_PROFILE_PARAMS` reports. | §3.3 | the cross-build limb observes a different `SNAP_*` reason; the case is written to accept any `SNAP_*` the pin names, so the mode still refuses — but the sentence in the doc must match what was observed |
| A4 | `retro_serialize` after `retro_load_game` (before any `retro_run`) is valid and gives the neutral snapshot the input mode restores. | §3.2 | the neutral baseline needs one `retro_run`, which changes the per-row arithmetic and must be re-measured |
| A5 | 11 new child spawns per preset per shell is the real cost driver, at 0.158-0.219 local cpu-s each. | §8.4 | the frozen 1.19 is exceeded by up to 6×; the plan's three-child measurement is what settles it |

## 17. Open questions

1. **Does the read-error class need a fifth macro over `ferror`?** What we know: `lr_read_file` decides by
   `ferror`, and no `fread` wrapper can set that flag. What is unclear: whether `fmemopen(…,"w")` sets it
   on Darwin and glibc alike. Recommendation: measure both in 32-01's first task; prefer `fmemopen`; if it
   fails, add `ferror` as a fifth function-like macro **with an appended note under the A13 decision**, and
   if that is refused, drop the `io` limb with a recorded deviation.
2. **Do the firmware declarations belong in the `.info`?** What we know: scoping §3.4 recommends them and
   CONTEXT freezes 17 keys that exclude them. What is unclear: whether a frontend without them reports a
   missing `exec.bin` usefully. Recommendation: honour the frozen 17, and record the omission as an
   appended note with the reversal (7 keys, a new count) so the next phase can decide with the cost in
   front of it.
3. **Is the `libretro.refusals` token the phase token, or does the matrix case print it?** What we know:
   the exit line has one `libretro-refusals` token and there are two mechanisms (the artifact-level FIFO
   limb, the source-level matrix). Recommendation: the **matrix** prints `libretro-refusals named=6/6
   intercepted=<n>` (it is the source-level statement of the six classes) and the FIFO case prints a
   distinct `libretro-refusal-fifo ms=<n>` token; both are `# -- libretro` lines, so both count for
   `libretro-cases`.
4. **Which gate name hosts which judge row?** Recommendation: `libretro-refusals` for the matrix judge and
   `libretro-info` for the info judge — two new names, `gates 171 → 173`, `lines 502 → 504` — because the
   exit line names both tokens and a registry row under a name the exit line does not print would be a
   mechanism no token points at.
5. **Does the `_good` toy tree need a `docs/libretro.md`?** What we know: `rights_scan_naming` skips a
   page that does not exist, so nothing breaks. What is unclear: whether the control's *liveness* needs the
   page present in the base tree. Recommendation: the overlay file alone is the proof; do not add a page
   to the toy tree, because a toy page would need its own content and its own claim-word discipline for no
   new evidence.

## 18. Sources

### Primary (HIGH confidence — read in this session)
- `host/libretro/ivs_libretro.c`, `host/libretro/ivs_libretro.h` — the adapter, the reader, the `refuse:` block
- `tests/ivs_libretro_probe.c`, `tests/ivs_libretro_input.c`, `tests/runner-process-tap.sh` — the harness shapes
- `tests/CMakeLists.txt:735-811`, `host/CMakeLists.txt` — the targets and the export/table generation
- `tools/check/libretro-input.sh`, `tools/check/libretro-shape.sh`, `tools/check/rights-lib.cmake`,
  `tools/check/files.cmake`, `tools/check/steps/text.sh`, `tools/check/steps/tests-inventory.sh`,
  `tools/check/steps/state.sh`
- `data/expected/{libretro-symbols,libretro-imports,libretro-import-denies,libretro-log-levels,libretro-input,rights-pinned,ivsn-literals,api-reasons,important-gates,important-gates-count}.ids`,
  `data/expected/tests/runner-process.ids`
- `data/rights/{libretro-core-info,save-state}.json`, `data/sources.json`, `data/claims.json`'s neighbours
- `.planning/phases/32-…/32-CONTEXT.md`, `.planning/ops/GUARDRAILS-v0.7.md`, `.planning/ops/INDEX.md`,
  `.planning/ops/PLAN-LESSONS.md`, `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `.planning/STATE.md`,
  `.planning/CI-EFFICIENCY.md`, `.planning/config.json`
- `.planning/phases/31-…/31-01-PLAN.md`, `31-CONTEXT.md` (the two boundary resolutions)

### Secondary (MEDIUM confidence)
- `.planning/research/v0.7.0-scoping-frontends.md` §2.4, §2.5, §3.2-§3.5, §4.1 — the C1-C7 table, the
  rights rows, the `.info` key table, the packaging rules

### Tertiary (LOW confidence — flagged for measurement or confirmation)
- the `.info` key **spellings** (§4.2, A1) — training knowledge against an unread cited page
- `fmemopen`'s error behaviour (§2.2, A2) — not run in this session
- the params-digest offset's reason mapping (§3.3, A3) — derived on paper from `ivsn-literals.ids`'s header
  comment, not observed

## 19. Metadata

**Confidence breakdown**
- Standard stack: **HIGH** — no new dependency exists; every mechanism is a file read in this session.
- Architecture: **HIGH** — the include-the-adapter recipe, the `# -- <token>` discipline, the
  stat-before-open guard and the pin/checker split are all read out of the tree.
- Pitfalls: **HIGH** on the mechanism traps (macro ordering, `struct stat`, dlopen binding, `text.sh`'s
  word list, the rights regex's `_` boundary); **MEDIUM** on the two mechanisms that need measurement
  (A2, A3).

**Research date:** 2026-12-01
**Valid until:** 30 days for everything read from the tree; the `.info` spellings are valid until the cited
source is read.
