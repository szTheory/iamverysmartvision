# Phase 58: Rebuild and Re-derive the Module Objective Case - Pattern Map

**Mapped:** 2026-12-08
**Files analyzed:** 15 (3 code/data, 6 records, the six ledger copies and the claims step)
**Analogs found:** 9 / 9

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `tests/ivs_libretro_probe.c` (add `--mode objective`) | test probe (C) | callback streaming / request-response | itself — `--mode input` / `--mode state` / `demo-output` modes | exact |
| `data/expected/libretro-objective.ids` (new) | config/data oracle | static key-value rows | `data/expected/libretro-state.ids` + `data/expected/libretro-input.ids` | role-match |
| `tests/libretro-objective.sh` (new) | test harness (shell) | process orchestration / batch | `tests/runner-process-tap.sh` | role-match |
| `58-P2-CENSUS.md` (new) | records/doc | static append | `57-FEASIBILITY.md` (frontmatter + tables) | role-match |
| `58-RECEIPT.md` (new) | records/doc | digest-bound static | `57-FEASIBILITY.md` | exact |
| `.planning/PROJECT.md` (decision row edit) | records/doc | static row edit | itself — rewrite row at `PROJECT.md:691` | exact |
| `57-ORACLE.md` (append note) | records/doc | append-only | itself | exact |
| `57-VALIDATION.md` (append note) | records/doc | append-only | itself | exact |
| `data/expected/handoffs.ids` (add `H18-1` row) + `tools/check/steps/claims.sh` and the five control mirrors | config/data ledger + pinned lists | static rows | itself — existing rows; the `H30-1` commit `b930cd40` | exact |

## Pattern Assignments

### `tests/ivs_libretro_probe.c` (test probe, callback streaming)

**Analog:** itself. The new `--mode objective` is the sixth mode of the existing dispatcher; it must reuse the
committed callback observers, the ids reader, the demo judge shape and the load/register path rather than adding a
second binary.

**Imports pattern** (lines 65-78):
```c
#define _POSIX_C_SOURCE 200809L
#include <dlfcn.h>
#include <inttypes.h>
#include <stdbool.h>
#include <stdarg.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "common/ivs_sha256.h"
#include "libretro/ivs_libretro.h"
```
The probe links `ivs_warnings`, `ivs_san`, `${CMAKE_DL_LIBS}` and NOT `ivs_core` (`tests/CMakeLists.txt:796-799`).
The objective mode needs no new include and no new link: it only reads callbacks and the ids file.

**ids parser to reuse** (lines 451-564): `probe_ids`/`ids_load`/`ids_get`/`ids_uint`.
```c
#define PROBE_IDS_MAX 64u
#define PROBE_KEY_LEN 64u
#define PROBE_VAL_LEN 256u
typedef struct probe_ids_row { char key[PROBE_KEY_LEN]; char val[PROBE_VAL_LEN]; } probe_ids_row;
typedef struct probe_ids { probe_ids_row row[PROBE_IDS_MAX]; size_t n; } probe_ids;
/* ids_load: skips '#' and blank lines, splits `<key> <rest-of-line>`, refuses a row with no value,
 * more than PROBE_IDS_MAX rows, or a key/value that overflows its buffer (never truncates). */
```
**Critical constraint for the witness file:** `ids_uint` (lines 567-584) requires the value to be a *pure decimal*
(`end != v && *end == '\0'`). A `file:line` citation appended to a numeric value would make `ids_uint` refuse it.
The objective ids file therefore needs either (a) pure-number values with the citation in a comment line above, or
(b) a new objective-specific row reader that parses a leading number and keeps the trailing citation. Do not
reuse `ids_uint` for cited rows without deciding this. `table_load` (lines 587-653) is the 3-column alternative
(`<name> <fid> <state>`), also not a citation carrier.

**Per-slot video observation pattern** (lines 109-135, 158-240): copy the `demo_observation` struct and the
`on_video` ordinal capture.
```c
typedef struct demo_observation {
  unsigned callbacks; unsigned run_calls; unsigned per_call[DEMO_HELD_CALL + 1u];
  unsigned outside_callbacks; unsigned bad_geometry; unsigned null_frames;
  ...
} demo_observation;
static demo_observation demo;
static unsigned demo_current_call;
static int demo_capture;
```
```c
static void on_video(const void *data, unsigned width, unsigned height, size_t pitch)
{
  if (demo_capture != 0) {
    const unsigned ordinal = demo_current_call;
    demo.callbacks++;
    if (ordinal == 0u || ordinal > DEMO_HELD_CALL) demo.outside_callbacks++;
    else demo.per_call[ordinal]++;
    if (data == NULL) demo.null_frames++;
    else {
      if (width != DEMO_WIDTH || height != DEMO_HEIGHT || pitch < (size_t)width * sizeof(uint32_t)) {
        demo.bad_geometry++;                 /* refuse BEFORE indexing */
      } else if (ordinal == DEMO_IDLE_CALL || ordinal == DEMO_HELD_CALL) {
        memcpy(&lamp0, base + 35u * pitch + 51u * sizeof(uint32_t), sizeof lamp0); /* unaligned-safe */
      }
    }
  }
  ...
}
```
For objective, extend the per-slot struct with `uint32_t px[N][3]` read via `memcpy` at the frozen
`(x,y)` coordinates, and keep the `width==159 / height==96 / pitch>=636` refusal before any index (threat model
V5, `57-VALIDATION.md:79`).

**Audio batch capture** (lines 249-254): `on_audio_batch` currently only counts. Objective needs the recorded
PCM payload (global sample index), so extend it to copy frames into a bounded buffer and compute the stereo/mono
values the judge compares; keep the `frames*2` extent check before the loop.

**Per-call input schedule** (lines 263-291, 1274-1285): `on_state` answers from `drive_*`; `demo_reset` installs
one row's answer.
```c
static int16_t on_state(unsigned port, unsigned device, unsigned index, unsigned id)
{
  if (drive_active == 0) return 0;
  if (drive_joypad != 0) {
    if (device == IVS_RETRO_DEVICE_JOYPAD && index == 0u && port == drive_port && id == drive_id)
      return (int16_t)1;
    return 0;
  }
  ...
}
```
Objective drives `drive_joypad=1`, `drive_port=0`, `drive_id` = `IVS_RETRO_DEVICE_ID_JOYPAD_A` (KEY_3, run 2) or
`IVS_RETRO_DEVICE_ID_JOYPAD_L3` (KEY_9, run 4), resetting `drive_active=0` on neutral runs. Constants are in
`host/libretro/ivs_libretro.h:93,99`; the mapping is pinned in `data/expected/libretro-input.ids`
(`IVS_CTRL_KEY_3 joypad:0:A`, `IVS_CTRL_KEY_9 joypad:0:L3`).

**One-judge, named-findings pattern** (lines 1287-1322, 1399-1433): copy the shape, not the values.
```c
static const char *demo_output_refusal(void)
{
  if (demo.run_calls != DEMO_HELD_CALL || demo.callbacks > DEMO_HELD_CALL || demo.outside_callbacks != 0u)
    return "libretro-demo-output-bound";                 /* liveness */
  if (demo.bad_geometry != 0u) return "libretro-demo-output-geometry";  /* delivery */
  ...
  return NULL;
}
```
The objective judge returns the frozen predicate tokens in the frozen order:
`liveness` → `delivery` → `initial` → `catcher-move` → `beacon-move` → `score` → `pcm-prescore` → `pcm-tone` →
`pcm-stereo` (`57-ORACLE.md:188-192`). Counts/input observations satisfy liveness only, never a content predicate.

**Load/run/teardown path** (lines 1830-1891 demo-ordinary; 1893-1934 mode dispatch): objective is an
ordinary non-null `.ivsc` load (`game.path = cart; api.load_game(&game)`), eight bounded `api->run()` calls, then
`api.unload_game(); api.deinit(); dlclose(handle);`. Reuse `demo_reset()` before the run and clear `demo_capture` /
`drive_active` after it.

**Option parsing + dispatch** (lines 1452-1589, 1893-1934): add `--objective-ids <path>` and
`--objective-role <positive|suppressed-action|beacon-stall|video-blank|audio-blank>` to the option loop, extend the
`usage()` string and the known-mode check, require both flags for `--mode objective` (a missing one is a usage
error, never a silent default), and dispatch beside the `input`/`state` branches. A missing ids file must be a
`-- FAIL <token>` finding, never a skip.

**Finding / verdict line conventions** (whole file): every failure is `printf("-- FAIL <token>: <detail>\n")` and
a nonzero return; every observation is one `-- <name> key=val ...` line printed from counted values. The wrapper
and receipt parse these lines, so keep the exact `-- libretro-objective ...` prefix the planner names.

---

### `data/expected/libretro-objective.ids` (config/data oracle, static rows)

**Analog:** `data/expected/libretro-state.ids` (small ids file with an explanatory comment block, then
`<key> <value>` rows) and `data/expected/libretro-input.ids` (a grammar comment block plus data rows).

**Header/comment convention** (`libretro-state.ids:1-26`): a leading `#` block states every row's derivation and
why it is not folded into a frozen file; then rows. Copy this: the objective ids file must carry, per CONTEXT,
a `file:line` citation to the authored fixture/listing, the unchanged IVSS, the profile, the palette or the
converter. Put the citation in the `#` block (or a trailing comment) so numeric readers stay strict.

**Row shape** (`libretro-state.ids:27-32`):
```text
frames 8
params-digest-offset 120
...
```
Frozen before the first run and hashed by the wrapper/receipt. The planner should decide the citation carrier
(comment vs a third column) against `ids_uint`'s strictness (see above).

---

### `tests/libretro-objective.sh` (test harness, process orchestration)

**Analog:** `tests/runner-process-tap.sh`. Reuse its watchdog, its `why`/`result` idiom, its source-variant
recipe and its probe-invocation shape; do NOT reimplement them.

**Header / argument contract** (lines 1, 158-179): `#!/bin/sh`, `LC_ALL=C; export LC_ALL`, explicit `usage`
string, `[ "$#" ... ] || { printf ... >&2; exit 1; }`, and `abs_dir`/`abs_file` to resolve paths. Arguments are
target paths, never environment guesses. The objective wrapper takes the module, probe, images dir, ids file,
fixture source dir, `ivs_asm` and `ivs_pack` as arguments (mirroring `runner-process-tap.sh`'s positional
contract) and reports a missing one as a finding, never a skip.

**Watchdog** (lines 297-346, 348-368): the exact pattern to copy.
```sh
wd_child() {
  _s=
  trap 'if [ -n "$_s" ]; then kill "$_s" 2> /dev/null; fi; exit 0' TERM
  sleep "$limit" &
  _s=$!
  : > "$2.armed"          # arming signal, created BEFORE the sleep is awaited
  wait "$_s"
  : > "$2"                # timeout marker written BEFORE TERM
  kill -TERM "$1" 2> /dev/null
}
run_one() {
  _cwd=$1; _name=$2; shift 2
  case $1 in *.sh) set -- sh "$@" ;; esac
  _mark="$tmp/runs/$_name.hung"
  (cd "$_cwd" && exec "$@") > "$tmp/runs/$_name.out" 2> "$tmp/runs/$_name.err" < /dev/null &
  _pid=$!
  wdbad=0
  if ! wd_start "$_pid" "$_mark"; then wdbad=1; kill -TERM "$_pid" 2> /dev/null; fi
  wait "$_pid"; rc=$?
  wd_stop
  hung=0
  if [ -f "$_mark" ]; then hung=1; fi
}
```
The 15-second bound and "marker before TERM, child reaped" are frozen by `57-ORACLE.md:184-186`.

**Finding / result idiom** (lines 371-376, 714-730):
```sh
found=0
why() { printf '%s: %s\n' "$1" "$2" >> "${whytarget:-$tmp/why}"; found=1; }
result() {
  n=$((n + 1))
  if [ "$ok" -ne 1 ]; then printf 'not ok %s %s\n' "$n" "$1" >> "$tmp/results"; sed 's/^/# /' "$tmp/why" >> "$tmp/results"
  elif [ -n "${2:-}" ]; then printf 'ok %s %s # SKIP %s\n' "$n" "$1" "$2" >> "$tmp/results"
  else printf 'ok %s %s\n' "$n" "$1" >> "$tmp/results"; fi
}
```
The case id is reserved as `runner-process.libretro.objective` (`58-CONTEXT.md:27`) for report lines; the wrapper
is NOT registered in `data/expected/tests/runner-process.ids` and gets no `# -- libretro-objective` suite token
in this phase.

**Self-control (judge must be shown able to fail)** (lines 3941-3982):
```sh
self_control_run() {
  _slug=$1; _exp=$2; shift 2
  : > "$tmp/why"
  if "$@"; then _sc=vacuous; why judge-vacuous "the check accepted the fake runner of $_slug"; return 0; fi
  _scwant=$(printf '%s\n' $_exp | sort -u)
  _schave=$(sed -n 's/^\([a-z0-9-]*\):.*/\1/p' "$tmp/why" | sort -u)
  if [ -n "$_schave" ] && [ "$_scwant" = "$_schave" ]; then _sc=ok; return 0; fi
  _sc=wrong-reason
  ...
}
```
The objective wrapper's `self-control` mode runs synthetic reports (an all-pass positive plus four correctly
rejecting controls → exit 0; a forced rejection or wrong-first-predicate control → nonzero) through the same
judge, **under `set -u`**, initialising watchdog state in the parent and never relying on a variable assigned
inside a subshell (`58-CONTEXT.md:41`).

**Beacon source-variant recipe** (lines 816-913): reuse `beacon_seed_variant`, `beacon_edit_after_label`,
`beacon_make_source_variant`, `beacon_build_source_variant`.
```sh
beacon_seed_variant() {  # isolated content copy; authored fixture is never touched
  _bs_name=$1; _bs_dir="$tmp/beacon-$_bs_name"
  mkdir -p "$_bs_dir/content" || return 1
  cp -R "$content/." "$_bs_dir/content/" || return 1
  printf '%s\n' "$_bs_dir"
}
beacon_make_source_variant() {
  _bm_name=$1; _bm_kind=$2
  _bm_dir=$(beacon_seed_variant "$_bm_name") || return 1
  cp "$root/fixtures/FX-beacon-catch-1/beacon-catch.asm" "$_bm_dir/beacon-catch.asm" || return 1
  case $_bm_kind in
    beacon-freeze)
      beacon_edit_after_label "$_bm_dir/beacon-catch.asm" 'beacon_to_bottom:' \
        '        MVII  #1, R2' '        CLRR  R2' || return 1 ;;
  esac
  beacon_build_source_variant "$_bm_name"   # ivs_asm then ivs_pack; refuses unchanged bytes
}
```
`beacon_build_source_variant` (lines 870-889) runs the build-only `ivs_asm` then `ivs_pack`, and refuses if the
packed image equals the canonical one. The `beacon-stall` control copies this exactly (the recipe is frozen in
`57-ORACLE.md:202-205`).

**Reject-exactly-one-predicate pattern** (lines 791-806): copy `beacon_report_reject`'s discipline for the four
controls and the two corrupted-expectation stand-ins.
```sh
beacon_report_reject() {
  _br_name=$1; _br_token=$2; _br_fn=$3; _br_report=$4; shift 4
  _br_why="$tmp/beacon-$_br_name.why"
  if ( whytarget="$_br_why"; : > "$whytarget"; found=0; "$_br_fn" "$_br_report" "$@" ); then
    why judge-vacuous "$_br_name: the report predicate accepted its stand-in"
  else
    _br_n=$(wc -l < "$_br_why" | tr -d ' ')
    _br_got=$(sed -n '1s/:.*//p' "$_br_why")
    if [ "$_br_n" -ne 1 ] || [ "$_br_got" != "$_br_token" ]; then
      why judge-wrong-reason "$_br_name: expected only $_br_token, got $(tr '\n' ' ' < "$_br_why")"
    fi
  fi
}
```
Corrupted-expectation stand-ins: a scratch copy of the ids file with slot-1 catcher-top `00228822`→`00228823`
(must fail `initial`) and a scratch copy with the PCM tone range narrowed (must fail `pcm-tone`), each leaving the
remaining predicates passing (`58-CONTEXT.md:38`).

**Probe invocation** (lines 4203, 4893): run the probe via `run_one` with explicit paths, e.g.
`run_one "$tmp" libretro-objective-positive "$frame_probe" "$module" "$sys" "$cart" --mode objective --objective-ids "$ids" --objective-role positive`,
then parse the `-- libretro-objective ...` line with `sed -n 's/^-- libretro-objective .../\1/p'` and require the
exact token, not a substring (lines 4209-4237, 4899).

**Note on `set -u`:** `runner-process-tap.sh` does not set `-u`. The Phase 57 `hung`-in-a-subshell defect
(`57-FEASIBILITY.md:86-92`) is the reason the new wrapper must be self-controlled under `set -u`; that is a new
limb, not an existing pattern.

---

### `58-P2-CENSUS.md` (records/doc, static append)

**Analog:** `57-FEASIBILITY.md` for the frontmatter + table layout; `57-VALIDATION.md:1-8` for the frontmatter
status shape.
```markdown
---
feasibility_status: passed
oracle_commit: ...
oracle_sha256: ...
---
# Phase 57 feasibility receipt
## Frozen pre-run binding
| Binding | Value |
|---|---|
```
The census carries: the four `(token, short-SHA)` pairs, the reachability note, the one historical relative path,
a current-tree-clean note, a description (never a quotation) of the matched text, and the main-only subset
distinction (`58-CONTEXT.md:16`). The owner packet is a tracked section **inside** this file (not a separate
file), naming the three lawful dispositions (`58-CONTEXT.md:18`). No matched text, no absolute path, no digest of
owner material. Append-only records; the file is committed, not rewritten.

### `58-RECEIPT.md` (records/doc, digest-bound)

**Analog:** `57-FEASIBILITY.md` (frontmatter digest binding at lines 1-11; artifact identity table at 46-57;
observed verdict lines at 66-84).
```markdown
---
feasibility_status: passed
oracle_commit: 06a960d...
oracle_sha256: 5cd404...
driver_source_sha256: 8f38fe...
wrapper_sha256: 7d1178...
driver_executable_sha256: dee5a3...
positive_run: passed
controls_run: passed
---
```
The receipt binds the positive line, the four control lines, the ids digest, the probe/module/image digests, the
corrupted-expectation results and the wrapper self-control result (`58-CONTEXT.md:44`). Generated `.ivsc`/`.exec`
images, captures, logs and scratch system dirs stay in the build tree or a per-task temp dir and are never
tracked or packaged.

### `.planning/PROJECT.md` (decision row edit)

**Analog:** the rewrite row at `PROJECT.md:691` (owner instruction, status text).
The edit changes that row's status from `authorized; execution pending` to `executed` and adds the new tip SHA
and the backup paths, as the first commit of the phase (`58-CONTEXT.md:21`). A records edit, revertible; do not
touch any other row.

### `57-ORACLE.md` (append note)

**Analog:** itself. Append a note only — never edit the frozen bytes or their digest (`58-CONTEXT.md:19`). The
note cites `data/profiles/intv-2609-ntsc-family-p1.json:87-95` (value 4, `tag: inference`, conflict C8, decision
D2). The frozen oracle bytes and digest are unchanged.

### `57-VALIDATION.md` (append note)

**Analog:** itself. Append a closing note recording the frozen `feasibility_status: passed` verdict and that
this phase's committed case supersedes the disposable validation (`58-CONTEXT.md:20`). Do not rewrite the draft
record.

### `data/expected/handoffs.ids` (add `H18-1` row) and its registration

**Analog:** itself — existing rows at the tail:
```text
H30-1 handed-off evidence: none
H31-1 not-performed evidence: none
```
Add exactly one row: `H18-1 handed-off evidence: none` (`58-CONTEXT.md:18`). Four whitespace-separated tokens;
never a verdict; the file is a ledger, not an evidence tier. The row makes the ledger twelve rows (it holds
eleven today).

**This is an eight-file change, not a one-file edit** (the `H30-1` commit `b930cd40` is the precedent, minus its
`docs/handoffs.md` packet section, which lives in `58-P2-CENSUS.md` here):
- `tools/check/steps/claims.sh` — append `H18-1` to `HANDOFF_IDS` and `H18-1=handed-off` to `HANDOFF_DISP`
  (lines 44 and 48), and update the comment above them (it says "the set is ten rows").
- `tools/check/controls/_good/tree/data/expected/handoffs.ids` — without the row, every control that runs
  claims fails.
- `tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids` — add the row, or the
  overlay prints two missing ids (its own `D11` plus `H18-1`) and its single-line EXPECT breaks.
- `tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids` — add the row with
  `handed-off`.
- `tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids` — add the row.
- `tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids` — add the row.
- `claims-handoff-row/overlay` is untouched: it is a whole-file malformed replacement and the row-set check
  never runs against it. No EXPECT moves.

## Shared Patterns

### Finding / verdict token discipline
**Source:** `tests/ivs_libretro_probe.c` (every `-- FAIL <token>: ...` and `-- <name> key=val ...`) and
`tests/runner-process-tap.sh:371-376, 714-730`.
**Apply to:** the probe's objective mode, the wrapper's parsers, the receipt.
Failures are named tokens with detail; observations are one line of counted values. A wrapper/receipt must parse
the exact token, not a substring.

### Watchdog bounding
**Source:** `tests/runner-process-tap.sh:297-368` (`wd_child`, `wd_start`, `wd_stop`, `run_one`).
**Apply to:** every child the wrapper spawns (positive, four controls, two corrupted-expectation runs,
self-control).
Armed before the run; timeout marker written before TERM; child reaped; `hung` recorded as a finding. Self-control
before the positive.

### Self-control / judge-can-fail
**Source:** `tests/runner-process-tap.sh:3941-3982` (`self_control_run`), `791-806` (`beacon_report_reject`).
**Apply to:** the wrapper's `self-control` mode and every control/stand-in.
A judge that accepts its stand-in is `judge-vacuous`; one that rejects for the wrong token is
`judge-wrong-reason`. The declared token set must equal the observed token set exactly.

### Digest binding before the run
**Source:** `57-FEASIBILITY.md:1-11, 21-57`; `58-CONTEXT.md:25`.
**Apply to:** `data/expected/libretro-objective.ids`, the wrapper, the probe binary and the module.
Hash the witness ids file (`shasum -a 256`), prove the re-derivation commit is an ancestor of the first run, and
record every digest in `58-RECEIPT.md` before any session.

### Scratch isolation, authored fixture untouched
**Source:** `tests/runner-process-tap.sh:816-889` (`beacon_seed_variant`, `beacon_build_source_variant`).
**Apply to:** the `beacon-stall` control and the two corrupted-expectation stand-ins.
Copy content/source into a per-task temp dir, mutate the copy, refuse if the packed bytes match the canonical
image; never modify `fixtures/FX-beacon-catch-1/` or the unchanged IVSS.

### Expected values live in `data/expected/*.ids`, never in C
**Source:** `58-CONTEXT.md:76`; the existing `libretro-state.ids` / `libretro-input.ids` / `input-bits.ids`
files.
**Apply to:** the objective mode. The C compares observations against the ids file only; it never embeds an
expected value and never reads `57-FEASIBILITY.md` or `57-ORACLE.md`.

## No Analog Found

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| (none) | — | — | Every file has a close existing analog. The one genuinely new limb — the `set -u` synthetic-report self-control — is a shell pattern with a partial analog in `self_control_run` (`runner-process-tap.sh:3941-3982`) and the Phase 57 wrapper defect (`57-FEASIBILITY.md:86-92`). |

## Metadata

**Analog search scope:** `tests/`, `data/expected/`, `host/libretro/`, `.planning/` (PROJECT.md and the Phase 57
record directory).
**Files scanned:** 12 (probe 1989 lines; runner-process-tap.sh targeted ranges; ids files; PROJECT.md; 57 records).
**Pattern extraction date:** 2026-12-08
**Tracked-source gate:** all named analogs verified with `git ls-files --` (tracked source, no mirror paths).
