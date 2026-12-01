---
phase: 31-a-conforming-core-and-its-metadata
plan: 02
subsystem: tests
tags: [libretro, module, abi-shape, w24, i17, i15, i7, w19, w23, w11, r6, r17, t-31-08, t-31-09,
       t-31-10, t-31-11, t-31-12, fe-01, a12-second-third, cost-lever]

# Dependency graph
requires:
  - phase: 31-a-conforming-core-and-its-metadata (plan 31-01)
    provides: the `ivs_retro_libretro` MODULE, the project-authored declaration, the four ids files
      (symbols 25, imports 12→13, shape 61, input 31), tools/check/libretro-shape.sh and
      tools/check/libretro-input.sh, and the two probes (tests/ivs_libretro_probe.c,
      tests/ivs_libretro_shape.c) — this plan drives them and adds nothing to them
  - phase: 15-01 / 15-02 (the host shim)
    provides: the `runner-process` suite's argument discipline, `self_control_run`'s complete-token-set
      rule, the `result`/`why`/`ok` helpers, the `^#`-comment TAP trailer, and the
      `runner-process.host.exports` case that already calls host-symbols.sh on an artifact — every shape
      here is copied from one of those rather than invented
provides:
  - seven new `runner-process` ids (173 → 180): `runner-process.libretro.exports`, `.shape`, `.input`,
    `.frame` and `runner-process.judge.libretro-symbols`, `-shape-stale`, `-input-gap`
  - the eleventh, twelfth and thirteenth `runner-process` arguments — `$<TARGET_FILE:ivs_retro_libretro>`,
    `$<TARGET_FILE:ivs_libretro_shape>`, `$<TARGET_FILE:ivs_libretro_probe>`
  - five `# -- <token>` TAP comment lines, identical on both presets, readable from
    build/gate/<preset>/runner-process.txt
  - `data/expected/libretro-imports.ids` completed to a real union (13 rows): `__chkstk_darwin`
affects: [31-03 (the registry rows resolve these seven ids out of data/expected/tests/*.ids, and the
          phase exit line is these four tokens), 32 (the content envelope owns the six named refusals,
          the per-case `intercepted` counts and the full fake frontend this plan deliberately does not)]

actuals:
  tokens: 19828    # chars/4 over the realized diff: 41,960 code+ids + 7,626 records + this 29,729-byte
                   # SUMMARY = 79,315 chars. The plan estimated 90,000, so this plan came in at 22 percent
                   # of its estimate on the same scale — the estimate was sized for four case bodies written
                   # from scratch and this plan copied every shape from an existing one
  tasks: 3
  commits: 5       # three task commits, the Rule 2 allowlist fix, and the records commit that carries
                   # this file; measured with git rev-list --count ${PLAN_HEAD_BEFORE}..HEAD
  plan_head_before: 8ac3506118478c30e9fca9eac2ce95b5cb0b2e3e
  plan_head_after: the records commit that carries this file (a commit cannot name its own sha)

tech-stack:
  added: []
  patterns:
    - "the exit line is a TAP COMMENT: `# -- <token>` immediately after the case's own result line is
      skipped by tests-inventory's parser first rule (`^#`), so ONE printed line is both invisible to the
      inventory and checkable by a stranger out of build/gate/<preset>/runner-process.txt. No new step,
      no new file, no new suite"
    - "every figure on a token line is counted in the case from a named committed file or from the
      artifact in the same run, and the verify re-counts the same files independently: a literal expected
      count in a case body is a finding (W11, T-31-09)"
    - "a stand-in is driven through the SAME code path the accept limb used (`check_libretro_*` wrappers
      over the real scripts), so the demonstration cannot drift from the check it demonstrates"
    - "one swapped pair is judged by two limbs of one checker, so the shape stand-in declares TWO tokens
      and the declaration is what makes that explicit instead of invisible (WR-02)"
    - "a stand-in is proved in BOTH directions where a direction exists: the shape fixture must be refused
      when swapped and must PASS when swapped back, so the token is neither stuck at fail nor at pass (W19)"

key-files:
  created:
    - .planning/phases/31-a-conforming-core-and-its-metadata/31-02-SUMMARY.md
  modified:
    - tests/runner-process-tap.sh
    - tests/CMakeLists.txt
    - data/expected/tests/runner-process.ids
    - data/expected/libretro-imports.ids
    - .planning/ROADMAP.md
    - .planning/STATE.md

decisions:
  - "The four pin cases and three judge stand-ins ride the EXISTING `runner-process` suite as seven new
    ids, so `steps=38`, `faults=238`, `goldens=29` and `controls=420` are unmoved and only `tests-expected`
    moves, by `7 × 2 = 14` (I15). The exit token is a `# --` comment line, which `tests-inventory` skips
    by its parser's first rule, so the same file is read by two readers with two rules and neither is
    confused by the other."
  - "The shape stand-in's limb 1 declares TWO tokens, `libretro-abi-shape-stale` and
    `libretro-abi-shape-file`, not the one the plan wrote. Measured: swapping two rows' values makes the
    cell comparison report both names AND makes the whole-block SHA differ, so the COMPLETE observed set is
    the pair. `self_control_run`'s contract (WR-02) requires the complete set, and the pair is the
    legitimate case its own comment already sanctions: ONE defect judged by two limbs of the same check."
  - "The release preset's module imports `__chkstk_darwin`, which Apple clang emits at `-O2` and not at the
    dev preset's `-O1`; the dev-only run 31-01 made never saw it. The row went into
    `data/expected/libretro-imports.ids` — the module's own union-across-the-two-platforms allowlist, whose
    header already states that a name inert on one platform is not a finding — and NOT into an
    `--allow-prefix` at the call site, which is the sanitizer-runtime slot. The pin's own figure moves with
    it: `allowed=12` → `allowed=13`, recomputed from the file."
  - "The one-frame case exercises the HAPPY PATH only. The six named refusals of the system-directory
    reader, the per-case `intercepted` counts, the `.info` firmware declarations and the full fake frontend
    are Phase 32's (A13, and 31-CONTEXT.md's appended boundary resolution 1); the case's own comment says
    so, so a reader cannot take it for an envelope conformance check."
  - "A names-only pin is NOT an ABI conformance check, and the two claims are kept apart everywhere this
    plan prints or writes: the names pin is the LINKER's (it generates the export list from
    `libretro-symbols.ids`), the shape pin is this plan's CASE, and neither is a compatibility claim about
    any real frontend."
  - "`FE-01` stays `Pending`. It is declared by all three plans of the phase and its discharge is the
    phase's exit line, which needs 31-03's registry rows; marking it complete after two of three plans would
    be a status the gate cannot print."
---

# Phase 31 Plan 02: A Conforming Core and Its Metadata Summary

One-liner: **Four libretro pin cases and three judge stand-ins join the existing `runner-process` suite as
seven new ids and print their exit tokens as `# --` TAP comments — `libretro-abi exported=25/25 extra=0
missing=0`, `libretro-imports allowed=13 outside=0`, `libretro-abi-shape 61/61`,
`libretro-input mapped=31/31 unmapped=0` — with every figure counted in the case from a named committed file
or from the artifact, identically on both presets.**

## The retarget checklist, recomputed at this plan's own start commit `8ac35061`

Every figure below was measured before the first edit, with the command shown. None is quoted.

| figure | command | at `8ac35061` |
|---|---|---|
| start commit | `git rev-parse HEAD` | `8ac3506118478c30e9fca9eac2ce95b5cb0b2e3e` |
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
| `runner-process` ids | `awk '!/^#/ && NF' data/expected/tests/runner-process.ids \| wc -l` | **173** |
| ids inventories | `git ls-files 'data/expected/tests/*.ids' \| wc -l` | **22** |
| `tracked` | `git ls-files \| wc -l` | **3338** |
| `libretro-symbols` | `awk '!/^#/ && NF' data/expected/libretro-symbols.ids \| wc -l` | **25** |
| `libretro-imports` | `awk '!/^#/ && NF' data/expected/libretro-imports.ids \| wc -l` | **12** |
| `libretro-abi-shape` | `awk '!/^#/ && NF' data/expected/libretro-abi-shape.ids \| wc -l` | **61** |
| `libretro-input` | `awk '!/^#/ && NF' data/expected/libretro-input.ids \| wc -l` | **31** |

## The counts this plan lands, and the file each is read from

| count | file | before | after | arithmetic, recomputed from the file |
|---|---|---|---|---|
| `runner-process` ids | `data/expected/tests/runner-process.ids` | 173 | **180** | +4 `runner-process.libretro.*` + 3 `runner-process.judge.libretro-*`; `awk '!/^#/ && NF' … \| wc -l` |
| `tests-expected` | the 22 ids inventories × the two presets | 5126 | **5140** | **+14 = 7 × 2**. Derived by `tests-inventory` from the inventories (`-- tests-inventory pass tests-expected=5140 tests-executed=5134 tests-skipped=6 tests-missing=0`) and recomputed independently as `sum(ids per suite) × 2 = 5140` — never incremented |
| `libretro-abi exported` | `libretro-symbols.ids` + the artifact | 25 | **25/25 extra=0 missing=0** | `want` = the file's 25 data rows; `have` = the artifact's own 25 defined names through the checker's `nm` recipe |
| `libretro-imports allowed` | `libretro-imports.ids` | 12 | **`allowed=13 outside=0`** | the file's own data-row count, which moved 12 → 13 by the Rule 2 fix below; `outside` = the checker's disallowed count |
| `libretro-abi-shape` | `libretro-abi-shape.ids` | 61 | **`61/61`** | the file's own data-row count, printed twice. The plan predicted 55; 31-01 measured 61 and this plan prints what the file holds |
| `libretro-input` | `input-bits.ids` | 31 | **`mapped=31/31 unmapped=0`** | the inventory's own 31 data rows, asserted as the pass line's `total` |
| `libretro-frame` | the probe's own counters | — | **`frames=1 audio=801 api=1`** | the probe's `video_refresh` and `audio_sample_batch` counters, identical on both presets |
| `tracked` | `git ls-files \| wc -l` | 3338 | **3338** | unmoved: this plan created no tracked file, it only modified four |
| `steps` / `faults` / `goldens` / `controls` / `prefix-files` / `handoffs` / `claims` / `gates` / `lines` | their own files | 38 / 238 / 29 / 420 / 11 / 9 / 29+28 / 169 / 499 | **unmoved** | I15 |

## The five token lines, verbatim from the TAP file of BOTH presets

Read out of `build/gate/<preset>/runner-process.txt` after `sh tools/gate.sh`:

```
dev      # -- libretro-abi exported=25/25 extra=0 missing=0
dev      # -- libretro-imports allowed=13 outside=0
dev      # -- libretro-abi-shape 61/61
dev      # -- libretro-frame frames=1 audio=801 api=1
dev      # -- libretro-input mapped=31/31 unmapped=0

release  # -- libretro-abi exported=25/25 extra=0 missing=0
release  # -- libretro-imports allowed=13 outside=0
release  # -- libretro-abi-shape 61/61
release  # -- libretro-frame frames=1 audio=801 api=1
release  # -- libretro-input mapped=31/31 unmapped=0
```

Byte-identical on the two presets, which is the point of printing them from files rather than from a
build: the dev module is ASan/UBSan-instrumented and the release one is not, and neither the counts nor the
frame differ. `frames=1` is the probe's own `video_refresh` count and `audio=801` its own audio-frame count;
`api=1` is the version the module reports through `retro_api_version`.

The seven new ids are `ok` on both presets and no `not ok` line names one of them:

```
$ for p in dev release; do grep -c '^not ok .*libretro' build/gate/$p/runner-process.txt; done
0
0
$ tail -2 build/gate/dev/runner-process.txt
# mutants: configuration=Debug full=0 static=35 variants=0 variant-static=2
# suite=runner-process executed=177 skipped=3 failed=0
$ tail -2 build/gate/release/runner-process.txt
# mutants: configuration=Release full=35 static=0 variants=2 variant-static=0
# suite=runner-process executed=177 skipped=3 failed=0
```

## What was built

**Task 1 — the export and import pins** (`3dda724c`). The suite gains an eleventh positional,
`$<TARGET_FILE:ivs_retro_libretro>`, resolved with `abs_file` and required to be a **regular file** (a
`MODULE` is dlopened, never executed — the shim's rule, copied); a missing module is a case finding, never a
suite abort. `runner-process.libretro.exports` runs `tools/check/host-symbols.sh` **once** against
`libretro-symbols.ids` and `libretro-imports.ids` and prints both token lines; `have` comes from a
`libretro_defined()` helper that applies the checker's own `nm` recipe to the artifact, so the two sides of
`exported=<have>/<want>` are produced by two different readers. Both export directions are then **run**
inside the same case against scratch copies of the NEW ids file (the scoping record's §4.2: the shim's
contract and the module's are different files, so a demonstration proved against one says nothing about the
other):

```
-- FAIL host-symbols-missing: ivs_not_defined
-- FAIL host-symbols-extra: retro_api_version
```

`runner-process.judge.libretro-symbols` re-runs both directions through a `check_libretro_symbols` wrapper
that turns each `-- FAIL <token>: <text>` into the `why <token> <text>` line `self_control_run` reads, and
declares the complete set per limb, so a rejection for a second reason is `judge-wrong-reason`.

**Task 2 — the shape pin, the phase's one genuinely new stand-in, and the one-frame case** (`43b779af`).
Arguments 12 and 13 are the two probes, both `$<TARGET_FILE:…>`: a target path is a contract, a
sibling-directory guess is a guess.

```
$ ROOT=. sh tools/check/libretro-shape.sh build/dev/tests/ivs_libretro_shape \
    data/expected/libretro-abi-shape.ids
-- libretro-abi-shape 61/61
```

The stand-in, run by hand on the same fixture the case builds (first two committed rows: `40` and `32`, read
from the file and never typed — and they differ because 31-01 committed the four struct sizes LARGEST
FIRST, without which the swap would be a no-op):

```
$ ROOT=. sh tools/check/libretro-shape.sh build/dev/tests/ivs_libretro_shape <swapped copy>
-- FAIL libretro-abi-shape-stale: ivs_retro_system_av_info (printed 40, expected 32)
-- FAIL libretro-abi-shape-stale: ivs_retro_system_info (printed 32, expected 40)
-- FAIL libretro-abi-shape-file: the committed rows are not the probe's rows in the same order
    (committed 24e4a5fb…, printed 8cfd701d…)
$ ROOT=. sh tools/check/libretro-shape.sh build/dev/tests/ivs_libretro_shape <swapped back>
-- libretro-abi-shape 61/61
```

Both limbs are live, so the token is neither stuck at fail nor stuck at pass (W19). The one-frame case
requires `api == 1` and `frames >= 1` **before anything else is judged**, in that order, and its scratch
system directory holds `exec.bin` copied from the build tree's `boot-stub-2.exec` and **no** `grom.bin`, so
the module's zero substitution (logged by name, checked by the probe) is the branch taken.

**Task 3 — the input table's totality and the bit that is neither** (`185a1b7d`). One child per preset: the
comparison is `awk` inside the script (lever 1). The case asserts the pass line's `total` equals
`input-bits.ids`'s own data-row count and that the printed `mapped + unmapped` is that same number, so
`mapped=31/31 unmapped=0` is arithmetic over two committed files.

```
$ sh tools/check/libretro-input.sh data/expected/libretro-input.ids data/expected/input-bits.ids
-- libretro-input mapped=31/31 unmapped=0 total=31
$ sh tools/check/libretro-input.sh <one row unmapped and its id column cleared> data/expected/input-bits.ids
-- libretro-input mapped=30/31 unmapped=1 total=31
```

The stand-in's limb 1 deletes one row **and** gives another a state that is neither legal form, declaring the
complete pair `libretro-input-missing libretro-input-state`; limb 2 restores the bad state and declares
exactly `libretro-input-missing`, so neither token can hide the other. Without it `unmapped=0` could print
for the wrong reason (W19).

**A names-only pin is not an ABI conformance check.** The names pin is the LINKER's — it generates the
export list from `libretro-symbols.ids`, so an exported name outside that file cannot exist on Darwin and is
refused by the check's `missing` direction on GNU. The shape pin is this plan's CASE, reading a different
file with a different program. Neither is a compatibility claim about any frontend, and the adapter's own
probe passing says only that this project's module satisfies this project's declaration.

## The gate, under both shells

```
$ sh tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 … faults=238/238 … goldens=29 … prefix-files=11 …
           gates=169 lines=499 … claims=29 provisional=28 … handoffs=9 … tracked=3338
           binaries-listed=0
$ dash tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 … (same tokens)
```

`grep -c '^-- FAIL'` is **0** on both logs, and the two bodies are byte-identical after the four
measurement families (`step-time`, `gate-env`, `gate-cpu`, `gate-time`) are normalised
(`diff` over the filtered logs: 0 lines). Wall clock: `sh` 137 s, `dash` 163 s.

**I15 unmoved**: `steps=38`, `faults=238`, `goldens=29`, `controls=420`, `prefix-files=11`, `handoffs=9`,
`claims=29 provisional=28`, `gates=169 lines=499`. Only `tests-expected` moved, 5126 → **5140**.
**I16 unmoved**: `prefix-files=11` and `binaries-listed=0`. **R9**: `git status --porcelain -- core/` is
empty and `git rev-parse 8ac35061:core` equals `git rev-parse HEAD:core`
(`82fb2f380e3b89228d1e458a32139d6740fdb201`).

## Measured cost — 2.61 hosted cpu-s against the plan's predicted 0.55

The frozen price for the whole phase is **1.63** hosted cpu-s and **0.98** remained against the 5.6
ceiling. The plan predicted **0.55 hosted** and took **lever 1**. Two measurements, alternated
(`/usr/bin/time -p`, child user+sys, three pairs, × the project's recorded 1.675 local→hosted factor):

**(a) the suite, before and after** (`cmake --build --preset dev` plus the `runner-process` ctest run, dev):

| limb | pairs (local cpu-s) | median | hosted |
|---|---|---|---|
| BEFORE, at `8ac35061` | 30.14 / 30.90 / 32.39 | 30.90 | 51.76 |
| AFTER, at `de1218d6` | 32.68 / 33.31 / 35.60 | 33.31 | 55.79 |
| **delta** | | **2.41** | **4.04** |

This protocol **cannot resolve the addition**: the baseline's own three pairs span 2.25 local cpu-s
(30.14 → 32.39), so a 2.41 delta is inside its own noise. It is recorded because the plan asked for it, and
it is not the number this plan is priced at.

**(b) the twelve added children per preset, measured directly** — which is what lever 1 is priced at:

| limb | pairs (local cpu-s, dev) | median |
|---|---|---|
| the twelve children, one pass | 0.80 / 0.76 / 0.78 | **0.78 per preset** |
| two presets | | **1.56 local** → **2.61 hosted** |

Per-child breakdown, measured one at a time on the dev preset:

| child | local cpu-s |
|---|---|
| `host-symbols.sh` on the module (×5: accept + 2 live directions + 2 judge limbs) | 0.05 – 0.06 each → 0.28 |
| `libretro-shape.sh` (×3: accept, swapped, restored) | 0.11 – 0.12 each → 0.34 |
| `ivs_libretro_probe` one frame (×1) | 0.06 |
| `libretro-input.sh` (×3: accept + 2 judge limbs) | 0.01 – 0.02 each → 0.04 |
| **total** | **0.72**, against 0.78 measured for the whole pass |

The plan's "eight children per preset" is **twelve**, and that is where the estimate went: the two export
directions and each judge case's second limb must actually RUN (I7 and WR-02), so `exports` spawns three
times and each judge case twice. `libretro-shape.sh` is the most expensive child (0.11 local) because it
spawns the probe *and* two `cmake -E sha256sum` processes (the script's own awk is ~0.05).

**The measured addition is 2.61 hosted cpu-s, 1.63 over the phase's remaining 0.98.** The case count is NOT
reduced: the seven ids are pinned by the phase exit line and by 31-03's registry rows. The lever that would
have to be taken, named so a later plan can take it:

1. **Fold the two block hashes into one `cmake -E sha256sum` call inside `tools/check/libretro-shape.sh`**
   (two spawns → one, ~0.03 local per child, ~0.18 local per preset). This plan may not edit
   `tools/check/`, so it is 31-03's or a later plan's.
2. **Run the two stand-in limbs on the dev preset only** (a column-5 mode like `release-only`), which would
   remove six of the twenty-four children and ~0.33 local per phase. It weakens nothing that is proved: the
   stand-ins prove the CHECKER can fail, and the checker is preset-independent source.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical functionality] The module's import allowlist was not a real union: the
release preset imports `__chkstk_darwin`**
- **Found during:** the first `sh tools/gate.sh` run of this plan, which went red on `release` with
  `-- FAIL host-symbols-import: __chkstk_darwin` and, through it, `tests-expected` and `c-tests` failing.
  The token line printed the finding itself, as designed: `# -- libretro-imports allowed=12 outside=1`.
- **Issue:** Apple clang emits the compiler-rt stack-probe stub for a large frame at `-O2` and not at the
  dev preset's `-O1`, so the RELEASE module imports a name the allowlist did not carry. 31-01's
  demonstration ran only on `dev`, so the release import set had never been compared.
- **Fix:** `__chkstk_darwin` added to `data/expected/libretro-imports.ids` with its reason. That file's own
  header states the rule this satisfies: it is a UNION across the two gate platforms and is only ever
  SUBTRACTED, so a name inert on one platform is not a finding; and `__chkstk_darwin` is the same class as
  `__stack_chk_fail` and `bzero` already there — pure stack/memory, no content route, clock, environment,
  thread, randomness source, assert, abort or libm name. The alternative, an `--allow-prefix __chkstk_` at
  the call site, would put a compiler stub in the sanitizer-runtime slot. Both presets then pass:
  `-- host-symbols pass exported=25 imports=0`.
- **Files modified:** `data/expected/libretro-imports.ids` — **outside the plan's `files_modified`**.
- **Commit:** `de1218d6`. The pin's figure moves with it, `allowed=12` → `allowed=13`, recomputed.

**2. [Rule 1 - Bug] The plan's Task 2 stand-in declared one token where the checker produces two**
- **Found during:** writing the limb, before running it.
- **Issue:** the plan says limb 1 is "declared through `self_control_run` with the complete expected token
  set `libretro-abi-shape-stale`". Swapping two rows' values makes the checker's cell comparison report both
  names AND makes the whole-block SHA differ, so the observed set is
  `{libretro-abi-shape-stale, libretro-abi-shape-file}`. Declaring one token would have made the control
  `judge-wrong-reason` — a false finding against a correct checker.
- **Fix:** the declaration is the complete pair, which is the legitimate case `self_control_run`'s own
  comment sanctions (ONE defect judged by two limbs of the same check), and the case's comment says why.
  The wrong alternative — dropping the SHA check from the declaration and asserting presence only — is
  exactly what WR-02 forbids.
- **Files modified:** `tests/runner-process-tap.sh`.
- **Commit:** `43b779af`.

**3. [Rule 1 - Bug] The plan's Task 3 verify's `unmapped`-reachability probe could not print the line it
asserts**
- **Found during:** reading the plan's verify against the checker's rules.
- **Issue:** the probe is `awk '… { $3 = "unmapped:no_frontend_id" }'`, which sets only the state column. A
  row whose state becomes `unmapped:<reason>` while its frontend-id column still carries `joypad:0:…` is
  refused by name as `libretro-input-unmapped-id`, so the script exits 1 and the asserted pass line
  `-- libretro-input mapped=30/31 unmapped=1 total=31` is never printed. Measured: the plan-literal form
  prints `-- FAIL libretro-input-unmapped-id: IVS_CTRL_KEY_1`, exit 1. This is the same defect 31-01
  recorded as its own deviation 1, in a second verify.
- **Fix:** the probe also clears the id column (`$2 = "-"`), which makes it a VALID unmapped row and proves
  the reachable branch, and it copies comment lines through untouched. Measured after the correction:
  `-- libretro-input mapped=30/31 unmapped=1 total=31`, exit 0. The `unmapped-id` refusal is separately
  live in the checker and in the plan-literal run above.
- **Files modified:** none (a verify-text correction; the command was run in its corrected form and both
  forms are recorded here).

**4. [Rule 1 - Bug, in flight] `self_control_run` is defined after `runner-process.host.exports`**
- **Found during:** the first Task 1 run, which reported `not ok … judge.libretro-symbols` with no
  diagnostic.
- **Issue:** the judge case was first placed beside `runner-process.host.exports`, but `self_control_run` is
  defined later in the file (in the judge self-controls section), so the call was to an undefined command.
- **Fix:** the `check_libretro_symbols` wrapper and its case were moved to immediately after
  `self_control()`'s definition, where the contract they use is in scope. Folded into the Task 1 commit.

### Plan-internal arithmetic that did not survive measurement (recorded, not silently corrected)

- **Eight children per preset → twelve.** See the cost section: I7 and WR-02 require every direction and
  every limb to RUN, so `exports` spawns three times and each judge case twice.
- **0.55 hosted predicted → 2.61 measured.** The per-child cost was also underestimated (the plan priced
  the addition as if a child were cheaper than the measured 0.065 local mean).
- **`libretro-abi-shape` 55 rows predicted → 61.** Already measured and recorded by 31-01; this plan prints
  the file's own count.
- **`libretro-imports` 12 → 13.** Not a prediction miss but a real defect the release preset exposed
  (deviation 1).

## Container gate (W16) and the hygiene limbs

`container: not run by this plan — 31-03 owes it` (the plan that last changes gate-visible data).
`sh tools/hygiene.sh --tree | tail -1` printed `-- hygiene pass mode=tree hygiene-files=3338
hygiene-selftest=3/3` before every commit, and `git status --porcelain` was clean at each commit boundary.
`hygiene.sh --history` is the phase boundary's (W28), not this plan's.

## Stubs, threat flags and the tier ceiling

**Known stubs: none.** No case passes on a comparison of nothing: `frames >= 1` and `api == 1` are required
before the one-frame case judges anything, `have` and `want` on the export token are produced by two
different readers, every judge limb must be REFUSED by its declared token set, and the shape stand-in's
second limb must PASS with the values restored. Nothing in the four pin cases is deferred: the six named
refusals of the system-directory read, the per-case `intercepted` counts, the `.info` parse and the full
fake frontend are Phase 32's by decision (A13), stated in the one-frame case's own comment rather than left
to be inferred.

**Threat flags: none new.** `T-31-08` (fixtures escaping `$tmp`) is mitigated by every fixture living under
one `mktemp -d` the suite's EXIT trap removes and by each verify re-counting the real inventories after the
run; `T-31-09` (repudiation of the token lines) by counting every figure in the case and re-counting the
same files in the verify; `T-31-10` (spoofing the module) by `$<TARGET_FILE:…>` arguments and never a
sibling-directory guess; `T-31-12` (information disclosure) by no absolute, home or user path on any token
line or in any fixture; `T-31-SC` by invoking no package manager and adding no dependency. `T-31-11` (a
blocking read) is ACCEPTED with its residual recorded: the suite's own `IVS_RUNNER_PROCESS_TIMEOUT`
watchdog bounds every child, and a bounded-out child is judged `hung`, a failure and never a pass.

**The tier sentence, as the record requires it:**

```
claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier,
                           # no handoff resolves
```

Every artifact of this plan is evidence tier **none**. A pin over this tree's own declaration, judged by a
harness this project wrote, is a statement about this tree: `installed-host-behavior` is unreachable
because nothing is installed (D-35/D-49), `playable-guest-progress` because no owner content runs (D-11),
and `measured-hardware` because no hardware is measured (D-10).

## Self-Check

- `tests/runner-process-tap.sh`, `tests/CMakeLists.txt`, `data/expected/tests/runner-process.ids` and
  `data/expected/libretro-imports.ids` all exist and are tracked; `sh -n` and `dash -n` are clean on the
  suite; `awk '!/^#/ && NF' data/expected/tests/runner-process.ids | wc -l` is **180**.
- Commits `3dda724c`, `43b779af`, `185a1b7d`, `de1218d6` are ancestors of HEAD; `commits:` above is
  measured as `git rev-list --count 8ac35061..HEAD`.
- The five token lines were read from `build/gate/dev/runner-process.txt` and
  `build/gate/release/runner-process.txt` and are byte-identical.
- `git rev-parse 8ac35061:core` equals `git rev-parse HEAD:core`; `git status --porcelain -- core/` empty.
- `sh tools/gate.sh` and `dash tools/gate.sh` both PASS with `grep -c '^-- FAIL'` = 0.

## Self-Check: PASSED
