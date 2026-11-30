---
phase: 26-classify-and-freeze
plan: 03
subsystem: gate/prediction-freeze
tags: [tool-13, tool-11, a9-prediction-freeze, sha256-pin, falsifier, stand-in-pair, declared-empty-pin, ancestry-probe, w19, w21, profile-predictions]

requires:
  - phase: 26-classify-and-freeze
    plan: 01
    provides: the derived class, the class count pin with `predicted` carried, the in-step selftest harness with its three-part `_want`/`_ok`/`_forbid` contract
  - phase: 26-classify-and-freeze
    plan: 02
    provides: the 48 measured ledger rows, the measurable set (29) with each row's legal alternate value and the member(s) it moves, the declared-open pin mechanism
  - phase: 25-the-applicability-vocabulary
    plan: 01
    provides: the `profile-dependents` kind and the declared-state pin precedent

provides:
  - "data/profiles/predictions/<field>.json x29: one pre-registration per measurable field, the field id verbatim so the path IS the id"
  - "data/expected/profile-predictions.ids: 29 `<path> <sha256>` pins recomputed with `cmake -E sha256sum`, plus `# freeze-commit=acaf86c87313329ad71f04e44a5cf9f9f5503308` in a follow-up commit"
  - "data/expected/profile-measurements-open.ids: `rows 0` / `until phase-27-first-measurement`, so `compared=0` is a DECLARED state and a live directory under `rows 0` is a refusal"
  - "tools/check/profile-predictions.cmake: the pin limb (one token, three shapes), the content limb (six keys, member grammar, decorative refusal, `dependents` token) and the falsifier `profile-dependents-prediction` printing `compared`/`differed`/per-row diffs"
  - "eight in-step cases (profile-selftest=25/25) including the falsifier's stand-in PAIR; five mutant rows under one new gate name: gates=166 lines=459"
  - "the recorded ancestry probe: freeze-is-ancestor-of-head rc=0, no later edit of the pinned directory, 29/29 pins recompute at HEAD"
affects: [phase 27 (the measurement side of every prediction, the `compared`/`differed` exit tokens, the completed ancestry probe by appended note), phase 29 (the lookup and the close)]

actuals:
  tokens: 15737   # chars/4 over `git diff b82676cb..HEAD`, 62,949 chars, at SUMMARY write
  tasks: 3
  commits: 3      # MEASURED: git rev-list --count b82676cb..HEAD = 3
  plan_head_before: b82676cb7a52ac8a4959eade5bf17c4e77be0e7e
  plan_head_after: 7cdcbcd748716f7c2c1ef08ef3e19937059f3cba
  estimate_tokens: 120000

tech-stack:
  added: []
  patterns:
    - "a pre-registration is one FILE per field, sha256-pinned, so editing one prediction moves one digest instead of re-pinning every field (the source-ledger-freeze.ids shape)"
    - "one refusal token with three shapes (pin line missing / file missing / digest disagrees) because a reader of a log needs which, and a reader of the token set needs one mechanism"
    - "the denominator is the DERIVATION's measurable set, handed in by the step from the kind's own `field=<id> class=measurable` lines -- never the pin file's line count, so a deleted line prints n-1/n"
    - "a declared-empty pin makes `compared=0` a state rather than a red gate, and its ABSENCE arms the check, so deleting the pin cannot silence it (fail-closed)"
    - "a falsifier's stand-in is a PAIR (differed=0 with no prediction- line, differed=1 with prediction-missing): a check that can only report agreement is the check that cannot fail"
    - "the directory reader stats before it opens: `file(SIZE)` on a FIFO returns 0 without blocking, while `file(READ)` and `cmake -E sha256sum` both hang on one (measured)"
    - "an aligned-list key set, not GLOBAL properties: `get_property` on an absent property leaves the out-variable unset, so a lookup loop reads the PREVIOUS iteration's value (measured: `list GET given empty list`)"

key-files:
  created:
    - data/profiles/predictions/ (29 files)
    - data/expected/profile-predictions.ids
    - data/expected/profile-measurements-open.ids
    - tools/check/profile-predictions.cmake
    - .planning/phases/26-classify-and-freeze/26-03-SUMMARY.md
  modified:
    - tools/check/steps/profile.sh
    - data/expected/profile-classes-count.ids
    - data/expected/profile-selftests.ids
    - tools/check/controls/_good/tree/data/expected/profile-selftests.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - tools/check/controls/profile-dependents-rights/FORBID
    - .planning/ROADMAP.md
    - .planning/STATE.md

key-decisions:
  - "the A9 freeze commit is `acaf86c8`, the commit that landed the 29 prediction files AND the pin; `# freeze-commit` is appended in `7cdcbcd7` because a commit cannot name itself, and appending a comment moves no pinned digest (29/29 still recompute at HEAD)"
  - "`dependents` is written as `[\"none-predicted\"]` for the 19 fields with no moving committed id, and the script accepts the token either as a one-element array or as a bare string, so both spellings read as the same declaration; an empty array is refused because an empty array compared to an empty array is agreement"
  - "the ten `video.*.default-pinned.*` anchor ids are mapped to ELEVEN ids over TEN fields (the two exposed-area ids both pin `video.delay_exposed_fill`; `video.hdelay.default-pinned.range` has no field and is therefore cited by none)"
  - "`differed` counts every key that did not agree in BOTH directions (missing and extra included) and is never a refusal: `predictions-extra` prints `compared=1 differed=2` and still exits 0"
  - "the prediction limb is gated on the partition's CLOSURE, decided by the step and handed in as STATE=closed|open|unclosed -- a kind refusal exits the step before the class segment, so an unclosed fixture would never reach the limb (measured: `predictions-stale` was unreachable until the fixture gained an inert row)"
  - "the measurement directory's non-regular refusal uses `file(SIZE)`==0 as its stat-before-open probe; an EMPTY regular file lands on the same token, which is stated in the header rather than hidden"
  - "the four content refusals are one case in one file because they are mutually independent; `predictions-stale` carries the pin limb's three shapes in one run on a three-measurable-row fixture"

metrics:
  duration: "about 55 minutes (three tasks, three commits)"
  completed: 2026-11-30
  gate: "step-level green: steps=38 controls=420/420 gates=166 lines=459 profile-selftest=25/25 predictions=29/29 compared=0 differed=0; the full gate and the container gate are the orchestrator's phase-exit run"
status: complete
---

# Phase 26 Plan 03: The 29 Predictions, the A9 Freeze and the Falsifier Summary

Each of the 29 measurable fields now has a **pre-registration**: one JSON file at
`data/profiles/predictions/<field>.json` (the field id verbatim, so the path IS the id), sha256-pinned
in `data/expected/profile-predictions.ids` before any variant runs, plus a falsifier that prints
`compared`/`differed` and per-row `prediction-missing`/`prediction-extra` — and a stand-in **pair**
proving it can report both zero and non-zero. `predictions=29/29`, `compared=0 differed=0` (the
measurement directory is declared empty), `predicted=29` beside `measurable=29`.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD
b82676cb7a52ac8a4959eade5bf17c4e77be0e7e
$ for c in 13 8 10 9 11; do printf 'col%s: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'; done
col13: 428,432,432,519,529 -> 432
col8: 36,36,36,41,42 -> 36
col10: 140,144,144,159,167 -> 144
col9: 104,108,108,118,125 -> 108
col11: 153,156,156,173,176 -> 156
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=165 lines=454
$ awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l
      17
$ grep -rn 'fetch-depth' .github/ | wc -l
       0
```

`cpu_s` **432**, `build_s` **36**, `gate_s` **144**, `test_s` **108**, `total_s` **156** — unchanged
from `0f75bde2`. The frozen phase line is **1.18** and the hard line **1.295** (headroom **0.115**).
This plan priced **0.58**; see "The charge" below.

## The 29 predictions: provenance, and the contract Phase 27 answers

Every cell is transcribed from **26-02's mutation probe** — the alternate value each field accepts, the
include it lands in, and the designated-initializer member(s) that move. A prediction written after the
run it predicts is not a prediction, so the values are the probe's, not this phase's guesses:

```json
{
  "field": "stic.bus.count",
  "variant_value": 12,
  "generated_member": ["ivs_stic_params.inc .bus_count"],
  "observable": ".bus_count",
  "observable_expected": "bus_count=12",
  "dependents": ["none-predicted"]
}
```

- `generated_member` is `<include> <member>` pairs because the four includes are separate translation
  units, so the include is part of the prediction.
- `dependents` is a list of **committed ids** or the token `none-predicted`; `[]` is refused. The
  anchor mapping is the eleven `video.*.default-pinned.*` ids over ten fields:
  `mob_prio_hides` (1), `mob_line_sample` (2), the four `collision_*` (4), `border_ext_strip` (1),
  `border_follows_delay` (1), `delay_exposed_fill` (2 — hdelay and vdelay exposed-area),
  `delay_mob_in_exposed` (1). `video.hdelay.default-pinned.range` names no field (its own comment says
  so) and is therefore cited by none. The 19 `stic.*`/`psg.*`/`memmap.*`/`bus.*`/`cpu.*` fields carry
  `none-predicted`.
- A `generated_member` naming `ivs_*_body_digest` or `IVS_*_PROFILE_COUNT` is refused: the body digest
  moves on **every** accepted mutation (measured on `stic.bus.count` 13→12: `.bus_count` **and** the
  digest row change), so a prediction naming it would be satisfied by any field.

## The pin, the declared-empty state and the falsifier — measured output

```sh
$ cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -DSTATE=closed -DMEASURABLE=/tmp/meas.ids \
    -P tools/check/profile-predictions.cmake ; echo rc=$?
-- profile-dependents-prediction open compared=0 differed=0 until=phase-27-first-measurement
predictions=29/29 compared=0 differed=0
rc=0
```

`MEASURABLE` holds **field ids**, derived by the step from the kind's own
`field=<id> class=measurable` lines; feeding the pin's path column verbatim would print a
green-looking `predictions=0/29`, which the script's header states.

The falsifier's stand-in **pair** and the other direction, verbatim from the in-step runs:

```
=== predictions-differ-zero
-- profile-dependents-prediction compared=1 differed=0
=== predictions-differ-one
-- prediction-missing: model/d-2
-- profile-dependents-prediction compared=2 differed=1
=== predictions-extra
-- FAIL profile-predictions-extra: data/profiles/predictions/ghost.json
-- prediction-missing: model/d-9
-- prediction-extra: model/d-1
-- profile-dependents-prediction compared=1 differed=2
```

Both pass-branch cases run on the **two-row / two-field** fixture (`partition=2/2`, `inert-keys=1`,
`class-join=2/2`), so neither closed-only limb can fire and mask the figures the pair exists to assert.
The pair is registered as ONE row (`predictions-differ-one`, whose comment names `predictions-differ-zero`
as its liveness half) because two rows for one mechanism would be two registrations.

The pin limb's three shapes and the content limb's four refusals, in one run each:

```
=== predictions-stale
-- FAIL profile-predictions-stale: data/profiles/predictions/m1.json (missing)
-- FAIL profile-predictions-stale: data/profiles/predictions/m2.json
-- FAIL profile-predictions-decorative: m3/ivs_stic_params_body_digest
=== predictions-content
-- FAIL profile-predictions-empty: model/observable_expected
-- FAIL profile-predictions-empty: model/dependents
-- FAIL profile-predictions-field: other/data/profiles/predictions/model.json
-- FAIL profile-predictions-member: model/ivs_stic_params.inc
-- FAIL profile-predictions-dependents: model
```

The declared-empty pin's three refusals, each a case: a measurement present under `rows 0` is
`profile-predictions-open-stale: rows (printed 1, expected 0)`; an armed pin with nothing measured is
`profile-dependents-compared-zero: 0`; and the pin's absence **arms** the falsifier (fail-closed), so
deleting the pin cannot silence the check. The W21 directory reader, measured:

```
=== predictions-measured-fifo
-- FAIL profile-predictions-measured: model.json (not a regular file)
```

`file(SIZE)` on a FIFO returns 0 without blocking; `file(READ)` and `cmake -E sha256sum` both block on
one, so the size is the stat-before-open probe and the entry is refused by name. The case is also a
hang guard: `run_bounded 20` turns a reader that opened the FIFO into a named selftest failure rather
than a stuck gate.

## A9: the freeze commit, and the `# freeze-commit` follow-up

| commit | what it is |
|---|---|
| `acaf86c8` | **A9**: the 29 prediction files + `data/expected/profile-predictions.ids` + the measurement-open pin + the script + the step's dispatch |
| `d760e41d` | the eight in-step cases, the registry rows (`gates=166 lines=459`) and the rights control's FORBID |
| `7cdcbcd7` | `# freeze-commit=acaf86c87313329ad71f04e44a5cf9f9f5503308`, appended because a commit cannot name itself |

Appending a comment cannot invalidate a pin, and it did not: the 29 digests still recompute at HEAD.
The prediction rows were taken **once** and pinned — so a later generator or profile change can
invalidate a row **without the gate noticing**, which is I14's honest half and is stated here rather
than left to be discovered.

## The ancestry probe: run, recorded, and its missing half named as an obligation

The gate is **history-blind** and CI clones at **depth 1** (`grep -rn fetch-depth .github/` → **0**;
`gate.yml` checks out with no `fetch-depth`), so a gate-time `merge-base` limb would be red on every
shallow clone and on any squash-merge — a `not run` on the very evidence it exists to prove. W19's
split is honoured exactly: **gate** for the pin, **review** for "was it written before the run".

```sh
$ F26=$(sed -n 's/^# freeze-commit=//p' data/expected/profile-predictions.ids)
$ git merge-base --is-ancestor "$F26" HEAD; echo "freeze-is-ancestor-of-head rc=$?"
freeze-is-ancestor-of-head rc=0
$ git log -1 --format=%H -- data/profiles/predictions/
acaf86c87313329ad71f04e44a5cf9f9f5503308
$ for p in $(grep -v '^#' data/expected/profile-predictions.ids | awk 'NF {print $1}'); do
    cmake -E sha256sum "$p" | awk '{print $1"  "$2}'; done \
  | diff - <(grep -v '^#' data/expected/profile-predictions.ids | awk 'NF {print $2"  "$1}')
pins recompute at HEAD
```

`rc=0`, the pinned directory's last commit **is** the freeze commit (no later edit), and all 29 pins
recompute. **The missing half is an obligation, not a pass**: the first measurement commit `M27a` does
not exist yet. Phase 27 must run

```sh
git merge-base --is-ancestor "$F26" "$M27a"
git show --name-only "$M27a" > /tmp/ivs-m27a.files
grep -F -f <(awk '!/^#/ && NF {print $1}' data/expected/profile-predictions.ids) /tmp/ivs-m27a.files
```

(the `grep` must print **nothing**: the git status is captured before the filter reads it) and
**appends** the completed probe by appended note (I9/W9), never by editing this record.

## Counts, each from its own file

| count | file it is read from | at start | now | arithmetic |
|---|---|---|---|---|
| `predictions` | `data/expected/profile-predictions.ids` ∩ `data/profiles/predictions/` | — | **29/29** | numerator = matched digests, denominator = the ledger's measurable rows |
| `predicted` | the pin limb's matched count, spliced into the class segment | **0** | **29** | one file per measurable field; equals `measurable=29` by construction, and the step refuses a disagreement with the class count pin |
| `compared` | `data/profiles/measurements/` | — | **0** | the directory does not exist; the pin declares `rows 0` |
| `differed` | the comparison | — | **0** | legal both ways, never a refusal |
| `gates` | `data/expected/important-gates.ids` | **165** | **166** | +5 rows under ONE new name (`profile-predictions`) |
| `lines` | same file | **454** | **459** | +5 rows |
| `profile-selftest` | `data/expected/profile-selftests.ids` | **17/17** | **25/25** | +8 cases |
| `steps` / `controls` / `faults` / `goldens` / `fields` / `unknown-fields` | their own files | 38 / 420 / 238 / 29 / 155 / 48 | **unmoved** | measured |

```sh
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=166 lines=459
$ sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=166 lines=459
```

**The registry delta against I13, with its arithmetic.** The phase's total recomputes to
`gates 165 → 166`, `lines 446 → 459`: `446 + 6 (26-01) + 2 (26-02) + 5 (26-03) = 459`. **I13's
`lines 449` is unreachable by 10** and `gates 167` is unreachable because this phase mints **one** new
name, not two; 25-CONTEXT pre-authorises the close to record the deviation. This plan's five rows are
the cost of I7 being satisfied for limbs that ship NEW tokens without a committed stand-in.

## The exit line, and the two things this plan did not run

```sh
$ FL=$(mktemp); git ls-files --cached --others --exclude-standard > "$FL.raw"; sort "$FL.raw" > "$FL"
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/profile.sh | tail -1
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
   inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48
   inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21
   discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=25/25 class-vocab=5
   deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

`rc=0`, no `-- FAIL` line on the real tree, and the falsifier's declared-open line printed above the
pass line. The rights control was built by hand (the good tree plus its overlay, minus the prose its
MAKE deletes) and run: `rc=1` with its nine EXPECT tokens, `profile-dependents-partition: 1/8`, and
**zero** `profile-predictions-` lines — the third skip is live and the new FORBID entry keeps it so.

**Not run here, by the dispatch budget:** `sh tools/gate.sh`, `dash tools/gate.sh` and the container
gate (`tools/gate-linux.sh`). This plan changes gate code, so **W16 makes the container gate the
orchestrator's phase-exit obligation** — log copied first, one `ivs-<purpose>` container at a time, or
a visible `not run: <reason>`, never a pass.

## The charge

Priced from this plan's own start commit, in seconds of gate time: **8 in-step cases × 0.05 = 0.40**,
**5 registry rows × 0.005 = 0.025**, **29 `cmake -E sha256sum` recomputations = 0.13** (measured
0.12 s), **the script's process start = 0.02** → **0.575**, priced **0.58**. Against the 1.18 line that
is **−51 percent**; the phase total is `0.45 + 0.11 + 0.58 = 1.14` against 1.18 and the 1.295 hard line,
so no lever and the pre-committed order (cost scoping §4.1 L1–L6) is untouched.

## Claims

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

A prediction row is evidence tier **none** — a pre-registration is not evidence — so nothing here mints.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] `get_property` on an absent property left the out-variable unset**
- **Found during:** Task 2, the falsifier's key lookup
- **Issue:** the key sets were GLOBAL properties, so a missing key read the **previous** iteration's
  value and the script died with `list GET given empty list` instead of printing `prediction-missing`
- **Fix:** the prediction and measurement sides are two **aligned lists** (`pkeys`/`pinfo`,
  `mkeys`/`mobs`) with `list(FIND)` lookups and index loops
- **Files modified:** `tools/check/profile-predictions.cmake`
- **Commit:** `d760e41d`

**2. [Rule 1 - Bug] `string(JSON ... ERROR_VARIABLE)` sets the variable to `NOTFOUND` on success**
- **Found during:** Task 1, the content limb's first run
- **Issue:** every key of every file reported `profile-predictions-empty` (232 refusals) because
  `if(NOT kerr STREQUAL "")` is true for the `NOTFOUND` marker
- **Fix:** test the error variable with `if(kerr)`, which is false for `NOTFOUND` and for an undefined
  variable and true only for a real error message
- **Files modified:** `tools/check/profile-predictions.cmake`
- **Commit:** `acaf86c8`

**3. [Rule 3 - Blocking issue] `predictions-stale` was unreachable: a kind refusal exits before the limb**
- **Found during:** Task 2, first harness run
- **Issue:** the three-measurable-row fixture fired the kind's own `profile-dependents-inert-zero` in
  `hook_finish`, and the step's `[ "$rc" -eq 0 ] || exit 1` after the discharge stats aborts **before**
  the class segment — so the pin limb never ran (measured)
- **Fix:** `_pd_ledger_multi <n>` now always writes one inert row beside its `n` measurable rows, so
  `inert-keys=1` and the partition closes; the case's class pin moved to `4 4 1 3 0 0 3`
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `d760e41d`

### Departures from the plan's text

**4. [Rule 4 - recorded, not auto-fixed] the `_want`/`_ok`/`_forbid` contract became newline-separated**
The plan said "26-01 already extended `_want` into the three-part contract; this task only uses it".
It could not: `_want` was matched with ONE `grep -F -e "$_want"` and `_ok`/`_forbid` were word-split
with `for`, so no expectation could carry a space — and `prediction-missing: model/d-2` and
`-- FAIL ... (printed 1, expected 0)` both do. All three are now newline-separated lists read by
`_all_present`/`_any_present`; every pre-existing value was already single tokens or newline-separated
tokens, so the split is byte-compatible and all 17 earlier cases still pass unmodified.

**5. [Rule 4 - recorded] the `# freeze-commit` line carries a four-line comment after it**
The plan specified the single `# freeze-commit=<sha>` line. The header sentence that promised it was
written before the sha existed, so the follow-up commit appends the line **and** states what it is and
which half of W19 it discharges. No pinned digest moves (29/29 recompute).

**6. [Rule 4 - recorded] `_pd_ledger_multi` gained the inert row, and `_pd_*` writers were added**
The plan named `_pd_ledger_multi <n>` and "the four `cmake/Ivs{G}Table.cmake` stubs are already in the
base tree"; the fixture writers `_pd_prediction`, `_pd_pin`, `_pd_measurement` and `_pd_measopen` are
this plan's, because each case must build a valid prediction/measurement/pin without repeating five
here-documents. They live in the step's own harness, so no gate step and no control directory moved.

**7. [Rule 4 - recorded] the empty regular file lands on `(not a regular file)`**
`file(SIZE)` is the only non-blocking stat available, and it cannot distinguish a FIFO from an empty
regular file. A 0-byte measurement file is refused with the same token; the script's header says so
plainly rather than claiming a distinction the probe cannot make.

## Auth gates

None.

## Open items

1. **`M27a` does not exist**, so the ancestry claim's second half is unproven. Phase 27 runs the two
   recorded commands against its first measurement commit and **appends** the completed probe (I9/W9).
2. **`compared=0 differed=0` is the DECLARED state**, not a measurement: Phase 27 flips
   `data/expected/profile-measurements-open.ids` to `rows N` in the same commit as its first measurement
   row, which is also the commit the ancestry proof is taken against.
3. **`compared`/`differed` are parsed and guarded but not spliced** into the pass line — they are Phase
   27's exit tokens (I14). Phase 27 adds them where `predicted=` sits.
4. **A prediction row can be invalidated without the gate noticing** (a generator or profile change
   moves a member and the pin still matches). I14's honest half; the Phase 27 measurement is what
   detects it, and a difference is legal both ways by design.
5. **`gates=166 lines=459` against I13's `167/449`** — the close records the deviation; `gates 167`
   needs a second new name this phase did not mint, and `lines 449` was short by 10.
6. **The full gate, both shells, and the container gate are the orchestrator's phase-exit run** (the
   dispatch budget forbade them here). W16 makes the container gate mandatory for this plan because it
   changes gate code.
7. **The 31 parked records-debt rows keep their owners** (R16, D-74); nothing here touches them.
8. **`deferred=0` stands** and three of the four deferral words are therefore uncited — the close
   repeats that sentence rather than implying the vocabulary was used.

## Self-Check: PASSED

- `data/profiles/predictions/` holds 29 `.json` files; `data/expected/profile-predictions.ids` holds 29
  pin lines and one `# freeze-commit=` line; all 29 digests recompute at HEAD.
- `acaf86c8` (the freeze), `d760e41d` (the cases and the registry) and `7cdcbcd7` (the freeze-commit
  line) are all ancestors of HEAD.
- `sh tools/check/steps/profile.sh` → rc 0, `profile-selftest=25/25`, `predicted=29`,
  `partition=48/48`, no `-- FAIL` line.
- `sh tools/check/steps/important-gates.sh` → `gates=166 lines=459`, matching the count pin.
- `git diff --name-only b82676cb..HEAD -- data/profiles/` names only `data/profiles/predictions/`
  (I12: no profile file added).
- `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `fields=155`, `unknown-fields=48` unmoved.
- Every `/tmp` tree, FIFO and scratch copy this plan created is gone: `ls -d /tmp/ivs-ctl
  /tmp/ivs-dbg-self` prints nothing, `ls -d "${TMPDIR:-/tmp}"/profile.*` prints nothing (the step's own
  EXIT trap), and the fixture scripts and logs were removed in the same command that made them. The one
  file kept is `/tmp/ivs-26-03.start` (this plan's start sha, which the plan's own verify reads). The
  other 62 `/tmp/ivs-*` entries are earlier phases' gate logs and scratch roots and were **not**
  created here; they were left alone rather than deleted on someone else's behalf. No container, image
  or volume was started, so all three `docker` filters are empty.
