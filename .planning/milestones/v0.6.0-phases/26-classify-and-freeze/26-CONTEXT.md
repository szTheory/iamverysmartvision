# Phase 26: Classify, and Freeze What Each Measurement Must Show - Context

**Gathered:** 2026-11-29
**Status:** Ready for planning

<domain>
## Phase Boundary

Phase 26 puts each of the 48 `unknown-default-chosen` profile fields in exactly one class,
with its evidence, its discharge mode and its pointer; proves the inert ones inert by
mutation rather than by grep; and commits — before any variant runs — one prediction row per
measurable field, sha256-pinned and proved an ancestor of Phase 27's first measurement commit.

It builds on Phase 25's two kinds and vocabularies (A7 is already an ancestor of the first
ledger row). It decides no field's value, runs no variant, moves no tag, digest, snapshot
literal or golden, and mints no claim:
`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.

Exit line (printed from files):

```
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=<n>
   inert-adjudicated=1 policy-refused=<n> measurable=<n> deferred=<m> predicted=<n>
   partition=48/48 … applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

</domain>

<decisions>
## Implementation Decisions

### The classification is a measurement, not a grep

- **The class is decided by a mutation probe, not by a literal-key search.** The fan-out measured
  that a literal-key grep gets this set wrong: `power_on_fill.*` is read through a prefix branch
  (`cmake/IvsMemmapTable.cmake:280-289`, `elseif(k MATCHES "^power_on_fill[.]")`), so the three
  `power_on_fill` fields look unread while their value is read and refused. Three independent greps
  disagree (literal key 39/9, leaf name 43/5, read-macro scan 22). — **Reversibility:** costly — the
  class is what Phase 27 measures against and what Phase 29's lookup repeats, so a wrong class
  propagates to two later phases.
- **The measured split is 13 / 29 / 6, and the frozen `inert-gated=8 … policy-refused=4` is
  refuted.** Mutation probe (one legal alternate value per field, the four generators re-run against
  a one-profile scratch root, output diffed against the base): **13** fields have a generator that
  refuses any alternate value (the four `power_on_fill`, `psg.mirrors`, `input.port_output_read`,
  `psg.counter_model`, `psg.reset`, `psg.clock_phase_ticks`, `stic.late_grant`,
  `stic.access_gating_when_off`, `video.last_card_column_drop`, `video.display_off_fill`);
  **29** are accepted and move at least one designated-initializer member; **6** are accepted with
  byte-identical generated tables (`board_revision`, `aliases`, `reset.registers_other`,
  `reset.flags`, `cpu.ebci_default`, `cartridge.slots`). 13 + 29 + 6 = 48. `aliases` is the one
  `inert-adjudicated` row (a mechanism cannot decide it), so `inert-gated=5`.
- **`TOOL-13`'s exit token is amended by an appended note in `.planning/REQUIREMENTS.md`**, with the
  probe's commands and its arithmetic, never by editing the minted text: the frozen `8/1/4` came from
  a grep-based scoping pass and is measurably wrong on 8 fields (three `power_on_fill` counted inert,
  `power_on_fill.stic` counted generator-read, four PSG closed literals and `psg.clock_phase_ticks`
  missed). The amendment is delegated (`.planning/AUTONOMY.md` §1: research, adopt, record the
  reversal evidence) and it changes no mechanism — `partition=48/48` and the five class counts stay
  the exit.
- **A refusal that is a relation or a range is not `policy-refused`.** `stic.bus.count=14` is refused
  by `first_start+(count-1)*pitch+hold<=F`, not by a closed literal, so it is `measurable` with its
  range named. `policy-refused` means: the generator compares the field's value against a closed set
  and refuses any other member, and the row names the exact value and the generator line.
- **`aliases` is `inert-adjudicated` with its hits enumerated at HEAD, not quoted from the scoping
  pass.** Measured: 14 hits outside the control trees (not 19), of which 12 are the STIC's
  write/read aliases and 2 are the CP1610 opcode `aliases` array in
  `tools/check/schema/cp1610-row.txt` — a second homonym family the frozen record did not name. The
  row's evidence carries all 14 with their classification.

### The class and deferral vocabularies

- Two new closed vocabularies, each a data file plus a count pin, in the Phase 25 shape:
  `data/expected/profile-classes.ids` (`inert-gated`, `inert-adjudicated`, `policy-refused`,
  `measurable`, `deferred`, each with its meaning) and `data/expected/profile-deferral.ids`
  (`no-params-injection`, `no-capability-in-this-tree`, `policy-refused`, `owner-hard-stop`).
  `data/expected/profile-vocab-count.ids` gains `class-vocab 5` and `deferral-vocab 4`; the profile
  pass line gains `class-vocab=5 deferral-vocab=4` before the three Phase 25 tokens.
- **The class is derived, never stored.** A stored class can contradict its own evidence; a derived
  one cannot. The kind computes, per row: `applies=generator-unread` → `inert-adjudicated` when
  `discharge=review`, else `inert-gated`; `applies=generator-read|core-read` → `policy-refused` when
  `reason=policy-refused`, `deferred` when the reason is one of the other three, `measurable` when
  `reason=none`. It prints `field=<id> class=<word>` per row and the five counts, and asserts
  `8+1+4+n+m=48`-shaped arithmetic as `partition=48/48` **in the kind**.
- `reason` is a ledger key with the deferral vocabulary plus the sentinel `none`, loaded from the
  file (not a hard-coded list), refused by name when unknown. `none` is a legal recorded answer and
  never a blank (W23).

### The prediction freeze

- One prediction file per measurable field at `data/profiles/predictions/<field>.json` (the field id
  verbatim, dots kept — every id matches `[a-z0-9_.]+`, so the path is the id). Each states
  `field`, `variant_value`, `generated_member` as `<include> <member>` pairs (the four includes are
  separate TUs, so the include is part of the prediction), `observable`,
  `observable_expected`, and `dependents` — a list of ids or the token `none-predicted`, never an
  empty array (an empty array compared to an empty array is agreement).
- `data/expected/profile-predictions.ids` pins each file by `<path> <sha256>`, recomputed with
  `cmake -E sha256sum`, in the `source-ledger-freeze.ids` shape (the committed idiom, with
  `-missing`/`-stale` refusals and a denominator taken from the named expected path set so a deleted
  line reads n-1/n). `# freeze-commit=<sha>` is written in a follow-up commit: a commit cannot name
  itself.
- **Ancestry is a phase-record proof, discharged by review, not a gate limb.** Measured: no gate-time
  ancestry mechanism exists (`merge-base` appears once, in `hygiene.sh`'s baseline comparison), and
  CI clones at depth 1, so a gate limb would be red on every shallow clone and on any squash-merge —
  a `not run` on the very evidence it exists to prove. The phase record carries the real probe
  (`git merge-base --is-ancestor <freeze> <first-measurement>`, the pinned-path diff, and the
  recomputed shas), and W19's split is honoured exactly: **gate** for the pin, **review** for "was it
  written before the run".
- **The falsifier is one check, three printed figures**, `profile-dependents-prediction`:
  `compared=<n>` (re-derived from `data/profiles/measurements/`, refused at 0), `differed=<k>` (legal
  both ways), and per-row `prediction-missing: <field>/<id>` / `prediction-extra: <field>/<id>` from a
  whole-result-line diff, so `prediction-missing` can actually fire. Its stand-in **pair** lives in
  the in-step `profile-selftest` harness (`predictions-differ-zero`, `predictions-differ-one`), not
  in two control directories.

### Controls, cost and the counts

- **No new control directory in this phase.** The milestone has 3 of I13's 5 left and phases 27 and
  29 still need them; the in-step harness costs 0.05 per case against a control's 0.31 and Phase 25
  proved it can carry the deletion proof. Every Phase 26 stand-in is an in-step case.
- **Cost: this phase prices 1.18 and must land at or under 1.295.** Phase 25's checkpoint was
  `reprice` (measured 1.425 against 1.01), leaving **0.115 of headroom** under the 5.6 ceiling for
  phases 26, 27 and 29. `1.425 + 1.295 + 2.74 + 0.14 = 5.60` exactly, so 1.295 is the hard line and
  the 25 percent reprice band (0.295) is wider than the headroom and is not the test. The plan
  recomputes at its own start commit and prints the arithmetic; if it cannot land under 1.295 it says
  `lever-required` and names the lever from the pre-committed order, never a dropped check.
- **Counts are recomputed, never inherited.** Measured at HEAD `41a2f1b2`: `gates=165 lines=446
  controls=420 steps=38 fields=155 unknown-fields=48 sources-selftests=57 profile-selftests=7`; window
  `cpu_s 432 / build_s 36 / gate_s 144` over 129 data rows. The phase declares its own registry delta
  from the file; I13's end state (`167/449/423`) is already unreachable on `lines` and the close
  records the deviation (25-CONTEXT pre-authorises it).
- **A measurable floor limb exists**: `measurable >= 12` re-derived from the 13 committed
  `*.default-pinned.*` ids (12 pin a field of the 48), so "every row deferred" cannot pass the
  partition arithmetic. `inert-gated`, `policy-refused`, `measurable` and `deferred` are **not**
  printed literals: each is a `gate_stat` read from the kind's own counters and pinned by a count file
  in the `important-gates-count.ids` shape, because `inert-gated=8` printed with no pin is F-05's
  defect (a number nothing compares).

### Decided autonomously
- [Class] Q: "Is the class a stored column or a derived value?" → Selected: "derived from `applies` + `reason`" — a stored class can contradict its own evidence, and W18.2's sixth-column line is best spent on `reason`.
- [Class] Q: "Does a literal-key grep decide inertness?" → Selected: "no — the mutation probe decides" — measured: `power_on_fill.*` is read through a prefix branch, so three greps disagree.
- [Class] Q: "Does a range or relation refusal count as `policy-refused`?" → Selected: "no" — the word means a closed set the generator compares against, and `stic.bus.count` is a relation.
- [Requirement] Q: "Keep `8/1/4` or amend TOOL-13?" → Selected: "amend by appended note with the probe's arithmetic" — a ledger that prints a measured-wrong split overstates, which F-08's defect class forbids.
- [Predictions] Q: "One table or one file per field?" → Selected: "one file per field, pinned per file" — editing one prediction moves one sha instead of re-pinning every field.
- [Ancestry] Q: "Gate limb or phase-record probe?" → Selected: "phase-record probe, review-discharged" — a gate limb is red on a depth-1 clone and would prove nothing.
- [Stand-ins] Q: "Two control directories for the falsifier pair?" → Selected: "two in-step cases" — 0.10 against 0.62, and the milestone has 3 controls left for two phases.
- [Counts] Q: "Are the class counts printed literals?" → Selected: "no — counters pinned by a count file" — `inert-gated=8` with no pin is F-05's defect.

### Claude's Discretion
The prediction JSON's exact key order, the count-pin file's name, and whether the class counts ride one pin file or two are the planner's, provided every printed count is read from a file or a counter and pinned.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/check/kinds/profile-dependents.cmake` — the ledger kind: W18.1's two rights refusals, the
  W23 evidence grammar (`not-applicable: <reason>`), the consulted count, the closed-vocabulary
  validation loaded from `.ids` files.
- `tools/check/profile-vocab.cmake` + `data/expected/profile-vocab-count.ids` — the denotation and
  count-pin idiom Phase 25 built; two more vocabularies reuse it.
- `tools/check/steps/profile.sh` — the three-kind loop, the `[ -n ]` stat guards, and the
  `profile_selftest_case` harness (7 cases, `run_bounded 20`, here-doc scratch trees, no new step).
- `data/expected/source-ledger-freeze.ids` + `tools/check/sources-ledger.cmake`'s freeze limb — the
  `<path> <sha256>` pin with `-missing`/`-stale` and a named-path denominator.
- `cmake/IvsMemmapTable.cmake:280-289`, `IvsPsgTable.cmake:221,239,294,398,481`,
  `IvsSticTable.cmake:373-385` — the closed-set refusals the `policy-refused` rows cite.
- `build/dev/core/gen/ivs_{profiles,psg_params,ctrl_lines,stic_params}.inc` — the four generated
  includes, each with `*_PROFILE_COUNT` and designated-initializer members.

### Established Patterns
- A class is proved by a mutation, a count is read from a file, and a pin has a `-stale` refusal.
- A frozen oracle is corrected by an appended note with its own commit.
- Every new mechanism ships a registered must-fail id, a liveness guard and a committed stand-in.
- The gate is history-blind; ancestry claims are `review`-discharged with a recorded probe.

### Integration Points
- `tools/check/kinds/profile-dependents.cmake` (the class derivation and the floor),
  `tools/check/steps/profile.sh` (the counts and the harness cases),
  `data/expected/{profile-classes,profile-deferral,profile-predictions,profile-dependents}.ids`,
  `data/profile-dependents.json`, `data/profiles/predictions/`, `data/expected/important-gates.ids`
  and its count pin, the eleven toy mirrors, `.planning/REQUIREMENTS.md` (the TOOL-13 amendment).

</code_context>

<specifics>
## Specific Ideas

- The mutation probe is the phase's spine: one scratch root, one legal alternate per field, the four
  generators re-run and diffed, and the class read off the outcome. Its commands go in the phase
  record so a stranger can re-run them.
- `partition=48/48` is asserted by the kind from its own counters, and the four class counts are
  pinned — so the arithmetic cannot drift while every number stays green.

</specifics>

<deferred>
## Deferred Ideas

- The variant probe, the canary and `live=<n>` are Phase 27's.
- The lookup, the deferred list and the close are Phase 29's.
- `source-ledger-fifo-unclassified` stays an unregistered informational token (I7 deviation,
  recorded in 25-VERIFICATION.md).
- The consulted-count refusal (`profile-dependents-consulted`) stays an accepted debt row (D1) whose
  reversal is a doctored-hook case in `profile-selftests.ids`; Phase 26 may close it if a case is
  cheap, but it is not a Phase 26 requirement.
- The 31 parked records-debt rows stay parked by name (R16, D-74).

</deferred>
