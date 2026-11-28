---
phase: 22-decide-what-a-source-prints-or-close-the-list
plan: 02
subsystem: evidence-and-rights
tags: [vid-09, second-read, blind-read, exit-b, prints-rule, w14, join, control]
requires:
  - 22-01 (the read-disposition record, its frozen copy and the eight-path pin)
  - 21-03 (the second-read family, its one-column inventory and its schema instance)
provides:
  - four page-reading rows in data/stic/second-reader.json, one per display-path question
  - the second-read join with its three refusals and the `verdict-second-read=<j>/<r>` stat
  - tools/check/controls/source-verdict-second-read (one overlay, three reasons, two forbidden tokens)
  - the toy mirror that keeps every control's positive run satisfiable
affects:
  - 22-03 (the exit commit reads a record whose two `not-printed` rows now have a dated blind check)
tech-stack:
  added: []
  patterns:
    - "a join that resolves each reference against the family's own inventory and prints its arithmetic"
    - "a disagreement rule scoped to one disposition, so it blocks one field and no other"
    - "a recorded isolation level: the row says which property the pass had, never which one it wished for"
key-files:
  created:
    - tools/check/controls/source-verdict-second-read/{CHECK,EXPECT,FORBID}
    - tools/check/controls/source-verdict-second-read/overlay/data/sources/verdict.json
    - tools/check/controls/source-verdict-second-read/overlay/data/expected/source-verdict-rows.ids
    - tools/check/controls/source-verdict-second-read/overlay/data/stic/second-reader.json
    - tools/check/controls/source-verdict-second-read/overlay/data/expected/source-ledger-freeze.ids
  modified:
    - data/stic/second-reader.json
    - data/expected/stic-second-read-rows.ids
    - docs/stic/second-reader-protocol.md
    - tools/check/sources-ledger.cmake
    - tools/check/steps/sources.sh
    - data/expected/sources-selftests.ids
    - data/expected/controls/source-verdict.ids
    - data/expected/source-ledger-freeze.ids
    - tools/check/controls/_good/tree/data/stic/second-reader.json
    - tools/check/controls/_good/tree/data/expected/stic-second-read-rows.ids
    - tools/check/controls/_good/tree/data/expected/source-ledger-freeze.ids
    - the five control overlays that carry a whole-file pin copy
decisions:
  - "the blind pass was a single enforced-order pass by the executing agent, not an isolated reader, and the record says so: the answer was written before the committed block was opened, and the plan's own prediction of four `no` answers was already in the agent's context, so no independence is claimed"
  - "a `resolved` reader row blocks `prints-rule` for its own field only, and the finding names the field taken from the question list at the reference's own position"
  - "a `-` in `second_read` on a row that is not `not-read` is refused by the missing-reference token, because a row that answered a question and names no check is the same defect as a reference to nothing"
  - "the toy tree gains the four rows and four inventory lines in the same commit as the join: a join the positive run cannot satisfy would turn every control red at once (T-22-11)"
  - "`source-verdict-record`'s pin copy was re-taken too, although the plan named four overlays: five hold the toy second-reader digest and a stale one is that control's forbidden token"
metrics:
  duration: "single session, two commits"
  completed: 2026-11-28
status: complete
actuals:
  tokens: 11322
  tasks: 2
  commits: 3
  commits_measured_before_summary_commit: 2
  plan_head_before: 0406f8b9255370c2f24553fa80c99fb12ac45c0c
  plan_head_after: 6bbb881
  plan_head_after_note: "measured with `git rev-parse HEAD` when this file was written: fcdb491 (Task 1) and 6bbb881 (Task 2). This file's own commit is the plan's third, and a commit cannot name itself (the W1 deviation 21-01, 21-03 and 22-01 recorded), so `commits: 3` is the two measured commits plus the one that carries this file. `tokens` is chars/4 over `git diff 0406f8b..HEAD` measured before the summary commit (45289 bytes / 4)."
---

# Phase 22 Plan 02: The blind second read and its mechanical join Summary

Four reader rows written from an act that opened the page render before the committed verdict block,
a join that resolves every reference against the second-read family's own one-column inventory and
prints its own arithmetic, a disagreement rule scoped to one disposition, and one control whose three
expected tokens are three separate reasons. No gate step opens a page, and nothing derived from a page
is committed beyond one word per question, a page number, a field list and a dated note.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.
The plan touched nothing this phase's exit depends on: `data/profiles/`,
`data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden/`,
`data/expected/pkg-export-files.ids` and `data/expected/pkg-install-files.ids` are byte-identical
across both commits, no `cleared` rights row exists (`rights-cleared=1`, unchanged), and the printed
pair is `admissible=2 prints-rule=0`, asserted independently on the one `sources` pass line.

**What the two `not-printed` rows now rest on.** They no longer rest on the same reader having written
both files. `data/sources/verdict.json`'s two reading rows carry four `second_read` references each,
every reference is a row id in `data/expected/stic-second-read-rows.ids`, the count equals the question
count on both rows, and the stat prints `verdict-second-read=8/8`. The isolation level is in the
record's own `reader` string, in the words the pass earned: **one enforced-order pass with no
isolation**.

## Baselines

`start-commit: 0406f8b9255370c2f24553fa80c99fb12ac45c0c` (measured with `git rev-parse HEAD` before the
first edit; the tree was clean). Every figure below was measured from its own file or its own command in
this session before any edit.

| Baseline | Value | How measured |
|---|---|---|
| `sources` pass line | `-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=45/45` | `sh tools/check/steps/sources.sh` on the real tree |
| control directories | `413` | `run-controls.sh` last line at the start commit (`413/413`) |
| second-read rows / inventory | `4` / `4` | `python3 -c` over the instance; `awk '!/^#/ && NF'` over the inventory |
| `sources-selftest` inventory | `45` | `awk '!/^#/ && NF' data/expected/sources-selftests.ids \| wc -l` |
| doc pages scanned by `text.sh` | `67` | the exact set `tools/check/steps/text.sh:27-31` counts |
| gate summary | `gate: PASS … gates=146 lines=416` | one `sh tools/gate.sh` at the start commit |

## Task 1 — the act, the four rows and the appended protocol section (commit `fcdb491`)

### Preconditions, each asserted before anything else

| Assertion | Returned |
|---|---|
| `ls -l refs/` | `SRC-gi-1980-catalog.pdf` 41975851 bytes, `SRC-gi-1982-catalog.pdf` 36703971 bytes, both under the gitignored `/refs/` |
| `command -v pdftoppm` | `/opt/homebrew/bin/pdftoppm` |
| `data/rights/gi-1980-catalog.json` | `disposition: owner-local-only`, `taken: nothing` |
| `data/rights/gi-1982-catalog.json` | `disposition: owner-local-only`, `taken: nothing` |

Neither PDF was fetched; both were present as the owner-local copies the 21-02 rights rows were written
for. No path under `data/rights/` was touched by this plan.

### The render

```
pdftoppm -r 150 -f <n> -l <n> -png -singlefile refs/SRC-gi-1980-catalog.pdf refs/pages/p22-1980-<n>.png
pdftoppm -r 150 -f <n> -l <n> -png -singlefile refs/SRC-gi-1982-catalog.pdf refs/pages/p22-1982-<n>.png
```

for `<n>` in 191, 192, 193, 199 and 462, 463, 464, 470. Eight renders under the gitignored
`refs/pages/`, 94 KB to 259 KB each. `pdftoppm -singlefile` appends `.png` to the prefix, so the eight
files were renamed once from `p22-1980-191.png.png` to `p22-1980-191.png`; that rename is the only
mutation of a render path.

### The answer, written before the committed block was opened

Answers into the gitignored `build/review/derived/`:

- `page-reading-191.txt` — `registers-printed: no (pdf 191)` and `display-enable-printed: no (pdf 191)`
- `page-reading-193.txt` — `window-lengths-printed: no (pdf 193)` and `bus-hold-printed: no (pdf 193)`
- `page-reading-notes.txt` — the pages read and one sentence of reason per answer, restating nothing a
  page says

`docs/stic/reference-notes.md`, `data/sources/verdict.json` and `docs/stic/source-forms.md` were not
opened before those three files existed. What was read was the eight renders only.

### The isolation actually achieved

**One pass, by the executing agent, with the order enforced and no isolation.** Three things are true
and none of them is a blind isolated read:

1. The answer was written to `build/review/derived/page-reading-*.txt` before
   `docs/stic/reference-notes.md` was opened. The order held, and it is the property the pass has.
2. The executing agent's own context already carried the plan's prediction — "four `agree` rows,
   because the committed `no` answers are what the same pages were read for in an earlier milestone" —
   so the pass is a re-derivation under an enforced order and **not** a blind derivation. A reader
   told the expected answer can only confirm or contradict it; it cannot be surprised by it.
3. No fresh isolated subagent was spawned, so the Phase 6 protocol's isolation level (one fresh reader
   per family, no prior conversation) was **not** achieved and is **not** claimed.

The record says exactly that: `data/stic/second-reader.json`'s `reader` string names the pass, its
date and the phrase "a SINGLE pass by the executing agent and not an isolated reader", states that the
order was enforced and no isolation was had, and states that the plan's prediction was in the agent's
context so the pass claims nothing about independence. The appended protocol section states the same
rule in general form: an enforced order with the answer written first is recorded as exactly that.

### The four diffs

| Question key | Page the answer rests on | Written before the block | Committed line | Diff |
|---|---|---|---|---|
| `registers-printed` | 1980 pdf 191, 192, 193, 199; 1982 pdf 462, 463, 464, 470 | `no` | `registers-printed: no` | agree |
| `display-enable-printed` | same eight pages | `no` | `display-enable-printed: no` | agree |
| `window-lengths-printed` | 1980 pdf 191, 192, 193, 199; 1982 pdf 462, 463, 464, 470 | `no` | `window-lengths-printed: no` | agree |
| `bus-hold-printed` | same eight pages | `no` | `bus-hold-printed: no` | agree |

Four `agree` rows, as predicted. This is a legitimate outcome and not a null result: it says the
committed lines survive a re-derivation from the renders under an enforced order. **It does not say
they survive an independent reader**, and no row claims that.

### The rows, the strings and the inventory

- `data/stic/second-reader.json` gained four rows whose `id` **is** the question key, so the join is by
  key and not by convention. Each carries `verdict: agree`, `pdf: pdf 191` or `pdf 193`, two to four
  hyphenated `fields_checked` names (the fields the reader looked for, never a restatement of the
  verdict) and a dated note citing `SRC-gi-1980-catalog` and `SRC-gi-1982-catalog` — both `admissible`,
  so `second-reader-stic-non-admissible` is quiet. No note restates a page's text: each says which
  fields were looked for, which pages were checked, and that the answer written first matches.
- `reader` and `method` each gained one appended sentence. Both are free `STRING`s, so the four
  existing rows' description is preserved by appending and not by rewriting.
- `data/expected/stic-second-read-rows.ids` gained the four ids, sorted (eight lines), and its header
  was amended to say what is true after this commit: the four family rows have a committed dated record
  page under `docs/stic/second-read-record-*.md`, and the four display-path rows' dated record is the
  row's own `note` plus 22-03's appended section, because a new page would move `docs` and `doc-files`.
- `docs/stic/second-reader-protocol.md` gained one **appended** section, `## The page-reading family
  (appended 2026-11-27)`: the blinded input (the render only, with the exact `pdftoppm` command), the
  forbidden inputs (the committed verdict block, the forms page, the verdict record, every other
  reader's output and the git history of any path), the output shape
  `<key>: (yes|no|partial) (pdf <n>)` into `build/review/derived/page-reading-<n>.txt` before the block
  is opened, the sentence "a page that prints none of it is answered `no` and nothing else is written",
  the resolution rule, and the isolation-is-recorded rule. Nothing above it changed.

**Stated limit, in these words and not called a bound:** the four new `note` strings are free `STRING`s
whose machine rules are `nonblank`-when-`resolved` and the every-cited-id-must-be-admissible join.
There is **no word bound and no quotation rule on `note`**. The 40-word/no-quotation bound belongs to
`data/sources/verdict.json`'s `paraphrase`, where every real row carries `-` and the bound is proved on
constructed rows by 22-01's two paraphrase cases; a bound on `note` would refuse the four existing
rows, whose notes are forty to fifty words long, so this plan invents none. Recorded as T-22-09's
stated limit and repeated here rather than described as a bound. A second stated limit, unchanged from
22-01: `.planning/` is outside every scan.

### The pin

`data/stic/second-reader.json` is one of the eight paths `FREEZE_REQUIRED` names, so its line was
re-taken after the last edit:

```
data/stic/second-reader.json ae303e5d10529b60a45b8f3e29f480c907000afc2d1a9801a90b89815091bf47
```

The toy line was re-taken in the same pass and came back **unchanged**
(`f5e0cadff9527121496027f60365dc309f4983656369b2f5df25f8ea3c6a665f`) because this task does not edit
the toy instance; re-taking it was the check that the two trees' lines are separate bytes.

### Task 1 verifies, verbatim results

| # | Result |
|---|---|
| 1 | `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)` then `-- sources pass … stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=45/45`, rc 0, no `-- FAIL` line |
| 2 | `rows=8 inventory=8`, rc 0: the pass line carries `stic-read-rows=8` and `ledger-freeze=8/8`, and each tree's own recomputed digest has an exactly-matching pin line in its own pin file |
| 3 | `four question keys are reader row ids`, rc 0 |
| 4 | `append only`, rc 0 (numstat deleted-line column `0`) |
| 5 | `-- text pass docs=67 claim-refs=27`, rc 0 |
| 6 | `doc pages=67`, rc 0, and the text pass line carries `docs=67` |

Measured on the real tree after Task 1: `stic-read-rows=8`, `stic-read-agree=7`,
`stic-read-resolved=1`, `ledger-freeze=8/8`.

## Task 2 — the join, the toy mirror, the control and the three cases (commit `6bbb881`)

### The join

`tools/check/sources-ledger.cmake` gained a section after the question and contradiction joins, inside
the verdict-record section 22-01 opened. It reads `data/expected/stic-second-read-rows.ids` with
`ledger_first_fields` as the reference set — the family's own one-column inventory, which the kind
already proves equal to the instance's rows, so one file is the reference set and there is no second
copy to drift — and for every verdict row whose `disposition` is not `not-read` it splits `second_read`
on commas and compares it to the `question` list:

| Condition | Token |
|---|---|
| a reference that is not a line of the inventory | `source-verdict-second-read-missing: <id>/<ref>` |
| a `-` on a row that is not `not-read` | `source-verdict-second-read-missing: <id>/-` |
| a reference count that differs from the question count | `source-verdict-second-read-count: <id>` |
| a `prints-rule` row whose referenced reader row is `resolved` | `source-verdict-second-read-disagrees: <id>/<key>` |

The third clause is scoped to `prints-rule` rows, so `not-printed`, `prints-partial` and
`prints-other-part` rows are not examined by it: a disagreement blocks the rule for that field and for
no other field. The key comes from the question list at the reference's own position, so the finding
names the field and not just the reader row. The reader rows' verdicts are read **once** into a global
property (`VR-READER-VERDICTS`), the way the kind caches its admissible set, so the join is one parse
per invocation and not one per reference.

`gate_stat(verdict-second-read "<joined>/<references>")` prints the join's own arithmetic, the numerator
being the references that resolved and the denominator every reference the reading rows carry — a join
that stops joining reads `0/8` and is visible instead of silent.

The `paraphrase` column is asserted by the kind 22-01 landed (`source-verdict-paraphrase`), which is
why this plan adds no second name for it: a reading row carrying a paraphrase is refused there, and the
bound is proved on 22-01's two constructed paraphrase cases rather than on the real tree's emptiness.

### The toy mirror

The toy verdict record's one row already carried four question keys and four references (22-01 wrote
them), so without rows the positive run would have failed `-missing` four times and `-count` once. This
commit adds four rows to `tools/check/controls/_good/tree/data/stic/second-reader.json` whose ids are
the four question keys, each `verdict: agree`, `pdf: pdf 1`, `fields_checked: ["field"]` and a note
citing `SRC-gi-1980-catalog`, and the four ids to the toy inventory (`rows=5`), keeping `toy-family`
because it is the control's disagreement fixture. The toy pin line was re-taken over the new bytes —
`2d6812acd395c7786aa62b89ea8d1c7a422479c285a3a190b39f2f9ae357af9d` — and copied into **every** overlay
pin copy that holds it (see Deviation 1: five, not the plan's four).

### The control

`tools/check/controls/source-verdict-second-read/`, `CHECK` = `sources`, one overlay carrying four files
and `EXPECT` naming exactly three tokens:

```
FAIL source-verdict-second-read-missing: toy-candidate/toy-absent
FAIL source-verdict-second-read-count: toy-candidate
FAIL source-verdict-second-read-disagrees: toy-candidate/rows-per-frame-printed
```

- `overlay/data/sources/verdict.json` — the toy row at `disposition: prints-rule`,
  `question: rows-per-frame-printed` (a key the toy block answers `yes`, so no contradiction exists),
  `pdf_page: pdf 1`, `paraphrase: -`, `second_read: toy-family,toy-absent`: two references against one
  question, one of which resolves to nothing.
- `overlay/data/expected/source-verdict-rows.ids` — the same row's second column moved to `prints-rule`,
  so the column equality 22-01 landed stays quiet.
- `overlay/data/stic/second-reader.json` — `toy-family`'s `verdict` moved to `resolved` (its note is
  already non-blank, so the schema's `when verdict=resolved nonblank note` rule is satisfied). The other
  four rows stay `agree`; only the referenced row is flipped.
- `overlay/data/expected/source-ledger-freeze.ids` — all eight required paths, re-taking the three lines
  the overlay's own bytes move (the record's, the frozen list's and `data/stic/second-reader.json`'s).

`FORBID` carries `source-verdict-contradicts-record` and `source-ledger-freeze-stale`: the first is the
finding a checker that treated a `yes` key as a contradiction would print (the row's key answers `yes`,
so a `prints-rule` there is legitimate), the second is the finding a checker that re-pinned from the
mutated tree, or named seven paths, would print. The measured reason set on the overlay, from a manual
run of the step, is exactly the three tokens and nothing else:

```
-- FAIL source-verdict-second-read-missing: toy-candidate/toy-absent
-- FAIL source-verdict-second-read-count: toy-candidate
-- FAIL source-verdict-second-read-disagrees: toy-candidate/rows-per-frame-printed
```

### The three in-step cases

Appended to `data/expected/sources-selftests.ids` and implemented in `tools/check/steps/sources.sh`, on
the inventory 21-01 paid for (A2: the unit is the inventory the harness reads, not the case):

| Case | Mutation | Token it must print |
|---|---|---|
| `ledger-verdict-second-read-missing` | the scratch reading row's `second_read` re-pointed at `not-a-reader-row` | `source-verdict-second-read-missing: scratch-candidate/not-a-reader-row` |
| `ledger-verdict-second-read-count` | `second_read: selftest-family,selftest-family` against one question | `source-verdict-second-read-count: scratch-candidate` |
| `ledger-verdict-second-read-disagrees` | a `prints-rule` row on the scratch block's `yes` key plus `sed` flipping the tree's own reader row to `resolved` | `source-verdict-second-read-disagrees: scratch-candidate/rows-per-frame-printed` |

The reader-row variant is built by `sed` from the here-document the scratch tree already carries; no
second here-document for that path exists, so `selftest-family` is never left unnamed. The
post-mutation pin block re-takes all **eight** paths after each case, including the scratch
`data/stic/second-reader.json`, whose line these cases now move.

### Task 2 verifies, verbatim results

| # | Result |
|---|---|
| 1 | `-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=48/48`, rc 0, no `-- FAIL` line |
| 2 | rc 0: the pass line carries `verdict-second-read=8/8`, `stic-read-rows=8`, and both exit tokens asserted independently |
| 3 | `cases=48`, rc 0, and the pass line carries `sources-selftest=48/48` |
| 4 | `ledger-good passes with the second-read join`, rc 0 (no `sources-selftest-ledger-good` line in the step output) |
| 5 | `controls=414/414`, rc 0, with `control ok   source-verdict-second-read` and `control ok   source-verdict-record` both present and zero `-- FAIL` lines in the runner output |
| 6 | rc 0: the three recomputed digests each have an exactly-matching pin line and the pass line carries `ledger-freeze=8/8` |
| 7 | both shells end on the same `gate: PASS` line, rc 0 |

## Both `gate: PASS` lines, verbatim

`sh tools/gate.sh` (rc 0) and `dash tools/gate.sh` (rc 0) were run sequentially; `cmp` of the two last
lines reported no difference, so the line below is both, byte for byte:

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3000 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3000 history-commits=1 gates=146 lines=416 input-rows=31 input-policies=11 input-profile-fields=31 files=3000 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=48/48 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

## Measured before/after for every predicted count

Every figure below is from the `sources` pass line or the gate line measured in this session, before the
edit that moved it and after the last edit that moved it.

| Token | 22-01 end | Predicted Task 1 | Measured Task 1 | Predicted Task 2 | Measured Task 2 |
|---|---|---|---|---|---|
| `controls` | 413/413 | 413/413 | 413/413 | 414/414 | **414/414** |
| `stic-read-rows` | 4 | 8 | **8** | 8 | **8** |
| `stic-read-agree` | 3 | 7 | **7** | same | **7** |
| `stic-read-resolved` | 1 | 1 | **1** | same | **1** |
| `verdict-second-read` | absent | absent | **absent** | 8/8 | **8/8** |
| `sources-selftest` | 45/45 | 45/45 | **45/45** | 48/48 | **48/48** |
| `ledger-freeze` | 8/8 | 8/8 | **8/8** | 8/8 | **8/8** |
| `admissible` / `prints-rule` | 2 / 0 | 2 / 0 | **2 / 0** | 2 / 0 | **2 / 0** |
| `docs` / `doc-files` | 67 / 66 | 67 / 66 | **67 / 66** | 67 / 66 | **67 / 66** |
| `gates` / `lines` | 146 / 416 | 146 / 416 | **146 / 416** | 146 / 416 | **146 / 416** |

No row was `resolved` in the real tree's four new reader rows, so the predicted "7, or one fewer per
`resolved` row" column resolved to `7` exactly. The plan's predicted final pass line matches this run's
token for token and differs only in **order**: the new stat prints where `gate_stat` is called, which is
`ledger-ids verdict-second-read verdict-ids verdict-columns ledger-freeze ledger-columns …` rather than
the plan's `… ledger-ids ledger-freeze ledger-columns verdict-ids verdict-columns verdict-second-read …`.
Same tokens, same values, one order — noted rather than "fixed", because the order is the call order and
moving it would move `sources-stats.cmake`'s parse for no evidence.

## Invariants, each from its own token on the gate line

`steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`,
`provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`, `open=101`,
`sources-candidates=9`, `admissible=2`, `classes-covered=5/6`, `docs=67`, `doc-files=66`,
`corpus-no=6`, `gates=146`, `lines=416`. Unmoved. `prints-rule=0` throughout: no run printed
`prints-rule ≥ 1`, so Exit A was never reached and this plan writes no Exit A task.

Nothing was minted: `data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`,
`data/golden/`, `data/expected/pkg-export-files.ids` and `data/expected/pkg-install-files.ids` have an
empty diff across both commits, and no `cleared` rights row was written.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A fifth overlay carries the toy second-reader pin line, and the plan named four**
- **Found during:** Task 2 (2), while re-taking the toy pin line
- **Issue:** The plan says the new toy `data/stic/second-reader.json` line must be copied into "the four
  legacy overlays' pin copies" — `source-ledger-drift`, `source-ledger-independence`,
  `source-ledger-rights` and `source-verdict-contradicts`. A `grep` over
  `tools/check/controls/*/overlay/data/expected/source-ledger-freeze.ids` returned **five** files that
  name that path: `source-verdict-record` also carries a whole-file pin copy (22-01 added it), and it
  does not edit `data/stic/second-reader.json`. Left at the pre-edit digest it would print
  `source-ledger-freeze-stale: data/stic/second-reader.json` for a path its overlay never touched, and
  `source-ledger-freeze-stale` is in that control's `FORBID` — so the failure mode would have been
  `control-forbidden-token`, which the plan itself names as this failure's signature.
- **Fix:** Re-took the line in all five overlay copies in the same commit. All six copies of the line
  (the toy pin plus five overlays) now carry the same digest,
  `2d6812acd395c7786aa62b89ea8d1c7a422479c285a3a190b39f2f9ae357af9d`, verified by `sort | uniq -c`
  returning `6` for one line.
- **Files modified:** `tools/check/controls/source-verdict-record/overlay/data/expected/source-ledger-freeze.ids`
  (plus the four the plan named)
- **Commit:** `6bbb881`
- **Evidence:** `run-controls.sh` ends `controls=414/414` with `control ok   source-verdict-record`.

**2. [Rule 3 - Blocking] Three more constructed rows needed a resolvable `second_read`**
- **Found during:** Task 2 (4), on the first run of the step after the join landed
- **Issue:** The plan says to change the scratch reading row's `second_read` from `-` to
  `selftest-family`. That row is `_vr_cand`, and three further row literals are written by cases that
  must **pass**: `verdict-prints-rule-stat` (the constructed correct example for `prints-rule=1`) and
  `verdict-stat-underived`, plus `ledger-verdict-partial-upgrade`, whose only intended finding is the
  partial upgrade. All three carried `second_read: "-"`, which the new join refuses on a row that is not
  `not-read`, so the two `ledger-good`-style limbs would have gone red and
  `ledger-verdict-partial-upgrade` would have reported three findings instead of one.
- **Fix:** Set `second_read: "selftest-family"` on all four literals in the same edit. Measured after:
  `sources-selftest=48/48` with no `sources-selftest-ledger-good` line, and
  `ledger-verdict-partial-upgrade` failing for its own token only.
- **Files modified:** `tools/check/steps/sources.sh`
- **Commit:** `6bbb881`

**3. [Rule 2 - Missing critical functionality] The new control's inventory line carries its reasons**
- **Found during:** Task 2 (3)
- **Issue:** `data/expected/controls/source-verdict.ids` documents each control's expected reason set in
  its header. Adding a bare `source-verdict-second-read` line would have left the phase's most
  consequential control undocumented in the one file a later reader consults about what it proves.
- **Fix:** Appended a comment block naming the three reasons, the two forbidden tokens and the reason
  one directory carries three reasons (0.31 hosted cpu-s per directory, A2's unit).
- **Files modified:** `data/expected/controls/source-verdict.ids`
- **Commit:** `6bbb881`

### Not deviations, recorded because they are the plan's own stated conditions

- **The isolation level is the pass's, not the protocol's.** The plan anticipated this and asked for the
  achieved level to be recorded; it is, in the `reader` string and above. This is a stated limit of the
  evidence, not a defect papered over.
- **The `note` column has no word bound.** Stated in T-22-09 and above in the plan's own terms.
- **`.planning/` is outside every scan.** Unchanged from 22-01 and restated rather than re-fixed.
- **Render directory.** The plan's `<objective>` and the dispatch rules say `build/review/derived/` while
  Task 1 (2) and the protocol say `refs/pages/`. The renders went to `refs/pages/` (the protocol's rule,
  and the directory the earlier milestone's renders live in) and the answers to
  `build/review/derived/`. Both are gitignored, and both were removed afterwards (below).

## Cleanup

Every artefact this plan created outside git was removed before the metadata commit:

- the eight renders `refs/pages/p22-1980-{191,192,193,199}.png` and
  `refs/pages/p22-1982-{462,463,464,470}.png` — `refs/pages/` is back to its 95 pre-existing entries;
- `build/review/derived/page-reading-191.txt`, `page-reading-193.txt` and `page-reading-notes.txt`.

No temp tree, scratch file, background process or open connection was left behind. `git status --short`
is clean apart from this SUMMARY and the planning records this plan updates.

## One requirement flip deliberately not taken

This plan's frontmatter declares `requirements: [VID-09]`, and `requirements.mark-complete VID-09` was run
and then reverted in the same session. `VID-09` stays **`Pending`** in `.planning/REQUIREMENTS.md` because
`22-03` owns the flip: under Exit B the requirement is complete only once the six appended
`closed-negative` resolver lines and the appended verdict section are committed, and a record that says
`Complete` while the exit commit is unwritten is a claim ahead of its evidence. `git diff` for
`.planning/REQUIREMENTS.md` is empty, so the requirement's status is where 22-01 left it.

## Known Stubs

None. No placeholder value, no unwired data source and no skipped test was introduced. The four reader
rows carry real verdicts from a real pass; the toy rows are fixtures in a control tree by design, which
is what that tree is for and not a stub in shipped evidence.

## Threat Flags

None. No new network endpoint, auth path, file-access pattern or schema change at a trust boundary. The
two trust boundaries this plan touches — page render to reader, and reader row to verdict row — were both
already named in the plan's own register (T-22-07 to T-22-11), and each mitigation landed with its
stand-in: two refusals from one committed control, three from three in-step cases, and the isolation
level recorded in the record itself.

## Self-Check: PASSED

- `data/stic/second-reader.json` — FOUND (8 rows)
- `data/expected/stic-second-read-rows.ids` — FOUND (8 data lines)
- `docs/stic/second-reader-protocol.md` — FOUND (append-only diff, `0` deleted lines)
- `tools/check/sources-ledger.cmake` — FOUND (join + `verdict-second-read`)
- `tools/check/steps/sources.sh` — FOUND (three cases, four row literals)
- `tools/check/controls/source-verdict-second-read/{CHECK,EXPECT,FORBID,overlay/**}` — FOUND
- `data/expected/sources-selftests.ids` — FOUND (48 data lines)
- `data/expected/controls/source-verdict.ids` — FOUND (`source-verdict-second-read` present)
- commit `fcdb491` — FOUND, ancestor of HEAD
- commit `6bbb881` — FOUND, ancestor of HEAD

## PLAN COMPLETE

Counts that moved: `controls` 413 → **414**, `stic-read-rows` 4 → **8**, `stic-read-agree` 3 → **7**,
`sources-selftest` 45 → **48**, `verdict-second-read` absent → **8/8**. Counts that did not move:
`stic-read-resolved=1`, `ledger-freeze=8/8`, `admissible=2`, `prints-rule=0`, `claims=29`,
`provisional=28`, `docs=67`, `doc-files=66`, `gates=146`, `lines=416`, `steps=38`, `faults=238`,
`goldens=29`, `handoffs=9`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110 open=101`,
`classes-covered=5/6`, `corpus-no=6`.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.
