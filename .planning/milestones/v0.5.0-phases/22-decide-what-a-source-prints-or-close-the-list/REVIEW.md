---
phase: 22-decide-what-a-source-prints-or-close-the-list
requirement: VID-09
exit: "exit B — the list is closed, nothing was decided"
commit_range: 4f57439..e3d7a77
commit_range_as_briefed: 0406f8b..HEAD
depth: deep
reviewed: 2026-11-28
status: findings
files_reviewed: 26
files_reviewed_list:
  - tools/check/kinds/source-verdict.cmake
  - tools/check/schema/source-verdict.txt
  - tools/check/sources-ledger.cmake
  - tools/check/sources-stats.cmake
  - tools/check/steps/sources.sh
  - tools/check/controls/source-verdict-record/CHECK
  - tools/check/controls/source-verdict-record/EXPECT
  - tools/check/controls/source-verdict-record/FORBID
  - tools/check/controls/source-verdict-record/overlay/data/sources/verdict.json
  - tools/check/controls/source-verdict-record/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-verdict-second-read/CHECK
  - tools/check/controls/source-verdict-second-read/EXPECT
  - tools/check/controls/source-verdict-second-read/FORBID
  - tools/check/controls/source-verdict-second-read/overlay/data/sources/verdict.json
  - tools/check/controls/source-verdict-second-read/overlay/data/expected/source-verdict-rows.ids
  - tools/check/controls/source-verdict-second-read/overlay/data/stic/second-reader.json
  - tools/check/controls/source-verdict-second-read/overlay/data/expected/source-ledger-freeze.ids
  - data/sources/verdict.json
  - data/expected/source-verdict-rows.ids
  - data/expected/source-ledger-freeze.ids
  - data/stic/second-reader.json
  - data/discrepancies.json
  - data/expected/important-gates.ids
  - docs/stic/reference-notes.md
  - docs/stic/second-reader-protocol.md
  - tools/check/controls/_good/tree (toy verdict record, frozen copy, second-read instance, both inventories, both requirement records)
findings:
  critical: 2
  warning: 6
  info: 4
  total: 12
  necessity: 0
---

# Phase 22: Code Review Report

**Reviewed:** 2026-11-28
**Depth:** deep (per-file read, cross-file join tracing, and mutation re-proofs on `git archive` copies)
**Files Reviewed:** 26
**Status:** findings

## Summary

The phase is unusually disciplined: the exit is a printed pair rather than an assertion, the two new
controls pass, all 48 in-step cases pass, the six appended `resolver` sentences keep their `id`, their
`open` status and their `pending:` prefix, `discrepancies.ids` did not move, the ten committed verdict
lines are byte-identical, the appended section is the file's last heading and carries the K1 bound, and
both the protected-path and the rights-path diffs are empty against the phase baseline
`dd440651bdcec2bf825b8c4250ab361570191bf5` (the liveness limb prints `data/stic/rules.json`).

Every number the records state was recomputed from its own file and matches:

| Figure | Recorded | Re-measured |
|---|---|---|
| `prints-rule` / `source-verdict-rows` | 0 / 9 | 0 / 9 |
| `verdict-second-read` | 8/8 | 8/8 |
| `verdict-ids` / `verdict-columns` | 9/9 / 9/9 | 9/9 / 9/9 |
| `stic-read-rows` / `-agree` / `-resolved` | 8 / 7 / 1 | 8 / 7 / 1 |
| `ledger-freeze` | 8/8 | 8/8 |
| `sources-selftest` | 48/48 | 48/48 |
| `controls` | 414/414 | 414/414 |
| `gates` / `lines` | 154 / 424 | 154 / 424 |
| `discrepancies` / `open` / `pending-resolvers` | 110 / 101 / 20 | 110 / 101 / 20 |
| `claims` / `provisional` | 29 / 28 | 29 / 28 |
| `steps` / `faults` / `goldens` / `prefix-files` | 38 / 238 / 29 / 11 | 38 / 238 / 29 / 11 |
| `handoffs` / `docs` / `doc-files` | 9 / 67 / 66 | 9 / 67 / 66 |

Two things are nevertheless wrong in a way that can silently weaken the evidence, and six more that
should be fixed. Both high findings are proven by mutation on a `git archive` copy of `HEAD` with the
freeze pin re-taken over the mutated bytes — i.e. by a commit that a reviewer would see no failure
from. `prints-rule` itself is well defended: deleting `gate_stat(prints-rule …)` from
`sources-stats.cmake` fails the step (via `verdict-prints-rule-stat`), and `verdict-stat-underived`
refuses a doctored value, both re-proved here.

**Scope correction.** The brief's range `0406f8b..HEAD` covers six of the phase's ten commits; the
four 22-01 commits (`f041224`, `41bd5ff`, `c2565f1`, `21dce4c`) sit *before* it. This review used
`4f57439..e3d7a77`, the whole phase against its last pre-phase commit, and `0406f8b` only as
22-02's own `start-commit:`. The records themselves are right; the brief was short.

No candidate document was opened, rendered or quoted.

## Critical Issues

### CR-01: `not-read` is a free pass through every join, and nothing compares it to the candidate's own `admissibility`

**File:** `tools/check/sources-ledger.cmake:459` and `:519` (with the candidate join at `:447-454`)
**Severity:** high (BLOCKER)

**Issue.** Both the question/contradiction join and the second-read join open with
`if(vd STREQUAL "not-read") continue()`. The candidate join that runs before them (`:447-454`) compares
only `src_id`, never `admissibility` or `read_disposition`, so no limb anywhere asks whether a `not-read`
row's candidate is one the closed list actually *could not reach*. The closed list carries exactly that
field — `data/sources/candidates.json` holds `admissibility` (`admissible` / `unreachable` /
`inadmissible-tier`) and `read_disposition` (`read-allowed-local-cache` / `not-held` / `read-refused`),
and `sources-ledger.cmake` already parses the three-column `data/expected/source-candidates.ids` — and
nothing joins the verdict record to it.

Proven on a `git archive` copy of `HEAD`: flipping `gi-1980-catalog` — an `admissible` candidate with
`read_disposition: read-allowed-local-cache` — from `not-printed` to `not-read`, clearing its four
reading fields, moving its frozen line to `not-read` and re-taking all eight pin lines, leaves every limb
green:

```
-- sources-ledger pass ledger-ids=9/9 verdict-second-read=4/4 verdict-ids=9/9 verdict-columns=9/9
   ledger-freeze=8/8 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7
   corpus-no=6 forms=10
```

`prints-rule=0` is unchanged, `corpus-no=6` is unchanged, and the exit sentence is unchanged — but the
record has silently stopped recording the reading that the whole exit rests on. The record's own `note`
("The seven not-read rows are the seven candidates the list cannot reach") and the appended section
("`admissible=2`, `prints-rule=0` … from those two files") then state something the machine no longer
holds. This is the phase's own stated class — a field the join trusts and compares to nothing — with the
one disposition value that skips every join.

**Fix:** in the candidate join, fire `source-verdict-candidate` when a `not-read` row's candidate
`admissibility` is `admissible` (or when a *reading* row's candidate is not `admissible`), reading the
value out of the `row_adm`/`source-candidates.ids` column the limb already loads.

### CR-02: a deleted `gate_stat` on `sources-stats.cmake`'s own pass line is still invisible

**File:** `tools/check/sources-stats.cmake:154` (against its own header, `:6-20`)
**Severity:** high (BLOCKER)

**Issue.** The file exists, in its own words, because "a DELETED `gate_stat` call is invisible to every
reader of the pass line". Its two limbs cover the *kind's* line (`stat_token` refuses
`sources-stat-missing` when the inner line lacks a token) and the *value* (`sources-stat-underived`). No
limb covers the presence of the four tokens on **`sources-stats`' own** line, which is the line the step
merges into `-- sources pass`.

Proven: deleting line 154 (`gate_stat(source-verdict-rows "${mout}")`) leaves the step at rc 0 with the
count simply gone from the line the exit is read off:

```
-- sources pass sources=17 refs-verified=0/4 sources-candidates=9 admissible=2 prints-rule=0
   ledger-ids=9/9 … sources-selftest=48/48
```

No `source-verdict-rows=` anywhere, no `-- FAIL` line, no control and no registry row catches it. The
same holds for `gate_stat(admissible …)` at `:153`, so the pre-existing `admissible=2` limb of the exit
pair is equally exposed. `prints-rule` is covered only incidentally, because
`steps/sources.sh`'s `verdict-prints-rule-stat` case happens to require `prints-rule=1` on the
`sources-stats pass` line; there is no equivalent for the other three tokens.

**Fix:** add one case (or one limb) that requires all four tokens on the `sources-stats pass` line — e.g.
widen `verdict-prints-rule-stat`'s grep to `sources-candidates=[0-9]+ admissible=[0-9]+
source-verdict-rows=[0-9]+ prints-rule=1`, and add a `sources-stat-missing` case that deletes each token
in turn.

## Warnings

### WR-01: `docs/stic/reference-notes.md` is machine-read by three joins and is not in the eight-path pin

**File:** `tools/check/sources-ledger.cmake:586-594` (`FREEZE_REQUIRED`), block read at `:201-240`
**Severity:** medium (WARNING)

**Issue.** The `## Page-reading verdict` block of `docs/stic/reference-notes.md` is extracted and read by
the corpus pin, the question join (`source-verdict-question`) and the contradiction join
(`source-verdict-contradicts-record` / `-partial-upgrade`). The pin set names eight paths and this page is
not one of them, and the corpus pin only covers the `no` keys, so any non-`no` answer is mutable with
every limb green. Proven: `backtab-format-printed: partial` → `yes` with the pin re-taken leaves the
ledger green (`corpus-no=6` unchanged, no `-- FAIL`), yet that `partial` is exactly the answer the prose
at `docs/stic/reference-notes.md:38` cites as moving CR-01/CR-02/STIC-R03 to tier 1. The same is true of
`docs/stic/source-ledger.md`, whose seven-word mapping table the `ledger-vocab` limb machine-reads.

This predates the phase (21-03 read the same block), but 22-01 widened the pin to eight and stated the
rule — "a pin is only as strong as the set of files named here" — while adding two more joins onto this
one unpinned page.

**Fix:** add `docs/stic/reference-notes.md` (and `docs/stic/source-ledger.md`) to `FREEZE_REQUIRED`,
making the set nine or ten and updating the stat denominators the `_good` tree and the six overlay pin
copies carry.

### WR-02: the record's `pdf_page` column is grammar-checked and compared to nothing

**File:** `tools/check/kinds/source-verdict.cmake:110-116`; no join in `sources-ledger.cmake`
**Severity:** medium (WARNING)

**Issue.** `pdf_page` is the one required field no join reads. The kind checks only the
`^pdf [0-9]+([,] [0-9]+)*$` form; `sources-ledger.cmake` joins `id`, `src_id`, `question`,
`disposition` and `second_read`, and bounds `paraphrase`, but never looks at the page list. Proven:
changing the `gi-1980-catalog` row's `pdf_page` from `pdf 191, 192, 193, 199` to `pdf 999` with the pin
re-taken leaves every limb green. On a phase whose whole claim is "a record pass over committed
evidence", the one column that says *which committed evidence* is unchecked, and the same edit also
breaks the record's own note ("each cites the committed lines' own pages").

**Fix:** join each reading row's page numbers to the pages the block names for that row's `question`
keys and refuse a page the block does not name (`source-verdict-format: <id>/pdf_page` or a new token).

### WR-03: a duplicate line in the frozen verdict copy is silently resolved by `list(FIND)`

**File:** `tools/check/sources-ledger.cmake:394-395` (parse) and `:432` (`list(FIND vf_slug …)`)
**Severity:** medium (WARNING)

**Issue.** The frozen copy's parse loop appends `vf_slug`/`vf_disp` with no duplicate guard, the id-set
equality is a set comparison in both directions, and the disposition column is looked up with
`list(FIND vf_slug "${vid}" fi)`, which takes the first match. A second line for a slug is therefore
invisible to every refusal while the stat's own numerator and denominator disagree. Proven: appending
`gi-1980-catalog prints-partial` to `data/expected/source-verdict-rows.ids` with the pin re-taken prints
`verdict-ids=9/10` and passes. The verdict block got exactly this guard in 21-03 (`verdict-duplicate`,
review H-02) and the forms map has one; the copy 22-01 added does not.

**Fix:** in the parse loop, `if("${s}" IN_LIST vf_slug) gate_fail(<token> "${s}")` and `continue()`.

### WR-04: the `sources` step header's stat list no longer matches its pass line

**File:** `tools/check/steps/sources.sh:12-15`
**Severity:** medium (WARNING)

**Issue.** Line 13 says "The list above is exactly what the pass line carries, in the same order". It is
not: the line prints `verdict-second-read=8/8` and `verdict-columns=9/9` and the header names neither,
and the header's `verdict-ids` sits before `ledger-freeze` while the line prints it after
`verdict-second-read`. This is precisely the L-02 defect that line 13-15 records as already fixed once
("this header used to stop at `sources-selftest` while the line went on to print them"), reintroduced by
the two commits that grew the line. Nothing checks header against line, so it will drift again.

**Fix:** regenerate the header list from the printed line (18 tokens, line order) and, if the project
wants this held, derive one from the other at run time rather than restating it.

### WR-05: the disagreement clause never runs on this tree, so the reader rows' `verdict` cells are joined to nothing

**File:** `tools/check/sources-ledger.cmake:545-560`; the claim at `data/expected/important-gates.ids:860`
**Severity:** medium (WARNING)

**Issue.** The clause is scoped to `prints-rule` rows (correctly, and the scoping is documented), but this
tree holds `prints-rule=0`, so on the real tree the eight `verdict` cells of
`data/stic/second-reader.json` are read into the cache and never compared to anything — only the freeze
pin stands between them and an edit, and the pin is re-taken by the same commit that would make the edit.
Proven: flipping `registers-printed` from `agree` to `resolved` with the pin re-taken leaves the ledger
green. `data/expected/important-gates.ids:860` then states that "the second-read join and its
disagreement rule are what make `prints-rule=0` a CHECKED reading rather than one reader's word", which
overstates what runs: what runs is the *referential* join (8 references resolve, 8/8), not the
disagreement rule.

**Fix:** either join every reading row's references to their verdicts (refuse a `resolved` reader row
whose question the record still answers `not-printed`, and print the count of references actually
consulted), or state the limit in the join's comment and soften the `important-gates` sentence to name
the referential join.

### WR-06: the six appended `resolver` sentences assert a closed negative over a question the cited record never asked

**File:** `data/discrepancies.json:71, 811, 861, 961, 971, 981`
**Severity:** medium (WARNING)

**Issue.** One literal string is appended to all six rows: `closed-negative: the document class was
searched (data/sources/verdict.json); none prints it`. "it" is unstated, and the artifact it cites answers
four display-path keys — none of which is cycles-per-frame (C7), register read behaviour (C81), register
widths (C86), card layouts (C96), color-stack position (C97) or the Colored Squares decode (C98). For C7
the tension is direct: the cited record answers `rows-per-frame-printed: yes` and
`visible-geometry-printed: yes` and `timing-figure-readable: partial`, so a reader cannot tell which of
C7's facts the negative covers, and "none prints it" is not what that record establishes about geometry.

The mechanical requirements of the brief are all met — each row keeps its `id` and its `open` status, the
append sits after the existing `pending:` sentence inside the same JSON string (so the
`^(test|measurement|pending):.+` anchor holds and `pending-resolvers=20` is unmoved), and every one of
the six carries the K1 bound — so this is an accuracy finding, not a schema one.

**Fix:** name the question key(s) each row's negative rests on (`… searched for registers-printed,
display-enable-printed, window-lengths-printed and bus-hold-printed in data/sources/verdict.json; the two
admissible catalogs print none of them`), so C7's sentence does not claim more than the record holds.

## Info

### IN-01: the paraphrase guard's non-ASCII half has no case

**File:** `tools/check/kinds/source-verdict.cmake:58-68`; cases in `tools/check/steps/sources.sh:541-557`
**Issue.** The guard has three refusals (over 40 words, a straight `"`, any non-ASCII byte) and two cases,
covering the first two. The third branch is live — I verified independently that CMake's `^[ -~]*$`
refuses a UTF-8 curly quote and accepts plain text — but nothing committed proves it, and the kind's
header lists all three as the bound. **Fix:** add one case whose paraphrase carries a curly quote
assembled from bytes, so no non-ASCII literal enters a tracked file.

### IN-02: two cases are refused for more reasons than they state

**File:** `tools/check/steps/sources.sh:534-538` (the `-` refusal) and `:541-557`
**Issue.** A `-` on a non-`not-read` row fires both `-second-read-missing: <id>/-` and
`-second-read-count: <id>` (measured: two findings per row), and the two paraphrase cases set
`second_read: "-"` on a `not-printed` row, so each is also refused twice by the second-read join. The
harness comment claims each case is "refused for its own reason and not for a tree it did not mean to
change"; the tokens are still the right ones, so this is hygiene only. **Fix:** give the paraphrase rows a
`second_read` that resolves and counts, and either suppress `-count` when `nr` is 0 or state the
double-report in the case comment.

### IN-03: `verdict-second-read`'s numerator and denominator come from one loop

**File:** `tools/check/sources-ledger.cmake:539-566`
**Issue.** `sr_refs` and `sr_joined` are both incremented inside the same `foreach(rf …)`, so a record with
no reading rows prints `0/0`, not the `0/8` the comment at `:566` and `22-02-SUMMARY.md` claim. The guard
that catches that shape is `source-verdict-empty`/`-second-read-missing`, not this stat. **Fix:** count the
denominator from the reading rows' question keys (as the `-count` limb already does) so the stat can only
read `n/8`.

### IN-04: the frozen copy's header counts are compared to nothing at gate time

**File:** `data/expected/source-verdict-rows.ids:3` (`rows=9 prints-rule=0`)
**Issue.** The header states two counts; only a plan `<verify>` command compares them to the file (the
plan itself calls this "the open F-11 shape: a header count compared to nothing"). Both are correct today
(9 and 0, re-measured), but a stale header would be green. **Fix:** move that comparison into the ledger
limb that already parses the file, or drop the counts from the header.

---

_Reviewed: 2026-11-28_
_Reviewer: gsd-code-reviewer (adversarial pass; every mutation re-proved on a `git archive` copy with the
freeze pin re-taken)_
_Depth: deep_

## REVIEW COMPLETE

Findings by severity: **2 high / 6 medium / 4 low — 12 total.**

---

## Findings closed

Closed on 2026-11-28 in the **main checkout** (`workflow.use_worktrees` is `false` in
`.planning/config.json`, the documented opt-out, and `.planning/ops/EXEC-RULES.md` specifies a
sequential run on the main working tree), one commit per finding. Every number below is recomputed
from the file that produces it, and every exploit was re-run on a scratch copy of the committed tree
with its pin lines re-taken — the only evidence accepted for a fix here.

**Commits:** `00360d0` (CR-01), `07cfb064` (CR-02), `e816baf1` (WR-01), `b741f2d8` (WR-03).

### CR-01 — a `not-read` row now has to agree with its candidate's own record

**Fix.** `tools/check/sources-ledger.cmake` parses each candidate's `read_disposition` beside the
`src_id` and `admissibility` it already held, and the candidate join compares the verdict row's
disposition to both: a `not-read` row on an `admissible` + `read-allowed-local-cache` candidate is
refused, and a reading row on a candidate that is not `admissible` + `read-allowed-local-cache` is
refused. `read-allowed-local-cache` is the only disposition a reading row can rest on, and the two
non-admissible states cannot be read at all, so the comparison is one equality over one row in both
directions. The scratch and toy fixtures moved their admissible row from `not-held` to
`read-allowed-local-cache`, which is what its reading row actually rests on; the eight-line pin copies
were re-taken over the fixture's new bytes in the same commit.
**New token.** `source-verdict-candidate-disposition: <id> (<disposition> on <admissibility> + <read_disposition>)`.
**Stand-ins.** `ledger-verdict-not-read-admissible` (the exploit itself: the admissible row flipped to
`not-read` with every reading field cleared and the frozen copy moved) and
`ledger-verdict-read-unreachable` (the other direction), both registered under the new gate name
`source-verdict-candidate-disposition` (2 rows, `VID-09`).
**Re-run exploit.** Flipping `gi-1980-catalog` to `not-read`, clearing its four reading fields, moving
its frozen line to `not-read` and re-taking both pin lines, then running the step:

```
-- FAIL source-verdict-candidate-disposition: gi-1980-catalog (not-read on admissible + read-allowed-local-cache)
step rc=1
```

### CR-02 — `sources-stats.cmake` now samples its own pass line

**Fix.** `tools/check/sources-stats.cmake` reads the set it is about to print back out of the
`GATE_STATS` property (the same property `gate_finish` prints, not a restatement of intent) and
compares it to the four required names and to its own derivation. A deleted `gate_stat` call is
`sources-stats-token-missing`; a literal in its place is `sources-stats-token-underived`. The two
limbs the file already had judge the kinds' lines; these two judge the line the step merges into
`-- sources pass` and the exit pair is read off.
**New tokens.** `sources-stats-token-missing: <token>`, `sources-stats-token-underived: <token> (printed <p>, derived <d>)`.
**Stand-ins.** `sources-stats-token-missing` and `sources-stats-token-underived`, each running a copy
of the real checker with exactly one `gate_stat` line deleted or literal-replaced on the constructed
correct tree (no tree input can reproduce the mutation), registered under the new gate name
`sources-stats-token` (2 rows, `VID-09`).
**Re-run exploit.** Deleting `gate_stat(source-verdict-rows "${mout}")` from the checker and running
the step: `-- FAIL sources-stats-token-missing: source-verdict-rows`, step rc 1. Replacing it with
`gate_stat(source-verdict-rows "7")` (the record holds 9): `-- FAIL sources-stats-token-underived:
source-verdict-rows (printed 7, derived 9)`, step rc 1. In each mutated tree the step ALSO fails the
in-step selftest cases that run a copy of the same checker, because the doctored file is what they
copy — collateral of the mutation, not of the guard; on the committed tree the six new cases and the
other 48 pass (`sources-selftest=54/54`).

### WR-01 — `docs/stic/reference-notes.md` is the ninth freeze path

**Fix.** `FREEZE_REQUIRED` in `tools/check/sources-ledger.cmake` names
`docs/stic/reference-notes.md`, so the page the corpus pin, the question join and the contradiction
join machine-read is pinned (`ledger-freeze=9/9`). All eight pin copies name all nine paths — the real
file, the good tree and the six control overlays — and the in-step selftest pin loop is widened to
nine, so no copy can refuse a path it never touched. The eight-line copies were re-taken in the
CR-01 commit for the fixture's own bytes; this commit adds the ninth line to each.
**Stand-in.** `ledger-verdict-page-stale` appends one byte to the page after its pin is taken and is
refused by `source-ledger-freeze-stale: docs/stic/reference-notes.md`; registered under the existing
`source-ledger-freeze` gate name (1 row, `VID-09`).
**Re-run exploit.** `backtab-format-printed: partial` → `yes` with the pin left alone (the review's
own mutation, which the corpus pin cannot see because it covers only the `no` keys):
`-- FAIL source-ledger-freeze-stale: docs/stic/reference-notes.md`, step rc 1. Re-taking the line is
now a visible diff of a pinned file, which is the property the pin exists for.

### WR-03 — a duplicate slug in the frozen verdict copy is refused by name

**Fix.** The frozen copy's parse loop in `tools/check/sources-ledger.cmake` refuses a repeated slug as
`source-verdict-duplicate` and does not append it, so the id-set equality (a set comparison in both
directions) and `list(FIND)` (which takes the first match) can no longer resolve a duplicate silently
while the stat's numerator and denominator disagree. The verdict block and the forms map already had
this guard; the copy is the third reader with the same rule.
**New token.** `source-verdict-duplicate: <slug>`.
**Stand-in.** `ledger-verdict-copy-duplicate` appends a second line for one slug with a different
disposition, registered under the new gate name `source-verdict-duplicate` (1 row, `VID-09`).
**Re-run exploit.** Appending `gi-1980-catalog prints-partial` to `data/expected/source-verdict-rows.ids`
with its pin line re-taken: `-- FAIL source-verdict-duplicate: gi-1980-catalog`, step rc 1 (it printed
`verdict-ids=9/10` and passed before).

### Counts, recomputed from the files

| Figure | Before | After | Produced by |
|---|---|---|---|
| `gates` / `lines` | 154 / 424 | **157 / 430** | `awk` over `data/expected/important-gates.ids` |
| `ledger-freeze` | 8/8 | **9/9** | `FREEZE_REQUIRED` (nine paths) |
| `sources-selftest` | 48/48 | **54/54** | six appended cases in `data/expected/sources-selftests.ids` |
| `controls` | 414/414 | 414/414 | unchanged: no control directory was added |
| `tracked` / `files` / `hygiene-files` | 3002 | **3003** | this REVIEW.md, the only new file |
| `source-verdict-rows` | 9 | 9 | unchanged |
| `verdict-second-read` / `verdict-ids` / `verdict-columns` | 8/8 / 9/9 / 9/9 | 8/8 / 9/9 / 9/9 | unchanged |
| `sources-candidates` / `admissible` / `classes-covered` / `corpus-no` / `prints-rule` | 9 / 2 / 5/6 / 6 / 0 | 9 / 2 / 5/6 / 6 / **0** | unchanged |

`steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`,
`provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`, `open=101`,
`pending-resolvers=20` are unmoved. `refs-verified` reads `3/4` on the real tree (three hashed
candidates are in the local cache); the review's `0/4` was measured on a `git archive` copy without
`refs/`, which is a property of the copy and not of the tree.

**Gate, both shells, on the tree these records are committed over (recorded verbatim):**

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3003 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3003 history-commits=1 gates=157 lines=430 input-rows=31 input-policies=11 input-profile-fields=31 files=3003 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`sh tools/gate.sh` rc 0 and `dash tools/gate.sh` rc 0, sequentially; the two `gate: ` lines are
byte-identical (`diff` prints nothing) and neither log holds a `-- FAIL` line. `sh
tools/check/run-controls.sh` prints `controls=414/414` on the same tree.

### Deferred, with an owner, in `STATE.md`

WR-02 (`pdf_page` compared to nothing), WR-04 (the step header's stat list has drifted from its pass
line), WR-05 (the disagreement clause never runs at `prints-rule=0`), WR-06 (the six appended
`resolver` sentences name no question key) and the four low findings IN-01 to IN-04 each have a debt
row in `.planning/STATE.md` with the owner and the milestone that next looks at it.
