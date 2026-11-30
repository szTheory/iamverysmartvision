# Phase 27: The Measured Set - Pattern Map

**Mapped:** 2026-11-30
**Files analyzed:** 13 new/modified groups (5 new source/inventory files, 2 new evidence collections,
4 modified gate/inventory files, 2 mirror families)
**Analogs found:** 11 / 13 (2 partial: the probe TU has a role-match but a different data flow)

**Analogs are all git-tracked.** Verified with
`git ls-files -- cmake/IvsPsgDacIndependence.cmake tests/faults.cmake tools/check/profile-predictions.cmake
tools/check/steps/profile.sh data/expected/profile-measurements-open.ids data/expected/profile-selftests-count.ids
data/expected/important-gates.ids tests/stic/stic_profile.c tests/machine/machine_stic_params.c
data/profiles/intv-2609-ntsc-family-p1.json` — every path below printed. No `.gsd/capabilities/` mirror is
named anywhere in this document.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `cmake/IvsProfileVariant.cmake` | build script (generator harness) | file-I/O + transform (copy → mutate → regenerate → remove) | `cmake/IvsPsgDacIndependence.cmake` | exact |
| `tests/profile/profile_variant.cmake` | build config (target wiring) | build graph (object copies, include order) | `tests/faults.cmake:84-105,197-225` | exact |
| `tests/profile/profile_variant_probe.c` | test executable (table reader) | batch / transform (read 29 static members, print rows) | `tests/machine/machine_stic_params.c` + `tests/stic/stic_profile.c` | role-match (accessor read, not include read) |
| `tests/profile/profile_variant_members.h` | config header (committed mapping) | static lookup table (compile-time data) | `tests/machine/machine_cases.h` (declaration-only header) / `data/expected/*.ids` (the *content* shape) | partial |
| `data/expected/profile-live.ids` | inventory / pin | line-oriented config, read by awk + cmake | `data/expected/profile-selftests.ids` | exact |
| `data/expected/profile-live-count.ids` | count pin | line-oriented config (`<token> <n>`) | `data/expected/profile-selftests-count.ids` | exact |
| `data/profiles/measurements/<field>.json` (×29) | committed evidence data | JSON read by a cmake script | `data/profiles/predictions/<field>.json` (same directory grammar, inverse direction) | role-match |
| `data/expected/profile-measurement-logs/<variant>.log` (×29) | committed evidence log | append-only text | `data/expected/profile-selftests.ids` (append-only `.ids` discipline, W9) | partial |
| `data/expected/profile-measurements-open.ids` **(mod)** | declared-state pin | line-oriented config | itself (`rows 0` → `rows 29`) | exact |
| `tools/check/steps/profile.sh` **(mod)** | gate step (POSIX sh) | request-response (dispatch → parse → one pass line) | itself (`profile_selftest_case`, pass-line `printf`) | exact |
| `data/expected/profile-selftests.ids` **(mod)** | inventory | line-oriented config | itself (+2 cases) | exact |
| `data/expected/profile-selftests-count.ids` **(mod)** | count pin | line-oriented config | itself (`selftests 25` → `27`) | exact |
| `data/expected/important-gates.ids` + `important-gates-count.ids` **(mod)** + 11 toy mirrors | registry + count pin | line-oriented config | itself (append + recompute) | exact |

## Pattern Assignments

---

### `cmake/IvsProfileVariant.cmake` (build script, file-I/O + transform)

**Analog:** `cmake/IvsPsgDacIndependence.cmake` (68 lines, read in full)

This is the phase's closest structural match: it is the only existing script that copies
`data/profiles/*.json` into a scratch root, mutates a field, runs a generator on both trees, and removes
the tree on every exit path. Phase 27 widens it from one mutated field to N variant profiles and from one
generator to four.

**Header / argument contract** (lines 1-17) — copy this shape verbatim, including the SPDX line, the
usage comment, and the fail-closed `foreach(required ...)`:

```cmake
# SPDX-License-Identifier: MIT
# ... what it proves, and the failure it makes reachable ...
# Usage: cmake -DROOT=<repo> -DOUT=<dir> -P cmake/IvsProfileVariant.cmake
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT OUT)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "IvsProfileVariant: missing -D${required}")
  endif()
endforeach()
```

**Scratch-root lifecycle** (lines 19-21, 65-66) — `file(REMOVE_RECURSE)` **before** the first
`MAKE_DIRECTORY` and again on the exit path. AGENTS.md's "clean up after yourself" is discharged by this
pair, not by an assumption:

```cmake
set(pv_scratch "${pv_dir}/profile-variant-root-A")
file(REMOVE_RECURSE "${pv_scratch}")
file(MAKE_DIRECTORY "${pv_scratch}/data/profiles")
file(COPY "${ROOT}/data/expected" DESTINATION "${pv_scratch}/data")  # ctrl generator reads input-bits.ids through ROOT
...
file(REMOVE_RECURSE "${pv_scratch}")
```

**Profile read + JSON mutation** (lines 28-42) — the `string(JSON ... ERROR_VARIABLE ...)` +
`file(WRITE)` pair, with the fail-closed type check. Phase 27 needs `string(JSON doc SET ...)` for **both**
`id` and `fields.<f>.value`, and an object-valued `variant_value` is a **merge** into the shipped object
(RESEARCH A2), not a replacement:

```cmake
foreach(rel IN LISTS pv_profiles)
  file(READ "${ROOT}/${rel}" doc)
  string(JSON t ERROR_VARIABLE e TYPE "${doc}" fields psg.dac.levels value)
  if(NOT "${e}" STREQUAL "NOTFOUND" OR NOT t STREQUAL "ARRAY")
    message(FATAL_ERROR "IvsProfileVariant: ${rel}: ... must be an array")
  endif()
  ...
  file(WRITE "${pv_scratch}/data/profiles/${base}" "${doc}")
endforeach()
```

**One generator run per root** (lines 44-58) — `execute_process(COMMAND "${CMAKE_COMMAND}" "-DROOT=..."
"-DOUT=..." -P "${gen}")` with `RESULT_VARIABLE rc` and a `FATAL_ERROR` naming the generator. Phase 27
loops the four generators (`IvsMemmapTable`, `IvsPsgTable`, `IvsCtrlTable`, `IvsSticTable`) **once each per
root**, never once per variant, because each generator globs `${ROOT}/data/profiles/*.json`
(`cmake/IvsMemmapTable.cmake:207`, `IvsPsgTable.cmake:198`, `IvsCtrlTable.cmake:160`,
`IvsSticTable.cmake:247`).

**Two roots, forced by the cap** (`cmake/IvsMemmapTable.cmake:555-557`, counter at `:224` and `:588`):

```cmake
    if(n_regions GREATER 252)
      mm_fail("more than 253 regions")
    endif()
```

18 profiles is the maximum per root (14 regions × 18 = 252). Two roots: base+17, base+12.

---

### `tests/profile/profile_variant.cmake` (build config, build graph)

**Analog:** `tests/faults.cmake` — `ivs_fault_tu_setup` (`:84-105`), the plain copies (`:109-110`),
`ivs_fault_nodebug` (`:80-82`), and `ivs_fault_exe_core_gen` (`:197-225`)

**Include-order pattern** (lines 88-95) — the variant gen dir FIRST, then `core/include`, `core/src`,
then the base gen dir. This ordering is the whole mechanism: get it wrong and the base archive wins
silently (RESEARCH Pitfall 6):

```cmake
function(ivs_fault_tu_setup target src)
  if(src MATCHES "^core/")
    target_include_directories(${target} PRIVATE
      "${PROJECT_SOURCE_DIR}/core/include" "${PROJECT_SOURCE_DIR}/core/src" "${ivs_fault_core_gen_dir}")
    add_dependencies(${target} ${ivs_fault_core_gen_target})
```

**The one-consumer template to extend to four** (lines 202-215) — Phase 27 keeps this shape and loops
over `core/src/memmap/memsys.c`, `core/src/machine/machine_input.c`, `core/src/psg/psg_regs.c`,
`core/src/stic/stic_params.c`:

```cmake
function(ivs_fault_exe_core_gen id suite consumer gen_dir gen_file)
  ...
    if(src STREQUAL consumer)
      add_library(ivs_fault_obj_${id} OBJECT EXCLUDE_FROM_ALL "${PROJECT_SOURCE_DIR}/${src}" "${gen_file}")
      target_include_directories(ivs_fault_obj_${id} PRIVATE "${gen_dir}"
        "${PROJECT_SOURCE_DIR}/core/include" "${PROJECT_SOURCE_DIR}/core/src" "${ivs_fault_core_gen_dir}")
      target_link_libraries(ivs_fault_obj_${id} PRIVATE ivs_warnings)
      set_target_properties(ivs_fault_obj_${id} PROPERTIES INTERPROCEDURAL_OPTIMIZATION OFF)
      ivs_fault_nodebug(ivs_fault_obj_${id})
      list(APPEND objs "$<TARGET_OBJECTS:ivs_fault_obj_${id}>")
    else()
      list(APPEND objs "$<TARGET_OBJECTS:ivs_fault_plain_${stem}>")
    endif()
```

**Shared base objects** (lines 109-110) — the non-consumer core TUs come from plain copies, **never** from
`ivs_core` (`core/CMakeLists.txt:135-136` is `INTERFACE`-only; linking `ivs_core` beside a consumer copy is
`multiple definition of ivs_memsys_init` or a silently-base read):

```cmake
foreach(src IN LISTS ivs_fault_owner_sources)
  get_filename_component(stem "${src}" NAME_WE)
  add_library(ivs_fault_plain_${stem} OBJECT EXCLUDE_FROM_ALL "${PROJECT_SOURCE_DIR}/${src}")
  ivs_fault_tu_setup(ivs_fault_plain_${stem} "${src}")
endforeach()
```

**Dev-only guard** — the target is wired from inside `if(IVS_FAULT_CONTROLS)`
(`tests/CMakeLists.txt:678`; `CMakeLists.txt:29` declares the option; `CMakePresets.json:21` sets it `ON`
for `dev` only). The canary itself is **not** `EXCLUDE_FROM_ALL` (CONTEXT: `c-build` must build it), so the
guard is what keeps release from building it — assert that, don't assume it.

---

### `tests/profile/profile_variant_probe.c` (test executable, batch read of static tables)

**Analog (role):** `tests/machine/machine_stic_params.c` (261 lines) — the tree's canonical "read a
generated table and assert relations" suite; and `tests/stic/stic_profile.c` (179 lines) for the
"drive the machine through the public API" half.

**Why the analog is only a role-match:** both analogs link `ivs_core` and read through accessors
(`ivs_stic_params_get`, `ivs_profile_get`). The probe must instead compile **its own copies of the four
consumer TUs** against a variant gen dir, because 8 of the 29 members are positional and have no
accessor at all. The research read `tests/machine/machine_stic_params.c` and `tests/stic/stic_profile.c`
in full; nothing there can be copied for the include path, but two things carry over:

**Header / include convention** (`machine_stic_params.c:14-24`) — public `ivs/...` headers first, then
internal `module/...` headers, then the case header:

```c
#include <stddef.h>
#include <stdint.h>

#include "ivs/ivs.h"
#include "ivs/ivs_machine.h"
#include "ivs_test.h"
#include "machine_cases.h"
#include "memmap/memsys.h"
#include "stic/stic_params.h"
```

**The accessor-vs-table distinction the probe must respect** (`machine_stic_params.c:38-42`) — this is
exactly the `measured`/`unmeasured` boundary RESEARCH O1/Pitfall 5 turns on:

```c
static int msp_row(uint32_t i, const ivs_profile_desc **d, const ivs_stic_params **p)
{
  *d = ivs_profile_get(i);
  *p = ivs_stic_params_get(i);
  return *d != NULL && *p != NULL;
}
```

`ivs_profile_get` / `ivs_profile_count` exist (`core/src/memmap/memsys.h:189-190`, implemented at
`memsys.c:63-71`). `ivs_mm_devices` does **not** — it is a `static` array in `memsys.c` (`:799`). The probe
may read it only because it includes the generated table itself.

**Probe driver** — `ivs_machine_create("<variant-id>")` (`core/src/machine/machine.c:145-165`) refuses a
profile a table does not cover with `IVS_E_UNKNOWN_PROFILE`. Do not re-implement that bound check
(RESEARCH "Don't Hand-Roll").

---

### `tests/profile/profile_variant_members.h` (committed mapping table)

**Analog (content shape):** the `.ids` inventories under `data/expected/`; the header *form* follows
`tests/machine/machine_cases.h`.

**What it holds:** one row per measurable field — `{field, include, C expression, member label}`. 21 rows
are literal designated members (`.bus_count`); 8 are positional expressions. The positional rows are the
whole reason this file exists — RESEARCH Pitfall 2's table is the content, e.g.:

```c
/* registry row token 4 is undriven_fill (core/src/memmap/memsys.h:152) — the frozen prediction names
 * `device_row.fill`, which this tree does not have; recorded here, per RESEARCH O2. */
{"memmap.undriven_read", "ivs_profiles.inc", "ivs_profile_get(i)->undriven_fill", "device_row.fill"},
```

The registry field order is frozen by `core/src/memmap/memsys.h:148-175`; the device row by
`core/src/memmap/memsys.c:45-50`. A row must never resolve to `ivs_*_body_digest` or
`IVS_*_PROFILE_COUNT` — the falsifier already refuses those
(`tools/check/profile-predictions.cmake`, `profile-predictions-decorative`).

---

### `data/expected/profile-live.ids` + `data/expected/profile-live-count.ids` (pins)

**Analog:** `data/expected/profile-selftests.ids` + `data/expected/profile-selftests-count.ids` — the exact
inventory+count-pin pair, read in full.

**Inventory file shape** (`profile-selftests.ids:1-32`) — a `#`-prefixed argument block, then one row per
line, then a trailing `# selftests=25.` recompute note:

```
# The in-step selftest cases of the profile step, one case name per line. Read by
# tools/check/steps/profile.sh, which refuses a name it does not know (profile-selftest-missing) and
# prints profile-selftest=<ok>/<total> on its pass line.
# ...
predictions-measured-fifo
```

Phase 27's rows are `<field> <variant-id> <member> <live 0|1>` (four columns, unlike this file's one).

**Count-pin shape** (`profile-selftests-count.ids:1-23`) — copy this argument structure exactly: why the
pin exists, the `-inventory-missing` / `-stale` refusal names, and the **recompute** command as a comment:

```
# RECOMPUTE this figure from the inventory, never increment it by hand:
#   awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l
selftests 25
```

The count-pin refusal pattern is implemented at `tools/check/steps/profile.sh:1123-1133`
(`_pin_tot=$(awk '... $1 == "selftests" ...')`, then `-inventory-missing` when empty and `-stale` when it
disagrees). The `profile-live` pin must be read the same way — `awk`, not a hand-maintained number, and an
**absent** pin is a refusal by name.

---

### `data/profiles/measurements/<field>.json` (×29, committed evidence)

**Analog (inverse direction, same grammar):** `data/profiles/predictions/<field>.json` (29 files) — same
directory, same `field` key, same JSON dialect.

**Prediction shape read in full** (`data/profiles/predictions/stic.bus.count.json`):

```json
{
  "field": "stic.bus.count",
  "variant_value": 12,
  "generated_member": [
    "ivs_stic_params.inc .bus_count"
  ],
  "observable": ".bus_count",
  "observable_expected": "bus_count=12",
  "dependents": "none-predicted"
}
```

The measurement file is the **pre-registered** shape in
`data/expected/profile-measurements-open.ids:20-25` — not a free-form JSON file:

```json
{"field": "<field id>", "rows": [{"id": "<dependent id or ->", "observed": "<token>"}]}
```

The `-` id is the sentinel for `dependents: "none-predicted"` (the falsifier appends `-` to `deps` at
`profile-predictions.cmake:359-360`, producing the key `<field>/-`). The two-member case
(`data/profiles/predictions/video.delay_exposed_fill.json`) emits **two** rows with the two dependent ids.

**Consumer pattern** (`tools/check/profile-predictions.cmake:414-470`) — this is the reader Phase 27's rows
must satisfy, unchanged. Note the key-dedup and the `field`/`rows` reads:

```cmake
    file(READ "${c}" mjs)
    set(mfield "")
    string(JSON mfield ERROR_VARIABLE mferr GET "${mjs}" field)
    ...
    string(JSON mrows ERROR_VARIABLE mrerr LENGTH "${mjs}" rows)
    ...
      string(JSON rid ERROR_VARIABLE rerr GET "${mjs}" rows ${ri} id)
      string(JSON robs ERROR_VARIABLE rberr GET "${mjs}" rows ${ri} observed)
```

**Render contract** (RESEARCH Pattern 5) — `observable_expected` splits at `=`; a `$`-prefixed token renders
the observed integer as zero-padded uppercase hex of the **token's own width** (`$00FF` → 4, `$00002` → 5);
anything else renders decimal. The comparison is a string compare
(`profile-predictions.cmake:493`: `if(NOT pv STREQUAL mv)`), so byte-equality is the contract, not numeric
equality.

---

### `data/expected/profile-measurement-logs/<variant>.log` (×29, raw probe stdout)

**Analog:** the append-only `.ids` discipline (W9) and the "committed evidence beside the row" shape used by
`data/expected/profile-predictions.ids` (path + sha256). No exact log-file analog exists; the path is
Claude's discretion (CONTEXT), the constraint is that the log is committed **beside** the row so "the row
was copied from the probe" is checkable (RESEARCH Security Domain: a row alone cannot distinguish a
measurement from a transcription).

---

### `data/expected/profile-measurements-open.ids` (modified: `rows 0` → `rows 29`)

**Analog:** itself.

The pin's grammar and both arms are already implemented and must not be edited beyond the two numbers.
`profile-predictions.cmake:385-406` reads it:

```cmake
if(EXISTS "${ROOT}/${MEAS_FILE}")
  file(READ "${ROOT}/${MEAS_FILE}" meraw)
  gate_lines(melines "${meraw}")
  foreach(l IN LISTS melines)
    ...
    if(tk STREQUAL "rows")
      set(meas_rows "${vl}")
    elseif(tk STREQUAL "until")
      set(meas_until "${vl}")
```

`rows 0` refuses a non-empty directory (`profile-predictions-open-stale`, `:412-417`); `rows N>0` arms the
comparison and makes `compared=0` a refusal (`profile-dependents-compared-zero`, `:470-472`). **Flip, never
delete** (RESEARCH "Frozen contracts"): the `until` line stays.

---

### `tools/check/steps/profile.sh` (modified: two cases + four pass-line tokens)

**Analog:** itself. Two insertion points, both already patterned.

**A. The selftest case body** — `profile_selftest_case` (`:611-700`) builds a here-document scratch tree
under `$tmp/self/<case>/tree`; each `case` arm sets `_want`/`_ok`/`_forbid` and the harness runs the step on
the tree. Copy the shape from `predictions-differ-zero` (`:965-981`):

```sh
    predictions-differ-zero)
      _pd_ledger_inert
      _pd_classpin 2 2 1 1 0 0 1
      _pd_prediction model d-1 X
      _pd_pin model
      _pd_measurement model d-1 X
      _pd_measopen 1
      _ok='partition=2/2
inert-keys=1
class-join=2/2
predicted=1
-- profile-dependents-prediction compared=1 differed=0'
      _forbid='prediction-' ;;
```

The two new arms are `variant-not-live` (expects `profile-variant-not-live: <variant>/<member>` and
`live=0`) and `probe-member-absent` (expects `profile-variant-member-absent: <field>/<member>`). Both ride
the existing harness — **no new control directory** (`steps=38`, `controls=420` hold by construction).

**B. The single pass-line `printf`** (`:1138-1146`) — the one and only place the exit string is assembled.
New tokens splice **before** `class-vocab=` (the frozen suffix, A-25-04):

```sh
printf -- '-- profile pass %s %s discharge-rows=%s discharge-resolved=%s debt-sources=%s debt-rows=%s %s class-vocab=%s deferral-vocab=%s applicable-vocab=%s discharge-vocab=%s denotation=%s\n' \
  "$kstats" "$clsseg" "$drows" "$dres" "$dsrc" "$drow" "$stline" "$cls" "$def" "$app" "$dis" "$den"
```

`covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n>` splice into the middle. Each token must be
parsed-and-guarded the way `drows`/`dres`/`dsrc`/`drow` are (`:173-186`) — `[ -n "$x" ] || rc=1` — so a
renamed stat is a failure, never an empty comparison. `measured` must come from
`data/profiles/measurements/*.json` ∩ the measurable set (`:153`'s derivation into `$tmp/measurable.ids`),
never from `compared` (31 keys vs 29 fields).

**C. The `MEASURABLE` derivation** (`:153`) — reuse it, do not re-derive:

```sh
      printf '%s\n' "$out" | sed -n 's/^-- field=\(.*\) class=measurable$/\1/p' > "$tmp/measurable.ids"
```

---

### `data/expected/profile-selftests.ids` + `profile-selftests-count.ids` (modified)

Append two case names to the inventory, recompute the pin (`25` → `27`) with the file's own command, and
update the trailing `# selftests=25.` prose line. The toy mirror
`tools/check/controls/_good/tree/data/expected/profile-selftests{,-count}.ids` carries **its own** copy and
does **not** move (the toy inventory is a different inventory — stated in both files' headers).

---

### `data/expected/important-gates.ids` + `important-gates-count.ids` (modified) + 11 toy mirrors

**Analog:** itself. Append `mutant` rows under the **existing** `profile-predictions` gate name (or a new
name only if a new printed limb is registered), then recompute both figures with the registry's own command:

```
awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
     END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
```

Row grammar is exactly four fields: `<gate> <kind> <id> <requirement>` (e.g.
`profile-predictions mutant predictions-stale TOOL-13`). The eleven toy registries
(`find tools/check/controls -name important-gates.ids` → 11) and their ten count files move in the **same
commit** (A7/A10, W18), each recomputed from its own tree.

---

## Shared Patterns

### Stat before open (W21) — apply to every reader of a committed or globbed path
**Source:** `tools/check/profile-predictions.cmake:167-190` (pin limb) and `:243-254` (content limb), and
`:416-427` (measurement directory)

A `file(READ)` or `cmake -E sha256sum` on a FIFO **blocks**; `file(SIZE)` does not. Every new reader
(the `live` file, the measurement rows, the raw-log directory) gets the same three lines:

```cmake
  if(IS_DIRECTORY "${ROOT}/${rel}")
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
  file(SIZE "${ROOT}/${rel}" fsize)
  if(NOT fsize GREATER 0)
    gate_fail(profile-predictions-stale "${rel} (not a regular file)")
    continue()
  endif()
```

The probe TU itself must not open a candidate path without the same guard (RESEARCH Security Domain).

### Failure tokens and one exit (`gate_fail` / `gate_finish`)
**Source:** `tools/check/lib.cmake:1-47`

```cmake
function(gate_fail token detail)
  message(STATUS "FAIL ${token}: ${detail}")
  set_property(GLOBAL APPEND PROPERTY GATE_FAILURES "${token}")
endfunction()
...
function(gate_finish name)
  get_property(failures GLOBAL PROPERTY GATE_FAILURES)
  ...
  message(STATUS "${name} pass ${stats}")
endfunction()
```

Every refusal is `-- FAIL <token>: <detail>` with a name, never a bare `FATAL_ERROR` — a `FATAL_ERROR` is
what the `probe-member-absent` case exists to replace.

### Recompute, never quote (R15) — apply to every count in the phase record and every pin
**Source:** `data/expected/important-gates-count.ids` and `profile-selftests-count.ids` headers, both of
which carry the recompute command inline. The registry's own checklist command is in
`important-gates-count.ids:28-29`. 27-01's checkpoint measures the canary end to end at its own start
commit (`/usr/bin/time -p` around `c-build`) and records the correction where the stale figure lives — it
does **not** average 1.81 / 2.86 / 19.79.

### Removable scratch tree — apply to every build-tree artifact
**Source:** `cmake/IvsPsgDacIndependence.cmake:19-21,65-66`. AGENTS.md's cleanup rule; `data/profiles/` must
receive no variant (I12/W20.1/R10), caught by `profile-duplicate-id` against the 155-id pin.

### Append-only evidence (W9/W19) — apply to the deviation record
**Source:** `GUARDRAILS-v0.6.md` §1.5 A10 and W19. A `differ=1` row gets a **new** file naming
`field=<id> predicted=<token> observed=<token> differ=1` in its own commit; the frozen prediction under
`data/profiles/predictions/` is never edited, and `git merge-base --is-ancestor <measurement> <deviation>`
proves the append.

## No Analog Found

| File | Role | Data Flow | Reason / what to use instead |
|---|---|---|---|
| `tests/profile/profile_variant_probe.c` (the include-the-variant-table read) | test executable | batch / transform | **Partial only.** Both analogs (`tests/machine/machine_stic_params.c`, `tests/stic/stic_profile.c`) link `ivs_core` and read through accessors; no existing executable compiles a consumer TU against an alternate gen dir. Use `tests/faults.cmake:197-225` for the build wiring and RESEARCH Pattern 4 for the read. |
| `tests/profile/profile_variant_members.h` | config header | static lookup table | **Partial only.** No committed name→C-expression mapping table exists. Use the RESEARCH Pitfall 2 table as the content and `tests/machine/machine_cases.h` as the header form. |

## Metadata

**Analog search scope:** `cmake/`, `tests/` (`faults.cmake`, `CMakeLists.txt`, `stic/`, `machine/`),
`tools/check/` (`lib.cmake`, `profile-predictions.cmake`, `steps/profile.sh`, `controls/`), `data/expected/`,
`data/profiles/`, `core/src/{memmap,machine,psg,stic}/`.
**Files read:** 14 in full or in targeted non-overlapping ranges (`IvsPsgDacIndependence.cmake` 68,
`faults.cmake` 90-230, `profile-predictions.cmake` 1-521, `profile.sh` 1-60/90-270/600-700/930-1015/1100-1146,
`profile-selftests.ids`, `profile-selftests-count.ids`, `profile-measurements-open.ids`,
`important-gates.ids` tail, `important-gates-count.ids`, `lib.cmake` 1-60, `memsys.h` 55-80,
`memsys.c` 40-71, `machine.c` 50-80/145-175, `machine_stic_params.c` 1-60, `stic_profile.c` 1-60,
`IvsMemmapTable.cmake` 200-235/548-600/788-800, one prediction JSON per shape).
**Tracked-source gate:** every analog path verified with `git ls-files -- <path>` (non-empty). No
`.gsd/capabilities/` mirror named.
**Pattern extraction date:** 2026-11-30
