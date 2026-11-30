---
phase: 29-count-defer-and-lookup
plan: 01
subsystem: gate
tags: [profile-dependents, retarget-lookup, deferred-list, generated-pin, w18, w23, c7, ev-10]

# Dependency graph
requires:
  - phase: 26-the-measured-set
    provides: data/profile-dependents.json (the frozen 48-row ledger, A8), the class derivation in
      tools/check/kinds/profile-dependents.cmake, data/expected/profile-classes-count.ids, the three
      closed vocabularies, and tools/check/profile-predictions.cmake (the falsifier idiom this script
      copies)
  - phase: 27-the-measured-set
    provides: data/profiles/predictions/*.json (the 29 committed predictions whose `dependents` key is
      the lookup's fourth column) and the depth-guard precedent (PROFILE_SELFTEST_GENERATOR)
provides:
  - tools/check/profile-retarget.cmake — the generator, the both-direction per-cell compare, the
    whole-file sha256 comparison and the seven named refusal tokens
  - data/expected/profile-retarget.ids — the 48-row lookup a retarget reads (W1's replacement, C7)
  - data/expected/profile-deferred.ids — the 19 fields this tree cannot measure, each with its missing
    mechanism and its reversal key
  - data/expected/profile-reversals.ids — the 3 reversal conditions, one per (class, discharge) pair
  - data/expected/profile-retarget-count.ids — lookup-rows 48, deferred-named 19, reversal-words 3
  - the pass line `… measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29
    partition=48/48 …` and the measurement line `-- profile-retarget rows=48 named=19
    none-measured=19 dependents=12 reversal-words=3`
  - ten in-step stand-ins (nine refusals + the liveness case), `profile-selftest=57/57`
  - nine registry rows under the one new gate name `profile-retarget`, `gates=168 lines=490`
affects: [29-02 (the audit of the 19 and the stale-text sweep), 29-03 (the close, D-76, the release
  line, and the tenth case's registration under EV-10)]

actuals:
  tokens: 24280    # chars/4 over the realized diff (git diff 5b07e837..HEAD = 97119 chars)
  tasks: 3
  commits: 3
  plan_head_before: 5b07e8371d89449aec8ab30d706e31367f6411df
  plan_head_after: 831614d9

tech-stack:
  added: []
  patterns:
    - "A generated `.ids` file compared back to its own regeneration on every gate run, per cell in
       both directions AND by whole-file sha256 last, so a hand-edited row is a red gate and not an
       update"
    - "A figure with TWO substrates: `deferred-named` is the deferred file's own row count AND the class
       pin's arithmetic (policy-refused + inert-gated + inert-adjudicated), so it cannot be a count that
       agrees with itself"
    - "One read of the kind's `-- field=<id> class=<word>` output feeds two files (`$tmp/measurable.ids`
       and `$tmp/classes.ids`), so the class column is never a second derivation"
    - "A fixture's generated files come from the REAL generator via `-DOUT`, so no case can carry a
       hand-typed row the generator would not produce"

key-files:
  created:
    - tools/check/profile-retarget.cmake
    - data/expected/profile-retarget.ids
    - data/expected/profile-deferred.ids
    - data/expected/profile-reversals.ids
    - data/expected/profile-retarget-count.ids
  modified:
    - tools/check/steps/profile.sh
    - data/expected/profile-selftests.ids
    - data/expected/profile-selftests-count.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - the eleven toy registries and the ten toy count files under tools/check/controls/
    - tools/check/controls/important-gates-count-stale/EXPECT

key-decisions:
  - "The lookup is GENERATED and pinned, never hand-written: the gate regenerates the 48 rows from the
     ledger on every run and compares them cell by cell in both directions AND by whole-file sha256, so
     a committed row cannot drift from the ledger it came from"
  - "`deferred-named=19` is NOT the class pin's `deferred=0`: an equality with a constant cannot fail.
     The 19 are the rows the ledger cannot measure (13 policy-refused + 5 inert-gated + 1
     inert-adjudicated), and `deferred=0` prints unchanged immediately before them so the two figures
     cannot be read for each other"
  - "The measurement line spells the ledger's 19 as `named=`, never `deferred=`: reusing the class pin's
     token for a different quantity would undercut the reason the two figures are adjacent"
  - "The reversal vocabulary is generated from the (class, discharge) pairs the deferred rows hold, and
     every key must RESOLVE in it — checked in both directions, so deleting a condition is a finding"
  - "Nine registry rows name TOOL-13, not EV-10: the lookup and the deferred list are readings of the
     ledger TOOL-13 froze, and EV-10 is not `Complete` until 29-03, so a row naming it today would be
     `important-gates-unknown-id`. The tenth case's registration is named as 29-03's in the appended
     block rather than left to be counted as a loss"
  - "The limb is depth-0 only with `PROFILE_SELFTEST_RETARGET=1` as the per-case opt-in, on the
     PROFILE_SELFTEST_GENERATOR precedent: 57 child runs would each pay a cmake start for a limb that is
     a gate, not a fixture"
  - "A deferred row whose class is `deferred` (a legal word, 0 rows here) is refused as
     `profile-deferred-stale: <field> (no deferred row)` rather than dropped: that word names no missing
     mechanism and no reversal condition these vocabularies can spell"

patterns-established:
  - "Generated-and-pinned data: the file a check reads is the file the check regenerates, compared both
     ways and by digest"
  - "Two-substrate counts: every new printed figure names its file AND is cross-checked against a
     different file's arithmetic"

# EV-10 is ADVANCED by this plan and flips to Complete in 29-03, which owns the traceability row, the
# tenth case's registration under EV-10 and the exit line. Marking it completed here would be a false
# record: the plan says so itself, and a registry row naming a Pending requirement is refused.
requirements-completed: []
requirements-advanced: [EV-10]

# Coverage metadata (#1602)
coverage:
  - id: D1
    description: "The 48-row retarget lookup is generated from the ledger and pinned, and the gate
      refuses a drift by field name, by cell and by whole-file digest"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "sh tools/check/steps/profile.sh — pass line carries lookup-rows=48 and
          `-- profile-retarget rows=48`; `-- FAIL profile-retarget-stale: <field> (no lookup row)` and
          `(no ledger row)` each reachable on a scratch tree"
        status: pass
      - kind: unit
        ref: "tools/check/steps/profile.sh#retarget-stale-missing / retarget-extra / retarget-blank /
          retarget-cell / retarget-inventory-missing / retarget-count-stale"
        status: pass
    human_judgment: false
  - id: D2
    description: "The 19 unmeasurable fields are named from the ledger, each with its missing mechanism
      and its reversal key, and `deferred-named=19` prints adjacent to the unmoved `deferred=0`"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "sh tools/check/steps/profile.sh — `deferred=0 deferred-named=19 lookup-rows=48` on one
          line; `-- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3`"
        status: pass
      - kind: unit
        ref: "tools/check/steps/profile.sh#deferred-stale-missing / deferred-extra / deferred-reversal /
          retarget-live"
        status: pass
    human_judgment: false
  - id: D3
    description: "The new limb is registered under one new gate name with nine rows, and every toy
      mirror moved with its own figure recomputed from its own tree"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "sh tools/check/steps/important-gates.sh — `-- important-gates pass gates=168 lines=490`"
        status: pass
      - kind: integration
        ref: "sh tools/gate.sh and dash tools/gate.sh — `gate: PASS steps=38/38 controls=420/420 …
          gates=168 lines=490 profile-selftest=57/57`, byte-identical pass lines"
        status: pass
      - kind: integration
        ref: "sh tools/gate-linux.sh (Ubuntu 24.04, gcc 13.3, cmake 3.28) — `gate-linux: exit 0`"
        status: pass
    human_judgment: false

metrics:
  duration: 78min
  completed: 2026-11-29
status: complete
---

# Phase 29 Plan 01: the retarget lookup and the deferred list, generated from the ledger

**The 48-row retarget lookup and the 19-field deferred list are generated from
`data/profile-dependents.json` on every gate run and compared back to their committed files cell by
cell and by whole-file sha256, so W1's hand-written per-field search now reads a row from
`data/expected/profile-retarget.ids` (`lookup-rows=48`) and the 19 unmeasurable fields are named with
their missing mechanism and their reversal key (`deferred-named=19`) beside the unmoved `deferred=0`.**

## Performance

- **Duration:** 78 min (3 task commits + the both-shell gate, the container gate and the hygiene run)
- **Started:** 2026-11-29
- **Completed:** 2026-11-29
- **Tasks:** 3 of 3
- **Commits:** 3 (measured: `git rev-list --count 5b07e837..HEAD`)

## Recompute, do not quote (GUARDRAILS-v0.6 §2, walked before the first edit)

Measured at this plan's start commit `5b07e837`, and again after each commit:

```sh
git rev-parse HEAD                       -> 5b07e8371d89449aec8ab30d706e31367f6411df
awk '...' data/expected/important-gates.ids -> gates=167 lines=481
awk '!/^#/ && NF' data/expected/profile-selftests.ids | wc -l   -> 47
python3 -c '...Counter((applies, reason, discharge))...'        -> 48 rows =
   29 generator-read/none/gate + 13 generator-read/policy-refused/gate
 +  5 generator-unread/none/gate + 1 generator-unread/none/review
```

Every figure below was recomputed from its own file after the commit that moved it, never incremented:

| count | file it is read from | before | after | arithmetic |
|---|---|---|---|---|
| `lookup-rows` | `data/expected/profile-retarget.ids` | absent | **48** | one row per ledger field |
| `none-measured` | that file's fourth column | absent | **19** | 48 - 29 committed predictions |
| `dependents` | that file's columns 4..N | absent | **12** | 8 predictions declaring one id + 2 declaring two |
| `deferred-named` | `data/expected/profile-deferred.ids` | absent | **19** | 13 `policy-refused` + 5 `inert-gated` + 1 `inert-adjudicated` |
| `reversal-words` | `data/expected/profile-reversals.ids` | absent | **3** | one per (class, discharge) pair the 19 hold |
| `profile-selftest` | `data/expected/profile-selftests.ids` | 47 | **57** | +10 cases |
| `gates` / `lines` | `data/expected/important-gates.ids` | 167 / 481 | **168 / 490** | +1 name, +9 rows |
| toy `_good` `gates`/`lines` | `_good/tree/data/expected/important-gates-count.ids` | 57 / 61 | **58 / 62** | +1 toy row with a new toy name |
| `steps`/`controls`/`faults`/`goldens`/`fields`/`unknown-fields`/`prefix-files` | their own files | 38/420/238/29/155/48/11 | **unmoved** | — |

The exit line this plan produces, verbatim from the gate log:

```
-- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
   inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48
   predicted=29 partition=48/48 inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48
   discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=57/57
   covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5
   deferral-vocab=4 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

The frozen exit suffix (`class-vocab= deferral-vocab= applicable-vocab= discharge-vocab= denotation=`)
did not move (A-25-04).

## Accomplishments

1. **`tools/check/profile-retarget.cmake`** — a script in `profile-predictions.cmake`'s shape, not a
   kind: stat before open (W21), one measurement line, one value line, seven named refusal tokens with
   every shape written down in its header. It derives the lookup and the deferred list from the ledger,
   reads each measurable field's `dependents` key from the committed prediction (a second grammar there
   would be a second source of truth), and takes the class word as an INPUT from the step's derivation.
2. **Four generated `data/expected/` files** — the 48-row lookup, the 19-row deferred list, the 3-row
   reversal vocabulary and the count pin. All four are written by the ONE `-DOUT` path; the gate's mode
   is compare, so a wrong regeneration can never bless itself.
3. **The step splice** — one `cmake -P` invocation, one `awk` read feeding both `$tmp/measurable.ids`
   and the new `$tmp/classes.ids`, and ONE `sed` that puts `deferred-named=` and `lookup-rows=`
   immediately after the class pin's `deferred=`. The `-- profile-retarget` measurement line is passed
   through, never spliced (I14).
4. **Ten in-step stand-ins** — seven refusal shapes, two deferred-list shapes and the liveness case,
   each fixture generated by the REAL generator so no case can carry a hand-typed row. `retarget-live`
   PASSES with `deferred=0 deferred-named=1 lookup-rows=2` read from its own two-row ledger; without it
   a limb that refused everything would satisfy the other nine (lesson 20, W19).
5. **The registry and its twenty-two mirrors** — nine `mutant` rows under one new gate name
   `profile-retarget` naming TOOL-13, `gates` 167 → 168 and `lines` 481 → 490 recomputed from the
   registry, all eleven toy registries and all ten toy count files recomputed from their own trees, and
   the count-stale `EXPECT` literal with both sides moved by one so its DIFFERENCE stays 1.

## Files Created/Modified

- `tools/check/profile-retarget.cmake` (new, 834 lines) — generator, compare, refusals, headers
- `data/expected/profile-retarget.ids` (new) — 48 rows: `<field> <applies> <discharge> <dependents…|->|none-measured>`
- `data/expected/profile-deferred.ids` (new) — 19 rows: `<field> <class> <missing-mechanism> <reversal-key>`
- `data/expected/profile-reversals.ids` (new) — 3 rows: `<key> <meaning>`
- `data/expected/profile-retarget-count.ids` (new) — `lookup-rows 48`, `deferred-named 19`, `reversal-words 3`
- `tools/check/steps/profile.sh` — the invocation, the class-file read, the two-expression sed, the
  header's token list, `_pd_retarget` and ten case arms
- `data/expected/profile-selftests.ids` + `data/expected/profile-selftests-count.ids` — 47 → 57
- `data/expected/important-gates.ids` + `data/expected/important-gates-count.ids` — nine rows, 168/490
- eleven toy registries, ten toy count files, `important-gates-count-stale/EXPECT`

## Decisions Made

All eight are in the frontmatter's `key-decisions`. The two that a later plan must not re-litigate:

- **`deferred-named=19` is not the class pin's `deferred=0`.** The ROADMAP's success criterion 1 says
  the figure "equals Phase 26's `deferred` count", which is 0 by construction — a token that must equal
  a constant cannot fail. The measurement supersedes the equality clause, and 29-02/29-03 record the
  correction where the roadmap line lives.
- **Nine rows name TOOL-13, not EV-10.** The lookup and the deferred list are readings of the ledger
  TOOL-13 froze; EV-10 flips in 29-03, and a row naming a Pending requirement is
  `important-gates-unknown-id`. The tenth case's registration is named as 29-03's in the appended block.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The per-cell compare reported a false finding at column 5 for every two-dependent field**

- **Found during:** Task 1, on the first compare run against the generated file
- **Issue:** The plan's Task 1 action says "a cell that disagrees is
  `profile-retarget-stale: <field>/<column> (printed <p>, expected <e>)`", and a positional walk to the
  last cell of each row is the obvious reading. But the fourth column holds one or MORE dependents
  (`video.delay_exposed_fill` declares two, `video.mob_line_sample` two), so a positional walk reported
  `video.delay_exposed_fill/4` and `/5 (printed -, expected extra cell)` on a CORRECT file — measured
  on the real tree, four findings on a green tree.
- **Fix:** The three fixed cells (field, applies, discharge) are compared one by one, and the
  variable-length remainder (column 4 onward) is compared as ONE space-joined unit at column 4. The
  blank probe stays at column 4, because that is the cell W23 is about.
- **Files modified:** `tools/check/profile-retarget.cmake`
- **Commit:** `a54b696b`

**2. [Rule 1 - Bug] The reversal key was only validated in the derived direction**

- **Found during:** Task 1, on a scratch tree whose committed deferred row named an unknown key
- **Issue:** Validating only the DERIVED rows' keys leaves a committed row pointing at a condition the
  vocabulary does not hold undetected by `profile-deferred-reversal` (the cell compare names it as a
  `-stale` cell, which is a different finding). The plan's Task 2 case `deferred-reversal` asserts the
  `-reversal` token for exactly that tree.
- **Fix:** Both directions, with the committed-key check skipped when the committed key IS the derived
  key — otherwise one deleted condition would report twice per field (measured: 38 findings instead of
  20 on the `printf 'x\n' > profile-reversals.ids` probe).
- **Files modified:** `tools/check/profile-retarget.cmake`
- **Commit:** `a54b696b`

**3. [Rule 1 - Bug] Two of the plan's verify predicates cannot pass as written**

- **Found during:** Task 3's verify
- **Issue:** (a) `grep -qx -- 'lines (printed 61, expected 62)'` on
  `important-gates-count-stale/EXPECT` anchors to the WHOLE line, and that file's line is
  `FAIL important-gates-count-stale: lines (printed 61, expected 62)`, so `-x` can never match. (b) The
  same verify chain's later limbs (the step's own pass line) are skipped when that predicate fails.
- **Fix:** Verified with `grep -qxF -e 'FAIL important-gates-count-stale: lines (printed 61, expected 62)'`
  — the plan's `<fails_when>` states the intent ("the `EXPECT` literal not reading `(printed 61, expected
  62)`"), and the file does read it. The step's pass line was then checked separately:
  `-- important-gates pass gates=168 lines=490`. No tree change was made for this; it is a defect in the
  verify text, recorded so 29-03 does not copy the `-x` form.
- **Files modified:** none (the tree was already correct)
- **Commit:** `831614d9`

### Plan-set deviation, honoured rather than re-litigated

`29-CONTEXT.md`'s plan labels put the deferred list in `29-02`. This plan generated it, as its own
`## Plan-set deviation` section states and justifies (single-owner files: the one `cmake -P` invocation,
the `deferred=`-adjacent splice and the selftest inventory are edited by one plan only, because two
plans that both edit them cannot share a wave). 29-02 becomes the audit-and-sweep plan and re-derives
the same 19 from the same ledger as a second substrate — the `<decisions>` row "the 19 are named from
the ledger, not from a second list" is honoured, not bent: the GENERATOR is the derivation.

### Cross-phase ledger rows (`.planning/WINDOWS.md`, `--kind deviation`)

Two rows appended, both `open` and both naming a defect a later plan could copy:

- **17** — the per-cell compare's granularity: the three fixed cells one by one, the variable-length
  dependents column as ONE unit at column 4 (see auto-fix 1 above).
- **18** — the Task 3 verify's `grep -qx` against `important-gates-count-stale/EXPECT`, which anchors to
  a whole line the file cannot hold (see auto-fix 3 above), recorded so 29-03 does not copy the form.

No stub, no skipped test and no unrun verify: every `<verify>` block in this plan was run and passed,
the container gate included.

## Issues Encountered

None blocking. The three auto-fixes above were found and fixed inside their own tasks before the commit.

## Auth Gates

None — no package, no credential, no external service.

## Verification

| check | command | result |
|---|---|---|
| both shells parse | `sh -n` / `dash -n tools/check/steps/profile.sh` | both 0 |
| both shells, identical | `sh tools/gate.sh` / `dash tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 … gates=168 lines=490 profile-selftest=57/57 … claims=29 provisional=28`; the two `gate: PASS` lines are `diff`-identical |
| the exit line | the gate log's last two lines | `deferred=0 deferred-named=19 lookup-rows=48` adjacent, frozen suffix unmoved |
| the measurement line | same | `-- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3` |
| container gate (W16) | `sh tools/gate-linux.sh` | `gate-linux: exit 0` under Ubuntu 24.04 / gcc 13.3.0 / cmake 3.28.3; log copied to `/tmp/ivs-gate-linux.log` BEFORE cleanup; `docker ps -a`/`volume ls`/`images` show no `ivs-` resource left |
| hygiene | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3294 hygiene-selftest=3/3` |
| the tree | `git status --porcelain` | empty |
| `data/profiles/` untouched | `git diff --name-only 5b07e837..HEAD -- data/profiles/` | empty (I12: no profile file gained) |
| no tag / digest / golden moved | `git diff --name-only 5b07e837..HEAD` | 32 paths, all gate code, `data/expected/` and `tools/check/controls/` |
| the two figures move independently | the `-DOUT` generation over a scratch tree | `lookup-rows 48` and `deferred-named 19` are separate files and separate limbs; the deferred count also has the class pin's arithmetic as a second substrate |

`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`

## Pricing, from this plan's own start commit (R15/I5 — recomputed at the close, never quoted here)

One `cmake -P` start per gate run (not per child run: the limb is depth-0 only), 29 prediction reads, 10
selftest cases at the measured ~0.17 local s each, and the mechanical toy recomputes. The plan's own
`estimate` was `tokens: 105000`, `raw_tokens: 52500`, `confidence: low` with `sample_count: 0`; the
`actuals` block records **24280** tokens over the realized diff (0.23x of the projection). The
projection had no sample behind it, which is what `confidence: low` meant, and the miss is recorded
rather than rounded.

## Self-Check: PASSED

Files verified present and commits verified reachable from `HEAD`:

- `tools/check/profile-retarget.cmake` — FOUND
- `data/expected/profile-retarget.ids` — FOUND
- `data/expected/profile-deferred.ids` — FOUND
- `data/expected/profile-reversals.ids` — FOUND
- `data/expected/profile-retarget-count.ids` — FOUND
- `a54b696b` — FOUND (ancestor of HEAD)
- `c7897ad0` — FOUND (ancestor of HEAD)
- `831614d9` — FOUND (ancestor of HEAD)
