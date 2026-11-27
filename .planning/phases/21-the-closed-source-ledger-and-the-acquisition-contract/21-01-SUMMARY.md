---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
plan: 01
subsystem: source-ledger
tags: [closed-ledger, frozen-list, class-vocabulary, deciding-tier-ceiling, two-file-pin, printed-count, toy-mirror, acquisition-attempt]
status: in-progress
---

# Phase 21 Plan 01: The Closed Source Ledger Summary

In progress: Task 1 and Task 2 committed.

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
gate: PASS steps=38/38 controls=405/405 ... sources=13 refs-verified=3/4 ... claims=29 provisional=28 ... faults=238/238 ... goldens=29 ... prefix-files=11 ... rights-pinned=4/4 ...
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

**Kill condition K1 — `trade-press-teardown` has no candidate row.** Twenty attempts (Q4, Q6–Q10, Q12,
Q15–Q19, Q22–Q24, Q26) across the archive.org advanced-search endpoint produced no document whose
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
gate: PASS steps=38/38 controls=406/406 ... sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ...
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
gate: PASS steps=38/38 controls=407/407 ...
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
