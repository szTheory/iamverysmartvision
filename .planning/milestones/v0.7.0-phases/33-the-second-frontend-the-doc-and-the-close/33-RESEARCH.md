# Phase 33: The Second Frontend, the Doc and the Close — Research

**Researched:** 2026-12-02
**Domain:** the project's own evidence machinery — the source registry, the rights ledger, the handoff ledger, the important-gate registry and the milestone close. No new technology, no new dependency, no new gate step.
**Confidence:** HIGH on every mechanism (each was read in its source file this session and, where a predicate exists, **executed** against this tree); MEDIUM on the one decision the phase must take (which gate name and which mechanism carry FE-03's must-be-covered obligation); LOW on nothing.

## Summary

Phase 33 is **not a build phase**. It is a records phase with four mechanical obligations and one
arithmetic one, and every one of them lands in a file that already exists. The obligations:

1. **One `SRC-` id** in `data/sources.json` + `data/expected/sources.ids`. The registry's schema admits
   **exactly two** capture kinds, and a sibling-tree read is `reference-only` — which **forbids**
   `local_path`, `sha256` and `size_bytes` outright and demands the word "hash" in the note. There is no
   third kind and no way to point `local_path` outside the repository.
2. **One rights row** in `data/rights/<slug>.json` + `data/expected/rights.ids` + one row in
   `docs/RIGHTS.md` whose middle cell carries the row's `item` phrase **verbatim**. Three dispositions
   exist; a read that takes nothing is `cleared` with `taken: "nothing"`, `tokens: []` and a `basis` that
   is a row of `.planning/PROJECT.md`'s decision table (`D-77`).
3. **One handoff row** `H30-1` in `data/expected/handoffs.ids` **plus an edit to
   `tools/check/steps/claims.sh`**, where the row id set and every row's disposition are pinned in two
   hard-coded shell variables — a fact no plan may miss, because the ledger row alone turns the gate red.
   Five control-tree copies of that ledger move with it.
4. **One important-gate registry row naming `FE-03`**, in the **same commit** as the `FE-03 → Complete`
   flip. This is not optional and not cosmetic: `important-gates-complete-uncovered` refuses a Complete
   requirement with no row, and `important-gates-unknown-id` refuses a row naming a non-Complete one, so
   the two directions move together — and any such row drags the **eleven toy registries, ten toy count
   files and two toy requirement records** with it.

The arithmetic obligation is the close: the milestone already stands at **≈10.62 hosted cpu-s of the 5.6
hard ceiling (189.6 %, room −5.02)** with Phase 33's frozen 0.08 still to run, so the close owes one line
naming the ceiling decision (`reprice` or `record as over`), recomputed from `ci-runs.tsv`, never quoted.

**Primary recommendation:** land the `SRC-` id, the rights row and their two inventory lines in the
**first** commit (W12.1's inversion), add **no new gate step, case, control or fault**, register FE-03
under the **existing** `claims` gate name using the handoff-ledger controls that already exist, and print
`frontend-decision=…` as a **`review`-discharged record line** with a W22 pointer rather than inventing a
gate token for it.

## Architectural Responsibility Map

This phase has no application tiers. The tiers that matter are the project's own evidence tiers, and
mis-assigning a capability to the wrong one is the failure mode that matters here.

| Capability | Primary Tier | Secondary Tier | Rationale |
|---|---|---|---|
| the bounded read of a sibling project's interface and licence | **owner-local read** (`refs/`-shaped, nothing committed) | — | D-77 buys a record, not a byte. The read produces a decision, never an artifact; `data/sources.json` records it as `reference-only`. |
| the `SRC-` id and the rights row | **committed data** (`data/`, `data/expected/`) | — | Both are authority inputs a checker machine-reads; both land **before** the read (W12.1). |
| the decision line | **record** (`.planning/PROJECT.md` Decision Register) | the phase record | A decision is a record, not a check. It is `review`-discharged with a pointer (W22). |
| `H30-1` | **committed data** (`data/expected/handoffs.ids`) + **prose** (`docs/handoffs.md`) | — | The ledger is the inventory and is pinned in `claims.sh`; the packet is the instruction sheet. Neither is evidence. |
| the precondition | **gate** (existing `runner-process.libretro.*` cases) | — | Already built in Phases 31–32; it reads the **built artifact**, never the doc. |
| the close | **record** (`.planning/milestones/v0.7.0-*`) | `.planning/STATE.md`, `CI-EFFICIENCY.md` | Prose a stranger verifies by re-running commands. |
| the release decision | **record**, one recomputed line | `RELEASE-OPS.md` (i.5) precedent | `READY, NOT PUBLISHED: blocked by P<n>` or `PUBLISHED vX.Y.Z (prerelease)`. |

---

<user_constraints>
## User Constraints (from CONTEXT.md)

`{phase_dir}/33-CONTEXT.md` **does not exist** at this commit — `discuss-phase` has not run for Phase 33
(`.planning/STATE.md`: `stopped_at: Phase 32 complete, ready to plan Phase 33`). The constraints that bind
are therefore the frozen upstream artifacts, and they are quoted here verbatim from their own files rather
than reconstructed.

### Locked Decisions (frozen upstream — `.planning/MILESTONE-CONTEXT.md`, `.planning/ops/GUARDRAILS-v0.7.md`)

- **D-77** — "v0.7.0 is the conforming core, not a second adapter … `D-13` already gates a LibFuturo
  adapter on 'a real consumer exists' and none does, so the milestone builds the libretro-shaped surface
  once and answers the owner's conditional with a **bounded read** (Phase 33, droppable by C8) rather than
  a shrug. The read costs one `SRC-` id, one rights row and one decision line, and it happens **before**
  any use (W12.1)". Reversal evidence: "the read finds a public interface that is **not** libretro-shaped
  and a consumer that exists (then the second adapter is a milestone of its own, priced separately); or
  the owner names a consumer". `[VERIFIED: .planning/PROJECT.md:422]`
- **C8** — "Phase 33 is droppable if LibFuturo's interface has no public description: the decision lands in
  the opening commit as an `[UNK]` with its reversal, and the doc and the handoff row move into Phase 32.
  Recorded at the opening, never discovered at the close". `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:88]`
- **A14 the decision and the handoff** — "the `SRC-` id + the rights row for the read (**before** the read,
  W12.1) + the decision line + `H30-1` + `docs/handoffs.md`'s section + `docs/libretro.md`'s unmeasured
  list + the precondition case". `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:99]`
- **I15** — "**The gate shape does not move:** `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
  `controls=420`, `claims=29 provisional=28` unmoved. The **declared** deltas are `handoffs 9 → 10`,
  `tests-expected +N×2` (the new `runner-process.libretro.*` ids, × the two presets), and `gates`/`lines`
  `+k` (the registry rows and their toy mirrors, recomputed at the opening commit, never incremented)".
  `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:85]`
- **W27** — "a procedure no tool on a hosted runner can perform is a `handoffs.ids` row with `evidence:
  none`, and its **precondition** — the artifact names, the export set, the metadata parse — is a
  gate-time case, so the procedure cannot rot into pointing at a name the build does not produce. **The
  procedure itself is never a phase exit criterion.**" `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:62-73]`
- **R17** (refused at review) includes "a real-RetroArch lane in the gate", "a screenshot comparison as a
  phase exit", "a second frontend adapter", "a claim minted by an adapter passing its own harness", "a new
  gate step, fault, golden or control", and "**an interface seam inside the core**".
  `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:90]`
- **R18** — "**Refused:** any owner image, EXEC, GROM or commercial cartridge in a tracked path or a case,
  and any cell naming one (D-11, R3, D-72, R14)". `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:91]`
- **Tier ceiling: none** for every artifact this milestone produces; **no claim may be minted** (W14′).
  `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:138-152]`

### Claude's Discretion

Nothing in the frozen artifacts names a mechanism for the decision line, a gate name for the FE-03
registry row, or the slug of the rights row. Those three are the phase's own choices and this research
prices them (see **Open Questions**).

### Deferred Ideas (OUT OF SCOPE)

From `.planning/phases/32-the-content-envelope-and-the-fake-frontend/32-CONTEXT.md`'s `<deferred>`, which
assigns them to this phase or refuses them outright — **read as the authoritative scope list**:

- "The LibFuturo bounded read, the second-frontend decision, the `SRC-` id and rights row, `H30-1`, the
  handoff precondition case, and the milestone close — Phase 33 (`A14`), droppable by C8." — **in scope**.
- "A real-RetroArch lane in the gate — refused at review (R17); it is `H30-1`'s handoff row in Phase 33."
  — **refused**; only the row and the packet.
- "A screenshot comparison — refused (R17)". — **refused**.
- "A cartridge importer (`.rom`, `.bin` + `.cfg`)". — **refused** (D-16/D-47).
- "`supports_no_game = "true"`". — **refused** without a project-authored cartridge (C9).
- "A vendored `libretro.h`, a copied constant table, or a `docs/formats/` page for the `.info`" —
  **refused** (R17/R13).
- "Run-ahead, rewind, netplay, overlays, remapping UI, shaders". — **out of scope**.
- "Re-pricing the 5.6 ceiling — an owner act (D-58), handed over at the milestone close as one line." —
  **an owner act, handed over, never taken**.

`[VERIFIED: .planning/phases/32-the-content-envelope-and-the-fake-frontend/32-CONTEXT.md:299-315]`
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FE-03 | "the second frontend is decided by a **bounded read of its interface and licence before any use** — one `SRC-` id, one rights row, one decision line with its reversal. The outcome is either `served-by-the-conforming-core` (if it is a libretro frontend) or `second-adapter-deferred` (D-13's condition, 'not before a real consumer exists'). The real-RetroArch session is a **handoff row** (`evidence: none`) whose precondition is gate-checked, never a phase exit criterion." | §1 (the `SRC-` id: exact schema and vocabularies), §2 (the rights row), §3 (every count that moves), §4 (`H30-1`), §5 (the gate-checked precondition — already built), §6 (the decision line and the `[UNK]` branch), §7 (what Phase 32 already did) |

`[VERIFIED: .planning/REQUIREMENTS.md:76-81]`
</phase_requirements>

---

## 1. The `SRC-` id: the exact schema, and what a sibling read may say

### 1.1 The record schema

`tools/check/schema/source.txt` is the whole grammar. Every key is **required**; there are no optional
keys, and there is no eighth key — an extra member is `source-unknown-key` from `records.cmake`'s
fail-closed shape check.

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
req title STRING
req url STRING
req wayback STRING|NULL
req accessed STRING
req capture STRING
req sha256 STRING|NULL
req size_bytes NUMBER|NULL
req pages NUMBER|NULL
req rights STRING
req authority_tier STRING
req local_path STRING|NULL
req note STRING
nonblank title
nonblank url
nonblank note
match id ^SRC-[a-z0-9-]+$
match accessed ^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$
match capture ^(hashed|reference-only)$
match rights ^unknown$
enumfrom authority_tier data/tiers.json source_authority_tags id
match sha256 ^[0-9a-f]+$
hook source
```

`[VERIFIED: tools/check/schema/source.txt:1-33]`

### 1.2 The exact vocabularies

| field | accepted values | source |
|---|---|---|
| `capture` | **`hashed`** \| **`reference-only`** — and nothing else | `match capture ^(hashed\|reference-only)$` `[VERIFIED: tools/check/schema/source.txt:25]` |
| `rights` | **`unknown`** — and nothing else. The registry's `rights` cell is pinned to `unknown` on purpose: "Hashes identify a copy, they do not grant rights: rights stay unknown until reviewed" | `match rights ^unknown$` `[VERIFIED: tools/check/schema/source.txt:26]`; the note is `[VERIFIED: data/sources.json:3]` |
| `authority_tier` | any `id` of `data/tiers.json`'s `source_authority_tags`: `tier1-primary-doc`, `tier2-first-party-adjacent`, `tier3-service-hw`, `tier4-community`, `tier5-emulator-hint`, `inference`, `measured`, `owner-decision`, `delegated-decision`, `unknown-default-chosen` | `[VERIFIED: data/tiers.json:4-54]` |
| `id` | `^SRC-[a-z0-9-]+$` | `[VERIFIED: tools/check/schema/source.txt:23]` |
| `accessed` | `YYYY-MM-DD` | `[VERIFIED: tools/check/schema/source.txt:24]` |

`tier5-emulator-hint`'s own meaning is "An emulator is not hardware evidence; lead only. A value backed
only by this tag must be recorded as unknown-default-chosen" and its `where_allowed` is "notes and
discrepancy leads, never as the tag of a profile field". `[VERIFIED: data/tiers.json:26-30]` **That
restriction is about profile fields, not about registry rows**: `SRC-mame-intv` and
`SRC-libretro-api-docs` already carry `tier5-emulator-hint` in the registry today.
`[VERIFIED: data/sources.json — `authority_tier: tier5-emulator-hint` on `SRC-mame-intv` and
`SRC-libretro-api-docs`; counted 2 of 17]`

### 1.3 A local, unhashed, reference-only sibling read — the answer

**`local_path` may never point outside the repository.** There is no shape of the record that says "the
material lives somewhere else". The kind's own hook decides this:

- `capture: hashed` → `local_path` **must** match `^refs/[A-Za-z0-9-]+[.][a-z0-9]+$` **and** must start
  with `refs/<id>.`; `sha256` must be 64 characters; `size_bytes` must be a number. Anything else is
  `source-local-path: <id>` or `source-format: <id>/<field>`.
- `capture: reference-only` → `sha256` **must be JSON null**, `size_bytes` **must be null**, `local_path`
  **must be null**, and the `note` must contain the substring `hash` (case-insensitive) or the row is
  `source-reference-only-unexplained: <id>`.

`[VERIFIED: tools/check/kinds/source.cmake:16-90 — the two branches and their four refusals, read in
full]`

**Executed against this tree** (a scratch root, `cmake -DROOT=… -DKIND=source -P tools/check/records.cmake`):

| the row | the verdict |
|---|---|
| `reference-only` + `sha256: null` + `size_bytes: null` + `local_path: null` + `rights: "unknown"` + `authority_tier: "tier5-emulator-hint"` + a note containing "not hashed because…" | **`-- source pass records=1 sources=1 refs-verified=0/0`, rc 0** |
| the same row with `local_path: "../libfuturo/src/api.h"` | `-- FAIL source-format: SRC-…/local_path` |
| `hashed` with `local_path: "../libfuturo/src/api.h"` | `-- FAIL source-local-path: SRC-…` |
| `hashed` with `local_path: "refs/SRC-something-else.h"` | `-- FAIL source-local-path: SRC-…` (the path must be named after **its own** id) |
| `capture: "fetched"` | `-- FAIL source-format: SRC-…/capture` |
| `rights: "cleared"` | `-- FAIL source-format: SRC-…/rights` |
| `reference-only` whose note never says "hash" | `-- FAIL source-reference-only-unexplained: SRC-…` |
| `authority_tier: "tier9-invented"` | `-- FAIL source-unknown-ref: SRC-…/authority_tier` |

`[VERIFIED: eight scratch invocations of tools/check/records.cmake -DKIND=source, this session, at
cd18592b]`

**Consequences a plan must carry:**

1. A sibling-tree read is **`capture: "reference-only"`**, with `local_path`, `sha256` and `size_bytes`
   all `null`, and a note that says **why it is not hashed** — the precedent in this registry is
   `SRC-community-emu-docs`: "Not hashed because it is a moving directory tree, not a single document."
   `[CITED: data/sources.json — the SRC-community-emu-docs note]`
2. `url` is `STRING` and non-blank, but the schema does **not** constrain it to a scheme. The honest value
   for a local sibling checkout is a path-shaped string (`"sibling-checkout: ../libfuturo (local, not
   fetched)"`), and this research verified that the schema accepts it. `[VERIFIED: the scratch run above
   used `"url": "sibling-checkout"` and passed]` **An `https://` URL must not be invented** — that would
   be a claim about a public location nobody checked.
3. `refs-verified`'s **denominator does not move**: it is `<verified>/<hashed>`, and a `reference-only`
   row increments neither. `[VERIFIED: tools/check/kinds/source.cmake:92-101 — `gate_incr(source-total)`
   fires for every row, `gate_incr(source-hashed)` only inside the `hashed` branch]`
4. `data/expected/sources.ids` is compared to the registry **in both directions** by `records.cmake`
   (`source-id-missing` / `source-id-extra`), so the inventory line is not optional.
   `[VERIFIED: tools/check/records.cmake:313-331]`
5. The `sources` step's `SRC-`-token scan covers every `data/**/*.json` **except `data/sources.json`**,
   plus `docs/**/*.md` and `README.md`. The rights row's `source` cell spells the new id, so it must
   resolve — which it will, in the same commit. `[VERIFIED: tools/check/steps/sources.sh:93-118]`

### 1.4 What the sources step prints, and from where

```
-- sources pass sources=<n> refs-verified=<k>/<hashed> sources-candidates=<n> admissible=<k>
   source-verdict-rows=<n> prints-rule=<k> ledger-ids=<rows>/<frozen> verdict-second-read=<j>/<r>
   verdict-ids=<v>/<fv> verdict-columns=<c>/<v> ledger-freeze=<m>/<required>
   ledger-columns=<c>/<rows> rights-joined=<n> fifo-refused=<n> classes-covered=<c>/<n>
   ledger-vocab=<n>/7 corpus-no=<n> forms=<n> stic-read-rows=<n> stic-read-agree=<n>
   stic-read-resolved=<n> sources-selftest=<ok>/<total>
```

`[VERIFIED: tools/check/steps/sources.sh:12 — the header's `# Stats:` list, and the observed line at cd18592b]`

---

## 2. The rights row: the exact shape, and which disposition a nothing-taken read takes

### 2.1 The row

One file per row, `data/rights/<slug>.json`, and the **slug is the row's `id`** (a rename that moves the
file and not the id is `rights-id-mismatch`). The key set is stated in one place — `rights-lib.cmake` —
and there is no schema file for it.

| key | type | required? | rule |
|---|---|---|---|
| `id` | STRING | **yes** | must equal the filename's slug |
| `item` | STRING | **yes** | non-blank; **must appear verbatim in `docs/RIGHTS.md`** (`rights-doc-row`) |
| `disposition` | STRING | **yes** | `^cleared\|refused\|owner-local-only$` |
| `source` | STRING \| NULL | **yes** | if non-null, must be an id of `data/sources.json` (`rights-source-unresolved`); **a `cleared` row may not be null** (`rights-source-missing`) |
| `taken` | STRING | **yes** | non-blank. **No vocabulary** — any non-blank string is accepted; `"nothing"` is the recorded legal answer |
| `tokens` | ARRAY | **yes** | each element `^[.A-Za-z0-9][A-Za-z0-9._-]*$`; **an empty array is a recorded answer, not a blank** |
| `note` | STRING | **yes** | non-blank |
| `basis` | STRING | **no** (the one optional key) | required only of a `cleared` row; must match `^D-?[0-9]+$` **and** be a row of `.planning/PROJECT.md`'s decision table, matched as the literal `\| <basis> \|` |

`[VERIFIED: tools/check/rights-lib.cmake:1-35 (the header and its token list), 71-136 (rights_shape),
224-252 (the cleared rule and its two-limb basis test)]`

### 2.2 The disposition vocabulary — three words, and which is right here

`^cleared|refused|owner-local-only$`. `[VERIFIED: tools/check/rights-lib.cmake:210]`

- **`cleared`** — "may this be named, read or shipped". Costs: a resolving `source` **and** a `basis` that
  is a real decision row. It counts into `rights-cleared`, and its `tokens` are **never refused** by the
  naming limb.
- **`refused`** — the item may not appear. Its `tokens` are refused by the naming scan.
- **`owner-local-only`** — "may be read locally, never committed". Its `tokens` are refused by the naming
  scan **exactly as `refused`'s are** ("The refused set is every row whose disposition is `refused` or
  `owner-local-only`, not only the `refused` rows").
  `[VERIFIED: tools/check/rights-lib.cmake — rights_scan_naming's refused-set construction]`

**The right disposition for a read that takes nothing is `cleared`, with `taken: "nothing"`,
`tokens: []`, `source: SRC-…` and `basis: D-77`.** Reasons, each mechanical:

1. `taken` has no vocabulary, so `"nothing"` is legal and is the recorded answer on the two rows this
   milestone already landed (`libretro-abi`, `libretro-core-info`). `[VERIFIED: data/rights/libretro-abi.json,
   data/rights/libretro-core-info.json]`
2. `basis: "D-77"` **resolves**: `.planning/PROJECT.md`'s delegated-decision table carries the literal row
   `| D-77 | …`, which is what `string(FIND "${decisions}" "| ${basis} |")` looks for.
   `[VERIFIED: .planning/PROJECT.md:422; tools/check/rights-lib.cmake — the `\| ${basis} \|` find]`
3. `source` resolves to the new `SRC-` id landed in the same commit, so `rights-source-missing` and
   `rights-source-unresolved` are both quiet.
4. `tokens: []` means the naming limb gains **no refused spelling**, so `data/expected/rights-pinned.ids`
   stays at **5/5** and no new pin is owed. This is the single largest cost saver in the phase.
5. `cleared` is what the scoping record prescribes for exactly this shape: "the row lands **before** the
   artifact, its `taken` cell says what it will produce before it produces it, and `docs/RIGHTS.md` gains
   the row in the same commit". `[CITED: .planning/research/v0.7.0-scoping-frontends.md:308]`

**The alternative, and its price.** `owner-local-only` needs no `basis` and no resolving `source`, and is
what the 21-02 candidate rows used. But: it makes `rights-cleared` **stay 2** instead of moving to 3, and
any non-empty `tokens` array would enter the naming scan over `host/`, `core/src/`, `runner/`, `tools/`
and the twelve operator pages — a scan whose every hit must be pinned in `data/expected/rights-pinned.ids`
or refused. **With `tokens: []` the naming cost is zero either way**, so the choice reduces to whether the
row should say "may be named" (`cleared`) or "may be read locally only" (`owner-local-only`). A read of an
interface *description and licence* that produces a decision line **names** the interface; `cleared` is the
honest word. `[ASSUMED — a judgement about which of two legal dispositions is honest, not a mechanical
fact]`

### 2.3 What the rights step checks — and where it lives

There is **no `tools/check/steps/rights.sh`**. The rights ledger is judged inside the `manifests` step,
which `include()`s `tools/check/rights-lib.cmake` once, after the three manifest `gate_stat()` calls.
`[VERIFIED: tools/check/rights-lib.cmake:26-30; the `manifests` step's observed pass line at cd18592b]`

The pass line is `-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=22
rights-cleared=2`. `[VERIFIED: executed at cd18592b]`

Findings a new row can draw: `rights-ledger-empty`, `rights-unlisted` (a tracked path under `data/rights/`
that the `^data/rights/[a-z0-9][a-z0-9-]*[.]json$` selection does not match — so **a slug with an
underscore, a capital or a nested directory is refused**), `rights-parse`, `rights-missing-key`,
`rights-format`, `rights-unknown-key`, `rights-id-mismatch`, `rights-disposition`,
`rights-cleared-unexplained`, `rights-blank`, `rights-token-format`, `rights-source-missing`,
`rights-source-unresolved`, `rights-duplicate-id`, `rights-id-missing`, `rights-id-extra`,
`rights-doc-missing`, `rights-doc-row`.
`[VERIFIED: tools/check/rights-lib.cmake:7-20]`

**And the second, independent join** — `sources-ledger.cmake`'s rights limb, which reads `disposition` and
`source` out of the row:

- forward: a **candidate slug** with no rights row, or a row whose disposition is neither `cleared` nor
  `owner-local-only`, is `source-ledger-rights-not-clearable`; a row whose `source` is not the candidate's
  own `src_id` is `source-ledger-rights-source-mismatch`.
- reverse: a rights row whose `source` **is** a document the closed candidate list owns, while the row's
  own slug is on no line of that list, is `source-ledger-rights-orphan`.

`[VERIFIED: tools/check/sources-ledger.cmake — the rights-join section, forward and reverse limbs]`

**This is why the phase must add no candidate row.** If no candidate row carries the new `src_id`, the
reverse limb's `owned_src` set does not contain it, so a rights row naming it draws no orphan — and
`rights-joined` stays 9. If a candidate row *were* added with `admissibility: admissible`, the
deciding-source rule would fire `source-candidates-unhashed: <slug>/<src>` immediately, because a
`reference-only` registry entry can never satisfy it ("an admissible row whose registry entry is not
`capture: hashed` with a 64-hex sha256 and a `refs/` local_path named after it").
`[VERIFIED: tools/check/kinds/source-candidates.cmake:157-195]` **A `reference-only` read and an
`admissible` candidate are mutually exclusive by construction.** That single fact decides the phase's
whole count surface: no candidate row, no verdict row, and every source-ledger count unmoved.

---

## 3. Every count that moves — recomputed from its own file at `cd18592b`

Every start value below was recomputed this session; none is quoted. The two independent checks were
`awk` over the file and, where the count is a printed stat, an actual run of the step at `cd18592b`.

| count | counted from (and how) | at HEAD (`cd18592b`) | predicted after Phase 33 |
|---|---|---|---|
| `sources` | `data/sources.json` → `sources[]` length (`gate_incr(source-total)`, `kinds/source.cmake`) | **17** | **18** |
| `refs-verified` | `<verified>/<hashed>` — verified = a cached copy under `refs/` whose size **and** sha256 equal the pin | **3/4** on this host, **0/4** in the container | **3/4** / **0/4** — **unmoved**: a `reference-only` row adds to neither side |
| `sources-candidates` | `data/sources/candidates.json` → `candidates[]` length | **9** | **9** |
| `admissible` | rows with `admissibility == admissible` in that file | **2** | **2** |
| `source-verdict-rows` | `data/sources/verdict.json` → `verdicts[]` length | **9** | **9** |
| `prints-rule` | rows with `disposition == prints-rule` | **0** | **0** |
| `ledger-ids` | ledger rows / `data/expected/source-candidates.ids` lines | **9/9** | **9/9** |
| `verdict-ids` | verdict rows / `data/expected/source-verdict-rows.ids` lines | **9/9** | **9/9** |
| `rights` | `data/rights/*.json` selected from `FILELIST` by `^data/rights/[a-z0-9][a-z0-9-]*[.]json$` | **22** | **23** |
| `rights-cleared` | rows whose `disposition` is `cleared` | **2** | **3** (`cleared` branch) / **2** (`owner-local-only` branch) |
| `rights-joined` | candidate slugs with a joined rights row | **9** | **9** |
| `classes-covered` | classes of `data/expected/source-classes.ids` holding ≥1 candidate **and** ≥1 joined row | **5/6** (`trade-press-teardown` uncovered, K1/D-66) | **5/6** |
| `rights-pinned` | naming-limb pin matches / pins (`data/expected/rights-pinned.ids`) | **5/5** | **5/5** (`tokens: []`) |
| `handoffs` | `data/expected/handoffs.ids` non-comment rows | **9** | **10** |
| `gates` | distinct gate names in `data/expected/important-gates.ids` | **173** | **173** (existing name) / **174** (new name) — see §5.4 |
| `lines` | data rows in that file | **504** | **505** (one row) / **506** (two rows) |
| `gates`/`lines` pin | `data/expected/important-gates-count.ids` | `gates 173` / `lines 504` | recomputed from the registry after the append, never incremented |
| toy `gates`/`lines` | `tools/check/controls/_good/tree/data/expected/important-gates.ids` + its count file | **60 / 65** | **60 / 66** (a toy row reusing an existing toy gate name) |
| `important-gates-count-stale` EXPECT | that control's `EXPECT` literal | `lines (printed 64, expected 65)` | `lines (printed 65, expected 66)` |
| `docs` | `text.sh`: `README.md`, `CHANGELOG.md`, `docs/**/*.md` from `FILELIST` | **69** | **69** — no new page |
| `claim-refs` | `text.sh` | **27** | **27** unless the packet cites a `CL-` id |
| `claims` | `data/claims.json` rows | **29** | **29** (W14′ — no claim may be minted) |
| `provisional` | same file | **28** | **28** |
| `steps` | `ls tools/check/steps/*.sh` | **38** | **38** — `claims.sh` is **edited**, not added |
| `controls` | `data/expected/controls/*.ids` data rows | **420** | **420** — no new control id |
| `faults` | `data/expected/faults/*.ids` data rows | **238** | **238** |
| `goldens` | `data/golden/*.{expect,digests,refpcm}` | **29** | **29** |
| `prefix-files` | `data/expected/pkg-install-files.ids` data rows | **11** | **11** (I16) |
| `binaries-listed` | `files` step | **0** | **0** (I16) |
| `tests-expected` | Σ over `data/expected/tests/*.ids` of unique first-field ids, × 2 presets (`dev`, `release`) | **5160** = **2580 × 2** | **5160** if no new case id; **+2 per new `runner-process.libretro.*` id** |
| `tracked` | `files` step: `FILELIST` lines | **3372** | **3373** + the phase's own record files (`data/rights/<slug>.json` is the only new data path) |
| `manifests` / `effective-yes` / `effective-no` | fixture manifests | **11 / 8 / 3** | unmoved |

**The `tests-expected` arithmetic, shown:** the 22 suites hold 56+11+1+24+8+75+412+4+10+124+75+415+139+26+228+189+190+262+61+4+111+155 = **2580** unique ids; × 2 presets = **5160**. Phase 31 left it at **5144** (2572 × 2), and Phase 32's four accept cases plus four judge cases added the **8** ids that make 2580. `[VERIFIED: per-suite `awk '!/^#/ && NF {print $1}' | sort -u | grep -c .` over all 22 files, summed this session]`

**A stale figure to correct where it lives, not here:** `ROADMAP.md`'s Phase 31 block prints
`tests-expected=5140` while the file computes 5144 at that commit — the correction `32-CONTEXT.md` already
recorded as an appended note owed. `[CITED: .planning/phases/32-…/32-CONTEXT.md:290-292]`

**Counts that do NOT move, stated explicitly so a plan does not go looking:** `steps`, `controls`,
`faults`, `goldens`, `prefix-files`, `binaries-listed`, `claims`, `provisional`, `docs`, `sources-candidates`,
`admissible`, `source-verdict-rows`, `prints-rule`, `ledger-ids`, `verdict-ids`, `verdict-columns`,
`ledger-freeze`, `ledger-columns`, `rights-joined`, `fifo-refused`, `classes-covered`, `ledger-vocab`,
`corpus-no`, `forms`, `stic-read-*`, `sources-selftest`, `refs-verified`.

---

## 4. `H30-1`: the row, the packet, the derivation — and the edit nobody expects

### 4.1 The row

`data/expected/handoffs.ids`, one line, **exactly four whitespace-separated tokens**:

```
<id> <handed-off|not-performed> evidence: none
```

- token 1 — the id. The file's own header names the shapes: "an H-id of a phase verification record or a
  milestone close record (H7-1, H7-2, H8-3) or a D-id owner gate (D10, D11)". `H30-1` is the shape the
  scoping record already fixed. `[VERIFIED: data/expected/handoffs.ids:1-36 (the header) and :37-49 (the nine rows)]`
- token 2 — **`handed-off`** or **`not-performed`**, "and nothing else: a handoff is never a done item and
  never blank". `handed-off` = "the item has been offered to the owner with the procedure it needs";
  `not-performed` = "it needs hardware or owner-local images that no tool on this host can supply".
  `H30-1` needs a GUI, which is neither — and its precedent `H16-1` (also a real frontend loading a
  build-only object) is `handed-off`. **`handed-off`.** `[VERIFIED: data/expected/handoffs.ids — the
  vocabulary paragraph, and `H16-1 handed-off evidence: none`]`
- tokens 3 and 4 — the literal words `evidence:` and `none`. A row cannot express a tier.

### 4.2 The edit `claims.sh` requires — **the trap**

The row id set and every row's disposition are **hard-coded in `tools/check/steps/claims.sh`**, in two
shell variables, with the reason stated: "Frozen here so the set cannot be edited away together with the
ledger."

```sh
HANDOFF_IDS='H7-1 H7-2 H8-3 D10 D11 H16-1 H16-2 H16-3 D10-VID-08'
HANDOFF_DISP='H7-1=handed-off H7-2=handed-off H8-3=handed-off D10=not-performed D11=not-performed
              H16-1=handed-off H16-2=handed-off H16-3=handed-off D10-VID-08=not-performed'
```

`[VERIFIED: tools/check/steps/claims.sh:33-43]`

Adding the ledger row **without** editing these two variables produces
`-- FAIL claim-handoff-row: unknown id H30-1` and the gate goes red. Both must move, plus the comment
above them ("the eight ids" / "the set is nine rows"). `[VERIFIED: the awk that reads them, at
tools/check/steps/claims.sh:64-95]`

### 4.3 The control-tree copies — five files

`_good/tree` is the base every control is overlaid onto, and it carries a **real copy** of the ledger.
Four control overlays carry their own copy, each constructed to isolate exactly one defect. All five need
the `H30-1` row, or the good tree and four controls print a spurious `missing id H30-1`:

| path | why it moves |
|---|---|
| `tools/check/controls/_good/tree/data/expected/handoffs.ids` | the base tree; without the row **every** control that runs `claims` fails |
| `tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids` | its own comment says "the only finding the step may print is the missing id" — the row keeps that true |
| `tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids` | same |
| `tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids` | same (its defect is `D10 handed-off`) |
| `tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids` | same (its defect is the duplicated `D11`) |

`[VERIFIED: find tools/check/controls -name handoffs.ids → exactly these five plus
claims-handoff-row/overlay, which is a whole-file malformed replacement and needs no edit]`

None of the four EXPECT literals moves (each EXPECT only *requires* its own line, and `FORBID` lists
`claim-handoff-row: unknown id` but **not** `missing id`), so this is a correctness edit, not an
arithmetic one — but a phase that leaves it out ships four dishonest controls.
`[VERIFIED: tools/check/run-controls.sh:222-230 — EXPECT is "must occur", FORBID is "must not occur";
tools/check/controls/claims-handoff-id-missing/{EXPECT,FORBID}]`

### 4.4 The packet: `docs/handoffs.md`'s `H16-1` shape

`H16-1`'s section (`docs/handoffs.md:137-193`) has five elements, in this order, and `H30-1` should mirror
them:

1. **the artifact's membership status** — build-only, no install rule, not one of the installed package's
   paths, citing `docs/packaging.md`.
2. **the build commands**, verbatim and runnable from the repository root (configure preset, then
   `--build --preset <p> --target <target>`).
3. **the artifact path**, spelled for both hosts (`…/libivs_retro.dylib` on macOS, `…/libivs_retro.so` on
   Linux) — for `H30-1` the module is `ivs_retro_libretro` with `PREFIX ""`, so the paths are
   `build/release/host/ivs_retro_libretro.dylib` and `…/ivs_retro_libretro.so`.
   `[VERIFIED: host/CMakeLists.txt:87-99 — `add_library(ivs_retro_libretro MODULE …)`,
   `OUTPUT_NAME ivs_retro_libretro`, `PREFIX ""`, `SUFFIX ".dylib"`/`".so"`]`
4. **the deterministic identity** a person compares — for `H16-1` the sha256 and byte size of the object;
   for `H30-1` the same, plus the fact that the object's identity says nothing about any frontend.
5. **what a person judges** — "whether their frontend accepts the object and presents something from it",
   and the statement that "the project states nothing about any frontend".

`[CITED: docs/handoffs.md:137-193]`

**The two file names the frontend needs** (scoping §4.4's phrase): the module
`ivs_retro_libretro.<suffix>` and the metadata `ivs_retro_libretro.info` — both stems equal by the
`.info`'s own header ("Its stem equals the module's OUTPUT_NAME `ivs_retro_libretro`").
`[VERIFIED: host/libretro/ivs_retro_libretro.info:1-7]` Plus the **two system-directory names** the module
opens, `exec.bin` and `grom.bin`, which `docs/libretro.md`'s content story already states.
`[VERIFIED: host/libretro/ivs_libretro.c:951-957 — `snprintf(exec_path, …, "%s/exec.bin", sysdir)` and
`"%s/grom.bin"`]`

### 4.5 Does adding the row require a gate row, a registry token, or a toy mirror?

| question | answer |
|---|---|
| a **registry token** for the row itself? | **No.** `handoffs=<n>` is a *stat* on the `claims` pass line, counted from the file, "a STAT for a reader, not a check, and it has no control on purpose". `[VERIFIED: tools/check/steps/claims.sh:17-23]` |
| a **gate row**? | **Yes — but for FE-03, not for the row.** See §5.4. `important-gates-complete-uncovered` refuses a `Complete` requirement with no registry line. |
| a **toy mirror** for the handoff row? | **No.** No toy tree carries `data/expected/handoffs.ids` except `_good/tree`, which is the base copy in §4.3. `[VERIFIED: find tools/check/controls -name handoffs.ids]` |
| a **toy mirror** for the FE-03 registry row? | **Yes** — eleven toy registries, ten toy count files, two toy requirement records. See §5.5. |
| a **new control**? | **No.** The four `claims-handoff-*` controls already exist and are registered under the `claims` gate name. `[VERIFIED: data/expected/important-gates.ids:468-469 — `claims control claims-handoff-artifact EV-05` and `claims control claims-handoff-row EV-05`]` |

### 4.6 Prose hazards inside `docs/handoffs.md`

- The **claim-word tripwire** (`text.sh`) scans `docs/**/*.md` for
  `supports|compatible|passes|accurate|verified|runs|plays|playable|looks|sounds` and requires
  `[claim:CL-nnnn]` or `[nc]` on the same line. `H16-1`'s section avoids the words entirely ("accepts" is
  not one). **The new section must do the same, or carry `[nc]`.**
  `[VERIFIED: tools/check/steps/text.sh:7-8 (the word list) and :46-50 (claim_hits)]`
- Two **stale sentences** become false when the row lands, and both are corrected by an **appended
  amendment** (the page's own idiom: `A-24-01`, `A-24-02`), never by editing the text:
  - line 6: "their sections below are this page's newest ones" — no longer true;
  - line 197: "these three change no exit criterion of any phase" — still true of the three Phase 16
    rows, but a reader will read it as a count.
  `[VERIFIED: docs/handoffs.md:6 and :197 (inside `## These rows are never a result`, which opens at
  :195), and the A-24-01/A-24-02 sections at the page's end]`
- The page's own rule holds: "the page states no count of rows anywhere, because the ledger is the
  inventory and the claims step prints that count". **Do not write `handoffs=10` into the page.**
  `[VERIFIED: docs/handoffs.md:6]`

---

## 5. The gate-checked precondition (W27): **it already exists**

This is the most consequential finding of this research, and it changes the phase's cost.

### 5.1 W27's three components, and where each is already built

| W27's phrase | the case that does it, today | what it reads |
|---|---|---|
| **"the artifact names"** | `runner-process.libretro.info` | the **built module's own filename**, prefix and suffix stripped, compared to the tracked `.info`'s stem: `_ist_mod=${_ist_mod%.*}` vs `_ist_info=${_ist_info%.info}`. The comment names C7 explicitly. `[VERIFIED: tests/runner-process-tap.sh:4375-4394 — `_ist_mod=${_ist_mod%.*}` at :4381 and
`_ist_info=${_ist_info%.info}` beside it]` |
| **"the export set"** | `runner-process.libretro.exports` (+ `runner-process.judge.libretro-symbols`) | `tools/check/host-symbols.sh` against `data/expected/libretro-symbols.ids` **in both directions**, plus the import allowlist. `[VERIFIED: tests/runner-process-tap.sh:2981-3090]` |
| **"the metadata parse"** | `runner-process.libretro.info` | `tools/check/libretro-info.sh <info> <pin> <header> <built-version>` — three readers (an awk over `core/include/ivs/ivs.h`, the tracked file, and the **built artifact's own** `-- libretro-system-info version=`), with `keys=<n>/<m>` from the pin's own data-row count. `[VERIFIED: tools/check/libretro-info.sh:1-60]` |

All three read the **built artifact**, not the doc — which is exactly W27's liveness clause ("the case
reads the built artifact, not the doc").

### 5.2 The closest existing case, and what W27's stand-in actually is

The **closest** existing case is `runner-process.libretro.info`: it is the one that compares a *name the
build produced* against a *name a person types*, which is precisely the rot W27 exists to prevent
("the procedure cannot rot into pointing at a name the build does not produce").

W27's stand-in reads: "the precondition case driven against a module with one entry point removed must
refuse". The committed stand-in is **`runner-process.judge.libretro-symbols`, limb 2**: the ids list is
copied **minus one name the object does export** (`retro_api_version` removed by `grep -v -x -F`), and
`host-symbols.sh` must refuse it as `host-symbols-extra`. Limb 1 does the mirror direction (a name the
object does not export appended → `host-symbols-missing`). Limb 3 is the import deny set.
`[VERIFIED: tests/runner-process-tap.sh:3211-3233 — limbs 1 and 2 at :3216 and :3218, limb 3 at :3230]`

**Honest statement of the difference:** the stand-in is driven against the **ids list**, not against a
module rebuilt with a symbol removed. A rebuilt-module stand-in would need a second build variant, which
this project has no mechanism for and which I1/R17 would price as a new fault. The ids-list direction
proves the same refusal fires for the same reason, and the case declares its **complete** finding-token
set, so a rejection for an unrelated reason is `judge-wrong-reason`, not a pass.
`[VERIFIED: tests/runner-process-tap.sh:3196-3210 — the complete-token-set rule stated above the limbs]`

### 5.3 What a *new* precondition case would have to read, if the planner insists

A case that "cannot rot into a name the build does not produce" beyond what exists would have to compare
the **suffix** and the **directory** a packet spells (`build/release/host/ivs_retro_libretro.so`) against
the artifact CMake actually wrote. Today the stem case strips the extension, so the suffix is unpinned; and
the module path reaches the case as `$<TARGET_FILE:ivs_retro_libretro>` (argument 11), so its *directory*
is whatever the build produced and is never compared to a literal. `[VERIFIED: tests/runner-process-tap.sh:153
(the argument list), 4381-4386 (the stem strip)]`

**Cost of adding it:** one new `runner-process.libretro.*` id **+ 1 judge id** → `tests-expected` **+4**
(two ids × two presets); one `mutant` registry row → `lines` +1 and, if it needs its own name, `gates` +1;
the eleven toy registries / ten toy counts / two toy records cascade (§5.5); and a new `case` in a
1,000-line shell harness that already runs under two presets. Against **room −5.02**, that is the single
most expensive thing this phase could choose to do, and §5.1 shows it buys a suffix and a directory
literal.

### 5.4 FE-03's must-be-covered obligation — **unavoidable**

`important-gates.sh` derives its accepted set from the traceability table's `Complete` rows, and refuses
**both** directions:

- a registry row naming a requirement not in the accepted set → `important-gates-unknown-id`;
- an accepted requirement with no registry row and no exclusion → `important-gates-complete-uncovered`.

`[VERIFIED: tools/check/steps/important-gates.sh:16-27, 278-300]`

`FE-03` is **not** in `data/expected/important-gates-excluded.ids` (the **14** excluded ids are REL-01,
PKG-05, API-01, API-05, API-06, RUN-03, PKG-02, EV-02, EV-01, EV-03, EV-04, TOOL-04, VID-08, EV-11 —
counted, none of them FE-03). Note the file's own header says "the twelve requirements it lists", which is
stale by two; the file is the authority. `[VERIFIED: data/expected/important-gates-excluded.ids — 14 data
rows counted this session]`

**So: flipping `FE-03` to `Complete` without adding a registry row turns the gate red**, and adding the row
before the flip also turns it red. They land in **one commit** — the rule Phase 31 and Phase 32 both
recorded: "The rows and FE-02's `Complete` land in ONE commit".
`[VERIFIED: data/expected/important-gates-count.ids — the 32-02 paragraph]`

The mechanism id must resolve in one of the seven selftest inventories or as a
`<suite>.judge.<slug>` / `<suite>.mutant.<slug>` line in `data/expected/tests/*.ids`.
`[VERIFIED: tools/check/steps/important-gates.sh:214-232]`

**Three candidate rows, priced:**

| candidate | gate name | resolves? | `gates` | `lines` |
|---|---|---|---|---|
| **A (recommended)** `claims control claims-handoff-id-missing FE-03` | `claims` (exists) | yes — `claims-handoff-id-missing` is a control id in `data/expected/controls/claims.ids` | **173** | **505** |
| B — A plus `claims control claims-handoff-disposition FE-03` | `claims` | yes | **173** | **506** |
| C — a new name `frontend-decision` with a new printed token | new | needs a new mechanism **and** a new control | **174** | 505+ |

Row **A** is honest under W22: the `claims` step *does* run the handoff-ledger row-set check, so the
mechanism is filed under a gate that runs it, and the defect it refuses (a deleted `H30-1`) is exactly the
one that would let FE-03's `handoffs=10` be asserted without a row behind it.
`[VERIFIED: data/expected/controls/claims.ids:2-25; data/expected/important-gates.ids:468-469]`

### 5.5 The toy-mirror cascade — **eleven + ten + two**

Any `Complete` requirement entering the toy accepted set drags the whole toy apparatus, because the toy
trees derive their must-be-covered set the same way:

| what | how many | at HEAD | after |
|---|---|---|---|
| toy registries (`_good/tree` + 10 `important-gates-*/overlay`) | **11** | `gates=60 lines=65` | `gates=60 lines=66` (a toy row reusing `toy-libretro`) |
| toy count files (`_good/tree` + 9 overlays; `important-gates-count-stale` carries **none** by design) | **10** | `gates 60 / lines 65` | `gates 60 / lines 66` |
| toy requirement records carrying `FE-01`/`FE-02` | **2** (`_good/tree/.planning/REQUIREMENTS.md`, `_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md`) | last rows `| FE-02 | Phase 32 | Complete |` | `+ | FE-03 | Phase 33 | Complete |` |
| `important-gates-count-stale` EXPECT | 1 | `lines (printed 64, expected 65)` | `lines (printed 65, expected 66)` |

`[VERIFIED: find over tools/check/controls for important-gates.ids (11), important-gates-count.ids (10)
and *REQUIREMENTS.md (3, of which only 2 carry FE rows); the good pin's own content; the control's EXPECT]`

The toy row reuses an **existing** toy gate name (`toy-libretro`), so toy `gates` is **unmoved** — the
economy Phase 32 recorded ("the toy row `toy-libretro control toy-control FE-02` reuses a gate name every
toy tree already carries, so each toy `gates` figure is UNMOVED and each `lines` figure moves by one").
`[VERIFIED: data/expected/important-gates-count.ids — the 32-02 paragraph; the good registry's own rows]`

---

## 6. The decision line, and C8's `[UNK]` branch

### 6.1 Where `frontend-decision=…` is printed and recorded today — **nowhere**

`grep -rn 'frontend-decision'` over the whole tree returns **four** hits, all of them planning prose
(`.planning/research/v0.7.0-scoping-frontends.md:129`, `.planning/REQUIREMENTS.md:90`,
`.planning/ROADMAP.md:46` and `:513`). **No step, no checker, no data file and no record prints it.**
`[VERIFIED: grep -rn 'frontend-decision|second-adapter-deferred|served-by-the-conforming-core' over the
tree excluding build/, this session]`

The exact spellings, verbatim from the records:

```
frontend-decision=served-by-the-conforming-core
frontend-decision=second-adapter-deferred:D13
```

`[VERIFIED: .planning/ROADMAP.md:46 and :513-514]` — note the asymmetry: the first branch is
`<token>=<word>`, the second is `<token>=<word>:<decision-id>`. Both must be spelled exactly.

### 6.2 The two honest homes, priced

**Branch 1 — a record line, `review`-discharged (recommended).** The token is written in the phase record
and the close, and its W22 row reads `review` with a pointer to the `PROJECT.md` decision row. This is
exactly the precedent `ROADMAP.md`'s Phase 32 block set for two rules with no mechanism: "Two rules the
page carries have no mechanism, and they are recorded as such (W22 requires every rule row to state
`gate`, `review` or `none` with a pointer)". `[VERIFIED: .planning/ROADMAP.md — the Phase 32 note above
the two-row table]` And `EV-11` is the same shape: `review`-discharged because the check is not a gate
step. `[VERIFIED: data/expected/important-gates-excluded.ids — `EV-11
review_discharged_history_scan_is_not_a_gate_step`]` **Cost: zero tokens, zero files beyond the records.**

**Branch 2 — a printed stat on an existing step.** Add the derivation to a step that already reads a
committed file (`claims` reads `handoffs.ids` and `claims.json`; `glossary` reads `PROJECT.md`) and print
`frontend-decision=<word>` from a new committed row. `steps` stays 38, but the check needs its own control
(GUARDRAILS 2.4 asks a new control for a new check) → `controls 420 → 421`, a new `control` registry row →
`lines` +1 (and `gates` +1 if it takes a new name), and the toy cascade again. **Cost: ~14 files and two
new ids.** Against room −5.02 this is not affordable for a word.

**Recommendation: Branch 1**, and the W22 row states `review` with a pointer to the decision row and to
the phase record. The exit line is then printed by the phase record and the close, and a stranger checks
its three parts independently: `frontend-decision=` in the record, `handoffs=10` on the `claims` pass
line, and `claims=29 provisional=28` on the gate summary with its condition on the same line.

### 6.3 Where the decision row itself goes

`.planning/PROJECT.md`'s `## Decision Register` has five separate tables so "a recommendation is never
mistaken for an owner decision": `### Owner decisions (accepted)`, `### Delegated decisions`,
`### Recommendations (not owner decisions)`, `### GSD-generated decisions (reversible defaults)`,
`### Open questions (unresolved — preserve, do not silently decide)`.
`[VERIFIED: .planning/PROJECT.md:336-355, 454-495]`

A **decided** outcome is a `### Delegated decisions` row (the D-77 shape: `| D-nn | **title** (version,
Delegated decision <date>) … | Reversal evidence: … |`). `[VERIFIED: .planning/PROJECT.md:422-423]`

### 6.4 C8's `[UNK]` branch — what it looks like in the records

`[UNK]` is one of the project's four claim labels: "`[OBS]` observed in the repo, `[INF]` inference,
`[REC]` recommendation, `[UNK]` unknown". `[VERIFIED: .planning/ops/INDEX.md — Rules of the second brain,
rule 2]`

If LibFuturo's interface has **no public description**, the records carry:

1. **`.planning/PROJECT.md`'s `### Open questions`** gains a numbered row (or extends the existing OQ10,
   "First consumer and supported runtime/platforms; whether/when to pursue a LibFuturo adapter"), labelled
   `[UNK]`, naming what would resolve it and the reversal. Open questions are "unresolved — preserve, do
   not silently decide", which is exactly the `[UNK]` posture. `[VERIFIED: .planning/PROJECT.md:471-495]`
2. **`REQUIREMENTS.md`'s `FE-03` traceability evidence cell** reads
   `frontend-decision=[UNK]:<what is unknown>` with its reversal, not
   `served-by-the-conforming-core`.
3. **The phase's opening record** states the branch was taken **at the opening commit** — C8's own words:
   "Recorded at the opening, never discovered at the close."
   `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:88]`

**A finding the plan must handle: C8's second half is already spent.** C8 says "the doc and the handoff
row move into Phase 32". Phase 32 is **closed** (`.planning/STATE.md`: "Phase 32 complete"), and it already
wrote `docs/libretro.md` complete *including* its unmeasured list — precisely because "a document a
non-droppable requirement names may not depend on a droppable phase".
`[VERIFIED: .planning/phases/32-…/32-03-PLAN.md:29; .planning/STATE.md:8]` So in the `[UNK]` branch the
doc cannot move anywhere, and `H30-1` cannot either. The plan must say, at the opening, which of two
things happens: (a) `H30-1` still lands (the precondition is gate-checked and the procedure is writable
without knowing the interface), or (b) `H30-1` is dropped with a `STATE.md` debt row naming its next owner.
**Writing the `[UNK]` branch and leaving this open is a stop.**

---

## 7. What Phase 32 already did — do not redo it

### 7.1 `docs/libretro.md` is **complete**, including the unmeasured list

The page has **eleven** sections, written complete in Phase 32: `## What it is built on`, `## Controls`,
`## The device mapping`, `## The content story`, `## Refusals`, `## The metadata file`, `## Snapshots are
exact-build`, **`## What is unmeasured`**, `## Claims`, `## What this page is not`, `## Amendments`.
`[VERIFIED: docs/libretro.md — `grep -c '^## '` = 11, this session]`

`## What is unmeasured` already carries four bullets: no real frontend has loaded the module; no picture or
sound judgement exists; the metadata file's key spellings are an assumption; the two timing values have no
second reader. `[VERIFIED: docs/libretro.md:168-180]`

**A14's "`docs/libretro.md`'s unmeasured list" is therefore already discharged.** The phase's budget on
this page is **exactly one line**, and the page says so itself: "Empty. A prose difference found later is
an appended line under this heading and a recorded deviation, never an edit of the text above it. Phase 33
may append at most one line here; it may not rewrite a section."
`[VERIFIED: docs/libretro.md:202-206]`

### 7.2 The rights naming scan already covers the page (12 pages)

`rights_scan_naming`'s page list already includes `docs/libretro.md` and `docs/handoffs.md`; the set is
twelve and the comment records the 11 → 12 move as Phase 32's own.
`[VERIFIED: tools/check/rights-lib.cmake — the `set(pages …)` block and its twelve entries]`

**Consequence for this phase: adding a rights row with `tokens: []` moves nothing in the naming limb.**
Adding one with a non-empty token set would put a new refused spelling inside `host/` (where
`ivs_libretro.c` lives) and inside the twelve pages, and every hit would need a pin.

### 7.3 The precondition is already gate-checked

See §5.1 — all three of W27's components exist and read the built artifact.

### 7.4 The `.info` already pins C7's stem agreement, and needs **no** firmware keys

The `.info`'s own header states "Its stem equals the module's OUTPUT_NAME `ivs_retro_libretro`
(host/CMakeLists.txt), which is C7's 'core/info stems agree'", and the case compares them against the
built filename. `[VERIFIED: host/libretro/ivs_retro_libretro.info:1-7; tests/runner-process-tap.sh:4381-4386]`

The `.info` carries **17 keys and no firmware declaration** — no `firmware_count`, no `firmware0_path`.
`[VERIFIED: data/expected/libretro-info.ids — 17 data rows; host/libretro/ivs_retro_libretro.info]`
**It must stay that way.** W26 forbids a key that carries "an owner image name or digest", and a
`firmware0_path = "exec.bin"` is exactly that. Adding firmware keys would also move FE-02's own exit token
(`libretro-info keys=17/17` → `keys=19/19`) — an edit to a completed phase's evidence. The two names live
in `docs/libretro.md`'s content story and in `H30-1`'s packet instead.

### 7.5 What Phase 33 may append at most

| file | budget |
|---|---|
| `docs/libretro.md` | **one line** under `## Amendments` |
| `docs/handoffs.md` | **one new `## H30-1:` section** + at most one appended amendment correcting the two stale sentences of §4.6 |
| `docs/RIGHTS.md` | **one table row** |
| `data/expected/sources.ids`, `data/expected/rights.ids` | one line each (both are add-only inventories) |
| `data/sources.json`, `data/rights/` | one row / one new file |
| `data/expected/handoffs.ids` | one row |
| `data/expected/important-gates.ids` | one or two rows |
| `tools/check/steps/claims.sh` | two variables + one comment — **no new step** |
| five `handoffs.ids` copies, 11 toy registries, 10 toy counts, 2 toy records, 1 EXPECT | mechanical mirrors |

---

## 8. The close

### 8.1 The cost arithmetic — recomputed, and it is over the ceiling

`.planning/STATE.md` records: "the milestone stands at **≈10.62 of the 5.6 hard ceiling (189.6 %, room
−5.02)** with Phase 33 (frozen 0.08) still to run". `[VERIFIED: .planning/STATE.md:45,64]`

The close owes **one checkpoint word** from the three-word vocabulary
(`discharged-within-allowance` / `reprice` / `lever-required`) and **one line** naming the ceiling decision.
It must be recomputed from `.planning/ci-runs.tsv` (the five-row medians of `build_s`, `gate_s`, `cpu_s`)
at the close's own start commit — never quoted. `[VERIFIED: .planning/milestones/v0.6.0-MILESTONE-CLOSE.md:24-52;
.planning/ops/GUARDRAILS-v0.7.md:126-136]`

**Re-pricing the ceiling is an owner act (D-58), handed over at the milestone close as one line** — the
32-CONTEXT `<deferred>` list states it. `[VERIFIED: .planning/phases/32-…/32-CONTEXT.md — the deferred list]`

### 8.2 The release decision, one line

Two legal spellings: `PUBLISHED vX.Y.Z (prerelease)` or `READY, NOT PUBLISHED: blocked by P<n>`, with the
evidence that clears the blocker. The v0.6.0 close's blocker was P4 (version agreement: header macros,
`git tag --list`, `CHANGELOG.md`). `[VERIFIED: .planning/milestones/v0.6.0-MILESTONE-CLOSE.md:306-345;
.planning/ops/GUARDRAILS-v0.6.md:328-330]`

For v0.7.0 the three P4 facts are recomputable at the close: `grep -n 'IVS_API_VERSION_'
core/include/ivs/ivs.h`, `git tag --list`, `grep -n '^## \[' CHANGELOG.md`. **Do not predict them here** —
the phase re-reads them. Note that `display_version = "0.5.0"` in the `.info` and the header's
`0u/5u/0u` are two readers of the same chain, so a version bump moves both plus the `.info`'s pin.
`[VERIFIED: host/libretro/ivs_retro_libretro.info — `display_version = "0.5.0"`;
.planning/milestones/v0.6.0-MILESTONE-CLOSE.md — the P4 row]`

### 8.3 The close-state order (each step can destroy the previous one's evidence)

`copy the container log first → git status → the ledger row → containers removed → processes and temp
trees removed → the tree clean → the records`; then the records reconciled
(`REQUIREMENTS.md`, `STATE.md`, the roadmap archive, one `CI-EFFICIENCY` entry per run, `RETROSPECTIVE.md`,
`MILESTONES.md`, the close record, `RELEASE-OPS.md` if the line changes, **every handoff row
dispositioned**, a stale-text sweep over every record touched), then the release decision, then one
sentence naming what a frontend user can and cannot do **in claim-table form** (profile + tier + artifact),
never a compatibility adjective. `[VERIFIED: .planning/ops/GUARDRAILS-v0.7.md:173-182]`

### 8.4 The four sentences the records must carry, in order

1. Every artifact of this milestone is evidence tier `none`.
2. An adapter passing its own harness is not a compatibility claim.
3. `installed-host-behavior` is unreachable, because nothing is installed (D-35/D-49).
4. `playable-guest-progress` and `measured-hardware` are unreachable, because no owner content runs
   (D-11 `not-performed`) and no hardware is measured (D-10 `not-performed`).

`[VERIFIED: .planning/research/v0.7.0-scoping-frontends.md:496-513]`

---

## 9. Don't Hand-Roll

| problem | don't build | use instead | why |
|---|---|---|---|
| proving the module's names are what the packet says | a new precondition case | `runner-process.libretro.exports` + `runner-process.libretro.info` (already gate-time, already reading the built artifact) | a second case reads the same artifact for a suffix and a directory literal, and costs `tests-expected +4` and a control cascade |
| a handoff row's integrity | a new checker | `claims.sh`'s two pinned variables + the four `claims-handoff-*` controls | the row set is already pinned in both directions; a second pin is a second source of truth |
| the SRC id's shape | a new schema kind | `tools/check/schema/source.txt` + `kinds/source.cmake` | the grammar already admits `reference-only` and already forbids `local_path` for it |
| the rights row's grammar | a schema file | `rights-lib.cmake`'s `rights_shape` | the key set is stated once, in the file that judges it (13-PATTERNS divergence D1) |
| FE-03's must-be-covered obligation | an exclusion row | a `control` row under the existing `claims` gate name | `important-gates-excluded.ids` is for mechanisms that are *not* gates; FE-03's ledger pin is one |
| the `[UNK]` branch's record | a new file | `PROJECT.md`'s `### Open questions` table + the traceability cell | the label vocabulary and the table already exist |

**Key insight:** every mechanism Phase 33 needs was built between Phases 9 and 32. The phase's only genuine
work is **ordering** (W12.1) and **arithmetic** (the counts). A plan that builds a mechanism has
misread the phase.

---

## 10. Common Pitfalls

### Pitfall 1: landing the ledger row without editing `claims.sh`
**What goes wrong:** `-- FAIL claim-handoff-row: unknown id H30-1`, gate red, and the fix looks like a
ledger problem when it is a step-variable problem.
**Why:** the id set is pinned in two shell variables "so the set cannot be edited away together with the
ledger". `[VERIFIED: tools/check/steps/claims.sh:33-41]`
**How to avoid:** move `HANDOFF_IDS`, `HANDOFF_DISP`, the comment, the ledger, `_good/tree` and the four
overlays **in one commit**.
**Warning sign:** `handoffs=10` on the pass line while the gate is red — impossible unless a variable is stale.

### Pitfall 2: flipping `FE-03` to `Complete` without a registry row (or the reverse)
**What goes wrong:** `important-gates-complete-uncovered: FE-03` or
`important-gates-unknown-id: line <n>`.
**Why:** the accepted set is derived from the traceability table, and the step refuses both directions.
**How to avoid:** one commit carries the flip, the registry row, `data/expected/important-gates-count.ids`
(recomputed), the 11 toy registries, the 10 toy counts, the 2 toy records and the `important-gates-count-stale`
EXPECT.
**Warning sign:** `gates=173 lines=504` printed after a registry append.

### Pitfall 3: adding a candidate row for the read
**What goes wrong:** `source-candidates-unhashed: <slug>/<src>` — immediately, and unfixably, because a
`reference-only` entry can never satisfy the deciding-source rule.
**Why:** the rule requires `capture: hashed` + a 64-hex sha256 + a `refs/<id>.<ext>` path.
`[VERIFIED: tools/check/kinds/source-candidates.cmake:157-195]`
**How to avoid:** no candidate row. The rights row joins the sources registry, not the candidate ledger.
**Warning sign:** `admissible=3`.

### Pitfall 4: `local_path` on a `reference-only` row
**What goes wrong:** `source-format: <id>/local_path` plus `source-format: <id>/sha256` and
`/size_bytes`, and a fourth finding `source-reference-only-unexplained` if the note also lacks "hash".
**Why:** the branch refuses all three non-null fields. `[VERIFIED: scratch run, this session]`
**How to avoid:** `local_path: null`, `sha256: null`, `size_bytes: null`, and a note that says **why** it is
not hashed (the `SRC-community-emu-docs` precedent).

### Pitfall 5: a claim word in the new `docs/handoffs.md` section
**What goes wrong:** `text-claim-untagged: docs/handoffs.md:<line>`.
**Why:** `text.sh` scans every `docs/**/*.md` for ten claim words with no tag. A procedure that says the
core "runs" in a frontend is exactly that word.
**How to avoid:** `[nc]` on the line, or the H16-1 vocabulary ("accepts", "presents").

### Pitfall 6: a `cleared` rights row with no resolvable `basis`
**What goes wrong:** `rights-cleared-unexplained: <slug>`.
**Why:** the basis must match `^D-?[0-9]+$` **and** appear as `| D-nn |` in `PROJECT.md`'s decision table.
**How to avoid:** `basis: "D-77"` — verified present at `.planning/PROJECT.md:422`.

### Pitfall 7: writing a count literal into a record
**What goes wrong:** the count goes stale on the next commit and a stranger cannot tell which was right.
**Why:** `AGENTS.md` — "Recompute, never quote."
**How to avoid:** every record line names the file and the command; the ledger is the inventory and the
step prints the count (`docs/handoffs.md:6` says this in the page itself).

### Pitfall 8: treating C8's fallback as available
**What goes wrong:** the plan writes "if the interface has no public description, the doc and the handoff
row move into Phase 32" — and Phase 32 is closed, so nothing moves.
**How to avoid:** decide the `[UNK]` branch's consequence **at the opening commit** (§6.4).

---

## 11. Code Examples

### 11.1 A `reference-only` registry row that passes (verified this session)

```json
{ "id": "SRC-libfuturo-interface",
  "title": "the sibling project's interface description and licence",
  "url": "sibling-checkout: a local working copy, not fetched",
  "wayback": null,
  "accessed": "2026-12-02",
  "capture": "reference-only",
  "sha256": null,
  "size_bytes": null,
  "pages": null,
  "rights": "unknown",
  "authority_tier": "tier5-emulator-hint",
  "local_path": null,
  "note": "Not hashed because the tree is a moving directory, not a single document, and nothing was copied: the read is bounded to the interface description and the licence, and no byte of either is committed." }
```

Prints `-- source pass records=1 sources=1 refs-verified=0/0`, rc 0.
`[VERIFIED: tools/check/records.cmake -DKIND=source against a scratch ROOT, this session]`

### 11.2 A `cleared`, nothing-taken rights row (the `libretro-abi` shape)

```json
{ "id": "libfuturo-interface",
  "item": "the second frontend's interface description and licence",
  "disposition": "cleared",
  "basis": "D-77",
  "source": "SRC-libfuturo-interface",
  "taken": "nothing",
  "tokens": [],
  "note": "The bounded read D-77 buys: the interface description and the licence are read once and nothing is copied, vendored or committed, so `taken` is `nothing`. A `cleared` disposition is a decision about naming and shipping, not a finding about behaviour: it says the interface may be named, never that anything about it is true. The token list is deliberately empty as a RECORDED answer: no spelling of this item is refused, and a non-empty list would put a new refused spelling inside `host/` and the twelve operator pages." }
```

### 11.3 The `docs/RIGHTS.md` row (the `item` phrase **verbatim**)

```
| the second frontend's interface description and licence | `cleared` | may be named; nothing was taken, so nothing may be copied or vendored |
```

The middle cell is free text; the **first** cell must contain the row's `item` string exactly, because
`rights-doc-row` is a `string(FIND "${doctxt}" "${ditem}")`.
`[VERIFIED: tools/check/rights-lib.cmake — the operator-page limb]`

### 11.4 The `claims.sh` edit

```sh
HANDOFF_IDS='H7-1 H7-2 H8-3 D10 D11 H16-1 H16-2 H16-3 D10-VID-08 H30-1'
HANDOFF_DISP='H7-1=handed-off H7-2=handed-off H8-3=handed-off D10=not-performed D11=not-performed H16-1=handed-off H16-2=handed-off H16-3=handed-off D10-VID-08=not-performed H30-1=handed-off'
```

### 11.5 The two registry rows (recommended shape)

```
claims control claims-handoff-id-missing FE-03
claims control claims-handoff-disposition FE-03
```

then recompute, never increment:

```sh
awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print "gates=" ng, "lines=" n }' \
  data/expected/important-gates.ids
```

`[VERIFIED: the command recorded in data/expected/important-gates-count.ids's header, run this session
against the real registry → `gates=173 lines=504`]`

---

## 12. State of the Art

Not applicable in the usual sense — this phase adds no technology. The relevant "state of the art" is the
project's own, and three of its mechanisms were extended *for* this phase's neighbours:

| old approach | current approach | when changed | impact on Phase 33 |
|---|---|---|---|
| a rights row committed after the artifact it governs | the row lands **before** the read (W12.1), and `cleared` must name its basis | v0.5.0 (D-59) and v0.7.0 (A12/A14) | the opening commit is the SRC id + rights row, and the read comes after |
| a `handoffs.ids` row with no check behind it | the row set pinned in `claims.sh` in both directions, plus four controls | v0.3.0 Phase 10 (EV-05) | the `H30-1` row costs a step-variable edit |
| a GUI procedure as a phase exit | a handoff row with a gate-checked precondition (W27) | v0.7.0 | the precondition already exists; the procedure is never an exit criterion |
| a `.info` with hand-typed values | a committed key pin, parsed and compared at gate time (W26) | v0.7.0 Phase 32 | the `.info` needs **no** change, and its 17 keys are FE-02's evidence |

---

## 13. Assumptions Log

| # | Claim | Section | Risk if wrong |
|---|---|---|---|
| A1 | `cleared` (not `owner-local-only`) is the honest disposition for a read that takes nothing and produces a *named* decision | §2.2 | both are legal and mechanically quiet with `tokens: []`; the only moved count is `rights-cleared` 2 vs 3. Reversible in one word, and `docs/RIGHTS.md`'s middle cell changes with it |
| A2 | `handed-off` (not `not-performed`) is `H30-1`'s disposition | §4.1 | `not-performed` means "needs hardware or owner-local images that no tool on this host can supply"; a GUI is neither. If the owner reads it the other way, `claims.sh`'s `HANDOFF_DISP` and the row move together |
| A3 | `tier5-emulator-hint` is the right `authority_tier` for the sibling interface description | §1.2 | `tiers.json` restricts that tag's *profile-field* use, not registry rows, and two rows already carry it. A different tag is a one-word change with no other consequence |
| A4 | the phase's own choices — the rights slug, the gate name, the `frontend-decision` home — are genuinely open | §6.2, §5.4 | if a record already answered one of them, asking is a defect. `grep` found none; the three are priced in §5.4/§6.2 |
| A5 | the `[UNK]` branch, if taken, leaves `H30-1` landable | §6.4 | C8's "move into Phase 32" is spent. If the plan reads it otherwise, the phase must drop `H30-1` with a debt row, and that decision belongs at the opening commit |

---

## 14. Open Questions

1. **Which gate name carries FE-03's registry row?**
   - What we know: it must exist (§5.4), and the cheapest honest mechanism is the handoff-ledger control
     under the existing `claims` name (`gates` 173 unmoved, `lines` 504 → 505).
   - What's unclear: whether a name the exit line prints (`frontend-decision`) is *required* by W22's
     "a registry row under a name the exit line does not print would be a mechanism no token points at".
     `[VERIFIED: data/expected/important-gates-count.ids — the 32-02 paragraph]`
   - Recommendation: register under `claims` and print the decision line as a `review` row with a
     pointer; if the plan-checker insists the exit token have a gate name, add the new name and pay
     `gates` +1 and the toy cascade.

2. **Does `H30-1` need a new precondition case at all?**
   - What we know: all three of W27's components exist and read the built artifact (§5.1).
   - What's unclear: whether the checker treats "the precondition case" as a deliverable in its own right
     because A14 lists it.
   - Recommendation: cite the three existing cases in the W22 row as `gate` with their ids, and record in
     the phase record that no new case was built and why (room −5.02, and the existing cases read the
     artifact). A plan that builds one must declare `tests-expected +4` and the toy cascade.

3. **What exactly counts as "the first page of a source"?**
   - What we know: the rights row and the SRC id must precede it (W12.1), and this research's own brief
     forbids opening the sibling tree before they exist.
   - What's unclear: whether *listing a directory* to discover whether a public interface description
     exists is a "page". C8's branch turns on that answer.
   - Recommendation: treat any read of the sibling tree — including a listing — as the read. Land the
     row first. This is the phase's cheapest insurance and the one thing it cannot undo.

---

## 15. Environment Availability

| dependency | required by | available | version | fallback |
|---|---|---|---|---|
| `cmake` | every checker (`records.cmake`, `sources-ledger.cmake`, `sources-stats.cmake`) | ✓ | 4.4.3 (`cmake --version`) | — |
| `git` | `FILELIST` (`git ls-files --cached --others --exclude-standard`) | ✓ | present | a failing git is a named finding, never a clean list |
| `sh` and `dash` | the two-shell gate comparison (lesson 33) | ✓ | `/bin/sh` (bash-as-sh) and `/bin/dash` | — |
| `awk`, `sed`, `grep -E/-F` | every step | ✓ | BSD/macOS base | — |
| `docker` | the container gate (`tools/gate-linux.sh`), W16 | ✓ | present | record `not run: <reason>`; the gate is **not** skipped silently |
| a GUI + a real libretro frontend | `H30-1` | **✗** | — | **by design**: `H30-1` is a handoff row, never a gate step (R17, W27) |
| the sibling project's working copy | the bounded read | ✓ (owner-local) | — | if absent, C8's `[UNK]` branch (§6.4) |
| `refs/` cached copies | `refs-verified`'s numerator | 3 of 4 present on this host, 0 of 4 in the container | — | the container's `0/4` is the **expected** state and is one of the four documented host-token differences |

**Missing dependencies with no fallback:** none that blocks execution. The GUI is the one item with no
fallback, and it is why `H30-1` is a handoff row rather than an exit criterion.

**Missing dependencies with fallback:** the sibling working copy (→ C8's `[UNK]` branch).

---

## 16. Validation Architecture

### Test Framework

| property | value |
|---|---|
| Framework | **none** — this project's "tests" are POSIX-shell gate steps and CMake `-P` checkers, not a unit-test framework |
| Config file | `tools/gate.sh` (the one command), `tools/check/steps/*.sh` (38 steps), `tools/check/records.cmake` + `tools/check/schema/*.txt` (the record DSL), `tools/check/controls/*` (420 negative controls) |
| Quick run command | `sh tools/check/steps/sources.sh` / `.../manifests.sh` / `.../claims.sh` / `.../important-gates.sh` / `.../text.sh` / `.../files.sh`, each with `ROOT`, `CHECK_DIR` and a `FILELIST` built from `git ls-files --cached --others --exclude-standard` |
| Full suite command | `sh tools/gate.sh \| tail -1` then `dash tools/gate.sh \| tail -1`, compared after normalising the three measured-timing families (`step-time`, `gate-time`, `gate-cpu`) |
| Container command | `sh tools/gate-linux.sh` (Ubuntu 24.04 / gcc / cmake, amd64 emulated) |

`[VERIFIED: tools/gate.sh:1-100; .planning/milestones/v0.6.0-MILESTONE-CLOSE.md:107-125]`

### Phase Requirements → Test Map

| Req ID | Behaviour | Test Type | Automated Command | File Exists? |
|---|---|---|---|---|
| FE-03 (a) | the new `SRC-` id resolves and its inventory line agrees in both directions | unit (record DSL) | `cmake -DROOT=$PWD -DKIND=source -P tools/check/records.cmake` | ✅ |
| FE-03 (b) | the rights row's grammar, disposition, `basis` and `source` resolve; `docs/RIGHTS.md` carries its `item` | integration | `sh tools/check/steps/manifests.sh` | ✅ |
| FE-03 (c) | the rights row is not an orphan and joins nothing it should not | integration | `cmake -DROOT=$PWD -DCHECK_DIR=tools/check -P tools/check/sources-ledger.cmake` | ✅ |
| FE-03 (d) | `handoffs=10` and the row set is pinned in both directions | integration | `sh tools/check/steps/claims.sh` | ✅ |
| FE-03 (e) | FE-03 is covered by a registry row that resolves to a real mechanism | integration | `sh tools/check/steps/important-gates.sh` | ✅ |
| FE-03 (f) | the precondition reads the built artifact (exports, `.info` parse, stem agreement) | e2e (built artifact) | `ctest` → `tests/runner-process-tap.sh` → `runner-process.libretro.{exports,info}` + `runner-process.judge.libretro-symbols` | ✅ |
| FE-03 (g) | the new prose carries no untagged claim word | unit | `sh tools/check/steps/text.sh` | ✅ |
| FE-03 (h) | the module and the `.info` remain non-members | unit | `sh tools/check/steps/pkg-install.sh`, `.../files.sh` | ✅ |
| FE-03 (i) | the decision line | **manual-only by design** | — (a `review` row with a W22 pointer; see §6.2) | n/a |

### Sampling Rate

- **Per task commit:** the one step the task touches (`sources.sh` for §1, `manifests.sh` for §2,
  `claims.sh` for §4, `important-gates.sh` for §5.4, `text.sh` for the prose).
- **Per wave merge:** `sh tools/gate.sh` **and** `dash tools/gate.sh`, sequentially, `cmp`-compared after
  normalising the three timing families.
- **Phase gate:** full suite green in both shells plus `sh tools/hygiene.sh --tree` and
  `sh tools/hygiene.sh --history` (compared to the pin's **baseline**, never to a count) plus the container
  gate or a visible `not run: <reason>`, before `/gsd:verify-work`.

### Wave 0 Gaps

**None.** Every check FE-03 needs already exists and already passes at `cd18592b`. This phase adds no test
file, no case and no control. The Wave 0 section is empty **by measurement**, not by omission: the six
steps that judge this phase's artifacts were each executed this session and each exited 0.

`[VERIFIED: sources.sh, manifests.sh, claims.sh, important-gates.sh, text.sh, files.sh all executed at
cd18592b and exited 0 with the pass lines quoted in §3]`

---

## 17. Security Domain

`security_enforcement: true`, `security_asvs_level: 1`, `security_block_on: high`.
`[VERIFIED: .planning/config.json — the workflow block]`

This phase writes no code that parses untrusted input, opens no socket, and installs nothing. Its attack
surface is **the records**: a wrong record lets a later phase assert something no mechanism backs.

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---|---|---|
| V2 Authentication | no | — |
| V3 Session Management | no | — |
| V4 Access Control | no | — |
| V5 Input Validation | **yes** | every new value is validated by a committed grammar, not by a human: `schema/source.txt`'s `match`/`enumfrom` lines, `rights-lib.cmake`'s `rights_shape`, `claims.sh`'s four-token awk, `important-gates.sh`'s four-column awk. A blank is a refusal (`rights-blank`), never agreement (W23) |
| V6 Cryptography | no | no hash is computed over a new artifact; the one digest a packet names is `cmake -E sha256sum` over a build output, which is an identity, not a security primitive |
| V7 Error handling / logging | **yes** | every refusal is **named** with a token and a detail, never a silent skip: `source-reference-only-unexplained`, `rights-cleared-unexplained`, `claim-handoff-row: unknown id`, `important-gates-complete-uncovered` |
| V12 Files and resources | **yes** | `kinds/source.cmake` refuses a `local_path` outside `refs/<id>.<ext>`; `sources-ledger.cmake`'s one classification stats every `data/rights/*.json` entry before opening it, so a planted FIFO cannot hang the gate (W21) |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---|---|---|
| a rights row committed **after** the bytes it governs (the inversion W12.1 exists to prevent) | Repudiation | the opening commit carries the SRC id + rights row; the read comes after |
| a `cleared` disposition granted by a one-word edit with no recorded decision | Elevation of privilege | `rights-cleared-unexplained` — a `cleared` row must name a `basis` that is a real `PROJECT.md` decision row (SECURITY.md F-02, T-21-07) |
| a handoff row deleted so `handoffs=10` is asserted with 9 rows behind it | Tampering | the row set is pinned in `claims.sh` both directions (`missing id` / `unknown id`), plus four controls |
| a Complete requirement with no mechanism (the G-01 shape) | Repudiation | `important-gates-complete-uncovered`, with the accepted set **derived** from the traceability table |
| a `reference-only` registry row carrying a `local_path` that escapes the repository | Information disclosure | `source-format: <id>/local_path` — verified by execution in §1.3 |
| an owner image, EXEC or GROM named in a tracked path or a case | Information disclosure | R18 + `binary-ext.txt` + the naming limb + `binaries-listed=0` |
| a non-regular file at a rights path hanging a reader forever | Denial of service | W21/F-12's one classification: `file(SIZE)` (a bare stat) then one `sh -c 'test -f'` over the zero-size candidates only |

**One residual, recorded:** the ledger "cannot decide whether the author of a licence statement had the
authority to give it". `[VERIFIED: tools/check/rights-lib.cmake — the `Limit:` paragraph]` The bounded read
of a licence is a reading, not a legal opinion, and the record must say so.

---

## 18. Sources

### Primary (HIGH confidence — read in full and, where a predicate exists, executed this session)

- `tools/check/schema/source.txt`, `tools/check/kinds/source.cmake`, `tools/check/records.cmake` — the
  registry grammar and its two capture branches; **eight scratch invocations** of
  `records.cmake -DKIND=source` isolated every refusal named in §1.3.
- `tools/check/rights-lib.cmake` — the row grammar, the three dispositions, the `cleared` basis rule, the
  naming limb and its twelve-page scope, the operator-page `item` rule.
- `tools/check/sources-ledger.cmake` — the candidate ledger, the verdict record, the freeze pin, the rights
  join in both directions, the class-coverage count.
- `tools/check/kinds/source-candidates.cmake`, `tools/check/schema/source-candidates.txt`,
  `tools/check/sources-stats.cmake` — the deciding-source rule that forbids an `admissible` +
  `reference-only` pair.
- `tools/check/steps/{sources,manifests,claims,important-gates,text,files}.sh` — **all six executed** at
  `cd18592b`; their pass lines are quoted in §3.
- `tests/runner-process-tap.sh` — the three W27 components, their stand-ins and their complete-token-set
  rule.
- `tools/check/libretro-info.sh`, `host/CMakeLists.txt`, `host/libretro/ivs_retro_libretro.info`,
  `host/libretro/ivs_libretro.c` — the artifact names, the stem rule, the two system-directory names.
- `data/{sources.json, sources/candidates.json, sources/verdict.json, tiers.json, rights/*.json}`,
  `data/expected/{sources,source-candidates,rights,rights-pinned,handoffs,important-gates,
  important-gates-count,important-gates-excluded,libretro-info,pkg-install-files}.ids` — every count in §3.
- `.planning/{REQUIREMENTS.md,ROADMAP.md,PROJECT.md,STATE.md,MILESTONE-CONTEXT.md,config.json}` and
  `.planning/ops/{GUARDRAILS-v0.7.md,INDEX.md,RELEASE-OPS.md}`.
- `.planning/research/v0.7.0-scoping-frontends.md` §§1.5B, 3.1, 4.4, 4.5.
- `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` — the close's shape, the cost window, the release line.

### Secondary (MEDIUM confidence)

- `.planning/phases/32-…/{32-CONTEXT.md,32-03-PLAN.md,32-03-SUMMARY.md}` — the boundary Phase 32 drew and
  the two stale sentences in `docs/handoffs.md`.
- `.planning/phases/31-…` via `data/expected/important-gates-count.ids`'s recorded paragraphs — the
  two-direction rule for a `Complete` flip.

### Tertiary (LOW confidence)

- **None.** No claim in this document rests on training knowledge alone except A1, A2 and A3, which are
  labelled `[ASSUMED]` in §13 and are one-word reversals.

### Deliberately not consulted

The LibFuturo working copy and every sibling project directory. The project's W12.1 rule puts a rights row
and an `SRC-` id **before** the first page of a source, and that row did not exist when this research was
written. This research is the mechanics, from this repository only.

*Corrected 2026-12-01 (plan 33-01, lesson 25).* The paragraph above named that working copy by its absolute
path. A record certifying the absence of a path shape must not quote the shape, so the sentence now names
the sibling project by title only and describes the location as a shape ("the LibFuturo working copy"),
never as a path. Commit `7026f019dc` still carries the quoted form, because a rewrite of published history
is an owner-only hard stop; that commit is pinned in `data/expected/hygiene-history-pinned.ids` rather than
rewritten.

---

## Metadata

**Confidence breakdown:**

- **Standard Stack (the record machinery):** HIGH — every grammar was read in the file that judges it, and
  every count was recomputed by running the step that prints it.
- **Architecture (the commit shape):** HIGH on the file set and the ordering; MEDIUM on which gate name
  carries FE-03 (priced, both branches, §5.4).
- **Pitfalls:** HIGH — five of the eight were **executed** as scratch trees or read out of a pinned
  variable, not inferred.
- **The decision line's home:** MEDIUM — the two branches are priced but the choice is the phase's.
- **C8's `[UNK]` branch:** MEDIUM — the label and the table are verified; the consequence of Phase 32 being
  closed is verified; the choice between "land `H30-1` anyway" and "drop it with a debt row" is open.

**Research date:** 2026-12-02
**Valid until:** 2026-12-16 (14 days — the count surface is stable, but every figure moves the moment the
first commit of this phase lands, so a plan written later must re-run §3's commands rather than copy the
table).
