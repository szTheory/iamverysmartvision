# Phase 25: The Applicability Vocabulary - Context

**Gathered:** 2026-11-29
**Status:** Ready for planning

<domain>
## Phase Boundary

Phase 25 gives the gate two closed vocabularies — one for *this rule does not apply in
this tree's state, and here is why* and one for *what discharges this rule* — plus the two
record kinds that read them, dispatched through the **existing** `profile` step, and makes
the source ledger refuse a non-regular file before it reads it.

It delivers: `data/expected/profile-applicability.ids`, `data/expected/profile-discharge.ids`,
their count pin, a `profile-dependents` kind and a `profile-discharge` kind (schema + hook +
stand-ins + liveness guards), Q1's and Q2's mechanisms, W18.1's two rights refusals, and
F-12's bounded directory read with its `fifo-refused` limb.

It decides nothing about any profile field. `data/profiles/intv-2609-ntsc-family-p1.json`,
`data/expected/profile-fields.ids` (155), `unknown-fields=48`, every golden, digest,
snapshot literal and rule statement stay exactly as they are. `steps=38`. No claim is
minted: `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.

Exit line (printed from files, on the `profile` step's own last line):

```
-- profile pass records=155 fields=155 unknown-fields=48 applicable-vocab=3 discharge-vocab=3 denotation=3/3
-- sources-ledger pass … fifo-refused=1
```

</domain>

<decisions>
## Implementation Decisions

### The two vocabularies: carriers, spelling and denotation

- The applicability vocabulary lives at `data/expected/profile-applicability.ids`, one row per
  word, three words: `generator-read`, `generator-unread`, `core-read`. The discharge vocabulary
  lives at `data/expected/profile-discharge.ids`: `gate`, `review`, `none`. — **Reversibility:**
  costly — every Phase 26 ledger row, Phase 27 measurement row and Phase 29 lookup row cites one
  word from each, so renaming a word re-opens every row that cites it.
- **The stored discharge tokens are `gate | review | none`.** `GUARDRAILS-v0.6` W22.1 and
  `REQUIREMENTS.md` TOOL-12 win over `v0.6.0-scoping-phases.md`'s long form
  (`gated`, `review-discharged`); the adjudication is already recorded in
  `v0.6.0-scoping-guardrails.md` ("This file wins on spelling (W22.1)") and
  `v0.6.0-scoping-verification.md` (the three-word mapping table). One mapping line in this
  phase's record and one comment line in `profile-discharge.ids`' header name the two dead
  spellings as non-tokens; no machine-read block spells the long form, and a row carrying
  `gated` is refused by name because the vocabulary is closed. The frozen scoping files are
  **not** edited (INDEX rule 4: archives and frozen oracles are append-only).
- Each vocabulary row carries its word **and its meaning**, `<word> <meaning>`, so the pin is
  data and not prose: applicability meanings are the *state* each word asserts, discharge
  meanings are what the word's pointer must resolve to. The denotation pin itself is a
  `VOCAB_PAIRS`-shaped list in the check script (the `tools/check/sources-ledger.cmake:1003`
  idiom, reused not copied): a word whose meaning is re-pointed at another word's meaning is
  refused **by word** (`profile-vocab-denotation: <word>`), a fourth word is refused by name
  (`profile-vocab-pair: <word>`), and a missing word is refused by name
  (`profile-vocab-missing: <word>`).
- A three-line inventory does not pin its own count (measured: appending a fourth word prints
  `applicable-vocab=4` at rc 0). The count is pinned by
  `data/expected/profile-vocab-count.ids` — two rows, `applicable-vocab 3` and
  `discharge-vocab 3` — with `profile-vocab-count-stale: <token> (printed <p>, expected <e>)`
  and `profile-vocab-count-missing: <token>`, the `important-gates-count.ids` idiom verbatim.
- `denotation` is **one** printed figure, `3/3`, computed as the weaker vocabulary's pinned-word
  count over the count file's pinned size, with `if()` comparisons (this tree's `math(EXPR)` has
  no comparison operator — measured). The denominator is the stored pin, never `list(LENGTH)`, so
  a vocabulary that lost a word prints `2/3` instead of shrinking quietly; the numerator is the
  minimum, so `3/3` can only print when both vocabularies are fully pinned. The adjacent
  `applicable-vocab=` and `discharge-vocab=` counts say which one is short.
- The vocabulary limbs must also run when the ledger record file is absent or empty
  (`records.cmake` returns early on an empty file, so a `hook_finish`-hosted vocabulary check
  would silently not run). The limb therefore lives in the check script that the `profile` step
  invokes, before any kind dispatch, and an empty-ledger case in the consolidated control proves
  it runs.

### The two kinds and the step dispatch

- Both new kinds are dispatched from `tools/check/steps/profile.sh`, which loops over
  `profile`, `profile-dependents` and `profile-discharge` (the `vocab.sh` two-kind loop is the
  committed precedent), prints each kind's own output, and ends with **one** merged pass line
  whose last three tokens are `applicable-vocab=`, `discharge-vocab=` and `denotation=`.
  `steps=38` is unmoved: no new step script, and `profile` stays a preflight step (its script
  names neither `IVS_GATE_DIR` nor `build/`).
- Every parsed stat must be non-empty or the step exits non-zero. Without that guard a renamed
  stat yields `applicable-vocab= discharge-vocab=` on a line that still exits 0 — an empty
  comparison reading as agreement, which is the defect this milestone exists to prevent.
- The ledger's rows live in `data/profile-dependents.json` (a data record at `data/`'s root, the
  `data/claims.json` / `data/discrepancies.json` shape) with its inventory at
  `data/expected/profile-dependents.ids`. `data/profiles/` gains **no** file (I12); its two new
  directories, `predictions/` and `measurements/`, are Phase 26's and Phase 27's.
- The rule-discharge rows live in `data/discharge.json` with the inventory
  `data/expected/discharge-rules.ids`. They are not new keys on the profile record: the profile
  record has 17 committed control overlays and adding a top key would touch every one of them.
- **The ledger's opening state is declared, not blank.** Phase 25 writes no ledger row (A7 must
  be an ancestor of the first ledger row, W18.1), so the ledger's zero-row state is pinned by
  `data/expected/profile-dependents-open.ids` (`rows 0`, `until phase-26-freeze`) and refused by
  name when the file's row count disagrees with it, or when the file is absent and the pin does
  not declare the absence. Q1's consulted-count limb is exercised in Phase 25 by the
  consolidated control and by an in-step selftest, so `consulted=0 rows=0` is never the only
  evidence.

### The discharge taxonomy (W22) and its three refusals

- "Every rule row" is bounded to **this milestone's own rule rows plus the three worked
  conversions**, not the whole guardrail corpus and not the 439-line gate registry (a milestone
  may not become the backlog, R16). The inventory is derived from the rule ids the v0.6.0
  guardrails restate, plus `W11.2`, `I9` and `ci-runs.tsv` from W22.2, so a hand-picked subset
  cannot pass: the derived set and the committed inventory are compared in both directions
  (`discharge-rules-id-missing` / `-id-extra`).
- The three worked conversions are committed as real rows with their real pointers: `W11.2` →
  `none` with its debt ids and its reversal (an append-only `id`+`read_disposition` inventory
  with a subset check), `I9` → `review` with a committed record and a dated line, `ci-runs.tsv`
  → `none` with `R-04`. `M-09` and `R-04` are **not** in `STATE.md` (measured); they live in
  `.planning/milestones/v0.5.0-MILESTONE-AUDIT.md`, so the `none` resolver reads a **named pair**
  of debt ledgers and prints `debt-sources=2 debt-rows=<n>` — otherwise the check that exists to
  bless those two rows would refuse them.
- A `review` row's pointer resolves only to a committed record **and a dated line inside the
  located section**. Measured: the v0.5.0 close's §8 (the section the scoping file names) carries
  no date and §5 does, so the pointer must name the dated section; relaxing the rule to "the file
  contains any date" would make the limb unfalsifiable.
- The three refusals are one per discharge value, implemented in the kind hook (not in the schema
  DSL, which has no negation and would fire a `-format` token that proves the wrong half):
  `profile-discharge-unregistered: <rule>/<pointer>` (a `gate` row whose pointer is not a
  `<gate> <kind> <id>` triple the registry holds), `profile-discharge-review-missing: <rule>/<path>`
  (a `review` row whose pointer does not resolve to a committed record with a dated line), and
  `profile-discharge-none-unrecorded: <rule>` (a `none` row with no debt id in the named ledgers
  and no reversal condition of at least three underscore-joined words).

### Q1's rule, the rights refusals and the blank

- A cell whose evidence is absent reads `not-applicable: <reason>` with the reason drawn from the
  applicability vocabulary; a blank is `profile-dependents-empty-evidence: <row>/<column>`, never
  agreement. The kind prints the rows it **consulted** and compares that to the row count.
- W18.1's two rights refusals are committed in the kind **before** any ledger row exists:
  `profile-dependents-digest: <row>/<column>` (a 64-hex token in any cell except the frozen
  prediction's own `sha256` column) and `profile-dependents-owner-observable: <row>` (an
  observable naming a picture, frame, pixel, `.ppm`, `.wav`, `.vraw`, `.ivsn`, `.ivst` or a path
  outside the work tree). Both are exercised by committed stand-ins in Phase 25, so the refusal
  exists and can fail before the data it will guard arrives.

### F-12: a directory reader that stats before it opens (W21)

- The hang is at the **read**, not the glob: `file(GLOB …)` lists a planted FIFO, and
  `file(READ)` blocks on it (measured `timeout 15` → rc 124 with no output, exactly as the
  guardrail records). A second, earlier unguarded read of `data/rights/<slug>.json` exists on the
  forward limb, so **both** limbs consume one classification.
- The classification is a stat, never an open: `file(SIZE)` is a bare stat on both file types
  (measured: returns `0` on a FIFO without blocking), and only when a zero-size entry exists does
  one `sh -c 'test -f'` process classify the candidates (`test -f` is true only for regular files
  and follows symlinks; measured identical under `sh` and `dash`). A clean tree spawns no process;
  a planted tree spawns one. `cmake -E sha256sum` on a FIFO blocks and `IS_READABLE` is cmake
  3.29+ (above the 3.25 floor and TRUE for a FIFO) — both are refused by measurement, not taste.
- A non-regular entry is refused **by name** (`source-ledger-fifo-refused: <relpath>`, a named
  informational line) and counted (`fifo-refused=<n>`, a stat on the `sources-ledger` pass line),
  and it is never added to the readable set, so the row it shadows is reported by the existing
  `source-ledger-rights-not-clearable` token rather than silently skipped.
- The liveness limb is the same run: the legitimate rows are still read (`rights-joined=9`
  unmoved) and `fifo-refused=1` prints beside it, so a reader that refuses everything is itself
  refused. A regular file with the planted name must not fire (`fifo-refused=0`).
- The stand-in rides the **existing** `sources-ledger` step as in-step selftest cases in
  `tools/check/steps/sources.sh` (the `selftest_case` harness, 55 cases today), one appended line
  in `data/expected/sources-selftests.ids`, and **no** new control directory: the measured price
  of the in-step unit is 0.05 hosted cpu-s against a control's 0.31, and the selftest harness
  already builds a here-doc tree carrying `data/rights/`. `steps=38` unmoved.

### Counts, registry delta, cost and the frozen figures

- Every count is recomputed at the plan's own start commit and printed with that sha; none is
  incremented by hand and none is quoted. Measured at HEAD `7d7b8d35`: `gates=162 lines=439`
  (matching `important-gates-count.ids`), `steps=38` (`preflight=29 producers=9`),
  `controls=418`, `fields=155`, `unknown-fields=48`.
- **I13's pair is consistent and is read as a milestone end state, not a per-phase quota:**
  `gates 162→167` is five new gate *names* and `lines 439→449` is ten new *rows* (ten rows over
  five names closes the arithmetic; five rows would not). Phase 25 declares its own delta by
  recomputation at its start commit and may take fewer names and more rows; the milestone close
  recomputes the pair from the file and records the deviation if the declared end state is missed.
- Two frozen-figure defects are corrected **by appended note, in their own commit**, never by
  editing the frozen line: (a) I13 says "eleven toy count files"; there are **eleven toy
  registries and ten toy count files** (the eleventh registry is the `important-gates-count-stale`
  overlay, which deliberately carries no count file and inherits `_good`'s) — measured; (b)
  `v0.6.0-scoping-verification.md` labels Phase 25's checks `TOOL-11` (TOOL-11 is the measurement
  requirement) and names two discharge limbs (`-resolved-zero`, `-mislabelled`) that W22 and
  TOOL-12 do not; the registry rows use `REQUIREMENTS.md`'s ids and W22's three tokens.
- `TOOL-12` flips to `Complete` in `.planning/REQUIREMENTS.md` **in the same commit** as its
  registry rows: the accepted-requirement set is derived from `Complete` traceability rows, so a
  row naming `TOOL-12` while the requirement is `Pending` is `important-gates-unknown-id`
  (measured), and a `Complete` requirement with no row is `important-gates-complete-uncovered`.
  The two toy requirement records and the eleven toy registries move in that same commit, each
  count recomputed from its own tree.
- New controls are capped at **two** for this phase, and one consolidated `profile` control is
  preferred: a single overlay can doctor the vocabulary files, the ledger and the discharge record
  at once because one `CHECK=profile` run dispatches all three kinds, and an `EXPECT` may hold up
  to eight tokens (measured precedent: eight in `claims-handoff-artifact`). F-12 takes **zero**
  controls. The `_good` tree gains every new data file, or `_good/profile` fails.
- Cost: Phase 25 prices **1.01** hosted cpu-s against the 21 allowance and the 5.6 ceiling; the
  two extra kind dispatches cost ≈0.40 hosted, the consolidated control 0.31, the in-step selftest
  0.05 and the registry rows 0.005 each, so the phase lands near its line. No lever is taken. The
  pre-committed lever order (cost scoping §4.1, L1–L6) decides if the measured line overruns; a
  check, oracle, golden or pinned-default test is never a lever.

### Verification shape

- Each new mechanism ships three artifacts in one commit: a must-fail id registered in
  `data/expected/important-gates.ids` under TOOL-12, a **liveness guard** proving the compared
  thing happened (rows consulted > 0, words pinned = pinned size, `rights-joined` unmoved beside
  `fifo-refused=1`), and a committed **stand-in** showing the guard fail.
- Automated: every count, join, set equality, refusal, stat and liveness comparison above.
  Throwaway: the 15-second FIFO reproduction in a `/tmp` scratch tree (run once, recorded, removed).
  CI: nothing new (I1: no new step, fault or golden). Handed off: nothing new — zero human UAT,
  `handoffs` stays 9.
- The container gate (W16) runs at this phase's exit with its log copied first, or a visible
  `not run: <reason>`; the Linux limb of `file(SIZE)`/`test -f` is the one item the container run
  settles (measured only on macOS at discuss time). Both shells run sequentially and `cmp`
  identical, never concurrently.

### Decided autonomously
- [Vocabularies] Q: "Do the vocabulary rows carry their meanings in the data file or in the check script?" → Selected: "word + meaning in the data file, with the denotation pair list in the check script" — a data-only change is a two-line diff a control can doctor, and the script holds the one canonical pair list.
- [Vocabularies] Q: "Is the vocabulary inventory the count carrier, or is a separate count file needed?" → Selected: "separate `profile-vocab-count.ids`" — measured: a three-line inventory prints `4` at rc 0 when a fourth word is appended, so it pins nothing.
- [Kinds] Q: "Where does the discharge rule-row record live?" → Selected: "`data/discharge.json` with `data/expected/discharge-rules.ids`" — `data/profiles/` may gain no file (I12) and the profile record's 17 overlays make a new top key expensive.
- [Kinds] Q: "Does the `profile-dependents` kind pass with zero rows in Phase 25?" → Selected: "yes, with a declared zero-row pin (`profile-dependents-open.ids`), never a blank" — A7 must be an ancestor of the first ledger row, and a declared opening state is a count, not an absence.
- [Q1] Q: "Does the empty-evidence refusal live in the schema DSL or the kind hook?" → Selected: "the hook" — the DSL cannot express `not-applicable: <reason>` (a prefixed value) without a regex that would also accept a blank reason.
- [W22] Q: "How many registry rows does the discharge taxonomy need?" → Selected: "one row per refusal token, under the fewest gate names that stay truthful" — a control's EXPECT can carry several refusals, but a gate name that covers another family's refusals is an overstated registry (F-08's defect class).
- [F-12] Q: "Is the FIFO stand-in a control directory or an in-step selftest?" → Selected: "in-step selftest" — measured 0.05 against 0.31 hosted, and the harness already carries `data/rights/`.
- [Counts] Q: "Is I13's `lines 439→449` an arithmetic error?" → Selected: "no — ten rows over five names; the error was reading it as five rows" — recomputed arithmetic, recorded so no later phase re-litigates it.
- [Records] Q: "Do the toy mirrors move `+5` in this phase?" → Selected: "no — one accepted requirement moves them `+1` each, and each count is recomputed from its own tree" — TOOL-12 is the only requirement this phase accepts.

### Claude's Discretion
The exact file names inside `data/` for the two new record files, the exact column order of the
ledger row, and the exact shape of the `profile-dependents-open.ids` pin are the planner's, provided
each is committed, pinned by a count where it can move, and refused by name when absent.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/check/records.cmake` — the generic record checker: `file`, `topkeys`, `keys`, `top`,
  `array|members`, `idkey`, `inventory` (set equality both directions), `hook`, and the
  `req|nonblank|match|enumfrom|when` rules. It emits `<kind>-{schema,file-missing,file-empty,
  parse,unknown-topkey,missing-top,type,empty,duplicate-id,unknown-key,missing,blank,format,
  unknown-ref,inventory-missing,inventory-empty,inventory-duplicate,enum}` and prints
  `<kind> pass records=<n> <hook stats>`.
- `tools/check/kinds/profile.cmake` — the hook shape (`hook_record` / `hook_finish`, `gate_fail`,
  `gate_incr`, `gate_count`, `gate_stat`); `tools/check/kinds/source-candidates.cmake` — the
  first-field reader used to read another file's ids.
- `tools/check/steps/vocab.sh` — the two-kind loop that merges several kinds onto one pass line.
- `tools/check/pass-line.sh` — the rule: a step exiting 0 must END with its `-- <step> pass` line;
  `tools/gate.sh` extracts tokens only from `^-- <step> pass `, so sub-kind lines contribute none.
- `tools/check/sources-ledger.cmake:1003` — `VOCAB_PAIRS`, the word→meaning denotation pin, with
  the re-pointing refusal and the missing-word refusal; `:889` the `file(GLOB …)` over
  `data/rights/*.json` and `:854` the forward-limb read, both hanging on a FIFO.
- `data/expected/important-gates-count.ids` — the `<token> <n>` count pin, with
  `-count-missing` and `-count-stale` tokens.
- `tools/check/steps/sources.sh` — `selftest_case`, 55 cases, each building a here-doc tree with
  `data/rights/`; `data/expected/sources-selftests.ids` is the inventory.
- `tools/check/controls/` — 418 controls; one overlay can doctor several data files and one
  `EXPECT` may hold eight tokens; `_good/tree` must pass every distinct `CHECK`.

### Established Patterns
- Counts are printed from files, compared to a committed pin, and recomputed at each plan's start
  commit; a quoted figure that disagrees with the file is a defect to correct where it lives.
- Frozen oracles and archived records are corrected by appended note with its own commit.
- A new mechanism lands three artifacts in one commit: a registered must-fail id, a liveness
  guard, and a committed stand-in that shows the guard failing.
- The registry's `gates`/`lines` are recomputed by `awk` from `important-gates.ids`; the accepted
  requirement set is derived from `Complete` traceability rows minus the exclusion ledger.

### Integration Points
- `tools/check/steps/profile.sh` (the dispatch), `tools/gate.sh` (the step inventory and replay),
  `data/expected/important-gates.ids` + its count pin, the eleven toy registries, the ten toy count
  files, the two toy requirement records, `data/expected/controls/*.ids` (418 ids),
  `.planning/REQUIREMENTS.md`'s traceability row for TOOL-12, and `data/expected/sources-selftests.ids`.

</code_context>

<specifics>
## Specific Ideas

- Reuse the `VOCAB_PAIRS` denotation idiom and the `important-gates-count` count-pin idiom rather
  than inventing a third; the milestone's own argument is that one spelling, one mechanism.
- The `profile` pass line keeps its existing prefix unchanged and appends the three new tokens, so
  every earlier log stays readable and the exit token string is a prefix match away.
- The FIFO refusal is **named** and **counted**: `source-ledger-fifo-refused: <relpath>` names the
  path, `fifo-refused=<n>` counts it, and `rights-joined=9` sits beside them as the liveness limb.

</specifics>

<deferred>
## Deferred Ideas

- The 48 ledger rows and their classification are Phase 26's (A8); this phase opens the kind, not
  the ledger.
- The prediction rows, the falsifier's `differ=0`/`differ=1` stand-in pair and the ancestry proof
  are Phase 26's (A9).
- The variant probe, the canary and `live=<n>` are Phase 27's.
- The lookup, the deferred list and the close are Phase 29's.
- F-12 may be re-pointed to Phase 29 only if this phase cannot meet its exit in two plans —
  re-pointed, recorded, never silently dropped (scoping-phases §3).
- The 31 parked records-debt rows stay parked by name (R16, D-74); `M-08` (the parked
  `claims-exit.ids` mechanism), `F-13`, `M-09`, `T-07`, `T-08`, `T-10`, `T-11` and `R-04` keep
  their rows and their reversal conditions.

</deferred>

---

## Amendments (post-research, 2026-11-29)

Recorded after `25-RESEARCH.md` measured six open questions. Each is a reversible technical
choice auto-selected under `.planning/AUTONOMY.md` §1; an amendment supersedes conflicting text
above, and a plan citing it cites the amendment id.

- **A-25-01 — the discharge inventory is 21 rows.** Derived from `GUARDRAILS-v0.6.md` §1.3's
  top-level rows **and their dotted provisions** (18), plus the three worked conversions
  (`W11.2`, `I9`, `ci-runs.tsv`) = 21. The provision rule is applied uniformly because W22.2
  itself names `W11.2`, a provision of a v0.5 row. The derivation command, its output count at
  the plan's start commit and the both-way equality run at gate time are all printed.
- **A-25-02 — the control tree carries a `GUARDRAILS-v0.6.md` of its own.** A prose
  derivation is the only way "a hand-picked subset cannot pass" is true, so
  `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` is a copy of the source.
  **Superseded in spelling by A-25-08**: "byte-identical" is impossible under `tools/`, so the
  mirror — and each of the three record mirrors A-25-08 names — is the `ascii-render` of its source.
  The residual — a doctored pair could agree — is recorded as an accepted limitation in the
  phase record, exactly as the two toy requirement records already are; closing it would be a new
  drift mechanism (R16).
- **A-25-03 — a third count token exists.** `profile-vocab-count-inventory-missing: <path>` is
  refused **once** when `data/expected/profile-vocab-count.ids` is absent, so an absent pin cannot
  read as agreement (the `sources-ledger.cmake` missing-page precedent).
- **A-25-04 — the discharge stats splice onto the merged line.** `discharge-rows=`,
  `discharge-resolved=`, `debt-sources=` and `debt-rows=` are spliced onto `-- profile pass`
  **before** the three vocabulary tokens, so the frozen exit string stays a suffix and every stat
  is visible to the gate summary (`gate.sh` extracts tokens only from `^-- <step> pass `).
- **A-25-05 — `data/expected/profile-dependents.ids` is committed in Phase 25** with
  `#allow-empty: declared zero-row opening state, pinned by profile-dependents-open.ids`, and
  Phase 26 replaces the empty body with the 48 ids. The schema stays complete, the consolidated
  control stays satisfiable, and A8's freeze is intact.
- **A-25-06 — the FIFO exit token's carrier.** `sources.sh` filters the `-- sources-ledger pass`
  line out of the gate log and splices its stats onto `-- sources pass`, so the direct-invocation
  form is `-- sources-ledger pass … fifo-refused=1` and the gate log's carrier is the spliced
  `-- sources pass … fifo-refused=1`. Both are printed from the same stat; the plan states which
  line the verify block greps.
- **A-25-07 — F-12's shadowed-row sentence is narrowed to candidate slugs.** The F-12 bullet above says
  "the row it shadows is reported by the existing `source-ledger-rights-not-clearable` token rather than
  silently skipped". That is true only where a row exists to shadow: the forward limb iterates
  `data/sources/candidates.json`'s nine slugs, so a non-regular entry at a **candidate** slug
  (`gi-1980-catalog`, `gi-1982-catalog`, …) is refused by name, counted, and lands on
  `source-ledger-rights-not-clearable`. A non-regular entry at a **rights-only** slug — `exec-image`
  is the measured example, a `data/rights/` row with no candidate row — has no candidate row to
  shadow, so it is refused by name (`source-ledger-fifo-refused: <relpath>`) and counted
  (`fifo-refused=<n>`) and **no** `-not-clearable` line is owed. Plan 25-03's **committed** selftest
  stand-in plants its FIFO at `data/rights/planted.json` — a slug that is neither a rights row nor a
  candidate slug, so it is refused by name and counted and no `-not-clearable` line is owed. The
  shadowing case at `data/rights/gi-1980-catalog.json` (both a rights row and a candidate slug) is
  Task 1's **verify** near-miss on a scratch tree, not a committed case.
- **A-25-08 — all four `_good` `.planning` mirrors are the `ascii-render` of their sources, not
  byte-identical copies.** A-25-02 asked for a byte-identical
  `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md`. Measured:
  `tools/check/integrity.cmake:62-66` refuses any non-ASCII byte in a path under `tools/`, and the
  source carries 71 non-ASCII lines (em dashes and rule-id primes), so a byte-identical copy is
  `-- FAIL integrity-non-ascii: tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` and
  `_good/profile` could never be green. The same limb applies to the three records the resolvers read,
  which are copied just as literally: `tools/check/controls/_good/tree/.planning/STATE.md` (94
  non-ASCII lines), `…/.planning/milestones/v0.5.0-MILESTONE-AUDIT.md` (191) and
  `…/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md` (48) are three more `-- FAIL integrity-non-ascii`
  lines (measured). All **four** mirrors are therefore produced by the **one named mapping**
  `ascii-render` — a rule id's U+2032 prime becomes `-prime`, and any other non-ASCII byte becomes
  `-` — which is the same mapping the derivation applies to the real prose, so the derived set is
  identical in both trees; the mapping touches no byte of a debt id and no byte of a `YYYY-MM-DD`
  line (measured on the rendered close mirror: §5 `dates=1`, §7 `dates=2`, §8 `dates=0`, and all seven
  debt ids still whole tokens). A-25-02's property is kept and its residual unchanged: a rotted mirror
  changes the derived set or a resolver's answer and `_good/profile` goes red, and
  `ascii-render <source> | cmp - <mirror>` is the drift limb the plan's verify runs **once per
  mirror**, four times. The frozen sources themselves are not edited.
