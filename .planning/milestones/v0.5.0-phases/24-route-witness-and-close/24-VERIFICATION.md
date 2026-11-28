---
phase: 24-route-witness-and-close
verified: 2026-11-28T22:25:22Z
status: passed
score: 15/15 must-haves verified
close_commit: 48cfa622eabc6a0d045e7870fdb240f44291e3d8
verified_commit: 43e516a0ed9647da0725d92325d840b1abb11ff9
covered_files: [".planning/REQUIREMENTS.md", ".planning/ci-runs.tsv", ".planning/milestones/v0.5.0-MILESTONE-CLOSE.md", ".planning/ops/RELEASE-OPS.md", ".planning/phases/24-route-witness-and-close/24-01-PLAN.md", ".planning/phases/24-route-witness-and-close/24-01-SUMMARY.md", ".planning/phases/24-route-witness-and-close/24-02-PLAN.md", ".planning/phases/24-route-witness-and-close/24-02-SUMMARY.md", ".planning/phases/24-route-witness-and-close/24-03-PLAN.md", ".planning/phases/24-route-witness-and-close/24-03-SUMMARY.md", "CHANGELOG.md", "core/include/ivs/ivs.h", "data/discrepancies.json", "data/expected/hygiene-selftests.ids", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/pkg-consumer.golden", "data/expected/root-paths.ids", "docs/handoffs.md", "docs/owner-images.md", "docs/packaging.md", "docs/running.md", "tests/installed-consumer/CMakeLists.txt", "tests/machine/machine_create.c", "tools/gate-linux.sh", "tools/hygiene.sh", "tools/present/present.c"]
covered_digest: "v4:sha256:9106a873fa3df7136854b3b8723a373f44d9d8880e4b75c02c586cce88bc2883"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 15/15
  previous_verified: 2026-11-28T21:50:35Z
  gaps_closed:
    - "F-24-V1 — the green container gate is evidence for the pushed tree: re-run at 0d451ff2, the last source-bearing commit"
    - "F-24-V4 — the working tree is clean at HEAD"
  gaps_remaining:
    - "F-24-V2 (info) — the close record's claims sweep count reads 16, the scope prints 17"
    - "F-24-V3 (info) — 24-03-SUMMARY pairs a grep -c line count with an occurrence count"
    - "F-24-V5 (info) — EV-09's checklist box is unchecked while the coverage table reads Complete"
  regressions: []
findings:
  - id: F-24-V1
    severity: closed
    what: "Closed. The container gate was re-run at 0d451ff2 (the last commit carrying source or gate changes) with its log copied first: gate: PASS steps=38/38, gate-linux: exit 0, zero step-FAIL lines, and the three ivs- lists empty afterwards. build/gate-linux.log is byte-identical to the first copy /tmp/gate-linux.close-0d451ff2.log. No source or gate file changes between 0d451ff2 and HEAD, so the run is evidence for the pushed tree; 'on this tree' is discharged."
  - id: F-24-V2
    severity: info
    what: "The close record's claims sweep says 16 hits over its own scope; at HEAD the same scope prints 17, the extra hit being this phase's own conditioned RELEASE-OPS.md (i.4) line. Every hit is conditioned or dated, so the property holds and only the count is stale."
  - id: F-24-V3
    severity: info
    what: "24-03-SUMMARY (not 24-01 as my previous pass attributed it) pairs a grep -c line count (13) with an occurrence count (19). Measured at HEAD: 13 lines, 19 occurrences, 6 pointer sentences. The substantive correction of the plan's 121 is right."
  - id: F-24-V4
    severity: closed
    what: "Closed. git status --porcelain is empty at HEAD; one worktree, no stash, no unmerged branch, no FIFO/socket/device at the root."
  - id: F-24-V5
    severity: info
    what: "EV-09's checklist box in REQUIREMENTS.md is still - [ ] while the coverage table reads Complete; TOOL-10 carries the same pre-existing shape."
  - id: F-24-V6
    severity: warning
    what: "The ledger is not complete: four hosted gate runs are unrecorded — 46026555910 and 46026960695 (the v0.4.0 close PR #47's own pair, deferred by that close and never picked up) and 46195293244 and 46195570451 (this close PR's final gate run and its merge push). The window is therefore arithmetic over an incomplete series. STATE.md's Phase 24 checkpoint line also still prints the pre-row 388/37/117 and 'no hosted row has been added this milestone yet'."
  - id: F-24-V7
    severity: warning
    what: "Close record section 5 says `grep -x -F` prints 1 in the page and 1 in the script. It prints 1 in the page and 0 in the script: tools/owner-run.sh:45 carries the sentence inside `printf '...'` with two leading spaces, so only a non-anchored `grep -F` matches it. My previous pass repeated this output without re-running it; corrected here."
  - id: F-24-V8
    severity: warning
    what: "Close record section 9's named blocker P1 ('the close rows are committed and not pushed') is discharged: origin/main == HEAD == 43e516a0, 0 ahead and 0 behind. The posture READY, NOT PUBLISHED still holds (no v0.5* tag, no v0.5.0 release), but the remaining blocker is the tag/release act, not the push."
  - id: F-24-V9
    severity: info
    what: "Two dated sentences went stale when the deferred row's own commit (eb6f229c) landed: section 1's parenthetical that `git diff --name-only 0d451ff2 HEAD` lists only the close record (it now lists .planning/ci-runs.tsv too), and section 7's 'it is also the first row for every 2026-11-28 commit after this close' (the first 2026-11-28 row is the pull_request row at 7fd0bb48). Expected residue of the authorized one-commit deferral."
  - id: F-24-V10
    severity: info
    what: "The re-run invoked `sh tools/gate-linux.sh` bare, so its image was the script's default ubuntu:24.04, not an ivs-gate-linux image. The criterion's image-naming clause rests on 24-01's first run (GATE_LINUX_IMAGE=ivs-gate-linux, `docker rmi` rc 0); the re-run leaves no ivs- image to remove, which the empty list confirms."
deferred: # Correctly deferred by a frozen procedure, not a gap. See "Deferred Items".
  - truth: "Every hosted gate run is recorded in .planning/ci-runs.tsv, including the close PR's own final run and its merge push row"
    addressed_in: "v0.6.0's opening commit (GUARDRAILS-v0.5 §7 item 8; D24-14, D24-20; lesson 30; CI-EFFICIENCY.md:1663)"
    evidence: "§7 item 8: 'The close rows go in one records PR; its merge push row is v0.6.0's opening row, deferred by exactly one commit and named (lesson 30)'. The close PR's final run (46195293244) and its merge push (46195570451) landed after the row that eb6f229c recorded, so they are the records PR's own rows; the two inherited v0.4.0 rows are the same deferral left un-picked-up one milestone ago."
---

# Phase 24: Route, Witness and Close Verification Report

**Phase Goal:** The milestone closes on a state a stranger can check: the Ubuntu container gate has
actually run with its log copied first, a clean-state limb can see the special paths `git status`
cannot, the packet and ledger are reconciled for the exit taken, and the release decision is one
recomputed line.
**Verified:** 2026-11-28T22:25:22Z
**Close commit:** `48cfa622eabc6a0d045e7870fdb240f44291e3d8`
**Verified commit (HEAD):** `43e516a0ed9647da0725d92325d840b1abb11ff9` (`origin/main`, 0 ahead / 0 behind)
**Status:** passed
**Re-verification:** Yes — after the close PR's merge, the container gate's re-run and the hosted row

## Method

Every figure below was produced by this run at `43e516a0`. Nothing is quoted from a SUMMARY, and no
figure is carried from my previous pass. The commands the report rests on:

```
$ sh tools/gate.sh > /tmp/verify24b-gate.log 2>&1      -> gate: PASS, gate-time total=124
gate: PASS steps=38/38 controls=418/418 ... ci-runs=122 ... claims=29 provisional=28 handoffs=9 ...
  discrepancies=110 pending-resolvers=20 open=101 ... exit-negative=6/6 ... faults=238/238 ...
  tracked=3079 ... rights-pinned=4/4 ... goldens=29 ... hygiene-files=3079 hygiene-selftest=3/3 ...
  gates=162 lines=439 ... files=3079 ... prefix-files=11 archive=members ... pkg-selftest=22/22 ...
  release-selftest=14/14 ... refs-verified=3/4 ... admissible=2 prints-rule=0 ... ledger-freeze=9/9 ...
  docs=68 claim-refs=27
$ grep -cE '^-- [a-z0-9-]+ FAIL' /tmp/verify24b-gate.log   ->  0
$ diff build/gate-linux.log /tmp/gate-linux.close-0d451ff2.log  ->  silent (byte-identical)
$ git diff --name-only 0d451ff2 HEAD  ->  .planning/ci-runs.tsv, .planning/milestones/v0.5.0-MILESTONE-CLOSE.md
$ gh api .../actions/runs  ->  the five 2026-11-28 rows and the two 2026-11-27 rows, below
```

One full gate run, once, at HEAD. The two `-- FAIL` strings in the log are inside `runner-selftest
proof` lines (the negative controls that prove the runner's judge can fail); no line beginning
`-- <step> FAIL` exists.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence (produced by this run) |
|---|-------|--------|--------------------------------|
| 1 | The Ubuntu container gate ran under the `ivs-gate-linux` naming, its log was copied first, and the run is green: `gate: PASS` / `steps=38/38` / `gate-linux: exit 0`, zero step-FAIL lines | ✓ VERIFIED | Re-run at `0d451ff2`: `build/gate-linux.log` (560 lines, 24 630 B) is **byte-identical** to the first copy `/tmp/gate-linux.close-0d451ff2.log` (`diff` silent); `grep -cE '^-- [a-z0-9-]+ FAIL'` → 0; banner `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`; `gate-time total=660`; `gate-linux: exit 0` is the helper's console line (`tools/gate-linux.sh:82`) and follows from the PASS line, which `tools/gate.sh` prints only on a clean exit |
| 2 | The container↔macOS token comparison is recorded and adjudicated, never claimed as byte-for-byte equality | ✓ VERIFIED | Both summary lines split into **127 tokens each**; at HEAD **five** differ — `archive` (`sha256`/`members`), `cc` (`GNU`/`AppleClang`), `core-imports` (`5`/`7`), `refs-verified` (`0/4`/`3/4`) and `ci-runs` (`121`/`122`). The fifth is the one token the post-run row moved, so at the run's own commit the delta is exactly the four the record names. Adjudication in "Criterion 1" below |
| 3 | The `ivs-*` container, image and volume are all gone now | ✓ VERIFIED | `docker ps -a --format '{{.Names}}' \| grep -i ivs-` → rc 1; `docker images … \| grep -i ivs-` → rc 1; `docker volume ls … \| grep -i ivs-` → rc 1 (`docker info` rc 0) |
| 4 | The clean-state limb lives inside the existing `hygiene` step, counts named paths from an ids file, and opens none of them | ✓ VERIFIED | `tools/hygiene.sh:178` `rpids=$root/data/expected/root-paths.ids`; `root_path_findings()` uses `[ -L ]`, `[ -p ]`, `[ -S ]`, `[ -b ]`, `[ -c ]`, `[ -f ]` and `git ls-files --error-unmatch` — no `cat`, no read, no walk; `steps` stays 38 (`ls tools/check/steps/*.sh \| wc -l`) |
| 5 | The limb fires on a planted FIFO for its own stated reason, and both specificity limbs hold | ✓ VERIFIED | My own end-to-end proof at HEAD: `mkfifo fifo.in` + 2-byte `two.bin` → `-- FAIL hygiene-special-path: fifo.in` and `-- FAIL hygiene-root-leftover: two.bin`, rc 1; `git status --porcelain` and `git ls-files --others` each named **0** of them. Arms `hygiene-tracked-quiet` (tracked file at the same name must be silent) and `hygiene-root-leftover` (liveness guard) are in `data/expected/hygiene-selftests.ids` |
| 6 | The limb passes on the cleaned tree and `fifo.in`, `fifo.out`, `two.bin` are gone | ✓ VERIFIED | Baseline rc 0 / `-- hygiene pass mode=tree hygiene-files=3079 hygiene-selftest=3/3`; planted rc 1; re-run after cleanup rc 0 and `hygiene-selftest=3/3`; `[ -e ]` for each of the three → gone; `git status --porcelain` → 0 lines |
| 7 | The six retired resolvers are still `open` with one appended dated pointer each, and `exit-negative=6/6` | ✓ VERIFIED | `python3` over `data/discrepancies.json`: 110 rows, `C7 C81 C86 C96 C97 C98` all `status: open`, each `resolver` ending `… keeps its open status.`; 101 open / 7 partial / 2 resolved-primary; 20 `pending:`; `grep -o -F 'the packet D10-VID-08'` → 6; step prints `exit-negative=6/6 exit-negative-derived=110/20/101` |
| 8 | `docs/stic/reference-notes.md` is byte-unchanged against its pin; `ledger-freeze=9/9`; `handoffs=9` | ✓ VERIFIED | `shasum -a 256 docs/stic/reference-notes.md` = `2a7ad2c4…05c476`, equal to `data/expected/source-ledger-freeze.ids:39`; `git diff --name-only 4f2bde39 HEAD -- docs/stic/` → empty; `ledger-freeze=9/9`, `handoffs=9` on my run's line |
| 9 | Every falsified sentence is corrected inline **and** by an appended amendment; the two no-ops are recorded, not invented | ✓ VERIFIED | 4 amendment headings (`A-24-01`…`A-24-04`); over the inline region (`sed -n '1,/^## Appended amendment/p'`) the three falsified clauses count **0/0/0**; page-wide each counts 1, inside its own "What was believed" quotation. `grep -rn 'only way' docs/` → rc 1; `grep -x -F 'SKIPPED owner-run: no operator images (D11)'` → 1 in `docs/handoffs.md`. One measurement sentence in section 5 is wrong (F-24-V7) and is corrected here, not smoothed over |
| 10 | The cost window is recomputed with its run ids and one checkpoint word per phase | ✓ VERIFIED | Last five data rows of `.planning/ci-runs.tsv` (122 data rows): `cpu_s` 368,388,369,589,387 → **387**; `build_s` 35,37,35,52,31 → **35**; `gate_s` 115,117,115,172,120 → **117**; run ids `45850984597 45965306684 46025270573 46025721444 46194980889`. Word re-derived: 387 ≤ 388 + 0.365 = 388.365, so `discharged-within-allowance` holds. See F-24-V6 for the ledger's four missing rows and STATE.md's stale line |
| 11 | `RELEASE-OPS.md` (i.4) is appended and (i.2) is byte-unchanged | ✓ VERIFIED | (i.2) section sha256 `1ac714b889db22ce…0339b82` **identical** at `7de03475` and at HEAD; exactly one `### (i.4)` heading (`:246`); `git diff 7de03475 HEAD -- .planning/ops/RELEASE-OPS.md \| grep -c '^-[^-]'` → **0** |
| 12 | The version `0.5.0` is in every artifact that pins it, and `pkg-install` is green | ✓ VERIFIED | `ivs.h:24` MINOR `5u`; `find_package(ivs 0.5 …)`; `pkg-consumer.golden:30` `version package=0.5.0 … api=0x000500`; `CHANGELOG.md:10` `## [0.5.0]`; `docs/packaging.md:79`; `docs/running.md:28-29`. My run prints `pkg-install pass prefix-files=11 … cxx-link=ok pkg-selftest=22/22`. No `0.4.0` remains outside history, one illustrative tag-shape example and the amendment's own quotation |
| 13 | The close record carries the nine sections of `GUARDRAILS-v0.5` §7 and the four dispositions | ✓ VERIFIED | `grep -cE '^## [0-9]+\. '` → **9** (`:11`…`:369`), titles matching §7's list; §4 carries (a) Exit B + closed nine-candidate list, (b) Phase 23 not dropped, (c) the six rows still `open` with an appended pointer, (d) `handoffs=9` and no claim citing one. Three dated sentences inside sections 1/7/9 are stale (F-24-V8, F-24-V9) |
| 14 | The milestone invariants hold at HEAD | ✓ VERIFIED | From my own run: `steps=38`, `faults=238` (238/238), `goldens=29`, `prefix-files=11`, `handoffs=9`, `rights-pinned=4/4`, `claims=29`, `provisional=28`, `discrepancies=110`, `pending-resolvers=20`, `open=101`, `exit-negative=6/6`, `ledger-freeze=9/9`, `controls=418/418`, `gates=162 lines=439`, `tracked=files=hygiene-files=3079` |
| 15 | The tree is on Exit B in its one literal form | ✓ VERIFIED | `admissible=2` and `prints-rule=0` printed by the `sources` step in my run; the em-dash literal `exit B — the list is closed, nothing was decided` in `PROJECT.md` (4), `ROADMAP.md` (3), `GUARDRAILS-v0.5.md` (2), `RELEASE-OPS.md` (1), the close record (1) and the pinned `reference-notes.md` (1); the hyphen spelling appears **only** inside `24-03-PLAN.md` (2) and `24-RESEARCH.md` (2) |

**Score:** 15/15 truths verified (0 present-but-behavior-unverified).

## Criterion 1 — F-24-V1 closed, and what "on this tree" now means

**What changed since the previous pass.** The container gate was re-run at `0d451ff2`, the last commit
that carries source or gate changes, with the log copied first. I verified the run three ways:

1. **The copy-first rule, by bytes.** `build/gate-linux.log` and `/tmp/gate-linux.close-0d451ff2.log`
   are byte-identical (560 lines, 24 630 B each). Identical bytes are the property the copy-first rule
   exists to protect: no later command altered the evidence.
2. **The result, by the log's own last line.** `gate: PASS steps=38/38 controls=418/418 … gates=162
   lines=439 … hygiene-files=3079 hygiene-selftest=3/3 … cc=GNU … archive=sha256 … core-imports=5 …
   refs-verified=0/4`, `gate-time total=660`, and zero lines matching `^-- <step> FAIL`. The helper's
   `gate-linux: exit 0` is printed by `tools/gate-linux.sh:82` from docker's exit status, which is the
   inner `sh tools/gate.sh` status; `gate: PASS` is printed only on a clean exit, so `exit 0` follows.
3. **The tree, by diff.** `git diff --name-only 0d451ff2 HEAD` names exactly two files, both planning
   records (`.planning/ci-runs.tsv`, `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`). No source, no
   build file, no gate step, no golden and no registry differs.

**Judgment — does that discharge EV-09's "on this tree"?** Yes. The criterion's purpose is that the
container gate actually compiled and checked the code that gets pushed, and that a stranger can tell
the run happened. The pushed tree (`43e516a0`) is source-identical to the tree that ran (`0d451ff2`).
One gate step's *input* did change afterwards: `ci-log` reads `.planning/ci-runs.tsv`, and that file
gained one row (`ci-runs` 121 → 122). That residue is named rather than absorbed — the row is a
format-valid record produced by `tools/ci-record.sh`, and the same `ci-log` step reads it green on
macOS at HEAD (`ci-runs=122`). So the literal clause "its summary token string equals the macOS gate's
byte for byte" remains unsatisfiable (`cc=GNU` vs `cc=AppleClang` is a difference of construction, not
of state), and the record's honest alternative — publish the delta — is what it does. **F-24-V1 is
closed**: the previous pass's one unconfirmed item is now confirmed, on the pushed tree.

**The delta, re-derived.** 127 tokens on each side, five differing at HEAD. The fifth (`ci-runs`
121 vs 122) is the token the post-run commit moved, so at `0d451ff2` the delta is exactly the four the
record names:

| Token | container | macOS | Produced by | Green in both? | Meaning |
|---|---|---|---|---|---|
| `cc` | `GNU` | `AppleClang` | `c-build` | yes | compiler family — differs by construction |
| `archive` | `sha256` | `members` | `pkg-install` | yes | which archive check the host can run |
| `core-imports` | `5` | `7` | `c-purity` | yes | platform header sets differ |
| `refs-verified` | `0/4` | `3/4` | `sources` | yes | **still unexplained**, carried as debt by both 24-01 and close-record §8 |
| `ci-runs` | `121` | `122` | `ci-log` | yes | tree drift: the row appended at `eb6f229c`, after the run |

**Two precisions the record should keep.** (i) The re-run invoked `sh tools/gate-linux.sh` bare, so its
image was the script's default `ubuntu:24.04`; the image-naming clause of the criterion rests on
24-01's first run (`GATE_LINUX_IMAGE=ivs-gate-linux`, `docker rmi` rc 0), and the re-run leaves no
`ivs-` image to remove (F-24-V10). (ii) `build/gate-linux.log` does **not** contain the
`gate-linux: exit 0` line — the helper prints that to the console after grepping selected lines out of
the log. My previous pass's wording implied the log carried it; the log carries the banner and the
gate line, and the exit line is the helper's own console output.

## The hosted row and the window — arithmetic over the file, and the word

**The row appended by `eb6f229c` is real and the recomputation is arithmetic over the file.** I
re-derived both the old and the new window from `.planning/ci-runs.tsv` (122 data rows, 123 lines):

```
$ for c in 8 10 13; do tail -5 .planning/ci-runs.tsv | cut -f"$c" | sort -n | awk '{a[NR]=$1} END {print a[1],a[2],a[3],a[4],a[5], "->", a[3]}'; done
build_s: 31 35 35 37 52 -> 35
gate_s: 115 115 117 120 172 -> 117
cpu_s: 368 369 387 388 589 -> 387
$ tail -5 .planning/ci-runs.tsv | cut -f2 | tr '\n' ' '
45850984597 45965306684 46025270573 46025721444 46194980889
```

The close record's new paragraph prints exactly these three medians (35 / 117 / 387) and the row's own
id. **The arithmetic is sound.**

**Does the Phase 24 word still hold?** Yes, on the rule's own recorded arithmetic form (the form Phase
13's checkpoint uses: `discharged-within-allowance` is reachable iff the recomputed `cpu_s` median is
at most the frozen baseline plus the phase's priced line). The baseline frozen at the v0.5.0 opening is
**388**; the priced line is **0.365**; the threshold is **388.365**; the recomputed median is **387**.
`387 ≤ 388.365` → **`discharged-within-allowance`**. The movement is −1 cpu-s (and −2 build-s, 0
gate-s), i.e. the window got cheaper, not dearer. The phase's own charge is unmoved at **0.055**
(15 percent of its line, no overrun anywhere near the 25 percent trigger), so the milestone's
cumulative charge stays **4.32 of 21** (20.6 percent). The close record's sentence "the medians moved
by at most 2 on two columns and the checkpoint words do not change" is correct as written.

**What is not correct is STATE.md.** Its Phase 24 checkpoint line still prints `cpu_s 388 / build_s 37
/ gate_s 117` over the old five run ids and still says "no hosted row has been added this milestone
yet". The figures disagree with the file, which is the project's own definition of a defect ("a quoted
figure that disagrees with the file is a defect to correct"). The word survives the correction, so no
figure the phase claims moves; the line is F-24-V6 and belongs to the opening commit.

## The merge row, the deferral, and what the opening commit must do

**The facts, from GitHub, not from the ledger.** `gh api …/actions/runs` lists, for this close:

| run | event | sha | conclusion | build_s | gate_s | cpu_s | in the ledger? |
|---|---|---|---|---|---|---|---|
| `46194980889` | `pull_request` | `7fd0bb48` | success | 31 | 120 | 387 | **yes** (`eb6f229c`) |
| `46195293244` | `pull_request` | `eb6f229c` | success | 36 | 140 | 424 | no |
| `46195570451` | `push` | `43e516a0` | success | 42 | 167 | 529 | no |
| `46026555910` | `pull_request` | `bf49d6ea` | success | 35 | 116 | 373 | no — the **v0.4.0** close PR #47 |
| `46026960695` | `push` | `555b3fe7` | success | 35 | 119 | 375 | no — that PR's merge push |

**Is the deferral correct?** In substance, yes, with one precision the record should carry.

- `46195570451` is the **merge push row** §7 item 8 defers: "its merge push row is v0.6.0's opening
  row, deferred by exactly one commit and named". Correctly deferred.
- `46195293244` is **not** that row — it is the records PR's final `pull_request` gate run, on
  `eb6f229c`. §7 item 8's letter does not name it; the ledger convention does
  (`CI-EFFICIENCY.md:1663`: "every hosted run is recorded, and the one unrecorded row at any moment is
  the merge push of the records PR that recorded the previous ones"). Deferring it by the same commit
  is defensible — it and the merge push are the records PR's own pair — but the record should say
  "the records PR's own rows", not only "the merge push row".
- The two **inherited** rows are the real defect. The v0.4.0 close deferred its own merge push row to
  "v0.5.0's opening"; v0.5.0's opening never recorded it, and never recorded its PR run either. A
  deferral of "exactly one commit" has now been outstanding for a whole milestone. That is F-24-V6.

**What the opening commit must do**, in order:

1. **Append all four missing rows** with `sh tools/ci-record.sh <id>` (orchestrator-only), in one
   commit: `46026555910`, `46026960695` (the v0.4.0 close PR's pair) and `46195293244`,
   `46195570451` (this close PR's pair). Reconcile before computing — the arithmetic's answer depends
   on it.
2. **Recompute the window over the completed file and re-derive Phase 24's word.** With all four
   appended the last five are `46026555910`(373), `46026960695`(375), `46194980889`(387),
   `46195293244`(424), `46195570451`(529) → `cpu_s` **387**, `build_s` **35**, `gate_s` **120**, so
   the word stays **`discharged-within-allowance`** (387 ≤ 388.365). If only the two 2026-11-28 rows
   are appended, the last five are `46025270573`(369), `46025721444`(589), `46194980889`(387),
   `46195293244`(424), `46195570451`(529) → `cpu_s` **424**, `build_s` 36, `gate_s` 140, which is
   **`reprice`** (424 > 388.365) — a runner event on a heavy merge push, with no lever invented
   (the phase's own addition is 0.055). **Say which path was taken**; do not quote 35/117/387 as if
   the file were complete.
3. **Append a dated line to close-record §1** naming the new `ci-runs` count (126 if step 1 is done in
   full) and the word. `ci-runs` is a **derived** print — `tools/check/steps/ci-log.sh:68` counts the
   file's rows and no `data/expected/` file, `EXPECT` or `CHECK` pins it (checked) — so no count file
   has to move. (My previous pass's deferred step 5 said one must; that was wrong.)
4. **Correct the three dated sentences the deferred row's own commit made stale:** §1's
   `git diff --name-only 0d451ff2 HEAD` parenthetical (now two files), §7's "first row for every
   2026-11-28 commit after this close" (the first is the `pull_request` row at `7fd0bb48`), and §9's
   P1 (the push is done: `origin/main == 43e516a0`, 0 ahead / 0 behind; the remaining blocker is the
   tag and the release, and `git tag --list 'v0.5*'` still prints nothing). That is F-24-V8 and
   F-24-V9.
5. **Re-derive STATE.md's Phase 24 checkpoint line** from the completed file (F-24-V6).
6. **Publish or decline the release.** `gh release list` shows v0.1.0…v0.4.0 only and no `v0.5*` tag
   exists, so §9's posture "READY, NOT PUBLISHED" is still true today; the tag and the release remain
   the orchestrator's act and are not this phase's.

## Deferred Items

| # | Item | Addressed in | Evidence |
|---|------|-------------|----------|
| 1 | The records PR's own hosted rows (`46195293244`, `46195570451`) and the two rows the v0.4.0 close left unrecorded (`46026555910`, `46026960695`) | v0.6.0's opening commit | `GUARDRAILS-v0.5` §7 item 8 ("deferred by exactly one commit and named", lesson 30); D24-14, D24-20 ("after the push, from the run's own id"); `CI-EFFICIENCY.md:1663` ("every hosted run is recorded") |

**Not a gap: a correctly deferred item, and this is exactly what closes it.** Steps 1–6 above. Until
step 1 lands, the phase is closable as a **record** — every criterion is verifiable at `43e516a0` — but
the cost window is arithmetic over an incomplete ledger, and the milestone is still not released.

## Required Artifacts

No plan declares `must_haves.artifacts` (`verify.artifacts` returns `total: 0` for all three plans), so
there is no artifact inventory to score. The deliverables were checked directly:

| Path | Expected | Status | Details |
|---|---|---|---|
| `tools/gate-linux.sh` | names container and volume `ivs-gate-linux`; refuses a taken name; removes the volume on every exit path | ✓ VERIFIED | defaults at `:32-33`; in-use refusal `:52`; `trap … volume rm` `:62`; `sh -n` clean |
| `build/gate-linux.log` | the container run's preserved log | ✓ VERIFIED | 560 lines, `gate: PASS steps=38/38`; byte-identical to `/tmp/gate-linux.close-0d451ff2.log` (ignored path, `/build/`) |
| `tools/hygiene.sh` | the limb, the two rules, the in-step selftest | ✓ VERIFIED | `root_path_findings()`, three arms, both-directions inventory comparison |
| `data/expected/root-paths.ids` | the named-path inventory | ✓ VERIFIED | 3 paths; comments explain why it is the whole bound |
| `data/expected/hygiene-selftests.ids` | the three selftest rows | ✓ VERIFIED | 3 non-comment lines; `hygiene-selftest=3/3` |
| `data/discrepancies.json` | six rows `open` with one appended pointer | ✓ VERIFIED | 110 rows, 101 open, 20 pending; six pointer sentences |
| `docs/handoffs.md`, `docs/owner-images.md`, `docs/packaging.md` | inline correction + appended amendment | ✓ VERIFIED | 4 amendments; inline regions clean |
| `docs/runner.md` | unedited; the sentence does not exist | ✓ VERIFIED | `git diff 7de03475 HEAD -- docs/runner.md` empty; `grep -rn 'only way' docs/` rc 1 |
| `.planning/ops/RELEASE-OPS.md` | (i.4) appended, (i.2) untouched | ✓ VERIFIED | (i.2) sha identical; 0 removed lines |
| `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md` | nine sections, four dispositions | ✓ VERIFIED | 9 `## N.` headings matching §7's titles |
| `data/expected/important-gates.ids` + `-count.ids` | one `EV-09` row, count recomputed | ✓ VERIFIED | `hygiene mutant hygiene-special-path EV-09` at `:960`; `gates 162` / `lines 439`; step agrees |
| eleven toy registries, ten toy counts, one `EXPECT` | recomputed per tree | ✓ VERIFIED | 11 registries, 10 count files (`_good` 54/58; the nine overlays 54/59, 54/59, 54/57, 53/57, 53/57, 54/57, 54/59, 54/59, 54/59); `EXPECT` = `lines (printed 57, expected 58)` |

## Key Link Verification

`verify.key-links` reports **1/9** verified (0/2, 0/3, 1/4). The verb tests whether the `from` file's
text contains the `to` path, which is the wrong test for a data→code or prose→record relationship. Each
link was checked by reading the code instead:

| From | To | Via | Verdict | Evidence |
|---|---|---|---|---|
| `tools/gate-linux.sh` | `24-01-SUMMARY.md` | the script writes its `log=` path; the copy and the token lines are recorded | ✓ WIRED | log present and byte-identical to the first copy; SUMMARY carries the `gate: PASS steps=38/38` line and `gate-linux: exit 0` |
| `24-01-SUMMARY.md` | `MILESTONE-CLOSE.md` | §1 cites the run's sha and token line | ✓ WIRED | §1 names `18359769` (first run) and `0d451ff2` (re-run) with their lines |
| `data/expected/root-paths.ids` | `tools/hygiene.sh` | the only bound on the read | ✓ WIRED | `tools/hygiene.sh:178` reads exactly that path |
| `data/expected/hygiene-selftests.ids` | `tools/check/steps/important-gates.sh` | the sixth entry in the six-inventory loop | ✓ WIRED | `tools/check/steps/important-gates.sh:222-224` |
| `tools/hygiene.sh` | `tools/check/controls/_good/tree/` | the toy tree must carry both inventories | ✓ WIRED | both files present in `_good/tree/data/expected/`; 20 hygiene controls green in `controls=418/418` |
| `data/discrepancies.json` | `tools/check/exit-negative.cmake` | re-derives the three counts and the six rows | ✓ WIRED | `exit-negative.cmake:52` `set(RECORD "data/discrepancies.json")`; step prints `exit-negative-derived=110/20/101` |
| `.planning/ops/RELEASE-OPS.md` | `tools/present/` | four recomputed rows | ✓ WIRED | the verb agrees; `git ls-files tools/present/` = 4 files |
| `data/expected/important-gates.ids` | `.planning/REQUIREMENTS.md` | the step derives its accepted set from the `Complete` rows | ✓ WIRED | `tools/check/steps/important-gates.sh:176` |
| `.planning/ci-runs.tsv` | `tools/check/steps/ci-log.sh` | the step counts rows and checks the format; nothing else pins the count | ✓ WIRED | `ci-log.sh:24` reads the file, `:68` prints `ci-runs=<rows>`; no `data/expected/`/`EXPECT` pin exists |

## Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| `hygiene` pass line | `hygiene-selftest` | the selftest inventory's line count and the arms that matched, both directions | yes — a name with no arm is `selftest-missing`, an arm with no name `selftest-dead`, a failing comparison `selftest-broken` | ✓ FLOWING |
| `hygiene` pass line | `hygiene-files` | `git ls-files` over the tree, recomputed each run | yes — 3079 at HEAD, 3079 in the container run | ✓ FLOWING |
| `important-gates` pass line | `gates` / `lines` | `awk` over `important-gates.ids`, compared to `important-gates-count.ids` | yes — the count file is a named expectation, not a literal | ✓ FLOWING |
| `discrepancies` pass line | `discrepancies` / `pending-resolvers` / `open` | `json` parse of `data/discrepancies.json`, re-derived independently by `exit-negative.cmake` | yes — two independent derivations agree at `110/20/101` | ✓ FLOWING |
| `sources` pass line | `admissible` / `prints-rule` | `data/sources/candidates.json` and `data/sources/verdict.json` | yes — `admissible=2`, `prints-rule=0` | ✓ FLOWING |
| cost window | `build_s` / `gate_s` / `cpu_s` medians | `.planning/ci-runs.tsv`, last five data rows | yes, but the **file** is incomplete: 4 hosted runs are missing (F-24-V6), so the medians are real arithmetic over a short series | ⚠️ FLOWING (incomplete source) |

## Behavioral Spot-Checks

| Behaviour | Command | Result | Status |
|---|---|---|---|
| The whole gate is green at HEAD | `sh tools/gate.sh` | `gate: PASS`, `steps=38/38`, `controls=418/418`, 0 step-FAIL lines, `gate-time total=124` | ✓ PASS |
| The clean-state limb is silent on the cleaned tree | `sh tools/hygiene.sh --tree` | rc 0, `hygiene-selftest=3/3` | ✓ PASS |
| The limb fires on a planted FIFO, for its own reason | `mkfifo fifo.in; sh tools/hygiene.sh --tree` | rc 1, `-- FAIL hygiene-special-path: fifo.in` | ✓ PASS |
| The leftover rule fires on a path `git status` cannot see | `printf 'ab' > two.bin; sh tools/hygiene.sh --tree` | rc 1, `-- FAIL hygiene-root-leftover: two.bin`; `git status`/`git ls-files --others` showed 0 hits | ✓ PASS |
| The step is green again after cleanup | `rm -f fifo.in two.bin; sh tools/hygiene.sh --tree` | rc 0, `hygiene-selftest=3/3`; `git status --porcelain` 0 lines | ✓ PASS |
| The container log is the copied log | `diff build/gate-linux.log /tmp/gate-linux.close-0d451ff2.log` | silent | ✓ PASS |
| The three `ivs-*` resources are gone | three filtered `docker` list commands | each rc 1 (no match) | ✓ PASS |
| The pinned page is byte-unchanged | `shasum -a 256 docs/stic/reference-notes.md` | `2a7ad2c4…05c476`, equal to its pin line | ✓ PASS |
| The version is pinned in every artifact | `git grep 0.5.0` / `0.4.0` | 0.5.0 in all seven pins; no `0.4.0` outside history, one tag-shape example, one quotation | ✓ PASS |
| The hosted ledger misses four runs | `gh api …/actions/runs` vs `grep <id> .planning/ci-runs.tsv` | 4 ids print 0 in the ledger, 1 prints 1 | ✗ FAIL — F-24-V6 (finding, not a must-have) |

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
| `.planning/ci-runs.tsv` | 123 lines | four hosted gate runs absent | ⚠️ Warning | F-24-V6: the window is arithmetic over an incomplete series; two rows are inherited from the v0.4.0 close |
| close record §5 | the `SKIPPED …` sentence | `grep -x -F` claimed to print 1 in the script; it prints 0 | ⚠️ Warning | F-24-V7: a measurement sentence that does not reproduce; `grep -F` is the form that matches. My previous pass repeated it unverified |
| close record §9 | the P1 line | "committed and not pushed" while `origin/main == HEAD` | ⚠️ Warning | F-24-V8: the posture holds, the named blocker is discharged |
| close record §1/§7 | two dated parentheticals | stale after the deferred row's own commit | ℹ️ Info | F-24-V9: expected residue of the authorized deferral |
| `24-03-SUMMARY.md` | Finding 1 | "13 at HEAD, 19 after the six appends" pairs a `grep -c` line count with an occurrence count | ℹ️ Info | F-24-V3: 13 lines, 19 occurrences; the substantive claim is right, and my previous pass mis-attributed this to `24-01-SUMMARY.md` |
| close record §5 | the `claims=29` sweep | "prints **16** hits" | ℹ️ Info | F-24-V2: 17 at HEAD; the extra hit is this phase's own conditioned (i.4) line |
| `.planning/STATE.md` | 113-125 | Phase 24 checkpoint prints the pre-row 388/37/117 and "no hosted row has been added" | ℹ️ Info | F-24-V6: the word survives; the figures do not match the file |
| `.planning/REQUIREMENTS.md` | 70 | `- [ ] **EV-09**` while the coverage table reads `Complete` | ℹ️ Info | F-24-V5: `TOOL-10` carries the identical pre-existing shape |

## Deviations the executor reported — adjudicated on the property

| Reported deviation | Verdict | Evidence |
|---|---|---|
| `grep -c 'Appended'` is 13, not the plan's 121, and "19 after" | **Upheld in substance, mislabelled in wording** | 13 lines / 19 occurrences / 6 pointer sentences at HEAD. The plan's `121 → 127` was wrong; the replacement figures are right |
| The `claims=29` sweep is 16 hits, not the plan's 11 | **Upheld** | 17 at HEAD, 16 of them conditioned in their own sentence or dated, the extra one this phase's own (i.4) line. The one unconditional hit (`PROJECT.md:501`) is corrected in the em-dash literal |
| The version bump touches five artifacts, not three (or two) | **Upheld, and necessary** | Five code/golden pins plus two doc pages. `find_package(ivs 0.5)` is required because the package's version file is `SameMinorVersion`; `pkg-install` is green at HEAD (`pkg-selftest=22/22`) |
| Task 2's two "falsified phrase is gone" greps are unsatisfiable page-wide | **Upheld — and the right call** | Over the inline region the three clauses are 0/0/0; page-wide each is 1, inside its own amendment. Correcting the page while deleting the record of what it said would be the worse defect |
| Task 4's push-row limbs cannot hold at the close commit | **Upheld — correctly deferred** | `ci-runs=121` at the close commit, no `2026-11-28` row then; `GUARDRAILS-v0.5` §7 item 8 authorises exactly this deferral. See "The merge row" for what is still owed |
| The leftover rule is *untracked*, not *ignored* (D24-05's literal word) | **Upheld, and it is the stronger rule** | `tools/hygiene.sh`'s comment states it; `git ls-files --error-unmatch` needs no ignore file (a control tree carries none), and the ids file bounds the superset to three named paths. My planted `two.bin` fired |
| The first container run failed (`steps=33/38`, four `-Werror=format-truncation` sites) and no source was changed to hide it | **Upheld, and it is the reason this criterion needed a re-run** | 24-01-SUMMARY carries both lines verbatim (FAIL at `ae6a3882`, PASS at `18359769` after the fix); the final re-run at `0d451ff2` is green |

## Human Verification Required

None. Every criterion of this phase is a record or a tree state that a command settles: the gate log
and its byte-identity to the first copy, three `docker` filters, a `stat`-based limb with its own two
specificity controls, a JSON record's statuses, a `sha256` pin, a five-row median, two `sha256`s of a
release section, a version macro, and nine section headings. The two things this milestone owes a human
— a picture and a sound — are `H16-2` handoff rows and are not phase-exit criteria, and `handoffs=9` is
unmoved.

## Findings Summary

**F-24-V1 is closed.** The previous pass could not confirm the container gate "on this tree"; the
re-run at `0d451ff2`, its byte-identical first copy, its green 38/38 line and the source-identical
pushed HEAD settle it. The record's four-token delta is correct at the run's own commit, and the fifth
token (`ci-runs`) is named as the tree drift it is.

**F-24-V4 is closed.** The tree is clean: `git status --porcelain` empty, one worktree, no stash, no
unmerged branch, no special path.

**F-24-V2, F-24-V3 and F-24-V5 remain** as informational findings on their properties: two counts taken
before a later append are stale by one, and `EV-09`'s checklist box follows `TOOL-10`'s pre-existing
convention. None of them changes a figure the phase claims.

**Four new findings, none of which fails a must-have.** F-24-V6 (the ledger misses four hosted runs and
STATE.md still quotes the pre-row window) and F-24-V7 (a `grep -x -F` output that does not reproduce —
including in my own previous pass) and F-24-V8 (§9's named blocker is discharged by the push) are
warnings whose fixes are record edits the opening commit already owes; F-24-V9 (two dated
parentheticals) and F-24-V10 (the re-run's default base image) are informational. All ten are listed
with their evidence in the frontmatter.

**The closing posture is honest.** `READY, NOT PUBLISHED` is still true — no `v0.5*` tag and no v0.5.0
release exist — and the milestone's remaining acts are named: complete the ledger, recompute the word
over the completed file, correct the three dated sentences and STATE.md, then publish or decline the
release.

---

_Verified: 2026-11-28T22:25:22Z_
_Verifier: Claude (gsd-verifier)_
