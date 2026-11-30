---
phase: 29-count-defer-and-lookup
verified: 2026-11-29T23:46:44Z
status: passed
score: 16/16 must-haves verified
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
re_verification:
  previous_status: gaps_found
  previous_score: 13/16
  gaps_closed:
    - "The Ubuntu 24.04 container gate ran at the closing tree and its log was copied first: the named file now exists and prints `lines=491` (truth 4)."
    - "`RELEASE-OPS.md` `(i.5)`, `RETROSPECTIVE.md`'s v0.6.0 entry and `MILESTONES.md`'s v0.6.0 entry now exist, all three in `38fbf783` (truth 10, in part)."
    - "The leftover `ivs-gate-linux` docker volume is gone; no `ivs-` container, image or volume remains (truth 14)."
  gaps_remaining: []
  closed_at_the_milestone_audit:
    - "`MILESTONES.md` now reads `gates 162→168 lines 439→491`, recomputed at the opening commit `8a3ceb62` and at the close, and names the phase-26 exit baseline `166/459` as a point inside the range (truth 10)."
    - "`.planning/milestones/v0.6.0-MILESTONE-AUDIT.md` now exists, so the milestone log's audit line resolves (truth 10)."
  regressions: []
gaps:
  - truth: "The records are reconciled (GUARDRAILS-v0.6 §6 item 4, the close's own §4/§4.2/§7): `RELEASE-OPS.md` `(i.5)`, `RETROSPECTIVE.md` and `MILESTONES.md` carry this milestone's rows — and say the right thing."
    status: partial
    reason: "All three records now exist with the sections the close owed, and `RELEASE-OPS.md` and `RETROSPECTIVE.md` check out. `MILESTONES.md`'s new entry carries one figure the tree contradicts and one pointer to a file that is not there, so the milestone log is not yet a state a stranger can check."
    artifacts:
      - path: ".planning/MILESTONES.md"
        issue: ":20 reads 'The registry moved `gates 166→168 lines 459→491`'. The committed count file `data/expected/important-gates-count.ids` reads `gates 162 lines 439` at this milestone's opening commit (`8a3ceb62`, the same at the v0.5.0 close `cd8d441b`) and `gates 168 lines 491` now. `166/459` is the phase-26-exit / phase-27-start state (see the registry's own 26-03 and 27-04 comments), so the sentence describes phases 27+29 and omits phase 25's three new gate names and phase 26's one. The measured movement is `gates 162→168 lines 439→491` (+6 / +52). It also sits in the same bullet as 'Zero new gate steps', which `166→168` contradicts on its own."
      - path: ".planning/milestones/v0.6.0-MILESTONE-AUDIT.md"
        issue: "Absent. `MILESTONES.md:25` names it as the audit line (`**Audit:** …v0.6.0-MILESTONE-AUDIT.md`) and nothing else in `.planning/` mentions it; every prior milestone has one (`v0.1.0`…`v0.5.0-MILESTONE-AUDIT.md`) and v0.5.0's MILESTONES entry quotes its status. A stranger following this line finds no file."
    missing:
      - "`MILESTONES.md:20`'s figure corrected to the registry's own movement (`gates 162→168 lines 439→491`), or the range narrowed and named ('phases 27 and 29 moved …') so it is not read as the milestone's."
      - "The audit line made true: either `.planning/milestones/v0.6.0-MILESTONE-AUDIT.md` produced, or the line marked as owed (the way §4 of the close marks what it does not carry)."
advisory:
  - finding: "`.planning/ROADMAP.md`'s per-plan checklist still reads `- [ ] 29-03-PLAN.md` (line 480) while the phase row (line 140) and the phase table (line 649) say complete 3/3."
    category: other
    reason: "A one-character inconsistency in a record this close edited; the authoritative phase row is correct. Unchanged by the gap-closure round."
    evidence_status: "none provided"
  - finding: "The close's append-only control for `RELEASE-OPS.md` is `git diff -U0 -- … | grep -c '^-[^-]'` → 0, which also passes on a file that was never touched."
    category: other
    reason: "The shape is still vacuous — 0 deletions cannot distinguish 'appended only' from 'not touched at all'. In this instance it is no longer vacuous in fact: `38fbf783` adds 15 lines and deletes 0, and `(i.4)` is byte-unchanged. The control would be sound paired with an insertion count (`grep -c '^+[^+]'` → 12 non-blank additions here)."
    evidence_status: "none provided"
---

# Phase 29: Count, Defer, and Make the Retarget Table a Lookup — Verification Report

**Phase Goal:** Count and name every field this tree cannot measure, replace the hand-written retarget
table with a lookup generated from the ledger, and close the milestone in a state a stranger can check.
**Verified:** 2026-11-29T23:46:44Z (tree `38fbf783`)
**Status:** gaps_found
**Re-verification:** Yes — after gap closure (previous: 13/16, `gaps_found`)

**Method (this round).** Only the three recorded gaps were re-measured. No `tools/gate.sh`,
`dash tools/gate.sh` or `tools/gate-linux.sh` was re-run, and the other thirteen truths were not
re-audited — they stand on the evidence recorded in the first report and are carried here unchanged.
The new work is: the closing-tree container log read line by line and `cmp`-ed against both
`build/gate-linux.log` and the start-commit copy; the three docker probes re-run; the three records read
and their figures recomputed against the committed files and the registry at the milestone's opening
commit; the fingerprint verb re-run.

*Clock note:* this round's measured clock (`date -u` → `2026-11-29T23:46:44Z`) reads **earlier** than the
first report's `verified:` stamp (`23:55:00Z`), which was therefore not taken from the host clock. The
ordering that matters is by commit, not by stamp: the gap-closure commit is `38fbf783`
(23:43:55Z) and the closing-tree log copy is `23:37:29Z`, both before this round's clock.

## Gaps Closed (this round)

| # | Gap | What was measured | Verdict |
|---|-----|-------------------|---------|
| 1 | Closing-tree container evidence (truth 4) | `/tmp/ivs-gate-linux-20261129T233729Z.log` exists — 661 lines, 34,199 bytes — and prints `gate: PASS steps=38/38 controls=420/420`, `gates=168 lines=491` (twice), `tracked=3301 files=3301` (= `git ls-files \| wc -l`), one `^gate: PASS`, zero `^-- FAIL`; `cmp` against `build/gate-linux.log` (now also 34,199 bytes) is silent; against the start-commit copy it differs in exactly `tracked 3298→3301`, `files 3298→3301`, `lines 490→491` | ✅ CLOSED |
| 2 | The three records (truth 10) | `38fbf783` (+330/−0) writes all three. `(i.5)` at `RELEASE-OPS.md:280` with the recomputed line and the six→eight correction (pin file: 7 `hygiene-history-home-path` + 1 `hygiene-message-home-path` = **8**); append-only control 0 deletions, 15 insertions, `(i.4)` untouched; `RETROSPECTIVE.md:209` with worked / inefficient / D-75 / carried; `MILESTONES.md:3` above v0.5.0 with four phase verdicts, `measured=29 of 48` + `unmeasured=0`, audit and release lines | ⚠️ PARTLY CLOSED — the sections are there; `MILESTONES.md:20`'s registry figure is wrong and its audit pointer is dangling |
| 3 | The leftover `ivs-gate-linux` volume (truth 14) | `docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'` and `docker volume ls --filter name=ivs-` each print their header row and **no data row** | ✅ CLOSED |

**On the container log's last line.** The brief for this round expected the log to end
`gate-linux: exit 0`. It ends with the gate's own `gate: PASS steps=38/38 controls=420/420 …` line, and
that is by construction, not a missing result: `tools/gate-linux.sh:75` redirects only the `docker` run
into `$log` (`> "$log" 2>&1`), and line 82 prints `gate-linux: exit <status> (log …)` to the **wrapper's
stdout**, which no copy of the log can contain. No `ivs-gate-linux-*.log` in `/tmp` carries an
`exit 0` line, including the start-commit copy the first report accepted. The exit status is therefore
not in the evidence file; what is observable is the gate's terminal `PASS` with zero `-- FAIL`, and the
inner script's last command is `sh tools/gate.sh`, so the container's status is the gate's. Recorded as
an evidence-precision note, not as a gap.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | `deferred-named=19` names every field this tree cannot measure, each with its missing mechanism and reversal condition; `deferred=0` prints unchanged beside it (SC1, superseded equality) | ✓ VERIFIED | Ledger recomputed: 48 rows, `reason` 13 `policy-refused` / 35 `none`, `applies` 6 `generator-unread` / 42 `generator-read` → **19 non-measurable** = 13 + 5 `inert-gated` + 1 `inert-adjudicated`; `data/expected/profile-deferred.ids` has 19 data rows with that exact tally, every row's 4th cell a key in `profile-reversals.ids` (0 unresolved); class pin's `13+5+1=19` agrees; pass line reads `… measurable=29 deferred=0 deferred-named=19 lookup-rows=48 …` |
| 2 | `lookup-rows=48` is printed from the file the lookup reads, and a field with no measured dependents reads `none-measured`, never a blank (SC2, W23) | ✓ VERIFIED | `awk '!/^#/ && NF' data/expected/profile-retarget.ids \| wc -l` → **48**; 19 rows read `none-measured` and those 19 are exactly the deferred set (0 measurable rows read it, 0 deferred rows carry a dependent id); per-run line `-- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3` |
| 3 | The lookup is generated from the ledger and pinned; both refusal directions are reachable (W18, W19, C7) | ✓ VERIFIED | Regenerated with the real generator (`-DOUT`, classes derived from the kind's own `field=<id> class=<word>` output): all four files **byte-identical** to the committed pins (`cmp`); 10 selftest cases present in `profile-selftests.ids` including `retarget-stale-missing` (no lookup row) and `retarget-extra` (no ledger row), and the run prints `profile-selftest=57/57`, so every case fired and passed; `retarget-live` is the liveness case |
| 4 | The container gate ran with its log copied first, or a visible `not run: <reason>` — never a pass (SC3, W16, lesson 18) | ✓ VERIFIED | **Re-measured.** `/tmp/ivs-gate-linux-20261129T233729Z.log`: 661 lines, 34,199 bytes, mtime 23:32:57Z (the copy is stamped 23:37:29Z, after a `gate-time total=582` run), one `^gate: PASS steps=38/38 controls=420/420`, zero `^-- FAIL`, `gates=168 lines=491` on both the `important-gates` step line and the pass line, `tracked=3301 files=3301` = this tree's `git ls-files \| wc -l`. `cmp` against `build/gate-linux.log` (34,199 bytes, same mtime) is silent, so §2.1's `cmp` claim resolves again. Against the start-commit copy (`…223355Z.log`) it differs in exactly three tokens — `tracked 3298→3301`, `files 3298→3301`, `lines 490→491` — so it is a later run of this tree, not a copy of the earlier one. Its terminal line is the gate's `PASS`; `gate-linux: exit 0` is wrapper stdout (`gate-linux.sh:82`), outside `$log` by construction (see above) |
| 5 | Both shells end byte-identical under `cmp` after the measured timing lines are normalised (SC4, lesson 33) | ✓ VERIFIED | `/tmp/ivs-gate-sh-close.log` and `/tmp/ivs-gate-dash-close.log`, 34,141 bytes each, one `^gate: PASS`, zero `^-- FAIL`; after stripping `step-time`/`gate-time`/`gate-cpu` both are 660 lines and `cmp` is silent |
| 6 | The stale-text sweep covers every record this milestone touched; every command returns the hit it claims; the appended notes are additions only (SC4) | ✓ VERIFIED | All 14 quoted commands re-run at the swept commit `e685c4e4` return the claimed line — 447, 45, 26, 145, 19, 640, 103, 206, 471, 476, 217, 444, and 9 files / 27 hits (phase 26) and 7 files / 8 hits (phase 27); the inventory is 104 hits / 18 files at the start commit plus the plan's own 26 hits / 2 files = **130 / 20** as stated; 29-02's diff of `ROADMAP.md`/`REQUIREMENTS.md` is **+24/-0** and **+18/-0**, and `equals Phase 26` (2→2) and `equal to Phase 26` (1→1) are unchanged |
| 7 | The release decision is one recomputed line (SC4) | ✓ VERIFIED | `READY, NOT PUBLISHED: blocked by P4`; P4's three facts re-measured: macros `0u/5u/0u` = 0.5.0, `git tag --list` = five tags ending `v0.5.0` (no `v0.6.0`), `CHANGELOG.md` has `[Unreleased]` and `[0.5.0]` and no `[0.6.0]` |
| 8 | The close prints `measured=<n> of 48` and says plainly if the title was not earned (SC5, I14/D-75) | ✓ VERIFIED | `-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run`; the close states `measured=29 of 48` with `unmeasured=0`, `29 + 19 = 48`, and prints the I14 sentence in its D-75 form with the canary's 4.12-vs-1.94 debt row named |
| 9 | `STATE.md`'s Deferred Items table names the milestone and the reason for every records row this milestone did not discharge (SC5, R16, D-74) | ✓ VERIFIED | `grep -c "^|.*the next milestone's records pass" .planning/STATE.md` → **16**; the start commit's copy under the old predicate → **16**; each of the 16 rows keeps its Evidence cell (the reason) and carries the named milestone plus `D-74, R16`; the close lists all 16 by id (G-06, F-06, F-07, F-10, F-11, F-03, F-08, the 20 DSL tokens, WR-02/04/05/06, IN-01…04) and prints `recorded 31` as a different quantity |
| 10 | GUARDRAILS-v0.6 §6's six items are walked in order and the records are reconciled (§6 item 4) | ✗ FAILED | **Re-measured.** All three records now exist in `38fbf783` (+330/−0) and `RELEASE-OPS.md` / `RETROSPECTIVE.md` check out — but `MILESTONES.md`'s new entry does not yet say the right thing: `:20` prints `gates 166→168 lines 459→491` against a committed count file that reads `gates 162 lines 439` at the milestone's opening commit, and `:25` points at a `v0.6.0-MILESTONE-AUDIT.md` that does not exist — see the gap |
| 11 | D-76 is recorded and Phase 28 is restored by an appended roadmap note; `TOOL-14` stays `Deferred`, never `Complete` | ✓ VERIFIED | `PROJECT.md:441` carries D-76 with the measured 1.06 ≤ 4.55, the appended-note form and its reversal evidence; `ROADMAP.md:670` carries the restoration note naming Phase 28 as the next milestone's first phase; `REQUIREMENTS.md:241` reads `| TOOL-14 | 28 | **Deferred** …` with an appended pointer to D-76 |
| 12 | EV-10 flips `Complete` in the same commit as its registry row | ✓ VERIFIED | Commit `0ec95bde` contains both: `-| EV-10 | 29 | Pending |…` → `+| EV-10 | 29 | Complete |…` and `+profile-retarget mutant deferred-reversal EV-10` (the tenth `profile-retarget` data row) |
| 13 | The counts move as claimed: `gates` 167→168, `lines` 481→491, `profile-selftest` 47→57, the eleven toy registries + ten toy count files + the count-stale `EXPECT`, each recomputed | ✓ VERIFIED | Phase start `bdd89407`: `gates 167 lines 481`, `selftests 47`, `EXPECT` = `lines (printed 60, expected 61)`. Now: `gates 168 lines 491`, `selftests 57`, `EXPECT` = `lines (printed 61, expected 62)` — **difference still 1**. Registry walk gives `gates=168 lines=491`; every toy registry recomputes to its own pin (good tree 58/62; the nine others to their own figures); the count-stale control's registry recomputes to 58/61 against the inherited 62 pin, so its defect is unchanged |
| 14 | The tree is clean: one worktree, no stash, no `ivs-` container/image/volume, no temp tree (W15) | ✓ VERIFIED | **Re-measured.** `git worktree list` → one line (`38fbf783 [main]`); `git stash list` → empty; `git status --porcelain` → empty; `docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'` and `docker volume ls --filter name=ivs-` → header row only, no data row. The close's §2.1 removal probe is now true at this tree |
| 15 | I12 holds across the phase: no profile file added, no field, tag, digest, snapshot literal or golden moved | ✓ VERIFIED | `git diff --name-only bdd89407..HEAD -- data/profiles/` → empty; `unknown-fields=48` and `fields=155` unmoved on the pass line; `goldens=29` unmoved |
| 16 | No claim minted; `claims=29 provisional=28` with its condition on the same line | ✓ VERIFIED | `data/claims.json` → 29 claims, 28 provisional; the close prints the pair with `# no phase of v0.6.0 can mint: …`; the gate prints `claims=29 provisional=28` |

**Score:** 15/16 truths verified (0 present-behavior-unverified)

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
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | §6's six items in order | ⚠️ PARTIAL | Order and figures hold; the closing-tree log it names now exists, but the two `§2.4` pointers (:112, :411) still resolve to no section — the figures are reachable only via the log path named at :109 |
| `/tmp/ivs-gate-linux-20261129T233729Z.log` | the closing-tree container run, copied first | ✓ VERIFIED | 661 lines / 34,199 bytes; `gate: PASS steps=38/38 controls=420/420`, `gates=168 lines=491`, `tracked=3301`; `cmp`-silent against `build/gate-linux.log` |
| `.planning/ops/RELEASE-OPS.md` | `(i.5)` appended, `(i.4)` unchanged | ✓ VERIFIED | `### (i.5)` at :280 — the v0.6.0 line recompute plus the six→eight correction; `git diff -U0 13829810..HEAD` → 0 deletions / 15 insertions; `(d)` P2 still says "pinned six" and is deliberately not edited, the correction pointing at the pin file |
| `.planning/RETROSPECTIVE.md` | v0.6.0 entry | ✓ VERIFIED | `## Milestone: v0.6.0 — Every Unknown Measured (closed 2026-11-30)` at :209 with what worked, what was inefficient, the D-75 decision and what is carried forward |
| `.planning/MILESTONES.md` | v0.6.0 shipped entry at top | ⚠️ PARTIAL | `## v0.6.0` at :3 above `## v0.5.0` at :28, with the four phase verdicts, `measured=29 of 48` / `unmeasured=0`, and audit + release lines — but `:20`'s registry movement contradicts the count file and `:25`'s audit path does not exist |

### Key Link Verification

| From | To | Via | Status |
|------|----|-----|--------|
| `data/profile-dependents.json` | `data/expected/profile-retarget.ids` | generator's only input; regeneration byte-equal | ✓ WIRED |
| `data/profiles/predictions/*.json` | `profile-retarget.ids` col 4 | 12 dependent ids across 10 rows; 19 rows `none-measured` | ✓ WIRED |
| `steps/profile.sh` | `profile-retarget-count.ids` | both tokens spliced and compared; `[ -n ]` guards | ✓ WIRED |
| `important-gates.ids` | 11 toy registries + 10 count files + `EXPECT` | `toy-retarget` row present in all 11; all recompute to their pins | ✓ WIRED |
| `REQUIREMENTS.md` EV-10 row | `important-gates.ids` row | same commit `0ec95bde` | ✓ WIRED |
| `ROADMAP.md` restoration note | `REQUIREMENTS.md` TOOL-14 | both say Phase 28 next, TOOL-14 Deferred | ✓ WIRED |
| `MILESTONES.md:20` | `data/expected/important-gates-count.ids` | the quoted `166→168` / `459→491` against the file's `162/439` at `8a3ceb62` | ✗ NOT WIRED (contradicts) |
| `MILESTONES.md:25` | `.planning/milestones/v0.6.0-MILESTONE-AUDIT.md` | `ls` → No such file or directory; named nowhere else in `.planning/` | ✗ NOT WIRED |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `profile-retarget.ids` | rows | `data/profile-dependents.json` + predictions + kind's class words | Yes (regeneration byte-equal) | ✓ FLOWING |
| `profile-deferred.ids` | rows | same ledger, non-measurable subset | Yes (19 = ledger's 19) | ✓ FLOWING |
| pass-line `deferred-named=` | token | `awk` over the committed deferred file | Yes (19) | ✓ FLOWING |
| pass-line `lookup-rows=` | token | `awk` over the committed lookup file | Yes (48) | ✓ FLOWING |
| `MILESTONES.md` registry figures | `gates` / `lines` | quoted, not read from `important-gates-count.ids` | No — `166/459` is a baseline the file does not hold | ⚠️ STATIC |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| The profile step is green and prints both figures adjacent | `sh tools/check/steps/profile.sh` (temp `FILELIST`) | exit 0; `deferred=0 deferred-named=19 lookup-rows=48`; `profile-selftest=57/57`; `measured=29 unmeasured=0`; zero `-- FAIL` | ✓ PASS |
| The lookup regenerates from the ledger | `cmake … -DOUT=$T/gen -P tools/check/profile-retarget.cmake` then `cmp` ×4 | all four byte-identical | ✓ PASS |
| Registry recomputes to its pin | the header's `awk` over `important-gates.ids` | `gates=168 lines=491` | ✓ PASS |
| Selftest inventory holds 57 cases incl. the ten new | `awk '!/^#/ && NF' data/expected/profile-selftests.ids \| wc -l` | 57; all ten retarget/deferred names present | ✓ PASS |
| Sweep commands return their hits | the 14 commands, at `e685c4e4` | every line matched the row | ✓ PASS |
| Shell logs identical after normalisation | `cmp` on the two 660-line normalised logs | silent | ✓ PASS |
| Closing-tree container log is this tree's | `grep -o 'gate: PASS steps=[0-9/]* controls=[0-9/]*'`, `grep -o 'gates=[0-9]* lines=[0-9]*'`, `cmp build/gate-linux.log …`, diff against `…223355Z.log` | `38/38`, `420/420`, `168`, `491`; `cmp` silent; three-token diff (`3298→3301`, `490→491`) | ✓ PASS |
| Clean state | the three `docker … --filter name=ivs-` / `reference='ivs-*'` probes | header row only, no data row (all three) | ✓ PASS |
| `(i.5)` is an append | `git diff -U0 13829810..HEAD -- .planning/ops/RELEASE-OPS.md \| grep -c '^-[^-]'` | `0` (and 15 insertions, so the file was touched) | ✓ PASS |
| P2's "eight" | `grep -v '^#' data/expected/hygiene-history-pinned.ids \| wc -l` and a per-token tally | `8` = 7 `hygiene-history-home-path` + 1 `hygiene-message-home-path` | ✓ PASS |
| The milestone's registry movement | `git show 8a3ceb62:data/expected/important-gates-count.ids \| tail -2` vs `data/expected/important-gates-count.ids` | `gates 162 lines 439` → `gates 168 lines 491` | ✗ FAIL — `MILESTONES.md:20` says `166→168 / 459→491` |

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
| `.planning/MILESTONES.md` | 20 | `gates 166→168 lines 459→491` vs the count file's `162/439 → 168/491` | 🛑 Blocker | the milestone log's own recompute is wrong, in the same bullet as "Zero new gate steps" |
| `.planning/MILESTONES.md` | 25 | audit line names `v0.6.0-MILESTONE-AUDIT.md`, which does not exist | ⚠️ Warning | a stranger following the line finds no file; every prior milestone has one |
| `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | 112, 411 | dangling cross-reference `§2.4` (headings stop at §2.3) | ⚠️ Warning | downgraded from Blocker: the figures are now reachable through the log path named at :109, but the pointer itself is still stale |
| `.planning/phases/29-…/29-03-SUMMARY.md` | `actuals` | `tokens: 0`, `commits: 0` | ⚠️ Warning | unmeasured telemetry; `key-files.modified` is now truthful (all nine files are modified, three of them by `38fbf783`) |
| `.planning/RETROSPECTIVE.md` | 234 | "hit the 30-minute tool ceiling **three** times (27-02, 27-04, 29-01, 29-03)" | ℹ️ Info | four ids listed under the word "three" |
| `.planning/ROADMAP.md` | 480 | `- [ ] 29-03-PLAN.md` while the phase row says complete | ℹ️ Info | one-character inconsistency |

Resolved this round: `docker volume ivs-gate-linux` (gone — no data row on all three probes);
`build/gate-linux.log` (now the full 34,199-byte run, `cmp`-silent with the `/tmp` copy).

No `TBD`/`FIXME`/`XXX` marker, no stub return, no hardcoded-empty render in the phase's own code:
`grep -nE 'TBD|FIXME|XXX' tools/check/profile-retarget.cmake tools/check/steps/profile.sh` is empty.

### Human Verification Required

None. Every truth above was discharged or failed by a command; the one remaining failure is an
observable contradiction between two committed files, not a subjective quality.

### Gaps Summary

Two of the three recorded gaps are closed by measurement: the closing-tree container run now exists as a
real file that differs from the start-commit run in exactly the three tokens the append moved
(`tracked/files 3298→3301`, `lines 490→491`), and the clean-state limbs are clean (no `ivs-` container,
image or volume; one worktree; no stash; empty porcelain). The three records the close owed were written
in `38fbf783`, and two of them — `(i.5)` with its six→eight correction against an eight-row pin file, and
the retrospective — check out line by line.

One gap stays open, and it is small but it is the phase goal's own clause. The milestone log's new entry
carries a registry movement (`gates 166→168 lines 459→491`) that the committed count file contradicts at
the low end: the registry read `gates 162 lines 439` when v0.6.0 opened (`8a3ceb62`, the same at the
v0.5.0 close) and reads `gates 168 lines 491` now, so the movement is **162→168 / 439→491** — `166/459`
is the phase-26-exit baseline, which makes the sentence describe phases 27+29 while reading as the
milestone's, and it contradicts its own "Zero new gate steps" clause. The same entry's audit line names
`.planning/milestones/v0.6.0-MILESTONE-AUDIT.md`, which does not exist and is mentioned nowhere else.

Both fixes are record edits, not code: correct the figure from the file (or name the narrower range), and
either produce the milestone audit or mark the line as owed. No implementation file needs to change; the
fingerprint is unchanged from the first report.

---

_Verified: 2026-11-29T23:46:44Z (re-verification of the three recorded gaps; tree `38fbf783`)_
_Verifier: Claude (gsd-verifier)_
