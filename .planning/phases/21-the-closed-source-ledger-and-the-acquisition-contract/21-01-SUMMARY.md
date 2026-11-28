---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
plan: 01
subsystem: source-ledger
tags: [closed-ledger, frozen-list, class-vocabulary, deciding-tier-ceiling, two-file-pin, printed-count, toy-mirror, acquisition-attempt]
dependency-graph:
  requires: []
  provides: [closed-source-ledger, frozen-candidate-list, class-vocabulary, deciding-tier-ceiling, two-file-freeze-pin, admissible-count]
  affects: [21-02-rights-rows, 21-03-forms-and-corpus, 22-entry-gate-C4]
tech-stack:
  added: []
  patterns: [record-kind-plus-hook, in-step-selftest, committed-control-triple, content-addressed-freeze-pin]
key-files:
  created: [data/sources/candidates.json, data/expected/source-candidates.ids, data/expected/source-classes.ids, data/expected/source-deciding-tiers.ids, data/expected/source-ledger-freeze.ids, data/expected/sources-selftests.ids, tools/check/schema/source-candidates.txt, tools/check/kinds/source-candidates.cmake, tools/check/sources-ledger.cmake]
  modified: [tools/check/steps/sources.sh, data/sources.json, data/expected/sources.ids, data/expected/controls/source-ledger.ids, docs/stic/reference-notes.md, .planning/PROJECT.md, .planning/ROADMAP.md]
decisions:
  - D-64: the ledger stores two axes and W11.3's seven words are superseded for that field by an appended line
  - the freeze is content-addressed over both ledger files, with the ratio's denominator named in the script
  - a class with no candidate row is kill condition K1 and is recorded, never filled
metrics:
  duration: two sessions (2026-11-27)
  completed: 2026-11-27
  tasks: 4
  files-changed: 41
status: complete
commits: 5
plan_head_before: b3391d1263b4247a2c51bcd57d1cd1a8095c8fd0
actuals:
  tokens: 27075
  tasks: 4
  commits: 5
  note: tokens is chars/4 over the realized diff (108299 added characters, measured with git diff against plan_head_before plus the untracked files), on the same scale as estimate.tokens; the projection was 112000 and the realized diff is smaller because most of the plan's cost was search and reading rather than emitted text
---

# Phase 21 Plan 01: The Closed Source Ledger Summary

One-liner: the closed source ledger opened with one candidate through every layer, filled by a bounded
identity-only attempt to nine rows across five of six classes, frozen under a two-file recomputed pin
and a printed `admissible` count, with K1 recorded for `trade-press-teardown` rather than filled.

## Baselines

start-commit: b3391d1263b4247a2c51bcd57d1cd1a8095c8fd0

Measured at `start-commit` before the first edit of this plan, each count read from the file that
produces it:

| Count | Value | Read from |
|---|---|---|
| gate steps | 38 | `ls tools/check/steps/*.sh \| wc -l` |
| control directories (excluding `_good`) | 405 | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| rights ledger rows | 11 | `awk '!/^#/ && NF' data/expected/rights.ids \| wc -l` |
| registry ids | 13 | `awk '!/^#/ && NF' data/expected/sources.ids \| wc -l` |

The first gate run **at `start-commit` was red**, `gate: FAIL steps=36/38 controls=405/405`, with two
`-- FAIL` lines:

```
-- FAIL hygiene-home-path: .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-RESEARCH.md
-- FAIL gate-step-failed: hygiene
-- FAIL hygiene-history-home-path: 616a0c15d4
-- FAIL gate-step-failed: hygiene-history
```

Both are one defect: the phase research record quoted an absolute home prefix in its own citation of
`.planning/REQUIREMENTS.md`. `hygiene-history` commits the FILELIST into a throwaway repository, so the
same literal also produced the history finding under that throwaway commit's short sha. The fix is
commit `9b7fd1a` (a Rule 3 deviation, recorded below), after which the baseline gate line is:

```
gate: PASS steps=38/38 controls=405/405 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=710 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2891 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2891 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2891 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=13 refs-verified=3/4 sources-candidates=1 admissible=1 ledger-ids=1/1 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`refs-verified=3/4` at the baseline: three of the four `capture: hashed` registry rows have a cached
copy under the gitignored `refs/` on this host, and `kinds/source.cmake` verifies a copy only when one
is present.

## Task 1 (tracer): one candidate row through the record kind, the step limb and the printed count

Commit `28491ff`. The thinnest slice that touches every layer the phase modifies, on the real tree and
on the toy tree in the same commit:

- `data/expected/source-classes.ids` — the six frozen classes, exactly six and no seventh.
- `data/expected/source-deciding-tiers.ids` — the ceiling as a file (`tier1-primary-doc`,
  `tier2-first-party-adjacent`, `tier3-service-hw`), because `data/tiers.json`'s `where_allowed` for
  `tier4-community` cannot express D-60's ceiling.
- `data/sources/candidates.json` with one row (`gi-1980-catalog`), `data/expected/source-candidates.ids`
  with its one three-column line, and `data/expected/sources-selftests.ids` with the four case names.
- `tools/check/schema/source-candidates.txt` (seven keys, no `inventory` line) and
  `tools/check/kinds/source-candidates.cmake` (class membership and the hashed-at-a-deciding-tier rule,
  with the registry read once into global properties).
- `tools/check/sources-ledger.cmake` (two directions plus the three empty guards) and the merged
  `tools/check/steps/sources.sh` limb, one pass line, one exit before the `printf`.
- The toy mirror (`_good/tree` ledger, ids, classes, two-line ceiling, selftest inventory) and the
  `sources-no-files` control's `MAKE`, so the 405 controls stayed meaningful.

Measured at that commit: `sources-candidates=1 admissible=1`, `control ok   _good/sources`,
`controls=405/405`.

## Task 2: the rest of the ledger, the bounded acquisition attempt, the registry rows and the drift stand-in

### The acquisition attempt

Bounded, recorded, owner-local and outside CI. Every attempt used **one** programmatic endpoint class —
the archive.org advanced-search JSON API, `https://archive.org/advancedsearch.php` with
`output=json` and `fl[]=identifier&fl[]=title&fl[]=year` — and **no page of any candidate was opened,
fetched, rendered or OCRed**. A search response that returns an identifier and a title is an identity
lookup; a URL recorded as an identity is not a page read. All attempts ran on 2026-11-27 from this host.

| # | Class attempted | Endpoint and query | Result |
|---|---|---|---|
| Q1 | `datasheet` | `q=AY-3-8910 AND mediatype:texts` | 11 items; names the AY-3-8910 data-book items already recorded by the previous run |
| Q2 | `datasheet` | `q=title:(programmable sound generator)` | 3 items, all PSG data manuals; nothing new |
| Q3 | `datasheet` | `q=AY-3-8910 AND (application OR manual)` | 10 items; nothing new |
| Q4 | `trade-press-teardown` | `q=intellivision AND mediatype:texts` | 442 items; a census, no teardown identity in it |
| Q5 | `application-note` | `q=title:(application manual) AND (sound OR generator)` | 9 items, none GI and none game-related |
| Q6 | `trade-press-teardown` | `q=intellivision AND (teardown OR disassembly OR "service clinic")` | 1 item, `tomasparks-watched.201910`, a 2019 watch log — not a document of this class |
| Q7 | `trade-press-teardown` | `q=title:("electronic servicing") AND intellivision` | 0 |
| Q8 | `trade-press-teardown` | `q=title:(electronic games) AND mediatype:texts` | 268 items; the consumer magazine run, no teardown identity |
| Q9 | `trade-press-teardown` | `q=intellivision AND mediatype:texts AND collection:magazine_rack` | 80 items; issues that mention the console, none named as a teardown |
| Q10 | `trade-press-teardown` | `q=title:(radio electronics) AND intellivision` | 0 |
| Q11 | `application-note` | `q=AY-3-8910 AND (note OR notes) AND mediatype:texts` | 1 item, a 1981 book on TV game computers |
| Q12 | `trade-press-teardown` | `q=intellivision AND (schematic OR "block diagram") AND mediatype:texts` | 4 items: three Mattel internal drawings and one third-party service manual — `service-manual` material, not trade press |
| Q13 | `service-manual` | `q=title:(service manual) AND intellivision` | 4 items; the Intellivoice, Intellivision II, Keyboard Component and Subassembly manuals |
| Q14 | `application-note` | `q="application note" AND "general instrument"` | 3 items, **including** `genera-2` = `General Instrument - App Note AN-0505 Rev C - Code-To-Speech Chip Set - SP0256A-AL2 CTS256A-AL2` and its bitsavers sibling `bitsavers_gispeechGe05DCTS256AAL2CodetoSpeechChipset10Dec198_3565008` (AN-0505D) |
| Q15 | `trade-press-teardown` | `q="service clinic" AND intellivision` | 0 |
| Q16 | `trade-press-teardown` | `q=title:(electronic servicing)` | 141 items, a 1958–1966 servicing-magazine run; nothing about this console |
| Q17 | `trade-press-teardown` | `q=title:(teardown) AND mediatype:texts` | 13 items; no game console among them |
| Q18 | `trade-press-teardown` | `q=title:(disassembly) AND mediatype:texts AND (video OR game OR console)` | 2 items, neither relevant |
| Q19 | `trade-press-teardown` | `q="electronic games" AND intellivision AND mediatype:texts` | 8 items: magazine issues and Mattel catalogs, none named as a teardown |
| Q20 | (STIC datasheet lead) | `q="AY-3-8900" AND mediatype:texts` | 0 |
| Q21 | (STIC lead) | `q=intellivision AND STIC AND mediatype:texts` | 0 |
| Q22 | `trade-press-teardown` | `q=title:(popular science) AND intellivision` | 0 |
| Q23 | `trade-press-teardown` | `q=title:(video games) AND intellivision AND mediatype:texts` | 12 items; books and club newsletters |
| Q24 | `trade-press-teardown` | `q=title:(intellivision) AND mediatype:texts`, `rows=200`, titles filtered for `inside\|technical\|hardware\|service\|schematic\|repair\|tear\|apart\|magazine\|review\|electronics\|digest\|journal\|column` | 205 found, 200 returned; 4 technical titles, all service manuals |
| Q25 | `application-note` + `datasheet` | `q=identifier:bitsavers_gi*` | 56 GI vendor documents; **names** AN-0505D (used below) and two GI Applications Manuals |
| Q26 | `trade-press-teardown` | `q=intellivision AND (teardown OR "took it apart" OR cutaway OR "look inside")` | 2 items, neither a teardown of this console |

**Named: `application-note`.** `bitsavers_gispeechGe05DCTS256AAL2CodetoSpeechChipset10Dec198_3565008`,
title `gi :: speech :: General Instrument - AN-0505D - CTS256A-AL2 Code-to-Speech Chipset - 10Dec1986`,
identity URL `https://archive.org/details/bitsavers_gispeechGe05DCTS256AAL2CodetoSpeechChipset10Dec198_3565008`.
The title itself carries the application-note number (`AN-0505D`), which is what makes it a member of
this class rather than a datasheet. Bytes were not obtained: `capture: reference-only` with nulls in
the registry, `admissibility: unreachable` and `read_disposition: not-held` on the ledger row,
`taken: nothing`.

**Kill condition K1 — `trade-press-teardown` has no candidate row.** Eighteen attempts (Q4, Q6–Q10, Q12,
Q15–Q19, Q22–Q24, Q26–Q28) across the archive.org advanced-search endpoint produced no document whose
identity names it as a trade-press teardown of the Intellivision. The nearest hits are magazine issues
that merely mention the console (`electronic-games-1982-07`, the `magazine_rack` run) and Mattel's own
catalogues; naming one of those as a `trade-press-teardown` candidate would be a classification the
identity does not support, so no row was written. **K1 stands for one class: `classes-covered=5/6`.**

**Identity corroboration, not a read.** Q25's GI data-book identifiers `bitsavers_gidataBooknicsDataCatalog_41975851`
and `bitsavers_gidataBooknicsDataCatalog_36703971` carry digit strings identical to the `size_bytes` of
`SRC-gi-1980-catalog` (41975851) and `SRC-gi-1982-catalog` (36703971) in `data/sources.json`. That is an
independent identity check that the two registered, hashed catalogues are those archive.org items. No
file was fetched to make it.

### The ledger and the registry rows

`data/sources/candidates.json` now holds **9** rows, each exactly seven keys, sorted by id:
`ay-3-8910-datasheet`, `gi-1980-catalog`, `gi-1982-catalog`, `gi-an-0505d-speech-chipset`,
`gi-ay8910-manual`, `ifixit-2609-service-manual`, `mattel-2609-subassembly-service-1978`,
`mattel-patent-graphics-de3248224`, `tilton-intv-pinouts`. Classes: `datasheet` 4, `service-manual` 2,
`patent` 1, `part-number-cross-reference` 1, `application-note` 1, `trade-press-teardown` 0.
Admissibility: `admissible` 2 (the two GI catalogs, both already `capture: hashed` at
`tier1-primary-doc` with a `refs/` path), `unreachable` 6, `inadmissible-tier` 1
(`tilton-intv-pinouts`, `read-refused`). `data/expected/source-candidates.ids` holds the same nine lines,
sorted, with `candidates=9`.

`data/sources.json` gained four `capture: reference-only` rows, every hash field `null`, `pages: null`,
`local_path: null`, `rights: "unknown"` and a note that says why it is not hashed:
`SRC-mattel-patent-graphics-de3248224` (`tier1-primary-doc`, named through the Google Patents search
endpoint), `SRC-ay-3-8910-datasheet` (`tier1-primary-doc`), `SRC-mattel-2609-subassembly-service-1978`
(`tier3-service-hw`) and `SRC-gi-an-0505d-speech-chipset` (`tier1-primary-doc`). Their four lines are in
`data/expected/sources.ids`. No `cleared` row exists anywhere and no page text, image, scan or excerpt
entered any tracked path.

### The stand-in

New control `tools/check/controls/source-ledger-drift/`: `CHECK` reads `sources`; `EXPECT` carries
`FAIL source-ledger-id-missing: toy-candidate` and `FAIL source-ledger-id-extra: toy-extra-candidate`;
`FORBID` carries `source-ledger-freeze-stale: data/expected/source-candidates.ids` (the widened rule a
checker that re-pinned from the mutated tree would print for the list the overlay never touched); and
one overlay replaces the toy ledger with a file holding only `toy-extra-candidate`, which both removes
`toy-candidate` and adds a row. The frozen list is untouched, which is the point. Registered in the new
`data/expected/controls/source-ledger.ids`.

### The decision row

`D-64` appended to `.planning/PROJECT.md`'s register in the D-59–D-63 row shape, with its reversal
evidence, marked a delegated decision under `.planning/AUTONOMY.md` §1, and its matching row added to
`.planning/ROADMAP.md`'s decision table.

### Measured at this commit

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9
control ok   source-ledger-drift
controls=406/406
gate: PASS steps=38/38 controls=406/406 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=711 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2897 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2897 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2897 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`sources=17` is `13 + m` with `m = 4`; `sources-candidates=9` is `5 + m` with `m = 4`; `admissible=2` is
`2 + j` with `j = 0` (no obtained row was hashed at a deciding tier, because no bytes were obtained).
`refs-verified=3/4` is unmoved: the denominator counts `capture: hashed` rows only, and none was added.

## Task 3: the two-file freeze pin, its two stand-ins, and the empty guards proved on a constructed tree

### The pin over both ledger files

`data/expected/source-ledger-freeze.ids` holds two `<path> <sha256>` lines, taken with
`cmake -E sha256sum` **after** Task 2's last edit to each file:

```
data/sources/candidates.json 0d98dd765aeee46575ba99d74d914b91ed2d90ae4e03aaa06fc2d6bc6a307ee1
data/expected/source-candidates.ids 8353395053dc76126c0a54abbf1381e8e5db6529af8fdaaa9db7ba917eb6d5e1
```

`sources-ledger.cmake` recomputes both with `cmake -E sha256sum`, takes the leading hex run (the tool
prints `<hex>  <path>`, two spaces), and refuses by name: `source-ledger-freeze-missing: <path>` for an
absent, empty or line-less pin file, and `source-ledger-freeze-stale: <path>` for a digest that does not
match, a required file that is missing (`(missing)`), a hash that fails (`(hash failed)`), or a required
path with no pin line at all (`(no pin line)`). The stat is `ledger-freeze=<matched>/<required>` with the
**denominator named in the script** (`data/sources/candidates.json`,
`data/expected/source-candidates.ids`; 21-03 widens it with the forms file) and the numerator counted
only where a recomputed digest matched, so a deleted pin line reads `1/2` and not `1/1`.

The toy tree carries its own pin over its own bytes, with the same two-path denominator.

### The two stand-ins, one per pinned file

| control | overlay edits | `EXPECT` | `FORBID` |
|---|---|---|---|
| `source-ledger-drift` | the **record** (`data/sources/candidates.json`: toy row removed, `toy-extra-candidate` added) | `source-ledger-id-missing: toy-candidate`, `source-ledger-id-extra: toy-extra-candidate`, `source-ledger-freeze-stale: data/sources/candidates.json` | `source-ledger-freeze-stale: data/expected/source-candidates.ids` |
| `source-ledger-freeze-ids` | the **frozen list only** (`data/expected/source-candidates.ids`: the header's `candidates=1.` becomes `candidates=2.`, data lines untouched) | `source-ledger-freeze-stale: data/expected/source-candidates.ids` | `source-ledger-freeze-stale: data/sources/candidates.json`, `source-ledger-id-extra` |

One overlay can carry three findings because one step run gives three independent reasons; the two
pinned files cannot share one overlay, because the ids-only overlay is exactly the case the record
overlay cannot reach (the id set is unchanged and the record is pristine, so the pin is the only reason
the limb refuses). Controls: 406 → 407.

### The in-step selftest: one correct construction and three mutations

`sources.sh` reads `data/expected/sources-selftests.ids`, refuses a name it does not implement
(`sources-selftest-missing: <name>`), and prints `sources-selftest=<ok>/<total>` on its pass line. Each
case builds a synthetic minimal tree from here-documents inside the step — `data/sources.json` with one
`capture: hashed` tier-1 row, the ledger, the frozen list, the six-class vocabulary, the deciding-tier
ceiling and a pin re-taken over that case's own bytes — and runs **only** `sources-ledger.cmake` and
`records.cmake` on it, never the step itself.

| case | construction | required outcome |
|---|---|---|
| `ledger-good` | the tree as built | `sources-ledger` and `records` both exit 0 and a `-- sources-ledger pass ` line is printed |
| `ledger-empty-ids` | the frozen list emptied | non-zero exit **and** `-- FAIL source-ledger-empty: data/expected/source-candidates.ids` |
| `ledger-empty-classes` | the class vocabulary emptied | non-zero exit **and** `-- FAIL source-ledger-empty: data/expected/source-classes.ids` |
| `ledger-class-unknown` | one row with `class: not-a-class` plus its ids line | non-zero exit **and** `-- FAIL source-candidates-unknown-class:` |

**Liveness proved twice, on throwaway copies of the step (lesson 34).** A copy whose `ledger-empty-ids`
case expected `-- FAIL source-ledger-nope: x` printed
`-- FAIL sources-selftest-ledger-empty-ids: expected '-- FAIL source-ledger-nope: x' and it did not appear`
and exited 1; a copy whose `ledger-empty-classes` mutation no longer emptied the vocabulary printed
`-- FAIL sources-selftest-ledger-empty-classes: the mutated tree still passed (ledger rc=0 records rc=0)`
and exited 1. Both copies were removed. The real tree prints `sources-selftest=4/4`.

### Measured at this commit

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4
control ok   _good/sources
control ok   source-ledger-drift
control ok   source-ledger-freeze-ids
controls=407/407
```

Both shells end on the same line (compared with `cmp`):

```
gate: PASS steps=38/38 controls=407/407 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=712 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2903 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2903 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2903 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

### Deviation (W1), one sentence

The frozen list's header carries `candidates=<n>` and not the form-commit sha, because a commit cannot
name itself; the sha is written afterwards into `docs/stic/source-ledger.md`, this pin file's header
(`form-commit=<sha>`) and `21-03-SUMMARY.md`, and the freeze stays content-addressed either way.

### One extra stat, recorded

The limb also prints `ledger-ids=<ledger rows>/<frozen lines>`, which the plan's predicted pass line
does not name. It is a diagnostic for the two-direction equality, no `<verify>` depends on it, and it is
kept rather than removed because the tracer commit already printed it and the number is the size of the
comparison the limb performs.

## Task 4: the deciding-source refusals, their stand-in, and the appended record of the attempt

### The refusals, in the plan's order

`tools/check/kinds/source-candidates.cmake` now refuses, per `admissible` row, in this order so the
token that fires is the intended one:

| # | Rule | Token |
|---|---|---|
| 2a | the `src_id` is shaped like a project path (`^(docs\|data\|core\|runner\|tests\|tools\|cmake)/`, row c1 verbatim) | `source-ledger-project-own: <id>` — the row is skipped from the registry lookups |
| 2b | the `src_id` resolves nowhere in `data/sources.json` | `source-ledger-src-unresolved: <id>` |
| 2c | `capture`/digest/`local_path` are not `hashed` + 64-hex + `refs/` | `source-candidates-unhashed: <id>/<src>` |
| 2d | the registry's `authority_tier` is not in `data/expected/source-deciding-tiers.ids` | `source-ledger-tier: <id>/<tier>` |
| finish | a ceiling line the authority-tag vocabulary does not hold | `source-ledger-tier-vocab: <tier>` |

The tier, the capture, the digest and the `local_path` are read from the registry and never from the
candidate row, so a row cannot declare its own authority. The ceiling and the tag vocabulary are each
read once into a global property, as `enum_ids` does.

### The stand-in, and what it actually emits

New control `tools/check/controls/source-ledger-independence/`: `CHECK` reads `sources`; `EXPECT` names
the three meaning tokens; `FORBID` names `source-candidates-unhashed: toy-tier-candidate` (the
specificity guard: the planted tier row *is* hashed, so a checker that refused it for the digest is
caught by name), `source-ledger-freeze-stale` and `source-ledger-tier-vocab`. Its overlay holds the toy
ledger plus three `admissible` rows (`toy-project-candidate` with `src_id: docs/stic/reference-notes.md`,
`toy-tier-candidate` with `SRC-toy-unknown`, `toy-unresolved-candidate` with `SRC-toy-absent`), the
frozen list edited to match, `overlay/data/sources.json` gaining one `capture: hashed` 64-hex row
`SRC-toy-unknown` at `authority_tier: unknown-default-chosen`, `overlay/data/expected/sources.ids`
gaining its line (the kind's inventory is exact in both directions), and
`overlay/data/expected/source-ledger-freeze.ids` with **both** lines re-taken over the overlay's own
bytes so the freeze stays quiet (A3).

The tier is planted at `unknown-default-chosen` on purpose (W6): that tag is in the toy
`source-authority-tags.ids` and in `_good/tree/data/tiers.json`, so no vocabulary finding can fire, and
it is not one of the toy deciding tiers, so `source-ledger-tier` is the only reason for that refusal.

**Measured by driving the step on the overlay tree this session** (copy of `_good/tree`, overlay
applied, `ROOT`/`FILELIST`/`CHECK_DIR`/`IVS_GATE_DIR` set, exit 1):

```
-- FAIL source-candidates-format: toy-project-candidate/src_id
-- FAIL source-candidates-format: toy-project-candidate/src_id
-- FAIL source-ledger-project-own: toy-project-candidate
-- FAIL source-ledger-tier: toy-tier-candidate/unknown-default-chosen
-- FAIL source-ledger-src-unresolved: toy-unresolved-candidate
-- FAIL source-unknown-ref: SRC-toy-absent
```

Three of these are the `EXPECT` lines and each fires for its stated reason; the freeze and the digest
tokens do not appear, which is what the `FORBID` file asserts. The three extras are recorded rather than
suppressed, and they are true positives of the planted rows:

- `source-candidates-format: …/src_id` twice — the schema carries two `src_id` rules (the general
  `match` and the `when admissibility=admissible` form), so a path-shaped value is refused once by each.
  The plan anticipates this: "the schema refuses the shape, the hook refuses the meaning".
- `source-unknown-ref: SRC-toy-absent` — the step's generic whole-token scan over `data/**/*.json`
  finds the unregistered id in the ledger too, which is the same defect from a second angle and is
  defence in depth, not a second mechanism competing for the reason.

### The appended section

`docs/stic/reference-notes.md` gained **one dated section at the end of the file**, after
`## Sources and method`: `## The closed source ledger (2026-11-27)`. It states that a closed candidate
list now exists at its path with its four companion files, that the ten page-reading verdict lines above
are the must-fail corpus and that six of them answer `no`, that no page of any candidate was opened by
this phase, the counts 9 and 2 with the file they are counted from, and that `trade-press-teardown` ends
with no row as kill condition K1. Measured with `git diff HEAD --numstat`: **24 added, 0 deleted** — the
verdict block, its ten lines and its two delimiters are untouched. The `text` step passes on it
(`-- text pass docs=65 claim-refs=27`), so none of the ten refused claim words is used untagged.

### Measured at this commit

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4
control ok   _good/sources
control ok   source-ledger-drift
control ok   source-ledger-freeze-ids
control ok   source-ledger-independence
controls=408/408
```

## The acquisition attempt: per class, and the final bounded attempt

Every attempt used programmatic search and identity endpoints only and **opened no page**. Task 2 ran 26
queries against the archive.org advanced-search JSON API and the Google Patents search endpoint; the
table above records each one. This session added **two** more, both against
`https://archive.org/advancedsearch.php` with `output=json` and
`fl[]=identifier&fl[]=title&fl[]=year`, on 2026-11-27, from this host:

| # | Class | Exact query | HTTP | Result |
|---|---|---|---|---|
| Q27 | `trade-press-teardown` | `q=title:("play meter" OR replay OR "vending times" OR "electronic servicing") AND intellivision`, `rows=20` | 200 | `numFound=0`, no document |
| Q28 | `trade-press-teardown` | `q=subject:(intellivision) AND mediatype:texts`, `rows=100` | 200 | `numFound=314`, 100 returned, one title-filtered hit: `19781101TechnicalMeeting`, title `1978-11-01 Technical Meeting, Parts List, and Notes`, year 1978 — a Mattel internal meeting record and parts list, not trade press and not a teardown article, so not a candidate of this class |

**Per class, final state** (all counted from `data/sources/candidates.json`):

| Class | Candidate rows | Outcome |
|---|---|---|
| `datasheet` | 4 (`gi-1980-catalog`, `gi-1982-catalog`, `ay-3-8910-datasheet`, `gi-ay8910-manual`) | named; the two catalogs already hashed and `admissible`, two `unreachable` |
| `service-manual` | 2 (`ifixit-2609-service-manual`, `mattel-2609-subassembly-service-1978`) | named, both `unreachable` |
| `patent` | 1 (`mattel-patent-graphics-de3248224`) | named through the Google Patents search endpoint, `unreachable` |
| `application-note` | 1 (`gi-an-0505d-speech-chipset`) | named by Q14/Q25 (title carries `AN-0505D`), `unreachable` |
| `part-number-cross-reference` | 1 (`tilton-intv-pinouts`) | already registered at `tier4-community`, `inadmissible-tier` / `read-refused` |
| `trade-press-teardown` | **0** | 18 attempts (Q4, Q6–Q10, Q12, Q15–Q19, Q22–Q24, Q26–Q28) over two endpoints named no document whose identity is a period trade-press teardown of this console |

**Per candidate, final state:** 9 rows, 7 keys each — `admissible` 2 (`gi-1980-catalog`,
`gi-1982-catalog`, both already `capture: hashed` with a 64-hex digest and a `refs/` path at
`tier1-primary-doc`), `unreachable` 6, `inadmissible-tier` 1. No row was invented, no title, identifier,
URL or page number was fabricated, and every `note` records the date and what was never done.

**`admissible=2`, `classes-covered=5/6`.**

## K1 status

**K1 has fired, on one clause and one class:** the class vocabulary names six classes before the search
and `trade-press-teardown` ends with **no** candidate row after the bounded attempt, so
`classes-covered=5/6`; the six-class vocabulary itself is intact and was not widened or narrowed to
avoid the finding, and no row was written to fill the class.

## Rights before bytes, read literally (W11/W12)

`W12`'s causing change is *any read of any page*; no page of any candidate was opened in Phase 21 at
all, no bytes were obtained in this plan, the four new registry rows are `capture: reference-only` with
every hash field `null`, `pages: null` and `local_path: null`, `rights: "unknown"`, no `cleared` row was
added anywhere (`data/rights/` is untouched: `git diff HEAD -- data/rights/` is empty), and the rights
row for every candidate lands in 21-02 before Phase 22's first read.

## Verification, every `<verify>` command in the plan, per task

Tasks 1–3 were verified at their own commits and their results are the ones printed below; the
file-level commands that are still valid on today's tree were **re-run this session** and are marked
`(re-run)`. Task 4 was verified entirely this session. `S` is the step-run prefix
`f=$(mktemp); git ls-files > "$f"; ROOT=. CHECK_DIR=tools/check FILELIST="$f"`; it is written out in
full in the first block and abbreviated as `$S` afterwards, and every block below was run as written
with `$S` expanded.

### Task 1 (commit `28491ff`)

```
$S sh tools/check/steps/sources.sh > /tmp/s2101t1.out 2>&1; rc=$?; rm -f "$f"; cat /tmp/s2101t1.out; exit $rc
grep -q -E '^-- sources pass .*sources-candidates=1 admissible=1' /tmp/s2101t1.out
sh tools/check/run-controls.sh > /tmp/c2101t1.out 2>&1; tail -1 /tmp/c2101t1.out; grep -q -x -F -e 'control ok   _good/sources' /tmp/c2101t1.out
for t in $(awk '!/^#/ && NF' tools/check/controls/_good/tree/data/expected/source-deciding-tiers.ids); do grep -q -x -F -e "$t" tools/check/controls/_good/tree/data/expected/source-authority-tags.ids || { echo "toy tier not in toy source-authority-tags.ids: $t"; exit 1; }; grep -q -F -e "\"$t\"" tools/check/controls/_good/tree/data/tiers.json || { echo "toy tier not in _good/tree/data/tiers.json: $t"; exit 1; }; done; echo "toy tier vocabulary holds every toy deciding tier"
[ "$(awk '!/^#/ && NF' data/expected/source-candidates.ids | wc -l | tr -d ' ')" -eq 1 ] && awk '!/^#/ && NF {print $1}' data/expected/source-candidates.ids | grep -q -x -F -e 'gi-1980-catalog' && [ "$(awk '!/^#/ && NF' data/expected/source-classes.ids | wc -l | tr -d ' ')" -eq 6 ]
sh tools/gate.sh > /tmp/g2101t1.out 2>&1; dash tools/gate.sh > /tmp/d2101t1.out 2>&1; tail -1 /tmp/g2101t1.out > /tmp/gl2101t1.txt; tail -1 /tmp/d2101t1.out > /tmp/dl2101t1.txt; cat /tmp/gl2101t1.txt; cmp /tmp/gl2101t1.txt /tmp/dl2101t1.txt && grep -q '^gate: PASS' /tmp/gl2101t1.txt
```

Result: **all pass at `28491ff`** — step exit 0 with `-- sources pass … sources-candidates=1
admissible=1`; `control ok   _good/sources`; `controls=405/405`; `gate: PASS steps=38/38
controls=405/405`. The toy-tier vocabulary command was **re-run this session** and prints `toy tier
vocabulary holds every toy deciding tier`. The `-eq 1` command is now stale by construction (Task 2
moved the list to nine lines) and its result stands as measured at the tracer commit.

### Task 2 (commit `1e3e635`)

```
$S sh tools/check/steps/sources.sh > /tmp/s2101t2.out 2>&1; rc=$?; rm -f "$f"; tail -3 /tmp/s2101t2.out; exit $rc
n=$(awk '!/^#/ && NF' data/expected/source-candidates.ids | wc -l | tr -d ' '); k=$(awk '!/^#/ && NF' data/expected/source-candidates.ids | awk '$3 == "admissible"' | wc -l | tr -d ' '); echo "candidates=$n admissible=$k"; [ "$n" -ge 5 ] && [ "$k" -ge 2 ] && grep -q "sources-candidates=$n admissible=$k" /tmp/s2101t2.out
sh tools/check/run-controls.sh > /tmp/c2101t2.out 2>&1; tail -1 /tmp/c2101t2.out; grep -q -x -F -e 'control ok   source-ledger-drift' /tmp/c2101t2.out && grep -q -F -e 'FAIL source-ledger-id-missing: toy-candidate' tools/check/controls/source-ledger-drift/EXPECT && grep -q -F -e 'FAIL source-ledger-id-extra: toy-extra-candidate' tools/check/controls/source-ledger-drift/EXPECT
for s in $(awk '!/^#/ && NF {print $2}' data/expected/source-candidates.ids); do [ "$s" = "-" ] || grep -q -x -F -e "$s" data/expected/sources.ids || { echo "candidate src not in sources.ids: $s"; exit 1; }; done; echo "every named src resolves"
sh tools/gate.sh > /tmp/g2101t2.out 2>&1; dash tools/gate.sh > /tmp/d2101t2.out 2>&1; tail -1 /tmp/g2101t2.out > /tmp/gl2101t2.txt; tail -1 /tmp/d2101t2.out > /tmp/dl2101t2.txt; cat /tmp/gl2101t2.txt; cmp /tmp/gl2101t2.txt /tmp/dl2101t2.txt && grep -q '^gate: PASS' /tmp/gl2101t2.txt && grep -q 'controls=406/406' /tmp/gl2101t2.txt
```

Result: **all pass at `1e3e635`** — `candidates=9 admissible=2`, `control ok   source-ledger-drift`,
`controls=406/406`, and both shells on the identical `gate: PASS steps=38/38 controls=406/406 …` line
printed verbatim in the fenced block above, which carries `sources=17 … sources-candidates=9
admissible=2`. The `n>=5 k>=2` and "every named src resolves" commands were **re-run this session** and
print `candidates=9 admissible=2` (with the pair present on the pass line) and `every named src
resolves`.

### Task 3 (commit `ca4e322`)

```
$S sh tools/check/steps/sources.sh > /tmp/s2101t3.out 2>&1; rc=$?; rm -f "$f"; tail -3 /tmp/s2101t3.out; exit $rc
grep -q -E '^-- sources pass .*sources-selftest=4/4' /tmp/s2101t3.out
grep -q -E '^-- sources pass .*ledger-freeze=2/2' /tmp/s2101t3.out
h1=$(cmake -E sha256sum data/sources/candidates.json | awk '{print $1}'); h2=$(cmake -E sha256sum data/expected/source-candidates.ids | awk '{print $1}'); echo "ledger=$h1 ids=$h2"; grep -q -x -F -e "data/sources/candidates.json $h1" data/expected/source-ledger-freeze.ids && grep -q -x -F -e "data/expected/source-candidates.ids $h2" data/expected/source-ledger-freeze.ids
sh tools/check/run-controls.sh > /tmp/c2101t3.out 2>&1; tail -1 /tmp/c2101t3.out; grep -q -x -F -e 'control ok   source-ledger-drift' /tmp/c2101t3.out && grep -q -x -F -e 'control ok   source-ledger-freeze-ids' /tmp/c2101t3.out && grep -q -F -e 'FAIL source-ledger-freeze-stale: data/expected/source-candidates.ids' tools/check/controls/source-ledger-freeze-ids/EXPECT
sh tools/gate.sh > /tmp/g2101t3.out 2>&1; dash tools/gate.sh > /tmp/d2101t3.out 2>&1; tail -1 /tmp/g2101t3.out > /tmp/gl2101t3.txt; tail -1 /tmp/d2101t3.out > /tmp/dl2101t3.txt; cat /tmp/gl2101t3.txt; cmp /tmp/gl2101t3.txt /tmp/dl2101t3.txt && grep -q '^gate: PASS' /tmp/gl2101t3.txt && grep -q 'controls=407/407' /tmp/gl2101t3.txt
```

Result: **all pass at `ca4e322`** — `sources-selftest=4/4`, `ledger-freeze=2/2`, `control ok
source-ledger-drift`, `control ok   source-ledger-freeze-ids`, `controls=407/407`, `gate: PASS
steps=38/38 controls=407/407`. The two digest commands were **re-run this session** and print
`ledger=0d98dd765aeee46575ba99d74d914b91ed2d90ae4e03aaa06fc2d6bc6a307ee1
ids=8353395053dc76126c0a54abbf1381e8e5db6529af8fdaaa9db7ba917eb6d5e1` with both `-x -F` greps
matching. The three ledger controls were re-confirmed this session from the 408/408 run.

### Task 4 (this commit)

```
sh tools/check/run-controls.sh > /tmp/c2101t4a.out 2>&1; tail -1 /tmp/c2101t4a.out; grep -q -x -F -e 'control ok   source-ledger-independence' /tmp/c2101t4a.out
for t in 'FAIL source-ledger-project-own: toy-project-candidate' 'FAIL source-ledger-tier: toy-tier-candidate' 'FAIL source-ledger-src-unresolved: toy-unresolved-candidate'; do grep -q -F -e "$t" tools/check/controls/source-ledger-independence/EXPECT || { echo "token not named in EXPECT: $t"; exit 1; }; done; grep -q -F -e 'source-candidates-unhashed: toy-tier-candidate' tools/check/controls/source-ledger-independence/FORBID && grep -q -F -e 'unknown-default-chosen' tools/check/controls/source-ledger-independence/overlay/data/sources.json && echo "three tokens named, tier planted at a vocabulary tier that is not a deciding tier"
git diff HEAD --numstat -- docs/stic/reference-notes.md > /tmp/ns2101.txt || exit 1; awk '$2 != 0 { print "deletions in reference-notes: " $2; bad = 1 } END { if (!bad) print "append only"; exit bad }' /tmp/ns2101.txt
$S sh tools/check/steps/text.sh > /tmp/t2101.out 2>&1; rc=$?; rm -f "$f"; cat /tmp/t2101.out; exit $rc
sh tools/gate.sh > /tmp/g2101t4.out 2>&1; dash tools/gate.sh > /tmp/d2101t4.out 2>&1; tail -1 /tmp/g2101t4.out > /tmp/gl2101t4.txt; tail -1 /tmp/d2101t4.out > /tmp/dl2101t4.txt; cat /tmp/gl2101t4.txt; cmp /tmp/gl2101t4.txt /tmp/dl2101t4.txt && grep -q '^gate: PASS' /tmp/gl2101t4.txt && grep -q 'controls=408/408' /tmp/gl2101t4.txt
grep -o -E '^\| D-6[0-9]' .planning/PROJECT.md | grep -q -x -F -e '| D-64'
```

Result: **all pass this session** — `control ok   source-ledger-independence`; the three tokens are
named in `EXPECT`, the digest token is forbidden and the overlay plants `unknown-default-chosen`
(printed `three tokens named, tier planted at a vocabulary tier that is not a deciding tier`);
`append only` with `24	0	docs/stic/reference-notes.md`; `-- text pass docs=65 claim-refs=27`; both
shells `gate: PASS … controls=408/408` and byte-identical; `D-64` present.

The **first** Task 4 gate run was red — see the deviation and the deferred item below; the two runs
recorded here are the second (`sh`) and the third (`dash`) and both are green with zero `-- FAIL` lines.

## Both `gate: PASS` lines, verbatim

`sh tools/gate.sh`, last line (also the line in `/tmp/gl2101t4b.txt`):

```
gate: PASS steps=38/38 controls=408/408 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=712 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2911 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2911 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2911 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`dash tools/gate.sh`, last line (`cmp` against the `sh` line above: **identical**, byte for byte):

```
gate: PASS steps=38/38 controls=408/408 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=712 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2911 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=64 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2911 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2911 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=11 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=2/2 sources-selftest=4/4 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=65 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Measured wall time: `sh` 4m17s, `dash` 1m24s.

## Control totals

`sh tools/check/run-controls.sh` on this tree: **`controls=408/408`**, exit 0, and **no
`control-good-failed` line anywhere in the run** (`grep -c 'control-good-failed' /tmp/c2101t4a.out` is
0). The positive run prints `control ok   _good/sources`, and the three ledger stand-ins print
`control ok   source-ledger-drift`, `control ok   source-ledger-freeze-ids` and
`control ok   source-ledger-independence`. No other control changed verdict; the tree gained exactly
three control directories (405 → 408) and each is registered in
`data/expected/controls/source-ledger.ids`.

## Measured before and after, for every count the plan predicted

"Before" is the plan's start commit `b3391d1`, measured **this session** from each file's blob at that
commit (`git show b3391d1:<path>`, `git ls-tree` for directory counts) and not quoted from the earlier
session. "After" is measured this session from the working file each count comes from.

| Count | Before (`b3391d1`) | After | Moved | Read from |
|---|---|---|---|---|
| `steps` | 38 | 38 | no | `git ls-tree --name-only … tools/check/steps/ \| grep -c '\.sh$'` |
| `controls` | 405 | **408** | **+3** | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| `goldens` | 29 | 29 | no | `ls data/golden/ \| wc -l` |
| `prefix-files` | 11 | 11 | no | `grep -v '^#' data/expected/pkg-install-files.ids \| awk 'NF' \| wc -l` |
| `handoffs` | 9 | 9 | no | row count of `data/expected/handoffs.ids` |
| `claims` | 29 | 29 | no | `len(data['claims'])` in `data/claims.json` |
| `provisional` | 28 | 28 | no | `standing == provisional` count in `data/claims.json` |
| `rights` | 11 | 11 | no | row count of `data/expected/rights.ids` |
| `rights-cleared` | 1 | 1 | no | `"cleared"` occurrences in `data/rights/*.json` |
| `rights-pinned` | 4 | 4 | no | row count of `data/expected/rights-pinned.ids` (prints `4/4`) |
| `discrepancies` / `open` | 110 / 101 | 110 / 101 | no | `data/discrepancies.json` status counts |
| `faults` | 238 | 238 | no | row count over `data/expected/faults/*.ids` (12 files) |
| `sources` | 13 | **17** | **+4** | `awk '!/^#/ && NF' data/expected/sources.ids \| wc -l` |
| `sources-candidates` | absent | **9** | **+9** | `len(candidates)` in `data/sources/candidates.json` |
| `admissible` | absent | **2** | **+2** | `admissibility == admissible` count in the same file |
| `ledger-freeze` | absent | **2/2** | new | the step's pass line (numerator/denominator, denominator named in the script) |
| `sources-selftest` | absent | **4/4** | new | the step's pass line |
| `classes` | absent | **6** | new | `awk '!/^#/ && NF' data/expected/source-classes.ids \| wc -l` |
| `classes-covered` | absent | **5/6** | new | distinct `class` values in the ledger against that file |
| `refs-verified` | 3/4 | 3/4 | no | 4 `capture: hashed` rows in `data/sources.json`, 3 with a cached `refs/` copy on this host |

`m = 4` and `j = 0` in the plan's predicted table: four registry rows were named and not obtained, so
`sources = 13 + m = 17` and `sources-candidates = 5 + m = 9`, and no obtained row was hashed at a
deciding tier, so `admissible = 2 + j = 2`. `docs` and `doc-files` are unmoved in the way the plan
predicted: the appended section is inside an existing page, so `docs=65` and `doc-files=64` gain
nothing.

## Deviations

**1. Rule 3 (pre-plan, commit `9b7fd1a`) — the start-commit gate was red.** Two `-- FAIL` lines
(`hygiene-home-path` and `hygiene-history-home-path`) came from one defect: the phase research record
quoted an absolute home prefix in its citation of `.planning/REQUIREMENTS.md`. Fixed in one commit
before Task 1, so the tracer started from a green tree.

**2. W1 — the frozen list's header carries `candidates=<n>`, not the form-commit sha.** A commit cannot
name itself. The sha is written afterwards into `docs/stic/source-ledger.md`, the pin file's header as
`form-commit=<sha>` and `21-03-SUMMARY.md`, and the freeze stays content-addressed either way.

**3. W2 — the one-commit freeze is redefined as the form commit** (plan-level, carried out): the
rights rows need the candidate list and the forms need the rights rows, so the phase's freeze is the
21-03 commit that lands `docs/stic/source-forms.md` plus its pin line, with everything here proved its
ancestor in 21-03's verify block.

**4. W12 — this plan runs as four tasks** (plan-level, carried out): the tracer was split so the thin
slice lands on both trees and nothing else, because the phase is frozen at three plans.

**5. The Task 4 stand-in emits six findings where the plan named three.** Two are
`source-candidates-format: toy-project-candidate/src_id` (the schema's two `src_id` rules, which the plan
explicitly anticipates) and one is `source-unknown-ref: SRC-toy-absent` (the step's generic whole-token
scan over `data/**/*.json`, which sees the unregistered id in the ledger too). None is added to
`FORBID` because all three are true positives of the planted rows and forbidding them would make the
control refuse its own correct behaviour; the specificity guard the plan asked for
(`source-candidates-unhashed: toy-tier-candidate`) is unchanged and still silent.

**6. One extra stat, `ledger-ids=<ledger rows>/<frozen lines>`** on the pass line, which the plan's
predicted line does not name. Diagnostic only; no `<verify>` depends on it.

**7. The first Task 4 gate run was red for a reason outside this plan's diff.** `sh tools/gate.sh` at
this commit printed `gate: FAIL steps=36/38 controls=408/408` with `-- FAIL c-tests-failed: release` and
`-- FAIL tests-failed: release/runner-process/runner-process.inspect.neg.inspect-output-tree`
(`output-tree: the write under refs/ created no trace`). Root cause, measured: that case writes the
**fixed** path `$root/refs/inspect-probe.ivst`, and `tools/check/steps/c-tests.sh` starts the `dev` and
`release` preset suites **concurrently**, so the two `runner-process` runs can remove each other's probe
file. The same binary and arguments driven by hand create a 9669-byte trace, and the release suite alone
passes in 56.47 s. It is a pre-existing test race, not caused by any file in this plan (the diff carries
no C source, no test file and no `refs/` path). Per the scope boundary it is **deferred, not fixed**, and
recorded below; the re-run and the `dash` run are both green with zero `-- FAIL` lines.

## Deferred items (out of scope, not fixed)

- **`runner-process.inspect.neg.inspect-output-tree` races between the two presets.** Evidence above.
  Repair would be to name the probe per preset (e.g. include `$IVS_TEST_OUT_DIR`'s preset) or to hold it
  under the suite's own temp dir; both are C-test changes outside this plan. Recorded here rather than
  in a separate `deferred-items.md` because the plan's `files_modified` enumeration does not name such a
  file and W13.1 makes an unenumerated file in the commit a stop.
- **The tier refusal judges the registry's declared tag, not its truth.** `source-ledger-tier` refuses
  a row whose `authority_tier` is outside the ceiling; whether a declared tag is *true* is a reader's
  check with no mechanism (`-4` §8 gap 1). No registry row was written for that gap.
- **Record bookkeeping left to the phase boundary.** `.planning/ROADMAP.md`'s `21-01-PLAN.md` checkbox
  and `.planning/STATE.md`'s position are deliberately untouched by this commit: the phase's own
  success criterion 2 (every class has a candidate row) is not met while K1 stands, so ticking the plan
  or advancing the state would assert a phase position the tree cannot show. `.planning/state.json` is
  left uncommitted by the standing exec rule and was not staged.

## Stub tracking and threat flags

No stub: every limb added here reads a committed file, prints a count, and has a stand-in that fails for
its own stated reason. No `TODO`, `FIXME`, placeholder text or hardcoded empty value flows to any
output. No new threat surface beyond the plan's `<threat_model>`: no endpoint, no auth path, no file
access pattern and no schema change at a trust boundary was added — the acquisition attempt's endpoints
are operator-local and outside CI, and the gate's only new file reads are `data/` and `data/expected/`.

## Exit statement (W14.2, literal form)

exit B — the list is closed, nothing was decided

`claims=29` and `provisional=28` are the Exit B pair from W14.1; this plan minted no claim and its
`ORACLE-01` remains `Pending`, so the ten `important-gates` rows and the requirement flip stay in
21-03.

## Self-Check: PASSED

- Files created and present: `data/sources/candidates.json`, `data/expected/source-candidates.ids`,
  `data/expected/source-classes.ids`, `data/expected/source-deciding-tiers.ids`,
  `data/expected/source-ledger-freeze.ids`, `data/expected/sources-selftests.ids`,
  `tools/check/schema/source-candidates.txt`, `tools/check/kinds/source-candidates.cmake`,
  `tools/check/sources-ledger.cmake`, the three control directories.
- Every commit of this plan is an ancestor of `HEAD`, each checked with
  `git merge-base --is-ancestor <sha> HEAD`: `9b7fd1a` (the pre-plan Rule 3 fix), `28491ff` (Task 1),
  `1e3e635` (Task 2), `ca4e322` (Task 3) and this Task 4 commit — five commits, the
  `git rev-list --count plan_head_before..HEAD` value recorded in the frontmatter.
- `git ls-files | grep -E '(^|/)refs/'` is empty and no rights-bearing extension is tracked.

## PLAN COMPLETE

**Counts that moved:** `controls` 405 → 408, `sources` 13 → 17, `sources-candidates` absent → 9,
`admissible` absent → 2, plus the new `ledger-freeze=2/2`, `sources-selftest=4/4`, `classes=6` and
`classes-covered=5/6`. Unmoved: `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`,
`claims=29`, `provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110 open=101`,
`refs-verified=3/4`.
