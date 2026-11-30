---
phase: 25-the-applicability-vocabulary
plan: 02
subsystem: gate/applicability-vocabulary
tags: [tool-12, a7, w18, w22, w22-1, w22-2, w23, discharge, blank-refusal, consulted-count, derived-inventory, debt-pair, ascii-render, consolidated-controls, important-gates, stats-splice]

requires:
  - phase: 25-the-applicability-vocabulary
    plan: 01
    provides: the two closed vocabularies and their pins, the two record kinds dispatched through the existing profile step, W18.1's two rights refusals, and the declared zero-row opening state
provides:
  - "Q1 in tools/check/kinds/profile-dependents.cmake: `not-applicable: <reason>` against the closed applicability vocabulary, the blank/bare-token/empty-array refusal, and `consulted=<n>/<rows>` printed on the pass line AND as `-- profile-dependents-consulted=<n>/<rows>` on a failing run"
  - "Q2/W22 in tools/check/kinds/profile-discharge.cmake: three values, three named refusals, the `gate` registry resolver, the dated-section `review` resolver, the named-pair `none` resolver, and the derived rule set"
  - "data/discharge.json's 21 classified rows with resolving pointers, and `discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7` on the kind's own pass line"
  - "four `ascii-render`ed .planning mirrors under tools/check/controls/_good/tree (the guardrail and the three records the resolvers read)"
  - "the stats splice onto the merged `-- profile pass` line, before the three vocabulary tokens (A-25-04)"
  - "one registry row under the third new gate name `profile-discharge`, gates 164 -> 165 and lines 442 -> 443"
affects: [plan 25-03 (F-12's bounded reader and the phase exit, which owns the container gate), Phase 26 (the 48 ledger rows, A8; the prediction freeze, A9), phases 26/27/29 (every row whose discharge row this plan classified)]

# Actuals (#2632) -- same chars/4 scale as the plan's `estimate`, never a harness token count.
actuals:
  tokens: 59462   # git diff 6b5f1449..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 237,849 chars / 4
  tasks: 3
  commits: 3      # MEASURED: git rev-list --count 6b5f1449..HEAD = 3 at SUMMARY write; this SUMMARY's commit is the fourth
  plan_head_before: 6b5f144978296cbaef58d7e242bac849635ee2a5
  plan_head_after: 6ae9bda7f0f66178a7fcb4138657c5bc10d52845   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 92000

tech-stack:
  added: []
  patterns:
    - "a blank cell is a refusal, never agreement: absent, NULL, whitespace-only, a bare `not-applicable` and an empty array are all ONE token, and the kind prints how many rows it consulted so `consulted=0` can never read as silence"
    - "a vocabulary word must be a word of a committed list read once and cached in a GLOBAL property, so a free-text reason is refused by name and the closed vocabulary has exactly one source"
    - "a `gate` pointer is a triple the registry holds, resolved from ONE cached read of data/expected/important-gates.ids, never 21 reads"
    - "a `review` pointer must locate a `## ` section by the stated grammar `^## <heading>([.]|$)` AND find a dated line INSIDE that section: the dated-file/undated-section pair is what stops `review` becoming the polite word for `none`"
    - "a `none` pointer must name a debt id present as a WHOLE token in either of two named ledgers, plus an underscore-joined reversal of at least three words: `debt-sources=2` and `debt-rows=7` are printed, so a single-source resolver would refuse the row it exists to bless"
    - "the inventory is derived at gate time from the guardrail prose and compared both ways under its own prefix (`discharge-rules-id-*`), which is a different question from the schema's record-vs-inventory comparison (`profile-discharge-id-*`)"
    - "one named mapping `ascii-render` produces all four prose mirrors and is applied to the derived tokens, so both trees derive the same set and each mirror's drift limb is `ascii-render <src> | cmp - <mirror>`"
    - "a stat that must be visible on a FAILING run is printed twice: once through `gate_stat` for the pass line and once through `message(STATUS ...)` before `gate_finish`, because lib.cmake emits stats only on the pass branch"

key-files:
  created:
    - tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md
    - tools/check/controls/_good/tree/.planning/STATE.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.5.0-MILESTONE-AUDIT.md
    - tools/check/controls/_good/tree/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
    - tools/check/controls/profile-vocab-discharge/overlay/data/discharge.json
    - tools/check/controls/profile-vocab-discharge/overlay/data/expected/discharge-rules.ids
    - tools/check/controls/profile-dependents-rights/overlay/data/expected/discharge-rules.ids
    - .planning/phases/25-the-applicability-vocabulary/25-02-SUMMARY.md
  modified:
    - tools/check/kinds/profile-dependents.cmake
    - tools/check/kinds/profile-discharge.cmake
    - tools/check/steps/profile.sh
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - tools/check/controls/_good/tree/data/discharge.json
    - tools/check/controls/profile-dependents-rights/EXPECT
    - tools/check/controls/profile-dependents-rights/FORBID
    - tools/check/controls/profile-dependents-rights/overlay/data/profile-dependents.json
    - tools/check/controls/profile-dependents-rights/overlay/data/expected/profile-dependents.ids
    - tools/check/controls/profile-dependents-rights/overlay/data/expected/profile-dependents-open.ids
    - tools/check/controls/profile-vocab-discharge/EXPECT
    - tools/check/controls/_good/tree/.planning/STATE.md   # re-rendered by the metadata commit, because STATE.md moves when a plan completes

key-decisions:
  - "a blank, a bare `not-applicable`, an absent key and an empty array are ONE token (`profile-dependents-empty-evidence`), because a bare token is a blank with decoration; the unknown-reason token is separate so the two defects stay distinguishable"
  - "`consulted` is printed twice on purpose (gate_stat for the pass line, message(STATUS) for the failing run): on the run where the number matters -- the run that refused something -- the pass branch never executes"
  - "the two inventory comparisons keep their own prefixes: `profile-discharge-id-missing/-id-extra` is the schema's record-vs-inventory question, `discharge-rules-id-missing/-id-extra` is the derived-set-vs-inventory question; a single doctored inventory line fires both, and the two controls prove one direction each"
  - "the toy tree's `gate` rows resolve at `toy-vocab control toy-control` while its `review`/`none` rows keep the real pointers, so `_good/profile` reads `discharge-resolved=11/11` on a six-record toy tree without a second toy registry row"
  - "the derivation prints its own zero (`discharge-derived=0+0=0`) when the prose source is absent, beside `discharge-rules-derivation-missing`, so an absent source can never look like an empty set that happens to match"
  - "STATE.md's `_good` mirror is re-rendered in the metadata commit: STATE.md is a mirror SOURCE and it moves whenever a plan completes, so the four `cmp`s stay silent at HEAD"

metrics:
  duration: "about 55 minutes (three task commits inside 28 minutes; the closing bookkeeping in a second dispatch after the first hit the 30-minute dispatch limit)"
  completed: 2026-11-29
  gate: "PASS steps=38/38 controls=420/420 gates=165 lines=443"
status: complete
---

# Phase 25 Plan 02: The Applicability Vocabulary — the mechanisms Summary

A blank evidence cell is now a refusal by name, a `not-applicable` reason must be a word of a closed
list, every one of the 21 rule rows states `gate`, `review` or `none` with a pointer that resolves —
and the inventory those rows classify is **derived** from the guardrail prose at gate time, so a
hand-picked subset cannot pass.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD
6b5f144978296cbaef58d7e242bac849635ee2a5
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
gates=164 lines=442
$ grep -v '^#' data/expected/important-gates-count.ids | awk 'NF'
gates 164
lines 442
```

Every figure the plan's checklist walk predicted at this plan's start commit reproduced from the
files: `cpu_s` **432**, `build_s` **36**, `gate_s` **144**, `test_s` **108**, `total_s` **156** over
the five run ids above, and `gates=164 lines=442` matching the pin. Nothing needed correcting.

## What the three tasks landed

| Task | Commit | Files | What it turned on |
|---|---|---|---|
| 1 — Q1 | `c46673cd` | 6 | `not-applicable: <reason>`, the blank refusal, the consulted count |
| 2 — Q2/W22 | `fdf784a9` | 13 | three values, three refusals, the derived inventory, the four mirrors, the registry row |
| 3 — the splice | `6ae9bda7` | 1 | `discharge-rows= discharge-resolved= debt-sources= debt-rows=` onto the merged line (A-25-04) |

The three task commits were made by the plan's first dispatch; this dispatch performed only the
closing bookkeeping — the acceptance re-run, this SUMMARY, and the STATE/ROADMAP update — and edited
no file under `tools/`, `data/` or `core/` except the one re-rendered mirror named below.


> **Re-running these lines at this plan's close (corrected 2026-11-29):** from plan 25-02's
> MD-04 fix onward the `profile` step refuses an absent `FILELIST` (it is how the `review`
> resolver proves a pointer names a tracked record), so a quoted `profile`/`sources`/`important-gates`
> line needs `FL=$(mktemp); git -c core.quotePath=false ls-files --cached --others --exclude-standard | sort > "$FL"`
> and `FILELIST="$FL"` beside `ROOT`/`CHECK_DIR`. The output quoted below is what the line printed when
> it was run with that list; the counts did not change.

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/profile.sh | tail -1
-- profile pass records=155 fields=155 unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3
$ cmake -DROOT=$PWD -DKIND=profile-discharge -P tools/check/records.cmake | tail -2
-- discharge-derived=18+3=21
-- profile-discharge pass records=21 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7
```

## The 21 rows, as measured

```
$ python3 -c "import json,collections;d=json.load(open('data/discharge.json'));c=collections.Counter(r['discharge'] for r in d['rules']);print('gate=%d review=%d none=%d rows=%d'%(c['gate'],c['review'],c['none'],len(d['rules'])))"
gate=11 review=2 none=8 rows=21
$ awk '!/^#/ && NF' data/expected/discharge-rules.ids | wc -l
      21
```

The seven distinct debt ids the eight `none` rows carry: **`T-07`, `T-08`, `T-10`, `T-11`, `F-07`,
`M-09`, `R-04`** (`debt-rows=7`, `debt-sources=2`).

The derivation, run over **both** trees with the plan's own two limbs — the numbers are equal, which
is what makes the rendered mirror safe:

```sh
$ r(){ LC_ALL=C sed -e "s/$(printf '\342\200\262')/-prime/g" -e 's/[^ -~]/-/g' "$@"; }
$ for src in .planning/ops/GUARDRAILS-v0.6.md \
             tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md; do
    s=$(awk '/^### 1\.3/{f=1;next} /^### 1\.4/{f=0} f' "$src")
    printf '%s top=%s prov=%s sum=%s\n' "$src" \
      "$(printf '%s\n' "$s" | grep -o '^\*\*W[0-9]*\(-prime\)\?[′]*\([.][0-9]\)\?' | tr -d '*' | r | sort -u | wc -l | tr -d ' ')" \
      "$(printf '%s\n' "$s" | grep -o '^\*W[0-9]*\(-prime\)\?[′]*[.][0-9]:\*' | tr -d '*:' | r | sort -u | wc -l | tr -d ' ')" \
      "$({ ...the two limbs..., printf 'W11.2\nI9\nci-runs.tsv\n'; } | r | sort -u | wc -l | tr -d ' ')"; done
.planning/ops/GUARDRAILS-v0.6.md top=7 prov=11 sum=21
tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md top=7 prov=11 sum=21
```

7 top-level rows + 11 dotted provisions = 18, plus W22.2's three worked conversions (`W11.2`, `I9`,
`ci-runs.tsv`) = **21** (A-25-01), in both trees.

## Task 1's seven behaviours: accept case and near-miss, each measured

```
=== T1-a: a blank evidence cell, beside a clean row (consulted=1/2)
-- FAIL profile-dependents-empty-evidence: pd-b/evidence
-- profile-dependents-consulted=1/2
-- FAIL profile-dependents-consulted: 1 (rows 2)

=== T1-b: a bare 'not-applicable' and an EMPTY ARRAY, each refused as a blank
-- FAIL profile-dependents-empty-evidence: pd-a/evidence
-- FAIL profile-dependents-empty-evidence: pd-b/evidence
-- FAIL profile-dependents-not-applicable: pd-c/evidence
-- profile-dependents-consulted=0/3
-- FAIL profile-dependents-consulted: 0 (rows 3)

=== T1-c: two examined rows -> consulted=2/2 and no refusal
-- profile-dependents-consulted=2/2
-- profile pass records=155 fields=155 unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3

=== T1-d: the unknown reason alone (the clean case's non-vacuous twin)
-- FAIL profile-dependents-not-applicable: pd-a/evidence
-- profile-dependents-consulted=0/1
-- FAIL profile-dependents-consulted: 0 (rows 1)
```

Behaviour 1 (blank) is T1-a; behaviour 2 (the bare token) and behaviour 5 (the empty array) are T1-b's
first two lines; behaviour 3 (`not-applicable: generator-read` counts as consulted) is T1-c; behaviour
4 (an unknown reason) is T1-b's third line and T1-d; behaviour 6 (`consulted=<n>/<rows>` printed beside
a mismatch) is every `-consulted` line above; behaviour 7 (the clean row in the same file fires
nothing) is T1-a and T1-c — and T1-d is its proof, since the same file with the reason doctored fires.

The committed stand-in, `profile-dependents-rights`, six rows and five EXPECT lines and four FORBID
lines, run on a copy of the good tree:

```
-- FAIL profile-dependents-digest: pd-a/evidence
-- FAIL profile-dependents-owner-observable: pd-b
-- FAIL profile-dependents-not-applicable: pd-c/evidence
-- FAIL profile-dependents-empty-evidence: pd-d/evidence
-- FAIL profile-dependents-empty-evidence: pd-e/evidence
-- profile-dependents-consulted=1/6
-- FAIL profile-dependents-consulted: 1 (rows 6)
-- FAIL profile-discharge-id-missing: ZZZ-99
-- FAIL discharge-rules-id-missing: ZZZ-99
-- discharge-derived=18+3=21
STEP-RC=1
```

`pd-f` (the clean row, `not-applicable: generator-read`) fired nothing, and the `FORBID` file names it
for both new tokens, so `control-forbidden-token` would catch a rule that leaked onto it. `consulted`
is `1/6` because the five doctored rows return early, which is exactly the figure that makes the count
falsifiable.

## Task 2's twelve behaviours: accept case and near-miss, each measured

```
=== N1: I9 -> .planning/milestones/v0.5.0-MILESTONE-CLOSE.md#8 (dated file, undated section)
-- FAIL profile-discharge-review-missing: W14-prime/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
-- FAIL profile-discharge-review-missing: I9/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
-- discharge-derived=18+3=21

=== N1b: I9 -> #5 (measured dates=1) resolves
-- discharge-derived=18+3=21

=== N2: W18 -> gated (the dead long form)
-- FAIL profile-discharge-unregistered: W18/gated
-- discharge-derived=18+3=21

=== N2b: W11.2 pointer -> prose 'see the gate'
-- FAIL profile-discharge-unregistered: W11.2/see the gate
-- discharge-derived=18+3=21

=== N3: absent .planning/ops/GUARDRAILS-v0.6.md
-- FAIL discharge-rules-derivation-missing: .planning/ops/GUARDRAILS-v0.6.md
-- discharge-derived=0+0=0

=== N4: every gate row -> none (ng=0)
-- FAIL profile-discharge-none-unrecorded: W14-prime.1
-- FAIL profile-discharge-none-unrecorded: W14-prime.2
-- FAIL profile-discharge-none-unrecorded: W18
-- FAIL profile-discharge-none-unrecorded: W18.1
-- FAIL profile-discharge-none-unrecorded: W18.2
-- FAIL profile-discharge-none-unrecorded: W21
-- FAIL profile-discharge-none-unrecorded: W21.1
-- FAIL profile-discharge-none-unrecorded: W22
-- FAIL profile-discharge-none-unrecorded: W22.1
-- FAIL profile-discharge-none-unrecorded: W22.2
-- FAIL profile-discharge-none-unrecorded: W23
-- FAIL profile-discharge-resolved-zero: 0/0
-- discharge-derived=18+3=21

=== N5a: inventory loses the line W18
-- FAIL profile-discharge-id-extra: W18
-- FAIL discharge-rules-id-extra: W18
-- discharge-derived=18+3=21

=== N5b: inventory gains ZZZ-99
-- FAIL profile-discharge-id-missing: ZZZ-99
-- FAIL discharge-rules-id-missing: ZZZ-99
-- discharge-derived=18+3=21

=== N6: W11.2 none row with '-' debt and empty reversal
-- FAIL profile-discharge-none-unrecorded: W11.2
-- discharge-derived=18+3=21
```

Test 1 (the 21 committed rows pass, `11/11` resolved) is the kind's pass line above. Tests 2 and 3 (a
prose pointer refused, a real triple resolved) are N2b and the pass line. Tests 4 and 5 (the dated
file with an undated section refused; `#5`, `dates=1`, resolves) are N1 and N1b — N1's scratch `sed`
re-pointed **both** `#`-pointers, so `W14-prime` (normally `#7`) fired beside `I9`; the §8 refusal is
the one under test. Test 6 (`none` with `-` and no reversal refused; a debt id in either ledger plus a
≥3-underscore reversal resolves) is N6 plus the pass line. Test 7 (one inventory line deleted is
`-id-extra`, one added is `-id-missing`) is N5a and N5b. Test 8 (`_good/profile` green with the four
mirrors) is below. Test 9 (the dead `gated`) is N2. Test 10 (an absent prose source refused by name)
is N3. Test 11 (`resolved-zero: 0/0`) is N4's last line. Test 12 (the two rows pointing at
`profile-discharge control profile-vocab-discharge` resolve) is the `11/11` figure.

The consolidated control, six EXPECT lines, run on a copy of the good tree:

```
-- FAIL profile-vocab-pair: core-writes
-- FAIL profile-vocab-count-stale: applicable-vocab (printed 4, expected 3)
-- profile-dependents open rows=0 until=phase-26-freeze
-- FAIL profile-discharge-unregistered: W11.2/see the gate
-- FAIL profile-discharge-review-missing: I9/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
-- FAIL profile-discharge-none-unrecorded: ci-runs.tsv
-- FAIL profile-discharge-id-extra: W18
-- FAIL discharge-rules-id-extra: W18
-- discharge-derived=18+3=21
STEP-RC=1
```

and the good tree itself:

```
$ _good/profile
-- profile-dependents open rows=0 until=phase-26-freeze
-- discharge-derived=18+3=21
-- profile pass records=6 fields=6 unknown-fields=2 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3
STEP-RC=0
```

Both controls are `control ok`, and the whole runner agrees:

```
$ sh tools/check/run-controls.sh
control ok   profile-dependents-rights
control ok   profile-vocab-discharge
rc=0
```

## The four `ascii-render` mirrors (A-25-08), and what the rendering leaves intact

```
$ r(){ LC_ALL=C sed -e "s/$(printf '\342\200\262')/-prime/g" -e 's/[^ -~]/-/g' "$@"; }
$ for f in .planning/ops/GUARDRAILS-v0.6.md .planning/STATE.md \
           .planning/milestones/v0.5.0-MILESTONE-AUDIT.md \
           .planning/milestones/v0.5.0-MILESTONE-CLOSE.md; do
    r "$f" | cmp -s - "tools/check/controls/_good/tree/$f" && echo "cmp-silent $f"; done
cmp-silent .planning/ops/GUARDRAILS-v0.6.md
cmp-silent .planning/STATE.md
cmp-silent .planning/milestones/v0.5.0-MILESTONE-AUDIT.md
cmp-silent .planning/milestones/v0.5.0-MILESTONE-CLOSE.md
$ for i in M-09 R-04 F-07 T-07 T-08 T-10 T-11; do
    printf '%s audit=%s state=%s\n' "$i" "$(grep -cw -- "$i" .../v0.5.0-MILESTONE-AUDIT.md)" \
      "$(grep -cw -- "$i" .../_good/tree/.planning/STATE.md)"; done
M-09 audit=7 state=0
R-04 audit=3 state=0
F-07 audit=4 state=2
T-07 audit=2 state=0
T-08 audit=2 state=0
T-10 audit=3 state=0
T-11 audit=4 state=0
$ for n in 5 7 8; do ... sed -n "${a},${b}p" <rendered close mirror> | grep -c '2026-' ...; done
section 5 lines 209-263 dates=1
section 7 lines 304-334 dates=2
section 8 lines 334-383 dates=0
```

The rendering is forced, not preferred: `tools/check/integrity.cmake:62-66` refuses any non-ASCII
byte under `tools/`, and the four sources carry **71** (guardrail), **95** (`STATE.md`, one more than
the 94 the amendment measured, because plan 25-01's completion moved the file), **191** (audit record)
and **48** (close record) non-ASCII lines, so a byte-identical copy of any of them is
`-- FAIL integrity-non-ascii` before a resolver ever runs. `STATE.md`'s mirror is re-rendered by this
plan's metadata commit for the same reason in reverse: `STATE.md` is a mirror **source** and it moves
whenever a plan completes.

## Accepted limitations, recorded rather than closed

- **A-25-02's prose-pair residual.** The derived set and the debt resolvers read prose that a doctored
  pair could make agree. Closing it would be a new drift mechanism (R16); the property kept is that a
  rotted mirror changes the derived set or a resolver's answer and `_good/profile` goes red.
- **A-25-08's `ascii-render` mapping applies to all four mirrors.** Every stored id is ASCII
  (`W14-prime`), the guardrail keeps its own U+2032 spelling unedited, and **no** byte-class regex is
  put on the id column; the mapping is a spelling normalization, not a filter — the counts stay 7 and
  11 in both trees, all seven debt ids stay whole tokens, and §5's/§7's dates survive while §8 stays
  dateless.
- **The mirror drift limb is a verify, not a committed check.** No step or control re-runs
  `ascii-render <src> | cmp - <mirror>`; a rotted mirror is caught by its effect (the derived set or a
  resolver's answer changes) and not by the `cmp` itself. Adding the `cmp` would be a new mechanism
  under a phase whose token list is fixed (R16), so it is recorded here and in the phase record.

## The ten-item retarget walk, as executed

1. **Recompute, do not quote.** The window print above; every figure agreed with the file.
2. **Name the rows.** Taken: W11 (the count-gate contract), W18 (the mechanism half), W18.1 (the rights
   refusals, unchanged and still first in `hook_record`), W22/W22.1/W22.2, W23. Binding: I1, I4/I5,
   I7, I10, I12, I13. Refusals obeyed: R9–R16, especially R13 (no `docs/formats/` page) and R16 (the
   inventory is bounded to this milestone's rule rows plus the three worked conversions, not the
   439-line registry). Atomic shape: A7's mechanism half, an ancestor of the first ledger row.
3. **Name the counts and their files.** Measured after the work: `discharge-rows` 21, `discharge-resolved`
   11/11, `debt-sources` 2, `debt-rows` 7, `discharge-derived` 18+3=21, `consulted` 0/0 real and 1/6 in
   the control, `gates` 165, `lines` 443. Each is printed from its own file; none was incremented by hand.
4. **Predict both branches.** Both measured, listed above: the registry triple vs prose, the dated
   section vs the undated one, the debt pair vs `-`, the deleted vs added inventory line, and
   `1/6` vs `0/0` vs a mismatch.
5. **Prove each predicate before committing.** Nine refusals plus Q1's three, accept case and
   near-miss each, measured in this session rather than quoted from `25-RESEARCH.md`.
6. **Never re-ask.** A-25-01 (21 rows), A-25-02 (the prose copy), A-25-03 (the third count token),
   A-25-04 (the splice), A-25-05 (the empty inventory) and A-25-08 (the four renderings) cited by id.
7. **Container gate and hygiene limbs.** `not run: the container gate is the phase exit's obligation
   (plan 25-03)`. `sh tools/hygiene.sh --tree` is clean at this commit:
   `-- hygiene pass mode=tree hygiene-files=3134 hygiene-selftest=3/3`.
8. **The deferral records.** Phase 26 owns the 48 ledger rows (A8) and the prediction freeze (A9);
   Phase 27 the variant probe; Phase 29 the lookup and the close. `W19`/`W19.1`/`W19.2`,
   `W20`/`W20.1`/`W20.2` are `none` rows whose reversal names the phase that will mechanise them;
   `W21`/`W21.1` point at W15's model limb because W21.1 says W21 *reuses* it; F-12's directory limb
   is plan 25-03's and is not re-pointed here (a second pointer would need a second column, W18.2's
   append).
9. **The tier ceiling.** Every artifact is evidence tier **none** (W14-prime.2): a discharge row is a
   classification of this tree against its own guardrails, and a resolved pointer is a join, not
   evidence. No claim minted.
10. **Price from this plan's own start commit; name the lever.** The derived-set derivation is two
    `awk`/`grep` limbs over the guardrail, the resolver reads are one `file(READ)` per record, cached;
    the one registry row 0.005; the four mirrors add copy work to `build_tree`, local only. Plan charge
    0.01. **Lever taken: none.**

## Deviations from Plan

None in the delivered mechanism. The three tasks landed as written, and this dispatch changed no
implementation file. Two bookkeeping facts are recorded as deviations from the *verify text*, not from
the tree:

**1. [plan-text defect] Task 2's `<verify>` cannot run as written.**
- **Found during:** the closing acceptance re-run.
- **Issue:** four of the block's scratch-tree limbs start with `cd / && rm -rf "$T" && T=$(mktemp -d)
  && … && cp -R .planning data docs tools "$T/t/"` and never return to the repository root, so the
  copy fails (`cp: .planning: No such file or directory`) and the last four limbs — the `gated`
  near-miss, the absent-prose-source near-miss, the `resolved-zero` near-miss and the four mirror
  `cmp`s — never execute. Run verbatim the block exits 1 on the mirror line alone.
- **Fix:** run with the working directory restored (`cd "$R"` in place of `cd /`, one substitution,
  nothing else changed). Every assertion then passes and the block exits 0.
- **Recorded as:** an open item below and a planning lesson for the phase record; the tree meets every
  criterion the block tests.

**2. [bookkeeping] `STATE.md`'s `_good` mirror is re-rendered in this plan's metadata commit.**
- **Why:** `STATE.md` is one of the four `ascii-render` mirror sources, and completing a plan moves it.
  Leaving the mirror un-rendered would leave HEAD violating the plan's own four-`cmp` criterion.
- **What:** `r .planning/STATE.md > tools/check/controls/_good/tree/.planning/STATE.md`, the one named
  mapping, then the four `cmp`s re-run silent, `_good/profile` re-run green, and the debt ids re-counted
  (`F-07` 2 in the STATE mirror, unchanged).

### Auth gates

None. No package was installed, so the package-legitimacy gate did not fire.

## Open items

1. **Task 2's `<verify>` block carries a `cwd` defect** (deviation 1 above): verbatim it cannot reach
   its last four limbs. The corrected run passes; the plan text should be amended before another
   executor quotes it.
2. **A deleted `data/expected/profile-dependents-open.ids` is still not refused by name** (carried from
   25-01). An unreadable pin makes the kind the decider, so the real tree fails `-file-missing` and a
   tree that also carried a ledger could pass without its opening state declared.
3. **The mirror drift limb is not a committed check** (see Accepted limitations). A rotted mirror is
   caught by its effect, not by a `cmp` in the gate.
4. **The container gate is not run here:** `not run: the container gate is the phase exit's obligation
   (plan 25-03)`. This plan changed no filesystem primitive.
5. **`cmp` of the two full gate logs is not byte-silent, and cannot be.** The logs carry `step-time`,
   `gate-cpu` and `gate-time`, which `tools/gate.sh:4-6` declares are measurement lines, not tokens;
   over the summary line they are byte-identical. The orchestrator ran both shells sequentially and
   reported the two summary lines byte-identical; the `sh` log on disk carries the merged line quoted
   below.
6. **`data/expected/profile-dependents.ids` is still empty by design** (A-25-05). Phase 26 owns the 48
   ledger rows; `consulted=0/0` on the real tree is the declared opening state, not silence.

## Known Stubs

None that reduce this plan's goal. The 48 ledger rows are Phase 26's and the declared `0/0` is pinned
by `profile-dependents-open.ids` in both directions. No placeholder text, no empty value flowing to a
check, no unwired data source.

## Threat Flags

No new surface beyond the plan's `<threat_model>`. The four `.planning` mirrors are read-only copies
under the control tree, and every read is `file(READ)` of one committed record, cached, with a named
refusal when absent — T-25-06..T-25-11's mitigations, committed and exercised.

## The gate, at the final task's commit

```
$ sh tools/gate.sh     -> rc 0        (log: /tmp/ivs-gate-sh.log, 563 lines, gate-time total=131, gate-cpu user=162.65 sys=131.95)
$ dash tools/gate.sh   -> rc 0        (run by the orchestrator; the summary line is byte-identical to the sh one)
gate: PASS steps=38/38 controls=420/420 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120
  cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=129
  ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74
  patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291
  policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12
  scanned=747 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6
  exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3134
  binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31
  host-dependent=3 release-only=2 mode=tree hygiene-files=3134 hygiene-selftest=3/3 history-commits=1
  gates=165 lines=443 input-rows=31 input-policies=11 input-profile-fields=31 files=3134 listings=7
  listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1
  literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141
  hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155
  unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7
  applicable-vocab=3 discharge-vocab=3 denotation=3/3 psg-rules=21 psg-vectors=120 psg-policies=12
  release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9
  admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8
  verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9
  classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7
  stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5126
  tests-executed=5120 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67
  stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
$ grep -qx -- '-- profile pass records=155 fields=155 unknown-fields=48 discharge-rows=21 \
    discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3' \
    /tmp/ivs-gate-sh.log && echo "the gate log itself carries the merged line"
the gate log itself carries the merged line
```

Invariants, each read from its own file at this commit:

```
$ ls tools/check/steps/*.sh | wc -l                    -> 38
$ ls data/golden/ | wc -l                              -> 29
$ awk '!/^#/ && NF' data/expected/profile-fields.ids | wc -l -> 155
$ git diff --name-only 6b5f1449..HEAD -- data/profiles/ | wc -l -> 0
$ sh tools/hygiene.sh --tree | tail -1  -> -- hygiene pass mode=tree hygiene-files=3134 hygiene-selftest=3/3
$ git status --porcelain                -> (empty)
```

`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`

## Self-Check

Every artifact the plan declares, checked on disk at this commit:

```
FOUND: tools/check/kinds/profile-dependents.cmake        (Q1's three tokens + consulted)
FOUND: tools/check/kinds/profile-discharge.cmake         (six tokens, three resolvers, the derivation)
FOUND: tools/check/steps/profile.sh                      (the splice, four stats before three tokens)
FOUND: data/discharge.json                               (21 rows, 11/2/8)
FOUND: data/expected/discharge-rules.ids                 (21 ids)
FOUND: data/expected/important-gates.ids                 (165 gates, 443 lines, the profile-discharge row last)
FOUND: data/expected/important-gates-count.ids           (gates 165, lines 443)
FOUND: tools/check/controls/_good/tree/data/discharge.json
FOUND: tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md
FOUND: tools/check/controls/_good/tree/.planning/STATE.md
FOUND: tools/check/controls/_good/tree/.planning/milestones/v0.5.0-MILESTONE-AUDIT.md
FOUND: tools/check/controls/_good/tree/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md
FOUND: tools/check/controls/profile-vocab-discharge/EXPECT        (6 lines)
FOUND: tools/check/controls/profile-dependents-rights/EXPECT      (6 lines)
FOUND: tools/check/controls/profile-dependents-rights/FORBID      (4 lines)
FOUND: c46673cd (task 1)
FOUND: fdf784a9 (task 2)
FOUND: 6ae9bda7 (task 3)
```

## Self-Check: PASSED
