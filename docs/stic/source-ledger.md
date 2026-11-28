# The closed source ledger

The closed source ledger is the list of third-party documents this milestone may consult, closed
before the first page of any of them is opened and never re-opened inside the milestone
(`GUARDRAILS-v0.5` W11, W12.3). It exists so that the decision to read a document is a recorded
decision taken before the reading, and so that a document the project cannot cite is still a
document the project knows about.

Two files hold it:

- `data/sources/candidates.json` is the record. One row per candidate, seven keys and no eighth:
  `id`, `class`, `title`, `src_id`, `admissibility`, `read_disposition` and `note`. The row shape is
  checked by the `source-candidates` kind, and the deciding-source rules (a project path, an
  unregistered id, an unhashed copy, a tier above the ceiling) are checked by its hook.
- `data/expected/source-candidates.ids` is the frozen list. One line per candidate,
  `<slug> <source-id-or-dash> <admissibility>`, sorted. The two files are compared in **both**
  directions by `tools/check/sources-ledger.cmake`, so a row with no line and a line with no row are
  each refused by name.

The ledger joins the rights ledger by slug: the candidate's `id` **is** the name of its row under
`data/rights/`. That join is a check and not a convention, in both directions, and it lives in the
`sources` step:

| Finding | What it refuses |
|---------|-----------------|
| `source-ledger-rights-missing` | a candidate whose slug is on no line of `data/expected/rights.ids` |
| `source-ledger-rights-not-clearable` | a candidate with no rights row, or a row whose disposition is not `cleared` and not `owner-local-only` |
| `source-ledger-rights-source-mismatch` | a rights row whose `source` is not the candidate's own `src_id`; a candidate carrying `-` matches only a null source |
| `source-ledger-rights-orphan` | a rights row whose `source` is a document the closed list owns, while the row's own slug is on no line of that list |

The row grammar, the token audit, the inventory parity and the `docs/RIGHTS.md` row stay in
`tools/check/rights-lib.cmake`. This join reads two cells out of a row that the `manifests` step has
already judged, so one defect is never reported by two steps.

## Disposition words

`GUARDRAILS-v0.5` W11.3 fixes a closed vocabulary of seven words, and the ledger stores **two axes**
instead: `admissibility` and `read_disposition`. W11.3 is superseded for this field by an appended
line (`PROJECT.md` D-64) and not by an edit, so no committed case citing an old word is silently
re-pointed. The seven words survive as this table, which says which pair of stored values each one
denotes. The `sources` step reads this block: a word dropped from it is `source-ledger-vocab`, and a
pair whose values are outside the two stored vocabularies is `source-ledger-vocab-pair`.

```
refused-tier: inadmissible-tier
refused-project-own: not-a-document
refused-rights: inadmissible-rights
not-held: unreachable + not-held
held-unread: admissible + not-held
read-partial: admissible + read-allowed-local-cache
read-decides: admissible + read-allowed-local-cache
```

The two stored vocabularies are `admissibility` in
{`admissible`, `inadmissible-rights`, `inadmissible-tier`, `unreachable`, `not-a-document`} and
`read_disposition` in {`read-allowed-local-cache`, `read-refused`, `not-held`}. `admissible` is a
printed count and not a sentence: it is arithmetic over the record file, `count(admissibility ==
admissible)`, and it is on the `sources` step's line so Phase 22 can name it with this phase's exit
commit.

`not-held` is scoped to what THIS milestone read, and the scoping is part of the word rather than an
aside: a candidate whose pages an earlier milestone read carries `read-allowed-local-cache` even
though no page of it was opened by this phase, and its row's `note` names the earlier milestone and
the date. Both `admissible` rows are in that state — their pages were read for the phase-6 verdict
block and the second read registered in plan 21-03 — so `held-unread` (`admissible` + `not-held`)
denotes a pair no committed row carries, while `not-held` (`unreachable` + `not-held`) still denotes
the seven rows whose bytes were never obtained. This is the phase-21 code review's M-07: the pair
`admissible` + `not-held` reads as "never read", and a reader applying the table to the 1980 catalog
would have concluded exactly that.

## The read rule

The read rule is the one the join enforces, and it is stated in the disposition a row carries:

- a `cleared` row admits a **citable** read: what the document says may be named, with a source id
  and a page, and a `cleared` row requires a source id that resolves in the registry;
- an `owner-local-only` row admits a **local** read only: a copy under the ignored `refs/` directory
  may be consulted and nothing from it may be named in a tracked path;
- a `refused` row admits **no read at all**: it is never opened, and a refused spelling it carries is
  refused wherever the naming limb searches.

No candidate carries `cleared` at the form commit, because a rights review is an owner act and no
review of any candidate has been performed. Every candidate row is therefore `owner-local-only`, and
the consequence is written here rather than assumed away: a citable read of any candidate needs an
owner rights decision on that specific document first. Phase 22 records which exit the tree is in;
this ledger decides no field and predicts no exit.

## The classes

The document-class vocabulary is `data/expected/source-classes.ids`: six classes, named before the
search and never widened afterwards, because a class appended after the list was visible would weaken
the property that kill condition K1 measures.

| Class | What it holds |
|-------|---------------|
| `datasheet` | a manufacturer's own data pages for a part; the 1980 and 1982 General Instrument data catalogues are the `datasheet` members |
| `service-manual` | a service or subassembly manual for the console's own boards |
| `patent` | a granted patent that describes the hardware |
| `application-note` | a manufacturer's application note for a part |
| `trade-press-teardown` | a period trade-press article that takes the console apart |
| `part-number-cross-reference` | a third-party page that cross-references part numbers |

The `sources` step prints `classes-covered=<n>/6`, counted as the classes that hold at least one
candidate row **and** at least one joined rights row. A class short of that prints one informational
line, `source-classes-uncovered: <class> (candidates=<k> rights=<r>)`, and the number is arithmetic
over the record file and the rights ledger. A shortfall is kill condition K1, which is a reported
terminal state and not a degradation: the step keeps passing, and the requirement flip that depends on
it is a later plan's decision.

## The freeze

Five files are pinned as `<path> <sha256>` lines in `data/expected/source-ledger-freeze.ids`: the
record `data/sources/candidates.json`, the frozen list `data/expected/source-candidates.ids`, the
forms page `docs/stic/source-forms.md` (the third was added by plan 21-03), and the two policy files
the ledger machine reads as authority inputs — the deciding-tier ceiling
`data/expected/source-deciding-tiers.ids` and the document-class vocabulary
`data/expected/source-classes.ids` (the fourth and fifth were added by the security audit,
`SECURITY.md` F-01 and F-04, because each was mutable with every limb green). The `sources` step
recomputes each digest with `cmake -E sha256sum` on every run
(`source-ledger-freeze-stale: <path>`). The pin is a compared digest and never a sha typed into a
comment. The denominator is named in the script rather than counted from the pin file, so a deleted
pin line reads `4/5` and not `4/4`.

The list is append-only after the freeze, in both directions: a row added after it and a row deleted
after it are both failures, each with a committed stand-in. A later finder appends a row and re-takes
the pin; it does not re-run the search, and it does not re-open the list inside this milestone.

The ceiling and the class vocabulary are pinned rather than compared to a required set written into
the script, and that choice is deliberate: the same script is also pointed at the known-good control
tree, whose ceiling names two tiers and not three, so a literal required set would refuse that tree for
holding a narrower vocabulary than the real one. A recomputed digest holds on both trees and is the
shape the other three pin lines already use. The two stand-ins are `ledger-tier-ceiling-stale` and
`ledger-class-vocab-stale`: each appends (or deletes) one line after the pin is taken, and each is
refused by `source-ledger-freeze-stale` naming the file it changed and nothing else.

## What this ledger does not decide

- It decides no profile field, no parameter digest, no snapshot literal and no display rule.
- It mints no claim. A ledger row and a rights row are records, not evidence.
- It contains no page. No page text, page image, scan, figure or quotation of any candidate is
  committed anywhere, and the copies live only in the ignored `refs/` directory.
- It does not decide whether a document's author had the authority to license it. A hash establishes
  identity, not rights.

## The form commit

**The form commit** is the plan 21-03 commit that landed `docs/stic/source-forms.md` plus its line in
`data/expected/source-ledger-freeze.ids`: the commit that made the extraction forms exist and pinned
their bytes in the same act. It is found, never remembered:
`git log --diff-filter=A --format=%H -- docs/stic/source-forms.md` must print exactly one commit.

Phase 22's ancestry proof descends from **that** commit and not from the phase close. The difference
matters because the phase close is written after the last plan, so a proof anchored there would accept
a rights row or a page reading committed between the forms and the close; anchored at the form commit it
accepts only what was committed before the forms existed, which is exactly the set the freeze covers.

`form-commit: cfc413157cb26e31166ae2d75deb5ec3e3a88d7c`

A commit cannot name itself, so the sha is written afterwards, in three places: this section, the header
comment of `data/expected/source-ledger-freeze.ids` as `form-commit=<sha>`, and the plan's own summary
as `form-commit: <sha>`. All three carry the same sha, and the verify block re-derives it from the log
and compares rather than trusting any of them.

The one-commit freeze 21-CONTEXT.md asks for — the candidate list, the classes, the forms, the rights
rows and the second-read registration in one commit — is impossible under the frozen three-plan split,
because the rights rows need the list and the forms need the rights rows. Defining the form commit here
is the recorded deviation (W2), and it is what makes the ancestry relation checkable rather than
asserted.

## K1 amendment (2026-11-27, appended — the paragraphs above are not edited)

The six-class vocabulary was named before the search. Five classes yielded a candidate after 28 recorded queries across two programmatic identity endpoints, 18 of them aimed at this one class; `trade-press-teardown` yielded none. K1's clause therefore fired and its consequence is binding: the milestone must not report an unbounded negative. The list is closed at nine candidates, the vocabulary stays at six, and no row was fabricated to reach it.

`ORACLE-01` is accepted on its own text: every candidate carries a disposition, every candidate carries a rights row committed before any read, every question carries a pre-registered form, the second read is registered as a mechanism, the six committed `no` verdicts are the must-fail corpus, and the gate prints `sources-candidates=9 admissible=2` from this ledger file. What is not delivered is universal per-class coverage.

Phase 22's Exit B wording is therefore bounded to the five populated classes and names `trade-press-teardown` as a class with no candidate. Reversal: a later finder who names a trade-press teardown appends a candidate row, a registry row and a rights row in one commit and re-runs `classes-covered`; nothing is edited in place [nc].
