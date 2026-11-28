# Phase 22: Decide What a Source Prints, or Close the List - Context

**Gathered:** 2026-11-27
**Status:** Ready for planning

<domain>
## Phase Boundary

Phase 22 asks the milestone's question of the closed list Phase 21 froze, and it lands
in **exactly one of two named exits, decided by printed counts**: **Exit A** — an
admissible source the engine did not produce prints one of the four rival display-path
rules, one or more display fields is decided, both settings are pinned and the whole
retarget chain lands in one commit, `claims=30`; **Exit B** — no admissible source
prints it, **nothing moves**, six source resolvers are retired to the closed list, the
D10-VID-08 packet is named the only recorded resolver, `claims=29 provisional=28`.

**Requirement:** `VID-09`. **Upstream freeze:** `.planning/MILESTONE-CONTEXT.md` §2–§5,
`.planning/research/v0.5.0-scoping-1-phase-decomposition.md` §2 (Phase 22),
`-3-rights-format-packaging.md` §2.4–§2.7, `-4-verification.md` rows d1–d3, and
`.planning/ops/GUARDRAILS-v0.5.md` W13 (enumeration before the read) and W14 (the
claims-conditional invariant).

**Out of scope:** the present limb (23), the container gate, the special-path limb and
the release line (24). Phase 22 adds **no gate step, no fault and no golden** (`steps`
38, `faults` 238, `goldens` 29).

</domain>

<decisions>
## Implementation Decisions

### The arithmetic is already decided by committed evidence, and the plan must print it rather than assert it

Phase 21 closed with `sources-candidates=9 admissible=2`, and both admissible
candidates are the two GI catalogs — `capture: hashed`, `tier1-primary-doc`, already
read under D-24, and the carriers of the ten committed verdict lines of
`docs/stic/reference-notes.md` `## Page-reading verdict`. Those lines answer
`registers-printed: no`, `display-enable-printed: no`, `window-lengths-printed: no`
and `bus-hold-printed: no` for exactly those pages.

So the exit rule from `-1` §2 applies mechanically: `admissible ≥ 1 ∧ prints-rule = 0 ⇒
Exit B`. **The phase prints `admissible=2 prints-rule=0` and lands Exit B.** — Frozen by
`-1` §2 ("exactly one exit, decided by arithmetic"). **This is a result, not a
degradation:** the question "does a document the engine did not produce print the rule"
has now been asked in a closed, pre-registered way and the answer for the obtainable
corpus is no.

### Exit B's obligations, and the one thing K1 changes about them

- **`data/sources/verdict.json`** (a new `records.cmake` kind `source-verdict`) with
  **one row per candidate** — all nine — carrying `id`, `src_id`, `question`,
  `disposition` ∈ {`prints-rule`, `prints-partial`, `prints-other-part`,
  `not-printed`, `not-read`}, `pdf_page` (or `-`), `paraphrase` (under the frozen bound
  or `-`), and `second_read` (the reference or `-`). The seven non-admissible
  candidates are `not-read`; the two catalogs are `not-printed` for the four
  display-path questions, citing the committed verdict lines. — Frozen by `-1` §2.
- **The six `no` verdicts stay the corpus and are never rewritten.** The verdict block
  gains one **appended** dated section; the committed ten lines are byte-identical.
  — Frozen by `-3` §2.7 and `GUARDRAILS-v0.5` W12.2.
- **C7, C81, C86, C96, C97 and C98 each gain an appended dated `resolver` line**, not a
  status change: the row keeps its `id` and its `open` status, `discrepancies.ids` does
  not move, and the appended text reads `closed-negative: the document class was
  searched (data/sources/verdict.json); none prints it; D10-VID-08 remains`. A negative
  retires the **source** resolver; it does not close a discrepancy. — Frozen by `-1` §2.
- **Exit B mints nothing.** The diff of the profile, `data/expected/ivsn-literals.ids`,
  the STIC rules, the goldens and `pkg-install-files.ids` is empty, and `claims=29
  provisional=28` is the correct pair. — Frozen by `GUARDRAILS-v0.5` W14 and D-61.
- **K1's obligation (D-66) binds the wording of the negative.** The class vocabulary
  has six classes and `trade-press-teardown` has no candidate. The retired-resolver
  line and the appended verdict section must therefore say the negative is **bounded to
  the five populated classes** and name `trade-press-teardown` as a class with no
  candidate. An unbounded "no document prints it" is the exact claim K1 forbids.
  — Frozen by `.planning/PROJECT.md` D-66.
- **No rights grant is needed and none is made.** A `not-printed` verdict names nothing
  the document says, so it is recordable under an `owner-local-only` row — the same
  arrangement under which the ten committed lines were produced (D-24). Do **not** write
  `cleared`; Phase 21's new invariant refuses a `cleared` row without a recorded basis
  (`rights-cleared-unexplained`), and a basis is an owner act. — Frozen by `-3` §2.2,
  W12.1 and D-24.

### The read pass is a record pass, and the second read is a blind check of the record

The two admissible documents' pages were already read for these questions and the
answers are committed. Phase 22 does **not** re-read them to reach a different answer;
it records the read disposition per candidate, and the second read is the blind check
that the recorded line is what the page says under the frozen paraphrase bound. A
second reader who disagrees blocks **Exit A for that field only** — which is moot under
Exit B, and is recorded anyway so the mechanism is exercised rather than declared.
— Frozen by `-1` §2 and `-3` §2.8.

### No enumeration is committed, because Exit B moves nothing

`W13`'s pre-committed retarget enumeration is an **Exit A** obligation: it exists so a
fitted retarget cannot be written after the read. Under Exit B nothing moves, so the
enumeration's content is the empty set and the plan states that explicitly rather than
committing a placeholder list. — Frozen by `GUARDRAILS-v0.5` W13.3 ("the enumeration
names the two possible exits' file sets") and `-1` §2.

### Decided autonomously

- **Where the verdict record lives:** `data/sources/verdict.json` with a
  `source-verdict` kind, its own schema and hook, and `data/expected/source-verdict-rows.ids`
  for the two-direction set equality — the same shape the ledger already uses.
  Reversible: a file, a schema line and a hook.
- **How `prints-rule` is printed:** a new stat in the existing `sources` step's pass
  line, `prints-rule=<m>`, derived from the verdict record at the print site (the
  `sources-stats.cmake` shape Phase 21's security close introduced), so a deleted or
  literal stat is refused. Reversible: one stat.
- **The appended resolver text is one literal string** used verbatim in all six rows, so
  a later reader can grep it and so the six cannot drift apart. Reversible: text.
- **The exit statement is one of W14.2's two literal forms**, written in the SUMMARY, in
  `.planning/PROJECT.md`'s phase note and in the ROADMAP entry: `exit B — the list is
  closed, nothing was decided`. Reversible: text.

### Claude's Discretion

The paraphrase bound's application to a `not-printed` row (a `not-printed` row may
carry `-` for the paraphrase, because there is nothing to paraphrase) and the exact
question ids the four display-path rows cite. Both are record-shape choices inside the
frozen vocabulary.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/check/steps/sources.sh` + `tools/check/sources-ledger.cmake` +
  `tools/check/sources-stats.cmake` — the step and the derived-count printer Phase 22
  extends with `prints-rule=<m>`.
- `tools/check/records.cmake` + `tools/check/kinds/source-candidates.cmake` +
  `tools/check/schema/source-candidates.txt` — the exact template for the
  `source-verdict` kind.
- `data/sources/candidates.json` — the nine candidates, their `src_id`, their
  `admissibility` and their `read_disposition`.
- `data/stic/second-reader.json` + `tools/check/schema/second-reader-stic.txt` +
  `tools/check/kinds/second-reader-stic.cmake` — the second-read family Phase 21
  registered; Phase 22 fills its rows.
- `docs/stic/reference-notes.md` `## Page-reading verdict` — the ten committed lines and
  the six `no` corpus.
- `docs/stic/source-forms.md` — the ten frozen forms and their `basis`.
- `data/discrepancies.json` — C7, C81, C86, C96, C97, C98, each with a `resolver` field
  and an `open` status that must not change.

### Established Patterns
- Frozen block, checked by extraction (`sed -n '/^## …/,/^## …/p'`).
- Bidirectional set equality with a token per direction.
- Pin by recomputation (`data/expected/source-ledger-freeze.ids`, five paths today).
- Liveness guard + committed stand-in per equivalence.
- Append-only amendment; never edit a frozen sentence in place.

### Integration Points
- `tools/check/steps/sources.sh` — one new stat and the verdict join.
- `tools/check/kinds/` + `tools/check/schema/` — one new kind.
- `data/expected/` — `source-verdict-rows.ids`, and the freeze pin gains the verdict
  record and its inventory (making it seven paths).
- `data/discrepancies.json` — six appended `resolver` sentences, no status change.
- `docs/stic/reference-notes.md` — one appended section.
- `data/stic/second-reader.json` — the rows for this phase's questions.
- `.planning/REQUIREMENTS.md` + `.planning/ROADMAP.md` + `.planning/PROJECT.md` — the
  exit statement and the `VID-09` acceptance.

</code_context>

<specifics>
## Specific Ideas

- **The exit is a printed number pair.** `admissible=2 prints-rule=0`, printed by the
  step from the two records, and the SUMMARY states the pair beside the exit word.
- **The negative is bounded, always.** Every retired-resolver line and the appended
  verdict section carry the K1 bound in the same sentence, so a reader cannot lift the
  claim out of context.
- **Nothing moves.** `git diff --name-only` across the phase must not touch
  `data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`,
  `data/golden/` or `data/expected/pkg-install-files.ids`.

</specifics>

<deferred>
## Deferred Ideas

- **Exit A's retarget chain** — unreachable this milestone under `prints-rule=0`; the
  enumeration's content is the empty set.
- **A trade-press teardown candidate** — K1's open class; a later finder appends a
  candidate row, a registry row and a rights row in one commit (D-66's reversal).
- **The variant/blast-radius matrix** — the leading v0.6.0 candidate once a rule is
  decided; it mints nothing and is stronger after one.
- **D10-VID-08** — the packet stays the only recorded resolver, `not-performed`,
  `evidence: none`, cited by no claim.

</deferred>
