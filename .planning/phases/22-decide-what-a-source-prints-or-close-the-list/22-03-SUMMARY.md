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
