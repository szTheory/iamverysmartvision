# Phase 21: The Closed Source Ledger and the Acquisition Contract - Context

**Gathered:** 2026-11-27
**Status:** Ready for planning

<domain>
## Phase Boundary

Phase 21 builds the object, not the verdict. It delivers the milestone's search for
a document the engine did not produce as a **closed, rights-first artefact committed
before any page is opened**: one candidate list frozen at the form commit, one
disposition per candidate in a closed vocabulary, one `data/rights/` row per
document class committed before the first read, one pre-registered extraction form
per question with its accept/reject shape written down, the existing second-read
protocol registered as a mechanism inside an existing gate step, and the six
committed `no` page-reading verdicts of `docs/stic/reference-notes.md` as the
must-fail corpus. The gate prints `sources-candidates=<n> admissible=<k>` from the
ledger file itself.

**Out of scope, and each belongs elsewhere:** the read and its verdict (Phase 22),
the retarget commit and both settings (Phase 22), the present limb (Phase 23), the
container gate, the special-path limb and the release line (Phase 24). Phase 21
decides **nothing about the field** and mints no claim: `claims=29`,
`provisional=28`, unchanged.

**Requirement:** `ORACLE-01`. **Upstream freeze:** `.planning/MILESTONE-CONTEXT.md`
§2–§5, `.planning/research/v0.5.0-scoping-1-phase-decomposition.md` §2 (Phase 21
table), `-3-rights-format-packaging.md` §2, `-4-verification.md` rows a1–c2, and
`.planning/ops/GUARDRAILS-v0.5.md` W11, W12, W13. Those records already answer most
of what a discuss would ask; this file records only what they do not.

</domain>

<decisions>
## Implementation Decisions

### The ledger's two axes versus W11.3's single vocabulary (delegated decision)

Two frozen records disagree and the disagreement is not resolvable by quotation:

- `GUARDRAILS-v0.5` **W11.3** defines **one** closed disposition vocabulary of seven
  words — `not-held`, `held-unread`, `read-partial`, `read-decides`,
  `refused-tier`, `refused-project-own`, `refused-rights` — and calls it a W9
  surface (append-only; a changed token re-opens every case citing it).
- `v0.5.0-scoping-3` **§2.2** and `-1` §2's Phase 21 table define **two stored
  axes** — `admissibility` ∈ {`admissible`, `inadmissible-rights`,
  `inadmissible-tier`, `unreachable`, `not-a-document`} and `read_disposition` ∈
  {`read-allowed-local-cache`, `read-refused`, `not-held`} — and state that
  conflating them is what the rights ledger forbids.

They cannot both be implemented literally: W11.3's vocabulary contains no word for
`admissible`, so `admissible=<k>` would have no source.

**Decision — the two axes are the stored fields; W11.3 is superseded for this
field by an appended line, never by an edit.** `admissibility` and
`read_disposition` are stored; `admissible = count(admissibility == admissible)` is
arithmetic over the ledger file. W11.3's seven words survive as the *mapping table*
in `docs/stic/source-ledger.md` that says which pair of axis values each old word
denotes (`refused-tier` → `inadmissible-tier`, `refused-project-own` →
`not-a-document`, `refused-rights` → `inadmissible-rights`, `not-held` →
`unreachable` + `not-held`, `held-unread` → `admissible` + `not-held`,
`read-partial` → `admissible` + `read-allowed-local-cache`, `read-decides` →
`admissible` + `read-allowed-local-cache`), so no committed case citing an old word
is silently re-pointed. — **Reversibility:** one-way — the vocabulary is a W9
surface; once a case and a stand-in cite a token, changing the field shape re-opens
every citing case, and `rights`/`sources` registry rows are append-only.
**Why this one:** the project's own frozen policy prefers **one source of truth over
a drift check** (`-3` §2.7), which rules out storing both shapes and cross-checking
them; and `admissible=<k>` is a requirement-level printed number, so the axis that
produces it must be stored, not derived from a word that does not exist.
**Owner authorization:** delegated under `.planning/AUTONOMY.md` §1
("Self-unblocking … adopt the researched recommendation … Do not stop and ask").
**Owes:** a `PROJECT.md` decision row (next free id, `D-64`) recording the
supersession, its rationale and the evidence that would reverse it, landed by the
plan that introduces the schema — not by the phase record alone.

### The ledger's file shape

- **`data/sources/candidates.json`** is the ledger record, validated as a new
  `records.cmake` kind (`source-candidates`) through `kinds/source-candidates.cmake`
  and `schema/source-candidates.txt`. Seven keys per row and nothing else, per `-3`
  §2.3: `id`, `class`, `title`, `src_id`, `admissibility`, `read_disposition`,
  `note`. — **Decided autonomously** — a new record kind is a file plus a schema
  line, and `records.cmake` already dispatches on `KIND`; undoing it is a rename.
- **`data/expected/source-candidates.ids`** carries one line per candidate,
  `<slug> <SRC-id> <admissibility>`, sorted, with a header comment naming the form
  commit sha and `candidates=<n>`. The two are compared in **both** directions
  (`source-ledger-id-missing`, `source-ledger-id-extra`). — Frozen by `-3` §2.1.
- **`data/expected/source-ledger-freeze.ids`** holds `<path> <sha256>` for the two
  ledger files, recomputed by the gate with `cmake -E sha256sum`
  (`source-ledger-freeze-stale: <path>`). The freeze is a compared pin, never a
  sha typed into a comment. — Frozen by W11.1 / `-4` row a3.
- **`data/expected/source-classes.ids`** holds the document-class vocabulary, one
  class per line, **at least six** before the search: `datasheet`,
  `service-manual`, `patent`, `application-note`, `trade-press-teardown`,
  `part-number-cross-reference`. A class with no candidate row is kill condition
  K1, not a degradation. — Frozen by `-1` §2 and `MILESTONE-CONTEXT` §2.
- **No new gate step.** The ledger limb lives inside the existing `sources` step
  (`tools/check/steps/sources.sh`), which already runs the `source` kind and the
  `SRC-` resolution scan; `steps` stays **38**. — Frozen by `MILESTONE-CONTEXT` §4.

### The acquisition dispositions and the rights rows

- A candidate row takes one of the two axis values described above and no fourth
  rights disposition. `not-obtained-under-policy` is a fact about an attempt and a
  fact does not belong in a decision field. — Frozen by `-3` §2.2.
- **A rights row lands before the first page is opened** and its `taken` cell says
  what the read will produce before it produces it (`W12.1`). `cleared` means the
  document's facts may be named and requires a `SRC-` id; `owner-local-only` means a
  local copy under `refs/` may be read and nothing from it may be named; `refused`
  means it is never read. The read rule accepts a `cleared` row for a citable read
  and an `owner-local-only` row for a local-only read, and refuses a `refused` row.
- **Every candidate row carries `tokens: []`.** A document is cited by `SRC-` id,
  has no spelling to refuse, and inventing one would fire in `tools/` or a pinned
  page for no rights gain. `rights-pinned.ids` therefore stays **4 pairs** for the
  whole milestone — an invariant, and the one that catches a careless row. — Frozen
  by `-3` §2.3 and `W12.4`.
- **`SRC-` ids are add-only** (`data/expected/sources.ids`); a candidate with no
  registry id yet carries `-` in the ids line's second column and the limb refuses a
  `-` on any row whose `admissibility` is `admissible`. — Decided autonomously:
  a one-column convention inside a file this phase owns.
- **The two GI catalogs are candidate rows.** They are already registered
  (`SRC-gi-1980-catalog`, `SRC-gi-1982-catalog`), already read under `rights:
  unknown` with no document row (D-24), and their ten committed verdict lines
  include the six `no` rows the corpus needs. Making them candidate rows is what
  lets the corpus join the ledger by `SRC-` id. — Decided autonomously: it re-uses
  committed evidence and adds no read.

### The acquisition attempt

The attempt itself happens in this milestone, not in CI: `refs/` only, nothing
committed but verdict lines, short paraphrases and identity hashes, and an
unobtainable candidate is `unreachable` + `not-held` and is **never read and never
decides** (`-3` §2.6). A closed list with nothing admissible is a **result**, not a
skipped phase, and it records Phase 22's read plans `not-run` with the count as the
reason. — Frozen by `MILESTONE-CONTEXT` §2 (the entry gate) and `-3` §2.6.

### The forms, the second read, and the six-`no` corpus

- **`docs/stic/source-forms.md`** holds one pre-registered extraction form per
  question: the question, the pages to read, and the accept/reject shape of an
  answer, written before the read. `form_sha256` is recomputed by the gate and the
  ancestry is proved with `git merge-base --is-ancestor` in the verify block (the
  container gate is history-blind, so the proof is split into a gateable self-digest
  limb and a verify-block ancestry limb). — Frozen by `-1` §2 and `W13`.
- **The second read is registered as a schema instance inside the existing
  `sources` step**, re-using `data/cp1610/second-reader.json`'s mechanism shape —
  `schema/second-reader.txt` already exists, so a second family is a schema instance
  and not a second step. It adds **no** row to `handoffs.ids` (stays **9**): a
  handoff row is for an act no tool and no committed procedure can perform, and "is
  this line a paraphrase of that page?" is a review act under a committed protocol
  with a committed dated answer. The residual is recorded in
  `docs/provenance.md` "Honest limits", never described as checked. — Frozen by
  `-3` §2.8.
- **The verdict block is not migrated into a data file.** One case extracts
  `## Page-reading verdict` with `sed -n '/^## …/,/^## …/p'` (the
  `tests/runner-process-tap.sh` idiom), requires every line to match the grammar of
  `-3` §2.4 (at most 40 words, no `"` and no `“`/`”`, exactly one `SRC-` id and one
  `pdf <n>`), and exposes the set to the corpus. One source of truth, no drift
  check. — Frozen by `-3` §2.7.
- **The must-fail corpus is one mechanism with six rows, not six faults** (`faults`
  stays **238**): `verdict-contradicts-record`, `oracle-project-authored`,
  `oracle-tier-insufficient`, `source-candidates-drift`, `source-form-not-ancestor`,
  each with a liveness guard and a committed stand-in that proves the guard can
  fail, each registered in `important-gates.ids`. — Frozen by `-3` §2.7 and
  `MILESTONE-CONTEXT` §4.
- **No quotation at all this milestone**, and no page text, page image, scan, OCR
  dump, patent figure or transcribed excerpt table in `data/`, `docs/`,
  `fixtures/`, `.planning/` or any archive member. `.planning/` is tracked and ships
  in the source archive and is outside the denylist scan and the naming scope, so a
  pasted passage would be caught by nothing; that residual is a recorded honest
  limit, never a checked property. — Frozen by `-3` §2.4–§2.5.

### The two naming-limb corrections carried into this phase

Both are defects found by the upstream scoping pass and both land here:

1. **`docs/RIGHTS.md` understates the naming scope.** It says "four scopes … and
   six pinned operator pages"; the code has four path prefixes — `core/src/`,
   `runner/`, `tools/`, **`host/`** — and **seven** pages: the six it names plus
   **`docs/handoffs.md`**. `host/` is absent from the page altogether. Correct the
   sentence without spelling a refused token.
2. **A stale count in a checker comment.** `tools/check/rights-lib.cmake` says "all
   fifteen refused and owner-local tokens"; there are **18**. Comment only;
   corrected in the same commit, and no record quotes the comment's number.

— Frozen by `-3` §1.1. Note that the phase brief's "six pinned operator pages"
repeats defect 1; the correct pair is **4 scopes + 7 pages**.

### Claude's Discretion

The candidate set itself. Which documents exist is `[UNK]` at the form commit and
is an investigation finding, not a design decision: a GI AY-3-8900 data sheet, a
Mattel/GI patent, a usable 2609 service manual, an application note, a trade-press
teardown and a part-number cross-reference are the six named classes, and inventing
slugs would be inventing candidates. The recommended ceiling is **five** candidates
per class budget; a sixth needs a reason written into the plan, because each costs a
rights row, a registry entry, a table row and a control. Fewer than six *classes*
with at least one candidate each is kill condition K1 and must be reported as such.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets

- `tools/check/steps/sources.sh` — the step the ledger limb extends. It already
  runs `cmake -DROOT -DKIND=source -P records.cmake`, loads
  `data/expected/sources.ids`, scans every `SRC-` token in `data/**/*.json`,
  `docs/**/*.md` and `README.md`, and prints
  `-- sources pass sources=<n> refs-verified=<k>/<hashed>`. The limb adds
  `sources-candidates=<n> admissible=<k>` to that same pass line.
- `tools/check/records.cmake` + `tools/check/kinds/source.cmake` +
  `tools/check/schema/source.txt` — the generic kind mechanism. `kinds/source.cmake`
  is the exact model for a new `source-candidates` hook: `hook_record` validates one
  row, `hook_finish` prints the stats.
- `tools/check/steps/vocab.sh` — the precedent for a step that loops over a kind
  list (`for kind in tags evidence-tiers`), i.e. the second-read family instance
  needs no new step.
- `data/cp1610/second-reader.json` + `schema/second-reader.txt` +
  `tools/check/kinds/second-reader.cmake` — the existing second-read mechanism, with
  three controls.
- `tools/check/rights-lib.cmake` — the rights ledger checker: bidirectional set
  equality with `data/expected/rights.ids`, the token audit, `rights-pinned.ids`,
  and the scoped naming surfaces.
- `data/rights/libretro-abi.json` — the one `cleared` row and the shape a candidate
  rights row copies (`id`, `item`, `disposition`, `source`, `taken`, `tokens`,
  `note`).
- `data/sources.json` — 13 sources, every one `rights: "unknown"`;
  `kinds/source.cmake` already enforces `capture: hashed` (64-hex `sha256`,
  `size_bytes`, `local_path` under `refs/`, digest verified when the cache exists)
  versus `capture: reference-only` (nulls and a note containing "hash").
- `data/expected/sources.ids` — 13 ids, add-only.
- `tests/runner-process-tap.sh` — the `sed -n '/^## …/,/^## …/p'` block-extraction
  idiom the verdict-corpus case re-uses.
- `tools/check/controls/` + `tools/check/run-controls.sh` — the control harness, with
  `EXPECT FAIL <token>:` lines; the five corpus stand-ins are controls here.

### Established Patterns

- **Frozen block, checked by extraction.** A block a check must read stays in its
  prose document and is extracted by `sed`, never migrated into JSON.
- **Bidirectional set equality.** Every inventory (`sources.ids`, `rights.ids`,
  `discrepancies.ids`, …) is compared to its record collection in both directions,
  with a distinct token per direction.
- **Pin by recomputation.** A frozen file is pinned as `<path> <sha256>` in a
  `data/expected/*.ids` file and the gate recomputes the digest; a sha in a comment
  is not a pin.
- **Liveness guard + committed stand-in.** Every equivalence gets a guard and a
  stand-in that proves the guard can fail; the stand-in is a control with an
  `EXPECT FAIL` line.
- **Append-only amendment.** A record is corrected by an appended dated line, never
  by editing the frozen sentence in place — the same idiom `D-59`/`W11.2` use for
  the ledger.

### Integration Points

- `tools/check/steps/sources.sh` — the one step that grows (limb, two stats, the
  freeze pin, the rights join, the project-own and tier refusals).
- `tools/check/kinds/` + `tools/check/schema/` — one new kind
  (`source-candidates`) and one schema instance (`second-reader`, second family).
- `data/expected/` — three new inventories: `source-candidates.ids`,
  `source-classes.ids`, `source-ledger-freeze.ids`.
- `data/rights/` + `data/expected/rights.ids` + `docs/RIGHTS.md` — one row per
  candidate, `tokens: []`, and the two naming-limb corrections.
- `data/sources.json` + `data/expected/sources.ids` — add-only registry rows for any
  newly named candidate.
- `docs/stic/source-forms.md` (new), `docs/stic/source-ledger.md` (new, the mapping
  table and the read rule), `docs/stic/reference-notes.md` (one **appended**
  section), `docs/provenance.md` (the honest limit).
- `data/expected/important-gates.ids` — one row for the ledger's
  count-and-append-only check.
- `tests/` + `tools/check/controls/` — the corpus case and its five stand-ins.

</code_context>

<specifics>
## Specific Ideas

- **`admissible` is a printed number, not a sentence.** The step's pass line carries
  `sources-candidates=<n> admissible=<k>`, and Phase 22's start record names this
  phase's exit commit sha and that number. `admissible = 0` is a result: Phase 22
  records its read plans `not-run` with the count as the reason and lands Exit B's
  artefacts anyway.
- **Kill conditions are reported as such.** K1 (fewer than six classes can be
  named, or a named class has no candidate) must not be reported as a negative
  result — a list closed by construction is not evidence. K3 (any D-31 regression)
  stops immediately and is not repriced.
- **The freeze is the form commit.** The candidate list, the classes, the forms, the
  rights rows and the second-read registration all land in one commit, and that
  commit is the ancestor every later read must be descended from.
- **The three defects the upstream pass found are this phase's, not a later
  phase's.** `docs/RIGHTS.md`'s 4 + 7 sentence, the `rights-lib.cmake` comment's 18,
  and the brief's own "six pinned pages" all correct here.

</specifics>

<deferred>
## Deferred Ideas

- **The read and the verdict** — Phase 22. Phase 21 opens no page and decides no
  field.
- **The retarget enumeration and the deciding commit** — Phase 22 (W13).
- **A variant/blast-radius matrix** — the leading v0.6.0 candidate if Phase 22 takes
  Exit B; it mints nothing and is stronger after a decided rule.
- **`bank-modes` / container v2** — inadmissible as written: `data/rights/bank-modes.json`
  is `refused`, so its first gate is an owner rights reversal.
- **A `refs/` document cache as a committed fixture** — never. The cache is
  gitignored, host-local and re-fetchable; a committed scan would be the rights
  regression K3 names.

</deferred>
