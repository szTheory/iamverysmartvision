---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
requirement: ORACLE-01
commit_range: b3391d1..HEAD
reviewed: 2026-11-28T00:00:00Z
depth: deep
files_reviewed: 34
files_reviewed_list:
  - tools/check/steps/sources.sh
  - tools/check/steps/important-gates.sh
  - tools/check/sources-ledger.cmake
  - tools/check/kinds/source-candidates.cmake
  - tools/check/kinds/second-reader-stic.cmake
  - tools/check/schema/source-candidates.txt
  - tools/check/schema/second-reader-stic.txt
  - tools/check/rights-lib.cmake
  - tools/check/controls/source-ledger-drift/CHECK
  - tools/check/controls/source-ledger-drift/EXPECT
  - tools/check/controls/source-ledger-drift/FORBID
  - tools/check/controls/source-ledger-drift/overlay/data/sources/candidates.json
  - tools/check/controls/source-ledger-freeze-ids/CHECK
  - tools/check/controls/source-ledger-freeze-ids/EXPECT
  - tools/check/controls/source-ledger-freeze-ids/FORBID
  - tools/check/controls/source-ledger-freeze-ids/overlay/data/expected/source-candidates.ids
  - tools/check/controls/source-ledger-independence/CHECK
  - tools/check/controls/source-ledger-independence/EXPECT
  - tools/check/controls/source-ledger-independence/FORBID
  - tools/check/controls/source-ledger-independence/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-ledger-independence/overlay/data/sources/candidates.json
  - tools/check/controls/source-ledger-rights/CHECK
  - tools/check/controls/source-ledger-rights/EXPECT
  - tools/check/controls/source-ledger-rights/FORBID
  - tools/check/controls/source-ledger-rights/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-ledger-rights/overlay/data/sources/candidates.json
  - tools/check/controls/source-verdict-contradicts/CHECK
  - tools/check/controls/source-verdict-contradicts/EXPECT
  - tools/check/controls/source-verdict-contradicts/FORBID
  - tools/check/controls/source-verdict-contradicts/overlay/docs/stic/source-forms.md
  - data/sources/candidates.json
  - data/sources.json
  - data/rights/*.json
  - data/expected/source-candidates.ids
  - data/expected/source-ledger-freeze.ids
  - data/expected/source-classes.ids
  - data/expected/source-deciding-tiers.ids
  - data/expected/sources-selftests.ids
  - data/expected/verdict-corpus.ids
  - data/expected/stic-second-read-rows.ids
  - data/expected/rights.ids
  - data/expected/important-gates.ids
  - data/expected/controls/source-ledger.ids
  - data/stic/second-reader.json
  - docs/stic/source-ledger.md
  - docs/stic/source-forms.md
  - docs/stic/reference-notes.md
  - docs/RIGHTS.md
  - docs/provenance.md
  - tools/check/controls/_good/tree/data/expected/source-ledger-freeze.ids
  - tools/check/controls/_good/tree/data/sources/candidates.json
  - tools/check/controls/_good/tree/docs/stic/source-forms.md
findings:
  high: 2
  medium: 7
  low: 7
  total: 16
status: findings
---

# Phase 21: Code Review Report

**Reviewed:** 2026-11-28
**Depth:** deep
**Commit range:** `b3391d1..HEAD` (15 phase commits)
**Status:** findings

## Summary

The phase is records plus CMake/shell gate work, and most of it is sound. Every limb I could run
was run: the real tree's `sources` step passes, the `_good` positive control passes, all five new
control directories fail for reasons that include their `EXPECT` lines, the in-step selftest prints
`sources-selftest=8/8`, and `important-gates` prints `gates=133 lines=389`. The
`ledger-freeze` denominator really is named in the script (`FREEZE_REQUIRED`, three paths) rather
than counted from the pin file, the `cmake -E sha256sum` field split is a leading-hex regex rather
than a one-space assumption, the SRC-token scan's subshell loop is correctly harvested through a
file instead of a pipeline exit code, and the whole step runs identically under `/bin/dash`.

Every number the records state that a command can check recomputes to the stated value:
`sources-candidates=9`, `admissible=2`, `classes-covered=5/6`, `rights-joined=9`,
`ledger-vocab=7/7`, `forms=10`, `corpus-no=6`, `stic-read-rows=4 agree=3 resolved=1`,
`ledger-freeze=3/3`, `sources-selftest=8/8`, `gates=133`, `lines=389`, `controls=410`,
`rights=20`, and the `rights-lib.cmake` comment's `18` distinct refused/owner-local tokens.

Two things are wrong in a way that matters. The frozen list `data/expected/source-candidates.ids` is
a three-column copy of the ledger, but only its first column is ever compared to the record; its
`src_id` and `admissibility` columns are trusted by two other limbs and compared to nothing, and I
demonstrated a green gate with the two files disagreeing. And the verdict-block extractor accepts
several lines for the same question key while both the corpus pin and the form-to-verdict join
silently pick one, so a committed `no` can be shadowed without any pin re-take; I demonstrated that
too.

The rest is control and record quality: one overlay silently dropped a freeze pin line, three
controls' "these are the only reasons this refuses" postures are contradicted by their own runs, one
prose page still quotes the pre-21-03 freeze arithmetic, one prose page states a form grammar that
nothing implements, and fourteen new failure tokens have no committed stand-in.

---

## Narrative Findings (AI reviewer)

### H-01: The frozen list's `src_id` and `admissibility` columns are never compared to the record

**Severity:** HIGH
**File:** `tools/check/sources-ledger.cmake:263-281` (columns read), `:299-312` (column 2 used as the
rights join's expected source), `tools/check/kinds/second-reader-stic.cmake:44-46` (column 3 used as
the admissibility gate)

**Issue.** `data/expected/source-candidates.ids` is a three-column file
(`<slug> <SRC-id-or-dash> <admissibility>`), and `docs/stic/source-ledger.md:11-16` presents it as
the frozen copy of the record. `sources-ledger.cmake` reads column 0 into `frozen` and compares it to
the ledger JSON's `id` in both directions — but it never reads `src_id` or `admissibility` out of
`data/sources/candidates.json` at all, so columns 1 and 2 have no equality check against the file
they duplicate. Worse, two other limbs treat the frozen list as authoritative for those columns:
column 2 becomes `want` for `source-ledger-rights-source-mismatch` and `owned_src` for the orphan
direction (`:310`, `:328-346`), and column 3 is the whole of the second-read admissibility gate
(`sr_stic_admissible`). The doc's claim that "the row's `source` must be the candidate's own
`src_id`" (`docs/stic/source-ledger.md:35`) is therefore checked against the list's copy, not the
candidate's own `src_id`.

**Demonstrated.** On a `git archive HEAD` copy of the real tree I changed
`gi-1982-catalog SRC-gi-1982-catalog admissible` to `... unreachable` in
`data/expected/source-candidates.ids`, re-took that file's pin line (which is exactly what
`docs/stic/source-ledger.md:114-116` instructs a later finder to do when appending a row), and ran the
step:

```
-- sources pass sources=17 refs-verified=0/4 sources-candidates=9 admissible=2 ledger-ids=9/9
   ledger-freeze=3/3 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10
   stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8
EXIT=0
```

Green, with the record saying `admissible` and the frozen list saying `unreachable`, and
`admissible=2` printed from the record while the list that Phase 22's ancestry proof descends from
disagrees. (`gi-1980-catalog`'s column 3 happens to be covered by the four second-read rows; the
other eight rows are not.)

**Fix.** In `sources-ledger.cmake`, after building `fr_slug`/`fr_src`, read each ledger record's
`src_id` and `admissibility` and refuse a mismatch under two new named tokens
(`source-ledger-src-mismatch`, `source-ledger-admissibility-mismatch`) — or, better, drop the
duplicate columns and take the rights join and the second-read gate from
`data/sources/candidates.json` directly.

---

### H-02: A duplicate verdict line silently overrides the verdict the forms join sees, with no pin re-take

**Severity:** HIGH
**File:** `tools/check/sources-ledger.cmake:510-548` (extraction appends every matching line),
`:563-572` (corpus pin compares with `IN_LIST`), `:653-657` (`list(FIND verdict_keys ...)` takes the
first)

**Issue.** The verdict block is extracted line by line into two parallel lists, `verdict_keys` and
`verdict_vals`, and nothing refuses a key that appears twice. The corpus pin is then built from
`no_keys` and compared with `IN_LIST`, so a duplicate key is invisible to
`verdict-corpus-stale`/`verdict-corpus-extra`; and the form-to-verdict join resolves a form's key with
`list(FIND verdict_keys "${fkey}" vi)`, which returns the **first** occurrence. The forms map has its
own duplicate guard (`source-form-duplicate`); the verdict block has none.

**Demonstrated.** On a `git archive HEAD` copy I inserted `registers-printed: yes (pdf 191)` as the
first line of `## Page-reading verdict` in `docs/stic/reference-notes.md`, above the committed
`registers-printed: no (pdf 191)`. `docs/stic/reference-notes.md` is not a pinned path, so no pin had
to be re-taken:

```
-- sources pass ... corpus-no=6 forms=10 ... sources-selftest=8/8
EXIT=0
```

Green. `corpus-no` still counts `registers-printed` (from the later `no` line, which the pin still
names), while the forms join now sees `yes` — so `basis=prints-rule` is accepted and
`basis=not-printed` is refused for that key, i.e. the must-fail corpus and the join disagree and the
gate says nothing.

**Fix.** Refuse a repeated verdict key with its own token (`verdict-duplicate: <key>`) in the
extraction loop, the way `source-form-duplicate` already guards the forms map.

---

### M-01: `source-ledger-rights` silently dropped the third freeze pin line, so its tree runs at `ledger-freeze=2/3`

**Severity:** MEDIUM
**File:** `tools/check/controls/source-ledger-rights/overlay/data/expected/source-ledger-freeze.ids:1-2`
(two lines); claimed quiet in `data/expected/controls/source-ledger.ids:22-24`

**Issue.** Plan 21-03 widened `FREEZE_REQUIRED` to three paths
(`tools/check/sources-ledger.cmake:158-161`) and every other overlay was re-taken — the `_good` tree
and `source-verdict-contradicts` both carry three lines. This 21-02 overlay was not: it replaces the
good tree's three-line pin with a two-line one, dropping `docs/stic/source-forms.md` entirely. The
limb correctly refuses it, but the control's record says the opposite: "Its overlay re-takes both pin
lines, so the freeze stays quiet and the four tokens are the only reasons the step refuses."

**Demonstrated.** Applying the overlay to `_good/tree` and running the step:

```
-- FAIL source-ledger-freeze-stale: docs/stic/source-forms.md (no pin line)
-- FAIL source-ledger-rights-source-mismatch: toy-mismatch-candidate
-- FAIL source-ledger-rights-missing: toy-norights-candidate
-- FAIL source-ledger-rights-not-clearable: toy-norights-candidate
-- FAIL source-ledger-rights-not-clearable: toy-refused-candidate
-- FAIL source-ledger-rights-orphan: toy-orphan-rights
-- FAIL source-form-not-ancestor: docs/stic/source-forms.md
```

`run-controls.sh` only requires every `EXPECT` line to appear and no `FORBID` line to appear, so the
control still prints `control ok` and the missing pin line is invisible — the freeze limb's third path
is never exercised as quiet on that tree.

**Fix.** Re-take all three pin lines in that overlay (the forms digest is the `_good` tree's
`c9e52450…`, since this overlay does not edit the forms page) and correct the inventory comment.

---

### M-02: Three controls claim their `EXPECT` set is the *only* reason the step refuses, and none of them is

**Severity:** MEDIUM
**File:** `tools/check/controls/source-ledger-drift/overlay/data/sources/candidates.json:3`,
`tools/check/controls/source-ledger-independence/overlay/data/expected/source-ledger-freeze.ids:2`,
`data/expected/controls/source-ledger.ids:14,22-23`

**Issue.** All three run red for reasons their `EXPECT`/`FORBID` files do not name, and the harness
tolerates extra tokens, so nothing catches the drift. Measured:

| Control | `EXPECT` lines | `-- FAIL` lines actually printed |
|---|---|---|
| `source-ledger-drift` | 3 | 4 (+`source-form-not-ancestor: docs/stic/source-forms.md`) |
| `source-ledger-independence` | 3 | 9 (+2×`source-candidates-format`, 6×rights tokens, +`source-form-not-ancestor`) |
| `source-ledger-rights` | 4 | 7 (+`source-ledger-freeze-stale`, +`source-form-not-ancestor`) |

The `source-form-not-ancestor` finding in the first two is structural, not accidental: both overlays
edit `data/sources/candidates.json`, whose digest is also the `ledger-sha256` value inside
`docs/stic/source-forms.md`, so re-taking the freeze pin cannot make the form-ancestor limb quiet.
The records say the freeze limb "stays quiet and the three deciding-source tokens are the only
reasons the limb refuses (A3)" — the limb refuses for seven reasons.

**Fix.** Either extend those two overlays with a corrected `docs/stic/source-forms.md` whose
`ledger-sha256` names the mutated ledger, or add the token to each `EXPECT`/`FORBID` so the reason set
is stated; and delete the "only reasons" claims that the run contradicts.

---

### M-03: `docs/stic/source-ledger.md` still quotes the pre-21-03 freeze arithmetic

**Severity:** MEDIUM
**File:** `docs/stic/source-ledger.md:102`, `:106`

**Issue.** "Both files are pinned as `<path> <sha256>` lines in
`data/expected/source-ledger-freeze.ids`" and "a deleted pin line reads `1/2` and not `1/1`". The
script names **three** required paths (`tools/check/sources-ledger.cmake:158-161`, widened by this
phase with `docs/stic/source-forms.md`), so the file pins three and a deleted pin line reads `2/3`.
The pin file's own header was updated ("a deleted line reads 2/3", `data/expected/source-ledger-freeze.ids:7`)
and the `_good` tree's header says "Same three-path denominator as the real tree since plan 21-03";
this page was not. This is the defect class the project treats as a defect — a quoted figure that
disagrees with the file.

**Fix.** Change "Both files" to the three pinned paths and `1/2` to `2/3` (one sentence).

---

### M-04: `docs/stic/source-forms.md` states a strict appended-line grammar that nothing implements

**Severity:** MEDIUM
**File:** `docs/stic/source-forms.md:37-41`, `:49`; `tools/check/sources-ledger.cmake:632-644`

**Issue.** The page says lines appended after the `Appended after 2026-11-28:` marker follow a
stricter shape — "at most 40 words, no quotation mark of either kind, exactly one `SRC-` id and
exactly one page number" — and that "The ten committed forms are judged under the grammar they were
written in". The checker implements none of the marker logic: it reads the whole `## Forms` block with
one loop, applies the 40-word and quotation-mark rules to **every** line including the ten committed
ones (`:632-644`), and has no `SRC-`-id count and no page-count rule anywhere. A future form appended
after the marker with two page numbers, or with an `SRC-` id, passes.

**Fix.** Either enforce the appended-line rules (detect the marker line and apply the extra checks
below it) or delete the claims from the page; do not leave a stated rule that the gate cannot see.

---

### M-05: A second-read row passes if *any one* of its cited documents is admissible

**Severity:** MEDIUM
**File:** `tools/check/kinds/second-reader-stic.cmake:71-77`

**Issue.** The note is scanned with `REGEX MATCHALL "SRC-[A-Za-z0-9_-]+"` and the loop sets
`ok TRUE` on the first id that is in the admissible set, so a note citing an admissible document
**and** a document the closed list does not own at all passes. The comment above it states the rule as
"the document the row is evidence about … must be an admissible candidate", singular.

**Demonstrated.** On `_good/tree` I re-cited the one reader row's note to
`SRC-gi-1980-catalog and also SRC-gi-cp1600-um-1975` (the latter has no candidate row at all):

```
-- sources pass ... stic-read-rows=1 stic-read-agree=1 ... sources-selftest=8/8
EXIT=0
```

**Fix.** Require **every** cited `SRC-` id to be in the admissible set (`set(ok TRUE)` before the
loop, `set(ok FALSE)` on any miss), and keep the first offending id as the detail.

---

### M-06: Fourteen new failure tokens have no committed stand-in, and the records say otherwise

**Severity:** MEDIUM
**File:** `tools/check/sources-ledger.cmake` (token list, `:6-37`),
`tools/check/kinds/source-candidates.cmake:4-11`,
`tools/check/kinds/second-reader-stic.cmake:3`; contradicted by
`.planning/phases/21-…/21-02-SUMMARY.md:410` ("every limb added here … has a stand-in that fails for
[its own reason]") and `21-03-SUMMARY.md:437`

**Issue.** Cross-referencing every token the three new/extended files can emit against the five new
control `EXPECT` files and the eight in-step selftest `_want` strings leaves these unexercised by any
stand-in:

`source-ledger-freeze-missing`, `source-ledger-vocab-missing`, `source-ledger-vocab-pair`,
`source-form-block-empty`, `source-form-format`, `source-form-candidate`, `source-form-question`,
`source-form-words`, `source-form-duplicate`, `verdict-corpus-missing`, `verdict-corpus-extra`,
`source-candidates-unhashed`, `source-ledger-tier-vocab`, `second-reader-stic-format`.

Three of those (`source-candidates-unhashed`, `source-ledger-tier-vocab`, and the two
`verdict-contradicts-*` near-misses) appear only in a `FORBID`, which proves a limb is *not* firing,
never that it *would*. Deleting any of the fourteen checks leaves the gate green. This is the project
policy the phase is held to ("Every new equivalence or round-trip check needs a liveness guard and a
stand-in proving the guard can fail"); the in-step inventory was already paid for, so six of these
cost nothing but six `case` arms in `tools/check/steps/sources.sh`.

**Fix.** Add the cheap ones as in-step cases (`source-form-words` — append a 41-word form;
`source-form-duplicate` — repeat a key; `verdict-corpus-extra` — add a `no` line with no pin line;
`source-form-candidate` — a form on a slug off the list; `source-ledger-vocab-pair` — a table line
with an invented disposition; `source-ledger-freeze-missing` — delete the pin file), and record the
remainder as an explicit unproven list rather than claiming full coverage.

---

### M-07: The ledger says the 1980 catalog is `held-unread`; the second-read rows registered by the same plan record reads of its pdf 191

**Severity:** MEDIUM
**File:** `data/sources/candidates.json:23-31` (`gi-1980-catalog`, `admissibility: admissible`,
`read_disposition: not-held`), `docs/stic/source-ledger.md:60-64` (mapping word `held-unread:
admissible + not-held`), `data/stic/second-reader.json:2-3, 8-14`

**Issue.** The stored pair `admissible + not-held` is the mapping table's word `held-unread`. The
second-read rows this phase registers say the opposite of "unread": the `method` field is "render the
page image with pdftoppm at 150 dpi and re-read every disagreement at 200 dpi", and every row's note
ends `pdf 191 of SRC-gi-1980-catalog`, including a `resolved` verdict that records what "the dedicated
figures show". The committed Phase 6 record pages (`docs/stic/second-read-record-regs.md`,
`…-cards.md`, dated 2026-11-12) document the same read. The row's own `note` is honest ("No page was
opened by this phase"), but `read_disposition` carries no such qualifier and is the input to the read
rule at `docs/stic/source-ledger.md:68-80`, so a reader applying the table concludes the document has
never been read.

**Fix.** Either qualify the axis (a fourth `read_disposition` value such as
`read-allowed-local-cache` for a document read in an earlier milestone, with the mapping table
updated) or state in the row's `note` and in the mapping table that `not-held` is scoped to this
phase.

---

### L-01: An admissible project-path `src_id` prints the identical `source-candidates-format` line twice

**Severity:** LOW
**File:** `tools/check/kinds/source-candidates.cmake:173-176`,
`tools/check/schema/source-candidates.txt:29-30`

**Issue.** `src_id` has an unconditional `match src_id ^(SRC-[a-z0-9-]+|-)$` and, one line later, a
`when admissibility=admissible match src_id ^SRC-[a-z0-9-]+$`. A value that matches neither (the
project-path case the hook is built around) fails both, so the same token and the same detail are
emitted twice and the failure count is inflated. Measured on `source-ledger-independence`:

```
-- FAIL source-candidates-format: toy-project-candidate/src_id
-- FAIL source-candidates-format: toy-project-candidate/src_id
...
  source-candidates: 5 failure(s)      # for 4 distinct findings
```

The comment at `:175` asserts this is "the shape refusal and not a duplicate", which the output
contradicts.

**Fix.** Drop the unconditional `match` and express both cases in the `when` form (`when
admissibility=admissible match src_id ^SRC-…`, plus a `match src_id ^(-|SRC-…)$` that is only reached
when not admissible), or accept the duplicate and correct the comment.

---

### L-02: `sources.sh`'s `Stats:` header omits the three `stic-read-*` numbers it prints

**Severity:** LOW
**File:** `tools/check/steps/sources.sh:12`

**Issue.** The documented Stats list ends at `sources-selftest=<ok>/<total>`, but the pass line
prints `stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1` (merged from `rstats`). Every other
step's header lists exactly what its line carries, and `rights-lib.cmake` goes out of its way to keep
the two in the same order.

**Fix.** Append `stic-read-rows=<n> stic-read-agree=<n> stic-read-resolved=<n>` to line 12.

---

### L-03: The step can exit 1 with no `-- FAIL` line and no pass line

**Severity:** LOW
**File:** `tools/check/steps/sources.sh:361`

**Issue.** `[ -n "$sstats" ] && … || exit 1` is the only guard that an inner limb produced its stat
line. If any of the four `sed` extractions stops matching (a reformatted inner pass line, a renamed
kind), the step exits 1 with no named token — the gate reports a failed step whose reason is nowhere
in its output, which is the shape `gate_fail` exists to prevent.

**Fix.** Name the limb: `[ -n "$sstats" ] || { printf -- '-- FAIL sources-inner-pass-line: source\n'; exit 1; }`
and the same per limb.

---

### L-04: Four copies of the "first field of a non-comment line" reader

**Severity:** LOW
**File:** `tools/check/sources-ledger.cmake:57-77` (`ledger_first_fields`), `:165-186` (freeze pin
loop), `:262-284` (frozen three-column loop), `tools/check/kinds/source-candidates.cmake:22-42`
(`sc_first_fields`), `tools/check/kinds/second-reader-stic.cmake:28-42` (inline)

**Issue.** Five separate implementations of the same reader now walk three-column ids files. The
`ledger_first_fields` comment even names the reason (`read_ids` appends whole lines, so `lib.cmake` is
left alone) — but that argument justifies one new shared helper, not five. They have already drifted:
`ledger_first_fields` and the freeze loop skip a line whose first field is empty, `sc_first_fields`
does not, and the second-read reader silently skips any line with fewer than three fields.

**Fix.** Put one `ids_first_fields` / `ids_columns` helper in `tools/check/lib.cmake` and call it from
all five sites.

---

### L-05: A rights row path is built from an unvalidated first field of the frozen list

**Severity:** LOW
**File:** `tools/check/sources-ledger.cmake:299`

**Issue.** `set(rowp "data/rights/${slug}.json")` where `slug` is column 0 of
`data/expected/source-candidates.ids`, with no shape check. The ledger's own ids are schema-checked
(`match id ^[a-z0-9][a-z0-9-]*$`), so an off-list slug does produce `source-ledger-id-missing` — but
the `EXISTS`/`file(READ)` on the constructed path still runs first, and a frozen line such as
`../../../etc/passwd` would be joined into a path outside the tree. The ids file is pinned, so this is
not reachable by accident; it is reachable by anyone who edits it and re-takes the pin, which the doc
tells them to do.

**Fix.** Refuse a slug that does not match `^[a-z0-9][a-z0-9-]*$` before using it in a path (one new
token, or reuse `source-ledger-id-extra`).

---

### L-06: `read-partial` and `read-decides` store the same pair, so the two words are indistinguishable

**Severity:** LOW
**File:** `docs/stic/source-ledger.md:60-64`; `tools/check/sources-ledger.cmake:481-483`
(`VOCAB_ADM`/`VOCAB_RD`), `:512-520` (pair check)

**Issue.** Both words map to `admissible + read-allowed-local-cache`, and the pair check only tests
that each value is a member of the two closed vocabularies — it never checks that a word maps to the
pair the vocabulary says it denotes. So the table could be rewritten to `read-decides: admissible +
not-held` and `ledger-vocab=7/7` would still pass. A ledger that cannot distinguish "read partially"
from "read and it decides" cannot answer the question the seven words exist to answer, and no check
would notice the collapse.

**Fix.** Give the two words distinct stored pairs (a fourth `read_disposition` value), or add a
`VOCAB_PAIRS` table in the script that pins each word's expected pair and refuse a mismatch by word.

---

### L-07: The important-gates header says the independence control carries two refusals; its `EXPECT` names three

**Severity:** LOW
**File:** `data/expected/important-gates.ids:711-713`

**Issue.** "`source-ledger-independence` carries the two independence refusals (a project-authored
path and a registry tier outside the ceiling)". The control's `EXPECT` also requires
`source-ledger-src-unresolved: toy-unresolved-candidate`, and no row registers that token, so a third
mechanism is exercised without a gate name while the header says there are two. The same file's
`source-ledger-rights` paragraph names two directions and omits `source-ledger-rights-source-mismatch`
and `-not-clearable`, which are also `EXPECT` lines.

**Fix.** Say "three" and "four", or register the missing mechanisms; the pricing argument that shares
one directory between several gate names is unaffected.

---

## Recomputations performed

| Record | Stated | Recomputed | Command |
|---|---|---|---|
| `data/expected/source-candidates.ids` header | `candidates=9` | 9 | `awk '!/^#/ && NF' … \| wc -l` |
| `admissible` | 2 | 2 | step pass line |
| `data/expected/source-classes.ids` header | `classes=6` | 6 | `awk` count |
| `classes-covered` | 5/6 | 5/6 | step pass line |
| `rights-joined` | 9 | 9 | step pass line |
| `ledger-vocab` | 7/7 | 7/7 | step pass line |
| `forms` | 10 | 10 | step pass line |
| `corpus-no` | 6 | 6 | step pass line |
| `data/expected/stic-second-read-rows.ids` | `rows=4` | 4 | `awk` count |
| `stic-read-*` | 4 / 3 / 1 | 4 / 3 / 1 | step pass line |
| `ledger-freeze` | 3/3 | 3/3 | step pass line, `FREEZE_REQUIRED` length 3 |
| `data/expected/sources-selftests.ids` | `selftests=8` | 8 | `awk` count; step prints 8/8 |
| `gates` / `lines` | 133 / 389 | 133 / 389 | `important-gates` pass line |
| `controls` | 410 | 410 | 411 control dirs minus `_good` |
| `rights` | 20 | 20 | `ls data/rights \| wc -l`, `rights.ids` lines |
| `rights-lib.cmake` comment | 18 refused/owner-local tokens | 18 | distinct `tokens` over `refused`/`owner-local-only` rows |
| `rights-pinned.ids` | four pairs | 4 | `awk` count |
| form commit | `cfc4131…`, exactly one A-commit | one, and it landed the forms page plus the third pin line | `git log --diff-filter=A` |

Two records disagree with their own files: `docs/stic/source-ledger.md:102,106` (M-03) and the three
control postures in M-01/M-02. Everything else recomputes.

## Posture checks

- No `cleared` row among the nine candidate rights rows; all nine are `owner-local-only` with
  `taken: nothing` and `tokens: []`. The only `cleared` row in `data/rights/` is the pre-existing
  `libretro-abi`.
- `docs/RIGHTS.md`'s "four path prefixes and seven pinned operator pages" matches
  `tools/check/rights-lib.cmake:376-379` exactly (`core/src/`, `runner/`, `tools/`, `host/`; the seven
  pages in the same order).
- No page text, scan, render or quotation found in the phase's records; the acquisition notes record
  identity only. The `SRC-` whole-token class cannot be bypassed by a new spelling in the new files:
  `src_id` is schema-constrained to `^SRC-[a-z0-9-]+$`, so an uppercase or dotted spelling is refused
  before the scan is reached.
- The toy tree satisfies every limb the real tree runs: `_good` passes with
  `sources-selftest=8/8`, and the constructed selftest trees pass the three inner invocations.

---

_Reviewed: 2026-11-28_
_Reviewer: gsd-code-reviewer (adversarial pass, deep)_
_Depth: deep_

## REVIEW COMPLETE

Findings: **2 high, 7 medium, 7 low (16 total)**.

---

## Fixes applied

Fixed in three commits over the reviewed range, by `gsd-code-fixer` (iteration 1). Full detail, per-fix
evidence and the recomputation table are in
`21-REVIEW-FIX.md`. Both HIGH and all seven MEDIUM findings are closed; six LOW findings are deferred
with a stated reason (one is accepted-and-stated).

**Commits**

- `a259e99` `fix(21): close the frozen-column, duplicate-verdict and any-one-cite holes` — H-01, H-02,
  M-05, M-06, L-02, and the accepted-and-stated half of L-01
- `77b8ac6` `fix(21): make each ledger control refuse for exactly the reasons it names` — M-01, M-02,
  L-07's header text
- `2794ad9` `fix(21): reconcile the read disposition and state what the forms gate enforces` — M-03,
  M-04's page half, M-07, and the three re-taken pins

| Finding | What changed | Evidence |
|---|---|---|
| **H-01** | every line of `data/expected/source-candidates.ids` is compared to the record row of the same id on all three columns, under `source-ledger-src-mismatch` and `source-ledger-admissibility-mismatch`; a new `ledger-columns=9/9` stat makes a vacuous comparison visible | two in-step cases (`ledger-src-mismatch`, `ledger-admissibility-mismatch`), each failing with exactly its own token; with both `gate_fail` calls replaced by `if(FALSE)` both cases fail with `the mutated tree still passed` |
| **H-02** | a repeated question key in the extracted verdict block is refused as `verdict-duplicate: <key>` and not appended, so neither the corpus pin nor the form join can be silently overridden | in-step case `ledger-verdict-duplicate` (second line placed after the committed one, so the corpus stays quiet); with the guard removed the case fails with `expected '-- FAIL verdict-duplicate: …' and it did not appear` |
| **M-01** | `source-ledger-rights`'s overlay re-takes all three pin lines instead of two | the control printed `ledger-freeze=2/3` and `source-ledger-freeze-stale: docs/stic/source-forms.md (no pin line)`; it now prints exactly its four EXPECT tokens |
| **M-02** | each of the three overlays carries a forms page whose `ledger-sha256` names its own mutated record, plus its own three-line pin; the independence overlay gains three rights rows and an inventory; the two refusals it cannot avoid are EXPECT lines; the "only reasons" claims are replaced by measured sets | drift prints exactly 3 lines, rights exactly 4 tokens, independence exactly its 5 EXPECT lines (one printing twice, L-01) |
| **M-03** | the ledger page names the three pinned paths and reads `2/3` | `FREEZE_REQUIRED` has length 3; the pin file's own header already said `2/3` |
| **M-04** | the forms page states the ONE grammar the step enforces and says the `SRC-`-id count and single-page rules are not implemented; the word/quotation guard moved **before** the shape rule, which is the only order in which it can fire at all | in-step case `ledger-form-words` (a 41-word block line) fails with `-- FAIL source-form-words: scratch-candidate` and nothing else |
| **M-05** | every cited `SRC-` id in a second-read note must be admissible, not merely one; the detail names the first offending id | in-step case `ledger-second-read-mixed-cite`; with the any-one-cite loop restored the case fails with `the mutated tree still passed` |
| **M-06** | all fourteen tokens now have an in-step case and a `mutant` row under `ORACLE-01`; a missing pin file, a missing mapping page and an empty forms block each refuse once instead of once per consequence | instrumented re-run: each of the fourteen cases prints exactly one `-- FAIL` line, its own token; `sources-selftests.ids` 8 → 26 cases, `gates=133→143`, `lines=389→409` |
| **M-07** | both `admissible` catalog rows carry `read-allowed-local-cache`; their notes name the earlier milestone and its date; the mapping table scopes `not-held` to this milestone | `admissible=2` unchanged; no `cleared` row; no page text, image, scan, OCR dump or quotation added; record, frozen list and forms page re-pinned |
| **L-02** | the `Stats:` header lists `ledger-columns` and the three `stic-read-*` numbers in pass-line order | the pass line and the header now agree token for token |
| **L-07** | "two independence refusals" → three; the rights paragraph names all four join reasons | the registry rows and the EXPECT files already named them |
| L-01 | **accepted and stated**: the review's one-line fix does not remove the duplicate, because the schema DSL's `when` has no negation (`tools/check/records.cmake:128-146`); the hook comment no longer claims it is "not a duplicate" | measured: the suggested rewrite still prints the token twice |
| L-03 | **deferred**: the fix adds a token whose stand-in would require breaking an inner script inside the step's own harness — the one thing the in-step selftest is built not to do | recorded as an open item |
| L-04 | **deferred**: a shared reader across five sites is a refactor, not a one-liner, and it would move the readers the fourteen new cases exercise | recorded as an open item |
| L-05 | **deferred**: the guard needs its own token, and a token needs a stand-in | recorded as an open item; unreachable by accident, the ids file is pinned |
| L-06 | **deferred**: distinguishing the two words needs a fourth `read_disposition` value, which moves the schema, `VOCAB_RD`, the ledger page and every control tree's vocabulary | recorded as the finding most worth taking next |

**Gate on the tree these fixes are committed over, both shells, byte-identical summary lines:**

```
gate: PASS steps=38/38 controls=410/410 … faults=238/238 rights-pinned=4/4 goldens=29 gates=143 lines=409 rights-cleared=1 prefix-files=11 ledger-freeze=3/3 ledger-columns=9/9 classes-covered=5/6 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26 claims=29 provisional=28 handoffs=9
```

`sh tools/gate.sh` rc 0 in 132 s, `dash tools/gate.sh` rc 0 in 129 s. `tools/gate-linux.sh` was not run
(no C, no build file, no preset changed) and is recorded as a visible not-run line.

_Fixed: 2026-11-28_
