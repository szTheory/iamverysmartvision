<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions

**The classification is a measurement, not a grep**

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

**The class and deferral vocabularies**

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

**The prediction freeze**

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

**Controls, cost and the counts**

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
  from the file; I13's end state (`167/449`) is already unreachable on `lines` and the close records
  the deviation (25-CONTEXT pre-authorises it).
- **A measurable floor limb exists**: `measurable >= 12` re-derived from the 13 committed
  `*.default-pinned.*` ids (12 pin a field of the 48), so "every row deferred" cannot pass the
  partition arithmetic. `inert-gated`, `policy-refused`, `measurable` and `deferred` are **not**
  printed literals: each is a `gate_stat` read from the kind's own counters and pinned by a count file
  in the `important-gates-count.ids` shape, because `inert-gated=8` printed with no pin is F-05's
  defect (a number nothing compares).

### Claude's Discretion
The prediction JSON's exact key order, the count-pin file's name, and whether the class counts ride one pin file or two are the planner's, provided every printed count is read from a file or a counter and pinned.

### Deferred Ideas (OUT OF SCOPE)
- The variant probe, the canary and `live=<n>` are Phase 27's.
- The lookup, the deferred list and the close are Phase 29's.
- `source-ledger-fifo-unclassified` stays an unregistered informational token (I7 deviation, recorded in 25-VERIFICATION.md).
- The consulted-count refusal (`profile-dependents-consulted`) stays an accepted debt row (D1) whose reversal is a doctored-hook case in `profile-selftests.ids`; Phase 26 may close it if a case is cheap, but it is not a Phase 26 requirement.
- The 31 parked records-debt rows stay parked by name (R16, D-74).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| TOOL-13 | All 48 `unknown-default-chosen` fields in exactly one class with evidence, discharge and pointer; `classified=48 … partition=48/48`; inertness proved by a copied-generator read; one prediction row per measurable field pinned in `data/expected/profile-predictions.ids` with its sha256; the falsifier's registry row and stand-in pair exist before any variant runs | §Summary, §Architecture Patterns 1–4, §Implementation Notes 26-01/26-02/26-03, §Validation Architecture rows V1–V11 |
| TOOL-11 (Phase 26's half only) | "For every measurable field one prediction row is committed and sha256-pinned **before** any variant runs and proved an ancestor of the first measurement commit"; "a stand-in pair proves the falsifier can report both `differ=0` and `differ=1`"; "`differ=1` row is an appended deviation with its own commit, never an edit of the frozen prediction" | §Architecture Pattern 4 (the declared-empty pin), Pattern 5 (ancestry as a review-discharged phase-record probe), §Implementation Notes 26-03, §Open Questions Q1–Q3 |
</phase_requirements>

# Phase 26: Classify, and Freeze What Each Measurement Must Show — Research

**Researched:** 2026-11-29
**Domain:** the gate's own record machinery (cmake `-P` scripts, shell step dispatch, `.ids` pins) applied to a 48-row classification and a 29-file prediction freeze
**Confidence:** HIGH on the mechanism idioms and on the measured split; MEDIUM on the toy-tree curation and the prediction content (see §Open Questions)

## Summary

Phase 26 writes one 48-row ledger whose class is **derived** from `applies` + a new `reason` cell, then freezes one sha256-pinned prediction file per measurable field and one falsifier that can report both zero and non-zero. The 13 / 29 / 6 split is reproducible in ~70 local cpu-s with four `cmake -P` generator runs against a one-profile scratch root; **I reproduced it field by field this session** (13 closed-set refusals, 6 byte-identical, 29 movable under a legal alternate) and recorded every field's outcome and member name. Three things the context implies but does not name must be built: a per-tree **count pin** for every class figure, a **declared-empty pin** for the measurement directory (or the falsifier is red for the whole phase), and a **`reason` schema append** that re-bases Phase 25's one dispatching control overlay. No new control, step, fault or golden; the registry delta is 6–9 `mutant` rows appended at the END of the registry.

**Primary recommendation:** three plans — 26-01 vocabularies + count pins + the `reason` append + the class derivation in the kind; 26-02 the 48 rows and the A8 freeze; 26-03 the 29 predictions, the pin and the falsifier pair (A9) — each proved by an in-step selftest case, never a control directory.

## Standard Stack

This phase adds no library. Its "stack" is nine committed gate idioms; every one is reused, none is invented. Versions are the tool versions measured on this host.

### Core idioms

| Idiom | Carrier | Why it is the standard here |
|-------|---------|-----------------------------|
| word+meaning vocabulary with a `VOCAB_PAIRS` denotation pin | `tools/check/profile-vocab.cmake:42-49`, `:84-137` | a fourth word and a re-pointed word are both refused by name; Phase 25 proved it |
| `<token> <n>` count pin, per tree | `tools/check/profile-vocab.cmake:139-202`; `data/expected/important-gates-count.ids` | a count printed with nothing comparing it is F-05's defect |
| `<path> <sha256>` freeze with `-missing`/`-stale` and a named-set denominator | `tools/check/sources-ledger.cmake:664-757` | the only committed pin shape; recomputed with `cmake -E sha256sum` |
| declared state pin that drives a dispatch | `data/expected/profile-dependents-open.ids` + `tools/check/steps/profile.sh:63-101` | a zero-row collection cannot pass `records.cmake`, so the pin decides whether the kind runs |
| in-step selftest case (`profile_selftest_case`, `run_bounded 20`) | `tools/check/steps/profile.sh:250-470` | 0.05 per case against a control's 0.31; `steps` unmoved |
| kind hook with `gate_incr`/`gate_stat` and a consulted count | `tools/check/kinds/profile-dependents.cmake:181-288` | the counters the class counts must be read from |
| closed-set refusal macro, one line per refused value | `cmake/IvsSticTable.cmake:194-201`; `cmake/IvsMemmapTable.cmake:64-66` | the pointer a `policy-refused` row cites |
| generator runnable as `cmake -P` against any root | `cmake/IvsMemmapTable.cmake:3-6` | makes the mutation probe cheap and re-runnable, no configure |
| inventory-backed `mutant` registry row | `tools/check/steps/important-gates.sh:225-232` | a case in `profile-selftests.ids` is a known `mutant` id |

### Excerpts

**The denotation pin and the count pin** — `tools/check/profile-vocab.cmake:42-49` and `:35` [VERIFIED: tools/check/profile-vocab.cmake:42-49]

```cmake
set(APP_PAIRS
  "generator-read|generator-read-the-field-before-any-measurement"
  "generator-unread|no-generator-reads-the-field"
  "core-read|the-core-reads-the-field-at-runtime")
set(DIS_PAIRS
  "gate|the-word-that-names-a-registered-gate-triple"
  "review|the-word-that-names-a-committed-record-and-a-dated-line"
  "none|the-word-that-names-a-debt-id-and-a-reversal")
```
```cmake
set(CNT_FILE "data/expected/profile-vocab-count.ids")
```

**The freeze limb** — `tools/check/sources-ledger.cmake:664-680` [VERIFIED: tools/check/sources-ledger.cmake:664-680]

```cmake
set(FREEZE "data/expected/source-ledger-freeze.ids")
set(FREEZE_REQUIRED
  "data/sources/candidates.json"
  "data/expected/source-candidates.ids"
  "docs/stic/source-forms.md"
  ...)
list(LENGTH FREEZE_REQUIRED nrequired)
set(pin_pairs "")
```

The three refusals that follow (`:730`, `:734`, `:753`) are exactly the three a prediction pin owes: no pin line, file missing, recomputed digest ≠ pinned digest — plus `:757` `gate_stat(ledger-freeze "${freeze_matched}/${nrequired}")`, whose **denominator is the named set in the script, never the number of lines in the pin file**.

**The declared-state dispatch** — `tools/check/steps/profile.sh:63-101` [VERIFIED: tools/check/steps/profile.sh:63-101]

```sh
openf="$ROOT/data/expected/profile-dependents-open.ids"
recf="$ROOT/data/profile-dependents.json"
open_rows=
open_until=
if [ -f "$openf" ]; then
  open_rows=$(awk '!/^#/ && NF && $1 == "rows" { print $2; exit }' "$openf")
  open_until=$(awk '!/^#/ && NF && $1 == "until" { print $2; exit }' "$openf")
fi
```

**The closed-set refusal a `policy-refused` row cites** — `cmake/IvsSticTable.cmake:194-201` [VERIFIED: cmake/IvsSticTable.cmake:194-201]

```cmake
macro(st_policy var field want missing_impl)
  st_field("${doc}" ${field})
  set(ST_CTX "${rel}: ${field}")
  st_str(${var} "${doc}" "value" fields ${field} value)
  if(NOT "${${var}}" STREQUAL "${want}")
    st_fail("value '${${var}}' is not '${want}' (${missing_impl})")
  endif()
endmacro()
```

and its five call sites, `cmake/IvsSticTable.cmake:374-385` [VERIFIED: cmake/IvsSticTable.cmake:374-385]:

```cmake
  st_policy(late_grant stic.late_grant "fetch-at-schedule" "no waiting-for-grant policy is implemented")
  st_policy(gating_off stic.access_gating_when_off "apply" "no policy that opens the windows while the display is off is implemented")
  ...
  st_policy(off_fill video.display_off_fill "border" "no other display-off fill is implemented")
  st_policy(drop video.last_card_column_drop "right" "no left clip of the 20th card column is implemented")
```

**The prefix branch that a literal grep cannot see** — `cmake/IvsMemmapTable.cmake:280-289` [VERIFIED: cmake/IvsMemmapTable.cmake:280-289]

```cmake
    elseif(k MATCHES "^power_on_fill[.]")
      mm_type(t "${doc}" fields "${k}" value)
      set(v "")
      if(t STREQUAL "STRING")
        string(JSON v GET "${doc}" fields "${k}" value)
      endif()
      if(NOT v STREQUAL "zero")
        mm_fail("power-on fill '${v}' is not zero (only zero is implemented)")
      endif()
    endif()
```

**The generator is a `-P` script, so the probe needs no configure** — `cmake/IvsMemmapTable.cmake:3-6` [VERIFIED: cmake/IvsMemmapTable.cmake:3-6]

```
# Usage: cmake -DROOT=<tree> -DOUT=<file> [-DMUTATE=<region name>] -P cmake/IvsMemmapTable.cmake
# The output is a pure function of the profile files: no host path, no time.
```

## Architecture Patterns

### Pattern 1: the mutation probe is a one-profile scratch root, run as four `-P` scripts

**What:** copy `data/` into a scratch root, overwrite the single profile file with one field's value changed, run the four generators with `-DOUT` into the scratch dir, and compare each output against the base run. Refusal → the generator compares the value against a closed set or a range; identical → the value reaches no designated-initializer member; different → the value moves at least one member.

**Measured cost:** base run of all four generators = **0.68 s**; one field's probe = **~0.9 s**; the whole 48 ≈ **42 s**, and my three passes together ≈ **70 s** local. Hosted cpu-s is ≈ local seconds at this scale (the scoping pass measured a 1.97 s local canary as 1.81 hosted), so **a gate-time probe would cost ~70 hosted cpu-s — 59× the phase's 1.18 line. The probe is throwaway, local, and never a gate limb.**

**Commands (the accept case and its two near-misses):**

```sh
# ACCEPT: base run is clean against a scratch root that carries data/ only
T=$(mktemp -d /tmp/ivs-probe.XXXXXX); mkdir -p "$T/tree"; cp -R data "$T/tree/"
cmake -DROOT="$T/tree" -DOUT="$T/base.mm.inc"  -P cmake/IvsMemmapTable.cmake;  echo rc=$?   # rc=0
cmake -DROOT="$T/tree" -DOUT="$T/base.psg.inc" -P cmake/IvsPsgTable.cmake;     echo rc=$?
cmake -DROOT="$T/tree" -DOUT="$T/base.stic.inc" -P cmake/IvsSticTable.cmake;   echo rc=$?
cmake -DROOT="$T/tree" -DOUT="$T/base.ctrl.inc" -P cmake/IvsCtrlTable.cmake;   echo rc=$?

# NEAR-MISS 1 (closed-set refusal): power_on_fill.ram "zero" -> "ones"
#   IvsMemmapTable: ...: power_on_fill.ram: power-on fill 'ones' is not zero (only zero is implemented)
#   cmake/IvsMemmapTable.cmake:287 (mm_fail)          rc=1
# NEAR-MISS 2 (identical output): board_revision -> "revision-other"   rc=0, all four includes byte-identical
# NEAR-MISS 3 (moved member): stic.bus.count 13 -> 12   rc=0, exactly two lines differ:
#   -    .bus_count = 13u, .bus_rows = 12u,
#   +    .bus_count = 12u, .bus_rows = 12u,
#   and the ivs_stic_body_digest row (the decorative member, see §Pitfalls P4)
```

**The measured split, field by field** (my own run; 48/48 classified):

| Outcome | n | Fields |
|---|---|---|
| closed-set refusal (`policy-refused`) | **13** | `power_on_fill.ram`, `power_on_fill.gram`, `power_on_fill.psg`, `power_on_fill.stic`, `psg.mirrors`, `psg.counter_model`, `psg.reset`, `psg.clock_phase_ticks`, `input.port_output_read`, `stic.late_grant`, `stic.access_gating_when_off`, `video.display_off_fill`, `video.last_card_column_drop` |
| accepted, byte-identical (`inert-gated` ×5 + `inert-adjudicated` ×1) | **6** | `aliases`, `board_revision`, `cartridge.slots`, `cpu.ebci_default`, `reset.flags`, `reset.registers_other` |
| accepted, moves a member (`measurable`) | **29** | the 15 the ±1 probe moved + the 14 that needed a range-respecting alternate (below) |

The 14 whose **±1 alternate is refused by a range, relation or format** and which are `measurable`, not `policy-refused` — each confirmed movable with a legal alternate this session:

`cpu.interrupt_accept_clears_intff` (0..1 → `0` moves `{…, 0u, 2u, …}`), `memmap.cart_span` (`lo`→`$4100`), `memmap.device.psg8`/`ram8`/`stic14`/`stub` (`fill` must be a `$XXXX` word: `$0000`→`$00FF`), `memmap.undriven_read` (`$FFFF`→`$0000`), `psg.mixer.port_dir_bits` (`output` 1→0), `psg.noise.lfsr` (`seed` `$00001`→`$00002` moves `.noise_seed = 2u`), `psg.period_zero.noise` (32→31), `stic.bus.count` (13→12), `stic.display_latch_cleared_each_frame` (1→0), `video.collision_border_bit` (1→0), `video.collision_offscreen` (1→0).

**When to use:** once, in plan 26-02, as the phase's spine. Its per-field output (outcome + the moved member names) is what the 29 predictions are written from, and its commands go in the phase record verbatim.

### Pattern 2: the class is derived in the kind from two cells, and every count is a `gate_stat`

**What:** `applies` × `reason` × `discharge` → one of five words; the five counts are `gate_incr` counters printed by `hook_finish`; each printed figure is compared to a committed `<token> <n>` pin.

**Why:** a stored class can contradict its own evidence; a derived class cannot. The kind already owns the counter machinery — `tools/check/kinds/profile-dependents.cmake:279-288` [VERIFIED: tools/check/kinds/profile-dependents.cmake:279-288]:

```cmake
function(hook_finish)
  gate_count(pd_nr pd-rows)
  gate_count(pd_nc pd-consulted)
  gate_stat(consulted "${pd_nc}/${pd_nr}")
  # Printed before gate_finish, so the figure exists on a FAILING run as well on the pass line.
  message(STATUS "profile-dependents-consulted=${pd_nc}/${pd_nr}")
  if(NOT pd_nc EQUAL pd_nr)
    gate_fail(profile-dependents-consulted "${pd_nc} (rows ${pd_nr})")
  endif()
endfunction()
```

The derivation, its per-row print and the pin comparisons extend this function; the two-times-printed pattern (`gate_stat` for the pass line, `message(STATUS)` for a failing run) must be kept for every new figure.

### Pattern 3: per-tree count pins, one file, in the `important-gates-count.ids` shape

**What:** `data/expected/profile-classes-count.ids`, `<token> <n>` per line, read by the kind with the `pd_applicability_words` loader shape (`kinds/profile-dependents.cmake:52-78`), refused by name when absent (`profile-classes-count-inventory-missing: <path>`), when a token is missing, and when a printed figure disagrees (both numbers printed).

**Why per tree:** the toy registries each carry their own count file for exactly this reason (`data/expected/important-gates-count.ids` header: "Every tree that carries a registry carries the count that registry holds"). A single real-tree pin would be compared against a 8-row control tree's derived counts and fire there.

### Pattern 4: the falsifier needs a declared-empty pin, or the gate is red for all of Phase 26

**What:** `compared=<n>` is re-derived from `data/profiles/measurements/`, and `compared=0` is a refusal. In Phase 26 that directory does not exist (Phase 27 creates it), so an armed falsifier would print `compared=0` and refuse at Phase 26's own exit — while A9 requires the falsifier's row and stand-in pair to land *before* any variant runs.

**The resolution is the Phase 25 idiom, not a new one:** a second declared-state pin `data/expected/profile-measurements-open.ids` (`rows 0`, `until phase-27-first-measurement`) drives the dispatch exactly as `profile-dependents-open.ids` drives the ledger's. When the pin says `rows 0` the step prints `-- profile-dependents-prediction open compared=0 until=phase-27-first-measurement` and skips the comparison; when it says `rows N>0` the comparison runs and `compared=0` is a refusal. A measurement file present while the pin says 0 is refused (`profile-predictions-open-stale: rows (printed <n>, expected 0)`), so the pin cannot be used to silence a live directory. Phase 27 flips the pin in the same commit as its first measurement row — which is also the commit the ancestry proof is taken against.

### Pattern 5: ancestry is a phase-record probe, and the phase record can only carry half of it

**What:** the freeze's order is proved with `git merge-base --is-ancestor <freeze> <first-measurement>`, plus `git show --name-only <first-measurement>` containing no pinned path, plus every pinned sha recomputing at HEAD.

**Measured facts that force `review`, not `gate`:**
- the only live `merge-base` in the tree is `tools/hygiene.sh:313`, comparing a commit against a history-scan baseline — not an ancestry proof [VERIFIED: tools/hygiene.sh:313];
- `.github/workflows/gate.yml:17-19` checks out with `persist-credentials: false` and **no `fetch-depth`** (default 1); `grep -rn fetch-depth .github/` returns **0** — a gate limb would be red on every shallow clone [VERIFIED: .github/workflows/gate.yml:17-19].

**Consequence for this phase:** Phase 26 can prove `git merge-base --is-ancestor <freeze> HEAD` and the pin's freshness at HEAD, but `<first-measurement>` does not exist until Phase 27. The 26 record states the obligation with its exact command and names the missing half; Phase 27 appends the completed probe by appended note (I9/W9), never by editing 26's record. See §Open Questions Q1.

### Anti-patterns to avoid

- **A literal-key grep as the classifier.** It is wrong in both directions on this very set: false negatives (`power_on_fill.*` through the prefix branch) and false positives (`power_on_fill.stic` is "read" only by a refusal *message* at `cmake/IvsSticTable.cmake:693` [VERIFIED: cmake/IvsSticTable.cmake:693]).
- **A stored `class` cell.** It can contradict `applies`+`reason` with every limb green.
- **A gate-time re-run of the probe.** 70 local cpu-s; 59× the phase's line.
- **A class count printed as a literal.** `inert-gated=8` with nothing comparing it is F-05's defect, measured and named in `data/expected/important-gates-count.ids`'s own header.
- **A second registration for one mechanism.** The falsifier's pair is one mechanism with two cases; one registry row names the pair, two rows would be two registrations.
- **Predicting the decorative member.** `ivs_*_body_digest` moves on *every* accepted mutation (measured), so a prediction naming it is satisfied by anything.

## Implementation Notes

### Plan 26-01 — the two vocabularies, the `reason` append, the class derivation

**Files added**

| File | Content |
|---|---|
| `data/expected/profile-classes.ids` | 5 rows, `<word> <meaning>`: `inert-gated`, `inert-adjudicated`, `policy-refused`, `measurable`, `deferred` |
| `data/expected/profile-deferral.ids` | 4 rows, `<word> <meaning>`: `no-params-injection`, `no-capability-in-this-tree`, `policy-refused`, `owner-hard-stop` |
| `data/expected/profile-classes-count.ids` | `<token> <n>`: `rows`, `inert-gated`, `inert-adjudicated`, `policy-refused`, `measurable`, `deferred`, `predicted`, `measurable-floor`, `unknown-fields` (real-tree values below) |

**Files changed**

- `tools/check/profile-vocab.cmake` — two more `VOCAB_PAIRS`-shaped lists (`CLASS_PAIRS` 5, `DEF_PAIRS` 4), two more `pv_resolve` calls, two more count-pin tokens, and the value line becomes
  `class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3`.
  **`denotation` must stay computed from `APP_PAIRS`/`DIS_PAIRS` only** — its denominator is the stored `applicable-vocab` pin (`profile-vocab.cmake:194-202`), and `denotation=3/3` is TOOL-12's frozen exit token; feeding the two new vocabularies into it would move a completed requirement's token.
- `data/expected/profile-vocab-count.ids` — gains `class-vocab 5`, `deferral-vocab 4`.
- `tools/check/steps/profile.sh` — parse the two new tokens with the same `[ -n ]` guards and splice them **before** the three Phase 25 tokens (A-25-04's ordering rule: the frozen suffix never moves).
- `tools/check/schema/profile-dependents.txt` — append `reason` to the `keys` line and add `req reason STRING`. **W18.2's W9-shaped append: its own commit, before the 48 rows.**
- `tools/check/kinds/profile-dependents.cmake` — a `pd_reason_words` loader (the `pd_discharge_words` shape, `:80-106`), the per-row derivation, the per-row `field=<id> class=<word>` print, the five counters, the pin comparisons, `partition=<sum>/<pin rows>`, the `predicted = measurable` equality, the floor, and the inert-read tripwire.
- `tools/check/controls/_good/tree/` — the two new vocabulary files, the updated `profile-vocab-count.ids`, the updated schema, and `reason` on the toy ledger rows the toy tree carries (see P12).
- `data/expected/important-gates.ids` + count pin + the eleven toy registries and ten toy count files + the two toy requirement records — see 26-02, because the registry rows belong with the mechanisms they register.

**The derivation, stated exactly** (the kind must implement this and nothing more):

```
applies=generator-unread                       -> inert-adjudicated if discharge=review else inert-gated
applies=generator-read | core-read, reason=policy-refused        -> policy-refused
applies=generator-read | core-read, reason=<other deferral word> -> deferred
applies=generator-read | core-read, reason=none                  -> measurable
```

**New refusal tokens** (each needs a registered row — see 26-02):

| Token | Fires when |
|---|---|
| `profile-dependents-reason: <row>/<word>` | the `reason` cell is blank or a word in neither `profile-deferral.ids` nor `none` |
| `profile-classes-count-inventory-missing: <path>` | the count pin is absent or holds no row |
| `profile-classes-count-missing: <token>` | the pin names no such token |
| `profile-classes-count-stale: <token> (printed <p>, expected <e>)` | a derived figure disagrees with its pin |
| `profile-dependents-partition: <sum>/<n>` | the five counts do not sum to the pinned row count |
| `profile-dependents-measurable-floor: <n>/12` | `measurable` is below the pin's floor |
| `profile-dependents-class-unjoined: <classified>/<unknown-fields>` | `classified` ≠ the `profile` kind's `unknown-fields` (the independent denominator) |
| `profile-dependents-inert-read: <field>/<generator>:<line>` | a literal occurrence of an inert key appears in one of the four generators |
| `profile-dependents-inert-zero: <n>` | the inert set derived from the ledger is empty (a scan over zero keys is vacuous) |

**The inert-read tripwire — what it is and what it is not.** It is a text scan of the four generators for the six inert keys, and its honest claim is *"no generator names an inert field literally"* — a **tripwire, not the proof**. The proof is the probe (Pattern 1), which the gate cannot afford. State the residual in the phase record: a future prefix branch added for one of the six (the `power_on_fill` shape) would evade the tripwire. **Liveness guard:** `inert-keys=<k>` printed from the derived inert rows beside `inert-reads=0`, plus `profile-dependents-inert-zero` when `k=0`.

**Stand-ins (in-step cases, appended to `data/expected/profile-selftests.ids` and implemented in `profile_selftest_case`'s `case $_c in` block):**

| Case name | Mutation in the scratch tree | Token it must print |
|---|---|---|
| `classes-vocab-missing` | delete the `inert-adjudicated` row from the scratch `profile-classes.ids` | `-- FAIL profile-vocab-missing: inert-adjudicated` |
| `classes-count-stale` | change the scratch pin's `measurable` from its derived value | `-- FAIL profile-classes-count-stale: measurable (printed …` |
| `classes-reason-unknown` | set one row's `reason` to `because` | `-- FAIL profile-dependents-reason: …/because` |
| `classes-partition-short` | drop one row from the scratch ledger while leaving the pin's `rows` | `-- FAIL profile-dependents-partition: 47/48` |
| `classes-floor-short` | set five rows `deferred` with a legal reason | `-- FAIL profile-dependents-measurable-floor: 8/12` |
| `classes-inert-read` | copy `IvsMemmapTable.cmake` into the scratch `cmake/` with `mm_str(s "${doc}" "value" fields board_revision value)` appended to the prefix branch | `-- FAIL profile-dependents-inert-read: board_revision/IvsMemmapTable.cmake:<n>` |

**Proving each predicate before the plan commits it** (accept case + near-miss, on the real tree unless noted):

```sh
# vocabularies: 5 and 4 words, meanings pinned, counts pinned
cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake | tail -1
#   ACCEPT: class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3   (6 ms)
#   NEAR-MISS: append "extra fourth-word meaning" to profile-classes.ids ->
#     -- FAIL profile-vocab-pair: extra   and   -- FAIL profile-vocab-count-stale: class-vocab (printed 6, expected 5)
# reason is a required key: a row without it is <kind>-missing, not a blank
#   NEAR-MISS: delete one row's reason in a scratch ledger -> -- FAIL profile-dependents-missing: …
```

**Cost:** two extra `pv_resolve` parses and one extra `-D`-driven script run ≈ **0.01 hosted**; the kind's derivation is in-memory over 48 rows ≈ 0. The two-new-vocabulary file reads are cached in GLOBAL properties.

### Plan 26-02 — the 48 rows, the A8 freeze, the registry rows, the toy mirrors

**Files added / changed**

| File | Change |
|---|---|
| `data/profile-dependents.json` | 48 rows, one per field id: `id`=field id, `field`=field id, `applies`, `discharge`, `reason`, `evidence`, `observable` (optional), `note` |
| `data/expected/profile-dependents.ids` | the 48 ids replace the `#allow-empty:` body (A-25-05's promise) |
| `data/expected/profile-dependents-open.ids` | `rows 48`, `until` line removed, same commit as the ledger |
| `data/expected/profile-classes-count.ids` | the real numbers (below) |
| `data/expected/important-gates.ids` | 6–9 `mutant` rows appended at the **END** (P8) |
| `data/expected/important-gates-count.ids` | `gates`/`lines` recomputed from the file |
| 11 toy registries, 10 toy count files, 2 toy requirement records, `_good` tree | `TOOL-13` becomes an accepted requirement; each toy registry gains one row, each count file `+1 gates +1 lines`, each requirement record gains the traceability line |
| `.planning/REQUIREMENTS.md` | TOOL-13 traceability → `Complete` **in the same commit** as the registry rows (else `important-gates-unknown-id`) |
| `.planning/REQUIREMENTS.md` | the TOOL-13 **amendment note** (appended, its own commit, per CONTEXT) |

**The 48 rows' content** (this is the phase's real work; every cell is measured, not asserted):

- `applies` — `generator-read` for 13 + 29, `generator-unread` for 6 (the probe's outcome, not a grep).
- `reason` — `policy-refused` for the 13; `none` for the 29 and for the 6.
- `discharge` — `gate` for the 13 and the 5 `inert-gated`; `review` for `aliases` (its pointer is this phase's record + the dated adjudication line).
- `evidence` — for the 13, `<path>:<line> value=<token>` read off the generator (below); for the 6, `not-applicable: generator-unread` **plus** the probe outcome in `note`; for the 29, the moved member(s) and the alternate value.
- `observable` — for the 29, the member name (never a frame, pixel or path; W18.1's refusal is already live).

**The 13 `policy-refused` pointers** (read this session, each verified by a refusal run):

| Field | Pointer | Value token on the line |
|---|---|---|
| `power_on_fill.ram` / `.gram` / `.psg` / `.stic` | `cmake/IvsMemmapTable.cmake:287` (branch at `:280`) | `zero` |
| `psg.mirrors` | `cmake/IvsPsgTable.cmake:221` | `none` |
| `input.port_output_read` | `cmake/IvsPsgTable.cmake:239` | `latch` |
| `psg.counter_model` | `cmake/IvsPsgTable.cmake:294` | `down-reload` |
| `psg.reset` | `cmake/IvsPsgTable.cmake:406` (the member mutated: `envelope`) | `held-0` |
| `psg.clock_phase_ticks` | `cmake/IvsPsgTable.cmake:481` | `0` |
| `stic.late_grant` | `cmake/IvsSticTable.cmake:374` | `fetch-at-schedule` |
| `stic.access_gating_when_off` | `cmake/IvsSticTable.cmake:375` | `apply` |
| `video.display_off_fill` | `cmake/IvsSticTable.cmake:384` | `border` |
| `video.last_card_column_drop` | `cmake/IvsSticTable.cmake:385` | `right` |

The `profile-dependents-policy` limb checks that the cited line **exists**, matches `\b(mm_fail|pt_fail|st_fail|ct_fail)\s*\(` or `st_policy\(`, and contains the row's value token. That is what makes "a row cannot assert a refusal that no line performs" true, and it is cheap (`file(READ)` + `list(GET)`).

**`aliases`' 14 hits — the enumeration and its command.** The count is reproducible only as two named families:

```sh
grep -rn 'stic\.alias' data/expected/ | wc -l            # 12: 9 test ids in tests/stic.ids:13-20,
                                                        #     2 fault prefixes in faults/stic.ids:16,19,
                                                        #     1 field id in profile-fields.ids:116
grep -n 'aliases' tools/check/schema/cp1610-row.txt      #  2: :13 (the keys line), :16 (req aliases ARRAY)
```
Total **14**. A single-pattern grep cannot produce 14 — see P2. The row's evidence carries all 14 with their family (`stic-alias` ×12, `cp1610-opcode-aliases` ×2) and the two commands.

**The real `profile-classes-count.ids` values** (derived, then pinned; recompute at the plan's start commit):

```
rows 48
inert-gated 5
inert-adjudicated 1
policy-refused 13
measurable 29
deferred 0
predicted 29
measurable-floor 12
unknown-fields 48
```

`5 + 1 + 13 + 29 + 0 = 48` → `partition=48/48`. `deferred 0` is the honest measured outcome (all 29 are movable); see §Open Questions Q4 for what it does to EV-10's `deferred-named`.

**The independent denominator.** `classified` (kind) vs `unknown-fields` (the `profile` kind, from `data/profiles/intv-2609-ntsc-family-p1.json`'s tags, `kinds/profile.cmake:15-17`) are compared in `steps/profile.sh` over the two spliced figures — two counters from two files, which is the milestone's rule ("a ratio's denominator comes from a different source than its numerator").

**Registry rows.** Recommended: **4 rows under the existing `profile-dependents` name** (`classes-inert-read`, `classes-policy`, `classes-partition`, `classes-floor`) and **4 rows under one new name `profile-predictions`** (26-03). Arithmetic: `gates 165 → 166`, `lines 446 → 454`. The alternative — all 8 under `profile-dependents` — keeps `gates 165` and costs the same lines; the truthful-name argument (F-08's defect class: a name that covers another mechanism's refusals) favours one new name. **I13's `167/449` is unreachable on `lines` by 5 and the close records the deviation** (25-CONTEXT pre-authorises it; `167` is reachable exactly if two new names are minted).

**Stand-ins:** the six in-step cases above plus `classes-policy` (`policy-pointer-missing`: a row whose evidence cites `cmake/IvsPsgTable.cmake:9999`).

**Proving the ledger before committing it:**

```sh
# ACCEPT: 48 rows, ids match, partition closes, every count equals its pin
ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/profile.sh | tail -1
#   -- profile pass records=155 fields=155 unknown-fields=48 … class-vocab=5 deferral-vocab=4
#      field=<id> class=<word> ×48  classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13
#      measurable=29 deferred=0 predicted=29 partition=48/48 … applicable-vocab=3 discharge-vocab=3 denotation=3/3
# NEAR-MISS 1: delete one row from the ledger and leave the pin -> profile-dependents-partition: 47/48
# NEAR-MISS 2: set one measurable row's reason to no-params-injection -> deferred grows, measurable falls,
#              partition still 48/48 but measurable=28 ≠ pin 29 -> profile-classes-count-stale: measurable
# NEAR-MISS 3: point a policy row at a line with no refusal call -> profile-dependents-policy: <row>/<ptr>
# NEAR-MISS 4: append a literal read of board_revision to a copy of the memmap generator -> inert-read
```

**Cost:** the 48 rows are data (0); the derivation and the scan are in-memory (≈0); 6–9 in-step cases × 0.05 = **0.30–0.45**; 6–9 registry rows × 0.005 ≈ 0.04. Plan charge ≈ **0.5**, inside the 1.18 line with room for 26-03.

### Plan 26-03 — the prediction freeze (A9)

**Files added**

| File | Count | Shape |
|---|---|---|
| `data/profiles/predictions/<field>.json` | **29** | `field`, `variant_value`, `generated_member` (list of `<include> <member>` pairs), `observable`, `observable_expected`, `dependents` (list of ids **or** the token `none-predicted`) |
| `data/expected/profile-predictions.ids` | 29 pin lines + header | `<path> <sha256>`, recomputed with `cmake -E sha256sum`; `# freeze-commit=<sha>` written in a follow-up commit |
| `data/expected/profile-measurements-open.ids` | 1 | `rows 0` / `until phase-27-first-measurement` (Pattern 4) |
| `tools/check/profile-predictions.cmake` | 1 | the pin limb: required set = the ledger's `measurable` rows; `-missing` / `-stale` / `-extra` |

**Files changed**

- `tools/check/steps/profile.sh` — dispatch the pin limb and the falsifier; add the two falsifier cases; add the `predictions=` stat and the `compared=`/`differed=` figures.
- `data/expected/profile-selftests.ids` — the case names (7 → 15ish).
- `data/expected/important-gates.ids` + count pin + the 11 toy registries + 10 toy count files — the four `profile-predictions` rows.

**The prediction content, from the probe** (this table is what plan 26-03 transcribes; every member name below was read out of a generated include this session):

| Field | Alternate | Include | Member(s) that move |
|---|---|---|---|
| `stic.bus.count` | 12 | `ivs_stic_params.inc` | `.bus_count` |
| `stic.access_strobe_ticks` | 1 | `ivs_stic_params.inc` | `.access_strobe_ticks` |
| `stic.frame_phase_ticks` | 1 | `ivs_stic_params.inc` | `.frame_phase_ticks` |
| `stic.bus.first_start_cpu_cycles` | 3792 | `ivs_stic_params.inc` | `.bus_first_start_cycles`, `.bus_first_start_ticks` |
| `stic.bus.fetch_offset_cpu_cycles` | 58 | `ivs_stic_params.inc` | `.bus_fetch_offset_cycles`, `.bus_fetch_offset_ticks` |
| `stic.power_on` | `display_latch` 0→1 | `ivs_stic_params.inc` | `.power_on_display_latch` (and `.power_on_mode` unchanged) |
| `stic.display_latch_cleared_each_frame` | 0 | `ivs_stic_params.inc` | `.display_latch_cleared_each_frame` |
| `bus.line_sample_lag_cpu_cycles` | 2 | `ivs_stic_params.inc` | `.line_sample_lag_cycles`, `.line_sample_lag_ticks` |
| `video.border_ext_strip` | `cols` 9 | `ivs_stic_params.inc` | `.video_border_ext_cols` |
| `video.border_follows_delay` | 1 | `ivs_stic_params.inc` | `.video_border_follows_delay` **and** `.video_delay_exposed_fill` |
| `video.delay_exposed_fill` | 1 | `ivs_stic_params.inc` | `.video_delay_exposed_fill` |
| `video.delay_mob_in_exposed` | 1 | `ivs_stic_params.inc` | `.video_delay_mob_in_exposed` |
| `video.mob_line_sample` | 1 | `ivs_stic_params.inc` | `.video_mob_line_sample` |
| `video.mob_prio_hides` | 1 | `ivs_stic_params.inc` | `.video_mob_prio_hides` |
| `video.collision_display_off` | 1 | `ivs_stic_params.inc` | `.video_collision_display_off` |
| `video.collision_x0_interacts` | 1 | `ivs_stic_params.inc` | `.video_collision_x0_interacts` |
| `video.collision_border_bit` | 0 | `ivs_stic_params.inc` | `.video_collision_border_bit` |
| `video.collision_offscreen` | 0 | `ivs_stic_params.inc` | `.video_collision_offscreen` |
| `psg.write_strobe_ticks` | 1 | `ivs_psg_params.inc` | `.write_strobe_ticks` |
| `psg.period_zero.noise` | 31 | `ivs_psg_params.inc` | `.period_zero_noise` |
| `psg.noise.lfsr` | `seed` `$00002` | `ivs_psg_params.inc` | `.noise_seed` |
| `psg.mixer.port_dir_bits` | `output` 0 | `ivs_psg_params.inc` | the `output` word of the port-dir row |
| `cpu.interrupt_accept_clears_intff` | 0 | `ivs_profiles.inc` | the registry row's intff word |
| `memmap.cart_span` | `lo` `$4100` | `ivs_profiles.inc` | the span row + `_Static_assert(… CART_WORDS …)` |
| `memmap.undriven_read` | `$0000` | `ivs_profiles.inc` | the device row + the granule tables |
| `memmap.device.psg8` | `fill` `$00FF` | `ivs_profiles.inc` | the psg8 device record |
| `memmap.device.ram8` | `fill` `$00FF` | `ivs_profiles.inc` | the ram8 device record |
| `memmap.device.stic14` | `fill` `$0000` | `ivs_profiles.inc` | the stic14 device record |
| `memmap.device.stub` | `fill` `$0000` | `ivs_profiles.inc` | the stub device record |

**A `generated_member` may not be** `ivs_*_body_digest` (moves on any accepted mutation — measured) nor `IVS_*_PROFILE_COUNT` (moves with the profile set, not the field). Refuse both: `profile-predictions-decorative: <field>/<member>`.

**The pin limb, in the `sources-ledger.cmake` shape:**

```sh
# ACCEPT: 29 required paths, 29 pin lines, 29 matching digests
cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-predictions.cmake | tail -1
#   predictions=29/29
# NEAR-MISS 1 (stale): edit one prediction without re-pinning -> profile-predictions-stale: data/profiles/predictions/<field>.json
# NEAR-MISS 2 (missing): delete one prediction file            -> profile-predictions-missing: <field> (no pin line)
# NEAR-MISS 3 (extra):  pin a file for a non-measurable field  -> profile-predictions-extra: data/profiles/predictions/<field>.json
```

**The falsifier** — `profile-dependents-prediction`, three printed figures:

| Figure | Read from | Refusal |
|---|---|---|
| `compared=<n>` | `data/profiles/measurements/` (re-derived, one directory read that stats before it opens — W21's idiom already in `sources-ledger.cmake`) | `profile-dependents-compared-zero: <n>` when the open pin says rows>0 and n=0 |
| `differed=<k>` | the comparison | **never** a refusal — legal both ways |
| `prediction-missing: <field>/<id>` / `prediction-extra: <field>/<id>` | a whole-result-line diff | printed per row, counted into `differed` |

**Stand-in pair (in-step, two cases, one registry row naming the first):**

| Case | Constructed prediction vs constructed measurement | Must print |
|---|---|---|
| `predictions-differ-zero` | predicts `X`, measures `X` | `differed=0` and **no** `prediction-` line |
| `predictions-differ-one` | predicts `X`, measures `X`+`Y` | `differed=1` **and** `prediction-missing: <field>/Y` |

A third case (`predictions-extra`) proves the other direction (`prediction-extra: <field>/X`). A falsifier with only the zero case is refused at plan review (W19).

**Ancestry, as the phase record states it:**

```sh
F26=$(git rev-parse <freeze-commit>)          # the A9 commit; named in profile-predictions.ids' follow-up
git merge-base --is-ancestor "$F26" HEAD; echo "freeze-is-ancestor-of-head rc=$?"     # 0 at Phase 26's close
git log -1 --format=%H -- data/profiles/predictions/                                   # == F26 (no later edit)
# The measurement half — M27a — does not exist yet. The 26 record names the obligation:
#   git merge-base --is-ancestor "$F26" "$M27a"
#   git show --name-only "$M27a" | grep -F -f <(awk '!/^#/ && NF {print $1}' data/expected/profile-predictions.ids)   # empty
# and Phase 27 appends the completed probe by appended note.
```

**Cost:** 29 × `cmake -E sha256sum` = **0.13 s measured** (4.6 ms each); the directory read and the diff are in-memory; 4 in-step cases = 0.20; 4 registry rows ≈ 0.02. Plan charge ≈ **0.35**. Phase total ≈ 0.9 measured against the 1.18 line and the 1.295 hard line — no lever.

## Don't Hand-Roll

| Problem | Don't build | Use instead | Why |
|---|---|---|---|
| classifying a field | a per-field grep, a per-field control, a per-field script | one probe run + one ledger row per field | 48 controls is 14.9 hosted cpu-s (R11) and a grep is measurably wrong both ways |
| reading a JSON record | a shell/awk JSON parser | `string(JSON …)` in the kind, `json_members`/`json_type` from `lib.cmake` | already committed, already handles nesting (the `pd_digest_walk` precedent) |
| pinning a file | a sha typed into a comment | `cmake -E sha256sum` + `<path> <sha256>` + `-stale` | the committed freeze idiom; a comment cannot fail |
| deciding whether the kind runs | `if(EXISTS record)` | a declared-state pin read by the step | a zero-row collection is refused by `records.cmake:265-270`; existence is not state |
| proving order | a new gate-time `merge-base` limb | a phase-record probe, `review`-discharged | depth-1 clones (measured 0 `fetch-depth`) make a gate limb red on its own evidence |
| counting | a printed literal | `gate_incr` + `gate_stat` + a `<token> <n>` pin | F-05's defect is a number nothing compares |
| a scratch tree for a case | a new control directory | `profile_selftest_case` + `run_bounded 20` | 0.05 vs 0.31, and 3 controls must remain for 27 and 29 |
| the "did the value reach the table" question | a new generator | the four committed generators run with `-DROOT`/`-DOUT` | they are pure functions of the profile files (`cmake/IvsMemmapTable.cmake:3-6`) |

**Key insight:** every mechanism this phase needs already exists once in the tree. The phase's only new capability is *deriving a class* — and that is arithmetic over two cells, not a new instrument.

## Common Pitfalls

### P1 — the prefix branch: a literal-key grep calls three refused fields "unread"
`cmake/IvsMemmapTable.cmake:280` matches `^power_on_fill[.]` and reads the value at `:285`, refusing anything but `zero` at `:287`. The literal key `power_on_fill.ram` appears **nowhere** in the four generators, so a literal-key grep classifies all four as unread — while the value is read and refused. The mirror-image error exists too: `power_on_fill.stic` *is* "found" by a literal grep, but only in a refusal **message** at `cmake/IvsSticTable.cmake:693` ("the register fill is power_on_fill.stic"), which reads nothing.
**Avoid:** the class comes from the probe. **Warning sign:** any row whose `applies=generator-unread` also has a `policy-refused` sibling in the same family.

### P2 — three greps, three answers, and the third one is directional
Measured this session over the same 48 fields and the same four generator files:

```
literal key path present   ->  39 read /  9 unread
leaf name present          ->  43 read /  5 unread
key on a line with a read call (mm_|st_|psg_|ctl_)  ->  26 read / 22 unread
```
The first two reproduce the context's figures exactly. The third's **22 is the unread count**, not the read count — the context's "read-macro scan 22" is ambiguous about direction. Whichever way it is read, the three scans disagree on ≥4 fields, and `cartridge.slots` flips between the literal and the leaf scan.
**Avoid:** never print a count without the command that produced it (the `aliases` row is the same defect: 14 is reproducible only as two named greps). **Warning sign:** a row whose evidence says "N hits" and no command.

### P3 — a ±1 alternate proves the range, not the policy
My first pass used one alternate per field (`+1`, or `-alt` on a string) and produced **27 refusals** — but only **13** are closed-set refusals. The other 14 are range, relation or format refusals: `stic.bus.count 13→14` fails `first_start + (count-1) × pitch + hold must not exceed the frame` (`cmake/IvsSticTable.cmake:344`), `video.collision_border_bit 2` is "above 1", `memmap.device.psg8` fails "rmask does not hold exactly the low 9 bits", `memmap.cart_span` fails "$XXXX hex word".
**Avoid:** the probe's alternate must be legal under every range and relation the generator enforces and differ only in the closed-set choice — `stic.bus.count 13→12` is the model (accepted, moves `.bus_count`). **Warning sign:** a `policy-refused` row whose cited message is not of the form "is not '<literal>'" / "only … is implemented".

### P4 — the body digest moves with any row change, so "moved" must be a member line
`ivs_stic_params.inc:52` is `static const uint8_t ivs_stic_body_digest[IVS_STIC_PROFILE_COUNT][32]`, the SHA-256 of the table text one profile adds. Measured on `stic.bus.count 13→12`: **exactly two lines differ** — `.bus_count = 12u, .bus_rows = 12u,` and the digest row. Every accepted mutation changes the digest, so a prediction naming the digest is satisfied by *any* field, and a file-level "it changed" tells you nothing about which member moved. The diff line can also carry unchanged members: `stic.frame_phase_ticks 0→1` rewrites the whole `.ticks_per_cpu_cycle … .frame_phase_ticks` line.
**Avoid:** extract the designated-initializer member(s) that changed, per member, and refuse `ivs_*_body_digest` / `IVS_*_PROFILE_COUNT` as `generated_member` values (`profile-predictions-decorative`). **Warning sign:** a prediction whose `generated_member` is a digest or a count macro; a `differed=0` on every field.

### P5 — `records.cmake` refuses a zero-row collection, so the ledger cannot open empty
`tools/check/records.cmake:265-270` [VERIFIED: tools/check/records.cmake:265-270]:

```cmake
  string(JSON n LENGTH "${DOC}" ${COLL_KEY})
  if(n EQUAL 0)
    gate_fail(${KIND}-empty "${COLL_KEY}")
```
Phase 25 answered this with `profile-dependents-open.ids` and a pin-driven dispatch; Phase 26 must flip that pin **in the same commit** as the 48 rows, and must give the falsifier the same treatment (Pattern 4) or the gate is red for the whole phase.
**Warning sign:** `profile-dependents open rows=0` still printing after the ledger lands.

### P6 — a class count printed without a pin is F-05's defect
`data/expected/important-gates-count.ids`' own header records the measurement: "`gates` and `lines` were printed … and compared to NOTHING, so deleting one `VID-09` registry row left `-- important-gates pass gates=156 lines=429` at rc 0". A `partition=48/48` computed as `sum/list(LENGTH rows)` is the same defect: a 47-row ledger prints `47/47` and passes.
**Avoid:** the partition's denominator is a **stored pin** (`rows 48`), and the join's denominator is the `profile` kind's `unknown-fields`. **Warning sign:** `partition=n/n` where both `n` come from the same list.

### P7 — a depth-1 clone makes a gate-time ancestry limb red on its own evidence
`grep -rn fetch-depth .github/` → **0**; `gate.yml` checks out with no `fetch-depth` (default 1). `merge-base --is-ancestor` against a commit outside the shallow window exits non-zero, and a squash-merge destroys the ancestry outright. The one live `merge-base` (`tools/hygiene.sh:313`) is a history-scan baseline, not a phase proof.
**Avoid:** `review`-discharge the ancestry (W19's split) with the exact probe in the phase record. **Warning sign:** a plan proposing `enum-ancestry` as a new gate limb.

### P8 — the toy mirrors carry absolute EXPECT line numbers
`tools/check/controls/important-gates-bad-req-phase5/EXPECT:1` is `FAIL important-gates-unknown-id: line 19`; `…-phase6/EXPECT:1` is `… line 24`. Inserting a registry row above line 19 moves the doctored line and the control reads `control-token-missing`.
**Avoid:** append every Phase 26 registry row at the **END** of `data/expected/important-gates.ids` (Phase 25-04 did exactly this and said so). **Warning sign:** a diff hunk in the middle of the registry.

### P9 — the two-control budget, and why every Phase 26 stand-in is in-step
`controls=420` measured now; I13's end state is `423`; Phase 25 spent 2 of the 5. That leaves **3** for phases 27 and 29. An in-step case costs **0.05** against a control's **0.31**, and Phase 25 proved the harness can carry a deletion proof (7 cases today, `run_bounded 20`).
**Avoid:** a control directory for any Phase 26 refusal. **Warning sign:** a plan whose file list contains `tools/check/controls/<new>/`.

### P10 — `run-controls.sh` matches EXPECT by containment, so an extra failure is invisible
`tools/check/run-controls.sh:222-247` asserts only that **every** EXPECT line occurs and **no** FORBID line occurs; an additional `-- FAIL` token in a control tree is not a finding. Adding a limb to a shared kind can therefore redden a Phase 25 control silently.
**Avoid:** when a limb lands in `kinds/profile-dependents.cmake`, add the corresponding FORBID lines to the two profile controls, and run them (`CHECK=profile`) before committing. **Warning sign:** `control ok profile-dependents-rights` with a new `-- FAIL` line in its log.

### P11 — the Phase 25 control overlay's 8 fixture rows are not fields of the toy profile
`tools/check/controls/profile-dependents-rights/overlay/data/profile-dependents.json` holds 8 rows whose `field` values are `cpu.part`, `cpu.speed`, … while the toy profile (`tools/check/controls/_good/tree/data/profiles/intv-2609-ntsc-family-p1.json`) has 6 fields and **2** unknown-tagged (`board_revision`, `psg.regmap`). Its open pin is `rows 8`. Any Phase 26 limb that joins `classified` to `unknown-fields` fires there (`8 ≠ 2`), and its EXPECT would not notice (P10).
**Avoid:** re-base that overlay onto the toy profile's own unknown fields (extend the toy profile to 8 unknown-tagged fields and its `profile-fields.ids` to match), or declare the join's state per tree. See §Open Questions Q3. **Warning sign:** `_good/profile` green while `CHECK=profile` on that control prints `profile-dependents-class-unjoined`.

### P12 — `req reason` breaks every existing ledger overlay in one commit
The schema is shared. `req reason STRING` makes all 8 rows of the rights overlay `<kind>-missing` until they gain the key, and the `_good` tree's ledger (absent) and the vocab-discharge overlay's (zero rows) must stay consistent with their own pins.
**Avoid:** land the schema append, the two overlays and the `_good` mirrors in the **same commit** as the schema (26-01), then run `CHECK=profile` on both controls and `_good/profile` before the 48 rows land (26-02). **Warning sign:** a commit that touches `tools/check/schema/profile-dependents.txt` alone.

### P13 — `denotation=3/3` is a frozen exit token, not a computed figure to extend
`profile-vocab.cmake:194-202` computes `den_n`/`den_d` from `app_pinned`/`dis_pinned` and the **stored `applicable-vocab` pin**. Feeding the two new vocabularies into the same minimum would print `denotation=5/5` or `4/4` and move TOOL-12's frozen token on a completed requirement.
**Avoid:** the new vocabularies get per-word refusals (`profile-vocab-pair`, `-denotation`, `-missing`) and their own count tokens; `denotation` stays `3/3`. **Warning sign:** a diff to `den_n`/`den_d`.

### P14 — the probe's cost is the reason it is not a gate limb
Measured: 0.68 s for the four generators on a clean one-profile root; ~0.9 s per field; 42 s for all 48 with one alternate; ~70 s across the three passes I ran. At the hosted≈local ratio the scoping pass used (1.97 s local ↔ 1.81 hosted), a gate-time probe is ~70 hosted cpu-s — 59× the phase's 1.18 line.
**Avoid:** run it once, local, in 26-02; record the commands and the output; delete the scratch root. **Warning sign:** a plan that puts `cmake -DROOT=… -P cmake/Ivs*Table.cmake` inside a gate step.

### P15 — `data/profiles/predictions/` is invisible to every profile reader, verified
All four readers glob non-recursively or match a single path segment: `core/CMakeLists.txt:55` `file(GLOB IVS_PROFILE_FILES CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/data/profiles/*.json")`; `cmake/IvsMemmapTable.cmake:207`, `cmake/IvsPsgTable.cmake:198`, `cmake/IvsPsgProfileProbe.cmake:24`, `cmake/IvsVideoFrames.cmake:315`; `tools/check/input.cmake:226` `if(NOT p MATCHES "^data/profiles/[^/]+[.]json$" …) continue()`; `tools/check/memmap.cmake:146`. A prediction path in `FILELIST` is skipped, not refused.
**Avoid:** do not "protect" the directory with a new rule — the non-recursive glob is the protection and it is already measured. **Warning sign:** a plan that adds `data/profiles/predictions/` to a schema or an inventory that the profile kind reads.

## Validation Architecture

Test framework: the gate itself (`sh tools/gate.sh`, `dash tools/gate.sh`, `cmp`), plus the control runner and the in-step selftest harness. No new framework, no new step (`steps=38`).

Provenance note: `[VERIFIED: path:line]` means the file was opened this session and the quoted text is verbatim; `[CITED: record]` means a committed record states it and it was not re-derived; `[ASSUMED]` marks the three items in §Sources' tertiary block.

### Phase requirements → test map

| # | Acceptance criterion | Mechanism | Liveness guard | Stand-in | Count read from | Discharge |
|---|---|---|---|---|---|---|
| V1 | 5-word class vocabulary + 4-word deferral vocabulary, meanings pinned | `profile-vocab.cmake` `pv_resolve` | `class-vocab=5 deferral-vocab=4` are **file row counts**, and `denotation=3/3`'s denominator is a stored pin | `classes-vocab-missing`, `vocab-count-*` (existing) | `data/expected/profile-classes.ids`, `profile-deferral.ids`, `profile-vocab-count.ids` | gate |
| V2 | every row's class is derived from `applies`+`reason` | kind `hook_finish` | per-row `field=<id> class=<word>` printed ×48; `inert-keys=6` | `classes-reason-unknown`, `classes-partition-short` | `data/profile-dependents.json` | gate |
| V3 | `partition=48/48` arithmetically | kind counters vs the pin's `rows` | denominator is the **stored pin**, not `list(LENGTH)`; `classified` joined to the `profile` kind's `unknown-fields` | `classes-partition-short` | `data/expected/profile-classes-count.ids` | gate |
| V4 | `measurable >= 12` | kind counter vs the pin's floor | the floor's derivation (13 `*.default-pinned.*` ids, 12 pinning a field) is stated in the phase record | `classes-floor-short` | `profile-classes-count.ids` | gate |
| V5 | inertness is a measurement, and the 6 inert keys are unread | the probe (26-02) + the inert-read tripwire | `inert-keys=6` derived from the ledger beside `inert-reads=0`; `profile-dependents-inert-zero` when 0 | `classes-inert-read` (a copied generator with one read added) | ledger's inert rows | gate (tripwire) + **review** (the probe) |
| V6 | each `policy-refused` row names a value and a line that refuses it | `profile-dependents-policy` | 13/13 rows resolved; the cited line must match a refusal call and hold the value token | `classes-policy` (pointer to a line that does not exist) | ledger evidence cells | gate |
| V7 | `aliases` is `inert-adjudicated` with 14 hits enumerated | the row's evidence + a `review` pointer | the row's discharge is `review` and its pointer resolves (Phase 25's `profile-discharge-review-missing`) | none needed (a data row) | the row + `data/expected/tests/stic.ids`, `faults/stic.ids`, `tools/check/schema/cp1610-row.txt` | **review** |
| V8 | one prediction per measurable field, sha256-pinned | `profile-predictions.cmake` (`-missing`/`-stale`/`-extra`) | `predictions=29/29` — numerator = matched digests, denominator = the ledger's `measurable` rows | `predictions-stale`, `predictions-missing`, `predictions-extra` | `data/expected/profile-predictions.ids` | gate |
| V9 | the prediction precedes the run | `git merge-base --is-ancestor` + the pinned-path diff | the probe is printed with its output in the phase record | — | `git` history | **review** (W19) |
| V10 | the falsifier reports both directions | `profile-dependents-prediction` | `compared` re-derived from `data/profiles/measurements/`, refused at 0 when the open pin says rows>0 | `predictions-differ-zero`, `predictions-differ-one`, `predictions-extra` | `profile-measurements-open.ids` + `data/profiles/measurements/` | gate |
| V11 | the falsifier's registry row and pair exist before any variant runs | the registry + the inventory | `gates`/`lines` recomputed from the file; the row's id is a `profile-selftests.ids` case | the pair itself | `data/expected/important-gates.ids` + its count pin | gate |
| V12 | nothing else moves | `git diff --name-only` limb + the invariants | `fields=155 unknown-fields=48 steps=38 controls=420 faults=238 goldens=29 handoffs=9 prefix-files=11` each from its own file | — | each named file | gate |
| V13 | the container gate ran (W16) | `sh tools/gate-linux.sh`, log copied first | `grep -q '^gate: PASS' build/gate-linux.log` | — | `build/gate-linux.log` | gate, or a recorded `not run: <reason>` |

### Sampling rate
- **Per task commit:** `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/profile.sh | tail -1` (≈0.02 s) + `cmake -P tools/check/profile-vocab.cmake` + `cmake -P tools/check/profile-predictions.cmake`.
- **Per plan close:** `sh tools/gate.sh` and `dash tools/gate.sh` sequentially, `cmp`-identical (lesson 33).
- **Phase gate:** the full gate + the container gate + the hygiene limbs + `git status --porcelain` empty.

### Wave 0 gaps (before the first mechanism lands)
- [ ] `data/expected/profile-classes.ids` and `profile-deferral.ids` (V1)
- [ ] `data/expected/profile-classes-count.ids` with the real numbers (V3/V4)
- [ ] the `reason` schema append + `reason` on the rights overlay's 8 rows + the `_good` mirrors (V2, P12)
- [ ] `data/expected/profile-measurements-open.ids` (V10)
- [ ] `data/profiles/predictions/` (V8) — created by its first file, never empty
- [ ] 13–15 in-step case names appended to `data/expected/profile-selftests.ids` (7 → ~20)

## Environment Availability

| Dependency | Required by | Available | Version | Fallback |
|---|---|---|---|---|
| cmake | every limb, the four generators, `-E sha256sum` | ✓ | 4.4.3 | — |
| git | the ancestry probe (review), the freeze-commit line | ✓ | 2.41.0 | — |
| `sh` / `dash` | both gate shells, the step, the in-step harness | ✓ | both present | — |
| docker | W16's container gate | ✓ (`docker info` rc=0) | — | `not run: <reason>` recorded as a debt row, never a pass |
| `timeout(1)` | — | ✗ (not macOS base) | — | the committed `run_bounded`/`rb_wd` watchdog (`steps/profile.sh`) |
| `perl` | the bounded FIFO reproduction only (Phase 25's) | ✓ | — | not needed here |

**Missing with fallback:** `timeout(1)` — use `run_bounded`. **Missing with no fallback:** none.

## Open Questions

**Q1 — whose record carries the completed ancestry probe?**
What we know: `git merge-base --is-ancestor <freeze> HEAD` is provable at Phase 26's close; `<first-measurement>` (`M27a`) does not exist until Phase 27, and a depth-1 clone cannot run it at all. What is unclear: whether the 26 record states an obligation and Phase 27 appends, or 27's record owns the whole probe with 26's record only naming the freeze sha. **Settles it:** the plan naming one of the two in 26-03's task text; the phase record then carries the half it can run, with the output pasted, and names the file that will carry the other half. Recommended: 26 states the obligation with the exact three commands; 27 appends the completed probe.

**Q2 — how many of the 29 can carry a credible `dependents` prediction?**
What we know: all 29 are movable in the *generated table* (verified). Axis C's `dependents` is a different question — a closed set of test ids whose assertion must move under the variant. What is unclear: how many of the 29 have an existing id that names their observable (the `video.*.default-pinned.*` family covers ~10; the `stic.*` and `psg.*` families may not name the moved member at all). **Settles it:** writing the 29 and checking each id against `data/expected/tests/*.ids` and `data/expected/faults/*.ids` before the freeze. A field with no credible prediction is re-classed `deferred` **before** the freeze (W19.2) — which is the only honest route to `deferred > 0`, and it moves `measurable`, `predicted` and the class counts together in the same commit.

**Q3 — the toy-tree fork: re-base the rights overlay, or declare the join's state per tree?**
What we know: that overlay's 8 rows name fields the toy profile does not have (P11), and `run-controls.sh` will not report an extra failure (P10). What is unclear: whether extending the toy profile to 8 unknown-tagged fields disturbs other toy checks (its `profile-fields.ids` must move to match; nothing pins its `fields=` figure — verified). **Settles it:** run `CHECK=profile` on the control and `_good/profile` after the schema append; if the toy profile edit is clean, take it (the join then holds in every tree that dispatches the kind, with no switch); if not, the join's state is declared in the open pin and the reason recorded.

**Q4 — is `deferred=0` the honest outcome, and what does it do to EV-10?**
What we know: all 29 movable fields move under a legal alternate, so nothing is deferred *for lack of a generator*; the deferral vocabulary would then be committed with no row citing three of its four words. What is unclear: whether Q2's axis-C work defers some fields, and — if it does not — whether Phase 29 can print `deferred-named=0` honestly (it can: the list is empty because the probe found every field movable) or whether a `deferred` row is owed for a field whose observable needs the params-injection seam R9 refuses. **Settles it:** the freeze; if `deferred=0`, the phase record says so in one sentence and Phase 29's close repeats it rather than implying the vocabulary was used.

**Q5 — the registry delta against I13's `167/449`.**
What we know: 6–9 rows are owed; `lines 446 → 452/454`; `gates 165 → 166` with one new name. What is unclear: nothing material — I13's `449` cannot hold with 6 rows and the close records the deviation (pre-authorised by 25-CONTEXT). **Settles it:** the plan's own recomputation at its start commit, with the `awk` command beside it, and one line in the close.

**Q6 — is `psg.reset` one row or six?**
What we know: it is an object with six closed-set members, each with its own refusing line (`cmake/IvsPsgTable.cmake:390,394,398,402,406` and the `registers`/`tone_output` pair). What is unclear: whether the ledger's one-row-per-field rule should carry the object as one row (with the mutated member named in `evidence`) or as six rows (which would make `partition` 53/48). **Settles it:** the row schema is one row per field id and the inventory is the 48 ids — so one row, `evidence` naming the member the probe mutated and its line. Recommended: one row, `cmake/IvsPsgTable.cmake:406` (`envelope`), with `note` listing all six member lines.

## Sources

### Primary (HIGH confidence — read or executed this session)
- `cmake/IvsMemmapTable.cmake:3-6,64-66,207,280-289`; `cmake/IvsPsgTable.cmake:198,221,239,294,390-406,481`; `cmake/IvsSticTable.cmake:77,194-201,344,374-385,693`; `cmake/IvsCtrlTable.cmake:4,47`
- `tools/check/kinds/profile-dependents.cmake:52-106,181-288`; `tools/check/kinds/profile.cmake:10-37`
- `tools/check/profile-vocab.cmake:35,42-49,84-137,139-202`
- `tools/check/steps/profile.sh:63-101,250-470,486-502`
- `tools/check/sources-ledger.cmake:664-757`; `tools/check/records.cmake:265-270`
- `tools/check/steps/important-gates.sh:215-232,244-300`; `tools/check/run-controls.sh:218-247`
- `data/expected/{profile-dependents.ids,profile-dependents-open.ids,profile-vocab-count.ids,profile-selftests.ids,important-gates.ids,important-gates-count.ids,source-ledger-freeze.ids}`
- `.github/workflows/gate.yml:17-19`; `tools/hygiene.sh:313`
- the executed probe: 48 fields × 3 passes, four `cmake -P` generators per pass, ~70 s local; outputs quoted in Pattern 1 and the 26-03 table

### Secondary (MEDIUM confidence — read from committed records, not re-executed)
- [CITED: .planning/research/v0.6.0-scoping-verification.md §1.4] the `measurable ≥ 12` derivation from the 13 `*.default-pinned.*` ids; the 13 ids themselves were re-listed from `data/expected/tests/video.ids:127-171`, but the id→field mapping ("12 pin a field of the 48") is the scoping file's and was **not** re-derived here.
- [CITED: .planning/phases/25-the-applicability-vocabulary/25-0{1,2,3}-SUMMARY.md] the per-case 0.05 hosted price, the `ascii-render` mirror rule, and the 418→420 control delta.

### Tertiary (LOW confidence — `[ASSUMED]`, needs confirmation at plan time)
- [ASSUMED] the per-unit hosted price of a registry row (0.005) and of the two extra `pv_resolve` parses (0.01), carried from 25-CONTEXT rather than re-measured.
- [ASSUMED] Q2's guess that "the `video.*.default-pinned.*` family covers ~10" of the 29 axis-C observables — no id-by-id check was run; the 29 predictions' `dependents` cells are the phase's own work.
- [ASSUMED] that extending the toy profile to 8 unknown-tagged fields disturbs no other toy check (the `fields=`/`unknown-fields=` figures are compared to nothing — verified — but the toy `memmap`/`input` limbs were not re-run against an extended toy profile).

## Metadata

**Confidence breakdown**
- Standard stack / idioms: **HIGH** — every one read at file:line and excerpted above.
- The 13 / 29 / 6 split: **HIGH** — reproduced field by field this session, with each of the 29 confirmed movable under a legal alternate and each of the 6 confirmed byte-identical.
- Architecture (the declared-empty pin, the per-tree count pins, the `reason` append): **MEDIUM** — the mechanisms are the Phase 25 idioms, but the toy-tree curation (Q3) and the prediction content (Q2) are unsettled.
- Pitfalls: **HIGH** — twelve of the fifteen are measured here (P1–P8, P10, P14, P15); P9/P13 are read from committed records.
- Cost: **MEDIUM** — the probe (70 local s), `sha256sum` (0.13 s/29 files) and the step (0.02 s) are measured; the hosted conversion of the in-step cases is carried from 25-CONTEXT.

**Research date:** 2026-11-29
**Valid until:** 2026-12-29 for the idioms (stable); the per-field split is valid for the profile record at HEAD `0f75bde2` — a change to `data/profiles/intv-2609-ntsc-family-p1.json` or to any of the four generators invalidates it and the probe must be re-run (its commands are in Pattern 1).
