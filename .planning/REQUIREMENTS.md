# Requirements: iamverysmartvision

**Milestone:** v0.6.0 Every Unknown Measured
**Defined:** 2026-11-28
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.
**Scope record:** `.planning/MILESTONE-CONTEXT.md`. **Guardrails:** `.planning/ops/GUARDRAILS-v0.6.md`.

The v0.5.0 set (4 requirements, all Complete) is archived in
`.planning/milestones/v0.5.0-REQUIREMENTS.md`; v0.4.0 (5 Complete), v0.3.0 (9
Complete), v0.2.0 (8 Complete, 2 Deferred) and v0.1.0 (50 Complete) in their own
archives. Numbering continues from them per category; new categories start at 01.

**This milestone mints no claim.** `claims=29` and `provisional=28` are printed with
their condition on the same line (`GUARDRAILS-v0.6` W14′): no tag moves, no source is
read, no handoff resolves. Every artifact this milestone produces has evidence tier
`none`. `measured-hardware` stays unreachable and `CL-0002` remains the only
`established` claim.

## v0.6.0 Requirements

### Evidence and the oracle

- [x] **EV-10**: The milestone closes on a state a stranger can check, and the retarget
  table becomes a lookup. The ledger's deferred rows are **counted and named** — each
  carrying its missing mechanism from a closed vocabulary and its reversal condition —
  and `deferred-named=<m>` is printed from the ledger file, equal to Phase 26's
  `deferred` count. A generated lookup with **48 rows** replaces W1's hand-written
  per-field search, and `lookup-rows=48` is printed from the file the lookup reads; a
  row with no measured dependents reads `none-measured` and never a blank. The Ubuntu
  24.04 container gate is run with its log copied first (or a visible
  `not run: <reason>`, never a pass), both shells end byte-identical under `cmp`, the
  stale-text sweep covers every record this milestone touched, the release decision is
  recomputed to one line, and `STATE.md`'s Deferred Items table names the milestone and
  the reason for each of the 31 records rows this milestone did not discharge. The close
  prints the invariants `steps=38 faults=238 goldens=29 claims=29 provisional=28
  prefix-files=11 rights-pinned=4/4 handoffs=9`, and one sentence stating
  `measured=<n> of 48` — saying plainly when the milestone's title was not earned.

  **Appended 2026-11-30 (plan 29-03 close, EV-10; the integration check's W-4):** the phrase "the 31
  records rows" above is **underivable and therefore a defect to correct, not to quote**. Measured at
  the closing tree, `STATE.md`'s Deferred Items table holds **62** data rows; **16** read `the next
  milestone's records pass` (the rows this close re-books), and **3** were taken during the milestone
  (F-12, `M-04`, the stale window). No file derives 31. The close therefore prints the predicate's own
  output — `debt-cells=16` — rather than the quoted 31, and the criterion is discharged as *every row
  the predicate names carries a milestone and a reason*, which is checkable. The token `debt-rows=7`
  keeps its separate gate meaning (the distinct debt ids named by the `none`-discharge ledger rows).

  **Appended 2026-11-30 (plan 29-02, EV-10):** the equality clause above is **superseded by
  measurement**. `deferred-named=<m>` was required to equal Phase 26's `deferred` count, which is
  `0` by construction — a token that must equal a constant cannot fail (W19, `PLAN-LESSONS` 20). The
  measured figure is **`deferred-named=19`**: the 19 fields this tree cannot measure, each with its
  missing mechanism from an already-committed closed vocabulary and its reversal key resolved by
  name in `data/expected/profile-reversals.ids`, named in
  `.planning/phases/29-count-defer-and-lookup/29-DEFERRED.md`. `deferred=0` prints unchanged
  immediately before it, so the two figures cannot be read for each other. The clause stands above
  as written; this note is an addition, never an edit.

### Tooling and integration

- [ ] **TOOL-11** *(the milestone's point)*: Each of the 48 `unknown-default-chosen`
  profile fields is either **measured against a prediction frozen before the run** or
  **recorded as not measurable by this tree**, and the comparison is printed in both
  directions. One build-tree variant-profile probe (one canary variant, dev preset,
  inside `c-build`) regenerates the four profile tables from a scratch root and drives
  the machine through `ivs_machine_create("<variant-id>")` with **no third
  configuration** and **no params-injection seam**. For every measurable field one
  prediction row is committed and sha256-pinned **before** any variant runs and proved
  an ancestor of the first measurement commit with `git merge-base --is-ancestor`. The
  exit prints `covered=4/4` read from the four generated includes' own
  `*_PROFILE_COUNT` macros, `live=<n>` counting variants whose mutation was **found in
  the generated table**, `measured=<n>`, `differed=<k>` and `unmeasured=<n>`; a
  `differ=1` row is an appended deviation with its own commit, never an edit of the
  frozen prediction; and a stand-in pair proves the falsifier can report both
  `differ=0` and `differ=1`. `profile-fields.ids` stays 155, `unknown-fields=48` is
  unmoved, and no field's tag, value, digest, snapshot literal or golden moves.
  *Note (appended 2026-11-30, D-75): the canary is declared `not-run` in the gate.* The
  clause above ("one canary variant, dev preset, inside `c-build`") is superseded in its
  BUILD half: the canary measured **4.12 hosted cpu-s** end to end (2.46 local x 1.675,
  three alternated pairs) against the **1.94** of room the 5.6 ceiling leaves, so every
  target in its chain is `EXCLUDE_FROM_ALL`, the census builds and runs it on demand as a
  throwaway local act, and the gate prints `canary=not-run` with the debt row's reason.
  The measurement half is unchanged and is what this row's acceptance rests on: 29 rows
  taken once and pinned, `measured=29 unmeasured=0`, the comparison printed in both
  directions. This row therefore flips to `Complete` with
  `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, which is a
  legal exit ONLY because this note states the declared state and its reason. Reversal: a
  measured canary build delta at or below 1.94 hosted, or an owner decision to raise the
  5.6 ceiling; either re-opens this note by a further appended line and never edits the
  requirement text above it.

- [ ] **TOOL-12**: The gate can say *this rule does not apply in this tree's state, and
  here is why* and *this is what discharges this rule*, and it can no longer hang on a
  planted FIFO. Two closed three-word vocabularies are committed with
  `denotation=3/3` word→meaning pins — applicability (`generator-read`,
  `generator-unread`, `core-read`) and discharge (`gate`, `review`, `none`) — and a
  `profile-dependents` kind dispatched through the **existing** `profile` step prints
  `applicable-vocab=3 discharge-vocab=3 denotation=3/3` on that step's own pass line. An
  empty evidence cell is refused by name (`profile-dependents-empty-evidence`), a fourth
  word is refused by the denotation pin, a `gate` row with no registered mechanism is
  refused (`profile-discharge-unregistered`), a `review` row whose pointer resolves to
  nothing is refused (`profile-discharge-review-missing`), and a `none` row with no
  reversal condition is refused (`profile-discharge-none-unrecorded`). The kind prints
  the number of rows it **consulted**, compared to the row count, so an empty comparison
  cannot read as agreement. The kind's two rights refusals
  (`profile-dependents-digest`, `profile-dependents-owner-observable`) are committed as
  an ancestor of the first ledger row. A reader that globs a directory stats before it
  opens: the source ledger's `data/rights/*.json` read refuses a planted FIFO **by name**
  in under a second (`fifo-refused=1`), while still reading the directory's legitimate
  rows. No new gate step: `steps=38`.

- [ ] **TOOL-13**: Every one of the 48 `unknown-default-chosen` fields sits in exactly
  one class with its evidence, its discharge mode and its pointer, and the class
  arithmetic is printed. `classified=48 inert-gated=8 inert-adjudicated=1
  policy-refused=4 measurable=<n> deferred=<m> predicted=<n> partition=48/48`, where
  `8 + 1 + 4 + n + m = 48` is asserted arithmetically and `predicted` equals
  `measurable`. Inertness is a **measurement**: a copied generator with one read of an
  inert key added makes that row go red (`profile-dependents-inert-read`), and the
  committed generators are shown to hold no read of the nine inert keys. The one field a
  mechanism cannot decide (`aliases`) is `inert-adjudicated` with its 19 homonym hits
  enumerated in the row's own evidence. Each `policy-refused` row names the exact value
  and the generator line that refuses it. Each `deferred` row names its missing
  mechanism from the closed deferral vocabulary and its reversal condition. One
  prediction row per measurable field is committed and pinned in
  `data/expected/profile-predictions.ids` with its sha256, and the falsifier's registry
  row and stand-in pair exist before any variant runs.

  **Amended by plan 26-02 (appended note, 2026-11-30; the minted text above is NOT edited — W9/I9,
  lesson 21).** The frozen figures `inert-gated=8 … policy-refused=4` came from a **grep-based scoping
  pass**, and the measurement refutes them. The class of every field is decided by a **mutation probe**,
  run once, throwaway and local, and recorded with its commands and its 48-line outcome table in
  `.planning/phases/26-classify-and-freeze/26-02-SUMMARY.md`:

  ```sh
  T=$(mktemp -d "$TMPDIR/ivs-probe.XXXXXX"); mkdir -p "$T/tree"; cp -R data "$T/tree/"
  for g in Memmap Psg Stic Ctrl; do
    cmake -DROOT="$T/tree" -DOUT="$T/base.$g.inc" -P cmake/Ivs${g}Table.cmake; done      # the base run
  # then, per field: copy $T/tree to $T/m, rewrite ONLY that field's `value` in
  # $T/m/data/profiles/intv-2609-ntsc-family-p1.json, re-run the four generators into $T/m.<G>.inc and
  # compare each against $T/base.<G>.inc with cmp / diff. `refused` = a generator exits non-zero (its
  # message names the closed set); `identical` = all four cmp-clean; `moved` = the differing lines,
  # filtered to designated-initializer members.
  rm -rf "$T"                                                                             # never a gate limb
  ```

  Measured: **13 policy-refused, 5 inert-gated, 1 inert-adjudicated, 29 measurable, 0 deferred**, and
  `13 + 5 + 1 + 29 + 0 = 48`. The inert set is **six** keys (`board_revision`,
  `reset.registers_other`, `reset.flags`, `cpu.ebci_default`, `cartridge.slots`, `aliases`), not nine;
  `aliases`' hits enumerated at HEAD are **14** in two named families (`stic-alias` x12 by
  `grep -rn 'stic\.alias' data/expected/`, `cp1610-opcode-aliases` x2 by
  `grep -n 'aliases' tools/check/schema/cp1610-row.txt`), not 19.

  The pass was wrong on **nine** fields, and the figure is arithmetic rather than assertion: only 4
  rows were called `policy-refused` and 13 are, so exactly nine rows changed class into it, and each
  must have held another class before — three `power_on_fill` fills (`ram`, `gram`, `psg`) counted
  **inert** although `cmake/IvsMemmapTable.cmake:280-289` reads them through a prefix branch and
  refuses anything but `zero`; `power_on_fill.stic` counted **generator-read** although it is refused
  at the same line 287; and five fields counted **measurable** although each is refused by a closed
  literal (`psg.clock_phase_ticks` at `cmake/IvsPsgTable.cmake:481`, `stic.late_grant` at
  `cmake/IvsSticTable.cmake:374`, `stic.access_gating_when_off` at `:375`, `video.display_off_fill` at
  `:384`, `video.last_card_column_drop` at `:385`). The ROADMAP's plan-26-01 note records **eight**;
  the measured figure is **nine**, and both are recorded rather than one being quietly corrected.

  **No mechanism changes.** `partition=48/48` and the five class counts are still the exit, the two
  closed vocabularies are unchanged, `deferred=0` is the honest measured outcome (three of the four
  deferral words are committed with no row citing them, and Phase 29's close repeats that), and
  `predicted` still equals `measurable` by plan 26-03's pin. **Authority:** `.planning/AUTONOMY.md`
  §1 (research the question, adopt the answer, record the reversal evidence in the same commit).

  **Why a count without its command is a defect:** three independent greps disagree on this very set —
  a literal-key scan finds 39 keys of which 9 look inert, a leaf-name scan finds 43 of which 5 do, and
  a read-macro scan finds 22 — and the third figure's **direction is ambiguous** (it can mean reads
  that exist or reads that would be needed), so none of the three can be quoted as a classification.

  **Appended 2026-11-30 (plan 29-02, EV-10):** the sentence above is **confirmed**, not corrected.
  `deferred=0` is still the honest measured outcome at this plan's start commit `e685c4e4`
  (`awk '!/^#/ && NF && $1=="deferred"{print $2}' data/expected/profile-classes-count.ids` prints
  `0`), three of the four deferral words are still committed with no row citing them, and this
  phase's record repeats the figure rather than replacing it: `29-DEFERRED.md` prints `deferred=0`
  beside `deferred-named=19` and explains that the two are different quantities. The close (29-03)
  repeats it on the exit line. No edit was made to the note above.

- [ ] **TOOL-14** *(Deferred at this opening — Phase 28 dropped, `D-73`)*: The fields
  within each family are shown separable in one sweep per family, so a retarget lookup
  can be trusted field by field rather than cell by cell:
  `sweep-families=<k>/<k> sweep-cells=<c> judge-fail=1`, with one sweep per family over
  Phase 27's probe, a judge whose committed stand-in is a two-field-entangled cell it must
  reject, the diagonal masks printed, and a record of which adjacent fields are **not**
  separable and why. **Reversal condition:** the measured charge at Phase 27's close is
  ≤ 4.55 hosted cpu-s, leaving ≥ 1.05 of headroom under the 5.6 hard ceiling; the phase is
  then restored by an appended roadmap note, never by editing the frozen record. Dropping
  it costs the separability claim and nothing else: the lookup is keyed on per-field
  measurements, so a later change to two fields in one family must re-measure both.
  **Appended 2026-11-30 (plan 29-03, D-76):** the reversal condition above **is met by measurement**
  — the charge at Phase 27's close is **1.06** hosted cpu-s (`0.93 + 0.13`), which is ≤ 4.55 with 3.49
  of headroom — so Phase 28 is **restored by an appended note in `.planning/ROADMAP.md`** as the
  **first phase of the next milestone**, not inside the frozen v0.6.0 scope. This requirement therefore
  stays **`Deferred`** until that phase runs and is **never** marked `Complete` at the v0.6.0 close; the
  condition, the measured figure and the reversal evidence are recorded in `.planning/PROJECT.md` as
  **D-76**. The requirement text above is unchanged: this is an addition, never an edit.

## Future Requirements (deferred, with their reversal conditions)

- **The reader cartridge** — a project-authored diagnostic that would let the owner
  perform D10 (including `D10-VID-08`, the only recorded resolver for the display path)
  on their own console. Raised by the product lens at this opening and **not taken**:
  its value rests on an owner act never performed, an instrument that cannot be validated
  without the hardware it measures, and a chicken-and-egg between the cartridge and the
  rules it exists to discriminate. Reversal: an owner statement that D10 will be
  performed, and a prototype whose self-check can fail in-tree against a committed
  stand-in.
- **A params-injection seam in `ivs_create_options`** (R9) — would make the deferred
  fields measurable in-process. Refused here: an ABI addition with a digest and an
  `api-effects` consequence, and a different milestone with its own decision row.
- **The other 31 records-debt rows** (F-03, F-06, F-07, F-08, F-10, F-11, F-13,
  WR-02..06, IN-01..04, the 20 `records.cmake` DSL stand-ins, the parked
  `claims-exit.ids` mechanism, and the hygiene rows). Three are owed now (F-12 to Phase
  25; `M-04` and the stale window to the opening commit); the rest keep their rows, their
  milestones and their reasons in `STATE.md`.
- **`claims-exit.ids`** — designed, never built. Parked by name (`M-08`); its consumer is
  the next milestone whose claim ceiling is not "no claim".
- **FMT-01 bank modes as profile data** — gated on an owner rights reversal of
  `data/rights/bank-modes.json` (currently `disposition: refused`), which no agent may
  supply.
- **Variant profiles VAR-01..04** — each needs a per-image rights review and a `cleared`
  row with a `basis` decision id; PAL has no evidence at all and stays `[UNK]`.

## Out of Scope (explicit exclusions, with reasoning)

| excluded | reason |
|---|---|
| Deciding any profile field's value | A measurement is not a decision (R1); a default moves only by discrimination or an independent oracle, and D10 is the only recorded resolver for the display path |
| Any claim at any tier | `claims=29 provisional=28`; a ledger row, a prediction and a measurement are tier `none` (W14′.2) |
| Any tag, value, digest, snapshot-literal or golden move | I12 and R12; the milestone measures, it does not retarget a value |
| A new gate step, fault or golden | I1; `steps=38 faults=238 goldens=29` |
| Committing a variant profile to `data/profiles/` | D-67, R10, W20 — a variant lives in a scratch root only |
| One control, golden, rebuild or preset launch per field | R11 — 48 controls is 14.9 hosted cpu-s of a 21 allowance and buys no new evidence class |
| Any new `data/rights/` row, or the reuse of one | D-72, R14 — the milestone opens no page, writes no third-party-derived byte and records no owner-image identity |
| Measuring or recording anything about the owner's own content | D11 is an owner hard stop; D-51 forbids any owner-image digest; no picture or sound is judged here |
| A `docs/formats/` page for the ledger | R13 — a format page is for a byte format with an outside reader |
| A shipped host, an installed present tool, or a D-49 reversal | D-49 and the trademark hard stop; unchanged by this milestone |
| The 31 parked records-debt rows | R16 and D-74 — three are owed now, the rest keep their owners |

## Traceability

| requirement | phase | status | exit token |
|---|---|---|---|
| TOOL-12 | 25 | Complete | `applicable-vocab=3 discharge-vocab=3 denotation=3/3 fifo-refused=1` |
| TOOL-13 | 26 | Complete | `classified=48 … partition=48/48` |
| TOOL-11 | 27 | Complete | `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run` |
| TOOL-14 | 28 | **Deferred** (dropped at the opening, D-73) | — |
| EV-10 | 29 | Complete | `deferred-named=19 lookup-rows=48` + the invariant line `steps=38 faults=238 goldens=29 claims=29 provisional=28 prefix-files=11 rights-pinned=4/4 handoffs=9`, with `measured=29 of 48` and `unmeasured=0` |

Five requirements minted; four delivered by phases 25, 26, 27 and 29; one deferred with
its reversal condition. Every phase record states the claims condition on its own line.
