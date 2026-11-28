---
phase: 22-decide-what-a-source-prints-or-close-the-list
plan: 01
subsystem: evidence-and-rights
tags: [vid-09, source-verdict, exit-b, prints-rule, admissible, w14, record-pass]
requires:
  - 21-01 (the closed candidate list, the in-step selftest harness, the freeze pin)
  - 21-03 (the committed verdict block, the second-read family, the form commit)
provides:
  - data/sources/verdict.json (the read-disposition record, one row per candidate)
  - data/expected/source-verdict-rows.ids (its frozen two-column copy)
  - the printed exit pair `admissible=<k>` / `prints-rule=<m>`, both derived at the print site
  - an eight-path freeze pin (the record, its copy and the second-read instance are new)
affects:
  - 22-02 (the second-read join reads the third new pin path and the record's `second_read` column)
  - 22-03 (the registry rows, the `VID-09` flip and the six retired-resolver lines)
tech-stack:
  added: []
  patterns:
    - "a second record file whose two counts are derived at the print site, not asserted"
    - "a two-column frozen copy compared in both directions and column by column"
    - "a per-tree pin whose denominator is the named set in the script, never the line count"
key-files:
  created:
    - data/sources/verdict.json
    - data/expected/source-verdict-rows.ids
    - tools/check/schema/source-verdict.txt
    - tools/check/kinds/source-verdict.cmake
    - tools/check/controls/source-verdict-record/{CHECK,EXPECT,FORBID}
    - tools/check/controls/source-verdict-record/overlay/data/sources/verdict.json
    - tools/check/controls/source-verdict-record/overlay/data/expected/source-ledger-freeze.ids
    - tools/check/controls/_good/tree/data/sources/verdict.json
    - tools/check/controls/_good/tree/data/expected/source-verdict-rows.ids
    - data/expected/controls/source-verdict.ids
  modified:
    - tools/check/sources-stats.cmake
    - tools/check/sources-ledger.cmake
    - tools/check/steps/sources.sh
    - data/expected/sources-selftests.ids
    - data/expected/source-ledger-freeze.ids
    - tools/check/controls/_good/tree/data/expected/source-ledger-freeze.ids
    - tools/check/controls/sources-no-files/MAKE
    - the four control overlays that carry a whole-file pin copy
decisions:
  - "the exit pair is printed from two record files by sources-stats.cmake, and the step prints THAT derivation and not either kind's line, so `prints-rule` cannot come from a literal"
  - "the record, its frozen copy and data/stic/second-reader.json are three of the eight pinned paths: the first two are where the pair is counted from, and the third is the authority input 22-02's join refuses a rule on, so pinning it here freezes that authority before the join exists"
  - "the verdict block extraction moved to the top of sources-ledger.cmake and stays ONE reader, because the record's question and contradiction joins read it and a second reader would be a second grammar"
  - "the candidate ledger is read once, into the row_ids/row_src lists the id-set and column limbs already use, rather than parsed a second time into a cache"
  - "a control that fails the record kind also prints two sources-stat-missing findings, because a kind that refuses prints no pass line; recorded as a consequence of one mutation, not a sixth reason"
metrics:
  duration: "single session, three commits"
  completed: 2026-11-28
status: complete
actuals:
  tokens: 21770
  tasks: 3
  commits: 3
  commits_measured_before_summary_commit: 2
  plan_head_before: dd440651bdcec2bf825b8c4250ab361570191bf5
  plan_head_after: 41bd5ff
  plan_head_after_note: "measured with `git rev-parse HEAD` when this file was written: f041224 (Task 1) and 41bd5ff (Task 2). This file's own commit is the plan's third and a commit cannot name itself (the W1 deviation 21-01 and 21-03 recorded for their headers), so `commits: 3` is the two measured commits plus the one that carries this file."
---

# Phase 22 Plan 01: The record pass and the printed exit pair Summary

One `source-verdict` record with one row per candidate, its frozen two-column copy compared in both
directions and column by column, three joins that make the record a closed object rather than a table
of opinions, and the `prints-rule=<m>` count derived at the print site beside the `admissible=<k>`
Phase 21 already derives — so this phase's exit is arithmetic over two committed files and not a
judgement. No page was opened by this plan or by any step it touches.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.
The printed numbers, read from the two record files and from nowhere else:
`admissible=2` and `prints-rule=0`, printed on one line as
`source-verdict-rows=9 prints-rule=0` beside `sources-candidates=9 admissible=2`. `W14.3`'s prediction
of **both** possible token strings is in the plan's own delta table (`## Predicted token delta`), which
predicted `admissible=2 / prints-rule=0` for Exit B and `prints-rule>=1` for the exit not taken; this
plan implements the Exit B column only and writes no Exit A task. `claims=29 provisional=28` is the
pair W14.1 fixes for Exit B, measured unmoved.

**What the record says, and what it does not.** The seven candidates whose `admissibility` is not
`admissible` are `not-read` with `-` in every reading field: a document the closed list cannot reach is
never read and never decides. The two General Instrument catalogs are `not-printed` for the four
display-path questions and cite the pages the committed lines already name (1980 pdf 191, 192, 193,
199; 1982 pdf 462, 463, 464, 470). The negative is bounded to the five populated document classes:
`trade-press-teardown` has no candidate at all (K1, `PROJECT.md` D-66), so no row here speaks for it,
and the record's own `note` says so.

## Baselines

`start-commit: dd440651bdcec2bf825b8c4250ab361570191bf5` (measured with `git rev-parse HEAD` before
the first edit; the tree was clean). Every figure below was measured from its own file or its own
command in this session, before any edit, and none is quoted from a plan or an earlier record.

| Baseline | Value | How measured |
|---|---|---|
| `sources` pass line | `-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=5/5 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=31/31` | `sh tools/check/steps/sources.sh` on the real tree |
| control directories | `412` | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| steps | `38` | `ls tools/check/steps/*.sh \| wc -l` |
| `sources-selftest` inventory | `31` | `awk '!/^#/ && NF' data/expected/sources-selftests.ids \| wc -l` |
| `source-candidates.ids` | `9` | `awk '!/^#/ && NF' data/expected/source-candidates.ids \| wc -l` |
| `important-gates` pass line | `-- important-gates pass gates=146 lines=416` | `sh tools/check/steps/important-gates.sh` |
| gate summary line | the `sh tools/gate.sh` line in `## Both `gate: PASS` lines, verbatim` below | one `sh tools/gate.sh` run at the start commit |

No tracked-file count is quoted as a baseline: it moves with every record this phase commits
(lesson 32 clause 2).

## Task 1 — the thinnest end-to-end slice (commit `f041224`)

- `data/sources/verdict.json`, its schema and its hook: `schema/source-verdict.txt` carries `file`,
  `topkeys`, one `top` per top key, `array verdicts`, `idkey id`, the seven `keys` with one `req` each,
  the three `match` lines and `hook source-verdict`. **No `inventory` line** — `read_ids` appends whole
  lines (`lib.cmake:99`), so a two-column ids file would emit one `-id-missing` per line and one
  `-id-extra` per row (trap T1); the equality lives in the step.
- `kinds/source-verdict.cmake`: the `pdf <n>[, <n>...]` grammar in the hook (the DSL cannot hold a
  space in a regex), the `not-read` `-` rules, the reading-row non-`-` rules, `source-verdict-rows` and
  `prints-rule` counted in `hook_finish`, and `read_date` refused unless it is a `YYYY-MM-DD` string.
- `sources-stats.cmake` grew from two derived counts to four: it locates the **last**
  `-- source-candidates pass ` line and the **last** `-- source-verdict pass ` line, derives
  `sources-candidates`/`admissible` from `data/sources/candidates.json` and
  `source-verdict-rows`/`prints-rule` from `data/sources/verdict.json`, and runs all four through the
  same `stat_token` helper, so a deleted `gate_stat` is `sources-stat-missing` and a literal is
  `sources-stat-underived`. Fail-closed: an absent, empty or unparseable record yields `-1` for both of
  its counts.
- `sources-ledger.cmake`: one section after the candidate id-set equality and before the freeze pin,
  comparing the record's id set to `data/expected/source-verdict-rows.ids` in both directions
  (`source-verdict-id-missing` / `-id-extra`) with `source-verdict-empty: <path>` refusing an absent or
  empty file on either side, and printing `verdict-ids=<rows>/<frozen lines>`.
- The freeze pin widened from five paths to eight, with the denominator named in `FREEZE_REQUIRED` so a
  deleted line reads `7/8` rather than `7/7`.
- The toy tree carries its own record, its own frozen copy and its own eight-line pin; the four legacy
  overlays that replace the pin file wholesale each carry all eight paths and the toy's three 22-01
  lines byte for byte.
- The in-step harness's scratch tree gained its own record, its own frozen copy and the three new pin
  lines, so every one of the 31 existing cases still fails (or passes) for its own reason.

Measured: `source-verdict-rows=1 prints-rule=0 verdict-ids=1/1 ledger-freeze=8/8`,
`sources-selftest=31/31`, `controls=412/412`.

## Task 2 — the nine rows, the column equality, the three joins and the one stand-in (commit `41bd5ff`)

- `data/sources/verdict.json`: nine rows in the ledger's own order, seven `not-read` with `-` in every
  reading field and two `not-printed` on the four display-path questions. Every `id` is the candidate's
  slug and every `src_id` the candidate's own.
- `data/expected/source-verdict-rows.ids`: nine lines sorted by slug, `<slug> <disposition>`, header
  `rows=9 prints-rule=0`.
- `sources-ledger.cmake` gained the disposition-column equality
  (`source-verdict-disposition-mismatch`, symmetric) and three joins: the **candidate** join against the
  closed list already parsed into `row_ids`/`row_src` (`source-verdict-candidate`, one token with the
  detail naming which of the id and the `src_id` failed), the **question** join against the committed
  verdict block (`source-verdict-question`), and the **contradiction** join
  (`source-verdict-contradicts-record` for a disposition the answer cannot support,
  `source-verdict-partial-upgrade` for a `prints-rule` on a `partial`, because a partial is never
  upgraded to a rule). A row whose id is off the closed list is **not** skipped by the later joins: one
  overlay must be able to prove several questions about one row.
- The committed verdict block's extraction moved to the top of the file and stays one reader, because
  these joins read it; the corpus pin still counts `no_keys` from that same extraction.
- The paraphrase bound: at most 40 whitespace-separated words, no `"`, and printable ASCII only (a
  curly quotation mark of either kind is outside ASCII, which is why the ban needs no non-ASCII literal
  in the source). It runs **before** any other shape rule on the field, which is the only order in
  which it can fire.
- New control `source-verdict-record` (412 → 413) with five `EXPECT` lines and two `FORBID` lines, its
  overlay carrying one record row for a slug the closed list does not hold, and a pin copy naming all
  eight required paths with only the record's line re-taken. New inventory
  `data/expected/controls/source-verdict.ids`.

Measured: `source-verdict-rows=9 prints-rule=0 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8`,
`verdicts=9 not-read=7`, `controls=413/413`.

## Task 3 — the bound, the joins and the third pin path proved on a tree the step builds (this commit)

- The scratch tree gained a second candidate (`scratch-second`, `unreachable`, with its own rights row
  and inventory line), a second record row (`not-read`), and a third answer in its verdict block
  (`backtab-format-printed: partial`). The second row is what makes `ledger-verdict-id-missing` a check
  rather than an empty-record case; the `partial` key is what makes `ledger-verdict-partial-upgrade`
  reachable.
- A `_verdict_write` helper writes the scratch record from row strings, so each case changes one cell
  and the envelope is written in one place.
- Fourteen cases appended to `data/expected/sources-selftests.ids` (31 → 45) and implemented on the
  harness: `ledger-verdict-empty`, `-id-missing`, `-id-extra`, `-disposition-mismatch`, `-candidate`,
  `-question`, `-contradicts`, `-partial-upgrade`, `-paraphrase-words`, `-paraphrase-quote`, `-format`,
  `ledger-second-read-stale`, `verdict-prints-rule-stat` and `verdict-stat-underived`.
- `verdict-prints-rule-stat` is the constructed **correct** example for the new count: one `prints-rule`
  row on the block's `yes` key, the stats limb derives `prints-rule=1`, and the pass branch requires
  both the pass and that value — so the count is proved not to be pinned at zero by construction.
- The stats block now hands `sources-stats.cmake` **both** kinds' output concatenated, because it reads
  one inner pass line per kind; `verdict-stat-underived` doctors that same line to `prints-rule=9` on a
  tree holding one.

Measured: `sources-selftest=45/45`, `ledger-freeze=8/8`, `controls=413/413`.

## Every `<verify>` command and its result

21 commands and 21 `fails_when` clauses across the three tasks — the counts are equal. Every command
was run verbatim; the `rc` column is the shell status of the last command in each block.

### Task 1 (7 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh` on the real tree | rc=0; tail `-- sources pass … sources-selftest=31/31` |
| 2 | three `grep -q -E '^-- sources pass .*…'` | rc=0 (`source-verdict-rows=1 prints-rule=0`, `verdict-ids=1/1`, `ledger-freeze=8/8`) |
| 3 | frozen-list rows / header `rows=` / both pin line counts | `rows=1 header-rows=1`, rc=0 |
| 4 | two recomputed digests against their pin lines | `verdict=23836d71…`, `rows=f81d56cd…`, rc=0 |
| 5 | four overlay pin copies vs the toy pin | `four overlay pin copies carry eight lines each and the toy's three 22-01 lines`, rc=0 |
| 6 | `run-controls.sh` + `_good/sources` | `controls=412/412`, `control ok   _good/sources`, rc=0 |
| 7 | `sh` and `dash tools/gate.sh` | both rc=0, last lines byte-identical, `gate: PASS`, `steps=38/38`, `sources-candidates=9 admissible=2` |

### Task 2 (5 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh` on the real tree | rc=0 |
| 2 | nine-line copy, header counts, three pass-line substrings | `rows=9 prints-rule=0 header-rows=9 header-prints-rule=0`, rc=0 |
| 3 | `python3` over the record | `verdicts=9 not-read=7`, rc=0 |
| 4 | `run-controls.sh` + the control + its `EXPECT` | `controls=413/413`, `control ok   source-verdict-record`, rc=0 |
| 5 | `sh` and `dash tools/gate.sh` | both rc=0, identical, `gate: PASS`, `controls=413/413`, `admissible=2 … prints-rule=0` |

### Task 3 (6 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh` on the real tree | rc=0, zero `-- FAIL ` lines |
| 2 | inventory count and `sources-selftest=<t>/<t>` | `cases=45`, rc=0 |
| 3 | the fourteen names in the inventory | `fourteen cases named`, rc=0 |
| 4 | three recomputed digests + `ledger-freeze=8/8` | rc=0 |
| 5 | `run-controls.sh` + `control ok   source-verdict-record` | `controls=413/413`, rc=0 |
| 6 | `sh` and `dash tools/gate.sh` | both rc=0, identical, `gate: PASS`, `controls=413/413`, `sources-selftest=45/45` |

## Measured before and after, for every predicted count

Baseline is the start commit `dd44065`; "after" is measured at this plan's third commit.

| Token | Before | After | Predicted | Match |
|---|---|---|---|---|
| `controls` | 412/412 | **413/413** | 412 then 413 then 413 | yes |
| `source-verdict-rows` | absent | **9** | 1 / 9 / 9 | yes |
| `prints-rule` | absent | **0** | 0 / 0 / 0 | yes |
| `verdict-ids` | absent | **9/9** | 1/1 then 9/9 | yes |
| `verdict-columns` | absent | **9/9** | absent then 9/9 | yes |
| `ledger-freeze` | 5/5 | **8/8** | 8/8 at Task 1 | yes |
| `sources-selftest` | 31/31 | **45/45** | 31 then 31 then 45 | yes |
| `gates` / `lines` | 146 / 416 | **146 / 416** | unmoved | yes |
| `steps` / `faults` / `goldens` / `prefix-files` / `handoffs` | 38/38, 238/238, 29, 11, 9 | identical | unmoved | yes |
| `claims` / `provisional` | 29 / 28 | **29 / 28** | 29 / 28 (Exit B) | yes |
| `rights-pinned` / `rights-cleared` | 4/4, 1 | **4/4, 1** | unmoved | yes |
| `discrepancies` / `open` | 110 / 101 | **110 / 101** | unmoved | yes |
| `sources` / `sources-candidates` / `admissible` / `classes-covered` | 17 / 9 / 2 / 5/6 | identical | unmoved | yes |
| `scanned` | 726 | **729** | not predicted | +3 measured (the three new `data/` files the scanners enumerate) |
| `tracked` / `hygiene-files` / `files` | 2980 | **2993** | not predicted | +13 measured (10 new files plus the 3 the `scanned` row names) |

The token **order** on the merged pass line is not the plan's predicted order: the plan predicted
`… ledger-ids=9/9 ledger-freeze=8/8 ledger-columns=9/9 verdict-ids=9/9 verdict-columns=9/9 …` and the
tree prints `… ledger-ids=9/9 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9
…`, because the plan's own action (Task 1 (4), Task 2 (3)) places the verdict section after the id-set
equality and before the freeze pin, and `gate_stat` order is call order. Every token and every value is
as predicted, and no command in this plan depends on adjacency: each assertion separates them with
`.*`. Recorded as deviation 1 rather than silently reordered, because the plan's instruction and its
prediction disagree and the instruction is the imperative one.

## Both `gate: PASS` lines, verbatim

Baseline, at the start commit `dd44065` (one `sh tools/gate.sh` run):

```
gate: PASS steps=38/38 controls=412/412 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2980 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2980 history-commits=1 gates=146 lines=416 input-rows=31 input-policies=11 input-profile-fields=31 files=2980 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=5/5 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=31/31 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

The last run of this plan, at this plan's third commit — `sh tools/gate.sh` and `dash tools/gate.sh`,
run sequentially and never concurrently (lesson 33), last lines **byte-identical** (`cmp` prints
nothing):

```
gate: PASS steps=38/38 controls=413/413 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2993 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2993 history-commits=1 gates=146 lines=416 input-rows=31 input-policies=11 input-profile-fields=31 files=2993 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=45/45 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Task 1's run ended `controls=412/412` with `source-verdict-rows=1 prints-rule=0 verdict-ids=1/1
ledger-freeze=8/8`; Task 2's ended `controls=413/413` with `source-verdict-rows=9 prints-rule=0
verdict-ids=9/9 verdict-columns=9/9`. Both shells agreed on every run of this plan.

## The printed exit pair

From `data/expected/source-verdict-rows.ids`' header and from the step's one pass line, both recomputed
in this session:

```
admissible=2
prints-rule=0
```

printed on one line as `sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0`, with
`source-verdict-rows=9` between them so neither is required to be adjacent to the other. Both are
derived by `tools/check/sources-stats.cmake` from `data/sources/candidates.json` and
`data/sources/verdict.json` and compared to what their kinds printed. A run that printed
`prints-rule >= 1` was not seen and would have been Exit A, which this plan does not spec.

## Control totals

`controls=413/413` at every run that finished, measured three times (`/tmp/c2201t1.out` 412/412,
`/tmp/c2201t2.out` and `/tmp/c2201t3.out` 413/413), with **zero** `-- FAIL ` lines in each. One control
directory was added (`source-verdict-record`, 412 → 413). Three existing controls needed one line each
and are consequences of this plan's own additions, not pre-existing defects: `sources-no-files/MAKE`
gained `delete data/sources/verdict.json` (its `MAKE` enumerates every `data/**/*.json` of the toy tree
so the scan finds none, and the new record would otherwise have been the one file left); the four
whole-file pin copies gained the three new lines each (Task 1 step 6b).

## Deviations from plan

**1. [Rule 2 / recorded observation] The merged pass line's token order is not the predicted order.**
Found while comparing the measured line to the plan's `## Predicted token delta` table. Cause: the
plan's action text places the verdict section "after the existing id-set equality and before the freeze
pin", and `gate_stat` order is call order, so `verdict-ids`/`verdict-columns` print before
`ledger-freeze`. Fix: none applied — the instruction was followed and every value matches; the
prediction's order is the thing that was wrong. Files: `tools/check/sources-ledger.cmake`,
`tools/check/steps/sources.sh` (the header's stat list). No command depends on adjacency.

**2. [Rule 3 — blocking issue] `sources-no-files/MAKE` needed `delete data/sources/verdict.json`.**
Found during Task 1 when reasoning about the control before running it; that control's `MAKE`
enumerates every `data/**/*.json` of the toy tree and the new record would have been the only file left,
so `sources-no-files` would have stopped firing. Fix: one line. File
`tools/check/controls/sources-no-files/MAKE`. Commit `f041224`.

**3. [Rule 1 — bug in my own first draft] The candidate join's `continue()` suppressed the
contradiction join.** Found during Task 2 when the new control printed four of its five `EXPECT`
tokens. Cause: the join skipped the rest of the row when the id was off the closed list, so a row about
a document the list does not hold could never also contradict the block. Fix: only the `src_id`
comparison needs the candidate row, so only that one is skipped; the row is not dropped. File
`tools/check/sources-ledger.cmake`. Commit `41bd5ff`.

**4. [recorded consequence, not fixed] A control that fails the record kind also prints two
`sources-stat-missing` findings.** `source-verdict-record`'s overlay carries a 41-word paraphrase, so
the kind refuses and — a kind that refuses prints no pass line — the derived-stats limb refuses its two
tokens as missing. Measured reason set: the five `EXPECT` lines plus those two. Neither is forbidden and
neither is an `EXPECT` line, because a control that required them would couple itself to an incidental
consequence of how a failing kind reports. File `data/expected/controls/source-verdict.ids` records it.

**5. [recorded observation, not fixed] The `source-ledger-drift` control gained one extra finding.**
Its overlay replaces the toy candidate record with one that holds only `toy-extra-candidate`, so the toy
verdict row naming `toy-candidate` is refused by `source-verdict-candidate: toy-candidate`. The control
still passes — all three `EXPECT` lines occur and no `FORBID` line matches — and the finding is true of
that overlay's tree. Closing it would mean overlaying the verdict record too, which would make a
drift-stand-in also a verdict-join stand-in; the phase-21 inventory sentence "exactly the three EXPECT
lines" is therefore one finding short for that control, and this plan does not edit that Phase 21 file
(no plan in this phase declares it).

**6. [recorded deviation, deliberate ordering] The two catalogs' `second_read` field names second-read
row ids that do not exist until 22-02 lands them.** A verdict row is written once and a later fill would
edit a pinned row and re-take the pin for one field, so the reference is written here and is inert until
22-02's join reads it; 22-02's Task 1 is the commit that makes it resolve. The toy record's `second_read`
references `toy-family`, which does exist, so the 22-02 join will be quiet on the toy tree.

**7. [stated limit, not closed] The paraphrase bound is proved on constructed rows only.** Every real
row of this phase carries `-` in `paraphrase`, so the 40-word bound and the quotation-mark ban are
reached only by `ledger-verdict-paraphrase-words` and `-paraphrase-quote` on a tree the harness builds.
A bound exercised only by emptiness would be lesson 20's check that cannot fail; it is exercised by two
constructed rows instead, and the limit is stated rather than described as coverage.

**8. [stated limit, not closed] The record's id set is not compared to the candidate list in both
directions.** The plan asks for one direction (each record row is a candidate, with its own `src_id`),
and that is what `source-verdict-candidate` enforces. The reverse direction — every candidate carries a
verdict row — is *derived* rather than enforced by a second limb: the record's id set equals the frozen
copy's in both directions, it is a subset of the closed list, and `source-verdict-rows=9` and
`sources-candidates=9` are both derived from their own files by `sources-stats.cmake` on the same line,
so record = candidates. A `source-verdict-candidate-missing` token would have been a sixth token the
control's five-line `EXPECT` does not name, and the plan names exactly five.

**9. [recorded observation, not fixed] The toy tree's `sources-selftests.ids` still names eight cases
while the real tree names 45.** That file's own header says it "must name the same eight cases as the
real tree", which was already stale at 31 before this plan. The toy run therefore prints
`sources-selftest=8/8` and every one of those eight cases still passes on the toy tree, because the
cases build their own scratch tree from the harness and do not read the toy inventory beyond the names.
Not corrected here: adding fourteen names to the toy file would make the toy run execute fourteen cases
the toy tree cannot exercise differently, and no check compares the two inventories.

**10. [recorded observation] The `prints-rule` *missing-token* limb has no case of its own.** The
plan's fourteen cases include `verdict-prints-rule-stat` (the correct example) and
`verdict-stat-underived` (a literal in its place), but no `verdict-stat-missing`; the missing-token limb
for `prints-rule` is exercised by the shared `stat_token` helper, whose other invocation is
`ledger-stat-missing` on `admissible`. A fifteenth case would have made the inventory 46 and failed the
plan's own `[ "$t" -eq 45 ]`. The task's `done` sentence names "a deleted `prints-rule` token"; that is
one limb short of what its own case list specifies, and the list is what was implemented.

**11. [recorded observation] `data/expected/important-gates.ids` gained no row.** The registry rows and
the `VID-09` flip are 22-03's, because `important-gates.sh` refuses a row naming a non-accepted
requirement and `VID-09` stays `Pending` until that flip. Measured `gates=146 lines=416` before and
after, as predicted.

## Self-check

- Created files present: `data/sources/verdict.json`, `data/expected/source-verdict-rows.ids`,
  `tools/check/schema/source-verdict.txt`, `tools/check/kinds/source-verdict.cmake`,
  `data/expected/controls/source-verdict.ids`,
  `tools/check/controls/source-verdict-record/{CHECK,EXPECT,FORBID}` and its two overlay files.
- Commits exist and are ancestors of `HEAD`: `f041224`, `41bd5ff`, and this plan's third commit.
- No page was opened: no `refs/` path is tracked (`git ls-files 'refs/*'` is empty) and
  `git diff --name-only dd44065 HEAD -- data/rights/ data/expected/rights.ids docs/RIGHTS.md` is empty.
- The five protected paths (`data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`,
  `data/golden/`, `data/expected/pkg-install-files.ids`) are untouched by the phase diff.
- No `cleared` disposition was written anywhere, and no page text, image, scan, OCR dump or quotation
  entered any tracked path.

## Bookkeeping

`ROADMAP.md`'s Phase 22 row moved from `3 plans` to `1/3 plans executed` with `22-01` checked, and
`STATE.md` moved to `Plan: 2 of 3` with the two decisions above, one performance-metric row and the
session line, all via `gsd_run` (`roadmap.update-plan-progress`, `state.advance-plan`,
`state.record-metric`, `state.add-decision`, `state.record-session`). `state.advance-plan` refused
until the plan position was written in the labelled form its parser reads (`Plan: 1 of 3`); the
previous `Plan: Not started` is not one of the three shapes it accepts, which is why the tool reported
`plan_position_unreadable`. `.planning/state.json` and `.planning/config.json` are left uncommitted as
`EXEC-RULES.md` requires. `VID-09` is **not** flipped: it stays `Pending`, and its registry rows and
`Complete` flip are 22-03's Task 2, in one commit, for the two-direction reason `important-gates.sh`
imposes.

## PLAN COMPLETE

**Counts that moved:** `controls` 412 → 413; `source-verdict-rows` absent → 9; `prints-rule` absent →
0; `verdict-ids` absent → 9/9; `verdict-columns` absent → 9/9; `ledger-freeze` 5/5 → 8/8;
`sources-selftest` 31/31 → 45/45; `scanned` 726 → 729; `tracked` 2980 → 2993.
**Unmoved:** `steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`,
`claims=29`, `provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`,
`open=101`, `sources-candidates=9`, `admissible=2`, `classes-covered=5/6`, `gates=146`, `lines=416`.
