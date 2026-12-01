---
phase: 31-a-conforming-core-and-its-metadata
verified: 2026-12-01T08:36:00Z
status: passed
score: 14/14 must-haves verified
covered_files: [".planning/REQUIREMENTS.md", ".planning/ROADMAP.md", ".planning/ops/GUARDRAILS-v0.7.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-01-PLAN.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-01-SUMMARY.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-02-PLAN.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-02-SUMMARY.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-03-PLAN.md", ".planning/phases/31-a-conforming-core-and-its-metadata/31-03-SUMMARY.md", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/libretro-abi-shape.ids", "data/expected/libretro-import-denies.ids", "data/expected/libretro-imports.ids", "data/expected/libretro-input.ids", "data/expected/libretro-log-levels.ids", "data/expected/libretro-symbols.ids", "data/expected/rights.ids", "data/expected/tests/runner-process.ids", "data/rights/core-info-strings.json", "data/rights/libretro-core-info.json", "docs/RIGHTS.md", "host/CMakeLists.txt", "host/libretro/ivs_libretro.c", "host/libretro/ivs_libretro.h", "tests/CMakeLists.txt", "tests/ivs_libretro_input.c", "tests/ivs_libretro_probe.c", "tests/ivs_libretro_shape.c", "tests/runner-process-tap.sh", "tools/check/host-symbols.sh", "tools/check/libretro-input.sh", "tools/check/libretro-shape.sh"]
covered_digest: "v4:sha256:a2105845fc7aa767e6af5c4050194861756342e7806ae2e4acfcd45b071301aa"
behavior_unverified: 0
overrides_applied: 0
deferred:
  - truth: "FE-01's `.info` clause — the core information file parsed and compared at gate time"
    addressed_in: "Phase 32"
    evidence: "Phase 32 success criterion (3) \"the `.info`'s keys are committed data, parsed and compared (W26)\" and its exit token `libretro-info keys=<n>/<n> unknown=0`; the boundary is recorded in `31-CONTEXT.md`'s appended resolution 1, in the note under `REQUIREMENTS.md`'s traceability table, and in `GUARDRAILS-v0.7`'s appended note under A13"
  - truth: "FE-01's `retro_serialize*` over IVSN round-trip"
    addressed_in: "Phase 32"
    evidence: "Phase 32 exit token `libretro-state roundtrip=1 determinism=1 cross-build=refused`. Phase 31 lands and exports the three entry points (`retro_serialize_size`, `retro_serialize`, `retro_unserialize`) over `ivs_machine_snapshot_size/_save/_restore`; it prints no round-trip token"
---

# Phase 31: A Conforming Core and Its Metadata Verification Report

**Phase Goal:** A `MODULE` target over the unchanged static core with the whole `retro_*` surface, a
project-authored ABI declaration, the export/import/shape pins, the 31-bit input mapping, and the
`.info` under test.
**Requirement:** FE-01
**Verified:** 2026-12-01T08:36:00Z
**Status:** passed
**Re-verification:** No — initial verification
**Tree:** `4736853a77d81b60b90db0d3a9f5e41edaa8bcb1`; phase start commit `88706f83`
**Gate:** `sh tools/gate.sh` → `gate: PASS`, exit 0, `gate-time total=122`, run once at this tree and
saved to `/tmp/ivs31/gate-sh.log`. Every figure below is read from that run or recomputed from the
committed file it names. The Ubuntu 24.04 container leg is **cited, not re-run**: `31-REVIEW-FIX.md`
records `sh tools/gate-linux.sh → gate: PASS … cc=GNU … tests-expected=5144`, 11m46s, at `1b994667`
(the commit that added the crt's profiling stub to the import allowlist) and the re-run after
`a129b14e`; both are ancestors of HEAD.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence (the command whose output proves it) |
|---|-------|--------|-----------------------------------------------|
| 1 | A conforming core exists as a `MODULE` over the **unchanged** static core, with `PREFIX ""`, an explicit platform `SUFFIX` and **no install rule** | ✓ VERIFIED | `grep -n install host/CMakeLists.txt \| grep -v '^[0-9]*:#'` → empty; `host/CMakeLists.txt:87` `add_library(ivs_retro_libretro MODULE …)` and `:95-99` the properties. `git rev-parse 88706f83:core` = `git rev-parse HEAD:core` = `82fb2f380e3b89228d1e458a32139d6740fdb201`; `git status --porcelain -- core/` → 0 lines |
| 2 | The module is a non-member: `pkg-install-files=11`, `binaries-listed=0` unmoved (I16) | ✓ VERIFIED | `grep -vc '^#' data/expected/pkg-install-files.ids` → `11`; gate pass line carries `binaries-listed=0` and `manifests=11` on both the `dev` and `release` lines |
| 3 | The 25 `retro_*` entry points are declared in ONE project-authored header that vendors nothing and copies no constant table | ✓ VERIFIED | `for n in $(awk '!/^#/ && NF {print $1}' data/expected/libretro-symbols.ids); do grep -q "$n" host/libretro/ivs_libretro.h; done` → all 25 declared; `grep -rn 'libretro.h\|#include <libretro' host/libretro/` → only the project's own `"libretro/ivs_libretro.h"`; 40 `#define`s, each under its own stated reason (the one without a trailing comment, `IVS_RETRO_API_VERSION` at `:51`, carries a three-line block at `:46-50`); 6 struct tags, all `ivs_retro_*` |
| 4 | The export set is generated from `data/expected/libretro-symbols.ids` by the linker and compared in **both** directions, both directions proved **live on this ids file** | ✓ VERIFIED | `host/CMakeLists.txt:83-121` generates the list (`-exported_symbols_list` / `--version-script … local: *`). Re-run by hand on a freshly built `dev` module: `sh tools/check/host-symbols.sh --allow-prefix __asan_ --allow-prefix __ubsan_ --allow-prefix __sanitizer_ $(--deny rows) <module> symbols.ids imports.ids` → `-- host-symbols pass exported=25 imports=0`, exit 0; on a copy with `ivs_not_defined` appended → `-- FAIL host-symbols-missing: ivs_not_defined`; on a copy missing `retro_api_version` → `-- FAIL host-symbols-extra: retro_api_version`. `nm -gU <module>` → 25 `retro_*` names |
| 5 | `data/expected/libretro-imports.ids` bounds the module's undefined names; the list is a union across the two gate platforms and only ever subtracted; `outside=0` | ✓ VERIFIED | `awk '!/^#/ && NF' data/expected/libretro-imports.ids \| wc -l` → `15`; the fresh-artifact run above prints `imports=0` (the checker's disallowed count); the file's header names `open`, `openat`, `opendir`, `readdir`, `socket`, `connect`, `getenv`, `clock_gettime`, `time`, `system`, `popen` as refused and `data/expected/libretro-import-denies.ids` (11 rows) is the deny set WR-06 added, passed as `--deny` so a name in both lists is refused even when listed |
| 6 | `data/expected/libretro-abi-shape.ids` pins sizes, offsets and enum values; the shape case prints the same rows **from the header**; the comparison is both directions plus a whole-file sha **last**; a swapped pair is refused; the shape pin and the export pin read **different files** | ✓ VERIFIED | `tests/ivs_libretro_shape` prints `-- libretro-shape rows=61 pointer=8` and 61 rows computed from `sizeof`/`offsetof`/the header's constants; `sh tools/check/libretro-shape.sh tests/ivs_libretro_shape` → `-- libretro-abi-shape 61/61`, exit 0. **Live swap, run by hand:** two values swapped → `-- FAIL libretro-abi-shape-stale: ivs_retro_system_av_info (printed 40, expected 32)`, `… ivs_retro_system_info (printed 32, expected 40)`, `-- FAIL libretro-abi-shape-file: …`, exit 1; the same fixture swapped back → `-- libretro-abi-shape 61/61`, exit 0. Different files: `git rev-parse HEAD:data/expected/libretro-symbols.ids` = `433fb9ff…` vs `HEAD:data/expected/libretro-abi-shape.ids` = `c8b7de4a…`; `grep -n 'ids\|fopen' tests/ivs_libretro_shape.c` → the probe opens no ids file |
| 7 | `data/expected/libretro-input.ids` is **total** over the 31 bits of `input-bits.ids`; `mapped + unmapped = 31` is printed; a bit that is neither is refused by name; the adapter's table is **generated at build time from the same file** | ✓ VERIFIED | `sh tools/check/libretro-input.sh` → `-- libretro-input mapped=31/31 unmapped=0 total=31`. **Refusals run by hand:** a blank third column → `-- FAIL libretro-input-blank: IVS_CTRL_KEY_1/state`, exit 1; `joypad:7:B` → `-- FAIL libretro-input-unreachable: IVS_CTRL_KEY_1 (port 7 is outside 0..3, the words the artifact reads)`, exit 1; a deleted row → `-- FAIL libretro-input-missing: IVS_CTRL_KEY_1`, exit 1; a duplicated row → `libretro-input-duplicate` (committed stand-in `8d14c31a`). `host/CMakeLists.txt:125-240` generates `ivs_libretro_bindings.inc` from the ids file and `FATAL_ERROR`s on the same two ranges |
| 8 | The module dlopens and delivers a frame through its **own** entry points, and a frame of nothing cannot pass | ✓ VERIFIED | `tests/ivs_libretro_probe <module> <sys-with-exec.bin-and-no-grom.bin> lamp-tone.ivsc` run by hand on a freshly built module → `LOG: ivs: grom.bin absent: substituted a 2048-byte zero GROM …`, `-- libretro-load rc=1 ms=0`, `LOG: ivs: retro_load_game refused: a game is already loaded; unload it first`, `-- libretro-levels grom=2 refuse=3`, `-- libretro-frame frames=2 audio=1602 api=1 reload=0 distinct=2`, exit 0. The verdict is computed before anything else is compared and requires `api==1`, `frames>=2`, `null_frames==0`, `distinct>=2`, `reload==0`; the probe resolves all 25 names with `dlsym` and links no core |
| 9 | The pin cases ride the **existing** `runner-process` suite as new ids and each writes ONE `# -- <token>` TAP comment, every figure counted from a named file or the artifact | ✓ VERIFIED | `grep -E '^(ok\|not ok).*libretro' build/gate/dev/runner-process.txt` → 9 ids, all `ok`; `grep -h '^# -- libretro' build/gate/dev/runner-process.txt` → 5 token lines (abi, imports, shape, frame, input), identical on the `release` preset. No new step: the gate pass line carries `steps=38/38` |
| 10 | Every new check ships the check, a **committed** stand-in that shows it can fail, and a liveness guard; every judge stand-in is judged by the **complete token set** rule | ✓ VERIFIED | Three `judge` ids in the TAP file (`runner-process.judge.libretro-symbols`, `-shape-stale`, `-input-gap`) all `ok`; `tests/runner-process-tap.sh` passes each stand-in through `self_control_run` with an explicit two-token declared set (e.g. `'libretro-abi-shape-stale libretro-abi-shape-file'`) and refuses a differing finding set in either direction. The exports pin's stand-ins are the two `host-symbols.sh` directions **re-run on scratch copies of the new ids file** inside the case, not inherited from the shim's |
| 11 | `FE-01` leaves `Pending` for `Complete` in the **same commit** that lands its three registry rows under two new gate names; `gates` `169 → 171` and `lines` `499 → 502`, recomputed | ✓ VERIFIED | `git log --oneline -1 88706f83..HEAD -- data/expected/important-gates.ids` = `git log --oneline -1 88706f83..HEAD -- .planning/REQUIREMENTS.md`'s FE-01 `Complete` landing = `1797de85`; `grep -n 'libretro-' data/expected/important-gates.ids` → `libretro-abi mutant runner-process.judge.libretro-symbols FE-01`, `libretro-abi mutant runner-process.judge.libretro-shape-stale FE-01`, `libretro-input mutant runner-process.judge.libretro-input-gap FE-01`; `awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print ng, n }' data/expected/important-gates.ids` → `171 502`, equal to `cat data/expected/important-gates-count.ids` |
| 12 | The eleven toy registries, the ten toy count files, the count-stale `EXPECT` and the two toy requirement records move in the same commit, each recomputed, and the `EXPECT` difference stays **1** | ✓ VERIFIED | `find tools/check/controls -path '*data/expected/important-gates.ids' \| wc -l` → `11`; `… important-gates-count.ids` → `10`; `grep -rl FE-01 tools/check/controls/*/…/REQUIREMENTS.md` → 2 records; `grep -c FE-01` over the eleven registries → 11 rows. `awk … tools/check/controls/_good/tree/data/expected/important-gates.ids` → `gates=60 lines=64` (the header's `59/63 → 60/64`); `cat tools/check/controls/important-gates-count-stale/EXPECT` → `FAIL important-gates-count-stale: lines (printed 63, expected 64)`, difference **1** |
| 13 | `data/rights/libretro-core-info.json` lands **before** the artifact it governs, with `disposition: cleared`, `taken: "nothing"`, `basis: D-78` and an **empty** token array; its `docs/RIGHTS.md` row is keyed on the row's `item` phrase and carries no claim word | ✓ VERIFIED | `cat data/rights/libretro-core-info.json` → all five fields as stated, `"tokens": []`; `grep -n 'frontend core information' docs/RIGHTS.md` → line 48, the `item` phrase as the key; `grep -o -iE 'supports\|compatible\|passes\|accurate\|verified\|runs\|plays\|playable\|looks\|sounds'` on that line → empty. `find . -name '*.info' -not -path './build/*'` → empty, so the row precedes the artifact; `awk '!/^#/ && NF' data/expected/rights.ids \| wc -l` → `22`, gate pass line `rights=22 rights-cleared=2` |
| 14 | The phase's exit line prints **as written**, assembled from the gate's own TAP files, every figure re-counted | ✓ VERIFIED | `grep -h '^# -- libretro' build/gate/dev/runner-process.txt` → `exported=25/25 extra=0 missing=0`, `allowed=15 outside=0`, `libretro-abi-shape 61/61`, `libretro-input mapped=31/31 unmapped=0` (identical on `release`). Re-counted independently from the committed files: symbols `25`, imports `15`, shape `61`, bits `31`; and from a freshly built artifact: 25 exported `retro_*` names, `-- host-symbols pass exported=25 imports=0` |

**Score:** 14/14 truths verified (0 present, behavior-unverified)

### Prohibitions (the must-NOT block)

| # | Prohibition | Status | Evidence |
|---|---|---|---|
| P1 | No new gate step, control directory, fault or golden (I15) | ✓ HELD | Gate pass line: `steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 handoffs=9 claims=29 provisional=28`; `git diff --stat 88706f83..HEAD -- data/golden` → empty; every `tools/check/controls` change is a **modified** toy mirror, no new directory |
| P2 | No vendored `libretro.h`, no copied constant table, no `docs/formats/` page, no real-RetroArch lane (R17) | ✓ HELD | `git diff --name-status 88706f83..HEAD` → no `docs/formats/` entry, no vendored header; the declaration's constants are `#define`s with stated reasons |
| P3 | No edit under `core/` (R9) | ✓ HELD | `git rev-parse 88706f83:core` = `git rev-parse HEAD:core`; `git status --porcelain -- core/` → empty; no `core/` path in the phase diff |
| P4 | No install rule, no release asset, no `pkg-install-files.ids` row, no `data/profiles/` file (I16, I12) | ✓ HELD | `grep -n install host/CMakeLists.txt \| grep -v '^#'` → empty; `pkg-install-files.ids` → 11; no `data/profiles/` entry in the diff |
| P5 | No claim minted (W14′/R12); no tag, digest, snapshot literal or golden moved; every artifact tier `none` | ✓ HELD | `git diff --stat 88706f83..HEAD -- data/claims.json data/discrepancies.json data/expected/claims.ids` → empty; gate `claims=29 provisional=28 tags=10 tiers=8` unmoved |
| P6 | No scratch path, home path or absolute user path in any record, comment, commit message or verify (W28) | ✓ HELD | `git log --format='%s%n%b' 88706f83..HEAD \| grep -E '/Users/\|/home/\|/tmp/\|~/'` → empty; the gate's `hygiene` step passed with `hygiene-files=3348 waived=0` |
| P7 | No relative `HEAD~N` range in a verify (R6) | ✓ HELD | The only `HEAD~` occurrences in the phase's records are the prohibition's own text in the three PLAN files; every range in a SUMMARY names a captured sha |

### Deferred Items

Items named by the phase goal or by FE-01's sentence that are not this phase's, each with the later
phase that owns them and the token that will evidence them.

| # | Item | Addressed In | Evidence |
|---|------|-------------|----------|
| 1 | FE-01's `.info` clause — the core information file parsed and compared at gate time | Phase 32 | Phase 32 success criterion (3) "the `.info`'s keys are committed data, parsed and compared (W26)" and exit token `libretro-info keys=<n>/<n> unknown=0`. Boundary recorded in `31-CONTEXT.md`'s appended resolution 1, in the note under `REQUIREMENTS.md`'s traceability table, and in `GUARDRAILS-v0.7`'s appended note under A13 |
| 2 | FE-01's `retro_serialize*` over IVSN **round-trip** | Phase 32 | Phase 32 exit token `libretro-state roundtrip=1 determinism=1 cross-build=refused`. The three entry points exist, are exported and are implemented over `ivs_machine_snapshot_size/_save/_restore` (`host/libretro/ivs_libretro.c:777-823`); no round-trip token is printed here |

### Required Artifacts

All twelve artifacts named by the three plans exist, are substantive and are wired. Each was read, not
merely stat-ed.

| Artifact | Expected | Exists | Substantive | Wired | Status |
|---|---|---|---|---|---|
| `host/libretro/ivs_libretro.h` | the project-authored 25-entry declaration and its constants | ✓ | ✓ 40 `#define`s each with a stated reason; 6 `ivs_retro_*` structs | ✓ all 25 names defined in `ivs_libretro.c`, 25 exported by the built module | ✓ VERIFIED |
| `host/libretro/ivs_libretro.c` | the adapter over the static core | ✓ | ✓ no debt marker, no `TODO`, no stub; the two `return NULL` sites are `retro_get_memory_data`'s documented final answer for the four memory ids | ✓ the `MODULE`'s only source; every entry point reached by the probe | ✓ VERIFIED |
| `host/CMakeLists.txt` | the `MODULE` target, its export-list generation and its input-table generation | ✓ | ✓ `add_library(… MODULE …)` at `:87`, export generation `:83-121`, bindings generation `:125-240` with `FATAL_ERROR`s | ✓ the generated `build/dev/host/ivs_libretro_bindings.inc` and `libretro-exports.txt` both exist | ✓ VERIFIED |
| `data/expected/libretro-symbols.ids` | 25 names | ✓ | ✓ 25 data rows | ✓ read by the linker **and** by `host-symbols.sh` | ✓ VERIFIED |
| `data/expected/libretro-imports.ids` | the import allowlist | ✓ | ✓ 15 rows, each with a reason naming its platform | ✓ subtracted by `host-symbols.sh` | ✓ VERIFIED |
| `data/expected/libretro-import-denies.ids` | the deny set (WR-06) | ✓ | ✓ 11 rows | ✓ passed as `--deny` by the export case, which refuses a missing or empty deny file | ✓ VERIFIED |
| `data/expected/libretro-abi-shape.ids` | the shape rows | ✓ | ✓ 61 rows | ✓ compared by `libretro-shape.sh`; frozen rule honoured by an appended note carrying the old values (CR-02) | ✓ VERIFIED |
| `data/expected/libretro-input.ids` | one row per controller bit | ✓ | ✓ 31 rows, all `mapped` | ✓ the generator reads the same file | ✓ VERIFIED |
| `data/expected/libretro-log-levels.ids` | the interface's log-level numbering (CR-02) | ✓ | ✓ the whole enum, 4 rows | ✓ read twice by `runner-process` and compared to the level the module actually delivered | ✓ VERIFIED |
| `tools/check/libretro-shape.sh` | the shape comparison | ✓ | ✓ both directions, cell by cell, sha last, pointer-width refusal | ✓ called by `runner-process.libretro.shape` and its judge stand-in | ✓ VERIFIED |
| `tools/check/libretro-input.sh` | the totality comparison | ✓ | ✓ both directions plus blank/duplicate/unreachable refusals | ✓ called by `runner-process.libretro.input` and its judge stand-in | ✓ VERIFIED |
| `tests/ivs_libretro_probe.c`, `tests/ivs_libretro_shape.c`, `tests/ivs_libretro_input.c` | the probe, the shape printer, the binding case | ✓ | ✓ the probe resolves 25 names and enforces five guards before its verdict; the shape printer computes from the header; the binding case presses 39 inputs | ✓ all three registered in `tests/CMakeLists.txt` and driven as `$<TARGET_FILE:…>` arguments, never an environment variable | ✓ VERIFIED |

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `data/expected/libretro-symbols.ids` | `host/CMakeLists.txt` | one contract read twice | ✓ WIRED | the linker generates the export list from the file (`:83-121`) and `host-symbols.sh` compares the artifact against the same file; proved live in both directions by hand |
| `host/libretro/ivs_libretro.h` | `data/expected/libretro-abi-shape.ids` | `tests/ivs_libretro_shape` prints `sizeof`/`offsetof`/enum values from the header | ✓ WIRED | the probe reads no ids file, so the comparison is not self-referential; a swapped pair is refused and the restored copy passes |
| `data/expected/libretro-input.ids` | `host/libretro/ivs_libretro.c` | the mapping table is GENERATED at build time | ✓ WIRED | `ivs_libretro_bindings.inc` is generated from the same file; `libretro-input-bindings rows=31 probes=39 ok=39` compares the artifact's own table length to the file's `mapped` count |
| `tests/ivs_libretro_probe.c` | the built module | `dlopen`, no link against `ivs_core` | ✓ WIRED | all 25 entries resolved with `dlsym`; the case receives `$<TARGET_FILE:ivs_retro_libretro>`, a target path and never an environment variable |
| `.planning/REQUIREMENTS.md` | `data/expected/important-gates.ids` | the accepted set is DERIVED from the traceability table's `Complete` rows | ✓ WIRED | `FE-01` `Complete` and the three `FE-01` registry rows landed in the same commit `1797de85`; the step refuses `important-gates-unknown-id` and `important-gates-complete-uncovered` |
| `data/expected/important-gates.ids` | the eleven toy mirrors | one toy line per tree, each recomputed | ✓ WIRED | 11 registries carry 11 `FE-01` rows; `_good` recomputes to `gates=60 lines=64` |
| `data/rights/libretro-core-info.json` | `docs/RIGHTS.md` | the `manifests` step refuses a ledger row the page does not name and a page row with no ledger row | ✓ WIRED | the page row is keyed on the row's `item` phrase; gate `rights=22 rights-cleared=2` |
| `build/gate/<preset>/runner-process.txt` | the phase's exit line | the four `# --` token lines the cases write | ✓ WIRED | the five token lines are present and identical on both presets; every figure re-counted from the file it names |

### Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| the module's video callback | the frame buffer handed to `retro_set_video_refresh` | `ivs_machine_run_frame` → `lr_deliver_video` → the exported frame | ✓ `distinct=2` different pixel words over the run, read through the frontend's own pointer | ✓ FLOWING |
| the module's audio callback | the sample batch | `ivs_machine_run_frame`'s audio bytes → `lr_deliver_audio` | ✓ `audio=1602` frames reached the frontend | ✓ FLOWING |
| the input table | the 31-bit controller word | the generated `ivs_libretro_bindings.inc` from `libretro-input.ids`, read by `lr_sample_input`/`lr_disc_word` | ✓ 39 probes each named exactly one bit; the artifact's table length equals the file's `mapped` count | ✓ FLOWING |
| the firmware paths | `exec.bin` / `grom.bin` under the frontend's system directory | the frontend's `RETRO_ENVIRONMENT_GET_SYSTEM_DIRECTORY`, joined with `snprintf` | ✓ `exec.bin` loaded (`rc=1`), the absent `grom.bin` substituted and logged by name at the committed `warn` level | ✓ FLOWING |
| `retro_get_system_info`'s version string | the version the module reports | a `target_compile_definitions` value derived from the build | ✓ a build-derived value, not a literal (T-31-06) | ✓ FLOWING |

### Behavioral Spot-Checks

Run in this verification's own process, against a freshly configured and built `dev` module in a scratch
build directory, so none of these figures is quoted from a SUMMARY.

| Behavior | Command | Result | Status |
|---|---|---|---|
| the artifact exports exactly the committed 25 names | `sh tools/check/host-symbols.sh <flags> <module> symbols.ids imports.ids` | `-- host-symbols pass exported=25 imports=0`, exit 0 | ✓ PASS |
| a listed name the artifact does not export is named | same, on a copy with `ivs_not_defined` appended | `-- FAIL host-symbols-missing: ivs_not_defined` | ✓ PASS |
| an export the list does not carry is named | same, on a copy missing `retro_api_version` | `-- FAIL host-symbols-extra: retro_api_version` | ✓ PASS |
| the shape pin refuses a swapped pair and passes it swapped back | `sh tools/check/libretro-shape.sh tests/ivs_libretro_shape <swapped>` then `<restored>` | exit 1 with two `libretro-abi-shape-stale` rows plus `libretro-abi-shape-file`; then `-- libretro-abi-shape 61/61`, exit 0 | ✓ PASS |
| the input table is total and blank/unreachable/missing rows are named | `sh tools/check/libretro-input.sh` on the committed table and on three edited copies | `mapped=31/31 unmapped=0 total=31`; then `libretro-input-blank`, `libretro-input-unreachable (port 7 is outside 0..3 …)`, `libretro-input-missing` | ✓ PASS |
| the module dlopens, loads, refuses a second load, and delivers two distinct frames | `tests/ivs_libretro_probe <module> <sys> lamp-tone.ivsc` | `-- libretro-frame frames=2 audio=1602 api=1 reload=0 distinct=2`, `-- libretro-levels grom=2 refuse=3`, exit 0 | ✓ PASS |
| the binding case presses every row | `tests/ivs_libretro_input` | `-- libretro-input-bindings rows=31 probes=39 ok=39`, exit 0 | ✓ PASS |
| the whole gate | `sh tools/gate.sh` (once) | `gate: PASS steps=38/38 controls=420/420 … tests-expected=5144 tests-executed=5138 tests-skipped=6 tests-missing=0`, exit 0, `gate-time total=122` | ✓ PASS |

### Probe Execution

No `scripts/*/tests/probe-*.sh` exists in this tree and the phase declares none, so this section is
not applicable. The phase's runnable checks are the `runner-process` cases and the two checkers, all
exercised above.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| FE-01 | 31-01, 31-02, 31-03 | a conforming libretro core as a build-only `MODULE` over the unchanged static core: the `retro_*` surface, a project-authored ABI declaration, the export set checked in both directions, the import set bounded, the ABI shape pinned and compared, the 31 controller bits mapped or declared, `retro_serialize*` over IVSN, and the `.info` parsed and compared at gate time; non-installed and non-shipped | ✓ SATISFIED for the clauses this phase evidences; 2 clauses deferred (below) | `libretro-abi exported=25/25 extra=0 missing=0 libretro-imports allowed=15 outside=0 libretro-abi-shape 61/61 libretro-input mapped=31/31 unmapped=0`, `gates=171 lines=502`, `rights=22 rights-cleared=2`, `pkg-install-files=11`, `binaries-listed=0` — all re-derived at `4736853a` |

**Which part of FE-01's sentence this phase evidences, and which part Phase 32 will.**

Evidenced here, each by a printed figure re-derived above: the build-only `MODULE` over the unchanged
static core (P3, truth 1); the whole `retro_*` surface, 25 names (truths 3, 4); the project-authored ABI
declaration with no vendored header and no copied constant table (truth 3, P2); the export set checked
in both directions from a committed ids file (truth 4); the import set bounded (truth 5); the ABI shape
pinned in a second file and compared by a case (truth 6); the 31 controller bits each mapped or declared
`unmapped: <reason>` (truth 7); non-installed and non-shipped, `pkg-install-files=11` and
`binaries-listed=0` unmoved (truth 2). The three `retro_serialize*` entry points are **present, exported
and implemented** over the core's IVSN snapshot API, but no round-trip is evidenced by a token here.

Phase 32's, by recorded boundary resolution and by Phase 32's own exit line: the `.info` **parsed and
compared at gate time** — no `.info` file exists in this tree, and the token is
`libretro-info keys=<n>/<n> unknown=0` — and the `retro_serialize*` **round-trip**, token
`libretro-state roundtrip=1 determinism=1 cross-build=refused`. Phase 31 lands the rights row
`data/rights/libretro-core-info.json` that the `.info` will need, before the artifact, so the rights
record precedes the bytes it governs.

So FE-01's `Complete` means **complete for the clauses this phase evidences**, with the two remaining
clauses' ownership named rather than implied: in `REQUIREMENTS.md`'s evidence cell, in an appended note
directly under the traceability table, in `31-CONTEXT.md`'s appended resolution 1, and in
`GUARDRAILS-v0.7`'s appended note under A13. It does **not** mean every clause of FE-01's sentence is
evidenced by this phase's tokens. A reader who takes the traceability row without its note would
over-read it; a reader who follows the note gets the exact split. Judged honest-with-a-recorded-narrowing,
and the narrowing is the planner's recorded boundary resolution, not a silent omission.

**Orphaned requirements:** none. `REQUIREMENTS.md`'s traceability table maps exactly one requirement to
Phase 31 (`FE-01`), and all three plans declare `requirements: [FE-01]`.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | `TBD` / `FIXME` / `XXX` debt markers in any phase-modified file | none found | `grep -nE 'TBD\|FIXME\|XXX'` over `host/libretro/*`, `tests/ivs_libretro_*.c`, `tools/check/libretro-*.sh` → no hits (the two `XXXXXX` hits are `mktemp` templates) |
| — | — | `TODO` / `HACK` / `PLACEHOLDER`, "not yet implemented", "coming soon" | none found | same scan → no hits |
| `host/libretro/ivs_libretro.c` | 1060-1071 | `retro_get_memory_data` returns `NULL` on both arms | ℹ️ Info, not a stub | The comment states it is the final answer for the four recognised ids (the core owns its memory, no battery, no aliased region) and `retro_get_memory_size` returns 0 to match. The review recorded the collapsed branch as IN-04 and left it as recorded |
| `host/libretro/ivs_libretro.c` | 819-831 | `retro_cheat_reset` / `retro_cheat_set` only log a named refusal | ℹ️ Info, not a stub | `no_cheat_engine: this core has no cheat engine` is a named refusal, which is what the header promises; it is one of the 25 names and is exported |
| — | — | hardcoded empty props / `return Response.json([])`-style stubs | none found | no UI in this phase; every delivered value traces to the core in the Level-4 table |

### Observations that do not change the verdict

Recorded because they are the places a later reader could be misled, and because none of them is a
Phase 31 gap.

1. **`mapped=31` is printed but not asserted by any case.** `libretro-input.sh` requires
   `mapped + unmapped = 31` and refuses a blank, duplicate, missing or unreachable row — all four
   proved live above — but it does not require `mapped` to be 31, because `unmapped: <reason>` is a
   real state I17 requires to exist. A table declaring all 31 bits `unmapped: not-decided` would print
   `-- libretro-input mapped=0/31 unmapped=31 total=31` and exit 0 (measured), and
   `libretro-input-bindings` would print `rows=0 probes=0 ok=0`, which its `ok == probes` rule accepts.
   The distinguishing figure is the printed `mapped=31/31`, which this tree does print and which FE-01's
   evidence line quotes. The must-have as written ("every bit is `mapped` **or** `unmapped: <reason>`")
   is satisfied either way; a case pinning `mapped=31` would make the figure regression-proof rather
   than merely measured.
2. **Phase 32's roadmap success criterion (2) still claims the input table.** `ROADMAP.md`'s Phase 32
   block lists "(2) the 31 controller bits are mapped or declared `unmapped: <reason>` (I17)" while
   `31-CONTEXT.md`'s appended resolution 2 and the appended note under `GUARDRAILS-v0.7`'s A13 row both
   settle that the table and its case are Phase 31's. `31-CONTEXT.md` itself named this exact risk
   ("two phases would each claim the same file, and the second would silently re-pin the first"). The
   A13 row and the CONTEXT were reconciled; Phase 32's success-criterion list was not. Phase 31 did land
   the table, so this is a record defect in Phase 32's block, not a Phase 31 gap.
3. **The log-level numbering has a structural ceiling.** CR-02 could not be caught by the shape pin
   because both sides of that comparison are `host/libretro/ivs_libretro.h`, and R17 forbids vendoring
   the interface's own header. The fix adds a second, independent statement of the numbering
   (`data/expected/libretro-log-levels.ids`) and compares it against the level the module **actually
   delivers** (`-- libretro-levels grom=2 refuse=3`, measured above). A single-sided error is now caught;
   a coordinated error in both the header and the committed numbering file is not, and cannot be without
   the vendored header the project refuses. This limit is stated in `31-REVIEW.md` and in the appended
   note on the shape pin.

### Human Verification Required

None. Every truth in this phase resolves to a printed figure produced by a committed check, a committed
case or the artifact itself, and each of the seven judgement-critical behaviours was re-run in this
verification's own process rather than quoted. The real-RetroArch session, the only item in this area
that a tool cannot judge, is a handoff row (`H30-1`) that belongs to Phase 33 and is not a Phase 31 exit
criterion; `handoffs=9` is unmoved here.

### The three Critical adapter defects, and what they say about the phase's evidence

The phase shipped three Critical defects that no automated case caught before the code review. The
question is whether that is a gap in the phase's evidence or an honestly recorded and now-closed gap.
It is **both, and the record says so**: the plan's must-have set was satisfied while the goal still had
three Critical defects, which means the must-have set was under-specified against the goal; and every
one of the three is now closed by a committed case or stand-in that can fail, with its proof commit.

- **CR-01 (the disc predicate collapsed both axis classes).** Root cause, reported separately as WR-01:
  no case in the phase ever **pressed a control**. The plan's input must-have asked for *totality* —
  every bit mapped or declared, `mapped + unmapped = 31` — and totality is satisfiable without the
  artifact ever reading the table. Closed by `tests/ivs_libretro_input.c`, the first case in the phase
  that presses anything: `rows=31 probes=39 ok=39`, with the four axis rows probed three times each and
  the case **failed on the unfixed predicate** with eight disagreements (recorded in
  `31-REVIEW-FIX.md`), so it is not a case that can only pass.
- **CR-02 (the log-level enum was off by one).** The shape pin cannot see a wrong constant value, only
  drift between the header and the pin, because both sides are the same header. Closed by committing the
  interface's numbering as data (`data/expected/libretro-log-levels.ids`) and comparing the level the
  module **actually delivers** against it in two places — the `warn` level of the grom substitution and
  the `error` level of a named refusal. The shape pin's two wrong rows were corrected under an appended
  dated note carrying the old values, honouring the file's own frozen rule.
- **CR-03 (a second `retro_load_game` killed the loaded game).** No case ever loaded twice. Closed by the
  probe's second load and its `reload == 0` + `frames >= 2` pair, which is deliberately two guards: a
  module that cleared `loaded` on the refused load would print `reload=0` and deliver no second frame,
  so the frame count is what refuses the broken artifact.

So: the gap in the phase's evidence was real and structural (the must-haves pinned *names, shapes and
totals* and not *behaviour*), it is honestly recorded in `31-REVIEW.md`, `31-REVIEW-FIX.md` and
`STATE.md`, and it is now closed with cases whose ability to fail is itself demonstrated. What remains
is the recorded structural ceiling in observation 3 above. This does not make the phase's goal
unachieved at this tree: all three defects are fixed and evidenced, and the gate is green.

### Gaps Summary

No gaps. Every roadmap success criterion, every merged must-have truth and every prohibition resolves to
VERIFIED or HELD at `4736853a`, each with a command whose output was re-derived in this verification
rather than quoted. Two clauses of FE-01's sentence are Phase 32's by recorded boundary resolution and
are listed under Deferred Items with the tokens that will evidence them.

Two things a reader must not take from this report. First, **the phase did not land inside its price**:
its measured cost is 3.94 hosted cpu-s (1.31 + 2.61 + 0.02) against a frozen 1.63, which takes the
milestone to 8.56 of a 5.6 ceiling (152.9 %, room −2.96). That is a recorded decision, worded
`lever-required` in `ROADMAP.md` and `STATE.md`, and it is not a verification gap — but it is also not a
pass. Second, **the 14/14 score certifies the must-have set as planned plus the review's additions**; it
does not certify that the must-have set was adequate on the day the plans were written, and the three
Critical defects are the evidence that it was not.

---

_Verified: 2026-12-01T08:36:00Z_
_Verifier: Claude (gsd-verifier)_
