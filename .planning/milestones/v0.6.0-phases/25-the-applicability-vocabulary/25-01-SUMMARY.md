---
phase: 25-the-applicability-vocabulary
plan: 01
subsystem: gate/applicability-vocabulary
tags: [tool-12, a7, vocabulary, denotation, count-pin, profile-dependents, profile-discharge, w18-1, rights-refusals, consolidated-controls, important-gates, toy-mirrors, appended-notes]

requires:
  - phase: 25-the-applicability-vocabulary
    plan: 00
    provides: 25-CONTEXT.md's decisions and amendments A-25-01..A-25-08, and the two frozen-figure corrections this plan appends first
provides:
  - "data/expected/profile-applicability.ids, profile-discharge.ids and profile-vocab-count.ids, with the VOCAB_PAIRS denotation pin in tools/check/profile-vocab.cmake"
  - "the profile-dependents and profile-discharge kinds (schema + hook), dispatched through the EXISTING profile step, so steps=38 is unmoved"
  - "W18.1's two rights refusals, committed before any ledger row exists, each proved by a stand-in with its FORBID cross"
  - "the ledger's declared zero-row opening state, refused in both directions"
  - "three registry rows under two new gate names, gates 162 -> 164 and lines 439 -> 442, with all eleven toy mirrors moved"
  - ".planning/REQUIREMENTS.md TOOL-12 Complete"
affects: [plan 25-02 (the Q1/Q2 bodies, the derived discharge set and the stats splice), plan 25-03 (F-12), Phase 26 (the 48 ledger rows), phases 26/27/29 (every row that cites a word)]

# Actuals (#2632) -- same chars/4 scale as the plan's `estimate`, never a harness token count.
actuals:
  tokens: 14482   # git diff d3c613e1..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 57,929 chars / 4
  tasks: 4
  commits: 4      # MEASURED: git rev-list --count d3c613e1..HEAD = 4 at SUMMARY write; this SUMMARY's commit is the fifth
  plan_head_before: d3c613e14a38ff6f3af8d956d12735df2886e8fb
  plan_head_after: 27e99dd3bb3715c230c5ceb2c6bb67f638675309   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 104000

tech-stack:
  added: []
  patterns:
    - "a vocabulary is data plus a pair list in the script: the row carries word and meaning, the script holds the one canonical denotation pin, and a re-pointed word is refused BY WORD"
    - "a three-row inventory does not pin its own count, so the count is a separate committed pin with -inventory-missing / -missing / -stale"
    - "a vocabulary limb is a SCRIPT invoked by the step before any kind dispatch, because a hook_finish never runs on an absent or empty record file"
    - "a zero-row record cannot pass a generic kind, so the dispatch is driven by a committed pin and never by the file's existence"
    - "one row per (gate name, proving mechanism), not per refusal token: a control cap of two makes three byte-identical rows an overstated registry"
    - "a consolidated control proves two rules with one overlay, and a FORBID file carries the liveness cross a control cannot otherwise assert"

key-files:
  created:
    - data/expected/profile-applicability.ids
    - data/expected/profile-discharge.ids
    - data/expected/profile-vocab-count.ids
    - data/expected/profile-dependents.ids
    - data/expected/profile-dependents-open.ids
    - data/expected/discharge-rules.ids
    - data/discharge.json
    - tools/check/profile-vocab.cmake
    - tools/check/schema/profile-dependents.txt
    - tools/check/schema/profile-discharge.txt
    - tools/check/kinds/profile-dependents.cmake
    - tools/check/kinds/profile-discharge.cmake
    - tools/check/controls/profile-vocab-discharge/
    - tools/check/controls/profile-dependents-rights/
    - .planning/phases/25-the-applicability-vocabulary/25-01-SUMMARY.md
  modified:
    - tools/check/steps/profile.sh
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - data/expected/controls/skeleton.ids
    - .planning/REQUIREMENTS.md
    - .planning/ops/GUARDRAILS-v0.6.md
    - .planning/research/v0.6.0-scoping-verification.md
    - tools/check/controls/sources-no-files/MAKE
    - tools/check/controls/important-gates-count-stale/EXPECT
    - the eleven toy registries and the ten toy count files
    - the two toy requirement records and the complete-uncovered overlay
    - the nine data mirrors under tools/check/controls/_good/tree/

key-decisions:
  - "denotation's numerator counts PINNED rows (a row that resolved), while applicable-vocab= counts the file's rows: so a fourth word is -pair plus -count-stale (the pair count stays 3/3) and a re-pointed word is -denotation plus denotation=2/3 with no stale count. Both limbs are then non-vacuous in the direction each one names."
  - "an absent count pin prints denotation=<n>/0 rather than a suspiciously clean fallback: the run fails on -count-inventory-missing anyway, and 0 can never be mistaken for a pin."
  - "the profile-vocab-discharge stand-in is a complete zero-row record ({\"dependents\": []}), not a zero-byte file: the committed integrity step refuses an empty file anywhere in the tree (-- FAIL integrity-empty-file), and the plan itself already says a zero-row array counts as 0. Same proof, one fewer red line."
  - "sources-no-files' MAKE gains 'delete data/discharge.json': that control's premise is a tree with no data JSON at all, and the new record would otherwise leave one behind."

metrics:
  duration: "about 100 minutes (four tasks, four gate pairs)"
  completed: 2026-11-29
  gate: "PASS steps=38/38 controls=420/420 gates=164 lines=442"
status: complete
---

# Phase 25 Plan 01: The Applicability Vocabulary Summary

The gate can now say *this rule does not apply in this tree's state, and here is why*, in one pinned
spelling: two closed three-word vocabularies, their word-to-meaning denotation pins, a separate count
pin, two record kinds dispatched through the existing `profile` step, W18.1's two rights refusals
committed before the first ledger row exists, and the `TOOL-12` flip.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD
d3c613e14a38ff6f3af8d956d12735df2886e8fb
$ for c in 13 8 10 9 11; do printf 'col%s: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'; done
col13: 424,428,432,519,529 -> 432
col8: 36,36,36,41,42 -> 36
col10: 134,140,144,159,167 -> 144
col9: 98,104,108,118,125 -> 108
col11: 147,153,156,173,176 -> 156
$ tail -5 .planning/ci-runs.tsv | cut -f2 | tr '\n' ' '; echo
46195293244 46195570451 46201040321 46201320513 46225765697
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=162 lines=439
$ grep -v '^#' data/expected/important-gates-count.ids | awk 'NF'
gates 162
lines 439
$ ls tools/check/steps/*.sh | wc -l
      38
$ ls -d tools/check/controls/*/ | grep -v '_good' | wc -l
     418
$ awk '!/^#/ && NF' data/expected/profile-fields.ids | wc -l
     155
$ awk '!/^#/ && NF' data/expected/sources-selftests.ids | wc -l
      55
```

Every figure in the plan's checklist walk reproduced at the start commit: `cpu_s` 432, `build_s` 36,
`gate_s` 144, `test_s` 108, `total_s` 156 over the window of five run ids above; `gates=162 lines=439`
matching the pin; `steps=38`; `controls=418`; `fields=155`; `sources-selftests=55`. **No figure
disagreed with the file, so nothing needed correcting before the work started** (the two corrections
this plan makes are the plan's own subject and are append-only, below).

## Task 1 -- the two frozen-figure corrections, by appended note, in their own commit

Commit `350abef3`, exactly two files (`git diff --name-only HEAD` -> 2 lines), neither frozen line
edited.

### Note (a), `.planning/ops/GUARDRAILS-v0.6.md`, quoted in full

```
## 8. Appended note (plan 25-01, 2026-11-29): I13's toy-file figure

Correction (a), recorded as an appended note because a frozen row is append-only (INDEX rule 4,
W9/I9). I13's row in section 1.4 says "eleven toy count files". Measured at plan 25-01's start
commit there are **eleven toy registries and ten toy count files**. The eleventh registry is the
`important-gates-count-stale` overlay, which deliberately carries no count file and inherits
`_good`'s; that inheritance is exactly what makes it a stale-count case, because its registry prints
one line fewer than the pin it inherits.

The measuring commands, run at the repository root:

    find tools/check/controls -name important-gates.ids | wc -l          # 11
    find tools/check/controls -name important-gates-count.ids | wc -l    # 10

The frozen I13 row is **not** edited. No other figure in I13 is restated here and no new count is
introduced: this note corrects one word ("count") in one row and states the two commands that
measure it.
```

### Note (b), `.planning/research/v0.6.0-scoping-verification.md`, quoted in full

```
## Appended note (plan 25-01, 2026-11-29): the Phase 25 labelling and two dead limbs

Correction (b), recorded as an appended note because a frozen research record is append-only (INDEX
rule 4, W9/I9). The section "Phase 25 - the applicability vocabulary" above labels every Phase 25
mechanism `TOOL-11`, and it names two discharge limbs that no committed source defines:
`profile-discharge-resolved-zero` and `profile-discharge-mislabelled`.

The adjudication: registry rows use `REQUIREMENTS.md`'s ids, so Phase 25's rows name `TOOL-12`
(`TOOL-11` is the measurement requirement, which is Phase 27's). The discharge vocabulary is W22.1's
three stored tokens, `gate | review | none`, never a long form. The three refusals this phase commits
are `profile-discharge-unregistered`, `profile-discharge-review-missing` and
`profile-discharge-none-unrecorded`. `profile-discharge-resolved-zero` survives as the liveness
refusal of that name in plan 25-02: a `resolved=0` is a refusal, not a pass. `-mislabelled` does not
exist and is not minted.

Sources of truth, named: W22, W22.1 and W22.2 of `.planning/ops/GUARDRAILS-v0.6.md`, and TOOL-12 of
`.planning/REQUIREMENTS.md`. This frozen file is **not** edited and nothing above this note changes.
```

Both notes are prose only. **The derivation's two halves are unmoved at 7 and 11** (measured after
the append, the commands in the verify block), and neither file gained a non-ASCII byte (`71` and
`144` non-ASCII lines before, `71` and `144` after), so plan 25-02's `ascii-render` mirror size is
unchanged. This task ran first so the mirror is taken from the corrected source.

## Task 2 (the tracer) -- one applicability word end to end, then green

Commit `66ba5591`. Nine files: the three vocabulary files, `tools/check/profile-vocab.cmake`, the
rewritten `tools/check/steps/profile.sh`, and the three mirrors under
`tools/check/controls/_good/tree/data/expected/`.


> **Re-running these lines at this plan's close (corrected 2026-11-29):** from plan 25-02's
> MD-04 fix onward the `profile` step refuses an absent `FILELIST` (it is how the `review`
> resolver proves a pointer names a tracked record), so a quoted `profile`/`sources`/`important-gates`
> line needs `FL=$(mktemp); git -c core.quotePath=false ls-files --cached --others --exclude-standard | sort > "$FL"`
> and `FILELIST="$FL"` beside `ROOT`/`CHECK_DIR`. The output quoted below is what the line printed when
> it was run with that list; the counts did not change.

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/profile.sh
-- profile pass records=155 fields=155 unknown-fields=48 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

`profile-vocab.cmake` prints one unprefixed value line (`applicable-vocab=3 discharge-vocab=3
denotation=3/3`) and no pass line; the step filters that line out of the transcript, parses the three
values with the permissive `sed` forms, guards each with `[ -n "$v" ] || rc=1`, and prints the merged
line last. `profile.sh` gained the three `# Tokens:` families and the `# Stats:` line in the
`sources.sh` header shape.

## Task 3 -- the two kinds, W18.1's two rights refusals and the two stand-ins

Commit `630daa7f`. Two schemas, two hooks, `data/discharge.json` (21 rows), three new `.ids` files,
the extended step, the two consolidated controls, two inventory ids and nine mirrors.

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/profile.sh
-- profile-dependents open rows=0 until=phase-26-freeze
-- profile pass records=155 fields=155 unknown-fields=48 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

**The discharge record.** 21 rows, ids exactly `data/expected/discharge-rules.ids`
(`11 gate + 2 review + 8 none`), the three worked conversions committed with their real pointers
(`W11.2 -> none` with `F-07 M-09` and `append_only_id_and_read_disposition_inventory_with_a_subset_check`,
`I9 -> review` at `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md#5`, `ci-runs.tsv -> none` with `R-04`
and `hosted_ledger_rows_carry_a_recomputed_window_and_a_checkpoint_line`). Seven distinct debt ids
(`F-07 M-09 R-04 T-07 T-08 T-10 T-11`). Every id is ASCII (`W14-prime`), so `integrity-non-ascii` stays
silent; the guardrail keeps its own U+2032 spelling, unedited.

**The two stand-ins, measured.** Each row is clean on the column the other dirties, and the FORBID file
carries that cross into the committed control.

## The refusals: accept case and near-miss, each measured

The six vocabulary and count refusals, run on `/tmp` scratch trees built from the committed files:

```
# NEAR-MISS 1  a fourth word (+ -count-stale, because the printed count is the file's row count)
$ printf 'core-writes the-core-writes-the-field\n' >> $T/data/expected/profile-applicability.ids
-- FAIL profile-vocab-pair: core-writes
-- FAIL profile-vocab-count-stale: applicable-vocab (printed 4, expected 3)

# NEAR-MISS 2  a re-pointed meaning (both words stay legal, so only the denotation may fire)
$ awk '$1=="core-read"{print "core-read the-generator-read-it"; next}{print}' ...
-- FAIL profile-vocab-denotation: core-read
applicable-vocab=3 discharge-vocab=3 denotation=2/3

# NEAR-MISS 3  a lost word: refused by name AND the denominator stays the stored pin
$ grep -v '^core-read ' ...
-- FAIL profile-vocab-missing: core-read
-- FAIL profile-vocab-count-stale: applicable-vocab (printed 2, expected 3)
applicable-vocab=2 discharge-vocab=3 denotation=2/3        <- 2/3, never 2/2

# NEAR-MISS 4  an absent count pin, refused ONCE by its own path (A-25-03)
$ rm -f $T/data/expected/profile-vocab-count.ids
-- FAIL profile-vocab-count-inventory-missing: data/expected/profile-vocab-count.ids
applicable-vocab=3 discharge-vocab=3 denotation=3/0

# NEAR-MISS 5  a count pin that lost one token is refused by name, and the other token still compares
$ grep -v '^discharge-vocab ' ...
-- FAIL profile-vocab-count-missing: discharge-vocab
applicable-vocab=3 discharge-vocab=3 denotation=3/3

# ACCEPT  the real tree, three values, both counts at their pins, no pass line
$ cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake
applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

The ledger's opening state, **both directions of one comparison**:

```
# NEAR-MISS  the pin says 1, the record is absent -> the KIND names the defect, not a silent "open"
-- FAIL profile-dependents-file-missing: data/profile-dependents.json

# NEAR-MISS  the pin says 0, the record holds 2 clean rows -> the PIN names the defect
-- FAIL profile-dependents-open-stale: rows (printed 2, expected 0)
-- profile-dependents open rows=0 until=phase-26-freeze
```

W18.1's two rights refusals, on control `profile-dependents-rights` (two rows, each clean on the
column the other dirties):

```
-- FAIL profile-dependents-digest: pd-a/evidence
-- FAIL profile-dependents-owner-observable: pd-b
-- profile-dependents-consulted=2/2
```

and the `FORBID` file (`profile-dependents-digest: pd-b`, `profile-dependents-owner-observable: pd-a`)
did not fire, so neither rule touched the clean column. The consulted count is printed twice on
purpose: `gate_stat` puts it on the pass line and the `message(STATUS ...)` before `gate_finish` keeps
it reachable on a failing run, which is the run in which it matters.

The vocabulary limb on an emptied ledger, proved by control `profile-vocab-discharge` (whose overlay
replaces the record with a zero-row one) -- this is the `hook_finish` trap, closed by invoking the limb
before any kind dispatch:

```
-- FAIL profile-vocab-pair: core-writes
-- FAIL profile-vocab-count-stale: applicable-vocab (printed 4, expected 3)
-- profile-dependents open rows=0 until=phase-26-freeze
```

## Task 4 -- the registry rows, the eleven toy mirrors and the TOOL-12 flip, one commit

Commit `27e99dd3`, 28 files. Three rows appended at the **END** of `data/expected/important-gates.ids`
under two new gate names:

```
profile-vocab control profile-vocab-discharge TOOL-12
profile-dependents control profile-vocab-discharge TOOL-12
profile-dependents control profile-dependents-rights TOOL-12
```

```
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=164 lines=442
$ grep -v '^#' data/expected/important-gates-count.ids | awk 'NF'
gates 164
lines 442
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=... sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=164 lines=442
```

Declared delta: **+2 names / +3 rows / +2 controls** (`controls=418 -> 420`), inside I13's milestone
end state of `+5 names / +10 rows / +5 controls`; plans 25-02 and 25-03 carry the rest of the phase's
delta.

### The eleven toy registries and the ten toy count files, each recomputed from its own tree

```sh
find tools/check/controls -name important-gates.ids | wc -l          # 11
find tools/check/controls -name important-gates-count.ids | wc -l    # 10
```

After appending one `toy-vocab control toy-control TOOL-12` row to each registry and recomputing each
count file from the registry beside it:

```
_good 55/59
important-gates-bad-req-phase5 55/60
important-gates-bad-req-phase6 55/60
important-gates-req-uncovered-phase5 55/58
important-gates-req-uncovered-phase6 54/58
important-gates-req-uncovered-phase7 54/58
important-gates-uncovered-gate 55/58
important-gates-unknown-id-phase5 55/60
important-gates-unknown-id-phase6 55/60
important-gates-unknown-id 55/60
```

and the eleventh registry, which deliberately carries no count file and inherits `_good`'s new 59-line
pin:

```
$ awk '!/^#/ && NF { n++; ... } END { ... printf "count-stale 55/%d\n", n }' \
    tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
count-stale 55/58
```

| registry | before | count file | after (this plan's table) | after (measured) |
|---|---|---|---|---|
| `_good/tree` | 54/58 | yes -> 55/59 | 55/59 | **55/59** |
| `bad-req-phase5` | 54/59 | yes -> 55/60 | 55/60 | **55/60** |
| `bad-req-phase6` | 54/59 | yes -> 55/60 | 55/60 | **55/60** |
| `unknown-id-phase5` | 54/59 | yes -> 55/60 | 55/60 | **55/60** |
| `unknown-id-phase6` | 54/59 | yes -> 55/60 | 55/60 | **55/60** |
| `unknown-id` | 54/59 | yes -> 55/60 | 55/60 | **55/60** |
| `count-stale` | 54/57 | no (inherits `_good`) | 55/58 | **55/58** |
| `req-uncovered-phase5` | 54/57 | yes -> 55/58 | 55/58 | **55/58** |
| `req-uncovered-phase6` | 53/57 | yes -> 54/58 | 54/58 | **54/58** |
| `req-uncovered-phase7` | 53/57 | yes -> 54/58 | 54/58 | **54/58** |
| `uncovered-gate` | 54/57 | yes -> 55/58 | 55/58 | **55/58** |

`important-gates-count-stale`'s `EXPECT` moved from `lines (printed 57, expected 58)` to
**`lines (printed 58, expected 59)`** -- one token, `gates` still agrees at `55` -- and that control is
`control ok` for its own reason. The two absolute line numbers plan 22/23 pinned are untouched
(`FAIL important-gates-unknown-id: line 19`, `: line 24`), because every row went to the END. No
`DEVIATION` line was added: every overlay's registry gained the same row, so `control-toy-drift` and
`control-deviation-unused` are both silent.

`TOOL-12`'s traceability row flipped `Pending -> Complete` in `.planning/REQUIREMENTS.md` **in the
same commit**, and the two toy requirement records plus the `complete-uncovered` overlay gained their
`| TOOL-12 | Phase 25 | Complete |` row for the same two-direction reason.

## The ten-item retarget walk, as executed

1. **Recompute, do not quote.** The window print above; every figure agreed with the file.
2. **Name the rows.** Taken: W9 (append-only for the two vocabulary files and the two new `.ids`),
   W11 (the count-gate contract), W11.3's `VOCAB_PAIRS` shape (reused, not copied), W18/W18.1/W18.2,
   W22.1, W23. Invariants held: I1 (no new step, fault or golden), I4/I5 (priced from this plan's own
   start commit), I7 (three artifacts in one commit), I12 (`data/profiles/` gained no file), I13 (the
   delta declared and recomputed). Refusals obeyed: R9, R10, R11, R12, R13, R14, R15, R16.
3. **Name the counts and their files.** Measured after the work: `gates` 164, `lines` 442, `controls`
   420, `applicable-vocab` 3, `discharge-vocab` 3, `denotation` 3/3, ledger `rows` 0, toy `_good`
   55/59. Each is printed from its own file; none was incremented by hand.
4. **Predict both branches.** Both measured, listed above: the open-state pair, the vocabulary pair
   (`2/3` never `2/2`), and the rights cross.
5. **Prove each predicate before committing.** Six refusals plus two rights refusals, accept case and
   near-miss each, measured in this session, not quoted from `25-RESEARCH.md`.
6. **Never re-ask.** A-25-01..A-25-06 cited by id; no research question reopened.
7. **Container gate and hygiene limbs.** `not run: the container gate is the phase exit's obligation
   (plan 25-03)`. No file-system primitive changed here, so this plan carries no new Linux limb.
8. **The deferral records.** All still owned elsewhere: Phase 26 (the 48 ledger rows, A8; the
   prediction freeze, A9), Phase 27 (the variant probe and `live=<n>`), Phase 29 (the lookup and the
   close), plan 25-02 (the three discharge refusals, the derived rule set, the discharge resolvers and
   the stats splice), plan 25-03 (F-12's bounded reader and its two selftest cases). The 31 parked
   records-debt rows stay parked (R16, D-74).
9. **The tier ceiling.** Every artifact is evidence tier **none** (W14-prime.2). No claim minted.
10. **Price from this plan's own start commit; name the lever.** `not re-derived here: no hosted run
    was needed to price this plan` -- the measured local gate cost is in the summary line below. The
    plan charge was 1.05 hosted cpu-s against the 5.6 ceiling; **lever taken: none**.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - blocking issue] `integrity-empty-file` refused the stand-in's zero-byte ledger**
- **Found during:** Task 3, first full gate run (`-- FAIL integrity-empty-file:
  tools/check/controls/profile-vocab-discharge/overlay/data/profile-dependents.json`).
- **Issue:** the plan asked for a **zero-byte** `overlay/data/profile-dependents.json` as the
  empty-ledger proof, but the committed `integrity` step refuses an empty file anywhere in the tree,
  so the gate could never be green with it.
- **Fix:** the overlay is now a complete, non-empty **zero-row** record
  (`{"schema_version": "1", "note": "...", "dependents": []}`). The proof is identical and is the
  plan's own stated equivalence ("a zero-byte or `{"dependents": []}` file counts as 0"), with one
  fewer red line; the vocabulary limb is still proved to run on an emptied ledger, and the pin-driven
  dispatch still reports no stale count.
- **Files modified:** `tools/check/controls/profile-vocab-discharge/overlay/data/profile-dependents.json`
- **Commit:** `630daa7f`

**2. [Rule 3 - blocking issue] `sources-no-files` stopped failing when the toy tree gained a JSON**
- **Found during:** Task 3, control run (`-- FAIL control-token-missing: sources-no-files`).
- **Issue:** that control's premise is a tree with **no** `data/**/*.json` at all, and its `MAKE` is a
  hand-written delete list. `tools/check/controls/_good/tree/data/discharge.json` (the toy record the
  plan requires) was not on it, so the control found one JSON and `sources-no-files` could not fire.
- **Fix:** one line, `delete data/discharge.json`, appended to that `MAKE`.
- **Files modified:** `tools/check/controls/sources-no-files/MAKE`
- **Commit:** `630daa7f`

### Decisions recorded as taken, against the plan's text

- **`denotation`'s numerator counts pinned rows, `applicable-vocab=` counts the file's rows.** The
  plan says the numerator "starts at the applicability count", which is ambiguous between the two. Both
  limbs are only non-vacuous this way: the control's fourth word must print `applicable-vocab=4` so
  `-count-stale` fires (the plan's own `EXPECT` requires it), while a re-pointed word must print
  `denotation=2/3` so `3/3` really does mean "both vocabularies fully pinned" (W22's liveness claim).
- **`denotation=<n>/0` when the count pin is absent.** The plan does not say what the denominator is
  when there is no pin; `0` is printed rather than a fallback to the found count, so an absent pin can
  never look like agreement, and the run already fails on `-count-inventory-missing`.
- **A pin file that is absent entirely makes the kind the decider.** The plan names no token for a
  deleted `profile-dependents-open.ids`, so the dispatch treats an unreadable pin as "not zero": the
  kind runs and the real tree then fails `profile-dependents-file-missing`. Recorded as an open item
  below rather than papered over.
- **`debt` ids in a `none` pointer are whitespace-separated** (`F-07 M-09` for `W11.2`), so the
  `debt-rows=7` figure plan 25-02 must print is reachable from the record alone.

### Departures already recorded in the plan, confirmed here

- **A row is registered per (gate name, proving mechanism), not per refusal token** -- three rows under
  two names, so `lines` counts three proofs and not one proof three times.
- **`data/expected/profile-dependents.ids` is committed here, empty, by name** (A-25-05), with its
  `#allow-empty:` reason naming the pin.
- **`profile-vocab-count.ids` carries the third token** (`-inventory-missing`, A-25-03).
- **The discharge stats are not spliced here** (A-25-04): the merged line still ends at `denotation=`,
  and plan 25-02 inserts `discharge-rows= discharge-resolved= debt-sources= debt-rows=` before the
  three vocabulary tokens.

### Auth gates

None. No package was installed, so the package-legitimacy gate did not fire.

## Open items

1. **Two of the 21 `gate` pointers do not resolve at this commit.**
   `W22` and `W22.2` point at `profile-discharge control profile-vocab-discharge`, and that registry
   row lands in **plan 25-02 Task 2** (which is also what makes 25-02's own `discharge-resolved=11/11`
   verify satisfiable). Nine of the eleven `gate` pointers were proved to resolve by `awk` over the
   registry at this commit. This plan's hook only counts, so nothing here claims a resolution it does
   not have.
2. **The `review` pointers name records `_good/tree` does not yet mirror.**
   `W14-prime` and `I9` point at `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md#7` and `#5`. The
   `review` resolver and the four `ascii-render` mirrors (A-25-08) are plan 25-02's; until they land,
   no resolver reads those paths.
3. **A deleted `profile-dependents-open.ids` is not refused by name.** An unreadable pin makes the
   kind the decider, so the real tree still fails (`-file-missing`) and a tree that also carried a
   ledger would pass without its opening state declared. No token was minted for it because the phase's
   token list is fixed; the smallest honest alternative was recorded under Deviations.
4. **The container gate is not run here:** `not run: the container gate is the phase exit's obligation
   (plan 25-03)`. Nothing in this plan touches a filesystem primitive, so there is no Linux limb to
   settle.
5. **`cmp` of the two full gate logs is not byte-silent, and cannot be.** The logs carry `step-time
   <name> <s>`, `gate-cpu` and `gate-time`, which `tools/gate.sh:4-6` declares are "measurement lines
   (not tokens; the summary line ignores them)". Compared over the region that carries tokens -- the
   `gate: PASS` summary line -- they are byte-identical. Both statements are measured below.

## Known Stubs

None that reduce this plan's goal. The parts that are deliberately not landed are named above and in
the plan: plan 25-02's Q1/Q2 bodies and the discharge resolvers (`kinds/profile-discharge.cmake`
counts and claims nothing else, in its header and in its `# Failure tokens:` block), and plan 25-03's
F-12. No placeholder text, no empty value flowing to a check, no unwired data source.

## Threat Flags

No new surface beyond the plan's `<threat_model>`. `data/discharge.json` and the two new `.ids` files
are read by `records.cmake` and `profile-vocab.cmake` on the paths T-25-01/T-25-05 already name, and
the two rights refusals are T-25-04's mitigations, committed and exercised before the data they guard
arrives.

## The gate, at the final task's commit

```
$ sh tools/gate.sh     -> rc 0
$ dash tools/gate.sh   -> rc 0
gate: PASS steps=38/38 controls=420/420 ... gates=164 lines=442 ... fields=155 unknown-fields=48 \
  ... controls=420/420 ... faults=238/238 ... goldens=29 ... handoffs=9 ... claims=29 provisional=28 \
  ... records=155 fields=155 unknown-fields=48 applicable-vocab=3 discharge-vocab=3 denotation=3/3
both shells agree  (cmp silent on the summary line, 2006 bytes each; the only differing lines are
  step-time / gate-cpu / gate-time, which gate.sh declares are not tokens)
gate-cpu user=151.31 sys=127.25   gate-time total=83      (sh)
gate-cpu user=156.41 sys=136.88   gate-time total=87      (dash)
step-time profile 1   step-time important-gates 0   step-time sources 10
```

The two suites ran **sequentially**, never concurrently.

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<real filelist> sh tools/check/steps/integrity.sh
-- integrity pass files=3126
$ LC_ALL=C grep -c '[^ -~]' <each file this plan writes>      # 0 everywhere under data/ and tools/
$ git diff --name-only d3c613e1..HEAD -- data/profiles/        # empty
$ ls tools/check/steps/*.sh | wc -l  -> 38
$ ls data/golden/ | wc -l            -> 29
$ awk '!/^#/ && NF' data/expected/profile-fields.ids | wc -l  -> 155
```

`controls=420/420` and both consolidated controls:

```
control ok   profile-dependents-rights
control ok   profile-vocab-discharge
```

`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`

## Self-Check

Every artifact the plan declares, checked on disk at this commit:

```
FOUND: data/expected/profile-applicability.ids
FOUND: data/expected/profile-discharge.ids
FOUND: data/expected/profile-vocab-count.ids
FOUND: data/expected/profile-dependents.ids
FOUND: data/expected/profile-dependents-open.ids
FOUND: data/expected/discharge-rules.ids
FOUND: data/discharge.json
FOUND: tools/check/profile-vocab.cmake
FOUND: tools/check/schema/profile-dependents.txt
FOUND: tools/check/schema/profile-discharge.txt
FOUND: tools/check/kinds/profile-dependents.cmake
FOUND: tools/check/kinds/profile-discharge.cmake
FOUND: tools/check/controls/profile-vocab-discharge/EXPECT
FOUND: tools/check/controls/profile-dependents-rights/EXPECT
FOUND: tools/check/controls/_good/tree/data/expected/profile-applicability.ids
FOUND: tools/check/controls/_good/tree/data/discharge.json
ABSENT-BY-DESIGN: data/profile-dependents.json   # A-25-05: the pin declares its absence
FOUND: 350abef3 (task 1)
FOUND: 66ba5591 (task 2)
FOUND: 630daa7f (task 3)
FOUND: 27e99dd3 (task 4)
```

## Self-Check: PASSED
