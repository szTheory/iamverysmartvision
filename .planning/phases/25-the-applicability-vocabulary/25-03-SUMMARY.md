---
phase: 25-the-applicability-vocabulary
plan: 03
subsystem: gate/sources-ledger
tags: [tool-12, f-12, w21, w21-1, w15, w17, i1, i7, i13, r14, r16, fifo, stat-before-open, bounded-read, pass-branch-standin, registry-mutant-row, stats-header]

requires:
  - phase: 25-the-applicability-vocabulary
    plan: 02
    provides: the Q1/Q2 mechanisms, the four `ascii-render` mirrors, the spliced profile stats, and `gates=165 lines=443` — this plan's delta is measured from there
provides:
  - "one classification of `data/rights/` in tools/check/sources-ledger.cmake: one `file(GLOB)` + one `file(SIZE)` per entry + ONE `sh -c 'test -f'` over the zero-size candidates only, consumed by BOTH limbs (the forward limb asks `IN_LIST right_readable` instead of `EXISTS`; the reverse limb iterates it instead of re-globbing)"
  - "a non-regular entry refused BY NAME (`-- source-ledger-fifo-refused: data/rights/<name>`) and COUNTED (`fifo-refused=<n>` beside an unmoved `rights-joined=9`), never opened"
  - "`sources-ledger-fifo-unclassified: data/rights (sh rc <n>)` — informational, unregistered by choice (an I7 deviation, recorded): it names the CAUSE, and the refusal stays on the registered `source-ledger-rights-not-clearable`"
  - "two committed PASS-branch selftest cases (`sources-ledger-fifo-refused`, `sources-ledger-fifo-regular-not-refused`) under a committed POSIX bound (`run_bounded`/`rb_wd` in tools/check/steps/sources.sh), plus the committed line `sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2` that carries the planted value into the gate log"
  - "`sources-selftest=57/57`; two `mutant` rows under the EXISTING `source-ledger-rights` gate name: `gates=165` unmoved, `lines=443 -> 445`"
affects: [Phase 26 (the 48 ledger rows, A8; the prediction freeze, A9), Phase 27 (the variant probe), Phase 29 (the lookup, the deferred list and the close), the phase exit (both shells, the container gate, the invariant sweep) which is the orchestrator's run]

# Actuals (#2632) -- same chars/4 scale as the plan's `estimate`, never a harness token count.
actuals:
  tokens: 3938    # git diff 9250cdb7..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 15,754 chars / 4
  tasks: 2
  commits: 2      # MEASURED: git rev-list --count 9250cdb7..HEAD = 2 at SUMMARY write; this SUMMARY's commit is the third
  plan_head_before: 9250cdb79461a900d59a19b39893c0b84e4f0310
  plan_head_after: 46ec5fa30ea63331d2985bb00d42b4b1bd18911f   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 84000

tech-stack:
  added: []
  patterns:
    - "stat before you open: `if(EXISTS <path>)` is TRUE for a FIFO, so it proves nothing about readability. The POSIX-safe pre-open test is `file(SIZE)` (a bare stat, measured 0 on a FIFO without blocking) and then one `sh -c 'test -f'` over the zero-size candidates only — false for a FIFO, true for an empty regular file, identical under sh and dash. `cmake -E sha256sum` blocks on a FIFO and `if(IS_READABLE)` (3.29+) is TRUE for one, so both are refused"
    - "one classification, two limbs: a reader that globs a directory classifies ONCE before either limb runs, so the forward limb (`IN_LIST right_readable`) and the reverse limb (`foreach(rp IN LISTS right_readable)`) cannot disagree about what is readable — the old shape re-globbed and re-read"
    - "a refusal that is both NAMED and COUNTED needs two carriers from one classification: `gate_stat(fifo-refused)` carries the number on the pass line, one `message(STATUS ...)` per entry carries the path. `rights-joined` printed beside it is the liveness limb, so a reader that refuses everything is itself refused"
    - "a PASS-branch selftest case's finding lives only in its temp dir, so a planted value is unreachable from a committed artifact unless the case prints it. The printed line is `sources-selftest-` prefixed rather than a stat, so `gate.sh`'s `^-- <step> pass ` token extraction cannot mistake it for one"
    - "the in-step harness bounds the case, not the gate: `run_bounded` backgrounds the command and arms a `sleep`+`kill -TERM` watchdog behind an `.armed` marker (c-faults.sh:141-167's shape, lesson 10's arming rule), so a regression in the bounded read is a named refusal in 20 s. `timeout(1)` is refused — not macOS base"
    - "the refusal token stays registered even when its CAUSE has an unregistered informational twin: `source-ledger-rights-not-clearable` is the registered carrier, `source-ledger-fifo-unclassified` only names why the classifier failed"

key-files:
  created:
    - .planning/phases/25-the-applicability-vocabulary/25-03-SUMMARY.md
  modified:
    - tools/check/sources-ledger.cmake
    - tools/check/steps/sources.sh
    - data/expected/sources-selftests.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - .planning/STATE.md
    - .planning/ROADMAP.md
    - tools/check/controls/_good/tree/.planning/STATE.md   # re-rendered by the metadata commit, because STATE.md moves when a plan completes

key-decisions:
  - "the classification lives immediately after `ledger_first_fields(rights_ids ...)` and BEFORE either limb, so the forward limb can consult it: a classification taken after the forward limb would be a second mechanism wearing one name"
  - "`ledger_json_field` is left unchanged. The research offered a `file(SIZE)` guard inside it as defence in depth; once one classification feeds both limbs the second stat per row is redundant and would be a second spelling of one mechanism"
  - "the refusal is a `message(STATUS ...)` line, not a `gate_fail`: it is informational, it must be emitted before `gate_finish` so the pass line stays last (pass-line.sh), and the gate must still PASS on a planted tree (rc 0). The registered carrier of the refusal is `source-ledger-rights-not-clearable`, which a shadowing FIFO at a candidate slug draws (A-25-07)"
  - "`source-ledger-fifo-unclassified` is deliberately INFORMATIONAL and unregistered — an I7 deviation, recorded rather than paid for: a third selftest case plus a third registry row would move the phase's declared `sources-selftest=57/57` and `lines=445`. Without it a broken classifier would read as 'nothing refused', which is the blank-as-agreement defect in a new place"
  - "two selftest cases, not one (assumption A6): specificity is half of W21's claim, so the regular file with the planted name gets its own case. The bound is applied to those two cases only; every existing case keeps its unbounded invocation"
  - "no toy registry and no toy count file moves: the toy row already covers `TOOL-12`, and the toy tree carries no `sources-selftests.ids` to resolve a mutant id against — adding one would be a new toy inventory, refused"
  - "the plan's Task-1 verify greps `grep -qx 'source-ledger-fifo-refused: ...'`, but every `message(STATUS ...)` line carries cmake's `-- ` decoration (the plan's own `<context>` step 4 prescribes `message(STATUS ...)`, and the header prose names tokens without their decoration throughout). The verify was therefore run with the `-- ` prefix added to its two exact-match greps; nothing else changed"

metrics:
  duration: "about 45 minutes"
  completed: 2026-11-29
  gate: "not run by this plan: the full gate (sh + dash) and the container gate are the orchestrator's phase-exit run. Step-level evidence this plan measured: sources-selftest=57/57, important-gates pass gates=165 lines=445, profile pass (unchanged), hygiene pass mode=tree hygiene-files=3135 hygiene-selftest=3/3, steps=38 controls=420 unmoved"
status: complete
---

# Phase 25 Plan 03: The Applicability Vocabulary — F-12's bounded directory reader Summary

`sources-ledger.cmake`'s `data/rights/` reader now **stats before it opens**: one `file(SIZE)` pass per
globbed entry, then one `sh -c 'test -f'` over the zero-size candidates only, consumed by both limbs —
so a planted FIFO is a **named refusal** plus a **counted stat** in under a second instead of a hang,
the legitimate rows are still read in the same run, and a clean tree spawns no process at all.

## The window at this plan's start commit

```sh
$ git rev-parse HEAD          # this plan's start commit = 25-02's metadata commit
9250cdb79461a900d59a19b39893c0b84e4f0310
$ for c in 13 8 10 9 11; do printf 'col%s: ' "$c"; tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n \
    | awk '{a[NR]=$1} END {printf "%s,%s,%s,%s,%s -> %s\n", a[1],a[2],a[3],a[4],a[5],a[3]}'; done
col13: 424,428,432,519,529 -> 432
col8: 36,36,36,41,42 -> 36
col10: 134,140,144,159,167 -> 144
col9: 98,104,108,118,125 -> 108
col11: 147,153,156,173,176 -> 156
```

Every figure the plan's checklist walk predicted reproduced from the file, unchanged from `c0eee96f`:
`cpu_s` **432**, `build_s` **36**, `gate_s` **144**, `test_s` **108**, `total_s` **156**. Nothing
needed correcting. At the start commit: `gates=165 lines=443`, `sources-selftests=55`,
`data/rights/*.json`=21 with `rights-joined=9`.

## The pre-fix reproduction, and one measurement that did NOT reproduce

```sh
$ T=$(mktemp -d); mkdir -p "$T/t"; cp -R data docs "$T/t/"
$ git show HEAD:tools/check/sources-ledger.cmake > "$T/pre.cmake"
$ mkfifo "$T/t/data/rights/planted.json"
$ perl -e 'alarm 15; exec @ARGV' cmake -DROOT="$T/t" -DCHECK_DIR=$PWD/tools/check -P "$T/pre.cmake" \
    > "$T/out.txt" 2>&1; echo "pre-fix rc=$?"
pre-fix rc=142
$ wc -c < "$T/out.txt"
       0
```

**rc=142** — the hang reproduces, and the `perl alarm` bound is what interrupts it (so the status is
142, not `timeout(1)`'s 124; `timeout(1)` is not macOS base). But the plan's `<context>` quotes the
pre-fix run as `rc=142` **with six `-- FAIL` lines already on stdout**, and that half did **not**
reproduce: stdout was **empty (0 bytes)** on this host with cmake 4.4.3, because `message(STATUS)` is
fully buffered when stdout is not a tty and the SIGALRM kills the process before any flush. The hang
itself — the thing the plan is about — is unaffected, and the post-fix run below is the same tree with
the same planted FIFO. Recorded as a corrected measurement, not as a deviation from the work.

Post-fix, the same tree:

```sh
$ perl -e 'alarm 15; exec @ARGV' cmake -DROOT="$T/t" -DCHECK_DIR=$PWD/tools/check \
    -P tools/check/sources-ledger.cmake; echo "post-fix rc=$?"
-- source-ledger-fifo-refused: data/rights/planted.json
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources-ledger pass ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=1 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10
post-fix rc=0
```

**rc 142 → rc 0**, with the name, the count and an unmoved `rights-joined=9` on one line.

## Task 1's verify: the accept case and all three near-misses, measured

```
ACCEPT clean tree: fifo-refused=0 beside rights-joined=9
ACCEPT planted FIFO returns rc=0 in under 15 s (pre-fix rc was 142)
NEAR-MISS1 the planted FIFO is named
ACCEPT counted, with rights-joined unmoved in the same run
NEAR-MISS2 a regular file with the planted name does not fire (rm -f first: writing through the FIFO would block)
NEAR-MISS3 a FIFO at a candidate slug lands on the existing not-clearable token
```

The three near-miss outputs, verbatim (first lines of each run):

```
=== (b) planted FIFO, a slug that is neither a rights row nor a candidate slug
-- source-ledger-fifo-refused: data/rights/planted.json
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources-ledger pass ... rights-joined=9 fifo-refused=1 ...            rc=0

=== (c) a FIFO at gi-1980-catalog -- BOTH a data/rights/ row and a candidate slug (A-25-07)
-- source-ledger-fifo-refused: data/rights/gi-1980-catalog.json
-- FAIL source-ledger-rights-not-clearable: gi-1980-catalog
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
CMake Error at tools/check/lib.cmake:40 (message):                          rc=1

=== (d) a REGULAR file named planted.json (rm -f first: a write through the FIFO would block)
-- sources-ledger pass ... rights-joined=9 fifo-refused=0 ...            rc=0
   (grep -c 'source-ledger-fifo-refused:' -> 0)
```

Behaviour 5, the classifier's own failure, measured with a `sh` on `PATH` that exits 3:

```
-- source-ledger-fifo-unclassified: data/rights (sh rc 3)
-- FAIL source-ledger-rights-not-clearable: gi-1980-catalog
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
CMake Error at tools/check/lib.cmake:40 (message):       rc=1
```

The informational line carries **no** `FAIL` prefix and does not by itself move `rc`; the refusal is
still on the **registered** token, exactly as the departure records.

And the "spawns no process" limb, measured rather than asserted — a `sh` on `PATH` that appends to a
marker file and exits 1:

```
$ PATH="$T/bin:$PATH" cmake -DROOT=$PWD ... -P tools/check/sources-ledger.cmake   # clean tree
rc=0
sh spawned on a clean tree: NO
real 0.05                       # the plan measured 0.062 s; within noise
```

One `file(GLOB)`, one `file(SIZE)` per entry, **zero** child processes on a clean tree, **one** on a
planted one.

## Task 2's verify: the two stand-ins, the registry and the count

```
ACCEPT 57/57 cases, on a real filelist (FILELIST=/dev/null is refused by sources-no-files)
ACCEPT the planted value reaches the step's output, so the gate log carries fifo-refused=1
ACCEPT the gate-log carrier carries the clean stat too (A-25-06)
ACCEPT the step's # Stats: header lists the new token
ACCEPT registry and pin agree at 165/445, no new gate name
ACCEPT the step agrees
```

The recomputed registry count, with the command beside it:

```sh
$ awk '!/^#/ && NF { n++; if (NF==4 && $1 ~ /^[a-z0-9][a-z0-9-]*$/ && ($2=="fault"||$2=="control"||$2=="mutant")) g[$1]=1 }
       END { ng=0; for (x in g) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
gates=165 lines=445
$ awk '!/^#/ && NF' data/expected/sources-selftests.ids | wc -l
      57
```

`gates` **165 → 165** (no new gate name: two `mutant` rows under the existing `source-ledger-rights`),
`lines` **443 → 445**, `sources-selftest` **55 → 57**. Both numbers were read off the registry after
the append, never incremented by hand.

The two carriers A-25-06 names, both from the same `gate_stat`:


> **Re-running these lines at this plan's close (corrected 2026-11-29):** from plan 25-02's
> MD-04 fix onward the `profile` step refuses an absent `FILELIST` (it is how the `review`
> resolver proves a pointer names a tracked record), so a quoted `profile`/`sources`/`important-gates`
> line needs `FL=$(mktemp); git -c core.quotePath=false ls-files --cached --others --exclude-standard | sort > "$FL"`
> and `FILELIST="$FL"` beside `ROOT`/`CHECK_DIR`. The output quoted below is what the line printed when
> it was run with that list; the counts did not change.

```sh
$ cmake -DROOT=$PWD -DCHECK_DIR=$PWD/tools/check -P tools/check/sources-ledger.cmake | tail -1
-- sources-ledger pass ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/sources.sh | tail -2
sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57
```

The planted `fifo-refused=1` is on a **committed artifact**: the selftest case prints it on its own
line, which lands before the step's pass line (printed after the case loop), so the gate log carries
it. Without that line the planted value would die with the case's temp dir.

### The two cases can fail — the liveness guards, each proved

A check nobody has watched fail is not a check. Both mutations ran on a copy of `tools/check` (the
tree itself was untouched), through the real step:

```
=== (a) the classification removed -- every entry is 'readable', so the FIFO is opened
-- FAIL sources-selftest-sources-ledger-fifo-refused: the bounded read did not return in 20 s
rc=1

=== (b) a NAME test -- `planted` is refused whatever its type
sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2
-- FAIL sources-selftest-sources-ledger-fifo-regular-not-refused: a regular file with the planted name was refused (a name test, not a stat)
rc=1
```

(a) proves the bound fires and the gate does **not** hang; (b) proves the specificity case is not
vacuous. Both refuse by name.

## The phase exit: what this plan ran, and what the orchestrator runs

**Not run by this plan, by dispatch budget: `sh tools/gate.sh`, `dash tools/gate.sh`, the `cmp`, and
`tools/gate-linux.sh`.** The full gate (both shells) and the container gate are the **orchestrator's
phase-exit run**, made after this plan returns and before verification — the container obligation this
plan carries in the plan text (W16: `file(SIZE)` returning 0 on a FIFO and `test -f` being false for
one are POSIX-mandated but were measured on macOS only) is therefore recorded here as
**`not run: the orchestrator's phase-exit block runs it`**, never as a pass.

What this plan *did* measure, from the §4.2 block's cheap limbs:

```sh
$ git rev-parse HEAD            # the tree this evidence was taken on
46ec5fa30ea63331d2985bb00d42b4b1bd18911f
$ sh tools/hygiene.sh --tree
-- hygiene pass mode=tree hygiene-files=3135 hygiene-selftest=3/3
$ git diff --name-only 9250cdb7..HEAD -- data/profiles/      # I12, R14
                                                              (empty: untouched)
$ git status --porcelain                                      (empty at each commit)
$ ls tools/check/steps/*.sh | wc -l                          38
$ cat data/expected/faults/*.ids | grep -v '^#' | awk 'NF' | wc -l   238
$ ls data/golden/ | wc -l                                    29
$ awk '!/^#/ && NF' data/expected/handoffs.ids | wc -l       9
$ awk '!/^#/ && NF' data/expected/profile-fields.ids | wc -l 155
$ ls -d tools/check/controls/*/ | grep -v '_good' | wc -l    420
$ ls data/rights/*.json | wc -l                              21
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh tools/check/steps/profile.sh | tail -1
-- profile pass records=155 fields=155 unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3
$ ROOT=$PWD/tools/check/controls/_good/tree CHECK_DIR=$PWD/tools/check sh tools/check/steps/profile.sh | tail -1
-- profile pass records=6 fields=6 unknown-fields=2 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 applicable-vocab=3 discharge-vocab=3 denotation=3/3
```

Every invariant from its own named file: `steps=38` and `controls=420` **unmoved** (F-12 takes zero
controls and adds no step script), `faults=238`, `goldens=29`, `handoffs=9`, `fields=155`,
`rights=21` with `rights-joined=9`. The four `ascii-render` mirror limbs are `cmp`-silent at HEAD,
including the `_good` `STATE.md` re-rendered in this plan's metadata commit (STATE.md is a mirror
**source** and moves when a plan completes), and `_good/profile` stays green. `data/profiles/` is
untouched, no `data/rights/` row was opened, and every `/tmp` tree and FIFO this plan made was removed
(`ls` on the parent after each: nothing left).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] cmake's legacy single-quoted argument split the classifier script on `;`**
- **Found during:** Task 1, first verify run
- **Issue:** `execute_process(COMMAND sh -c 'for f; do …; done' sh ${right_zero})` emitted three
  `CMake Warning (author) … Argument not separated from preceding token by whitespace` warnings at
  the `;` positions, and the legacy single-quoted argument was list-split, so `sh -c` received only
  `for f` as its script: nothing was classified, `fifo-refused` stayed 0, and the named line never
  appeared. The clean-tree limb passed, so only the near-miss caught it.
- **Fix:** the script became a double-quoted cmake argument with the inner `"` and `$` escaped
  (`"for f; do if test -f \"\$f\"; then printf 'r %s\\n' …"`), so `;` is literal.
- **Files modified:** tools/check/sources-ledger.cmake
- **Commit:** `0ae5e6c7`

**2. [Rule 1 - Bug] the plan's Task-1 verify greps an unprefixed line for a `STATUS` message**
- **Found during:** Task 1 verify
- **Issue:** `grep -qx 'source-ledger-fifo-refused: data/rights/planted.json'` cannot match a
  `message(STATUS ...)` line, which cmake prefixes with `-- `. The plan's own `<context>` step 4
  prescribes `message(STATUS ...)` and the header prose names every token without its decoration, so
  the verify's spelling is the defect. `NOTICE` was refused as the alternative: it would be the only
  unprefixed checker line in the tree.
- **Fix:** the verify ran with `-- ` added to its two exact-match greps
  (`grep -qx -- '-- source-ledger-fifo-refused: …'`). No implementation change.
- **Files modified:** none
- **Commit:** n/a (verify spelling only)

### Recorded departures (from the plan's own `<context>`, confirmed by measurement)

- **The phase's container gate is the orchestrator's phase-exit run**, not a step this plan took —
  recorded above as `not run`, with its reason.
- **`ledger_json_field` is left alone**, as the plan's departure says: one mechanism, one name.
- **Two selftest cases, not one** (A6), which doubles the priced in-step unit from 0.05 to 0.10.
- **`source-ledger-fifo-unclassified` is informational and unregistered — an I7 deviation, recorded
  rather than paid for.** It gets no registered must-fail id, no committed stand-in and no verify
  coverage of its own, because the phase's declared delta is fixed at `+2 selftests` and `+2 registry
  rows` and a third of each would move both exit strings. It is a `STATUS` line with no `FAIL` prefix,
  emitted before `gate_finish` so the pass line stays last; the refusal itself stays on
  `source-ledger-rights-not-clearable`, which **is** registered, stood in by Task 1's shadowing-FIFO
  near-miss and covered by Task 2's cases. Recorded so the phase that next touches this limb registers
  it deliberately instead of discovering it.
- **The pre-fix run's six `-- FAIL` lines did not reproduce** (stdout measured empty; see above).
  The rc (142) and the hang did.

### Not taken

- **No new gate step, fault or golden** (I1): the stand-in rides the existing `sources-ledger` step and
  the two registry rows reuse the existing `source-ledger-rights` name. `steps=38` and `controls=420`
  unmoved.
- **No new control directory, no toy registry row, no toy count file**: the toy row already covers
  `TOOL-12` and the toy tree has no `sources-selftests.ids` to resolve a mutant id against.
- **No claim, no `data/rights/` row, nothing under `data/profiles/`**: the stand-in builds its FIFO in
  a scratch tree, never in `data/rights/` (R14).

## Cost

Measured `sources-ledger.cmake` runtime: **0.05 s** local on the clean tree (the plan's 0.062 s, within
noise), with **zero** child processes. The classification adds one `sh -c` only when a zero-size entry
exists, so a clean tree pays nothing and a planted tree pays one process. The two in-step cases cost
**0.05 hosted each** (CONTEXT's measured in-step unit), so this plan prices **0.10**; the frozen line
carried one in-step unit (0.05), so the addition is **+0.05**. Plan charge **0.10**. Phase charge with
25-01 (1.05) and 25-02 (0.01) = **1.16** against the 1.01 line: **+15 percent, inside the 25 percent
band** — no reprice owed, no lever taken.

## Tier ceiling and claims

The stat and the classification are evidence tier **none**: an observation of this tree against
itself, and an engine agreeing with itself is not an oracle. No claim was minted, no tag moved, no
source was read and no handoff resolved.

```
claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

## Open items

- **The full gate (both shells) and the container gate are the orchestrator's phase-exit run.** This
  plan's step-level evidence is green (`sources-selftest=57/57`, `important-gates pass gates=165
  lines=445`, `profile pass` unchanged, `hygiene pass`), but the `gate: PASS steps=38/38
  controls=420/420 gates=165 lines=445` line and the container line must come from that run. The
  container settles the one item this plan could not: that `file(SIZE)` returns 0 on a FIFO and
  `test -f` is false for one under Linux as it is under macOS.
- **`source-ledger-fifo-unclassified` remains unregistered** (the recorded I7 deviation above).
- **F-12 is closed by this plan**; its `STATE.md` row's disposition is the phase record's, not this
  plan's. Phase 26 owns the 48 ledger rows (A8) and the prediction freeze (A9); Phase 27 the variant
  probe; Phase 29 the lookup, the deferred list and the close. The 31 parked records-debt rows keep
  their owners (R16, D-74).

## Self-Check

Every artifact the plan declares, checked on disk at this commit:

```
FOUND: tools/check/sources-ledger.cmake                  (one classification, both limbs, fifo-refused, the unclassified line)
FOUND: tools/check/steps/sources.sh                      (run_bounded/rb_wd, the two pass-branch cases, the # Stats: header)
FOUND: data/expected/sources-selftests.ids               (57 cases, the two new names last)
FOUND: data/expected/important-gates.ids                 (165 gates, 445 lines, two source-ledger-rights mutant rows last)
FOUND: data/expected/important-gates-count.ids           (gates 165, lines 445)
FOUND: tools/check/controls/_good/tree/.planning/STATE.md (ascii-render of the moved source, cmp silent)
FOUND: 0ae5e6c7                                         (Task 1)
FOUND: 46ec5fa3                                         (Task 2)
```

Measured after the last task commit: `grep -c 'fifo-refused' tools/check/sources-ledger.cmake` = 5;
`tail -1 data/expected/important-gates-count.ids` = `lines 445`;
`awk '!/^#/ && NF' data/expected/sources-selftests.ids | tail -2` = the two new case names. The tree
was clean (`git status --porcelain` empty) at each of the three commits.

## Self-Check: PASSED
