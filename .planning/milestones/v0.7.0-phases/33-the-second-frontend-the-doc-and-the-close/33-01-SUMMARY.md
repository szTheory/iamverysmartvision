---
phase: 33-the-second-frontend-the-doc-and-the-close
plan: 01
subsystem: records
tags: [rights-ledger, sources-registry, handoffs, important-gates, milestone-close, bounded-read]
requires:
  - "data/sources.json's closed 13-key grammar and the `reference-only` branch of `kinds/source.cmake`"
  - "`rights-lib.cmake`'s eight-key row shape, its three-word disposition vocabulary and its `cleared` basis limb"
  - "`tools/check/steps/claims.sh`'s `HANDOFF_IDS`/`HANDOFF_DISP` and its five control-tree ledger copies"
  - "`tools/check/steps/important-gates.sh`'s derived accepted set and its both-directions refusals"
  - "`runner-process.libretro.info`, `.exports` and `judge.libretro-symbols` as W27's gate-checked precondition"
provides:
  - "`SRC-libfuturo-interface` and the `libfuturo-interface` rights row, landed BEFORE the read (W12.1)"
  - "`read-outcome: not-libretro-shaped` and `D-79`'s `frontend-decision=second-adapter-deferred:D13`"
  - "`H30-1 handed-off evidence: none` with its packet section and five mirrors"
  - "`FE-03` `Complete` with its registry row and the full toy cascade"
  - "the v0.7.0 milestone close: one release line, one checkpoint word, every open row owned"
affects:
  - "data/sources.json, data/expected/sources.ids"
  - "data/rights/libfuturo-interface.json, data/expected/rights.ids, docs/RIGHTS.md"
  - ".planning/PROJECT.md (D-79), .planning/REQUIREMENTS.md (FE-03)"
  - "data/expected/handoffs.ids, tools/check/steps/claims.sh, five control-tree ledger copies, docs/handoffs.md"
  - "data/expected/important-gates.ids, data/expected/important-gates-count.ids, 11 toy registries, 10 toy count files, 2 toy requirement records, 1 EXPECT"
  - "data/expected/hygiene-history-pinned.ids"
  - ".planning/ROADMAP.md, .planning/STATE.md, .planning/CI-EFFICIENCY.md, .planning/RETROSPECTIVE.md, .planning/MILESTONES.md"
tech-stack:
  added: []
  patterns:
    - "the decision token is a one-to-one map from exactly one `read-outcome:` line, proved by `grep -cxE` = 1"
    - "a handoff row's precondition is a citation of existing gate cases, never a new case (W27)"
    - "a pair a gate refuses in both directions is one commit; the commit boundary is the enforcement"
    - "a count that must not move needs its non-movement recomputed per tree, not assumed"
key-files:
  created:
    - data/rights/libfuturo-interface.json
    - .planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-READ.md
    - .planning/milestones/v0.7.0-MILESTONE-CLOSE.md
    - .planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-SUMMARY.md
  modified:
    - data/sources.json
    - data/expected/sources.ids
    - data/expected/rights.ids
    - docs/RIGHTS.md
    - .planning/PROJECT.md
    - .planning/REQUIREMENTS.md
    - data/expected/handoffs.ids
    - tools/check/steps/claims.sh
    - docs/handoffs.md
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - data/expected/hygiene-history-pinned.ids
    - .planning/phases/33-the-second-frontend-the-doc-and-the-close/33-RESEARCH.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
    - .planning/CI-EFFICIENCY.md
    - .planning/RETROSPECTIVE.md
    - .planning/MILESTONES.md
decisions:
  - "D-79: frontend-decision=second-adapter-deferred:D13, on D-13's own condition — a read is not a consumer"
  - "H30-1 is handed-off, not not-performed: a GUI plus a real frontend is neither hardware nor an owner-local image"
  - "the checkpoint word at the close is reprice, not lever-required: the pre-committed lever set is exhausted for a measured reason"
metrics:
  duration: "one executor dispatch, five commits"
  completed: 2026-12-01
status: complete
actuals:
  tokens: 96000
  tasks: 4
  commits: 6
---

# Phase 33 Plan 01: The Second Frontend, the Doc and the Close Summary

A bounded read of the sibling project's interface and licence, performed **under a rights row and a
`SRC-` id committed before its first page was opened**, producing one decision token with one spelling
(`frontend-decision=second-adapter-deferred:D13`), one handoff row (`H30-1`, `evidence: none`, its
precondition cited and not rebuilt), `FE-03` `Complete` with its registry row and the whole toy cascade,
and the v0.7.0 close a stranger can re-derive — with **no lever taken and no saving claimed**.

## The start commit and the five medians

`git rev-parse HEAD` at the start of Task 1: **`36640efd72617ae0832e7afab6c632d278c7179e`** (clean tree,
one worktree, no stashes). The plan's own start commit was `7026f019`; `d940235c` (the plan) and
`36640efd` (the planning state) landed after it and before the executor, so the executor's start commit is
the figure above and every count below was recomputed there.

`.planning/ci-runs.tsv` holds **129** data rows (`awk 'NR>1 && NF' .planning/ci-runs.tsv | wc -l`). The
last five run ids are `46195293244`, `46195570451`, `46201040321`, `46201320513`, `46225765697`. The five
medians, each the third of five sorted values of its own column:

| median | column | the five sorted values | value |
|---|---|---|---|
| `build_s` | 8 | 36, 36, 36, 41, 42 | **36** |
| `test_s` | 9 | 98, 104, 108, 118, 125 | **108** |
| `gate_s` | 10 | 134, 140, 144, 159, 167 | **144** |
| `total_s` | 11 | 147, 153, 156, 173, 176 | **156** |
| `cpu_s` | 13 | 424, 428, 432, 519, 529 | **432** |

No hosted row landed after the Phase 32 boundary, so this half is arithmetic over the file.

## The six commits

| # | sha | what it landed |
|---|---|---|
| 1 | `b955da92` | **the authorisation** — `SRC-libfuturo-interface` (`reference-only`, all three nulls), the `libfuturo-interface` rights row (`cleared`, `taken: "nothing"`, `tokens: []`, basis `D-77`), its `docs/RIGHTS.md` cell, the research record's quoted-path correction and its pin |
| 2 | `1398ac6e` | **the bounded read** — `33-01-READ.md`, `read-outcome: not-libretro-shaped`, the licence named (Apache License, Version 2.0), the reversal |
| 3a | `6be174be` | **the decision** — `\| D-79 \|` in `.planning/PROJECT.md`, `frontend-decision=second-adapter-deferred:D13`, reversal on the same row |
| 3b | `beafe9e5` | **the handoff row** — `H30-1 handed-off evidence: none`, `claims.sh`'s two variables and its comment, the five control-tree copies, the `## H30-1` packet section and amendment `A-33-01` |
| 3c | `ef742635` | **`FE-03` Complete** — the flip, `claims control claims-handoff-id-missing FE-03`, `gates 173 lines 505`, 11 toy registries, 10 toy count files, 2 toy requirement records, 1 `EXPECT` |
| 4 | (this commit) | **the close** — the milestone record, ROADMAP, STATE, CI-EFFICIENCY, RETROSPECTIVE, MILESTONES, this SUMMARY |

**The W12.1 order, proved by ancestry and not by prose:**

```
$ git merge-base --is-ancestor b955da92 1398ac6e && echo "b955da92 ancestor of 1398ac6e: YES"
b955da92 ancestor of 1398ac6e: YES
$ git merge-base --is-ancestor 1398ac6e 6be174be && echo "1398ac6e ancestor of 6be174be: YES"
1398ac6e ancestor of 6be174be: YES
```

The rights row and the `SRC-` id are ancestors of the read note, and the read note is an ancestor of the
decision. Task 2's `<verify>` also refused while `.planning/PROJECT.md` carried no `D-79` row, which is
the other half of the same proof: the decision could not have landed early.

## The read and the decision

**`read-outcome: not-libretro-shaped`** — branch **B**. The published interface is an **experimental C
source API**: a header a host compiles against, with instance lifecycle, ownership and media-handover
obligations, and its own description states in terms that **no stable binary or plugin ABI is promised**.
A libretro frontend-facing module is the other shape — one object loaded at run time, its stem matching a
metadata file beside it, exporting the frontend's fixed entry set. This interface is not that shape.

The licence is the **Apache License, Version 2.0**, named and not copied.

**The decision token is `frontend-decision=second-adapter-deferred:D13`**, and the reason is `D-13`'s own
condition — an adapter is gated on a real consumer existing, and **a read is not a consumer** — not a
preference. `D-79` records it with its reversal on the same row. `OQ10` gained no `[UNK]` extension,
because a description existed and C8's branch was not taken.

**The bound held**: no build, no test run, no source beyond the interface description, no constants
table, no vendored byte, no digest, and **no path quoted anywhere** in the note. No count and no
compatibility adjective.

## Every count that moved, with the file it was recomputed from

| count | its file | before | after |
|---|---|---|---|
| `sources` | `data/sources.json` → `sources[]` | 17 | **18** |
| `rights` | `data/rights/*.json` selected from `FILELIST` | 22 | **23** |
| `rights-cleared` | rows whose `disposition` is `cleared` | 2 | **3** |
| `handoffs` | `data/expected/handoffs.ids`, printed by `claims.sh` | 9 | **10** |
| `gates` | distinct gate names in `data/expected/important-gates.ids` | 173 | **173** (unmoved) |
| `lines` | data rows in `data/expected/important-gates.ids` | 504 | **505** |
| toy `lines` (good tree) | its own registry | 65 | **66** |

**Unmoved, and printed:** `refs-verified=3/4`, `sources-candidates=9`, `admissible=2`,
`source-verdict-rows=9`, `ledger-ids=9/9`, `verdict-ids=9/9`, `rights-joined=9`, `classes-covered=5/6`,
`rights-pinned=5/5`, `docs=69`, `claim-refs=27`, `claims=29 provisional=28`, `steps=38`, `controls=420`,
`faults=238`, `goldens=29`, `prefix-files=11`, `binaries-listed=0`, `tests-expected=5160`,
`manifests=11`, `effective-yes=8`, `effective-no=3`.

**The toy cascade, each figure recomputed from its own tree** (the plan's own per-tree values, matched
exactly):

| toy tree | gates | lines |
|---|---|---|
| `_good/tree` | 60 | **66** |
| `bad-req-phase5` | 60 | **67** |
| `bad-req-phase6` | 60 | **67** |
| `count-stale` | 60 | **65** |
| `req-uncovered-phase5` | 60 | **65** |
| `req-uncovered-phase6` | 59 | **65** |
| `req-uncovered-phase7` | 59 | **65** |
| `uncovered-gate` | 60 | **65** |
| `unknown-id` | 60 | **67** |
| `unknown-id-phase5` | 60 | **67** |
| `unknown-id-phase6` | 60 | **67** |

`important-gates-count-stale`'s `EXPECT` moved from `lines (printed 64, expected 65)` to
`lines (printed 65, expected 66)` — both sides +1, difference stays 1, because it carries no count file
by design.

## Every `<verify>` block, with its real output

**Task 1** — all five predicates pass; `sources` prints 18, `manifests` prints `rights=23
rights-cleared=3`, `files` prints `rights-pinned=5/5`, `hygiene --tree` passes and the read note does not
exist:

```
-- sources pass sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 fifo-refused=0 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=57/57
-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=23 rights-cleared=3
-- files pass tracked=3376 binaries-listed=0 rights-pinned=5/5
-- hygiene pass mode=tree hygiene-files=3376 hygiene-selftest=3/3
```

(`tracked` printed 3376 and not the plan's scratch figure 3375; the `<verify>` matches only the
`rights-pinned=5/5$` suffix, so no predicate depended on it. The plan's `files` line in §5 of the plan
quoted `tracked=3375` from a scratch that carried no `refs/` cache.)

**Task 2** — the note is tracked, carries exactly one `read-outcome:` line, cites the `SRC-` id, quotes no
path, and `PROJECT.md` carries no `D-79` yet:

```
tracked OK
token OK
src OK
nopath OK
no D-79 OK
-- hygiene pass mode=tree hygiene-files=3377 hygiene-selftest=3/3
```

**Task 3** — the three pairs, the toy-count loop and the full control run:

```
-- claims pass claims=29 provisional=28 handoffs=10
-- important-gates pass gates=173 lines=505
-- text pass docs=69 claim-refs=27
toy loop ok            (all 10 count files equal their own registry's recomputation, rc 0)
controls=420/420
FE-03 ok
```

**Task 3, the quick run the dispatch named:**

```
$ cmake --build --preset dev
[0/2] Re-checking globbed directories...
ninja: no work to do.
$ IVS_TEST_OUT_DIR=<tmp> ctest --preset dev -R '^runner-process$'
1/1 Test #22: runner-process ...................   Passed   42.90 sec
100% tests passed out of 1
```

**Task 4** — the eight headings, the release line, the checkpoint word, the exit token and the three
clean-state limbs:

```
## 1. Evidence and cost / ## 2. Tree and processes / ## 3. Debt re-booking
## 4. Records reconciled / ## 5. The release decision, one line / ## 6. The title sentence
## The exit line / ## 7. The clean state this close ends in   — all present, exact match
READY, NOT PUBLISHED: blocked by P8
checkpoint: reprice
frontend-decision=second-adapter-deferred:D13
git status --porcelain -> only .planning/config.json / .planning/state.json excluded -> empty
git worktree list -> 1 line
git stash list -> empty
```

## The hygiene results, compared to the pin's PAIR SET and never to a count

`sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3377 hygiene-selftest=3/3`, no
finding. It was **RED at the start commit** (`-- FAIL hygiene-home-path` on `33-RESEARCH.md`, rc 1), and
Task 1 is what made it green.

`sh tools/hygiene.sh --history --since e7db6980` → 14 pairs, and the `comm -23` of the scan's pair set
against the pin's pair set is **empty**:

```
off-pin pairs (must be empty):
---
scan=      14 pin=      40
```

## The measured cost

**Not measured by this executor, and recorded as owed rather than guessed.** The alternated protocol
(`/usr/bin/time -p`, three pairs, ×1.675) runs the two gate shells, and the plan's dispatch forbids an
executor running `tools/gate.sh`, `dash tools/gate.sh` or `tools/gate-linux.sh`. The plan froze **0.08**
and predicted **0.02**; the milestone stands at `4.62 + 3.94 + 2.06 = 10.62` of the 5.6 hard ceiling
(`189.6 %`, room `−5.02`) and closes at `10.70` at the frozen figure or about `10.64` at the predicted one.
**No lever is taken and no saving is claimed** — the pre-committed lever set is exhausted for a measured
reason (the remaining lever is 0.158–0.219 local cpu-s **per case** and is a new mechanism, which `R17`
refuses mid-milestone), and the act that remains is re-pricing, which is the owner's one line (`D-58`).

## The tier sentence

`claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no handoff resolves`

Every artifact of this plan is evidence tier **none**. No claim was minted, no tag moved, no source was
read into a tier and no handoff resolved.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 — Bug] The toy cascade first appended the real gate name to the toy registries**
- **Found during:** Task 3c, by the plan's own per-tree recomputation not matching
- **Issue:** the plan's `action` says the toy row is `toy-libretro control toy-control FE-03`, reusing "a
  gate name every toy tree already carries". The first attempt appended the **real** row
  (`claims control claims-handoff-id-missing FE-03`) to the eleven toy registries as well, and `claims` is
  a gate name **no toy tree carries**, so every toy `gates` figure moved 60 → 61 instead of staying put.
- **Fix:** the real row stays in `data/expected/important-gates.ids` only; the toy registries carry
  `toy-libretro control toy-control FE-03`, and all ten toy count files were recomputed from their own
  registry. The measured per-tree figures now equal the plan's own scratch-measured values exactly.
- **Files modified:** the 11 toy registries, the 10 toy count files
- **Commit:** `ef742635`

**2. [Rule 1 — Bug] The plan's off-pin history figure was one; the range holds three**
- **Found during:** Task 4, re-running the range scan after Task 1's commit
- **Issue:** the plan measured "12 findings, of which exactly one is not on the pin" at `7026f019` and
  pinned only that commit. The scan reads a **tree per commit**, so the research file's quoted form is a
  finding in every later commit whose tree still held it — `7026f019`, `d940235c` (the plan) and
  `36640efd` (the planning state). Task 1's single pin left two pairs off the pin, and the plan's own
  success criterion is "no pair that is not on the pin".
- **Fix:** a second dated note appended to `data/expected/hygiene-history-pinned.ids` with the two pairs
  `hygiene-history-home-path d940235ccc` and `hygiene-history-home-path 36640efd72`, recording that the
  pin must be regenerated from a scan of the range rather than from the one commit a record happened to
  name (the v0.6.0 close's lesson at a smaller scale). The `comm -23` against the pin's pair set is now
  empty.
- **Files modified:** `data/expected/hygiene-history-pinned.ids`
- **Commit:** this commit

**3. [Rule 3 — Blocking] The container gate and the two host shells were not run by this executor**
- **Found during:** Task 3c and Task 4
- **Issue:** the plan's Task 3 asks for `sh tools/gate-linux.sh` at commit 3c, and Task 4's §2 asks for
  the two shells sequentially and `cmp`-compared. The dispatch explicitly forbids an executor running
  `tools/gate.sh`, `dash tools/gate.sh` or `tools/gate-linux.sh` and states that the orchestrator runs all
  three after the executor returns, under a ~25-minute wall-clock budget.
- **Fix:** the dispatch's instruction was followed, because it is the direct order and the plan's
  obligation is transferable. The obligation is recorded as **owed and owned** in the close record's §2,
  §3 and §5 (`<stage2>`), in `CI-EFFICIENCY.md`, in `RETROSPECTIVE.md` and in `STATE.md`, and its owner is
  named as the orchestrator in each. **It is not recorded as a pass.** Everything an executor can measure
  was measured: the six step pass lines, `controls=420/420`, `hygiene --tree`, the history range's pair
  set, and the `runner-process` ctest run.
- **Files modified:** `.planning/milestones/v0.7.0-MILESTONE-CLOSE.md`, `.planning/CI-EFFICIENCY.md`,
  `.planning/RETROSPECTIVE.md`, `.planning/STATE.md`
- **Commit:** this commit

**4. [Rule 1 — Bug] `tracked` printed 3376 where the plan's scratch measured 3375**
- **Found during:** Task 1's `<verify>`
- **Issue:** the plan's §5 table recorded `tracked=3375` from a scratch copy that carried no `refs/`
  cache. On the real tree the `files` step prints 3376 at that commit.
- **Fix:** nothing to fix — the `<verify>` predicate is an exact match on the `rights-pinned=5/5$` suffix
  and never on `tracked`, so no predicate depended on the figure. Recorded here because a figure that
  disagrees with the tree is a defect to correct, not a fact to reuse.

### Auth gates

None. No credential, no 2FA code, no owner-local image was needed. The one `gh`-dependent act is the
release decision, and it is recorded as a blocker (`P8`) with its owner rather than attempted.

## Known Stubs

None. The plan's artifacts are records; no component, endpoint or data source was wired. `H30-1` is a
ledger row by design and is **not** a stub: it is `evidence: none` because a handoff is never evidence,
and its disposition and its next owner are both recorded.

## Open items, each with its next owner

| the row | its next owner |
|---|---|
| a LibFuturo **adapter** | the milestone that meets `D-13`'s condition (a named consumer) |
| **`H30-1`** — a real frontend loading the module | **the owner**, from `docs/handoffs.md` |
| re-pricing the **5.6** ceiling | **the owner** (`D-58`) |
| this plan's **alternated cost measurement** and this milestone's **push row** | **the orchestrator** |
| the close record's **`<stage2>` placeholders** | **the orchestrator**'s records-close PR |
| **PR/issue triage** and the **ruleset read** | **the orchestrator** |
| the **tag** and the **release publication** | **the orchestrator/owner** (P8) |
| **`TOOL-14`** | the next milestone's roadmap re-triage (`D-76`) |
| the **`trade-press-teardown`** class | a source-acquisition phase (`K1`/`D-66`) |
| the pinned history rows | **the owner** may veto and choose a rewrite |
