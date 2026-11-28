---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
verified: 2026-11-28T07:09:03Z
verified_head: 53ac79411dffc86ff97b0bb878120a74ff4264c0
status: passed
score: 18/18 must-haves verified
covered_files:
  - .planning/PROJECT.md
  - .planning/REQUIREMENTS.md
  - .planning/ROADMAP.md
  - .planning/STATE.md
  - .planning/ci-runs.tsv
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-01-PLAN.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-01-SUMMARY.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-02-PLAN.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-02-SUMMARY.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-03-PLAN.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-03-SUMMARY.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-VALIDATION.md
  - .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/SECURITY.md
  - data/expected/controls/rights.ids
  - data/expected/controls/source-ledger.ids
  - data/expected/important-gates.ids
  - data/expected/rights.ids
  - data/expected/source-candidates.ids
  - data/expected/source-classes.ids
  - data/expected/source-deciding-tiers.ids
  - data/expected/source-ledger-freeze.ids
  - data/expected/sources-selftests.ids
  - data/expected/stic-second-read-rows.ids
  - data/expected/verdict-corpus.ids
  - data/rights/ay-3-8910-datasheet.json
  - data/rights/gi-1980-catalog.json
  - data/rights/gi-1982-catalog.json
  - data/rights/gi-an-0505d-speech-chipset.json
  - data/rights/gi-ay8910-manual.json
  - data/rights/ifixit-2609-service-manual.json
  - data/rights/libretro-abi.json
  - data/rights/mattel-2609-subassembly-service-1978.json
  - data/rights/mattel-patent-graphics-de3248224.json
  - data/rights/tilton-intv-pinouts.json
  - data/sources/candidates.json
  - data/stic/second-reader.json
  - docs/RIGHTS.md
  - docs/stic/reference-notes.md
  - docs/stic/source-forms.md
  - docs/stic/source-ledger.md
  - tools/check/controls/_good/tree/data/expected/source-ledger-freeze.ids
  - tools/check/controls/_good/tree/data/rights/toy-reference-doc.json
  - tools/check/controls/rights-cleared-basis/CHECK
  - tools/check/controls/rights-cleared-basis/EXPECT
  - tools/check/controls/rights-cleared-basis/FORBID
  - tools/check/controls/rights-cleared-basis/overlay/data/rights/toy-owner-image.json
  - tools/check/controls/rights-cleared-basis/overlay/data/rights/toy-reference-doc.json
  - tools/check/controls/rights-naming-ledger-pages/CHECK
  - tools/check/controls/rights-naming-ledger-pages/EXPECT
  - tools/check/controls/rights-naming-ledger-pages/FORBID
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/stic/source-forms.md
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/stic/source-ledger.md
  - tools/check/controls/source-ledger-drift/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-ledger-independence/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-ledger-rights/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/controls/source-verdict-contradicts/overlay/data/expected/source-ledger-freeze.ids
  - tools/check/kinds/second-reader-stic.cmake
  - tools/check/kinds/source-candidates.cmake
  - tools/check/rights-lib.cmake
  - tools/check/schema/second-reader-stic.txt
  - tools/check/schema/source-candidates.txt
  - tools/check/sources-ledger.cmake
  - tools/check/sources-stats.cmake
  - tools/check/steps/sources.sh
covered_digest: "v4:sha256:36ae4a6b3d8296660422f6a8439831330837775b306ab780f5a7944c3ecad832"
behavior_unverified: 0
human_verification: []
overrides_applied: 2
overrides:
  - must_have: "The class vocabulary names at least six document classes before the search, and every class has at least one candidate row"
    reason: >-
      The second clause is not met as written: `classes-covered=5/6`, `trade-press-teardown` has 0 rows.
      It is accepted as a recorded K1 deviation under D-66 (`.planning/PROJECT.md:389`), which the
      frozen records support: MILESTONE-CONTEXT.md §2's K1 consequence is "the milestone must not
      report it as a negative result" — a constraint on the claim, not a bar on the phase — and
      ORACLE-01's own clauses quantify over candidates, not classes. The deviation is recorded in five
      places (D-66, the Phase 21 exit paragraph, ROADMAP.md's "K1 and the flip", the ledger page's K1
      amendment, 21-03-SUMMARY.md) with its reversal evidence, and the uncovered class is printed
      every run as `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`.
    accepted_by: "owner (delegated decision, .planning/AUTONOMY.md)"
    accepted_at: "2026-11-27"
  - must_have: "One `data/rights/` row per document class committed before the first read"
    reason: >-
      Same K1 fact, not a second defect: the per-candidate join is 9/9 (`rights-joined=9`) and every
      row is an ancestor of the form commit; per class it is 5/6 because a class with no document has
      no read to precede. Accepted on the same D-66 record.
    accepted_by: "owner (delegated decision, .planning/AUTONOMY.md)"
    accepted_at: "2026-11-27"
re_verification:
  previous_status: gaps_found
  previous_score: 15/18
  gaps_closed:
    - "The phase's acceptance is recorded consistently across the project's own records — `.planning/PROJECT.md:54-57` now states `ORACLE-01` accepted `Complete` under D-66, K1 recorded, and the bounded-negative obligation on Phase 22 named"
    - "Every count the phase record states is recomputed from the file it counts — D-66, the ledger's K1 amendment and 21-01-SUMMARY.md now carry 28 recorded queries / 18 aimed at `trade-press-teardown`, matching the attempt table recomputed below"
  gaps_remaining: []
  regressions: []
advisory:
  - finding: "`docs/stic/source-ledger.md:67` says the `not-held` word 'denotes the seven rows whose bytes were never obtained'; it denotes six (`unreachable` 6). Seven is the number of documents whose bytes were never obtained (6 `unreachable` + 1 `inadmissible-tier`), a different set from the word's."
    category: other
    reason: "Prose count that disagrees with data/sources/candidates.json. Cosmetic; no mechanism reads it, and it predates the fix."
    evidence_status: "recomputed in this session"
  - finding: "D-66's obligation on Phase 22 (Exit B wording bounded to the five populated classes, naming `trade-press-teardown`) is recorded in D-66, in ROADMAP.md's Phase 21 'K1 and the flip' paragraph and in docs/stic/source-ledger.md, but is NOT restated in Phase 22's own Success Criteria list (ROADMAP.md:342-365)."
    category: other
    reason: "The phase that must honour the bound does not carry it in its own contract; it is locatable one paragraph above, so nothing is lost today."
    evidence_status: "inspected"
  - finding: "SC1 says the `sources` step prints the counts 'from that file' (data/expected/source-candidates.ids); the kind counts from data/sources/candidates.json. The two are set-equal and all three columns are compared in both directions (ledger-ids=9/9, ledger-columns=9/9), so the printed number cannot drift."
    category: other
    reason: "ORACLE-01's own wording says 'from the ledger file', which is the record; SC1's is the tighter-sounding phrasing. No behaviour difference is reachable."
    evidence_status: "inspected"
---

# Phase 21: The Closed Source Ledger and the Acquisition Contract — Verification Report

**Phase Goal:** The milestone's search for a document the engine did not produce is a closed,
rights-first object committed before any page is opened: one candidate list frozen at the form
commit, one disposition per candidate, one rights row per document class committed before the first
read, one pre-registered extraction form per question, the existing second-read protocol registered
as a mechanism, and the six committed `no` page-reading verdicts as the must-fail corpus.
**Verified:** 2026-11-28T04:12:07Z
**Status:** `passed` — the phase goal is achieved, every mechanism is live, and the two record-text
defects the previous verification found are fixed at `bae50e6`. The one unmet item, SC2's literal
"every class has at least one candidate row", is an accepted, recorded K1 deviation under D-66, not
an open gap.
**Re-verification:** **Yes — after gap closure.** Previous report: `gaps_found`, 15/18, two
record-text defects. Both are confirmed closed below; no verdict the fix does not touch has moved.

**Which reading I applied, and why.** I applied **D-66's reading** — K1 binds the milestone's
*claim*, not the phase — because that is what the frozen upstream record says: `MILESTONE-CONTEXT.md`
§2's K1 clause reads "the milestone must not report it as a negative result", which constrains the
report and nowhere bars the flip, and `ORACLE-01`'s own clauses quantify over candidates, not
classes. The stricter reading ("every class has a candidate") is the one `21-03-PLAN.md` imposed on
its own flip; the frozen record does not. I have **not** altered the SC2 finding: `ROADMAP.md:278-280`
does literally say "every class has at least one candidate row", and that clause is **not met**
(`classes-covered=5/6`). It is recorded as `PASSED (override)` on the D-66 record, which is the
mechanism the verification contract provides for an accepted deviation — so it counts toward the
score while the finding itself stands unchanged.

**Method.** Every count below was recomputed in this session from the file that produces it. The gate
was run fresh in both shells on the fixed tree:

```
sh  tools/gate.sh   → rc 0, zero `-- FAIL` lines, summary line S
dash tools/gate.sh  → rc 0, zero `-- FAIL` lines, summary line byte-identical to S
```

`grep -c '^-- FAIL ' ` over both logs returns **0**. The two lines in the log that contain the
substring `-- FAIL` are `-- runner-selftest proof …` lines, which quote a control's *observed* output
inside a negative-control proof and are deliberately printed with a non-collected prefix
(`tools/check/steps/runner-selftest.sh:179-183`: "The '-- runner-selftest proof ' prefix … keeps it
out of that set"), so they are never collected into `fail.lines`. The fresh summary line is

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2962 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2962 history-commits=1 gates=143 lines=409 input-rows=31 input-policies=11 input-profile-fields=31 files=2962 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

and the `sources` step's own pass line, with its one informational shortfall line immediately above
it, is unchanged from the previous verification:

```
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9
   ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7
   corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1
   sources-selftest=26/26
```

## Gap closure (Step 0 → re-verification)

Both previous gaps are **closed**, each confirmed by reading the file at HEAD and recomputing the
figure from the file that produces it.

### Gap 1 — record consistency — CLOSED

`git show bae50e6 -- .planning/PROJECT.md` replaces the Branch-B sentence at lines 54-57:

```
-`trade-press-teardown` uncovered; that is kill condition K1, so `ORACLE-01` stays `Pending`, no
-`data/expected/important-gates.ids` row was added and no candidate row was invented to reach six.
+`trade-press-teardown` uncovered; that is kill condition K1, recorded rather than filled, and no
+candidate row was invented to reach six. **`ORACLE-01` is accepted `Complete` under D-66**: the
+requirement quantifies over candidates, not classes, and K1 binds the claim — Phase 22's negative must
+be bounded to the five populated classes and must name `trade-press-teardown`.
```

Read at HEAD (`.planning/PROJECT.md:54-59`), the paragraph now states the accepted flip, records K1
as recorded-not-filled, and names the bounded-negative obligation on Phase 22 — the three things the
previous report's `missing:` list asked for. It agrees with the two records it contradicted:
`.planning/REQUIREMENTS.md:162` reads `| ORACLE-01 | Phase 21 | Complete |` and
`grep -v '^#' data/expected/important-gates.ids | grep -c ORACLE-01` = **31** rows. **No
contradiction remains in the tree.**

### Gap 2 — the attempt count — CLOSED

Recomputed from `21-01-SUMMARY.md`'s own attempt table, not from any prose:

```
grep -cE '^\| Q[0-9]+ \|' 21-01-SUMMARY.md                          → 28
grep -E '^\| Q[0-9]+ \|' … | grep -c '`trade-press-teardown`'       → 18
ids: Q4 Q6 Q7 Q8 Q9 Q10 Q12 Q15 Q16 Q17 Q18 Q19 Q22 Q23 Q24 Q26 Q27 Q28
```

All three records now carry exactly that pair:

| Record | Line | States |
|---|---|---|
| `.planning/PROJECT.md` (D-66) | 389 | "28 recorded queries across two programmatic identity endpoints, 18 of them aimed at this one class" |
| `docs/stic/source-ledger.md` (K1 amendment) | 160 | same wording |
| `21-01-SUMMARY.md` (K1 paragraph) | 147 | "Eighteen attempts (Q4, Q6–Q10, Q12, Q15–Q19, Q22–Q24, Q26–Q28)" |
| `21-01-SUMMARY.md` (per-class table) | 400 | "18 attempts (…)" |

`21-01-SUMMARY.md:380`'s "Task 2 ran 26 queries … This session added **two** more" reconciles with
28 and was already correct. `grep -rn "22 recorded\|22 attempts\|Twenty attempts"` over the three
files returns **nothing** (the only remaining hits in the repository are inside the superseded
previous version of this report). The two edits are in `bae50e6`, whose `--name-only` lists three
`.md` files and **no** pinned file (`data/sources/candidates.json`,
`data/expected/source-candidates.ids`, `docs/stic/source-forms.md` are untouched), which is why
`ledger-freeze=3/3` still holds without the pin being re-taken.

## No regression from the two edits

- **Gate green in both shells on the fixed tree.** `sh` rc 0, `dash` rc 0, zero `-- FAIL` lines in
  either log, and the two summary lines are **byte-identical** (`diff` of the two `gate: PASS` lines
  is empty).
- **No count moved.** Diffing the fresh summary line token-by-token against the line recorded in
  `21-REVIEW-FIX.md:42` (the last recorded run) yields exactly three differing tokens:
  `tracked=2960→2962`, `files=2960→2962`, `hygiene-files=2960→2962`. That is the two planning files
  that exist now and did not when that line was recorded: `21-REVIEW-FIX.md` itself was committed at
  `97319a6`, *after* the run it records, and this report is untracked. `git ls-files | wc -l` = 2961
  and `git ls-files --others --exclude-standard` = 1 (this report); FILELIST is tracked plus
  untracked-not-ignored (`tools/gate.sh:83-96`), hence 2962. **No tree file was added by the fix**:
  `git log --diff-filter=A --name-only 97319a6..HEAD` is empty. Every substantive token is identical,
  including `steps=38/38 controls=410/410`, `sources-candidates=9 admissible=2`,
  `classes-covered=5/6`, `ledger-freeze=3/3`, `ledger-columns=9/9`, `ledger-vocab=7/7`,
  `sources-selftest=26/26`, `gates=143 lines=409`, `docs=67`, `doc-files=66`, `scanned=726`,
  `claims=29 provisional=28`.
- **`docs/stic/source-ledger.md` still satisfies the text step.** `-- text pass docs=67
  claim-refs=27`, no `text-claim-untagged`, no `text-unknown-claim-ref`. The edited sentence is
  clean of every claim word in D-27's set except one `runs`, which is on line 164 and carries the
  `[nc]` waiver — a pre-existing line the fix did not touch. The ledger page is not in
  `FREEZE_REQUIRED`, so editing its K1 amendment in place does not touch a pin; `ledger-freeze=3/3`
  confirms it.
- **The ledger's own checks unchanged.** `ledger-ids=9/9`, `ledger-columns=9/9`, `ledger-freeze=3/3`,
  `ledger-vocab=7/7`, `rights-joined=9`, `corpus-no=6`, `forms=10`, `stic-read-*` all identical to
  the previous run.

## Goal Achievement

The must-have set is **18 items**: the 5 ROADMAP Success Criteria, the 9 `ORACLE-01` clauses, and 4
contract must-haves (the exit statement, the rights posture, a green gate, and record integrity —
the item that carried both previous gaps). The previous score of 15/18 was this same set with SC2 ✗,
`ORACLE-01` clause 3 ⚠, and record integrity ✗.

### ROADMAP Success Criteria

| # | Criterion | Status | Evidence (recomputed this session) |
|---|-----------|--------|------------------------------------|
| 1 | Frozen list, header with `candidates=<n>`, printed counts, set equality both ways with a stand-in per direction, every `SRC-` id resolving | ✓ VERIFIED (one recorded deviation) | `data/expected/source-candidates.ids` holds 9 data lines, header `candidates=9`; the step prints `sources-candidates=9 admissible=2` and `ledger-ids=9/9`; control `source-ledger-drift` EXPECTs `source-ledger-id-missing: toy-candidate` (a frozen line with no row) **and** `source-ledger-id-extra: toy-extra-candidate` (a row with no line), each its own token, so both directions have a committed stand-in failing for its own reason; the rights join's reverse direction has its own stand-in in `source-ledger-rights` (`source-ledger-rights-orphan: toy-orphan-rights`). Every `SRC-` id resolves: a python check of both the record's `src_id` column and the frozen list's second column against `data/sources.json` returned zero unresolved. **Deviation:** the header names `candidates=<n>` but not the form-commit sha; it records why (`a commit cannot name itself`). The sha is committed in `data/expected/source-ledger-freeze.ids` (`form-commit=cfc4131…`) and `docs/stic/source-ledger.md:145`, and re-derived: `git log --diff-filter=A --format=%H -- docs/stic/source-forms.md` prints exactly `cfc413157cb26e31166ae2d75deb5ec3e3a88d7c`, one commit, matching all three records, an ancestor of `HEAD`. Putting it in the frozen list's header would edit a digest-pinned file after the freeze, which W11.2 forbids. |
| 2 | Class vocabulary names **at least six** classes before the search, and **every class has at least one candidate row** | ✗ NOT MET as written → **PASSED (override) under D-66** | Six classes are named (`data/expected/source-classes.ids`, 6 data lines: `application-note`, `datasheet`, `part-number-cross-reference`, `patent`, `service-manual`, `trade-press-teardown`) — the first clause holds. Recomputed from `data/sources/candidates.json`: `datasheet` 4, `service-manual` 2, `patent` 1, `application-note` 1, `part-number-cross-reference` 1, **`trade-press-teardown` 0** → `classes-covered=5/6`, printed by the step and independently confirmed. **The second clause does not hold.** The finding stands unchanged from the previous report; the deviation is accepted on the D-66 record in `overrides:` above. |
| 3 | Every read candidate has a `data/rights/<slug>.json` row committed **before** the first page, the `taken` cell says what the read will produce, and no-row / `refused` / mismatched-`SRC-` reads are refused by name | ✓ VERIFIED | No page of any candidate was opened by this phase (see **Rights posture**), so the antecedent is met vacuously and the rows are the stronger pre-commitment. All 9 candidate slugs have a row: `git diff --name-only b3391d1..HEAD -- data/rights/` lists exactly the 9. Ancestry: the rights rows land at `acfd41f`, an ancestor of the form commit `cfc4131`, an ancestor of `HEAD` (`git merge-base --is-ancestor` returns 0 for both). Every row's `taken` is `"nothing"` and `tokens` is `[]`. The three refusals are each proven from one committed overlay: `source-ledger-rights-missing: toy-norights-candidate`, `source-ledger-rights-not-clearable: toy-refused-candidate`, `source-ledger-rights-source-mismatch: toy-mismatch-candidate`. |
| 4 | One pre-registered form per question with its accept/reject shape, `form_sha256` recomputed by the gate, second read registered as a mechanism whose non-admissible reader row is refused | ✓ VERIFIED | `docs/stic/source-forms.md` carries 10 form lines; 10 **distinct** question keys whose key set equals the 10 verdict-block keys exactly. Each line carries `accept=` and `reject=`. The digest is recomputed every run by `sources-ledger.cmake` over the three `FREEZE_REQUIRED` paths (`ledger-freeze=3/3`), proven live by the in-step case `ledger-form-stale`, which appends one byte after the pin is taken and requires `source-ledger-freeze-stale: docs/stic/source-forms.md`. The criterion calls the field `form_sha256`; the implementation names the file path — a naming difference, not a functional one. The second read is registered as a schema instance (`tools/check/schema/second-reader-stic.txt`, kind `second-reader-stic.cmake`, `stic-read-rows=4`), and the non-admissible refusal is `second-reader-stic-non-admissible`, proven by two in-step cases and two registry rows. |
| 5 | The six `no` verdicts cannot be submitted as `prints-rule`; a control submits all six and is refused six times; a `partial` near-miss is refused; the corpus pin fails if a `no` line is removed; `steps=38` `faults=238` `goldens=29` `prefix-files=11` `rights-pinned=4/4`; `claims=29` | ✓ VERIFIED | From `docs/stic/reference-notes.md`: the verdict block carries 10 keys, **6** of them `no`, and `data/expected/verdict-corpus.ids` is set-equal to that set (6 lines). Control `source-verdict-contradicts` EXPECTs six `verdict-contradicts-record: toy-candidate/<key>` lines plus `verdict-contradicts-partial: toy-candidate/timing-figure-readable`, and its FORBID names both contradiction tokens on the `prints-part` form — the liveness guard. The removal case is `ledger-corpus-stale`; the other two directions are `ledger-corpus-missing` / `ledger-corpus-extra`. Invariants recomputed: `ls tools/check/steps/*.sh \| wc -l` = 38; `awk '!/^#/ && NF' data/expected/faults/*.ids \| wc -l` = 238; `git ls-files data/golden \| grep -E '^data/golden/[^/]+$' \| wc -l` = 29; `data/expected/pkg-install-files.ids` = 11; `data/expected/rights-pinned.ids` = 4; `data/expected/claims.ids` = 29 with `data/claims.json` at 28 `provisional` + 1 `established`. |

### ORACLE-01 Clauses

| # | Clause | Status | Evidence |
|---|--------|--------|----------|
| 1 | One candidate list frozen at the form commit | ✓ VERIFIED | `data/expected/source-candidates.ids` is digest-pinned (`source-ledger-freeze.ids` line 2, `ledger-freeze=3/3`), append-only after the freeze with a stand-in in each direction. |
| 2 | One disposition per candidate in a closed vocabulary | ✓ VERIFIED | 9 rows, 9 distinct ids, each row exactly seven keys (one distinct key shape). `admissibility` ∈ the five closed values (`unreachable` 6, `admissible` 2, `inadmissible-tier` 1) and `read_disposition` ∈ the three (`not-held` 6, `read-allowed-local-cache` 2, `read-refused` 1), enforced by `tools/check/schema/source-candidates.txt`. W11.3's seven words survive as the mapping table and are machine-read: `ledger-vocab=7/7`, with `source-ledger-vocab`, `-vocab-pair` and `-vocab-missing` each having a stand-in. |
| 3 | One `data/rights/` row per **document class** committed before the first read | ⚠ PARTIAL on the per-class reading → **PASSED (override) under D-66** | Per **candidate**: 9/9, `rights-joined=9`, every row an ancestor of the form commit. Per **document class**: 5/6 — the literal phrase is "per document class" and `trade-press-teardown` has no document, hence no rights row. Same K1 fact as SC2, not a second defect; accepted on the same D-66 record. The timing rule the phrase carries is satisfied for every class that holds a document, and `ORACLE-01`'s own clauses quantify over candidates. |
| 4 | One pre-registered extraction form per question with its accept/reject shape written down | ✓ VERIFIED | 10 forms / 10 distinct keys / key set equal to the verdict-key set; `forms=10`. |
| 5 | The existing second-read protocol registered as a mechanism | ✓ VERIFIED | `stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1`; three registry rows. |
| 6 | The six committed `no` verdicts as the must-fail corpus | ✓ VERIFIED | `corpus-no=6`, pin set-equal in both directions, three tokens with stand-ins. |
| 7 | The gate prints `sources-candidates=<n> admissible=<k>` from the ledger file | ✓ VERIFIED | Printed as `sources-candidates=9 admissible=2`; `admissible` is `gate_count` over `admissibility == admissible` in `kinds/source-candidates.cmake:240-242`, arithmetic over `data/sources/candidates.json` and nothing else. |
| 8 | A row added after the freeze and a row deleted after the freeze each fail for their own stated reason | ✓ VERIFIED | One overlay, two tokens, two EXPECT lines: `source-ledger-id-extra: toy-extra-candidate` and `source-ledger-id-missing: toy-candidate`, with a FORBID on the freeze token so a re-pinned checker cannot hide either. |
| 9 | A candidate submitted as `prints-rule` while its committed page reading says `no` is refused | ✓ VERIFIED | `verdict-contradicts-record`, six times, one per corpus member, from `source-verdict-contradicts`; the join is keyed on the question key. |

### Contract must-haves

| # | Must-have | Status | Evidence |
|---|---|---|---|
| C1 | The tree is in exactly one of W14.2's two literal exits, stated in the literal form | ✓ VERIFIED | `exit B — the list is closed, nothing was decided` at `.planning/PROJECT.md` (2 occurrences: the exit paragraph and D-61's vocabulary definition), `.planning/ROADMAP.md:318`, and `21-01/21-02/21-03-SUMMARY.md` — five committed statements, one form. The only `exit A —` string in the tree is D-61's definition of the vocabulary (`.planning/PROJECT.md:384`), not an assertion about this tree. |
| C2 | The rights posture holds: no page opened, no `cleared` row added | ✓ VERIFIED | `data/rights/` holds 20 rows, exactly 1 `cleared` (`libretro-abi.json`, pre-existing, not in this phase's diff); the 9 added rows are all `owner-local-only`, `"taken": "nothing"`, `"tokens": []`. `git diff --name-only b3391d1..HEAD` contains 0 page or image artifacts (`grep -Eci '\.(pdf\|png\|jpg\|jpeg\|gif\|ppm\|wav\|tif\|bmp)$'` = 0). `git ls-files refs \| wc -l` = 0 (`.gitignore:2` is `/refs/`). `bae50e6` touched no `data/rights/` path (count 0). |
| C3 | The gate passes from a clean results directory | ✓ VERIFIED | `sh` rc 0 and `dash` rc 0 in this session, `steps=38/38 controls=410/410`, zero `^-- FAIL ` lines. |
| C4 | Record integrity: the phase's acceptance and every count it states agree with the files that produce them | ✓ VERIFIED (was ✗ — both previous gaps) | Gap 1 closed (`.planning/PROJECT.md:54-59` states the accepted flip; matches `REQUIREMENTS.md:162` `Complete` and 31 registry rows). Gap 2 closed (28 queries / 18 trade-press in all three records, recomputed 28 / 18 from the attempt table). No debt marker in any file this phase changed: `grep -nE 'TBD\|FIXME\|XXX'` over the three fixed files returns one hit, `21-01-SUMMARY.md:626`, which is prose stating there are none. |

**Score:** 18/18 truths verified — 16 by direct evidence, 2 by the recorded D-66 override
(`overrides_applied: 2`). `behavior_unverified: 0`; no truth asserts a state transition or a
cancellation/cleanup/ordering invariant that presence checks cannot see.

## The K1 judgement (unchanged, restated)

**The frozen text.** `.planning/MILESTONE-CONTEXT.md` §2: "**K1** — fewer than six document classes
can be named, or a named class has no candidate: the list was closed by construction, and **the
milestone must not report it as a negative result**." `GUARDRAILS-v0.5.md` §3 gives Phase 21 the tier
ceiling "No claim", and §2.1 **I6** is "rights before bytes, now including documents (W12)"; it names
no kill condition, and neither provision says anything about per-class coverage.

**Is D-66's reading the one the frozen records support?** Yes. K1's own consequence clause is about
the *report* — "must not report it as a negative result" — not about the phase's status, the
requirement's traceability cell or the flip. D-66 is that consequence executed: the negative is
bounded (`classes-covered=5/6` printed every run, the empty class named, no row fabricated) and the
milestone is forbidden from calling the search exhaustive. `ORACLE-01`'s clauses quantify over
candidates, not classes; the nearest per-class phrase is the rights-row timing rule, whose work in the
sentence is *when* the row must exist, not a coverage guarantee. Phase 21's ceiling is "no claim", so
there is no claim for K1 to bind yet — which is why D-66 spends its second half bounding Phase 22's
Exit B wording.

**What would have to change if the literal SC2 clause bound.** One `trade-press-teardown` document
whose identity can be established at a deciding tier, appended as a candidate row, a
`data/sources.json` row and a `data/rights/` row in one commit, with `classes-covered` re-run and the
freeze pin re-taken — verbatim D-66's reversal evidence, a later finder's act, not a re-run of the
search (D-59's final negative, W12.3, GUARDRAILS-v0.5 R7).

**Consequence recorded in the status.** Because the only unmet item is SC2-as-written (with clause 3
as the same fact), and D-66 is the reading the frozen records support, the status is `passed` with
SC2 recorded as an accepted, recorded K1 deviation in `overrides:` — **not** `gaps_found`. No closure
plan can meet SC2: the only closure is a document. If the owner were to rule that K1 forbids the
flip, D-66's own reversal clause already names the consequence — `ORACLE-01` returns to `Pending`
with D-66's reason recorded — and that single owner decision is the only thing that would move this
report to `gaps_found`.

## Invariants

Every figure recomputed in this session from the file that produces it, then cross-checked against
the fresh gate line.

| Invariant | Required | Recomputed | Source of the recomputation | Gate token |
|---|---|---|---|---|
| gate steps | 38 | 38 | `ls tools/check/steps/*.sh \| wc -l` | `steps=38/38` |
| controls | 410 | 410 | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` | `controls=410/410` |
| faults | 238 | 238 | `awk '!/^#/ && NF' data/expected/faults/*.ids \| wc -l` | `faults=238/238` |
| goldens | 29 | 29 | `git ls-files data/golden \| grep -E '^data/golden/[^/]+$' \| wc -l` | `goldens=29` |
| prefix-files | 11 | 11 | `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` | `prefix-files=11` |
| handoffs | 9 | 9 | `awk '!/^#/ && NF' data/expected/handoffs.ids \| wc -l` | `handoffs=9` |
| claims | 29 | 29 | `awk '!/^#/ && NF' data/expected/claims.ids \| wc -l` | `claims=29` |
| provisional | 28 | 28 | `data/claims.json`: 28 `provisional` + 1 `established` | `provisional=28` |
| rights-pinned | 4/4 | 4 | `awk '!/^#/ && NF' data/expected/rights-pinned.ids \| wc -l` | `rights-pinned=4/4` |
| rights-cleared | 1 | 1 | `grep -l '"disposition": "cleared"' data/rights/*.json \| wc -l` → `libretro-abi.json` only | `rights-cleared=1` |
| discrepancies | 110 open=101 | 110 / 101 | `data/discrepancies.json`: 110 rows, 101 `open` (+7 `partial`, 2 `resolved-primary`) | `discrepancies=110 open=101` |
| rights rows | 20 | 20 | `ls data/rights/*.json \| wc -l` | `rights=20` |
| gates / lines | 143 / 409 | 143 / 409 | `awk '!/^#/ && NF {lines++; if(!($1 in g)){g[$1]=1;n++}} END{…}' data/expected/important-gates.ids` | `gates=143 lines=409` |
| `ORACLE-01` registry rows | — | 31 | `grep -v '^#' data/expected/important-gates.ids \| grep -c ORACLE-01` | — |
| `ORACLE-01` distinct gate names | — | **20** | same set, `awk '{print $1}' \| sort -u \| wc -l` | — |
| sources-selftest | 26/26 | 26 | `case` labels in `steps/sources.sh` diffed against `data/expected/sources-selftests.ids` — **identical**, 26 = 26 | `sources-selftest=26/26` |

**Correction to the previous report.** It stated "31 registry rows over 13 distinct gate names".
Recomputed in this session the distinct-name count is **20** (`oracle-project-authored`,
`oracle-tier-insufficient`, `second-reader-admissible`, `second-reader-format`,
`source-candidates-drift`, `source-candidates-unhashed`, `source-form-grammar`, `source-form-join`,
`source-form-not-ancestor`, `source-ledger-columns`, `source-ledger-freeze`, `source-ledger-rights`,
`source-ledger-rights-orphan`, `source-ledger-tier-vocab`, `source-ledger-vocab`,
`verdict-contradicts-partial`, `verdict-contradicts-record`, `verdict-corpus`,
`verdict-corpus-stale`, `verdict-duplicate`). The previous "13" was an arithmetic error in my own
report; it strengthens rather than weakens the flip's evidence, and it is corrected here rather than
carried forward.

`gates=143` is the post-review state. D-66's, `ROADMAP.md:326`'s and `21-03-SUMMARY.md`'s
`gates=133 lines=389` with eleven rows over ten distinct gate names is the state **at the flip commit
`40fa551`**, and that is what those records say it is ("land with the flip in one commit"). Verified
against the commit: `git show 40fa551:data/expected/important-gates.ids` yields 11 `ORACLE-01` rows,
10 distinct names, `gates=133 lines=389` — all four figures exact. `21-03-SUMMARY.md:530` records the
move (rows 11 → 31, gates 133 → 143, lines 389 → 409). The two figures do not conflict; they are
different commits.

## Rights posture

Checked by inspection of the tree, not by a claim in a record.

- **No `cleared` row added.** 20 rows in `data/rights/`; exactly one is `cleared`
  (`libretro-abi.json`, pre-existing). The 9 rows this phase added are all `owner-local-only`, all
  `"taken": "nothing"`, all `"tokens": []`. No rights grant was made.
- **No page opened.** The phase diff contains no `.pdf`, `.png`, `.jpg`, `.gif`, `.ppm`, `.wav`,
  `.tif` or `.bmp` path (count 0). No new digest is claimed for any of the 7 documents whose bytes
  were never obtained; the 2 `admissible` rows carry hashes obtained in phase 1.
- **No page text, image, scan, OCR dump or quotation anywhere, including `.planning/`.** The two
  lines `bae50e6` changed are a count and a status sentence; neither adds content derived from a page.
- **`refs/` is out of scope and untracked.** `git ls-files refs | wc -l` = 0; `.gitignore:2` is
  `/refs/`. No page of any candidate was opened, downloaded or quoted to write this report.

## Exit statement

W14.2 admits two literal forms and no third. The tree states Exit B in the exact literal form in five
committed places, and the only Exit A string anywhere is D-61's definition of the vocabulary:

```
.planning/PROJECT.md:54              exit B — the list is closed, nothing was decided
.planning/PROJECT.md:384             (D-61, the vocabulary: "… or `exit A — <sha> decided <field> …`")
.planning/ROADMAP.md:318             exit B — the list is closed, nothing was decided
21-01-SUMMARY.md:633                 exit B — the list is closed, nothing was decided
21-02-SUMMARY.md:428                 exit B — the list is closed, nothing was decided
21-03-SUMMARY.md:78                  exit B — the list is closed, nothing was decided
```

Beside it the phase record prints the numbers the exit is decided by, both recomputed here:
`claims=29 provisional=28` (gate line; `data/expected/claims.ids` 29 / `data/claims.json` 28
provisional) and `sources-candidates=9 admissible=2` (gate line; `data/sources/candidates.json`
recomputed to 9 rows and 2 `admissible`). The pair `29/28` is W14.1's Exit B pair, and Phase 21's tier
ceiling is "no claim", so no other pair is admissible at this boundary. The consequence sentence that
follows it — the sentence the previous report flagged — now reads correctly.

## Cost checkpoint (I5)

Recomputed from `.planning/ci-runs.tsv` in this session, not quoted (`ci-runs.tsv` is untouched by
`bae50e6`):

```
last five runs with cpu_s > 0: 530, 368, 388, 369, 589   (2026-11-26 … 2026-11-27)
sorted:                        368, 369, 388, 530, 589
median:                        388 cpu-s
```

The same five-run window `MILESTONE-CONTEXT.md` §5 froze at `555b3fe` (median 388), so no hosted run
has landed since the milestone opened and the window is unchanged.

| Quantity | Value |
|---|---|
| Phase 21 line | 1.425 hosted cpu-s |
| Priced addition | 0.98 + 0.31 + 0.36 = **1.65** |
| Overrun | +0.225 = **+15.8 %** |
| 25 % repricing trigger | 1.425 × 1.25 = **1.78125** |
| Band reached? | **No** — 1.65 < 1.78125 |
| Checkpoint word | **`reprice`** |

`reprice` is the word the frozen record expects at this boundary by construction
(`MILESTONE-CONTEXT.md` §5), not a consequence of the band — the band imposes nothing. `bae50e6` adds
no priced quantity: it changes three `.md` files, adds no control directory, step, fault, golden,
registry row or selftest case, and `controls=410/410` and `steps=38/38` are unmoved.

**Obligation carried forward (D-66).** Phase 22's Exit B wording must be bounded to the five populated
classes and must name `trade-press-teardown` as a class with no candidate. Recorded in D-66
(`.planning/PROJECT.md:389`), in the Phase 21 exit paragraph (`.planning/PROJECT.md:57-59`), in
`ROADMAP.md:329-330` and in `docs/stic/source-ledger.md:164`. **Weakness (unchanged):** Phase 22's own
Success Criteria list (`ROADMAP.md:342-365`) does not restate it — see the advisory table. The
obligation is carried by Phase 21's record, one paragraph above Phase 22's contract.

## Behavioral spot-checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| The whole gate passes from a clean results directory, in both shells | `sh tools/gate.sh`; `dash tools/gate.sh` | rc 0 / rc 0; `gate: PASS steps=38/38 controls=410/410`; summary lines byte-identical; zero `^-- FAIL ` lines | ✓ PASS |
| The two `-- FAIL` substrings in the log are proofs, not failures | `grep -n -- '-- FAIL' <log>` | both are `-- runner-selftest proof …` lines quoting an observed control output, printed with a non-collected prefix | ✓ PASS |
| The `sources` step's merged pass line is its last non-empty line and carries all four sub-lines' stats | gate log | `-- sources pass … sources-selftest=26/26` is the last line of the step's block | ✓ PASS |
| Every selftest case the inventory names is implemented, and nothing else | `diff <(case labels in steps/sources.sh) <(data/expected/sources-selftests.ids)` | identical, 26 = 26 | ✓ PASS |
| The counts printed by the step equal arithmetic over the record | python over `data/sources/candidates.json` | 9 rows, 2 `admissible`, `covered=5/6`, `trade-press-teardown` 0 | ✓ PASS |
| The attempt count is the count in the table | `grep -cE '^\| Q[0-9]+ \|'` / `… \| grep -c '`trade-press-teardown`'` | 28 total, 18 trade-press, ids Q4 Q6-Q10 Q12 Q15-Q19 Q22-Q24 Q26-Q28 | ✓ PASS |
| The corpus pin is set-equal to the extracted `no` set | python over `docs/stic/reference-notes.md` + `verdict-corpus.ids` | 6 = 6, `set equal: True` | ✓ PASS |
| Every form's question key exists in the verdict block, one form per key | python over `docs/stic/source-forms.md` | 10 forms, 10 distinct keys, key sets equal | ✓ PASS |
| The form commit is unique and re-derivable | `git log --diff-filter=A --format=%H -- docs/stic/source-forms.md` | one sha, matches all three records, ancestor of `HEAD` | ✓ PASS |
| Rights rows precede the form commit | `git merge-base --is-ancestor acfd41f cfc4131` | exit 0 | ✓ PASS |
| The ledger page still satisfies the claim-language tripwire | gate `text` step | `-- text pass docs=67 claim-refs=27`, no untagged claim word | ✓ PASS |
| No debt markers in any file this phase changed | `grep -nE 'TBD\|FIXME\|XXX'` over the three fixed files | one hit, prose stating there are none | ✓ PASS |
| No binary or page artifact in the phase diff | extension loop over the diff | count 0 | ✓ PASS |

## Probe execution

Not applicable. Phase 21 is a records-and-checker phase, not a migration or tooling phase; it declares
no probe and `find scripts -path '*/tests/probe-*.sh'` finds nothing this phase added. Its runnable
checks are the 26 in-step selftest cases and the 410 controls, both exercised above.

## Data-flow trace (Level 4)

Not applicable. The phase renders no dynamic data: its artifacts are ids files, a JSON record, two
machine-read prose blocks and a CMake checker. The equivalent question — does the printed number come
from a real source or from a constant — was answered for the one printed count:
`sources-candidates=9 admissible=2` is `gate_count` over the parsed record
(`kinds/source-candidates.cmake:240-242`), and the record is compared to the frozen list in both
directions on all three columns (`ledger-ids=9/9`, `ledger-columns=9/9`), so neither a constant nor a
copy can carry the number.

## Requirements coverage

| Requirement | Source plan | Description | Status | Evidence |
|---|---|---|---|---|
| `ORACLE-01` | 21-01, 21-02, 21-03 | The closed, rights-first source object committed before any page is opened | ✓ SATISFIED on D-66's reading; per-class coverage not delivered (K1, accepted) | Traceability `.planning/REQUIREMENTS.md:162` reads `Complete`; 31 registry rows over 20 distinct gate names under `ORACLE-01`; every clause tabulated above. `important-gates` derives its accepted set from the traceability table, so `Complete` and the rows move together or neither does — a `Complete` with no row is refused, which is what makes the 31 rows evidence for the flip rather than a decoration. The `.planning/PROJECT.md` exit paragraph now states the same acceptance, closing the one record that contradicted it. |

**Orphaned requirements:** none. `grep -nE '^\| [A-Z]+-[0-9]+ \| Phase' .planning/REQUIREMENTS.md`
returns exactly four rows — `ORACLE-01` → Phase 21, `VID-09` → 22, `TOOL-10` → 23, `EV-09` → 24 — and
only `ORACLE-01` maps to this phase. No requirement expected here is unclaimed by a plan.

## Anti-patterns found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `docs/stic/source-ledger.md` | 67 | `the seven rows whose bytes were never obtained` attributed to the `not-held` word, which denotes 6 | ℹ️ Info | Prose only; no mechanism reads it. Pre-existing, outside the fix's scope. |
| `21-03-SUMMARY.md` | 199-201 | Claims the Phase 21 exit line was corrected as part of the 21-03 work; the correction actually landed at `bae50e6`, one commit later (`git show 40fa551 -- .planning/PROJECT.md` has no hunk in lines 48-58) | ℹ️ Info | **Resolved at HEAD.** The sentence is now substantively true — the exit line *is* the accepted flip — but it attributes the change to the wrong commit. The record a reader checks is correct; the provenance is one commit off. |
| `.planning/ROADMAP.md` | 326-328 | "the eleven registry rows over ten distinct gate names land with the flip in one commit: `gates=133 lines=389`" | ℹ️ Info | Accurate for the commit it names: `git show 40fa551:data/expected/important-gates.ids` recomputes to 11 rows / 10 names / 133 gates / 389 lines. The HEAD figures are `gates=143 lines=409` / 31 rows / 20 names, and `21-03-SUMMARY.md:530` records the move. |

No stub, placeholder, `return null`, hardcoded-empty or console-only implementation was found in any
file this phase changed. Every new checker limb has a committed stand-in that fails for its own token,
and every new token named in a control's EXPECT is registered as an `important-gates` mechanism. No
`TBD`/`FIXME`/`XXX` marker exists in any file this phase changed.

**Re-verification evidence gate.** No blocker is carried forward: both previous gaps are closed, so
nothing remains to which the gate would apply. The three ℹ️ Info rows above are pre-existing or
now-true-by-later-commit, none blocks a must-have, and none is scored.

## Human verification required

**None.** `behavior_unverified: 0`, and the human-verification list is empty because nothing in this
phase needs a human judgement:

- There is no visual output, no user flow, no real-time behaviour, no external service and no
  performance feel to assess — the deliverables are ids files, a JSON record, two prose blocks and a
  CMake checker, all read by a machine.
- There is no behaviour-dependent truth in the Step 3 sense: no state transition, cancellation,
  cleanup or ordering invariant. The one ordering claim that matters — the rights rows precede the
  first read — is proved by `git merge-base --is-ancestor` on committed shas, a tool judgement.
- No page was opened, so no reading judgement exists to make.
- The one item a person could decide is *not* a verification question but an owner decision that is
  already recorded: D-66. It is accepted in `overrides:` with its acceptor and date, and its reversal
  clause names the consequence. Asking a human to re-confirm a recorded decision is the re-asking
  that the project's own rules forbid.

## Gaps summary

**No open gaps.** The previous report's two gaps are both closed and confirmed by recomputation:

1. **Record consistency — CLOSED.** `.planning/PROJECT.md:54-59` now states `ORACLE-01` accepted
   `Complete` under D-66, K1 recorded rather than filled, and the bounded-negative obligation on
   Phase 22 named. It agrees with `REQUIREMENTS.md:162` (`Complete`) and the 31 registry rows.
2. **The attempt count — CLOSED.** D-66, the ledger page's K1 amendment and `21-01-SUMMARY.md` all
   carry 28 recorded queries with 18 aimed at `trade-press-teardown`, recomputed from the committed
   attempt table (28 `Q` rows; 18 naming the class).

The one item that remains unmet is **SC2's literal second clause** — "every class has at least one
candidate row" — with `ORACLE-01` clause 3's per-class reading as the same fact. It is **not** an open
gap: it is a recorded K1 deviation accepted under D-66, recorded in five committed places with its
reversal evidence, printed every run as
`-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`, and it cannot be closed
by a plan — the only closure is a document. It is carried in `overrides:` rather than `gaps:` because
a `/gsd:plan-phase --gaps` run would try to plan a search that D-59's final-negative rule forbids
re-running. If the owner rules that K1 forbids the flip, D-66's own reversal clause applies
(`ORACLE-01` returns to `Pending`) and this report would become `gaps_found` on that one decision —
no mechanism and no count would move.

---

_Verified: 2026-11-28T04:12:07Z_
_Verifier: Claude (gsd-verifier)_
_Method: every figure recomputed in-session from the file that produces it; the gate run fresh in
both `sh` and `dash`; the two fixed records read at HEAD and their figures recomputed from the
attempt table; no page of any candidate opened, downloaded or quoted._

## VERIFICATION COMPLETE

**Status:** `passed`
**Score:** 18/18 must-haves verified (16 direct, 2 under the recorded D-66 override)
**Report:** `.planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-VERIFICATION.md`

Both defects the previous report found are fixed at `bae50e6` and independently confirmed: the
`.planning/PROJECT.md` exit paragraph now states `ORACLE-01` accepted `Complete` under D-66, and all
three records now carry the recomputed pair 28 recorded queries / 18 aimed at
`trade-press-teardown` (recomputed from the attempt table: 28 `Q` rows, 18 naming the class). No
regression: `sh` rc 0, `dash` rc 0, zero `-- FAIL` lines, byte-identical summary lines, and the only
differing tokens against the last recorded run are `tracked`/`files`/`hygiene-files` 2960 → 2962,
which is `21-REVIEW-FIX.md` plus this untracked report, not a tree change. `docs/stic/source-ledger.md`
still passes the `text` step (`docs=67 claim-refs=27`) and is not in `FREEZE_REQUIRED`, so the edit
touched no pin.

I kept the SC2 finding exactly as scored: `ROADMAP.md`'s literal "every class has at least one
candidate row" is **not met** (`classes-covered=5/6`). I applied **D-66's reading** — K1 binds the
milestone's claim, not the phase — because that is what the frozen upstream record says, so SC2 and
`ORACLE-01` clause 3 are recorded as an accepted K1 deviation in `overrides:` and the phase is
`passed`, not `gaps_found`. The single owner decision that would reverse it is already named in D-66's
reversal clause. `human_verification` is empty: nothing here needs a person.

One correction to my own previous report, recomputed this session: the `ORACLE-01` registry is 31 rows
over **20** distinct gate names, not the 13 I previously stated.

## Re-verification at 53ac7941 (appended 2026-11-28T07:09:03Z)

The report above was written at `bae50e6` with `verified: 2026-11-28T04:12:07Z` and carried no
`verified_head`; four `fix(21):` security commits and their records (`2cb5b66a`, `74a3497e`,
`f3d0960d`, `a16a4012`, `9586a66b`) plus Phase 21's boundary checkpoint (`4f574391`) landed after it,
and Phase 22 then landed 28 more commits on top (`4f574391..HEAD`, `git rev-list --count` = 28). That is why the report was stale: **not one must-have moved, but
six of the figures it quoted as evidence did** (`ledger-freeze` 3/3 → 9/9 over nine pinned paths,
`sources-selftest` 26/26 → 55/55, `controls` 410 → 416, `gates`/`lines` 143/409 → 160/435,
`stic-read-rows` 4/3/1 → 8/7/1, `tracked` 2962 → 3032). Nothing above is deleted or reworded; this
section restates the evidence at HEAD and records the re-scoring.

**Nothing was re-litigated that the new commits do not touch.** No commit after `bae50e6` edits
`data/sources/candidates.json`, `data/expected/source-candidates.ids`, `data/expected/source-classes.ids`
except by pinning it, `docs/stic/source-forms.md`, `docs/stic/reference-notes.md`,
`data/expected/verdict-corpus.ids` or the six `no` answers. So SC2's unmet clause, `classes-covered=5/6`,
`trade-press-teardown`'s emptiness, the D-66 reading, the attempt count (28 / 18) and both overrides are
exactly as scored.

### The gate at HEAD, both shells, this session

```
sh   tools/gate.sh → rc 0, 85 s wall, zero `^-- FAIL ` lines, last line S
dash tools/gate.sh → rc 0,        zero `^-- FAIL ` lines, last line byte-identical to S (diff empty)
```

`grep -c '^-- FAIL ' ` over both logs returns **0**. The two lines containing the substring `-- FAIL`
are again the `-- runner-selftest proof …` lines (`tools/check/steps/runner-selftest.sh`), printed with
a non-collected prefix by design. The fresh summary line is

```
gate: PASS steps=38/38 controls=416/416 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=732 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3032 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3032 history-commits=1 gates=160 lines=435 input-rows=31 input-policies=11 input-profile-fields=31 files=3032 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

and the `sources` step's own block, unchanged in its one informational shortfall:

```
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9
   prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9
   ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7
   corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1
   sources-selftest=55/55
```

`tracked=3032` is `git ls-files | wc -l` = 3032 with `git ls-files --others --exclude-standard` = 0 and
a clean worktree, so no figure above is an artefact of this report existing.

### Every must-have re-confirmed at HEAD

The 18-item set and both D-66 overrides are unchanged. Recomputed this session from the file that
produces each figure:

| # | Must-have | Status at HEAD | Recomputed evidence |
|---|---|---|---|
| SC1 | Frozen list, `candidates=<n>` header, printed counts, set equality both ways, every `SRC-` id resolving | ✓ VERIFIED (one recorded deviation, unchanged) | `data/expected/source-candidates.ids` = 9 data lines, header `candidates=9`; 17 registry ids in `data/sources.json`; **zero** unresolved `src_id` in the record and **zero** in the frozen list, and the two `src_id` sets are equal; the two `source-ledger-drift` directions and `source-ledger-rights-orphan` still stand in |
| SC2 | Six classes named; **every** class has a candidate row | ✗ NOT MET as written → **PASSED (override) under D-66** (finding unchanged) | `data/expected/source-classes.ids` = 6 lines; recomputed from `data/sources/candidates.json` (9 rows): `datasheet` 4, `service-manual` 2, `patent` 1, `application-note` 1, `part-number-cross-reference` 1, **`trade-press-teardown` 0** → `classes-covered=5/6`. **Strengthened since the report:** the class vocabulary is now the *fifth* `FREEZE_REQUIRED` path (`SECURITY.md` F-04), so the denominator can no longer shrink unnoticed |
| SC3 | A `data/rights/` row committed before the first page, `taken` says what the read will produce, three refusals by name | ✓ VERIFIED | all 9 candidate slugs have a row; each of the 9 is `owner-local-only`, `taken: "nothing"`, `tokens: []`; `git merge-base --is-ancestor acfd41f cfc4131` → 0 and `cfc4131` → `HEAD` → 0; the three refusals are unchanged |
| SC4 | One pre-registered form per question with accept/reject, digest recomputed by the gate, second read registered, non-admissible reader refused | ✓ VERIFIED — **figure re-stated** | `docs/stic/source-forms.md`: 10 form lines, 10 **distinct** question keys, key set equal to the verdict block's 10 keys, every line carrying `accept=` and `reject=`. The digest is now recomputed over **nine** `FREEZE_REQUIRED` paths (`ledger-freeze=9/9`, up from 3/3), proven live by `ledger-form-stale`. Second read: `stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1` — up from 4/3/1 because Phase 22 appended four display-path rows; the mechanism is unchanged and the non-admissible refusal still has its two cases |
| SC5 | Six `no` verdicts cannot be `prints-rule`; six refusals plus a `partial`; corpus pin fails on removal; `steps=38 faults=238 goldens=29 prefix-files=11 rights-pinned=4/4 claims=29` | ✓ VERIFIED | verdict block = 10 lines, **6** `no`; `data/expected/verdict-corpus.ids` = 6 lines, set-equal to the extracted `no` set; control `source-verdict-contradicts` unchanged. Invariants recomputed: `ls tools/check/steps/*.sh \| wc -l` = 38 · `awk '!/^#/ && NF' data/expected/faults/*.ids` = 238 · `git ls-files data/golden \| grep -cE '^data/golden/[^/]+$'` = 29 · `pkg-install-files.ids` = 11 · `rights-pinned.ids` = 4 · `claims.ids` = 29 with `data/claims.json` at 28 `provisional` + 1 `established` |
| O1 | One candidate list frozen at the form commit | ✓ VERIFIED | the pin is now nine lines (`ledger-freeze=9/9`); the form commit is re-derived as `cfc413157cb26e31166ae2d75deb5ec3e3a88d7c` by `git log --diff-filter=A -- docs/stic/source-forms.md`, one sha, ancestor of `HEAD`, matching all three records |
| O2 | One disposition per candidate in a closed vocabulary | ✓ VERIFIED | 9 rows, 9 distinct ids, exactly **7** keys each; `admissibility` = {`unreachable` 6, `admissible` 2, `inadmissible-tier` 1}, `read_disposition` = {`not-held` 6, `read-allowed-local-cache` 2, `read-refused` 1}; `ledger-vocab=7/7` and the denotations are now pinned by word (`VOCAB_PAIRS`, case `ledger-vocab-denotation`) |
| O3 | One `data/rights/` row per **document class** before the first read | ⚠ PARTIAL on the per-class reading → **PASSED (override) under D-66** (unchanged) | per candidate 9/9 (`rights-joined=9`); per class 5/6, the same K1 fact as SC2 |
| O4 | One form per question with its accept/reject shape written down | ✓ VERIFIED | 10 / 10 / key sets equal; `forms=10` |
| O5 | The second-read protocol registered as a mechanism | ✓ VERIFIED — **figure re-stated** | `stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1` (was 4/3/1; Phase 22's four rows) |
| O6 | The six committed `no` verdicts as the must-fail corpus | ✓ VERIFIED | `corpus-no=6`, set-equal both directions, three tokens with stand-ins |
| O7 | The gate prints the two counts from the ledger file | ✓ VERIFIED — **strengthened** | `sources-candidates=9 admissible=2` is now printed by `tools/check/sources-stats.cmake`, which re-derives both from `data/sources/candidates.json` with its own reader and refuses `sources-stat-missing` / `sources-stat-underived`; re-proved by mutation below |
| O8 | A row added and a row deleted after the freeze each fail for their own reason | ✓ VERIFIED | `source-ledger-id-extra` / `source-ledger-id-missing`, one overlay, two EXPECT lines, FORBID on the freeze token |
| O9 | A `prints-rule` over a committed `no` page reading is refused | ✓ VERIFIED | `verdict-contradicts-record`, six times, one per corpus member |
| C1 | The tree is in exactly one of the two literal exits | ✓ VERIFIED | `.planning/PROJECT.md:54`, `.planning/ROADMAP.md` and `21-01/21-02/21-03-SUMMARY.md` carry `exit B — the list is closed, nothing was decided`; the only Exit A strings are the vocabulary definition and the plans' predicted-token tables |
| C2 | No page opened, no `cleared` row added | ✓ VERIFIED | 20 rights rows; exactly **1** `cleared` (`libretro-abi`, pre-existing, `rights-cleared=1` unmoved). **Changed since the report:** F-02's fix added `basis: "D-48"` to that row and `D-48` is a row of `.planning/PROJECT.md`'s decision table (line 383) — the fix strengthened the row, it did not clear a second one. No page/image artifact in the phase diff; `git ls-files refs` = 0 |
| C3 | The gate passes from a clean results directory | ✓ VERIFIED | `sh` rc 0 / `dash` rc 0, `steps=38/38 controls=416/416`, zero `^-- FAIL ` lines, byte-identical summary lines |
| C4 | Record integrity: acceptance and every stated count agree with the files | ✓ VERIFIED — **figure re-stated** | `.planning/PROJECT.md:52-59` still states `ORACLE-01` accepted `Complete` under D-66 with K1 recorded and the bounded-negative obligation named; `REQUIREMENTS.md:162` = `Complete`; the `ORACLE-01` registry is now **38 rows over 23 distinct gate names** (was 31/20, because the four fixes and their records registered seven rows over three new gate names); the attempt count is still 28 / 18, recomputed from `21-01-SUMMARY.md`'s table |

**Score unchanged: 18/18** (16 direct, 2 under the recorded D-66 override). `behavior_unverified: 0` —
still no state transition or cancellation/cleanup/ordering invariant in this phase's must-haves.

### The four closed highs, re-confirmed at HEAD, each with its stand-in

| Finding | Claim | Present at HEAD | Stand-in present | Re-proved by mutation this session |
|---|---|---|---|---|
| **F-01** the deciding-tier ceiling is inside the freeze pin | `data/expected/source-deciding-tiers.ids` is the **fourth** `FREEZE_REQUIRED` path | ✓ `tools/check/sources-ledger.cmake:657-666` names nine paths, the ceiling fourth; the pin file carries its line | ✓ case `ledger-tier-ceiling-stale` in `data/expected/sources-selftests.ids`, arm in `steps/sources.sh` | ✓ **yes** — see mutation A |
| **F-02** a `cleared` row needs a recorded basis | `rights-cleared-unexplained` fires when a `cleared` row names no basis or a basis nobody recorded | ✓ `tools/check/rights-lib.cmake:239`; `basis` is an optional grammar key; `libretro-abi` carries `basis: D-48` | ✓ control `rights-cleared-basis` (`CHECK/EXPECT/FORBID` + two overlay rows, both branches) | ✓ **yes** — see mutation E |
| **F-03** the two ledger counts are derived at the print site | `tools/check/sources-stats.cmake` re-derives both and refuses a missing or underived token, including on its **own** line | ✓ file exists, 4 tokens, 4 refusal tokens; `steps/sources.sh` prints its derivation | ✓ cases `ledger-stat-missing`, `ledger-stat-underived`, `sources-stats-token-missing`, `sources-stats-token-underived` | ✓ **yes** — see mutation B, both limbs |
| **F-04** the class vocabulary is inside the freeze pin | `data/expected/source-classes.ids` is the **fifth** `FREEZE_REQUIRED` path | ✓ same block; pin line present | ✓ case `ledger-class-vocab-stale` | not mutated (same mechanism as F-01, re-proved there) |

The four "also closed" items are present too: `VOCAB_PAIRS` pins the seven W11.3 denotations by word
(`sources-ledger.cmake:1003-1065`, token `source-ledger-vocab-denotation`, case
`ledger-vocab-denotation`); `source-candidates-class mutant ledger-class-unknown ORACLE-01` is a
registry row; and `rights_scan_naming`'s page set is **ten** exact pages, `docs/stic/source-ledger.md`
and `docs/stic/source-forms.md` included, with control `rights-naming-ledger-pages` carrying a third
overlay page (Phase 22's F-04 added `docs/stic/second-reader-protocol.md`).

### Mutations re-proving them (all on `git archive HEAD` copies under `mktemp -d`, each removed)

| # | Exploit | Command shape | Result |
|---|---|---|---|
| A | F-01: append `tier4-community` to the ceiling, then run the step | `printf 'tier4-community\n' >> data/expected/source-deciding-tiers.ids; ROOT=. CHECK_DIR=tools/check FILELIST=… sh tools/check/steps/sources.sh` | rc **1**, `-- FAIL source-ledger-freeze-stale: data/expected/source-deciding-tiers.ids` |
| B | F-03: `gate_stat(admissible "${k}")` → `gate_stat(admissible "3")` (the record holds 2) | same step | rc **1**, `-- FAIL sources-stat-underived: admissible (printed 3, ledger 2)` |
| B′ | F-03: the `gate_stat(admissible …)` call deleted | same step | rc **1**, `-- FAIL sources-stat-missing: admissible` |
| E | F-02: `gi-1980-catalog` `owner-local-only` → `cleared`, no basis added | `… sh tools/check/steps/manifests.sh` | rc **1**, `-- FAIL rights-cleared-unexplained: gi-1980-catalog` |

B′ also prints `sources-selftest-ledger-good: the constructed correct tree did not pass`, which is the
liveness guard firing: the same deletion breaks the constructed correct tree, so it cannot pass unseen.

### Figures in this report that the new commits moved, and why

Every one is a *strengthening*, not a withdrawal; the verdicts above are unchanged.

| Figure | Above | At HEAD | Cause |
|---|---|---|---|
| `ledger-freeze` | 3/3 | **9/9** | F-01 + F-04 (five), then Phase 22's three record paths and WR-01's ninth |
| `sources-selftest` | 26/26 | **55/55** | 29 appended cases across the fixes and Phase 22; inventory = 55 data lines = 55 unique arms (61 arms, 6 appear twice) |
| `controls` | 410/410 | **416/416** | six new control directories across both phases |
| `gates` / `lines` | 143 / 409 | **160 / 435** | +26 registry rows over +17 distinct gate names across both phases; the four Phase 21 fixes alone added 7 rows over 3 new names |
| `ORACLE-01` rows / names | 31 / 20 | **38 / 23** | the four fixes added 7 rows over 3 new gate names (`rights-cleared`, `source-candidates-class`, `sources-derived-stats`); the denotation row landed under the existing `source-ledger-vocab` |
| `stic-read-rows` / `agree` / `resolved` | 4 / 3 / 1 | **8 / 7 / 1** | Phase 22's four display-path reader rows |
| `scanned` | 726 | **732** | six new in-scope files: `data/sources/verdict.json`, `data/expected/source-verdict-rows.ids`, `data/expected/controls/source-verdict.ids`, `data/expected/discrepancies-selftests.ids`, `data/expected/exit-negative.ids`, `data/expected/important-gates-count.ids` (the naming-scan widenings added no file: both pages already existed) |
| `tracked` / `files` / `hygiene-files` | 2962 | **3032** | 70 new files across both phases' fixes and records |
| new tokens | — | `exit-negative=6/6`, `exit-negative-derived=110/20/101`, `discrepancies-selftest=2/2` | Phase 22's F-01 |

`.planning/STATE.md:773-778` records the same closures and still says `ledger-freeze=5/5` for G-01/G-02:
that is the figure **at the Phase 21 fix commit**, and at HEAD the same denominator is nine. Both are
true of the commits they name; neither is a defect.

### Closing facts

- **Exit statement (Phase 21):** `exit B — the list is closed, nothing was decided` — `.planning/PROJECT.md:54`,
  `.planning/ROADMAP.md`'s Phase 21 `**Exit**`, and all three SUMMARYs. The only Exit A strings in the
  tree are D-61's vocabulary definition and the plans' predicted-token tables.
- **Printed pair (Phase 21):** `sources-candidates=9 admissible=2` with `classes-covered=5/6` and
  `trade-press-teardown` named as the uncovered class, printed every run by the `sources` step; the
  boundary's claim pair is `claims=29 provisional=28`, both recomputed from `data/claims.json`
  (29 rows, 28 `provisional` + 1 `established`).
- **Boundary cost word (Phase 21):** `reprice`, **2.27** charged against the 21 hosted cpu-s allowance —
  `.planning/STATE.md:68-83`, window `cpu_s` 388 / `build_s` 37 / `gate_s` 117 over runs
  `45850438592`, `45850984597`, `45965306684`, `46025270573`, `46025721444`. The word is unchanged and
  this re-verification charges nothing: no control, step, fault, golden or selftest case was added, and
  `steps=38/38`, `controls=416/416`, `faults=238/238` and `goldens=29` are all unmoved by it.

### Findings carried, not re-litigated

The three ℹ️ Info rows in the Anti-patterns table above stand unchanged and still block nothing: the
`seven rows` prose at `docs/stic/source-ledger.md:67` (re-read at HEAD, still six `not-held` rows
against seven documents whose bytes were never obtained — cosmetic, no mechanism reads it), the
one-commit-off provenance at `21-03-SUMMARY.md:199-201`, and `ROADMAP.md:326-328`'s commit-scoped
`gates=133 lines=389`, which still recomputes exactly for `40fa551`. The two `advisory:` entries are
unchanged. `human_verification` remains **empty**: nothing here needs a person, and the only human
decision in play (D-66) is already recorded with its acceptor, its date and its reversal clause.
