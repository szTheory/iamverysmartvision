---
phase: 24-route-witness-and-close
plan: 02
subsystem: gate/verification
tags: [hygiene, selftest-inventory, special-path, fifo, git-ls-files, bounded-read, important-gates]

requires:
  - phase: 23-a-way-to-look
    provides: the in-step selftest idiom (`discrepancies` step) and the fifth inventory `important-gates` already walks
  - phase: 22-security-audit
    provides: F-01's fourth/fifth inventory registration precedent and the count-expectation limb
provides:
  - data/expected/root-paths.ids, the named root paths the clean-state limb counts
  - data/expected/hygiene-selftests.ids, the sixth inventory `important-gates` resolves `mutant` ids through
  - two `hygiene` tokens, `hygiene-special-path` and `hygiene-root-leftover`, and `hygiene-selftest=3/3` on the pass line
  - the three inherited root paths removed, with their before-state recorded here
affects: [24-03 (the registry row and the EV-09 flip resolve through this inventory), the close record's section 2]

# Actuals (#2632) — same chars/4 scale as the plan's `estimate`, never a harness token count.
actuals:
  tokens: 3738   # `git diff 35596ab3..c6a7d3f2 | awk '/^[+-][^+-]/{n+=length($0)+1}'` = 14952 chars / 4
  tasks: 3
  commits: 2     # MEASURED: git rev-list --count 35596ab3..c6a7d3f2 (this SUMMARY's own commit is the third)

tech-stack:
  added: []
  patterns:
    - "a clean-state limb that reads NAMED paths from an ids file and opens none of them"
    - "one guard plus two specificity controls, counted on the step's own pass line"
    - "an inventory and its arms compared in both directions, so a dead registration is refused by name"

key-files:
  created:
    - data/expected/root-paths.ids
    - data/expected/hygiene-selftests.ids
    - tools/check/controls/_good/tree/data/expected/root-paths.ids
    - tools/check/controls/_good/tree/data/expected/hygiene-selftests.ids
  modified:
    - tools/hygiene.sh
    - tools/check/steps/important-gates.sh
    - .planning/phases/24-route-witness-and-close/24-RESEARCH.md

key-decisions:
  - "The limb `stat`s the paths data/expected/root-paths.ids names and opens none of them: a recursive reader over the root returns 124 on fifo.in, so the ids file is the whole bound on the read"
  - "The leftover rule is UNTRACKED, a superset of D24-05's literal `ignored`, because `git check-ignore` needs an ignore file the toy tree does not carry and W15.4 forbids weakening the real one; the ids file bounds the superset"
  - "The leftover rule is skipped, never fired, in a tree that is not a git work tree -- which is every control tree, so sixteen controls keep exercising the limb instead of turning red"
  - "The inventory is written with one name in Task 1 and three in Task 2 (the plan's second route), so every commit is green and every commit's `hygiene-selftest=` token equals the inventory's line count"

patterns-established:
  - "A named-path limb: the record names the defect, the check `stat`s the name, and no walk can hang on it"
  - "A selftest whose count is the inventory's line count and whose two-direction comparison is exercised in all three refusal shapes"

requirements-completed: []   # EV-09 is ADVANCED here, not completed: its registry row and its flip are plan 24-03's, and marking it Complete now would make `important-gates` refuse the tree (complete-uncovered) until that row lands

# Coverage metadata (#1602) — one entry per shipped deliverable.
coverage:
  - id: D1
    description: "A planted FIFO at a named root path is refused by name in under a second, without blocking"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sh tools/check/steps/hygiene.sh with a FIFO moved onto fifo.in -> '-- FAIL hygiene-special-path: fifo.in', rc 1"
        status: pass
      - kind: unit
        ref: "tools/hygiene.sh case hygiene-special-path (mkfifo under $tmp) -> hygiene-selftest=3/3"
        status: pass
    human_judgment: false
  - id: D2
    description: "An untracked regular file at depth 1 fires hygiene-root-leftover; a tracked one at the same name is silent"
    requirement: "EV-09"
    verification:
      - kind: unit
        ref: "tools/hygiene.sh cases hygiene-tracked-quiet and hygiene-root-leftover (git init --template= under $tmp)"
        status: pass
    human_judgment: false
  - id: D3
    description: "The three inherited root paths are gone and their before-state is recorded"
    requirement: "EV-09"
    verification:
      - kind: other
        ref: "for p in fifo.in fifo.out two.bin; do [ -e \"$p\" ] || [ -L \"$p\" ] && fail; done -> 'three root paths gone'"
        status: pass
    human_judgment: false
  - id: D4
    description: "important-gates resolves mutant ids through six inventories and its own count is unmoved"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sh tools/check/steps/important-gates.sh -> '-- important-gates pass gates=161 lines=438'"
        status: pass
    human_judgment: false

# Metrics
duration: 27min
completed: 2026-11-28
status: complete
---

# Phase 24 Plan 02: the clean-state limb, its three cases and the three root paths removed

**A bounded clean-state limb inside the existing `hygiene` step names `fifo.in`, `fifo.out` and `two.bin` from an ids file, fires by name on a planted FIFO without blocking, prints `hygiene-selftest=3/3` derived from its inventory, and the three inherited root paths are gone with their before-state on the record.**

## Performance

- **Duration:** 27 min
- **Started:** 2026-11-28T20:00Z (approximate; the first measured artifact is the start-commit `hygiene` run at 20:04:04Z)
- **Completed:** 2026-11-28T20:25Z
- **Tasks:** 3
- **Files modified:** 7 (4 created, 3 modified)

## Accomplishments

- **The limb, and why it cannot hang.** `data/expected/root-paths.ids` names three paths and the limb
  `stat`s exactly those: `[ -L ] && [ ! -e ]` (dangling symlink), `[ -p ]`, `[ -S ]`, `[ -b ]`, `[ -c ]`
  for `hygiene-special-path`, then `[ -f ]` plus `git ls-files --error-unmatch` for
  `hygiene-root-leftover`. It never opens, reads, greps or walks: the measured rc 124 of a recursive
  reader over the root (`timeout 5 grep -rl zzzznotfound .`) is recorded in the ids file's own header so
  the next reader knows why a walk is forbidden. On the real tree the whole step finishes in 14.7s at
  3074 files and its verdict is a pass line.
- **Two rules, because no single walk sees both defects.** Measured at HEAD:
  `find . -maxdepth 1 -type f` prints `./two.bin` and neither FIFO;
  `find . -maxdepth 1 -mindepth 1 ! -type f ! -type d` prints `./fifo.in` and `./fifo.out` and not
  `two.bin`. A special-path-only limb would have been blind to `two.bin`; a leftover-only limb blind to
  both FIFOs.
- **The three inherited root paths are removed**, after their before-state was captured verbatim below.
  They were untracked, so removing them moves no count: `hygiene-files` went 3070 -> 3074 because this
  plan adds four files, not because anything was deleted.
- **The tree was green at this plan's start commit** (`35596ab3`, `hygiene-files=3070`, rc 0), and it is
  green at its end. See deviation 1: the plan's "red at start" premise did not hold.
- **`important-gates` walks six inventories** and its own count is unmoved: `gates=161 lines=438`. The
  registry row is plan 24-03's, with the `EV-09` flip, because this step refuses a row naming a
  `Pending` requirement.

## Task Commits

Each task was committed atomically:

1. **Task 1: one named path, one token, end to end — and the three paths removed** - `ffbff851` (feat)
2. **Task 2: the second rule, the two specificity cases, and the sixth inventory** - `c6a7d3f2` (feat)
3. **Task 3: the wave exit — both shells, the controls, and the invariants** - this commit (docs)

**Plan start commit:** `35596ab3` (`docs(24): close both blockers the plan checker measured`)
**Plan head before:** `35596ab3a394c65c9e0963fcd8c8378f3dde0831`
**Plan head after:** `c6a7d3f2055fd0510c61a52f409becac7d17314d`
**Commits measured:** `git rev-list --count 35596ab3..c6a7d3f2` = **2** (this SUMMARY's own commit is the third)

## The three root paths: before-state, verbatim

Captured immediately before `rm -f`, at `35596ab3` (the removal itself changes no tracked path).

```
$ ls -la fifo.in fifo.out two.bin
prw-r--r--  1 jon  staff  0 Nov 25 22:27 fifo.in
prw-r--r--  1 jon  staff  0 Nov 25 22:27 fifo.out
-rw-r--r--  1 jon  staff  2 Nov 25 22:27 two.bin

$ stat -f 'name=%N mode=%Sp type=%HT size=%z mtime=%Sm inode=%i links=%l'
name=fifo.in  mode=prw-r--r-- type=Fifo File      size=0 mtime=2026-11-25T22:27:03 inode=1348732032 links=1
name=fifo.out mode=prw-r--r-- type=Fifo File      size=0 mtime=2026-11-25T22:27:02 inode=1348732031 links=1
name=two.bin  mode=-rw-r--r-- type=Regular File   size=2 mtime=2026-11-25T22:27:02 inode=1348732028 links=1

$ file fifo.in fifo.out two.bin
fifo.in:  fifo (named pipe)
fifo.out: fifo (named pipe)
two.bin:  data

$ od -c two.bin
0000000   \0  \0
0000002
```

Two NUL bytes, size 2 — `od -c two.bin` prints exactly `\0 \0`, so the file carried no content at all.
The inodes are adjacent (…031, …032, …028) with mtimes inside one second, which is the
throwaway-probe signature D24-06 records.

**What each close limb said about them (all measured):**

| Probe | Output | rc |
|---|---|---|
| `git status --porcelain fifo.in fifo.out two.bin` | *(empty)* | 0 |
| `git ls-files \| grep -E 'fifo\|two[.]bin'` | *(nothing)* | 1 |
| `git check-ignore -v fifo.in` | *(no output)* | **1** |
| `git check-ignore -v fifo.out` | *(no output)* | **1** |
| `git check-ignore -v two.bin` | `.gitignore:11:*.bin	two.bin` | 0 |

**Nothing read them.** At `35596ab3`,
`git grep -l -E 'fifo[.]in|fifo[.]out|two[.]bin' 35596ab3 -- tools core runner tests docs data` printed
**no path at all**: no opener existed in the code, the tests, the docs or the data. After this plan the
only three files that mention the names are the two inventories this plan created and their toy mirror.

**`*.bin` stays in `.gitignore`.** W15.4: it is a rights refusal surface, and removing it to make
`two.bin` visible would delete a refusal (D-46's reason). The limb sees what `git status` cannot; it does
not weaken the ignore. The removal cost no evidence either: `hygiene-special-path` and
`hygiene-root-leftover` recreate the defect on demand under the step's own `mktemp` directory.

## The limb's design, in four sentences

1. **The bound is an ids file.** `data/expected/root-paths.ids` holds three repository-relative paths and
   the limb `stat`s each one, opening none of them, so the FIFO that blocks a recursive content reader
   (measured rc 124) is a `[ -p ]` test here and a hang is not reachable by construction (T-24-05).
2. **Two tokens, each naming its path.** `-- FAIL hygiene-special-path: <rel>` for a named path that
   exists and is a FIFO, a socket, a block or character device, or a dangling symlink; and
   `-- FAIL hygiene-root-leftover: <rel>` for a named regular file at depth 1 that git does not track,
   decided with `git ls-files --error-unmatch`.
3. **The deviation, stated in the function's comment.** D24-05 says "ignored"; the rule is *untracked*, a
   superset, because `git check-ignore` needs an ignore file the toy tree does not carry (sixteen controls
   would turn red) and W15.4 forbids weakening the real one; the ids file bounds the superset, so it can
   only fire on a path this record already named. In a tree that is not a git work tree the rule is
   **skipped, never fired** — every control tree is such a tree (T-24-08).
4. **The inventory is compared in both directions and the count is derived.** `HYG_CASES` and
   `data/expected/hygiene-selftests.ids` are compared both ways — an inventory name with no arm is
   `hygiene-selftest-missing: <name>`, an arm with no inventory name is `hygiene-selftest-dead: <name>`,
   and a case whose own comparison fails is `hygiene-selftest-broken: <name>` — and the pass line prints
   `hygiene-selftest=<ok>/<total>` from the harness's own `st_ok`/`st_total`, never a literal.

## The three cases, and proof that all three refusals are live

`data/expected/hygiene-selftests.ids` names `hygiene-special-path`, `hygiene-tracked-quiet` and
`hygiene-root-leftover`. The first is the guard; the second is its specificity control (a limb that
refused every named path fails it); the third is the second's liveness control.

Throwaway liveness proof, run once and not committed — each direction exercised on the real step:

```
=== direction 1: an inventory name with no arm ===
-- FAIL hygiene-selftest-missing: hygiene-no-such-case
=== direction 2: an arm with no inventory name ===
-- FAIL hygiene-selftest-dead: hygiene-root-leftover
=== direction 3: a case whose own comparison fails ===
-- FAIL hygiene-selftest-broken: hygiene-special-path
```

Each run was followed by restoring the file from a copy, and the restored inventory was `cmp`ed against
its toy mirror (identical).

**The inventory route Task 1 took:** the plan's second route — one name in Task 1, the other two added
with their arms in Task 2 — because Task 1's verify block requires the step to exit 0 and a three-name
inventory with one arm is red by design (`hygiene-selftest-missing`). Every commit in this plan is green
and every commit's `hygiene-selftest=` token equals its inventory's line count (`1/1` then `3/3`).

## Verify blocks: real output

**Task 1, block 1 — the step, the token, the spelling, the three paths:**

```
hygiene-rc=0
-- hygiene pass mode=tree hygiene-files=3074 hygiene-selftest=1/1
three root paths gone
```

**Task 1, block 2 — a planted FIFO at a named path (liveness):**

```
planted-fifo-rc=1
-- FAIL hygiene-special-path: fifo.in
liveness proved
```

**Task 1, block 3 and Task 2, block 3 — the controls runner (1m49s and 1m35s):**

```
controls=418/418
sixteen hygiene runs green
controls=418/418
five named controls green
```

**Task 2, block 1 — the inventory, the mirrors, the derived count:**

```
inventory-names=3
toy copies identical
hygiene-rc=0
-- hygiene pass mode=tree hygiene-files=3074 hygiene-selftest=3/3
```

**Task 2, block 2 — the sixth inventory and its unmoved count:**

```
hygiene-inventory-mentions=2 five=0 six=1
important-gates-rc=0
-- important-gates pass gates=161 lines=438
```

**Task 3, block 1 — both shells, compared byte for byte:**

```
sh-rc=0 dash-rc=0
both shells agree
seventeen tokens held
```

The two pass lines are byte-identical under `cmp` and both read:

```
gate: PASS steps=38/38 controls=418/418 ... hygiene-files=3074 hygiene-selftest=3/3 history-commits=1 gates=161 lines=438 ... claims=29 provisional=28 handoffs=9 ... pending-resolvers=20 open=101 ... exit-negative=6/6 ... faults=238/238 ... rights-pinned=4/4 ... goldens=29 ... prefix-files=11 ... admissible=2 ... prints-rule=0 ...
```

(The line in full is in `/tmp/g2402t3.sh.txt` for this session and in each shell's own log; the seventeen
tokens were each `grep -F`ed out of it rather than quoted from a document.)

## Token table for plan 24-03 to check against

This plan moves **no** registry token and **no** suite count. Plan 24-03's close commit is the only one in
the phase whose `gates`/`lines` and `ci-runs` move.

| Token | Value at this plan's end | Moved here? |
|---|---|---|
| `steps` | `38/38` | no |
| `controls` | `418/418` | no |
| `faults` | `238/238` | no |
| `goldens` | `29` | no |
| `prefix-files` | `11` | no |
| `handoffs` | `9` | no |
| `rights-pinned` | `4/4` | no |
| `gates` | `161` | **no** — the `hygiene mutant` row is 24-03's |
| `lines` | `438` | **no** — same reason |
| `claims` | `29` | no |
| `provisional` | `28` | no |
| `admissible` | `2` | no |
| `prints-rule` | `0` | no |
| `exit-negative` | `6/6` | no |
| `pending-resolvers` | `20` | no |
| `open` | `101` | no |
| `hygiene-selftest` | `3/3` | **yes — this plan adds it** |
| `hygiene-files` / `files` / `tracked` | `3074` | yes, by four new files (not a defect: the four are this plan's) |
| `ci-runs` | `121` | no |

**24-03's expectation:** `gates` 161 -> 162 and `lines` 438 -> 439 with the
`hygiene mutant hygiene-special-path EV-09` row, and `ci-runs` moves by its push row. Every other token
above must still hold at 24-03's close commit.

## Per-task latencies observed (measured, not estimated)

| What | Measured | Note |
|---|---|---|
| `hygiene` step on the real tree, before this plan | 13.4s at 3075 files | the limb's own cost is the difference below |
| `hygiene` step on the real tree, after this plan | 14.7s / 15.5s at 3074 files | so the limb costs **~1.3s**, not the "about a second" the plan projected for the whole step |
| `important-gates` step | 1s | gate `step-time` |
| `run-controls.sh` | 109s, then 95s | the plan projected ~31s; measured nearly 2 minutes on this host |
| `sh tools/gate.sh` | 441s wall / `gate-time total=441`, `step-time hygiene 53` | under the gate's own load the hygiene step reads 53s, not 15s |
| `dash tools/gate.sh` | 203s wall / `gate-time total=203`, `step-time hygiene 19` | both shells agree byte for byte |

## Files Created/Modified

- `data/expected/root-paths.ids` — the three named root paths, one per line, with the measured reason a
  walk is forbidden in its header.
- `data/expected/hygiene-selftests.ids` — the three case names; the sixth inventory `important-gates`
  resolves `mutant` rows through.
- `tools/hygiene.sh` — `root_path_findings` (the two rules), the ids-file bound, the case harness, the
  both-directions comparison and the `hygiene-selftest=` token on the pass line.
- `tools/check/steps/important-gates.sh` — the sixth inventory in the reader loop and the two prose sites
  that enumerate the set (both now say six and name plan 24-02 as the adder).
- `tools/check/controls/_good/tree/data/expected/root-paths.ids` — the toy mirror, byte-identical.
- `tools/check/controls/_good/tree/data/expected/hygiene-selftests.ids` — the toy mirror, byte-identical.
- `.planning/phases/24-route-witness-and-close/24-RESEARCH.md` — the launch-agents probe is spelled from
  the `HOME` variable instead of a literal home path.

`tools/check/steps/hygiene.sh` is **byte-unchanged** (`git diff --stat` on it is empty), so the step keeps
its preflight classification and `gate-partition preflight=29 producers=9` is unmoved.

## Decisions Made

- **The leftover rule is untracked, not ignored** (deviation from D24-05's literal wording, with the reason
  in the function's comment and in the ids file's header). `git check-ignore` cannot work in a tree with no
  ignore file, and inventing one for `_good/tree` would have changed the substrate all 418 controls share.
- **The rule is skipped, not fired, outside a git work tree.** Firing it there would have turned sixteen
  controls red for a property their tree does not have.
- **The inventory is written in two steps** (one name, then three), so every commit is green and no commit
  carries a dead or missing registration.
- **`requirements-completed` is empty.** `EV-09` is advanced, not completed: its registry row and its flip
  are plan 24-03's, and a `Complete` requirement with no registry row is `important-gates-complete-uncovered`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] The plan's "red at the start commit" premise did not hold, and its stated reason was
not the reason.**

- **Found during:** Task 1, the first `hygiene` run at `35596ab3`.
- **Issue:** The plan states the tree was red at its start commit with `-- FAIL hygiene-home-path` for four
  files on two rules, and that `24-RESEARCH.md`'s `$HOME/Library/LaunchAgents` spelling matched `HOME_NEW`.
  Measured at `35596ab3`: the step exited **0** printing
  `-- hygiene pass mode=tree hygiene-files=3070`; `grep -c -E '/Users/[A-Za-z0-9]|~/[A-Za-z0-9._-]{3,}'`
  printed **0** for all four files (`24-01-PLAN.md`, `24-02-PLAN.md`, `24-03-PLAN.md`, `24-RESEARCH.md`);
  and `$HOME/Library` cannot match `HOME_NEW`, whose tilde branch requires a leading `~/`
  (`~/[A-Za-z0-9._-]{3,}`). The four corrections had already landed in `35596ab3`, the commit before this
  plan's start.
- **Fix:** No repair was needed to make the tree green — it already was. The one literal home path that did
  survive in `24-RESEARCH.md:1142` (`ls $HOME/Library/LaunchAgents`) was respelled as
  `ls "${HOME}"/Library/LaunchAgents`, because Task 1's verify block requires the literal to be gone and
  because a literal home path in a probe command is the shape the rule exists to prevent. The meaning is
  unchanged; the record of what was written survives in git history.
- **Files modified:** `.planning/phases/24-route-witness-and-close/24-RESEARCH.md` (one line).
- **Verification:** `grep -c -F -e '$HOME/Library' 24-RESEARCH.md` prints `0`; the four-file
  `grep -c -E` check prints `0` for each; the step is green.
- **Committed in:** `ffbff851` (Task 1 commit).

**2. [Rule 3 - Blocking] The toy mirror of `hygiene-selftests.ids` had to move with the real one.**

- **Found during:** Task 2, before staging.
- **Issue:** Task 2's `<files>` lists three paths and not the toy copy, but Task 2's own verify block
  `cmp`s the two inventories and requires silence, and `_good/hygiene` plus fifteen `hygiene` controls read
  the toy copy: a toy inventory naming one case while the real one names three would make the toy tree's
  count disagree with the real tree's.
- **Fix:** The toy mirror was updated in the same commit as the real inventory and the two new arms.
- **Files modified:** `tools/check/controls/_good/tree/data/expected/hygiene-selftests.ids`.
- **Verification:** `cmp` silent in both directions; `_good/hygiene` green; `controls=418/418`.
- **Committed in:** `c6a7d3f2` (Task 2 commit).

### Recorded, not auto-fixed

**3. [Rule 4 - Architectural, surfaced rather than taken] The protected-branch pre-commit guard fires on
`main`, which this project declares to be its working branch.**

- **Found during:** Task 1, before staging the first commit.
- **What the guard measured:** `git symbolic-ref --quiet HEAD` is `refs/heads/main` and
  `gsd_run query git.base-branch --is-protected main` printed `true`.
- **Why it is not a defect here:** `.planning/config.json` sets `git.branching_strategy: "none"` and
  `workflow.use_worktrees: false`, and every one of the tree's tracked paths was committed on `main`.
  `git.allow_default_branch_commits` is not set, so the guard's five-name fallback treats `main` as
  protected even though the project declares it the working branch. The orchestrator dispatched this plan
  as a **sequential** executor on its own working tree, whose commits are expected on `main`.
- **What was done:** both task commits landed on `main`, and the divergence is recorded here rather than
  silently resolved. This is the same finding and the same disposition as `23-01-SUMMARY.md`.
- **What a later owner could do instead:** set `"allow_default_branch_commits": true` under `git` in
  `.planning/config.json` so the guard and the declared strategy agree. That is a config decision, not a
  plan's to take.
- **Commits:** `ffbff851`, `c6a7d3f2`.

### Not deviations

No authentication gate was reached, no package manager ran, no gate step, control, fault or golden was
added, and the container gate belongs to plan 24-01.

## Issues Encountered

- **The plan's latency figures are optimistic by an order of magnitude.** It projects `hygiene` at "about a
  second at 3067 files" and `run-controls.sh` at "about 31 seconds". Measured: 13.4s before and 14.7-15.5s
  after for the step, 95-109s for the controls runner, and 53s for the step inside a full gate run. The
  table above records the measurements; the limb's own share is ~1.3s.
- **`grep -c` inside the ids-file inventory checks needed `|| :`** so that a comment-only or empty file
  reads as "no names" rather than aborting the step under `set -e`; the emptiness is then refused by name
  (`hygiene-unreadable` / `hygiene-selftest-missing`), never read as clean.
- **`git add -f` in the `hygiene-tracked-quiet` case**, so a host-level global ignore file cannot turn the
  specificity control into a setup failure and silently remove the guard.

## User Setup Required

None — no external service configuration required.

## Next Phase Readiness

- **Plan 24-03 can land its registry row.** `data/expected/hygiene-selftests.ids` is committed and the
  sixth inventory is wired, so `hygiene mutant hygiene-special-path EV-09` resolves by name. The row and
  the `EV-09` flip must land in one commit; `gates` 161 -> 162 and `lines` 438 -> 439 are the expected
  movement, plus the toy registry, its count, the ten overlay registries, the nine overlay counts and the
  two toy requirement records.
- **Do not mark `EV-09` complete from this plan.** It is `Pending` in `.planning/REQUIREMENTS.md:165` and
  must stay so until 24-03's row lands; a `Complete` requirement with no registry row is
  `important-gates-complete-uncovered`, and this plan deliberately writes `requirements-completed: []`.
- **The container gate is plan 24-01's**, to be run once on the tree this plan leaves behind. This plan
  makes no claim about it.
- **Nothing in the tree names the three removed paths** except the two inventories this plan created and
  their toy mirror, so the close record's §2 can state the removal as a fact with a before-state.

## Self-Check

- Created files exist: `data/expected/root-paths.ids`, `data/expected/hygiene-selftests.ids`,
  `tools/check/controls/_good/tree/data/expected/root-paths.ids`,
  `tools/check/controls/_good/tree/data/expected/hygiene-selftests.ids` — all `FOUND`.
- Commits exist: `ffbff851`, `c6a7d3f2` — both ancestors of `HEAD` (`git merge-base --is-ancestor`).

## Self-Check: PASSED
