---
phase: 32-the-content-envelope-and-the-fake-frontend
plan: 01
subsystem: host
tags: [libretro, content-envelope, refusal-matrix, interposition, w21, w25, i15, r17, r18, d-78,
       fe-02, a13-first-third, cost-lever]

# Dependency graph
requires:
  - phase: 31-a-conforming-core-and-its-metadata
    provides: the conforming MODULE, the project-authored declaration, the three pins
      (libretro-symbols/imports/abi-shape), the 31-bit input table, the dlopen probe, the two
      non-gate-step checkers, and the two artifact-level refusal limbs (the FIFO and the
      refused pixel format) this plan extends rather than re-derives
  - phase: 15-01 / 15-02 (the host shim)
    provides: the stat-before-open reader idiom and the "one palette in the tree, never in core/"
      build rule
provides:
  - host/libretro/ivs_libretro.c — the typed `lr_read` reader (OK/ABSENT/NOT_REGULAR/OPEN/IO/TOO_LONG),
    the distinct absent/open/read strings, and the reason-printing `refuse:` block
  - tests/ivs_libretro_refusals.c — the interposing matrix TU (one include, four function-like macros,
    the adapter source unchanged)
  - tools/check/libretro-refusals.sh — the pin-versus-run comparator the case, the three stand-ins and
    the verify all use
  - data/expected/libretro-refusals.ids (7 limbs / 6 classes) and data/expected/libretro-state.ids
  - tests/ivs_libretro_probe.c — `--mode frame|av|input|state`, `-- libretro-system-info`,
    `-- libretro-av`, `-- libretro-input-drive`, `-- libretro-state`, `-- libretro-state-detail`
  - four new `runner-process.libretro.*` ids and one new judge id
affects: [32-02 (the `.info`, its pin, the cases view and the registry rows), 32-03 (the page and the
          rights widening), 33 (the handoff precondition reads the export set and the `.info`)]

actuals:
  tokens: 33459    # chars/4 over the realized diff: 133,836 committed chars, this SUMMARY excluded
  tasks: 3
  commits: 3       # 4a090e17, 05b1cd41, 024abb6f
  plan_head_before: d5e10a8f
  plan_head_after: the records commit that carries this file (a commit cannot name its own sha)

tech-stack:
  added: []
  patterns:
    - "the interposition is a COMPILE-TIME include, never a hook: the adapter source gains no #ifdef,
      no test macro and no counter, so the shipped MODULE compiles the identical bytes — proved by the
      export/import pins being unmoved in the same run"
    - "`stat` is renamed by a FUNCTION-LIKE macro (`#define stat(p, b) ivs_test_stat((p), (b))`), so
      `struct stat` is untouched; an object-like macro would rewrite the type name"
    - "counting is PER PLANTED PATH, never per run: `truncated` and `wrong-signature` read the
      cartridge, `exec.bin` and stat `grom.bin`, while `oversized` returns before the firmware read, so
      a run total would move the day the firmware read changes"
    - "one comparator (`tools/check/libretro-refusals.sh <pin> <run output>`) is what makes the
      near-miss limbs able to fail: the accept limb, the three stand-ins and the verify all run the
      same program against different inputs"

key-files:
  created:
    - tests/ivs_libretro_refusals.c
    - tools/check/libretro-refusals.sh
    - data/expected/libretro-refusals.ids
    - data/expected/libretro-state.ids
  modified:
    - host/libretro/ivs_libretro.c
    - tests/ivs_libretro_probe.c
    - tests/runner-process-tap.sh
    - tests/CMakeLists.txt
    - data/expected/tests/runner-process.ids

key-decisions:
  - "the six counted refusal classes are FE-02's enumeration; `open error` is exercised as a second
    limb of the read-error case, so no named string is untested and `named=6/6` counts the requirement's
    own list (32-CONTEXT.md, with the reconciliation booked for GUARDRAILS-v0.7's A13 row)"
  - "the matrix is a separate statically-linked binary, because a dlopened DSO binds `fopen`/`stat` to
    libc and `intercepted` would print 0 for every case — lever L2 is unavailable for correctness, not
    merely expensive"
  - "`IVS_REASON_IMAGE_LONG`/`TOO_LARGE` are unreachable through this adapter, so the oversized case
    expects the adapter's own string; an expectation naming an unreachable reason would be a
    permanently green case"
---

# 32-01 — the content envelope and the named refusal matrix

**One line:** the adapter's reader became typed and every absence is now refused **by name**, with a
second binary that proves each refusal is a refusal — because it counts the calls it actually
interposed, per planted path.

## What was built, task by task

| commit | task | what it landed |
|---|---|---|
| `4a090e17` | 1 — the typed reader and one refusal end to end | `lr_read` returns `OK/ABSENT/NOT_REGULAR/OPEN/IO/TOO_LONG`; the content path's absent, open and read failures print three distinct strings (they shared one before); the `refuse:` block prints the core's own `IVS_REASON_<n>` instead of `"the core refused one of the three images"`; the matrix TU, the pin file and the comparator; the `absent` limb proves the whole chain |
| `05b1cd41` | 2 — the other five classes and the measured io route | `non-regular`, `read-error/open`, `read-error/io`, `truncated`, `oversized` and `wrong-signature`, each with its own per-path expectation; the `io` limb's route measured (`fmemopen(…, "w")`) rather than assumed; the three judge limbs (`nothing`, `count`, `text`) |
| `024abb6f` | 3 — the fake frontend's three modes | `--mode frame\|av\|input\|state` on the existing dlopen probe (default `frame`, so the Phase 31 invocation is byte-identical); `-- libretro-system-info`, `-- libretro-av`, `-- libretro-input-drive`, `-- libretro-state`, `-- libretro-state-detail`; the geometry comparison against the runner's own `video.geometry`; the 31-bit drive; the resealed params-digest refusal |

## The exit tokens, with their real output

From the TAP file of the run this plan performed
(`ctest --preset dev -R '^runner-process$'`, Passed 32.32 s):

```
# -- libretro-refusals named=6/6 limbs=7 intercepted=20
# -- libretro-refusals-judge limbs=3 nothing=1 count=1 text=1
# -- libretro-av base=159x96 runner=159x96 equal=1 fps=59.922743 rate=48000.000000 negative=1
# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2
# -- libretro-state roundtrip=1 determinism=1 cross-build=refused
# -- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1
```

`libretro-refusals named=6/6` is the phase exit line's first token, and it is the requirement's own six
classes. `limbs=7` is the six plus the `read-error` case's second limb. `intercepted=20` is the **sum of
the seven per-path counts** (`1+1+2+4+4+4+4`), recomputed from `data/expected/libretro-refusals.ids`;
the pass line never prints a total as the verdict — each case is compared to **its own** expectation,
which is W25's rule.

`libretro-state-detail` is the cross-build evidence and the reason the phase's third token is
`cross-build=refused` rather than a byte-flip that tripped the trailer: the unresealed flip reports
`IVS_REASON_70` and the resealed one `IVS_REASON_74` (`IVS_REASON_SNAP_PROFILE_PARAMS`), so a reseal
that changed nothing is refused by name.

## Counts, each recomputed from the file that holds it

| count | file | at `d5e10a8f` | now | arithmetic |
|---|---|---|---|---|
| `tests-expected` | `data/expected/tests/*.ids` | **5144** | **5154** | 2572 → **2577** unique ids × 2 presets; `+5 ids` (`refusal-matrix`, `av-info`, `input-drive`, `state`, `judge.libretro-refusal-matrix`) |
| `runner-process` data rows | `data/expected/tests/runner-process.ids` | 182 | **187** | `+5` |
| `runner-process.libretro.*` ids | the same file | 6 | **10** | `+4`; the judge id does not match `^runner-process[.]libretro[.]`, so the 32-02 denominator stays 11 |
| `gates` / `lines` | `data/expected/important-gates.ids` | 171 / 502 | **171 / 502** | **unmoved**: the registry rows land with `FE-02`'s `Complete` in 32-02, because `important-gates.sh` refuses a row naming a non-`Complete` requirement |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 4/4 | **4/4** | unmoved (32-02's `.info` needs the fifth pair) |
| `docs` | `tools/check/steps/text.sh` | 68 | **68** | unmoved (32-03) |
| `steps` / `faults` / `goldens` / `controls` / `prefix-files` / `binaries-listed` | each its own file | 38 / 238 / 29 / 420 / 11 / 0 | **same** | I15 — a case is not a step and a checker under `tools/check/` is not a gate step (`steps` counts `tools/check/steps/*.sh`) |
| `handoffs` / `claims` / `provisional` | `handoffs.ids`, `claims.json` | 9 / 29 / 28 | **9 / 29 / 28** | W14′ — the milestone mints no claim |

## The gate, both shells

```
sh    tools/gate.sh → gate: PASS steps=38/38 controls=420/420 ... gates=171 lines=502 ...
                      tests-expected=5154 tests-executed=5148 tests-skipped=6 tests-missing=0 ...
                      docs=68 ... rights-pinned=4/4 prefix-files=11 binaries-listed=0
                      claims=29 provisional=28 handoffs=9
dash  tools/gate.sh → gate: PASS (identical figures; step-time/gate-time/gate-cpu normalised)
```

`tests-skipped=6` is the project's standing six, unchanged; `tests-missing=0` is the inventory's
two-direction refusal, so the five new ids are listed **and** running.

## Measured cost, from this plan's own start commit

Start commit `d5e10a8f`. The five medians recomputed from `.planning/ci-runs.tsv` (**129** data rows):
`cpu_s 432`, `build_s 36`, `gate_s 144`, `test_s 108`, `total_s 156` (last five rows, median).

| term | method | local cpu-s |
|---|---|---|
| `ivs_libretro_probe` TU + link, dev | `touch` + build × 3 | 0.21, 0.19, 0.19 → **0.19** |
| `ivs_libretro_refusals` TU + link, dev | `touch` + build × 3 | 0.21, 0.22, 0.21 → **0.21** |
| the same two, release | `touch` + build × 2 each | 0.17, 0.16 / 0.15, 0.16 → **0.16** |
| the added children's runtime | 8 children × the measured per-child price (0.065, Phase 31) | **0.52** |
| **total** | `0.19 + 0.21 + 0.16 + 0.52` | **1.08** |

**Hosted: 1.81** (`1.08 × 1.675`, D-55), against the plan's frozen share of 1.19. The overrun is the
class the milestone has measured twice already: the frozen price counts a TU and assumes the case
runtime is free, while the measured price is dominated by **child spawns**. The whole `runner-process`
suite measured **33.50** local cpu-s in this tree — that is the population the per-child price is drawn
from, not this plan's added cost.

**Lever: none**, and the reason is arithmetic rather than preference. The milestone stands at **8.56 of
the 5.6 hard ceiling** (room **−2.96**); the entire pre-committed set (L1 + L2 + L3 = 1.25 hosted) is
42 % of a breach that already exists, and **L2 is unavailable for correctness** — sharing the
conformance harness's process would put the interposition in the binary that `dlopen`s the module, where
`fopen`/`stat` bind libc and `intercepted` would print 0 for every case. The phase checkpoint and the
one reprice decision the owner owes are printed at the phase close, not here.

## Deviations, restated rather than absorbed

1. **The probe compiles `core/src/common/ivs_sha256.c`.** Reaching `IVS_REASON_SNAP_PROFILE_PARAMS` (74)
   requires resealing the trailer, which needs a SHA-256. It is a pure integer utility with no machine,
   state or runner symbol; the probe still `dlopen`s the module and still includes only the declaration
   for everything it knows about the machine. The alternative — a second SHA-256 in the test — is
   refused as "don't hand-roll", and a hand-written digest as a copied constant table (R17). Recorded
   as a boundary resolution in `32-CONTEXT.md`.
2. **The adapter gained a third edit:** `retro_unserialize` now passes a report and prints
   `IVS_REASON_<n>`; it printed no reason at all before, which is what makes 74 an observation instead
   of an assertion (W25 applied to the snapshot path).
3. **The registry rows did not land here.** `tools/check/steps/important-gates.sh` refuses a row naming
   a non-`Complete` requirement, so the matrix's row lands with `FE-02`'s `Complete` in 32-02 —
   Phase 31's exact ordering (rows in 31-03, not 31-02). No commit in this plan leaves a red gate.

## What is still owed, and by whom

- **The container gate (W16)** is owed at the **phase** level: `sh tools/gate-linux.sh` with its log
  copied first, exactly four host tokens allowed to differ. Not run in this plan, so that it is not run
  three times in one wave. → 32-02 / 32-03, one of them, once.
- **`hygiene.sh --history`** (W28) is owed at the **phase boundary**, incremental from the pinned
  baseline. `hygiene.sh --tree` is green in this plan's gate (`mode=tree hygiene-files=3360
  hygiene-selftest=3/3`).
- **`data/expected/libretro-info.ids`, the `.info` and its parse** → 32-02.
- **`docs/libretro.md` and the rights naming widening** → 32-03.

## Tier ceiling

Every artifact this plan produced is evidence tier **`none`**. A refusal matrix passing its own harness
is a statement about this tree, not about the machine; `installed-host-behavior`,
`playable-guest-progress` and `measured-hardware` stay unreachable (D-35/D-49, D-11, D-10).
`claims=29 provisional=28` did not move, and it is printed with that condition on the same line (W14′):
`claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier,
no handoff resolves`.

## Appended 2026-12-02: the code-review iteration moved three things this summary quotes

The phase's code review (`32-REVIEW.md`) found two Criticals in the *comparison* this plan built, and
the fixes (`32-REVIEW-FIX.md`, commits `13e7d38f`…`f7f20c0a`) change three statements above. They are
recorded here rather than rewritten, so a reader of this summary is not left with a stale command:

- **The comparator takes a THIRD argument.** `tools/check/libretro-refusals.sh <pin> <run output>` is
  now `tools/check/libretro-refusals.sh <pin> <run output> <api reasons>`; the third is
  `data/expected/api-reasons.ids`, and the reason column of every row is resolved through it (CR-01).
  A two-argument invocation is a usage error (exit 2), never a quieter comparison.
- **The pin is FIVE columns.** `<class> <limb> <expected-calls> <expected-reason-name|-> <expected-text>`,
  with the text still running to the end of the row (CR-01).
- **The judge's limb count moved from three to six.** The token above reads
  `# -- libretro-refusals-judge limbs=3 nothing=1 count=1 text=1`; it now reads
  `limbs=6 nothing=1 count=1 text=2 reason=2` — a swapped reason name and a run whose
  `wrong-signature` reports the TRUNCATED number (CR-01), and a run whose absent case echoes the
  read-error sentence (CR-02). `--mode state` also gained a required `--input-table` argument and a
  sixth field on `-- libretro-state-detail` (`input=<0|1>`, WR-04).

`libretro-refusals named=6/6 limbs=7 intercepted=20` is unmoved: no row, class or per-path count changed.
