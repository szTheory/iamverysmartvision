---
phase: 26-classify-and-freeze
verified: 2026-11-29T14:01:39Z
head: 8eb11aab0de12e1b265d893dc5b7bbf96f0cfdd4
status: passed
score: 7/7 must-haves verified
requirement: TOOL-13
verifier: Claude (gsd-verifier)
mode: initial-verification
must_haves_total: 7
must_haves_verified: 7
blocking_gaps: 0
warnings: 1
advisories: 5
accepted_debt: 1
behavior_unverified: 0
overrides_applied: 0
covered_files:
  - .planning/ops/GUARDRAILS-v0.6.md
  - .planning/phases/26-classify-and-freeze/26-01-PLAN.md
  - .planning/phases/26-classify-and-freeze/26-01-SUMMARY.md
  - .planning/phases/26-classify-and-freeze/26-02-PLAN.md
  - .planning/phases/26-classify-and-freeze/26-02-SUMMARY.md
  - .planning/phases/26-classify-and-freeze/26-03-PLAN.md
  - .planning/phases/26-classify-and-freeze/26-03-SUMMARY.md
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/profile-classes-count.ids
  - data/expected/profile-classes.ids
  - data/expected/profile-deferral.ids
  - data/expected/profile-dependents-open.ids
  - data/expected/profile-dependents.ids
  - data/expected/profile-measurements-open.ids
  - data/expected/profile-predictions.ids
  - data/expected/profile-selftests-count.ids
  - data/expected/profile-selftests.ids
  - data/expected/profile-vocab-count.ids
  - data/profile-dependents.json
  - data/profiles/predictions/bus.line_sample_lag_cpu_cycles.json
  - data/profiles/predictions/cpu.interrupt_accept_clears_intff.json
  - data/profiles/predictions/memmap.cart_span.json
  - data/profiles/predictions/memmap.device.psg8.json
  - data/profiles/predictions/memmap.device.ram8.json
  - data/profiles/predictions/memmap.device.stic14.json
  - data/profiles/predictions/memmap.device.stub.json
  - data/profiles/predictions/memmap.undriven_read.json
  - data/profiles/predictions/psg.mixer.port_dir_bits.json
  - data/profiles/predictions/psg.noise.lfsr.json
  - data/profiles/predictions/psg.period_zero.noise.json
  - data/profiles/predictions/psg.write_strobe_ticks.json
  - data/profiles/predictions/stic.access_strobe_ticks.json
  - data/profiles/predictions/stic.bus.count.json
  - data/profiles/predictions/stic.bus.fetch_offset_cpu_cycles.json
  - data/profiles/predictions/stic.bus.first_start_cpu_cycles.json
  - data/profiles/predictions/stic.display_latch_cleared_each_frame.json
  - data/profiles/predictions/stic.frame_phase_ticks.json
  - data/profiles/predictions/stic.power_on.json
  - data/profiles/predictions/video.border_ext_strip.json
  - data/profiles/predictions/video.border_follows_delay.json
  - data/profiles/predictions/video.collision_border_bit.json
  - data/profiles/predictions/video.collision_display_off.json
  - data/profiles/predictions/video.collision_offscreen.json
  - data/profiles/predictions/video.collision_x0_interacts.json
  - data/profiles/predictions/video.delay_exposed_fill.json
  - data/profiles/predictions/video.delay_mob_in_exposed.json
  - data/profiles/predictions/video.mob_line_sample.json
  - data/profiles/predictions/video.mob_prio_hides.json
  - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/_good/tree/data/expected/profile-classes.ids
  - tools/check/controls/_good/tree/data/expected/profile-deferral.ids
  - tools/check/controls/_good/tree/data/expected/profile-selftests-count.ids
  - tools/check/controls/_good/tree/data/expected/profile-selftests.ids
  - tools/check/controls/_good/tree/data/expected/profile-vocab-count.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
  - tools/check/controls/profile-dependents-rights/EXPECT
  - tools/check/controls/profile-dependents-rights/FORBID
  - tools/check/controls/profile-dependents-rights/overlay/data/expected/profile-classes-count.ids
  - tools/check/controls/profile-dependents-rights/overlay/data/profile-dependents.json
  - tools/check/controls/profile-vocab-discharge/overlay/data/expected/profile-vocab-count.ids
  - tools/check/kinds/profile-dependents.cmake
  - tools/check/profile-predictions.cmake
  - tools/check/profile-vocab.cmake
  - tools/check/schema/profile-dependents.txt
  - tools/check/steps/profile.sh
covered_digest: "v4:sha256:d21026e3e9df155002c282e4fa89b15145b250d97924dd6c1caed93c8d179b85"
gaps: []
deferred:
  - truth: "The ancestry claim's second half — `git merge-base --is-ancestor <freeze> <first-measurement>` — cannot be run: the first measurement commit does not exist."
    addressed_in: "Phase 27"
    evidence: "ROADMAP Phase 27 / 26-03-SUMMARY open item 1: `M27a` is Phase 27's first measurement commit and the completed probe is appended by note (I9/W9)."
  - truth: "`compared=<n>` and `differed=<k>` are the falsifier's Phase 27 exit tokens, not measured here (`compared=0` is a declared state)."
    addressed_in: "Phase 27"
    evidence: "ROADMAP Phase 27 goal: 'run every frozen prediction against the machine, recording what moved and what did not'; I14 assigns `covered/live/measured/differed/unmeasured` to Phase 27."
  - truth: "`deferred-named=<m>` must equal this phase's `deferred` (0) and the lookup must carry 48 rows."
    addressed_in: "Phase 29"
    evidence: "ROADMAP Phase 29 success criteria 1–2; 26-02-SUMMARY open item 2 says the close repeats `deferred=0` rather than implying the vocabulary was used."
accepted_debt:
  - id: D2
    item: "`profile-dependents-inert-source` (one of the four scanned generators is absent) ships no committed stand-in and no registry row of its own; it is proved by inspection only — the guard is `if(EXISTS …)` before `file(READ)`, and the absence is cached so it fires once per file."
    status: recorded-deviation
    recorded_in: "26-02-SUMMARY.md, Open Items 4 ('Adding a case would need a fourth registry row this plan did not budget')"
    owner: "Phase 27 (or a Phase 26 follow-up commit)"
    reversal: "a fourth in-step case in `data/expected/profile-selftests.ids` that deletes one of the four `cmake/Ivs{G}Table.cmake` files from the base scratch tree and asserts `profile-dependents-inert-source: <basename> (missing)`, plus the registry row it resolves through"
    not_a_pass: "This row records that the refusal has never fired in the gate. It is a refusal-shape gap, not a claim about the class of any field."
advisory:
  - id: A1
    finding: "Three refusal branches added by the 26-REVIEW-FIX commit (`profile-dependents-field`, `profile-dependents-field-unknown`, and the `profile-predictions-member: <id>/<not an array>` branch) are proved only by the fix report's throwaway commands: no in-step case asserts them."
    category: other
    reason: "each is a branch of a mechanism that IS registered and stood in (`classes-unjoined`, `predictions-content`), and I re-ran all three proofs and each fired; the gap is durability, not behaviour — deleting the branch would not redden the gate"
    evidence_status: "measured"
  - id: A2
    finding: "the `-stale` shape of `profile-classes-count-stale` is reachable but asserted by no case: the `classes-count-stale` case's `_want` names only `profile-classes-count-missing: deferred`."
    category: other
    reason: "reachable and measured (my M-3 run printed `profile-classes-count-stale: classified (printed 47, expected 48)`); the shape's committed stand-in is the `important-gates-count-stale` control, a different inventory"
    evidence_status: "measured"
  - id: A3
    finding: "`profile-selftest-count-stale` / `profile-selftest-count-inventory-missing` (M-5's new pin) reuse the count-pin mechanism that `classes-count-stale` and `important-gates-count-stale` already own, but no case asserts the selftest-inventory instance."
    category: other
    reason: "C9 (reuse, do not mint) makes the shared registration correct; the instance-level proof is the fix report's `grep -v '^predictions-differ-zero$'` run, which I re-ran and it fired"
    evidence_status: "measured"
  - id: A4
    finding: "`gates=166 lines=459` against I13's projection `gates 167 / lines 449`: one new gate name was minted, not two, and `lines` over-ran by 10."
    category: other
    reason: "recorded in `important-gates-count.ids` and in 26-03-SUMMARY's open item 5; 25-CONTEXT pre-authorises the close to record the deviation. No figure is unstated"
    evidence_status: "measured"
  - id: A5
    finding: "the container run's summary differs from the host run in four tokens — `cc=GNU` vs `AppleClang`, `core-imports=5` vs `7`, `archive=sha256` vs `members`, `refs-verified=0/4` vs `3/4` — and none is in this phase's token set."
    category: other
    reason: "the same four-token split Phase 25's verification recorded (A5) as platform-dependent; every Phase 26 figure is byte-identical across the three runs"
    evidence_status: "measured"
---

# Phase 26: Classify, and Freeze What Each Measurement Must Show — Verification Report

**Phase goal (ROADMAP.md):** put every one of the 48 fields in exactly one class with its evidence,
and commit — before any variant is run — the dependents list each measurable field is predicted to
move.
**Requirement:** TOOL-13 (with its appended amendment in `.planning/REQUIREMENTS.md`).
**Verified:** 2026-11-29 at `8eb11aab` — clean tree, one worktree, no stash, no `ivs-` container,
image or volume.
**Status:** `passed` — 7/7 must-haves. One accepted-debt row (D2, a recorded I7 deviation with an
owner and a reversal) and five advisories; none of them a pass and none of them a failed truth.
**Re-verification:** No — initial verification. Everything below was executed at this HEAD; nothing
is quoted from a SUMMARY, and every figure was recomputed from the file or the run that produces it.

**Standard I applied to I7.** The registry's own rule is that *a row registers a mechanism, not a
token* (`data/expected/important-gates.ids`, plan 26-01's block). I applied I7 at that granularity, so
a new **branch** of an already-registered, already-stood-in mechanism counts as covered when the
branch is proved by a command recorded in the phase record **and** I re-ran it and it fired. The one
mechanism with no stand-in at all (`profile-dependents-inert-source`) is D2. The branch-level gaps are
A1–A3, and they are durability gaps, not behaviour gaps.

## Must-haves

| # | Must-have | Mechanism | Evidence (re-run by me at this HEAD) | Verdict |
|---|---|---|---|---|
| M1 | Every one of the 48 sits in exactly one class with its evidence, its discharge and its pointer, and the class arithmetic is asserted **by the kind** and printed as `partition=48/48` | `tools/check/kinds/profile-dependents.cmake` (derivation + `pd_class_pin` + partition), `data/profile-dependents.json` | 48 rows, one per field id, `field == id` on all 48; the derived split is `13 generator-read/policy-refused + 5 generator-unread/none + 1 generator-unread/review + 29 generator-read/none` = 48, recomputed with `python3` from the ledger; the kind computes `pd_sum` from its five counters and refuses `pd_sum != pin rows` (`profile-dependents-partition`), and compares each of the six figures to `data/expected/profile-classes-count.ids` (`-missing` / `-stale`); every row carries `discharge` and a non-blank `evidence`, and all 13 `policy-refused` rows carry a `path:line value=<token>` pointer (`policy-rows=13/13`) | ✓ VERIFIED |
| M2 | Inertness is a **measurement**, not a grep: a copied generator with a read of an inert key added makes a row go red, and the committed generators hold no literal read of the inert keys | 26-02's mutation probe; `profile-dependents-inert-read`; `inert-reads=0` | **I re-ran the probe** on a throwaway scratch root (`mktemp`, `cp -R data`, the four `-P` generators): `power_on_fill.ram → ones` **REFUSED** at `cmake/IvsMemmapTable.cmake:65/287` (`power-on fill 'ones' is not zero`); `board_revision → revision-other` **IDENTICAL** (4/4 `cmp`-silent); `stic.bus.count → 12` **MOVED** (`.bus_count = 13u` → `12u` plus the body-digest row); `aliases` accepted, 4/4 silent. Real tree: `inert-keys=6 inert-reads=0 policy-rows=13/13`; the tripwire's own case (`classes-inert-read`) passes | ✓ VERIFIED |
| M3 | `aliases` is `inert-adjudicated` with its hits enumerated **at HEAD**, in the row's own evidence | `data/profile-dependents.json` (`aliases` row note), the two commands it names | re-ran both: `grep -rn 'stic\.alias' data/expected/` → **12** (1 field id, 2 fault prefixes, 8 test ids, 1 plan-06-06 comment line) and `grep -n 'aliases' tools/check/schema/cp1610-row.txt` → **2** (the `keys` line and `req aliases ARRAY`) = **14**, two named families; no single pattern matches both spellings. The dated adjudication line is committed in 26-02-SUMMARY | ✓ VERIFIED |
| M4 | Each `policy-refused` row names the exact value **and** the generator line that refuses it | the 13 `evidence` cells; `profile-dependents-policy` (5 shapes) | read five cited lines myself: `IvsPsgTable.cmake:239` `pt_fail("value '${s}' is not 'latch' …")`; `IvsMemmapTable.cmake:287` `mm_fail("power-on fill '${v}' is not zero …")`; `IvsSticTable.cmake:375` `st_policy(gating_off stic.access_gating_when_off "apply" …)`; `IvsPsgTable.cmake:481` `pt_fail("value ${clock_phase} is not 0 …")`; `IvsSticTable.cmake:385` `st_policy(drop video.last_card_column_drop "right" …)` — each holds the refusal call **and** the row's value token inside it; `policy-rows=13/13`. M-4's tightening is live: repointing `psg.clock_phase_ticks` to `:304` prints `-policy: …:304 (value 0)` and `policy-rows=12/13` | ✓ VERIFIED |
| M5 | One prediction per measurable field, sha256-pinned, committed **before any variant runs**, and the falsifier's registry row and stand-in **pair** exist | `data/profiles/predictions/` (29), `data/expected/profile-predictions.ids`, `profile-predictions.cmake`, `data/expected/profile-measurements-open.ids` | 29 files; the file stems **are** the ledger's 29 measurable ids (set equality, both directions empty); every file carries the six keys, none has `dependents: []` (19 `"none-predicted"`, 10 id lists); all **29/29 digests recompute** with `cmake -E sha256sum`; `# freeze-commit=12918557…` is an **ancestor of HEAD** (`git merge-base --is-ancestor` rc 0) and is exactly `git log -1 --format=%H -- data/profiles/predictions/`; `data/profiles/measurements/` **does not exist** and the pin declares `rows 0`, so no variant has run; `data/expected/important-gates.ids` carries the 5 `profile-predictions` rows and the pair is registered as `predictions-differ-one` (whose comment names `predictions-differ-zero` as its liveness half); I re-ran the pair's proof: a matching measurement prints `compared=1 differed=0` with **no** `prediction-` line, one unit off prints `differed=1`, both rc 0 | ✓ VERIFIED |
| M6 | Every declared mechanism ships a registered must-fail id that **resolves**, a liveness guard, and a committed stand-in | 13 registry rows under `profile-dependents`/`profile-predictions`; the 25-case in-step harness; the two `profile-*` controls | all **13** TOOL-13 mutant ids are lines of `data/expected/profile-selftests.ids` (each `grep -cx` = 1), so each resolves through the seventh mutant inventory; `profile-selftest=25/25` and the inventory's total is now pinned (`selftests 25`, and deleting the liveness half prints `-count-stale: selftests (printed 24, expected 25)`); the table below lists the mapping. **One mechanism has no stand-in — D2, recorded, not absorbed.** Branch-level gaps: A1–A3 | ✓ VERIFIED (see D2) |
| M7 | The phase's own figures are read from files and the arithmetic cannot drift: `predicted` equals `measurable`, and every printed class figure is compared | `data/expected/profile-classes-count.ids` (nine tokens), the kind's required-token loop, the step's `predicted` comparison | the pin holds `rows 48 / classified 48 / inert-gated 5 / inert-adjudicated 1 / policy-refused 13 / measurable 29 / deferred 0 / predicted 29 / measurable-floor 12`; `predicted` is the pin limb's matched count and must equal `measurable` (29 = 29); the required-token list includes `predicted` (M-2), and deleting the line prints `profile-classes-count-missing: predicted` (I re-ran it); `13+5+1+29+0 = 48` is the kind's own sum, not a literal | ✓ VERIFIED |

**Score: 7/7.**

## TOOL-13's five success criteria (frozen text, measured figures)

The minted criteria are **not edited**; the amendment is an appended note in `.planning/REQUIREMENTS.md`
carrying the probe's commands, the arithmetic and the authority. Both figures are recorded side by
side (the ROADMAP note says eight fields moved, the arithmetic says nine), never one silently corrected.

| # | Criterion (as amended) | Verdict | Evidence |
|---|---|---|---|
| 1 | `13 + 5 + 1 + 29 + 0 = 48` is asserted arithmetically and printed as `partition=48/48` | ✓ | `pd_sum` from the kind's five counters, compared to the pin's `rows`; `-- profile-dependents-partition=48/48` on my run; `classes-partition` case prints `-partition: 2/3` on a doctored fixture |
| 2 | Inertness is a measurement (a mutation reddens the row), and the committed generators hold no read of the inert keys | ✓ | three probe fields re-run by me (M2); the inert set is **six** keys, not nine; `inert-reads=0` on the real tree |
| 3 | The one field a mechanism cannot decide (`aliases`) is `inert-adjudicated` with its hits enumerated | ✓ | **14** hits at HEAD in two named families (M3), not 19 |
| 4 | Each `policy-refused` row names the exact value and the generator line | ✓ | 13 rows, 5 lines read by me, `policy-rows=13/13`, M-4's binding live |
| 5 | One prediction row per measurable field, sha256-pinned before any variant runs, and the falsifier's registry row and stand-in pair exist | ✓ | 29/29 pins recompute, freeze commit is an ancestor of HEAD, no measurement exists, the pair is registered and its two halves were re-run |

## The exit line, from files

```sh
$ T=$(mktemp -d); git ls-files > "$T/raw"   # gate.sh's own FILELIST construction, then:
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=$T/filelist sh tools/check/steps/profile.sh
... (48 `-- field=<id> class=<word>` lines) ...
-- profile-dependents-consulted=48/48
-- profile-dependents-classified=48
-- profile-dependents-inert-gated=5
-- profile-dependents-inert-adjudicated=1
-- profile-dependents-policy-refused=13
-- profile-dependents-measurable=29
-- profile-dependents-deferred=0
-- profile-dependents-partition=48/48
-- profile-dependents-field-set=48/48
-- profile-dependents-inert-keys=6
-- profile-dependents-policy-rows=13/13
-- profile-dependents-inert-reads=0
-- discharge-derived=18+3=21
-- profile-dependents-prediction open compared=0 differed=0 until=phase-27-first-measurement
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5 inert-adjudicated=1
   policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13
   inert-reads=0 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7
   profile-selftest=25/25 class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
rc=0
```

Each token names its carrier: the five class counts and `partition` the kind's counters over the
pin's `rows`; `class-join` the **set** sizes (`ledger ids` vs the record's `unknown-default-chosen`
ids, both read from files); `inert-keys` the ledger's inert rows; `policy-rows` the resolved pointers;
`inert-reads` the four-generator literal scan; `predicted` the pin limb's matched digests;
`profile-selftest` the harness inventory against its count pin; the three vocabulary figures their
`.ids` files.

**The falsifier's own state is the declared one**, printed on its own line and deliberately *not*
spliced into the pass line: `open compared=0 differed=0 until=phase-27-first-measurement`. `compared`
is refused at 0 once the pin is armed (`profile-dependents-compared-zero`), and the pin's absence
*arms* the check (fail-closed).

## The registry, and its pin

```sh
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=166 lines=459
$ grep -v '^#' data/expected/important-gates-count.ids
gates 166
lines 459
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=... sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=166 lines=459      # rc=0
```

Delta against the phase's start (`gates=165 lines=446`): `446 + 6 (26-01) + 2 (26-02) + 5 (26-03) =
459`, one new gate name (`profile-predictions`). I13's `167/449` is unreachable and is recorded as
such (A4).

## The probe, re-run (not quoted)

| field | alternate | outcome | evidence |
|---|---|---|---|
| `power_on_fill.ram` | `ones` | **REFUSED** | `CMake Error at cmake/IvsMemmapTable.cmake:65 … power_on_fill.ram: power-on fill 'ones' is not zero (only zero is implemented)` |
| `board_revision` | `revision-other` | **IDENTICAL** | 4/4 `cmp`-silent |
| `stic.bus.count` | `12` | **MOVED** | `< .bus_count = 13u, .bus_rows = 12u,` / `> .bus_count = 12u, .bus_rows = 12u,` plus the body-digest row |
| `aliases` | a fourth alias entry | **IDENTICAL** | 4/4 `cmp`-silent (the `inert-adjudicated` basis) |

Scratch root removed; `ls -d /tmp/ivs-*` after cleanup prints nothing of mine.

## Token → three artifacts (I7)

The 13 TOOL-13 mutant rows, each resolving through `data/expected/profile-selftests.ids`
(`grep -cx` = 1 for every one), plus the tokens that ride an existing row's inventory (the registry's
stated rule: a row registers a mechanism, not a token).

| Token | Registered must-fail id (resolves through) | Liveness guard | Committed stand-in |
|---|---|---|---|
| `profile-dependents-partition` | `classes-partition` | the pin's `rows` is the denominator; `vocab-good` prints the same run passing | case `classes-partition` (`-partition: 2/3`) |
| `profile-dependents-reason` | `classes-reason` | `class-vocab=5`/`deferral-vocab=4` on the passing tree | case `classes-reason` (`model/because`); the M-3 shape (inert row + mechanism reason) is manual |
| `profile-dependents-measurable-floor` | `classes-floor` | `measurable=29` vs floor `12` | case `classes-floor` (`1/2`) |
| `profile-classes-count-missing` | `classes-count-stale` | the other five figures still compare | case `classes-count-stale` (`-missing: deferred`) |
| `profile-classes-count-stale` | `classes-count-stale` | `denotation=3/3` stays whole | reachable, measured by me (`classified (printed 47, expected 48)`); **no case asserts this shape — A2** |
| `profile-classes-count-inventory-missing` | rides the `profile-vocab`/`profile-dependents` rows | the absent pin refuses the whole comparison | case `classes-count-inventory-missing` |
| `profile-dependents-class-unjoined` | `classes-unjoined` | `field-set=48/48` printed beside it | case `classes-unjoined` (`2/1`) |
| `profile-dependents-field` | branch of `classes-unjoined` | `field-set` figure | **none — A1** (manual proof re-run: `field` ≠ `id` fires) |
| `profile-dependents-field-unknown` | branch of `classes-unjoined` | `field-set` figure | **none — A1** (manual proof re-run: `bogus.not_a_field` fires) |
| `profile-dependents-inert-zero` | `classes-inert-zero` | `inert-keys=6` | case `classes-inert-zero` (`0`) |
| `profile-dependents-inert-read` | `classes-inert-read` | `inert-keys=6` + `inert-source` guard | case `classes-inert-read` (`model/IvsMemmapTable.cmake:4`) |
| `profile-dependents-inert-source` | **none** | `inert-reads`/`inert-keys` | **none — D2** |
| `profile-dependents-policy` (5 shapes) | `classes-policy` | `policy-rows=13/13` | case `classes-policy` (`(no such line)`); `(no such file)`/`(no refusal call)`/`(value <token>)` manual |
| `profile-dependents-prediction` + `prediction-missing`/`prediction-extra` | `predictions-differ-one` | the **pair**: `differ-zero` forbids any `prediction-` line | cases `predictions-differ-zero` + `predictions-differ-one` |
| `profile-predictions-stale` (3 shapes) | `predictions-stale` | denominator = the ledger's measurable set, never the pin's line count | case `predictions-stale` (`(no pin line)`, `(missing)`, digest) |
| `profile-predictions-extra` | `predictions-extra` | same denominator | case `predictions-extra` (+ L-1's orphan-file branch, manual) |
| `profile-predictions-empty` / `-field` / `-member` / `-dependents` | `predictions-content` | one case, four independent refusals | case `predictions-content`; the `<not an array>` branch is manual — **A1** |
| `profile-predictions-decorative` | `predictions-content` | the body-digest refusal | case `predictions-stale` (`m3/ivs_stic_params_body_digest`) |
| `profile-predictions-open-stale` | `predictions-open-stale` | `rows 0` is a declaration; a live directory under it is a refusal | case `predictions-open-stale` |
| `profile-predictions-measured` | `predictions-measured-fifo` | `run_bounded 20` turns a hang into a named failure | case `predictions-measured-fifo` |
| `profile-dependents-compared-zero` | `predictions-compared-zero` | the pin's absence arms the check | case `predictions-compared-zero` |
| `profile-selftest-count-stale` / `-count-inventory-missing` | the count-pin mechanism (`classes-count-stale`, `important-gates-count-stale`) | depth-0 only; `selftests 25` in the pin | **instance-level none — A3** (manual proof re-run: `printed 24, expected 25`) |
| `profile-vocab-denotation` (M-6's meaning fix) | `profile-vocab control profile-vocab-discharge` | `denotation=3/3` (denominator = the stored pin) | control EXPECT `-denotation: core-read`; I re-ran the divergence: re-pointing only the `.ids` prints `-denotation: inert-gated` |

**The six review findings I re-proved at HEAD** (not read from `26-REVIEW-FIX.md`): **H-1** — a
measurement that matches its prediction now prints `compared=1 differed=0` with no `prediction-` line,
rc 0, and the same row one unit off prints `differed=1`; **H-2** — a same-size id substitution prints
`-field-unknown: bogus.not_a_field` and `-class-unjoined: 48/48` (the finding: same size, different
set); **M-1** — a string `generated_member` (re-pinned) prints `-member: stic.bus.count/<not an
array>`; **M-2** — a deleted `predicted` line prints `-count-missing: predicted`; **M-3** — an inert
row carrying `reason=policy-refused` prints `-reason: board_revision/policy-refused (inert row)`;
**M-4** — a repointed pointer prints `-policy: …:304 (value 0)` with `policy-rows=12/13`; **M-5** —
deleting the pair's liveness half prints `-selftest-count-stale: selftests (printed 24, expected 25)`;
**M-6** — the stored meaning now reads `no-generator-reads-the-field-and-a-gate-proves-it-inert` in
both copies, and a divergence between them is refused; **L-1** — an orphan prediction file prints
`-predictions-extra`. Every one of these was run on a throwaway `rsync` copy of the tree.

## The gate evidence at HEAD

The tree is `8eb11aab` with `git status --porcelain` empty; the three logs were written after the last
code commit and each carries `profile-dependents-field-set=48/48`, a token that only exists from
`12918557` — so all three post-date the review fixes.

| Limb | Evidence | Verdict |
|---|---|---|
| `sh tools/gate.sh` | `/tmp/ivs-26b-sh.log`: `gate: PASS steps=38/38 controls=420/420 …`, **0** `-- FAIL`, `gate-time total=342` | ✓ |
| `dash tools/gate.sh` | `/tmp/ivs-26b-dash.log`: same, `gate-time total=157` | ✓ |
| byte-identical summaries | `diff` of the two `^gate: PASS` lines is **empty** | ✓ |
| the container gate (W16) | `build/gate-linux.log`: `gate-linux: x86_64, gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, cmake version 3.28.3`, **0** `-- FAIL`, `gate: PASS steps=38/38 controls=420/420`, `gates=166 lines=459`, `profile-selftest=25/25`, every Phase 26 token identical to the host runs | ✓ |
| hygiene | `sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3194 hygiene-selftest=3/3`, rc 0 | ✓ |
| I12 (no profile file) | `git diff --name-only 41a2f1b2..HEAD -- data/profiles/` = the 29 `predictions/*.json` and **nothing else** (0 non-predictions paths); `profile-fields.ids` still 155 | ✓ |
| tree state | one worktree, 0 stashes, no `ivs-` container/volume/image, no scratch tree of mine left | ✓ |

I did not re-run the full `tools/gate.sh` end-to-end (it is the orchestrator's phase-exit run and the
three logs above are its product); I did re-run this phase's two steps (`profile`, `important-gates`)
at HEAD, both green, and proved the logs' provenance by the `field-set` token rather than by their
date alone.

## Invariants, each from its own file

| Figure | Source | Recomputed |
|---|---|---|
| `steps=38` | `tools/check/steps/*.sh` ∪ `data/expected/gate-steps/*.ids` | 38 / 38 |
| `faults=238` | `data/expected/faults/*.ids` | 238 |
| `goldens=29` | `data/golden/*` | 29 |
| `prefix-files=11` | `data/expected/pkg-install-files.ids` | 11 |
| `rights-pinned=4/4` | `data/expected/rights-pinned.ids` | 4 |
| `handoffs=9` | `data/expected/handoffs.ids` | 9 |
| `claims=29 provisional=28` | `data/claims.json` | 29 / 28 provisional + 1 established |
| `fields=155 unknown-fields=48` | `data/profiles/intv-2609-ntsc-family-p1.json` | 155 / 48 |
| `controls=420` | `data/expected/controls/*.ids` | 420 |

None moved in this phase.

## Residuals, with owners

| # | Residual (stated by the phase, re-read by me) | Where it is stated | Owner |
|---|---|---|---|
| R1 | The inert tripwire is a **literal-scan tripwire**: a generator that reads an inert field through a prefix branch (`elseif(k MATCHES "^<prefix>[.]")`, the `power_on_fill` shape at `IvsMemmapTable.cmake:280-289`) leaves no literal occurrence, so the tripwire stays silent. The probe is why the class is still right. | kind header lines 82–92, 750–753; 26-02-SUMMARY open item 3 | Phase 27 (the measurement is the real proof); recorded, no action |
| R2 | `deferred=0` leaves **three of the four** deferral words uncited (`no-params-injection`, `no-capability-in-this-tree`, `owner-hard-stop`); only `policy-refused` and the sentinel `none` appear in the ledger. | 26-02-SUMMARY open item 2; REQUIREMENTS amendment | Phase 29's close repeats the sentence |
| R3 | The ancestry probe is **review-discharged**: the gate is history-blind (`merge-base` appears once, in `hygiene.sh`) and CI clones at depth 1 (`grep -rn fetch-depth .github/` → 0), so a gate limb would be a `not run` on the evidence it proves. The gate half (the pin) is green; the "written before the run" half is the phase record's probe, whose second leg needs `M27a`. | 26-CONTEXT, 26-03-SUMMARY, `profile-predictions.ids` header | Phase 27 appends the completed probe |
| R4 | `compared=0 differed=0` is a **declared state**, not a measurement: the measurement pin says `rows 0 until phase-27-first-measurement` and the directory does not exist. | 26-03-SUMMARY open item 2 | Phase 27 flips the pin with its first measurement row |
| R5 | A prediction row can be invalidated **without the gate noticing** (a generator or profile change moves a member and the pin still matches) — I14's honest half. | 26-03-SUMMARY open item 4; GUARDRAILS I14 | Phase 27's measurement detects it; the close states it |
| R6 | `inert-reads` counts **hits** over **four of seven** `cmake/Ivs*Table.cmake` generators, so `inert-reads=0` reads the same whether four files were scanned clean or the scan was skipped; the real guards are `inert-keys` and `inert-source`. | kind header (L-2, accepted) | recorded; the structural halves were accepted, not implemented |
| R7 | `gates=166 lines=459` against I13's `167/449` (A4). | `important-gates-count.ids`; 26-03-SUMMARY open item 5 | the close records the deviation (25-CONTEXT pre-authorises) |
| R8 | The 31 parked records-debt rows, and `profile-dependents-consulted` as accepted debt D1 (still unfired). | 26-02-SUMMARY open item 6; 25-VERIFICATION D1 | R16 / D-74; Phase 27 if a doctored-hook case becomes cheap |
| R9 | `profile-dependents-inert-source` has no committed stand-in (D2). | 26-02-SUMMARY open item 4 | Phase 27 or a Phase 26 follow-up |
| R10 | Three branch-level refusals from the review-fix have manual proofs only (A1–A3). | **this report** — not stated in the phase record | a follow-up commit (≈3 cases + the rows they resolve through) |

## Honesty: does the record overstate?

I looked for overstatement and found none of the four failure modes:

- **The frozen figures are corrected, not quietly re-written.** The minted TOOL-13 text and the
  ROADMAP criteria stand as recorded; the measured split supersedes them by appended note, with the
  probe's commands, the arithmetic, the nine-field enumeration and the authority named. The ROADMAP
  says eight, the note says nine, and both are kept — the discrepancy is itself recorded.
- **`aliases`' figure is corrected too** (14 at HEAD, two families, not 19), and the row states what
  the command prints, including that one of the 12 is a comment line.
- **No plan open item is presented as a pass.** `predicted 0` (until 26-03), `compared=0`, the
  ancestry second half, the tripwire's residual, `deferred=0`'s uncited words, the container gate in
  the plan budgets, `gates/lines` vs I13, and the inert-source stand-in are each an open item with
  the reason; the phase's own records say "not a pass" where that is the truth.
- **The one thing the phase record does not state** is the I7 coverage status of the branches the
  review-fix commit added (A1–A3). That is recorded here, with an owner, rather than absorbed.

The phase also does not claim what it cannot: `claims=29 provisional=28   # no phase of v0.6.0 can
mint: no tag moves, no source is read, no handoff resolves` appears with its condition in all three
SUMMARYs, and a ledger row or a prediction is tier `none` by W14′.2.

## Is the title claim earned?

**Yes.** "All 48 classified by measurement, with 29 predictions frozen before any run" is earned:
the 48 rows' classes are the transcribed outcome of a mutation probe I re-ran on three fields (a
refusal, a byte-identical acceptance and a moved member), the five counts are the kind's own counters
against a committed pin with `13+5+1+29+0=48` asserted arithmetically, and the 29 predictions were
sha256-pinned in `12918557` — an ancestor of HEAD, and the last commit to touch that directory —
while `data/profiles/measurements/` does not exist and the measurement pin declares `rows 0`, so no
variant has run. The only qualification is that the frozen figures the claim was minted against
(`8/1/4`, nine inert keys, 19 alias hits) were measurably wrong and are superseded by appended notes
rather than edited — which the phase states in as many words.

---

_Verified: 2026-11-29T14:01:39Z at `8eb11aab`_
_Verifier: Claude (gsd-verifier)_
