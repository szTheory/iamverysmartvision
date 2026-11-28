# Phase 22: Decide What a Source Prints, or Close the List - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-27
**Phase:** 22-Decide What a Source Prints, or Close the List
**Areas discussed:** the exit arithmetic; Exit B's record obligations; the read pass and the second read; the enumeration
**Mode:** smart discuss (autonomous). No question required an owner answer: every grey
area was answered by a frozen upstream record (`-1` §2, `-3` §2.4–§2.7, `W12`–`W14`,
`D-61`, `D-66`) or was a reversible technical choice.

---

## The exit arithmetic

| Option | Description | Selected |
|--------|-------------|----------|
| Print the arithmetic and take the exit it names | `admissible=2 prints-rule=0 ⇒ Exit B`, decided from the ledger and the committed verdict block | ✓ |
| Re-read the two catalogs to look for a different answer | A second read pass over pages already read for the same questions | |
| Leave the exit to the executor's judgement | No printed rule; the phase record names an exit after the fact | |

**User's choice:** none — frozen by `-1` §2 ("exactly one exit, decided by arithmetic"). The
committed verdict block already answers the four rival display-path rules `no` for the only two
admissible documents, so the rule applies mechanically and the phase prints the pair.

## Exit B's record obligations

| Option | Description | Selected |
|--------|-------------|----------|
| Append a dated `resolver` sentence to six C rows, keep status | The row keeps its `id` and `open`; the source resolver is retired, the discrepancy is not closed | ✓ |
| Close the six discrepancies | Set `status: closed` on C7, C81, C86, C96, C97, C98 | |
| Mint a `source-expectation` claim | Claim the field from a document that prints nothing | |

**User's choice:** none — frozen by `-1` §2 and `W14`. A count going down is not evidence, and
Exit B mints nothing.

| Option | Description | Selected |
|--------|-------------|----------|
| Bound the negative to the five populated classes | Every retired-resolver line names `trade-press-teardown` as the class with no candidate | ✓ |
| State an unbounded "no document prints it" | The claim K1 exists to forbid | |

**User's choice:** none — frozen by `.planning/PROJECT.md` D-66.

## The read pass and the second read

| Option | Description | Selected |
|--------|-------------|----------|
| Record the read disposition; second-read the record | Nine rows in `data/sources/verdict.json`; the blind check is that the recorded line matches the page under the frozen bound | ✓ |
| Re-open the pages to re-derive the verdicts | A new read for the same question on the same page | |
| Skip the second read under Exit B | Declare the mechanism unnecessary because nothing is decided | |

**User's choice:** none — frozen by `-1` §2 and `-3` §2.8. The mechanism is exercised rather than
declared; a disagreement blocks Exit A for that field only.

## The enumeration

| Option | Description | Selected |
|--------|-------------|----------|
| State that Exit B's enumeration is the empty set | W13's enumeration exists so a fitted retarget cannot follow the read; under Exit B nothing moves | ✓ |
| Commit a placeholder file list | An enumeration with no content, which would look like a prediction | |

**User's choice:** none — frozen by `W13.3`.

---

## Claude's Discretion

The paraphrase bound's application to a `not-printed` row (it may carry `-`) and the exact question
ids the four display-path rows cite.

## Deferred Ideas

- Exit A's retarget chain — unreachable under `prints-rule=0`.
- A trade-press teardown candidate — K1's open class (D-66's reversal).
- The variant/blast-radius matrix — a v0.6.0 candidate.

## Decided autonomously

[auto] [The exit arithmetic] — Q: "Where does the verdict record live?" → Selected: "`data/sources/verdict.json` as a `source-verdict` record kind with its own inventory" (reversible technical — decided autonomously: a file, a schema line and a hook, the shape the ledger already uses)
[auto] [The exit arithmetic] — Q: "How is `prints-rule` exposed?" → Selected: "A `prints-rule=<m>` stat derived at the print site by `sources-stats.cmake`" (reversible technical — decided autonomously: one stat, and the derived-count mechanism already exists)
[auto] [Exit B's record obligations] — Q: "One resolver sentence or six?" → Selected: "One literal string used verbatim in all six rows" (reversible technical — decided autonomously: text, and greppable)
