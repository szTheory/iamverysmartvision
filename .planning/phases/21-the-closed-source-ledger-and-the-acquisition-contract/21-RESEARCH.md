# Phase 21: The Closed Source Ledger and the Acquisition Contract - Research

**Researched:** 2026-11-27
**Domain:** In-repo checker engineering (CMake record-kind DSL + shell gate steps + rights ledger + prose-extraction pins). No third-party dependency is added.
**Confidence:** HIGH on mechanism (every claim below is read from the file named beside it); MEDIUM on the candidate set (a finding of the acquisition attempt, `[UNK]` at the form commit); LOW on nothing that the plan needs as a locked decision — the two real gaps are named in `## Open Questions` and `## Assumptions Log`.

## Summary

Phase 21 adds **no new gate step**. Everything it builds is one of the four shapes the milestone's verification strategy already permits (`.planning/research/v0.5.0-scoping-4-verification.md` §1): a new token inside a step that already runs, a control directory, an in-step selftest case, or a ctest id in an existing suite. The step that grows is `sources` (`tools/check/steps/sources.sh`), and the growth mechanism already exists three times over in this tree: `records.cmake` dispatches on `KIND` and a kind is "a schema file plus an optional hook"; `steps/video.sh:14-23` is the exact precedent for **merging two checkers' stats into one pass line**; `steps/state.sh:413` is the exact precedent for **pinning a file by recomputing `cmake -E sha256sum`**.

Three findings dominate the plan's shape, and two of them are traps that would make a naively written plan unrunnable:

1. **The toy tree is a hard dependency.** `tools/check/run-controls.sh:158` copies `tools/check/controls/_good/tree` wholesale for *every* control and for the per-step positive run (`good_one`). A new limb in `sources.sh` that reads `data/sources/candidates.json` therefore fails the per-step positive run and all **405** negative controls unless `_good/tree` gains its own toy ledger, toy classes file, toy freeze pins **recomputed over toy bytes**, and one toy candidate rights row. This is not optional polish; it is the difference between a green and a red gate.
2. **`data/expected/source-candidates.ids` cannot be a schema `inventory`.** `read_ids()` (`tools/check/lib.cmake:75-121`) appends the **whole line** (`list(APPEND ids "${l}")`, `lib.cmake:99`), so a three-column `<slug> <SRC-id> <admissibility>` file compares as opaque strings against JSON `id` values that are slugs only. The `inventory` directive (`records.cmake:70`, block at `:313-327`) would emit `source-candidates-id-missing` for every line. The set equality must live in `sources.sh` (or in the kind's `hook_finish`) with `awk '{print $1}'`, exactly as `sources.sh` already reads `sources.ids`.
3. **`important-gates` refuses a row naming a Pending requirement** (`tools/check/steps/important-gates.sh`, derived accepted set). `ORACLE-01` is `Pending` today (`/Users/jon/projects/iamverysmartvision/.planning/REQUIREMENTS.md:162` → `| ORACLE-01 | Phase 21 | Pending |`). The five `control` registry rows therefore land in the **same commit as the `Complete` flip**, which is the phase-close commit — the same derived-accepted-set split Phases 14–19 each recorded as a deviation.

**Primary recommendation:** build Phase 21 as three plans in two waves exactly as `-1-phase-decomposition.md` §2 freezes (`21-01` ledger + kinds + stats; `21-02` rights rows + the two naming-limb corrections; `21-03` forms + second-read registration + the six-`no` corpus), with the `important-gates.ids` rows and the `ORACLE-01` flip as a fourth, final commit; land the toy-tree mirror in `21-01` and not later.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**The ledger's two axes versus W11.3's single vocabulary (delegated decision)**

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

**The ledger's file shape**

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

**The acquisition dispositions and the rights rows**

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

**The acquisition attempt**

The attempt itself happens in this milestone, not in CI: `refs/` only, nothing
committed but verdict lines, short paraphrases and identity hashes, and an
unobtainable candidate is `unreachable` + `not-held` and is **never read and never
decides** (`-3` §2.6). A closed list with nothing admissible is a **result**, not a
skipped phase, and it records Phase 22's read plans `not-run` with the count as the
reason. — Frozen by `MILESTONE-CONTEXT` §2 (the entry gate) and `-3` §2.6.

**The forms, the second read, and the six-`no` corpus**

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

**The two naming-limb corrections carried into this phase**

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

### Deferred Ideas (OUT OF SCOPE)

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
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| ORACLE-01 | The milestone's search for a document the engine did not produce is a closed, rights-first object committed before any page is opened: `data/expected/source-candidates.ids` (one line per candidate with `SRC-` id and admissibility), one disposition per candidate in a closed vocabulary, one `data/rights/` row per document class before the first read, one pre-registered extraction form per question, the existing second-read protocol registered as a mechanism, the six committed `no` verdicts as the must-fail corpus; the gate prints `sources-candidates=<n> admissible=<k>`; a row added after the freeze and a row deleted after the freeze each fail for their own reason; a candidate submitted as `prints-rule` while its page reading says `no` is refused. | Findings 1–9 below give the exact directive set for the new kind, the exact `sources.sh` limb layout and stat merge, the control shape, the rights-row acceptance conditions, the second-family schema instance, the prose-extraction grammar, the pin-by-recomputation idiom, the current registry state of all six document classes, and the ten traps. |
</phase_requirements>

## Findings — the nine questions, answered

### 1. The exact mechanism by which a new `records.cmake` KIND is added

A kind is **three files and nothing else**: `tools/check/schema/<kind>.txt`, optionally `tools/check/kinds/<kind>.cmake`, and one `cmake -DROOT=… -DKIND=<kind> -P tools/check/records.cmake` invocation from a step. There is no registry of kinds; the directory listing is the registry.

**Directives the schema parser accepts** (`tools/check/records.cmake:44-98`): `file`, `topkeys`, `keys`, `top`, `array`|`members`, `idkey`, `inventory`, `hook`, `req`, `nonblank`, `match`, `enumfrom`, `when`. Any other first token is `gate_fail(${KIND}-schema, <directive>)`. Hard requirements (`records.cmake:99-101`): `file` and `array`|`members` must be present, and `idkey` is required for `array`.

Verbatim from `tools/check/schema/source.txt` (the model to copy, 25 lines, whole file):

```
file data/sources.json
topkeys schema_version note sources
top schema_version NUMBER
top note STRING
top sources ARRAY
array sources
idkey id
inventory data/expected/sources.ids
keys id title url wayback accessed capture sha256 size_bytes pages rights authority_tier local_path note
req id STRING
…
match id ^SRC-[a-z0-9-]+$
match accessed ^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$
match capture ^(hashed|reference-only)$
match rights ^unknown$
enumfrom authority_tier data/tiers.json source_authority_tags id
match sha256 ^[0-9a-f]+$
hook source
```

**The hook contract** (`tools/check/records.cmake:329-334`):

```cmake
gate_stat(records "${nrecs}")
if(NOT HOOK STREQUAL "")
  cmake_language(CALL hook_finish)
endif()
gate_finish(${KIND})
```

`hook_record <id> <rec>` is called once per record (`records.cmake:288-290`), *after* `keys`/`rules` validation, so a hook may assume the keys exist. `hook_finish` is called once, after `gate_stat(records …)`; stats are emitted **in insertion order** (`lib.cmake:41-47`), so `records=<n>` always comes first. `REC_DOC` is available to `hook_finish` (the whole parsed document) — `kinds/second-reader.cmake:30-32` uses it for a top-level field.

**Tokens a kind may emit**: the generic set (`records.cmake:5-7`) — `<kind>-file-missing|file-empty|parse|unknown-topkey|missing-top|type|empty|duplicate-id|id-missing|id-extra|inventory-empty|unknown-key|missing|blank|format|unknown-ref|schema` — plus any token the hook invents. `gate_fail` prints `-- FAIL <token>: <detail>` on STATUS and the process ends with exactly one `FATAL_ERROR` (`lib.cmake:8-47`).

**Pass line**: `-- <kind> pass records=<n> <hook stats>` (`lib.cmake:44-46`: `message(STATUS "${name} pass ${stats}")`). `kinds/source.cmake:86-94` is the model:

```cmake
function(hook_finish)
  gate_count(n source-total)
  gate_count(nh source-hashed)
  gate_count(nv source-verified)
  gate_stat(sources "${n}")
  gate_stat(refs-verified "${nv}/${nh}")
endfunction()
```

**What `schema/source-candidates.txt` must contain** (recommendation, derived from the above and from CONTEXT's seven keys):

```
# Closed source-candidate ledger (ORACLE-01, D-59, W11). Records are the elements of candidates;
# ids are the rights-row slugs, so the two ledgers join by name.
file data/sources/candidates.json
topkeys schema_version note form_commit candidates
top schema_version NUMBER
top note STRING
top form_commit STRING
top candidates ARRAY
array candidates
idkey id
keys id class title src_id admissibility read_disposition note
req id STRING
req class STRING
req title STRING
req src_id STRING
req admissibility STRING
req read_disposition STRING
req note STRING
nonblank title
nonblank note
match id ^[a-z0-9][a-z0-9-]*$
match class ^[a-z0-9][a-z0-9-]*$
match admissibility ^(admissible|inadmissible-rights|inadmissible-tier|unreachable|not-a-document)$
match read_disposition ^(read-allowed-local-cache|read-refused|not-held)$
match src_id ^(SRC-[a-z0-9-]+|-)$
when admissibility=admissible match src_id ^SRC-[a-z0-9-]+$
when admissibility=admissible enumfrom src_id data/sources.json sources id
hook source-candidates
```

Three points that are load-bearing and each has a failure mode:

- **No `inventory` line.** See trap T1: `read_ids` compares whole lines, so a three-column ids file cannot be the kind's inventory. The two-direction set equality goes in `sources.sh` (or `hook_finish`).
- **`when admissibility=admissible match src_id …`** is how the "refuses a `-` on any row whose `admissibility` is `admissible`" rule is expressed without a hook. `apply_rule`'s `when` branch (`records.cmake:157-175`) evaluates the condition on a STRING member and recurses on the remainder of the line, so the directive composes.
- **`class` must be checked against the class vocabulary**, which `records.cmake` cannot do (there is no `enumfrom` for a plain `.ids` file — `enumfrom` reads a JSON array). Either add a hook that reads `data/expected/source-classes.ids`, or use a hook token `source-candidates-unknown-class`. `read_ids()` is the right reader for a one-column classes file.

**The hook's own tokens** (recommended, all new and all registered): `source-candidates-unknown-class: <id>/<class>`, `source-candidates-unhashed: <id>/<src>` (an `admissible` row whose registry entry is not `capture: hashed` with a 64-hex `sha256` and a `refs/` `local_path`), `source-ledger-empty: <file>`, `source-ledger-id-missing: <line>`, `source-ledger-id-extra: <id>`, `source-ledger-freeze-stale: <path>`, `source-ledger-rights-missing: <id>`, `source-ledger-rights-not-clearable: <id>`, `source-ledger-rights-source-mismatch: <id>`, `source-ledger-project-own: <id>`, `source-ledger-src-unresolved: <id>/<src>`, `source-ledger-tier: <id>/<tier>`.

The cross-file checks the hook must do (none is expressible in the schema DSL, because `enumfrom` only tests id membership):
1. `admissible` ⇒ registry row `capture == "hashed"`, 64-hex `sha256`, `local_path` matching `^refs/<id>[.][a-z0-9]+$` (the exact rule `kinds/source.cmake:44-52` already applies to the registry itself).
2. `admissible` ⇒ the registry row's `authority_tier` ∈ {`tier1-primary-doc`, `tier2-first-party-adjacent`, `tier3-service-hw`}. **Note:** this subset is *not* derivable from `data/tiers.json` — `tier4-community`'s `where_allowed` is `profile fields, discrepancy resolutions, claims`. The tier-1–3 ceiling is D-60/W1′, so the allowed set must be a hard-coded list in the hook or a new `data/expected/source-deciding-tiers.ids`. Cite the file that holds it.
3. `src_id` matching `^(docs|data|core|runner|tests|tools|cmake)/` ⇒ `source-ledger-project-own` (this is `-4` row c1's regex verbatim).

### 2. How `tools/check/steps/sources.sh` grows

Today the step is 59 lines and prints exactly one pass line:

```sh
stats=$(printf '%s\n' "$out" | sed -n 's/^-- source pass records=[0-9][0-9]* //p')
[ -n "$stats" ] || exit 1
printf -- '-- sources pass %s\n' "$stats"
```
(`tools/check/steps/sources.sh:57-59`)

**The merge idiom to copy is `steps/video.sh:14-23`**, verbatim:

```sh
out=$(cmake -DROOT="$ROOT" -DKIND=stic-rule -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- stic-rule pass '
rstats=$(printf '%s\n' "$out" | sed -n 's/^-- stic-rule pass records=[0-9][0-9]* //p')
out=$(cmake -DROOT="$ROOT" -DFILELIST="$FILELIST" -DCHECK_DIR="$CHECK_DIR" \
  -P "$CHECK_DIR/video.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- videochk pass '
vstats=$(printf '%s\n' "$out" | sed -n 's/^-- videochk pass //p')
[ "$rc" -eq 0 ] || exit 1
[ -n "$rstats" ] && [ -n "$vstats" ] || exit 1
printf -- '-- video pass %s %s\n' "$rstats" "$vstats"
```

So `sources.sh` becomes: `source` kind (unchanged, `grep -v '^-- source pass '`), `source-candidates` kind (new), `second-reader-stic` kind (new), and one optional `tools/check/sources-ledger.cmake` checker for the cross-file limbs. Each inner pass line is filtered out of stdout with `grep -v`, each stat string is extracted with `sed`, and the **single** final line is:

```
-- sources pass sources=<n> refs-verified=<k>/<h> sources-candidates=<n> admissible=<k> stic-agree=<n> stic-resolved=<n>
```

**Nothing downstream breaks, and this is checkable:**

- `tools/check/pass-line.sh` requires only that the **last non-empty line** starts `-- sources pass` — the intermediate pass lines are invisible to it.
- `tools/gate.sh:245-248` accumulates tokens with `sed -n "s/^-- $name pass //p"`, so every stat becomes a `gate:` token; there is **no** pinned inventory of the gate line's token set (`grep -rn "refs-verified\|sources=" data/ .planning/ops/` returns only the two source files themselves), so growing the token list is free.
- `tools/check/ci-summary.sh:70-77` splits the line on spaces then `-F=`; `admissible=0` parses, and its key contains none of `skipped|missing|pending|unknown`, so it never appears in the "Skips and missing" table. A key named `sources-missing` would; do not name a stat that way.
- `tools/check/run-controls.sh` `good_one` uses the same last-line rule (lines 176-190).
- The step stays a **preflight** step (`tools/gate.sh:139-146` classifies a step as a producer iff its script names `IVS_GATE_DIR` or `build/`), so the added limbs cost preflight cpu only.

**Where each limb attaches**, in the order the file already runs:

| Limb | Position | Reads | Tokens |
|---|---|---|---|
| the ledger kind | new, after the `source` kind invocation (line 19) | `data/sources/candidates.json` | `source-candidates-*`, `records` generic set |
| the freeze pin | new, before the SRC scan | `data/expected/source-ledger-freeze.ids` + `cmake -E sha256sum` | `source-ledger-freeze-stale` |
| the two-direction set equality | new, beside the existing `awk` inventory read (lines 21-25) | `data/expected/source-candidates.ids` (awk `$1`) | `source-ledger-id-missing`, `source-ledger-id-extra`, `source-ledger-empty` |
| the rights join | new, after the set equality | `data/expected/rights.ids`, `data/rights/<slug>.json` | `source-ledger-rights-missing`, `-not-clearable`, `-source-mismatch` |
| the project-own refusal | inside the ledger checker | the row's `src_id` | `source-ledger-project-own` |
| the tier refusal | inside the ledger checker | `data/sources.json` `authority_tier` | `source-ledger-tier` |
| the existing SRC scan | unchanged, lines 39-53 | `data/**/*.json`, `docs/**/*.md`, `README.md` | `source-unknown-ref` |

**Two ordering hazards.** (a) `sources.sh` prints `"$out"` at line 19 before any new invocation, so the new pass lines must be filtered where they are printed, not at the end. (b) The stat extraction `sed -n 's/^-- source pass records=[0-9][0-9]* //p'` requires a trailing space after the digit run; a kind whose `hook_finish` emits **no** stats prints `-- source pass records=3` with no trailing space, the sed matches nothing, and `[ -n "$stats" ] || exit 1` fails the step. The new kinds must emit at least one stat.

### 3. How a control is written and registered

A control is a directory under `tools/check/controls/<name>/` plus **one line** in some `data/expected/controls/<group>.ids` file (`run-controls.sh:283-300`; the union of all `*.ids` is the inventory and both directions are refused: `control-not-in-inventory`, `control-inventory-orphan`). Today: **405** control directories and **530** inventory lines.

Files a control may hold (`run-controls.sh:2-16`):

| File | Meaning |
|---|---|
| `CHECK` | one line: the step name to run (must exist as `steps/<name>.sh`, else `control-unknown-step`) |
| `EXPECT` | one token per line; each must occur as a **fixed substring of some output line** (`index($0, e[i]) > 0`, `run-controls.sh:227-250`). A blank/whitespace-only line is refused (`control-expect-blank`) because it would match everything |
| `FORBID` | one token per line; **no** non-empty line may contain any of them (`control-forbidden-token`) |
| `overlay/` | copied **over** a fresh copy of `_good/tree` (`cp -R "$2/overlay/." "$1/tree/"`) |
| `MAKE` | transform verbs applied after the overlay: `delete`, `empty`, `write`, `rename`, `symlink`, `crlf`, `bom`, `nonascii`, `homepath`, `secret`, `password`, `binary`, `highbytes`, `nul`, `scratchpath`, `credential`, `email` |
| `DEVIATION` | only for `overlay/data/expected/important-gates.ids`: one declared `<`/`>` line per permitted difference from the toy registry; undeclared is `control-toy-drift`, unused is `control-deviation-unused` |

**The exact shape of an `EXPECT FAIL <token>:` control**, taking `tools/check/controls/sources-local-path` as the two-file model:

```
tools/check/controls/sources-local-path/CHECK          -> "sources"
tools/check/controls/sources-local-path/EXPECT         -> "FAIL source-local-path: SRC-bsr-2609"
tools/check/controls/sources-local-path/overlay/data/sources.json
```

and `tools/check/controls/rights-ledger` as the many-finding model, whose `EXPECT` is six lines (`FAIL rights-missing-key: toy-owner-image/disposition`, `FAIL rights-source-missing: toy-cleared`, `FAIL rights-id-extra: toy-stray`, `FAIL rights-doc-row: toy-cleared`, `FAIL rights-unlisted: data/rights/toy_stray.json`, `FAIL rights-blank: toy-blank/taken`) with a `FORBID` that names the finding a *widened* checker would print.

**The liveness guard is three-layered and all three are mandatory:**

1. **Positive limb**: `good_one` runs the step on the pristine toy tree for every distinct `CHECK` value and requires exit 0 **and** a last-line pass (`run-controls.sh:176-190`). This is why the toy tree must be satisfiable (trap T2).
2. **Exit-zero refusal**: `ctl_one` fails with `control-exit-zero` if the step exits 0 on the mutated tree (`run-controls.sh:219-221`) — so a control cannot pass by the step crashing or by the checker not running.
3. **`FORBID`**: names the finding that a *wider* rule would print, so a control cannot pass by the checker over-reporting. `rights-ledger`'s `FORBID` comment states the contract: "a checker that did NOT short-circuit would print an extra finding and fail this control instead of silently widening the set."

For the ledger the guard that must be *inside* the step (not only in the control) is `source-ledger-empty`: set equality of two empty sets is green, so an empty ledger, an empty ids file and an empty classes file must each be refused by name (`-4` §3(a): "Guard `source-ledger-empty` refuses an empty list, an empty ledger or an empty form set").

### 4. How the rights ledger must grow

`tools/check/rights-lib.cmake` is 443 lines and is the whole grammar. Its header (`:6-11`) states the row: `id, item, disposition in {cleared, refused, owner-local-only}, source (a SRC- id or null), taken ("nothing" is legal), tokens (an array; an empty array is a recorded answer) and note`.

**A new candidate rights row is accepted when all of the following hold** (`rights_check`, `:141-289`):

| Condition | Evidence |
|---|---|
| the file is `data/rights/<slug>.json` with slug matching `^[a-z0-9][a-z0-9-]*$` | `:46` — `if(l MATCHES "^data/rights/[a-z0-9][a-z0-9-]*[.]json$")` |
| no tracked path under `data/rights/` falls outside that regex | `:161-168` (`rights-unlisted`) |
| exactly the seven keys, each of the right type | `:190-193`, spec list at `:181-183` (`"id:STRING" "item:STRING" "disposition:STRING" "source:STRING|NULL" "taken:STRING" "tokens:ARRAY" "note:STRING"`) |
| `id` equals the file slug | `:186-189` (`rights-id-mismatch`) |
| `disposition` ∈ `{cleared, refused, owner-local-only}` | `:190-192` (`rights-disposition`) |
| `item`, `taken`, `note` non-blank | `:192-202` (`rights-blank`) |
| each token matches `^[.A-Za-z0-9][A-Za-z0-9._-]*$` | `:205-224` (`rights-token-format`) |
| a `cleared` row has a non-null `source` | `:226-231` (`rights-source-missing`) |
| a non-null `source` is a member of `data/sources.json` | `:232-237` (`rights-source-unresolved`) |
| the id is in `data/expected/rights.ids` and vice versa | `:239-262` (`rights-id-missing` / `rights-id-extra`) |
| the row's `item` phrase occurs **verbatim** in `docs/RIGHTS.md` | `:264-285` (`rights-doc-row`) |

**`taken` and `tokens: []` are validated exactly as follows.** `taken` is only required to be non-blank (`string(STRIP …)` then blank check, `:194-201`); `"nothing"` is the conventional value and `-3` §2.3 fixes it for a candidate at the form commit. `tokens` is **deliberately excluded** from the blank check — verbatim comment at `:192-193`:

```
    # item, taken and note must say something. tokens is deliberately absent from this list: an
    # empty array is a recorded answer ("this row refuses no spelling"), not a blank cell.
```

and the length guard is `if(ntok GREATER 0)` (`:206`), so `"tokens": []` is legal and contributes nothing to `rights_rows()` (`:293-333`), hence nothing to `refused` in `rights_scan_naming` (`:363-374`), hence **`rights-pinned` stays 4/4**. The 4 pairs today are `exec-image docs/owner-images.md`, `exec-image tools/owner-run.sh`, `grom-image docs/owner-images.md`, `grom-image tools/owner-run.sh`.

**The 4-scopes / 7-pages claim is confirmed, and the exact scopes are:**

- Path prefixes — `core/src/`, `runner/`, `tools/`, `host/` — `tools/check/rights-lib.cmake:382`: `if(p MATCHES "^(core/src/|runner/|tools/|host/)" AND NOT p MATCHES "^tools/check/controls/")`
- Exact pages — `tools/check/rights-lib.cmake:359-360`: `README.md`, `docs/running.md`, `docs/owner-images.md`, `docs/packaging.md`, `docs/diagnostics.md`, `docs/RIGHTS.md`, `docs/handoffs.md`

`docs/RIGHTS.md:71` says "inside four scopes and nowhere else: `core/src/`, `runner/`, `tools/` (…) and six pinned operator pages, which are `README.md`, `docs/running.md`, `docs/owner-images.md`, `docs/packaging.md`, `docs/diagnostics.md` and this page." So the page names `tools/` as a scope (it is), omits `host/`, and names six pages where the code has seven. The correction is factual and must not spell a refused token (the page is itself inside the scanned scope).

**The stale comment is confirmed at 18.** `tools/check/rights-lib.cmake:380-381` says "0 hits for all fifteen refused and owner-local tokens". Measured over `data/rights/*.json` for `disposition ∈ {refused, owner-local-only}`: `bank-switch`, `bankswitch`, `.cfg`, `cfg-container`, `game-rom`, `cartridge-dump`, `commercial-rom`, `exec-image`, `flat-image`, `grom-image`, `trace-file`, `disassembly-dump`, `inspection-dump`, `screenshot`, `rendered-frame`, `page-render`, `save-state`, `savestate` = **18**. Comment-only correction.

**The one `cleared` row's shape is the template** — `data/rights/libretro-abi.json`:

```json
{
  "id": "libretro-abi",
  "item": "the frontend ABI subset",
  "disposition": "cleared",
  "source": "SRC-libretro-api-docs",
  "taken": "nothing",
  "tokens": ["libretro"],
  "note": "…"
}
```

A candidate row copies this shape with `disposition: cleared` **or** `owner-local-only`, `source: <SRC-id>` or `null`, `taken: "nothing"` at the form commit, `tokens: []`.

### 5. How the second-read mechanism is extended to a second family

`tools/check/schema/second-reader.txt` is the mechanism, and it hard-codes **both** the record file and the inventory:

```
file data/cp1610/second-reader.json
topkeys schema_version reader method c17_reading rows
top schema_version NUMBER
top reader STRING
top method STRING
top c17_reading STRING
top rows ARRAY
array rows
idkey id
inventory data/expected/cp1610-rows.ids
keys id verdict fields_checked pdf note
req id STRING
req verdict STRING
req fields_checked ARRAY
req pdf STRING
req note STRING
match verdict ^(agree|resolved)$
nonblank fields_checked
when verdict=resolved nonblank note
hook second-reader
```

Two schema lines therefore cannot be reused for a second family: `file` and `inventory`. `hook second-reader` **can** be reused, with two caveats: `hook_record` checks `pdf` against `^pdf [0-9]+$` (`kinds/second-reader.cmake:20-25`) and `hook_finish` checks the top-level `c17_reading` against `^(agree|resolved): ` **and** `pdf [0-9]+` (`:29-36`) — a topkey the new schema need not declare (`json_type` returns `MISSING` and the check is skipped), and its stats are `agree=<n>`/`resolved=<n>`, which would collide with the CP-1610 family's stat names in the merged pass line.

**So a second family is exactly: one new schema file, one new instance file, one new ids file, and one more `records.cmake` invocation inside `sources.sh`.** No step edit beyond `sources.sh`, no new hook (recommended: a thin `kinds/second-reader-stic.cmake` that reuses the pdf grammar and emits `stic-agree=<n>` / `stic-resolved=<n>` to avoid the stat-name collision).

**`data/stic/second-reader.json` must contain** (mirroring the CP-1610 instance, `data/cp1610/second-reader.json`):

```json
{
  "schema_version": 1,
  "reader": "<who read, and that the pass was blind>",
  "method": "<how the page image was rendered and how the diff was made>",
  "c17_reading": "agree: pdf <n>, <n>",     // or "resolved: …" — must carry at least one `pdf <n>`
  "rows": [ { "id": "<family row id>", "verdict": "agree"|"resolved",
              "fields_checked": ["…"], "pdf": "pdf <n>", "note": "" | "<what disagreed and the winner>" } ]
}
```

with `inventory data/expected/<family>-rows.ids` pointing at the id set the rows must equal exactly (id parity both directions, `records.cmake:313-327`). The STIC family's natural inventory is `data/expected/stic-rules.ids` (50 `STIC-R*` + 17 `CR-*` = 67 ids) — but note that a second-read record for STIC rules must then carry **67** rows, one per rule id, because `inventory` is exact. If the second read covers only the four families `docs/stic/second-reader-protocol.md` names (register literal, card bit roles, frames, geometry), a **new** one-column ids file (e.g. `data/expected/stic-second-read-rows.ids`) is the right inventory, not `stic-rules.ids`.

**Does it need a step edit or only a file plus a loop word?** Only `sources.sh` changes (one `records.cmake` invocation + one `grep -v` + one `sed` + one `printf` argument). `steps` stays 38. `handoffs.ids` stays 9 — the registration adds no handoff row (`-3` §2.8).

### 6. How the verdict block is extracted and grammar-checked

**The extraction idiom, verbatim from `tests/runner-process-tap.sh:3609-3610`:**

```sh
sed -n '/^## Refusal tokens/,/^## Liveness guards/p' "$root/docs/inspection.md" \
  | grep -o -E 'inspect-[a-z-]+' | sort -u > "$tmp/ix.doc.tokens"
```

For the verdict block the two delimiters are `## Page-reading verdict` (line 7) and the next heading, `## Sources and method` (line 41) — `grep -n "^## " docs/stic/reference-notes.md` confirms those are adjacent `##` headings:

```sh
sed -n '/^## Page-reading verdict/,/^## Sources and method/p' "$ROOT/docs/stic/reference-notes.md"
```

**The grammar a line must satisfy — and the problem with the frozen wording.** The ten committed lines (`docs/stic/reference-notes.md:13-22`) are:

```
registers-printed: no (pdf 191, 192, 193; 1982 pdf 462, 463, 464)
backtab-format-printed: partial (pdf 199; 1982 pdf 470)
color-stack-printed: no (pdf 191, 192, 193; 1982 pdf 462, 463, 464)
display-enable-printed: no (pdf 191, 192, 193; 1982 pdf 462, 463, 464)
colors-numbered-printed: no (pdf 191; 1982 pdf 462)
window-lengths-printed: no (pdf 193; 1982 pdf 464)
bus-hold-printed: no (pdf 193, 199; 1982 pdf 464, 470)
rows-per-frame-printed: yes (pdf 191; 1982 pdf 462)
visible-geometry-printed: yes (pdf 191; 1982 pdf 462)
timing-figure-readable: partial (pdf 193; 1982 pdf 464)
```

The grammar `-3` §2.4 freezes ("at most 40 words, no `"`, no `“`/`”`, exactly one `SRC-` id, exactly one `pdf <n>`") **does not describe these lines**: none carries a `SRC-` id (the ids live in the prose at line 11), and every one carries **two** `pdf <n>` occurrences. The checker that exists today is deliberately loose — `tools/check/video.cmake:152`:

```cmake
      if(l MATCHES "^${key}: (yes|no|partial) [(].+[)]$")
```

**Recommendation:** split the grammar in two and say so in the plan.
- **Corpus grammar (the ten committed lines, unchanged):** `^<key>: (yes|no|partial) \(.*\)$` with `<key>` ∈ the frozen ten names (`tools/check/video.cmake:73-75`). This is the grammar the corpus is extracted under.
- **New-line grammar (Phase 22's appended verdict lines only):** `-3` §2.4's strict form — ≤40 words, no `"`/`“`/`”`, exactly one `SRC-[a-z0-9-]+`, exactly one `pdf [0-9]+`. This is enforced on the **appended** section by a rule that ignores lines before the append marker, so the committed block is never rewritten (append-only, `GUARDRAILS-v0.5` §7 / `docs/...` idiom).

**Where the corpus case belongs so it runs in the gate.** Two shapes, and the second is strictly better:

- **Recommended — a limb in the `sources` step.** A pure `tools/check/sources-ledger.cmake` invoked from `sources.sh` reads the two docs, extracts both blocks, checks the grammars, joins the extracted `<key> → (yes|no|partial)` map to the forms block and to the corpus pin. It runs on **every** gate run, it is **control-reachable** (`run-controls.sh` can drive `sources`), it adds no ctest id, no `data/expected/tests/*.ids` line, no `steps` count, and no cost beyond preflight. This is the shape `-4` §1 means by "(i) a new token inside a step that already runs".
- **Alternative — a ctest case.** A `tests/sources-tap.sh` registered with `add_test(NAME sources-ledger …)` mirrors `tests/CMakeLists.txt:735` (`add_test(NAME stic-table COMMAND sh "${CMAKE_SOURCE_DIR}/tests/stic-table-tap.sh" "${CMAKE_SOURCE_DIR}")`). Cost: one new `data/expected/tests/<suite>.ids` line and one `tests-inventory` result line in the same commit, a new id in the suite, and **it is not control-reachable** — the control runner only executes files in `tools/check/steps/` (`run-controls.sh:2-16`), so its stand-in would have to live inside the case as a scratch copy, not as an `EXPECT FAIL` control. Choose this only if the corpus must be judged on the real tree by a binary-level test.

### 7. The pin-by-recomputation precedent

There is **no** `data/expected/*-freeze*.ids` in the tree today; the closest precedents are two, and both are copyable.

**(a) The `state` step's schema digest** — `tools/check/steps/state.sh:410-415`, verbatim:

```sh
want=$(awk '/^#/ { next } $1 == "schema-digest-sha256" { print $2; exit }' "$ROOT/$LIT")
if [ -z "$want" ]; then
  fail state-literals-missing "schema-digest-sha256 in $LIT"
else
  got=$(cmake -E sha256sum "$ROOT/$SCHEMA" | awk '{ print $1 }')
  if [ "$want" != "$got" ]; then fail state-schema-stale "pinned $want actual $got"; fi
fi
```

with the pin living in `data/expected/ivsn-literals.ids` as `schema-digest-sha256 <hex>` and the toy tree carrying **its own** toy value (`tools/check/controls/_good/tree/data/expected/ivsn-literals.ids:2` → `schema-digest-sha256 890e64fd0bab389fd9a5299b3836d6cb033f811d329a0d8a1a2ec7c4bbf69e87`).

**(b) The re-hash loop** — `tools/check/steps/tests-inventory.sh:173-185`, which re-hashes a `<path> <sha>` **pair** per line:

```sh
  got=$(cmake -E sha256sum "$ROOT/$path" 2> /dev/null) || { bad tests-vectors-digest "$path (hash failed)"; continue; }
  got=${got%% *}
  [ "$got" = "$want" ] || bad tests-vectors-digest "$path"
```

**The exact idiom to copy for `data/expected/source-ledger-freeze.ids`** is (b)'s pair loop, because CONTEXT freezes the line order as `<path> <sha256>` — the reverse of `cmake -E sha256sum`'s `<hex>  <path>` output, so the fields must be swapped:

```sh
# data/expected/source-ledger-freeze.ids: one "<path> <sha256>" pair per line, '#' comments skipped.
while IFS=' ' read -r fpath fsha; do
  case $fpath in ''|\#*) continue ;; esac
  got=$(cmake -E sha256sum "$ROOT/$fpath" 2> /dev/null) || { bad source-ledger-freeze-stale "$fpath (hash failed)"; continue; }
  got=${got%% *}
  [ "$got" = "$fsha" ] || bad source-ledger-freeze-stale "$fpath"
done < "$ROOT/data/expected/source-ledger-freeze.ids"
```

Three details that matter: `cmake -E sha256sum` prints two spaces before the path, so `%% *` is correct and a `cut -d' ' -f1` is not; a missing file must be refused by name rather than skipped (`tests-vectors-digest "$path (missing)"` is the precedent at `:178-181`); and the pin file's own presence must be guarded (`source-ledger-freeze-missing`), because a deleted pin file would otherwise make the loop run zero times and pass.

### 8. What actually exists today for the six document classes

Measured from `data/sources.json` (13 rows, **all** `rights: "unknown"`), `data/expected/sources.ids` (13 ids), `refs/` (host-local, gitignored) and the committed docs. **No page of any document was opened for this research**; only registry fields and filenames were read.

| Class | Registered candidate | capture | sha256 (first 12) | pages | authority_tier | rights | local copy under `refs/` |
|---|---|---|---|---|---|---|---|
| `datasheet` | **none** (no AY-3-8900 entry) | — | — | — | — | — | no |
| `service-manual` | `SRC-ifixit-2609-service-manual` | `reference-only` | null | 21 | `tier3-service-hw` | unknown | no — note records the URL "serves an HTML viewer page, not a PDF" |
| `patent` | **none** | — | — | — | — | — | no |
| `application-note` | **none** | — | — | — | — | — | no |
| `trade-press-teardown` | **none** | — | — | — | — | — | no |
| `part-number-cross-reference` | the two GI catalogs (see below) and, as tier-4 leads, `SRC-tilton-intv-pinouts` / `SRC-consolemods-intv-pinouts` | mixed | — | — | `tier1` / `tier4` | unknown | catalogs: **yes** |
| *(the corpus carriers)* | `SRC-gi-1980-catalog`, `SRC-gi-1982-catalog` | `hashed` | `70094d12e951`, `b609963d33ac` | 558, 562 | `tier1-primary-doc` | unknown | **yes** (`refs/SRC-gi-1980-catalog.pdf`, `refs/SRC-gi-1982-catalog.pdf`) |
| *(adjacent, hashed)* | `SRC-gi-cp1600-um-1975` | `hashed` | `ecdabe5c52b5` | 116 | `tier1-primary-doc` | unknown | **yes** |
| *(adjacent, hashed)* | `SRC-bsr-2609` | `hashed` | `3d7791593b80` | null | `tier2-first-party-adjacent` | unknown | **yes** (`refs/SRC-bsr-2609.html`) |

Full digests for the four `hashed` rows (from `data/sources.json`, verbatim):

```
SRC-gi-cp1600-um-1975  ecdabe5c52b5e4429a40d1779d82315ab74bae9db00df774e605f8a882dc2b72  9917417  116 pages
SRC-gi-1980-catalog    70094d12e9512edf8a73995a17eb1bcd8713a5aad37331229a3a902d40bc9a09  41975851 558 pages
SRC-gi-1982-catalog    b609963d33ace6c15fbd0d7c530abf5a9e8f6ce2483088b2c13ba93f9df38f8a  36703971 562 pages
SRC-bsr-2609           3d7791593b80fbd040f387ecd8197610ec970134887086fd2e53e38297384819  58009    pages null
```

`refs/` holds **exactly three PDFs** (`SRC-gi-1980-catalog.pdf`, `SRC-gi-1982-catalog.pdf`, `SRC-gi-cp1600-um-1975.pdf`), one HTML (`SRC-bsr-2609.html` is **not** present — `ls refs/` shows no `SRC-bsr-2609.html`), the wiki captures under `refs/stic/` (`stic-15008.html`, `memmap-14847.html`, `backtab-14739.html` + the five `Stic_*.png` figures), the page renders under `refs/pages/`, and `refs/psg/`, `refs/ctrl/`, `refs/probe/`, `refs/games/`, `refs/system/`.

**Consequences the planner needs:**

- **Three of the six classes have no registered candidate at all** (datasheet, patent, application-note, trade-press-teardown — four, in fact). Each needs either an acquisition attempt (which may return `unreachable`) or the phase reports **K1** ("fewer than six classes with at least one candidate each"). `-3` §2.1 says the list's size is `[UNK]` at the form commit and must not be invented; the honest shape is: name the class, attempt the acquisition, record `unreachable` + `not-held` when it fails, and never read it.
- **Only the two GI catalogs give a class a hashed candidate today**, and only if a `catalog`-ish class exists. **This is the one real design choice left open** (see Open Question Q1): the six named classes contain no "catalog", so either the catalogs are classified `datasheet` (defensible: they are the manufacturer's data-book pages, and the STIC/PSG pages are datasheet pages) or a seventh class is appended to `source-classes.ids` (legal — the freeze is "at least six").
- **`SRC-bsr-2609` is `hashed` with `local_path: refs/SRC-bsr-2609.html`, but the file is absent.** `kinds/source.cmake:56-67` verifies a cached copy only `if(EXISTS …)`, so the registry is green today and `refs-verified` is `0/4` locally, `0/4` in CI. Do not treat a `hashed` registry row as proof that a page can be read; only `EXISTS` proves that, and the gate deliberately tolerates its absence.
- **The six `no` verdicts belong to the two catalogs**, so the corpus joins to the ledger only through those two `SRC-` ids (CONTEXT: "Making them candidate rows is what lets the corpus join the ledger by `SRC-` id").

### 9. Traps that would make the plan unrunnable

Each is stated with the file and line that causes it. T1, T2, T4 and T5 are plan-breaking; T3, T6–T10 are red-gate traps that a careful task ordering avoids.

**T1 — `read_ids` compares whole lines, so a three-column ids file cannot be a kind `inventory`.** `tools/check/lib.cmake:99` → `list(APPEND ids "${l}")`; the `inventory` block is `records.cmake:313-327`. A `source-candidates.ids` line `gi-1980-catalog SRC-gi-1980-catalog admissible` would be compared against the JSON `id` `gi-1980-catalog` and produce `source-candidates-id-missing` for **every** line plus `-id-extra` for every row. **Fix:** no `inventory` directive; do the equality in `sources.sh` with `awk '/^#/ { next } NF { print $1 }'` — the idiom already at `sources.sh:23`.

**T2 — the toy tree must be satisfiable, or the positive run and all 405 negative controls go red.** `run-controls.sh:158` → `cp -R "$CONTROLS_DIR/_good/tree" "$1/tree"`, and `good_one` runs the real step on that copy for every distinct `CHECK`. The toy tree today has 3 sources and 2 rights rows (`tools/check/controls/_good/tree/data/sources.json`, `…/data/expected/rights.ids`). A new `sources` limb that reads `data/sources/candidates.json` needs, **in `_good/tree`**: the ledger file with ≥1 candidate (the `source-ledger-empty` guard forbids zero), `data/expected/source-candidates.ids`, `data/expected/source-classes.ids`, `data/expected/source-ledger-freeze.ids` whose sha256 values are the **toy** files' digests, a toy candidate rights row in `data/rights/` **and** its `rights.ids` line **and** its `item` line in the toy `docs/RIGHTS.md`, plus whatever the second-read family and the corpus pin need (`data/stic/second-reader.json`, its ids file, a toy corpus pin). `-4` §2 row b2 states the requirement in the same words: "the toy tree carries one legal reading row, so an all-`not-held` real ledger does not make it vacuous".

**T3 — `rights-ledger` overlays a whole-file toy inventory with no DEVIATION mechanism.** `tools/check/controls/rights-ledger/overlay/data/expected/rights.ids` lists exactly `toy-blank toy-cleared toy-owner-image toy-reference-doc`. Adding a toy rights row (T2) requires adding its line **to that overlay too**, or the control prints an extra `FAIL rights-id-missing: <new>` and its `EXPECT`/`FORBID` set no longer matches. The `DEVIATION` file only protects `overlay/data/expected/important-gates.ids` (`run-controls.sh:302-330`), not `rights.ids`.

**T4 — `important-gates` refuses a row naming a Pending requirement, so the five rows and the `ORACLE-01` flip are one commit.** `important-gates.sh` builds the accepted set from `## Traceability` rows whose status begins `Complete`, and refuses both a row naming a non-accepted REQ (`important-gates-unknown-id`) and a Complete requirement with no row (`important-gates-complete-uncovered` + `important-gates-uncovered-gate`). `ORACLE-01` is `Pending` at `.planning/REQUIREMENTS.md:162`. **Fix:** the plan's last commit flips `| ORACLE-01 | Phase 21 | Pending |` → `Complete` **and** adds the five `control` rows in the same commit. Phase 18 and Phase 19 each recorded this split as a 2.7 deviation; cite them rather than rediscovering it.

**T5 — `verdict-contradicts-record` has no Phase 21 artefact to contradict, under the frozen seven-key row.** ORACLE-01 requires "a candidate submitted as `prints-rule` while its committed page reading says `no` is refused", but the frozen candidate row has exactly seven keys (`id`, `class`, `title`, `src_id`, `admissibility`, `read_disposition`, `note`) with **no question id and no basis field**, and `data/sources/verdict.json` (which carries `prints-rule`) is Phase 22's artefact (`-1` §2, Phase 22 "Must exit with (both exits)"). Nothing in the tree mentions `prints-rule` today (`grep -rn "prints-rule\|prints-partial"` over the tree outside `.planning/` and `build/` returns nothing). **Two viable fixes; the plan must choose one and record it as a deviation:**
  - **(A, recommended) give the prose forms document a frozen machine-readable block.** `docs/stic/source-forms.md` carries one line per form in a fixed grammar (e.g. `<candidate-slug>: <question-id> basis=<unread|prints-rule|prints-part|prints-other-part|not-printed>`), extracted with the same `sed -n '/^## Forms/,/^## /p'` idiom. One source of truth, control-reachable (the toy tree carries a toy forms block), no eighth JSON key, no new step. `verdict-contradicts-record` then fires on a form whose `basis=prints-rule` and whose extracted verdict is `no`.
  - **(B) an eighth key on the candidate row.** Cheapest to check, but contradicts CONTEXT's "Seven keys per row and nothing else" and re-opens a W9 surface (CONTEXT itself notes the row shape is reversible "undoing it is a rename", so this is a legal but recorded reversal).
  - **(C) defer the token to Phase 22.** Honest — nothing in Phase 21 can contradict — but ORACLE-01's own sentence names the refusal, so the requirement would be registered `Complete` against a mechanism that does not exist yet.

**T6 — the `-3` §2.4 verdict grammar does not match the committed block.** See Finding 6: no line carries an `SRC-` id and every line carries two `pdf <n>` occurrences; the only existing checker is the loose `^<key>: (yes|no|partial) [(].+[)]$` (`video.cmake:152`). A limb that applies the strict grammar to the whole block fails on day one, on ten lines the project already committed.

**T7 — a real-tree corpus pin cannot hold in the toy tree.** The toy verdict block (`_good/tree/docs/stic/reference-notes.md`) is **ten `no`** lines with `pdf 1`; the real block is six `no`, two `yes`, two `partial`. If the corpus pin is "the `no` set equals these six names", the toy tree fails the positive run. **Fix:** the pin is a per-tree ids file (real: the six names; toy: its ten), read like `ivsn-literals.ids` — the toy-pin pattern already used for the schema digest (Finding 7).

**T8 — a new doc is scanned by three text rules and can fail on prose alone.** `tools/check/steps/text.sh:45-47` refuses an untagged claim word in any `docs/**/*.md` — `supports|compatible|passes|accurate|verified|runs|plays|playable|looks|sounds`, case-insensitive, whole-word, unless the same line carries `[claim:CL-NNNN]` or `[nc]`. A page that says "the step passes", "the ledger is verified" or "an accurate paraphrase" is red. `docs/stic/source-forms.md` and `docs/stic/source-ledger.md` must be written around those ten words. Additionally `integrity.cmake` refuses non-ASCII, BOM, CRLF and a path-charset violation, and requires `SPDX-License-Identifier: MIT` in scripts/CMake files — so `kinds/source-candidates.cmake`, `kinds/second-reader-stic.cmake` and `schema/*.txt` need the SPDX header (`schema/*.txt` already carry it as a `#` line).

**T9 — the SRC-token scan will read the new files.** `sources.sh:39-53` scans `data/**/*.json` (except `data/sources.json`), `docs/**/*.md` and `README.md` for whole-token `SRC-[A-Za-z0-9_-]+`, and refuses any token absent from `sources.ids`. So every `SRC-` id mentioned in `data/sources/candidates.json`, `docs/stic/source-forms.md`, `docs/stic/source-ledger.md` and the corrected `docs/RIGHTS.md` must be a registered id **in the same commit**. A candidate with `src_id: "-"` is safe (no token); a candidate naming a not-yet-registered document is not.

**T10 — the rights row's slug charset is narrower than a natural slug.** `rights-lib.cmake:46` admits only `[a-z0-9][a-z0-9-]*` — no underscore, no dot, no uppercase. `rights-unlisted` refuses any tracked path under `data/rights/` that the regex does not select, so a draft file or a `.json.bak` under `data/rights/` is red. And the `item` phrase must appear **verbatim** in `docs/RIGHTS.md` (`rights-doc-row`), while `docs/RIGHTS.md` is itself inside the naming scope — so the phrase must not contain a refused spelling.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| Candidate-list grammar and per-row validation | Checker DSL (`records.cmake` + `schema/` + `kinds/`) | — | The tree's only generic record validator; a kind is a file plus a schema, never a script |
| Two-direction set equality, freeze pin, rights join, project-own and tier refusals | Gate step (`tools/check/steps/sources.sh`) | Checker DSL (`kinds/source-candidates.cmake`) | Cross-file joins are not expressible in the schema DSL; the step already owns the SRC scan and the inventory read |
| Rights row grammar, token refusal, naming scope | `tools/check/rights-lib.cmake` via `manifests` (grammar) and `files` (naming) | — | One place owns each defect; two steps must never report one defect twice (`rights-lib.cmake:293-300`) |
| Verdict-block extraction and grammar | Gate step (`sources` limb) | — | Runs every gate run, control-reachable, no new step, no new ctest id |
| Prose form registration and `form_sha256` | Gate step (self-digest) | Verify block (`git merge-base --is-ancestor`) | The container gate is history-blind, so ancestry cannot be a gate step (`-4` §3(e)) |
| Second-read family | Checker DSL (new schema + instance + ids) inside `sources` | — | `schema/second-reader.txt` already exists; a family is an instance, not a step |
| Control registration | `tools/check/controls/<name>/` + `data/expected/controls/*.ids` | — | The only shape a negative control can take (`run-controls.sh`) |
| Requirement registration | `data/expected/important-gates.ids` | `.planning/REQUIREMENTS.md` traceability | The accepted set is derived, so the row and the flip are one commit |

## Standard Stack

### Core (all in-repo; nothing installed)

| Mechanism | Path | Purpose | Why this one |
|---|---|---|---|
| Record-kind DSL | `tools/check/records.cmake` | validate a JSON collection against `schema/<kind>.txt` + `kinds/<kind>.cmake` | the only generic validator; 11 kinds already exist |
| Shared helpers | `tools/check/lib.cmake` | `gate_fail`, `gate_stat`, `gate_incr`, `gate_count`, `gate_finish`, `gate_lines`, `json_type`, `read_ids`, `read_record_file`, `json_members` | every checker's primitives |
| Step pass-line merge | `tools/check/steps/video.sh:14-23` | fold N checkers' stats into one `-- <step> pass …` line | the exact precedent for a growing pass line |
| Pin by recomputation | `tools/check/steps/state.sh:410-415` | compare a pinned digest against `cmake -E sha256sum` | a sha in a comment is not a pin |
| Pair re-hash | `tools/check/steps/tests-inventory.sh:173-185` | `<path> <sha>` per line | the shape `source-ledger-freeze.ids` needs |
| Control harness | `tools/check/run-controls.sh` + `tools/check/controls/` + `data/expected/controls/*.ids` | negative controls with `EXPECT`/`FORBID` | 405 controls; the only stand-in shape |
| Rights ledger | `tools/check/rights-lib.cmake` | row grammar, token audit, naming scope, `rights-pinned` | one place, both directions |
| Pass-line rule | `tools/check/pass-line.sh` | last non-empty line must be `-- <step> pass` | the gate's own contract |
| CI summary parser | `tools/check/ci-summary.sh` | reads the `gate:` token line | tolerant of new `key=value` tokens |

### Supporting

| Mechanism | Path | When to use |
|---|---|---|
| `steps/vocab.sh` | two kinds over one file, each with its own array + inventory | the model for two `second-reader` families over two files |
| `steps/cp1610-reader.sh` | one kind, one step, one stat pair | the model for a single-family kind step |
| `steps/important-gates.sh` | derived accepted set + `gates=`/`lines=` stats | every new registry row |
| `steps/state.sh` pin limb | `awk` the pin, `cmake -E sha256sum`, compare | `source-ledger-freeze.ids` and `form_sha256` |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|---|---|---|
| a new `source-candidates` kind | a `tools/check/*.cmake` hand-written checker | loses `keys`/`req`/`match`/`when`/`duplicate-id` for free, and invents a second row-validation idiom |
| the ledger limb in `sources` | a new `source-ledger` step | **forbidden**: `steps` stays 38 (`MILESTONE-CONTEXT` §4) |
| a `sources` limb for the corpus | a new ctest case | ctest ids are not control-reachable; costs a `tests/*.ids` line and a `tests-inventory` result line |
| `tokens: []` on candidate rows | a refused spelling per document | would fire in `tools/` or a pinned page for no rights gain, and break the 4/4 `rights-pinned` invariant |

**Installation:** none. No package manager is invoked by this phase.

## Package Legitimacy Audit

**Not applicable.** Phase 21 installs nothing, adds no dependency, and adds no build target. `data/expected/pkg-install-files.ids` stays **11**; `tools/check/binary-ext.txt` is unchanged; no `CMakeLists.txt` target is added.

| Package | Registry | Verdict | Disposition |
|---|---|---|---|
| — | — | — | none — no external package is proposed |

## Architecture Patterns

### System Architecture Diagram

```
                       ┌──────────────────────────────────────────────┐
  data/sources.json ──►│ kinds/source.cmake (KIND=source)             │──► sources=<n> refs-verified=<k>/<h>
  data/expected/       │  registry schema + capture/digest rules      │
   sources.ids         └──────────────────────────────────────────────┘
                                   ▲ src id resolution / tier read
                                   │
  data/sources/      ┌─────────────┴────────────────────────────────┐
   candidates.json ─►│ kinds/source-candidates.cmake                │──► sources-candidates=<n> admissible=<k>
                     │  7 keys/row; admissible ⇒ hashed+tier1-3     │
                     └─────────────┬────────────────────────────────┘
                                   │ slug join
  data/rights/<slug>.json ─────────┤  (rights-lib.cmake owns the row grammar via manifests;
  data/expected/rights.ids ────────┤   sources only JOINS: slug ∈ rights.ids, disposition
                                   │   ∈ {cleared, owner-local-only}, row.source == src_id)
                                   ▼
                     ┌──────────────────────────────────────────────┐
                     │ tools/check/steps/sources.sh                 │
                     │  · freeze pin (cmake -E sha256sum)           │──► source-ledger-freeze-stale
                     │  · set equality both ways (awk $1)           │──► source-ledger-id-missing/-extra
                     │  · project-own / tier / unresolved refusals   │──► source-ledger-project-own/-tier
                     │  · existing whole-token SRC- scan            │──► source-unknown-ref
                     └─────────────┬────────────────────────────────┘
                                   │ one merged pass line
                                   ▼
        -- sources pass sources=<n> refs-verified=<k>/<h> sources-candidates=<n> admissible=<k> …

  docs/stic/reference-notes.md ──┐
    ## Page-reading verdict      │  sed -n '/^## Page-reading verdict/,/^## Sources and method/p'
    (10 lines: 6 no, 2 yes, 2 partial)
                                 ├──► extracted key→verdict map ──┐
  docs/stic/source-forms.md ─────┘                               │
    ## Forms (one line per form)  ──► extracted slug→(question,basis)
                                                                  ├──► verdict-contradicts-record
  data/expected/verdict-corpus.ids ──► pinned `no` name set ──────┴──► video-verdict-corpus-stale (or source-ledger-corpus-stale)

  data/stic/second-reader.json ──► schema/second-reader-stic.txt ──► kinds/second-reader-stic.cmake ──► stic-agree=<n> stic-resolved=<n>
                                   (inventory = its own ids file; no new step)

  tools/check/controls/<name>/ ──► run-controls.sh ──► overlay over _good/tree ──► EXPECT FAIL <token>:
  data/expected/controls/<grp>.ids ──► control inventory (both directions)

  data/expected/important-gates.ids ◄── same commit as the ORACLE-01 Complete flip
```

### Recommended Project Structure (new and changed files only)

```
data/
├── sources/
│   └── candidates.json                  # new: the closed ledger (kind source-candidates)
├── stic/
│   └── second-reader.json               # new: the second family's instance
├── rights/
│   └── <candidate-slug>.json            # new: one per candidate, tokens: []
└── expected/
    ├── source-candidates.ids            # new: <slug> <SRC-id> <admissibility>, header names form sha + candidates=<n>
    ├── source-classes.ids               # new: ≥6 document classes
    ├── source-ledger-freeze.ids         # new: <path> <sha256> pairs
    ├── stic-second-read-rows.ids        # new: the second family's inventory
    ├── verdict-corpus.ids               # new: the pinned `no` name set (recommended)
    ├── sources.ids                      # add-only: any newly named candidate
    ├── rights.ids                       # +n candidate slugs
    ├── controls/source-ledger.ids       # new: the five controls' inventory lines
    └── important-gates.ids              # +5 rows, same commit as the ORACLE-01 flip
tools/check/
├── schema/source-candidates.txt         # new
├── schema/second-reader-stic.txt        # new
├── kinds/source-candidates.cmake        # new
├── kinds/second-reader-stic.cmake       # new
├── sources-ledger.cmake                 # new: cross-file limbs + prose extraction
├── steps/sources.sh                     # grows: 3 invocations, merged pass line
├── rights-lib.cmake                     # comment: fifteen -> 18
└── controls/
    ├── source-ledger-deleted/           # EXPECT FAIL source-ledger-id-missing:
    ├── source-ledger-added/             # EXPECT FAIL source-ledger-id-extra:
    ├── source-ledger-freeze/            # EXPECT FAIL source-ledger-freeze-stale:
    ├── source-ledger-rights/            # EXPECT FAIL source-ledger-rights-missing: + -not-clearable
    ├── source-ledger-project-own/       # EXPECT FAIL source-ledger-project-own:
    ├── source-ledger-tier/              # EXPECT FAIL source-ledger-tier:
    └── source-verdict-contradicts/      # EXPECT FAIL verdict-contradicts-record:  (six EXPECT lines)
docs/
├── RIGHTS.md                            # correct: 4 prefixes (add host/) + 7 pages (add docs/handoffs.md)
├── provenance.md                        # append: the paraphrase-only honest limit
└── stic/
    ├── source-ledger.md                 # new: the mapping table + the read rule
    ├── source-forms.md                  # new: pre-registered forms + form_sha256
    └── reference-notes.md               # APPEND only: a dated section
tools/check/controls/_good/tree/         # the toy mirror (T2): ledger, ids, classes, freeze pins,
                                         # one candidate rights row, second-reader instance, corpus pin
```

### Pattern 1: A new record kind that emits the phase's exit number

**What:** `records.cmake -DKIND=source-candidates` validates the ledger; `hook_finish` emits `sources-candidates=<n> admissible=<k>` where `admissible` is a `gate_incr` counter bumped in `hook_record`.
**When to use:** any closed JSON inventory whose exit criterion is a count.
**Example** (model: `tools/check/kinds/source.cmake:86-94`):

```cmake
# tools/check/kinds/source-candidates.cmake
function(hook_record id rec)
  gate_incr(sc-total)
  string(JSON adm GET "${rec}" admissibility)
  if("${adm}" STREQUAL "admissible")
    gate_incr(sc-admissible)
    # cross-file rules the schema DSL cannot express (Finding 1)
    json_type(st "${rec}" src_id)
    if(st STREQUAL "STRING")
      string(JSON src GET "${rec}" src_id)
      registry_row("${src}")     # reads data/sources.json once, caches
      if(NOT "${REG_CAPTURE}" STREQUAL "hashed" OR NOT "${REG_SHA}" MATCHES "^[0-9a-f]+$")
        gate_fail(source-candidates-unhashed "${id}/${src}")
      elseif(NOT "${REG_TIER}" IN_LIST DECIDING_TIERS)
        gate_fail(source-ledger-tier "${id}/${REG_TIER}")
      endif()
    endif()
  endif()
  if("${adm}" STREQUAL "not-a-document" AND "${id}" MATCHES "^(docs|data|core|runner|tests|tools|cmake)/")
    gate_fail(source-ledger-project-own "${id}")
  endif()
endfunction()

function(hook_finish)
  gate_count(n sc-total)
  gate_count(k sc-admissible)
  gate_stat(sources-candidates "${n}")
  gate_stat(admissible "${k}")
endfunction()
```

**`DECIDING_TIERS` must be named in a file, not a literal** — see Finding 1 point 2: `data/tiers.json`'s `where_allowed` does not exclude `tier4-community`, so the tier-1–3 ceiling is D-60's rule and needs its own ids file or an explicit comment citing D-60.

### Pattern 2: Growing a step's pass line without breaking the gate

**What:** filter each inner pass line out of stdout, `sed` each stat string out, print one merged line.
**When to use:** whenever a step gains a second or third checker.
**Example** (model: `tools/check/steps/video.sh:14-23`, adapted):

```sh
out=$(cmake -DROOT="$ROOT" -DKIND=source -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source pass '
sstats=$(printf '%s\n' "$out" | sed -n 's/^-- source pass records=[0-9][0-9]* //p')

out=$(cmake -DROOT="$ROOT" -DKIND=source-candidates -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source-candidates pass '
cstats=$(printf '%s\n' "$out" | sed -n 's/^-- source-candidates pass records=[0-9][0-9]* //p')

out=$(cmake -DROOT="$ROOT" -DKIND=second-reader-stic -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- second-reader-stic pass '
rstats=$(printf '%s\n' "$out" | sed -n 's/^-- second-reader-stic pass records=[0-9][0-9]* //p')

[ "$rc" -eq 0 ] || exit 1
[ -n "$sstats" ] && [ -n "$cstats" ] && [ -n "$rstats" ] || exit 1
printf -- '-- sources pass %s %s %s\n' "$sstats" "$cstats" "$rstats"
```

### Pattern 3: Pin by recomputation, per-tree

**What:** a `data/expected/*.ids` line holds `<path> <sha256>`; the step recomputes and compares; the **toy** tree carries its own value.
**When to use:** any frozen artefact the gate must notice a silent edit to.
**Example** (model: `tools/check/steps/state.sh:410-415` + `tools/check/steps/tests-inventory.sh:173-185`):

```sh
while IFS=' ' read -r fpath fsha; do
  case $fpath in ''|\#*) continue ;; esac
  got=$(cmake -E sha256sum "$ROOT/$fpath" 2> /dev/null) || { bad source-ledger-freeze-stale "$fpath (hash failed)"; continue; }
  got=${got%% *}
  [ "$got" = "$fsha" ] || bad source-ledger-freeze-stale "$fpath"
done < "$ROOT/data/expected/source-ledger-freeze.ids"
```

### Pattern 4: A frozen block extracted from prose, never migrated

**What:** a `## Heading` … next-`##`-heading block in a Markdown doc, extracted with `sed -n '/^## A/,/^## B/p'`, parsed by a checker.
**When to use:** a block a check must read that a person also reads; the tree's idiom since `docs/inspection.md`.
**Example** (`tests/runner-process-tap.sh:3609-3610`; `tools/check/video.cmake:144-163` for the CMake-side form):

```sh
sed -n '/^## Page-reading verdict/,/^## Sources and method/p' "$ROOT/docs/stic/reference-notes.md"
```

### Anti-Patterns to Avoid

- **Migrating the verdicts into JSON.** `-3` §2.7 forbids it: one source of truth, no drift check.
- **A drift check between two stored shapes.** `-3` §2.7's preference is one source of truth, which is why CONTEXT chose stored axes over W11.3's derived words.
- **A global `grep` for a rights token.** `-3` §2.3: a token arrives with a measured hit list over the 193 scoped files and a `(token, path)` audit; never a global grep.
- **Typing a sha into a comment as a "pin".** A pin is a compared line in a `data/expected/*.ids` file.
- **A new step, fault, golden, install file or handoff row.** `steps` 38, `faults` 238, `goldens` 29, `prefix-files` 11, `handoffs` 9 are frozen.
- **Rewriting a committed verdict line.** Append a dated section; the block is extracted, not edited.
- **A control that only asserts "exit 0".** Every control needs `EXPECT` (and `FORBID` where a wider rule would over-report).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---|---|---|---|
| Validating a closed JSON inventory | a bespoke `tools/check/*.cmake` | `records.cmake` + `schema/source-candidates.txt` | free `duplicate-id`, `unknown-key`, `missing`, `blank`, `format`, `when`, `enumfrom`, id-parity |
| Merging a step's stats | a new summary format | `video.sh:14-23`'s `grep -v` + `sed` + one `printf` | keeps `pass-line.sh`, `gate.sh`'s token accumulation and `ci-summary.sh` unchanged |
| Pinning a file's identity | a sha in a comment or a doc | `data/expected/*.ids` + `cmake -E sha256sum` | a comment cannot fail; `state.sh:410-415` is the precedent |
| Extracting a frozen prose block | a Markdown parser or a JSON mirror | `sed -n '/^## A/,/^## B/p'` | the tree's idiom; a mirror is a drift check |
| Negative controls | a bespoke test harness | `tools/check/controls/<name>/` + `data/expected/controls/*.ids` | `EXPECT`/`FORBID`/`overlay`/`MAKE`/`DEVIATION`, exit-zero refusal, and the good-tree positive limb, all free |
| Row grammar for the rights ledger | a `schema/rights.txt` kind | `rights-lib.cmake` | its header states why: "there is no single `data/rights.json` collection and no schema-language kind" (`:1-6`) |
| The tier vocabulary | a hand-written list of tier ids | `data/expected/source-authority-tags.ids` ⟷ `data/tiers.json` (`schema/tags.txt` + `schema/evidence-tiers.txt`) | the vocabulary is already pinned twice; only the **deciding subset** is new |

**Key insight:** every mechanism this phase needs already exists in this tree, three times over for the hardest ones. The cost of the phase is almost entirely in the *toy mirror* and in getting the two-direction set equality off the `inventory` directive — not in writing new checker logic.

## Runtime State Inventory

Phase 21 is not a rename or a refactor, but it *does* correct two committed records and add append-only rows, so the question "what runtime state still carries the old value?" deserves an explicit answer.

| Category | Items Found | Action Required |
|---|---|---|
| Stored data | None. No database, no datastore, no cached key holds the naming-scope sentence or the `fifteen` comment. `refs/` is a gitignored file cache and is untouched (no fetch this phase). | none |
| Live service config | None. No external service, no CI variable, no dashboard names the naming scope or the ledger. | none |
| OS-registered state | None. No task scheduler entry, launchd plist, pm2 process or systemd unit references anything this phase changes. | none |
| Secrets/env vars | None. No secret key, no `.env` name and no CI variable is renamed. The gate reads only `ROOT`, `CHECK_DIR`, `FILELIST`, `IVS_GATE_DIR`, `IVS_TEST_NONCE`. | none |
| Build artifacts / installed packages | None. Phase 21 adds no compiled artefact, no install rule and no CMake target; `data/expected/pkg-install-files.ids` stays 11. The only stale-artefact risk is `build/` CMake caches, which are ignored and rebuilt. | none |
| **Committed prose carrying a superseded number** | `docs/RIGHTS.md:71` ("four scopes … six pinned operator pages"); `tools/check/rights-lib.cmake:380` ("all fifteen refused and owner-local tokens"); `21-CONTEXT.md`'s own "six pinned operator pages" | correct the first two **in place** (they are not frozen oracles; `rights-lib.cmake`'s is a comment); the third is a discuss record and is corrected by the phase record's appended note, not by editing `21-CONTEXT.md` |
| **Frozen records that must not be edited** | `GUARDRAILS-v0.5` W11.3; `docs/stic/reference-notes.md:13-22`; `data/rights/*.json` existing rows; `data/expected/rights-pinned.ids` | append only: a dated line, a dated section, a new row, a new pair |

**Canonical question — after every file in the repo is updated, what runtime system still has the old string?** Nothing. The two corrections are prose defects visible only in the files themselves, and no mechanism, cache or service consumes them. This is why the phase can correct them without a migration.

## Common Pitfalls

The ten traps above are the substance; these are the *process* pitfalls the plan must also survive.

### Pitfall 1: Sequencing the registry rows before the requirement flip
**What goes wrong:** the plan adds the five `control` rows in `21-01`, and `important-gates` reports `important-gates-unknown-id` for every one.
**Why it happens:** the accepted set is derived from `## Traceability` statuses, and `ORACLE-01` is `Pending` until the close.
**How to avoid:** one final commit carries the flip and the five rows; cite Phase 18/19's recorded 2.7 deviation.
**Warning signs:** `important-gates-unknown-id: line <n>` naming a row you just added.

### Pitfall 2: Writing the limb before the toy mirror
**What goes wrong:** the `sources` positive run reports `control-good-failed` and every control whose `CHECK` is `sources` fails with it, and the local gate takes many minutes to tell you why.
**Why it happens:** `good_one` runs the real `sources` step on the toy tree.
**How to avoid:** land the toy mirror in the same task as the limb, and run `sh tools/gate.sh` **before** committing (`.agents/skills/ops-hygiene/SKILL.md`).
**Warning signs:** `-- sources pass` missing from the toy run; `source-candidates-file-missing: data/sources/candidates.json`.

### Pitfall 3: Treating the `sources` step's `refs-verified` as a health signal
**What goes wrong:** a plan task asserts "the refs cache verifies" and fails in CI.
**Why it happens:** `kinds/source.cmake:56-67` verifies only when the file exists; CI has no cache, so `0/4` is the expected state there and on a clean machine.
**How to avoid:** the step's own comment says so; never gate on `refs-verified` being non-zero.

### Pitfall 4: Assuming a `hashed` registry row means a readable page
**What goes wrong:** a candidate row is marked `admissible` because its registry entry is `capture: hashed`, and the read in Phase 22 has nothing to open.
**Why it happens:** `SRC-bsr-2609` is `hashed` with `local_path: refs/SRC-bsr-2609.html` and the file is **absent**.
**How to avoid:** `admissible` needs hashed + digest + `refs/` path (the registry's own rule), and the *read* needs `EXISTS`. Record the second as Phase 22's precondition, not Phase 21's.

### Pitfall 5: Writing prose that trips the claim-word tripwire
**What goes wrong:** `text-claim-untagged: docs/stic/source-forms.md:<line>` for a sentence like "the page verifies the value".
**Why it happens:** `steps/text.sh:45-47` refuses ten whole words untagged, including `verified`, `passes`, `runs`, `plays`, `looks`, `sounds`, `accurate`, `supports`, `compatible`, `playable`.
**How to avoid:** write around the ten words, or add `[nc]` / `[claim:CL-NNNN]` on the same line; run the `text` step early (it is a preflight step, so it runs before the producers).

### Pitfall 6: Letting a `-` reach a `match`/`enumfrom` on an `admissible` row
**What goes wrong:** an `admissible` candidate with `src_id: "-"` passes the union regex and then has no registry row to check, so the tier/unhashed checks silently pass.
**Why it happens:** `enumfrom`/`match` cannot express "and if admissible, not `-`" without a `when` guard.
**How to avoid:** `when admissibility=admissible match src_id ^SRC-[a-z0-9-]+$` **and** `when admissibility=admissible enumfrom src_id data/sources.json sources id`, plus a hook assertion that a `cleared` rights row's `source` equals the row's `src_id` (`source-ledger-rights-source-mismatch`).

### Pitfall 7: Counting `admissible` from the wrong file
**What goes wrong:** the printed `admissible=<k>` disagrees with `data/expected/source-candidates.ids`, and Phase 22's start record names a number the gate will not reproduce.
**Why it happens:** two stores of the same fact.
**How to avoid:** the count comes from the **ledger file** (CONTEXT: "`admissible = count(admissibility == admissible)` is arithmetic over the ledger file"), and the ids file's third column is checked **equal** to it per row (`source-ledger-id-missing` covers a missing line; a flipped third column is `source-ledger-disposition` or `source-candidates-drift`). Do not print a count derived from the ids file.

## Code Examples

### Registering the five controls in the inventory

```text
# data/expected/controls/source-ledger.ids
# Owning plan 21-0x (ORACLE-01, D-59, GUARDRAILS-v0.5 W11): the closed ledger's five committed
# stand-ins. Each EXPECT line names the token the limb must print for its own stated reason; the
# good-tree positive run (run-controls.sh good_one) is the guard that the limb is not refusing
# everything. The sixth corpus member (the six `no` verdicts) shares source-verdict-contradicts.
source-ledger-deleted
source-ledger-added
source-ledger-freeze
source-ledger-rights
source-ledger-project-own
source-ledger-tier
source-verdict-contradicts
```

### A control that proves the deleted-row direction

```text
# tools/check/controls/source-ledger-deleted/CHECK
sources
# tools/check/controls/source-ledger-deleted/EXPECT
FAIL source-ledger-id-missing: toy-candidate
# tools/check/controls/source-ledger-deleted/MAKE
delete data/expected/source-candidates.ids
write data/expected/source-candidates.ids "# overlay: the frozen list with its one candidate line removed"
```

(`MAKE`'s `write` verb writes `${3:-x}` as one line; for a multi-line replacement use `overlay/` instead — `apply_make` cannot write several lines.)

### A control that proves the pin is compared, not quoted

```text
# tools/check/controls/source-ledger-freeze/CHECK
sources
# tools/check/controls/source-ledger-freeze/EXPECT
FAIL source-ledger-freeze-stale: data/sources/candidates.json
# tools/check/controls/source-ledger-freeze/MAKE
write data/sources/candidates.json "{}\n"
```

A `write` of one byte changes the digest and leaves the pin stale — which is exactly `-4` row a3's stand-in ("overlay edits one candidate line without re-pinning").

### The rights join, in the step (not in `rights-lib.cmake`)

```sh
# sources.sh: the join only. The row grammar stays in manifests/rights-lib.cmake (no double report).
: > "$tmp/rights.ids"
awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/rights.ids" > "$tmp/rights.ids"
while IFS=' ' read -r slug srcid adm; do
  case $slug in ''|\#*) continue ;; esac
  grep -q -x -F -e "$slug" "$tmp/rights.ids" \
    || printf -- '-- FAIL source-ledger-rights-missing: %s\n' "$slug"
  row="$ROOT/data/rights/$slug.json"
  [ -f "$row" ] || continue
  disp=$(sed -n 's/.*"disposition": *"\([a-z-]*\)".*/\1/p' "$row" | head -n 1)
  case $disp in
    cleared|owner-local-only) ;;
    *) printf -- '-- FAIL source-ledger-rights-not-clearable: %s\n' "$slug" ;;
  esac
done < "$ROOT/data/expected/source-candidates.ids"
```

(The `sed` extraction is illustrative only — the tree's JSON reading is `string(JSON …)` in CMake, and a shell `sed` over JSON is fragile. Put this join in `kinds/source-candidates.cmake`'s `hook_finish`, which already has `ROOT` and `json_type`, and print only from `sources.sh`.)

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|---|---|---|---|
| one `-- <step> pass` line per checker | one merged line per step (`video.sh`) | Phase 6 (`video`) | a step may own several kinds without a new step |
| a sha in a comment as a "freeze" | `<path> <sha256>` in `data/expected/*.ids`, recomputed | Phase 8 (`state`, `ivsn-literals.ids`) | a silent edit fails by name |
| a per-checker bespoke script | a `records.cmake` kind (schema + hook) | Phase 1 onward, 11 kinds | row grammar is free |
| `inventory` in the schema for id parity | `inventory` for one-column ids; `awk $1` for multi-column | measured this session (`lib.cmake:99`) | a three-column ids file cannot be a kind inventory |

**Deprecated/outdated:**
- `GUARDRAILS-v0.5` W11.3's seven-word vocabulary as a **stored** field — superseded for this field by the two stored axes (CONTEXT decision; owes `PROJECT.md` `D-64`).
- The "fifteen refused and owner-local tokens" comment in `rights-lib.cmake` — it is 18.
- The "four scopes … six pinned operator pages" sentence in `docs/RIGHTS.md` — it is four prefixes (including `host/`) and seven pages (including `docs/handoffs.md`).

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | The corpus/extraction limb belongs in the `sources` step rather than a new ctest or the `video` step | Finding 6 | If the plan puts it in `video`, the corpus pin becomes VID-09's row and ORACLE-01 loses its mechanism; if in a ctest, it stops being control-reachable and needs a `tests/*.ids` line |
| A2 | The forms document can carry a frozen machine-readable block (option A in T5) without violating `-3` §2.7's one-source-of-truth rule | Finding 9 / T5 | If the owner reads "one pre-registered extraction form per question" as JSON-only, T5 option B (an eighth key) is needed, which re-opens the W9 row shape |
| A3 | A seventh document class (`catalog`) may be appended to `source-classes.ids` | Finding 8 / Q1 | If the six named classes are exhaustive, the two GI catalogs must be classified `datasheet`, which changes which candidates the acquisition attempt must find |
| A4 | `data/expected/verdict-corpus.ids` (a per-tree pin) is the right corpus mechanism | T7 | If the corpus must be judged on the real tree only, the toy tree cannot run the positive limb and the limb must move out of the control-reachable step |
| A5 | `data/expected/stic-second-read-rows.ids` (a new inventory) rather than `stic-rules.ids` | Finding 5 | Using `stic-rules.ids` forces 67 second-read rows; the plan would balloon |
| A6 | The five registry rows land in the same commit as the `ORACLE-01` flip | T4 / Pitfall 1 | If the plan tries to land them earlier, `important-gates-unknown-id` fails and the phase cannot close |

## Open Questions

1. **(RESOLVED) Which document class do the two GI catalogs belong to?**
   - What we know: the six frozen classes are `datasheet`, `service-manual`, `patent`, `application-note`, `trade-press-teardown`, `part-number-cross-reference`; the catalogs are the only hashed, already-read candidates and the only carriers of the six `no` verdicts.
   - Resolution taken: **a seventh `catalog` class was rejected.** The two GI catalogs are classified `datasheet`, and `data/expected/source-classes.ids` holds exactly the six classes frozen before the search. The reason: a class appended after the list is visible weakens the property K1 measures — the vocabulary is named *before* the search, and a class added once the candidates are known is a category fitted to what was found. `datasheet` is already satisfied by the data-book pages, which removes one acquisition target rather than adding a category; `docs/stic/source-ledger.md` states in `## The classes` that the 1980 and 1982 catalogs are its `datasheet` members. K1 is unchanged: fewer than six classes holding at least one candidate row is still the kill condition, and the class-coverage count prints it.

2. **(RESOLVED) Does the phase need `data/sources/verdict.json`-shaped read rows, or only the ledger?**
   - What we know: `-4` row b2 says "a reading row must name `rights_row` … `source-ledger-rights-missing`, `-not-clearable`, `-source-mismatch`", which implies a **reading row** distinct from the candidate row; `-1` §2 puts `data/sources/verdict.json` in Phase 22.
   - Resolution taken: Phase 21 stores **no** reading row. The `read_disposition` field is the Phase 21 answer, and the four `source-ledger-rights-*` tokens fire against the **candidate** row (`slug` ∈ `rights.ids`, disposition clearable, `rights.source == src_id`, plus the reverse `-orphan` direction for a rights row that cites a candidate document without being one). Recorded as a deviation from `-4` row b2's wording, with `-4`'s intent (the join exists and is control-proved in both directions) satisfied.

3. **(RESOLVED) Does the corpus case need `pdf <n>` to be single, or is "at least one `pdf <n>`" the honest rule?**
   - What we know: the ten committed lines each carry two `pdf <n>` occurrences and no `SRC-` id (Finding 6).
   - Resolution taken: **two grammars.** The committed corpus block is judged under the loose grammar those ten lines actually satisfy (key, `: `, `yes`/`no`/`partial`, a parenthesised page list) and is never rewritten; the strict shape rules of `-3` §2.4 (at most 40 words, no quotation mark of either kind, exactly one `SRC-` id, exactly one page number) apply only to lines appended after the dated marker in `## Read order`. `-3` §2.4's "exactly one `pdf <n>`" was written for the Phase 22 appended lines, which cite one document and one page.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|---|---|---|---|---|
| `cmake` (≥3.25 for `records.cmake`, and `-E sha256sum`) | every checker | ✓ | verified by `tools/gate.sh:104` preflight | — |
| `git` | `FILELIST`, `git merge-base --is-ancestor` in the verify block | ✓ | — | — |
| POSIX `sh`, `awk`, `sed`, `grep` | every step | ✓ | — | — |
| `ninja`, a C compiler | **not needed by Phase 21** (no build artefact, no target) | ✓ | — | — |
| docker | **not needed by Phase 21** (the container gate is Phase 24's exit) | — | — | write `not run: <reason>`, never a pass |
| `pdftoppm` | **not needed** — Phase 21 opens no page | — | — | — |
| network | **not used** — the acquisition attempt is the phase's own work, not this research's, and not CI's | — | — | an unobtainable candidate is `unreachable` + `not-held` |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none. Phase 21 is a pure preflight-phase change.

## Validation Architecture

`workflow.nyquist_validation` is `true` in `.planning/config.json`, so this section is required.

### Test Framework

| Property | Value |
|---|---|
| Framework | The project's own gate: `tools/gate.sh` (38 steps) + `tools/check/run-controls.sh` (405 controls) + ctest suites |
| Config file | `tools/check/schema/*.txt`, `data/expected/**/*.ids` — there is no test-runner config file |
| Quick run command | `sh tools/check/steps/sources.sh` with `ROOT=.` `CHECK_DIR=tools/check` `FILELIST=<(git ls-files)`; in practice `sh tools/gate.sh` (preflight group runs first, `tools/gate.sh:139-146`) |
| Full suite command | `sh tools/gate.sh` (both shells, sequentially — `GUARDRAILS-v0.5` §4 clause 1), then `tools/gate-linux.sh` and `act` before a push |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|---|---|---|---|---|
| ORACLE-01 | the ledger passes with `sources-candidates=<n> admissible=<k>` printed from the ledger file | step | `sh tools/gate.sh` → `-- sources pass …` | ❌ Wave 1 (21-01) |
| ORACLE-01 | a row deleted after the freeze is refused | control | `sh tools/check/run-controls.sh` → `source-ledger-deleted` | ❌ Wave 1 |
| ORACLE-01 | a row added after the freeze is refused | control | `source-ledger-added` | ❌ Wave 1 |
| ORACLE-01 | an edited ledger line without a re-pin is refused | control | `source-ledger-freeze` | ❌ Wave 1 |
| ORACLE-01 | an empty ledger/list/classes file is refused | step (liveness guard) | `source-ledger-empty` (no control needed; it is the guard that makes set equality non-vacuous) | ❌ Wave 1 |
| ORACLE-01 | a candidate with no rights row, a `refused` row, or a mismatched `source` is refused | control | `source-ledger-rights` | ❌ Wave 2 (21-02) |
| ORACLE-01 | the project's own record submitted as deciding is refused | control | `source-ledger-project-own` | ❌ Wave 2 |
| ORACLE-01 | an emulator or wiki source refused by tier | control | `source-ledger-tier` | ❌ Wave 2 |
| ORACLE-01 | a form with `basis=prints-rule` against a `no` verdict is refused | control | `source-verdict-contradicts` | ❌ Wave 3 (21-03) |
| ORACLE-01 | the second-read family is registered and its rows have id parity | step | `records.cmake -DKIND=second-reader-stic` | ❌ Wave 3 |
| ORACLE-01 | the form commit is an ancestor of the read commit | verify-block probe | `git merge-base --is-ancestor <form-sha> <read-sha>` | ❌ Wave 3 (verify block, not a gate step) |
| ORACLE-01 | the five mechanisms are registered against the requirement | step | `important-gates` | ❌ Wave 4 (close commit, with the flip) |

### Sampling Rate

- **Per task commit:** the single step touched — `sh tools/check/steps/sources.sh` (or `run-controls.sh` for a control-only task). Both are preflight-cheap.
- **Per wave merge:** `sh tools/gate.sh` under both shells, sequentially, compared (`GUARDRAILS-v0.5` §4 clause 1).
- **Phase gate:** full `gate.sh` green, then the verify-block limbs (ancestry, `form_sha256` recomputation), then `/gsd:verify-work`.

### Wave 0 Gaps

- [ ] `tools/check/schema/source-candidates.txt` + `kinds/source-candidates.cmake` — the kind (T1, Finding 1)
- [ ] `data/sources/candidates.json` + `data/expected/source-candidates.ids` + `source-classes.ids` + `source-ledger-freeze.ids`
- [ ] `tools/check/controls/_good/tree/**` toy mirror (T2) — ledger, ids, classes, freeze pins over toy bytes, one candidate rights row + its `rights.ids` line + its `item` in the toy `docs/RIGHTS.md`
- [ ] `tools/check/controls/rights-ledger/overlay/data/expected/rights.ids` gains the toy row's line (T3)
- [ ] `data/expected/controls/source-ledger.ids` + the five/six control directories
- [ ] `tools/check/sources-ledger.cmake` + the `sources.sh` merge (Finding 2, Pattern 2)
- [ ] `docs/stic/source-ledger.md` (mapping table + read rule) and the two record corrections (Finding 4)
- [ ] `docs/stic/source-forms.md` + the corpus pin + `data/stic/second-reader.json` + `schema/second-reader-stic.txt` + `kinds/second-reader-stic.cmake`
- [ ] `data/expected/important-gates.ids` rows **in the same commit as** the `ORACLE-01` flip (T4)
- [ ] No framework install is needed — the harness is committed.

## Security Domain

`security_enforcement` is `true` in `.planning/config.json`, so this section is required. Note that the *domain* here is rights and provenance, not network or auth: Phase 21 has no network surface, no credential, no user input and no process boundary.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---|---|---|
| V2 Authentication | no | no authentication surface exists |
| V3 Session Management | no | no session exists |
| V4 Access Control | no | no principal exists |
| V5 Input Validation | **yes** | `records.cmake` schema DSL + `kinds/*.cmake` hooks + `rights-lib.cmake` row grammar: fail-closed on a missing/misspelled key, an unknown member, an out-of-vocabulary value, a non-resolving reference |
| V6 Cryptography | **yes (hashing only)** | `cmake -E sha256sum` (SHA-256) for the freeze pin and `form_sha256`; never hand-rolled, never a substitute for rights (`docs/RIGHTS.md`: "A hash proves identity, not rights") |
| V7 Error handling and logging | yes | `gate_fail` prints `-- FAIL <token>: <detail>` on STATUS and the process ends with one `FATAL_ERROR`; no silent swallow, no truncation |
| V8 Data protection | **yes** | the phase's core control: no page text, image, scan, OCR dump, figure or excerpt may enter any tracked path (`.planning/` included, since it ships in the source archive) |
| V12 Files and resources | yes | `refs/` stays gitignored; no file is written outside `refs/`; `files` refuses a tracked `refs/` path and a binary-by-name file |
| V14 Configuration | yes | the tier ceiling and the closed vocabularies are committed files, not flags |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| A rights-bearing passage pasted into a tracked text file (`.planning/` included) | Information disclosure | paraphrase-only rule + the blind second read as a *review* act; recorded as an honest limit in `docs/provenance.md` — **never described as checked** (`-3` §2.5) |
| A refused spelling planted in a scoped path | Information disclosure | `rights_scan_naming` over 4 prefixes + 7 pages, character-bounded, `(token, path)` pins, stale pin is a failure |
| A document copied into the tree under a text extension | Tampering | `binary-ext.txt` (34 extensions) + the NUL/non-text content rule in `files` + the manifest `effective: yes` rule |
| An emulator or wiki submitted as the deciding oracle | Spoofing (of authority) | `source-ledger-tier` (tier read from the registry, never the row) + `source-ledger-project-own` + D-51 |
| A candidate list edited after the freeze to fit a later finding | Tampering | content+count freeze pin, two-direction set equality, append-only rows, `source-candidates-drift` |
| A retarget enumeration written after the read | Repudiation | W13: enumeration committed before the read, ancestry via `git merge-base --is-ancestor` |
| A digest asserted as a rights grant | Elevation of privilege (of a claim) | `docs/RIGHTS.md` and `docs/provenance.md` both state a hash proves identity, not rights |

## Sources

### Primary (HIGH confidence — read in this session, cited by file:line)

- `tools/check/records.cmake` — directive parser `:44-98`, hard requirements `:99-101`, `when` `:157-175`, inventory block `:313-327`, hook dispatch `:283-291`, `gate_stat`+`hook_finish` `:329-334`
- `tools/check/lib.cmake` — `gate_fail`/`gate_stat`/`gate_incr`/`gate_count`/`gate_finish` `:8-47`, `read_ids` `:75-121` (whole-line append at `:99`), `read_record_file` `:124-146`, `json_members` `:149-161`
- `tools/check/schema/source.txt` (whole file), `tools/check/kinds/source.cmake` (whole file), `tools/check/schema/second-reader.txt` (whole file), `tools/check/kinds/second-reader.cmake` (whole file), `tools/check/schema/tags.txt`, `tools/check/schema/evidence-tiers.txt`
- `tools/check/steps/sources.sh` (whole file), `tools/check/steps/video.sh:1-23`, `tools/check/steps/cp1610-reader.sh` (whole file), `tools/check/steps/vocab.sh` (whole file), `tools/check/steps/state.sh:410-415`, `tools/check/steps/tests-inventory.sh:173-185`, `tools/check/steps/important-gates.sh:1-240`, `tools/check/steps/text.sh:1-90`
- `tools/check/rights-lib.cmake` — header `:1-27`, `rights_select` `:44-56`, `rights_shape` `:70-105`, `rights_source_ids` `:110-138`, `rights_check` `:141-289`, `rights_rows` `:293-333`, `rights_scan_naming` `:352-443` (pages `:359-360`, "fifteen" comment `:380-381`, prefixes `:382`)
- `tools/check/run-controls.sh` — contract `:1-22`, `apply_make` `:82-155`, `build_tree` `:156-168` (`cp -R` at `:158`), `good_one` `:170-191`, `ctl_one` `:193-258`, inventory `:283-300`, toy-registry drift `:302-330`
- `tools/check/pass-line.sh` (whole file), `tools/check/ci-summary.sh:1-130`, `tools/gate.sh:120-306`, `tools/check/video.cmake:73-75,140-163`
- `tests/runner-process-tap.sh:3609-3622` (the `sed -n '/^## …/,/^## …/p'` idiom), `tests/CMakeLists.txt:735,759`
- `data/sources.json` (13 rows), `data/expected/sources.ids`, `data/expected/rights.ids`, `data/expected/rights-pinned.ids`, `data/expected/important-gates.ids`, `data/expected/handoffs.ids`, `data/expected/source-authority-tags.ids`, `data/tiers.json`, `data/rights/libretro-abi.json`, `data/rights/*.json` (all 11), `data/cp1610/second-reader.json`, `data/stic/rules.json:1-40`, `data/expected/stic-rules.ids`, `data/expected/ivsn-literals.ids`
- `docs/RIGHTS.md:1-90` (the scope sentence at `:71`), `docs/provenance.md:1-107`, `docs/stic/reference-notes.md:1-46`, `docs/stic/second-reader-protocol.md:1-50`
- `tools/check/controls/_good/tree/**` (130 files), `tools/check/controls/{sources-*,rights-ledger,rights-naming}/**`
- `.planning/phases/21-…/21-CONTEXT.md`, `.planning/REQUIREMENTS.md:24-36,162`, `.planning/PROJECT.md:375-380`, `.planning/ops/INDEX.md`, `.planning/ops/GUARDRAILS-v0.5.md:57-124`, `.planning/research/v0.5.0-scoping-1-phase-decomposition.md` §2, `-3-rights-format-packaging.md` §1–§2, `-4-verification.md` §1–§3, `.planning/config.json`

### Secondary (MEDIUM confidence)

- `.planning/MILESTONE-CONTEXT.md` §2–§5 (the cost line 1.425 of 21 cpu-s, hard ceiling 5.6, the entry gate) — read by grep, not in full.

### Tertiary (LOW confidence)

- The candidate set itself. No acquisition attempt was made and no page was opened, by instruction. Every statement about which documents exist is `[ASSUMED]`/`[UNK]` and is recorded in Finding 8 as "what is registered today", not "what exists".

## Metadata

**Confidence breakdown:**
- Standard stack / mechanism: **HIGH** — every directive, token, stat and line number above was read from the file named beside it in this session; the ten traps each name the line that causes them.
- Architecture: **HIGH** for the mechanism, **MEDIUM** for the placement decisions (A1, A4, A5), which are recommendations with named alternatives.
- Pitfalls: **HIGH** for T1–T4 and T6–T10 (all line-cited); **MEDIUM** for T5, which is a genuine gap between a frozen requirement sentence and a frozen row shape and needs a recorded decision.
- Candidate set: **LOW** by construction — `[UNK]` at the form commit, per `-3` §2.1.

**Research date:** 2026-11-27
**Valid until:** 2026-12-27 (30 days). The mechanism citations are stable; re-read `tools/check/rights-lib.cmake:359-382` and `tools/check/lib.cmake:99` before relying on them if either file changes.

## RESEARCH COMPLETE

**Phase:** 21 - The Closed Source Ledger and the Acquisition Contract
**Confidence:** HIGH on mechanism, MEDIUM on placement, LOW on the candidate set (by design)

### Key Findings

- A new `records.cmake` KIND is three files and one step invocation; the `inventory` directive **cannot** be used for `source-candidates.ids` because `read_ids` compares whole lines (`lib.cmake:99`), so the two-direction set equality must live in `sources.sh` with `awk $1`.
- `steps/video.sh:14-23` is the exact precedent for merging three checkers' stats into one `-- sources pass …` line, and nothing downstream pins the token set, so `sources-candidates=<n> admissible=<k>` is free.
- `tools/check/run-controls.sh:158` copies `_good/tree` wholesale for all 405 controls, so the toy mirror (ledger, ids, classes, toy freeze pins, one toy candidate rights row) is a hard prerequisite, not polish.
- `important-gates` derives its accepted set from `## Traceability`, and `ORACLE-01` is `Pending`, so the five registry rows and the `Complete` flip are one commit — the Phase 18/19 derived-accepted-set split again.
- `-3` §2.4's verdict grammar (exactly one `SRC-` id, exactly one `pdf <n>`) does not describe the ten committed verdict lines (no `SRC-` id, two `pdf <n>` each); the plan needs two grammars, and `verdict-contradicts-record` needs a machine-readable forms block that no frozen artefact currently provides.

### File Created

`.planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-RESEARCH.md`

### Confidence Assessment

| Area | Level | Reason |
|------|-------|--------|
| Standard Stack | HIGH | every directive, token and stat read from `records.cmake`, `lib.cmake`, `kinds/`, `rights-lib.cmake`, `sources.sh`, `video.sh` this session |
| Architecture | MEDIUM | mechanism is HIGH; three placement choices (limb in `sources`, corpus pin per-tree, second-family inventory) are recommendations with named alternatives |
| Pitfalls | HIGH | ten traps, each with the file:line that causes it; T5 is a real gap between two frozen records and is flagged as a decision |

### Open Questions

1. Which class the two GI catalogs occupy (`catalog` as a seventh, or `datasheet`).
2. Whether Phase 21 stores a "reading row" distinct from the candidate row (`-4` row b2's wording vs `-1` §2's Phase 22 placement).
3. Whether `-3` §2.4's single-`pdf <n>` grammar was meant for the corpus block or only for Phase 22's appended lines.

### Ready for Planning

Research complete. The planner can now create `21-01`, `21-02`, `21-03` plus the close commit, with the toy mirror in `21-01`, the `important-gates` rows in the close commit, and one recorded decision for T5.
