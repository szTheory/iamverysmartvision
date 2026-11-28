---
phase: 24-route-witness-and-close
verified: 2026-11-28T21:50:35Z
status: passed
score: 15/15 must-haves verified
close_commit: 48cfa622eabc6a0d045e7870fdb240f44291e3d8
covered_files: [".planning/REQUIREMENTS.md", ".planning/milestones/v0.5.0-MILESTONE-CLOSE.md", ".planning/ops/RELEASE-OPS.md", ".planning/phases/24-route-witness-and-close/24-01-PLAN.md", ".planning/phases/24-route-witness-and-close/24-01-SUMMARY.md", ".planning/phases/24-route-witness-and-close/24-02-PLAN.md", ".planning/phases/24-route-witness-and-close/24-02-SUMMARY.md", ".planning/phases/24-route-witness-and-close/24-03-PLAN.md", ".planning/phases/24-route-witness-and-close/24-03-SUMMARY.md", "CHANGELOG.md", "core/include/ivs/ivs.h", "data/discrepancies.json", "data/expected/hygiene-selftests.ids", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/pkg-consumer.golden", "data/expected/root-paths.ids", "docs/handoffs.md", "docs/owner-images.md", "docs/packaging.md", "docs/running.md", "tests/installed-consumer/CMakeLists.txt", "tests/machine/machine_create.c", "tools/gate-linux.sh", "tools/hygiene.sh", "tools/present/present.c"]
covered_digest: "v4:sha256:0e8cf11f352b2d4352b8c357d0952896e453b00424df83ce29b571b82559df88"
behavior_unverified: 0
overrides_applied: 0
deferred: # Correctly deferred by a frozen procedure, not a gap. See "Deferred Items".
  - truth: "The phase's own push row is recorded as an `event=push` row in `.planning/ci-runs.tsv`"
    addressed_in: "the orchestrator's first commit after the push (GUARDRAILS-v0.5 §7 item 8; D24-14, D24-20, lesson 30)"
    evidence: "GUARDRAILS-v0.5 §7 item 8: 'The close rows go in one records PR; its merge push row is v0.6.0's opening row, deferred by exactly one commit and named'. The executor was forbidden to push, so a row written at the close commit would be a prediction, not a record."
findings:
  - id: F-24-V1
    severity: warning
    what: "The green container gate ran at 18359769, six commits before the close commit; at the close tree the container/macOS token delta is nine tokens, not the four the record names."
  - id: F-24-V2
    severity: info
    what: "The close record's `claims=29` sweep count reads 16; at the close commit the same grep prints 17, the extra hit being this phase's own conditioned (i.4) line."
  - id: F-24-V3
    severity: info
    what: "24-01-SUMMARY pairs a `grep -c` line count (13) with an occurrence count (19) as if both were `grep -c` outputs; the line count is 13 before and after."
  - id: F-24-V4
    severity: info
    what: "`git status --porcelain` is not empty at verification time: two `.planning/` bookkeeping files were written by the orchestrator after the close commit."
  - id: F-24-V5
    severity: info
    what: "`EV-09`'s checklist box in REQUIREMENTS.md is left `- [ ]` while the coverage table reads `Complete`; `TOOL-10` carries the same pre-existing shape."
---

# Phase 24: Route, Witness and Close Verification Report

**Phase Goal:** The milestone closes on a state a stranger can check: the Ubuntu container gate has
actually run with its log copied first, a clean-state limb can see the special paths `git status`
cannot, the packet and ledger are reconciled for the exit taken, and the release decision is one
recomputed line.
**Verified:** 2026-11-28T21:50:35Z
**Close commit:** `48cfa622eabc6a0d045e7870fdb240f44291e3d8`
**Status:** passed
**Re-verification:** No — initial verification

## Method

Every figure in this report was produced by this verification run, at `48cfa622`, from the tree
itself. Nothing is quoted from a SUMMARY. The two commands the whole report rests on:

```
$ sh tools/gate.sh > /tmp/verify24-gate.log 2>&1   ->  gate-rc=0, gate-time total=185
gate: PASS steps=38/38 controls=418/418 ... claims=29 provisional=28 handoffs=9 ... rights-pinned=4/4 ...
  goldens=29 ... exit-negative=6/6 ... pending-resolvers=20 open=101 discrepancies=110 ...
  hygiene-selftest=3/3 ... prefix-files=11 ... ledger-freeze=9/9 ... admissible=2 ... prints-rule=0 ...
  refs-verified=3/4 ... gates=162 lines=439 ... ci-runs=121 ... tracked=3078
$ grep -cE '^-- [a-z0-9-]+ FAIL' /tmp/verify24-gate.log   ->  0
```

One full gate run, once, at the close commit. The zero is over *step* failures; the log's two
`-- FAIL` strings are inside `runner-selftest proof` lines (the negative controls that prove the
runner's judge can fail), and no line beginning `-- <step> FAIL` exists.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence (produced by this run) |
|---|-------|--------|--------------------------------|
| 1 | The Ubuntu container gate ran under the `ivs-gate-linux` naming, its log was copied first, and the copied log carries `gate: PASS` / `steps=38/38` / `gate-linux: exit 0` with zero step-FAIL lines | ✓ VERIFIED | `build/gate-linux.log` (560 lines, 24 631 bytes) is **byte-identical** to the cited first copy `/tmp/gate-linux.24-01b.log` (`diff` silent); `grep -cE '^-- [a-z0-9-]+ FAIL'` → 0; banner `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`; `tools/gate-linux.sh:32-34` defaults `name`/`volume` to `ivs-gate-linux` |
| 2 | The container↔macOS token comparison is recorded and adjudicated, never claimed as byte-for-byte equality | ✓ VERIFIED | Re-derived at HEAD against my own macOS run: **four platform tokens** at the run's commit (`archive`, `cc`, `core-imports`, `refs-verified`) and **nine at the close tree** (plus `files`, `gates`, `hygiene-files`, `lines`, `tracked`, all tree drift). Adjudication in "Criterion 1" below |
| 3 | The `ivs-*` container, image and volume are all gone now | ✓ VERIFIED | `docker ps -a --format '{{.Names}}' \| grep -i ivs-` → rc 1 (no match); `docker images … \| grep -i ivs-` → rc 1; `docker volume ls … \| grep -i ivs-` → rc 1 |
| 4 | The clean-state limb lives inside the existing `hygiene` step, counts named paths from an ids file, and opens none of them | ✓ VERIFIED | `tools/hygiene.sh:178` `rpids=$root/data/expected/root-paths.ids`; `root_path_findings()` uses `[ -L ]`, `[ -p ]`, `[ -S ]`, `[ -b ]`, `[ -c ]`, `[ -f ]` and `git ls-files --error-unmatch` — no `cat`, no read, no walk. `steps` stays 38 (`ls tools/check/steps/*.sh \| wc -l`) |
| 5 | The limb fires on a planted FIFO for its own stated reason, and both specificity limbs hold | ✓ VERIFIED | My own end-to-end proof: `mkfifo fifo.in` + 2-byte `two.bin` → `-- FAIL hygiene-special-path: fifo.in` and `-- FAIL hygiene-root-leftover: two.bin`, rc 1; `git status --porcelain` showed **0** hits for both. Selftest arms `hygiene-tracked-quiet` (tracked regular file at the same name must be silent) and `hygiene-root-leftover` (liveness guard) |
| 6 | The limb passes on the cleaned tree and `fifo.in`, `fifo.out`, `two.bin` are gone | ✓ VERIFIED | Baseline `rc=0` / `-- hygiene pass mode=tree hygiene-files=3078 hygiene-selftest=3/3`; planted `rc=1`; re-run after cleanup `rc=0` and `hygiene-selftest=3/3`; `[ -e ]` for each of the three → gone |
| 7 | The six retired resolvers are still `open` with one appended dated pointer each, and `exit-negative=6/6` | ✓ VERIFIED | `python3` over `data/discrepancies.json`: `C7 C81 C86 C96 C97 C98` all `status: open`, `resolver` starting `pending:`, each ending `… keeps its open status.`; `grep -o -F 'the packet D10-VID-08 … only recorded resolver'` → 6. Step prints `exit-negative=6/6 exit-negative-derived=110/20/101` |
| 8 | `docs/stic/reference-notes.md` is byte-unchanged against its pin; `ledger-freeze=9/9`; `handoffs=9` | ✓ VERIFIED | `shasum -a 256 docs/stic/reference-notes.md` = `2a7ad2c4…05c476`, equal to `data/expected/source-ledger-freeze.ids:39`; `git diff --name-only 4f2bde39 HEAD -- docs/stic/` → empty; `ledger-freeze=9/9`, `handoffs=9` on the run's line |
| 9 | Every falsified sentence is corrected inline **and** by an appended amendment; the two no-ops are recorded, not invented | ✓ VERIFIED | 4 amendment headings (`A-24-01`…`A-24-04`); over the inline region (`sed -n '1,/^## Appended amendment/p'`) the three falsified clauses count **0/0/0**; page-wide each counts 1, inside its own "What was believed" quotation. `grep -rn 'only way' docs/` → rc 1 (the `docs/runner.md` sentence does not exist in any commit touching `docs/`); `grep -x -F 'SKIPPED owner-run: no operator images (D11)'` → 1 in `docs/handoffs.md`, 1 in `tools/owner-run.sh:45` |
| 10 | The cost window is recomputed with its run ids and one checkpoint word per phase | ✓ VERIFIED | Last five rows of `.planning/ci-runs.tsv` (121 data rows): `cpu_s` 530,368,388,369,589 → **388**; `build_s` 49,35,37,35,52 → **37**; `gate_s` 154,115,117,115,172 → **117**; run ids `45850438592 45850984597 45965306684 46025270573 46025721444`. Two checkpoint lines in `STATE.md` (`Phase 23`, `Phase 24`), each ending in exactly one vocabulary word, both `discharged-within-allowance` |
| 11 | `RELEASE-OPS.md` (i.4) is appended and (i.2) is byte-unchanged | ✓ VERIFIED | (i.2) section sha256 `6a9f428585ed4045…3fb416` **identical** at `7de03475` and at HEAD; exactly one `### (i.4)` heading; `git diff 7de03475 HEAD -- .planning/ops/RELEASE-OPS.md \| grep -c '^-[^-]'` → **0** |
| 12 | The version `0.5.0` is in every artifact that pins it, and `pkg-install` is green | ✓ VERIFIED | `ivs.h:24` MINOR `5u`; `machine_create.c:800` asserts `5u`; `find_package(ivs 0.5 …)`; `pkg-consumer.golden:30` `version package=0.5.0 … api=0x000500`; `CHANGELOG.md:10` `## [0.5.0]`; `docs/packaging.md:79`; `docs/running.md:28-29`. Step prints `pkg-install pass prefix-files=11 … cxx-link=ok pkg-selftest=22/22`. No `0.4.0` remains except history and one illustrative tag-shape example |
| 13 | The close record carries the nine sections of `GUARDRAILS-v0.5` §7 and the four dispositions | ✓ VERIFIED | `grep -cE '^## [0-9]+\. '` → **9**, and the nine titles match §7's list verbatim; §4 carries (a) Exit B + closed nine-candidate list, (b) Phase 23 not dropped, (c) the six rows still `open` with an appended pointer, (d) `handoffs=9` and no claim citing one |
| 14 | The milestone invariants hold at the close commit | ✓ VERIFIED | Re-derived from files *and* from the run: `steps=38`, `faults=238` (238/238), `goldens=29`, `prefix-files=11`, `handoffs=9`, `rights-pinned=4/4`, `claims=29`, `provisional=28`, `discrepancies=110`, `pending-resolvers=20`, `open=101`, `exit-negative=6/6`, `ledger-freeze=9/9` |
| 15 | The tree is on Exit B in its one literal form | ✓ VERIFIED | `admissible=2` and `prints-rule=0` printed by the `sources` step in my run; the em-dash literal `exit B — the list is closed, nothing was decided` in `PROJECT.md`, `ROADMAP.md`, `GUARDRAILS-v0.5.md`, `RELEASE-OPS.md`, the close record and the pinned `reference-notes.md`; the hyphen spelling appears **only** inside two greps in `24-03-PLAN.md` and one warning in `24-RESEARCH.md` |

**Score:** 15/15 truths verified (0 present-but-behavior-unverified).

## Criterion 1 — the token comparison, adjudicated

**What differs, and what each token means.** I ran the macOS gate at the close commit and split both
summary lines into `key=value` tokens. The delta is **18 delta-lines over 9 distinct tokens**:

| Token | macOS | container | Produced by | Green in both? | Meaning |
|---|---|---|---|---|---|
| `cc` | `AppleClang` | `GNU` | `c-build` | yes | the compiler family — differs by construction, and the reason the plan's own reasoning called byte-for-byte unsatisfiable |
| `archive` | `members` | `sha256` | `pkg-install` | yes | which archive check the host can run; the container has the tools for a digest, macOS lists members |
| `core-imports` | `7` | `5` | `c-purity` | yes | the count of headers the core may import; platform header sets differ |
| `refs-verified` | `3/4` | `0/4` | `sources` | yes | how many source references the step could verify — **still unexplained**, carried as debt by both 24-01 and close-record §8 |
| `files` | `3078` | `3076` | `integrity` | yes | tree drift: two files added after the run |
| `hygiene-files` | `3078` | `3076` | `hygiene` | yes | same drift |
| `tracked` | `3078` | `3076` | `files` | yes | same drift |
| `gates` | `162` | `161` | `important-gates` | yes | the `EV-09` registry row landed **after** the container run |
| `lines` | `439` | `438` | `important-gates` | yes | same row |

**Is the four-token comparison honest?** Yes, for the commit it names, and the record says which
commit that is. `18359769` is the container run's tree; at that tree the delta really is those four
tokens, and all four sit on steps that PASS in both environments. Nothing was widened after the
delta printed, and the one token the record cannot explain (`refs-verified`) is named as unexplained
rather than absorbed into an allowlist. That is the opposite of hiding a divergence.

**Does it hide a real divergence?** It hides nothing, but it under-states the delta *at the close
commit*: five more tokens moved because six commits landed after the run (the `EV-09` registry row,
its count, the ten toy counts, the two toy requirement records, the one `EXPECT`, and two added
planning docs). The close record explains `gates` and `lines` explicitly; it does not name
`tracked`/`files`/`hygiene-files` (3076 → 3078). Recorded as **F-24-V1**.

**Does the recorded outcome meet the criterion's intent?** The criterion's intent is that a stranger
can see the container gate really ran, that its result is comparable to the macOS gate's, and that
every difference is visible and named rather than buried under a `pass`. That is met: the log exists
and is byte-identical to the copy taken first, the run exited 0 with 38/38 steps and no failure, the
four platform deltas are named with the step each sits on, one is corroborated by an independent
Nov 12 container line, the unexplained one is carried as debt, and the three `ivs-*` resources are
provably gone. **The literal clause "byte for byte" is not met and cannot be met** — `cc=GNU` versus
`cc=AppleClang` is a difference of construction — and the criterion's only alternative branch
(`not run` with the probe's rc and a carried debt row) would be a **false record** here, because the
run happened and passed. The phase took the only honest option: it ran the gate, kept the log, and
published the delta. **Adjudication: the intent is met; the literal wording is unsatisfiable and is
superseded by the recorded, named nine-token delta.**

**What a strict reader is owed.** EV-09 says the gate ran "on this tree". It ran on `18359769`; at
`48cfa622` the compiled delta is a version macro (`IVS_API_VERSION_MINOR 4u → 5u`), one assertion
holding it, one `find_package` pin and one golden line — nothing structural, and the macOS gate at
HEAD is green in all 38 steps including `pkg-install` (`pkg-selftest=22/22`), `release-assets`
(`release-selftest=14/14`) and `important-gates` (`gates=162 lines=439`). If the owner reads "on this
tree" as the close commit, the remedy is one container re-run at `48cfa622` (or at whatever commit
is pushed) with its log copied first, and a dated line appended to close-record §1 — not a
correction of any figure recorded so far.

## Deferred Items

| # | Item | Addressed in | Evidence |
|---|------|-------------|----------|
| 1 | The phase's own `event=push` row in `.planning/ci-runs.tsv` | the orchestrator's first commit after the push | `GUARDRAILS-v0.5` §7 item 8: "its merge push row is **v0.6.0's opening row, deferred by exactly one commit and named** (lesson 30)"; D24-14 and D24-20 say the row is written after the push from the run's own id. The executor was forbidden to push, so `ci-runs=121` and the ledger's last row is `2026-11-27` — a row written now would be a prediction |

**Not a gap: a correctly deferred item, and here is exactly what closes it.**

1. Push the close rows commit(s) to `main` upstream.
2. Wait for the hosted run to complete, then append one row to `.planning/ci-runs.tsv` from that
   run's own id: `date`, `run_id`, `sha`, `event=push`, `conclusion`, and the seven measured columns.
3. Recompute the last-five window by the same arithmetic (`tail -5`, sort each column, third of
   five) and re-derive Phase 24's checkpoint word: `reprice` if the median moved more than 0.365
   with the token line otherwise unmoved; `lever-required` if a line overran by more than 25 percent
   or the cumulative charge crossed the 21 hosted cpu-s allowance; otherwise
   `discharged-within-allowance` again.
4. Append a dated line to close-record §1 saying `ci-runs` is now 122 and naming the word.
5. `ci-log` then prints `ci-runs=122` and the count file that names it must move in the same commit.

Until step 2 lands, the phase is closable as a **record** (every criterion is verifiable at
`48cfa622`) but the milestone is not shippable, which close-record §9 already states as
`READY, NOT PUBLISHED: blocked by P1`. That is the correct posture, not a gap: a phase cannot record
its own push from inside an executor that is forbidden to push.

## Required Artifacts

No plan declares `must_haves.artifacts` (`verify.artifacts` returns `total: 0` for all three plans,
exit 66 `NO_INPUT`), so there is no artifact inventory to score. The deliverables were checked
directly instead:

| Path | Expected | Status | Details |
|---|---|---|---|
| `tools/gate-linux.sh` | names container, image and volume `ivs-gate-linux`; refuses a taken name; removes the volume on every exit path | ✓ VERIFIED | defaults at `:32-34`; in-use refusal `:52`; `trap … volume rm`; `sh -n` clean |
| `build/gate-linux.log` | the container run's preserved log | ✓ VERIFIED | 560 lines, `gate: PASS steps=38/38`, `gate-linux: exit 0`; byte-identical to `/tmp/gate-linux.24-01b.log` |
| `tools/hygiene.sh` | the limb, the two rules, the in-step selftest | ✓ VERIFIED | `root_path_findings()`, three arms, both-directions inventory comparison |
| `data/expected/root-paths.ids` | the named-path inventory | ✓ VERIFIED | 3 paths, comments explain why it is the whole bound |
| `data/expected/hygiene-selftests.ids` | the three selftest rows | ✓ VERIFIED | 3 non-comment lines; `hygiene-selftest=3/3` |
| `data/discrepancies.json` | six rows `open` with one appended pointer | ✓ VERIFIED | 110 rows, 101 open, 20 pending; six pointer sentences |
| `docs/handoffs.md`, `docs/owner-images.md`, `docs/packaging.md` | inline correction + appended amendment | ✓ VERIFIED | 4 amendments, inline region clean |
| `docs/runner.md` | unedited; the sentence does not exist | ✓ VERIFIED | `git diff 7de03475 HEAD -- docs/runner.md` empty; `grep -rn 'only way' docs/` rc 1 |
| `.planning/ops/RELEASE-OPS.md` | (i.4) appended, (i.2) untouched | ✓ VERIFIED | (i.2) sha identical; 0 removed lines |
| `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md` | nine sections, four dispositions | ✓ VERIFIED | 9 `## N.` headings matching §7's titles |
| `data/expected/important-gates.ids` + `-count.ids` | one `EV-09` row, count recomputed | ✓ VERIFIED | `hygiene mutant hygiene-special-path EV-09`; `gates 162` / `lines 439`; step agrees |
| eleven toy registries, ten toy counts, one `EXPECT` | recomputed per tree | ✓ VERIFIED | 11 registries / 10 counts found; `_good` 54/58, `bad-req-phase5` 54/59, `bad-req-phase6` 54/59, `req-uncovered-phase5` 54/57, `req-uncovered-phase6` 53/57, `req-uncovered-phase7` 53/57, `uncovered-gate` 54/57, `unknown-id-phase5` 54/59, `unknown-id-phase6` 54/59, `unknown-id` 54/59; `EXPECT` = `lines (printed 57, expected 58)`; `controls=418/418` with `control ok important-gates-count-stale` |

## Key Link Verification

`verify.key-links` reports 1/9 verified. That verb tests whether the `from` file's text contains the
`to` path, which is the wrong test for a data→code or prose→record relationship. Each link was
checked by reading the code instead:

| From | To | Via | Verdict | Evidence |
|---|---|---|---|---|
| `tools/gate-linux.sh` | `24-01-SUMMARY.md` | the script writes its `log=` path; the copy and the token lines are recorded | ✓ WIRED | log present and byte-identical to the cited first copy; SUMMARY carries the `gate: PASS steps=38/38` line (5 occurrences) and `gate-linux: exit 0` |
| `24-01-SUMMARY.md` | `MILESTONE-CLOSE.md` | §1 cites the run's sha and token line | ✓ WIRED | close record §1 names `18359769`, the container line and the three empty-list proofs |
| `data/expected/root-paths.ids` | `tools/hygiene.sh` | the only bound on the read | ✓ WIRED | `tools/hygiene.sh:178` reads exactly that path |
| `data/expected/hygiene-selftests.ids` | `tools/check/steps/important-gates.sh` | the sixth entry in the six-inventory loop | ✓ WIRED | `tools/check/steps/important-gates.sh:222-224` |
| `tools/hygiene.sh` | `tools/check/controls/_good/tree/` | the toy tree must carry both inventories | ✓ WIRED | both files present in `_good/tree/data/expected/`; 20 hygiene controls green in `controls=418/418` |
| `data/discrepancies.json` | `tools/check/exit-negative.cmake` | re-derives the three counts and the six rows | ✓ WIRED | `exit-negative.cmake:52` `set(RECORD "data/discrepancies.json")`; step prints `exit-negative-derived=110/20/101` |
| `.planning/ops/RELEASE-OPS.md` | `tools/present/` | four recomputed rows | ✓ WIRED | the verb agrees; `git ls-files tools/present/` = 4 files |
| `data/expected/important-gates.ids` | `.planning/REQUIREMENTS.md` | the step derives its accepted set from the `Complete` rows | ✓ WIRED | `tools/check/steps/important-gates.sh:176` |
| `MILESTONE-CLOSE.md` | `24-01-SUMMARY.md` | §1 cites rather than restates | ✓ WIRED | §1 cites plan 24-01 and the run's sha |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| `hygiene` pass line | `hygiene-selftest` | the selftest inventory's line count and the arms that matched, both compared in both directions | yes — an inventory name with no arm is `selftest-missing`, an arm with no name `selftest-dead`, a failing comparison `selftest-broken` | ✓ FLOWING |
| `important-gates` pass line | `gates` / `lines` | `awk` over `important-gates.ids`, compared to `important-gates-count.ids` | yes — the count file is a named expectation, not a literal | ✓ FLOWING |
| `discrepancies` pass line | `discrepancies` / `pending-resolvers` / `open` | `json` parse of `data/discrepancies.json`, re-derived independently by `exit-negative.cmake` | yes — two independent derivations agree at `110/20/101` | ✓ FLOWING |
| `sources` pass line | `admissible` / `prints-rule` | `data/sources/candidates.json` and `data/sources/verdict.json` | yes — `admissible=2`, `prints-rule=0` | ✓ FLOWING |
| cost window | `build_s` / `gate_s` / `cpu_s` medians | `.planning/ci-runs.tsv`, last five data rows | yes — 121 data rows, medians recomputed to 37 / 117 / 388 | ✓ FLOWING |

## Behavioral Spot-Checks

| Behaviour | Command | Result | Status |
|---|---|---|---|
| The whole gate is green at the close commit | `sh tools/gate.sh` | rc 0, `steps=38/38`, `controls=418/418`, 0 step-FAIL lines, `gate-time total=185` | ✓ PASS |
| The clean-state limb is silent on the cleaned tree | `sh tools/hygiene.sh --tree` | rc 0, `hygiene-selftest=3/3` | ✓ PASS |
| The limb fires on a planted FIFO, for its own reason | `mkfifo fifo.in; sh tools/hygiene.sh --tree` | rc 1, `-- FAIL hygiene-special-path: fifo.in` | ✓ PASS |
| The leftover rule fires on a path `git status` cannot see | `printf 'ab' > two.bin; sh tools/hygiene.sh --tree` | rc 1, `-- FAIL hygiene-root-leftover: two.bin`; `git status --porcelain` showed 0 hits | ✓ PASS |
| The step is green again after cleanup | `rm -f fifo.in two.bin; sh tools/hygiene.sh --tree` | rc 0, `hygiene-selftest=3/3` | ✓ PASS |
| The three `ivs-*` resources are gone | three filtered `docker` list commands | each rc 1 (no match) | ✓ PASS |
| The pinned page is byte-unchanged | `shasum -a 256 docs/stic/reference-notes.md` | `2a7ad2c4…05c476`, equal to its pin line | ✓ PASS |
| The version is pinned in every artifact | `git grep 0.5.0` / `0.4.0` | 0.5.0 in all seven pins; no `0.4.0` left outside history and one illustrative tag example | ✓ PASS |

## Probe Execution

Not applicable: `find scripts -path '*/tests/probe-*.sh'` returns nothing, no PLAN or SUMMARY names a
probe, and this phase ships records rather than a pipeline. Step 7c: **SKIPPED (no probes declared)**.

## Requirements Coverage

| Requirement | Source plan | Description | Status | Evidence |
|---|---|---|---|---|
| `EV-09` | 24-01, 24-02, 24-03 | the milestone closes on a state a stranger can check | ✓ SATISFIED | the container run and its log (§1), the limb and its three arms (§2), the six rows and the exit (§3), the sweep (§4), the window, the release line and the close (§5) — each verified above; coverage table flipped `Pending → Complete` in the same commit as the registry row and its eleven toy mirrors |
| `ORACLE-01` / `VID-09` / `TOOL-10` | 21 / 22 / 23 | earlier phases' requirements | no change expected | `important-gates` refuses a `Complete` requirement with no row and a row naming a `Pending` one; `gates=162` with all four requirements `Complete` is the both-directions proof |

**Orphans:** none. `REQUIREMENTS.md` maps exactly four v0.5.0 requirements to four phases, each to one
phase, and all three plans' `requirements:` fields name only `EV-09`.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | `TBD` / `FIXME` / `XXX` / `TODO` / `HACK` / `PLACEHOLDER` across every non-planning file the phase touched | — | **none** — zero hits. The only `XXX` strings in the tree are `XXXXXX` in two `mktemp` templates |
| — | — | empty implementations, hardcoded empty renders, `return []`/`{}`/`null` stubs | — | **none** — this phase ships records and two bounded code limbs; no render path exists |
| `24-01-SUMMARY.md` | Finding 1 | "13 at HEAD, 19 after the six appends" pairs a `grep -c` line count with an occurrence count | ℹ️ Info | F-24-V3: line count is 13 before and after; occurrences 13 → 19. The substantive claim (the plan's `121 → 127` was wrong) is correct |
| close record §5 | the `claims=29` sweep | "prints **16** hits" | ℹ️ Info | F-24-V2: 17 at the close commit; the extra hit is this phase's own conditioned (i.4) line. Every hit is conditioned or dated, so the property holds and only the count is stale |
| tree | `git status --porcelain` | 2 modified files at verification time | ℹ️ Info | F-24-V4: `.planning/ROADMAP.md` and `.planning/state.json`, both written by the orchestrator after the close commit. No phase artifact is uncommitted |
| `.planning/REQUIREMENTS.md` | 70 | `- [ ] **EV-09**` while the coverage table reads `Complete` | ℹ️ Info | F-24-V5: `TOOL-10` carries the identical pre-existing shape; the phase flipped the coverage row, which is what `important-gates` reads |

## Deviations the executor reported — adjudicated on the property

| Reported deviation | Verdict | Evidence |
|---|---|---|
| `grep -c 'Appended'` is 13, not the plan's 121, and "19 after" | **Upheld in substance, mislabelled in wording** | Line count 13 before and after (`grep -c`); occurrences 13 → 19 (`grep -o \| wc -l`). Six pointer sentences, each exactly once (`grep -o -F` → 6). The plan's `121 → 127` was wrong; the replacement figures are right |
| The `claims=29` sweep is 16 hits, not the plan's 11 | **Upheld** | 16 at the time of the sweep, 17 at the close commit, 15–16 of them conditioned in their own sentence or dated. The one unconditional hit (`PROJECT.md:501`) is corrected in the em-dash literal |
| The version bump touches five artifacts, not three (or two) | **Upheld, and necessary** | Five code/golden pins plus two doc pages. `find_package(ivs 0.5)` is required because the package's version file is `SameMinorVersion`; without it `pkg-consumer-configure` fails. `pkg-install` is green at HEAD (`pkg-selftest=22/22`) |
| Task 2's two "falsified phrase is gone" greps are unsatisfiable page-wide | **Upheld — and the right call** | An amendment that records what was believed must quote it. Measured over the inline region the three clauses are 0/0/0; page-wide each is 1, inside its own amendment. Correcting the page while deleting the record of what it said would be the worse defect |
| Task 4's push-row limbs (`rows=122`, `event=push`, `ci-runs=122`) cannot hold at this commit | **Upheld — correctly deferred** | `ci-runs=121`, no `2026-11-28` row, no row naming the close sha, no `v0.5*` tag. `GUARDRAILS-v0.5` §7 item 8 authorises exactly this deferral by exactly one commit. See "Deferred Items" for the five steps that close it |

## Human Verification Required

None. Every criterion of this phase is a record or a tree state that a command settles: the gate
log, three `docker` filters, a `stat`-based limb with its own two specificity controls, a JSON
record's statuses, a `sha256` pin, a five-row median, two `sha256`s of a release section, a version
macro, and nine section headings. Nothing here needs a person's eyes, ears or hands. The two things
this milestone owes a human — a picture and a sound — are `H16-2` handoff rows and are not phase-exit
criteria, and `handoffs=9` is unmoved.

## Gaps Summary

None. All fifteen truths are VERIFIED with evidence this run produced. The three findings that are
not clean passes are all informational and none of them changes a figure the phase claims:

- **F-24-V1 (warning)** — the green container gate is evidence for `18359769`, not for `48cfa622`.
  At the close tree the container/macOS delta is nine tokens, five of them pure tree drift, and the
  close record explains only `gates` and `lines`. The criterion's intent is met; a strict reading of
  EV-09's "on this tree" is satisfied only for the run's own commit, and one container re-run at the
  commit that gets pushed would settle it. This is the one thing this verification could not confirm
  and it is named here rather than smoothed over.
- **F-24-V2 / F-24-V3 (info)** — two counts taken before a later append are stale by one, in the
  project's own "recompute, never quote" sense. Both are correct at the moment they were measured
  and neither falsifies a property.
- **F-24-V4 / F-24-V5 (info)** — the working tree carries two orchestrator bookkeeping files, and
  `EV-09`'s checklist box follows `TOOL-10`'s pre-existing convention.

The milestone's closing posture is honest: close-record §9 says **READY, NOT PUBLISHED: blocked by
P1**, names the push as the orchestrator's next act, and claims no publication. That is the correct
state for a phase whose executor was forbidden to push.

---

_Verified: 2026-11-28T21:50:35Z_
_Verifier: Claude (gsd-verifier)_
