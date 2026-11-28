---
phase: 22-decide-what-a-source-prints-or-close-the-list
plan: 03
subsystem: evidence-and-rights
tags: [vid-09, exit-b, closed-negative, w13, w14, registry, acceptance]
requires:
  - 22-01 (the read-disposition record and the printed `admissible`/`prints-rule` pair)
  - 22-02 (the blind second read and its join)
provides:
  - the appended dated verdict section closing the list
  - six appended dated `resolver` sentences, status unchanged
  - the `VID-09` acceptance and its eight registry rows in one commit
  - the phase record's exit statement, empty enumeration and invariant sweep
affects:
  - Phase 24 (24-03 reconciles the D10-VID-08 packet and the ledger for the exit taken)
tech-stack:
  added: []
  patterns:
    - "an appended dated section as the only way a frozen block gains prose"
    - "a JSON string append that keeps the schema's prefix anchor and the derived count unmoved"
    - "an acceptance and its registry rows in one commit, because the accepted set is derived"
key-files:
  created:
    - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-03-SUMMARY.md
  modified:
    - docs/stic/reference-notes.md
    - data/discrepancies.json
    - data/expected/important-gates.ids
    - .planning/REQUIREMENTS.md
    - .planning/PROJECT.md
    - .planning/ROADMAP.md
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/sources-selftests.ids
    - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
    - the nine whole-file toy-registry overlays under tools/check/controls/*/overlay/data/expected/
decisions:
  - "the appended resolver text is one literal string used verbatim in all six rows, so a later reader can grep it and the six cannot drift apart"
  - "the append follows the existing `pending:` sentence inside the same JSON string, because tools/check/schema/discrepancy.txt anchors `resolver` at `^(test|measurement|pending):.+` and an append that displaced the prefix would refuse all six rows and move pending-resolvers"
  - "the exit statement is written in its one literal form and the other form is written nowhere in this phase's records; PROJECT.md's frozen D-61 row, which quotes both forms by design, is asserted unchanged rather than reworded to satisfy a grep"
  - "the eight registry rows register thirteen tokens at token-group granularity, not one row per case (sixteen) or per token (fifteen), because a `control` row registers every finding its EXPECT file requires and the phase line is 0.04"
  - "the toy registry's one `mutant` row names ledger-verdict-contradicts, so the toy selftest inventory had to gain that name in the same commit: a `mutant` row naming a case no inventory holds is important-gates-unknown-id on an otherwise green tree"
metrics:
  duration: "single session, three commits"
  completed: 2026-11-28
status: complete
actuals:
  tokens: 11467
  tasks: 3
  commits: 3
  commits_measured_before_summary_commit: 2
  plan_head_before: 49e68bb4f7698e7f85ae1c17f4e0a34270801935
  plan_head_after: 562f24e
  plan_head_after_note: "measured with `git rev-parse HEAD` when this file was written: c19b968 (Task 1) and 562f24e (Task 2). This file's own commit is the plan's third, and a commit cannot name itself (the W1 deviation 21-01, 21-03, 22-01 and 22-02 recorded), so `commits: 3` is the two measured commits plus the one that carries this file. `tokens` is chars/4 over `git diff 49e68bb..HEAD` measured before the summary commit (45870 bytes / 4)."
---

# Phase 22 Plan 03: The exit, the appended resolver lines and the acceptance Summary

The exit the arithmetic already decided, written in the one literal form the guardrails allow, beside the
printed pair it rests on; six source resolvers retired with an appended dated sentence whose bound travels
in the same sentence; the `VID-09` acceptance committed with the eight registry rows that make it legal;
and a phase record that states the exit, the empty enumeration and every invariant the phase did not move.
No page was opened by this plan, no rights row was written, and no claim, profile field, parameter literal,
snapshot literal, STIC rule, golden or install-file line moved.

## The exit

`exit B — the list is closed, nothing was decided`

The pair it rests on, printed by the `sources` step from the two record files and from nowhere else:

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=48/48
```

`admissible=2` is derived by `tools/check/sources-stats.cmake` from `data/sources/candidates.json`;
`prints-rule=0` is derived by the same file from `data/sources/verdict.json`. The two are asserted
independently and never as an adjacent literal, because the step's line prints them apart
(`source-verdict-rows=9` sits between them). `admissible ≥ 1 ∧ prints-rule = 0` is this exit. A run
printing `prints-rule ≥ 1` would have been the other exit and a stop, not a retarget; no run of this plan
printed it.

The six retired source resolvers, each with its `id`, its unchanged `open` status and its `pending:`
prefix:

| Row | Status before | Status after | `resolver` prefix |
|---|---|---|---|
| C7 | open | open | `pending:` |
| C81 | open | open | `pending:` |
| C86 | open | open | `pending:` |
| C96 | open | open | `pending:` |
| C97 | open | open | `pending:` |
| C98 | open | open | `pending:` |

`data/expected/discrepancies.ids` did not move, and the step still prints `discrepancies=110
pending-resolvers=20 open=101`.

**The reading of `D10-VID-08 remains`, stated once:** the D10-VID-08 packet of `docs/handoffs.md` remains
the only recorded resolver of the four display-path questions; the appended sentence retires the
**document-class** resolver and re-points nothing, so no row's own recorded measurement resolver is
retired, denied or moved (C96's `D11-EXEC-03` clause stays in that row's prefix untouched).

## The retarget enumeration

`W13`'s retarget enumeration is an **Exit A** obligation: it exists so a fitted retarget cannot be written
after the read. Under `prints-rule=0` nothing moves, so the enumeration's content is **the empty set**, no
placeholder file list is committed, and this section is the statement of that fact rather than a file list.

The arithmetic that decided it, recomputed in this task: `admissible=2` (Phase 21's closed count over the
nine candidates) and `prints-rule=0` (this phase's record over the nine reading dispositions), so
`admissible ≥ 1 ∧ prints-rule = 0 ⇒ Exit B`. A printed `prints-rule ≥ 1` would have been the other exit and
a **stop and re-plan**, never a speculative retarget chain; this plan contains no Exit A task, no
enumeration placeholder and no profile, literal, rule, golden or install-file edit.

`W13.3`'s two-exit statement is discharged by the predicted-token tables each of this phase's three plans
carries (`## Predicted token delta` in `22-01-PLAN.md`, `22-02-PLAN.md` and this plan), each of which
predicts both exits' token strings and says which exit produces which.

## Stated gaps

**1. stated gap, no registry row — the claims limb of D-61 has no recurring mechanism, and no recurring
mechanism exists.** `GUARDRAILS-v0.5` W14's must-move file `data/expected/claims-exit.ids` is absent from
this tree and no step reads a declared exit, so nothing refuses a phase that declares the other exit while
printing this one's pair. The claims pair is **measured** on every gate run from `data/claims.json` and
**stated** here; this phase mints nothing, so the pair cannot move, and Task 1's literal grep is a record
assertion and not a mechanism. No ids file was committed for it and no registry row was added.
`PROJECT.md`'s frozen `D-61` row is not reworded either way: a frozen decision row is never edited by the
phase that discloses its gap.

**2. stated gap, no registry row — a source's declared authority tag is a reader's check.** `-4` §8 gap
1's residual — whether a source's declared authority tag is *true* — has no mechanism and is unchanged by
this phase; nothing in this phase describes it as checked.

A third limit, restated rather than newly discovered: `.planning/` is outside the denylist scan and the
naming scope, so a page passage typed into a record is caught by nothing. This phase commits no page text,
page image, scan, OCR dump or quotation anywhere, and cites only `SRC-` ids `data/expected/sources.ids`
already holds.

## Baselines

`start-commit` of this plan: `49e68bb4f7698e7f85ae1c17f4e0a34270801935` (22-02's metadata commit, measured
with `git rev-parse HEAD` before the first edit; the tree was clean). The phase baseline 22-01 recorded is
`dd440651bdcec2bf825b8c4250ab361570191bf5`. Every figure below was measured from its own file or its own
command in this session before any edit.

| Baseline | Value | How measured |
|---|---|---|
| `sources` pass line | `-- sources pass … sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 … sources-selftest=48/48` | `sh tools/check/steps/sources.sh` on the real tree |
| `important-gates` pass line | `-- important-gates pass gates=146 lines=416` | `sh tools/check/steps/important-gates.sh` |
| gate summary | `gate: PASS … controls=414/414 … gates=146 lines=416` | one `sh tools/gate.sh` at the start commit |
| `scanned` / `tracked` | `729` / `3001` | the gate line at the start commit |

## Task 1 — the appended section and the six appended resolver sentences (commit `c19b968`)

- `docs/stic/reference-notes.md` gained **one** dated `##` section at the very end,
  `## The closed list and the exit it lands (2026-11-28)`, after every existing section (last heading was
  `## Plan 21-03: …` at line 276; the appended heading is line 295). Its heading names the closed list and
  the date; its content is, in order, the exit statement, the printed pair with the two record files it is
  derived from, the ten unchanged verdict lines and the four `no` answers `prints-rule=0` counts, the
  bound, the D10-VID-08 packet and the six rows' unchanged status, and the claims pair. The diff is
  additions only (numstat deleted-line column `0`), and the appended section is the file's last heading, so
  the extraction between `## Page-reading verdict` and `## Sources and method` cannot see it.
- `data/discrepancies.json`: one space and then the same literal sentence appended to the existing
  `resolver` string of C7, C81, C86, C96, C97 and C98 — **after** its current `pending:` sentence and
  inside the same JSON string. Nothing else in those six rows changed: `id`, `topic`, `sources`, `status`,
  `default_policy`, `evidence` and `note` are untouched, and no other row of the file moved (the file still
  holds 110 rows and still parses).
- `.planning/PROJECT.md` gained the `**Phase 22 exit (recorded at its close):**` paragraph immediately
  after the Phase 21 exit paragraph, naming the printed pair, the four `no` answers, the six retired source
  resolvers, the packet and the bounded negative with `trade-press-teardown`.
- `.planning/ROADMAP.md`'s Phase 22 entry gained its `**Exit**` line carrying the same literal form, its
  plan list moved to `3/3 plans complete` with the three boxes ticked, and its `**Cost**` line gained one
  sentence recording the arithmetic from the repriced allowance (0.31 + 0.31 + 0.04 = 0.66, 29.1 percent of
  the 2.27 repriced allowance and 2.13 times the frozen 0.310 line the entry still prints).

The exact sentence appended to all six rows, verbatim:

```
Appended 2026-11-28: closed-negative: the document class was searched (data/sources/verdict.json); none prints it; D10-VID-08 remains. The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.
```

The bound, verbatim, as it stands in the appended section and in each of the six sentences:

```
The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.
```

The sentence is ASCII only (no em dash, no curly quotation mark), because `tools/check/integrity.cmake`'s
ASCII rule is anchored to `data/` and would refuse the file. The em dash in the exit statement is legal
only in the two planning records and this one, which are under `.planning/` and therefore outside that rule.

## Task 2 — the eight registry rows, the `VID-09` acceptance and the toy mirror (commit `562f24e`)

- `data/expected/important-gates.ids` gained a new commented section naming `VID-09`, the verdict record,
  the blind second read and the exit, and **eight** rows over **eight** distinct gate names — two
  `control` rows and six `mutant` rows:

```
source-verdict-record control source-verdict-record VID-09
source-verdict-empty mutant ledger-verdict-empty VID-09
source-verdict-disposition mutant ledger-verdict-disposition-mismatch VID-09
source-verdict-question mutant ledger-verdict-question VID-09
source-verdict-partial-upgrade mutant ledger-verdict-partial-upgrade VID-09
source-verdict-format mutant ledger-verdict-format VID-09
source-verdict-prints-rule mutant verdict-prints-rule-stat VID-09
source-verdict-second-read control source-verdict-second-read VID-09
```

  Between them all **thirteen** tokens this phase adds are registered: `source-verdict-record`'s `EXPECT`
  requires `-id-missing`, `-id-extra`, `-candidate`, `-paraphrase` and `-contradicts-record`, and
  `source-verdict-second-read`'s requires `-second-read-missing`, `-second-read-count` and
  `-second-read-disagrees` — eight tokens from two `control` rows, because a `control` row registers every
  finding its `EXPECT` file requires. The five tokens neither single overlay can produce
  (`-empty`, `-disposition-mismatch`, `-question`, `-partial-upgrade`, `-format`) get their own `mutant`
  rows over the in-step cases that fire them, and `verdict-prints-rule-stat` is registered because the
  count the exit rests on must be proved able to read `1` rather than only ever `0`. The
  token-to-mechanism map is written into the section comment token by token, so a later reader can see
  which of the thirteen would go unregistered if a row were deleted. Every `mutant` id is a line of
  `data/expected/sources-selftests.ids`, the fourth inventory `important-gates.sh` reads, so no inventory
  edit was needed on the real tree.
- `.planning/REQUIREMENTS.md`: the `VID-09` checkbox is checked and its traceability row reads
  `| VID-09 | Phase 22 | Complete |`. Nothing else in that file changed — no other requirement's status, no
  claim count, no scope line, no checkbox for `TOOL-10` or `EV-09`.
- The toy tree, in the same commit: `tools/check/controls/_good/tree/data/expected/important-gates.ids`
  gained the one toy line `toy-verdict-record mutant ledger-verdict-contradicts VID-09`; the toy selftest
  inventory gained the case name that line resolves to (`ledger-verdict-contradicts`, header amended to
  `selftests=9`); and both toy requirement records gained `| VID-09 | Phase 22 | Complete |`. Without the
  inventory line the toy `mutant` row would resolve to nothing and the step would refuse
  `important-gates-unknown-id: mutant ledger-verdict-contradicts` on a green tree; without the two toy
  requirement rows the toy positive run would report the new accepted requirement as uncovered.
- All **nine** whole-file toy-registry overlays gained the same one toy line, so no overlay differs from
  the toy registry except in the ways its `DEVIATION` file already declares. No `DEVIATION` line was
  added: a declaration that matches no difference is `control-deviation-unused`.

Measured: `-- important-gates pass gates=154 lines=424`; `VID-09 rows=8`; `overlays=9`;
`controls=414/414` with `control ok   _good/important-gates` and zero `-- FAIL ` lines; both shells ending
on the same `gate: PASS` line.

## Task 3 — the sweep and the phase record (this commit)

- The five protected paths, against the phase baseline
  `dd440651bdcec2bf825b8c4250ab361570191bf5`: `git diff --name-only` over `data/profiles`,
  `data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden` and
  `data/expected/pkg-install-files.ids` printed **`<empty>`**. The liveness limb — the same predicate over
  the last commit that touched `data/stic/rules.json` (`3fe5373…` against its parent) — printed
  `data/stic/rules.json`, so the predicate is proved able to print a path it should (lesson 34 limbs 1
  and 2).
- The rights path, the same way: `git diff --name-only` over `data/rights`, `data/expected/rights.ids` and
  `docs/RIGHTS.md` printed **`<empty>`**, and the gate line this task's own run produced carries
  `rights-pinned=4/4` and `rights-cleared=1`. No rights row was added, edited or removed and no basis was
  recorded, because a basis is an owner act.
- The four file-read counts: `steps=38 faults=238 goldens=29 prefix-files=11`.
- The nineteen tokens the plan's sweep lists all hold on **one measured gate line** — the one this task's
  own `sh tools/gate.sh` run produced (`/tmp/gl2203t3.txt`), not Task 2's.
- `.planning/STATE.md`'s cost checkpoint was **not** touched (that is the milestone close's I5 line), and
  `docs/handoffs.md` was **not** edited (Phase 24's 24-03 reconciles the packet and the ledger).

## Every `<verify>` command and its result

20 `<automated>` blocks and 20 `<fails_when>` clauses across the three tasks (`grep -c` over the plan file
returns 20 and 20) — the counts are equal, one clause per command. Every command was run verbatim; `rc`
is the shell status of the last command in each block.

### Task 1 (7 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | six-sentence / six-bound / one-page-bound / last-heading counts | `sentences=6 bounds=6 page-bounds=1 last-heading=295 bound-line=311`, rc=0 |
| 2 | `python3` over the six rows | `rows 6 status-or-prefix-changed []`, rc=0 |
| 3 | `numstat` deleted column + the three frozen files | `append only`, rc=0, no frozen path printed |
| 4 | Exit B literal in three records, other form absent, D-61 unchanged | `project=1 roadmap=1 summary=1 exitA=0 d61-rows=1 d61-form=1`, rc=0 |
| 5 | `tools/check/steps/text.sh` | `-- text pass docs=67 claim-refs=27`, rc=0, zero `-- FAIL ` lines |
| 6 | `tools/check/steps/discrepancies.sh` | `-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47`, rc=0 |

(The plan's Task 1 `<verify>` holds six `<automated>` blocks; this table names six.)

### Task 2 (7 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `important-gates.sh` on the real tree | `-- important-gates pass gates=154 lines=424`, rc=0, zero `-- FAIL ` lines |
| 2 | `VID-09` row count + exact pass line + traceability row | `VID-09 rows=8`, rc=0 |
| 3 | nine overlays carry the toy line | `overlays=9`, rc=0 |
| 4 | both toy records, the toy registry and the toy inventory | `toy accepted set covered and the toy mutant row resolves`, rc=0 |
| 5 | thirteen tokens registered + every `mutant` row resolves | `thirteen tokens registered and every mutant row resolves to an in-step case`, rc=0 |
| 6 | `run-controls.sh` + `_good/important-gates` | `controls=414/414`, `control ok   _good/important-gates`, zero `-- FAIL ` lines, rc=0 |
| 7 | `sh` and `dash tools/gate.sh` | both rc=0, last lines byte-identical (`cmp` silent), `gate: PASS`, `gates=154 lines=424`, `controls=414/414` |

### Task 3 (6 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | protected-path diff against the recorded start commit | **`start=` printed empty** — see Deviation 1; run with the baseline extracted from the backticked form: `start=dd44065…`, `<empty>`, rc=0 |
| 2 | `sh` and `dash tools/gate.sh`, `cmp` the last lines | both rc=0, identical, `gate: PASS` |
| 3 | liveness limb over the last `data/stic/rules.json` commit | `range=3fe5373…^..3fe5373…`, printed `data/stic/rules.json`, rc=0 |
| 4 | rights path diff + the gate line's rights tokens | `<empty>`, `rights-pinned=4/4` and `rights-cleared=1` present, rc=0 |
| 5 | the four file-read counts | `steps=38 faults=238 goldens=29 prefix-files=11`, rc=0 |
| 6 | nineteen invariant tokens on one measured gate line | `nineteen invariants hold on one measured line`, rc=0 |
| 7 | the phase record's own greps | the exit statement, both `stated gap, no registry row` labels, `no recurring mechanism exists`, `admissible=2` and `prints-rule=0` all present, rc=0 |

## Measured before and after, for every predicted count

Baseline is this plan's start commit `49e68bb`; "after" is measured at the final tree. Every figure is
from the `sources`/`important-gates` pass lines or the gate line measured in this session.

| Token | 22-02 end | Task 1 | Task 2 | Task 3 (final) | Predicted |
|---|---|---|---|---|---|
| `gates` / `lines` | 146 / 416 | 146 / 416 | **154 / 424** | 154 / 424 | 154 / 424 at Task 2 |
| `controls` | 414/414 | 414/414 | 414/414 | **414/414** | unmoved |
| `discrepancies` / `open` / `pending-resolvers` | 110 / 101 / 20 | 110 / 101 / 20 | 110 / 101 / 20 | **110 / 101 / 20** | unmoved |
| `claims` / `provisional` | 29 / 28 | 29 / 28 | 29 / 28 | **29 / 28** | unmoved (Exit B) |
| `admissible` / `prints-rule` | 2 / 0 | 2 / 0 | 2 / 0 | **2 / 0** | unmoved |
| `docs` / `doc-files` | 67 / 66 | 67 / 66 | 67 / 66 | **67 / 66** | unmoved |
| `sources-candidates` | 9 | 9 | 9 | **9** | unmoved |
| `classes-covered` / `corpus-no` | 5/6 / 6 | same | same | **5/6 / 6** | unmoved |
| `source-verdict-rows` / `verdict-second-read` | 9 / 8/8 | same | same | **9 / 8/8** | unmoved |
| `sources-selftest` | 48/48 | 48/48 | 48/48 | **48/48** | unmoved |
| `scanned` / `tracked` / `files` | 729 / 3001 | 729 / 3002 | 729 / 3002 | **729 / 3002 / 3002** | not predicted; +1 tracked for this plan's own SUMMARY file |
| `steps` / `faults` / `goldens` / `prefix-files` / `handoffs` | 38/38, 238/238, 29, 11, 9 | same | same | **same** | unmoved |
| `rights-pinned` / `rights-cleared` | 4/4, 1 | same | same | **4/4, 1** | unmoved |

## Both `gate: PASS` lines, verbatim

`sh tools/gate.sh` (rc 0) and `dash tools/gate.sh` (rc 0) were run sequentially on the final tree; `cmp` of
the two last lines reported no difference, so the line below is both, byte for byte:

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3002 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3002 history-commits=1 gates=154 lines=424 input-rows=31 input-policies=11 input-profile-fields=31 files=3002 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=48/48 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

## Control totals

`controls=414/414`, measured three times in this plan — the baseline run at `49e68bb` (414/414), Task 2's
run (`/tmp/c2203.out`, 414/414) and the final run (414/414) — with **zero** `-- FAIL ` lines in each. No
control directory was added or removed: this plan's whole charge is the eight registry rows, and its
`_good/important-gates` positive run prints `control ok   _good/important-gates` with the toy tree's
accepted set, registry and nine overlays in agreement.

## Deviations from Plan

**1. [Rule 3 - Blocking, and a check that could not fail] Task 3's first `<verify>` extracts an empty
baseline and therefore passes vacuously.**
- **Found during:** Task 3 (1), the protected-path sweep
- **Issue:** The command extracts the baseline with `sed -n 's/^start-commit: //p'` over
  `22-01-SUMMARY.md`, but that file writes the line as
  `` `start-commit: dd440651bdcec2bf825b8c4250ab361570191bf5` `` — inside backticks, so the line does not
  begin `start-commit: ` and the substitution matches nothing. `S` came back empty, the `[ -n "$S" ] &&`
  guard then short-circuited the diff, and the block exited 0 on `[ -z "$out" ]` with `out` never set. The
  plan's own `fails_when` says the command exits 1 when `start=` prints empty; it does not, because the
  guard is on the left of the `&&` rather than a refusal. That is lesson 20's shape exactly: a sweep whose
  emptiness is indistinguishable from a sweep that never ran.
- **Fix:** Nothing was rewritten in 22-01's record (a completed plan's record is not edited by a later
  plan). The same predicate was run with the baseline read out of the backticked form
  (`grep -o 'start-commit: [0-9a-f]\{40\}'`), which yields `dd44065…`, and the sweep then printed
  `<empty>` for the five protected paths — so the intended assertion is genuinely satisfied, and the
  liveness limb below is what proves the predicate can print a path at all.
- **Files modified:** none (measurement only)
- **Evidence:** `start=dd440651bdcec2bf825b8c4250ab361570191bf5` then `<empty>`; liveness limb printed
  `data/stic/rules.json` over `3fe5373^..3fe5373`.

**2. [recorded observation, not fixed] The predicted-token table's `controls` row predicted 412/412 for
the phase baseline while the tree measured 414/414.** The plan's `## Predicted token delta` baseline line
carries `controls=412/412`, copied from 22-01's start commit; 22-01 and 22-02 each added one control
directory, so this plan's own start commit measures 414/414. Every other baseline token in that line is
exact. The plan's Task 2 and Task 3 assertions name `controls=414/414`, which is what the tree prints, so
no check was weakened; the stale figure is in the prose baseline only and is corrected here rather than
edited into the plan.

**3. [recorded observation] `tracked`/`files`/`hygiene-files` moved 3001 → 3002 and were not predicted.**
The one added path is this plan's own SUMMARY file, which Task 1 creates and commits. The plan's
`must_haves` says "only `gates` and `lines` grow, by the eight registry rows"; `tracked` is a
tracked-file count that moves with every record a phase commits, which is the reason 22-01 declined to
quote one as a baseline (lesson 32 clause 2).

**4. [recorded observation] `roadmap.update-plan-progress` rewrites the plan line to `3/3 plans executed`,
and the plan's own wording was restored.** The plan's Task 1 action says the Phase 22 plan list becomes
`3/3 plans complete`. `gsd_run query roadmap.update-plan-progress 22` reported `plan_count: 3`,
`summary_count: 3`, `status: "In Progress"`, `complete: false` — the phase is not `Complete` until
`/gsd:verify-work` — and rewrote the line to `3/3 plans executed`. Phase 21's completed entry reads
`3/3 plans complete`, so the plan's literal wording was restored by one edit and the tool's write is
recorded here rather than silently kept. The three boxes stay ticked either way and no check reads the
word.

## Bookkeeping

`ROADMAP.md`'s Phase 22 entry carries `3/3 plans complete` with the three boxes ticked, its `**Exit**` line
and the repriced cost arithmetic; `REQUIREMENTS.md`'s `VID-09` checkbox and traceability row read
`Complete`, and `gsd_run query requirements.mark-complete VID-09` reported `already_complete: ["VID-09"]`
with no write. `STATE.md` moved via `gsd_run`: `state.advance-plan` reported `advanced: false`,
`reason: last_plan`, `status: ready_for_verification`; `state.record-metric` appended the `Phase 22 P03`
row; two `state.add-decision` calls appended the exit-statement and resolver-append decisions; and
`state.record-session` set `Stopped At` to `Completed 22-03-PLAN.md (exit B; gates=154 lines=424; VID-09
Complete)`. `state.update-progress` declined with `no Progress: line found in STATE.md body`, which is a
shape its parser does not read in this file; the frontmatter's own counts were updated by the other
handlers. `.planning/state.json` and `.planning/config.json` are left uncommitted as `EXEC-RULES.md`
requires, and the phase-boundary cost checkpoint in `STATE.md` was not touched.

## Invariants, each from its own token on the final gate line

`steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`,
`provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`, `open=101`,
`pending-resolvers=20`, `sources-candidates=9`, `admissible=2`, `classes-covered=5/6`, `corpus-no=6`,
`prints-rule=0`, `docs=67`, `doc-files=66`, `controls=414/414`, `source-verdict-rows=9`,
`verdict-second-read=8/8`, `sources-selftest=48/48`. Unmoved. Only `gates` (146 → 154) and `lines`
(416 → 424) grew, by the eight registry rows.

**No `cleared` row was written, and nothing was minted.** `data/profiles/`,
`data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden/` and
`data/expected/pkg-install-files.ids` have an empty diff across the phase, `data/rights/`,
`data/expected/rights.ids` and `docs/RIGHTS.md` have an empty diff, and `claims=29`/`provisional=28` is
the printed pair. No page text, page image, scan, OCR dump or quotation entered any tracked path.

## Cleanup

No temp tree, scratch file, background process or open connection was left behind: every measurement in
this plan ran through `mktemp` files that were removed in the same command, and the only files this plan
created are the tracked records above. `git status --short` is clean apart from the planning records this
plan updates.

## Self-Check: PASSED

- `docs/stic/reference-notes.md` — FOUND, appended section at line 295, append-only numstat
- `data/discrepancies.json` — FOUND, six appended sentences, 110 rows, parses
- `data/expected/important-gates.ids` — FOUND, 8 `VID-09` rows, `gates=154 lines=424`
- `.planning/REQUIREMENTS.md` — FOUND, `| VID-09 | Phase 22 | Complete |`
- `.planning/PROJECT.md`, `.planning/ROADMAP.md` — FOUND, exit literal present once each
- the toy registry, toy inventory (`ledger-verdict-contradicts`), both toy requirement records and all
  nine overlays — FOUND
- commits `c19b968` and `562f24e` — FOUND, ancestors of HEAD

## PLAN COMPLETE

**Counts that moved:** `gates` 146 → **154**; `lines` 416 → **424**; `tracked`/`files`/`hygiene-files`
3001 → **3002** (this plan's own SUMMARY file). **Everything else unmoved:** `controls=414/414`,
`steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`,
`provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`, `open=101`,
`pending-resolvers=20`, `sources-candidates=9`, `admissible=2`, `classes-covered=5/6`, `corpus-no=6`,
`prints-rule=0`, `docs=67`, `doc-files=66`.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.

## Code review fix pass (2026-11-28)

`/gsd:code-review --fix` closed the two high findings and the two cheapest medium findings of this
phase's `REVIEW.md` in four commits, one per finding, on the main checkout (`use_worktrees` is
`false`). Each fix keeps the phase's exit pair and every invariant; each new refusal has a liveness
guard, a committed stand-in and a `VID-09` registry row in the same commit. The details, the tokens,
the stand-ins and the re-run exploits are in `REVIEW.md` `## Findings closed`.

**Commits:** `00360d0` CR-01 (`source-verdict-candidate-disposition`), `07cfb064` CR-02
(`sources-stats-token-missing` / `-underived`), `e816baf1` WR-01 (the ninth freeze path
`docs/stic/reference-notes.md`), `b741f2d8` WR-03 (`source-verdict-duplicate`).

**Counts that moved, recomputed from the files:** `gates` 154 → **157**, `lines` 424 → **430** (six
registry rows, three new gate names); `ledger-freeze` 8/8 → **9/9**; `sources-selftest` 48/48 →
**54/54** (six appended cases); `tracked`/`files`/`hygiene-files` 3002 → **3003** (`REVIEW.md`).
**Unmoved:** `steps=38/38`, `controls=414/414` (no control directory was added), `faults=238/238`,
`goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28`, `rights-pinned=4/4`,
`rights-cleared=1`, `discrepancies=110`, `open=101`, `pending-resolvers=20`, `sources-candidates=9`,
`admissible=2`, `classes-covered=5/6`, `corpus-no=6`, `prints-rule=0`, `source-verdict-rows=9`,
`verdict-second-read=8/8`, `verdict-ids=9/9`, `verdict-columns=9/9`, `docs=67`, `doc-files=66`.
`refs-verified` reads `3/4` on the real tree (three hashed candidates are in the local cache; the
review's `0/4` was a `git archive` copy without `refs/`).

**Gate, `sh tools/gate.sh`, rc 0 (recorded verbatim):**

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3003 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3003 history-commits=1 gates=157 lines=430 input-rows=31 input-policies=11 input-profile-fields=31 files=3003 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

**Gate, `dash tools/gate.sh`, rc 0 (recorded verbatim; `diff` against the `sh` line prints nothing):**

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3003 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3003 history-commits=1 gates=157 lines=430 input-rows=31 input-policies=11 input-profile-fields=31 files=3003 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

**Deferred with an owner:** WR-02, WR-04, WR-05, WR-06 and IN-01 to IN-04 each have a row in
`.planning/STATE.md` (`## Deferred Items`) naming the owner and the milestone that next looks at it.
No rights grant was made, no page was opened or rendered, and no page text, image, scan or quotation
was committed.
