---
phase: "23"
slug: "a-way-to-look"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: validated
nyquist_compliant: true
wave_0_complete: true
score: 17/17
dimensions: 5/5
requirement: TOOL-10
created: "2026-11-28"
audited: "2026-11-28"
auditor: gsd-nyquist-auditor
audited_head: 9540d08a9801684e938acb8a30d7f83daf165ccc
seeded_defects_reconciled: 6
limits_stated: 6
# Two corrections to the seeded contract are recorded in §2 and §3: the quick-run command's two
# artifact names, and the "one full gate run = 82 s" latency parenthetical.
---

# Phase 23 — Validation Strategy (Nyquist audit)

> Per-phase validation contract for feedback sampling during execution.
> **This file is an audit of what the phase actually samples, not a plan for what it should.**
> The seeded map is kept, row for row; every command in it was replaced with the command that
> decides the behaviour, and the six commands that could not have run are named in §2 rather than
> deleted.

---

## The question this audit answers

**Is every property phase 23 claims actually sampled by a check that can fail, on a loop that
reports inside the documented budget?**

The phase's own design is `23-01-PLAN.md` and `23-02-PLAN.md`'s `<verify>` blocks (28 `<automated>`
commands over four tasks), `23-VERIFICATION.md` (15/15 must-haves, `passed`, at `9540d08a`), and the
records `23-REVIEW.md` (11 findings, all fixed at `22476c02`) and `23-SECURITY.md` (`F-01` closed at
`31e97eea`). This audit re-derives the map from the built tree and runs every row's deciding command
itself.

**Every count, every timing and every token in this file was printed by a command in this session.**
No figure is copied from a SUMMARY, a VERIFICATION, a REVIEW or a SECURITY record. Where the seeded
contract's figure disagrees with the tree, the seeded figure is quoted as the seeded figure and the
measurement is the finding — there are two such disagreements (the quick-run artifact names, §2
defect 1; the 82 s gate figure, §3 dimension 5).

---

## What this audit re-ran — 2026-11-28, at `9540d08a`

Host state, stated because it moves the timings: `uname` Darwin, load average 2.6–9.5 during this
audit with `mediaanalysisd` and `steam_osx` each holding ~100 % of a core for stretches. The timings
below are wall-clock on this host in this state and are reported as measured, not normalised.

| # | Command | Output this session | Verdict |
|---|---|---|---|
| 1 | `cmake --build --preset dev --target ivs_present` | `ninja: no work to do.`, 0.04 s | green |
| 2 | four consistency steps (`files`, `manifests`, `integrity`, `important-gates`) with absolute `ROOT`/`CHECK_DIR` and a `git ls-files` `FILELIST` | `-- files pass tracked=3062 binaries-listed=0 rights-pinned=4/4`; `-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1`; `-- integrity pass files=3062`; `-- important-gates pass gates=161 lines=438`; 0 `^-- FAIL ` lines; **3 s** for all four | green |
| 3 | `sh tools/check/run-controls.sh` | `controls=418/418`, rc 0, **33.7 s** | green |
| 4 | `sh tests/runner-process-tap.sh "$PWD" …ivs_present` (the tenth argument the build system passes) | `ok 163`–`ok 168` on the six `present` ids, `# suite=runner-process executed=170 skipped=3 failed=0`, rc 0, **41.7 s** | green |
| 5 | the same suite with `CI=true GITHUB_ACTIONS=true` exported | same six ids `ok`, `executed=170 skipped=3 failed=0`, rc 0, **55.3 s** | green — `pr_run` is load-bearing and works |
| 6 | `ctest --test-dir build/dev -R '^runner-process$'` | `100% tests passed out of 1`, rc 0, **89.8 s** (host-loaded) | green — paths read from the build system, not assumed |
| 7 | `sh tools/gate.sh` (×3) and `dash tools/gate.sh` (×1) | rc 0 each; `gate-time total=` **161**, **132**, **115** (`sh`), **132** (`dash`); 0 `^-- FAIL ` lines; `cmp` of the first `sh` pass line against the `dash` pass line **empty**, and the three `sh` pass lines are the same string | green |
| 8 | the ancestry probe (`git log --diff-filter=A` on the page and on `tools/present/`, `git ls-tree -r` on the page commit, `git merge-base --is-ancestor`) | `a01da9b1` (page), `cc82530e` (first tool), tree 3040 paths, 0 under `tools/present/`, one path in the doc commit, `ancestor-rc=0` | green |
| 9 | `git diff --name-only 9586a66..HEAD -- runner/` | 0 paths | green |
| 10 | `git ls-files \| grep -E '[.](ppm\|wav\|vraw\|ivst)$'` | 3062 tracked paths, **0** matches | green |
| 11 | the link closure by hand, `nm -P` through the suite's own `norm()` recipe | `ivs-present` names 977 / `ivs_` 181 / `ivs_runner_` **0**; `ivs-run` 2755 / 298 / **24**; `ivs_flatwrap` 187 / 7 / **0**; `nm -u ivs-present \| grep -c runner` → 0 | green |
| 12 | the `d31` anchors | guard `runner/exec.c:1541`, call site `:1542` (the last `ex_create(&x)`); blocks at `runner/main.c:764` and `:776` | green |
| 13 | direct `ivs-present` probes on test-made zero-filled images (`dd`, under `mktemp -d`) | `CI=1` and `GITHUB_ACTIONS=1` → rc 2, 1 stderr line, no token, no file; `--frames 3601`/`0` → rc 2 usage; `--frames 3000` → rc 2 at 4,846,784 B; `--frames 2597` → rc 2 at 4,195,706 B; `--frames 2596` → rc 0, wav 4,158,998 B; `--frames 100` → rc 0, `P6` 45,806 B + wav 160,250 B; `build/…`, `tools/../build/…` and a symlink into `build/` → rc 1 `present-output-tree` with 0 files created; `out.txt` → rc 1 `present-output-extension`; an existing path → rc 1 `present-output-exists` and byte-identical after; a failed second create → rc 1 and the first file gone | green |
| 14 | `F-02` reproduced rather than quoted | existing path containing `\n` → rc 1, **2** stderr lines | the page's one-line shape, stated limit §5.1 |
| 15 | `pkg-install` and `release-assets` steps, absolute `ROOT` | `pkg-selftest=22/22 prefix-files=11`; `release-selftest=14/14`; 3 s for both | green |
| 16 | the six seeded commands that cannot run (§2) | each reproduced failing, then replaced | 6 defects confirmed |

**The gate's own pass line** (identical in all four runs; `cmp` empty):

```
gate: PASS steps=38/38 controls=418/418 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=738 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3063 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3063 history-commits=1 gates=161 lines=438 input-rows=31 input-policies=11 input-profile-fields=31 files=3063 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5126 tests-executed=5120 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

**One arithmetic note a later reader needs.** `git ls-files | wc -l` prints **3062** and the gate
prints `files=3063` / `tracked=3063` / `hygiene-files=3063`. The delta is exactly
`git ls-files --others --exclude-standard` = **1** path, `.planning/phases/23-a-way-to-look/23-VERIFICATION.md`
— untracked in this worktree at the time of this audit, so the `mode=tree` steps count it and the
`FILELIST`-driven `files` step does not. The token is asserted in no direction (PLAN-LESSONS lesson
32 clause 2), so this is a note and not a failure. **The worktree was not clean when this audit ran**:
three `.planning/` files are modified (`ROADMAP.md`, `STATE.md`, `state.json`) and the verification
report is untracked; none of them is a path phase 23's criteria measure.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `ctest` + the project's TAP shell suites + the `tools/gate.sh` step/control runner. No third-party test runner. |
| **Config file** | `tests/CMakeLists.txt` (suite registration and the tenth `add_test` argument), `tools/gate.sh` (step order), `tools/check/run-controls.sh` (controls), `data/expected/**/*.ids` (inventories) |
| **Quick run command** | `ctest --test-dir build/dev -R '^runner-process$' --output-on-failure` — the paths come from `build/dev/tests/CTestTestfile.cmake`, which is the build system's own record. **This replaces the seeded command, which named two artifacts that do not exist (§2 defect 1).** Measured: rc 0, 89.8 s on a loaded host |
| **Full suite command** | `sh tools/gate.sh` then `dash tools/gate.sh`, sequentially, pass lines compared byte for byte (lesson 33). Measured this session: `gate-time total=` 161, 132, 115 (`sh`) and 132 (`dash`); `cmp` of the `sh` and `dash` pass lines empty, and all four lines are the same string |
| **Estimated runtime** | per-task loop **36.7 s** (four consistency steps 3 s + `run-controls.sh` 33.7 s); per-task loop with the affected suite **45 s** (41.7 s suite); wave exit **247–322 s** (the two shells). **The seeded "~82 s full gate" did not reproduce — see §3 dimension 5.** |

---

## Sampling Rate

- **After every task commit:** `cmake --build --preset dev --target ivs_present` (0.04 s warm) + the one affected suite (`ctest --test-dir build/dev -R '^runner-process$'` for a `present` id, `sh tools/check/run-controls.sh` for a control) + the four cheap consistency steps (`files`, `manifests`, `integrity`, `important-gates`, 3 s together). Measured: **36.7 s** without the suite, **45 s** with it, inside the 90 s budget
- **After every plan wave:** `sh tools/gate.sh` **and** `dash tools/gate.sh`, sequentially and compared byte for byte (lesson 33). Measured: 115–161 s per shell this session — the pair is the wave exit and never the per-task loop, and a task's own verify block runs one shell at most
- **Before `/gsd:verify-work`:** Full suite green (it is: four gate runs, rc 0), plus the three verify-block probes — the page's ancestry (`git merge-base --is-ancestor a01da9b1 cc82530e` → rc 0), the empty `runner/` diff (`git diff --name-only 9586a66..HEAD -- runner/` → 0 paths), and `git ls-files | grep -E '\.(ppm|wav|vraw|ivst)$'` → 0 matches
- **Max feedback latency:** 90 seconds. The **per-task loop** meets it with margin (36.7 s, or 45 s with the affected suite). The **wave exit** does not and is not meant to: the contract's own sampling design puts the two-shell gate at the wave boundary, where 247–322 s is a merge cost, not a feedback cost
- **No watch mode, no cache, no path filter, no skipped case** anywhere in the loop: every command above is one-shot and exits

---

## §1 The per-task verification map, reconciled

**17 seeded rows. All 17 are kept and all 17 are decided (green = the command was run in this
session and passed).** The `Seeded command` column states what the row said and, where it could not
have run, which defect in §2 it carried. The `Deciding command` column is what I ran.

| # | Task ID | Plan | Wave | Requirement | Threat Ref | Behaviour decided | Seeded command | Deciding command (as run) | Status |
|---|---------|------|------|-------------|------------|-------------------|----------------|---------------------------|--------|
| 1 | 23-01-01 | 01 | 1 | TOOL-10 (crit. 1) | — | the page is frozen alone, before any tool path exists | three-command ancestry probe | `git log --diff-filter=A --format=%H -- docs/presenting.md` → `a01da9b1`; `git ls-tree -r --name-only a01da9b1 \| wc -l` → 3040; `… \| grep -c '^tools/present/'` → 0; `git show --pretty=format: --name-only a01da9b1` → one path. The fourth half runs in row 1b | ✅ green |
| 1b | 23-02-02 | 02 | 2 | TOOL-10 (crit. 1) | — | the page commit is an ancestor of the first tool commit | delegated by the seed to 23-02 Task 2 | `git log --diff-filter=A --format=%H -- tools/present/` → `cc82530e`; `git merge-base --is-ancestor a01da9b1 cc82530e` → rc 0 | ✅ green |
| 2 | 23-02-01 | 02 | 2 | TOOL-10 (crit. 2) | T-23-04 | `CI=1`/`GITHUB_ACTIONS=1` refused first: rc 2, one stderr line, no token, no file; every other present run goes through `pr_run` with both variables empty | the id only — the invocation that reaches it was defect 1 | `ok 163 runner-process.present.neg.present-output-tree`; plus my own `CI=1` / `GITHUB_ACTIONS=1` probes (rc 2, 1 line, 0 files); plus the whole suite run with `CI=true GITHUB_ACTIONS=true` exported → 6/6 ids green | ✅ green |
| 3 | 23-02-01 | 02 | 2 | TOOL-10 (crit. 2) | T-23-08 | the caps are a bound, never a truncation: 3601/0 usage errors, 3000 refused at 4,846,784 B, 2596 accepted / 2597 refused, 100 accepted, a failed second create removes the first file | the id only (defect 1 in the invocation) | `ok 163` (`bounds-cap`, `bounds-removal` limbs); my probes: 3601/0 → rc 2; 3000 → rc 2 @ 4,846,784; 2597 → rc 2 @ 4,195,706; 2596 → rc 0, wav 4,158,998; 100 → rc 0, `P6` 45,806 + wav 160,250; failed second create → rc 1 and the first file gone | ✅ green |
| 4 | 23-02-01 | 02 | 2 | TOOL-10 (crit. 2) | T-23-01 | three in-tree spellings refused, the `refs/` positive succeeds, two files written | the id only (defect 1) | `ok 163`; my probes: `build/…`, `tools/../build/…`, symlink into `build/` → rc 1 `present-output-tree`, 0 files in the tree; the `refs/` pair is the id's own positive | ✅ green |
| 5 | 23-02-01 | 02 | 2 | TOOL-10 (crit. 2) | T-23-01 | an existing path is refused and left byte-identical | the id only (defect 1) | `ok 164 runner-process.present.neg.present-output-exists`; my probe: rc 1, `cmp` against the pre-run copy identical | ✅ green |
| 6 | 23-02-01 | 02 | 2 | TOOL-10 (crit. 2) | T-23-01 | any name not ending `.ppm`/`.wav` is refused | the id only (defect 1) | `ok 165 runner-process.present.neg.present-output-extension`; my probe: `out.txt` → rc 1, no file | ✅ green |
| 7 | 23-02-02 | 02 | 2 | TOOL-10 (crit. 3) | T-23-02 | no `ivs_runner_*` imported; the predicate fires on `ivs-run` and is quiet on `ivs_flatwrap`; `nm` non-empty with an `ivs_` name | the id only (defect 1) | `ok 167 runner-process.present.link-closure`; my `nm -P` + `norm()`: 977/181/**0**, 2755/298/**24**, 187/7/**0** | ✅ green |
| 8 | 23-02-02 | 02 | 2 | TOOL-10 (crit. 3) | T-23-03 | the two blocks name exactly five options; the guard precedes the `ex_create(&x)` **call site** (not the definition at 1428) | the id, with both line numbers | `ok 168 runner-process.present.d31-non-regression`; my greps: `runner/main.c:764`, `:776`; guard `runner/exec.c:1541` < call `:1542` | ✅ green |
| 9 | 23-02-02 | 02 | 2 | TOOL-10 (crit. 3) | T-23-02 | no positional argument, `--help` names six options, page ⟷ tool tokens both directions, page bounds equal `PR_FRAMES_MAX`/`PR_BYTES_MAX`, each comparison's stand-in can fail | the id, with "two doctored copies … a third with a substituted bound" | `ok 166 runner-process.present.surface`; the case carries **four** stand-ins (page-extra, page-short, page-bounds, page-edited) and reasons `surface-guard-dead` / `surface-bounds-drift` / `surface-freeze`; page block = 3 tokens; page `3600`/`4194304` = `present.h:45,44` | ✅ green |
| 10 | 23-02-02 | 02 | 2 | TOOL-10 (crit. 3) | — | no file under `runner/` changed across the phase | `git diff --name-only 9586a66..HEAD -- runner/` | same, run: **0 paths** | ✅ green |
| 11 | 23-02-03 | 02 | 2 | TOOL-10 (crit. 4) | T-23-04 | the rights row parses, is in `rights.ids`, its `item` is verbatim in `docs/RIGHTS.md`, `rights-pinned` stays 4/4, both tokens refused where planted | `rights-presented-owner-art` (`CHECK files`; one `EXPECT` token) — the control's `FORBID` was defect 6 | `controls=418/418` with `control ok   rights-presented-owner-art`; `awk` counts 21 ids / 21 rows, id on `rights.ids:26`, item verbatim once in `docs/RIGHTS.md`; two `FAIL rights-token:` `EXPECT` lines; gate `rights-pinned=4/4 rights=21 rights-cleared=1` | ✅ green |
| 12 | 23-02-04 | 02 | 2 | TOOL-10 (crit. 5) | — | the binary is absent from the 11-file prefix | the step, plus a `_good/pkg-install` control that cannot exist (defect 3) and `ROOT=.` (defect 4) | `ROOT="$PWD" CHECK_DIR="$PWD/tools/check"` + `pkg-install` → `-- pkg-install pass prefix-files=11 … pkg-selftest=22/22`; `present-absent` on `pkg-selftests.ids:44`; `awk` on `pkg-install-files.ids` → 11 | ✅ green |
| 13 | 23-02-04 | 02 | 2 | TOOL-10 (crit. 5) | — | the binary is absent from a release archive, with the two negatives required not to fire | the step, with `ROOT=.` (defect 4) | `ROOT="$PWD" CHECK_DIR="$PWD/tools/check"` + `release-assets` → `-- release-assets pass release-selftest=14/14`; `present-unlisted-member` on `release-assets-selftests.ids:33` | ✅ green |
| 14 | 23-02-04 | 02 | 2 | TOOL-10 (crit. 5) | — | the new sources are compiled and listed | `c-build-unlisted-present-source` | `controls=418/418` with `control ok   c-build-unlisted-present-source`; `EXPECT` is exactly `FAIL c-build-unlisted-source: tools/present/extra.c` | ✅ green |
| 15 | 23-02-04 | 02 | 2 | TOOL-10 (crit. 5) | — | no frame, audio, trace or disassembly artifact is tracked | the Task 3 block: listing captured, checked non-empty, then filtered | `git ls-files` → 3062 paths (non-vacuous); `grep -E '[.](ppm\|wav\|vraw\|ivst)$'` → **0**; gate `binaries-listed=0` | ✅ green |
| 16 | 23-02-04 | 02 | 2 | TOOL-10 (crit. 5) | — | no new extension, no new ignore line; `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28` | `sh tools/gate.sh` token-by-token against the plan's predicted string — which carried a one-preset test count (defect 5) | all seven tokens present on my gate line; `git diff 07e0b026 9540d08a -- tools/check/binary-ext.txt .gitignore` → empty. The corrected test tokens are `tests-expected=5126 tests-executed=5120` | ✅ green |
| 17 | 23-02-05 | 02 | 2 | TOOL-10 (crit. 3) | T-23-06 | `runner/` untouched measured at the phase's **last** commit, not only Task 2's | `git diff --name-only 9586a66 HEAD -- runner/` | same, at `HEAD` = `9540d08a`: **0 paths** | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky — no row is pending, red or flaky.*

---

## §2 The seeded map's six defects — named, not deleted

All six are defects **in the plan's verify text**, none in the delivered work. `23-02-SUMMARY.md`
§"Deviations from Plan" 1–6 reports them; `23-VERIFICATION.md` §"The plan's six verify-command
defects" re-checks them. I re-ran each against this tree and reproduced every one; the corrected
command is what §1's rows now carry.

| # | Defect | The seeded/plan command | What this tree actually is (measured) | Corrected command, run here | Rows reconciled |
|---|--------|-------------------------|----------------------------------------|------------------------------|-----------------|
| 1 | wrong artifact names | `sh tests/runner-process-tap.sh … build/dev/tools/pack/ivs-pack … build/dev/host/libivs_retro.so …` (also in this file's seeded Quick-run row) | `build/dev/tools/pack/ivs_pack` and, on Darwin, `build/dev/host/libivs_retro.dylib`. The plan's exact invocation dies before any case runs: `runner-process-tap: …/tools/pack/ivs-pack is not executable`, rc 1 | `ctest --test-dir build/dev -R '^runner-process$' --output-on-failure` (paths read from `build/dev/tests/CTestTestfile.cmake`) — rc 0, `100% tests passed out of 1` | 2–9 |
| 2 | an anchored grep | `grep -E '^(not ok\|ok) runner-process\.present'` and `grep -q -x -F -e 'ok runner-process.…'` | the TAP line is `ok <n> <id>` (`tests/runner-process-tap.sh:661`), so the anchored form matches **nothing on a green run**: measured `0` for the anchored pattern against the same log that yields `6` for `^ok [0-9]+ runner-process[.]present` | `grep -E '^ok [0-9]+ runner-process[.]present'` (and the suite's own `executed=/skipped=/failed=` trailer as the second reading) | 2–9 |
| 3 | a control that cannot exist | `grep -q -x -F -e 'control ok   _good/pkg-install'` | `grep -l '^pkg-install' tools/check/controls/*/CHECK` → **0** files, and `tools/check/steps/pkg-install.sh:606` says "Controls cannot drive this step (it needs a built tree)" | the step's own head: `-- pkg-install pass … pkg-selftest=22/22`, plus the three controls that do exist (`_good/c-build`, `_good/release-assets`, `c-build-unlisted-present-source`) | 12 |
| 4 | `ROOT=.` | `ROOT=. CHECK_DIR=tools/check … sh tools/check/steps/pkg-install.sh` | the step `cd`s into `$ROOT` and later into `$pb/lib` / `$T/ar.inst`, so a relative `ROOT` stops resolving: measured rc 1 with `ar: ./build/release/core/libivs_core.a: No such file or directory`, `-- FAIL pkg-archive-diff: ar failed` and `sh: tools/check/core-symbols.sh: No such file or directory` | `ROOT="$PWD" CHECK_DIR="$PWD/tools/check"` (what `tools/gate.sh` passes) — rc 0 for both steps | 12, 13 |
| 5 | a one-preset test count | predicted `tests-expected=5120`, `tests-executed=5114` | the gate prints `tests-expected=5126 tests-executed=5120`; the predicted pair occurs **0** times on the pass line and the measured pair once each. The stat is ids × **two** presets, so six new ids move it by 12 | the gate's own line, asserted as `tests-expected=5126 tests-executed=5120` | 16 |
| 6 | a `FORBID` comment | `FORBID` "holds exactly `rights-pinned-stale` and `rights-pinned-malformed`, with a comment saying what it does not cover" | `tools/check/run-controls.sh` reads **every** non-empty `FORBID` line as a forbidden token and matches it as a substring, so a comment there is a third, unmatchable token. Measured: the committed `FORBID` has exactly **2** non-empty lines and the note lives in `CHECK` | `grep -c . tools/check/controls/rights-presented-owner-art/FORBID` → 2, both of them tokens; the prose is `CHECK` line 2 onward | 11 |

**Judgement.** The work is right independently of these six: every row above is green under a
command that exists, and each row's behaviour was additionally re-measured by hand (§1). The lesson
is narrow — **a plan's verify block is code and needs the same facts as code**: a path from the
build system rather than assumed, a result format from the printer rather than imagined, a control
the step can accept, an absolute `ROOT` for a step that changes directory, a count that names its
multiplier, and the parser's own reading rule before writing its input.

---

## §3 Nyquist dimensions — 5/5 hold

| # | Dimension | Verdict | Measurement |
|---|-----------|---------|-------------|
| 1 | Every task has an `<automated>` verify | **holds** | 4 tasks (23-01 T1; 23-02 T1–T3) and **28** `<automated>` commands (6 / 4 / 9 / 9). 0 tasks without one; 0 verify blocks without one |
| 2 | Sampling continuity — no 3 consecutive tasks without an automated verify | **holds** | the longest run of tasks without one is **0**; every task carries between 4 and 9 automated commands, and each task's commit is followed by its own suite/control run |
| 3 | Wave 0 covers every MISSING reference | **holds** | 32 paths checked, **0 missing** (§4). The seed's 10 items all exist now; one item the seed did not name was found and exists too: `tests/CMakeLists.txt`'s tenth `add_test` argument (without it the six ids would report `present-missing`), proven by `ctest -R '^runner-process$'` passing |
| 4 | No watch-mode flags | **holds** | `grep -E '--watch\|watch-mode\|--repeat\|-w [0-9]'` over both plans → **0** lines; every command in the loop is one-shot (`gate.sh`, `run-controls.sh`, `ctest -R`, the TAP suite) and exits |
| 5 | Feedback latency inside the documented budget | **holds, with one correction** | budget **90 s**. Per-task loop = four consistency steps **3 s** + `run-controls.sh` **33.7 s** = **36.7 s**; with the affected suite (41.7 s) = **45 s**. Both inside 90 s. **Correction:** the seeded parenthetical "one full gate run, 82 s measured" did **not** reproduce — three `sh` runs printed `gate-time total=` **161 / 132 / 115** and one `dash` run **132**, on a host at load 2.6–9.5 with two system daemons holding a core. The full gate is the **wave exit** (the pair 247–322 s), not the per-task loop, which is what the budget governs |
| 6 | `nyquist_compliant: true` set in frontmatter | **holds** | set, because dimensions 1–5 hold and all 17 rows are decided |

**Why the latency dimension is not a `false`.** The budget is a *feedback* budget: the signal a
task's author gets after a change. That loop is the four consistency steps plus the one affected
suite or the controls — 36.7–45 s, measured, every time. The gate is run at wave boundaries by the
contract's own design, and its 115–161 s cost is a merge cost the contract already accounts for. If
the budget were redefined as "one full gate run", it would fail at 115–161 s on this host today; that
is recorded here as a corrected figure, not as an unmet dimension.

---

## §4 Wave 0 — 11 items, 32 paths, 0 missing

| # | Seeded requirement | Exists now | Evidence |
|---|--------------------|------------|----------|
| 1 | `docs/presenting.md` frozen alone in wave 1 | ✅ | added by `a01da9b1`, one path, 0 `tools/present/` paths in its tree |
| 2 | `tools/present/{CMakeLists.txt,present.c,present_run.c,present.h}` | ✅ | all four tracked; `wc -l` → 669 / 488 / 87 / 54 |
| 3 | `data/expected/tests/runner-process.ids` with the new ids | ✅ | 173 ids, 6 `runner-process.present.*` |
| 4 | `pkg-selftests.ids`, `release-assets-selftests.ids`, `controls/runner-hygiene.ids`, `controls/rights.ids` | ✅ | `present-absent` (:44), `present-unlisted-member` (:33), `c-build-unlisted-present-source` (:28), `rights-presented-owner-art` (:81) |
| 5 | the rights row + `rights.ids` + `docs/RIGHTS.md` + `rights-lib.cmake`'s page list, one commit | ✅ | row read whole: `disposition` `owner-local-only`, `source` `null`, `taken` `nothing`, `tokens` `[presented-art, presented-frame]`; `rights.ids:26`; item verbatim once in `RIGHTS.md`; `rights-lib.cmake:436` names `docs/presenting.md`; all in `3726e9e7`, an ancestor of `cc82530e` (rc 0) |
| 6 | `_good/tree/CMakeLists.txt`'s ninth `file(WRITE …)` + `_good/tree/tools/present/good.c` | ✅ | `grep -c 'file(WRITE'` → **9**; the ninth is the `ivs-present-sources.txt` list at :18; `good.c` present (317 B) |
| 7 | `important-gates.ids` + count + toy registry pair + toy `.planning/REQUIREMENTS.md` | ✅ | 161 unique gate names, 438 lines, **3** `present` rows; `important-gates-count.ids` says `gates 161` / `lines 438`; `| TOOL-10 | Phase 23 | Complete |` in the real record and both toy records; **10** overlays carry the toy line |
| 8 | `integrity.cmake`'s C pattern gains `present` | ✅ | `tools/check/integrity.cmake:84` names `present` in the alternation |
| 9 | `tests/runner-process-tap.sh`'s `pr_run` helper | ✅ | defined **4** times (`:3677`, `:3880`, `:3927`, `:3984`, one per present case block); every present invocation passes `CI=`/`GITHUB_ACTIONS=` explicitly — proven by the whole suite staying green with `CI=true GITHUB_ACTIONS=true` exported (§"What this audit re-ran" row 5) |
| 10 | `PR_BYTES_MAX 4194304u` and the page's `4194304`, compared by the drift limb | ✅ | `present.h:44,45` (`4194304u`, `3600u`); page `:131,132`; `runner-process.present.surface` compares them and its `page-bounds` stand-in proves the comparison can fail |
| 11 | **(found, not seeded)** `tests/CMakeLists.txt` passes `ivs-present` as the suite's tenth argument | ✅ | `build/dev/tests/CTestTestfile.cmake:49` names it; `ctest -R '^runner-process$'` → rc 0 with the six ids green. Without this argument every `present` id fails `present-missing`, so it belongs on this list |

Framework install: none — `ctest`, the TAP suites and the gate already exist.

---

## §5 The six stated limits — each a row or a named limit, never a pass

`23-VERIFICATION.md` records these six. Each is either covered by a row of §1 or listed here as a
limit with what *is* sampled. **None leaves a must-have unmet**, and none is papered over.

| # | Limit | Row that samples what is samplable | What is not sampled, and why |
|---|-------|-----------------------------------|------------------------------|
| 1 | **`F-02` / `T-23-11`** — a path containing a control byte makes one refusal print **two** stderr lines, so the page's "exactly one stderr line" shape is false for such paths | rows 2–6: `pr_quiet` asserts stdout empty **and exactly one stderr line** for every limb the six ids drive | a control-byte path is driven by no committed limb. I reproduced it: an existing `a<LF>b.ppm` → rc 1, **2** stderr lines. Open below `block_on: high`; no exit criterion names the one-line shape for such paths |
| 2 | **`F-03` / `WR-01`** — the containment root is the configure-time tree (`IVS_PRESENT_TREE_ROOT=\"${PROJECT_SOURCE_DIR}\"`, `tools/present/CMakeLists.txt:46`), so a **second checkout** is physically outside it and is accepted | row 4: every in-tree spelling is refused (`build/…`, `tools/../build/…`, a symlink into `build/`, an unresolvable parent, a mid-run parent swap), and the `refs/` positive still writes | "the work tree" is this checkout. The tool's header and `tools/present/CMakeLists.txt` say so; resolving from the executable's location was rejected on the merits. Accepted `medium`, no must-have |
| 3 | the removal's **negative** half — a file replaced between create and removal is not unlinked — needs a race to interpose on | row 3: the **positive** half is observed (a file this run created is gone after a failed second create) | the negative half cannot be interposed on without a race. `WR-02`'s uninitialised `fstat` read, the provable defect under that rule, is fixed |
| 4 | the **extension rule is generic** — `--frame-out` accepts `.wav` and `--audio-out` accepts `.ppm` | row 6: the token block refuses any name not ending in either, which is the page's own rule | a stricter pairing would be a divergence from the oracle; it is a page amendment and an owner decision, not an executor's |
| 5 | **`runner/frame_export.h`'s stale sentence** ("ivs-run --frame-ppm") | rows 10 and 17: the empty `runner/` diff is exactly what forbids the edit | correcting it would fail criterion 3's empty diff, which is what makes "the six refusals are byte-identical" a measurement. Waits for the next phase that may touch `runner/` |
| 6 | **`refs/../runner/x.ppm` is refused but unpinned** by any committed id | row 4 covers the spellings the id names | the `refs/` exception is `strcmp(…,"/refs")` or a `"/refs/"` prefix, so it is exactly one directory deep; the review recorded the spelling as an observation, not a finding |

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| An operator looks at a picture and listens to a sound | TOOL-10 | a person's judgement of a picture or a sound is never evidence (criterion 1's own sentence), and no committed check may read a presented file | Outside CI, on the operator's own images under `refs/`: build `ivs_present`, run `ivs-present --exec <image> --grom <image> --frames 2 --frame-out refs/a.ppm --audio-out refs/a.wav`, open both, then delete them. This is handoff `H16-2` — already a handoff row with `evidence: none`; it is **not** an exit criterion and no claim rests on it. Gate `handoffs=9` is unmoved, measured on all four runs |

*Every other phase behaviour has automated verification.*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies — **4/4 tasks, 28 automated commands (6/4/9/9)**
- [x] Sampling continuity: no 3 consecutive tasks without automated verify — **longest run without one = 0**
- [x] Wave 0 covers all MISSING references — **32 paths checked, 0 missing**; 10 seeded items + 1 found item
- [x] No watch-mode flags — **0 matches** over both plans; every command one-shot
- [x] Feedback latency < 90s — **36.7 s** per-task loop, **45 s** with the affected suite; the 82 s gate parenthetical is corrected to **115–161 s** and the gate is the wave exit
- [x] `nyquist_compliant: true` set in frontmatter — **5/5 dimensions hold, 17/17 rows decided**

**Approval:** validated 2026-11-28 by `gsd-nyquist-auditor` at `9540d08a`. Nothing in this file was
taken on trust from a SUMMARY, a VERIFICATION, a REVIEW or a SECURITY record: each of the six
defects, each of the six limits and each of the 17 rows was re-run or re-derived in this session.
The two seeded figures that disagreed with the tree — the quick-run artifact names and the 82 s gate
time — are corrected above, with the measurement that corrected them.
