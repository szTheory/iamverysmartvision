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
    - .planning/PROJECT.md
    - .planning/ROADMAP.md
decisions:
  - "the appended resolver text is one literal string used verbatim in all six rows, so a later reader can grep it and the six cannot drift apart"
  - "the append follows the existing `pending:` sentence inside the same JSON string, because tools/check/schema/discrepancy.txt anchors `resolver` at `^(test|measurement|pending):.+` and an append that displaced the prefix would refuse all six rows and move pending-resolvers"
  - "the exit statement is written in its one literal form and the other form is written nowhere in this phase's records; PROJECT.md's frozen D-61 row, which quotes both forms by design, is asserted unchanged rather than reworded to satisfy a grep"
metrics:
  duration: "single session, three commits"
  completed: 2026-11-28
status: complete
---

# Phase 22 Plan 03: The exit, the appended resolver lines and the acceptance Summary

The exit the arithmetic already decided, written in the one literal form the guardrails allow, beside
the printed pair it rests on; six source resolvers retired with an appended dated sentence whose bound
travels in the same sentence; the `VID-09` acceptance committed with the eight registry rows that make it
legal; and a phase record that states the exit, the empty enumeration and every invariant the phase did
not move.

## The exit

`exit B — the list is closed, nothing was decided`

The pair it rests on, printed by the step from the two record files and from nowhere else:

```
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ...
```

`admissible=2` is derived by `tools/check/sources-stats.cmake` from `data/sources/candidates.json`;
`prints-rule=0` is derived by the same file from `data/sources/verdict.json`. `admissible ≥ 1 ∧
prints-rule = 0` is this exit. A run printing `prints-rule ≥ 1` would have been the other exit and a
stop, not a retarget; no run of this plan printed it.

The six retired source resolvers, each with its `id`, its unchanged `open` status and its appended
sentence:

| Row | Status before | Status after | `resolver` prefix |
|---|---|---|---|
| C7 | open | open | `pending:` |
| C81 | open | open | `pending:` |
| C86 | open | open | `pending:` |
| C96 | open | open | `pending:` |
| C97 | open | open | `pending:` |
| C98 | open | open | `pending:` |

**The reading of `D10-VID-08 remains`, stated once:** the D10-VID-08 packet of `docs/handoffs.md` remains
the only recorded resolver of the four display-path questions; the appended sentence retires the
**document-class** resolver and re-points nothing, so no row's own recorded measurement resolver is
retired, denied or moved (C96's `D11-EXEC-03` clause stays in that row's prefix untouched).

## Stated gaps

**1. Stated gap, no registry row — the claims limb of D-61 has no recurring mechanism, and no recurring
mechanism exists.** `GUARDRAILS-v0.5` W14's must-move file `data/expected/claims-exit.ids` is absent from
this tree and no step reads a declared exit, so nothing refuses a phase that declares the other exit
while printing this one's pair. The claims pair is **measured** on every gate run from `data/claims.json`
and **stated** here; this phase mints nothing, so the pair cannot move, and Task 1's literal grep is a
record assertion and not a mechanism. No ids file was committed for it and no registry row was added.
`PROJECT.md`'s frozen `D-61` row is not reworded either way: a frozen decision row is never edited by the
phase that discloses its gap.

**2. Stated gap, no registry row — a source's declared authority tag is a reader's check.** `-4` §8 gap
1's residual — whether a source's declared authority tag is *true* — has no mechanism and is unchanged by
this phase; nothing in this phase describes it as checked.

A third limit, restated rather than newly discovered: `.planning/` is outside the denylist scan and the
naming scope, so a page passage typed into a record is caught by nothing. This phase commits no page
text, image, scan, OCR dump or quotation anywhere, and cites only `SRC-` ids `data/expected/sources.ids`
already holds.

## Task 1 — the appended section and the six appended resolver sentences (commit `c19b968`)

- `docs/stic/reference-notes.md` gained **one** dated `##` section at the very end,
  `## The closed list and the exit it lands (2026-11-28)`, after every existing section. Its heading
  names the closed list and the date; its content is, in order, the exit statement, the printed pair
  with the two record files it is derived from, the ten unchanged verdict lines and the four `no`
  answers `prints-rule=0` counts, the bound, the D10-VID-08 packet and the six rows' unchanged status,
  and the claims pair. The diff is additions only (numstat deleted-line column `0`), and the appended
  section is the file's last heading, so the extraction between `## Page-reading verdict` and
  `## Sources and method` cannot see it.
- `data/discrepancies.json`: one space and then the same literal sentence appended to the existing
  `resolver` string of C7, C81, C86, C96, C97 and C98 — **after** its current `pending:` sentence and
  inside the same JSON string. Nothing else in those six rows changed: `id`, `topic`, `sources`,
  `status`, `default_policy`, `evidence` and `note` are untouched, and no other row of the file moved.
- `.planning/PROJECT.md` gained the `**Phase 22 exit (recorded at its close):**` paragraph immediately
  after the Phase 21 exit paragraph, naming the printed pair, the four `no` answers, the six retired
  source resolvers, the packet and the bounded negative with `trade-press-teardown`.
- `.planning/ROADMAP.md`'s Phase 22 entry gained its `**Exit**` line carrying the same literal form, its
  plan list moved to `3/3 plans complete` with the three boxes ticked, and its `**Cost**` line gained
  one sentence recording the arithmetic from the repriced allowance (0.31 + 0.31 + 0.04 = 0.66, 29.1
  percent of the 2.27 repriced allowance and 2.13 times the frozen 0.310 line the entry still prints).

The exact sentence appended to all six rows, verbatim:

```
Appended 2026-11-28: closed-negative: the document class was searched (data/sources/verdict.json); none prints it; D10-VID-08 remains. The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.
```

The bound, verbatim, as it stands in the appended section:

```
The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.
```

The sentence is ASCII only (no em dash, no curly quotation mark), because `tools/check/integrity.cmake`'s
ASCII rule is anchored to `data/` and would refuse the file. The em dash in the exit statement is legal
only in the two planning records and this one, which are under `.planning/` and therefore outside that
rule.

## Task 2 — the eight registry rows, the `VID-09` acceptance and the toy mirror (commit `RECORDED-BELOW`)

- `data/expected/important-gates.ids` gained a new commented section naming `VID-09`, the verdict
  record, the blind second read and the exit, and **eight** rows over **eight** distinct gate names —
  two `control` rows and six `mutant` rows:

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

  Between them all **thirteen** tokens this phase adds are registered: the two controls carry eight
  between them through their `EXPECT` files, and the five no single overlay can reach get their own
  `mutant` rows over the in-step cases that fire them. The token-to-mechanism map is written into the
  section comment token by token, so a later reader can see which of the thirteen would go
  unregistered if a row were deleted. Every `mutant` id is a line of
  `data/expected/sources-selftests.ids`, the fourth inventory `important-gates.sh` reads, so no
  inventory edit was needed on the real tree.
- `.planning/REQUIREMENTS.md`: the `VID-09` checkbox is checked and its traceability row reads
  `| VID-09 | Phase 22 | Complete |`. Nothing else in that file changed.
- The toy tree, in the same commit: `tools/check/controls/_good/tree/data/expected/important-gates.ids`
  gained the one toy line `toy-verdict-record mutant ledger-verdict-contradicts VID-09`; the toy
  selftest inventory gained the case name that line resolves to (`ledger-verdict-contradicts`,
  header amended to `selftests=9`); and both toy requirement records gained
  `| VID-09 | Phase 22 | Complete |`. Without the inventory line the toy `mutant` row would resolve to
  nothing and the step would refuse `important-gates-unknown-id: mutant ledger-verdict-contradicts` on a
  green tree; without the two toy requirement rows the toy positive run would report the new accepted
  requirement as uncovered.
- All **nine** whole-file toy-registry overlays gained the same one toy line, so no overlay differs from
  the toy registry except in the ways its `DEVIATION` file already declares. No `DEVIATION` line was
  added: a declaration that matches no difference is `control-deviation-unused`.

Measured: `-- important-gates pass gates=154 lines=424`, `controls=414/414` with
`control ok   _good/important-gates` and zero `-- FAIL ` lines, and both shells ending on the same
`gate: PASS` line.
