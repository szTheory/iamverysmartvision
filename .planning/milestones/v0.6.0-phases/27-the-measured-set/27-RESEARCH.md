# Phase 27: The Measured Set - Research

**Researched:** 2026-11-30
**Domain:** CMake generator-time variant profiles, C probe executables over `static` generated
tables, and a committed measurement contract (TOOL-11; TOOL-13's frozen prediction set)
**Confidence:** HIGH on the mechanics, MEDIUM on the cost arithmetic (three published figures
disagree with each other and with a fresh local measurement — see Open Questions O3)

## Summary

Phase 27 is the only phase of v0.6.0 that reads a generated table back. Everything it needs to
build already exists: the four generators, the four consumer TUs, the `GEN_`/`CONSUMER core:<src>`
idiom that rebuilds exactly one core TU against an alternate generated directory, the
copy-mutate-regenerate recipe, the falsifier and its frozen row schema, the pre-registered
measurement shape and its `rows 0` pin, and the in-step selftest harness. **No new dependency, no
new gate step, no new control directory.** The phase's work is: (a) a build-tree script that writes
variant profiles into a scratch root and runs the four generators once per root, (b) a probe
executable family that compiles the four consumer TUs against a variant gen dir, (c) a committed
member-mapping so `observed` is a table read rather than a string search, and (d) 29 measurement
rows, 29 raw-probe logs, and a pinned `live` file committed beside them.

Research found **four concrete defects in the frozen upstream figures**, each reproduced at HEAD:

1. **The profile cap is real and is a per-root cap on accumulated regions, not a per-profile cap.**
   The memmap generator fails on the 19th profile of a root (`more than 253 regions`); 14 regions
   per profile x 18 profiles = 252. Empirically reproduced. The two-batch split is therefore forced,
   and the scratch root must also carry `data/expected/` or the **ctrl** generator fails on
   `data/expected/input-bits.ids`.
2. **`live` cannot be a text search for the member name.** 8 of the 29 predictions name a
   *symbolic positional* member (`registry_row.intff`, `span_row.lo`, `*_record.fill`,
   `port_dir_row.output`) that appears nowhere literally in the generated C; the other 21 name a
   real designated initializer. A committed name-to-expression mapping is required, and one of the
   eight is **misnamed**: `memmap.undriven_read`'s prediction names `device_row.fill`, but the value
   that moves is the registry row's `undriven_fill`.
3. **`observable_expected` cannot be rendered by one global rule.** Expected tokens mix 4-digit hex
   (`$00FF`), 5-digit hex (`$00002`) and decimal (`bus_count=12`), while the generated C emits
   `0x00FFu`, `2u`, `13u`. A renderer that formats the observed integer with the *expected token's*
   own prefix and width satisfies all 29; a single global convention cannot.
4. **The cost figures disagree.** Measured this session: the four generators cost 0.64 local user
   cpu-s at one profile and 5.68 at eighteen; the census's published 19.79 local and the canary's
   frozen 1.81 / 2.86 are not reproducible from generator time alone. 27-01's checkpoint owns the
   correction (CONTEXT already says so); this document supplies the commands.

**Primary recommendation:** build the probe as a **dev-only, non-`EXCLUDE_FROM_ALL` target that
compiles four consumer-TU copies against a variant gen dir and links the remaining core TUs from
shared base objects** — never `ivs_core` — with a **committed 29-row member-mapping table** in the
probe source and a **per-field render contract derived from `observable_expected`**; compute `live`
member-wise (excluding body digests) and pin it in `data/expected/profile-live.ids`.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**The probe and the canary**

- **The 29-variant census is a throwaway LOCAL act, never a gate act.** Measured: generating 29
  variants costs **19.79 local user cpu-s ≈ 33 hosted**, 10–13× the phase's 2.74 line, because the
  memmap generator caps a root at **18 profiles** (`cmake/IvsMemmapTable.cmake:555-557`, "more than
  253 regions"; 14 regions per profile × 18 = 252) so 29 variants plus the base need **two batches**.
  The gate therefore regenerates **exactly one canary variant** (W20.1, C6) and the 29 rows are
  produced once, off the gate path, and committed. The local run is recorded with its commands and
  its measured cost, and charged to nothing. — **Reversibility:** costly — the rows are committed
  evidence and the canary is the only limb that re-reads a generated table, so the shape decides
  what a later generator change can silently falsify.
- **`cmake/IvsProfileVariant.cmake`** (build tree only) copies `data` into a scratch root (the four
  generators read `data/expected/input-bits.ids` through `ROOT`, so `data` must come along), writes
  one variant profile per requested field change (the id rewritten, one `fields.<f>.value` set to the
  prediction's `variant_value`), and runs the four generators **once per root** — they glob
  `data/profiles/*.json`, so N variants in one root cost one generator run each, not four per
  variant. Two roots (base+17, base+12) cover the 29.
- **The probe executables rebuild all four consumers.** Measured: the four generated includes are
  consumed by one core TU each (`memsys.c` → `ivs_profiles.inc`, `machine_input.c` →
  `ivs_ctrl_lines.inc`, `psg_regs.c` → `ivs_psg_params.inc`, `stic_params.c` →
  `ivs_stic_params.inc`), and rebuilding only one leaves `ivs_stic_params_get(1)` NULL. The
  `GEN_`/`CONSUMER core:<src>` shape in `tests/faults.cmake:202-212` is the idiom to extend to four
  consumers per probe, with the variant gen dir first on the include path. It lives under `tests/` or
  `cmake/`, **never `tools/`** (W20.2), and under the existing dev-only guard so release never builds
  it.
- **The canary is one variant, STIC family, built by `c-build`** (not `EXCLUDE_FROM_ALL`, so
  `cmake --build --preset dev` builds it) and run from `steps/profile.sh`. Its field is the one with
  the most unprobed dependents (the measured distribution is 18 STIC, 7 memmap, 4 psg, 0 ctrl). The
  step refuses a missing canary by name rather than trusting producer order.
- `covered=4/4` is read from the four generated includes' own `#define IVS_*_PROFILE_COUNT <n>u`
  compared to the scratch root's own glob count — two substrates, so a short table is reachable and
  `covered=3/4` is a real outcome. The existing `machine.create.tables-cover-registry` test is
  necessary but not sufficient: all four macros fall together if the memmap generator drops a row.

**What is measured, and what `live` means**

- **`live` is a table diff against the base row, printed by the probe and pinned.** Measured: a
  variant whose mutation is dropped (value equal to the shipped one, or a typo'd field key) generates
  `rc=0` with a row identical to the base — the generators range-check nothing (the scoping pass's
  finding 3, reproduced). So `live` counts variants whose mutation was **found in the generated
  table**, and the canary's `live` can be 0, which is what makes the limb able to fail.
- **`live` gets its own pinned file** (`data/expected/profile-live.ids`: `<field> <variant-id>
  <member> <live 0|1>` plus its own count pin) rather than a change to the falsifier's frozen row
  schema: the falsifier's `variant=` field prints the **dependent id**, not the variant profile id
  (19 of 29 print `-`), and re-freezing a shipped contract is a W9 append with its own decision.
- **`measured` is a field count, not a key count.** The falsifier's `compared` counts keys
  (19×1 + 8×1 + 2×2 = 31) while `measured` can only be 29, so `measured` is derived from
  `data/profiles/measurements/*.json` ∩ the measurable set and printed beside `compared` — two
  different sources, so `measured=29` cannot be a restatement of `compared=31`.
- **The measurement row** is the pre-registered shape in `data/expected/profile-measurements-open.ids`
  (`{"field": "<id>", "rows": [{"id": "<dependent id or ->", "observed": "<token>"}]}`), with the pin
  flipped `rows 0` → `rows 29` in A10's commit. The probe's raw stdout is committed beside the rows
  (one file per variant) so "the row was copied from the probe" is checkable: the row alone cannot
  distinguish a measurement from a transcription.
- **`observable_expected`'s spelling is the probe's contract.** The profile spells hex as `$00FF`
  and the generated C emits `0x00FFu`; the probe renders to the prediction's spelling, or every
  hex-valued field is a permanent `differ=1` — a formatting exercise dressed as a finding.
- **`unmeasured` is honest, and it costs the title.** 0 of the 29 variants is refused by a generator
  (all 29 generate `rc=0`), but four `memmap.device.*.fill` fields have no public accessor
  (`ivs_mm_devices` is static) and are readable only behaviourally or from the generated text. A
  field with no committed accessor and no behavioural read is `unmeasured` with its reversal named,
  and TOOL-11's title condition requires `unmeasured=0` — so an honest `unmeasured>0` means the close
  prints `measured=<n> of 48` and says the title was not earned. That is the correct outcome, not a
  failure (K2).

**The comparison, the deviation and the stand-ins**

- **A `differ=1` row is an appended deviation with its own commit** (A10): a new file naming
  `field=<id> predicted=<token> observed=<token> differ=1` and what it means; the frozen prediction
  is never edited, and the 29 pins still recompute (`profile-predictions-stale` silent) plus
  `git merge-base --is-ancestor <measurement> <deviation>` proves the append.
- **Two new in-step harness cases, no new control directory**: `variant-not-live` (a mutation dropped:
  generator `rc=0`, member identical to base → `profile-variant-not-live: <variant>/<member>` and
  `live=0`) and `probe-member-absent` (a probe naming a member absent from the variant table must be
  refused by name, not left as a compile error — a source-text/accessor-shape probe, not a build).
  `steps=38` and `controls=420` hold by construction.
- **The I14 sentence is printed at the exit and carried to the close**, and it is true by
  measurement: the falsifier's only I/O is the two committed directories, `cmake -E sha256sum` and
  `file(SIZE)` — no generator, no probe — so a later generator, value or range change can make a row
  false without the gate noticing.

**Cost and counts**

- **Price from 2.590 cumulative and print the arithmetic.** Phase 26's checkpoint left **3.01** under
  the 5.6 ceiling; the frozen price for 27 and 29 is 2.88, so the spare is **0.13**. The canary's
  frozen 1.81 and the scoping pass's `delta_cpu(N=1)=1.71 local` (×1.675 = 2.86 hosted) disagree with
  each other — a defect to correct where it lives, in 27-01's own checkpoint, not to average.
- Measured at HEAD `231ca7dc`: `gates=166 lines=459 controls=420 steps=38 fields=155
  unknown-fields=48 profile-selftests=25`; window `cpu_s 432 / build_s 36 / gate_s 144` over 129 rows.
  I13's `167/449` is already superseded by measurement and the close records it (R15).
- The phase declares its own registry delta from the file, and the eleven toy mirrors move in the
  same commit as any row.

### Claude's Discretion

The scratch root's exact layout, the probe executable's name and output format, and the two-batch
split of the 29 are the planner's, provided each batch's commands are recorded and the rows are
committed with their raw probe output.

### Deferred Ideas (OUT OF SCOPE)

- The lookup, the deferred list and the close are Phase 29's.
- `deferred=0` stands from Phase 26; Phase 29 repeats it and names the 13 policy-refused and 6 inert
  fields as "this tree cannot measure" with their reversal conditions.
- D2 (`profile-dependents-inert-source` has no stand-in) and D1 (the consulted-count refusal) stay
  accepted debt rows.
- The 31 parked records-debt rows stay parked by name (R16, D-74).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| TOOL-11 | Each of the 48 `unknown-default-chosen` fields is measured against a prediction frozen before the run or recorded as not measurable; one build-tree variant probe regenerates the four tables from a scratch root and drives `ivs_machine_create("<variant-id>")`; the exit prints `covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n>`; a `differ=1` row is an appended deviation; a stand-in pair proves both directions; `profile-fields.ids` stays 155 and no tag/value/digest/golden moves | Sections "Architecture Patterns" P1–P7 (the variant root, the four-consumer probe, the member mapping, the render contract, `live`, the measurement commit, the canary), "Common Pitfalls" 1–4 (all reproduced), "Code Examples". `covered`'s four macros: `cmake/IvsMemmapTable.cmake:795`, `IvsPsgTable.cmake:602`, `IvsCtrlTable.cmake:273`, `IvsSticTable.cmake:792` |
| TOOL-13 (context) | Every field sits in exactly one class; the measurable set (29) is `predicted`; the prediction set is pinned in `data/expected/profile-predictions.ids` and its falsifier is the only consumer of the measurement directory | Section "Frozen contracts Phase 27 must not move": the falsifier's row schema (`profile-predictions.cmake:497`), `compared` = 31 keys (arithmetic re-derived below), the `rows 0` → `rows 29` pin, the pin-digest limb, and the `MEASURABLE` derivation at `tools/check/steps/profile.sh:153` |
</phase_requirements>

## Summary of what the research re-verified

Every figure below was recomputed or executed in this session; each line names its substrate.

| Claim | Verdict | Evidence |
|---|---|---|
| Four generators read `data/profiles/*.json` via `ROOT` | confirmed | `IvsMemmapTable.cmake:207`, `IvsPsgTable.cmake:198`, `IvsCtrlTable.cmake:160`, `IvsSticTable.cmake:247` — all `file(GLOB ... RELATIVE "${ROOT}" "${ROOT}/data/profiles/*.json")` |
| memmap caps a root at 18 profiles | confirmed by execution | 19 profiles → `IvsMemmapTable: data/profiles/intv-v17.json: memmap.region.gram: more than 253 regions`, raised at `IvsMemmapTable.cmake:556` |
| 14 regions per profile, accumulated across profiles | confirmed | `memmap.region.*` field count = 14 (parsed from the profile); `set(n_regions 0)` sits before the profile loop (`:224`) and `math(EXPR n_regions "${n_regions} + 1")` is inside it (`:588`); base include prints `#define IVS_MM_REGION_COUNT 14u`, an 18-profile root prints `28u` for two profiles |
| the scratch root must carry `data/expected/` | confirmed by execution | 18-profile root without `data/expected` → `IvsCtrlTable: data/expected/input-bits.ids: missing` (`IvsCtrlTable.cmake:47`), rc 1, no include written |
| one includer per generated include, four total | confirmed | `memsys.c:56`, `machine_input.c:33`, `psg_regs.c:16`, `stic_params.c:11`; registry `data/expected/core-generated.ids` lists exactly four |
| `covered` already exists as a core predicate | confirmed | `core/src/machine/machine.c:62-66` and `tests/machine/machine_create.c:390-417` (`machine.create.tables-cover-registry`) |
| `live` cannot be the exit code | confirmed by execution | three variants in one root — real mutation, equal-to-shipped value, typo'd field key — all `Stic rc=0`; the two dropped mutations emit `.bus_count = 13u`, byte-identical to the base row |
| 8 of 29 predictions name a non-literal member | confirmed by text search over the base includes | names listed in Pitfall 2 |
| the 8 symbolic members' real moving slots | confirmed by execution | table in Pitfall 2 |
| `compared` = 31 keys | confirmed by parsing the 29 prediction files | 19 fields are `"dependents": "none-predicted"` (one `-` key each); 8 fields hold a 1-element array (8 keys); 2 fields hold a 2-element array (4 keys) → 19 + 8 + 4 = 31 |
| the family split is 18 STIC / 7 memmap / 4 psg / 0 ctrl | confirmed | grouped by the include named in `generated_member[0]` |
| generator cost, one profile | measured, 0.64 local user cpu-s total | memmap 0.15, psg 0.05, ctrl 0.11, stic 0.33 (`/usr/bin/time -p`, cmake 4.4.3, Apple clang host) |
| generator cost, 18 profiles | measured, 5.68 local user cpu-s total | memmap 2.54, psg 0.86, ctrl 1.87, stic 0.41 |
| the pass line's frozen suffix | confirmed | `tools/check/steps/profile.sh:1145` — new tokens splice before `class-vocab=` |
| `steps=38` is the count of step scripts | confirmed | 38 files under `tools/check/steps/` |
| `controls=420` has no pin file | confirmed | counted by `tools/check/run-controls.sh` from the control directories; nothing in `data/expected/` pins it |
| `gates=166 lines=459` | confirmed | `awk '!/^#/ && NF' data/expected/important-gates.ids \| wc -l` = 459; the count file's last two lines are `gates 166` / `lines 459` |
| `profile-selftests=25` | confirmed | `data/expected/profile-selftests-count.ids` ends `selftests 25` |
| the cost window | recomputed at HEAD | last five rows of `.planning/ci-runs.tsv`: build 36,42,36,36,41 → 36; gate 140,167,144,134,159 → 144; cpu 432,529,432,428,519 → 432 |
| the dev-only guard for test targets | confirmed | `tests/CMakeLists.txt:678` `if(IVS_FAULT_CONTROLS)`; `CMakePresets.json` sets `"IVS_FAULT_CONTROLS": "ON"` for `dev` only |
| a probe cannot link `ivs_core` and replace a consumer | confirmed | `core/CMakeLists.txt:135-136` — `add_library(ivs_core_internal INTERFACE)`; the core is a static archive of the base objects, so a consumer copy must be a separate object set (the `tests/faults.cmake:109` `ivs_fault_plain_<stem>` shape) |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Write variant profiles | Build tree (CMake script, scratch root) | — | W20/R10: a variant profile never enters `data/profiles/`; the script runs at configure/build time and is removed on exit (the `IvsPsgDacIndependence.cmake` recipe) |
| Generate the four tables for a root | Generator tier (the four `Ivs*Table.cmake`) | — | They already glob the root; one run per root covers N variants |
| Read a variant's table member | Test tier (probe TU compiled against a variant gen dir) | Core accessors where one exists | The four consumer TUs are the only includers; positional members have no text handle, so the read must be compiled |
| Drive the machine by variant id | Core public API (`ivs_machine_create`) | — | TOOL-11's stated mechanism; `ivs_machine_profile_lookup` already refuses a profile a table does not cover |
| Compute `covered=4/4` | Test tier, reading the four generated includes | — | Two substrates: the macros in the variant includes vs the scratch root's own glob count. **Under D-75 the shipped state generates no variant include at all**, so the figure is computed by the GATE STEP (`tools/check/steps/profile.sh`) from the four REAL base includes' `#define IVS_*_PROFILE_COUNT <n>u` against the base root's own `data/profiles/*.json` glob, and only a `run` manifest moves the read back to the probe's variant root — either way two substrates, never a constant, and the not-run failure mode is a stale base include |
| Compute `live` | Test tier (member-wise diff of the variant chunk against the base chunk) | — | The generator's exit code is not evidence (reproduced) |
| Compare prediction to measurement | Gate (`tools/check/profile-predictions.cmake`, existing) | — | The falsifier owns the comparison; Phase 27 writes rows it can join |
| Print `measured` / `unmeasured` | Gate step (`steps/profile.sh`) | — | Counts read from `data/profiles/measurements/` ∩ the measurable set |
| Deviations | Records tier (appended file, own commit) | — | W19/A10: the frozen prediction is never edited |

## Standard Stack

### Core
| Library / tool | Version | Purpose | Why Standard |
|---|---|---|---|
| CMake script mode (`cmake -P`) | 4.4.3 on this host, `cmake_minimum_required(VERSION 3.25)` in every generator | write the variant root and run the four generators | the tree's only generation mechanism; `IvsPsgDacIndependence.cmake` is the same shape |
| CMake JSON commands (`string(JSON)`) | same | rewrite one `fields.<id>.value` in a copied profile | already used for every profile read (`IvsMemmapTable.cmake:229` onward) |
| Ninja + the `dev`/`release` presets | 1.13.2 / `CMakePresets.json` | build the probe target in dev only | `c-build` builds both presets; the guard is `IVS_FAULT_CONTROLS` |
| POSIX `sh` | — | the step, the harness, the census record | `tools/check/steps/profile.sh` is `#!/bin/sh` and must stay `dash`-clean |

### Supporting
| Item | Purpose | When to Use |
|---|---|---|
| `tests/faults.cmake:202-212` `ivs_fault_exe_core_gen` | the one-consumer template | copy its include-order and object-copy shape; extend to four consumers |
| `tests/faults.cmake:109` `ivs_fault_plain_<stem>` | shared base objects | reuse for the non-consumer core TUs so each variant costs 4 compiles, not 40 |
| `cmake/IvsPsgDacIndependence.cmake:19-40` | copy-mutate-regenerate with `file(REMOVE_RECURSE)` on exit | the scratch-root lifecycle |
| `tools/check/profile-predictions.cmake` | the falsifier and its frozen row | read-only; Phase 27 must not change it |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|---|---|---|
| Compiled probe TU reading positional members | cmake text parse of the generated `.inc` | The text has no member names for 8 of 29 predictions (positions only); a parser is a second dialect that must be kept in step with four generators — refused |
| Compiled probe TU | behaviour-only measurement through the public API | 4 fields have no accessor at all, and many STIC members are only observable after a scripted run; cost and fragility both rise |
| One probe binary per variant | one binary that includes base and variant tables | Impossible in one TU: the includes define the same `static` symbols |

**Installation:** none. No new package, library or header is added by this phase.

## Package Legitimacy Audit

**Not applicable — this phase installs no external package.** It adds one CMake script, one probe
source tree, two `data/expected/*.ids` inventories, 29 measurement JSON files, 29 raw probe logs and
(in A10) one deviation record. `cmake`, `ninja` and the host C compiler are pre-existing and pinned
by `CMakePresets.json` and the gate. No registry lookup is performed and none is needed.

## Architecture Patterns

### System Architecture Diagram

```
                   data/profiles/intv-2609-ntsc-family-p1.json  (the only committed profile)
                                    |
                                    |  copied + one fields.<f>.value rewritten, id rewritten
                                    v
  cmake/IvsProfileVariant.cmake  --->  <scratch>/root-A/data/{profiles/<base>,variant-<f>.json,
                                    |            expected/  (input-bits.ids is read through ROOT)}
                                    |
                 one generator run per root PER GENERATOR, not per variant
                                    v
      <scratch>/root-A/gen/{ivs_profiles.inc, ivs_psg_params.inc,
                            ivs_ctrl_lines.inc, ivs_stic_params.inc}
                                    |
              variant gen dir FIRST on the include path, for four TUs only
                                    v
  +------------------------- probe executable (dev only, not EXCLUDE_FROM_ALL) ---------------+
  |  memsys.c (ivs_profiles.inc)      machine_input.c (ivs_ctrl_lines.inc)                   |
  |  psg_regs.c (ivs_psg_params.inc)  stic_params.c (ivs_stic_params.inc)                    |
  |  + every other core TU from the shared base objects (no .inc, so unshared is waste)      |
  +------------------------------------------------------------------------------------------+
        |                    |                         |                      |
        | ivs_machine_create("<variant-id>")  member read      base chunk    variant chunk
        |  (public API, unchanged ABI)         (mapping tbl)    comparison   comparison
        v                    v                         v                      v
   create-status     observed=<token>            live=0|1 per named member  covered=1/4 per include
        \                    |                         |                      /
         \                   v                         v                     /
          +-------------- probe stdout: one line per field/variant ----------+
                                    |
        one file per variant committed under a raw-log directory
                                    |
                                    v
  data/profiles/measurements/<field>.json   {field, rows:[{id, observed}]}
  data/expected/profile-live.ids            <field> <variant-id> <member> <live 0|1>
  data/expected/profile-measurements-open.ids   rows 0 -> rows 29   (A10)
                                    |
                                    v
  steps/profile.sh -> tools/check/profile-predictions.cmake (UNCHANGED) ->
     field=<id> variant=<dep> member=<name> predicted=<t> observed=<t> differ=<0|1>
     compared=<c> differed=<k>          (31 keys, 29 fields)
                                    |
                                    v
  -- profile pass ... covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n> ... denotation=3/3
```

### Recommended Project Structure
```
cmake/
└── IvsProfileVariant.cmake        # build-tree only: copy data, write N variants, run the 4 generators once per root
tests/
└── profile/
    ├── profile_variant_probe.c    # main: ivs_machine_create + the 29-row member mapping + printing
    ├── profile_variant_members.h  # the committed mapping: field -> {include, expression, render rule}
    └── profile_variant.cmake      # the target wiring (4 consumer copies + shared base objects)
data/expected/
├── profile-live.ids               # <field> <variant-id> <member> <live 0|1>   (+ its own count pin)
└── profile-live-count.ids         # the count pin, profile-selftests-count.ids shape
data/profiles/measurements/
└── <field>.json                   # 29 files, the pre-registered shape
data/expected/profile-measurement-logs/   # one raw probe stdout per variant (discretion: any path under tests/ or data/expected/)
```

### Pattern 1: the scratch root is rebuilt, never committed
**What:** copy the profile and `data/expected/` into a scratch tree, write N variants, run each
generator once over the whole root, remove the tree on every exit path.
**When to use:** always. `data/profiles/` must contain no variant (I12/W20.1/R10), and the falsifier's
`profile-predictions-extra` refuses an orphan prediction file but says nothing about a stray profile —
`profile-duplicate-id` is the limb that catches one.
**Example:**
```cmake
# Source: cmake/IvsPsgDacIndependence.cmake:19-24 (the recipe, copied verbatim in shape)
set(pv_scratch "<build>/profile-variant-root")
file(REMOVE_RECURSE "${pv_scratch}")
file(MAKE_DIRECTORY "${pv_scratch}/data/profiles")
file(COPY "${ROOT}/data/expected" DESTINATION "${pv_scratch}/data")   # input-bits.ids is read through ROOT
```

### Pattern 2: one variant = a copied profile with two edits
**What:** `id` rewritten to a variant id; exactly one `fields.<f>.value` replaced. Object-valued
fields merge (`{**shipped, **variant_value}`) — a replacement would drop sibling keys such as
`memmap.cart_span.hi` and the generator would fail closed.
**When to use:** per variant, before any generator run.
**Example:**
```cmake
# Source: the shape measured this session against the real generators (rc=0 for all 29)
string(JSON pv_doc GET "${base_doc}" ...)            # read the committed profile
string(JSON pv_doc SET "${pv_doc}" id "\"${variant_id}\"")
string(JSON pv_doc SET "${pv_doc}" fields "${field}" value "${variant_value}")
file(WRITE "${pv_scratch}/data/profiles/${variant_id}.json" "${pv_doc}")
```

### Pattern 3: four consumer copies, one include path
**What:** extend `ivs_fault_exe_core_gen`'s single consumer to four, so the probe's tables are the
variant's for all four families. Rebuilding fewer leaves `ivs_stic_params_get(1)` NULL and the probe
reads a base row while claiming a variant.
**When to use:** the probe target itself.
**Example:**
```cmake
# Source: tests/faults.cmake:205-212 (one consumer today)
foreach(consumer IN ITEMS core/src/memmap/memsys.c core/src/machine/machine_input.c
                            core/src/psg/psg_regs.c core/src/stic/stic_params.c)
  get_filename_component(stem "${consumer}" NAME_WE)
  add_library(ivs_pv_obj_${stem} OBJECT "${PROJECT_SOURCE_DIR}/${consumer}")
  target_include_directories(ivs_pv_obj_${stem} PRIVATE "${pv_gen_dir}"          # FIRST
    "${PROJECT_SOURCE_DIR}/core/include" "${PROJECT_SOURCE_DIR}/core/src"
    "${ivs_core_gen_dir}")                                                       # base last, as faults.cmake does
  target_link_libraries(ivs_pv_obj_${stem} PRIVATE ivs_warnings)
  ivs_fault_nodebug(ivs_pv_obj_${stem})
  list(APPEND pv_objs "$<TARGET_OBJECTS:ivs_pv_obj_${stem}>")
endforeach()
# The remaining core TUs come from the shared plain copies (tests/faults.cmake:109),
# NOT from ivs_core: ivs_core already holds the base copies of these four TUs.
```

### Pattern 4: a committed member mapping, not a text search
**What:** one table row per measurable field: `{field, include, C expression over the included
tables, member label}`. 21 rows are literal designated members; 8 rows are positional and need the
expression (`ivs_profile_get(i)->undriven_fill`, `ivs_mm_devices[i][IVS_MEMSYS_DEVICE_PSG8].fill`,
`ivs_psg_params_get(i)->port_dir_output`, ...).
**When to use:** every `observed` read.
**Why it is not a hand-roll:** the alternative (grep the member name in the generated text) works for
21 of 29 and is silently wrong for the other 8 — it reports "absent", which the new
`probe-member-absent` case would then refuse, turning a naming artefact into 8 refusals.

### Pattern 5: the render contract comes from the prediction's own token
**What:** split `observable_expected` into `<member>=<token>`; if `<token>` starts with `$`, render
the observed integer as zero-padded uppercase hex of the token's own width; otherwise render decimal.
**When to use:** every row print and every measurement row. It is the only rule that satisfies
`$00FF` (4), `$00002` (5) and `bus_count=12` (decimal) at once.
**Why it is honest:** the *number* comes from the table; only the radix and the padding come from the
frozen token. Any other rule yields a permanent `differ=1` on at least one field (a formatting
artefact dressed as a finding — CONTEXT forbids exactly this).

### Pattern 6: `live` is member-wise and excludes digests
**What:** extract the variant profile's own chunk from each generated include (the block after
`/* <variant-id> */`, brace-balanced) and compare **only the named members** against the base
profile's chunk. Never compare the whole chunk: `ivs_*_body_digest` and `IVS_*_PROFILE_COUNT` move on
every accepted change, and the falsifier already refuses a prediction that names either
(`profile-predictions-decorative`).
**When to use:** the liveness limb, one row per `<field> <variant-id> <member>`. Multi-member
predictions (7 fields name two members) get one row per member, or one row on the first and a
documented rule — the pinned file's shape is `<field> <variant-id> <member> <live 0|1>`, so the
planner must say which members are enumerated.

### Pattern 7: the measurement commit is A10
**What:** one commit carries the measurement rows, the raw probe output they were copied from, the
`rows 0` → `rows 29` pin flip, the `live` file and its count pin, the two new selftest cases, the
registry rows, the eleven toy mirrors and the phase's own declared count delta. A `differ=1` row
additionally gets an **appended** deviation in its own commit.
**When to use:** once, after the local census.

### Anti-Patterns to Avoid
- **A variant profile under `data/profiles/`** ("just for the probe"): refused by I12/W20.1/R10 and
  caught by `profile-duplicate-id` against the 155-id pin.
- **A second canary, or a canary per family:** W20.1 is a cap, not a preference (two variants priced
  at 4.22 hosted alone).
- **`EXCLUDE_FROM_ALL` on the canary:** `c-build` builds `cmake --build --preset dev`; an excluded
  target is never built and the step would have to build it itself, which is the "producer order"
  trap CONTEXT refuses.
- **A per-field control, golden, rebuild or preset launch:** R11.
- **Editing a prediction to match its measurement:** W19/A10.
- **Making the falsifier carry the variant id:** it prints the dependent id by frozen contract;
  `profile-live.ids` is the separate carrier.
- **Reading `compared` as `measured`:** 31 keys vs 29 fields; the two must have different sources.
- **`cmake -E` text parsing of the generated includes for `observed`:** see Pattern 4.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| Which profiles a table covers | a new coverage check | the four `*_PROFILE_COUNT` macros + `ivs_machine_profile_covered` (`machine.c:62-66`) | already the compiled truth; the macros cannot disagree with the archive the probe links |
| Refusing a profile a table does not cover | a probe-side index bound check | `ivs_machine_create` → `UNKNOWN_PROFILE` (`machine.c:158-160`) | the refusal already exists and is fault-tested (`PSG_TABLE_SHORT`, `CTRL_TABLE_SHORT`, `STIC_TABLE_SHORT`) |
| Compiling one TU against an alternate generated dir | a bespoke build rule | `tests/faults.cmake:202-212` (`GEN_`/`CONSUMER core:<src>`) | the include-order and the base-object sharing are already worked out there |
| Copy-mutate-regenerate-remove | a new scratch lifecycle | `cmake/IvsPsgDacIndependence.cmake:19-40` | proven, removes on every path |
| Prediction/measurement join, both-direction failure | a new comparator | `tools/check/profile-predictions.cmake` | it already reports `differ=0` and `differ=1`, refuses a missing key and refuses an empty comparison |
| A stand-in for a new refusal without a new control directory | a 421st control | `tools/check/steps/profile.sh`'s `profile_selftest_case` harness | 25 cases today, in-step, temp-tree-scoped, count-pinned; `steps=38` and `controls=420` hold |
| Counting the selftest inventory | a printed number | `data/expected/profile-selftests-count.ids` + the `-stale` refusal | the pin already caught a deleted case once |

**Key insight:** every mechanism this phase needs is already in the tree and, in four cases, already
fault-tested. The genuine new work is the *mapping* (name → expression), the *render contract*, and
the *rows* — three narrow, committable artefacts.

## Frozen contracts Phase 27 must not move

| Contract | Where | What may not change |
|---|---|---|
| The falsifier's row | `tools/check/profile-predictions.cmake:497` — `message(STATUS "field=${pfield} variant=${pvar} member=${pmem} predicted=${pv} observed=${mv} differ=${differ}")` | the six field names, their order, and that `variant=` is the **dependent** id |
| The measurement shape | `data/expected/profile-measurements-open.ids:26-27` — `rows 0` / `until phase-27-first-measurement`, with the header's `{"field": ..., "rows": [{"id": ..., "observed": ...}]}` | the two keys; the `-` id for a `none-predicted` field; the pin line is **flipped**, not deleted |
| The prediction pin | `data/expected/profile-predictions.ids` (57 lines: header + 29 `path sha256`) | never edited; `profile-predictions-stale` must stay silent through A10 |
| The measurable set derivation | `tools/check/steps/profile.sh:153` — the kind's own `field=<id> class=measurable` lines | one derivation feeds both the falsifier and `measured`; never the pin's path column |
| The pass line's suffix | `tools/check/steps/profile.sh:1145` | `class-vocab= deferral-vocab= applicable-vocab= discharge-vocab= denotation=` stay a suffix (A-25-04); new tokens splice in the middle |
| The class counts | `data/expected/profile-classes-count.ids` | `predicted` is compared to the pin limb's matched count; a moved figure is a finding |
| `profile-fields.ids` 155 / `unknown-fields=48` | I12 | no field tagged, valued or retagged; `git diff --name-only <start>..HEAD -- data/profiles/` must show only `predictions/` and `measurements/` |
| `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `prefix-files=11` | gate invariants | unmoved |

## Common Pitfalls

### Pitfall 1: the 18-profile cap is on *accumulated regions*, and 19 profiles is the failure
**What goes wrong:** a plan that writes all 29 variants into one scratch root dies inside the memmap
generator on the 19th profile.
**Why it happens:** the cap is on the running total, not on a per-profile count.
**Evidence (verbatim):** `cmake/IvsMemmapTable.cmake:555-557`
```cmake
    if(n_regions GREATER 252)
      mm_fail("more than 253 regions")
    endif()
```
and `set(n_regions 0)` at `:224` sits **before** `foreach(rel IN LISTS mm_profiles)` (`:227`), while
`math(EXPR n_regions "${n_regions} + 1")` is at `:588` **inside** the region loop.
**Reproduced this session:** a 19-profile root → `IvsMemmapTable: data/profiles/intv-v17.json:
memmap.region.gram: more than 253 regions` with the call stack pointing at `:556`.
**How to avoid:** two roots (base + 17, base + 12). Do **not** try 18 + 11 or 17 + 12 "to balance":
any root with 19 profiles fails.
**Warning signs:** `IvsMemmapTable` rc 1 with `more than 253 regions`; the include file absent, so the
consumer TU compiles against the base gen dir and `covered` reads 4/4 while nothing moved.

### Pitfall 2: 8 of the 29 predictions name a member that is not in the generated text
**What goes wrong:** a probe that resolves `generated_member` by searching the include reports
"absent" for 8 fields and either fails to build or refuses them by name.
**Why it happens:** the memmap and psg tables use **positional** initializers for structurally
nested members; only the scalar members carry `.name =`.
**Evidence (measured this session, base includes in `build/dev/core/gen/`):**

| field | named member | appears literally? | the slot that actually moves (measured) |
|---|---|---|---|
| `cpu.interrupt_accept_clears_intff` | `registry_row.intff` | no | registry row token 9 = `interrupt_accept_clears_intff` (base `1u` → variant `0u`) |
| `memmap.cart_span` | `span_row.lo` | no | registry row token 5 = `cart_lo` (`0x4000u` → `0x4100u`) |
| `memmap.device.psg8` | `psg8_record.fill` | no | `ivs_mm_devices[p][IVS_MEMSYS_DEVICE_PSG8].fill` (`0x0000u` → `0x00FFu`) |
| `memmap.device.ram8` | `ram8_record.fill` | no | `..._RAM8].fill` |
| `memmap.device.stic14` | `stic14_record.fill` | no | `..._STIC14].fill` |
| `memmap.device.stub` | `stub_record.fill` | no | `..._STUB].fill` |
| `memmap.undriven_read` | `device_row.fill` | no | **registry row token 4 = `undriven_fill`** (`0xFFFFu` → `0x0000u`) — *not* a device row |
| `psg.mixer.port_dir_bits` | `port_dir_row.output` | no | psg params positional slot 4 = `port_dir_output` (`1u` → `0u`) |

The registry row's field order is frozen by `core/src/memmap/memsys.h:148-175`:
```c
typedef struct ivs_profile_desc {
  char id[IVS_MEMSYS_PROFILE_ID_CAP];
  uint16_t reset_r7;      /* IAB answer for a reset */
  uint16_t iab_value;     /* IAB answer for an interrupt */
  uint16_t undriven_fill; /* memmap.undriven_read */
  uint16_t cart_lo;       /* memmap.cart_span */
```
and the device row by `core/src/memmap/memsys.c:45-50`:
```c
typedef struct ivs_mm_device {
  uint16_t rmask;
  uint16_t fill;
  uint8_t keep; /* 1: a store keeps value & rmask; 0: dropped */
  uint8_t reserved;
} ivs_mm_device;
```
**How to avoid:** a committed 29-row mapping. For `memmap.undriven_read`, the planner must decide —
in writing — whether `device_row.fill` denotes `undriven_fill` (then `differ=0` and `live=1`), or
whether the frozen prediction names a member this tree does not have (then it is the natural first
`probe-member-absent` case and the field is `unmeasured` with its reversal named). Record the decision
where the mapping lives; do not leave it to a comment in the probe.
**Warning signs:** `profile-variant-member-absent` on a field whose mutation demonstrably generated
rc=0; `live=0` on a field whose generated row visibly changed.

### Pitfall 3: the generator's exit code is not liveness
**What goes wrong:** `live` reads the generator rc and reports 29/29 while nothing moved.
**Why it happens:** the generators range-check nothing about *unknown* or *equal* values.
**Reproduced this session (three variants in one 4-profile root, `IvsSticTable.cmake`):**
```
base row           .bus_count = 13u
variant A (12)     .bus_count = 12u   <- the only live row
variant B (13)     .bus_count = 13u   <- equal to shipped, generator rc=0, row identical to base
variant C (typo)   .bus_count = 13u   <- field key `stic.bus.coun` ignored, rc=0, identical
```
**How to avoid:** `live` = a member-wise diff against the base chunk, with the body digest excluded.
**Warning signs:** `live=29` on the first run; a variant row byte-identical to the base row.

### Pitfall 4: one global spelling rule cannot satisfy the frozen tokens
**What goes wrong:** every hex-valued field is a permanent `differ=1`, or a "deviation" records a
formatting artefact as a finding.
**Why it happens:** the profile's own spellings vary in width and radix, and so do the expected
tokens.
**Evidence (measured):**
- generated `0x4100u` — expected `span_row.lo=$4100` (hex, 4)
- generated `0x00FFu` — expected `psg8_record.fill=$00FF` (hex, 4)
- generated `2u` from the profile's `"$00002"` — expected `noise_seed=$00002` (hex, **5**)
- generated `12u` — expected `bus_count=12` (decimal)
**How to avoid:** parse the expected token (prefix `$` → hex, width = the token's digits; else
decimal) and render the observed integer to it. Note the falsifier compares strings
(`if(NOT pv STREQUAL mv)` at `profile-predictions.cmake:492`), so the printed/committed token must be
byte-equal, not numerically equal.
**Warning signs:** a `differ=1` cluster on exactly the hex fields; `$0002` where `$00002` is expected.

### Pitfall 5: the other three memmap fields *do* have an accessor, the four fills do not
**What goes wrong:** the plan declares 7 `unmeasured` where only 4 qualify, or declares 4 `measured`
through an accessor that does not exist.
**Why it happens:** `ivs_mm_devices` is a `static` array inside `memsys.c`, while the registry struct
is reachable through a function.
**Evidence:** `core/src/memmap/memsys.h:189-190`
```c
uint32_t ivs_profile_count(void);
const ivs_profile_desc *ivs_profile_get(uint32_t index);
```
implemented at `core/src/memmap/memsys.c:63`, returning NULL past `IVS_MM_PROFILE_COUNT`. So
`interrupt_accept_clears_intff`, `cart_lo` and `undriven_fill` are readable; `rmask`, `fill`, `keep`
of each device row are readable only by including the generated include in a probe TU (which is what
the probe already does for everything else).
**How to avoid:** see Open Question O1 — the answer decides `unmeasured`, and `unmeasured=0` is the
title's precondition.

### Pitfall 6: `ivs_core` cannot be linked beside a consumer copy
**What goes wrong:** the probe links `ivs_core` and compiles a second `memsys.c`, so the link fails
on duplicate symbols, or (worse) links the base archive and silently reads base values.
**Why it happens:** the core is a static archive of the base objects;
`ivs_core_internal` is headers only.
**Evidence:** `core/CMakeLists.txt:135-136` — `add_library(ivs_core_internal INTERFACE)` with only
`target_include_directories`. The fault harness solves this with per-TU plain copies
(`tests/faults.cmake:109`).
**How to avoid:** non-consumer TUs from `ivs_fault_plain_<stem>`-shaped objects; the four consumer
TUs rebuilt per variant gen dir.
**Warning signs:** `multiple definition of ivs_memsys_init`; or `covered=4/4` with `differ=0` on all
29 rows on the very first run (the base archive won).

### Pitfall 7: the cost figures in the records disagree; price from a measurement
**What goes wrong:** the phase prices from a quoted figure and the milestone's 0.13 of headroom
vanishes.
**Why it happens:** three different scopes were measured and recorded as if comparable.
**Evidence:** `.planning/research/v0.6.0-scoping-cost.md:234` prices the canary at **1.81 hosted**
("priced at the high end", range 0.90–1.08 local); the same file's `:390` gives
`delta_cpu(N)` with **1.71 local at N=1** and `hosted = 2 presets x delta_cpu x 1.675` → 2.86; CONTEXT
records a census of **19.79 local** for 29 variants. Measured this session, generators only: **0.64
local user cpu-s at one profile**, **5.68 at eighteen**. The 1.81 / 2.86 / 19.79 figures therefore
include something the generator-only measurement does not (probe compiles, links, runs).
**How to avoid:** 27-01's checkpoint measures the canary end to end on this host (`/usr/bin/time -p`
around the `c-build` dev configure+build with and without the target), prints the window at its own
start commit, and records the correction where the stale figure lives (R15/I5). Do not average.
**Warning signs:** a pricing sentence that quotes 1.81, 2.86 or 19.79 without a command beside it.

### Pitfall 8: the census is a local act, and the gate keeps only the canary
**What goes wrong:** a plan rationalised into "the gate should re-measure everything to be safe".
**Why it happens:** TOOL-11's text reads "every frozen prediction run against the machine".
**How to avoid:** the 29 rows are produced once, locally, with their commands and measured cost
recorded; the gate regenerates one canary variant and joins the committed rows. W20.1 refuses a
second gate-time variant at review, not by repricing. The I14 sentence carried to the close is the
honest half: a later generator change can falsify a row without the gate noticing.

## Code Examples

### Writing one variant and running the four generators once
```cmake
# Source: cmake/IvsPsgDacIndependence.cmake (the recipe) + IvsMemmapTable.cmake:207 (the glob)
# The root must carry data/expected, or the ctrl generator fails on input-bits.ids.
foreach(gen IN ITEMS IvsMemmapTable IvsPsgTable IvsCtrlTable IvsSticTable)
  execute_process(COMMAND "${CMAKE_COMMAND}" "-DROOT=${pv_scratch}" "-DOUT=${pv_scratch}/gen/${out}"
                  -P "${CMAKE_CURRENT_LIST_DIR}/${gen}.cmake"
                  RESULT_VARIABLE rc ERROR_VARIABLE err OUTPUT_QUIET)
  if(NOT rc EQUAL 0)
    message(FATAL_ERROR "IvsProfileVariant: ${gen} failed on the scratch root: ${err}")
  endif()
endforeach()
```

### The measurement row the falsifier will join
```json
{
  "field": "stic.bus.count",
  "rows": [
    { "id": "-", "observed": "bus_count=12" }
  ]
}
```
```json
{
  "field": "video.delay_exposed_fill",
  "rows": [
    { "id": "video.hdelay.default-pinned.exposed-area", "observed": "video_delay_exposed_fill=1" },
    { "id": "video.vdelay.default-pinned.exposed-area", "observed": "video_delay_exposed_fill=1" }
  ]
}
```
The first shape is the `-` sentinel for a `none-predicted` field
(`data/expected/profile-measurements-open.ids`, header lines 20-25: the token is a declaration, never a
list member). The second carries the two dependent ids the prediction names.

### The `live` inventory row and its pin read
```sh
# data/expected/profile-live.ids: <field> <variant-id> <member> <live 0|1>
# data/expected/profile-live-count.ids:  <token> <n>   -- the profile-selftests-count.ids shape
# recompute, never increment:
awk '!/^#/ && NF' data/expected/profile-live.ids | wc -l
```

### Proving the ancestry A10 owes
```sh
git merge-base --is-ancestor "$(git rev-parse HEAD)" HEAD   # placeholder order assert at plan time
git merge-base --is-ancestor <measurement-commit> <deviation-commit>
```

## State of the Art

No technology moved. The phase uses CMake script mode, the C99 core and POSIX shell, all pinned by
the tree. Relevant in-tree movements that postdate the frozen upstream figures:

| Old Approach | Current Approach | When Changed | Impact |
|---|---|---|---|
| I13's `gates=167 lines=449` | measured `gates=166 lines=459` | plan 26-03 | the phase declares its own delta from the file; I13 is superseded by measurement (R15) |
| `predicted` carried but not compared | compared to the pin limb's matched count | plan 26-03 | a prediction file that stops matching its pin is a finding |
| the falsifier counting result lines | counting distinct `<field>/<id>` keys | 26-REVIEW L-4 | `compared=31`, not 29 — which is why `measured` needs its own source |

**Deprecated/outdated:** `r = cpu_s / build_s` (retired at v0.2.0, lesson 29) — do not re-derive it in
the checkpoint; and `data/expected/profile-measurements-open.ids`' `rows 0` after A10 (flipped, not
deleted).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|---|---|---|
| A1 | A probe TU that includes the variant's generated include may read the `static` tables directly, and that read counts as "a committed read" for the `unmeasured` test | Pattern 4, O1 | If it does not count, the 4 device fills are `unmeasured`, `measured=25`, and the milestone's title is not earned (K2 path) |
| A2 | The `variant_value` for an object-valued field is a **merge** into the shipped value, not a replacement | Pattern 2 | Replacement drops `hi`/siblings and the generator fails closed; a plan that replaces gets rc 1 on ~7 fields |
| A3 | `live` should be evaluated per named member (one row per member), not per profile row | Pattern 6, O4 | If it is per row, 7 multi-member fields have one ambiguous row and the count pin changes |
| A4 | The canary's end-to-end cost can be measured on this host to within the 1 s hosted resolution | Pitfall 7 | If not, the checkpoint cannot correct 1.81 vs 2.86 and the phase prices blind |

## Open Questions

**Status: RESOLVED (phase 27 plans 27-01..27-04).** Each question below is settled in writing, and
where the plan set departs from the recommendation the departure and its reason are recorded here
rather than left implicit.

- **O1** → resolved as recommended: the four `memmap.device.*.fill` fields are `measured` through the
  probe's committed compiled table read, with the reversal printed (27-01's O1 paragraph, 27-03's
  branch record).
- **O2** → resolved as recommended: `device_row.fill` denotes the registry row's `undriven_fill`
  (`memsys.h:152`), `differ=0 live=1`, reversal recorded (27-01's O2 paragraph).
- **O3** → resolved as recommended: the canary is measured end to end at 27-01's own start commit and
  the stale figures are corrected where they live (27-01 Task 2, the appended note).
- **O4** → **resolved AGAINST the recommendation, deliberately.** The recommendation here was one row
  per NAMED MEMBER (36 rows: the seven two-member predictions each gaining a second row) with the
  pass line's `live=` counting fields all of whose members moved. The plan set takes **one row per
  FIELD — 29 rows** — with the member column carrying the prediction's own `observable` label and
  nothing joining on it. Reason: `live` is already computed from two substrates that cover BOTH
  members (the variant's whole generated profile piece diffed against the base profile's, plus the
  prediction's own named member), which is the conservative direction, and the exit token TOOL-11
  asks for is a FIELD figure that must stay comparable to `measurable=29`; a 36-row file would make
  the pinned file and the exit token count different things. Reversal, recorded in 27-01's O4
  paragraph and in `data/expected/profile-live.ids`'s header: append the seven member rows, recompute
  the count pin from the file, and move no consumer — nothing joins on the member column.

1. **O1 — do the four `memmap.device.*.fill` fields count as `measured`?**
   - What we know: `ivs_mm_devices` is `static` (`memsys.c:799` generated), no accessor exists, and
     the probe must include the generated table anyway to read the other 25 fields. The probe source
     is committed, so a table read from it is reproducible by a stranger.
   - What is unclear: whether CONTEXT's "no committed accessor and no behavioural read" intends to
     exclude a probe-side table read. Read strictly, it does; read functionally, the probe's mapping
     is the committed accessor.
   - **Recommendation:** count them measured, and print the reversal condition for the *behavioural*
     read that does not exist ("`ivs_mm_devices` has no public accessor; the observed value is the
     probe's committed table read of `ivs_mm_devices[i][DEVICE].fill`"). Then `unmeasured=0` unless a
     prediction names an unresolvable member (`memmap.undriven_read` is the candidate — see O2), and
     the exit prints `measured=29`. State the alternative (`measured=25`, title not earned) in the
     plan so the verifier can check the branch actually taken.

2. **O2 — what does `memmap.undriven_read`'s `device_row.fill` denote?**
   - What we know: the mutation moves the registry row's `undriven_fill` (`0xFFFFu` → `0x0000u`), not
     any device row; `memsys.h:152` labels that member `/* memmap.undriven_read */`.
   - What is unclear: whether `device_row.fill` was written as a loose synonym for "the fill on this
     row" or is a naming defect.
   - **Recommendation:** treat it as `undriven_fill` and record the equivalence in the mapping table
     with the `memsys.h:152` citation. That yields `differ=0`/`live=1` without touching the frozen
     prediction (W19). If the plan prefers the strict reading, `memmap.undriven_read` becomes the
     `probe-member-absent` stand-in's real subject and the field is `unmeasured` — a defensible but
     costlier branch.

3. **O3 — which cost figure is the phase's?**
   - What we know: three figures exist (1.81 canary hosted, 2.86 from 1.71 local, 19.79 census local)
     and a fresh generator-only measurement gives 0.64 / 5.68 local.
   - What is unclear: what the recorded figures included, and therefore what the canary's real
     hosted delta is.
   - **Recommendation:** 27-01 measures the canary end to end at its own start commit, prints the
     window it measured at, and records the correction as an appended note where the stale figure
     lives (R15). Price the phase from that measurement; do not average, do not quote.

4. **O4 — one `live` row per member or per field?**
   - What we know: the pinned shape is `<field> <variant-id> <member> <live 0|1>`; 7 predictions name
     two members (`bus.line_sample_lag_cpu_cycles`, `stic.bus.fetch_offset_cpu_cycles`,
     `stic.bus.first_start_cpu_cycles`, `video.border_follows_delay` plus its sibling member, and the
     two derived `_ticks` pairs).
   - What is unclear: whether the count is 29, 36 or something else; CONTEXT does not fix it.
   - **Recommendation:** one row per named member and a count pin computed from the file
     (`awk`), with the field-level `live=<n>` on the pass line counting **fields all of whose members
     moved**. That keeps the exit token comparable to 29 while the pinned file stays checkable.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| `cmake` (script mode + `string(JSON)`) | variant write, all four generators, the falsifier | yes | 4.4.3 | — |
| `ninja` | `c-build` presets | yes | 1.13.2 | — |
| C compiler | probe + core objects | yes | Apple clang 21.0.0 | — |
| `python3` | not required by the phase; used here for research arithmetic only | yes | 3.15.2 | awk/sh |
| POSIX `sh` and `dash` | `gate.sh` both shells, `steps/profile.sh` | yes | system | — |
| `docker` | W16's container gate at the phase exit | not exercised in this research | — | `not run: <reason>`, never a pass |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none identified.

## Validation Architecture

`workflow.nyquist_validation` is `true` in `.planning/config.json`, so this section is required.

### Test Framework
| Property | Value |
|---|---|
| Framework | the project's own gate: `tools/gate.sh` → `tools/check/steps/profile.sh` (POSIX sh) + `tools/check/profile-predictions.cmake` + the in-step `profile_selftest_case` harness |
| Config file | `tools/check/steps/profile.sh` (harness), `data/expected/profile-selftests.ids` (inventory), `data/expected/profile-selftests-count.ids` (count pin) |
| Quick run command | `sh tools/check/steps/profile.sh` with `ROOT`, `CHECK_DIR`, `FILELIST` set (or the whole `sh tools/gate.sh`) |
| Full suite command | `sh tools/gate.sh` then `dash tools/gate.sh`, sequentially, then `cmp` on the two logs (lesson 33) |

### Phase Requirements → Test Map
| Req | Behavior | Test Type | Automated Command | File Exists? |
|---|---|---|---|---|
| TOOL-11 (a) | the canary variant is built in the dev preset and exists | build | `cmake --build --preset dev` then test -x the probe binary | ❌ Wave 0 |
| TOOL-11 (b) | a missing canary is refused by name, not by producer order | unit (in-step case) | the new `selftests` cases via `profile_selftest_case` | ❌ Wave 0 |
| TOOL-11 (c) | `covered=4/4` is read from four macros against the scratch glob count | gate | the step's own print, compared to the new pin | ❌ Wave 0 |
| TOOL-11 (d) | `live` can be 0 (mutation dropped) | unit (in-step case) | new case `variant-not-live` → `profile-variant-not-live: <variant>/<member>` | ❌ Wave 0 |
| TOOL-11 (e) | a probe naming an absent member is refused by name | unit (in-step case) | new case `probe-member-absent` → `profile-variant-member-absent: <field>/<member>` | ❌ Wave 0 |
| TOOL-11 (f) | the comparison prints both `differ=0` and `differ=1` | gate | already proven by `predictions-differ-zero` / `predictions-differ-one` | ✅ |
| TOOL-11 (g) | 29 rows join the 29 predictions, `compared=31 differed=<k>` | gate | `tools/check/profile-predictions.cmake` (unchanged) | ✅ |
| TOOL-11 (h) | `measured` is a field count from the measurements directory, not `compared` | gate | the step's `measured=` vs a pin in `data/expected/profile-classes-count.ids`-shape | ❌ Wave 0 |
| TOOL-11 (i) | no field's tag/value/digest/golden moves; `profile-fields.ids` stays 155 | gate | `git diff --name-only <start>..HEAD -- data/profiles/` + the 155-id pin + `goldens=29` | ✅ |
| TOOL-11 (j) | the prediction freeze is an ancestor of the first measurement commit | review+git | `git merge-base --is-ancestor` (the freeze commit is from Phase 26) | ✅ (freeze) / ❌ (the assert) |
| TOOL-13 (context) | the pins still recompute through A10 | gate | `profile-predictions-stale` silent (29 sha256) | ✅ |
| hygiene | no residue; both shells byte-identical; container gate or `not run` | gate | `sh tools/hygiene.sh --tree`, `cmp`, `sh tools/gate-linux.sh` | ✅ |

### Sampling Rate
- **Per task commit:** `sh tools/check/steps/profile.sh` (its own run, ~1 s class) plus the two
  affected selftest cases.
- **Per wave merge:** `sh tools/gate.sh` then `dash tools/gate.sh`, sequentially, `cmp` the logs.
- **Phase gate:** full gate green under both shells + the container gate (`W16`) with its log copied
  first + `hygiene.sh --tree` + `measured=<n>` printed from file.

### Wave 0 Gaps
- [ ] `tests/profile/profile_variant_probe.c` and the committed mapping — no probe source exists
- [ ] `cmake/IvsProfileVariant.cmake` — the variant script does not exist
- [ ] `data/expected/profile-live.ids` + `data/expected/profile-live-count.ids`
- [ ] `data/profiles/measurements/` — the directory does not exist yet
- [ ] the two new selftest cases and the `selftests 25` → `27` pin
- [ ] the registry rows and the eleven toy mirrors, with `gates`/`lines` recomputed from the file
- [ ] the probe-is-dev-only check: a release-preset build must not build it (assert, not assume)

## Security Domain

`security_enforcement` is `true` (ASVS level 1, `block_on: high`).

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---|---|---|
| V2 Authentication | no | no principal exists in this phase |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | yes | the 29 prediction files and the measurement rows are parsed by `string(JSON)` with `ERROR_VARIABLE` and refused by name (already implemented: `profile-predictions-empty/-field/-member/-dependents/-measured`) |
| V6 Cryptography | no | `cmake -E sha256sum` is used for identity only (the pin), never as a security boundary |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| A FIFO or non-regular file planted at a pinned or globbed path hangs the gate | Denial of service | W21: `file(SIZE)` stat-before-open, then refuse by name — already implemented at `profile-predictions.cmake` (pin limb and measurement limb); the probe must not open a candidate path without the same guard |
| A committed measurement that is a transcription, not a measurement | Repudiation (of the evidence) | the raw probe stdout is committed beside the rows (CONTEXT's decision); the row alone cannot distinguish the two |
| A variant profile committed into `data/profiles/` | Tampering (with the shipped profile set) | I12 + `profile-duplicate-id` + the printed `git diff --name-only` limb |
| A later generator change silently falsifying committed rows | Repudiation | I14's printed sentence at the exit and the close; the canary narrows the gap and does not close it |
| A prediction edited to match its measurement | Tampering (with the pre-registration) | W19/A10: appended deviation in its own commit; the 29 pins still recompute |

No new attack surface is added: the probe is a dev-only build target, it reads only
project-authored committed fixtures and a scratch root, and it is not installed, not registered with
ctest and not run by `pkg-install`.

## Project Constraints (from AGENTS.md)

Actionable directives this research and the plan must honour:

1. **Automate repeatable verification; shift left.** Every check needs its three artefacts (the
   mechanism, the token, the stand-in) and CI takes a check only for a distinct recurring failure at
   a useful cost. Nothing new enters CI this phase (I1).
2. **Clean up after yourself.** Every process, background job, temp tree and connection started is
   terminated and removed before hand-off. The census's scratch roots under `/tmp` or `build/` are
   removed on every exit path (this research removed a 145 MB scratch tree it created).
3. **Never re-ask what a record answers.** Read `.planning/ops/INDEX.md` first; the cost allowance is
   D-58, the scratch-root decision D-67, the variant prohibition R10, the measurement-is-not-a-decision
   rule R1/W14′.
4. **Recompute, never quote.** Every count in the plan names its file and the plan's own start commit
   sha; a quoted figure that disagrees with the file is a defect to correct where it lives (R15).
5. **Keep deterministic machine behaviour separate from filesystems, clocks, presentation and
   devices.** The probe's I/O is a scratch root and committed fixtures; it must not read a wall clock,
   a device or the network.
6. **Rights-bearing material stays out.** No third-party byte, digest or owner image enters a tracked
   path (R3/R14); the probe loads only project-authored fixtures.
7. **Label claim kinds separately.** This phase mints no claim; its artefacts are evidence tier
   `none` (W14′.2), a prediction is a pre-registration and a measurement is an observation of this
   tree against itself (`GUARDRAILS-v0.6` §3).
8. **Keep `main` green, no host-path or tilde literals in tracked text, no unbalanced brackets in
   public-header prose** (lessons 9, 25 — describe a shape, never paste the literal).

## Sources

### Primary (HIGH confidence)
- `cmake/IvsMemmapTable.cmake:207, 224, 227, 555-557, 588, 795-796` — the glob, the accumulated
  region counter and the cap (read and executed)
- `cmake/IvsPsgTable.cmake:198, 602`; `cmake/IvsCtrlTable.cmake:47, 160, 273`;
  `cmake/IvsSticTable.cmake:247, 792` — the four globs and the four `*_PROFILE_COUNT` macros
- `core/src/memmap/memsys.c:45-50, 56, 63-67`; `core/src/memmap/memsys.h:148-175, 189-190` — the
  device and registry structs, the include site and `ivs_profile_get`
- `core/src/machine/machine.c:62-66, 150-165, 201-262` — `ivs_machine_profile_covered`, the id
  lookup and its `UNKNOWN_PROFILE` refusal
- `core/src/machine/machine_input.c:33`; `core/src/psg/psg_regs.c:16`; `core/src/stic/stic_params.c:11`
  — the other three includers
- `tests/faults.cmake:109, 197-212` — plain copies and the one-consumer `GEN_` template
- `core/CMakeLists.txt:54-118, 135-136`; `CMakePresets.json`; `tests/CMakeLists.txt:678` — the core
  generator wiring, the INTERFACE-only internal target and the dev-only guard
- `tools/check/profile-predictions.cmake` (read in full, 521 lines) — the pin limb, the content limb,
  the falsifier, the `differ` comparison at `:492`, the row print at `:497`, the key-count comment
- `tools/check/steps/profile.sh:1-45, 100-260, 580-700, 1020-1146` — the three-kind loop, `pstate`,
  the `MEASURABLE` derivation at `:153`, the selftest harness and the single pass-line `printf`
- `data/expected/profile-measurements-open.ids`, `profile-predictions.ids`,
  `profile-selftests.ids`, `profile-selftests-count.ids`, `important-gates-count.ids`,
  `core-generated.ids`, `profile-fields.ids`
- `data/profiles/intv-2609-ntsc-family-p1.json` and all 29 `data/profiles/predictions/*.json`
- Executions in this session (all scratch trees removed afterwards): 19-profile cap reproduction; the
  three-variant liveness reproduction; the four-generator timing at 1 and 18 profiles; the per-field
  mutation census over all 29 predictions; the member-slot resolution for the 8 symbolic members

### Secondary (MEDIUM confidence)
- `.planning/phases/27-the-measured-set/27-CONTEXT.md` and `27-DISCUSSION-LOG.md` — the frozen
  decisions and the alternatives refused
- `.planning/ops/GUARDRAILS-v0.6.md` §1.3 (W18–W23), §1.4 (I12–I14, C5–C7, R9–R16), §1.5 (A7–A11),
  §2, §3, §4 — the rule set this phase obeys
- `.planning/research/v0.6.0-scoping-cost.md:163, 234, 289-302, 311-320, 376-401` — the cost
  arithmetic and the lever order L1–L6
- `.planning/ops/PLAN-LESSONS.md` lessons 18–22, 30–34 — the applicability of each to this phase
- `.planning/ROADMAP.md:43, 138, 372-390` and `.planning/REQUIREMENTS.md:41-82, 197-205` — the phase's
  goal, criteria, cost line and plan split

### Tertiary (LOW confidence)
- The canary's hosted cost delta: no figure in this document is a hosted measurement. Pitfall 7's
  numbers are local user cpu-s on this host, and the 1.675 local-to-hosted factor is the scoping
  pass's, not a measurement.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — no new dependency, every mechanism read in source and four of them executed
- Architecture: HIGH — the four-consumer shape, the include order, the object-sharing constraint and
  the mapping requirement are all read from the tree and reproduced
- Member mapping and render contract: HIGH on the mechanics (all 29 mutations executed), MEDIUM on two
  judgement calls (O1, O2) that the plan must settle in writing
- Pitfalls: HIGH — each of pits 1–4 and 6 was reproduced, not inferred
- Cost: MEDIUM — the local generator measurements are exact; the hosted delta is unmeasured and the
  three published figures disagree (O3)
- Validation: HIGH on the existing machinery, MEDIUM on the exact shape of the new `live` count (O4)

**Research date:** 2026-11-30
**Valid until:** 2026-12-30 for the machinery (stable, in-tree); 7 days for the cost figures, which
must be re-measured at 27-01's own start commit regardless (I4/I5/R15).
