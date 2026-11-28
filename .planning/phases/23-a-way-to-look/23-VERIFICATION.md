---
phase: 23-a-way-to-look
verified: 2026-11-28T18:34:54Z
status: passed
score: 15/15 must-haves verified
verified_head: 9540d08a9801684e938acb8a30d7f83daf165ccc
phase_baseline: 07e0b026b9b5e0cc321c8c827b5589475092b145
pre_phase_commit: 07e0b026
phase_21_close: 9586a66b832d9356fa2cb78407e3411d8c6b15d0
plan_02_close: beecd856
review_fix_commit: 22476c02
security_fix_commit: 31e97eea
exit: "exit B — the list is closed, nothing was decided"
exit_pair_printed: "claims=29 provisional=28"
re_verification: false
covered_files:
  - .planning/phases/23-a-way-to-look/23-01-PLAN.md
  - .planning/phases/23-a-way-to-look/23-01-SUMMARY.md
  - .planning/phases/23-a-way-to-look/23-02-PLAN.md
  - .planning/phases/23-a-way-to-look/23-02-SUMMARY.md
  - CMakeLists.txt
  - data/expected/controls/rights.ids
  - data/expected/controls/runner-hygiene.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/pkg-selftests.ids
  - data/expected/release-assets-selftests.ids
  - data/expected/rights.ids
  - data/expected/tests/runner-process.ids
  - data/rights/presented-owner-art.json
  - docs/RIGHTS.md
  - docs/handoffs.md
  - docs/owner-images.md
  - docs/presenting.md
  - tests/CMakeLists.txt
  - tests/runner-process-tap.sh
  - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
  - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
  - tools/check/controls/_good/tree/CMakeLists.txt
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/_good/tree/tools/present/good.c
  - tools/check/controls/c-build-unlisted-present-source/CHECK
  - tools/check/controls/c-build-unlisted-present-source/EXPECT
  - tools/check/controls/c-build-unlisted-present-source/overlay/tools/present/extra.c
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
  - tools/check/controls/rights-naming-ledger-pages/EXPECT
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/presenting.md
  - tools/check/controls/rights-presented-owner-art/CHECK
  - tools/check/controls/rights-presented-owner-art/EXPECT
  - tools/check/controls/rights-presented-owner-art/FORBID
  - tools/check/controls/rights-presented-owner-art/overlay/data/expected/rights.ids
  - tools/check/controls/rights-presented-owner-art/overlay/data/rights/toy-presented.json
  - tools/check/controls/rights-presented-owner-art/overlay/docs/RIGHTS.md
  - tools/check/controls/rights-presented-owner-art/overlay/tools/present/planted.c
  - tools/check/controls/rights-presented-owner-art/overlay/tools/present/planted_frame.c
  - tools/check/files.cmake
  - tools/check/integrity.cmake
  - tools/check/rights-lib.cmake
  - tools/check/steps/c-build.sh
  - tools/check/steps/important-gates.sh
  - tools/check/steps/pkg-install.sh
  - tools/check/steps/release-assets.sh
  - tools/pcm/CMakeLists.txt
  - tools/pcm/ivs_refpcm.h
  - tools/present/CMakeLists.txt
  - tools/present/present.c
  - tools/present/present.h
  - tools/present/present_run.c
covered_digest: "v4:sha256:8046bcb219d16e90a30415fa2e80e2ba0834a05d745427eb09a2a79b42b32fa7"
behavior_unverified: 0
overrides_applied: 0
gaps: [] # none — every must-have was confirmed by a command run in this session
deferred: [] # nothing here is scheduled for a later phase; the one look act is handoff H16-2, recorded
advisory: [] # no new-scope unevidenced findings (this is an initial verification, not a re-verification)
behavior_unverified_items: []
coincidental_reliance_items: []
stated_limits:
  - id: F-02 / T-23-11
    severity: low
    detail: "a path containing a newline makes one refusal print two stderr lines, so the page's 'exactly one stderr line' shape is false for control-byte paths; open below config block_on=high, reproduced here"
    met_a_must_have: false
  - id: F-03 / WR-01
    severity: medium
    detail: "the containment root is the configure-time work tree (IVS_PRESENT_TREE_ROOT=${PROJECT_SOURCE_DIR}), so a SECOND checkout is physically outside it and is accepted; recorded limit in tools/present/present.c's header and tools/present/CMakeLists.txt"
    met_a_must_have: false
  - id: removal-negative-half
    severity: low
    detail: "the identity check's negative half (a file replaced between create and removal is not unlinked) cannot be interposed on without a race; the positive half is observed on a file this run created"
    met_a_must_have: false
  - id: extension-pairing
    severity: low
    detail: "--frame-out accepts .wav and --audio-out accepts .ppm: the page's token block is generic, and a stricter pairing would be a page amendment"
    met_a_must_have: false
  - id: runner-frame-export-doc
    severity: low
    detail: "runner/frame_export.h carries a now-incomplete 'ivs-run --frame-ppm' sentence; correcting it would fail criterion 3's empty runner/ diff, so it waits for the next phase that may touch runner/"
    met_a_must_have: false
  - id: refs-dotdot-spelling
    severity: low
    detail: "refs/../runner/x.ppm is refused by the tool but no committed id asserts that spelling (23-REVIEW.md observation, not a finding)"
    met_a_must_have: false
human_verification:
  - test: "A person loads the owner's EXEC/GROM/CART and looks at the PPM picture and listens to the WAV sound this limb writes"
    expected: "the picture is the one their program intends and the sound is the one it intends"
    why_human: "a judgement of one person's observation on one day; a tool reads only the P6/RIFF headers, the sizes and non-emptiness"
    disposition: "NOT REQUIRED HERE — this is handoff row H16-2, already recorded with `evidence: none`; `handoffs=9` is unchanged and no exit criterion of this phase names it"
---

# Phase 23: A Way to Look — Verification Report

**Phase Goal:** A person can see and hear their own content's run through one documented,
build-only, operator-local command, without shipping a host and without weakening a single
refusal.
**Verified:** 2026-11-28T18:34:54Z at `9540d08a9801684e938acb8a30d7f83daf165ccc`
**Status:** passed
**Re-verification:** No — initial verification
**Requirement:** `TOOL-10` · **Exit:** `exit B — the list is closed, nothing was decided`

**Which commit is "the phase's close".** Plan 23-02 recorded `beecd856` as its own close. The
phase did not stop there: `22476c02` closed the eleven code-review findings, `945e9b91` recorded
their dispositions, `31e97eea` closed the security audit's one `high` finding (`F-01`) and
`9540d08a` recorded its closure. All five are phase work touching `tools/present/`, so this
report verifies at **`9540d08a`** (= `HEAD`, worktree clean, no stashes) and names `beecd856`
wherever a figure was taken at plan 23-02's boundary. The phase baseline is `07e0b026`, the last
commit before the phase's first planning commit; the phase's content diff is
`07e0b026..9540d08a` = **82** paths (68 outside `.planning/`).

> Every number below was printed by a command I ran in this session, on this tree. No figure is
> copied from a SUMMARY, a REVIEW or a SECURITY record; where a record's figure disagrees with
> the tree, the record is quoted as the record and the measurement is the finding. One such
> disagreement exists and is recorded under **Stated limits** (F-02's second-line claim is
> reproduced, not taken on trust).

## Goal Achievement

### Observable Truths (the five ROADMAP criteria + the milestone invariants)

| # | Truth | Status | Evidence I produced |
|---|---|---|---|
| 1 | `docs/presenting.md` committed before `tools/present/` exists, with the ancestry proof and the five frozen contents | ✓ VERIFIED | `a01da9b1` adds exactly 1 path (`docs/presenting.md`); 0 `tools/present/` paths in its 3040-path tree; `git merge-base --is-ancestor a01da9b1 cc82530e` rc 0 |
| 2 | At most two named files; three refusals each beside its positive; three committed ids on test-made zero-filled images; no case reads a pixel, a sample or a digest | ✓ VERIFIED | all six `present` ids green in my own suite run; `or_img` = `dd if=/dev/zero`; the only output reads are `P6`, `45806`, `RIFF`, `48000`, `44 + 2n`, non-emptiness |
| 3 | No runner code linked; a runner-linking stand-in rejected; empty `runner/` diff; the two owner-content blocks name exactly five options with the guard before `ex_create` | ✓ VERIFIED | `nm -P`+`norm()`: 0 `ivs_runner_` in `ivs-present`, 24 in `ivs-run`, 0 in `ivs_flatwrap`; `git diff --name-only 9586a66..9540d08a -- runner/` empty; guard 1541 < call 1542; the blocks name 5 options |
| 4 | Rights row, `rights.ids`, `docs/RIGHTS.md` and the naming scope in ONE commit, an ancestor of the first `tools/present/` source; `rights-pinned` 4/4 | ✓ VERIFIED | `3726e9e7` carries all four (17 paths); `merge-base --is-ancestor 3726e9e7 cc82530e` rc 0; gate line `rights-pinned=4/4 rights=21 rights-cleared=1` |
| 5 | Build-only: `prefix-files=11`, `pkg-install` selftest planting the binary and refusing it, a `release-assets` case doing the same, no new binary extension or ignore line, no tracked frame/audio/trace/disassembly artifact | ✓ VERIFIED | `prefix-files=11` on the gate line and in the inventory; `present-absent` → `pkg-inventory-extra: bin/ivs-present`; `present-unlisted-member` → `release-assets-extra-member: bin/ivs-present` with both negatives required not to fire; `binary-ext.txt` and `.gitignore` absent from the phase diff; 0 tracked `.ppm/.wav/.vraw/.ivst` |
| 6 | `steps=38` | ✓ VERIFIED | gate `steps=38/38`; `ls tools/check/steps/*.sh \| wc -l` = 38 |
| 7 | `faults=238` | ✓ VERIFIED | gate `fault-runs=238 faults=238/238`; sum over `data/expected/faults/*.ids` (12 files) = 238 |
| 8 | `goldens=29` | ✓ VERIFIED | gate `goldens=29`; `ls data/golden/ \| wc -l` = 29 |
| 9 | `prefix-files=11` | ✓ VERIFIED | gate `prefix-files=11`; `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` = 11 |
| 10 | `handoffs=9` | ✓ VERIFIED | gate `handoffs=9`; `awk '!/^#/ && NF' data/expected/handoffs.ids \| wc -l` = 9 |
| 11 | `rights-pinned=4/4` | ✓ VERIFIED | gate `rights-pinned=4/4` |
| 12 | `claims=29` | ✓ VERIFIED | gate `claims=29`; `data/claims.json` holds 29 claims; `data/expected/claims.ids` = 29 |
| 13 | `provisional=28` | ✓ VERIFIED | gate `provisional=28`; `data/claims.json` = 28 `provisional` + 1 `established` |
| 14 | The tree is in Exit B | ✓ VERIFIED | the Exit B pair is what the gate printed — `claims=29 provisional=28`; `TOOL-10` is `Complete` in `.planning/REQUIREMENTS.md`'s coverage table and mints no claim |
| 15 | The runner's six derived-art refusals are byte-identical | ✓ VERIFIED | `git diff --name-only 9586a66..9540d08a -- runner/` = 0 paths (so every byte of `runner/` is the Phase 21 close's); the six options (`--frame-ppm`, `--video-raw`, `--audio-raw`, `--psg-log-out`, `--audio-wav`, `--update-golden`) are driven green by `runner-process.cart-user.refuse-derived` |

**Score:** 15/15 must-haves verified — 5 ROADMAP criteria + 10 milestone invariants; 0
present-and-behavior-unverified; 0 overrides.

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `docs/presenting.md` | the frozen oracle, committed alone | ✓ VERIFIED | `a01da9b1`, 1 path, 179 lines; 3040 paths in that tree and 0 under `tools/present/`; heading order `## Refusal tokens` (85) < `## Liveness guards` (117) |
| `tools/present/present.c` | CLI, CI refusal, output policy, removal by identity | ✓ VERIFIED | 669 lines; one create site (`openat` at `:351`), reached from exactly two call sites (`:582`, `:611`) |
| `tools/present/present_run.c` | the machine drive and the capture | ✓ VERIFIED | 488 lines; every capacity from `ivs_info` |
| `tools/present/present.h` | the cross-TU seam, the two caps, the palette label | ✓ VERIFIED | 87 lines; `PR_FRAMES_MAX 3600u`, `PR_BYTES_MAX 4194304u` |
| `tools/present/CMakeLists.txt` | target + sources list, NO install rule | ✓ VERIFIED | `grep -n install` finds only prose; the link line names `ivs_core ivs_refpcm ivs_warnings ivs_san` and neither `ivs_runner_lib` nor `ivs_core_internal` |
| `data/rights/presented-owner-art.json` | `owner-local-only`, `source: null`, `taken: nothing`, the two tokens | ✓ VERIFIED | read whole: all five fields as specified |
| `data/expected/rights.ids` | the row's inventory line | ✓ VERIFIED | `presented-owner-art` on line 26 |
| `docs/RIGHTS.md` | the row's page row | ✓ VERIFIED | line 48, `owner-local-only`, `item` verbatim |
| `tools/present/` absent from the prefix | build-only | ✓ VERIFIED | `prefix-files` = 11 and none of the eleven is under `bin/` |

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `docs/presenting.md` | `tools/present/present.c` | page authored before the code (the oracle relation) | ✓ WIRED | `merge-base --is-ancestor a01da9b1 cc82530e` rc 0; the tool's three token literals equal the page block's three, both directions empty, and `runner-process.present.surface` proves both directions live with doctored pages |
| `data/rights/presented-owner-art.json` | the first presented byte | one commit before any `tools/present/` path | ✓ WIRED | `3726e9e7` → `cc82530e`, rc 0 |
| `docs/presenting.md` | `tools/check/rights-lib.cmake`'s exact-page set | the naming limb's scope (eleven pages) | ✓ WIRED | `rights-lib.cmake:428` lists `docs/presenting.md`; `rights-naming-ledger-pages` gained a fourth `EXPECT` line plus the planted overlay, and the control is green |
| `tools/present/` | the gate | `c-build` sources list, `pkg-install` `present-absent`, `release-assets` `present-unlisted-member`, three registry rows | ✓ WIRED | 3 `present` rows in `important-gates.ids` (950–952), `gates` 160 → 161, `lines` 435 → 438; `pkg-selftest=22/22`, `release-selftest=14/14` |
| `ivs-present` | `ivs_core` + `ivs_refpcm` only | the link line | ✓ WIRED | `nm -u ivs-present \| grep runner` = 0; `nm -P` names 977 / `ivs_` 181 / `ivs_runner_` **0** |

### Data-Flow Trace (Level 4)

| Artifact | Data variable | Source | Produces real data | Status |
|---|---|---|---|---|
| the `.ppm` | the last whole video slot `ivs_machine_run` delivered | `ivs_machine_run` → `last_slot` → `ivs_frameppm_convert` | yes — the accepted run writes a 45,806-byte `P6` = `ivs_frameppm_bound(159, 96)` | ✓ FLOWING |
| the `.wav` | the PCM blocks the run delivered | `ivs_machine_run` → `ivs_refpcm_feed` → `ivs_refpcm_wav_header` | yes — `RIFF` at 48000, 44 + 2n bytes; 4,158,998 bytes at 2596 frames | ✓ FLOWING |
| the palette | the operator preview palette | `ivs_frameppm_palette`, labelled `not STIC colour data` | yes — a label, frozen by the page and carried in the tool's own header comment | ✓ FLOWING |

No value's chain ends in a static return, a literal or a mock: both outputs are produced by a
real machine run of the caller's images, and the sizes are measured, not declared.

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| the whole gate at the close commit | `sh tools/gate.sh` | rc 0, `gate-time total=82`, `gate: PASS …` (full line below) | ✓ PASS |
| the six `present` ids | `sh tests/runner-process-tap.sh "$PWD" … ivs-present` | `ok 163 …168`, `# suite=runner-process executed=170 skipped=3 failed=0`, rc 0, 31.8 s | ✓ PASS |
| the link closure, by hand | `nm -P` + the suite's `norm()` recipe | `ivs-present` 977 names / 181 `ivs_` / **0** `ivs_runner_`; `ivs-run` 2755 / 298 / **24**; `ivs_flatwrap` 187 / 7 / **0** | ✓ PASS |
| `runner/` untouched | `git diff --name-only 9586a66 9540d08a -- runner/` | empty (0 paths) | ✓ PASS |
| `refs/` is the ignored exception | `git check-ignore -v refs/present-probe.ppm` | `.gitignore:2:/refs/` | ✓ PASS |
| F-02 reproduced rather than quoted | `ivs-present` with an existing path containing `\n` | rc 1, **2** stderr lines, token `present-output-exists` | ✗ (the page's one-line shape) — stated limit, no must-have |
| no tracked presented artifact | `git ls-files \| grep -E '\.(ppm\|wav\|vraw\|ivst)$'` | 0 (also 0 for `psglog\|dis\|ivsd`) | ✓ PASS |

The gate's own pass line at `9540d08a` (the authority for every token above):

```
gate: PASS steps=38/38 controls=418/418 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=738 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3062 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=67 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3062 history-commits=1 gates=161 lines=438 input-rows=31 input-policies=11 input-profile-fields=31 files=3062 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=21 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=22/22 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=14/14 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5126 tests-executed=5120 tests-skipped=6 tests-missing=0 docs=68 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

`tracked`/`files`/`hygiene-files` read **3062** here and not the `3060` of `beecd856`, because
four phase records were added after plan 23-02 closed. Those three tokens are asserted in no
direction (PLAN-LESSONS lesson 32 clause 2); the eight the phase pins are unmoved.

## Criterion 1 — the page precedes the tool, and it holds the five frozen contents

**Ordering, proved by three commands and not by presence.**

```
$ git log --diff-filter=A --format='%H %ci' -- docs/presenting.md
a01da9b1823d3e9c29162bd1dfe07cd017cd4c04 2026-11-28 12:11:29 -0500
$ git show --pretty=format: --name-status a01da9b1
A       docs/presenting.md
$ git ls-tree -r --name-only a01da9b1 | wc -l            # 3040 (the commit's tree is not empty)
$ git ls-tree -r --name-only a01da9b1 | grep -c '^tools/present/'   # 0
$ git log --diff-filter=A --format='%H %s' -- tools/present/
cc82530ed7505a13f6e9a274ee22349da677cbc7 2026-11-28 12:29:26 -0500 feat(23-02): the presentation limb end to end, …
$ git merge-base --is-ancestor a01da9b1 cc82530e ; echo $?   # 0
```

**Both shas, as criterion 1 names them:**

- doc commit **`a01da9b1823d3e9c29162bd1dfe07cd017cd4c04`** — adds **exactly one** path, and that
  path is `docs/presenting.md`; its tree holds **3040** paths, **0** of them under `tools/present/`.
- first tool commit **`cc82530ed7505a13f6e9a274ee22349da677cbc7`** — the first commit that adds
  any path under `tools/present/`, 18 minutes after the page.
- `git merge-base --is-ancestor a01da9b1 cc82530e` → **rc 0**.

**The five frozen contents, as greppable literals on the page** (each count is a `grep -c -F`):

| Frozen content | Literal | Count |
|---|---|---|
| the command surface | `--exec` `--grom` `--cart` `--frames` `--frame-out` `--audio-out` (six options, no scenario argument) | 2 / 2 / 2 / 3 / 2 / 2 |
| the containment rule | "an output whose physical parent lies inside the work tree and not under `refs/`", with `refs/` and `physical parent` named | 6 / 1 |
| the palette label | `not STIC colour data` | 1 |
| the never-evidence sentence | `a picture or a sound a person judges is never evidence` | 1 |
| the non-reversal statement | "It is not a D-31 reversal" (the section `## What this limb is not`) | 2 (`:159`, `:163`) |

The freeze is also a mechanism, not only prose: `runner-process.present.surface` digests every
byte above `## Amendments` and compares it with the pinned
`cba35fb21d7b41c6a97e4638501b4fe12c8d579dd2ef9ce283a888fdba0828e4`, with a doctored-copy
stand-in that must move it. That closes `23-REVIEW.md`'s IN-05 and is why an edit above the line
now fails an id rather than a reader's memory.

## Criterion 2 — at most two files, three refusals beside their positives, nothing read

**Proved by running it**, not by reading the case. My own suite run:

```
ok 163 runner-process.present.neg.present-output-tree
ok 164 runner-process.present.neg.present-output-exists
ok 165 runner-process.present.neg.present-output-extension
ok 166 runner-process.present.surface
ok 167 runner-process.present.link-closure
ok 168 runner-process.present.d31-non-regression
# suite=runner-process executed=170 skipped=3 failed=0
```

**At most two files.** The tool has exactly one create site —
`openat(t->dir_fd, base, O_WRONLY|O_CREAT|O_EXCL|O_NOFOLLOW|O_CLOEXEC, 0666)` at
`tools/present/present.c:351`, inside `pr_create_at`, reached from exactly two call sites
(`:582` the picture, `:611` the sound). There is no other `creat`/`fopen`/`open`-for-write in
`tools/present/`. The accepted `refs/` limb asserts both files exist and nothing else appears.

**Each refusal beside its positive, in the id that owns it:**

| Refusal | Spellings driven | Positive beside it |
|---|---|---|
| `present-output-tree` | `<root>/build/…` (literal), `<root>/tools/../build/…` (`..`), a symlink to `<root>/build` (symlink), `<root>/build/nodir/…` (unresolvable parent, CR-01's limb), and the parent swapped mid-run for a symlink into `runner/` (F-01's limb) | the `refs/` write that must succeed — asserted `P6`, 45,806 bytes, `RIFF`, 48000, 44 + 2n |
| `present-output-exists` | an existing file, and a dangling symlink | a fresh path that must be created (both files non-empty) |
| `present-output-extension` | `out.txt`, `out.PPM`, `out` | the `.ppm`/`.wav` pair that must be accepted |

Each refusal also asserts the absence of the *other* output, which is what makes "both outputs
are decided before either is opened" observable rather than claimed.

**Zero-filled images the test makes, never an owner image.** `or_img` is
`dd if=/dev/zero of="$1" bs="$2" count=1` (`tests/runner-process-tap.sh:2122`); the cases call it
for an 8192-byte EXEC and a 2048-byte GROM under `$tmp/pr`. A grep of the whole six-id region for
`data/images`, `images/`, `owner`, `sha256sum`, `shasum`, `md5` returns one comment mentioning the
owner-run cases and one `cmake -E sha256sum` over `$tmp/pr/page.prefix` — the **page**, not an
output.

**No committed case reads a pixel, a sample or a digest of either output.** The complete set of
reads of the two output files across the six ids:

```
head -c 2  …ppm                          -> 'P6'
wc -c      …ppm                          -> 45806  (= ivs_frameppm_bound(159, 96))
head -c 4  …wav                          -> 'RIFF'
od -An -tu4 -j24 -N4 …wav                -> 48000
wc -c      …wav  (>= 44 and (n-44) % 2 == 0)
-s         both                          -> non-emptiness
```

plus `cmp -s "$tmp/pr/exists.ppm" …before`, which compares a file **the test wrote with
`printf 'keep this file\n'`** against its own copy — the byte-identity half of the exists
criterion, not a reading of an output. Those are exactly the four readings the page permits.

## Criterion 3 — no runner code, a stand-in that fires, an untouched `runner/`

**The artifact's import set, by hand.** I copied the suite's `norm()` recipe onto `nm -P` (the
`-P` is load-bearing on this host: BSD `nm` prints the address first, so bare `nm` makes the
predicate read a hex number and match nothing):

```
build/dev/tools/present/ivs-present   names=977  ivs_=181  ivs_runner_=0
build/dev/runner/ivs-run              names=2755 ivs_=298  ivs_runner_=24   <- the stand-in, must fire
build/dev/tools/flatwrap/ivs_flatwrap names=187  ivs_=7    ivs_runner_=0    <- second negative
nm -u build/dev/tools/present/ivs-present | grep -c runner   -> 0
```

977 names and 181 `ivs_` names make the predicate non-vacuous; 24 on `ivs-run` proves it can
fire; 0 on `ivs_flatwrap` proves it is not matching everything. The link line confirms the
mechanism: `target_link_libraries(ivs_present PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san)`,
with `runner/frame_export.c` **compiled in** as a source and neither `ivs_runner_lib` nor
`ivs_core_internal` anywhere in the file.

**The empty `runner/` diff across the phase:**

```
$ git diff --name-only 9586a66b832d9356fa2cb78407e3411d8c6b15d0 9540d08a9801684e938acb8a30d7f83daf165ccc -- runner/
<empty>   (0 paths)
```

**The two owner-content refusal blocks still name exactly the five derived-art options**, and the
guard is still before the instance is created:

```
runner/main.c:764   if (frame_ppm_path != NULL || video_raw_path != NULL) {     -> --frame-ppm --video-raw
runner/main.c:776   if (audio_raw_path != NULL || psg_log_path != NULL || …) {  -> --audio-raw --audio-wav --psg-log-out
runner/exec.c:1541  ex_observe(&x, IVS_RUNNER_OBS_HARNESS_FAIL, "frame-ppm-user-content");   <- the guard
runner/exec.c:1542  } else if (ex_create(&x) && ex_load_all(&x)) {                          <- the CALL SITE
```

`1541 < 1542`. The only textual occurrence of `frame-ppm-user-content` in `runner/exec.c` is that
statement, so IN-04's anchoring on the statement rather than the first mention is real and not
cosmetic (`grep -n 'frame-ppm-user-content' runner/exec.c` prints one line). The two blocks are
extracted with the pin's own `rec_block` awk and name the five options in the fixed order the
page and the runner document; the `--record-input`/`--replay-input` exclusion is asserted.

## Criterion 4 — the rights row lands in one commit, before any presented byte

```
$ git show --pretty=format:'%H %s' --name-status 3726e9e7
3726e9e78abeee5542ba4f98bbe4b53765567b6a feat(23-02): the presented-art rights row lands before the first presented byte
A  data/rights/presented-owner-art.json
M  data/expected/rights.ids
M  docs/RIGHTS.md
M  tools/check/rights-lib.cmake        <- the widened naming scope (eleven pages)
M  tools/check/files.cmake
M  tools/check/controls/rights-naming-ledger-pages/EXPECT
A  tools/check/controls/rights-naming-ledger-pages/overlay/docs/presenting.md
A  tools/check/controls/rights-presented-owner-art/…   (CHECK, EXPECT, FORBID, five overlays)
M  data/expected/controls/rights.ids
                      … 17 paths in total
$ git merge-base --is-ancestor 3726e9e7 cc82530e ; echo $?     # 0 — ancestor of the first tools/present/ source
```

**The row, read whole:** `disposition` `owner-local-only`, `source` `null`, `taken` `nothing`,
`tokens` `["presented-art", "presented-frame"]`, `item` "a presented picture or sound of an owner
run" verbatim in `docs/RIGHTS.md:48` and `presented-owner-art` on `data/expected/rights.ids:26`.

**The widened scope is live, not assumed.** `rights-lib.cmake`'s `pages` set now holds eleven
pages including `docs/presenting.md`; `rights-naming-ledger-pages`'s `EXPECT` gained a fourth
line (`FAIL rights-token: toy-image docs/presenting.md`) and a planted overlay page, and the
control is green in my gate run (`control ok   rights-naming-ledger-pages`). The 20 refused and
owner-local tokens of `data/rights/*.json` read 0 on the page, so the widening moves no finding.

**`rights-pinned` stays 4/4** on the gate line, and `rights=21` (20 → 21) is exactly the one new
row: this phase makes no rights grant, so no `cleared` row was written and `rights-cleared=1` is
Phase 21's.

## Criterion 5 — build-only, and nothing it touches moves

| Clause | Measurement | Status |
|---|---|---|
| `pkg-install-files.ids` stays 11 | `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` = **11**; gate `prefix-files=11`; the eleven paths are the five headers, the four cmake files, `lib/libivs_core.a` and `share/doc/ivs/LICENSE` — no `bin/` entry | ✓ |
| a `pkg-install` selftest that the binary is absent | `present-absent` (`data/expected/pkg-selftests.ids`): `cp -R` the prefix, `printf 'x' > bin/ivs-present`, and require `-- FAIL pkg-inventory-extra: bin/ivs-present`; gate `pkg-selftest=22/22` | ✓ |
| one `release-assets` case refuses it as an archive member | `present-unlisted-member`: a synthetic `install` archive carrying an extensionless `bin/ivs-present` must print `release-assets-extra-member: bin/ivs-present` **and** must not print `release-assets-binary-member` or `release-assets-missing-member`; gate `release-selftest=14/14` | ✓ |
| no new binary extension, no new `.gitignore` line | `git diff --name-only 07e0b026 9540d08a -- tools/check/binary-ext.txt .gitignore` → empty. Both were already there at `07e0b026`: `wav`/`ppm` at `binary-ext.txt:45-46`, `*.wav`/`*.ppm` at `.gitignore:18,20` | ✓ |
| no frame, audio, trace or disassembly artifact tracked | `git ls-files \| grep -E '\.(ppm\|wav\|vraw\|ivst)$'` = **0**; the same over `psglog\|dis\|ivsd\|ivsc-bin` = **0**; gate `binaries-listed=0` | ✓ |
| `steps=38`, `faults=238`, `goldens=29` | gate `steps=38/38 fault-runs=238 faults=238/238 goldens=29`; `ls tools/check/steps/*.sh` = 38; the twelve `data/expected/faults/*.ids` sum to 238; `ls data/golden` = 29 | ✓ |
| the claim count is the tree's exit's | gate `claims=29 provisional=28` = Exit B's pair; `TOOL-10` mints no claim (`data/claims.ids` still 29, `data/claims.json` unchanged in the phase) | ✓ |
| the runner's six derived-art refusals byte-identical | the empty `runner/` diff at `9586a66..9540d08a`; `runner-process.cart-user.refuse-derived` drives all six (`--frame-ppm`, `--video-raw`, `--audio-raw`, `--psg-log-out`, `--audio-wav`, `--update-golden`) green | ✓ |

## The exit is arithmetic, not judgement

**The pair, recomputed from the records and printed by the gate:**

```
data/claims.json      -> 29 claims, 28 with standing == provisional, 1 established
data/expected/claims.ids -> 29 lines
gate pass line        -> "… claims=29 provisional=28 …"
ROADMAP criterion 5   -> Exit B's pair is 29/28 (Exit A's would be 30/29)   -> the tree is in Exit B
```

`TOOL-10` is `Complete` in `.planning/REQUIREMENTS.md`'s coverage table and its own text says it
mints no claim; the tier ceiling the ROADMAP states for this phase is **none**, because the limb
is build-only and its output is operator-local. No software version moved: this phase touches no
path under `core/`.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| `TOOL-10` | 23-01, 23-02 | one documented, build-only, operator-local command to see and hear your own content's run | ✓ SATISFIED | the five criteria above; `docs/presenting.md` + `tools/present/ivs-present` + the three refusals + the rights row + the two packaging proofs |

No orphaned requirement: `REQUIREMENTS.md` maps `TOOL-10` to Phase 23 and both plans declare
`requirements: [TOOL-10]`. `data/expected/important-gates.ids` holds exactly one `TOOL-10` row
counted as covered, and the ten toy overlays carry `| TOOL-10 | Phase 23 | Complete |` in both
toy requirement records.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| `tests/runner-process-tap.sh`, `tools/check/steps/*.sh` | 191, 2115, 2395, 27, 165, 96, 63 | `XXXXXX` | ℹ️ Info | the `mktemp` template of a pre-existing scratch directory — not a debt marker; the same pattern exists unchanged in ten files the phase did not create |
| `tools/present/*` | — | `TODO`/`HACK`/`PLACEHOLDER`/`FIXME`/`TBD`/`XXX` | — | **none found**; no stub return, no empty handler, no console-only path: both outputs are produced from a real run and both caps refuse rather than truncate |

No unreferenced debt marker exists in any file the phase touched, so the debt-marker gate does
not fire and `status: gaps_found` is not triggered by it.

## Stated limits (named as limits, never as passes)

These are the residuals the phase's own records carry, each re-checked here. **None of them
leaves a must-have unmet**, and each is stated so a later phase inherits a fact rather than an
assumption.

1. **`F-02` / `T-23-11` (`low`, open below `block_on: high`)** — a refusal's detail interpolates
   the operator's path with a bare `%s`, so a path containing `\n` prints two stderr lines. I
   reproduced it: with the file already existing,
   `--frame-out "$T/o/a<LF>b.ppm" --audio-out "$T/o/x.wav"` → **rc 1 and 2 stderr lines**
   (`…present-output-exists: the output …/o/a` / `b.ppm already exists`). The three refusals fire
   and each sits beside its positive, so **criterion 2 is met**; the page's separate "exactly one
   stderr line" shape is false for control-byte paths, and no exit criterion names that shape.
   No committed limb uses such a path, so nothing catches it — the security record says so.
2. **`F-03` / `WR-01` (`medium`, recorded limit)** — the containment root is
   `IVS_PRESENT_TREE_ROOT="${PROJECT_SOURCE_DIR}"`, resolved physically at run time and compared
   against each output's physical parent. "The work tree" is therefore *this checkout*: a second
   checkout of the same repository is physically outside it and is accepted (the review
   reproduced a write into a `git archive` copy's tracked `runner/`). Criterion 2 is about "the
   work tree", and within it every spelling is refused; the limit is that the boundary is a
   property of the build, and the tool's header and `tools/present/CMakeLists.txt` say exactly
   that. Resolving from the executable's own location was rejected on the merits: a binary copied
   out of its tree either refuses every output or moves the boundary rather than closing it.
3. **The removal's negative half is unexercised** — "a file replaced between the create and the
   removal is not unlinked" needs a race to interpose on. What *is* observed is the positive
   half: a file this run created is gone after a failed second create. `WR-02`'s uninitialised
   `fstat` read, which was the provable defect under that rule, is fixed (`memset` + flags set
   only after a successful `fstat`).
4. **The extension rule is generic** — `--frame-out` accepts `.wav` and `--audio-out` accepts
   `.ppm`, because the page's token block refuses only names that do not end in either. Being
   stricter than the oracle would be a divergence; a pairing rule is a page amendment and an
   owner decision.
5. **`runner/frame_export.h` keeps a now-incomplete sentence** ("ivs-run --frame-ppm"). It must:
   criterion 3's empty `runner/` diff forbids the doc-comment edit, and that empty diff is what
   makes the "six refusals byte-identical" claim a measurement instead of a promise.
6. **`refs/../runner/x.ppm` is refused but unpinned** by any committed id (a `23-REVIEW.md`
   observation, not a finding: the `refs/` exception is `strcmp(…,"/refs")` or a `"/refs/"`
   prefix, so it is exactly one directory deep).

## The two open records, adjudicated

**`23-SECURITY.md`** — `threats_total 12`, `threats_closed 11`, `threats_open 0`,
`threats_open_non_blocking 1`, `findings_open.low 1`, `findings_accepted.medium 1`. The one
`high` (`F-01`: the output's parent swapped during the run, which put presented bytes of an owner
run into a tracked `runner/` with the gate green) is **closed** in `31e97eea` by holding the
approved parent as an `O_DIRECTORY` descriptor across the run and creating with
`openat(…, O_EXCL|O_NOFOLLOW)` plus an identity re-check — and the committed limb that swaps the
parent mid-run asserts no file appears in the tree and the tool does not report success. I did not
re-run that race (it is a 3.4 s timed limb inside id 163, which my suite run executed green, and
the failure mode if the race were lost is a reported failure, not a false pass, by the case's own
first assertion). The residual `low` is `F-02` (limit 1 above); the accepted `medium` is `F-03`
(limit 2). **Neither leaves a must-have unmet.**

**`23-REVIEW.md`** — 11 findings, `fixed: 11`, `declined: 0`, `status: fixed`, `fix_commit:
22476c02`; the two behaviours its high and its first medium named (CR-01's untokened containment
refusal, CR-02's unperformed header cross-check) are now ids: id 163 gained limb (b2) asserting
the tree token and exit 1 for an unresolvable parent, and `present_run.c` reads the slot header's
`index`/`width`/`height` and refuses a mismatch. Both are green in my run. **No finding leaves a
must-have unmet.**

## The plan's six verify-command defects — a planning lesson, not a phase failure

Each was reported by the executor and worked around; I re-checked all six against this tree, and
all six are real defects **in the plan text**, none in the delivered work:

| # | Plan's command | What the tree actually is |
|---|---|---|
| 1 | `build/dev/tools/pack/ivs-pack` and `build/dev/host/libivs_retro.so` (`23-02-PLAN.md:782`, `:1015`) | `build/dev/tools/pack/ivs_pack` (no hyphen; the target is `ivs_pack`) and, on Darwin, `libivs_retro.dylib`. I ran the suite with the two paths `CTestTestfile.cmake` passes and it is green |
| 2 | `grep -E '^(not ok\|ok) runner-process\.present'` and `grep -q -x -F -e 'ok runner-process.…'` | the TAP line is `ok <n> <id>` (`tests/runner-process-tap.sh`), so a pattern anchored at `^ok runner-process` matches **nothing even when the case passes** — a false negative on a green suite |
| 3 | requires `control ok   _good/pkg-install` | no control has `pkg-install` as its `CHECK` (`grep -l '^pkg-install' tools/check/controls/*/CHECK` → 0 files), and the step says so itself: it needs a built tree. The line the block greps for cannot exist |
| 4 | `ROOT=.` for the two packaging steps | `tools/check/steps/pkg-install.sh:103` does `cd "$ROOT"` and later `(cd "$pb/lib" …)`/`(cd "$T/ar.inst" …)` subshells, so a repository-relative `ROOT`/`CHECK_DIR` stops resolving after the `cd`. Absolute paths (what `tools/gate.sh` passes) are required |
| 5 | predicts `tests-expected=5120`, `tests-executed=5114` (`23-02-PLAN.md:1017`) | the gate prints **`tests-expected=5126 tests-executed=5120`**: the inventory grew by six ids and the stat is ids × **two** presets, so +12; the predicted pair is absent from the line |
| 6 | a comment line inside `rights-presented-owner-art/FORBID` | `tools/check/run-controls.sh` reads **every** non-empty `FORBID` line as a forbidden token and matches it as a substring, so a comment there becomes a third, unmatchable token. The committed `FORBID` holds exactly `rights-pinned-stale` and `rights-pinned-malformed`; the note lives in `CHECK` |

**Judgement.** The work is right independently of those commands: the gate is green at the close
commit under the commands that exist, every figure in the two SUMMARYs that a broken block touched
was re-measured here, and each defect's realism is exactly why the executor could not have
"passed" the block. The lesson for planning is narrow and worth recording: **a plan's verify
block is code and needs the same facts as code** — a path read from the build system rather than
assumed, a result format read from the printer rather than imagined, a control that a step can
actually accept, an absolute `ROOT` for any step that changes directory, a count that names its
multiplier, and a parser's own reading rule before writing a parser input.

## Deferred Items

None. Every criterion is confirmed. The one act a tool cannot perform — a person looking at the
picture and listening to the sound — is handoff `H16-2`, already recorded with `evidence: none`,
and `handoffs=9` is the invariant that says no new row was minted for it.

## Not required here: a human verdict

`H16-2` is the phase's only human judgement, it is a **recorded handoff row** rather than a
verification item, `handoffs=9` is unchanged, and **no exit criterion of this phase names it** —
the page itself says "a look or a listen through it is never evidence and is not an exit criterion
of any phase". It is therefore not re-asked, not counted against this score, and not a reason to
withhold a verdict. What the phase does instead is make the act possible (one build-only binary,
two named files, three refusals) and keep every oracle a tool can judge inside the gate.

## Gaps Summary

No gaps. All five ROADMAP criteria and all ten milestone invariants were confirmed by commands run
in this session at `9540d08a`: the page precedes the tool by an ancestry proof and holds the five
frozen contents; the three refusals each fire beside a positive on zero-filled images the test
makes, and no committed case reads a pixel, a sample or a digest of either output; the built
artifact carries 0 `ivs_runner_*` names while the stand-in carries 24, and `runner/` is
byte-identical to the Phase 21 close with the guard still at 1541 before the call at 1542; the
rights row, its inventory line, its page row and the widened naming scope are one commit that
precedes the first `tools/present/` source, with `rights-pinned=4/4`; and the limb is build-only
with `prefix-files=11`, both packaging proofs planted and refused, no new extension or ignore
line, no tracked presented artifact, and `steps=38`, `faults=238`, `goldens=29`, `handoffs=9`,
`claims=29`, `provisional=28` unmoved. The two open records (one `low` security finding, one
accepted `medium` limit, eleven fixed review findings) leave no must-have unmet and are recorded
as stated limits.

---

_Verified: 2026-11-28T18:34:54Z_
_Verifier: Claude (gsd-verifier)_
