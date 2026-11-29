---
phase: 29-count-defer-and-lookup
verified: 2026-11-29T23:55:00Z
status: gaps_found
score: 13/16 must-haves verified
covered_files:
  [
    ".planning/phases/29-count-defer-and-lookup/29-01-PLAN.md",
    ".planning/phases/29-count-defer-and-lookup/29-01-SUMMARY.md",
    ".planning/phases/29-count-defer-and-lookup/29-02-PLAN.md",
    ".planning/phases/29-count-defer-and-lookup/29-02-SUMMARY.md",
    ".planning/phases/29-count-defer-and-lookup/29-03-PLAN.md",
    ".planning/phases/29-count-defer-and-lookup/29-03-SUMMARY.md",
    "data/expected/important-gates-count.ids",
    "data/expected/important-gates.ids",
    "data/expected/profile-deferred.ids",
    "data/expected/profile-retarget-count.ids",
    "data/expected/profile-retarget.ids",
    "data/expected/profile-reversals.ids",
    "data/expected/profile-selftests-count.ids",
    "data/expected/profile-selftests.ids",
    "tools/check/controls/important-gates-count-stale/EXPECT",
    "tools/check/profile-retarget.cmake",
    "tools/check/steps/profile.sh",
  ]
covered_digest: "v4:sha256:8dc2aff86c7d88041c49510ad7ff065bf41111a8fe774ae8b6ecb8291e881ccd"
behavior_unverified: 0
overrides_applied: 0
gaps:
  - truth: "The Ubuntu 24.04 container gate ran with its log copied first, or a visible `not run: <reason>` — never a pass (ROADMAP SC3, W16, lesson 18)."
    status: failed
    reason: "The close record certifies the closing tree with a container run whose log it names twice and whose figures it says are in `§2.4` — but the named file does not exist and `§2.4` does not exist. The only container log present is the start-commit run, which prints `lines=490`, the pre-29-03 figure, so it cannot certify the tree this close signs (`lines=491`)."
    artifacts:
      - path: "/tmp/ivs-gate-linux-20261129T233729Z.log"
        issue: "Absent. `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md:106-113` says this is the closing-tree run's copy and that 'both runs are kept and both are named here'."
      - path: ".planning/milestones/v0.6.0-MILESTONE-CLOSE.md"
        issue: "`§2.4` is referenced at :112 ('The second run's own figures are in §2.4') and :411 ('…at the closing tree (§2.4)') and no such section exists — §2 ends at 2.3."
      - path: "build/gate-linux.log"
        issue: "456 bytes, four lines, no `gate: PASS` line (mtime 17:46). The record's §2.1 claim that the copy is 'byte-identical to build/gate-linux.log (cmp, 34,199 bytes)' no longer resolves against this tree; the 34,199-byte copy exists at `/tmp/ivs-gate-linux-20261129T223355Z.log` and prints `lines=490`."
    missing:
      - "The closing-tree container log, copied before the tree was touched, with its `gate: PASS … lines=491` line — or a visible `not run: <reason>` replacing the two `§2.4` pointers."
  - truth: "The records are reconciled (GUARDRAILS-v0.6 §6 item 4, the close's own §4/§4.2/§7): `RELEASE-OPS.md` `(i.5)`, `RETROSPECTIVE.md` and `MILESTONES.md` carry this milestone's rows."
    status: failed
    reason: "Three records the close and 29-03-SUMMARY both claim to have written were never touched in this phase. `git diff --stat e13f734d..HEAD` over all three is empty; `git log -2` shows their last commits are the v0.5.0/v0.4.0 archives."
    artifacts:
      - path: ".planning/ops/RELEASE-OPS.md"
        issue: "No `## (i.5)` section exists (headings run (a)…(j); the `(i.x)` series ends at `### (i.4)`). `(d)` at :32 still reads 'the pinned **six**', so §5's 'six is stale' correction — said to be 'appended to `RELEASE-OPS.md` as part of `(i.5)`' — lives nowhere. The file's last commit is `aca4cc25` (v0.5.0 close)."
      - path: ".planning/RETROSPECTIVE.md"
        issue: "Zero occurrences of `v0.6`; untouched since `17233727` (the v0.5.0 archive). §4.2 says it 'carries v0.6.0's entry'."
      - path: ".planning/MILESTONES.md"
        issue: "The file's first entry is still `v0.5.0`; the only `v0.6` string is the v0.5.0 entry's 'records pass owed to v0.6.0'. No v0.6.0 shipped entry, and no 'Carried Into the Next Milestone' block. §4.2 says both exist with Phase 28/TOOL-14 first."
      - path: ".planning/phases/29-count-defer-and-lookup/29-03-SUMMARY.md"
        issue: "`key-files.modified` lists `.planning/RETROSPECTIVE.md` and `.planning/MILESTONES.md`; neither is modified. `actuals.commits: 0` / `tokens: 0` are also unmeasured."
    missing:
      - "`## (i.5)` appended to `RELEASE-OPS.md` with the P2 'six → eight' correction, `(i.4)` untouched."
      - "v0.6.0's entry in `RETROSPECTIVE.md` and its shipped entry in `MILESTONES.md`, with Phase 28/TOOL-14 first in the carried block."
      - "The SUMMARY's `key-files`/`actuals` corrected to what the tree holds."
  - truth: "The tree is clean: one worktree, no stash, no `ivs-` container, image or volume, no temp tree (W15, the close's §2.3/§7)."
    status: failed
    reason: "One `ivs-` volume exists. The close's §2.1 probe claim ('each print their header row and no data row') is false at this tree."
    artifacts:
      - path: "docker volume ivs-gate-linux"
        issue: "`docker volume ls --filter name=ivs-` prints `local ivs-gate-linux`. `docker volume inspect` gives `CreatedAt 2026-11-29T22:45:14Z` (= 17:45:14 EST), which matches the post-close `tools/gate-linux.sh` attempt (`build/gate-linux.log` mtime 17:46, `/tmp/ivs-gate-linux-close.stdout` 0 bytes at 17:45), not the close's own runs at 22:33:55Z / 23:37:29Z. Containers and images are clean (header row only); worktree list is one line; `git stash list` is empty; `git status --porcelain` is empty."
    missing:
      - "`docker volume rm ivs-gate-linux`, and a note that the closing-tree container run did not complete so its volume survived."
advisory:
  - finding: "`.planning/ROADMAP.md`'s per-plan checklist still reads `- [ ] 29-03-PLAN.md` (line 480) while the phase row (line 140) and the phase table (line 649) say complete 3/3."
    category: other
    reason: "A one-character inconsistency in a record this close edited; the authoritative phase row is correct."
    evidence_status: "none provided"
  - finding: "The close's append-only control for `RELEASE-OPS.md` is `git diff -U0 -- … | grep -c '^-[^-]'` → 0, which also passes on a file that was never touched."
    category: other
    reason: "W19's vacuous-check shape: the control cannot distinguish 'appended only' from 'not touched at all', and in this instance it silently blessed the second."
    evidence_status: "none provided"
---

# Phase 29: Count, Defer, and Make the Retarget Table a Lookup — Verification Report

**Phase Goal:** Count and name every field this tree cannot measure, replace the hand-written retarget
table with a lookup generated from the ledger, and close the milestone in a state a stranger can check.
**Verified:** 2026-11-29T23:55:00Z (tree `f789f30b`)
**Status:** gaps_found
**Re-verification:** No — initial verification

**Method.** No `tools/gate.sh`, `dash tools/gate.sh` or `tools/gate-linux.sh` was re-run (time
discipline). The orchestrator's and the plan's runs are cited — `gate: PASS steps=38/38 controls=420/420
… gates=168 lines=491 … profile-selftest=57/57 deferred=0 deferred-named=19 lookup-rows=48 covered=4/4
live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, `cmp`-silent after normalising the timing
lines; container `gate: PASS`, `gate-linux: exit 0` — and their substance was re-derived with cheap
targeted commands: one `profile` step run, one generator regeneration, one registry walk, the ledger,
the pins, the sweep's own commands at the swept commit, and the close's own checks re-run.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `deferred-named=19` names every field this tree cannot measure, each with its missing mechanism and reversal condition; `deferred=0` prints unchanged beside it (SC1, superseded equality) | ✓ VERIFIED | Ledger recomputed: 48 rows, `reason` 13 `policy-refused` / 35 `none`, `applies` 6 `generator-unread` / 42 `generator-read` → **19 non-measurable** = 13 + 5 `inert-gated` + 1 `inert-adjudicated`; `data/expected/profile-deferred.ids` has 19 data rows with that exact tally, every row's 4th cell a key in `profile-reversals.ids` (0 unresolved); class pin's `13+5+1=19` agrees; pass line reads `… measurable=29 deferred=0 deferred-named=19 lookup-rows=48 …` |
| 2 | `lookup-rows=48` is printed from the file the lookup reads, and a field with no measured dependents reads `none-measured`, never a blank (SC2, W23) | ✓ VERIFIED | `awk '!/^#/ && NF' data/expected/profile-retarget.ids \| wc -l` → **48**; 19 rows read `none-measured` and those 19 are exactly the deferred set (0 measurable rows read it, 0 deferred rows carry a dependent id); per-run line `-- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3` |
| 3 | The lookup is generated from the ledger and pinned; both refusal directions are reachable (W18, W19, C7) | ✓ VERIFIED | Regenerated with the real generator (`-DOUT`, classes derived from the kind's own `field=<id> class=<word>` output): all four files **byte-identical** to the committed pins (`cmp`); 10 selftest cases present in `profile-selftests.ids` including `retarget-stale-missing` (no lookup row) and `retarget-extra` (no ledger row), and the run prints `profile-selftest=57/57`, so every case fired and passed; `retarget-live` is the liveness case |
| 4 | The container gate ran with its log copied first, or a visible `not run: <reason>` — never a pass (SC3, W16) | ✗ FAILED | Closing-tree log absent; `§2.4` absent; only container log is the start-commit run (`lines=490`); `build/gate-linux.log` is a 456-byte partial with no pass line — see gap 1 |
| 5 | Both shells end byte-identical under `cmp` after the measured timing lines are normalised (SC4, lesson 33) | ✓ VERIFIED | `/tmp/ivs-gate-sh-close.log` and `/tmp/ivs-gate-dash-close.log`, 34,141 bytes each, one `^gate: PASS`, zero `^-- FAIL`; after stripping `step-time`/`gate-time`/`gate-cpu` both are 660 lines and `cmp` is silent |
| 6 | The stale-text sweep covers every record this milestone touched; every command returns the hit it claims; the appended notes are additions only (SC4) | ✓ VERIFIED | All 14 quoted commands re-run at the swept commit `e685c4e4` return the claimed line — 447, 45, 26, 145, 19, 640, 103, 206, 471, 476, 217, 444, and 9 files / 27 hits (phase 26) and 7 files / 8 hits (phase 27); the inventory is 104 hits / 18 files at the start commit plus the plan's own 26 hits / 2 files = **130 / 20** as stated; 29-02's diff of `ROADMAP.md`/`REQUIREMENTS.md` is **+24/-0** and **+18/-0**, and `equals Phase 26` (2→2) and `equal to Phase 26` (1→1) are unchanged |
| 7 | The release decision is one recomputed line (SC4) | ✓ VERIFIED | `READY, NOT PUBLISHED: blocked by P4`; P4's three facts re-measured: macros `0u/5u/0u` = 0.5.0, `git tag --list` = five tags ending `v0.5.0` (no `v0.6.0`), `CHANGELOG.md` has `[Unreleased]` and `[0.5.0]` and no `[0.6.0]` |
| 8 | The close prints `measured=<n> of 48` and says plainly if the title was not earned (SC5, I14/D-75) | ✓ VERIFIED | `-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run`; the close states `measured=29 of 48` with `unmeasured=0`, `29 + 19 = 48`, and prints the I14 sentence in its D-75 form with the canary's 4.12-vs-1.94 debt row named |
| 9 | `STATE.md`'s Deferred Items table names the milestone and the reason for every records row this milestone did not discharge (SC5, R16, D-74) | ✓ VERIFIED | `grep -c "^|.*the next milestone's records pass" .planning/STATE.md` → **16**; the start commit's copy under the old predicate → **16**; each of the 16 rows keeps its Evidence cell (the reason) and carries the named milestone plus `D-74, R16`; the close lists all 16 by id (G-06, F-06, F-07, F-10, F-11, F-03, F-08, the 20 DSL tokens, WR-02/04/05/06, IN-01…04) and prints `recorded 31` as a different quantity |
| 10 | GUARDRAILS-v0.6 §6's six items are walked in order and the records are reconciled (§6 item 4) | ✗ FAILED | Order holds (close §1 evidence/cost, §2 tree/processes, §3 debt, §4 records, §5 release line, §6 title, §7 clean state); but `RELEASE-OPS.md` `(i.5)`, `RETROSPECTIVE.md` and `MILESTONES.md` were never written while the record and the SUMMARY say they were — see gap 2 |
| 11 | D-76 is recorded and Phase 28 is restored by an appended roadmap note; `TOOL-14` stays `Deferred`, never `Complete` | ✓ VERIFIED | `PROJECT.md:441` carries D-76 with the measured 1.06 ≤ 4.55, the appended-note form and its reversal evidence; `ROADMAP.md:670` carries the restoration note naming Phase 28 as the next milestone's first phase; `REQUIREMENTS.md:241` reads `| TOOL-14 | 28 | **Deferred** …` with an appended pointer to D-76 |
| 12 | EV-10 flips `Complete` in the same commit as its registry row | ✓ VERIFIED | Commit `0ec95bde` contains both: `-| EV-10 | 29 | Pending |…` → `+| EV-10 | 29 | Complete |…` and `+profile-retarget mutant deferred-reversal EV-10` (the tenth `profile-retarget` data row) |
| 13 | The counts move as claimed: `gates` 167→168, `lines` 481→491, `profile-selftest` 47→57, the eleven toy registries + ten toy count files + the count-stale `EXPECT`, each recomputed | ✓ VERIFIED | Phase start `bdd89407`: `gates 167 lines 481`, `selftests 47`, `EXPECT` = `lines (printed 60, expected 61)`. Now: `gates 168 lines 491`, `selftests 57`, `EXPECT` = `lines (printed 61, expected 62)` — **difference still 1**. Registry walk gives `gates=168 lines=491`; every toy registry recomputes to its own pin (good tree 58/62; the nine others to their own figures); the count-stale control's registry recomputes to 58/61 against the inherited 62 pin, so its defect is unchanged |
| 14 | The tree is clean: one worktree, no stash, no `ivs-` container/image/volume, no temp tree (W15) | ✗ FAILED | One worktree, no stash, no `ivs-` container or image, `git status --porcelain` empty — but the `ivs-gate-linux` volume exists — see gap 3 |
| 15 | I12 holds across the phase: no profile file added, no field, tag, digest, snapshot literal or golden moved | ✓ VERIFIED | `git diff --name-only bdd89407..HEAD -- data/profiles/` → empty; `unknown-fields=48` and `fields=155` unmoved on the pass line; `goldens=29` unmoved |
| 16 | No claim minted; `claims=29 provisional=28` with its condition on the same line | ✓ VERIFIED | `data/claims.json` → 29 claims, 28 provisional; the close prints the pair with `# no phase of v0.6.0 can mint: …`; the gate prints `claims=29 provisional=28` |

**Score:** 13/16 truths verified (0 present-behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `tools/check/profile-retarget.cmake` | generator + both-direction compare + seven named refusal tokens | ✓ VERIFIED | 600+ lines; `-DOUT` is the one generation path; header states every token shape; invoked once per run from `steps/profile.sh:408` |
| `data/expected/profile-retarget.ids` | 48 rows | ✓ VERIFIED | 48 data rows; regenerates byte-identically |
| `data/expected/profile-deferred.ids` | 19 rows | ✓ VERIFIED | 19 data rows; 13/5/1 tally; every reversal key resolves |
| `data/expected/profile-reversals.ids` | 3 rows | ✓ VERIFIED | 3 keys, each used by ≥1 deferred row |
| `data/expected/profile-retarget-count.ids` | `lookup-rows 48`, `deferred-named 19`, `reversal-words 3` | ✓ VERIFIED | exactly those three lines; compared by the script |
| `tools/check/steps/profile.sh` | one invocation, two spliced tokens, ten cases | ✓ VERIFIED | retarget limb at :389-430; ten cases at :2340-2410; `profile-selftest=57/57` |
| `.planning/phases/29-…/29-DEFERRED.md` | the 19 named with derivations | ✓ VERIFIED | 19 rows, three printed derivations, the scratch-ledger independence proof |
| `.planning/phases/29-…/29-SWEEP.md` | the sweep, re-runnable | ✓ VERIFIED | 15 rows + inventory; every command re-ran to its hit |
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | §6's six items in order | ⚠️ PARTIAL | Order and figures hold; three record claims false (gaps 1–2) |
| `.planning/ops/RELEASE-OPS.md` | `(i.5)` appended, `(i.4)` unchanged | ✗ MISSING | File untouched since `aca4cc25`; no `(i.5)` |
| `.planning/RETROSPECTIVE.md` | v0.6.0 entry | ✗ MISSING | Untouched since the v0.5.0 archive; 0 occurrences of `v0.6` |
| `.planning/MILESTONES.md` | v0.6.0 shipped entry at top | ✗ MISSING | Top entry is still v0.5.0 |

### Key Link Verification

| From | To | Via | Status |
|------|----|-----|--------|
| `data/profile-dependents.json` | `data/expected/profile-retarget.ids` | generator's only input; regeneration byte-equal | ✓ WIRED |
| `data/profiles/predictions/*.json` | `profile-retarget.ids` col 4 | 12 dependent ids across 10 rows; 19 rows `none-measured` | ✓ WIRED |
| `steps/profile.sh` | `profile-retarget-count.ids` | both tokens spliced and compared; `[ -n ]` guards | ✓ WIRED |
| `important-gates.ids` | 11 toy registries + 10 count files + `EXPECT` | `toy-retarget` row present in all 11; all recompute to their pins | ✓ WIRED |
| `REQUIREMENTS.md` EV-10 row | `important-gates.ids` row | same commit `0ec95bde` | ✓ WIRED |
| `ROADMAP.md` restoration note | `REQUIREMENTS.md` TOOL-14 | both say Phase 28 next, TOOL-14 Deferred | ✓ WIRED |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `profile-retarget.ids` | rows | `data/profile-dependents.json` + predictions + kind's class words | Yes (regeneration byte-equal) | ✓ FLOWING |
| `profile-deferred.ids` | rows | same ledger, non-measurable subset | Yes (19 = ledger's 19) | ✓ FLOWING |
| pass-line `deferred-named=` | token | `awk` over the committed deferred file | Yes (19) | ✓ FLOWING |
| pass-line `lookup-rows=` | token | `awk` over the committed lookup file | Yes (48) | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| The profile step is green and prints both figures adjacent | `sh tools/check/steps/profile.sh` (temp `FILELIST`) | exit 0; `deferred=0 deferred-named=19 lookup-rows=48`; `profile-selftest=57/57`; `measured=29 unmeasured=0`; zero `-- FAIL` | ✓ PASS |
| The lookup regenerates from the ledger | `cmake … -DOUT=$T/gen -P tools/check/profile-retarget.cmake` then `cmp` ×4 | all four byte-identical | ✓ PASS |
| Registry recomputes to its pin | the header's `awk` over `important-gates.ids` | `gates=168 lines=491` | ✓ PASS |
| Selftest inventory holds 57 cases incl. the ten new | `awk '!/^#/ && NF' data/expected/profile-selftests.ids \| wc -l` | 57; all ten retarget/deferred names present | ✓ PASS |
| Sweep commands return their hits | the 14 commands, at `e685c4e4` | every line matched the row | ✓ PASS |
| Shell logs identical after normalisation | `cmp` on the two 660-line normalised logs | silent | ✓ PASS |
| Clean state | `docker volume ls --filter name=ivs-` | `local ivs-gate-linux` | ✗ FAIL |

### Probe Execution

Step 7c: SKIPPED — this phase ships no `scripts/*/tests/probe-*.sh`; the probe-shaped artifacts are the
29 committed profile measurement logs, whose pins the `profile` step verified in the run above
(`live=29`, `differed=0`).

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| EV-10 | 29-01, 29-02, 29-03 | the deferred count and the retarget lookup at Phase 29's exit | ✓ SATISFIED | `REQUIREMENTS.md:242` `Complete` with the measured token; both figures print; the registry row landed in the same commit |
| TOOL-14 | — (Phase 28, dropped) | the per-family sweep | ✓ DEFERRED (correct) | `REQUIREMENTS.md:241` `**Deferred**` + D-76 pointer; never `Complete` |
| TOOL-11 / TOOL-13 | phases 27 / 26 | the title condition and the ledger this phase reads | ✓ SATISFIED (unchanged) | title earned (`measured=29 of 48`); ledger and class pin unmoved |

No orphaned requirements: `ROADMAP.md`'s coverage table maps 5/5 v0.6.0 requirements, one phase each.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | 112, 411 | dangling cross-reference `§2.4` | 🛑 Blocker | the closing-tree container figures are cited to a section that does not exist |
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | 106-113 | names a log file that is absent | 🛑 Blocker | the "both runs are kept" claim is false at this tree |
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | 247, 314, 414 | claims `RELEASE-OPS.md (i.5)` appended | 🛑 Blocker | file untouched; the P2 correction lives nowhere |
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | §4.2 | claims `RETROSPECTIVE.md` / `MILESTONES.md` entries | 🛑 Blocker | both files untouched since v0.5.0 |
| `.planning/phases/29-…/29-03-SUMMARY.md` | 33-34, `actuals` | lists unmodified files as modified; `commits: 0`, `tokens: 0` | ⚠️ Warning | the SUMMARY records work the tree does not hold |
| `.planning/ROADMAP.md` | 480 | `- [ ] 29-03-PLAN.md` while phase row says complete | ℹ️ Info | one-character inconsistency |
| `docker volume ivs-gate-linux` | — | leftover volume | 🛑 Blocker | clean-state limb (W15) false at this tree |

No `TBD`/`FIXME`/`XXX` marker, no stub return, no hardcoded-empty render in the phase's own code:
`grep -nE 'TBD|FIXME|XXX' tools/check/profile-retarget.cmake tools/check/steps/profile.sh` is empty.

### Human Verification Required

None. Every truth above was discharged or failed by a command; nothing here needs a human judgment
call — the three failures are observable absences, not subjective qualities.

### Gaps Summary

The phase's *substance* is real and measured: the 19 are derived from the ledger and named with
mechanisms and reversal keys; the lookup is a generated 48-row file that regenerates byte-identically
and refuses in both directions; the counts moved exactly as claimed (`gates` 167→168, `lines` 481→491,
`profile-selftest` 47→57, 22 toy mirrors, `EXPECT` difference still 1); the sweep's every command
returns its hit and the four appended notes are additions only; D-76 is recorded, Phase 28 restored by
note, `TOOL-14` still `Deferred`; EV-10 flipped `Complete` with its registry row in one commit; both
shells are green and byte-identical; I12 holds; no claim was minted.

The gaps are all in the close's *checkability* — which is precisely the phase goal's third clause.

1. **The closing-tree container evidence does not exist.** The record names
   `/tmp/ivs-gate-linux-20261129T233729Z.log` twice and points twice at a `§2.4` that was never written.
   The only container log present is the start-commit run, which prints `lines=490` and therefore cannot
   certify the tree the close signs. `build/gate-linux.log` is a 456-byte partial with no pass line.
   A stranger following the record finds a missing file and a missing section, and the record's own
   `cmp` claim no longer resolves.
2. **Three records the close says it reconciled were never written.** `RELEASE-OPS.md` has no `(i.5)`
   (and `(d)` still says "pinned six", so the stated correction lives nowhere), `RETROSPECTIVE.md` has
   no v0.6.0 entry, and `MILESTONES.md`'s top entry is still v0.5.0. All three files' last commits
   predate this phase. The close's own append-only control for `RELEASE-OPS.md` returns 0 on an
   untouched file, so it could not tell "appended only" from "not touched" — W19's shape.
3. **The tree is not in the clean state the close claims.** An `ivs-gate-linux` docker volume exists,
   created at 22:45:14Z — the timestamp of the post-close container attempt, not the close's own runs —
   so the §2.1 "no data row" probe is false here and the W15 limb fails.

Fixes are small and mechanical: append `(i.5)` and the P2 correction, write the two v0.6.0 entries,
copy or re-run the closing-tree container gate (or record a visible `not run`), remove the volume, and
correct 29-03-SUMMARY's `key-files`/`actuals`. No implementation file needs to change.

---

_Verified: 2026-11-29T23:55:00Z_
_Verifier: Claude (gsd-verifier)_
