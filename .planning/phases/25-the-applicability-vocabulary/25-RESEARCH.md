<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**The two vocabularies: carriers, spelling and denotation**

- The applicability vocabulary lives at `data/expected/profile-applicability.ids`, one row per
  word, three words: `generator-read`, `generator-unread`, `core-read`. The discharge vocabulary
  lives at `data/expected/profile-discharge.ids`: `gate`, `review`, `none`. — **Reversibility:**
  costly — every Phase 26 ledger row, Phase 27 measurement row and Phase 29 lookup row cites one
  word from each, so renaming a word re-opens every row that cites it.
- **The stored discharge tokens are `gate | review | none`.** `GUARDRAILS-v0.6` W22.1 and
  `REQUIREMENTS.md` TOOL-12 win over `v0.6.0-scoping-phases.md`'s long form (`gated`,
  `review-discharged`); the adjudication is already recorded in `v0.6.0-scoping-guardrails.md`
  ("This file wins on spelling (W22.1)") and `v0.6.0-scoping-verification.md` (the three-word
  mapping table). One mapping line in this phase's record and one comment line in
  `profile-discharge.ids`' header name the two dead spellings as non-tokens; no machine-read block
  spells the long form, and a row carrying `gated` is refused by name because the vocabulary is
  closed. The frozen scoping files are **not** edited (INDEX rule 4: archives and frozen oracles
  are append-only).
- Each vocabulary row carries its word **and its meaning**, `<word> <meaning>`, so the pin is data
  and not prose: applicability meanings are the *state* each word asserts, discharge meanings are
  what the word's pointer must resolve to. The denotation pin itself is a `VOCAB_PAIRS`-shaped list
  in the check script (the `tools/check/sources-ledger.cmake:1003` idiom, reused not copied): a word
  whose meaning is re-pointed at another word's meaning is refused **by word**
  (`profile-vocab-denotation: <word>`), a fourth word is refused by name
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

**The two kinds and the step dispatch**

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

**The discharge taxonomy (W22) and its three refusals**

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

**Q1's rule, the rights refusals and the blank**

- A cell whose evidence is absent reads `not-applicable: <reason>` with the reason drawn from the
  applicability vocabulary; a blank is `profile-dependents-empty-evidence: <row>/<column>`, never
  agreement. The kind prints the rows it **consulted** and compares that to the row count.
- W18.1's two rights refusals are committed in the kind **before** any ledger row exists:
  `profile-dependents-digest: <row>/<column>` (a 64-hex token in any cell except the frozen
  prediction's own `sha256` column) and `profile-dependents-owner-observable: <row>` (an
  observable naming a picture, frame, pixel, `.ppm`, `.wav`, `.vraw`, `.ivsn`, `.ivst` or a path
  outside the work tree). Both are exercised by committed stand-ins in Phase 25, so the refusal
  exists and can fail before the data it will guard arrives.

**F-12: a directory reader that stats before it opens (W21)**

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

**Counts, registry delta, cost and the frozen figures**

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

**Verification shape**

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

**Decided autonomously**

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

### Deferred Ideas (OUT OF SCOPE)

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
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| TOOL-12 | The gate can say *this rule does not apply in this tree's state, and here is why* and *this is what discharges this rule*, and it can no longer hang on a planted FIFO. Two closed three-word vocabularies committed with `denotation=3/3` word→meaning pins, plus `applicable-vocab=3 discharge-vocab=3` and `fifo-refused=1`. | §Standard Stack (the cmake/`records.cmake`/awk idioms), §Architecture Patterns (dispatch, stats-merge, denotation pin, count pin, stat-before-read), §Implementation Notes 25-01/25-02/25-03 (the exact files, tokens, stats, stand-ins and proving commands), §Validation Architecture (one row per acceptance criterion). |
</phase_requirements>

## Summary

Phase 25 gives the gate two closed three-word vocabularies (`generator-read`/`generator-unread`/
`core-read`; `gate`/`review`/`none`), each stored as `<word> <meaning>` rows with a `VOCAB_PAIRS`
denotation pin, a separate two-row count pin, and one printed `denotation=3/3`.
It adds two record kinds — `profile-dependents` (Q1: `not-applicable: <reason>`, blank-as-refusal,
consulted count, W18.1's two rights refusals) and `profile-discharge` (Q2/W22: three values, three
refusals, three worked conversions, a named pair of debt ledgers) — dispatched through the
**existing** `profile` step, so `steps=38` is unmoved.
It then makes `sources-ledger.cmake`'s `data/rights/` reader stat before it opens: one `file(SIZE)`
pass, one `sh -c 'test -f'` classification only when a zero-size entry exists, a named
`source-ledger-fifo-refused: <relpath>` line and a `fifo-refused=<n>` stat, with `rights-joined=9`
unmoved as the liveness limb.
No profile field, tag, value, digest, snapshot literal, golden or rule statement moves. Nothing is
minted (`claims=29 provisional=28` with its condition). A7 (the vocabulary commit) is an ancestor of
the first ledger row, and Phase 25 writes no ledger row.

**Primary recommendation:** build the vocabulary limb as a fourth `cmake -P` script
(`tools/check/profile-vocab.cmake`) that reuses `lib.cmake`'s `read_ids`/`gate_lines`/`gate_fail`/
`gate_stat`/`gate_finish` verbatim, invoked by `profile.sh` **before** any kind dispatch but with its
three stats **printed last** on the merged pass line; build the two kinds as `schema/<kind>.txt` +
`kinds/<kind>.cmake` on `records.cmake`, with every refusal in the hook (never the DSL); and fix F-12
by giving `ledger_json_field` the same `file(SIZE)`-before-`file(READ)` shape `read_record_file`
already has at `lib.cmake:126`, plus the `test -f` classification that `file(SIZE)` alone cannot
supply.

## Standard Stack

This phase installs nothing. Every mechanism is an existing in-tree idiom; the "stack" is the
checker toolchain already pinned by the project.

### Core

| Tool | Version | Purpose | Why this one |
|------|---------|---------|--------------|
| CMake script mode (`cmake -P`) | floor **3.25** (`records.cmake:11`, `lib.cmake:4`, `sources-ledger.cmake:88`); measured local **4.4.3** | every checker in `tools/check/` | `file(SIZE)`, `string(JSON)`, `execute_process`, global properties are all available at the floor; `if(IS_READABLE)` is 3.29+ and therefore **out** |
| POSIX `sh` (and `dash`) | the gate runs both, sequentially, `cmp`-identical | every `steps/*.sh` | the step scripts are POSIX-only by rule; the two shells must produce identical bytes |
| `awk` | system awk | count pins, derived sets, id extraction | `important-gates.sh:294-311` is the committed precedent for a count pin compared in awk |
| `records.cmake` + `schema/*.txt` | in-tree | both new kinds | the generic DSL already emits 18 tokens and `records=<n>`; only the hook is new |
| `lib.cmake` helpers | in-tree | `gate_fail`/`gate_stat`/`gate_incr`/`gate_count`/`gate_finish`/`gate_lines`/`gate_unprotect`/`json_type`/`read_ids`/`read_record_file`/`json_members` | one implementation, already used by 14 kinds and 5 scripts |
| `mkfifo` | `/usr/bin/mkfifo`, present | the F-12 stand-in | the only way to create the hazard; a FIFO cannot be committed (git stores no FIFOs), so it must be created at run time |

### Supporting

| Tool | Version | Purpose | When to use |
|------|---------|---------|-------------|
| `tools/check/run-controls.sh` | in-tree | the consolidated `profile` control | one `CHECK=profile` run dispatches all three kinds, so one overlay can doctor three files at once |
| `tools/check/pass-line.sh` | in-tree | pass-line-last rule | the merged line must be `profile.sh`'s last non-empty line |
| `tools/gate.sh` | in-tree | token extraction | `sed -n "s/^-- $name pass //p"` (`gate.sh:239`) is the only reader of the step's tokens |
| `c-faults.sh`'s `run_limited` watchdog | in-tree, `c-faults.sh:141` | bounding the FIFO selftest case | the only committed POSIX bound in the tree; `timeout(1)` is not in macOS base |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| a fourth `cmake -P` script for the vocabulary limb | an awk limb inside `profile.sh` | ~0.03 hosted cpu-s cheaper, but it re-implements `read_ids`/`gate_lines` in a second language — the milestone's own argument is "one spelling, one mechanism". Refused. |
| `sh -c 'test -f'` classification | `cmake -E sha256sum` to probe | **blocks** on a FIFO (measured) |
| `sh -c 'test -f'` classification | `if(IS_READABLE)` | cmake 3.29+, above the 3.25 floor, and **TRUE** for a FIFO — proves the wrong thing |
| `sh -c 'test -f'` classification | `file(SIZE)` alone | an empty **regular** file also stats `0`, so a size-only filter would skip it silently — blank reading as agreement |
| `timeout(1)` for the FIFO case | `c-faults.sh:141`'s `run_limited` | `timeout` is homebrew coreutils on macOS (measured `/opt/homebrew/bin/timeout`), not base; the local fast path must not depend on it |

**Installation:** none. `git diff --name-only <start>..HEAD -- data/profiles/` must stay empty (I12).

**Version verification:** no package is added; the CMake floor is asserted by the three
`cmake_minimum_required(VERSION 3.25)` lines already in the tree, and the local interpreter is
`cmake version 4.4.3` (measured this session). `mkfifo` is `/usr/bin/mkfifo` (measured).

## Package Legitimacy Audit

Not applicable — this phase installs no external package on any registry. The only external
programs used are `cmake`, `sh`, `dash`, `awk`, `sed`, `mkfifo` and `ps`, all already required by
`tools/gate.sh` or already used by 38 step scripts.

## Architecture Patterns

### System Architecture Diagram

```
                    ┌──────────────────────────────────────────────┐
 sh tools/gate.sh → │ steps/profile.sh   (preflight; steps=38)     │
                    └───────────────────┬──────────────────────────┘
                                        │
        ┌───────────────────────────────┼───────────────────────────────┐
        │ (1) FIRST, always             │ (2) kind dispatch             │ (3) merge + print
        ▼                               ▼                               ▼
 ┌────────────────────┐   ┌──────────────────────────────┐   ┌────────────────────────────┐
 │ profile-vocab.cmake│   │ records.cmake KIND=profile   │   │ ONE pass line, last line:  │
 │  reads             │   │   → schema/profile.txt       │   │ -- profile pass            │
 │  profile-applica-  │   │   → kinds/profile.cmake hook │   │   records= fields=         │
 │  bility.ids (3)    │   │   fields=155 unknown=48      │   │   unknown-fields=          │
 │  profile-discharge │   ├──────────────────────────────┤   │   <discharge stats>        │
 │  .ids (3)          │   │ KIND=profile-dependents      │   │   applicable-vocab=        │
 │  profile-vocab-    │   │   rows==0 → declared line    │   │   discharge-vocab=         │
 │  count.ids (2)     │   │   rows>0  → records.cmake    │   │   denotation=              │
 │  VOCAB_PAIRS list  │   │   → Q1 hook + W18.1 refusals │   └────────────────────────────┘
 │                    │   ├──────────────────────────────┤
 │ prints 3 stats,    │   │ KIND=profile-discharge       │        ▲ every stat must be
 │ never a pass line  │   │   → W22 hook + 3 refusals    │        │ non-empty or rc=1
 └────────────────────┘   └──────────────────────────────┘        │
        │                          │                               │
        └──── three stats ─────────┴──── sub-kind stats ────────────┘
              (printed LAST by profile.sh, regardless of run order)

                    ┌──────────────────────────────────────────────┐
 sh tools/gate.sh → │ steps/sources.sh                             │
                    └───────────────────┬──────────────────────────┘
                                        ▼
                     ┌─────────────────────────────────────────────┐
                     │ sources-ledger.cmake                        │
                     │  file(GLOB data/rights/*.json)   (:889)     │
                     │    ↓ file(SIZE) each            (stat only) │
                     │  zero-size? ──no──→ readable set            │
                     │    │yes                                     │
                     │    ▼ ONE `sh -c 'test -f'` process          │
                     │  regular? ──yes──→ readable set (empty file │
                     │    │no             still read; JSON parse   │
                     │    ▼               refuses it by name)      │
                     │  refused set → source-ledger-fifo-refused:  │
                     │                <relpath>  + fifo-refused=<n>│
                     │  forward limb (:859) and reverse limb (:891)│
                     │  BOTH consume this one classification       │
                     └─────────────────────────────────────────────┘
```

### Pattern 1: multi-kind dispatch merged onto one pass line

**What:** one step script loops over several kinds, prints each kind's own output with its own pass
line **filtered out**, captures the stats it needs, and prints exactly one merged pass line last.
**When to use:** whenever two or more `records.cmake` kinds belong to one step.
**Example** (`tools/check/steps/vocab.sh:8-17` — the committed precedent, verbatim shape):

```sh
for kind in tags evidence-tiers; do
  out=$(cmake -DROOT="$ROOT" -DKIND="$kind" -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
  printf '%s\n' "$out"
  n=$(printf '%s\n' "$out" | sed -n "s/^-- $kind pass records=\([0-9][0-9]*\).*/\1/p")
  [ -n "$n" ] || rc=1                       # ← the non-empty-stat guard, verbatim
  if [ "$kind" = tags ]; then tags=$n; else tiers=$n; fi
done
[ "$rc" -eq 0 ] || exit 1
printf -- '-- vocab pass tags=%s tiers=%s\n' "$tags" "$tiers"
```

Note `[ -n "$n" ] || rc=1` at `vocab.sh:12`: a renamed stat becomes a **failure**, not an empty
comparison. This is the guard CONTEXT requires and it already exists.

### Pattern 2: whole-stats-string merge

**What:** capture the inner pass line's entire stats suffix and splice it onto the outer line.
**When to use:** when the inner script prints several stats you do not want to re-list.
**Example** (`tools/check/steps/sources.sh:70-72`):

```sh
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- sources-ledger pass '
lstats=$(printf '%s\n' "$out" | sed -n 's/^-- sources-ledger pass //p')
```

Consequence the planner **must** know: `-- sources-ledger pass … fifo-refused=1` never appears in a
gate log. `sources.sh:71` filters it, and `sources.sh:877` prints it as part of
`-- sources pass … <lstats> … sources-selftest=ok/total`. The phase's exit line
`-- sources-ledger pass … fifo-refused=1` is the **direct-invocation** form and that is the command
the verify block must use (measured this session:
`cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake` →
`-- sources-ledger pass ledger-ids=9/9 … rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 …`, 0.062 s).

### Pattern 3: the denotation pin (`VOCAB_PAIRS`)

**What:** a `"<word>|<meaning>|..."` list in the script; a stored pair that is *legal* but not the
pair that word denotes is refused **by the word**, so a silent re-pointing is a finding.
**When to use:** exactly here — the two new vocabularies.
**Example** (`tools/check/sources-ledger.cmake:1003-1010`, and the refusal at `:1057-1066`):

```cmake
set(VOCAB_PAIRS
  "refused-tier|inadmissible-tier|"
  "not-held|unreachable|not-held"
  "read-decides|admissible|read-allowed-local-cache"
  ...)
# ...
if(want_pair STREQUAL "" OR NOT "${a}|${r}" STREQUAL "${want_pair}")
  gate_fail(source-ledger-vocab-denotation "${w}")
  continue()
endif()
```

The property that makes it falsifiable: membership in the vocabulary list cannot see a word
re-pointed at **another word's** legal pair — that was the F-05 exploit, and the pair list is what
closed it.

### Pattern 4: the count pin (`<token> <n>`)

**What:** a committed two-column file; the step compares its own printed count to the stored one and
refuses by token with both numbers printed.
**When to use:** every printed count that can move — here `applicable-vocab` and `discharge-vocab`.
**Example** (`tools/check/steps/important-gates.sh:303-310`):

```awk
if (!("gates" in want)) bad("important-gates-count-missing", "gates")
else if (want["gates"] != ngates) \
  bad("important-gates-count-stale", "gates (printed " ngates ", expected " want["gates"] ")")
```

The file `data/expected/important-gates-count.ids` carries `gates 162` / `lines 439` (measured
this session: recomputed from the registry as `lines=439 gates=162`).

### Pattern 5: stat before open

**What:** `file(SIZE)` first; only a non-zero size is opened.
**When to use:** every `file(READ)` of a path that is not a committed regular file.
**Example** (`tools/check/lib.cmake:119-135` — `read_record_file`, the shape to reuse):

```cmake
  file(SIZE "${f}" sz)
  if(sz EQUAL 0)
    gate_fail(${kind}-file-empty "${relpath}")
    return()
  endif()
  file(READ "${f}" doc)
```

`records.cmake`'s record read therefore already cannot hang on a FIFO: it stats, sees `0`, and
refuses `<kind>-file-empty`. The unbounded reader is `sources-ledger.cmake:758-773`
(`ledger_json_field`), which guards only with `if(EXISTS "${path}")` — and `if(EXISTS)` is **TRUE**
for a FIFO (measured).

### Pattern 6: in-step selftest with an inventory

**What:** a `selftest_case` function builds a here-doc tree per case, runs the real checker on it,
and asserts either "the constructed correct tree passes" (limb 1) or "this tree fails with exactly
this token" (limb 2). The case names come from a committed inventory so the two cannot disagree.
**When to use:** the F-12 stand-in.
**Example** (`tools/check/steps/sources.sh:142`, `:855-874`; the pass-branch shape at `:826-849`):

```sh
while IFS= read -r _case; do
  st_total=$((st_total + 1))
  if selftest_case "$_case"; then st_ok=$((st_ok + 1)); else rc=1; fi
done < "$tmp/selftest.names"
```

Important: `selftest_case` **requires a non-zero rc for every case not in its pass list**
(`sources.sh:841-847`, "the mutated tree still passed"). A case whose finding is a *passing* run
with a new stat must therefore be added to the pass-branch list (`sources.sh:784`,
`ledger-good|verdict-prints-rule-stat`) and assert its stat by grep — exactly the
`verdict-prints-rule-stat` precedent.

### Pattern 7: derived set compared both ways to a committed inventory

**What:** the accepted/must-be-covered set is *derived* from a record at run time and compared to a
committed inventory in both directions, so a hand-picked subset cannot pass.
**When to use:** `data/expected/discharge-rules.ids`.
**Example** (`tools/check/steps/important-gates.sh:209-224` derives the accepted set from the
`## Traceability` tables; `:296-300` refuses both directions per requirement).

### Anti-Patterns to Avoid

- **Hosting the vocabulary check in `hook_finish`.** `records.cmake:216-219` returns via
  `gate_finish` when the record file is absent or empty, so the hook never runs. Measured: an empty
  `data/profiles/intv-2609-ntsc-family-p1.json` prints `-- FAIL profile-file-empty: …` and exits 1
  **with no stats at all**.
- **A `math(EXPR)` comparison.** Measured: `math(EXPR r "3 < 4")` is a hard syntax error
  (`math cannot parse the expression: "3 < 4": syntax error`). Use `if(a LESS b)`.
- **A regex for `not-applicable: <reason>` in the DSL.** `match` proves a *format*, not a
  *non-blank reason*; the refusal belongs in the hook.
- **A bare `not-applicable`.** The tree already carries one at `tools/check/kinds/cp1610-row.cmake:47`
  (`^(not-applicable|unsupported|supported: .+)$`) for a *different* record. Copying that grammar
  ships exactly the blank-as-agreement defect W23 exists to prevent.
- **A recursive content read over a directory** (W21) and **`cmake -E sha256sum` as a probe**
  (blocks on a FIFO, measured).

## Implementation Notes

Every count below is recomputed at the plan's own start commit and printed with that sha (I4/I5/I10).
Measured at HEAD `7d7b8d35` this session: `gates=162 lines=439`, `steps=38`, `controls=418`
(419 directories minus `_good`), `fields=155`, `unknown-fields=48`, `rights-joined=9`,
`sources-selftests=55`, toy `_good` registry `gates=54 lines=58`, toy count files `10`, toy
registries `11`, toy requirement records `2`, `-- profile pass records=155 fields=155
unknown-fields=48` in **0.311 s** local.

---

### 25-01 — the two vocabularies, the two kinds, the two rights refusals (A7)

**Files added**

| Path | Shape | Note |
|------|-------|------|
| `data/expected/profile-applicability.ids` | 3 rows, `<word> <meaning>` + `#` header | W9 append-only; header names the state each word asserts |
| `data/expected/profile-discharge.ids` | 3 rows, `<word> <meaning>` + `#` header | header names `gated` and `review-discharged` as **non-tokens** (the mapping line CONTEXT requires) |
| `data/expected/profile-vocab-count.ids` | `applicable-vocab 3` / `discharge-vocab 3` | the `important-gates-count.ids` idiom |
| `data/expected/profile-dependents-open.ids` | `rows 0` / `until phase-26-freeze` | the declared opening state |
| `tools/check/profile-vocab.cmake` | new script, ~90 lines | the vocabulary limb; **not** under `steps/`, so `steps=38` unmoved |
| `tools/check/schema/profile-dependents.txt` | new schema | `file data/profile-dependents.json`, `array|members`, `idkey`, `inventory data/expected/profile-dependents.ids`, `hook profile-dependents` |
| `tools/check/schema/profile-discharge.txt` | new schema | `file data/discharge.json`, `array`, `idkey id`, `inventory data/expected/discharge-rules.ids`, `hook profile-discharge` |
| `tools/check/kinds/profile-dependents.cmake` | new hook | Q1 + W18.1's two refusals |
| `tools/check/kinds/profile-discharge.cmake` | new hook | W22's three refusals + the derived-set comparison |

**Files changed**

| Path | Change |
|------|--------|
| `tools/check/steps/profile.sh` | 7 lines → ~45 lines: run `profile-vocab.cmake` first, loop the three kinds (`vocab.sh` shape), print one merged line |
| `data/expected/important-gates.ids` | 7 rows under 4 new gate names (below), appended at the **end** |
| `data/expected/important-gates-count.ids` | `gates 162→166`, `lines 439→446` — **recomputed, never incremented** |
| `tools/check/controls/_good/tree/data/expected/important-gates.ids` + its count file | the toy `TOOL-12` line + recomputed toy count |
| the 10 overlay toy registries + their 9 count files | the toy `TOOL-12` line + recomputed counts |
| `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md` and `milestones/v0.1.0-REQUIREMENTS.md` | one `TOOL-12 … Complete` traceability row each |
| `.planning/REQUIREMENTS.md` | `TOOL-12` → `Complete` in **the same commit** |
| `tools/check/controls/_good/tree/data/expected/…` | every new `data/expected/*.ids` file, byte-identical |
| `data/expected/controls/profile-*.ids` | the two new control ids |

**Exact tokens (25-01)**

| Token | Fires when |
|-------|-----------|
| `profile-vocab-pair: <word>` | a vocabulary row's word is not in the script's pair list (a fourth word) |
| `profile-vocab-denotation: <word>` | a word's stored meaning is not the meaning that word denotes |
| `profile-vocab-missing: <word>` | a word the pair list holds is absent from the file |
| `profile-vocab-count-stale: <token> (printed <p>, expected <e>)` | the printed count ≠ the count pin |
| `profile-vocab-count-missing: <token>` | the count file names no such token |
| `profile-vocab-count-inventory-missing: <path>` | **recommended addition** — the count file is absent; without it an absent count file prints nothing (see Open Question 3) |
| `profile-dependents-digest: <row>/<column>` | a 64-hex token in any cell except the frozen prediction's `sha256` column |
| `profile-dependents-owner-observable: <row>` | an observable naming a picture/frame/pixel/`.ppm`/`.wav`/`.vraw`/`.ivsn`/`.ivst` or a path outside the work tree |
| `profile-dependents-open-stale: rows (printed <p>, expected <e>)` | the ledger's row count ≠ `profile-dependents-open.ids`, in either direction (absent file = 0 rows) |
| `profile-discharge-unregistered: <rule>/<pointer>` | a `gate` row whose pointer is not a `<gate> <kind> <id>` triple the registry holds |
| `profile-discharge-review-missing: <rule>/<path>` | a `review` row whose pointer resolves to no committed record with a dated line in the located section |
| `profile-discharge-none-unrecorded: <rule>` | a `none` row with no debt id in the named ledgers and no ≥3-word underscore-joined reversal |
| `discharge-rules-id-missing: <id>` / `discharge-rules-id-extra: <id>` | the derived rule set and the committed inventory disagree, either direction |

**Exact stats (25-01)**

`profile-vocab.cmake` prints **no pass line** (it is not a kind); it exposes three values that
`profile.sh` prints last:

```
applicable-vocab=3  discharge-vocab=3  denotation=3/3
```

Merged `profile` pass line, exact shape (the first three tokens are the frozen prefix):

```
-- profile pass records=155 fields=155 unknown-fields=48 <discharge stats> applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

The dispatch order is **vocab first** (so an absent/empty ledger cannot skip it) but the **print
order is the step's choice**: `profile.sh` accumulates all stats into variables and emits one
`printf`, so the three vocab tokens are last regardless of when they were computed. A planner that
prints the vocab script's output in place gets `denotation=` in the middle and breaks the frozen exit
string — call this out in the plan.

**Denotation arithmetic, exact** (no `math(EXPR)` comparisons anywhere):

```cmake
set(den_n ${napp})                 # numerator starts at the applicability count
if(ndis LESS den_n)
  set(den_n ${ndis})               # the weaker vocabulary
endif()
set(den_d ${pin_app})              # the denominator is the STORED pin, never list(LENGTH)
```

with `profile-vocab-count-stale` refusing each of `found_app != pin_app` and `found_dis != pin_dis`
independently, so a passing tree has `pin_app == pin_dis == 3` and the denominator is unambiguous.
Measured: `if(a LESS b)` works and `math(EXPR sum "2 + 3")` works, while `math(EXPR r "3 < 4")` is a
syntax error.

**The zero-row ledger dispatch rule (the subtlest point in 25-01).**
`records.cmake:269-270` refuses a zero-length collection with `<kind>-empty`, so a zero-row
`data/profile-dependents.json` **cannot** pass through the generic kind. The rule must be driven by
the **pin**, not by the file:

- pin says `rows 0` → do **not** dispatch the kind; print the declared line
  `-- profile-dependents open rows=0 until=phase-26-freeze`, and refuse
  `profile-dependents-open-stale` if the file exists with any row.
- pin says `rows N > 0` → dispatch the kind; a missing or empty file then fails on the kind's own
  `-file-missing`/`-file-empty`, which is the right name.

This makes both directions falsifiable with one comparison and keeps A7's "no ledger row in Phase
25" true while the *kind* is still exercised every gate run by the consolidated control.

**Registry rows (25-01) — 7 rows, 4 new gate names**

```
profile-vocab       mutant  profile-vocab-denotation          TOOL-12
profile-vocab       control profile-vocab-discharge           TOOL-12
profile-dependents  control profile-dependents-rights         TOOL-12
profile-dependents  mutant  profile-dependents-consulted      TOOL-12
profile-discharge   control profile-discharge-unregistered    TOOL-12
profile-discharge   control profile-discharge-review-missing  TOOL-12
profile-discharge   control profile-discharge-none-unrecorded TOOL-12
```

`mutant` ids must already exist in `data/expected/sources-selftests.ids`,
`runner-selftest.ids`, `pkg-selftests.ids`, `ci-summary-selftests.ids`,
`discrepancies-selftests.ids` or `hygiene-selftests.ids` (`important-gates.sh:246-251`), or be a
`<suite>.judge.<slug>`/`<suite>.mutant.<slug>` test id. `control` ids must be the first column of
`data/expected/controls/*.ids`. Declared delta: **4 names / 7 rows** against I13's end state of
`+5 names / +10 rows` — inside it, and CONTEXT explicitly permits fewer names and more rows.

**Stand-ins and liveness guards (25-01)**

| Mechanism | Liveness guard | Stand-in |
|-----------|----------------|----------|
| `denotation=3/3` | the numerator is the min of two counts and the denominator is a stored pin, so `3/3` can only print when both vocabularies are full; `applicable-vocab=`/`discharge-vocab=` print beside it and say which is short | `profile-vocab-denotation` case: re-point `core-read`'s meaning at `generator-read`'s (both words stay legal, so only the denotation can fire) |
| vocabulary count pin | `applicable-vocab` and `discharge-vocab` are printed from the files and compared to a stored pin, never to `list(LENGTH)` | the consolidated control drops one word → `applicable-vocab=2` + `-count-stale` |
| vocabulary limb runs on an absent ledger | the limb is invoked **before** any kind dispatch | consolidated control #2: overlay empties `data/profile-dependents.json` **and** adds a fourth applicability word → EXPECT both `profile-dependents-*` and `profile-vocab-pair:` on the same run |
| `profile-dependents-digest` | a committed case with a clean row beside it (the clean row must not fire) | overlay writes `"a1b2…64hex"` in the `evidence` cell |
| `profile-dependents-owner-observable` | same, one clean observable in the same row | overlay writes `frame 42` in an observable cell |
| `profile-dependents-open-stale` | both directions: pin `0` with 1 row, and pin `1` with 0 rows | two overlay states, or one overlay plus the pin |

**The two controls (cap = 2)**

1. `profile-vocab-discharge` — `CHECK=profile`. Overlay doctors: `profile-applicability.ids`
   (fourth word), `profile-discharge.ids` (a `gated` row), `data/discharge.json` (one row per
   refusal), `profile-vocab-count.ids` (a stale count), and `profile-dependents-open.ids`. EXPECT up
   to 8 tokens (precedent: 8 in `claims-handoff-artifact`).
2. `profile-dependents-rights` — `CHECK=profile`. Overlay writes 2 ledger rows into
   `data/profile-dependents.json`, flips the open pin to `rows 2`, writes the matching inventory,
   and plants a 64-hex digest in one cell and `frame 42` in another. EXPECT
   `profile-dependents-digest:` and `profile-dependents-owner-observable:`.

Both must satisfy `ctl_one`'s rule that the step exits **non-zero** (`run-controls.sh:236`); a
control can never assert the pass line. If a control's overlay also trips a token it did not intend
(e.g. the open pin disagrees with the row count), the case is no longer "refused for its own
reason" — write the pin and the inventory to match the overlay.

**Exact commands that prove each 25-01 predicate before the plan commits it** (lesson 34: accept
case **and** near-miss)

```sh
# (a) the vocabulary limb on the real tree — ACCEPT: three stats, both counts at their pins
cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake
#     expect: applicable-vocab=3 discharge-vocab=3 denotation=3/3   (and no pass line)

# (b) NEAR-MISS 1, a fourth word (must be refused by NAME, not counted):
T=/tmp/ivs-25-nm1; rm -rf $T; mkdir -p $T/data/expected
cp data/expected/profile-applicability.ids data/expected/profile-discharge.ids \
   data/expected/profile-vocab-count.ids $T/data/expected/
printf 'core-writes the-core-writes-the-field\n' >> $T/data/expected/profile-applicability.ids
cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake
#     expect: -- FAIL profile-vocab-pair: core-writes   (rc 1)
rm -rf $T

# (c) NEAR-MISS 2, a re-pointed meaning (both words legal; ONLY the denotation may fire):
T=/tmp/ivs-25-nm2; rm -rf $T; mkdir -p $T/data/expected
cp data/expected/profile-applicability.ids data/expected/profile-discharge.ids \
   data/expected/profile-vocab-count.ids $T/data/expected/
awk '$1=="core-read" { print "core-read the-generator-read-it"; next } { print }' \
  $T/data/expected/profile-applicability.ids > $T/x && mv $T/x $T/data/expected/profile-applicability.ids
cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake
#     expect: -- FAIL profile-vocab-denotation: core-read   AND NOT -pair and NOT -missing
rm -rf $T

# (d) NEAR-MISS 3, a lost word (the denominator must stay 3, so 2/3 and not 2/2):
T=/tmp/ivs-25-nm3; rm -rf $T; mkdir -p $T/data/expected
cp data/expected/profile-applicability.ids data/expected/profile-discharge.ids \
   data/expected/profile-vocab-count.ids $T/data/expected/
grep -v '^core-read ' $T/data/expected/profile-applicability.ids > $T/x && mv $T/x $T/data/expected/profile-applicability.ids
cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake
#     expect: applicable-vocab=2  denotation=2/3  + profile-vocab-missing: core-read + -count-stale
rm -rf $T

# (e) the merged line keeps its frozen prefix and gains exactly three tokens:
ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/dev/null sh tools/check/steps/profile.sh | tail -1
#     expect: -- profile pass records=155 fields=155 unknown-fields=48 … applicable-vocab=3 discharge-vocab=3 denotation=3/3

# (f) the registry delta, recomputed from the file (never incremented):
awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
     END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
#     measured today: gates=162 lines=439
```

---

### 25-02 — the Q1/Q2 mechanisms, their stand-ins and their liveness guards

**Files changed**

| Path | Change |
|------|--------|
| `tools/check/kinds/profile-dependents.cmake` | Q1: `not-applicable: <reason>`, `profile-dependents-empty-evidence`, the consulted count |
| `tools/check/kinds/profile-discharge.cmake` | Q2: the three refusals, the derived rule set, the debt pair, the review resolver |
| `data/discharge.json` | the real rows (derived set, see Open Question 1) |
| `data/expected/discharge-rules.ids` | the committed inventory |
| `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` | byte-identical copy, **if** the derivation reads prose (Open Question 2) |
| the consolidated controls' overlays | the Q1/Q2 stand-in states |

**Q1 — the exact rule (hook, not DSL)**

```
for each row, for each evidence column:
  value is blank/NULL/empty-array        → profile-dependents-empty-evidence: <row>/<column>
  value is "not-applicable: <reason>"    → <reason> must be a word of profile-applicability.ids
                                           (else profile-dependents-not-applicable: <row>/<column>)
  value is the BARE word "not-applicable"→ profile-dependents-empty-evidence: <row>/<column>
                                           (a bare token is a blank with decoration)
  consulted  += 1 per row whose evidence columns were examined
hook_finish: gate_stat(consulted "<n>/<rows>") and refuse consulted != rows
```

The DSL cannot express this: `match` proves a format, not a non-blank reason, and the DSL has no
negation (CONTEXT). The bare-token branch is the one that matters — `cp1610-row.cmake:47` proves a
bare `not-applicable` already exists in this tree and is therefore the natural copy to make.

**Q2 — the exact rule (hook)**

| Value | Pointer grammar | Refusal |
|-------|-----------------|----------|
| `gate` | `<gate> <kind> <id>`, the triple must be the first three fields of a line of `data/expected/important-gates.ids` | `profile-discharge-unregistered: <rule>/<pointer>` |
| `review` | `<path>#<section-heading>`; the path must exist, the heading must be located, and the located section must contain a `YYYY-MM-DD` line | `profile-discharge-review-missing: <rule>/<path>` |
| `none` | a debt id present in **either** named ledger, **plus** a reversal of ≥3 underscore-joined words | `profile-discharge-none-unrecorded: <rule>` |

Stats: `discharge-rows=<n> discharge-resolved=<r>/<g> debt-sources=2 debt-rows=<n>`.

`debt-sources=2` is not decoration: measured this session, **neither `M-09` nor `R-04` appears in
`.planning/STATE.md`** (`grep -n 'M-09' .planning/STATE.md` → no match; `grep -n 'R-04'` → no
match), while both are in `.planning/milestones/v0.5.0-MILESTONE-AUDIT.md` (`:160`, `:781`, `:848`
for M-09; `:356`, `:843` for R-04). A resolver reading only `STATE.md` would refuse the very two
rows it exists to bless. The named pair is
`.planning/STATE.md` + `.planning/milestones/v0.5.0-MILESTONE-AUDIT.md`.

The `review` resolver's dated-section rule is load-bearing and measured: in
`.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`, **§8 (`## 8. Debt carried out of the milestone`,
line 334) contains zero `2026-` lines and §5 (`## 5. Stale-text sweep`, line 209) contains one**
(the roadmap reconciliation line). So `I9 → review` must point at a dated section, and a pointer at
§8 must be refused. Relaxing to "the file contains any date" makes the limb unfalsifiable (CONTEXT).

**Exact tokens (25-02)**

```
profile-dependents-empty-evidence: <row>/<column>
profile-dependents-not-applicable: <row>/<column>
profile-dependents-consulted: <consulted> (rows <rows>)        ← or refuse at zero only
profile-discharge-unregistered: <rule>/<pointer>
profile-discharge-review-missing: <rule>/<path>
profile-discharge-none-unrecorded: <rule>
discharge-rules-id-missing: <id>
discharge-rules-id-extra: <id>
discharge-rules-derivation-missing: <path>                     ← if the prose source is absent
```

**Stand-ins and liveness guards (25-02)**

| Mechanism | Liveness guard | Stand-in |
|-----------|----------------|----------|
| consulted count | `consulted=<n>/<rows>` printed and compared to the row count; a control with 2 rows must print `2/2`, not `0/0` | overlay empties one evidence cell → `-empty-evidence` **and** `consulted=2/2` still printed |
| `not-applicable: <reason>` | the reason must be a *word of the vocabulary*, so the vocabulary limb and this limb share one list | overlay writes `not-applicable: oops` (unknown reason) and, separately, `not-applicable` bare |
| `gate` resolver | `discharge-resolved=<r>/<g>` with `r == g` and `g > 0` | overlay writes a prose pointer in a `gate` row; a second case writes a real triple and must pass |
| `review` resolver | the located section must contain a date; the file alone is not enough | overlay points `I9` at `v0.5.0-MILESTONE-CLOSE.md#8` (dated-file, undated-section) → must be refused |
| `none` resolver | `debt-sources=2` printed, `debt-rows=<n>` > 0 | overlay writes `none -` (no debt id, no reversal) |
| derived rule set | compared **both ways** to the inventory | an in-step selftest case, or a control that deletes one inventory line → `-id-missing` |

**Exact commands that prove each 25-02 predicate before the plan commits it**

```sh
# (a) ACCEPT: the discharge kind passes on the real tree with r == g and g > 0
cmake -DROOT=$PWD -DKIND=profile-discharge -P $PWD/tools/check/records.cmake
#     expect: -- profile-discharge pass records=<n> discharge-rows=<n> discharge-resolved=<n>/<n> debt-sources=2 debt-rows=<n>

# (b) NEAR-MISS: the review pointer at an UNDATED section of a DATED file (the measured trap)
T=/tmp/ivs-25-rev; rm -rf $T; mkdir -p $T
cp -R data/expected $T/ ; cp data/discharge.json $T/
#     rewrite I9's pointer to the close record's §8
sed 's|v0\.5\.0-MILESTONE-CLOSE\.md#[^"]*|v0.5.0-MILESTONE-CLOSE.md#8|' $T/data/discharge.json > $T/x && mv $T/x $T/data/discharge.json
cmake -DROOT=$T -DKIND=profile-discharge -P $PWD/tools/check/records.cmake
#     expect: -- FAIL profile-discharge-review-missing: I9/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
rm -rf $T

# (c) the two debt ledgers really are a pair (the measurement behind debt-sources=2)
grep -c 'M-09\|R-04' .planning/STATE.md                                  # measured: 0 lines
grep -n  'M-09' .planning/milestones/v0.5.0-MILESTONE-AUDIT.md | head -3  # measured: :160 :781 :848

# (d) the dated-section measurement itself (re-run it, do not quote it)
for n in 5 8; do
  a=$(grep -n "^## $n\." .planning/milestones/v0.5.0-MILESTONE-CLOSE.md | cut -d: -f1)
  b=$(awk -v s="$a" 'NR>s && /^## /{print NR; exit}' .planning/milestones/v0.5.0-MILESTONE-CLOSE.md)
  printf 'section %s lines %s-%s dates=%s\n' "$n" "$a" "$b" \
    "$(sed -n "${a},${b}p" .planning/milestones/v0.5.0-MILESTONE-CLOSE.md | grep -c '2026-')"
done
#     measured this session: section 5 dates=1, section 8 dates=0

# (e) the derived discharge set, both ways, with the count of each candidate rule
awk '/^### 1\.3/{f=1;next} /^### 1\.4/{f=0} f' .planning/ops/GUARDRAILS-v0.6.md \
  | grep -o '^\*\*W[0-9]*[′]*\([.][0-9]\)\?' | tr -d '*' | sort -u | wc -l     # measured: 7
awk '/^### 1\.3/{f=1;next} /^### 1\.4/{f=0} f' .planning/ops/GUARDRAILS-v0.6.md \
  | grep -o '^\*W[0-9]*[′]*[.][0-9]:\*' | tr -d '*:' | sort -u | wc -l           # measured: 11
#     → see Open Question 1 before choosing the derivation rule

# (f) the zero-row ledger dispatch rule, both directions
T=/tmp/ivs-25-open; rm -rf $T; cp -R . $T 2>/dev/null || true
printf 'rows 1\nuntil phase-26-freeze\n' > $T/data/expected/profile-dependents-open.ids
ROOT=$T CHECK_DIR=$PWD/tools/check FILELIST=/dev/null sh tools/check/steps/profile.sh | tail -3
#     expect: a profile-dependents-file-missing refusal, NOT a silent "open rows=0"
rm -rf $T
```

---

### 25-03 — F-12's bounded reader

**File changed:** `tools/check/sources-ledger.cmake` only (plus the selftest case and its inventory
line).

**Exact change**

1. Build **one** classification before the forward limb, right after
   `ledger_first_fields(rights_ids "data/expected/rights.ids")` (currently `:846`):

```cmake
# W21/F-12: a directory reader stats before it opens. file(SIZE) is a bare stat on every file type
# (measured: 0 on a FIFO, no block); only a ZERO-size entry can be a FIFO or an empty regular file,
# and only that set is classified, by ONE sh process. A clean tree spawns no process.
set(right_readable "")
set(right_refused "")
file(GLOB right_entries "${ROOT}/data/rights/*.json")
list(SORT right_entries)
set(right_zero "")
foreach(p IN LISTS right_entries)
  file(SIZE "${p}" _sz)
  if(_sz EQUAL 0)
    list(APPEND right_zero "${p}")
  else()
    list(APPEND right_readable "${p}")
  endif()
endforeach()
if(right_zero)
  execute_process(
    COMMAND sh -c 'for f; do if test -f "$f"; then printf "r %s\n" "$f"; else printf "n %s\n" "$f"; fi; done' sh ${right_zero}
    OUTPUT_VARIABLE _cls RESULT_VARIABLE _rc ERROR_QUIET)
  if(NOT _rc EQUAL 0)
    gate_fail(source-ledger-fifo-unclassified "data/rights (sh rc ${_rc})")
  endif()
  string(REPLACE "\n" ";" _lines "${_cls}")
  foreach(_l IN LISTS _lines)
    if(_l STREQUAL "")
      continue()
    endif()
    string(SUBSTRING "${_l}" 0 1 _k)
    string(SUBSTRING "${_l}" 2 -1 _p)
    if(_k STREQUAL "r")
      list(APPEND right_readable "${_p}")
    else()
      file(RELATIVE_PATH _rel "${ROOT}" "${_p}")
      message(STATUS "source-ledger-fifo-refused: ${_rel}")
      list(APPEND right_refused "${_p}")
    endif()
  endforeach()
endif()
list(LENGTH right_refused _nref)
gate_stat(fifo-refused "${_nref}")
```

2. The **forward** limb (`:854-859`) consults the same classification instead of `EXISTS`:

```cmake
    set(rowp "data/rights/${slug}.json")
    if(NOT EXISTS "${ROOT}/${rowp}" OR NOT "${ROOT}/${rowp}" IN_LIST right_readable)
      gate_fail(source-ledger-rights-not-clearable "${slug}")
      set(ok FALSE)
    else()
      ledger_json_field(disp "${ROOT}/${rowp}" disposition)
      ...
```

A FIFO shadowing a frozen slug therefore lands on the **existing**
`source-ledger-rights-not-clearable` token (CONTEXT's requirement), never on a silent skip.

3. The **reverse** limb (`:889-904`) iterates `right_readable` instead of re-globbing:

```cmake
foreach(rp IN LISTS right_readable)
```

That is one classification consumed by both limbs, one glob, and no second stat pass.

4. Optionally give `ledger_json_field` (`:758-773`) the `file(SIZE)` guard as defence in depth —
`read_record_file` (`lib.cmake:126`) already has it, and the shape is the same two lines. It is not
required once (1)–(3) hold, and adding it means a second stat per row; prefer the classification and
leave `ledger_json_field` alone (one mechanism, one name).

**Exact tokens and stats (25-03)**

| Token / stat | Meaning |
|--------------|---------|
| `source-ledger-fifo-refused: <relpath>` | a named **informational** line (STATUS, no `FAIL` prefix) for each non-regular entry, printed before `gate_finish` so the pass line stays last |
| `fifo-refused=<n>` | a stat on `-- sources-ledger pass …`; rides `sources.sh:72`'s `lstats` onto `-- sources pass …` |
| `source-ledger-fifo-unclassified: <path> (sh rc <n>)` | the classifier process itself failed — without this, a broken `sh` would read as "nothing refused" |
| `source-ledger-rights-not-clearable: <slug>` | unchanged; now also the fate of a row shadowed by a FIFO |
| `rights-joined=<n>` | unchanged, and the liveness limb |

**The two selftest cases** (`tools/check/steps/sources.sh`, appended to
`data/expected/sources-selftests.ids`; 55 → 57)

| Case | Tree | Must show |
|------|------|-----------|
| `sources-ledger-fifo-refused` | `mkfifo "$_t/data/rights/planted.json"` before the ledger run | ledger **passes**; `source-ledger-fifo-refused: data/rights/planted.json`; `fifo-refused=1`; `rights-joined=2` unmoved |
| `sources-ledger-fifo-regular-not-refused` | a **regular** file `planted.json` containing `{}` | ledger passes; **no** `fifo-refused` line for it; `fifo-refused=0` |

Both are **pass-branch** cases: `selftest_case` refuses a case whose run exits 0 unless the case is
in the pass list (`sources.sh:784`). Add them to that list and assert the stat by grep — the
`verdict-prints-rule-stat` precedent (`sources.sh:826-838`).

`_want`-style token assertion is not available for a passing case, so the assertion goes in the
pass branch:

```sh
    sources-ledger-fifo-refused|sources-ledger-fifo-regular-not-refused)
      if ! grep -q -F -e 'source-ledger-fifo-refused: data/rights/planted.json' "$_d/out" \
         && [ "$_c" = sources-ledger-fifo-refused ]; then
        printf -- '-- FAIL sources-selftest-%s: the named refusal did not appear\n' "$_c"; return 1
      fi
      # the stat, and the liveness limb beside it
      grep -q -E '^-- sources-ledger pass .*rights-joined=2 .*fifo-refused=1' "$_d/out" \
        || grep -q -E '^-- sources-ledger pass .*fifo-refused=1 .*rights-joined=2' "$_d/out" \
        || { printf -- '-- FAIL sources-selftest-%s: fifo-refused=1 not beside rights-joined=2\n' "$_c"; return 1; }
      ;;
```

(the exact stat order on the line is whatever `gate_stat` call order produces; assert with two
independent greps rather than one order-dependent regex, or pin the order in the plan.)

**The bound (the one hazard the harness cannot absorb).** `sources.sh` has **no timeout anywhere**
(measured: `grep -rn timeout tools/check/steps/*.sh` finds only `c-faults.sh`'s own watchdog and
`ci-parity.sh`'s reading of `timeout-minutes`). If the bounded read regresses, the FIFO case hangs
and the gate never returns — the only backstop is the CI job's `timeout-minutes: 5`
(`ci-parity.sh` asserts it). So the FIFO case must run under a bound. Use `c-faults.sh:141`'s
`run_limited` **shape** (a background `sleep` + `kill -TERM`, with an `.armed` marker so the stop
cannot be dropped by `dash`), applied only to the two FIFO cases:

```sh
# in sources.sh, above selftest_case
run_bounded() {   # run_bounded <seconds> <marker> <log> <command...>
  _lim=$1; _mark=$2; _log=$3; shift 3
  rm -f "$_mark" "$_mark.armed" "$_mark.unarmed"
  "$@" > "$_log" 2>&1 < /dev/null &
  _pid=$!
  ( trap 'kill $_s 2>/dev/null; exit 0' TERM; sleep "$_lim" & _s=$!; : > "$_mark.armed"; wait "$_s"; : > "$_mark"; kill -TERM "$_pid" 2>/dev/null ) > /dev/null 2>&1 &
  _wd=$!
  _n=0
  while [ ! -e "$_mark.armed" ]; do
    if [ "$_n" -ge 500 ] || ! kill -0 "$_wd" 2>/dev/null; then
      [ -e "$_mark.armed" ] || { : > "$_mark.unarmed"; kill -TERM "$_pid" 2>/dev/null; }
      break
    fi
    _n=$((_n + 1)); sleep 0.01
  done
  wait "$_pid" || :; kill -TERM "$_wd" 2>/dev/null; wait "$_wd" 2>/dev/null || :; rm -f "$_mark.armed"
}
```

and refuse by name when it fires: `sources-selftest-<case>: the bounded read did not return in <n> s`.
`timeout(1)` is **refused** as the bound: it exists at `/opt/homebrew/bin/timeout` on this host but
is not macOS base, so the local fast path would depend on homebrew coreutils.

**Exact commands that prove each 25-03 predicate before the plan commits it**

```sh
# (a) ACCEPT, clean tree: the exit line's clean form, no process spawned, rights-joined unmoved
time cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake | tail -1
#     measured today: -- sources-ledger pass … rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 …  (0.062 s)
#     after the change expect: … fifo-refused=0 beside rights-joined=9

# (b) NEAR-MISS, a planted FIFO that shadows nothing (named + counted, ledger still passes)
T=/tmp/ivs-25-fifo; rm -rf $T; mkdir -p $T/data
cp -R data/rights $T/data/rights
mkfifo $T/data/rights/planted.json
timeout 15 cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake 2>&1 | tail -3
#     expect rc 0: source-ledger-fifo-refused: data/rights/planted.json
#                  -- sources-ledger pass … rights-joined=9 fifo-refused=1
rm -rf $T

# (c) NEAR-MISS, a FIFO shadowing a frozen slug: BOTH the named refusal and the existing token
T=/tmp/ivs-25-fifo2; rm -rf $T; mkdir -p $T/data
cp -R data/rights $T/data/rights; cp -R data/expected data/sources $T/data/
rm -f $T/data/rights/exec-image.json && mkfifo $T/data/rights/exec-image.json
timeout 15 cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake 2>&1 | grep -E 'fifo-refused|not-clearable'
#     expect BOTH: source-ledger-fifo-refused: data/rights/exec-image.json
#                  -- FAIL source-ledger-rights-not-clearable: exec-image
rm -rf $T

# (d) SPECIFICITY, a regular file with the planted name must NOT fire
T=/tmp/ivs-25-reg; rm -rf $T; mkdir -p $T/data
cp -R data/rights $T/data/rights
printf '{}\n' > $T/data/rights/planted.json
timeout 15 cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake 2>&1 | grep -c 'fifo-refused:'
#     expect 0
rm -rf $T

# (e) the pre-fix reproduction, recorded once and thrown away (CONTEXT's throwaway limb)
T=/tmp/ivs-25-hang; rm -rf $T; mkdir -p $T/data; cp -R data/rights $T/data/rights
mkfifo $T/data/rights/planted.json
timeout 15 cmake -DROOT=$T -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake; echo "rc=$?"
#     pre-fix expect: rc=124, no output.  Post-fix expect: rc=0 with the named line.
rm -rf $T

# (f) the primitives themselves (re-measured this session; do not quote, re-run)
cmake --version | head -1                    # 4.4.3 here; floor is 3.25
#   file(SIZE) on a FIFO → 0 without blocking; file(GLOB) lists a FIFO; if(EXISTS) is TRUE for a FIFO;
#   file(READ) on a FIFO → blocks (timeout 15 → rc 124); test -f false for a FIFO and true for a
#   regular file, identical under sh and dash; math(EXPR "3 < 4") → syntax error.
```

**Cost:** `sources-ledger.cmake` measured **0.062 s** local today; the classification adds one
`sh -c` only when a zero-size entry exists, so a clean tree pays nothing and a planted tree pays one
process. The two selftest cases add 0.05 hosted each per CONTEXT's measured in-step unit — the
priced line already carries one in-step unit; two cases are 0.10, so the plan must price **two**
(and if the line overruns, the lever is the pre-committed order, never a check).

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---------|-------------|-------------|-----|
| reading a one-word-per-line ids file | a new parser | `read_ids` (`lib.cmake:75-117`) | it already handles `#`, blanks, `#allow-empty: <reason>`, sort, dedupe and three refusal tokens |
| splitting file text into lines safely | `string(REPLACE "\n" ";")` inline | `gate_lines` / `gate_unprotect` (`lib.cmake:56-66`) | `;`, `[`, `]` in file text break naive splitting |
| stat-before-read | a new guard | `read_record_file`'s shape (`lib.cmake:126-129`) | already the project's answer; a FIFO yields `<kind>-file-empty` instead of a hang |
| a word→meaning pin | a new table format | `VOCAB_PAIRS` (`sources-ledger.cmake:1003`) | proven against the F-05 exploit; the *shape* is what is reused, not the file |
| a printed-count pin | a new expectation format | `important-gates-count.ids` + the awk at `important-gates.sh:303-310` | `<token> <n>`, `-count-missing`, `-count-stale (printed p, expected e)` |
| several kinds on one step | a new runner | the `vocab.sh:8-17` loop | committed precedent, includes the non-empty-stat guard |
| an inner line's stats on the outer line | a hand-copied token list | `sources.sh:72`'s `lstats` splice | one value per count; a copied list rots (STATE.md:906 records exactly that defect) |
| a constructed-tree selftest | a new harness | `sources.sh:142` `selftest_case` + `data/expected/sources-selftests.ids` | already carries `data/rights/`, two limbs, and a pass branch for correct-but-new-stat cases |
| bounding a child process | `timeout(1)` | `c-faults.sh:141` `run_limited` | POSIX-only, `.armed`-marker race handled, already shipped |
| a must-fail registry entry | a new mechanism kind | `mutant` rows resolved through the six selftest inventories, `control` rows through `data/expected/controls/*.ids` | `important-gates.sh:246-251` |
| an empty-but-legal inventory | a special-case branch | `#allow-empty: <reason>` (`lib.cmake:88`) | already the escape hatch; a reason is mandatory |
| a JSON fixture written by hand per case | a here-doc per case | the `_verdict_write` writer idiom (`sources.sh:127-140`) | one envelope, one owner; a case cannot accidentally move the top level |
| deriving an accepted set | a hand-written list | the `important-gates.sh:209-224` derivation + both-way comparison | "a hand-picked subset cannot pass" is the property |

**Key insight:** every mechanism this phase needs already exists at least once in
`tools/check/`. The phase's job is to *point* the existing idioms at two new data files and one
unbounded read — inventing a third spelling of any of them is the defect class this milestone is
about.

## Common Pitfalls

### Pitfall 1: an empty or absent record file returns early and never runs a `hook_finish`
**What goes wrong:** the vocabulary limb hosted in `hook_finish` silently does not run.
**Measured this session:** with an empty `data/profiles/intv-2609-ntsc-family-p1.json`,
`cmake -DROOT=$T -DKIND=profile -P tools/check/records.cmake` prints
`-- FAIL profile-file-empty: data/profiles/intv-2609-ntsc-family-p1.json`, then
`CMake Error … profile: 1 failure(s)`, rc 1, **and no stats at all**. The early return is
`records.cmake:216-219` (a missing file behaves the same at `:214`).
**How to avoid:** the vocabulary limb is a separate script invoked by `profile.sh` before any kind
dispatch; the empty-ledger control case proves it runs.
**Warning sign:** a control that empties the ledger produces only the `-file-empty` token.

### Pitfall 2: `math(EXPR)` has no comparison operator
**Measured this session:** `math(EXPR r "3 < 4")` → `math cannot parse the expression: "3 < 4":
syntax error, unexpected exp_NUMBER, expecting end of file`. `math(EXPR sum "2 + 3")` → `5`.
**How to avoid:** `if(a LESS b)` / `if(a EQUAL b)`; use `math(EXPR)` only for `+`/`-`.

### Pitfall 3: a renamed stat yields `token=` and the step still exits 0
**What goes wrong:** `applicable-vocab= discharge-vocab=` reads as agreement; an empty comparison
is indistinguishable from a passing one.
**How to avoid:** the `[ -n "$n" ] || rc=1` guard (`vocab.sh:12`) on **every** parsed stat, plus the
stat printed from a file and compared to a pin.
**Warning sign:** a pass line with `token=` and nothing after `=`.

### Pitfall 4: `records.cmake:269` refuses a zero-row collection
**What goes wrong:** a Phase-25 ledger file with `"dependents": []` fails `profile-dependents-empty`
even though zero rows is the declared opening state.
**How to avoid:** drive the dispatch from `profile-dependents-open.ids`, not from the file's
existence (see 25-01's dispatch rule); keep the file absent in Phase 25 and let the pin declare it.

### Pitfall 5: `_good/tree` must gain every new data file
**What goes wrong:** `run-controls.sh:175-196` runs the whole step on a pristine copy of
`_good/tree` for every distinct `CHECK`. A missing `data/expected/profile-applicability.ids` there
makes `_good/profile` fail, which is `control-good-failed profile` and turns the gate red on a
correct tree.
**How to avoid:** every new `data/` and `data/expected/` file lands in `_good/tree` byte-identical,
in the same commit. If the derivation reads `.planning/ops/GUARDRAILS-v0.6.md`, that copy too.

### Pitfall 6: absolute line numbers in control EXPECTs
**Measured:** `tools/check/controls/important-gates-bad-req-phase5/EXPECT` contains exactly
`FAIL important-gates-unknown-id: line 19`; `…-phase6` contains `line 24`; the toy registry's own
header says "Appended at the END of every registry so the two controls whose EXPECT names a line
number keep their line numbers".
**How to avoid:** append new toy registry rows at the **end**; never insert or reorder.

### Pitfall 7: toy registry drift is checked in both directions
**What goes wrong:** an overlay that replaces a whole-file toy registry must declare every
difference in its `DEVIATION` file, and a declaration that matches no difference is
`control-deviation-unused` (`run-controls.sh:318-325`). Only the *deleted-row* direction has a
committed stand-in today; the added-row direction is checked but has no case.
**How to avoid:** when the toy `TOOL-12` line is appended to a registry that an overlay replaces,
append it to the overlay **and** recompute that overlay's count file — and add no DEVIATION line,
because the `_good` copy gains the same line.

### Pitfall 8: the pass line must be the last non-empty line
**Measured:** `pass-line.sh:19-25` returns 2 when anything follows the verdict, and `gate.sh:239`
extracts tokens **only** from `^-- <step> pass `. So a sub-kind line such as
`-- profile-dependents pass …` contributes **no** token, and any informational line printed after
the merged verdict is `gate-step-no-pass-line`.
**How to avoid:** every `message(STATUS …)`/`printf` (including `source-ledger-fifo-refused:`) is
emitted **before** `gate_finish`; `profile.sh` prints the merged line last.

### Pitfall 9: no timeout anywhere in the harness
**Measured:** `grep -rn timeout tools/check/steps/*.sh` finds only `c-faults.sh`'s own watchdog and
`ci-parity.sh`'s reading of `timeout-minutes`; `sources.sh`'s ledger invocation (`:769`) is
unbounded. A regression in the bounded read hangs the whole gate; the only backstop is the CI job's
`timeout-minutes: 5`.
**How to avoid:** bound the two FIFO cases with `run_limited`'s shape and refuse by name when it
fires.

### Pitfall 10: `if(EXISTS)` is TRUE for a FIFO, and `file(SIZE)` alone is not enough
**Measured this session:** on a planted FIFO, `if(EXISTS …)` → TRUE, `file(SIZE …)` → `0`,
`file(READ …)` → blocks (`timeout 15` → rc 124). An **empty regular file** also stats `0`.
**How to avoid:** `file(SIZE)` to find candidates, `sh -c 'test -f'` to classify them (true only for
regular files, identical under `sh` and `dash`, follows symlinks), and never add a refused entry to
the readable set. Refused alternatives: `cmake -E sha256sum` (blocks) and `if(IS_READABLE)`
(cmake 3.29+, above the 3.25 floor, TRUE for a FIFO).

### Pitfall 11: the tree already carries a bare `not-applicable` grammar
**Measured:** `tools/check/kinds/cp1610-row.cmake:43-47` accepts
`^(not-applicable|unsupported|supported: .+)$` for the `sdbd` cell. That is a *different* record's
vocabulary, and copying it into the new ledger ships a bare token that reads as a blank with
decoration — the exact defect W23 exists to prevent.
**How to avoid:** the hook refuses a bare `not-applicable` with `profile-dependents-empty-evidence`
and requires `not-applicable: <reason>` with the reason drawn from the applicability vocabulary.

### Pitfall 12: `W14′` is non-ASCII, and `data/` has zero non-ASCII bytes today
**Measured:** `printf 'W14′' | xxd` → `5731 34e2 80b2`; `grep -rlP '[^\x00-\x7F]' data/` → 0 files.
If the discharge inventory derives `W14′` verbatim it introduces the first non-ASCII byte in `data/`.
**How to avoid:** keep the guardrail's own spelling (a re-spelling is a second spelling, which the
milestone forbids), and do **not** put a byte-class `match id` regex on the id column — the
both-way comparison against the derived set **is** the id grammar. Note the consequence in the plan
so a later phase does not "fix" it.

### Pitfall 13: a control cannot assert the pass line
**Measured:** `run-controls.sh:236` fails a control whose step exits 0 (`control-exit-zero`), and
`run-controls.sh:210-216` refuses a blank EXPECT line because it would match every output.
**How to avoid:** a control's EXPECT holds only refusal tokens; a *passing* run with a new stat is
an in-step selftest case in the pass branch, not a control.

### Pitfall 14: quoted counts rot, including in comments
**Measured:** `tools/check/controls/_good/tree/data/expected/important-gates-count.ids` says "the toy
registry holds 57 rows over 53 distinct gate names" while the file itself holds `gates 54 lines 58`.
`STATE.md:906` records the same class of defect for the `sources` step's header.
**How to avoid:** recompute every count from the file with the command in 25-01(f); never quote one
in prose without the command beside it.

### Pitfall 15: the toy mirrors move `+1`, not `+5`
**Measured:** 11 toy registries, 10 toy count files (the `important-gates-count-stale` overlay
deliberately carries none and inherits `_good`'s), 2 toy requirement records. `TOOL-12` is the only
requirement this phase accepts, so each mirror moves by one row/one count — and each count is
recomputed from **its own** tree, because the overlays already hold 53/57, 54/57, 54/58 and 54/59.

## Validation Architecture

`workflow.nyquist_validation` is absent from `.planning/config.json`, so this section is included.
Test framework: the project's own gate (`sh tools/gate.sh`), whose step inventory is
`data/expected/gate-steps/*.ids` and whose negative-control inventory is
`data/expected/controls/*.ids`.

### Test Framework

| Property | Value |
|----------|-------|
| Framework | the in-tree gate: 38 POSIX `sh` step scripts + `records.cmake` kinds + `run-controls.sh` + 6 in-step selftest inventories |
| Config file | `data/expected/gate-steps/*.ids` (step inventory), `data/expected/controls/*.ids` (418 control ids), `data/expected/important-gates.ids` (must-fail registry) |
| Quick run command | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=/dev/null sh tools/check/steps/profile.sh` and `cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake` |
| Full suite command | `sh tools/gate.sh` then `dash tools/gate.sh`, sequentially, `cmp` the two logs |

### Phase Requirements → Test Map

| Req ID | Behavior | Test type | Automated command | File exists? |
|--------|----------|-----------|-------------------|--------------|
| TOOL-12 | `applicable-vocab=3 discharge-vocab=3 denotation=3/3` on the `profile` pass line | gate (in-step) | `sh tools/check/steps/profile.sh \| tail -1` | ❌ Wave 0 (new files) |
| TOOL-12 | a fourth word / re-pointed meaning / lost word each refused by name | gate (control) | `sh tools/check/run-controls.sh` → `profile-vocab-discharge` | ❌ Wave 0 |
| TOOL-12 | the vocabulary limb runs when the ledger is empty | gate (control) | same control, empty-ledger overlay | ❌ Wave 0 |
| TOOL-12 | `profile-dependents-digest` / `-owner-observable` refuse before any ledger row exists | gate (control) | `profile-dependents-rights` control | ❌ Wave 0 |
| TOOL-12 | consulted count compared to the row count | gate (control + stat) | `consulted=<n>/<rows>` on the kind's line | ❌ Wave 0 |
| TOOL-12 | the three discharge refusals, one per value | gate (control) | `profile-vocab-discharge` control, 3 EXPECT tokens | ❌ Wave 0 |
| TOOL-12 | the derived rule set equals the inventory both ways | gate (kind) | `-id-missing` / `-id-extra` | ❌ Wave 0 |
| TOOL-12 | `fifo-refused=1` beside `rights-joined=9` | gate (in-step selftest) | `sources-ledger-fifo-refused` case | ❌ Wave 0 |
| TOOL-12 | a regular file with the planted name does not fire | gate (in-step selftest) | `sources-ledger-fifo-regular-not-refused` case | ❌ Wave 0 |
| TOOL-12 | `gates`/`lines`/toy mirrors/`TOOL-12 Complete` move together | gate (important-gates) | `sh tools/check/steps/important-gates.sh` | ✅ existing |
| TOOL-12 | `steps=38` unmoved, `fields=155`, `unknown-fields=48` unmoved | gate | `gate.sh` summary + `profile` pass line | ✅ existing |

### Acceptance criteria → mechanism → liveness guard → stand-in → count source → discharge

| # | Acceptance criterion | Mechanism | Liveness guard | Stand-in | Count read from | Discharged by |
|---|----------------------|-----------|----------------|----------|-----------------|---------------|
| 1 | `applicable-vocab=3` | `profile-vocab.cmake` counts the words of `profile-applicability.ids` it can pin | the count is printed and compared to `profile-vocab-count.ids`'s stored 3 | control: one word deleted → `2` + `-count-stale` | `data/expected/profile-applicability.ids` | **gate** |
| 2 | `discharge-vocab=3` | same, for `profile-discharge.ids` | same | control: one word deleted | `data/expected/profile-discharge.ids` | **gate** |
| 3 | `denotation=3/3` | `min(found_app, found_dis)` over the stored pin, `if()` comparisons | `3/3` requires both vocabularies full; `2/3` is reachable (measured reasoning: denominator is the pin, never `list(LENGTH)`) | mutant: re-point `core-read` at `generator-read`'s meaning → `-denotation: core-read` | the two vocabulary files + the count pin | **gate** |
| 4 | the two vocabularies are closed | `-pair` (fourth word), `-missing` (lost word), `-denotation` (re-pointed) | each refusal names the word, so a silent change is a finding | 3 cases above | the two vocabulary files | **gate** |
| 5 | the vocabulary limb runs on an empty ledger | invoked before any kind dispatch | the refusals print beside the `-file-empty` refusal | control: empty ledger + fourth word | `data/profile-dependents.json` absence | **gate** |
| 6 | a blank evidence cell is a refusal | `profile-dependents-empty-evidence` in the hook | `consulted=<n>/<rows>` printed and compared to the row count | control: one emptied cell → the token **and** `consulted=2/2` | `data/profile-dependents.json` | **gate** |
| 7 | `not-applicable: <reason>` is closed | reason must be an applicability word | the same vocabulary file serves both limbs | control: `not-applicable: oops` and bare `not-applicable` | the applicability vocabulary | **gate** |
| 8 | no digest in a ledger cell (W18.1) | `profile-dependents-digest` | a clean row in the same case must not fire | control: 64-hex in `evidence` | the ledger row | **gate** |
| 9 | no owner-observable in a ledger cell (W18.1) | `profile-dependents-owner-observable` | same | control: `frame 42` | the ledger row | **gate** |
| 10 | the ledger's opening state is declared | `profile-dependents-open.ids` (`rows 0`, `until phase-26-freeze`) | both directions refused (`-open-stale`) | control: pin/row mismatch | `data/expected/profile-dependents-open.ids` | **gate** |
| 11 | `gate` rows resolve to a real triple | hook membership over `important-gates.ids` | `discharge-resolved=<r>/<g>`, `r == g > 0` | control: prose pointer; second case a real triple passes | `data/expected/important-gates.ids` | **gate** |
| 12 | `review` rows resolve to a record **and a dated line in the located section** | hook section locator + date grep | the section must contain `YYYY-MM-DD`; the file alone is not enough (measured: close §8 has 0, §5 has 1) | control: `I9` pointed at §8 → refused | `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md` | **gate** |
| 13 | `none` rows carry a debt id and a reversal | hook over the **named pair** of ledgers | `debt-sources=2 debt-rows=<n>` printed (measured: neither `M-09` nor `R-04` is in `STATE.md`) | control: `none -` | `.planning/STATE.md` + `v0.5.0-MILESTONE-AUDIT.md` | **gate** |
| 14 | every rule row is discharged | derived set vs inventory, both ways | the derivation runs at gate time, so a hand-picked subset cannot pass | control/case: one inventory line deleted → `-id-missing` | `data/expected/discharge-rules.ids` | **gate** |
| 15 | `fifo-refused=1` on a planted FIFO | `file(SIZE)` + one `sh -c 'test -f'` | `rights-joined=9` unmoved beside it | in-step case `sources-ledger-fifo-refused` | `data/rights/*.json` | **gate** |
| 16 | a regular file must not fire | same classification | `fifo-refused=0` | in-step case `sources-ledger-fifo-regular-not-refused` | `data/rights/*.json` | **gate** |
| 17 | a FIFO shadowing a slug is reported, not skipped | the refused entry never enters the readable set | the existing `-not-clearable` token still fires | near-miss (c) in 25-03 | `data/expected/rights.ids` | **gate** |
| 18 | the phase mints nothing and moves no field | printed `claims=29 provisional=28` **with its condition**; `git diff --name-only <start>..HEAD -- data/profiles/` empty | the diff limb is printed every verify block | — | `.planning/REQUIREMENTS.md`, `data/profiles/` | **review** (the condition sentence, W14′) |
| 19 | both shells agree | `sh tools/gate.sh` then `dash tools/gate.sh`, `cmp` identical | `cmp` silent | — | the two logs | **gate** |
| 20 | the Linux limb of `file(SIZE)`/`test -f` | the container gate (W16) | the log is copied first, or `not run: <reason>` | — | `build/gate-linux.log` | **review** (the `not run` reason is a reader's) |

Nothing in this phase is **`none`**-discharged: every acceptance criterion has a gate mechanism.
The two `review` items (18, 20) are the milestone's standing W14′/W16 obligations, not new handoffs;
`handoffs` stays 9 and zero human UAT is expected.

### Sampling Rate

- **Per task commit:** the two quick commands above (`profile.sh` tail, direct `sources-ledger.cmake`).
- **Per wave merge:** `sh tools/gate.sh` (all 38 steps + 418 controls + the registry).
- **Phase gate:** `sh` and `dash` runs `cmp`-identical, the container gate with its log copied first,
  `sh tools/hygiene.sh --tree`, clean tree, then `/gsd:verify-work`.

### Wave 0 Gaps

- [ ] `data/expected/profile-applicability.ids`, `profile-discharge.ids`, `profile-vocab-count.ids`,
      `profile-dependents-open.ids`, `discharge-rules.ids` — the five new pins (25-01, 25-02)
- [ ] `tools/check/profile-vocab.cmake` — the vocabulary limb (25-01)
- [ ] `tools/check/schema/profile-dependents.txt`, `schema/profile-discharge.txt`,
      `kinds/profile-dependents.cmake`, `kinds/profile-discharge.cmake` — the two kinds (25-01)
- [ ] `data/discharge.json` — the discharge rows (25-02)
- [ ] `tools/check/controls/profile-vocab-discharge/`, `…/profile-dependents-rights/` and their two
      `data/expected/controls/*.ids` lines (25-01/25-02)
- [ ] `tools/check/controls/_good/tree/data/expected/*` — every new pin, byte-identical (25-01)
- [ ] `data/expected/sources-selftests.ids` — two appended case names (25-03)
- [ ] no framework install needed: `cmake`, `sh`, `dash`, `awk`, `mkfifo` are all present

## Open Questions

### 1. What exactly is "the rule ids the v0.6.0 guardrails restate"?

The inventory's derivation rule decides whether `data/expected/discharge-rules.ids` holds 10, 21 or
35 rows. Measured this session over `.planning/ops/GUARDRAILS-v0.6.md`:

| Candidate derivation | Command | Measured size |
|---|---|---|
| §1.3 top-level headings only, plus the three W22.2 ids | `awk '/^### 1\.3/{f=1;next} /^### 1\.4/{f=0} f' … \| grep -o '^\*\*W[0-9]*[′]*\([.][0-9]\)\?'` | **7 + 3 = 10** |
| §1.3 including its dotted provisions, plus the three W22.2 ids | the same plus `grep -o '^\*W[0-9]*[′]*[.][0-9]:\*'` (measured **11** provisions) | **18 + 3 = 21** |
| the above **plus** §1.4's `I12–I14`, `C5–C7`, `R9–R16` (measured **14**) | `grep -o '^\| \*\*\(I[0-9]*\|C[0-9]*\|R[0-9]*\)\*\*'` | **32 + 3 = 35** |

**Recommendation: 21** (the middle row). It is the only option where dotted ids are treated
uniformly — W22.2 names `W11.2`, a provision of a v0.5 row, so a rule that admits provisions for the
worked conversions but not for §1.3's own rows is internally inconsistent and a control could
exploit it. The 35-row option pulls in invariants, conditionals and refusals, which are not "rule
rows" in W22's sense (they already carry a `mechanism` column) and edges toward R16's refusal to let
a milestone become the backlog.
**What settles it:** one line in the plan naming the derivation command, its output count at the
plan's start commit, and the chosen rule — plus the both-way comparison running at gate time.

### 2. Does the derivation read the guardrails prose, and if so what does `_good/tree` carry?

A prose derivation is the only way "a hand-picked subset cannot pass" is true, but it means the
control tree needs a copy of `.planning/ops/GUARDRAILS-v0.6.md` — and `_good/tree` has no
`.planning/ops/` directory today (measured). A toy copy would be a *third* mirror with no
`control-toy-drift` coverage; a byte-identical copy is self-checking (if it rots, the derived set
changes and `_good/profile` goes red) but a doctored pair could agree.
**Recommendation:** byte-identical copy at `_good/tree/.planning/ops/GUARDRAILS-v0.6.md`, with the
residual recorded as an accepted limitation in the phase record — the toy requirement records
already have exactly this property, and closing it would be a new mechanism (R16).
**What settles it:** whether the plan can make `_good/profile` green with the copy, and a recorded
line naming the residual.

### 3. Is a third count token needed for an absent count file?

CONTEXT names two: `profile-vocab-count-stale` and `profile-vocab-count-missing`. If
`data/expected/profile-vocab-count.ids` is *absent*, `profile-vocab-count-missing` cannot fire for a
token the absent file does not name — so an absent pin prints nothing, which is the
absent-evidence-reads-as-agreement defect.
**Recommendation:** add `profile-vocab-count-inventory-missing: <path>`, refused **once** (the
`sources-ledger.cmake:1074-1081` precedent of refusing a missing page once rather than naming every
word). CONTEXT does not forbid a third token; it names the two that must exist.
**What settles it:** the plan's token list and the control that deletes the count file.

### 4. Do the discharge kind's stats go on the merged line or the sub-kind line?

`gate.sh:239` extracts tokens only from `^-- profile pass `, so a stat printed only on
`-- profile-discharge pass …` is invisible to the gate summary — a number nothing reads.
**Recommendation:** splice `discharge-rows=`, `discharge-resolved=` and `debt-sources=`/`debt-rows=`
onto the merged line **before** the three vocab tokens, so the frozen exit string remains a suffix
and every stat is visible to the summary. The `sources.sh:72` `lstats` splice is the precedent.
**What settles it:** the merged line's exact byte string in the plan, and a control asserting it.

### 5. Is `data/expected/profile-dependents.ids` Phase 25's or Phase 26's?

CONTEXT's domain section lists the Phase 25 deliverables and does **not** include
`profile-dependents.ids`; A8 (Phase 26) does. But the `profile-dependents` schema names it as its
`inventory`, and the consolidated control needs one to compare against its 2 overlay rows.
**Recommendation:** commit it in Phase 25 with `#allow-empty: declared zero-row opening state,
pinned by profile-dependents-open.ids` (`lib.cmake:88`), and let Phase 26 replace the empty body with
48 ids. That keeps the schema complete, the control satisfiable, and A8's freeze intact.
**What settles it:** the plan's file list plus a green `_good/profile` with the real tree's zero-row
state.

### 6. The Linux limb of `file(SIZE)`/`test -f`

`file(SIZE)` returning `0` on a FIFO and `test -f` being false for one are measured **on macOS
only** this session. POSIX requires both, and the container gate is the phase's own W16 obligation.
**What settles it:** the container gate at this phase's exit, with its log copied first — or a
visible `not run: <reason>`, never a pass.

### Assumptions carried into planning

| # | Claim | Risk if wrong |
|---|-------|---------------|
| A1 | The 21-row derivation (Open Question 1) is the intended reading of "the rule ids the v0.6.0 guardrails restate" | the inventory is rebuilt (a data-only change) and every discharge row is re-checked; no mechanism changes |
| A2 | One control can legitimately cover several refusal tokens because CONTEXT measures an 8-token EXPECT precedent | if a per-token stand-in is required, the control cap of 2 forces a different split and the price rises |
| A3 | A byte-identical `GUARDRAILS-v0.6.md` copy under `_good/tree` is acceptable as a toy mirror | a doctored pair could agree; the alternative is a new drift mechanism, refused by R16 |
| A4 | The FIFO bound can be the `run_limited` shape rather than `timeout(1)` | if a POSIX bound proves unworkable, the FIFO case must be re-pointed or recorded as `not run: <reason>` |
| A5 | `W14′`'s prime is kept verbatim, introducing the first non-ASCII byte in `data/` | a later non-ASCII sweep would "fix" it into a second spelling of a rule id |
| A6 | Two selftest cases (not one) are needed for F-12, because specificity is half the claim | the priced in-step unit doubles from 0.05 to 0.10 hosted |

## Sources

### Primary (HIGH confidence — opened and re-measured this session)

- `tools/check/records.cmake:11,214-223,246-256,266-271,329-333` — the DSL, the early return on an
  absent/empty record file (measured rc 1, no stats), the zero-collection refusal, the hook points.
- `tools/check/lib.cmake:13,18,27,35,40,56,63,68,75,88,119,126` — `gate_stat`/`gate_finish`/
  `gate_lines`/`gate_unprotect`/`json_type`/`read_ids` (`#allow-empty:` at `:88`)/
  `read_record_file`'s `file(SIZE)`-before-`file(READ)`.
- `tools/check/steps/profile.sh:1-7` — the whole current step (7 lines, one `cmake -P` call).
- `tools/check/steps/vocab.sh:8-17` — the multi-kind loop and the `[ -n "$n" ] || rc=1` guard.
- `tools/check/steps/sources.sh:66-72,127-140,142,769,784,826-849,853-877` — the stats splice, the
  `_verdict_write` writer, `selftest_case`, the pass branch, the unbounded ledger invocation, the
  inventory loop and the merged pass line.
- `tools/check/sources-ledger.cmake:88,758-773,846,854-864,889-904,908,990-1010,1057-1081,1260` —
  `ledger_json_field`, the forward read, the `file(GLOB)`, the reverse limb, `rights-joined`,
  `VOCAB_PAGE`/`VOCAB_PAIRS`, the denotation refusal, the once-per-defect refusal, `gate_finish`.
- `tools/check/pass-line.sh:19-25`; `tools/gate.sh:239` — the last-line rule and the only token reader.
- `tools/check/steps/important-gates.sh:209-224,246-251,294-311,340-346` — the derived accepted set,
  the six mechanism inventories, the count-pin awk.
- `tools/check/run-controls.sh:88-172,175-196,198-260,300-325` — `apply_make`'s verb list (no
  `mkfifo`), `good_one`, `ctl_one`'s non-zero-exit rule and 8-token EXPECT, both-way toy drift.
- `tools/check/steps/c-faults.sh:117-167` — `wd_body`/`run_limited`, the committed POSIX bound.
- `tools/check/kinds/profile.cmake` (whole) and `kinds/cp1610-row.cmake:43-47` — the hook shape and
  the pre-existing bare `not-applicable`.
- `.planning/ops/GUARDRAILS-v0.6.md` (whole) — W18–W23, I12–I14, C5–C7, R9–R16, A7–A11, §2, §4.
- `.planning/phases/25-the-applicability-vocabulary/25-CONTEXT.md` (whole) — the locked decisions.
- `.planning/REQUIREMENTS.md:58-70,152` — TOOL-12's text and its `Pending` traceability row.
- `.planning/milestones/v0.5.0-MILESTONE-AUDIT.md:160,356,680,781,843,848` — `M-09`, `R-04`, §8.
- `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md:209,334` — §5 (1 date) and §8 (0 dates), measured
  by section range.

### Measurements re-run this session (not quoted from the fan-out)

- `-- profile pass records=155 fields=155 unknown-fields=48`, **0.311 s** local.
- `-- sources-ledger pass … rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6
  forms=10`, **0.062 s** local.
- `gates=162 lines=439`; toy `_good` registry `gates=54 lines=58`; `sources-selftests=55`;
  `controls=418`; `fields=155`; `steps=38`; `data/rights/` 21 files.
- On a planted FIFO: `file(GLOB)` lists it; `if(EXISTS)` TRUE; `file(SIZE)` → 0 without blocking;
  `file(READ)` → blocks (`timeout 15` → rc 124); `test -f` false under both `sh` and `dash`;
  `test -e` true.
- `math(EXPR r "3 < 4")` → syntax error; `math(EXPR sum "2 + 3")` → 5; `if(a LESS b)` works.
- `cmake version 4.4.3`; `mkfifo` at `/usr/bin/mkfifo`; `timeout`/`gtimeout` only under
  `/opt/homebrew/bin` (not macOS base).
- `grep -c 'M-09\|R-04' .planning/STATE.md` → 0; both present in the v0.5.0 audit.
- `grep -rlP '[^\x00-\x7F]' data/` → 0 files; `W14′` → `e2 80 b2`.

### Secondary (MEDIUM confidence)

- `.planning/research/v0.6.0-scoping-cost.md:181,205,211,215` — the 0.31/0.09/0.05/0.16-0.27 prices
  and the 1.01 hosted line (the fan-out's figures; the local units were re-measured here).
- `.planning/research/v0.6.0-scoping-verification.md:427-440` — Phase 25's check list, **including
  its two known defects** (it labels them TOOL-11 and names `-resolved-zero`/`-mislabelled`, which
  W22 and TOOL-12 do not). Read for the *mechanism ideas*; the tokens come from CONTEXT and W22.

### Tertiary (LOW confidence)

- The Linux behaviour of `file(SIZE)`/`test -f` on a FIFO — POSIX-mandated but measured only on
  macOS. Settled by the container gate (Open Question 6).

## Metadata

**Confidence breakdown:**
- Standard stack: **HIGH** — every idiom was opened at its file:line this session, and every
  primitive (`file(SIZE)`, `test -f`, `math(EXPR)`, `if()`, `file(READ)`) was re-measured.
- Architecture: **HIGH** for the dispatch/merge/stat-before-read shapes (all read in full);
  **MEDIUM** for the discharge derivation rule (Open Question 1) and the `_good/tree` prose copy
  (Open Question 2), which are the phase's two genuine design choices.
- Pitfalls: **HIGH** — 15 pitfalls, 12 of them measured this session with the command beside them.

**Research date:** 2026-11-29
**Valid until:** 2026-12-29 for the mechanisms (stable, in-tree); re-measure before each plan's
commit regardless, because every count here is a figure that must be recomputed, never quoted.
