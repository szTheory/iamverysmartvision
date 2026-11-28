---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
plan: 02
subsystem: rights-ledger
tags: [rights-row-before-read, ledger-rights-join, reverse-orphan, class-coverage, disposition-mapping-table, prose-correction, toy-mirror, whole-file-overlay]
dependency-graph:
  requires: [closed-source-ledger, frozen-candidate-list, class-vocabulary, two-file-freeze-pin]
  provides: [candidate-rights-rows, ledger-rights-join, rights-joined-count, classes-covered-count, disposition-word-table, naming-scope-correction]
  affects: [21-03-forms-and-corpus, 22-entry-gate-C4, 22-rights-before-bytes]
tech-stack:
  added: []
  patterns: [join-by-slug-in-both-directions, machine-read-prose-block, informational-stat-not-a-failure, recomputed-comment-number]
key-files:
  created: [data/rights/ay-3-8910-datasheet.json, data/rights/gi-1980-catalog.json, data/rights/gi-1982-catalog.json, data/rights/gi-an-0505d-speech-chipset.json, data/rights/gi-ay8910-manual.json, data/rights/ifixit-2609-service-manual.json, data/rights/mattel-2609-subassembly-service-1978.json, data/rights/mattel-patent-graphics-de3248224.json, data/rights/tilton-intv-pinouts.json, docs/stic/source-ledger.md, tools/check/controls/source-ledger-rights/*]
  modified: [data/expected/rights.ids, docs/RIGHTS.md, tools/check/rights-lib.cmake, tools/check/sources-ledger.cmake, tools/check/steps/sources.sh, data/expected/sources-selftests.ids, data/expected/controls/source-ledger.ids, tools/check/controls/_good/tree/*, tools/check/controls/rights-ledger/overlay/*, tools/check/controls/sources-no-files/MAKE, tools/check/controls/text-no-files/MAKE, tools/check/controls/glossary-no-files/MAKE, .planning/ROADMAP.md]
decisions:
  - every candidate row is owner-local-only with an empty token array; no rights grant is made and rights-cleared stays 1
  - the join lives in sources-ledger.cmake and never in rights-lib.cmake, so one defect is reported by one step
  - a class short of a candidate row and a joined rights row is an informational stat and not a failure; K1 is a terminal state the owning plan records
metrics:
  duration: one session (2026-11-27)
  completed: 2026-11-27
  tasks: 2
  files-changed: 38
status: complete
commits: 3
plan_head_before: f0a0f3c6f1c87072bb28d1d737f2577afc7b9be9
plan_head_after: 86de2d4 (the last code commit; the metadata commit that carries this file follows it and cannot name itself, W1)
actuals:
  tokens: 17899
  tasks: 2
  commits: 3
  note: tokens is chars/4 over the realized diff (39090 added characters across the two task commits plus 32508 for this record, measured with git diff plan_head_before..HEAD plus the SUMMARY file itself), on the same scale as estimate.tokens; the projection was 68000, and the realized diff is smaller because most of the plan's cost was reading the rights library, the two ledger limbs and the control harness rather than emitted text
---

# Phase 21 Plan 02: The Rights Rows and the Ledger Join Summary

One-liner: nine rights rows landed before any page was opened, every one `owner-local-only` with an
empty token array, and the closed list now joins them by slug in both directions — a missing row, an
unclearable row, a mismatched source and an orphan rights row each refused by its own token, with
`rights-joined=9`, `classes-covered=5/6` and `ledger-vocab=7/7` printed beside them.

## Baselines

start-commit: `f0a0f3c6f1c87072bb28d1d737f2577afc7b9be9` (21-01's last commit)

Measured at `start-commit` **before the first edit of this plan**, from one gate run
(`sh tools/gate.sh`, exit 0, measured wall time 1m03s), every count read off that line:

```
gate: PASS steps=38/38 controls=408/408 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=712 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2911 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2911 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2911 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

The frozen list holds **9** candidates at that commit, so the plan's arithmetic is `n = 9`:
`rights = 11 + n = 20`. The plan's own `<fails_when>` anticipated `n = 7` (its five-row floor plus two
named rows) and printed `candidates=7 rights=18` as the example; 21-01 named four more documents than
the floor, so the measured pair is `candidates=9 rights=20` and the ratio `r = 11 + n` is what the
verify command checks. Recorded as deviation 1.

## Task 1: one rights row per candidate, in three places each, with the toy row and the whole-file overlay widened in the same commit

Commit `acfd41f`.

### The nine rows

One `data/rights/<slug>.json` per frozen candidate, the slug being the candidate's `id` verbatim and
nothing else (no underscore, no dot, no uppercase — `rights_select` refuses a tracked `data/rights/`
path outside `^[a-z0-9][a-z0-9-]*$`). Seven keys each and no eighth. Every row:

| Key | Value |
|---|---|
| `id` | the file slug |
| `item` | one phrase, unique, spelled verbatim in `docs/RIGHTS.md`, carrying no refused spelling |
| `disposition` | **`owner-local-only`** on all nine |
| `source` | the candidate's own `src_id` (no candidate carries `-`, so no row is `null`) |
| `taken` | `nothing` |
| `tokens` | `[]` |
| `note` | the date, the arrangement, and what was never done |

**Why owner-local-only and not `cleared`:** no rights review of any candidate has been performed,
`rights: "unknown"` in the registry does not move, and the owner-local-only arrangement is the one
under which a local copy under the ignored `refs/` may be read while nothing from it may be named.
`cleared` is the disposition a citable read needs and it requires a review that is an owner act, so
this plan records the non-granting disposition and leaves `rights-cleared` at 1. `refused` was not
written either: it means never read, and it would close a candidate the list keeps open.

### The three places, and the two whole-file overlays

- `data/expected/rights.ids` gains the nine lines, sorted, with a dated header sentence naming this
  plan. The file stays a membership baseline in both directions.
- `docs/RIGHTS.md` gains `## The closed source list (2026-11-27)`, after the existing table and before
  `## The refs/ cache`: the read rule in prose, the join in one sentence, and one table row per
  candidate with the `item` phrase verbatim in the first column.
- The toy tree: `tools/check/controls/_good/tree/data/rights/toy-candidate.json`
  (`owner-local-only`, `source: SRC-gi-1980-catalog`, `taken: nothing`, `tokens: []`), its line in the
  toy `data/expected/rights.ids`, and its phrase in the toy `docs/RIGHTS.md` — all three in the same
  commit, because the toy tree must stay satisfiable or the positive run and all 409 controls go red.
- `tools/check/controls/rights-ledger/overlay/data/expected/rights.ids` gains the `toy-candidate`
  line and `overlay/docs/RIGHTS.md` gains the phrase. Both are whole-file replacements, so without
  them that control would print a `rights-id-missing` and a `rights-doc-row` its six `EXPECT` lines do
  not name. Its `EXPECT` and `FORBID` sets were **not** edited: all six findings still fire, and the
  seventh does not.

### Measured at this commit

```
-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1
candidates=9 rights=20
every candidate has a rights row
every candidate has a line and an empty token array
control ok   rights-ledger
control ok   _good/manifests
controls=408/408
```

`rights` moved 11 → **20** (`11 + 9`), `rights-cleared` stayed **1**, `rights-pinned` stayed **4/4**
(the nine rows contribute no token to `rights_rows`, so the naming limb's refused set is unmoved and no
pin went stale), `tracked` 2911 → 2921, `scanned` 712 → 721.

## Task 2: the four-token join, the class-coverage count, the mapping table and the two prose corrections

Commit `86de2d4`.

### The join, in both directions, in `sources-ledger.cmake`

The row grammar, the token audit, the inventory parity and the `docs/RIGHTS.md` row stay in
`rights-lib.cmake`. The join reads two cells — `disposition` and `source` — out of a row that the
`manifests` step has already judged, so one defect is never reported by two steps.

| Direction | Condition | Token |
|---|---|---|
| forward | the slug is on no line of `data/expected/rights.ids` | `source-ledger-rights-missing: <slug>` |
| forward | the row is absent, or its `disposition` is neither `cleared` nor `owner-local-only` | `source-ledger-rights-not-clearable: <slug>` |
| forward | the row's `source` is not the candidate's own `src_id`; a candidate carrying `-` matches only a null source | `source-ledger-rights-source-mismatch: <slug>` |
| reverse | a `data/rights/` row whose `source` is a document the closed list owns, while the row's own slug is on no line of that list | `source-ledger-rights-orphan: <slug>` |

Rows are read with `string(JSON)` and never with a shell `sed` over JSON. The reverse direction
enumerates `data/rights/*.json` from the tree rather than from `FILELIST`, because the control overlays
plant rows in a copied tree and the question is about the rows that exist there. It cannot fire on the
eleven pre-existing rows: `libretro-abi` is the only one with a non-null `source` and its id is no
candidate's.

### The counts

```
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 sources-selftest=5/5
```

`rights-joined=<n>` counts the candidates that walk all three forward limbs: **9**. `classes-covered`
counts the classes in `data/expected/source-classes.ids` that hold at least one candidate row **and**
at least one joined rights row: **5/6**, with the sixth reported by name on its own informational line
and its two counts. Both are arithmetic over `data/sources/candidates.json`, the frozen list and the
rights ledger. Neither is a failure: a shortfall is kill condition K1, a reported terminal state, and
the decision belongs to 21-03. `ledger-vocab=7/7` is the mapping table's own count.

### `docs/stic/source-ledger.md`

New page, six sections in the plan's order: what the ledger is and where its two files are (with the
four join tokens in a table); `## Disposition words`; `## The read rule`; `## The classes`;
`## The freeze`; `## What this ledger does not decide`. The mapping table carries exactly the seven
pairs the delegated decision fixes, in the grammar `<word>: <admissibility>[ + <read_disposition>]`:

```
refused-tier: inadmissible-tier
refused-project-own: not-a-document
refused-rights: inadmissible-rights
not-held: unreachable + not-held
held-unread: admissible + not-held
read-partial: admissible + read-allowed-local-cache
read-decides: admissible + read-allowed-local-cache
```

The block is machine-read: the limb finds `## Disposition words`, reads to the next `## ` heading,
matches each line against the grammar, and requires all seven words (`source-ledger-vocab: <word>`) with
each pair's values inside the two stored vocabularies (`source-ledger-vocab-pair: <word>`). A missing
page is `source-ledger-vocab-missing: <path>`. The toy copy at
`tools/check/controls/_good/tree/docs/stic/source-ledger.md` carries the same seven words, because the
step reads the page on the toy tree too.

The read rule the page states is the rule the join enforces: a `cleared` row admits a citable read, an
`owner-local-only` row admits a local read only, a `refused` row admits no read at all; and no candidate
carries `cleared` at the form commit because a rights review is an owner act, stated as a precondition
for Phase 22 rather than as a decision this phase makes.

### The stand-in

New control `tools/check/controls/source-ledger-rights/` (controls 408 → **409**), registered in
`data/expected/controls/source-ledger.ids`:

| File | Content |
|---|---|
| `CHECK` | `sources` |
| `EXPECT` | `FAIL source-ledger-rights-missing: toy-norights-candidate`, `FAIL source-ledger-rights-not-clearable: toy-refused-candidate`, `FAIL source-ledger-rights-source-mismatch: toy-mismatch-candidate`, `FAIL source-ledger-rights-orphan: toy-orphan-rights` |
| `FORBID` | `source-ledger-id-missing`, `source-ledger-id-extra` |
| overlay | the toy ledger plus three candidates; the frozen list edited to match; rows for the second and third only; their two lines and the orphan's line in `overlay/data/expected/rights.ids`; their three phrases in `overlay/docs/RIGHTS.md`; **both** pin lines re-taken over the overlay's own bytes |

`toy-refused-candidate` carries `disposition: refused`; `toy-mismatch-candidate` carries
`owner-local-only` with `source: SRC-bsr-2609` while its candidate cites `SRC-gi-1980-catalog`; the
orphan needs no ledger edit and no re-pin at all, because neither pinned file is touched. One directory
carries four reasons because a control directory is priced at 0.31 hosted cpu-s and four directories
would cost 1.24 against the phase's 1.425 line.

### The fifth in-step case

`ledger-vocab-missing` appended to `data/expected/sources-selftests.ids` and its toy copy, implemented
in `sources.sh`'s `run_case`: the scratch tree now also writes `docs/stic/source-ledger.md`, and the case
deletes the `read-decides:` line and requires `-- FAIL source-ledger-vocab: read-decides`. The step
reads `sources-selftest=5/5`. It rides the inventory 21-01 already paid 0.05 for, so it adds nothing to
the price.

**The scratch tree also gained a rights row, its inventory line and the page**, because the join this
task adds is the first limb that reads `data/rights/`: with no row, `ledger-good` would refuse
`source-ledger-rights-missing: scratch-candidate` on a tree the harness itself built. The scratch
candidate's identity was fixed here as the plan directs — slug `scratch-candidate`, `src_id`
`SRC-scratch-candidate` (the here-documents previously said `self-candidate`/`SRC-self-candidate`), so
the names 21-03 Task 1 (5b) carries forward are the names fixed here. The row is `owner-local-only`
(which the forward limb accepts) and its slug **is** the candidate's slug, so the reverse limb prints no
orphan for it: both directions are quiet on the constructed correct example.

### Liveness of the new case (lesson 34, I7)

A throwaway copy of `sources.sh` whose `ledger-vocab-missing` mutation copies the page instead of
deleting a word printed

```
-- FAIL sources-selftest-ledger-vocab-missing: the mutated tree still passed (ledger rc=0 records rc=0)
```

and exited 1. The copy and its temp tree were removed. The real tree prints `sources-selftest=5/5`.

### The two prose corrections

**(7) `docs/RIGHTS.md`'s naming scope.** The sentence said "four scopes" while listing three prefixes,
and "six pinned operator pages" where `rights_scan_naming` has seven. It now names the four path
prefixes the code enforces — `core/src/`, `runner/`, `tools/` (control overlays still exempt) and
`host/` — and seven pinned operator pages, the six it already named plus `docs/handoffs.md`. The
sentence keeps its shape and its remark that the page list is written in the check and not a directory
glob. It spells no refused or owner-local token, and the `files` step still passes on the page
(`-- files pass tracked=2934 binaries-listed=0 rights-pinned=4/4`).

**(8) `tools/check/rights-lib.cmake`'s stale count.** Recomputed **before** the edit with this plan's
own verify command, which extracts the `tokens` array of every row whose disposition is `refused` or
`owner-local-only` and counts the distinct values:

```
refused-and-owner-local tokens: 18
```

The comment above the `host/` prefix now reads `0 hits for all 18 refused and owner-local tokens`, and
the two physical lines it was wrapped across were **rejoined onto one line in the same edit**, because
the acceptance check is a fixed-string `grep -F` on the whole phrase and a correction that kept the wrap
would leave the literal split across a newline. Comment only: no code line, no token and no finding
changed, and no record here quotes the old number.

### Measured at this commit

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 sources-selftest=5/5
classes-covered=5/6
ledger-vocab=7/7
7
four tokens named and all four fired
scope sentence corrected
-- files pass tracked=2934 binaries-listed=0 rights-pinned=4/4
-- text pass docs=66 claim-refs=27
controls=409/409
```

## Both `gate: PASS` lines, verbatim

### End of Task 1 (commit `acfd41f`)

`sh tools/gate.sh` and `dash tools/gate.sh` last lines, compared with `cmp`: **identical**.

```
gate: PASS steps=38/38 controls=408/408 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=721 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2921 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2921 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2921 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

### End of Task 2 (commit `86de2d4`)

`sh tools/gate.sh` and `dash tools/gate.sh` last lines, compared with `cmp`: **identical**.

```
gate: PASS steps=38/38 controls=409/409 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=722 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2934 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=65 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2934 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2934 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 sources-selftest=5/5 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=66 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Measured wall time: `sh` 69s, `dash` 73s, on a loaded laptop. Both shells were run again after the
metadata commit that carries this record and printed the same line, so the record's own commit does
not disturb the gate.

## Control totals

`sh tools/check/run-controls.sh`: **`controls=408/408`** at Task 1 and **`controls=409/409`** at Task 2,
both exit 0, with **zero** `-- FAIL` lines in either run (`grep -c FAIL` is 0). The positive run prints
`control ok   _good/manifests` and `control ok   _good/sources`; the ledger stand-ins print
`control ok   rights-ledger`, `control ok   source-ledger-drift`, `control ok   source-ledger-freeze-ids`,
`control ok   source-ledger-independence` and the new `control ok   source-ledger-rights`. No other
control changed verdict. The tree gained exactly one control directory (408 → 409), registered in
`data/expected/controls/source-ledger.ids`.

## Measured before and after, for every count the plan predicted

"Before" is this plan's start commit `f0a0f3c`, read off the gate line measured **this session** before
the first edit. "After" is read off the Task 2 gate line, also this session.

| Token | Before | After | Moved | Where it comes from |
|---|---|---|---|---|
| `rights` | 11 | **20** | **+9** | row count of `data/expected/rights.ids` (`11 + n`, `n = 9`) |
| `rights-cleared` | 1 | 1 | no | `"cleared"` occurrences over `data/rights/*.json` |
| `rights-pinned` | 4/4 | 4/4 | no | `data/expected/rights-pinned.ids` row count; every candidate row has `tokens: []` |
| `rights-joined` | absent | **9** | new | the ledger's pass line; the candidates that walk all three forward limbs |
| `classes-covered` | absent | **5/6** | new | classes holding both a candidate row and a joined rights row |
| `ledger-vocab` | absent | **7/7** | new | the seven words found in the mapping table |
| `sources-selftest` | 4/4 | **5/5** | **+1** | `data/expected/sources-selftests.ids`, 5 lines |
| `controls` | 408/408 | **409/409** | **+1** | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| `ledger-freeze` | 2/2 | 2/2 | no | no pinned ledger file changed in this plan |
| `docs` | 65 | **66** | **+1** | one new page: `docs/stic/source-ledger.md` |
| `doc-files` | 64 | **65** | **+1** | the same page, counted by the docs limb |
| `sources` | 17 | 17 | no | `data/expected/sources.ids`; this plan adds no registry row |
| `sources-candidates` | 9 | 9 | no | `data/sources/candidates.json`; this plan adds no candidate |
| `admissible` | 2 | 2 | no | `admissibility == admissible` over the same file |
| `tracked` | 2911 | **2934** | **+23** | `git ls-files \| wc -l`, measured, never quoted |
| `steps` | 38 | 38 | no | `tools/check/steps/*.sh` |
| `faults` | 238/238 | 238/238 | no | the fault inventories |
| `goldens` | 29 | 29 | no | `ls data/golden/ \| wc -l` |
| `prefix-files` | 11 | 11 | no | `data/expected/pkg-install-files.ids` |
| `handoffs` | 9 | 9 | no | `data/expected/handoffs.ids` |
| `claims` / `provisional` | 29 / 28 | 29 / 28 | no | `data/claims.json`; this plan mints nothing |
| `discrepancies` / `open` | 110 / 101 | 110 / 101 | no | `data/discrepancies.json` |
| `scanned` | 712 | **722** | **+10** | the text step's scan set: one new page plus the nine new `data/rights/` rows |

Every invariant the plan named is unmoved: `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
`handoffs=9`, `claims=29`, `provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`,
`discrepancies=110` with `open=101`. The only counts that grew are the ones the plan predicted —
`rights`, `rights-joined`, `classes-covered`, `ledger-vocab`, `sources-selftest`, `controls`, `docs`,
`doc-files` and the tracked-file count.

## K1 status

**K1 stands for one class:** `classes-covered=5/6`, with `-- source-classes-uncovered:
trade-press-teardown (candidates=0 rights=0)` printed by the step and no row fabricated to fill it; the
class vocabulary itself is intact and was neither widened nor narrowed, and this plan decides nothing
about the flip.

## Deviations

**1. Rule 3 — the frozen list holds nine candidates, not the plan's five-row floor.** The plan's
`files_modified` names five `data/rights/<slug>.json` files and its `<fails_when>` anticipates
`candidates=7 rights=18`; 21-01's bounded attempt named nine documents, so nine rows landed and the
measured pair is `candidates=9 rights=20`. The plan's own `<action>` authorises this ("five at the
floor, plus one for each row 21-01's acquisition attempt named or obtained") and its verify block is
written as `r = 11 + n` over the file, so the four rows beyond the floor are the plan's arithmetic and
not an extra file set.

**2. Rule 3 — `tools/check/controls/sources-no-files/MAKE` gained one line.** That control deletes every
`data/**/*.json` so its `sources-no-files` token fires; the new toy rights row is one more such file, so
without `delete data/rights/toy-candidate.json` the token stopped firing
(`-- FAIL control-token-missing: sources-no-files`). Measured and fixed in the same task.

**3. Rule 3 — `tools/check/controls/text-no-files/MAKE` and `glossary-no-files/MAKE` gained one line
each.** Both delete every `docs/**/*.md` so their own no-files token fires; the new page is one more, so
each gained `delete docs/stic/source-ledger.md`. Without it both printed
`-- FAIL control-token-missing` (`text-no-files`, `glossary-no-files`). Measured and fixed in the same
task.

**4. The scratch candidate was renamed `self-candidate`/`SRC-self-candidate` →
`scratch-candidate`/`SRC-scratch-candidate`.** The plan's Task 2 (6) fixes those names so that 21-03
Task 1 (5b) carries the same row forward; the here-documents inside `sources.sh` are the one file that
carries them.

**5. `source-ledger-rights-not-clearable` covers a missing row.** The plan's Task 2 (1) reads "the row
`data/rights/<slug>.json` must exist and its `disposition` must be `cleared` or `owner-local-only`
(`source-ledger-rights-not-clearable`)" — one token for both halves. Taking that literally means
`toy-norights-candidate` fires exactly one finding, the `-missing` token for its absent inventory line,
rather than two findings sharing a token.

**6. Rule 1 — the `text` step refused one claim word in the new page.** The first Task 2 gate run was
red: `-- FAIL text-claim-untagged: docs/stic/source-ledger.md:70`, `-- FAIL gate-step-failed: text`,
`gate: FAIL steps=37/38`. The word was `looks` in "wherever the naming limb looks", one of the ten
claim words `text.sh` refuses untagged. Rewritten as "searches" in the same task, after which
`-- text pass docs=66 claim-refs=27` and both shells are green. No separate commit: the defect was in
the uncommitted diff and never landed.

**7. The mapping table is a fenced block, not a markdown table.** The limb matches
`^<word>: <admissibility>[ + <read_disposition>]$` at the start of a line, and a `|`-delimited table row
starts with `|`. A fence keeps the grammar readable on the page and parseable by the limb, and the
`## Disposition words` heading and the next `## ` heading are the block's delimiters.

**8. ROADMAP bookkeeping, deferred by 21-01, is taken here.** 21-01 recorded that its own plan checkbox
and the phase position were "left to the phase boundary". This commit ticks the `21-01-PLAN.md` and
`21-02-PLAN.md` boxes and moves the v0.5.0 progress row from `0/3` to `2/3`, which is a recomputed plan
count and not a phase position: the phase's status stays `Pending` and no phase criterion is asserted,
because criterion 2 is still short while K1 stands and 21-03 has not run. `.planning/STATE.md`'s
position and `.planning/state.json` are left untouched for the same reason and by the same standing
exec rule that left them alone at 21-01.

## Deferred items (out of scope, not fixed)

- **The `runner-process.inspect.neg.inspect-output-tree` race between the dev and release presets**
  recorded in `21-01-SUMMARY.md` is pre-existing and not this plan's. It did **not** appear in any of the
  six gate runs this session (two shells at the baseline, at Task 1 and at Task 2), so nothing was
  re-run to confirm it and nothing was fixed. It stays 21-01's recorded, deferred defect.
- **`rights-joined` counts a joined row, not a reviewable one.** A row that is `owner-local-only` joins
  and counts; whether the document may be cited is the read rule's question, answered per row in
  `docs/stic/source-ledger.md` and not by this count.

## Stub tracking and threat flags

No stub. Every limb added here reads a committed file, prints a count, and has a stand-in that fails for
its own stated reason; the one informational line the step prints (`source-classes-uncovered`) is a
measured terminal state, not a placeholder. No `TODO`, `FIXME`, "coming soon" or hardcoded empty value
flows to any output. No threat surface beyond the plan's `<threat_model>`: no endpoint, no auth path, no
new file access pattern at a trust boundary — the join's only new reads are `data/rights/`,
`data/expected/rights.ids` and `docs/stic/source-ledger.md`, all committed and all inside the tree.

## Rights before bytes, read literally (W11/W12)

No page of any candidate was opened, fetched, rendered or OCRed by this plan. `data/rights/` moved from
11 rows to 20 with **nine** new rows, every one `owner-local-only`, `taken: nothing`, `tokens: []`;
`rights-cleared` is still 1 and `rights-pinned` is still 4/4. No page text, page image, scan, OCR dump
or quotation was committed anywhere, including in `.planning/`. The rows land before Phase 22's first
read, which is what `W12.1` asks; the ancestry relation against the form commit is 21-03's verify
block's to prove, because the form commit does not exist yet.

## Exit statement (W14.2, literal form)

exit B — the list is closed, nothing was decided

`claims=29` and `provisional=28` are the Exit B pair from W14.1; this plan minted no claim, decided no
field and left `ORACLE-01` `Pending`, so the ten `important-gates` rows and the requirement flip stay in
21-03.

## Self-Check: PASSED

- Files present: the nine `data/rights/<slug>.json` rows, `docs/stic/source-ledger.md`, the toy page and
  toy row, the `source-ledger-rights` control's nine files.
- Every commit of this plan is an ancestor of `HEAD`, each checked with
  `git merge-base --is-ancestor <sha> HEAD`: `acfd41f` (Task 1), `86de2d4` (Task 2) and the metadata
  commit below — three commits, the `git rev-list --count plan_head_before..HEAD` value recorded in the
  frontmatter.
- `git ls-files | grep -E '(^|/)refs/'` is empty and no rights-bearing extension is tracked.

## PLAN COMPLETE

**Counts that moved:** `rights` 11 → 20, `controls` 408 → 409, `docs` 65 → 66, `doc-files` 64 → 65,
`sources-selftest` 4/4 → 5/5, plus the new `rights-joined=9`, `classes-covered=5/6` and
`ledger-vocab=7/7`; `tracked` 2911 → 2934. Unmoved: `steps=38`, `faults=238`, `goldens=29`,
`prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`,
`ledger-freeze=2/2`, `sources=17`, `sources-candidates=9`, `admissible=2`, `discrepancies=110 open=101`.
