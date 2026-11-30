# Phase 25: The Applicability Vocabulary - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-29
**Phase:** 25-The Applicability Vocabulary
**Areas discussed:** the two vocabularies, the two kinds and the step dispatch, the discharge
taxonomy, Q1's rule and the rights refusals, F-12's bounded reader, counts and cost, verification shape
**Mode:** autonomous smart discuss with the `.planning/AUTONOMY.md` §2 fan-out (four research
points in parallel, each with an adversarial pass), one recommendation auto-selected per point and
recorded here. No owner question was asked: every decision below is delegated under
`.planning/AUTONOMY.md` §1 or already settled by a record, and `.planning/ops/GUARDRAILS-v0.6.md`
§4.3 forbids presenting a menu for a delegated decision.

---

## The two vocabularies: carriers, spelling and denotation

| Option | Description | Selected |
|--------|-------------|----------|
| Word + meaning in the inventory files, pair list in the check script | The pin is data a control can doctor; one canonical pair list in the script | ✓ |
| Word only in the files, meanings as prose in a page | Simpler files; the denotation limb then has no data to compare | |
| Words and meanings both in the script | One file; no stand-in can doctor a `set()` | |

**Choice:** `data/expected/profile-applicability.ids` and `data/expected/profile-discharge.ids`,
one `<word> <meaning>` row each; the `VOCAB_PAIRS`-shaped denotation list lives in the check
script; `data/expected/profile-vocab-count.ids` pins `applicable-vocab 3` and `discharge-vocab 3`.
**Notes:** measured — a three-line inventory prints `applicable-vocab=4` at rc 0 when a fourth
word is appended, so the inventory cannot be its own count pin. `denotation` prints as the weaker
vocabulary's pinned-word count over the count file's size, using `if()` because this tree's
`math(EXPR)` has no comparison operator (measured: `math cannot parse the expression`).

### The spelling conflict, adjudicated

| Option | Description | Selected |
|--------|-------------|----------|
| `gate` / `review` / `none` | `GUARDRAILS-v0.6` W22.1 and `REQUIREMENTS.md` TOOL-12 | ✓ |
| `gated` / `review-discharged` / `none` | `v0.6.0-scoping-phases.md` and `-rights.md` | |
| Both, aliased | Two spellings for one value | |

**Choice:** `gate` / `review` / `none`. The guardrails are the obeyable set and REQUIREMENTS
carries the exit token; the scoping files are the argument and are frozen (INDEX rule 4: no edit).
The adjudication is already recorded in `v0.6.0-scoping-guardrails.md` ("This file wins on
spelling (W22.1)") and `v0.6.0-scoping-verification.md`'s three-word mapping table. One mapping
line in this phase's record and one comment line in the vocabulary file's header name the dead
spellings; the vocabulary is closed, so a row carrying `gated` is refused by name.

---

## The two kinds and the step dispatch

| Option | Description | Selected |
|--------|-------------|----------|
| One merged pass line from a `vocab.sh`-shaped loop in `steps/profile.sh` | The committed two-kind precedent; `steps=38` unmoved; each kind's failure stays independently named | ✓ |
| A `cmake -P` driver taking `-DKINDS` and calling `gate_finish` once | No string parsing of stats; new shared machinery, or an edit to the file 14 kinds share | |
| A new `profile-vocab` step | Clean separation; violates I1 (`steps=38`) | |

**Choice:** the loop. Every parsed stat must be non-empty or the step exits non-zero — without
that guard a renamed stat yields `applicable-vocab= discharge-vocab=` on a line that still exits 0.
**Notes:** measured — `gate.sh` extracts tokens only from `^-- <step> pass `, so a sub-kind line
contributes none; the merged line is the only carrier. Current line measured:
`-- profile pass records=155 fields=155 unknown-fields=48` (0.336 s).

| Option | Description | Selected |
|--------|-------------|----------|
| Ledger record at `data/profile-dependents.json` | The `data/claims.json` shape; I12 leaves `data/profiles/` alone | ✓ |
| `data/profiles/dependents.json` | Near the profile; I12 says `data/profiles/` gains two directories and no profile file | |
| New keys on the profile record | One file; touches 17 committed control overlays | |

**Choice:** `data/profile-dependents.json` + `data/expected/profile-dependents.ids`; the rule
rows at `data/discharge.json` + `data/expected/discharge-rules.ids`.

---

## The discharge taxonomy (W22)

| Option | Description | Selected |
|--------|-------------|----------|
| This milestone's rule rows plus the three worked conversions, derived from the guardrails' own ids | Bounded (~35 rows); a hand-picked subset cannot pass because the derived set is compared both ways | ✓ |
| All 439 `important-gates.ids` rows | The registry already states `gate` by construction; doubling it buys no new evidence and R16 forbids the backlog | |
| The whole guardrail corpus across v0.2–v0.6 | Unbounded; re-litigates retired rows | |

**Choice:** the bounded inventory, derived from the v0.6 guardrail rule ids, plus `W11.2` → `none`,
`I9` → `review`, `ci-runs.tsv` → `none`.
**Notes:** measured — `M-09` and `R-04` are **not** in `STATE.md`; they live in
`.planning/milestones/v0.5.0-MILESTONE-AUDIT.md`, so the `none` resolver must read a named pair of
debt ledgers and print `debt-sources=2 debt-rows=<n>` or it would refuse the very rows it exists to
bless. Measured — the v0.5.0 close's §8 (the section the scoping file names) carries no date and §5
does, so a `review` pointer must name the dated section; relaxing to "the file has any date" makes
the limb unfalsifiable.

| Option | Description | Selected |
|--------|-------------|----------|
| Three refusals in the kind hook, one per discharge value | Semantic checks (set membership, section+date, word count); the DSL has no negation | ✓ |
| Schema `match` rules | Shorter; fires `-format` for a semantic defect and lets a stand-in prove the wrong half | |
| A separate checker script per value | Three processes, three inventories, one mechanism | |

---

## Q1's rule, the rights refusals and the blank

| Option | Description | Selected |
|--------|-------------|----------|
| Ledger opens with a declared zero-row pin; Q1's limbs exercised by the consolidated control and an in-step selftest | A7 stays an ancestor of the first ledger row (W18.1) and the zero state is a count, not a blank | ✓ |
| Write the 48 rows in this phase | Would make A7 the first ledger row's sibling, and the classification is Phase 26's | |
| Let the kind pass on an absent file | `records.cmake` returns early on an empty file; the vocabulary limb would silently not run | |

**Choice:** `data/expected/profile-dependents-open.ids` declares `rows 0` `until phase-26-freeze`
and refuses a disagreement or an undeclared absence. Measured — `records.cmake:229` returns early
(`gate_finish`) on an empty record file, so the vocabulary limb lives before the dispatch.

**Notes:** the two W18.1 rights refusals are committed in the kind now, with stand-ins, so they
exist and can fail before the data they guard arrives.

---

## F-12: a directory reader that stats before it opens

| Option | Description | Selected |
|--------|-------------|----------|
| `file(SIZE)` pre-filter, then one `sh -c 'test -f'` only when a zero-size entry exists | A stat, never an open; no process on a clean tree; measured identical under `sh` and `dash` | ✓ |
| One `sh -c 'test -f'` per row | Simple; measured ~2.8 ms per spawn, ≈4.9 s over 30 paths × 58 invocations | |
| One `sh` loop over every row on every run | Portable; measured +1.5 ms/invocation ≈0.15 hosted, 3× the in-step unit | |
| `if(IS_READABLE)` | cmake 3.29+, above the 3.25 floor, and TRUE for a FIFO anyway | |
| `cmake -E sha256sum` as a probe | Measured to block (rc 124) | |

**Choice:** the `file(SIZE)` pre-filter with the conditional one-process classification.
**Notes:** the hang is at the read, not the glob (measured: `file(GLOB)` lists the FIFO; `file(READ)`
blocks; `timeout 15` → rc 124 with no output, exactly as the guardrail records). A second, earlier
unguarded read on the forward limb means both limbs consume one classification. Measured patch
behaviour: clean tree `fifo-refused=0 rights-joined=9` in 101 ms; planted FIFO `fifo-refused=1`
plus the named line in 90 ms; a FIFO shadowing a frozen slug also fires the existing
`source-ledger-rights-not-clearable`; an empty regular file fires nothing.

| Option | Description | Selected |
|--------|-------------|----------|
| In-step selftest cases in `steps/sources.sh` | 0.05 hosted; the harness already builds `data/rights/`; `steps=38` unmoved | ✓ |
| A control directory | 0.31 hosted; proves propagation through `gate.sh`'s replay, which is one line with no branch | |
| Both | Belt and braces at 0.36 for one refusal | |

---

## Counts, registry delta and the frozen figures

| Option | Description | Selected |
|--------|-------------|----------|
| Read I13 as a milestone end state: five new gate names, ten new rows | Ten rows over five names closes the arithmetic; five rows would not | ✓ |
| Read I13 as five rows | Would make `lines 449` an arithmetic error and force a frozen-record correction | |
| Ignore I13 and recompute only per phase | Loses the declared end state the close checks against | |

**Choice:** the end-state reading, with Phase 25's own delta recomputed at its start commit and the
close recomputing the pair from the file.

| Option | Description | Selected |
|--------|-------------|----------|
| Correct the two measured record defects by appended note in their own commit | INDEX rule 4; the frozen line stays readable | ✓ |
| Edit `GUARDRAILS-v0.6` I13 in place | Edits a frozen declaration | |
| Leave both uncorrected | The next phase re-derives the same defect | |

**Choice:** appended notes for (a) "eleven toy count files" → eleven toy registries and ten toy
count files (measured: the eleventh registry is the `important-gates-count-stale` overlay, which
carries no count file and inherits `_good`'s), and (b) `v0.6.0-scoping-verification.md`'s `TOOL-11`
label and its two non-W22 discharge limbs.

**Notes:** measured — `TOOL-12` must flip to `Complete` in the same commit as its registry rows:
the accepted set is derived from `Complete` rows, so a row naming a `Pending` requirement is
`important-gates-unknown-id`, and a `Complete` requirement with no row is
`important-gates-complete-uncovered`.

| Option | Description | Selected |
|--------|-------------|----------|
| At most two new controls, one consolidated `profile` control preferred | One overlay doctors the vocabularies, the ledger and the discharge record at once; `EXPECT` holds up to eight tokens | ✓ |
| One control per refusal family | Cleaner isolation at 0.31 each; the phase's 1.01 line does not carry three | |
| Controls for the FIFO too | 0.31 for a limb an in-step case proves for 0.05 | |

---

## Verification shape

| Option | Description | Selected |
|--------|-------------|----------|
| Three artifacts per mechanism, liveness guards, throwaway reproduction recorded and removed | GUARDRAILS-v0.6 §4.1–§4.2 and I7 | ✓ |
| A new CI job for the vocabulary | I1 forbids a new step; nothing new goes in CI without a distinct recurring failure class | |

**Choice:** the guardrail shape. The 15-second FIFO reproduction stays throwaway (`/tmp`, removed,
recorded in the SUMMARY); nothing new enters CI; `handoffs` stays 9 and zero human UAT is expected.
The container gate settles the Linux limb of `file(SIZE)`/`test -f`.

---

## Claude's Discretion

The exact record file names under `data/`, the ledger row's column order, and the exact shape of the
`profile-dependents-open.ids` pin — provided each is committed, count-pinned where it can move, and
refused by name when absent.

## Deferred Ideas

- The 48 rows and the classification (Phase 26, A8); the predictions and the falsifier pair (Phase
  26, A9); the variant probe and `live=<n>` (Phase 27); the lookup and the close (Phase 29).
- F-12 may be re-pointed to Phase 29 if this phase cannot meet its exit in two plans — re-pointed,
  recorded, never silently dropped.
- The 31 parked records-debt rows keep their rows and reversal conditions (R16, D-74).

---

## Decided autonomously

[auto] [Vocabularies] — Q: "Do the vocabulary rows carry their meanings in the data file or in the check script?" → Selected: "word + meaning in the data file, with the denotation pair list in the check script" (reversible technical — decided autonomously: the file is a two-line diff either way and the pair list is already a script idiom)
[auto] [Vocabularies] — Q: "Is the vocabulary inventory the count carrier, or is a separate count file needed?" → Selected: "separate profile-vocab-count.ids" (reversible technical — decided autonomously: adding one file is local, and the measured rc-0 fourth word is a live defect)
[auto] [Kinds] — Q: "Where does the discharge rule-row record live?" → Selected: "data/discharge.json with data/expected/discharge-rules.ids" (reversible technical — decided autonomously: a move is one path in one schema and one inventory)
[auto] [Kinds] — Q: "Does the profile-dependents kind pass with zero rows in Phase 25?" → Selected: "yes, with a declared zero-row pin, never a blank" (reversible technical — decided autonomously: the pin file is deleted when Phase 26 writes the first row)
[auto] [Q1] — Q: "Does the empty-evidence refusal live in the schema DSL or the kind hook?" → Selected: "the hook" (reversible technical — decided autonomously: the same file already hosts the profile kind's refusals)
[auto] [W22] — Q: "How many registry rows does the discharge taxonomy need?" → Selected: "one row per refusal token, under the fewest truthful gate names" (reversible technical — decided autonomously: a registry row is a one-line append)
[auto] [F-12] — Q: "Is the FIFO stand-in a control directory or an in-step selftest?" → Selected: "in-step selftest" (reversible technical — decided autonomously: the case is a here-doc in an existing harness)
[auto] [Counts] — Q: "Is I13's lines 439→449 an arithmetic error?" → Selected: "no — ten rows over five names" (reversible technical — decided autonomously: the reading is recorded and the file is the authority either way)
[auto] [Records] — Q: "Do the toy mirrors move +5 in this phase?" → Selected: "no — one accepted requirement moves them +1 each, recomputed from each tree" (reversible technical — decided autonomously: each count is recomputed, so the number follows the file)
