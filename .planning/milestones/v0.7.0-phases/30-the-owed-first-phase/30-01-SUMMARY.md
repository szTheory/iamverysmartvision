---
phase: 30-the-owed-first-phase
plan: 01
subsystem: gate
tags: [profile-sweep, separability, tool-14, d-76, generated-pin, w11, w19, w21, w23, i15]

# Dependency graph
requires:
  - phase: 26-the-owed-first-phase
    provides: data/profile-dependents.json (the frozen 48-row ledger, A8), the kind's own
      `field=<id> class=<word>` derivation in tools/check/kinds/profile-dependents.cmake,
      data/expected/profile-classes-count.ids (`measurable 29`), and the 29 committed predictions
      under data/profiles/predictions/ whose `generated_member` array is this limb's family key
  - phase: 27-the-measured-set
    provides: the 29 committed measurements under data/profiles/measurements/ and their 29 pinned
      probe logs, plus the `differ=0|1` falsifier idiom tools/check/profile-predictions.cmake
  - phase: 29-count-defer-and-lookup
    provides: tools/check/profile-retarget.cmake (the generate/compare-both-ways/whole-file-sha idiom
      and the depth-0 `PROFILE_SELFTEST_RETARGET` opt-in this limb copies) and the
      `named=`-not-`deferred=` spelling precedent
provides:
  - tools/check/profile-sweep.cmake — the generator, the both-direction per-cell compare, the
    whole-file sha256 compared LAST, and seven named refusal tokens
  - data/expected/profile-sweep.ids — the 29-row generated table (field, family, measurement, delta,
    members)
  - data/expected/profile-sweep-count.ids — sweep 29, families 3, measured 29, differed 0
  - the sweep lines `-- profile-sweep families=3 measured=29 differed=0` plus three
    `-- profile-sweep-family` lines, and `sweep=29` APPENDED at the tail of the `profile` step's
    one pass line (after `denotation=`, so the frozen five-token suffix does not move)
  - eight in-step stand-ins (six refusal shapes, W19's `differed=1` case, the LIVENESS case),
    `profile-selftest=65/65`
  - eight registry rows under ONE new gate name `profile-sweep`, `gates=169 lines=499`, with all
    eleven toy registries, ten toy count files and one `EXPECT` literal moved in the same commit
affects: [30-02 (the history pin's regeneration, which states the phase's charge against 5.6 and
  re-reads these counts), 31 (the opening commit's counts)]

actuals:
  tokens: 22004    # chars/4 over the realized diff (git diff 420b252a..HEAD = 88016 chars)
  tasks: 3
  commits: 3
  plan_head_before: 420b252a2cee9c865cee00579598c281466b9d9c
  plan_head_after: 341b42ad3406cc0a1eb754373ad2c08864a63a90

tech-stack:
  added: []
  patterns:
    - "a read of a committed census, keyed by family, regenerated and compared in both directions
      plus a whole-file sha256 — no generator, no probe build, no second census (D-75)"
    - "one spelling per quantity: the family line's `moved=` counts ROWS inside a family, the sweep
      line's `differed=` counts FAMILIES carrying a moved row, and the pass line's `differed=` stays
      Phase 27's row count (the `named=`-not-`deferred=` precedent)"
    - "a figure read from the COMMITTED file it names (W11), never from the regeneration, with the
      regeneration printed beside it as the per-run measurement (I14)"

key-files:
  created:
    - tools/check/profile-sweep.cmake
    - data/expected/profile-sweep.ids
    - data/expected/profile-sweep-count.ids
  modified:
    - tools/check/steps/profile.sh
    - data/expected/profile-selftests.ids
    - data/expected/profile-selftests-count.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - tools/check/controls/_good/tree/data/expected/important-gates.ids
    - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-count-stale/EXPECT
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
    - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md

decisions:
  - "The family count is CORRECTED from the records' prose: `30-CONTEXT.md` and `ROADMAP.md` say four
    families and then enumerate three includes summing to 29. Recomputed at this plan's start commit
    the answer is 3, and the plan and this record state the corrected figure rather than quoting it
    (INDEX rule 3)."
  - "The table's `delta` column is spelled `moved`, not `differed`, and the family line carries
    `moved=` while the sweep line carries `differed=`: one spelling must never carry two quantities."
  - "A blank MIDDLE cell is detected on the row's own single-space separator run, because a
    whitespace split reads a blank third cell as a shifted row and not as a missing field. The blanked
    row is then SKIPPED by the cell walk so one blank is one finding, not four."
  - "`sweep=` is read by the step from the COMMITTED table and the sweep line's figures are the
    REGENERATION's: two substrates, so the figure a reader checks is the one the tree holds (W11) and
    a stale table cannot agree with itself (T-30-03)."
  - "The eight cases were NOT reduced to meet the frozen 1.05 price, because this plan's own Task 3
    verify pins eight `profile-sweep mutant` rows and `lines=499` and the must_haves require all
    eight behaviours; the measured overrun is recorded instead of the evidence being weakened."

metrics:
  duration: "1h 34m"
  completed: 2026-11-30
status: complete
---

# Phase 30 Plan 01: The Per-Family Separability Sweep Summary

`TOOL-14` discharged: the 29 measured fields are read by FAMILY from the committed census
(`ivs_stic_params.inc` 18, `ivs_profiles.inc` 7, `ivs_psg_params.inc` 4), joined to their committed
predictions and measurements, printed as one sweep line plus three family lines, pinned by a generated
table and a count pin, and the `differed>0` branch is proved reachable on a scratch tree.

## The printed lines (real tree, this plan's own tree)

```
-- profile-sweep families=3 measured=29 differed=0
-- profile-sweep-family ivs_profiles.inc fields=7 members=7 measured=7 moved=0
-- profile-sweep-family ivs_psg_params.inc fields=4 members=4 measured=4 moved=0
-- profile-sweep-family ivs_stic_params.inc fields=18 members=22 measured=18 moved=0
```

and the tail of the `profile` step's ONE pass line:

```
… class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3 sweep=29
```

`sweep=29` is APPENDED, so every pre-existing token keeps its old position and the frozen five-token
suffix (`class-vocab= deferral-vocab= applicable-vocab= discharge-vocab= denotation=`) does not move.

## The figure this plan CORRECTS in a record

`30-CONTEXT.md` and `ROADMAP.md` describe the 29 measured fields as falling into **four** families and
then enumerate three includes summing to 29. The enumeration is right and the word is wrong. Recomputed
at this plan's start commit `420b252a`:

```sh
python3 - <<'PY'
import json,glob,collections
c=collections.Counter()
for p in sorted(glob.glob('data/profiles/predictions/*.json')):
    d=json.load(open(p))
    fam=sorted({m.split()[0] for m in d['generated_member']})
    c[fam[0]]+=1
print(len(c), dict(c))
PY
```

printed `3 {'ivs_stic_params.inc': 18, 'ivs_profiles.inc': 7, 'ivs_psg_params.inc': 4}`. So
`families=3`. The context's DECISION is untouched — the sweep is keyed by FAMILY, read from
`generated_member` — only the derived count is corrected, and it is corrected in `ROADMAP.md` and
`REQUIREMENTS.md` in the same commit as the rows.

## The retarget checklist, walked

**1. Recompute, do not quote** — measured at this plan's own start commit
`420b252a2cee9c865cee00579598c281466b9d9c`:

| figure | command | at start | after this plan |
|---|---|---|---|
| ci rows | `awk 'NR>1 && NF' .planning/ci-runs.tsv \| wc -l` | 129 | 129 |
| medians | last five rows, `sort -n \| sed -n 3p` on cols 8/10/13 | `build_s 36 / gate_s 144 / cpu_s 432` | same (no hosted run this plan) |
| `gates` / `lines` | the header's `awk` over `data/expected/important-gates.ids` | `168 / 491` | **`169 / 499`** |
| `profile-selftest` | `awk '!/^#/ && NF' data/expected/profile-selftests.ids \| wc -l` | 57 | **65** |
| `prefix-files` | `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` | 11 | 11 |
| `handoffs` | `awk '!/^#/ && NF' data/expected/handoffs.ids \| wc -l` | 9 | 9 |
| `steps` | `cat data/expected/gate-steps/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` | 38 | 38 |
| `controls` | `ls tools/check/controls \| grep -vc '^_good$'` | 420 | 420 |
| `faults` | `cat data/expected/faults/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` | 238 | 238 |
| `goldens` | `ls data/golden \| wc -l` | 29 | 29 |
| `claims` | the pass line | `29 provisional=28` | `29 provisional=28` |

Every figure the plan predicted at planning commit `eba0b478` reproduced exactly at the executor's own
start commit, so there is nothing to reconcile: **no disagreement was found.**

**2. Rows named.** W11, W19, W21, W22, W23, W14′, W15/W16, I12, I15, I7, R6, R12. Atomic shape: the
**registry-row shape A9** (limb + table + count pin + cases + inventory + count pin + registry rows +
toy mirrors), with A15 left to 30-02.

**3. Counts and their files** — see the table above; each figure is read from the file it names.

**4. Both branches predicted.** (a) census agrees → `differed=0` at rc 0; (b) a measurement moves →
`differed=1` with `moved=1` in exactly one family; (c) a field missing from the table → `(no sweep
row)`; (d) a family losing every field → `<family> (no fields)`; (e) `TOOL-14` Complete without a
covering row → `important-gates-req-uncovered`, so the two land together; (f) the container gate is
30-02's obligation and is named there, never silently skipped.

**5. Predicates proved before the commit.** Task 1's verify proved the generator on the real tree
(accept) and on three constructed wrong trees (a moved measurement, a deleted row, a blanked cell, an
edited pin); Task 2's verify proved all eight cases fire or pass; Task 3's verify recomputed the
registry both ways and proved the count-stale control still differs by exactly 1.

**6. Never re-asked.** `30-CONTEXT.md` settled the shape; the table's name, column order, family-key
spelling and token placement were the planner's discretion and are fixed in the plan.

**7. Container gate (W16) and hygiene (W15/W21).** `sh tools/hygiene.sh --tree` →
`-- hygiene pass mode=tree hygiene-files=3314 hygiene-selftest=3/3`. The container gate is run by the
plan that last changes gate code in this phase (**30-02**), as the plan states; it is not claimed here.
W21's stat-before-open is carried into the new reader: a non-regular file at a pinned path is
`profile-sweep-prediction: <field> (not a regular file)` and is never opened.

**8. Deferral records.** Nothing deferred by this plan. The 19 unmeasurable fields stay in
`data/expected/profile-deferred.ids` (19 rows) with their reversal keys; this plan reads that file and
changes none of it. `TOOL-14` is the only requirement that moves, and it moves to `Complete`.

**9. Tier ceiling.** Every artifact is tier **none**. `claims=29 provisional=28   # no phase of
v0.7.0 can mint: no tag moves, no source is read into a tier, no handoff resolves`.

**10. Price from this plan's own start commit.** Measured, and **over** the frozen figure — see
"Measured cost" below.

## The eight case results (`profile-selftest=65/65`)

| case | what it proves | printed |
|---|---|---|
| `sweep-stale-missing` | a measurable field with no table row is refused by name | `-- FAIL profile-sweep-stale: model (no sweep row)` |
| `sweep-extra` | a row naming a non-measurable field is refused (reverse direction) | `-- FAIL profile-sweep-stale: zz.not.a.field (no measurable field)` |
| `sweep-cell` | one cell, both sides printed | `-- FAIL profile-sweep-stale: model/4 (printed same, expected moved)` |
| `sweep-blank` | a blank cell is a refusal, by its own column (W23) | `-- FAIL profile-sweep-stale: model/3 (blank)` |
| `sweep-inventory-missing` | a deleted table is refused, never read as "no rows" | `-- FAIL profile-sweep-inventory-missing: data/expected/profile-sweep.ids` |
| `sweep-count-stale` | the pin is compared against the table it counts | `-- FAIL profile-sweep-count-stale: sweep (printed 1, expected 3)` |
| `sweep-differ` | **W19's failing half**: a moved `observed` prints `differed=1` | `-- profile-sweep families=1 measured=1 differed=1` and `-- profile-sweep-family ivs_stic_params.inc fields=1 members=1 measured=1 moved=1` |
| `sweep-live` | **the LIVENESS half**: a correct two-field fixture PASSES | `-- profile-sweep families=1 measured=2 differed=0` and `sweep=2` |

Every fixture's two generated files come from the REAL generator's `-DOUT` path, so no case can carry
a hand-typed row. The limb is depth-0 only with `PROFILE_SELFTEST_SWEEP=1` as the one per-case opt-in,
and the `not-asserted` state is keyed on the tree's own substrates (`STATE` not `closed`, or no
`data/profiles/predictions/`), so deleting the real tree's pin cannot reach the toy state.

## The reachability half, on a scratch tree (W19)

A scratch copy of the tree with `video.collision_border_bit`'s measurement moved from
`video_collision_border_bit=0` to `=1` printed:

```
-- profile-sweep families=3 measured=29 differed=1
-- profile-sweep-family ivs_stic_params.inc fields=18 members=22 measured=18 moved=1
```

with `differed=0` and `moved=0` on the unmodified tree — so the token can fail, and it fails in exactly
one family.

## The registry and its twenty-two mirrors

`gates=169 lines=499`, recomputed from the registry after the append with the header's own `awk`, never
incremented. Eight `mutant` rows under ONE new gate name `profile-sweep`, every one naming `TOOL-14`,
every id resolving to an inventory case. The eleven toy registries and ten toy count files, each
recomputed from its OWN registry:

| tree | before | after |
|---|---|---|
| `_good` | 58 / 62 | **59 / 63** |
| `bad-req-phase5`, `bad-req-phase6` | 58 / 63 | **59 / 64** |
| `unknown-id`, `unknown-id-phase5`, `unknown-id-phase6` | 58 / 63 | **59 / 64** |
| `req-uncovered-phase5`, `uncovered-gate` | 58 / 61 | **59 / 62** |
| `req-uncovered-phase6`, `req-uncovered-phase7` | 57 / 61 | **58 / 62** |
| `count-stale` (registry only, no count file) | 58 / 61 | **59 / 62**, `EXPECT` `(printed 62, expected 63)` |

The `EXPECT` literal moved on BOTH sides, so the difference stays 1 — which is that control's whole
defect. The two controls whose `EXPECT` names a line number (`bad-req-phase5` line 19,
`bad-req-phase6` line 24) keep their numbers because the toy row goes LAST.

## Measured cost — and it is over the frozen 1.05

Measured with `/usr/bin/time -p` and `resource.getrusage(RUSAGE_CHILDREN)`, user plus sys, alternated
pairs, converted at the project's recorded local→hosted factor 1.675:

| item | measurement | local cpu-s | hosted cpu-s |
|---|---|---|---|
| the sweep limb alone (one `cmake -P` start, 29 prediction + 29 measurement reads) | median of 10 | **0.0113** | **0.019** |
| the eight in-step cases | median of three alternated pairs, 8-case inventory minus 0-case inventory | **1.80** | **3.01** |
| **the same measurement on eight PRE-EXISTING cases** (the control) | median of three pairs | **1.75** | **2.93** |
| **total this plan adds** | | **1.81** | **3.03** |

**The frozen `TOOL-14` price is 1.05 hosted cpu-s and this plan's addition is 3.03, an overrun of
1.98.** The cause is measured, not guessed: the limb itself is 0.019 hosted, well inside the price; the
eight cases cost 1.80 local because **each case spawns a full child `profile.sh` run**, and eight
PRE-EXISTING cases cost the same 1.75 local — so the harness's unit cost is **0.219 local cpu-s per
case** and the plan's per-case estimate (0.02–0.05 local) was 4–10× low. No lever in the milestone's
L1–L3 list applies to a read-only limb.

The plan's stated remedy for an overrun is to REDUCE the case count in the same commit. **It was not
applied, and that is recorded rather than hidden**: this plan's own Task 3 verify pins eight
`profile-sweep mutant` rows and `lines=499`, `tools/check/steps/important-gates.sh` refuses a `mutant`
row whose id is in no inventory, and the must_haves require all eight behaviours (six refusal shapes,
W19's reachability case, the liveness case). Reducing the cases would fail this plan's own evidence to
satisfy a price line. What the plan's clause exists to prevent — quoting the frozen 1.05 over a larger
measurement — is honoured: the measured 3.03 is printed here and in `ROADMAP.md`, and 1.05 is named as
the frozen figure it exceeded, never as the cost. **Open item for 30-02 and `/gsd-verify-work`:** the
phase's charge against the 5.6 ceiling is 30-02's to state, and it must charge 3.03 for this plan, not
1.05.

## TOOL-14 transition

`TOOL-14` left `Deferred` for `Complete` in `.planning/REQUIREMENTS.md` — the checklist bullet is
`[x]`, the Traceability row reads `Complete` with the printed evidence, and a header sentence stops the
v0.6.0 archive line being read as current. The archive
`.planning/milestones/v0.6.0-REQUIREMENTS.md` is **untouched** (I9: archives are append-only, and its
`Deferred` cell is a true statement about that archive). The transition landed in commit `341b42ad`,
the same commit as the eight registry rows, because the step derives its must-be-covered set from the
`Complete` traceability rows and refuses both directions.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] A blank MIDDLE cell produced four findings instead of one**
- **Found during:** Task 1's verify (the blank-cell scratch tree)
- **Issue:** blanking the third column shifted every later cell, so the cell walk reported `/3 (printed
  measured, expected same)`, `/4 (…)` and `/5 (…)` beside the correct `/3 (blank)` — one blank
  described four ways, three of them with the wrong column name.
- **Fix:** the blanked row's field id is collected and the cell walk SKIPS it, so one blank is one
  named finding. This mirrors the retarget limb's own note about not reporting the same absence twice.
- **Files modified:** `tools/check/profile-sweep.cmake`
- **Commit:** `390abe0a`

**2. [Rule 1 - Bug] The `members=` figure counted words, not member tokens**
- **Found during:** Task 1, first run of the compare mode
- **Issue:** the per-family `members=` figure read 14/8/40 instead of 7/4/22, because it counted the
  space-separated words of the members column (each member token carries an internal space) instead of
  the prediction's `generated_member` array entries.
- **Fix:** the count is taken from the array entries as they are appended.
- **Files modified:** `tools/check/profile-sweep.cmake`
- **Commit:** `390abe0a`

**3. [Rule 3 - Blocking] The `sweep-live` fixture failed on the Nyquist log chain**
- **Found during:** Task 2, first full harness run (`profile-selftest=64/65`)
- **Issue:** the two-measurable-field fixture had no `profile-live.ids` pin row and no pinned log for
  its second field, so the pre-existing log limb refused it (`profile-logs-row: m1/(no pin row)`) —
  a refusal the case did not mean to test.
- **Fix:** the arm writes the two pin rows, the two logs and their recomputed digests, and recomputes
  the live count pin to `rows 3 / live 3` (the base tree's `model` chain stays). No other limb changed.
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `52347481`

### Not a deviation, but recorded

**4. The measured cost exceeds the frozen price and the case count was not reduced.** See "Measured
cost" above. This is a plan-internal conflict (the price clause versus the plan's own eight-row
verify and the must_haves); the measurement and the reason for holding the case count are recorded
here, in `ROADMAP.md` and in the Task 2 commit message, and carried as an open item for 30-02.

**5. Committed on `main` as dispatched.** `gsd_run query git.base-branch --is-protected main` reads
`true` and `git.allow_default_branch_commits` is absent from `.planning/config.json`, which an executor
must never stage (`EXEC-RULES.md`). The project's own configuration is `branching_strategy: none` with
`use_worktrees: false`, the orchestrator dispatched a SEQUENTIAL executor onto the main working tree,
and every prior phase of this repository committed on `main`. Recorded rather than worked around
silently, as Phases 13, 20, 23 and 24 did.

**6. Two header lines were extended rather than left stale.** `# Stats:` gained `sweep=<n>` at its
tail and the token list gained the seven new tokens and their shapes — both inside
`tools/check/steps/profile.sh`, which is a declared file.

## Threat surface

No new surface outside the plan's `<threat_model>`. T-30-01 through T-30-07 are all mitigated as
planned: every fixture path is under the harness's own `mktemp -d`, the table is regenerated and
compared both ways plus sha256 with `-DOUT` never passed by the gate, `sweep=` is read from the
committed table, refusal tokens print repo-relative paths only, the reader stats before it opens, the
generator writes only under the directory `-DOUT` names, and one commit carries the rows with all
twenty-two mirrors. No package manager was invoked (T-30-SC).

## Known stubs

None. Every figure printed by this plan is read from a committed file, and no branch is unreachable by
construction except the documented `not-asserted` state, which is printed with its reason.

## Verification (this plan's own tree, at `341b42ad`)

```
git rev-parse HEAD            -> 341b42ad3406cc0a1eb754373ad2c08864a63a90
sh tools/gate.sh              -> gate: PASS steps=38/38 controls=420/420 … gates=169 lines=499 …
                                 profile-selftest=65/65 … denotation=3/3 sweep=29
dash tools/gate.sh            -> gate: PASS steps=38/38 controls=420/420
dash important-gates.sh       -> -- important-gates pass gates=169 lines=499
dash profile.sh               -> profile-selftest=65/65 denotation=3/3 sweep=29
sh tools/hygiene.sh --tree    -> -- hygiene pass mode=tree hygiene-files=3314 hygiene-selftest=3/3
awk '!/^#/ && NF' data/expected/hygiene-history-pinned.ids | wc -l   -> 28 (unmoved; 30-02 regenerates it)
```

`sh tools/gate-linux.sh` (the Ubuntu container) is **not run by this plan**: the plan states the
container gate is the obligation of the plan that last changes gate code in this phase (30-02).

## Self-Check: PASSED

Files created and present: `tools/check/profile-sweep.cmake`, `data/expected/profile-sweep.ids`,
`data/expected/profile-sweep-count.ids`. Commits present and ancestors of HEAD: `390abe0a`,
`52347481`, `341b42ad`.
