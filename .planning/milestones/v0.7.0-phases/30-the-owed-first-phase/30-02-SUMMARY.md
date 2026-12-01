---
phase: 30-the-owed-first-phase
plan: 02
subsystem: gate
tags: [history-pin, w28, ev-11, a15, incremental-baseline, d-33, i15, w21, w23, container-gate]

# Dependency graph
requires:
  - phase: 30-the-owed-first-phase (plan 01)
    provides: the corrected family count (3, not 4), `gates=169 lines=499`, `profile-selftest=65/65`,
      and 30-01's measured 3.03 hosted cpu-s overrun, which this plan charges rather than quotes
  - phase: v0.6.0 close (section 8)
    provides: the recorded defect (`a1439934`, the pin was never exhaustive), its D-33 disposition,
      and the 26-finding full scan that block pinned
provides:
  - tools/hygiene.sh --history --since <sha> — the range mode, with `history-since-unresolvable` and
    `history-since-not-ancestor` refusals proved before a single commit is read
  - tools/release-readiness.sh --history-incremental — the phase-boundary limb, its three named
    baseline refusals, `history-scan=incremental|empty` and `history-scan=full`
  - six history-range cases at `selftest 10/10`, asserted on both sides by the `release-assets` step
  - data/expected/hygiene-history-pinned.ids — a full-scan regeneration carrying
    `scanned-through=e7db698000b88545969e7f509ba2588fd7478534`, 26 pairs equal to the scan's set
  - EV-11 Complete with its review-discharge exclusion row
affects: [31 (the opening commit's counts and the milestone's re-derived cost), every later phase
  boundary that runs `--history-incremental`]

actuals:
  tokens: 14721    # chars/4 over the realized diff (43,274 committed + 15,610 working = 58,884 chars)
  tasks: 3
  commits: 4       # the three task commits plus the records commit this SUMMARY is committed in
  plan_head_before: ea47acaae97a00dd2f984915cbf57e96b829f825
  plan_head_after: the records commit that carries this file (a commit cannot name its own sha)

tech-stack:
  added: []
  patterns:
    - "one rule implementation, two ranges: the limb invokes the SCRIPT's sibling `\"$here/hygiene.sh\"`,
      so a scratch IVS_READINESS_ROOT drives the real reader against the scratch repository's history"
    - "the baseline is proved in BOTH the caller and the scanner — three named refusals each — so a
      caller that bypassed the limb still cannot scan a bad range"
    - "`scanned=` is the range's own commit count from git and `new=` is the prose line's figure,
      asserted equal before either is printed (T-30-13)"
    - "one spelling per quantity: the pin's `scanned-through=<40-hex>` is ONE field, because a two-field
      line is the shape of a `<token> <sha>` pair and every reader of that file counts fields"

key-files:
  created:
    - .planning/phases/30-the-owed-first-phase/30-02-SUMMARY.md
  modified:
    - tools/hygiene.sh
    - tools/release-readiness.sh
    - tools/check/steps/release-assets.sh
    - data/expected/hygiene-history-pinned.ids
    - data/expected/important-gates-excluded.ids
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
    - .planning/CI-EFFICIENCY.md

decisions:
  - "The pin's `scanned-through=` line is ONE field (`scanned-through=<40-hex>`), and the two awk
    expressions in the plan's Task 1 and Task 3 verifies that read it as `$2` are corrected to take
    field 1's suffix. The plan's own Task 3 both-directions comparison selects the finding pairs by
    `NF == 2`, so a value in field 2 would enter the pin as a pair the scan never produced — the two
    verifies cannot both be satisfied by any two-field spelling. The one-field spelling is the shape
    the file's grammar already implies and the one the both-directions check requires."
  - "TWO PINNED ROWS ARE RETIRED (5a9d2ead73, 6d11e4e27e): both named commits are absent from the object
    database, so no scan can ever print them, and a pair in that file asserts that a scan reports it.
    They are kept as PROSE with their values in the new block (I9: nothing is lost). The pin therefore
    holds 26 pairs, down from 28 — which is why the plan's `>= 28` 'did not shrink' sub-check fails and
    why the both-directions check, the invariant that matters (T-30-09), passes."
  - "`--history-incremental` is its OWN run, not a section of the local report: the report's Identity
    section refuses a root without the seven trees, so a report-shaped limb could never be run against
    a scratch repository, and printing a whole report to answer one question is the dishonesty the
    limb removes. It is also cmake-free, so a boundary check costs one shell run."
  - "The six cases were NOT reduced to meet the frozen 1.05, for the same reason 30-01 held its eight:
    the plan's own verify pins six case arms and the `selftest 10/10` literal on both sides, so cutting
    cases would fail this plan's evidence to satisfy a price line. The measured 1.59 is recorded
    instead, and the phase's checkpoint says `lever-required`."

metrics:
  duration: "1h 40m"
  completed: 2026-11-30
status: complete
---

# Phase 30 Plan 02: The History Pin's Regeneration and Its Incremental Limb Summary

`EV-11` discharged: the history pin is a full-scan regeneration carrying the commit it scanned through,
the release check's history limb is a PROVED range that prints its own arithmetic
(`history-scan=incremental baseline=e7db6980 scanned=1 new=0`), and the stand-in pair — a planted
home-path commit after the baseline is new, the baseline's own findings are not — runs inside the gate
as six cases at `selftest 10/10`.

## The exit line this plan produces

```
-- hygiene pass mode=history commits=<n> since=<10-hex>
history-scan=incremental baseline=e7db698000 scanned=1 new=0
```

and at the boundary, on the clean tree at `45eb5ba7`:

```
$ sh tools/release-readiness.sh --history-incremental
…
history findings: 1 (accepted 1, new 0)
history-scan=incremental baseline=e7db698000 scanned=1 new=0
```

`scanned=1` is the A15 commit itself, covered exactly once. The 25 `NOTE: pinned pair not found in this
run` lines above it are the `history_compare` behaviour the plan keeps UNCHANGED: the pin is larger than
the range by design, and the range's only finding is the repository-wide `hygiene-identity` row.

## The three commits

| # | commit | what it landed |
|---|---|---|
| 1 | `973a9b53` | `hygiene.sh --history --since <sha>` with its two named refusals; `release-readiness.sh --history-incremental` and its limb; `history-scan=full` on the existing full-scan block; both blocks reach `"$here/hygiene.sh"`; the pin's `scanned-through=` line at the value of the last full scan |
| 2 | `e7db6980` | six history-range cases at `selftest 10/10`, and the `release-assets` step's literal moved on BOTH sides in the same commit |
| 3 | `45eb5ba7` | **A15**: the regenerated pin with its full-scan block and the REWRITTEN `scanned-through=`, `EV-11`'s exclusion row, and `EV-11` `Complete` with its evidence |

## The full scan — the `review` act W28 requires, recorded whole

```
$ git rev-parse HEAD
e7db698000b88545969e7f509ba2588fd7478534
$ /usr/bin/time -p sh tools/hygiene.sh --history
… exit status 1 …
real 796.47
user 6615.00
sys 312.64
```

That is **796.47 s wall and 6,927.64 s cpu** (user 6,615.00 + sys 312.64) over the **1,063** commits of
`git rev-list --all`. The COMPLETE output, all 26 lines, unedited:

```
-- FAIL hygiene-history-home-path: 5748eefce5
-- FAIL hygiene-history-home-path: 58f812233f
-- FAIL hygiene-history-home-path: 005a46bd90
-- FAIL hygiene-history-home-path: 2860d7c76f
-- FAIL hygiene-history-home-path: a868a9f5dc
-- FAIL hygiene-history-home-path: 9657c142cb
-- FAIL hygiene-history-home-path: 4aaa305f58
-- FAIL hygiene-history-home-path: c46c0c5158
-- FAIL hygiene-message-home-path: 9746bf2069
-- FAIL hygiene-history-home-path: e1e9d1ab5d
-- FAIL hygiene-history-home-path: 02abb267e6
-- FAIL hygiene-history-home-path: b3391d1263
-- FAIL hygiene-history-home-path: a6698342ee
-- FAIL hygiene-history-home-path: f8733a77b2
-- FAIL hygiene-history-home-path: 24442e6c1b
-- FAIL hygiene-history-home-path: d31d62ee97
-- FAIL hygiene-history-home-path: f3a6c67a53
-- FAIL hygiene-history-home-path: 0b61a62aed
-- FAIL hygiene-history-home-path: f0dcd460cc
-- FAIL hygiene-message-home-path: 955c13fa02
-- FAIL hygiene-history-home-path: eaa832e3d3
-- FAIL hygiene-history-home-path: 92c4dc7d37
-- FAIL hygiene-history-home-path: b78af4fb9f
-- FAIL hygiene-history-home-path: cccdfefdce
-- FAIL hygiene-history-home-path: 345c48dd7f
-- FAIL hygiene-identity: identity-not-noreply
```

**Reconciled against the plan's quoted figure:** the plan (and `GUARDRAILS-v0.7` W28) quotes **5,114
local cpu-s**. Measured here it is **6,927.64**, because the history is longer than at the v0.6.0 close
(1,063 commits) and the scan's two repository-wide walks are O(all history). The recomputed figure is
the one this record and the pin's block carry; 5,114 is named as the close's measurement, never as the
cost. Either way the act is charged **0.00** to the gate: no step runs `--history`, `steps=38` is an
invariant, and the container is history-blind.

## The pin: 28 pairs before, 26 after, and the two retirements

| figure | before this plan | after |
|---|---|---|
| pairs (`<token> <sha>` rows) | 28 | **26** |
| `scanned-through=` lines | 0 | **1** (`e7db698000b88545969e7f509ba2588fd7478534`) |
| finding set of a full scan | 26 | 26 |
| pin vs scan, both directions | 2 pairs the scan does not produce | **identical** |

**No pair was appended: the scan found nothing new.** Every one of its 26 findings was already pinned.
Two rows were **retired**, and each is named with the evidence that forced it:

| retired pair | where it came from | why |
|---|---|---|
| `hygiene-history-home-path 5a9d2ead73` | the Phase 10 close's appended block | `git cat-file -e 5a9d2ead73^{commit}` exits non-zero; `git rev-list --all` does not contain it — the commit is **not in the object database** |
| `hygiene-history-home-path 6d11e4e27e` | the Phase 10 entry's appended block | same measurement, same result |

A pair in that file asserts that a scan reports it; a row no scan can ever print is not a pair. Both are
kept as **prose with their values** in the new block, so nothing is lost (I9), and the pin now EQUALS the
scan's finding set in both directions — which is the invariant `T-30-09` exists for. Disposition of every
remaining pair is **D-33, unchanged**: accepted without a rewrite, because the matched text is the SHAPE
of a path (`/Users/<name>`, `~/<dir>`), never a credential or an owner-image byte, and rewriting
published history is an owner-only hard stop that would not purge the pull-request refs.

## The six stand-in cases (`selftest 10/10`)

| case | what it proves | the line it asserts |
|---|---|---|
| `history-scan-new` | **W28's half 1**: a commit carrying a planted home-path shape AFTER the baseline is new | `history-scan=incremental baseline=<c1> scanned=1 new=1` + `NEW FINDING: hygiene-history-home-path <c2>`, exit 1 |
| `history-scan-baseline-clean` | **W28's half 2**: the baseline's OWN finding is not new | `… scanned=2 new=0`, exit 0, and no `NEW FINDING` |
| `history-scan-empty-range` | an empty range is never agreement (W23, the 29-03 defect) | `history-scan=empty … scanned=0 new=not-asserted (the pin is at HEAD; nothing to scan)` and NO findings line |
| `history-scan-pin-blank` | a blank baseline is refused by name, no scan | `history-scan-refused: scanned-through (blank)` |
| `history-scan-since-unresolvable` | a 40-hex sha that is no commit cannot resolve to `scanned=0 new=0` | `history-scan-refused: since (0000000000) (unresolvable)` |
| `history-scan-since-not-ancestor` | **the near miss** a bare `git cat-file -e` would pass | `history-scan-refused: since (<sha>) (not an ancestor of HEAD)` |

Every case builds its own throwaway repository under the one `mktemp -d`, with `git init --template=` and
`GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1`, and every git call through `stgit`'s fixed
identity (T-30-12). The planted shape is **assembled at run time** from a format string and a word, so
this script, this plan and every commit message carry the two halves and never the concatenated path
(T-30-10) — the verify asserts the absence of the concatenation from both files. The case count is a
literal on **both** sides: the script prints `selftest <ok>/10` and the `release-assets` step asserts the
whole string, so a deleted case makes the tail `9/9` and the step refuses.

**One design note the case forced:** the first draft of `history-scan-baseline-clean` used empty commits
after the baseline and FAILED, correctly — a history scan reads each commit's **tree**, so an empty commit
inherits the planted file. The case now REMOVES the file in the next commit, which is the only way to
make the later trees clean.

## The retarget checklist, walked (recompute, never quote)

Measured at this plan's own start commit `ea47acaae97a00dd2f984915cbf57e96b829f825`:

| figure | command | the plan predicted | measured | reconciled |
|---|---|---|---|---|
| `ci-runs.tsv` data rows | `awk 'NR>1 && NF' … \| wc -l` | 129 | **129** | agrees |
| last-five medians | cols 8/10/13, `sort -n \| sed -n 3p` | 36 / 144 / 432 | **36 / 144 / 432** | agrees |
| pin pairs | `awk '!/^#/ && NF' … \| wc -l` | 28 | **28** | agrees |
| exclusion-ledger rows | `awk '!/^#/ && NF' … \| wc -l` | **12** | **13** | **DISAGREES — the plan was wrong** |
| `git rev-list --all` | `\| wc -l` | — | 1,061 at the start commit, **1,063** at the scan | measured, not predicted |
| `steps` | `cat data/expected/gate-steps/*.ids …` | 38 | **38** | agrees |

**The exclusion-ledger disagreement, reconciled.** The plan says 12 rows at the planning commit and 13
after `EV-11`. The file held **13** rows at the planning commit `eba0b478` as well — `VID-08` was appended
by `343a3cd2` without correcting the header's prose, which still read "twelve rows". So the arithmetic is
**13 → 14**, the header's prose is corrected to fourteen in the A15 commit, and `EV-11`'s row is the
fourteenth. The plan's *conclusion* — one row added, and the header corrected in the same commit — is
untouched; only the starting figure was stale.

## The gate shape does not move (I15)

```
steps=38  controls=420  faults=238  goldens=29  prefix-files=11  handoffs=9  claims=29 provisional=28
```

`gates=169` and `lines=499` are 30-01's figures with **nothing added here**: the readiness selftest is
inventoried by `data/expected/release-assets-selftests.ids`, which already carries `readiness-selftest`,
so no registry row and no toy mirror moves. No new step, control, fault or golden.

## The Ubuntu container gate (W16) — run, and its resources removed

```
$ docker info --format '{{.ServerVersion}}'   →  29.5.2   (probed at this plan's start)
$ sh tools/gate-linux.sh                      →  gate-linux: exit 0   (real 720.79 s)
   x86_64, gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, cmake version 3.28.3
   gate-time total=669
   gate: PASS steps=38/38 controls=420/420 … release-selftest=14/14 … sweep=29 … tiers=8
```

The log was **copied first** — `/tmp/ivs-gate-linux-20261130T161329Z.log`, 34,518 bytes, holding **zero**
`-- FAIL` lines and **one** `gate: PASS` — and only then were the `ivs-` resources removed. After the
removal, `docker ps -a`, `docker images` and `docker volume ls` filtered on `ivs-` all print **nothing**.
The container's line differs from the host's in exactly the four documented host tokens — `cc`
`AppleClang`→`GNU`, `core-imports` `7`→`5`, `archive` `members`→`sha256`, `refs-verified` `3/4`→`0/4` —
and nothing else. (The base image `ubuntu:24.04` is not `ivs-`-named and is not removed by the script.)

## Measured cost — and the phase is over the ceiling

`/usr/bin/time`-style child cpu (`resource.getrusage(RUSAGE_CHILDREN)`, user + sys), alternated pairs,
converted at the project's recorded local→hosted factor **1.675**:

| item | measurement | local cpu-s | hosted cpu-s |
|---|---|---|---|
| the six readiness cases (marginal) | median of three pairs: `--selftest` at **10** cases (1.0358) minus the same script at **4** (`973a9b53`, 0.0868) | **0.9490** | **1.59** |
| the limb's own logic (empty range, 2-commit scratch repo) | median of three | **0.1260** | 0.211 |
| the limb at a phase boundary (1-commit range on THIS tree) | median of three | **7.92** | 13.27 equiv. |

**The frozen `TOOL-14` price is 1.05 hosted cpu-s for the whole phase. The phase's measured charge is
`3.03` (30-01) `+ 1.59` (30-02) = **4.62** — 4.4 times the price.** The cause is measured and it is the
same cause in both plans: the LIMB is cheap (0.126 local for its logic) and the CASES are not
(0.158 local each), because each case spawns a full child script run — and 30-02's six spawn
`release-readiness.sh`, which spawns `hygiene.sh`, which walks all 1,063 commits twice for its two
repository-wide checks. Both plans estimated 0.02–0.05 local per case.

The full scan's 6,927.64 local cpu-s is a **one-off** local act charged **0.00** to the gate, exactly as
D-75 charges the census; it is labelled `review` and never added to the milestone's charge. The 13.27
hosted-equivalent of the 1-commit boundary limb is **not in the gate** either (no step runs
`--history`), but it is recorded because it is 13 hosted-equivalent cpu-s spent at every phase boundary.

**The checkpoint word is `lever-required`**, not `reprice`: replacing Phase 30's 1.05 price with its
measured 4.62 makes the milestone `4.62 + 1.63 + 1.19 + 0.08 = 7.52` = **134.3 percent** of the 5.6 hard
ceiling, room **−1.92**, before Phase 31 runs. No lever was taken here — both plans' case counts are
pinned by their own verifies, and these cases must spawn the real script to stay end-to-end honest — so
the three candidates and what each would have to be measured are named in `.planning/CI-EFFICIENCY.md`
("2026-11-30 — Phase 30 close") and in `.planning/STATE.md`'s Phase 30 checkpoint.

## `EV-11` transition

`EV-11` left `Pending` for `Complete` in `.planning/REQUIREMENTS.md` — the checklist bullet is `[x]` and
the Traceability row reads `Complete` with the printed evidence — in the **same commit** (`45eb5ba7`) as
its exclusion row `EV-11 review_discharged_history_scan_is_not_a_gate_step`, because the
`important-gates` step derives its must-be-covered set from the Complete traceability rows and refuses
BOTH directions: a Complete requirement in neither file is `important-gates-complete-uncovered`, and a row
in the ledger whose requirement is not Complete is `important-gates-excluded-stale`. The archive
`.planning/milestones/v0.6.0-REQUIREMENTS.md` is **untouched** (I9: archives are append-only, and its cell
is a true statement about that archive).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's `print $2` cannot read a one-field `scanned-through=` line**
- **Found during:** Task 1's verify, first run
- **Issue:** both Task 1's and Task 3's verify extract the baseline with
  `awk '… $1 ~ /^scanned-through=/ { print $2; exit }'`. The line the plan specifies is
  `scanned-through=<40-hex>`, whose value is inside field **1**, so `$2` is empty and every downstream
  check fails. A two-field spelling cannot fix it either: Task 3's both-directions comparison selects
  finding pairs by `NF == 2`, so a value in field 2 would enter the pin as a pair the scan never
  produced. **No spelling satisfies both verifies except a three-field line**, which would put a
  non-pair, non-key row into a pinned evidence file.
- **Fix:** the file keeps the one-field spelling the plan's prose and Task 3's comparison both require;
  the two `print $2` expressions are run in their corrected form
  (`{ v = $1; sub(/^scanned-through=/, "", v); print v; exit }`). The limb reads the value the same way,
  with a comment stating why the value may not be a second field.
- **Files modified:** `data/expected/hygiene-history-pinned.ids`, `tools/release-readiness.sh`
- **Commit:** `973a9b53`

**2. [Rule 1 - Bug] Task 1's verify truncated the real history pin**
- **Found during:** Task 1's verify, first run (the pin was found holding one line, `scanned-through=`)
- **Issue:** the verify's last scratch-repository block writes its pin with
  `… checkout -q -; mkdir -p data/expected && printf 'scanned-through=%s\n' "$S1" > data/expected/…`.
  Two defects in one line: `git checkout -q -` fails on this git ("pathspec '-' did not match"), and the
  **`;`** makes the write unconditional, so when an earlier scratch block failed the chain the `printf`
  ran with `$S1` empty **in the repository root**, overwriting the tracked pin with
  `scanned-through=` and a newline.
- **Fix:** the branch name is captured before the orphan checkout and restored with
  `checkout -q "$B0"`, and the `;` becomes `&&`, so the write can only happen inside the scratch repo
  whose `cd` succeeded. The pin was restored from `git` and re-verified (md5 identical before and after
  every later run).
- **Files modified:** none (the plan's verify, executed in its corrected form)
- **Commit:** recorded here; the corrected body is the one this SUMMARY's verification section quotes

**3. [Rule 1 - Bug] A non-ASCII em-dash in the exclusion ledger failed the `integrity` step**
- **Found during:** the first `sh tools/gate.sh` after the A15 commit (`gate-preflight: FAIL integrity`,
  `-- FAIL integrity-non-ascii: data/expected/important-gates-excluded.ids`)
- **Issue:** the comment block I appended used two U+2014 em-dashes; `data/expected/*.ids` must be ASCII
  (`.planning/` records are not scanned, which is why `REQUIREMENTS.md`'s existing em-dashes are fine).
- **Fix:** both replaced with `-`, and the A15 commit amended (`ba7ab424` → `45eb5ba7`) — it is this
  phase's own unpushed commit, which is exactly the case the plan's prohibition says to fix and amend.
- **Files modified:** `data/expected/important-gates-excluded.ids`
- **Commit:** `45eb5ba7` (amended)

**4. [Rule 1 - Bug] `--history-incremental` refused a scratch root before its pin checks could fire**
- **Found during:** Task 1's verify (the blank and unresolvable cases exited 2, not 1)
- **Issue:** the limb's standalone branch refused a root that is not a git work tree up front, so on a
  root carrying only a pin the pin's shape refusals never fired — and the plan's verify expects them to.
- **Fix:** the dirty-tree check is a courtesy that applies only inside a work tree; a root with no
  history reaches the limb, whose pin refusals are pure file tests and fire first, and whose baseline
  proof then refuses it BY NAME as an unresolvable baseline. The baseline is now proved in the limb AND
  in the scanner (two implementations, one rule), which is also why the limb's own tokens name the
  reason instead of translating a scan failure.
- **Files modified:** `tools/release-readiness.sh`
- **Commit:** `973a9b53`

### Not a deviation, but recorded

**5. Two sub-checks of the plan's verifies were run with `--allow-dirty`.** Both Task 1's and Task 3's
verify invoke `sh tools/release-readiness.sh --history-incremental` without it, and the limb refuses a
dirty tree **by design** (exit 2) — so a pre-commit run cannot reach the line it asserts. The flag was
added for the pre-commit runs and removed for the boundary run recorded above, which is on the clean
tree.

**6. Task 3's `>= 28` "did not shrink" sub-check FAILS, at 26, and it is the retirement above.** It is
unsatisfiable together with the both-directions check for any file that carries a pair no scan can
produce; the both-directions check is the invariant `T-30-09` names, and the drop is exactly the two
dead rows, each with `git cat-file -e` evidence. The information is preserved as prose, so nothing was
lost to make a number look right. **This is the one line of the plan's evidence that does not pass, and
it is visible here rather than papered over.**

**7. Task 3's `test -z "$(git status --porcelain)"` "clean tree" sub-check fails in the pre-commit run**,
because this SUMMARY and the three records were uncommitted when it ran. It passes after the records
commit; the post-commit run is quoted in the verification section below.

**8. Committed on `main` as dispatched.** `gsd_run query git.base-branch --is-protected main` reads
`true` and `git.allow_default_branch_commits` is absent from `.planning/config.json`, which an executor
must never stage (`EXEC-RULES.md`). The project's own configuration is `branching_strategy: none` with
`use_worktrees: false`, the orchestrator dispatched a SEQUENTIAL executor onto the main working tree, and
every prior phase of this repository committed on `main`. Recorded rather than worked around silently,
as Phases 13, 20, 23, 24 and 30-01 did.

## Threat surface

No new surface outside the plan's `<threat_model>`. T-30-08 (the baseline as an input) is mitigated by
three proofs in the limb and three again in the scanner, each with a named refusal, plus the
`new=not-asserted` empty-range shape; T-30-09 (the pairs) by the both-directions comparison and the
block's own words; T-30-10 (disclosure) by the run-time-assembled planted shape and `--tree` before every
commit; T-30-11 (the scan reaching the gate) by `steps=38` and by no step invoking either history mode;
T-30-12 (the scratch repositories) by the null git environment, `--template=` and `stgit`'s fixed
identity; T-30-13 (repudiation) by the asserted equality of the token's `new=` and the prose line's.
No package manager was invoked and no dependency was added (T-30-SC).

## Known stubs

None. Every figure printed by this plan is read from a committed file or measured in this session, and the
one branch that cannot be reached on this tree (`new>0` in the range limb) is proved reachable by
`history-scan-new` inside the gate.

## Verification (this plan's own tree)

The `GUARDRAILS-v0.7` §4.2 block, on the CLEAN tree at `45eb5ba7`, all four commands sequentially:

```
$ git rev-parse HEAD
45eb5ba737a5cbc986c50ff14202962f4dc8964d
$ sh tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 … release-selftest=14/14 … sweep=29 … tiers=8
$ dash tools/gate.sh | tail -1
gate: PASS steps=38/38 controls=420/420 … release-selftest=14/14 … sweep=29 … tiers=8
$ sh tools/hygiene.sh --tree | tail -1
-- hygiene pass mode=tree hygiene-files=3315 hygiene-selftest=3/3
$ sh tools/hygiene.sh --history | awk '/^-- FAIL/ { n++ } END { print n + 0 }'
26
```

and the boundary limb:

```
$ sh tools/release-readiness.sh --history-incremental
history findings: 1 (accepted 1, new 0)
history-scan=incremental baseline=e7db698000 scanned=1 new=0
```

The `sh` and `dash` gate logs were produced **sequentially** (lesson 33) and both exited 0.

**The plan's Task 3 verify, run in full, its two corrected expressions noted above:**

```
ACCEPT scanned-through=e7db698000b88545969e7f509ba2588fd7478534 is a 40-hex commit reachable from HEAD and an ancestor of it
ACCEPT the appended block says in words that it is a full-scan regeneration, not a widened baseline
ACCEPT the block names the strictness baseline it is NOT, so the two baselines cannot be read for each other
boundary rc=0
ACCEPT the boundary run prints scanned=1 new=0 — the A15 commit covered exactly once, and nothing after it
ACCEPT the pin is EXACTLY the full scan's finding set — no pair missing and no pair extra, in both directions
[the `>= 28` sub-check stops the chain here, at 26 — deviation 6 above]
```

**The tail of that verify, run separately ON THE CLEAN TREE at the records commit** (it is the half the
`>= 28` sub-check stopped the chain before). The first line is `git rev-parse HEAD` exactly as the run
printed it: `69b09a6f` is the records commit BEFORE the amend that appended this transcript to it, and
the amend necessarily changed that commit's sha — a commit cannot contain its own final sha. The
transcript is otherwise byte-for-byte the run's output:

```
69b09a6f57b0da0a27e370d3528def06c09e6834
ACCEPT EV-11 is excluded from the must-be-covered set with a three-or-more-word reason, so a Complete review-discharged requirement is legal
ACCEPT EV-11 is Complete in both the Traceability row and the checklist, in the same commit as its exclusion row
ACCEPT the phase's price entry exists and ends in the one-line lever decision
ACCEPT the phase-boundary checkpoint line is in STATE.md with its three-word vocabulary
ACCEPT the gate is green under BOTH shells
ACCEPT steps=38 controls=420 faults=238 goldens=29 prefix-files=11 handoffs=9 are unmoved (I15)
ACCEPT the tree is clean on main: every record reconciled and committed
ACCEPT no stash was left behind
ACCEPT no ivs- container is left running or stopped
```

`gates=169 lines=499` are 30-01's, unmoved here. `claims=29 provisional=28   # no phase of v0.7.0 can
mint: no tag moves, no source is read into a tier, no handoff resolves`.

## Self-Check: PASSED

Files present: `tools/hygiene.sh`, `tools/release-readiness.sh`, `tools/check/steps/release-assets.sh`,
`data/expected/hygiene-history-pinned.ids` (26 pairs + one `scanned-through=` line),
`data/expected/important-gates-excluded.ids` (14 rows), `.planning/REQUIREMENTS.md` (`EV-11` `Complete`),
`.planning/ROADMAP.md`, `.planning/STATE.md`, `.planning/CI-EFFICIENCY.md`. Commits present and ancestors
of HEAD: `973a9b53`, `e7db6980`, `45eb5ba7`.

---

## Correction appended 2026-11-30 (30-REVIEW CR-01) — the range's finding set

The recorded transcript above is left as it ran. Its reading of the finding is wrong, and the cause is a
defect in the limb this plan shipped: `hygiene.sh --history --since <sha>` narrowed only `$tmp/commits`
(`git rev-list "$since..HEAD"`) and kept `git log --all` for the identity and binary-name rules, so
`--since` scanned `<baseline>..HEAD` for three rules and **every ref** for two. The run above therefore
reported `history findings: 1 (accepted 1, new 0)` on a range that holds no finding at all.

The range's identities, recomputed from the commit it names:

```
$ git log e7db6980..HEAD --format='%ae%n%ce' | sort -u
szTheory@users.noreply.github.com
```

That address is allowed by `EMAIL_OK`, so the range has **no** identity finding. The
`-- FAIL hygiene-identity: identity-not-noreply` line in the full-scan transcript above (and the
`hygiene-identity` pair in the pin) is the repository-wide leak, and the `--since` limb picked it up from
`git log --all`, not from the range. With CR-01 fixed the same boundary run prints
`history findings: 0 (accepted 0, new 0)` beside `history-scan=incremental ... scanned=1 new=0`, and the
`NOTE: pinned pair not found in this run` count drops by the identity pair.

Two consequences for the figures this record states, recorded here rather than edited in place:

- "the scan's two repository-wide walks are O(all history)" holds for **full mode only**. In range mode
  both walks now read `<baseline>..HEAD`, which is why the cheap limb is cheap.
- the stand-in count moved: the seven history-range cases (this plan's six plus CR-01's
  `history-scan-range-only`) make the readiness selftest print `selftest 11/11`, and the `release-assets`
  step asserts that literal on both sides. The six-case/`10/10` figures above are the plan's own record.

Commit that carries the correction: see `.planning/phases/30-the-owed-first-phase/30-REVIEW-FIX.md`.
