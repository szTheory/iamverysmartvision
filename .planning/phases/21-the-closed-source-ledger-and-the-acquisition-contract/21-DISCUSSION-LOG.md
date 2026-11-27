# Phase 21: The Closed Source Ledger and the Acquisition Contract - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-27
**Phase:** 21-The Closed Source Ledger and the Acquisition Contract
**Areas discussed:** Ledger vocabulary and file shape; acquisition dispositions and rights rows; forms, second read and the six-`no` corpus; the naming-limb corrections

**Mode:** smart discuss (autonomous). No question required an owner answer: every
grey area was either already answered by a frozen upstream record — `D-59`,
`GUARDRAILS-v0.5` W11–W13, and the five `v0.5.0-scoping-*` outputs — or was a
reversible technical choice. The one hard-to-reverse item (the W11.3 vocabulary
conflict) was resolved under the owner's standing delegation
(`.planning/AUTONOMY.md` §1, "Self-unblocking … Do not stop and ask") and is owed a
`PROJECT.md` decision row.

---

## Ledger vocabulary and file shape

| Option | Description | Selected |
|--------|-------------|----------|
| Two stored axes | `admissibility` + `read_disposition` as separate fields; `admissible=<k>` is arithmetic over the ledger file | ✓ |
| One seven-word vocabulary (W11.3 unchanged) | A single `disposition` per candidate from `not-held` … `refused-rights`; `admissible` derived from the readable words | |
| Both, cross-checked | Store the seven-word `disposition` *and* the two axes, with the gate refusing any disagreement | |

**User's choice:** none — delegated. Two stored axes; W11.3 superseded by an
**appended** line plus a mapping table in `docs/stic/source-ledger.md`, so no
committed case citing an old word is silently re-pointed.
**Notes:** The third option is ruled out by the project's own frozen preference for
one source of truth over a drift check (`-3` §2.7). The second cannot produce
`admissible=<k>`, which is a requirement-level printed number. The first option is
one-way (the vocabulary is a W9 surface and `rights`/`sources` rows are
append-only), so it is recorded as a delegated decision owing a `PROJECT.md` row.

| Option | Description | Selected |
|--------|-------------|----------|
| New record kind | `data/sources/candidates.json` + `kinds/source-candidates.cmake` + `schema/source-candidates.txt`, dispatched by the existing `records.cmake` | ✓ |
| Extend `data/sources.json` | Add candidate fields to the existing registry rows | |
| Plain ids file only | Freeze the list as `source-candidates.ids` with no record collection | |

**User's choice:** none — decided autonomously (reversible: a new kind is one file
plus one schema line, and `records.cmake` already dispatches on `KIND`).
**Notes:** The ids file is still written, because the two-direction set equality
needs an inventory; the record carries the fields, the inventory carries the freeze.

| Option | Description | Selected |
|--------|-------------|----------|
| Compared pin | `data/expected/source-ledger-freeze.ids` holds `<path> <sha256>`, recomputed with `cmake -E sha256sum` | ✓ |
| Sha in a header comment | The form commit's sha typed into `source-candidates.ids`'s header | |

**User's choice:** none — frozen by W11.1 and `-4` row a3 (a comment is not
compared; the pin is).
**Notes:** `source-ledger-freeze-stale: <path>` is the refusal token.

| Option | Description | Selected |
|--------|-------------|----------|
| Limb inside `sources` | Zero new gate steps; `steps` stays 38 | ✓ |
| A new `sources-ledger` step | A 39th step with its own pass line | |

**User's choice:** none — frozen by `MILESTONE-CONTEXT` §4 (zero new gate steps).

---

## Acquisition dispositions and rights rows

| Option | Description | Selected |
|--------|-------------|----------|
| Two axes, no fourth rights disposition | `not-obtained-under-policy` stays out of the decision field; it is a fact about an attempt | ✓ |
| A fourth rights disposition | Add `not-obtained-under-policy` to `cleared`/`refused`/`owner-local-only` | |

**User's choice:** none — frozen by `-3` §2.2.

| Option | Description | Selected |
|--------|-------------|----------|
| `tokens: []` on every candidate row | Documents are cited by `SRC-` id; `rights-pinned.ids` stays 4/4 | ✓ |
| One refusal token per document class | A spelling to refuse per row, requiring a measured hit list and an eleven-scope audit | |

**User's choice:** none — frozen by `-3` §2.3 and `W12.4`. Inventing a token would
fire in `tools/` or a pinned page for no rights gain.

| Option | Description | Selected |
|--------|-------------|----------|
| `-` in the ids line for an unregistered candidate | The limb refuses `-` on any row whose `admissibility` is `admissible` | ✓ |
| Require a registry row before the candidate may be listed | Every candidate needs a `SRC-` id at the freeze commit | |

**User's choice:** none — decided autonomously (a one-column convention inside a
file this phase owns; reversible by editing the convention and the limb).

| Option | Description | Selected |
|--------|-------------|----------|
| The two GI catalogs are candidate rows | They are registered, already read under D-24, and their ten verdict lines include the six `no` rows the corpus needs | ✓ |
| Only newly found documents are candidates | The corpus joins the ledger by re-reading the catalogs | |

**User's choice:** none — decided autonomously: re-uses committed evidence and adds
no read.

| Option | Description | Selected |
|--------|-------------|----------|
| Attempt acquisition now | `refs/` only; nothing committed but verdict lines, paraphrases and identity hashes; an unobtainable candidate is `unreachable` + `not-held` | ✓ |
| Freeze the list without attempting | Record every candidate `unreachable` and hand Phase 22 a guaranteed Exit B | |

**User's choice:** none — frozen by `MILESTONE-CONTEXT` §2 and `-3` §2.6: the
question "has never been asked in a closed, pre-registered way" and asking it is
the milestone. A list with nothing admissible is a result, not a skipped phase.

---

## Forms, second read and the six-`no` corpus

| Option | Description | Selected |
|--------|-------------|----------|
| Forms in `docs/stic/source-forms.md` | One form per question, `form_sha256` recomputed by the gate, ancestry proved in the verify block | ✓ |
| Forms as a JSON record kind | A `source-forms` collection validated by `records.cmake` | |

**User's choice:** none — frozen by `-1` §2 and `W13`. The container gate is
history-blind, so the ancestry proof must be split from the self-digest limb.

| Option | Description | Selected |
|--------|-------------|----------|
| A schema instance inside `sources` | Re-use `schema/second-reader.txt`'s mechanism; `handoffs.ids` stays 9 | ✓ |
| A fifth `evidence: none` handoff row | Register the paraphrase judgment as a human-only item | |
| A second gate step | A `second-read` step of its own | |

**User's choice:** none — frozen by `-3` §2.8. A handoff row is for an act no tool
and no committed procedure can perform; this one has a committed procedure and a
committed dated answer, and a fifth row would re-ask a question the record answers.

| Option | Description | Selected |
|--------|-------------|----------|
| Extract the verdict block by `sed` | One source of truth; the case requires every line to match the §2.4 grammar | ✓ |
| Migrate the verdicts into a data file | A `verdict.json` collection plus a drift check against the prose | |

**User's choice:** none — frozen by `-3` §2.7 (one source of truth, no drift check).

| Option | Description | Selected |
|--------|-------------|----------|
| One mechanism, six rows | `faults` stays 238; five refusal tokens with guards and stand-ins | ✓ |
| Six registered faults | 2.64 cpu-s of the 21 cpu-s allowance | |

**User's choice:** none — frozen by `MILESTONE-CONTEXT` §4–§5 (what would blow the
allowance).

---

## The naming-limb corrections

| Option | Description | Selected |
|--------|-------------|----------|
| Correct both defects here | `docs/RIGHTS.md`'s 4 scopes + 7 pages sentence and `rights-lib.cmake`'s "fifteen" → 18 | ✓ |
| Defer to Phase 24's records pass | Leave the page wrong for two more phases | |

**User's choice:** none — frozen by `-3` §1.1: the page is what a reader trusts, and
the correction spells no refused token.

---

## Claude's Discretion

The candidate set itself. Which documents exist is `[UNK]` at the form commit; the
six document classes are named, the recommended ceiling is five candidates per class
budget, and a sixth needs a reason written into the plan. Fewer than six classes
with a candidate each is kill condition K1.

## Deferred Ideas

- The read and the verdict — Phase 22.
- The retarget enumeration and the deciding commit — Phase 22 (`W13`).
- A variant/blast-radius matrix — the leading v0.6.0 candidate if Phase 22 takes
  Exit B.
- `bank-modes` / container v2 — inadmissible: its rights row is `refused`.
- A committed `refs/` document cache — never; it would be the rights regression K3
  names.

## Decided autonomously

[auto] [Ledger vocabulary and file shape] — Q: "Where does the candidate ledger live?" → Selected: "New `records.cmake` kind `source-candidates` over `data/sources/candidates.json`" (reversible technical — decided autonomously: one hook file plus one schema line; `records.cmake` already dispatches on `KIND`, so undoing it is a rename)
[auto] [Ledger vocabulary and file shape] — Q: "How is the freeze pinned?" → Selected: "`data/expected/source-ledger-freeze.ids` with `<path> <sha256>`, recomputed by the gate" (reversible technical — decided autonomously: the token and the file can both be replaced in one commit)
[auto] [Acquisition dispositions and rights rows] — Q: "What does the ids line's `SRC-` column carry for a candidate with no registry id yet?" → Selected: "`-`, refused by the limb on any row whose admissibility is `admissible`" (reversible technical — decided autonomously: a one-column convention inside a file this phase owns)
[auto] [Acquisition dispositions and rights rows] — Q: "Are the two GI catalogs candidate rows?" → Selected: "Yes — registered, already read under D-24, and their six `no` verdicts are the corpus" (reversible technical — decided autonomously: it re-uses committed evidence and adds no read)
[auto] [Forms, second read and the six-`no` corpus] — Q: "How is the corpus's verdict set exposed to a case?" → Selected: "`sed -n '/^## Page-reading verdict/,/^## /p'` extraction, grammar-checked per line" (reversible technical — decided autonomously: one case, no committed data change)
