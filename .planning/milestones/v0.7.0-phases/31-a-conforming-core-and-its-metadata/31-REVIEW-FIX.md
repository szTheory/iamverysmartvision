---
phase: 31-a-conforming-core-and-its-metadata
fixed_at: 2026-12-01T06:40:00Z
review_path: .planning/phases/31-a-conforming-core-and-its-metadata/31-REVIEW.md
iteration: 1
findings_in_scope: 11
fixed: 11
skipped: 0
status: all_fixed
---

# Phase 31: Code Review Fix Report

**Fixed at:** 2026-12-01
**Source review:** `.planning/phases/31-a-conforming-core-and-its-metadata/31-REVIEW.md`
**Iteration:** 1
**Base commit:** `bc2c71d9` (the phase's last plan commit; the review's `31-REVIEW.md` was untracked)
**Mode:** sequential fixer on the main working tree, one commit per finding, hooks enabled (no `--no-verify`)
**Where the review landed:** `31-REVIEW.md` was untracked when this iteration started and is carried by the
first fix commit (`0ffdd9cb`), because the tree must not be left with an uncommitted record.

**Summary:**
- Findings in scope: 11 (3 Critical, 8 Warning)
- Fixed: 11
- Skipped: 0
- Out of scope and left as recorded: IN-01…IN-04 (four Info) and the five Observations. No fix made any
  of them trivially cheap to close: IN-01/IN-02/IN-03 live in `tools/check/libretro-shape.sh`'s token
  arithmetic and IN-04 is the `retro_get_memory_*` necessity branch, none of which this iteration touched.

## The findings

| id | disposition | commit | the command whose output proves it |
|---|---|---|---|
| CR-01 | `fixed` | `0ffdd9cb` | `./build/dev/tests/ivs_libretro_input` → `-- libretro-input-bindings rows=31 probes=39 ok=39`, exit 0 |
| CR-02 | `fixed` | `15850e85` | `ivs_libretro_probe …` → `-- libretro-levels grom=2 refuse=3`; `awk '!/^#/ && NF' data/expected/libretro-log-levels.ids` → `0 debug 1 info 2 warn 3 error` |
| CR-03 | `fixed` | `2f6cf751` | `ivs_libretro_probe …` → `-- libretro-frame frames=2 audio=1602 api=1 reload=0 distinct=2` |
| WR-01 | `fixed` | `0ffdd9cb` (same commit as CR-01 — a fix without its case is the defect) | `./build/dev/tests/ivs_libretro_input`; the same case FAILED on the unfixed predicate (see below) |
| WR-02 | `fixed` | `2479cc37` (+ `a129b14e`, the `_POSIX_C_SOURCE` line the container leg demanded) | `mkfifo f.ivsc; ivs_libretro_probe <module> <sys> f.ivsc` → `LOG: ivs: retro_load_game refused: the content path is not a regular file` / `-- libretro-load rc=0 ms=0`, exit 1, 0.074 s wall |
| WR-03 | `fixed` | `d299e75a` | `ivs_libretro_probe … --refuse-format` → two `LOG:` lines: `pixel format refused` **and** `the frontend did not accept XRGB8888` |
| WR-04 | `fixed` | `96b2cee0` | `libretro-input.sh` on a copy with `joypad:7:B` → `-- FAIL libretro-input-unreachable: IVS_CTRL_KEY_1 (port 7 is outside 0..3, …)`; with signs `0:0` → `-- FAIL libretro-input-unreachable: IVS_CTRL_DISC_N (both signs are 0, …)`; the same edit is a configure error |
| WR-05 | `fixed` | `8d14c31a` | `libretro-input.sh` on a copy with one row appended twice → `-- FAIL libretro-input-duplicate: IVS_CTRL_KEY_1`, exit 1 |
| WR-06 | `fixed` | `ab820e2b` | `host-symbols.sh … --deny …` on a copy of the allowlist with `open` appended → `-- FAIL host-symbols-import-forbidden: open`, exit 1; the committed files still print `-- host-symbols pass exported=25 imports=0` |
| WR-07 | `fixed` | `c57367e1` | `ivs_libretro_probe …` → `… reload=0 distinct=2`; with the palette write replaced by a constant → `distinct=1` and `-- FAIL libretro-frame-blank` |
| WR-08 | `fixed` | `d74f6e66` | both notes now name the other row and state the split; `rights=22 rights-cleared=2` unmoved |

## What each fix is, and how it was proved able to fail

### CR-01 — the disc predicate reads the dominant axis (`0ffdd9cb`)

`lr_disc_word` returned `IVS_LIBRETRO_DISC_AXIS` for **both** axis sectors and then matched `sign_y` first
and `sign_x` second, so a stick inside the vertical sector with any non-zero horizontal component set two
bits: `N|E = $06`, which the guest decodes as `disc_ene`. The class test had already proved the axes differ
(`ay > 5*ax` or `5*ay < ax`), so the same comparison now decides which of the two axis rows a probe belongs
to, and the other sign is what it is — the component small enough to be inside this sector.

Proof, and the liveness of it: the new case (WR-01) **failed on the unfixed predicate** with eight
disagreements, one per off-axis probe, e.g.

```
-- FAIL libretro-input-bindings: analog want=4096 got=69632 at x=3000 y=20000      (4096|65536 = N|E)
-- FAIL libretro-input-bindings: analog want=65536 got=69632 at x=20000 y=3000
```

and prints `rows=31 probes=39 ok=39` once the predicate reads the dominant axis. The unfixed run was
produced by reverting only that predicate in the same tree and rebuilding the case.

### CR-02 — the log levels are the interface's `WARN=2` / `ERROR=3` (`15850e85`)

`IVS_RETRO_LOG_WARN` was 3 and `IVS_RETRO_LOG_ERROR` was 4 against an interface enum of
`DEBUG=0, INFO=1, WARN=2, ERROR=3`, so the zero-GROM substitution printed at ERROR severity and every
refusal (level 4) fell outside the enum, where a level-filtering frontend drops it. The header's own
comment carried the contradiction ("the interface's other levels are never written", while 3 implies
three of them). The header now states the whole four-value enum in words and carries 2 and 3.

The review's second half — "the shape pin cannot detect a wrong constant value, because both sides of it
are this header" — is closed by a mechanism rather than a comment: the numbering is committed in
`data/expected/libretro-log-levels.ids` (four rows) and the one-frame case compares the level the module
**actually handed the frontend** (counted by the probe's log callback) against the committed `warn` row,
and the refusal case does the same for `error`. Two readers, so a wrong constant moves one side only.

`data/expected/libretro-abi-shape.ids`: the two value rows moved from `3`/`4` to `2`/`3` under an
**appended dated note** that keeps the old values and says why the freeze is honoured by a recorded
correction and not by silence. The row count is unchanged (61).

### CR-03 — a second `retro_load_game` refuses and changes nothing (`2f6cf751`)

There was no precondition on `libretro.loaded`. On a loaded machine the three `ivs_machine_load` calls
refused `BAD_STATE`, control reached `refuse:` with `committed == 0`, and that path cleared `loaded` while
the machine was still POWERED with all three images — so the frontend lost a game it was never told it
lost, and every later entry point refused. The refusal is now the first thing the entry point does.

Proof, both directions, with the probe's new second-load limb:

```
fixed:    -- libretro-frame frames=2 audio=1602 api=1 reload=0 distinct=2
unfixed:  -- libretro-frame frames=1 audio=801  api=1 reload=0 distinct=…   + -- FAIL libretro-frame-empty
```

The second load returned **0 in both runs**, which is why `reload=0` alone would have passed on the broken
artifact: the `frames >= 2` requirement is what refuses it. The unfixed run was produced by deleting only
the new precondition from the same tree and rebuilding the module.

### WR-01 — the case that presses a control (`0ffdd9cb`)

`tests/ivs_libretro_input.c` **includes** `host/libretro/ivs_libretro.c`, so the predicate, the sampler and
the generated `ivs_bindings[]` table it asserts on are the module's own bytes — never a copy, and the module
stays a build-only MODULE (I16). It probes every row of the table and requires exactly that row's bit: a
joypad row through a state callback that answers only its own (port, button), an analog row through
`lr_disc_word` at a probe inside its sector, and the four AXIS rows three times each — on the axis and with
a small orthogonal component on **both** sides. It rides the existing `runner-process` suite as one id
(`runner-process.libretro.input-bindings`), so `steps=38 faults=238 goldens=29 controls=420` are unmoved and
`tests-expected` moves by `1 × 2` presets, recomputed from the ids file.

Priced honestly: one new executable compiled from one new C file, one extra `run_one` in the suite (~1 s on
the dev preset), no new gate step, fault, golden or control, and no new suite.

### WR-02 — every path is statted before it is opened (`2479cc37`, `a129b14e`)

`lr_read_file` called `fopen` with no preceding stat, so a FIFO handed to a frontend blocked inside
`retro_load_game` forever. The recorded acceptance (T-31-04) rested on **the suite's** watchdog, which says
nothing about the artifact: a frontend has no `wd_start`. `lr_stat_kind` now stats before anything opens,
`lr_read_file` reports "exists but is not a regular file" separately from "absent" (so an absent `grom.bin`
is still the substitution and a `grom.bin` that is a FIFO is refused, never substituted), and each of the
three paths names its own refusal. `data/expected/libretro-imports.ids` gains one row, `stat`, with its
reason — the one permitted metadata call W21 requires, which opens nothing — so `allowed` moves 14 → 15.

The stand-in is `runner-process.libretro.refusals` limb 1: a real `mkfifo` path, and the case requires the
probe to return (the watchdog never fires), to return nonzero, to name the refusal, to have taken under
1000 ms **as the probe's own monotonic clock measured it**, and to deliver no frame.

The container leg then found the one thing the host gate could not: `CLOCK_MONOTONIC` is POSIX and
`-std=c17` hides it on glibc, so `tests/ivs_libretro_probe.c` did not build on Ubuntu. `a129b14e` states
`_POSIX_C_SOURCE 200809L` before the first include, the pattern `runner/hostio.c` already follows, and
records that the module's undefined set carries plain `stat` on gnu (no `stat64`/`__xstat` spelling), so
the allowlist row is the same name on both gate platforms.

### WR-03 — the log writer is installed before the refusal is logged (`d299e75a`)

`retro_set_environment` cleared `libretro.log` on entry and then logged the `SET_PIXEL_FORMAT` refusal
before the `GET_LOG_INTERFACE` fetch that sets it, so that named refusal was dead code on every call. The
`GET_LOG_INTERFACE` block now comes first. Stand-in: limb 2 of `runner-process.libretro.refusals` answers
`SET_PIXEL_FORMAT` with 0 and requires **both** named lines at the committed `error` level; with the two
blocks swapped back, only one line arrives.

### WR-04 — a row the artifact can never act on is refused (`96b2cee0`)

`libretro-input.sh` never checked that the frontend-id token names something the artifact can act on.
`host/CMakeLists.txt` transcribes `joypad:<port>:<BUTTON>` textually into `${port}u` and `lr_sample_input`
silently skips a binding whose port is outside `IVS_INPUT_CONTROLLER_WORDS` (4); an analog row with sign
pair `0:0` can match no class test, because both axes zero is inside the dead zone. Both passed every check
and printed `mapped=31/31 unmapped=0`. The checker now refuses, by name, a port outside 0..3, a sign pair
of `0:0`, a sign outside `{+,-,0}`, an axis other than `left`, a class outside the four, a joypad button
name that is not a header-constant suffix, and a frontend id naming neither kind — all as
`libretro-input-unreachable` — and the two range checks are mirrored in the generator, so the same edit is a
configure error (`CMake Error at host/CMakeLists.txt:174: IVS_CTRL_KEY_1 names port '7', which is outside
0..3`). Stand-ins: limbs 3 and 4 of `runner-process.judge.libretro-input-gap`, each declaring exactly
`libretro-input-unreachable`.

### WR-05 — a duplicate row is refused before any count (`8d14c31a`)

`mapped` and `unmapped` counted rows while `total` counted distinct names, so a bit listed twice printed
`mapped=31/31 unmapped=1 total=31` (31 + 1 ≠ 31) and still exited 0 — contradicting the script's own
header and the ids file's claim that `mapped + unmapped = 31` is a printed arithmetic fact. The checker now
refuses a repeated name as `libretro-input-duplicate` **before** the counts are taken. Stand-in: limb 5 of
the same judge case, declaring exactly that one token.

### WR-06 — the import allowlist has a deny set (`ab820e2b`)

The allowlist was only ever subtracted, so nothing constrained what could be **added**: a new row admitted
a new capability silently and `allowed=<n>` merely printed a larger number — a report of the file, never a
gate on it. `host-symbols.sh` gains `--deny <name>` (repeatable, validated exactly as `--allow-prefix`) and
refuses a name that is in both the deny set and the allowlists' union as `host-symbols-import-forbidden`.
The set is committed data — `data/expected/libretro-import-denies.ids`, 11 rows: `open, openat, opendir,
readdir, socket, connect, getenv, clock_gettime, time, system, popen` — read by the case, never typed
there. `stat` is deliberately not denied: W21/W25 require it. A forbidden row also counts in `outside`, so
the exit token shows it. Admitting a new capability now needs an edit to the deny file too, which is
visible and reviewable. Stand-in: limb 3 of `runner-process.judge.libretro-symbols`.

### WR-07 — the probe reads the pixels (`c57367e1`)

`on_video` counted a frame whenever width and height were non-zero and discarded the pointer, so
`video_refresh(NULL, …)` or a frame of one repeated word satisfied `frames >= 1` identically. `on_video`
now counts and refuses a NULL pixel pointer, and counts the distinct 32-bit words over every delivered
frame (capped at 64); the verdict requires at least two, printed as `distinct=` and required by the case.
The count is over the whole run, not one frame, because the fixture draws a black screen and then a
coloured one: a converter that never reached the palette cannot reach two. Proof, with the palette write
replaced by a constant 0 in the same tree: `distinct=1` and `-- FAIL libretro-frame-blank`; unmodified,
`distinct=2`.

### WR-08 — the two rights rows name each other (`d74f6e66`)

`core-info-strings` (`owner-local-only`) and `libretro-core-info` (`cleared`) covered the same strings and
neither named the other, so a reader could not tell which governs the `.info`'s
`display_name`/`supported_extensions`. Both notes are **appended to** and each now names the other and
states the split: what this tree AUTHORS is `cleared`; what is read BACK OUT of an owner's own build output
or run stays `owner-local-only`; no string is in both. No id, disposition, token, source or count moves.

## Gate evidence

Both shells, on the final tree, from the main working tree (this iteration ran sequentially, not in a
worktree):

```
sh tools/gate.sh   → gate: PASS (exit 0)
dash tools/gate.sh → gate: PASS (exit 0)
```

Both were run twice: once on the tree the last fix commit left, and once more with this report present, so
the figures below are the ones a reader reproduces from the committed tree (the report and the review are
themselves tracked files and move `tracked`). The re-run's two logs are byte-identical after normalising
the four timing families — 620 lines each, `diff` empty, pass lines `cmp`-identical — and each run took
about two minutes on this host.

The two logs are byte-identical after normalising the four timing families (`step-time`, `gate-env`,
`gate-cpu`, `gate-time`): 620 lines each, `diff` empty, and the pass lines `cmp`-identical.

**The gate's final pass line, verbatim (identical under both shells):**

```
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=129 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=869 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3346 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3346 hygiene-selftest=3/3 history-commits=1 gates=171 lines=502 input-rows=31 input-policies=11 input-profile-fields=31 files=3346 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=22 rights-cleared=2 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=68/68 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57 state-rows=88 state-cuts=18 tests-expected=5144 tests-executed=5138 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

### The recomputed exit line

Printed from the gate's own TAP file (`build/gate/dev/runner-process.txt`) with every figure re-counted
from the file it names at this commit — never quoted from a plan:

```
libretro-abi exported=25/25 extra=0 missing=0 libretro-imports allowed=15 outside=0 libretro-abi-shape 61/61 libretro-input mapped=31/31 unmapped=0
```

| figure | counted from | value |
|---|---|---|
| `exported=<n>/<n>` | `data/expected/libretro-symbols.ids` | 25 |
| `allowed=<n>` | `data/expected/libretro-imports.ids` | **15** (was 14) |
| `outside=<k>` | the checker's disallowed-import count | 0 |
| `libretro-abi-shape <n>/<n>` | `data/expected/libretro-abi-shape.ids` | 61 (row count unmoved) |
| `libretro-input mapped=<n>/<n>` | `data/expected/input-bits.ids` | 31 |

The frame token the same TAP file carries is `# -- libretro-frame frames=2 audio=1602 api=1`.

### The Ubuntu 24.04 container leg (W16)

Gate-visible data changed (new ids files, a new import, a new case, checker tokens, CMake), so the
container was run, not skipped:

```
sh tools/gate-linux.sh → gate: PASS steps=38/38 controls=420/420 … cc=GNU … tests-expected=5144
                         gate-linux: exit 0        (11m46s, gate-time total=539)
```

Log: `build/gate-linux.log` (git-ignored, copied before cleanup). The container, its volume and every
`ivs-` image were removed by the script's own exit paths; `docker ps -a --filter name=ivs-` and
`docker volume ls --filter name=ivs-` are both empty afterwards. The first container run of this iteration
**failed** — `c-build-failed: dev` on `clock_gettime` — and that failure is what produced `a129b14e`; the
PASS above is the re-run on the fixed tree.

## Figures that moved

| figure | from | to | why, and counted from |
|---|---|---|---|
| `libretro-imports allowed` | 14 | **15** | WR-02's `stat` row; `data/expected/libretro-imports.ids` |
| `tests-expected` | 5140 | **5144** | two new `runner-process` ids × 2 presets; `data/expected/tests/runner-process.ids` |
| `tracked` / `files` / `hygiene-files` | 3341 | **3346** | four new tracked files — `tests/ivs_libretro_input.c`, `data/expected/libretro-log-levels.ids`, `data/expected/libretro-import-denies.ids`, and the review's own `31-REVIEW.md` — plus this report; `git ls-tree -r --name-only bc2c71d9 \| wc -l` was 3341 and `git ls-files \| wc -l` is 3346 |
| `runner-files` / `cases` / `sources` / `docs` | 18 / 14 / 17 / 68 | **unmoved** | these count `runner/`, `tools/check/controls/` and `docs/`; none of this iteration's files is in those trees |
| `rights` / `rights-cleared` | 22 / 2 | 22 / 2 | **unmoved** — WR-08 appended to two notes and added no row |
| `steps` / `faults` / `goldens` / `controls` / `prefix-files` | 38 / 238 / 29 / 420 / 11 | **unmoved** | I15, I16 |
| `claims` / `provisional` / `handoffs` | 29 / 28 / 9 | **unmoved** | no claim minted |
| `gates` / `lines` | 171 / 502 | **unmoved** | no registry row added; the new tokens ride the existing gate names |
| `binaries-listed` | 0 | **0** | nothing binary committed |
| `libretro-abi-shape` rows | 61 | **61** | CR-02 corrected two values under an appended note; no row added or removed |

`core/` is untouched: `git diff bc2c71d9..HEAD -- core/` is empty (R9 — the module is a build target over
the same objects).

## Notes a reader should carry forward

- **Two of the review's suggested fixes were not applied literally, and the difference is recorded.**
  CR-02's "append a dated note … never re-pin in place" cannot pass the shape pin on its own, because the
  pin compares the header's values to the file's values: the note is appended **and** the two wrong values
  are corrected under it, with the old values kept in the note. WR-07's `distinct >= 2` is counted over the
  whole run rather than inside one frame, because this fixture's first frames are a uniform screen.
- **`data/expected/libretro-abi-shape.ids`'s freeze has now been exercised once.** The note records the
  old values, the reason, and the mechanism (`libretro-log-levels.ids`) that makes the next such defect a
  case failure rather than a review finding.
- **`outside=0` on the exit line is still a report of the checker, not a measurement.** It now also covers
  the deny set (WR-06), so a forbidden allowlist row makes it nonzero instead of invisible.

---

_Fixed: 2026-12-01_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
