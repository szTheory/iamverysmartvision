---
phase: 27-the-measured-set
plan: 01
subsystem: build/variant-profile-probe
tags: [tool-11, w20, w20.1, w20.2, w19, w21, i12, r10, variant-scratch-root, dev-only-probe, measured-cost, o1, o2, o3, o4, a10-first-half]

requires:
  - phase: 26-classify-and-freeze
    plan: 03
    provides: the 29 frozen predictions with each field's `variant_value`, `observable`, `observable_expected` and `dependents`; the A9 freeze; the falsifier
  - phase: 26-classify-and-freeze
    plan: 02
    provides: the measurable set (29) and each row's legal alternate value and the member it moves
  - phase: 03-core-decode
    provides: the four table generators, the four consumer TUs, `tests/faults.cmake`'s plain copies and `GEN_`/`CONSUMER` include order, `ivs_machine_create` / `ivs_machine_storage_requirements`

provides:
  - "cmake/IvsProfileVariant.cmake: a build-tree script that removes its scratch root, copies data/expected and the base profile, writes one variant per manifest line from the prediction's own variant_value (MERGING an object-valued one), refuses a manifest over 17 fields by name, runs the four generators once each, and prints `variants=<n> root=<out>`"
  - "data/expected/profile-variant-canary.ids: the one-line canary declaration, with its recompute command"
  - "tests/profile/profile_variant_members.h: the committed name-to-read mapping (the canary's one row) and the token render rule derived from `observable_expected`"
  - "tests/profile/profile_variant_probe.c: a dev-only probe that includes the variant ivs_profiles.inc itself, drives ivs_machine_create on the variant id, prints covered=4/4 from the four PROFILE_COUNT macros against the root's glob, and prints one field's observed/base tokens with live=1 from two substrates"
  - "tests/profile/profile_variant.cmake + tests/CMakeLists.txt: the target wired inside if(IVS_FAULT_CONTROLS), not EXCLUDE_FROM_ALL, never linking ivs_core"
  - "core/src/memmap/memsys.h: ivs_mm_region and ivs_mm_device, so a probe TU can read a device row's fill slot"
  - ".planning/research/v0.6.0-scoping-cost.md section 11: the canary measured end to end, 1.81 marked SUPERSEDED, 2.86 explained, 19.79 pointed at the census record, and the lever verdict"
affects: [plan 27-02 (the 29-row mapping, the two in-step cases, the live pin, the gate limb), plan 27-03 (the census and its rows), plan 27-04 (the exit tokens, the registry rows, the TOOL-11 flip), the phase cost checkpoint]

actuals:
  tokens: 12253   # chars/4 over `git diff f8393a20..HEAD` (49,010 chars) at SUMMARY write
  tasks: 2
  commits: 2      # MEASURED: git rev-list --count f8393a20..HEAD = 2
  plan_head_before: f8393a20fc40310b8b45050c35f1a9f8991bac03
  plan_head_after: 3dfb9e0e6763a4946a5248c117ea2e75176575f9
  estimate_tokens: 100000

tech-stack:
  added: []
  patterns:
    - "a variant profile lives only in a build-tree scratch root the script REMOVES before writing it, so a second run cannot inherit a stale table (W20/R10/I12)"
    - "an object-valued `variant_value` is a MERGE into the shipped object, never a replacement: a replacement drops the siblings and the generator fails closed"
    - "the probe compiles its own copies of the four consumer TUs against the variant generated directory (that directory FIRST, the base generated directory last) and takes every other core TU from the fault harness's plain copies, never from ivs_core"
    - "liveness is TWO substrates in one include: the variant's generated profile piece against the base profile's piece from the SAME include (the memmap registry lines carry a root-global region counter, so a cross-file diff is not discriminating), plus the named member's compiled value"
    - "covered is TWO substrates: the four generated `IVS_*_PROFILE_COUNT` macros against the scratch root's own profile glob"
    - "the render shape comes from the prediction's own token, because the frozen expectations mix `$00FF` (4), `$00002` (5) and decimal"
    - "all eight file-scope `static const` tables an included generated file defines are named in `(void)` references on one line, because `-Wall`'s `-Wunused-const-variable` plus the presets' `-Werror` make a missing one a build failure"

key-files:
  created:
    - cmake/IvsProfileVariant.cmake
    - data/expected/profile-variant-canary.ids
    - tests/profile/profile_variant.cmake
    - tests/profile/profile_variant_probe.c
    - tests/profile/profile_variant_members.h
    - .planning/phases/27-the-measured-set/27-01-SUMMARY.md
  modified:
    - tests/CMakeLists.txt
    - core/src/memmap/memsys.h
    - core/src/memmap/memsys.c
    - .planning/research/v0.6.0-scoping-cost.md
    - .planning/ROADMAP.md
    - .planning/STATE.md

key-decisions:
  - "the variant id is `<base>-variant-<field>` with every non-[a-z0-9] character of the field id written as '-', NOT the plan's literal `<base>-variant.<field>`: cmake/IvsMemmapTable.cmake:241 accepts a profile id only as ^[a-z0-9][a-z0-9-]*$ of at most 63 characters, and the generator refuses a dot. The field id is recovered from manifest column 1, so nothing joins on the variant id's spelling"
  - "O1 taken as recommended: the four `memmap.device.*.fill` fields will be `measured` through the probe's committed compiled table read of `ivs_mm_devices`, with the reversal printed. This task ships the mechanism (the typedefs move into memsys.h, the probe includes the table); the four rows land with plan 27-03's 29-row mapping, so today all eight tables are `(void)`-named and none is read"
  - "O2 taken as recommended: `memmap.undriven_read`'s `device_row.fill` denotes the registry row's `undriven_fill` (`core/src/memmap/memsys.h:152`); the frozen prediction is never edited (W19)"
  - "O3: the canary is priced from this plan's own measurement, 1.81 is marked SUPERSEDED rather than edited, 2.86 is explained as a cold-configure quantity and 19.79 is pointed at 27-03's census record; nothing is averaged"
  - "O4 taken as the plan set decided (against the research recommendation): one `live` row per FIELD, 29 rows, the member column carrying the prediction's own `observable` label verbatim"
  - "the release preset proves its own absence: no `ivs_pv_probe` target, `ninja: error: unknown target`, no release binary. So the canary is charged to the one preset that builds it, not to two"
  - "the canary's measured cost (4.12 hosted) exceeds the 1.94 of room the 5.6 ceiling leaves, and the pre-committed lever order L1-L6 is exhausted; the note records C6's debt row and escalates the keep-or-drop decision rather than unilaterally removing a locked CONTEXT decision"

metrics:
  duration: "about 70 minutes (two tasks, two commits, plus the gate runs)"
  completed: 2026-11-30
  gate: "sh and dash both `gate: PASS steps=38/38 controls=420/420 gates=166 lines=459 fields=155 unknown-fields=48 profile-selftest=25/25`, identical after normalising the measured step-time lines; hygiene pass mode=tree"
status: complete
---

# Phase 27 Plan 01: One Variant, Four Tables, One Field, End to End Summary

TOOL-11's mechanism now exists and is proved on one field: a build-tree script writes a scratch root
holding the base profile plus **exactly one** variant, the four generators run once over that root, and
a dev-only probe compiles its own copies of the four consumer TUs against the variant tables, drives
`ivs_machine_create` with storage sized by `ivs_machine_storage_requirements`, and prints
`covered=4/4`, `machine=ok profile-index=0` and one field's `observed`/`base` tokens with `live=1`.
Nothing under `data/profiles/` moved, and the gate is green at the unmoved counts under both shells.

## The window at this plan's start commit (I4/I5, R15)

```sh
$ git rev-parse HEAD
f8393a20fc40310b8b45050c35f1a9f8991bac03
$ tail -5 .planning/ci-runs.tsv | cut -f8,10,13
36	140	424
42	167	529
36	144	432
36	134	428
41	159	519
$ for c in 8 10 13; do printf 'col%s median: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n | sed -n 3p; done
col8 median: 36
col10 median: 144
col13 median: 432
```

`build_s` **36**, `gate_s` **144**, `cpu_s` **432** over 129 data rows. The plan's `<context>` quoted
the same three medians against `923aab39`; they recompute identically here, so no quoted figure in
this SUMMARY is a quotation — each is read from the file at this commit.

The counts, each from its own file, all unmoved by this plan:

```sh
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=166 lines=459
$ awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l          # 25
$ ls tools/check/steps/*.sh | wc -l                                      # 38
$ ls -d tools/check/controls/*/ | grep -v '_good' | wc -l                # 420
$ cat data/expected/faults/*.ids | grep -v '^#' | awk 'NF' | wc -l       # 238
$ ls data/golden/ | wc -l                                                # 29
$ awk '!/^#/ && NF' data/expected/profile-fields.ids | wc -l             # 155
```

## Task 1 — the script's value line and the four tables it wrote

```
$ cmake --build --preset dev --target ivs_pv_probe_canary
[1/8] Generating the variant-profile canary tables (one variant, four tables)
-- variants=1 root=<repo>/build/dev/profile-variant/canary
[2/8] Building C object tests/CMakeFiles/ivs_pv_obj_stic_params.dir/__/core/src/stic/stic_params.c.o
[3/8] Building C object tests/CMakeFiles/ivs_pv_obj_psg_regs.dir/__/core/src/psg/psg_regs.c.o
[4/8] Building C object tests/CMakeFiles/ivs_pv_obj_machine_input.dir/__/core/src/machine/machine_input.c.o
[5/8] Building C object tests/CMakeFiles/ivs_pv_obj_memsys.dir/__/core/src/memmap/memsys.c.o
[6/8] Building C object tests/CMakeFiles/ivs_pv_probe_canary.dir/profile/profile_variant_probe.c.o
[7/8] Linking C executable tests/ivs_pv_probe_canary
```

The four generated includes, each with exactly one `PROFILE_COUNT` macro reading `2u` (two profiles:
the variant and the base):

| include | `#define` | value |
|---|---|---|
| `ivs_profiles.inc` | `IVS_MM_PROFILE_COUNT` | `2u` |
| `ivs_psg_params.inc` | `IVS_PSG_PROFILE_COUNT` | `2u` |
| `ivs_ctrl_lines.inc` | `IVS_CTRL_PROFILE_COUNT` | `2u` |
| `ivs_stic_params.inc` | `IVS_STIC_PROFILE_COUNT` | `2u` |

## Task 1 — the two probe runs, verbatim

Accept path:

```
$ build/dev/tests/ivs_pv_probe_canary intv-2609-ntsc-family-p1-variant-video-mob-line-sample \
      intv-2609-ntsc-family-p1 build/dev/profile-variant/canary build/dev/core/gen ; echo rc=$?
machine=ok profile-index=0
covered=4/4
field=video.mob_line_sample variant=intv-2609-ntsc-family-p1-variant-video-mob-line-sample member=.video_mob_line_sample observed=video_mob_line_sample=1 base=video_mob_line_sample=0 live=1 table=ivs_stic_params.inc
rc=0
```

Near-miss (the negative limb):

```
$ build/dev/tests/ivs_pv_probe_canary no-such-variant intv-2609-ntsc-family-p1 \
      build/dev/profile-variant/canary build/dev/core/gen ; echo rc=$?
profile-variant-missing: no-such-variant
rc=1
```

`profile-index=0` is read back from `ivs_machine_info`, not from the probe's own scan, and it is the
sorted-glob index: the variant's file
`intv-2609-ntsc-family-p1-variant-video-mob-line-sample.json` sorts before
`intv-2609-ntsc-family-p1.json` (`-` 0x2D < `.` 0x2E) in the four generators' `list(SORT)` of
relative paths, which was asserted directly:

```sh
$ (cd build/dev/profile-variant/canary/data/profiles && ls *.json | LC_ALL=C sort | head -1)
intv-2609-ntsc-family-p1-variant-video-mob-line-sample.json
```

## Task 1 — the release-preset absence, proved not assumed

```sh
$ cmake --build --preset release --target help | grep -c ivs_pv_probe
0
$ cmake --build --preset release --target ivs_pv_probe_canary
ninja: error: unknown target 'ivs_pv_probe_canary'
$ ls build/release/tests/ivs_pv_probe_canary
No such file or directory
```

The target is wired inside the existing `if(IVS_FAULT_CONTROLS)` block (`tests/CMakeLists.txt:678`),
which only the dev preset sets, so release never configures or builds it. It is **not**
`EXCLUDE_FROM_ALL`, so `c-build`'s `cmake --build --preset dev` builds it.

Also measured: the probe's TU recompiles with **zero** `warning:` lines under `ivs_warnings` and the
presets' `-Werror` (after `touch tests/profile/profile_variant_probe.c`), and the eight distinct
`(void)ivs_mm_*` references are exactly 8:

```sh
$ grep -o '(void)ivs_mm_[a-z_]*' tests/profile/profile_variant_probe.c | sort -u | wc -l
8
```

## Task 2 — the canary measured end to end, and the hosted arithmetic

Three alternated pairs at the start commit, `/usr/bin/time -p`, each "with" run preceded by removing
the scratch root so the generators actually re-ran; the "without" run is the same build up to date:

```sh
rm -rf build/dev/profile-variant/canary
/usr/bin/time -p cmake --build --preset dev --target ivs_pv_probe_canary   # with
/usr/bin/time -p cmake --build --preset dev --target ivs_pv_probe_canary   # without
```

| run | with: real / user / sys | without: real / user / sys |
|---|---|---|
| 1 | 2.25 / 2.23 / 0.28 | 0.03 / 0.02 / 0.01 |
| 2 | 2.23 / 2.22 / 0.27 | 0.03 / 0.02 / 0.01 |
| 3 | 2.23 / 2.21 / 0.26 | 0.03 / 0.02 / 0.01 |

Median `user+sys` with = **2.49**, without = **0.03** -> measured local delta **2.46 cpu-s** (wall
delta 2.20 s). Decomposition at the same root (four `cmake -P` runs, two profiles): `IvsMemmapTable`
0.45, `IvsPsgTable` 0.15, `IvsCtrlTable` 0.33, `IvsSticTable` 1.04 — about 1.97 of the 2.46 is the four
generators, about 0.4 the five compiles and the link. The same four generators on the one-profile real
tree cost 0.96 in the same session, so the host carried roughly a 1.5x load factor (load average
3.6-7.0 on 18 cores) against the 0.64 the scoping pass recorded.

    hosted = 1 preset x 2.46 local cpu-s x 1.675 = 4.12 hosted cpu-s

The **release preset's delta is zero**, measured above, so the one-preset multiplier is not an
assumption.

**Frozen arithmetic, printed as required:** cumulative **2.590**, frozen 27+29 **2.88**,
`2.590 + 2.88 = 5.47` under **5.6**, spare **0.13**.

**Measured arithmetic from the same 2.590:** Phase 27 = `(2.74 - 1.81) + 4.12 = 5.05`; the milestone =
`2.590 + 5.05 + 0.14 = 7.78`, over the 5.6 ceiling by **2.18**. The room the ceiling leaves for the
canary is `1.81 + 0.13 = 1.94`, and the measurement is **4.12**.

### The lever verdict

**`lever-required`.** The pre-committed order (cost scoping §4.1) is exhausted for this item: **L1** is
already taken (the canary *is* L1; its literal "one generator" clause is the one part this phase cannot
take, because four consumer TUs must see the variant tables or the probe reads a base row — a weaker
check, not a cheaper one); **L4** and **L6** are inside L1 and save nothing separately (L6 is
implemented: release builds nothing here); **L2** and **L3** are already taken by this phase's shape
(the two stand-ins are in-step selftest cases at 0.10, not a 0.31 control directory; the probe is one
build target, not one process per field); **L5** is taken at the opening (D-73). No check, oracle,
golden or pinned-default test was proposed as the lever and none was weakened.

C6's debt row is therefore the outcome the arithmetic records:
`canary: not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining`.
That row records that the canary cannot be **afforded**, not that a check was weakened, and it is not a
pass. The decision it forces — keep the canary and reprice Phase 27 to 5.05 with the milestone at 7.78,
or take the debt row and lose the phase's only gate-time read of a generated variant table — belongs to
the orchestrator, because removing the canary changes a locked CONTEXT decision and this plan's own
verified acceptance criteria. The mechanism itself is built and proved here.

## The appended cost note (section 11 of the scoping record)

The note is appended, never an edit of a frozen line (W9/I9), and opens with its own heading naming
plan 27-01 and the start commit `f8393a20`. It states: the measurement with its command and its three
runs; that §3.3's `1.81 hosted` is **SUPERSEDED** by it (it priced the `IvsSticTable`-only canary at
1.08 local, a shape this phase cannot use); that §4's `2.86` is a **different quantity** — a cold
configure (`cmake --preset dev`) plus a full build of a copied tree, which `c-build` does not repeat;
that 27-CONTEXT's `19.79 local` is the whole 29-variant census and is corrected in 27-03's own record;
the frozen arithmetic `2.590 + 2.88 = 5.47` under `5.6` with `0.13` spare; the measured re-price; and
the lever verdict with C6's debt row. No absolute host path, no home prefix and no `@`-plus-dotted-word
literal appears in it.

## Departure from TOOL-11's own text, carried here (A4)

`.planning/REQUIREMENTS.md:45` (TOOL-11) still reads `ivs_machine_create("<variant-id>")`. The tree's
real signature is
`ivs_machine_create(const ivs_create_options *opts, void *storage, size_t storage_bytes, ivs_machine **out)`
with the profile in `opts->profile_id` (`core/include/ivs/ivs_machine.h:86-90, 340`), and the instance
size and alignment come from `ivs_machine_storage_requirements` (`:329`). **This plan uses the tree's
signature, not the requirement's prose.** The requirement text is left as written — a requirement file
is not this plan's to edit; 27-04 owns its traceability row and appends rather than rewrites. A reader
who greps TOOL-11's text for that literal will find nothing in this phase's code, and this paragraph is
why.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The plan's literal variant id `<base>-variant.<field>` is refused by the memmap generator**

- **Found during:** Task 1, the first build.
- **Issue:** `cmake/IvsMemmapTable.cmake:241` accepts a profile id only as `^[a-z0-9][a-z0-9-]*$` of at
  most 63 characters. The plan's id (`intv-2609-ntsc-family-p1-variant.video.mob_line_sample`) contains
  a dot and a second underscore-bearing field segment, so the generator failed closed with
  `profile id '...' is not 1..63 characters of [a-z0-9-]` and wrote no include.
- **Fix:** the variant id is derived as `<base>-variant-<field>` with every non-`[a-z0-9]` character of
  the field id written as `-`, i.e. `intv-2609-ntsc-family-p1-variant-video-mob-line-sample` (54
  characters). The script refuses a manifest line whose variant id is not that derived form, and also
  refuses a derived id outside `[a-z0-9-]` or longer than 63. The field id is recovered from manifest
  column 1, so nothing joins on the variant id's spelling, and the sort order the plan relies on is
  unchanged (`-` < `.`), so `profile-index=0` still holds.
- **Files modified:** `cmake/IvsProfileVariant.cmake`, `data/expected/profile-variant-canary.ids`.
- **Commit:** `a96eb07a`.

**2. [Rule 1 - Bug] Two `/*` literals inside block comments, and one non-ASCII line**

- **Found during:** Task 1's first compile and the first gate run.
- **Issue:** a comment spelling the generated-file marker comment literally closed the enclosing block
  comment (`-Werror,-Wcomment`), and `tests/profile/profile_variant_members.h` carried an em dash,
  which the `integrity` step refuses (`integrity-non-ascii`).
- **Fix:** the comments describe the marker instead of pasting it, and every new file is pure ASCII
  (`LC_ALL=C grep -c '[^ -~]'` = 0 on all five).
- **Files modified:** `tests/profile/profile_variant_probe.c`, `tests/profile/profile_variant_members.h`.
- **Commit:** `a96eb07a`.

### Scope notes, not deviations

- The plan's must_have says exactly one of the eight included tables is read (`ivs_mm_devices`, the four
  device `fill` rows). In **this** task none is read: the canary's field is a STIC member read through
  `ivs_stic_params_get`. All eight are `(void)`-named so the build is warning-free, and the comment in
  the probe states which one a mapping row reads and that the other seven are consumed through
  `memsys.c`'s own compiled copy. The four `fill` rows land with 27-03's 29-row mapping.
- The plan's Task 1 verify hard-codes the pre-deviation variant id in five literal assertions; it was run
  with the corrected id and every `ACCEPT` limb fired. The near-miss limb is unchanged.

## Known Stubs

None. The probe is a complete canary: it builds, runs, prints, refuses and is absent from release. Its
`ivs_pv_members` table holds one row by design (the canary), and the row is read, not a placeholder.

## Threat Flags

None. The plan's threat register (T-27-01..T-27-07) is discharged as written: every write path is under
`OUT`, the object-valued merge is type-checked, the include order is the fault harness's, every opened
path is stat-ed first (W21), the mutation is the frozen `variant_value`, the 17-field cap refuses by
name before any generator runs, and no package manager ran.

## Self-Check

Files created (all present):

```
FOUND: cmake/IvsProfileVariant.cmake
FOUND: data/expected/profile-variant-canary.ids
FOUND: tests/profile/profile_variant.cmake
FOUND: tests/profile/profile_variant_probe.c
FOUND: tests/profile/profile_variant_members.h
```

Commits (both ancestors of HEAD):

```
FOUND: a96eb07a   (task 1)
FOUND: 3dfb9e0e   (task 2)
```

## The claims line, with its condition (W14')

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

A variant table is a build artifact and a probe read is an observation of this tree against itself:
tier **none** (W14'.2). No claim was minted and no tag, value, digest, snapshot literal or golden moved.

---

## Appended note (2026-11-30, D-75): the canary is not run in the gate — this SUMMARY's frozen lines stand

**Nothing above is edited; this note supersedes one claim in it and one sentence in 27-CONTEXT.md.**
`provides` above says the target is wired "inside if(IVS_FAULT_CONTROLS), not EXCLUDE_FROM_ALL", and
`key-decisions` records that the canary's measured 4.12 hosted cpu-s exceeds the 1.94 of room the 5.6
ceiling leaves and that the keep-or-drop decision was escalated rather than taken unilaterally. **That
decision has since been taken (Delegated decision D-75, `PROJECT.md`): C6's debt row is accepted.**

    canary: not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining

What changes from this point, recorded where it is read rather than here alone:

- `ivs_pv_probe_canary` and every target in its chain (`ivs_pv_canary_gen`, the four `ivs_pv_obj_*`
  consumer objects, the executable) become `EXCLUDE_FROM_ALL`, so `cmake --build --preset dev` pays
  0.00 for them and only `cmake --build --preset dev --target ivs_pv_probe_canary` builds the root and
  the probe. Plan 27-02 Task 1 owns that edit.
- `data/expected/profile-variant-canary.ids` gains a third column (`<field> <variant-id> <run|not-run>`)
  and a `# reason:` line, committed `not-run`; `cmake/IvsProfileVariant.cmake` accepts two or three
  tokens and ignores the state for generation. Plan 27-02 owns both.
- The two in-step cases keep the run path's refusals live by planting their own `run` manifest.
- Phase 27 prices at `0.93 + 0.13 = 1.06` and the milestone at `2.590 + 1.06 + 0.14 = 3.79` under 5.6
  (1.81 of room), which also meets C5's ≤ 4.55 condition for restoring Phase 28 — a separate close
  decision, not this note.

Unchanged and still true of this plan's work: the probe, `cmake/IvsProfileVariant.cmake`, the committed
name→read mapping, the two-substrate `covered` and `live` readings, the canary's measured 4.12, and the
release preset's own proof of absence. The reversal that would re-open D-75 is a measured canary build
delta ≤ 1.94 hosted or an owner decision to raise the 5.6 ceiling; either is an appended note and never
an edit of the frozen text.

## Appended 2026-11-30 (27-REVIEW-FIX, H-1): the `live` claim, corrected

The frozen text above calls `live` a reading "from two substrates". Corrected: the generated-piece
half is a real second substrate for the parameter-table rows and a **constant 1** for the SEVEN
`ivs_profiles.inc` rows, whose region blocks encode a root-global region index (27-REVIEW H-1,
measured), so those seven are decided by the named member's compiled value alone. Full statement:
`data/expected/profile-live.ids`'s `live` column. No row, count or figure moved.
