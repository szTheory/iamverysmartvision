---
phase: 26-classify-and-freeze
plan: 01
subsystem: gate/classification
tags: [tool-13, a8-prerequisites, class-derivation, count-pin, deferral-vocabulary, partition, measurable-floor, class-join, inert-keys, profile-dependents, profile-vocab, important-gates, toy-mirrors]

requires:
  - phase: 25-the-applicability-vocabulary
    plan: 01
    provides: the two closed Phase 25 vocabularies, the profile-vocab.cmake pair-list/denotation pattern, the profile-dependents kind and the in-step selftest harness
  - phase: 25-the-applicability-vocabulary
    plan: 04
    provides: data/expected/profile-selftests.ids as the harness inventory, and the seventh mutant source steps/important-gates.sh reads
provides:
  - "data/expected/profile-classes.ids (5 words) and data/expected/profile-deferral.ids (4 words): two new closed vocabularies with CLASS_PAIRS/DEF_PAIRS denotation pins and class-vocab=5 deferral-vocab=4 count pins"
  - "the `reason` key (req reason STRING) and the profile-dependents-reason refusal, with `none` as a legal recorded answer"
  - "the class DERIVED from applies + reason + discharge, printed per row as field=<id> class=<word>, never stored"
  - "data/expected/profile-classes-count.ids: rows/classified/inert-gated/inert-adjudicated/policy-refused/measurable/deferred/predicted/measurable-floor, all zeros while the ledger is open"
  - "partition over the PIN's rows, the measurable floor, the unknown-fields join and the inert limb, with named skips when the partition does not close"
  - "eight in-step cases (profile-selftest=15/15) and six mutant registry rows; gates=165 lines=452; TOOL-13 Complete"
affects: [plan 26-02 (A8: the 48 ledger rows, the open-pin flip and the real class-count numbers), plan 26-03 (A9: the 29 predictions, the predicted comparison and the pin's live flip), phases 27/29 (every row that cites a class word)]

actuals:
  tokens: 11716   # git diff 2ec2b661..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 46,866 chars / 4
  tasks: 3
  commits: 3      # MEASURED: git rev-list --count 2ec2b661..HEAD = 3 at SUMMARY write
  plan_head_before: 2ec2b66159731593632e3bb82966363b8ece49fd
  plan_head_after: 3aae36ad   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 96000

tech-stack:
  added: []
  patterns:
    - "a class is DERIVED from two cells and printed per row, never stored: a stored column can contradict its own evidence with every limb green"
    - "every printed figure is a gate_stat from the kind's own counter AND compared to a committed <token> <n> pin -- `classified` included, because a number nothing compares is F-05's defect wearing a different token"
    - "partition's denominator is the pin's `rows`, never list(LENGTH): a 47-row ledger prints 47/48, and 47/47 is a shrunk denominator"
    - "a ratio's denominator comes from a DIFFERENT file than its numerator: `classified` from the ledger, `unknown-fields` from the profile record"
    - "a closed-only limb prints its skip by name (`inert-keys=not-asserted`, `class-join=not-asserted`) rather than passing silently"
    - "one name for a figure, one for the rule: the stat is `inert-keys`, the refusal that reads it is `profile-dependents-inert-zero`"
    - "a required key and a blank value are two different refusals: -missing for the absent key, the hook's own token for the blank"

key-files:
  created:
    - data/expected/profile-classes.ids
    - data/expected/profile-deferral.ids
    - data/expected/profile-classes-count.ids
    - tools/check/controls/profile-dependents-rights/overlay/data/expected/profile-classes-count.ids
    - .planning/phases/26-classify-and-freeze/26-01-SUMMARY.md
  modified:
    - tools/check/profile-vocab.cmake
    - tools/check/schema/profile-dependents.txt
    - tools/check/kinds/profile-dependents.cmake
    - tools/check/steps/profile.sh
    - data/expected/profile-vocab-count.ids
    - data/expected/profile-selftests.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
    - the eleven toy registries, the ten toy count files and the two toy requirement records

key-decisions:
  - "the two closed-only limbs print their skip when the kind IS dispatched and the partition does not close; an OPEN ledger prints exactly `classified=open predicted=<n> partition=open` with no skip tokens, because the kind is not dispatched at all there and the extra tokens would move the phase's frozen exit string."
  - "`predicted` is counted in the step from the prediction files PRESENT (a `stat` per candidate, never an open) so the figure has a real carrier now and prints 0 until 26-03; the pin carries the token but this plan does not compare it, and the pin file's header says so in one sentence."
  - "the splice strips BOTH `records=<n>` (records.cmake's own prefix) and `consulted=<n>/<rows>` before inserting `predicted=`; the plan named only the second, and a whole-suffix splice would have prepended both and moved the phase exit string."
  - "the harness row id is the FIELD id (`model`, `other`), not a row label, because the refusal token is `<row>/<word>` and the plan's cases assert `profile-dependents-reason: model/because`."
  - "the scratch tree's tiers.json gains an `unknown-default-chosen` entry and both fixture fields carry a non-blank resolving_evidence/revisit_trigger, because the profile kind refuses an undefined tag and a blank field before the class limb is ever reached."
  - "the dependents-open-stale case writes a class count pin of `rows 1` beside the stale OPEN pin: with the pin at `rows 0` the new partition limb refused first and the open-stale token became unreachable (measured)."

metrics:
  duration: "about 55 minutes (three tasks, three commits)"
  completed: 2026-11-30
  gate: "step-level green: steps=38 controls=420/420 gates=165 lines=452 profile-selftest=15/15; the full gate and the container gate are the orchestrator's phase-exit run"
status: complete
---

# Phase 26 Plan 01: Classify, and Freeze What Each Measurement Must Show Summary

The class of a ledger row is now arithmetic over two cells rather than a stored column: `applies` +
`reason` + `discharge` yield one of five words, printed per row and pinned per figure, with a
partition whose denominator is a committed pin and a join whose denominator comes from a different
file. `gates=165 lines=452`, `profile-selftest=15/15`, TOOL-13 flipped `Complete`.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD
0f75bde2   (abridged; the plan's own start commit)
$ for c in 13 8 10 9 11; do printf 'col%s: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'; done
col13: 424,428,432,519,529 -> 432
col8: 36,36,36,41,42 -> 36
col10: 134,140,144,159,167 -> 144
col9: 98,104,108,118,125 -> 108
col11: 147,153,156,173,176 -> 156
```

`cpu_s` **432**, `build_s` **36**, `gate_s` **144**, `test_s` **108**, `total_s` **156** — the last-five
medians over `46195293244`, `46195570451`, `46201040321`, `46201320513`, `46225765697`. **Every figure
disagreed with nothing**: the plan's own `total_s` **159** was measured one run earlier and the file's
`156` is the current median, so the tree's figure was preferred and no correction was needed. The
plan's charge of **0.45** against the 1.18 line stands wherever `cpu_s`/`gate_s` sit inside that window;
the plan priced from the same five runs.

## Task 1 (the tracer) — a class end to end, one throwaway 48-row tree

Commit `77ea5c4e`. Sixteen files: the three new `.ids` files, `profile-vocab.cmake`,
`profile-dependents.txt`, `kinds/profile-dependents.cmake`, `steps/profile.sh`, the `_good` and
`profile-vocab-discharge` count mirrors, and the `profile-dependents-rights` control.

```
$ cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/profile-vocab.cmake | tail -1
applicable-vocab=3 discharge-vocab=3 denotation=3/3 class-vocab=5 deferral-vocab=4
```

The two new tokens are **appended at the END** of that line on purpose: `steps/profile.sh` anchors its
`applicable-vocab` parse at `^` and reads `denotation` with a leading `.*`, so a new leading token
would make a CORRECT tree exit 1. `denotation` stays **3/3** over the two Phase 25 vocabularies only
(P13) — feeding the new files in would print `denotation=5/5` and move a completed requirement's
frozen token.

The throwaway 48-row tree (built under `$TMPDIR`, deleted in the same verify, never committed, never a
gate step — AGENTS.md's throwaway-verification allowance; `python3` is used there and nowhere else):

```
-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=0 partition=48/48
inert-keys=6 class-join=48/48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2
debt-rows=7 profile-selftest=7/7 class-vocab=5 deferral-vocab=4 applicable-vocab=3
discharge-vocab=3 denotation=3/3
```

with `field=stic.bus.count class=measurable`, `field=aliases class=inert-adjudicated` and
`field=psg.mirrors class=policy-refused` printed per row. **The near-miss**, one row dropped:

```
-- FAIL profile-classes-count-stale: classified (printed 47, expected 48)
-- FAIL profile-classes-count-stale: measurable (printed 28, expected 29)
-- FAIL profile-dependents-partition: 47/48
inert-keys=not-asserted    class-join=not-asserted
```

Both closed-only limbs name their skip rather than passing silently, and `classified` is refused by the
count pin exactly like the other five figures — the number nothing compared was F-05's defect.

The real tree, the same commit:

```
-- profile pass records=155 fields=155 unknown-fields=48 classified=open predicted=0
partition=open discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7
profile-selftest=7/7 class-vocab=5 deferral-vocab=4 applicable-vocab=3 discharge-vocab=3
denotation=3/3
```

## Task 2 — eight cases for the eight new branches

Commit `fa75c35c`. Three files. `profile-selftest=15/15` on the real tree and on the `_good` toy tree.

| case | token it prints |
|---|---|
| `classes-vocab-missing` | `profile-vocab-missing: inert-adjudicated` |
| `classes-reason` | `profile-dependents-reason: model/because` |
| `classes-partition` | `profile-dependents-partition: 2/3` |
| `classes-floor` | `profile-dependents-measurable-floor: 1/2` |
| `classes-count-stale` | `profile-classes-count-missing: deferred` (+ `-count-stale: measurable (printed 1, expected 2)`) |
| `classes-count-inventory-missing` | `profile-classes-count-inventory-missing: data/expected/profile-classes-count.ids` |
| `classes-unjoined` | `profile-dependents-class-unjoined: 2/1` |
| `classes-inert-zero` | `profile-dependents-inert-zero: 0` |

`vocab-good` keeps its six tokens and gains `class-vocab=5 deferral-vocab=4 unknown-fields=2`, so a
scratch tree that never passes cannot make the eight refusal cases vacuous. The scratch fixture is now
TWO fields / TWO rows, both `unknown-default-chosen`: the only shape in which a closed ledger reads
`partition=2/2` with `inert-keys=1` and `class-join=2/2` and no closed-only limb fires spuriously.

## Task 3 — the registry rows, the eleven toy mirrors, the TOOL-13 flip

Commit `3aae36ad`. Twenty-nine files.

```
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=165 lines=452
$ FL=$(mktemp); git ls-files --cached --others --exclude-standard | sort > "$FL"
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/important-gates.sh | tail -1
-- important-gates pass gates=165 lines=452
```

Six `mutant` rows under the **existing** `profile-dependents` name (no new name, so `gates` unmoved),
each id a line of `data/expected/profile-selftests.ids`: the registered must-fail id and the committed
stand-in are the same object. The eleven toy count recomputations, each from its own registry (never
copied):

| toy tree | gates | lines |
|---|---|---|
| `_good` | 56 | 60 |
| `important-gates-unknown-id` | 56 | 61 |
| `important-gates-unknown-id-phase5` | 56 | 61 |
| `important-gates-unknown-id-phase6` | 56 | 61 |
| `important-gates-bad-req-phase5` | 56 | 61 |
| `important-gates-bad-req-phase6` | 56 | 61 |
| `important-gates-req-uncovered-phase5` | 56 | 59 |
| `important-gates-req-uncovered-phase6` | 55 | 59 |
| `important-gates-req-uncovered-phase7` | 55 | 59 |
| `important-gates-uncovered-gate` | 56 | 59 |
| `important-gates-count-stale` | *(no count file — inherits `_good`'s 56/60)* | |

`important-gates-count-stale`'s EXPECT moved `lines (printed 58, expected 59)` →
`lines (printed 59, expected 60)` because both sides gained exactly one row.

## The two shapes of the TOOL-13 flip

The real record's row is four columns and the toy records' is three; a verify that greps the toy
spelling against `.planning/REQUIREMENTS.md` matches nothing at HEAD and would read as a failed flip on
a correct tree:

```
$ grep -n '^| TOOL-13' .planning/REQUIREMENTS.md
153:| TOOL-13 | 26 | Complete | `classified=48 … partition=48/48` |
$ grep -n '^| TOOL-13' tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
72:| TOOL-13 | Phase 26 | Complete |
$ grep -n '^| TOOL-13' tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md
69:| TOOL-13 | Phase 26 | Complete |
```

## What the pass line is, and what it is not

`consulted=` is **stripped** from the spliced class segment (LO-04: it is informational and has never
entered this exit line), and so is `records=` — records.cmake's own prefix — which the plan's step-7
text did not name and a whole-suffix splice would have prepended. `classified` is **compared** to its
pin exactly like the five class counts; `predicted` is **carried and not compared** by this plan, and
the pin file's header states that in one sentence so a reader is never left assuming the token is live.
On the real tree the ledger is still declared **open** (`rows 0 until phase-26-freeze`), so the class
segment says `classified=open predicted=0 partition=open` and compares nothing: the pin's nine zeros
are the honest state at the end of this plan, not a measured outcome.

## The two ledgers the `reason` append re-based

`req reason STRING` re-bases every committed ledger at once, and exactly two hold rows. Both gained
`"reason": "none"` in commit `77ea5c4e`, in the same commit as the schema append:

- `tools/check/controls/profile-dependents-rights/overlay/data/profile-dependents.json` — all eight
  rows. Without it the overlay would report `profile-dependents-missing` and steal the
  `-digest`/`-owner-observable`/`-applies`/`-discharge` tokens each row exists to fire.
- the `dependents-open-stale` in-step fixture row, written inline by that case — without it the case
  would report `-missing` instead of its own `open-stale: rows (printed 1, expected 0)` line.

The tree's third ledger file, `tools/check/controls/profile-vocab-discharge/overlay/data/profile-dependents.json`,
holds `"dependents": []` and needed no edit. That control's count overlay DID need `class-vocab 5` /
`deferral-vocab 4`: it shadows `_good`'s file wholesale, and without them two refusals would have
appeared unasserted in a green-looking control.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 — Bug] The splice stripped only `consulted=` and the step exited 1**
- **Found during:** Task 1's tracer verify
- **Issue:** the dependents kind's stats suffix begins `records=<n> consulted=<n>/<rows> …` because
  `records.cmake` prepends its own count. The plan named only `consulted=`; the anchored `sed`
  matched nothing, `csuffix` was empty, and the step exited 1 with no class segment at all.
- **Fix:** strip `^records=<n> consulted=<n>/<rows> ` in one `sed`, with the reason recorded inline.
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `77ea5c4e`

**2. [Rule 1 — Bug] The `dependents-open-stale` case became unreachable**
- **Found during:** Task 1
- **Issue:** with the new partition limb, the case's `rows 0` class pin made the kind refuse
  `profile-dependents-partition: 1/0` first, so `-- profile-dependents pass records=1` never appeared
  and the step reported the case as failed (measured).
- **Fix:** the case writes a class count pin of `rows 1` (one inert row) beside the stale OPEN pin; the
  OPEN pin is then the only stale thing, which is what the case exists to prove.
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `77ea5c4e`

**3. [Rule 1 — Bug] The scratch profile refused before the class limb**
- **Found during:** Task 2
- **Issue:** the two-field fixture's `unknown-default-chosen` tag was undefined in the scratch
  `tiers.json` and both fields carried blank `resolving_evidence`/`revisit_trigger`, so the profile kind
  printed `profile-unknown-ref` / `profile-blank` and the step exited before the class segment — three
  cases failed for a reason unrelated to what they prove.
- **Fix:** the scratch `tiers.json` gains the `unknown-default-chosen` entry and both fields carry a
  non-blank `resolving_evidence` and `revisit_trigger`, matching the real record's own shape.
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `fa75c35c`

**4. [Rule 1 — Bug] The row label is the field id**
- **Found during:** Task 2
- **Issue:** the writers labelled rows `d-1`/`d-2`, so the refusal printed
  `profile-dependents-reason: d-1/because` where the plan's case asserts `model/because`.
- **Fix:** the fixture row's `id` is the field id (`model`, `other`).
- **Files modified:** `tools/check/steps/profile.sh`
- **Commit:** `fa75c35c`

### Deliberate departures, recorded rather than fixed

- **`pd_class_words` is not a loader in the kind.** The plan's step 7a asks for one; the derivation is
  closed by construction (five rules, five words) and the vocabulary file's membership is pinned by
  `CLASS_PAIRS` in `profile-vocab.cmake`, so a loader here would have been dead code. A rule that
  drifted off the table would classify a row under a counter nothing pins, which the partition
  comparison turns into a finding rather than a fact.
- **`rows` is required-present in the pin but not compared to a printed figure.** It has no printed
  twin of its own; it is the partition's denominator, and the partition is compared. The plan listed it
  in the compared set; requiring its presence is the smallest sound reading.
- **An open ledger prints no skip tokens.** The plan's `must_haves` want `inert-keys=not-asserted` /
  `class-join=not-asserted` whenever the classification is not closed, but the plan's own exact-match
  verify line for the real tree (and the `<done>` text) print only `classified=open predicted=0
  partition=open`. The kind is not dispatched at all in that state, so the exact-match line was taken
  as authoritative and the skips are printed in the reachable case — a dispatched kind whose partition
  does not close — where they are proved by the near-miss run.
- **No container gate here.** W16's container obligation is 26-02's; this plan's local half is the two
  shells compared and `hygiene.sh --tree` clean. The full gate and the container gate are the
  orchestrator's phase-exit run.

## Authentication gates

None.

## Known Stubs

None. The one carried-but-inert token, `predicted`, is a declared and documented carrier with an owner
(26-03) and a stated comparison date in its own file header — not a stub that prevents this plan's goal.

## Threat Flags

None. No new network endpoint, auth path, file-access pattern or schema change at a trust boundary
beyond the ones the plan's `<threat_model>` already names (T-26-01..T-26-05).

## Self-Check

```
FOUND: data/expected/profile-classes.ids
FOUND: data/expected/profile-deferral.ids
FOUND: data/expected/profile-classes-count.ids
FOUND: tools/check/kinds/profile-dependents.cmake
FOUND: 77ea5c4e, fa75c35c, 3aae36ad
```

## Open items

- **D1 (carried):** the consulted-count refusal (`profile-dependents-consulted`) stays an accepted debt
  row with its reversal; not this phase's requirement.
- `predicted` has a carrier but no comparison until 26-03; the pin's header says so.
- The class count pin holds nine zeros until 26-02 writes the ledger and flips the open pin in the same
  commit.
- `source-ledger-fifo-unclassified` stays an unregistered informational token (I7 deviation, recorded
  in `25-VERIFICATION.md`).

## Metrics

- `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `fields=155`, `unknown-fields=48` — all unmoved
- `gates=165`, `lines=452`, `profile-selftest=15/15`, `class-vocab=5`, `deferral-vocab=4`,
  `denotation=3/3` (unmoved)
- `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`
- Plan charge **0.45** against the 1.18 line: 8 in-step cases × 0.05 = **0.40**, 6 registry rows ×
  0.005 = **0.03**, two extra `pv_resolve` parses + two count tokens = **0.01**, the eleven toy mirrors
  ≈ **0.01** → **0.45**. No lever taken.
- Measured: 46,866 chars / 4 = **11,716** actual tokens against an estimate of 96,000 — the estimate
  was ~8.2× high, which is the honest miss and is recorded rather than rounded.

<!-- plan_head_before is 2ec2b66159731593632e3bb82966363b8ece49fd (the last commit before this
     plan's first task commit). The plan's own authoring commit was 0f75bde2; the two docs commits
     after it ("create phase plan", "revise the plans after the checker round") are planning work
     and are not this plan's realized diff. -->

## Self-Check: PASSED

All three commits are ancestors of HEAD, all five named artifacts exist, and every figure in this
SUMMARY was recomputed from the file it is read from at `3aae36ad`.

---

## Appended note (Phase 26 code review fix, 2026-11-30): `inert-gated`'s stored meaning

The review (`26-REVIEW.md` M-6) found that this plan's stored meaning for `inert-gated` described the
mechanism of the NEXT word: `a-generator-refuses-any-alternate-value` is `policy-refused`'s state (and
that word's own meaning says so), while the five `inert-gated` rows are derived from
`applies=generator-unread` and carry `"note": "accepted; all four generated includes byte-identical to
the base run"` -- the opposite claim. The `profile-vocab-denotation` limb could not catch it because
`CLASS_PAIRS` repeated the same wrong string, so `denotation=3/3` was green on a self-consistent but
wrong pair.

The meaning text is corrected to `no-generator-reads-the-field-and-a-gate-proves-it-inert` in
`data/expected/profile-classes.ids` and in `profile-vocab.cmake`'s `CLASS_PAIRS` (the two move
together, which is what the denotation limb enforces), and the step's own fixture copy moved with
them. **No vocabulary change**: still five words, still `class-vocab=5`, still `denotation=3/3`, and no
ledger row moved. A spelling fix, not a W9 append.
