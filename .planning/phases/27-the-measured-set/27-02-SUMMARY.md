---
phase: 27-the-measured-set
plan: 02
subsystem: gate/profile-variant-limb
tags: [tool-11, w19, w20, w20.1, w21, w23, i12, i14, a10, d-75, c6, exclude-from-all, render-contract, live-pin, deviation-pin, declared-state, in-step-cases]

requires:
  - phase: 27-the-measured-set
    plan: 01
    provides: "cmake/IvsProfileVariant.cmake (the scratch-root writer), the canary target chain in tests/profile/profile_variant.cmake, tests/profile/profile_variant_probe.c with its two-substrate covered/live, tests/profile/profile_variant_members.h with the canary's one row, data/expected/profile-variant-canary.ids, and the canary's measured 4.12 hosted cpu-s that D-75 acted on"
  - phase: 26-classify-and-freeze
    plan: 03
    provides: "the 29 frozen predictions (field, variant_value, observable, observable_expected, generated_member), the A9 freeze and the falsifier's `differed` figure"
  - phase: 26-classify-and-freeze
    plan: 02
    provides: "the measurable set (29) and the in-step selftest harness's `_want`/`_ok`/`_forbid` contract"
  - phase: 03-core-decode
    provides: "the four table generators and the four consumer TUs; core/src/memmap/memsys.h's ivs_mm_device/ivs_mm_region typedefs (moved there by 27-01)"

provides:
  - "tests/profile/profile_variant_members.h: the 29-row committed name-to-read mapping, one row per prediction file, every reader a COMPILED access, with O1's and O2's citations and reversals recorded where the rows live"
  - "tests/profile/profile_variant_probe.c: 29 field lines per variant, a renderer that writes the frozen token's own spelling with three self-check triples printed as render=3/3, and one summary line `covered=<n>/4 render=<n>/3 rows=<n>` printed last"
  - "tests/profile/profile_variant.cmake: the WHOLE canary chain EXCLUDE_FROM_ALL, so `cmake --build --preset dev` pays 0.00 and only `--target ivs_pv_probe_canary` builds the root and the probe (D-75)"
  - "cmake/IvsProfileVariant.cmake: the two-or-three-token manifest grammar whose third column is a validated-and-ignored declared state, so the build and the gate step read ONE grammar"
  - "data/expected/profile-variant-canary.ids: the canary declared `not-run` with its debt-row reason verbatim (C6/D-75)"
  - "data/expected/profile-live.ids + profile-live-count.ids: the pinned `live` inventory (1 row) and its recomputed counts (rows 1 / live 1), with 27-RESEARCH O4's resolution recorded in the inventory's header"
  - "data/expected/profile-deviations.ids: the deviation count pin (rows 0), compared to the falsifier's `differed` in both directions"
  - "tools/check/steps/profile.sh: the variant limb's five parts -- manifest declared state, declared-not-run branch with a real two-substrate covered read from the four base includes, the run branch's refusals, the live count pin recomputed in BOTH states, and the deviation limb"
  - "two in-step cases (variant-not-live, probe-member-absent) that plant their own `run` manifest so the run path's refusals stay live while the shipped tree declares `not-run`; profile-selftest 25 -> 27 in both inventories and both count pins"
affects: [plan 27-03 (the census appends 28 live rows and any deviation row), plan 27-04 (the exit tokens, the registry rows, the TOOL-11 flip), the phase cost checkpoint]

actuals:
  tokens: 18316   # chars/4 over `git diff 0e15d898..c4835ab2` (73,264 chars) at SUMMARY write
  tasks: 3
  commits: 3      # MEASURED: git rev-list --count 0e15d898..HEAD = 3
  plan_head_before: 0e15d89866f7775a46b190780bab6dc226b08561
  plan_head_after: c4835ab20bdcf3ac921c9c2e985947057c5b0ceb
  estimate_tokens: 165000

tech-stack:
  added: []
  patterns:
    - "a mapping row's reader is a COMPILED expression, so a member the generated table does not carry is a build failure and never a runtime surprise -- and the eight symbolic (positional) members each record the slot measured to move, with its citation"
    - "the render shape comes from the prediction's own token ($-prefixed zero-padded uppercase hex of the token's digit count, else decimal), and the renderer self-checks one triple per kind on every run so the rule fails loudly instead of turning eight hex fields into a permanent differ=1"
    - "`live` is two substrates in one include (the variant's generated profile piece against the base profile's, plus the named member's compiled value against the base profile's), so 28 of 29 rows print live=0 and the mechanism cannot read as always-live"
    - "a whole target CHAIN leaves the default build, not just its leaf: excluding only the executable would leave the four generators inside `cmake --build --preset dev` and pay most of the measured cost anyway"
    - "a committed DECLARATION drives whether the gate reads a generated table at all; `not-run` is printed as `not-asserted` with its reason on the same physical line, so a debt row can never be mistaken for a pass"
    - "`covered` keeps two substrates in BOTH declared states: the probe's variant root when the canary runs, and the four REAL base includes' `*_PROFILE_COUNT` macros against the base root's own glob when it does not -- whose failure mode is a STALE include, so the figure can still fail"
    - "a count pin is recomputed from its own file with awk on every run and compared in both directions, so a hand-edited pin is `-stale` rather than a figure read from nothing"
    - "the run path's refusals are kept live by in-step cases that plant their own `run` manifest, rather than by a second gate-time variant (W20.1) or a control directory (R11)"

key-files:
  created:
    - data/expected/profile-live.ids
    - data/expected/profile-live-count.ids
    - data/expected/profile-deviations.ids
    - tools/check/controls/_good/tree/data/expected/profile-variant-canary.ids
    - tools/check/controls/_good/tree/data/expected/profile-live.ids
    - tools/check/controls/_good/tree/data/expected/profile-live-count.ids
    - tools/check/controls/_good/tree/data/expected/profile-deviations.ids
    - .planning/phases/27-the-measured-set/27-02-SUMMARY.md
  modified:
    - tests/profile/profile_variant_members.h
    - tests/profile/profile_variant_probe.c
    - tests/profile/profile_variant.cmake
    - cmake/IvsProfileVariant.cmake
    - data/expected/profile-variant-canary.ids
    - data/expected/profile-selftests.ids
    - data/expected/profile-selftests-count.ids
    - tools/check/controls/_good/tree/data/expected/profile-selftests.ids
    - tools/check/controls/_good/tree/data/expected/profile-selftests-count.ids
    - tools/check/steps/profile.sh
    - .planning/ROADMAP.md
    - .planning/STATE.md

key-decisions:
  - "`add_custom_target` has NO `EXCLUDE_FROM_ALL` keyword: writing one registers a COMMAND named EXCLUDE_FROM_ALL that fails when the target is built (measured twice in a throwaway project). The generator target is therefore excluded the only way a custom target can be -- by not being in ALL, which is its default -- and the exclusion is stated in the file's header; the four consumer object libraries and the executable carry the real EXCLUDE_FROM_ALL keyword. Both directions are measured, which is what the criterion exists for"
  - "the canary run's 28 non-mutated rows print observed == base, which is CORRECT for a one-field variant and must not be read as a defect: observable_expected is the prediction of what the field's OWN variant will produce, and 27-03 measures those 28 one variant at a time. Only video.mob_line_sample moves here, and it is the only live=1"
  - "`memmap.device.*.fill` observed values in the canary run read the BASE fill ($0000/$FFFF) rather than the prediction's token, for the same reason; the four rows are live only under their own variants. The render kind (HEX4) is fixed by the frozen token, and the renderer's hex-4 triple proves the spelling independently of the value"
  - "the blank-third-column refusal cannot be reached by awk's whitespace split (a trailing empty column is invisible to it), so it is detected by the line's own trailing blank; the verify plants exactly that line and the token names the field and prints `(blank)`"
  - "`covered`'s include refusal names a $ROOT-RELATIVE path, the convention every other refusal in this step already uses, because an absolute path would be unmatchable in a scratch tree and would leak the runner's temp directory into a gate token"
  - "the live count pin is a SEPARATE limb from the canary's pin-row lookup on purpose: the `not-run` branch never looks up that row, so the declared state cannot be laundered into a pass through a count that happens to agree"
  - "27-RESEARCH.md's Open Questions section needed no edit: it is already marked RESOLVED (including O4's deliberate departure from the research recommendation, with its reversal), so this plan only mirrors that sentence in the new inventory's header"

metrics:
  duration: "about 95 minutes (three tasks, three commits, three full gate runs)"
  completed: 2026-11-30
  gate: "sh and dash both `gate: PASS steps=38/38 controls=420/420 gates=166 lines=459 fields=155 unknown-fields=48 profile-selftest=27/27`, identical after removing the measured step-time / gate-cpu / gate-time lines; container gate PASS under Ubuntu 24.04 gcc 13.3; hygiene pass mode=tree"
status: complete
---

# Phase 27 Plan 02: The 29 Rows, the Render Contract, and the Canary's Declared State Summary

The tracer's single field is now the full 29-row mapping, every row a compiled table read rendered to
its own frozen token's spelling with three self-checked render kinds, `live` computed so exactly the
mutated field is live and 28 rows print `live=0`, and the canary's whole target chain out of the
default dev build (D-75). The gate now reads a committed DECLARATION instead of a generated table: it
prints `not-asserted` with the debt-row reason and a real `covered=4/4`, refuses nothing for the canary,
and keeps the run path's four refusals live behind two in-step cases that plant their own `run`
manifest. `profile-selftest` moves 25 -> 27; `steps=38`, `controls=420`, `gates=166`, `lines=459`,
`faults=238`, `goldens=29`, `fields=155`, `unknown-fields=48` are unmoved, and nothing under
`data/profiles/` moved.

## The window at this plan's start commit (I4/I5, R15)

```sh
$ git rev-parse HEAD
0e15d89866f7775a46b190780bab6dc226b08561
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

`build_s` **36**, `gate_s` **144**, `cpu_s` **432**. The plan's `<context>` quoted `gates=166 lines=459`,
`profile-selftests=25`, 29 prediction files, `steps=38`, `controls=420` against `27-01`'s last commit;
all five recompute identically here, so nothing in this SUMMARY is a quotation.

## Task 1 — the EXCLUDE_FROM_ALL chain, proved in BOTH directions

```sh
$ rm -f build/dev/tests/ivs_pv_probe_canary; rm -rf build/dev/profile-variant/canary
$ cmake --build --preset dev
-- Configuring done (0.4s)
-- Generating done (0.9s)
[0/4] Re-checking globbed directories...
ninja: no work to do.
$ test ! -e build/dev/tests/ivs_pv_probe_canary  && echo ABSENT
ABSENT
$ test ! -d build/dev/profile-variant/canary/gen  && echo ROOT-ABSENT
ROOT-ABSENT
$ cmake --build --preset dev --target ivs_pv_probe_canary
[1/8] Generating the variant-profile canary tables (one variant, four tables)
-- variants=1 root=<repo>/build/dev/profile-variant/canary
[2/8] .. [7/8] Linking C executable tests/ivs_pv_probe_canary
$ test -x build/dev/tests/ivs_pv_probe_canary && echo "PROBE OK"
PROBE OK
```

The default dev build produces **neither the binary nor a canary root**, so the measured 4.12 hosted
cpu-s is not paid; the one on-demand command builds all four generator runs, the four consumer objects
and the executable.

## Task 1 — the 29/29 set comparison and the probe's own figures

```sh
$ git ls-files data/profiles/predictions | sed 's|.*/||; s|[.]json$||' | sort > /tmp/fields.txt
$ build/dev/tests/ivs_pv_probe_canary "$V" "$B" build/dev/profile-variant/canary build/dev/core/gen \
    | sed -n 's/^field=\([^ ]*\) .*/\1/p' | sort > /tmp/rows.txt
$ wc -l < /tmp/rows.txt
      29
$ diff /tmp/fields.txt /tmp/rows.txt && echo "sets equal"
sets equal
```

The summary line, and the counts read off the output field-exactly (never an end-of-line anchor -- the
row line ends with `table=<inc>`, so `live=<0|1>` is a MID-LINE token):

```
covered=4/4 render=3/3 rows=29
field lines                : 29
rows with a field-exact live=1 : 1
rows with a field-exact live=0 : 28
```

The canary's own row, verbatim:

```
field=video.mob_line_sample variant=intv-2609-ntsc-family-p1-variant-video-mob-line-sample member=.video_mob_line_sample observed=video_mob_line_sample=1 base=video_mob_line_sample=0 live=1 table=ivs_stic_params.inc
```

The render self-check triples (decimal `12`; hex-4 `$00FF` and `$0000`; hex-5 `$00002`) are evaluated
before any row is printed and reported as `render=3/3`; a broken rule refuses
`profile-variant-render: <passed>/3`.

**A reader's note, recorded so the numbers are not misread.** 28 of the 29 rows above print
`observed == base`, because this canary mutates exactly ONE field. `observable_expected` is the
prediction of what a field's OWN variant will produce, so for those 28 the observed token equals the
base profile's value and differs from the prediction -- correctly. Plan 27-03's census measures them
one variant at a time. The same holds for the four `memmap.device.*.fill` rows, which read the base
fill (`$0000`/`$FFFF`) here and the prediction's token only under their own variants; their render
kind is fixed by the frozen token, and the hex-4 triple proves the spelling independently of the value.

The include column closes on 29 as the plan wrote it: **18 STIC-family + 6 `memmap.*` +
`cpu.interrupt_accept_clears_intff` + 4 `psg.*` = 29**, so `ivs_profiles.inc` carries SEVEN rows.

## Task 2 — the three pins, their recomputed figures, and the manifest's declared state

```sh
$ awk '!/^#/ && NF' data/expected/profile-live.ids | wc -l
1
$ grep -c '^[^#].* 1$' data/expected/profile-live.ids
1
$ grep -x 'rows 1' data/expected/profile-live-count.ids; grep -x 'live 1' data/expected/profile-live-count.ids
rows 1
live 1
$ grep -x 'rows 0' data/expected/profile-deviations.ids
rows 0
$ awk '!/^#/ && NF' data/expected/profile-variant-canary.ids | wc -l
1
$ awk '!/^#/ && NF' data/expected/profile-variant-canary.ids
video.mob_line_sample intv-2609-ntsc-family-p1-variant-video-mob-line-sample not-run
$ grep -xF '# reason: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining' \
    data/expected/profile-variant-canary.ids
# reason: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining
$ awk '!/^#/ && NF' tools/check/controls/_good/tree/data/expected/profile-variant-canary.ids | wc -l
0
```

The pinned row is in the EXECUTED dashed variant-id spelling (27-01's measured deviation), and the
inventory's header records 27-RESEARCH O4's resolution -- one row per FIELD (29), against the
research's recommended one row per named member (36), with the reversal (append seven rows, recompute
the count pin, move no consumer) because nothing joins on the member column.

## Task 2 — the step's new lines, verbatim

On the real tree (the canary declared `not-run`), as ONE physical line:

```
-- profile-variant not-asserted canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample (not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining) covered=4/4
```

and the pass line is unchanged in shape, with `profile-selftest=25/25` at that commit and zero
`-- FAIL` lines.

The five refusals the plan predicted, each measured in a scratch tree built the way the plan's trap
(ii) requires (`data cmake docs tools` plus `.planning/ops`, `.planning/milestones` and
`.planning/ci-runs.tsv`, because a `data`-only copy exits at the dependents gate before this limb
runs):

```
-- FAIL profile-variant-covered-include: build/dev/core/gen/ivs_profiles.inc (missing)     # no build/ at all
-- FAIL profile-variant-canary-state: video.mob_line_sample/(blank)                        # a blank is a refusal (W23)
-- FAIL profile-variant-covered: 3/4                                                       # one macro planted 2u: a STALE include
-- FAIL profile-live-count-stale: rows (printed 2, expected 1)                              # a planted disagreeing row, in the not-run state
```

and the not-run branch's own stand-in (the four base includes planted at `1u`), which refuses nothing:

```
-- profile-variant not-asserted canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample (not run: scratch stand-in) covered=4/4
```

A tree that declares **no** canary prints `-- profile-variant not-asserted canary=none` and refuses
nothing -- the state the toy tree and every scratch tree that plants a header-only manifest takes.

## Task 3 — the two run-path cases, measured

Both cases plant their own `run` manifest, their own pinned `live` row and their own stand-in probe
under `$_t/build/dev/tests/`, so the shipped tree's `not-run` declaration is untouched. Reproduced by
hand on a scratch copy of the real tree for the SUMMARY (the harness's own `_want` lists carry the
same tokens):

```
# variant-not-live: a stand-in probe reporting covered=3/4 and live=0
field=video.mob_line_sample variant=intv-2609-ntsc-family-p1-variant-video-mob-line-sample member=.video_mob_line_sample observed=video_mob_line_sample=0 base=video_mob_line_sample=0 live=0
-- FAIL profile-variant-covered: 3/4
-- FAIL profile-variant-not-live: intv-2609-ntsc-family-p1-variant-video-mob-line-sample/.video_mob_line_sample
-- profile-variant covered=3/4 live=1 canary-live=0 canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample

# probe-member-absent: a stand-in probe whose output omits the pinned field
-- FAIL profile-variant-member-absent: video.mob_line_sample/.video_mob_line_sample
-- profile-variant covered=4/4 live=1 canary-live=not-asserted canary=intv-2609-ntsc-family-p1-variant-video-mob-line-sample
```

The harness's own two arms use the dashed fixture id `intv-selftest-variant-model` and the field
`model`, because `${vid%%-variant-*}` returns the id UNCHANGED when the separator is a dot -- a dotted
id would refuse `profile-variant-canary-base` before the stand-in probe was ever executed and neither
token would print.

```sh
$ awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l          # 27
$ awk '!/^#/ && NF' tools/check/controls/_good/tree/data/expected/profile-selftests.ids | wc -l   # 27
$ grep -x 'selftests 27' data/expected/profile-selftests-count.ids tools/check/controls/_good/tree/data/expected/profile-selftests-count.ids
$ tail -1 <step output>
-- profile pass ... profile-selftest=27/27 class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
$ ls -d tools/check/controls/*/ | grep -v '_good' | wc -l                # 420
$ ls tools/check/steps/*.sh | wc -l                                      # 38
```

The child guard still reports `profile-selftest=0/0` at depth 1 (run with the FILELIST the harness
actually passes -- see the deviation below). The toy tree's own run reports `27/27` and
`-- profile-variant not-asserted canary=none`.

## The counts, each from its own file, after this plan

| count | file | value | moved? |
|---|---|---|---|
| `mapped` | `tests/profile/profile_variant_members.h` vs `data/profiles/predictions/*.json` | **29/29** both ways | 1 -> 29 |
| `render` | the probe's own self-check triples | **3/3** | new |
| `canary` (declared) | `data/expected/profile-variant-canary.ids` | **`not-run`** + reason | undeclared -> declared |
| `covered` | four base includes vs `data/profiles/*.json` (not-run); the probe's root (run) | **4/4** | new |
| `live` (per run, `run` only) | the probe's rows for one variant | **1 of 29** | new |
| `rows` / `live` | `data/expected/profile-live.ids` | **1 / 1** | new |
| `rows` (deviations) | `data/expected/profile-deviations.ids` | **0** | new |
| `profile-selftest` | `data/expected/profile-selftests.ids` + count pin | **27/27** | 25 -> 27 |
| `gates` / `lines` | `data/expected/important-gates.ids` | **166 / 459** | unmoved |
| `steps` / `controls` | `tools/check/steps/`, `tools/check/controls/` | **38 / 420** | unmoved |
| `faults` / `goldens` / `fields` / `unknown-fields` | their own files | **238 / 29 / 155 / 48** | unmoved |

## The gates

```sh
$ sh tools/gate.sh   > /tmp/ivs-gate-sh.log   2>&1; echo $?      # 0, gate-time total=116
$ dash tools/gate.sh > /tmp/ivs-gate-dash.log 2>&1; echo $?      # 0, gate-time total=151
$ diff <(grep -v '^step-time ' /tmp/ivs-gate-sh.log) <(grep -v '^step-time ' /tmp/ivs-gate-dash.log)
582,583c582,583
< gate-cpu user=179.36 sys=171.26
< gate-time total=116
---
> gate-cpu user=273.46 sys=256.25
> gate-time total=151
```

Both shells PASS with the same 38/38, 420/420, 166/459 and `profile-selftest=27/27`. The only
differing lines are the MEASURED durations (`step-time`, `gate-cpu`, `gate-time`) -- 50 differing
lines in the raw diff, all of them timing, so every assertion the gate makes is `cmp`-identical.

Container gate (W16), log copied FIRST:

```sh
$ sh tools/gate-linux.sh        # rc 0, gate-time total=472
gate-linux: x86_64, gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, cmake version 3.28.3
gate: PASS steps=38/38 controls=420/420 ... profile-selftest=27/27 ...
gate-linux: exit 0 (log build/gate-linux.log)
$ cp build/gate-linux.log /tmp/ivs-gate-linux-1795973467.log     # 28,651 bytes, copied first
$ docker ps -a --filter name=ivs- ; docker images --filter reference='ivs-*' ; docker volume ls --filter name=ivs-
(no containers, no images, no volumes)
```

Hygiene (W15):

```sh
$ sh tools/hygiene.sh --tree
-- hygiene pass mode=tree hygiene-files=3216 hygiene-selftest=3/3
$ git diff --name-only 0e15d898..HEAD -- data/profiles/
(nothing)
$ git status --porcelain
(nothing)
```

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `add_custom_target` has no `EXCLUDE_FROM_ALL` keyword**

- **Found during:** Task 1, before the first edit (a throwaway CMake project, twice).
- **Issue:** the plan's action spells `add_custom_target(ivs_pv_canary_gen EXCLUDE_FROM_ALL DEPENDS ...)`.
  CMake's `add_custom_target` signature has no such keyword, so `EXCLUDE_FROM_ALL` is parsed as a
  COMMAND: the configure step succeeds and the generated build file carries a recipe line
  `EXCLUDE_FROM_ALL`, which fails with `EXCLUDE_FROM_ALL: No such file or directory` when the target is
  built. Measured twice (`cmake --build b --target gen` -> `make[3]: EXCLUDE_FROM_ALL: No such file or
  directory`, Error 1), so the plan's literal text would have broken the very `--target` invocation the
  plan relies on.
- **Fix:** the generator target is excluded the only way a custom target can be -- by NOT being in
  `ALL`, which is its default -- and the exclusion plus its reason is stated in
  `tests/profile/profile_variant.cmake`'s header. The four `ivs_pv_obj_*` consumer object libraries and
  `ivs_pv_probe_canary` carry the real `EXCLUDE_FROM_ALL` keyword, which is what actually keeps the
  chain out of the default build. Both directions are measured (Task 1's verify), which is the
  property the criterion exists for.
- **Files modified:** `tests/profile/profile_variant.cmake`.
- **Commit:** `78c58325`.

**2. [Rule 1 - Bug] `/*` inside a block comment, again**

- **Found during:** Task 1's first compile of the 29-row header.
- **Issue:** the header quoted `memsys.h:152`'s annotation as a literal `/* memmap.undriven_read */`,
  which closes the enclosing block comment: `error: '/*' within block comment [-Werror,-Wcomment]`, and
  both presets set `IVS_WERROR=ON`. This is the same trap 27-01 hit and recorded.
- **Fix:** the sentence describes the annotation instead of pasting it. All four Task 1 files are pure
  ASCII (`LC_ALL=C grep -c '[^ -~]'` = 0), so the `integrity` step stays green.
- **Files modified:** `tests/profile/profile_variant_members.h`.
- **Commit:** `78c58325`.

**3. [Rule 3 - Blocking] Task 3's child-guard verify limb omits `FILELIST`, so it never reaches the pass line**

- **Found during:** Task 3's verify run.
- **Issue:** the plan's limb is
  `ROOT=$PWD CHECK_DIR=$PWD/tools/check PROFILE_SELFTEST_DEPTH=1 sh tools/check/steps/profile.sh`,
  then `tail -1 | grep -q 'profile-selftest=0/0'`. With no `FILELIST` the step refuses at the
  `profile-discharge` kind before the pass line (`-- FAIL profile-discharge-review-missing:
  I9/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`, then `profile-discharge: 2 failure(s)`), so
  `tail -1` is never the pass line and the limb cannot pass. Measured; the cause is the empty file
  list, not this plan's change.
- **Fix:** the limb is run with the `FILELIST` the harness itself passes
  (`git ls-files --cached --others --exclude-standard | sort`), which is what the child of
  `profile_selftest_case` receives. It then exits 0 and `tail -1` is
  `-- profile pass ... profile-selftest=0/0`, which is the figure the guard exists to print.
- **Files modified:** none (the verify invocation only).
- **Commit:** `c4835ab2` (the task whose verify carries the limb).

### Scope notes, not deviations

- `27-RESEARCH.md`'s Open Questions section needed no edit. Task 2's step 1 asks for it to be marked
  resolved with O4's sentence; it already is, including the departure's reason and its reversal (the
  plan revision applied it before dispatch). The same sentence is mirrored in
  `data/expected/profile-live.ids`'s header, so the departure is recorded where a reader of the pin
  meets it.
- Task 2's step 6b writes `predictions-differ-one`'s own `rows 1` and Task 3's step 3 confirms it
  rather than re-adding it. Both were verified: the arm carries the write, the case passes with
  `differed=1` and `prediction-missing`, and the shipped pin and the base tree both stay at `rows 0`.
- The plan's Task 1 `<behavior>` lists the hex-4 test as two assertions (`$00FF` and `$0000`); they are
  the two halves of ONE self-check triple, which is why the printed figure is `render=3/3` and not
  `4/4`.
- The blank-third-column case is detected by the line's own trailing blank rather than by a field
  count, because `awk`'s whitespace split cannot see a trailing empty column. The refusal is the one
  the plan names, and the verify plants exactly the line that triggers it.

## Known Stubs

None. Every row of the mapping is read on every probe run, the three pins are read and recomputed on
every gate run, and the one declared-absent thing in this tree -- the canary's run -- is a DEBT ROW
with its reason and its reversal recorded in the file the gate reads (C6/D-75), printed on every run
as `not-asserted` and never as a pass.

## Threat Flags

None beyond the plan's register. T-27-08 (a `live` read from a generator exit code) is discharged by
construction: `live` is computed from two substrates in the probe and the generator's `rc` is never
consulted. T-27-09 (a second gate-time variant) is discharged by the one-line manifest and the
by-name multi-row refusal. T-27-10 (an unrecorded `differ=1`) by the deviation limb's two directions.
T-27-11 (a non-regular file at a pinned path) by stat-before-open on every new reader. T-27-12 (a pin
that does not derive from its file) by the awk recompute, proved by a planted disagreeing row. T-27-26
(a `not-run` read as a pass) by the `not-asserted` word, the reason on the same line, the by-name
missing-reason refusal, and two cases that keep the run path live. T-27-27 (a `covered` that proves
nothing) by the four REAL base includes in the not-run state, with a planted stale include reading
`3/4`. T-27-SC: no package manager ran.

## Self-Check

Files created (all present):

```
FOUND: data/expected/profile-live.ids
FOUND: data/expected/profile-live-count.ids
FOUND: data/expected/profile-deviations.ids
FOUND: tools/check/controls/_good/tree/data/expected/profile-variant-canary.ids
FOUND: tools/check/controls/_good/tree/data/expected/profile-live.ids
FOUND: tools/check/controls/_good/tree/data/expected/profile-live-count.ids
FOUND: tools/check/controls/_good/tree/data/expected/profile-deviations.ids
```

Commits (all ancestors of HEAD):

```
FOUND: 78c58325   (task 1)
FOUND: c0a12770   (task 2)
FOUND: c4835ab2   (task 3)
```

## The plan charge, from this plan's own start commit

Phase 27 = `0.93` (the frozen non-canary part: 27-01's residual, 27-04's exit tokens and registry
rows) + `0.13` (this limb: `0.05` limb + `0.02` four include reads and glob + `0.02` live-count
recompute in both states + `0.01` manifest state and reason + `0.03` the two in-step cases, which run
inside the selftest harness and add no process) = **`1.06` hosted**. The milestone =
`2.590 + 1.06 + 0.14 = 3.79` against the **5.6** ceiling -- **1.81 of room**. The canary's 4.12 appears
nowhere in the sum because the gate no longer pays it.

**The lever is named: C6's debt row, D-75.** The canary measured 4.12 hosted cpu-s against the 1.94 of
room the ceiling leaves, and the pre-committed order L1-L6 is exhausted for a measured reason, so this
plan bought the declared-not-run limb and not a canary run. The `EXCLUDE_FROM_ALL` chain is what makes
the figure possible at all: without it the same commit would add 4.12.

## The claims line, with its condition (W14')

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

A pin is a pre-registration and a probe read is an observation of this tree against itself: tier
**none** (W14'.2). No claim was minted, and no tag, value, digest, snapshot literal or golden moved.

## Appended 2026-11-30 (27-REVIEW-FIX, H-1): the `live` claim, corrected

The frozen text above says `live` is "two substrates in one include". Corrected: the generated-piece
half is a real second substrate for the 22 parameter-table rows and a **constant 1** for the SEVEN
`ivs_profiles.inc` rows, whose region blocks encode a root-global region index that differs between
any two profiles in one root (27-REVIEW H-1, measured). For those seven `live` is decided by the
named member's compiled value alone. The verdict is still sound -- a dropped mutation still reads
`live=0` -- but the independent witness exists for 22 of 29 rows. Full statement and the arithmetic:
`data/expected/profile-live.ids`'s `live` column, and `27-04-SUMMARY.md`'s appended H-1 note. No row,
count or figure moved.
