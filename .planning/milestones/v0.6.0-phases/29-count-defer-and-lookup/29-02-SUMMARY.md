---
phase: 29-count-defer-and-lookup
plan: 02
subsystem: records
tags: [deferred-list, stale-text-sweep, appended-note, ev-10, w19, w22, w23, r15, r16, i9]

# Dependency graph
requires:
  - phase: 26-classify-and-freeze
    provides: data/profile-dependents.json (the frozen 48-row ledger), the class derivation in
      tools/check/kinds/profile-dependents.cmake:469-481, data/expected/profile-classes-count.ids,
      the three closed vocabularies, and 26-01-SUMMARY.md's "both are recorded rather than one being
      quietly corrected" precedent
  - phase: 29-count-defer-and-lookup
    provides: plan 29-01's generated data/expected/profile-deferred.ids and
      data/expected/profile-reversals.ids — cited by path only, READ BY NOTHING here, so the two
      derivations of the same 19 stay independent for 29-03's set-join
provides:
  - .planning/phases/29-count-defer-and-lookup/29-DEFERRED.md — the 19 named, each with its derived
    class, its missing mechanism and its reversal key, three printed derivations, and the
    scratch-ledger proof that `deferred=0` and `deferred-named=19` move independently
  - .planning/phases/29-count-defer-and-lookup/29-SWEEP.md — 15 sweep rows plus the full
    `deferred-named` inventory (130 hits, 20 files), every row re-runnable
  - .planning/ROADMAP.md — two appended notes: Phase 29 criterion 1's equality superseded by
    measurement (naming both the criterion and the near-horizon row), and the v0.6.0 charge
    recomputed to 3.79 with 5.07 / 90.5 percent named as superseded
  - .planning/REQUIREMENTS.md — two appended notes: EV-10's equality superseded with a pointer at
    29-DEFERRED.md, and TOOL-13's `deferred=0` sentence confirmed against this plan's start commit
affects: [29-03 (the close: the set-join of this record's 19 against 29-01's generated 19, the
  traceability flip, the re-booking of the 31 parked rows, and the release line priced from its own
  start commit)]

actuals:
  tokens: 9435    # chars/4 over the realized diff (git diff e685c4e4..HEAD = 37739 chars)
  tasks: 2
  commits: 2
  plan_head_before: e685c4e4dc318846ceeb26a7cb440d9f238a452a
  plan_head_after: 7984832a

tech-stack:
  added: []
  patterns:
    - "Two independent derivations of one set from one ledger: this record's 19 comes from the ledger
       and the class pin; 29-01's comes from the generator. They are compared by the close, so a row
       lost between them is a finding rather than a transcription error nobody can see"
    - "A quote is the RENDERING, never a re-joining: a sweep row greps the line-local fragment the
       file really holds, because a literal assembled from two wrapped lines matches nothing and the
       row is dead"
    - "Independence is proved by a throwaway run, not argued: one scratch-ledger flip moves
       `deferred-named` 19 -> 20 while the class pin's `deferred` stays 0, so the two figures
       demonstrably have different substrates"
    - "A stale figure is corrected by an APPENDED NOTE under the sentence that owns it, and the
       append-only property is checked mechanically: zero removed lines in the diff, unchanged
       occurrence count for each superseded phrase, and both files only grew"

key-files:
  created:
    - .planning/phases/29-count-defer-and-lookup/29-DEFERRED.md
    - .planning/phases/29-count-defer-and-lookup/29-SWEEP.md
  modified:
    - .planning/ROADMAP.md (two appended notes)
    - .planning/REQUIREMENTS.md (two appended notes)

key-decisions:
  - "`deferred-named=19` is NOT the class pin's `deferred=0`, and the record proves it by measurement
     rather than by argument: a scratch-ledger flip of one measurable row to `policy-refused` moves
     the ledger's figure 19 -> 20 while the pin's `deferred` stays 0, and `git status --porcelain`
     printed nothing after the probe"
  - "The superseded ROADMAP clause is QUOTED verbatim and never edited. Two locations carry it (the
     Phase 29 criterion at :447 and the near-horizon table row at :45), so ONE appended note under
     the criterion names both occurrences rather than the sweep minting a third note"
  - "The v0.6.0 charge is recomputed from its own terms, not averaged: 1.425 + 1.165 = 2.590 (the
     measured cumulative, .planning/STATE.md's phase-boundary checkpoints), + Phase 27's measured
     1.06 (D-75's debt-row repricing) + Phase 29's frozen 0.14 = 3.79 = 67.7 percent of the 5.6
     ceiling with 1.81 of room. The superseded figure is 5.07 / 90.5 percent, the 2026-11-28
     opening's frozen-price arithmetic"
  - "Four dispositions and no fifth: `appended note`, `confirmed unchanged`, `frozen projection, left
     alone with its reason`. The frozen upstream artifacts (MILESTONE-CONTEXT.md's Phase 26 exit
     projection at 8/4 and its `3 registry rows`) and the phase 25/26/27 records are NOT edited; the
     measured figures are recorded here instead, which is 26-01's precedent applied"
  - "The sweep is an INVENTORY, not a sample: the `deferred-named` grep is enumerated as 130 hits
     across 20 files with every hit assigned to a set, so a hit outside the sets would be a finding
     before the commit rather than a silent omission"
  - "TOOL-13's `deferred=0` sentence is CONFIRMED, not corrected: it is still the honest measured
     outcome at this plan's start commit, three of the four deferral words are still uncited, and
     this phase's record repeats the figure rather than replacing it"

patterns-established:
  - "Appended-note supersession with a mechanical append-only check: `git diff -U0` must show zero
     removed lines, each superseded phrase's `grep -c` must be unchanged against the start commit,
     and each file's `wc -l` must have grown"

# EV-10 is ADVANCED by this plan and flips to Complete in 29-03, which owns the traceability row and
# the exit line. Marking it completed here would be a false record.
requirements-completed: []
requirements-advanced: [EV-10]

coverage:
  - id: D1
    description: "The 19 fields this tree cannot measure are named, one row each, with a class, a
      missing mechanism from an already-committed closed vocabulary and a reversal key resolved by
      name in data/expected/profile-reversals.ids; every cell is re-derivable from the ledger"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "29-DEFERRED.md vs data/profile-dependents.json — Task 1's verify re-derives the table in
          both directions (19 named, 0 rows missing, 0 rows whose class/mechanism/key disagree) and
          asserts the class pin's 13 + 5 + 1 = 19 beside the ledger's own count"
        status: pass
    human_judgment: false
  - id: D2
    description: "`deferred=0` and `deferred-named=19` are shown to move independently by a throwaway
      scratch-ledger run: the ledger's figure moves 19 -> 20 while the class pin's `deferred` stays 0"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "Task 1's verify, the `mktemp -d` scratch copy of data/ with one measurable row flipped
          to `policy-refused` — prints `scratch deferred-named=20`, `real deferred-named=19`,
          `pin deferred=0`, `pin arithmetic=19`, and `git status --porcelain` is empty afterwards"
        status: pass
    human_judgment: false
  - id: D3
    description: "The stale-text sweep covers every record this milestone touched that states the
      count, the equality or the cost figure, with a re-runnable command per row and no row claiming
      a hit the tree does not hold"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "29-SWEEP.md + Task 2's verify — each of the six quoted fragments is re-found in the four
          files it names; the three that wrap are grepped by a line-local fragment, not a joined
          phrase"
        status: pass
    human_judgment: false
  - id: D4
    description: "Four appended notes across ROADMAP.md and REQUIREMENTS.md, additions only: every
      superseded sentence is still present word for word, both files only grew, and the requirements
      diff has no removed line"
    requirement: EV-10
    verification:
      - kind: integration
        ref: "Task 2's verify — `grep -c 'equals Phase 26'` and `grep -c 'equal to Phase 26'`
          unchanged against the start commit, both `wc -l` grew, and
          `git diff -U0 -- .planning/REQUIREMENTS.md | grep -c '^-[^-]'` = 0"
        status: pass
      - kind: integration
        ref: "sh tools/gate.sh and dash tools/gate.sh — both `gate: PASS`, byte-identical after
          removing the measured timing lines; `deferred=0 deferred-named=19 lookup-rows=48` on the
          pass line, every invariant unmoved"
        status: pass
    human_judgment: false

metrics:
  duration: 25min
  completed: 2026-11-30
status: complete
---

# Phase 29 Plan 02: the 19 named, and the records swept

**The 19 fields this tree cannot measure are named one row each — class, missing mechanism and
reversal key, all three derived from `data/profile-dependents.json` and the class pin by printed
commands — and a throwaway scratch-ledger flip shows `deferred-named` moving 19 → 20 while the class
pin's `deferred` stays 0, so the two adjacent figures are proved to have different substrates; every
record this milestone falsified now carries a dated appended note, and no superseded sentence was
edited.**

## Performance

- **Duration:** 25 min (2 task commits, then the both-shell gate and the hygiene run)
- **Started:** 2026-11-30
- **Completed:** 2026-11-30
- **Tasks:** 2 of 2
- **Commits:** 2 (measured: `git rev-list --count e685c4e4..HEAD`)

## Recompute, do not quote (GUARDRAILS-v0.6 §2, walked before the first edit)

Measured at this plan's start commit `e685c4e4`, and again after each commit:

```sh
git rev-parse HEAD                       -> e685c4e4dc318846ceeb26a7cb440d9f238a452a
awk '!/^#/ && NF' data/expected/profile-classes-count.ids -> rows 48 / classified 48 /
   inert-gated 5 / inert-adjudicated 1 / policy-refused 13 / measurable 29 / deferred 0 /
   predicted 29 / measurable-floor 12
python3 -c '...Counter(cls(r) for r in named)...'        -> 48 rows, 19 named,
   Counter({'policy-refused': 13, 'inert-gated': 5, 'inert-adjudicated': 1})
tail -5 .planning/ci-runs.tsv | cut -f8,10,13 | sort -n  -> build_s 36 / gate_s 144 / cpu_s 432
   over 129 data rows
```

Every figure below was recomputed from its own file, never incremented:

| count | file it is read from | before | after | arithmetic |
|---|---|---|---|---|
| `deferred-named` | `data/profile-dependents.json` (the 19 rows) | 19 | **19** | 13 + 5 + 1, derived independently of 29-01's generated file |
| the class arithmetic | `data/expected/profile-classes-count.ids` | 13 + 5 + 1 = 19 | **19** | printed beside the ledger's own figure |
| `deferred` | the same pin | **0** | **0** | unmoved, printed beside the 19 with its meaning |
| `deferred-named` inventory | `grep -rn` over `.planning/ docs/ data/` | — | **130 hits / 20 files** | 26 of them this plan's own two records |
| the milestone charge | `.planning/ci-runs.tsv` + the phase charges | 5.07 (frozen prices) | **3.79** | `2.590 + 1.06 + 0.14`, 67.7 % of 5.6, room 1.81 |
| `rows`/`classified`/`measurable`/`predicted`/`gates`/`lines`/`profile-selftest` | their own files | 48/48/29/29/168/490/57 | **unmoved** | — |
| `steps`/`controls`/`faults`/`goldens`/`fields`/`unknown-fields`/`prefix-files` | their own files | 38/420/238/29/155/48/11 | **unmoved** | — |

The pass line this plan leaves unmoved, verbatim from the gate log:

```
classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0
deferred-named=19 lookup-rows=48 predicted=29 partition=48/48
```

## Accomplishments

1. **`29-DEFERRED.md` — the 19 named, every cell re-derivable.** Five sections: what the two figures
   are and why they print together (with the superseded ROADMAP clause quoted verbatim); the table
   (field, class, missing mechanism, reversal key, the ledger cells it is derived from); three
   printed derivation commands with their output at `e685c4e4`; the scratch-ledger proof; and a
   statement of what the record does not do. The class derivation is quoted from
   `tools/check/kinds/profile-dependents.cmake:469-481` with line references, so no reader has to
   take the classes on trust.
2. **The independence of the two figures is a measurement.** One measurable ledger row flipped to
   `policy-refused` in a `mktemp -d` copy moves `deferred-named` 19 → 20; the class pin's `deferred`
   stays 0; the pin's arithmetic (19) is the figure that would then refuse with
   `profile-deferred-count-stale`. The run was throwaway, added no file, and `git status --porcelain`
   printed nothing afterwards.
3. **`29-SWEEP.md` — 15 rows and a full inventory.** Each row names the file and line, the sentence
   **as rendered**, the command that finds it, and one of three dispositions. The six quoted
   fragments are re-found by the verify, so no row claims a hit the tree does not hold. The
   `deferred-named` inventory is enumerated (130 hits, 20 files) and every hit assigned to a set.
4. **Four appended notes, additions only.** `ROADMAP.md` carries the criterion-1 supersession (naming
   both the criterion and the near-horizon row) and the recomputed charge; `REQUIREMENTS.md` carries
   EV-10's supersession and TOOL-13's confirmation. Both superseded phrases keep their occurrence
   count against the start commit, both files only grew, and the requirements diff has zero removed
   lines.
5. **The cost figure recomputed with its terms printed.** `1.425 + 1.165 = 2.590` (Phase 25 and 26
   measured), `+ 1.06` (Phase 27 measured after D-75's debt row), `+ 0.14` (Phase 29's frozen price)
   `= 3.79` — 67.7 percent of the 5.6 ceiling, room 1.81 — with `5.07` / `90.5 percent` named as the
   figure it supersedes and R15's ban on pricing either until the close stated.

## Files Created/Modified

- `.planning/phases/29-count-defer-and-lookup/29-DEFERRED.md` (new) — the 19 named, three
  derivations, the scratch-ledger proof
- `.planning/phases/29-count-defer-and-lookup/29-SWEEP.md` (new) — 15 sweep rows, the full
  `deferred-named` inventory, the four notes' text
- `.planning/ROADMAP.md` — two appended notes (criterion 1; the v0.6.0 charge)
- `.planning/REQUIREMENTS.md` — two appended notes (EV-10; TOOL-13)

## Decisions Made

All six are in the frontmatter's `key-decisions`. The three a later plan must not re-litigate:

- **Two locations carry the equality clause in `ROADMAP.md`** (`:447` the criterion, `:45` the
  near-horizon row), so ONE appended note under the criterion names both rather than the sweep
  minting a third note and calling two of them "the two notes".
- **The frozen artifacts are not edited, and their measured replacements are recorded here.**
  `MILESTONE-CONTEXT.md`'s Phase 26 exit projection reads `inert-gated=8 policy-refused=4` against a
  measured `5` / `13`, and its cost table reads `3 registry rows` against a measured ten-row delta;
  both are recorded in the sweep with their reason rather than quietly corrected.
- **The `deferred-named` inventory is a census of the grep, not a sample.** 130 hits across 20 files,
  each assigned to a set; a hit outside the sets would have been a finding before the commit.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] One verify predicate cannot pass on this platform as written**

- **Found during:** Task 2's verify
- **Issue:** The chain's limb `git status --porcelain -- .planning/STATE.md .planning/PROJECT.md
  .planning/ops/ data/ > /tmp/ivs-29-owned.txt && test "$(wc -l < /tmp/ivs-29-owned.txt)" = 0`
  anchors the comparison to the bare string `0`. On macOS, `wc -l` reading from a stdin redirect
  right-pads its count, so the substitution yields `       0` and `test` fails on a **clean** result —
  measured: the command exits 0, the file is 0 bytes, and the limb still fails.
- **Fix:** Verified the same intent portably — `test -z "$(cat /tmp/ivs-29-owned.txt)"` — and the
  tree was clean, which is what the limb is for. No tree change was made; this is a defect in the
  verify text, recorded so 29-03 does not copy the `wc -l` form. (29-01's auto-fix 3 is the same
  class: a predicate a correct record cannot satisfy, lesson 34.)
- **Files modified:** none (the tree was already correct)
- **Commit:** `7984832a`

**2. [Rule 1 - Bug] The sweep's own inventory figure had to be recomputed, not narrated**

- **Found during:** Task 2, writing `29-SWEEP.md`'s row 15
- **Issue:** The first draft quoted a `deferred-named` inventory of "106 hits across 20 files" — a
  figure summed from a per-file count taken *before* this plan's two records existed. The command run
  afterwards returns **130**, because `29-DEFERRED.md` (11) and `29-SWEEP.md` (15) add 26 hits. The
  row was a quoted figure disagreeing with its own file, which is the defect `INDEX` rule 3 names.
- **Fix:** Recomputed with `grep -rn … | wc -l` and `grep -rl … | wc -l`, and the row now states 130 /
  20 with the 26 this plan contributes named, plus the per-file split for the two records this plan
  appends to.
- **Files modified:** `.planning/phases/29-count-defer-and-lookup/29-SWEEP.md`
- **Commit:** `7984832a`

### No container gate, by the plan's own rule (W16 not triggered)

The plan states it changes no gate code and no source, so the phase's container gate is 29-03's, run
after the last gate-code change. Nothing here is a `not run: <reason>` — the obligation belongs to a
different plan, and 29-03's own record carries it.

## Cross-phase ledger rows (`.planning/WINDOWS.md`, `--kind deviation`)

One row appended, `id 19`, `open`, for auto-fix 1 above — the macOS `wc -l` padding that makes the
`test "$(wc -l < file)" = 0` limb fail on a clean tree. It sits beside 29-01's row 18, which records
the same class of defect (a verify predicate a correct record cannot satisfy, lesson 34), so the close
reads both in one place. 29-03 owns any further row.

No stub, no skipped test and no unrun verify: both `<verify>` blocks were run, the second with the one
platform-defective limb re-expressed as above.

## The plan-metadata commit, and what it does not re-open

The append-only property proved above is scoped to **Task 2's commit** (`7984832a`), which is the diff
the sweep's claim is about. The separate plan-metadata commit carries the ordinary progress writes and
does edit lines that are not stale sentences:

- `.planning/ROADMAP.md` — the plan-list checkbox `- [ ] 29-02-PLAN.md` → `- [x]`, and the v0.6.0
  progress row `0/3 | Pending` → `2/3 | In progress` (recomputed from the two SUMMARY files on disk,
  not incremented).
- `.planning/STATE.md` — frontmatter (`current_plan` 1 → 2, `stopped_at`, `progress.completed_plans`
  11 → 12, `last_activity`), the Current Position status line, and one narrative paragraph in the
  accumulated context.
- `.planning/WINDOWS.md` — the ledger row above.

Neither the two appended notes nor any superseded sentence is touched by that commit: the sweep's
four `Appended 2026-11-30 (plan 29-02, EV-10)` blocks and every quoted sentence are byte-unchanged
between `7984832a` and the metadata commit.

## Issues Encountered

None blocking. The two auto-fixes above were found and fixed inside their own tasks before the commit.

## Auth Gates

None — no package, no credential, no external service.

## Verification

| check | command | result |
|---|---|---|
| both shells, identical (re-run at the plan-metadata commit `387868af`) | `sh tools/gate.sh` / `dash tools/gate.sh` | both `gate: PASS`; `cmp` silent after removing the measured `step-time` / `gate-time` / `gate-cpu` lines; the two `gate: PASS` lines have the same md5 (`1fe26dba…`). The earlier run at `7984832a` was likewise identical (`72b4777f…`); the two md5s differ only because `hygiene-files` moved `3297` → `3298` when this SUMMARY file itself was added — the figure is the run's own count, never a quoted one |
| the profile tokens | the pass line | `classified=48 inert-gated=5 inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48` — **unmoved** from the start commit |
| the invariants (I1/I2/I11) | the pass line | `steps=38/38 faults=238/238 goldens=29 prefix-files=11 rights-pinned=4/4 handoffs=9 claims=29 provisional=28` — all unmoved |
| hygiene (W15) | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3298 hygiene-selftest=3/3` (the run at `7984832a` read `3297`, one fewer because this SUMMARY did not exist yet) |
| the tree | `git status --porcelain` | empty |
| `data/profiles/` untouched (I12) | `git diff --name-only 7984832a..HEAD -- data/profiles/` | empty |
| no source file and no count moved | `git diff --name-only e685c4e4..HEAD` | 4 paths, all `.planning/` |
| no file another plan owns | `git status --porcelain -- .planning/STATE.md .planning/PROJECT.md .planning/ops/ data/` | empty |
| append-only, proved | `git diff -U0 -- .planning/REQUIREMENTS.md \| grep -c '^-[^-]'` | 0 |
| the two figures' independence | the scratch-ledger probe | `scratch deferred-named=20` vs `pin deferred=0`; tree clean after |

`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`

## Pricing, from this plan's own start commit (R15/I5 — recomputed at the close, never quoted here)

Two new `.planning/` files and four appended notes: **no gate step, no cmake start, no case, no
container**. Priced **0.01** hosted cpu-s of the phase's 0.14 — the cost is the reads, not the gate.
No lever, and no lever available. The plan's own `estimate` was `tokens: 70000`, `raw_tokens: 35000`,
`confidence: low` with no sample behind it; the `actuals` block records **9435** tokens over the
realized diff (0.13x of the projection), and the miss is recorded rather than rounded.

## Self-Check: PASSED

Files verified present and commits verified reachable from `HEAD`:

- `.planning/phases/29-count-defer-and-lookup/29-DEFERRED.md` — FOUND
- `.planning/phases/29-count-defer-and-lookup/29-SWEEP.md` — FOUND
- `.planning/ROADMAP.md` — FOUND with 2 `Appended … plan 29-02` notes
- `.planning/REQUIREMENTS.md` — FOUND with 2 `Appended … plan 29-02` notes
- `405c3221` — FOUND (ancestor of HEAD)
- `7984832a` — FOUND (ancestor of HEAD)
