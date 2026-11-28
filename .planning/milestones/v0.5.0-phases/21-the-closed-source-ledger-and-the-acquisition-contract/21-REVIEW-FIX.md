---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
fixed_at: 2026-11-28T02:03:51Z
review_path: .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/REVIEW.md
iteration: 1
findings_in_scope: 9
fixed: 9
skipped: 0
deferred_out_of_scope: 6
status: all_fixed
---

# Phase 21: Code Review Fix Report

**Fixed at:** 2026-11-28
**Source review:** `.planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/REVIEW.md`
**Iteration:** 1
**Commit range reviewed:** `b3391d1..HEAD` (15 phase commits)

**Summary:**
- Findings in scope: 9 — both HIGH (H-01, H-02) and all seven MEDIUM (M-01 … M-07)
- Fixed: 9
- Deferred with a stated reason: 6 of the seven LOW (L-01, L-03, L-04, L-05, L-06, L-07), plus L-01
  which was accepted-and-stated rather than rewritten (see below). L-02 was a one-liner and is fixed.
- The phase's invariants are untouched: `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
  `handoffs=9`, `claims=29`, `provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`.
- Three tokens the code review asked to be closed now carry their own stand-ins, and fourteen tokens
  that had none now each have one. `sources-selftests.ids` went from 8 cases to 26, and twenty
  `mutant` rows register them under `ORACLE-01`.
- `gates=133 → 143` and `lines=389 → 409` (the ten new gate names and twenty new rows, measured from
  `data/expected/important-gates.ids`). `controls=410` is unchanged: no control directory was added.
- `sources-selftest=8/8 → 26/26`. `ledger-columns=9/9` is a new stat.

Verification ran in the **main checkout** (no worktree: `workflow.use_worktrees` is `false` in
`.planning/config.json`, the documented opt-out, and `.planning/ops/EXEC-RULES.md` specifies a
sequential run on the main working tree). Every number below is therefore reproducible from the tree as
committed.

**Gate, both shells, on the tree this file is committed over (recorded verbatim):**

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2960 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2960 history-commits=1 gates=143 lines=409 input-rows=31 input-policies=11 input-profile-fields=31 files=2960 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`sh tools/gate.sh` rc 0 and `dash tools/gate.sh` rc 0, sequentially, re-run on the tree that contains
this file; the two summary lines are byte-identical (`diff` of the two `gate: ` lines prints nothing)
and neither log holds a `-- FAIL` line. Wall time is the only thing that moves between runs (observed
`gate-time total` 122–137 s across this pass); every token of the summary line was identical in all of
them. `tools/gate-linux.sh` (the Ubuntu container) was **not run**: this pass changed no C, no
build file and no preset, and the local `sh`/`dash` pair is the same pair the phase's own executors
recorded; it is recorded here as a visible not-run line, never as a pass.

**Counts recomputed from the file that produces each, not quoted:**

| Quantity | Value | Command |
|---|---|---|
| `sources-selftests.ids` data lines | 26 | `awk '!/^#/ && NF' … \| wc -l` |
| `important-gates.ids` data lines | 409 | `awk '!/^#/ && NF' … \| wc -l` |
| distinct gate names | 143 | `awk '!/^#/ && NF {print $1}' … \| sort -u \| wc -l` |
| `ORACLE-01` rows | 31 | `awk '!/^#/ && NF && $4=="ORACLE-01"' … \| wc -l` |
| control directories | 411 (410 + `_good`) | `ls -d tools/check/controls/*/ \| wc -l` |
| freeze pin lines | 3 | `awk '!/^#/ && NF' data/expected/source-ledger-freeze.ids \| wc -l` |
| candidate rows | 9 | `awk '!/^#/ && NF' data/expected/source-candidates.ids \| wc -l` |
| corpus pin lines | 6 | `awk '!/^#/ && NF' data/expected/verdict-corpus.ids \| wc -l` |
| form lines | 10 | `grep -c 'basis='` inside `## Forms` |
| rights rows | 20 | `ls data/rights \| wc -l` |
| second-read rows | 4 | `awk '!/^#/ && NF' data/expected/stic-second-read-rows.ids \| wc -l` |

## Fixed Issues

### H-01: the frozen list's `src_id` and `admissibility` columns were compared to nothing

**Files modified:** `tools/check/sources-ledger.cmake`, `tools/check/steps/sources.sh`,
`data/expected/sources-selftests.ids`, `data/expected/important-gates.ids`,
`data/expected/source-candidates.ids` (header), `tools/check/schema/source-candidates.txt` (header)
**Commit:** `a259e99`
**Applied fix:** `data/expected/source-candidates.ids` is a three-column copy of the record and two
other limbs read its second and third columns as authority — the rights join's expected `source` and
the second-read admissibility gate. Every line's `src_id` and `admissibility` are now compared to the
row of the same id, refused as `source-ledger-src-mismatch` and
`source-ledger-admissibility-mismatch`. The comparison is a symmetric equality over one id, so editing
either file fires it once and neither file is trusted over the other; the id sets keep their own
two-direction equality (`source-ledger-id-missing` / `-id-extra`), which is unchanged and is what covers
a line or a row with no partner. A new `ledger-columns=<compared>/<ledger rows>` stat (printed
`9/9`) makes a vacuous comparison visible rather than a denominator that silently vanished.
**Stand-ins:** two in-step cases, `ledger-src-mismatch` (the record's cell moved, the direction the
review did not demonstrate) and `ledger-admissibility-mismatch` (the record's cell moved the other
way). Each fails with exactly its own token and nothing else. **Liveness proven:** with the two
`gate_fail` calls replaced by `if(FALSE)`, both cases fail with `the mutated tree still passed
(ledger rc=0 records rc=0)`; restored, both pass.

### H-02: a duplicate verdict line silently overrode what the forms join saw

**Files modified:** `tools/check/sources-ledger.cmake`, `tools/check/steps/sources.sh`,
`data/expected/sources-selftests.ids`, `data/expected/important-gates.ids`
**Commit:** `a259e99`
**Applied fix:** both readers of the extracted verdict block resolve a key to ONE value — the corpus
pin compares membership of `no_keys`, and the form-to-verdict join takes the first match — so a second
line for a key overrode the first while the pin still named it. A repeated key is now refused as
`verdict-duplicate: <key>` in the extraction loop, the way `source-form-duplicate` already guards the
forms map, and the duplicate is refused instead of appended so no downstream count is decided by which
line won.
**Stand-in:** in-step case `ledger-verdict-duplicate` inserts a second `rows-per-frame-printed` line
*after* the committed one, so the corpus pin still sees the first value and the case fails for the
duplicate alone. **Liveness proven:** with the guard replaced by `if(FALSE)` the case fails with
`expected '-- FAIL verdict-duplicate: rows-per-frame-printed' and it did not appear`.

### M-01: `source-ledger-rights` silently dropped the third freeze pin line

**Files modified:** `tools/check/controls/source-ledger-rights/overlay/data/expected/source-ledger-freeze.ids`,
`data/expected/controls/source-ledger.ids`
**Commit:** `77b8ac6`
**Applied fix:** all three pin lines are re-taken over the overlay's own bytes, including
`docs/stic/source-forms.md`, and the inventory comment now states the measured reason set. Measured
before: `-- FAIL source-ledger-freeze-stale: docs/stic/source-forms.md (no pin line)` and
`ledger-freeze=2/3`. Measured after: the control prints exactly its four EXPECT tokens and nothing else.

### M-02: three controls' "only reasons" posture was contradicted by their own runs

**Files modified:** the three overlays (`source-ledger-drift`, `source-ledger-independence`,
`source-ledger-rights`), `source-ledger-independence/{EXPECT,FORBID}`,
`data/expected/controls/source-ledger.ids`, `tools/check/kinds/source-candidates.cmake` (comment only),
`data/expected/important-gates.ids` (header text)
**Commit:** `77b8ac6`
**Applied fix:** the `source-form-not-ancestor` line in all three was structural, not accidental: each
overlay edits `data/sources/candidates.json`, whose digest is the `ledger-sha256` value inside
`docs/stic/source-forms.md`, so re-taking the freeze pin alone could not quiet it. Each overlay now
carries a forms page whose `ledger-sha256` names its own mutated record, plus its own three-line pin.
The independence overlay also gains three rights rows and an inventory, because without them the rights
join refused its three planted candidates six more times. Its two remaining unavoidable refusals are
now EXPECT lines rather than unnamed extras: `source-candidates-format: toy-project-candidate/src_id`
(a project path is not an `SRC-` id, so the schema's shape rule fires — printed twice, L-01) and
`source-unknown-ref: SRC-toy-absent` (the id is cited in a tracked json file, and adding it to
`sources.ids` would make the `source` kind refuse it in the other direction). FORBID names
`source-ledger-rights-`, `source-form-not-ancestor`, `source-ledger-src-mismatch` and
`source-ledger-admissibility-mismatch` so a regression in any of them is caught by name.
**Measured after:** drift prints exactly its 3 EXPECT lines; rights exactly its 4 tokens
(`-not-clearable` twice, for two distinct candidates); independence exactly its 5 EXPECT lines. The
"only reasons" claims are replaced by the measured sets in the inventory comments.

### M-03: `docs/stic/source-ledger.md` quoted the pre-21-03 freeze arithmetic

**Files modified:** `docs/stic/source-ledger.md`
**Commit:** `2794ad9`
**Applied fix:** "Both files are pinned" became the three named pinned paths (the record, the frozen
list, the forms page, the third added by plan 21-03) and "a deleted pin line reads `1/2` and not
`1/1`" became `2/3` and not `2/2`, matching `FREEZE_REQUIRED`'s length of 3 in
`tools/check/sources-ledger.cmake` and the pin file's own header.

### M-04: `docs/stic/source-forms.md` stated an appended-line grammar nothing implemented

**Files modified:** `docs/stic/source-forms.md`, `tools/check/sources-ledger.cmake`,
`tools/check/steps/sources.sh`, `data/expected/sources-selftests.ids`,
`data/expected/important-gates.ids`
**Commit:** `a259e99` (checker) and `2794ad9` (page)
**Applied fix:** the page now states what the step actually enforces, in ONE grammar for every line of
the block — the shape, at most 40 words, and no quotation mark of either kind — and states explicitly
that the `SRC-`-id count and the single-page-number rules are NOT implemented and are no longer
claimed. The word/quotation guard was also **dead code** before this pass and is now live: it ran after
the shape rule, and a line that satisfies the shape carries exactly seven whitespace-separated tokens,
so neither the 40-word bound nor the quotation ban could ever fire. The guard now runs *before* the
shape rule, which is the only order in which it can fire, and the page says so.
**Stand-in:** in-step case `ledger-form-words` (a 41-word block line) fails with
`-- FAIL source-form-words: scratch-candidate` and nothing else.

### M-05: a second-read row passed if any one of its cited documents was admissible

**Files modified:** `tools/check/kinds/second-reader-stic.cmake`, `tools/check/steps/sources.sh`,
`data/expected/sources-selftests.ids`, `data/expected/important-gates.ids`
**Commit:** `a259e99`
**Applied fix:** every cited `SRC-` id must now be in the admissible set; the loop starts at
`ok TRUE` and clears it on any miss, and the detail carries the first offending id, so a mixed note
names what it was refused for. A note citing no id is still refused with `-`.
**Stand-in:** in-step case `ledger-second-read-mixed-cite` cites the admissible scratch candidate *and*
`SRC-gi-1980-catalog`, and fails with
`-- FAIL second-reader-stic-non-admissible: selftest-family/SRC-gi-1980-catalog`. **Liveness proven:**
with the any-one-cite loop restored, the case fails with `the mutated tree still passed`.

### M-06: fourteen failure tokens had no committed stand-in while the records said otherwise

**Files modified:** `tools/check/steps/sources.sh`, `data/expected/sources-selftests.ids`,
`tools/check/sources-ledger.cmake`, `data/expected/important-gates.ids`
**Commit:** `a259e99`
**Applied fix:** all fourteen now have an in-step case on the inventory 21-01 paid for — no new control
directory, no new step, no new fault, no new golden, and no hosted cpu-s of their own — and twenty
`mutant` rows register the mechanisms under `ORACLE-01`:

`source-ledger-freeze-missing` → `ledger-freeze-missing`; `source-ledger-vocab-missing` →
`ledger-vocab-page-missing`; `source-ledger-vocab-pair` → `ledger-vocab-pair`;
`source-form-block-empty` → `ledger-form-block-empty`; `source-form-format` → `ledger-form-format`;
`source-form-candidate` → `ledger-form-off-list`; `source-form-question` → `ledger-form-question`;
`source-form-words` → `ledger-form-words`; `source-form-duplicate` → `ledger-form-duplicate`;
`verdict-corpus-missing` → `ledger-corpus-missing`; `verdict-corpus-extra` → `ledger-corpus-extra`;
`source-candidates-unhashed` → `ledger-candidate-unhashed`; `source-ledger-tier-vocab` →
`ledger-tier-vocab`; `second-reader-stic-format` → `ledger-second-read-bad-pdf`.

Three checks were also made to refuse a defect ONCE instead of once per consequence, which is what let
each case fail for its own stated reason alone: a missing pin file is `source-ledger-freeze-missing`
without three extra `no pin line` findings; a missing mapping page is `source-ledger-vocab-missing`
without seven extra `source-ledger-vocab` findings; and a forms block that extracted nothing is
`source-form-block-empty` without a second `source-form-not-ancestor` for the digest line that lived
inside the block. **Verified by instrumentation:** the step was re-run on a copy with each case's
`-- FAIL` lines echoed, and every one of the fourteen prints exactly one line — its own token. The
cases are not free in wall time, and the price is stated rather than hidden: `sources` went from 1.91 s
for 8 cases to 4.6 s for 26 on this host (`/usr/bin/time -p`, 4.66 / 4.58 s), and the gate's own
`step-time sources` reads 7 s (`sh`) / 5 s (`dash`) against 2 s before. That is time inside a step the
gate already runs, not a new priced quantity.

### M-07: the ledger said the 1980 catalog was `held-unread` while the record registered reads of it

**Files modified:** `data/sources/candidates.json`, `docs/stic/source-ledger.md`,
`data/expected/source-ledger-freeze.ids`, `docs/stic/source-forms.md` (digest line)
**Commit:** `2794ad9`
**Applied fix:** both `admissible` catalog rows now carry `read_disposition:
read-allowed-local-cache` instead of `not-held`, and their notes name the earlier milestone and its
date — the phase-6 second-read records and the four `data/stic/second-reader.json` rows for
`gi-1980-catalog`, and the phase-6 150 dpi renders of `gi-1982-catalog` pdf 462/463/464/470 recorded in
the verdict block. The mapping table now states that `not-held` is scoped to what THIS milestone read,
and that `held-unread` therefore denotes a pair no committed row carries while `not-held`
(`unreachable` + `not-held`) still denotes the seven rows whose bytes were never obtained.
**Nothing claims a read this phase did not make:** `admissibility` is untouched, so the printed
`admissible=2` is unchanged; every note says the read was an earlier milestone's and that this phase
opened no page; and no page text, image, scan, OCR dump or quotation was added anywhere. The record,
the frozen list and the forms page are re-pinned in the same commit.

### L-02: `sources.sh`'s `Stats:` header omitted the numbers its pass line printed

**Files modified:** `tools/check/steps/sources.sh`
**Commit:** `a259e99`
**Applied fix:** the header now lists `ledger-columns=<n>/<n>` and
`stic-read-rows=<n> stic-read-agree=<n> stic-read-resolved=<n>` in the same order the pass line
prints them, with a line saying that is the contract.

### L-07: the important-gates header under-counted two controls

**Files modified:** `data/expected/important-gates.ids`
**Commit:** `77b8ac6` (header) and `a259e99` (rows)
**Applied fix:** "the two independence refusals" is now three (a project path, a tier outside the
ceiling, and an id that resolves nowhere), and the `source-ledger-rights` paragraph now names all four
join reasons instead of two. The pricing argument that shares one directory between several gate names
is unchanged.

## Deferred / accepted findings

### L-01: an admissible project-path `src_id` prints `source-candidates-format` twice — ACCEPTED, stated

**Files modified:** `tools/check/kinds/source-candidates.cmake` (comment only)
**Commit:** `a259e99`
**Why not rewritten:** the review's own one-line suggestion does not remove the duplicate. The schema
DSL's `when` takes only `key=value` (`tools/check/records.cmake:128-146`) and has no negation, so
"only reached when not admissible" cannot be expressed: with `match src_id ^(-|SRC-[a-z0-9-]+)$`
unconditional plus `when admissibility=admissible match src_id ^SRC-[a-z0-9-]+$`, a project path fails
both rules and the token prints twice — measured, unchanged. The only mutually exclusive spelling is
one `when` per non-admissible value (five rules where there are two). The duplicate is therefore
accepted and **stated in the hook comment**, which previously claimed it was "not a duplicate", and the
control's EXPECT names the token so the behaviour is pinned. Fixing it properly would mean giving the
schema DSL a negated `when`, which is a wider surface than a duplicated LINE justifies.

### L-03: the step can exit 1 with no `-- FAIL` line and no pass line

**Deferred:** the fix names a new token (`sources-inner-pass-line`), and a stand-in for "an inner limb
printed no pass line" requires breaking an inner script inside the step's own harness — the one thing
the in-step selftest is built not to do (it runs only the two inner invocations, never the step). A
token with no stand-in is exactly what M-06 was about, so adding it would trade one finding for
another. Recorded as an open item for the next phase that touches the step's merge.

### L-04: four copies of the "first field of a non-comment line" reader

**Deferred:** a shared `ids_first_fields`/`ids_columns` helper in `tools/check/lib.cmake` called from
five sites is a refactor, not a one-liner, and it would move the readers that M-06's fourteen new cases
exercise in the same pass that added them. The drift the review names (`ledger_first_fields` and the
freeze loop skip an empty first field, `sc_first_fields` does not) is real and is recorded here as an
open item.

### L-05: a rights row path is built from an unvalidated first field of the frozen list

**Deferred:** the guard needs its own token (`source-ledger-id-shape`) — reusing
`source-ledger-id-extra` would state the wrong reason — and a token needs a stand-in, which needs a
sixth overlay or another in-step case. It is unreachable by accident (the ids file is pinned) and the
finding itself records that. Recorded as an open item.

### L-06: `read-partial` and `read-decides` store the same pair

**Deferred:** distinguishing them needs a fourth `read_disposition` value, which moves
`schema/source-candidates.txt`, `VOCAB_RD`, the ledger page's stored-vocabulary sentence and every
control tree's vocabulary — and it would have to decide which of the two words the two catalog rows now
carry. M-07 changed those rows' disposition, so this is the finding most worth taking next, and it is
recorded as such.

## Open items carried forward

- `source-candidates-format` prints twice for one value (L-01, accepted and stated; needs a negated
  `when` in the schema DSL to remove).
- `sources-inner-pass-line` does not exist, so a reformatted inner pass line still exits 1 unnamed
  (L-03).
- Five copies of the three-column reader (L-04).
- The rights-row path is built from an unvalidated slug (L-05).
- `read-partial` and `read-decides` are indistinguishable in the stored pair (L-06).
- `tools/gate-linux.sh` not run for this pass (no C, no build file, no preset changed).

---

_Fixed: 2026-11-28_
_Fixer: gsd-code-fixer (phase 21 review, iteration 1)_
_Iteration: 1_
