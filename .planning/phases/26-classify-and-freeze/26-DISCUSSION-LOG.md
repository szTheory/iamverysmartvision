# Phase 26: Classify, and Freeze What Each Measurement Must Show - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-29
**Phase:** 26-Classify and Freeze
**Areas discussed:** the classification, the class and deferral vocabularies, the prediction freeze, controls/cost/counts
**Mode:** autonomous smart discuss with the `.planning/AUTONOMY.md` §2 fan-out (three research points in parallel with an adversarial pass), one recommendation auto-selected per point. No owner question was asked: every decision is delegated under `.planning/AUTONOMY.md` §1 or settled by a record, and `GUARDRAILS-v0.6` §4.3 forbids a menu for a delegated decision.

---

## The classification

| Option | Description | Selected |
|--------|-------------|----------|
| Mutation probe decides the class | One legal alternate per field, the four generators re-run, output diffed against the base | ✓ |
| Literal-key grep decides | Cheap; measured wrong — `power_on_fill.*` is read through a prefix branch (`IvsMemmapTable.cmake:280`), so three greps give 39/9, 43/5 and 22 | |
| Read the frozen scoping table | Free; measurably wrong on 8 fields | |

**Choice:** the mutation probe. **Measured split:** 13 policy-refused, 29 measurable, 6 accepted-with-identical-tables (5 `inert-gated` + `aliases` `inert-adjudicated`); 13+29+6=48.
**Notes:** the frozen `inert-gated=8 inert-adjudicated=1 policy-refused=4` is refuted by measurement (three `power_on_fill` counted inert though they are read and refused, `power_on_fill.stic` counted generator-read though it appears only in a message, four PSG closed literals and `psg.clock_phase_ticks` missed).

| Option | Description | Selected |
|--------|-------------|----------|
| Amend TOOL-13's exit token by appended note | The live requirement carries the measured split with the probe's arithmetic | ✓ |
| Keep `8/1/4` and shape the data to it | Keeps the minted text; the ledger would overstate — F-08's defect class | |
| Drop the class counts from the exit | Loses the milestone's arithmetic | |

**Choice:** the appended amendment in `.planning/REQUIREMENTS.md` (delegated, `.planning/AUTONOMY.md` §1), with the probe's commands and the reversal evidence.

| Option | Description | Selected |
|--------|-------------|----------|
| `aliases` hits re-derived at HEAD | 14 outside the control trees: 12 STIC aliases + 2 CP1610 opcode `aliases` schema array | ✓ |
| Quote the scoping pass's 19 | 19 does not reproduce at HEAD and names one homonym family where there are two | |

---

## The class and deferral vocabularies

| Option | Description | Selected |
|--------|-------------|----------|
| Two new closed vocabularies with count pins, class derived | `profile-classes.ids` (5) + `profile-deferral.ids` (4); the class computed from `applies` + `reason` | ✓ |
| Store the class as a column | More legible; a stored class can contradict its own evidence and spends W18.2's sixth column | |
| Reuse the 3-word applicability vocabulary as the class axis | Cheapest; cannot express `policy-refused` | |

**Choice:** the two vocabularies and a derived class. `reason=none` is the legal sentinel for a measurable field, never a blank.

---

## The prediction freeze

| Option | Description | Selected |
|--------|-------------|----------|
| One file per measurable field, pinned per file | Editing one prediction moves one sha; 29 files + 29 pin lines | ✓ |
| One table pinned as a whole | One sha; any edit re-pins every field | |

**Choice:** per-field files under `data/profiles/predictions/`, pinned by `data/expected/profile-predictions.ids` in the `source-ledger-freeze.ids` shape (`-missing`/`-stale`, named-path denominator, `# freeze-commit=<sha>` written in a follow-up commit).

| Option | Description | Selected |
|--------|-------------|----------|
| Ancestry as a phase-record probe, `review`-discharged | Real shas in the record; W19's own split (gate for the pin, review for the order) | ✓ |
| Ancestry as a gate limb | Measured: no gate-time mechanism exists, CI is depth-1, so it would be `not run` on a shallow clone — proving nothing | |

**Choice:** the phase-record probe (`git merge-base --is-ancestor`, the pinned-path diff, recomputed shas).

| Option | Description | Selected |
|--------|-------------|----------|
| Falsifier stand-ins as two in-step harness cases | 0.10 hosted; `differed=0` and `differed=1` each asserted | ✓ |
| Two control directories | 0.62 hosted and the milestone has 3 controls left for two phases | |

---

## Controls, cost and the counts

| Option | Description | Selected |
|--------|-------------|----------|
| No new control directory; every stand-in in-step | Leaves the 3 remaining controls to phases 27 and 29 | ✓ |
| One consolidated control | 0.31 and the Phase 25 precedent shows the harness can carry the deletion proof for 0.05 | |

**Choice:** in-step only.

| Option | Description | Selected |
|--------|-------------|----------|
| Price 1.18 with a hard 1.295 line | `1.425 + 1.295 + 2.74 + 0.14 = 5.60` exactly — the ceiling, not the 25 % band, is the test | ✓ |
| Apply the 25 % reprice band (0.295) | The band is wider than the 0.115 headroom, so it would permit a crossing | |

**Choice:** the hard line; if it cannot land under it the word is `lever-required` with a named lever, never a dropped check.

| Option | Description | Selected |
|--------|-------------|----------|
| Class counts read from counters and pinned by a count file | `inert-gated=8` printed with no pin is F-05's defect | ✓ |
| Print the class counts as literals | One sentence cheaper; a number nothing compares | |

**Choice:** counters + a pin; plus a `measurable >= 12` floor re-derived from the 13 committed `*.default-pinned.*` ids, so "every row deferred" cannot pass.

---

## Claude's Discretion

Prediction JSON key order, the count-pin file's name, and whether the class counts ride one pin file or two — provided every printed count is read from a file or a counter and pinned.

## Deferred Ideas

- The variant probe and `live=<n>` (Phase 27); the lookup and the close (Phase 29).
- `source-ledger-fifo-unclassified` stays unregistered (I7 deviation, 25-VERIFICATION.md).
- The consulted-count refusal stays debt row D1 with its reversal named.

---

## Decided autonomously

[auto] [Class] — Q: "Is the class a stored column or a derived value?" → Selected: "derived from applies + reason" (reversible technical — decided autonomously: the derivation is one function in one hook)
[auto] [Class] — Q: "Does a literal-key grep decide inertness?" → Selected: "no — the mutation probe decides" (reversible technical — decided autonomously: the probe is a scratch-tree command, not a mechanism)
[auto] [Class] — Q: "Does a range or relation refusal count as policy-refused?" → Selected: "no" (reversible technical — decided autonomously: one row's word)
[auto] [Requirement] — Q: "Keep 8/1/4 or amend TOOL-13?" → Selected: "amend by appended note with the probe's arithmetic" (reversible technical — decided autonomously: an appended note is a one-commit record, and the mechanism is unchanged)
[auto] [Predictions] — Q: "One table or one file per field?" → Selected: "one file per field, pinned per file" (reversible technical — decided autonomously: a file move is a path change in one schema)
[auto] [Ancestry] — Q: "Gate limb or phase-record probe?" → Selected: "phase-record probe, review-discharged" (reversible technical — decided autonomously: the probe is a command in a record)
[auto] [Stand-ins] — Q: "Two control directories for the falsifier pair?" → Selected: "two in-step cases" (reversible technical — decided autonomously: a case is a here-doc in an existing harness)
[auto] [Counts] — Q: "Are the class counts printed literals?" → Selected: "no — counters pinned by a count file" (reversible technical — decided autonomously: one more pin file)
