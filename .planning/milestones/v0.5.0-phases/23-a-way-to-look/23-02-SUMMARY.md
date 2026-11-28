---
phase: 23-a-way-to-look
plan: 02
subsystem: presentation
tags: [tooling, presentation-limb, rights, build-only, registry, toy-mirror]
status: complete
requirements: [TOOL-10]
dependency-graph:
  requires:
    - "docs/presenting.md: the frozen oracle this plan implements, committed alone in plan 23-01"
    - "runner/frame_export.c, tools/pcm/ivs_refpcm: the two pure converters, compiled in and linked"
  provides:
    - "build/dev/tools/present/ivs-present: the build-only presentation limb, no install rule"
    - "the presented-owner-art rights row as an ancestor of every presented byte"
    - "three present registry rows under one new gate name, and the whole toy mirror"
  affects:
    - "Phase 24's release line: the limb is absent from the installed prefix and refused as an archive member"
tech-stack:
  added: []
  patterns:
    - "rights-before-bytes: the row, its inventory line, its page row and the widened page set land before tools/present/ exists"
    - "compiled-in converter: runner/frame_export.c is a source of ivs_present, never a link of ivs_runner_lib"
    - "bound-then-convert: both caps are checked before the first write, and a reached cap is a harness failure"
    - "atomic mirror: the registry, its count, ten overlays, nine overlay counts and two toy records move in one commit"
key-files:
  created:
    - tools/present/CMakeLists.txt
    - tools/present/present.h
    - tools/present/present.c
    - tools/present/present_run.c
    - data/rights/presented-owner-art.json
    - tools/check/controls/rights-presented-owner-art/ (CHECK, EXPECT, FORBID, five overlays)
    - tools/check/controls/c-build-unlisted-present-source/ (CHECK, EXPECT, one overlay)
    - tools/check/controls/_good/tree/tools/present/good.c
    - tools/check/controls/rights-naming-ledger-pages/overlay/docs/presenting.md
  modified:
    - data/expected/rights.ids
    - data/expected/controls/rights.ids
    - data/expected/controls/runner-hygiene.ids
    - data/expected/pkg-selftests.ids
    - data/expected/release-assets-selftests.ids
    - data/expected/tests/runner-process.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - docs/RIGHTS.md
    - docs/handoffs.md
    - docs/owner-images.md
    - tools/check/rights-lib.cmake
    - tools/check/files.cmake
    - tools/check/integrity.cmake
    - tools/check/steps/c-build.sh
    - tools/check/steps/pkg-install.sh
    - tools/check/steps/release-assets.sh
    - tools/check/steps/important-gates.sh
    - tools/check/controls/_good/tree/CMakeLists.txt
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
    - the ten important-gates-* overlays and the nine of them that carry a count
    - CMakeLists.txt
    - tests/CMakeLists.txt
    - tests/runner-process-tap.sh
    - tools/pcm/ivs_refpcm.h
    - tools/pcm/CMakeLists.txt
    - .planning/REQUIREMENTS.md
decisions:
  - "D23-01/D23-02: one build-only binary, no install rule, no runner link, frame_export.c compiled in"
  - "D23-09: PR_BYTES_MAX 4194304 and PR_FRAMES_MAX 3600, the two numbers the page freezes; 4 MiB binds at 2596 frames, so both caps are falsifiable"
  - "a header (present.h) exists where tools/inspect deliberately has none: four files is this phase's CONTEXT decision"
  - "the plan's two `tests-expected`/`tests-executed` verify tokens are one preset short; the gate's own line is the record"
metrics:
  duration: "~3 hours"
  completed: "2026-11-28"
  tasks: 3
  files: 69
actuals:
  tokens: 36815
  tasks: 3
  commits: 3
  plan_head_before: 5471c3690b3d5f2ac4afd4292c2a048d08203db7
  plan_head_after: 77012bf620653e679fe06350ccbe07ea502de348
---

# Phase 23 Plan 02: A Way to Look Summary

One build-only binary `ivs-present` under `tools/present/`, its rights row committed before the first byte it
can write, three refusals each beside the boundary that must still be accepted, two caps that bind inside each
other's range, a link closure that reads the built artifact with `nm -P`, and a registry mirror that moves in
one commit — every new capability an id, a control, an in-step selftest or a registry row inside a mechanism
that already runs.

## What shipped

`ivs-present` is a target (`ivs_present`) and an executable, built from four files and one compiled-in
translation unit, with no `install(TARGETS …)` anywhere:

- `tools/present/CMakeLists.txt` — `present.c`, `present_run.c` and **`${PROJECT_SOURCE_DIR}/runner/frame_export.c`
  as a SOURCE**, linked `PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san` with neither `ivs_runner_lib` nor
  `ivs_core_internal` (`tools/inspect/CMakeLists.txt`'s build-only shape, `tests/CMakeLists.txt:744`'s
  compiled-in-converter precedent), plus the sources-list writer for `build/dev/ivs-present-sources.txt`.
- `tools/present/present.h` — the cross-TU seam, and a recorded departure from `tools/inspect`'s no-header
  choice: this phase's CONTEXT decides on four files. It carries `PR_BYTES_MAX 4194304u`,
  `PR_FRAMES_MAX 3600u`, the three exit statuses, the reason enum, the palette label `not STIC colour data`
  and the never-evidence clause.
- `tools/present/present.c` — the CLI, the CI refusal, the output policy and the removal by identity.
  Six options and no scenario grammar; a positional argument is a usage error.
- `tools/present/present_run.c` — the machine drive and the capture. Every capacity comes from `ivs_info`;
  `vid_cap = video_bytes_per_frame * (2 + video_slack_frames)` and `aud_cap = audio_bytes_per_frame * 2` are
  the published rules with `D = F = nominal_frame_ticks`, written out with their `ivs_run.h:177-201` cite.

Measured on the built artifact at the close commit: `--frames 3600` projects `5,816,132` bytes and is refused;
`--frames 2596` is accepted (`bound` 2,097,023 output frames → `4,194,090` bytes) and `--frames 2597` is
refused (`2,097,831` → `4,195,706`); `--frames 3000` is refused at `4,846,784` bytes; `--frames 100` is accepted
and writes a `160,250`-byte sound against a `161,604`-byte projection; the `refs/` write produces a `45,806`-byte
`P6` picture — exactly `ivs_frameppm_bound(159, 96)` — and a `RIFF` sound at `48000`.

## Baselines, every figure printed by a command

`start-commit: 5471c3690b3d5f2ac4afd4292c2a048d08203db7` (branch `main`), `2026-11-28T17:17:16Z`.

At the start commit, before the first edit:

```
-- files pass tracked=3041 binaries-listed=0 rights-pinned=4/4
-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1
-- integrity pass files=3041
-- important-gates pass gates=160 lines=435
```

`sh tools/check/run-controls.sh` → `controls=416/416` at rc 0 in 31.2 s. `awk '!/^#/ && NF'
data/expected/rights.ids | wc -l` and `ls data/rights/*.json | wc -l` each printed `20`;
`awk '!/^#/ && NF' data/expected/tests/runner-process.ids | wc -l` printed `167`;
`grep -c -E '^present (control|mutant) ' data/expected/important-gates.ids` printed `0`.

## The three commits

- **Task 1, `3726e9e7`** — `feat(23-02): the presented-art rights row lands before the first presented byte`.
  17 paths. The row, its inventory line, its page row, the widened naming scope (ten → eleven pages), the two
  stale page-count sentences corrected, the fourth overlay page for `rights-naming-ledger-pages`, and the new
  `rights-presented-owner-art` control.
- **Task 2 (the tracer), `cc82530e`** — `feat(23-02): the presentation limb end to end, its two build-only
  proofs and the prose it makes false`. 25 paths. The target, the three sources and the header, the two
  packaging proofs, the `c-build` control, the toy tree's ninth list, one process id, and the four prose
  corrections.
- **Task 3, `77012bf6`** — `feat(23-02): the five remaining ids, the three present rows and the whole toy
  mirror`. 31 paths. Five ids, three registry rows, the `TOOL-10` flip and the mirror, atomically.

`git merge-base --is-ancestor` proves the rights row precedes the bytes: the presented-art row's adding commit
`3726e9e7` and the first `tools/present/` commit `cc82530e` are two commits apart, in that order. The page's own
ancestry is the ROADMAP criterion 1 half this plan executes:

```
doc-commit=a01da9b1823d3e9c29162bd1dfe07cd017cd4c04 first-tool-commit=cc82530ed7505a13f6e9a274ee22349da677cbc7
ancestor-rc=0
```

## Verify blocks, real output

Every `<automated>` block of the plan's three `<verify>` sections was run. The output below is what the commands
printed; where a block's own text could not run, the block that ran is named and the reason is in
**Deviations from Plan** below.

**Task 1, block 1** — `ids=21 rows=21 id-line=1 item-in-doc=1`

**Task 1, block 2** — `pages-close=1 presenting-in-pages=1 rights-md-eleven=1 files-cmake-eleven=1
rights-md-stale=0 files-cmake-stale=0`

**Task 1, block 3** — `run-controls.sh` ends `controls=417/417` at rc 0, with
`control ok   rights-presented-owner-art`, `control ok   rights-naming-ledger-pages` and
`control ok   _good/files`, and both `EXPECT` files carrying the tokens their controls prove.

**Task 1, block 4** — the four consistency steps at rc 0:

```
-- files pass tracked=3051 binaries-listed=0 rights-pinned=4/4
-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1
-- integrity pass files=3051
-- important-gates pass gates=160 lines=435
```

**Task 2, block 1** — `cmake --build --preset dev --target ivs_present` at rc 0,
`build/dev/tools/present/ivs-present` executable, `--help` at `help-rc=0`, all six option names present, nothing
on stderr and no `^ivs-present: [a-z]` line on stdout.

**Task 2, block 2** — the ancestry probe, run after the commit because neither sha can exist before it (see
Deviations). Output above, `ancestor-rc=0`.

**Task 2, block 3** — the link closure:

```
present symbols=955 ivs_runner=0 ivs_=181 ivs-run ivs_runner=24 flatwrap ivs_runner=0
```

955 normalized names, **zero** `ivs_runner_`, 181 `ivs_`, the stand-in that must fire showing 24 and the second
negative 0.

**Task 2, block 4** — `-- c-build pass cc=AppleClang c-presets=2` at rc 0, with the module line
`^tools/present/.*[.]c$ ivs-present-sources.txt` present, the toy tree writing the ninth list, the toy
`tools/present/good.c` present and `present` in `integrity.cmake`'s alternation.

**Task 2, block 5** — the suite:

```
ok 163 runner-process.present.neg.present-output-tree
# suite=runner-process executed=165 skipped=3 failed=0
```

**Task 2, block 6** — `controls=418/418`, with `control ok   c-build-unlisted-present-source`,
`control ok   _good/c-build` and `control ok   _good/release-assets`. A `_good/pkg-install` line does not exist in
this tree and never has (see Deviations).

**Task 2, block 7** — the two build-only proofs:

```
-- pkg-install pass prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22
-- release-assets pass release-selftest=14/14
```

`awk '!/^#/ && NF' data/expected/pkg-install-files.ids | wc -l` → `11`, unmoved.

**Task 2, block 8** — `phase-21-close=9586a66b832d9356fa2cb78407e3411d8c6b15d0 runner-paths=0`

**Task 2, block 9** — the four consistency steps at rc 0: `rights-pinned=4/4`, `rights=21 rights-cleared=1`,
`gates=160 lines=435`, `tracked=3059`, no `-- FAIL` line. `text` and `glossary` were run too, unchanged at
`-- text pass docs=68 claim-refs=27` and `-- glossary pass terms=9 doc-files=67 profile-keys=155`.

**Task 3, block 1** — `ids=173 present-ids=6`, and all six ids named.

**Task 3, block 2** — `gates=161 lines=438 present-rows=3 header-gates=161 header-lines=438`.

**Task 3, block 3** — `controls=418/418`, with `control ok   _good/important-gates` and all ten
`important-gates-*` controls green.

**Task 3, block 4** — `overlays-carrying-toy-line=10`, with `| TOOL-10 | Phase 23 | Complete |` in the real
record and in both toy records.

**Task 3, block 5** — the suite:

```
ok 163 runner-process.present.neg.present-output-tree
ok 164 runner-process.present.neg.present-output-exists
ok 165 runner-process.present.neg.present-output-extension
ok 166 runner-process.present.surface
ok 167 runner-process.present.link-closure
ok 168 runner-process.present.d31-non-regression
# suite=runner-process executed=170 skipped=3 failed=0
```

**Task 3, block 6** — `sh tools/gate.sh`, rc 0, wall 1m18.9s, last line:

```
gate: PASS steps=38/38 controls=418/418 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=738 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3059 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3059 history-commits=1 gates=161 lines=438 input-rows=31 input-policies=11 input-profile-fields=31 files=3059 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5126 tests-executed=5120 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

**Task 3, block 7** — `dash tools/gate.sh`, rc 0, wall 1m18.3s, last line **byte-identical**; `cmp` printed
nothing, `both shells agree` printed, and both captured files hash to
`0af97a485b0aed910c72e592eb4b22249af8fad219ea6bc330a980a0cfcef690`.

**Task 3, block 8** — `phase-21-close=9586a66b832d9356fa2cb78407e3411d8c6b15d0 runner-paths=0` at the phase's
last commit, not only at Task 2's.

**Task 3, block 9** — `tracked=3060 artifacts-tracked=0` at the close commit `beecd856`: the listing is
non-empty (so the probe is not vacuous) and no tracked path ends `.ppm`, `.wav`, `.vraw` or `.ivst`.
`git ls-tree -r beecd856 --name-only | wc -l` → `3060`, which is one more than the `3059` the block was first
recorded with: those figures were measured at `77012bf6`, and `beecd856` adds `23-02-SUMMARY.md` itself
(23-REVIEW IN-03). The figure is a count of the close commit and is asserted in no direction.

## Counters, recomputed at the close commit

| Token | Start | Close | Predicted | Note |
|---|---|---|---|---|
| `controls` | 416/416 | **418/418** | 418/418 | two new control directories |
| `rights` | 20 | **21** | 21 | the new ledger row |
| `rights-pinned` | 4/4 | **4/4** | 4/4 | unmoved: this phase makes no rights grant |
| `rights-cleared` | 1 | **1** | 1 | unmoved |
| `pkg-selftest` | 21/21 | **22/22** | 22/22 | `present-absent` |
| `release-selftest` | 13/13 | **14/14** | 14/14 | `present-unlisted-member` |
| `gates` | 160 | **161** | 161 | one new gate name, three rows |
| `lines` | 435 | **438** | 438 | three rows |
| `tests-expected` | 5114 | **5126** | 5120 | **the prediction is one preset short; see Deviations** |
| `tests-executed` | 5108 | **5120** | 5114 | follows `tests-expected` |
| `tests-skipped` | 6 | **6** | 6 | unmoved |
| `steps` | 38 | **38/38** | 38/38 | zero new steps |
| `faults` | 238 | **238/238** | 238/238 | zero new faults |
| `goldens` | 29 | **29** | 29 | zero new goldens |
| `prefix-files` | 11 | **11** | 11 | the limb is never installed |
| `handoffs` | 9 | **9** | 9 | unmoved |
| `claims` | 29 | **29** | 29 | TOOL-10 mints no claim |
| `provisional` | 28 | **28** | 28 | unmoved |
| `docs` / `doc-files` | 68 / 67 | **68 / 67** | 68 / 67 | this plan adds no page |

`tracked`, `files`, `hygiene-files` and `scanned` moved with the tree (3041 → 3060 at the close commit
`beecd856`, and `scanned` 733 → 738) and are asserted in no direction, per PLAN-LESSONS lesson 32 clause 2.
The three tree counts were first recorded as 3059, which is `77012bf6`; the close commit adds this summary
(23-REVIEW IN-03).

**Cost, recomputed and never quoted.** 6 × 0.10 + 0.05 + 0.05 + 0.31 + 0.31 + 3 × 0.005 = **1.335 hosted
cpu-s** — the ROADMAP's Phase 23 line, 6.4 percent of the 21 allowance, and inside the 25 percent reprice
threshold against both the frozen 1.135 (+17.6 percent) and the milestone's own 1.335 (0.0 percent). Six process
ids and not seven is why the folding of the CI refusal, both bounds and the removal into one id matters.

**Exit.** `exit B — the list is closed, nothing was decided`. TOOL-10 mints no claim, the tier ceiling is
**No claim**, and `claims=29` / `provisional=28` are asserted as invariants above. No software version moved:
`core/include/ivs/ivs.h` is still `0.4.0`, and this plan touches no path under `core/`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 — Bug] The plan's Task 2 suite block names two paths that do not exist on this host.**
- **Found during:** Task 2, running verify block 5.
- **Issue:** the block invokes the suite with `build/dev/tools/pack/ivs-pack` and
  `build/dev/host/libivs_retro.so`. The pack target's output name is `ivs_pack` (the hyphen convention was
  never applied to it) and on Darwin the shim is `libivs_retro.dylib`. The block exits 1 before any case runs
  with `runner-process-tap: …/tools/pack/ivs-pack is not executable`.
- **Fix:** the block was run with the two paths `build/dev/tests/CTestTestfile.cmake` itself passes, read from
  the generated file rather than assumed: `build/dev/tools/pack/ivs_pack` and
  `build/dev/host/libivs_retro.dylib`. Nothing else in the command changed.
- **Files modified:** none — this is a defect in the plan's verify text, not in the tree.
- **Commit:** reported, not adjusted: the block's output above is from the corrected invocation.

**2. [Rule 1 — Bug] The plan's Task 2 suite block greps a result format the suite does not print.**
- **Found during:** Task 2, the same block.
- **Issue:** the block greps `^(not ok|ok) runner-process\.present` and
  `grep -q -x -F -e 'ok runner-process.present.neg.present-output-tree'`. The TAP file prints
  `ok <n> <id>`, so a pattern anchored at `^ok runner-process` matches nothing **even when the case passes** —
  the block would report a false negative on a green suite.
- **Fix:** the greps were run as `^ok [0-9]+ runner-process\.present` and
  `grep -q -E '^ok [0-9]+ runner-process\.present\.neg\.present-output-tree$'`. The suite's own
  `executed=/skipped=/failed=` trailer is the second, independent reading, and both agree.
- **Files modified:** none.
- **Commit:** reported, not adjusted.

**3. [Rule 1 — Bug] The plan's Task 2 block 6 requires `control ok   _good/pkg-install`, which this tree has
never had.**
- **Found during:** Task 2, block 6.
- **Issue:** `tools/check/steps/pkg-install.sh:602` states "Controls cannot drive this step (it needs a built
  tree)", and no control directory has `pkg-install` as its `CHECK`. The line the block greps for cannot exist,
  so the block could never pass.
- **Fix:** the three controls that do exist were asserted (`_good/c-build`, `_good/release-assets`,
  `c-build-unlisted-present-source`) and the pkg-install positive is the step itself, asserted in block 7 at
  `pkg-selftest=22/22`.
- **Files modified:** none.
- **Commit:** reported, not adjusted.

**4. [Rule 1 — Bug] `ROOT=.` makes the `pkg-install` step fail for a reason unrelated to this plan.**
- **Found during:** Task 2, block 7, first attempt: `-- FAIL pkg-archive-diff: ar failed` and
  `sh: tools/check/core-symbols.sh: No such file or directory`.
- **Issue:** the step does `(cd "$pb/lib" && …)` and `(cd "$T/ar.inst" && ar x …)`, so a repository-relative
  `ROOT` and `CHECK_DIR` stop resolving after the `cd`. The four consistency steps are unaffected because none
  of them changes directory.
- **Fix:** blocks 7's two steps were run with absolute `ROOT` and `CHECK_DIR` (`ROOT="$PWD"
  CHECK_DIR="$PWD/tools/check"`), which is what `tools/gate.sh` passes. Heads `pkg-selftest=22/22` and
  `release-selftest=14/14`.
- **Files modified:** none.
- **Commit:** reported, not adjusted.

**5. [Rule 1 — Bug] The plan's two `tests-expected`/`tests-executed` tokens are one preset short.**
- **Found during:** Task 3, block 6.
- **Issue:** the plan's predicted table and its nineteen-token list say `tests-expected=5120` and
  `tests-executed=5114`. The suite's inventory grew by **six** ids and `tests-expected` is ids × **two**
  presets, so the movement is `+12`: the gate prints `tests-expected=5126 tests-executed=5120`. The predicted
  numbers are absent from both shells' lines (verified by grep); the measured ones are present.
- **Fix:** none available and none attempted — the measurement is the record. The token list was run with
  `tests-expected=5126` and `tests-executed=5120`, and the gate's own line above is the evidence.
- **Files modified:** none.
- **Commit:** the phase's counters table above states `5126` and `5120`.

**6. [Rule 1 — Bug] A `FORBID` comment would have become a third forbidden token.**
- **Found during:** Task 1, writing `rights-presented-owner-art/FORBID`.
- **Issue:** the plan asks for "`FORBID` holds exactly `rights-pinned-stale` and `rights-pinned-malformed`,
  with a comment saying what it does not cover and why". `tools/check/run-controls.sh:239-247` reads **every**
  non-empty `FORBID` line as a forbidden token and matches it as a substring, so a comment line there is a
  third, unmatchable token and the file no longer holds exactly the two the design names.
- **Fix:** `FORBID` holds exactly the two tokens, and the explanatory note lives in `CHECK` from line 2
  onwards — `CHECK`'s first line is the only part the runner reads. The note still says what the control does
  not cover and why, in the control's own directory.
- **Files modified:** `tools/check/controls/rights-presented-owner-art/CHECK`,
  `tools/check/controls/rights-presented-owner-art/FORBID`
- **Commit:** `3726e9e7`

**7. [Rule 3 — Blocking] `git ls-files` cannot see an untracked file, so every `FILELIST` verify block needs
its new paths staged.**
- **Found during:** Task 1, block 4: `-- FAIL rights-id-missing: presented-owner-art` while the row and its
  inventory line were both on disk.
- **Issue:** the plan's blocks build `FILELIST` from `git ls-files`. A newly written row is untracked until it
  is staged, so the step sees an inventory line with no row.
- **Fix:** the task's paths were `git add`-ed before the blocks ran, which is also the state the commit needs.
  No content changed.
- **Files modified:** none.
- **Commit:** n/a (process).

### Recorded, not auto-fixed

**1. [Recorded deviation from `23-RESEARCH.md` §4] The link closure reads `nm -P`, not bare `nm`.**
Measured on this host: BSD `nm` prints the **address** first and the name last, so `core-symbols.sh`'s `norm()`
reads a hex number. Bare `nm` on `build/dev/tools/inspect/ivs-inspect` yields 0 matches for `ivs_runner_` and 0
for `ivs_`. With `nm -P` (POSIX format, name first) the same binary yields 24 `ivs_runner_*` and 289 `ivs_*`,
and `build/dev/tools/flatwrap/ivs_flatwrap` yields 0 and 7. The case therefore pipes `nm -P` through a copy of
`norm()`'s recipe; `-g` is still not used. The `-P` is in the case's own header comment with this measurement.

**2. [Recorded deviation from `23-RESEARCH.md` §7] `runner/frame_export.h` is left alone, deliberately.**
The research asks for its stale "ivs-run --frame-ppm" sentence to be corrected in the same commit. It must not
be: ROADMAP criterion 3 requires `git diff --name-only 9586a66..HEAD -- runner/` to print **nothing**, and a
doc-comment edit under `runner/` fails the criterion that keeps the runner's refusals byte-identical. The
sentence describes one consumer and is now incomplete. This is a **stated limit**: the next phase that may
touch `runner/` corrects it. The same criterion is why no other path under `runner/` was touched.

**3. [Recorded deviation from `23-PATTERNS.md`'s scoping suggestion] The case does not reuse
`host-symbols.sh`.** That script's export limb is pinned to the shim's nine names and its palette limb refuses
names matching `palette|rgb|ppm|framepreview`, which fires on `ivs_frameppm_palette` under GNU ELF and not under
Darwin — a platform-split verdict. The case copies `core-symbols.sh`'s `norm()` recipe and makes its own
comparison, which is what the plan's `key_links` entry requires.

**4. [Stated limit] The removal's negative half cannot be interposed on.** The plan asks that a file replaced
between the create and the removal must **not** be unlinked. Interposing on that window needs a race, so it is
recorded here rather than claimed as tested. What *is* evidenced: the removal is observed on a file this run
created — `--frame-out "$tmp/pr/removal.ppm"` exists after the create and is gone after the failed second
create — which exercises the `lstat`-then-`unlink`-on-match path a matched identity takes. The positive half of
the pair (an unmatched identity is not removed) is unexercised.

**5. [Stated limit] The extension rule is generic, as the page states it.** `docs/presenting.md`'s token block
refuses "a name that does not end in `.ppm` or `.wav`", and its Command-surface section says only that "the
extension each one carries is the extension the token block below requires of it". The tool therefore accepts
either extension for either output rather than requiring `.ppm` on `--frame-out` and `.wav` on `--audio-out`;
being stricter than the oracle would be a divergence from it. A stricter rule is a page amendment and an owner
decision, not an executor's choice.

**6. [Not a deviation] The protected-branch guard fires on `main`.** As 23-01 recorded, `.planning/config.json`
sets `git.branching_strategy: "none"` and every one of the tree's 3060 tracked paths at the close commit
`beecd856` is committed on `main`.
All three commits landed on `main`, where the sequential dispatch reads them.

### Not deviations

Nothing else differed. No authentication gate was reached, no package manager ran, and no dependency, external
tool or network access was added. `runner/` is byte-identical to the Phase 21 close across all three commits.

## Known Stubs

None. Every count, every id and every registry row created here is wired to a mechanism that runs on every gate
run, and no value flows to a rendering surface that does not read it.

## Threat Flags

None beyond the plan's own register. The `present-*` refusals, the `refs/` exception, the CI refusal and the two
caps are the register's T-23-04, T-23-05, T-23-08 and T-23-09, each with the mitigation its row names and each
asserted by a committed id. No new endpoint, auth path, schema change or file-access pattern was introduced.

`gsd_run windows append` was not run: this plan leaves no stub, no skipped test and no unrun `<verify>` block
behind, so there was nothing to file.

## Deferred Issues

None observed. Nothing out of scope was touched, so `deferred-items.md` was not needed.

## Self-Check

- `tools/present/present.c`, `present.h`, `present_run.c`, `CMakeLists.txt`: FOUND (all four tracked at
  `77012bf6`).
- `build/dev/tools/present/ivs-present`: FOUND (built, executable, 955 normalized symbol names).
- `data/rights/presented-owner-art.json`: FOUND, added by `3726e9e7`.
- `3726e9e7`, `cc82530e`, `77012bf6` are each ancestors of `HEAD`: FOUND.
- `git merge-base --is-ancestor a01da9b1 cc82530e`: rc 0.
- `git diff --name-only 9586a66..77012bf6 -- runner/`: empty.
- `23-02-SUMMARY.md`: this file.

## Self-Check: PASSED
