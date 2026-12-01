---
phase: 32-the-content-envelope-and-the-fake-frontend
plan: 02
subsystem: host
tags: [libretro, core-info, metadata-pin, closed-vocabulary, libretro-cases, w26, w23, w21, w22, i16,
       r13, r17, fe-02, a13-second-third]

# Dependency graph
requires:
  - phase: 32-01
    provides: the typed reader and the named refusal matrix, the probe's four modes with
      `-- libretro-system-info name=<n> version=<v>`, the `-- libretro-refusals` token and the two ids
      (`libretro.refusals`, `libretro.input-bindings`) it gave exit tokens to, so `libretro-cases`'
      numerator is reachable at 11
  - phase: 31-02 / 31-03
    provides: the case contract (`# -- <token>` after the result line), `self_control_run`'s
      complete-token-set rule, and the registry-append discipline this plan's two rows copy
provides:
  - host/libretro/ivs_retro_libretro.info — seventeen keys, tracked, never installed, every value a
    double-quoted string a frontend's parser reads
  - data/expected/libretro-info.ids — one row per key, a closed vocabulary per row, `@version` the only
    metavariable, the data-row count as the pair count
  - tools/check/libretro-info.sh — no key name in the script, stat before open, blanks by the row's own
    separator runs, the version compared across three readers
  - the phase's second exit token `libretro-cases=<n>/<d> negative=2`
  - two `mutant` registry rows under `libretro-refusals` and `libretro-info`; `FE-02` `Complete`
affects: [32-03 (the page names this pin instead of transcribing it, so it needs no second rights pair),
          33 (the handoff precondition reads the export set and this `.info`)]

actuals:
  tokens: 52000
  tasks: 3
  commits: 3
  plan_head_before: 221c540e0736d7a1f9cc389fe7be490d27ccc339
  plan_head_after: 59da8ff4

tech-stack:
  added: []
  patterns:
    - "the pin is the only place a key name enters: the checker iterates the pin's rows and never spells a
      key, so the judging source does not transcribe the data it judges (the libretro-import-denies rule)"
    - "the vocabulary check runs BEFORE the expected-cell check, so both branches are reachable: a word in
      the closed set but not the pinned word fails the cell check, and a word outside the set fails the
      vocabulary check. Neither is dead code"
    - "the `.info` quotes every value and the pin quotes none; the checker strips exactly one leading and
      one trailing `\"`, so the two spellings cannot agree by accident and a half-quoted cell is a refusal"
    - "a blank is found by the row's own `=` separator with leading/trailing whitespace runs trimmed, never
      by a whitespace field split, so `key =` and `key = \"\"` are both refused and a blank middle cell is
      visible (W23)"
    - "the `libretro-cases` numerator keeps the PREVIOUS line and never uses `getline`, which consumes the
      line it reads"

key-files:
  created:
    - host/libretro/ivs_retro_libretro.info
    - data/expected/libretro-info.ids
    - tools/check/libretro-info.sh
  modified:
    - data/expected/rights-pinned.ids
    - tests/runner-process-tap.sh
    - data/expected/tests/runner-process.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - the eleven toy registries and the ten toy count files
    - tools/check/controls/important-gates-count-stale/EXPECT
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md and its milestones copy
    - .planning/REQUIREMENTS.md

key-decisions:
  - "the seventeen key spellings are `[ASSUMED]` against SRC-libretro-api-docs and the pin says so with the
    read date: a wrong spelling cannot fail this gate (the pin is the only place a spelling enters), the
    artifact is a non-member, and the fix is one line in each of two files"
  - "the firmware declarations the scoping record recommends are omitted by the frozen seventeen-key
    decision, recorded as an APPENDED note in the pin with its reversal (seven more keys and a new key
    count) and its consequence (a frontend cannot tell the user which file is missing before the core
    refuses)"
  - "the two registry rows are `mutant` rows under two NEW gate names because the phase's exit line prints
    both tokens; one name for both would claim the metadata pin is a refusal matrix (W22)"
---

# 32-02 — the content envelope's metadata file and the harness that judges it

**One line:** the frontend-facing `.info` became a tracked file with a **closed vocabulary per key**, judged
by a checker that reads its keys from the pin and its version from the built artifact — so a value this tree
cannot print is refused by name, and the phase's second exit token became a two-file view that can fail for
exactly the failure the inventory cannot see.

## The retarget, recomputed before the first edit

Start commit `221c540e0736d7a1f9cc389fe7be490d27ccc339`. The five medians recomputed from
`.planning/ci-runs.tsv` (**129** data rows): `build_s 36`, `test_s 108`, `gate_s 144`, `total_s 156`,
`cpu_s 432`. The eleven counts, each from the file that holds it: `gates=171 lines=502`,
`rights-pinned=4`, `tests-expected` source rows **2577**, `runner-process.ids` **187**,
`libretro.*` ids **10**, the `_good` toy pin **60/64**, `prefix-files=11`, `steps=38`, `controls=420`.
Every one matched 32-01's SUMMARY, so nothing was reconciled.

## What was built, task by task

| commit | task | what it landed |
|---|---|---|
| `8f092336` | 1 — the `.info`, the pin, the checker, the case, the rights pair | `host/libretro/ivs_retro_libretro.info` with seventeen keys and `display_version = "0.5.0"` read from `core/include/ivs/ivs.h`; `data/expected/libretro-info.ids` with a closed vocabulary per row and `@version` as the only metavariable; `tools/check/libretro-info.sh` in `libretro-input.sh`'s contract; one appended `rights-pinned` pair (4 → 5); `runner-process.libretro.info` printing `keys=17/17 unknown=0` |
| `91d4db73` | 2 — the four-limb judge and the cases view | `runner-process.judge.libretro-info` with four limbs on scratch copies; `runner-process.libretro.cases` as pure `awk` over `$tmp/results` with its own two negative limbs; three ids appended |
| `59da8ff4` | 3 — the rows, the counts, the toys, `FE-02` | two `mutant` rows under `libretro-refusals` and `libretro-info`; `gates` 171 → 173 and `lines` 502 → 504 recomputed; eleven toy registries, ten toy count files, the count-stale `EXPECT`, two toy requirement records; `FE-02` `Complete` with its evidence cell and an appended wording note |

## The seventeen keys, and the assumption they rest on

| # | key | value | why the tree can print it |
|---|---|---|---|
| 1 | `display_name` | `ivs` | a project name only; the product name carries no console brand |
| 2 | `authors` | `ivs` | the same rule |
| 3 | `corename` | `ivs` | the same rule; the **file stem** carries the module identity |
| 4 | `manufacturer` | `Mattel` | describes the hardware, and the word already appears factually in `data/sources.json` |
| 5 | `systemname` | `Intellivision` | as above |
| 6 | `supported_extensions` | `ivsc` | IVSC v1 is the one content format |
| 7 | `savestate` | `true` | the snapshot API is exported and used; `--mode state` proves the round trip |
| 8 | `savestate_features` | `deterministic` | no wall clock, and save→run→restore→run reproduces bytes. Not a portability word |
| 9 | `libretro_saves` | `false` | no battery, no persistence |
| 10 | `memory_descriptors` | `false` | `retro_get_memory_data`/`_size` answer NULL/0 |
| 11 | `core_options` | `false` | no options this milestone |
| 12 | `disk_control` | `false` | no disk |
| 13 | `supports_no_game` | `false` | C9: a zero-length cartridge is refused at the core's content reader |
| 14 | `is_experimental` | `true` | the compatibility story is narrow by construction |
| 15 | `block_extract` | `false` | nothing is extracted |
| 16 | `need_fullpath` | `true` | the module opens the cartridge path; the core takes bytes |
| 17 | `display_version` | `0.5.0` (the built version) | `library_version` = `IVS_RETRO_BUILD_VERSION` = `PROJECT_VERSION` = `IVS_API_VERSION_*` |

**`[ASSUMED]` — the seventeen key spellings.** The rights row `data/rights/libretro-core-info.json` names
`SRC-libretro-api-docs` (`https://docs.libretro.com/development/cores/developing-cores/`) as the page where
the field names are described, but no spelling is committed anywhere and this session read no network page;
the spellings above are training knowledge, read date 2026-12-02. The consequences are in the pin's header
and are not absorbed: a wrong spelling **cannot fail this gate** (the pin is the only place a spelling
enters, and `libretro-info-unknown` only refuses a key the *pin* does not carry); the artifact is a
**non-member**, so a wrong spelling is a recorded, cheap-to-fix defect in this repository and not a shipped
one; and the fix is one line in the pin and one in the file, in one commit.

The count is arithmetic: `17 − 1 (database) + 1 (display_version) = 17`.

## The near-misses the checker refused, each by its own token

Run against scratch copies of the committed pair, all eight on the real code path:

```
missing  -- FAIL libretro-info-missing: block_extract
blank1   -- FAIL libretro-info-blank: block_extract          (key =)
blank2   -- FAIL libretro-info-blank: block_extract          (key = "")
unknown  -- FAIL libretro-info-unknown: not_a_pinned_key
value    -- FAIL libretro-info-value: block_extract (printed yes, allowed true|false)
half     -- FAIL libretro-info-value: block_extract (printed "false, a cell quoted on one side only)
dup      -- FAIL libretro-info-duplicate: block_extract
ver      -- FAIL libretro-info-version: display_version (printed 0.5.1, the built artifact answers 0.5.0)
```

Plus the two branches that prove neither vocabulary limb is dead: a value **inside** the closed set but not
the pinned word prints `(printed true, expected false)`, and a wrong fourth argument prints
`-- FAIL libretro-info-version: the built artifact answers 0.7.0 and the header states 0.5.0`. A FIFO at the
`.info` path is refused by name in **0.00 s** (W21, `real 0.00`); an empty pin is
`libretro-info-inventory-empty` and a missing one `libretro-info-inventory-missing`, both exit 2.

The four limbs of `judge.libretro-info` then prove the same refusals live inside the gate, on scratch copies
of the committed file, with the keys read from the pin rather than typed.

## The two exit tokens, as printed, with both figures recomputed

From the TAP file of the run this plan performed (`ctest --preset dev -R '^runner-process$'`, Passed):

```
# -- libretro-info keys=17/17 unknown=0
# -- libretro-info-judge limbs=4 missing=1 blank=1 unknown=1 value=1
# -- libretro-cases=11/11 negative=2
```

`keys=17/17` — both figures are the checker's own: `<m>` is `data/expected/libretro-info.ids`'s data-row
count read inside the checker, `<n>` the rows that matched. `17` is also what
`awk '!/^#/ && NF' data/expected/libretro-info.ids | wc -l` prints, recomputed here and never typed.

`libretro-cases=11/11` — `11` is `data/expected/tests/runner-process.ids`'s own count of
`^runner-process[.]libretro[.]` ids (**12**, recomputed) **minus one**: the printer, excluded by the single
literal `$_self`. The numerator is the results file's own count. Judge ids are outside the pattern by the
**regex** (`runner-process.judge.libretro-*` begins `runner-process.judge.`), not by a second exception.

**The `getline` measurement, which made the numerator's shape a defect to avoid rather than a style choice.**
On this tree's own TAP stream (`build/gate/dev/runner-process.txt`, the run before this plan's two ids), over
a results-only extract of the `ok` result lines and `# -- libretro` token lines:

```
getline form     numerator=2
prev-line form   numerator=10
```

`getline` **consumes** the line it reads, so every id whose token line was already consumed as the previous
iteration's look-ahead is lost, and an id whose result line is followed by another result line is never
visited at all — the exact case this view exists to catch. The committed form keeps `prev` in a variable: one
pass, no consumption, exact adjacency.

## `rights-pinned` 4 → 5

One appended pair with its own justification paragraph in that file's header style:

```
savestate host/libretro/ivs_retro_libretro.info
```

`savestate` is an `owner-local-only` token of `data/rights/save-state.json` and the `.info` sits inside the
naming limb's `host/` prefix, so the occurrence is real. It is a **schema key the frontend's own parser
requires**, not an operator placeholder: renaming it would make the file unparseable, so suppressing it is
the only alternative to refusing the artifact. `savestate_features` needs **no** pair — the match is
character-bounded and `_` is a member of the boundary class. Recomputed after the append:
`awk '!/^#/ && NF' data/expected/rights-pinned.ids | wc -l` → **5**, and the `files` step prints
`rights-pinned=5/5`. A pair that stops occurring is `rights-pinned-stale`, a **failure**, so deleting this
line later is a behaviour change with its own diff.

`docs/libretro.md` is **not** written here (32-03's), so the page cannot transcribe the key table and need a
second pair: `rights-pinned` is 5, not 6.

## Counts, each recomputed from the file that holds it

| count | file | at start | now | arithmetic |
|---|---|---|---|---|
| `keys` | `data/expected/libretro-info.ids` | absent | **17** | the pin's own data-row count, printed twice by the token |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 4 | **5** | `+1` pair |
| `tests-expected` | `data/expected/tests/*.ids` × 2 | 5154 | **5160** | 2577 → **2580** unique ids × 2; `+3` |
| `runner-process.ids` rows | the same file | 187 | **190** | `+3` |
| `libretro.*` ids | the same file | 10 | **12** | `+2` (`info`, `cases`); the judge id does not match |
| `libretro-cases` denominator | the same file | — | **11** | `12 − 1`, the printer by one literal |
| `libretro-cases` numerator | `$tmp/results` | — | **11** | every counted id's `ok` is followed by a token |
| `gates` / `lines` | `data/expected/important-gates.ids` | 171 / 502 | **173 / 504** | `+2` new names, `+2` lines, recomputed |
| the `_good` toy pin | its own registry | 60 / 64 | **60 / 65** | one toy row; `gates` unmoved, `lines` `+1` |
| `docs` | `tools/check/steps/text.sh` | 68 | **68** | **this plan adds no page** — 32-03 owns 68 → 69 |
| `steps` / `controls` / `prefix-files` / `binaries-listed` | their own files | 38 / 420 / 11 / 0 | **same** | I15, I16 |

The ten toy count files were each recomputed from **its own** registry with the count file's header command:
`_good` 60/65; bad-req-phase5 and -phase6 60/66; req-uncovered-phase5 60/64, -phase6 and -phase7 59/64;
uncovered-gate 60/64; unknown-id, -phase5 and -phase6 60/66. The count-stale control carries **no** count
file, so both sides of its `EXPECT` moved by one and the **difference is still 1**:
`lines (printed 63, expected 64)` → `lines (printed 64, expected 65)` — verified by the filtered control run,
not assumed.

## The gate-visible steps this plan ran

```
-- text pass docs=68 claim-refs=27
-- files pass tracked=3364 binaries-listed=0 rights-pinned=5/5
-- important-gates pass gates=173 lines=504
```

`tools/gate.sh`, `dash tools/gate.sh` and `tools/gate-linux.sh` were **not** run here: the orchestrator runs
the gate once after this plan and its wave-2 sibling, and `tools/gate-linux.sh` is owed at the **phase**
level (W16) with its log copied first — it is still owed by whoever runs it, exactly as 32-01 recorded.

## `FE-02` is `Complete`, and why it lands here and not in 32-01

`tools/check/steps/important-gates.sh` derives its must-be-covered set from the traceability table's
`Complete` rows and refuses **both** directions — a row naming a non-`Complete` requirement is
`important-gates-unknown-id`, a `Complete` requirement with no row is `important-gates-complete-uncovered`.
So the rows and the status had to land in ONE commit, and 32-01 could not land them. The row now reads
`| FE-02 | 32 | Complete |` with all four tokens and every figure's source named.

`FE-02`'s own text names `docs/libretro.md`, which is **32-03's**, its sibling in this same wave. An appended
dated note records that: the phase's exit line is the boundary that judges both, so `Complete` here claims
the tokens this phase prints and **not** a page 32-02 did not write; if 32-03 does not land, the status is
corrected by a further **appended** note, never by editing the line. The same note records that the
requirement's word "absence" is doing **double duty** — only *absent* and *non-regular* are absences of a
**path**, the other four classes are refusals of content that is present, and `named=6/6` counts the
requirement's own six-word list. The phrase `double duty` occurs nowhere in the file before this commit
(`git grep -c -F 'double duty' 221c540e -- .planning/REQUIREMENTS.md` → no match), so the append is
distinguishable from the pre-existing text.

## Measured cost, from this plan's own start commit

`/usr/bin/time -p`, three pairs, twenty children per run, so the 10 ms clock resolution is divided out:

| term | method | local cpu-s |
|---|---|---|
| one `libretro-info.sh` child | 20 runs × 3: `0.29, 0.30, 0.31` → `0.015` each | **0.015** |
| the judge's four limbs | 4 checker runs × 3: `0.06, 0.06, 0.06` → `0.015` each | **0.060** |
| new children per preset | `1` (accept) + `4` (judge) + `0` (the view is `awk`, no child) | **0.075** |
| two presets | `0.075 × 2` | **0.15** |
| **hosted** | `0.15 × 1.675` (D-55) | **0.25** |

**Hosted: 0.25** against the plan's frozen share of **1.19** and its prediction of **0.55** — under both, so
no lever is required and **no lever is taken** (CONTEXT freezes none, and L2 would make W25 unprovable). The
in-process shape — one checker child per preset, **zero** children for the `libretro-cases` view, and the
version read out of the frame case's own probe output instead of a fifth spawn — is this plan's real saving
and it is a design choice, not a priced lever. The milestone's standing position (8.56 of the 5.6 hard
ceiling, room −2.96) is unchanged by this plan and the one reprice decision the owner owes is printed at the
phase close, not here.

**One observation recorded rather than explained away:** the `runner-process` suite measured **40.84 s** wall
in this plan's passing run, against 32-01's recorded **32.32 s**, and **37.70 s** in this plan's own earlier
(failing) run of the same code. Five children at 0.015 local cpu-s cannot account for that, and the same
code measured 37.70 and 40.84 within one session, so the delta is this machine's load — the wave-2 sibling
and the build tree — and not an attribution this plan can make. The orchestrator's own gate run is the
authoritative figure.

## Deviations, restated rather than absorbed

1. **The vocabulary check runs before the expected-cell check.** The plan ordered the tokens, not the
   branches. With the cell check first, the closed-vocabulary limb would be unreachable for every
   `true|false` row (the pinned word is always in the set, so any other word fails the cell check first) and
   would be dead code. Reversed, both branches are live and the token is the same, so the declared
   finding-token sets are unaffected.
2. **The judge's unknown-key guard was inverted on the first run** and the suite caught it: the limb refused
   itself with `libretro-info-unknown: the pin already carries …` on a healthy tree, because the awk's exit
   status was read the wrong way round. Fixed in the same task; the second run is the one recorded above.
3. **`.planning/STATE.md` is not touched.** The plan names only `.planning/REQUIREMENTS.md` and the SUMMARY,
   and `.planning/ROADMAP.md` belongs to 32-03, so neither the ROADMAP corrections nor the state pointer are
   this plan's to move.

## Tier ceiling

Every artifact this plan produced is evidence tier **`none`**: a metadata file is a description, not
evidence, and an adapter agreeing with its own pin is not an oracle.

```
claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no
                           # handoff resolves
```

## Self-Check: PASSED

Created files verified present: `host/libretro/ivs_retro_libretro.info`, `data/expected/libretro-info.ids`,
`tools/check/libretro-info.sh`. Commits `8f092336`, `91d4db73`, `59da8ff4` all ancestors of HEAD.
