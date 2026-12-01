---
phase: 31-a-conforming-core-and-its-metadata
plan: 01
subsystem: host
tags: [libretro, module, abi-shape, w24, i17, i15, i16, r9, r17, t-31-01, t-31-02, t-31-03, t-31-07,
       fe-01, a12-first-third, cost-lever]

# Dependency graph
requires:
  - phase: 30-the-owed-first-phase
    provides: the opening commit's recomputed counts (gates=169 lines=499, steps=38, controls=420,
      faults=238, goldens=29, prefix-files=11, handoffs=9) and the Phase 30 checkpoint's
      `lever-required` word, which is why this plan prices from its own start commit
  - phase: 15-01 / 15-02 (the host shim)
    provides: the export-list generation idiom, the project-authored declaration idiom, the
      dlopen-without-linking-the-core harness shape and tools/check/host-symbols.sh, all reused
      rather than re-derived
provides:
  - host/libretro/ivs_libretro.h — the project-authored 25-entry declaration, six structs, 38 constants
  - host/libretro/ivs_libretro.c — the adapter over the UNCHANGED static core, one frame per retro_run
  - the `ivs_retro_libretro` MODULE target with its export list generated from a committed ids file
  - data/expected/libretro-symbols.ids (25), libretro-imports.ids (12), libretro-abi-shape.ids (61),
    libretro-input.ids (31)
  - tools/check/libretro-shape.sh and tools/check/libretro-input.sh, both non-gate-step checkers
  - tests/ivs_libretro_probe.c (dlopen + one frame) and tests/ivs_libretro_shape.c (the shape rows)
affects: [31-02 (the four pin cases drive these scripts and this probe), 31-03 (the registry rows, the
          eleven toy mirrors, the rights row and the container gate), 32 (the system-directory reader
          makes the firmware read total and refusing)]

actuals:
  tokens: 36498    # chars/4 over the realized diff: 115,086 committed code + 8,171 records + this 22,735-byte
                   # SUMMARY = 145,992 chars
  tasks: 3
  commits: 5       # three task commits, the measured cost lever, and the records commit
  plan_head_before: 8ae8b6e7fcad436bcf2e011af9d9280a30a033e5
  plan_head_after: the records commit that carries this file (a commit cannot name its own sha)

tech-stack:
  added: []
  patterns:
    - "one contract file, read twice by two different programs: the linker generates the export list
      from data/expected/libretro-symbols.ids and tools/check/host-symbols.sh compares the built
      artifact against the same file in both directions"
    - "the shape pin's liveness guard is a SEPARATE PROGRAM that prints the header's numbers and never
      reads the pin, so a run that compared a file to itself cannot pass (W24)"
    - "a committed ids file drives a build-time generator AND the case that checks it, so the table the
      artifact uses and the table the case checks are the same bytes (I17)"
    - "a MODULE over the same objects, with the export list generated and no install rule: the absence
      of the install rule IS the non-membership (I16)"
    - "one OBJECT library for the one palette, linked by both host targets, after the duplicate compile
      was measured at 1.60 local cpu-s per dev build"

key-files:
  created:
    - host/libretro/ivs_libretro.h
    - host/libretro/ivs_libretro.c
    - data/expected/libretro-symbols.ids
    - data/expected/libretro-imports.ids
    - data/expected/libretro-abi-shape.ids
    - data/expected/libretro-input.ids
    - tools/check/libretro-shape.sh
    - tools/check/libretro-input.sh
    - tests/ivs_libretro_probe.c
    - tests/ivs_libretro_shape.c
    - .planning/phases/31-a-conforming-core-and-its-metadata/31-01-SUMMARY.md
  modified:
    - host/CMakeLists.txt
    - tests/CMakeLists.txt
    - .planning/ROADMAP.md
    - .planning/STATE.md

decisions:
  - "The disc's sixteen directions are read from the LEFT ANALOG AXIS PAIR with a dead zone of 8192 and
    four ratio classes whose boundaries are the rationals 1/5, 2/3, 3/2 and 5 - within 0.07 degrees of the
    exact 22.5-degree sector boundaries and all integer arithmetic, so the module links no libm and
    computes no angle. A button set cannot express sixteen directions; the twelve keypad keys and the
    three side buttons take fifteen of the sixteen joypad ids and DOWN is the spare."
  - "The shape pin holds 61 rows, not the plan's predicted 55. The field set grew by six constants the
    adapter actually needs and the prediction did not count: IVS_RETRO_DEVICE_ANALOG (the axis class),
    the two analog axis selectors, the analog index, and the two log levels. The count is recomputed
    from the file (`awk '!/^#/ && NF' | wc -l` = 61) and the exit token prints `<m>/<m>` from the file,
    never from the prediction."
  - "The struct sizes are listed LARGEST FIRST. system_info and game_info are both 32 bytes, so a natural
    order would make the plan's own swapped-pair stand-in a no-op: swapping two equal values changes
    nothing, and the stand-in could not fail. Largest first makes the first two rows differ, which is
    what makes the stand-in a real near-miss."
  - "The content path does NOT stat before open. W21/W25's stat-before-open is the SYSTEM-DIRECTORY
    reader's rule and lands with that reader in Phase 32; a $INODE64-mangled Darwin `stat` would put two
    platform spellings in one pin for a limb this phase does not own. The bound on the read (one byte
    above the container maximum) is what replaces it here, and the suite's watchdog judges a blocking
    open as `hung` - a failure, never a pass (T-31-04, accepted and recorded)."
  - "A frontend that refuses SET_PIXEL_FORMAT for XRGB8888 gets a NAMED refusal at retro_load_game, not a
    frame in a format it did not ask for. This project produces XRGB8888 alone, so the alternative would
    be a silent wrong-format delivery."
  - "FE-01 stays `Pending`. It is declared by all three plans of the phase and its discharge is the
    phase's exit line, which needs 31-02's cases and 31-03's registry rows; marking it complete after one
    of three plans would be a status the gate cannot print."
---

# Phase 31 Plan 01: A Conforming Core and Its Metadata Summary

One-liner: **A build-only `MODULE` over the unchanged static core exports exactly the 25 committed names,
imports nothing outside its allowlist, dlopens and delivers one frame, and pins its layout in a second
committed file that a separate program prints and a comparison refuses when a value moves.**

## The retarget checklist, recomputed at this plan's own start commit `8ae8b6e7`

Every figure below was measured before the first edit, with the command shown. None is quoted.

| figure | command | at `8ae8b6e7` |
|---|---|---|
| start commit | `git rev-parse HEAD` | `8ae8b6e7fcad436bcf2e011af9d9280a30a033e5` |
| hosted rows | `awk 'NR>1 && NF' .planning/ci-runs.tsv \| wc -l` | **129** |
| the window | `tail -5 .planning/ci-runs.tsv \| cut -f8\|f10\|f13 \| sort -n \| sed -n 3p` | **build_s 36, gate_s 144, cpu_s 432** |
| registry | the `important-gates.ids` awk in the plan's §1 | **gates=169 lines=499** |
| `prefix-files` | `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` | **11** |
| `handoffs` | `awk '!/^#/ && NF' data/expected/handoffs.ids \| wc -l` | **9** |
| `input-bits` | `awk '!/^#/ && NF' data/expected/input-bits.ids \| wc -l` | **31** |
| `steps` | `cat data/expected/gate-steps/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` | **38** |
| `controls` | `ls tools/check/controls \| awk '$0 != "_good"' \| wc -l` | **420** |
| `faults` | `cat data/expected/faults/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` | **238** |
| `goldens` | `ls data/golden \| wc -l` | **29** |
| `tracked` | `git ls-files \| wc -l` | **3327** |
| `runner-process` ids | `awk '!/^#/ && NF' data/expected/tests/runner-process.ids \| wc -l` | **173** |

The plan's §1 labels the three window commands `cpu_s`, `build_s`, `gate_s` in that order; the file's own
header is `date run_id sha event conclusion queue_s setup_s build_s test_s gate_s total_s ncpu cpu_s`, so
field 8 is `build_s`, field 10 is `gate_s` and field 13 is `cpu_s`. The VALUES agree with `STATE.md`'s
recomputation (`cpu_s 432 build_s 36 gate_s 144`); only the plan's labels were shifted. Recorded rather
than silently relabelled.

## The four counts this plan lands, and the file each is read from

| count | file | before | after | arithmetic, recomputed from the file |
|---|---|---|---|---|
| `libretro-symbols` | `data/expected/libretro-symbols.ids` | absent | **25** | 6 setters + `init`/`deinit`/`api_version` + 2 info getters + 6 run/serialize + 2 cheat + 3 load/unload + `get_region` + 2 memory. The plan's table said "3 cheat"; the interface has two (`retro_cheat_reset`, `retro_cheat_set`) and the TOTAL of 25 is unaffected - the third slot in that row is the `set_controller_port_device` the run/serialize group counts. The number the pin prints is `grep -c . <file>` = 25 |
| `libretro-imports` | `data/expected/libretro-imports.ids` | absent | **12** | `fopen`, `fread`, `fclose`, `ferror`, `malloc`, `realloc`, `free`, `snprintf`, `__snprintf_chk`, `_ITM_deregisterTMCloneTable`, `_ITM_registerTMCloneTable`, `__cxa_finalize`. The plan predicted 12 with a different membership: measured on Darwin the object imports `ferror` (not predicted) and needs no `calloc`, `memcpy`, `strlen` or `abort` (the sanitizer interceptors replace the memory primitives and `memcpy`/`memset` are already in `core-symbols-allow.txt`). The list is a union across the two gate platforms and is only ever subtracted |
| `libretro-abi-shape` | `data/expected/libretro-abi-shape.ids` | absent | **61** | 4 struct sizes + 19 field offsets + 38 constant values. The plan predicted 55; the six extra constants are the axis class, the two analog axis selectors, the analog index and the two log levels (see the decisions) |
| `libretro-input` | `data/expected/libretro-input.ids` | absent | **31** | one row per data row of `data/expected/input-bits.ids` (31); `mapped=31 unmapped=0`, printed as `mapped=31/31 unmapped=0 total=31` |

`tracked` moved **3327 → 3337** (+10 new tracked files: the two adapter sources, the four ids files, the
two checkers and the two probes), counted after the commits with `git ls-files | wc -l`. It is a report,
never a pin.

## What was built, and the printed comparison a stranger can check

**Task 1 — one path end to end** (`a14f0ad4`). `host/CMakeLists.txt` builds `ivs_retro_libretro` as a
`MODULE` over the SAME `ivs_core` / `ivs_refpcm` objects the runner links: `PREFIX ""`, an explicit
platform `SUFFIX`, the linker export list generated from `data/expected/libretro-symbols.ids`
(`-exported_symbols_list` on Apple, `--version-script` with `local: *` elsewhere), `IVS_API` defined for
this target alone, the version string a `target_compile_definitions` value derived from
`core/include/ivs/ivs.h` through `project()`, and no install rule anywhere.

**A names-only pin is NOT an ABI conformance check.** The export pin is the linker's, the shape pin is the
case's, and this plan landed both. The two pins read DIFFERENT files, so a run that compared one of them
to itself cannot pass.

```
$ sh tools/check/host-symbols.sh --allow-prefix __asan_ --allow-prefix __ubsan_ \
    --allow-prefix __sanitizer_ build/dev/host/ivs_retro_libretro.dylib \
    data/expected/libretro-symbols.ids data/expected/libretro-imports.ids
-- host-symbols pass exported=25 imports=0
```
Both export directions were proved LIVE on scratch copies of THIS ids file, not inherited from the shim's
stand-ins: a copy carrying `ivs_not_defined` prints `-- FAIL host-symbols-missing: ivs_not_defined`, and a
copy with `retro_api_version` removed prints `-- FAIL host-symbols-extra: retro_api_version`.

The one-frame case, through the module's own entry points and with no link against the core:

```
$ ivs_libretro_probe <module> <system dir holding exec.bin and NO grom.bin> <lamp-tone.ivsc>
-- libretro-frame frames=1 audio=801 api=1
```
`frames=1` is counted by the probe's own `video_refresh` stub and is required to be at least 1 BEFORE
anything else is compared; the absent `grom.bin` is substituted by a 2048-byte zero GROM made in memory
and LOGGED BY NAME, which the probe checks by formatting the log line and looking for the name.

**Task 2 — the shape pin** (`e7da1363`).

```
$ sh tools/check/libretro-shape.sh build/dev/tests/ivs_libretro_shape
-- libretro-abi-shape 61/61
```
Four scratch copies of the committed file, each refused by its own token: two swapped values
(`libretro-abi-shape-stale: <name> (printed <p>, expected <e>)`), a dropped row (`(no shape row)`), an
added row naming a constant the header does not carry (`(no such field)`), a blank value cell (`(blank)`,
W23). A probe that reports a four-byte pointer is refused as `libretro-abi-shape-pointer: 4` and a FIFO at
the ids path is refused as `libretro-abi-shape-inventory-missing` in under a second, never opened (W21).

**Task 3 — the 31-bit table, total** (`1b93c6bb`).

```
$ sh tools/check/libretro-input.sh
-- libretro-input mapped=31/31 unmapped=0 total=31
```
Five refusals fire by name on scratch copies (`missing`, `extra`, `state`, `noid`, `unmapped-id`) and the
`unmapped:<reason>` branch is proved REACHABLE: a copy with one row declared unmapped and its id column
cleared prints `mapped=30/31 unmapped=1 total=31`, so `unmapped=0` on the real table is a measurement and
not a token that can only print one value (W19). The adapter's binding table is GENERATED from the same
ids file at configure time and the generated block was diffed against the ids file's own names: 31 rows
in, 31 bindings out, same order.

## The gate, under both shells

```
$ sh tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 … faults=238/238 … goldens=29 … prefix-files=11 …
           gates=169 lines=499 … claims=29 provisional=28 … handoffs=9 … tracked=3337
           binaries-listed=0
$ dash tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 …
```
`grep -c '^-- FAIL'` is **0** on both logs, and the two bodies are byte-identical after the four
measurement families (`step-time`, `gate-env`, `gate-cpu`, `gate-time`) are normalised.

**I15 unmoved**: `steps=38`, `faults=238`, `goldens=29`, `controls=420`, `prefix-files=11`,
`handoffs=9`, `claims=29 provisional=28`, `gates=169 lines=499`, `tests-expected=5126` (no case and no
id was added by this plan; 31-02 owns that movement). **I16 unmoved**: `prefix-files=11` and
`binaries-listed=0`.

**R9**: `git status --porcelain -- core/` is empty and `git rev-parse <start>:core` equals
`git rev-parse HEAD:core`. The core gained no callback, no sink and no option bag.

## Measured cost — the plan's prediction was wrong, and the lever is measured

The frozen price for the whole phase is **1.63** hosted cpu-s and **0.98** remained against the 5.6
ceiling. This plan predicted **0.30 hosted**. The alternated protocol (`/usr/bin/time -p`, user+sys of
the child, three pairs, × the project's recorded 1.675 local→hosted factor):

| limb | pairs (local cpu-s) | median | hosted |
|---|---|---|---|
| dev, new targets, BEFORE the lever | 1.85 / 1.79 / 1.88 | 1.85 | 3.10 |
| release, new targets, BEFORE the lever | 0.38 / 0.38 / 0.39 | 0.38 | 0.64 |
| **total, before the lever** | | **2.23** | **3.74** |
| dev, new targets, AFTER the lever | 0.40 / 0.42 / 0.40 | 0.40 | 0.67 |
| release, new targets, AFTER the lever | 0.50 / 0.38 / 0.37 | 0.38 | 0.64 |
| **total, after the lever** | | **0.78** | **1.31** |

The cause is measured, not guessed: the module compiled `runner/frame_export.c` a SECOND time, and that
compile alone was **1.60 local cpu-s per dev build** (touch `runner/frame_export.c` → 1.62 / 1.56 / 1.62),
because the dev preset instruments it; the module's own TU is 0.21 and its link is 0.10. The plan's price
sentence — "one extra `MODULE` link over already-built objects, no extra compile of the core" — counted
the link and not the palette TU.

**The lever taken** (commit `033231fa`, a Rule 2 deviation): one `OBJECT` library, `ivs_host_frame_export`,
that both the shim and the module link through `$<TARGET_OBJECTS:…>`. The palette is still one palette in
the tree, compiled once per preset, and the runner's own copy is untouched. The measured addition fell
from 3.74 to **1.31** hosted cpu-s — still 4.4 times the plan's 0.30, and 0.33 over the phase's remaining
0.98, so the phase checkpoint's word stays `lever-required`. The three pure-checker scripts cost the gate
**0.00**: no step runs them.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's Task 3 verify contradicted its own behaviour list**
- **Found during:** Task 3, writing the totality check.
- **Issue:** the verify's reachable-`unmapped` copy set only the state column
  (`$3 = "unmapped:no_frontend_id"`) on a row whose frontend-id column still carried `joypad:0:B`. The
  plan's own `<behavior>` list requires exactly that shape to be refused as
  `libretro-input-unmapped-id`, so the copy could never print `mapped=30/31 unmapped=1` and the verify
  could not pass while the script obeyed its contract.
- **Fix:** the scratch copy also clears the id column (`$2 = "-"; $3 = "unmapped:no_frontend_id"`), which
  makes it a VALID unmapped row and proves the reachable branch; the `unmapped-id` refusal is proved
  separately on its own copy (`-- FAIL libretro-input-unmapped-id: IVS_CTRL_KEY_1`). Both limbs are now
  live and neither is lost.
- **Files modified:** none (a verify-text correction).
- **Commit:** `1b93c6bb`.

**2. [Rule 1 - Bug] `sh tools/check/libretro-input.sh` with no argument had to work**
- **Found during:** Task 3.
- **Issue:** the plan's `<behavior>` says "no argument is exit 2" while the same plan's usage line says
  both paths default, and the plan-level `<verification>` runs the script BARE and expects the pass line.
  Both cannot hold.
- **Fix:** zero arguments check this tree's two committed files (the more specific instruction — the
  verification block a stranger runs); more than two arguments is a usage error, and a missing or
  unreadable input is `libretro-input-inventory-missing` with exit 2.
- **Files modified:** `tools/check/libretro-input.sh`.
- **Commit:** `1b93c6bb`.

**3. [Rule 1 - Bug] The plan's swapped-pair stand-in was a no-op on the natural row order**
- **Found during:** Task 2, running the plan's own verify.
- **Issue:** the verify swaps the values of the first two data rows. `ivs_retro_system_info` and
  `ivs_retro_game_info` are both 32 bytes, so on a natural order the swap changed nothing, the comparison
  passed, and the stand-in could not fail — the exact defect a stand-in exists to prevent.
- **Fix:** the four struct sizes are printed and committed LARGEST FIRST (40, 32, 32, 20), so the first
  two rows differ and the swap is a real value change. The verify now refuses as
  `libretro-abi-shape-stale` for both names.
- **Files modified:** `tests/ivs_libretro_shape.c`, `data/expected/libretro-abi-shape.ids`.
- **Commit:** `e7da1363`.

**4. [Rule 2 - Missing critical functionality] The palette was compiled twice, and it cost 72 % of the plan**
- **Found during:** the cost measurement, after Task 3.
- **Issue:** the module compiled `runner/frame_export.c` a second time (the shim already compiles it and
  the runner library compiles it a third time). That compile is 1.60 local cpu-s per dev build and 72 % of
  the plan's whole added cost.
- **Fix:** one `OBJECT` library shared by the shim and the module. Both artifacts still export exactly
  their committed sets (`-- host-symbols pass exported=9 imports=0` and `exported=25 imports=0`) and the
  fake frontend still prints its nine digest lines.
- **Files modified:** `host/CMakeLists.txt`.
- **Commit:** `033231fa`.

### Plan-internal arithmetic that did not survive measurement (recorded, not silently corrected)

- The `libretro-symbols` row's itemization says "3 cheat"; the interface has two cheat entries and the
  total of 25 is right.
- The `libretro-abi-shape` prediction of 55 rows; the field set the adapter actually needs is 61.
- The `libretro-imports` prediction of 12 names; the measured set is 12 with a different membership
  (`ferror` in, `calloc`/`memcpy`/`strlen`/`abort` out).
- The §1 window labels are shifted by two fields; the values agree with `STATE.md`.

## Container gate (W16) and the hygiene limbs

`container: not run by this plan — 31-03 owes it` (the plan that last changes gate-visible data).
`sh tools/hygiene.sh --tree | tail -1` printed `-- hygiene pass mode=tree hygiene-files=3337
hygiene-selftest=3/3` before each commit, and `git status --porcelain` was clean at each commit boundary.
`hygiene.sh --history` is the phase boundary's (W28), not this plan's.

## Stubs, threat flags and the tier ceiling

**Known stubs: none.** Every function in `host/libretro/ivs_libretro.c` does its work:
`retro_get_memory_data`/`retro_get_memory_size` answer `NULL`/`0` and that is the FINAL behaviour (no
battery, no clock, no aliased memory), `retro_cheat_*` and `retro_load_game_special` are named refusals
with the reason in the log, and every other entry either acts or names why it refused.

**Threat flags: none new.** The three high threats in the plan's register are mitigated in this commit
(`T-31-01` the two-direction export pin, `T-31-02` the shape pin plus sha, `T-31-03` the import allowlist
plus the bounded read, `T-31-07` the generated input table). `T-31-04` (a blocking open) is ACCEPTED with
its residual recorded in the file's header and in this SUMMARY: stat-before-open belongs to Phase 32's
system-directory reader.

**The tier sentence, as the record requires it:**

```
claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier,
                           # no handoff resolves
```

Every artifact of this plan is evidence tier **none**. A pin over this tree's own header is a statement
about this tree, and an adapter passing its own probe is not a compatibility claim: the harness is written
by the same project as the adapter, `installed-host-behavior` is unreachable because nothing is installed
(D-35/D-49), and `playable-guest-progress` and `measured-hardware` are unreachable because no owner
content runs (D-11) and no hardware is measured (D-10).

## Self-Check

- `host/libretro/ivs_libretro.h` exists; `host/libretro/ivs_libretro.c` exists; the four ids files exist;
  the two checkers exist; the two probes exist — all confirmed on disk and all tracked.
- Commits `a14f0ad4`, `e7da1363`, `1b93c6bb`, `033231fa` are ancestors of HEAD.
- `git rev-parse <start>:core` equals `git rev-parse HEAD:core`; `git status --porcelain -- core/` empty.
- `sh tools/gate.sh` and `dash tools/gate.sh` both PASS with the invariants above.

## Self-Check: PASSED
