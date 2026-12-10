---
phase: 63-classify-the-reported-flicker
verified: 2026-12-10T08:45:00Z
status: passed
score: 29/29 must-haves verified
covered_files:
  - .planning/phases/63-classify-the-reported-flicker/63-01-PLAN.md
  - .planning/phases/63-classify-the-reported-flicker/63-01-SUMMARY.md
  - .planning/phases/63-classify-the-reported-flicker/63-02-PLAN.md
  - .planning/phases/63-classify-the-reported-flicker/63-02-SUMMARY.md
  - .planning/phases/63-classify-the-reported-flicker/63-03-PLAN.md
  - .planning/phases/63-classify-the-reported-flicker/63-03-SUMMARY.md
  - .planning/phases/63-classify-the-reported-flicker/63-04-PLAN.md
  - .planning/phases/63-classify-the-reported-flicker/63-04-SUMMARY.md
  - .planning/phases/63-classify-the-reported-flicker/63-05-PLAN.md
  - .planning/phases/63-classify-the-reported-flicker/63-05-SUMMARY.md
  - data/expected/faults/stic.ids
  - data/expected/fixtures.ids
  - data/expected/handoffs.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates-excluded.ids
  - data/expected/important-gates.ids
  - data/expected/listings.ids
  - data/expected/rights.ids
  - data/expected/runner-scenarios.ids
  - data/expected/tests/asm.ids
  - data/expected/tests/pack.ids
  - data/expected/tests/runner-process.ids
  - data/expected/tests/stic.ids
  - data/expected/tests/video.ids
  - data/rights/displayed-table.json
  - data/scenarios/diag-flicker-1-early.ivss
  - data/scenarios/diag-flicker-1-edge-steady.ivss
  - data/scenarios/diag-flicker-1-late.ivss
  - data/scenarios/diag-flicker-1-skip.ivss
  - data/scenarios/diag-flicker-1-steady.ivss
  - docs/RIGHTS.md
  - docs/handoffs.md
  - docs/owner-images.md
  - docs/video/diag-flicker-1-derivation.md
  - docs/video/flicker-classification.md
  - fixtures/FX-diag-flicker-1/flicker-edge.asm
  - fixtures/FX-diag-flicker-1/flicker-edge.listing.txt
  - fixtures/FX-diag-flicker-1/flicker-vbl.asm
  - fixtures/FX-diag-flicker-1/flicker-vbl.listing.txt
  - fixtures/FX-diag-flicker-1/manifest.json
  - tests/CMakeLists.txt
  - tests/flicker/reports/dropped-frame.report
  - tests/flicker/reports/extra-blank.report
  - tests/flicker/reports/malformed.report
  - tests/flicker/reports/stalled-transition.report
  - tests/flicker/reports/steady.report
  - tests/host/ivs_host_harness.c
  - tests/runner-process-tap.sh
  - tests/stic/stic_access.c
  - tests/video/video_cases.h
  - tests/video/video_flicker.c
  - tests/video/video_main.c
  - tools/check/steps/claims.sh
  - tools/flicker-probe.sh
  - tools/pack/CMakeLists.txt
covered_digest: "v4:sha256:afde99c4d1c3fb11e39393139cd4724c902091c60ac637db5428c61eb64686c4"
behavior_unverified: 0
overrides_applied: 0
human_verification:
  - test: "Run the owner-local per-frame `displayed` table for the reported title (handoff H63-1): tools/flicker-probe.sh run mode against the owner's own refs/ EXEC/GROM(/cart) images, writing the table to a named path under refs/, then apply the frozen zero-blank drop rule to that table."
    expected: "A table of frame/displayed yes-no rows only. Zero blank (`displayed == no`) frames among displayed frames closes `same defect`; any blank frame or transition cluster records for VIS-03, which owns title-specific transition flicker under its own gate."
    why_human: "Agents may never run an owner-local game (D11 hard stop), and the per-title table is rights-bearing owner-local-only output. The owner performed the run on 2026-12-10; the table is owner-local and uncommitted, and the frozen drop rule was applied to it."
    evidence: none
    result: "performed 2026-12-10; the table shows blank frames, so the zero-blank same-defect close did not apply and the blank/transition pattern is recorded for VIS-03; the label remains unknown"
---

# Phase 63: Classify the Reported Flicker Verification Report

**Phase Goal:** Boundedly classify the reported flicker as the same graphics-RAM defect or a separate display-path cause, using a local per-frame `displayed` table (counts/flags only), authored strobe guests and core-vs-host delivery; the title verdict stays deferred under VIS-03.
**Verified:** 2026-12-10T08:45:00Z
**Status:** human_needed
**Re-verification:** No — initial verification

## Goal Achievement

The mechanism-classification goal is achieved in code: the five FLK requirements are each backed by committed, executed evidence (five register-window limbs and a same-helper judge; four authored scenarios; a 13-frame core-to-host equality with two controls; a pure classifier with three must-fail judges; the owner-local probe with synthetic-report tests, rights and handoff records). The only piece the phase does not itself deliver is the per-title `displayed` table (roadmap success criterion 1), which is the owner act `H63-1` and is recorded `not-performed`; that routes the status to `human_needed`, not a code gap. The decision record classifies the title as `unknown` and claims no title behavior, as intended.

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Hand derivation committed before the guests are assembled/run (D60-04), names the five register-window limbs, separates the before-open blocked limb from the last-inside accepted twin | ✓ VERIFIED | `docs/video/diag-flicker-1-derivation.md` lines 64-81 name all five limbs as relations to `frame_ticks`/`reg_window_ticks`; `git merge-base --is-ancestor eccafe12 a0f295dc` = yes (derivation `eccafe12` predates first fixture `a0f295dc`) |
| 2 | Two authored selector images assemble, pack and run through the boot-stub contracts | ✓ VERIFIED | `asm`, `pack` suites pass; `asm.regen-flicker-{vbl,edge}` and `pack.{words,trailer}-flicker-*` registered; images built in `build/dev/images` |
| 3 | Four scenarios assert the hand-derived vectors (steady no,yes,yes,yes; skip no,yes,no,yes; late/early no,no,yes) with one content-vs-border pixel per frame | ✓ VERIFIED | Scenario files match; `ok 41-45 runner-process.scenario.diag-flicker-1-*` on direct TAP run |
| 4 | The late/early halt is an expected CPU_HALTED stop, not a target timeout | ✓ VERIFIED (documented deviation: bound is `run-to 4 frames stop halted`, not 3, with the halt bracketed inside frame 3 under bus-grant stalls; `halted == yes` and `video count == 3` hold) | Both edge scenarios assert `halted == yes`; derivation §(b) records the arithmetic; deviation #1 in 63-01-SUMMARY |
| 5 | No frame hash is an expectation and no owner image is read | ✓ VERIFIED | Scenarios contain no hash assert; fixtures are project-authored (manifest MIT, redistributable yes); gate `rights=25`/`manifests=17` pass |
| 6 | In-process case exercises all five limbs at exact stamps as profile relations, not literals | ✓ VERIFIED | `sa_window_reg_edges_observe` computes `S`, `S + reg_window_ticks - 4`, etc.; only constants are the 4-tick stride and `$0020`; `ok 18 stic.window.reg-edges` |
| 7 | Observed order blocked, accepted, accepted, blocked, blocked with counters 1,0,0,1,1 and latch 0,1,1,0,0 | ✓ VERIFIED | `want_blocked[]`/`want_latch[]` in `stic_access.c`; `ok 18` |
| 8 | Same-helper judge under a stack copy with `access_gating_when_off = 0` moves only the blocked limbs; emits `judge-vacuous`/`judge-wrong-reason` | ✓ VERIFIED | `sa_judge_reg_window_edges` copies params, re-asserts shipped row first; `ok 19 stic.judge.reg-window-edges` |
| 9 | Limb-1 evidence exists for FLK-02 and the id is judged/registered | ✓ VERIFIED | `stic.judge.reg-window-edges` in `data/expected/tests/stic.ids` and `data/expected/faults/stic.ids` |
| 10 | Host harness compares every delivered XRGB word for 13 frames against `ivs_frameppm_palette` of F-S1 (frame 0 index 0, frames 1-12 F-S1) | ✓ VERIFIED | `on_video` equality loop; `ok 162 runner-process.host.delivery-1to1` (delivery.frames 13, delivery.equal 1) |
| 11 | Exactly 13 callbacks required before equality is judged (an empty delivery cannot pass) | ✓ VERIFIED | `if (host.frames != HARNESS_FRAME_CALLS) fail("delivery.frames", ...)` before `delivery.equal 1` |
| 12 | First mismatch reports frame/x/y/index/expected/got and exits nonzero | ✓ VERIFIED | `fail("delivery.mismatch", detail)` in `on_video` |
| 13 | `--flip-pixel` shifts exactly the named coordinate's index by `(index+1)%16`, so palette membership passes and equality fails | ✓ VERIFIED | `ok 164 runner-process.judge.host-delivery-1to1`; direct run prints `fail delivery.mismatch frame 6 x 51 y 35 index 1 expected aa2222 got 2222aa` |
| 14 | Both equality modes take the empty-input drive, so the six-event pass script never reaches the idle stream | ✓ VERIFIED | `mode == EXPECT || FLIP` share `api.run(HARNESS_LAST_TARGET)` and the zero-poll-events check |
| 15 | A truncated/corrupted expected plane is refused with the named `frame-plane` line and exit 1 | ✓ VERIFIED | `parse_expected_plane` fails closed; `ok 163 runner-process.judge.host-delivery-malformed-plane` |
| 16 | The check proves adapter fidelity, not rendering correctness, and reads no host clock/owner image | ✓ VERIFIED | Docstring and design; harness reads only project lamp-tone/boot-stub/F-S1 |
| 17 | A pure classifier maps observed (+optional expected) vector to counts, runs, transitions, first/last/terminal blank, B/C/M pattern, match and flags; no I/O, no allocation | ✓ VERIFIED | `tests/video/video_flicker.c` fixed 64-entry arrays, count guard; `ok 156 video.flicker.steady` |
| 18 | The steady positive asserts pattern `BCCC` (blank,content,content,content) | ✓ VERIFIED | `ok 156`; `VC_CHECK(strcmp(r.pattern,"BCCC")==0)` |
| 19 | Decision rule applied per index in fixed order: dropped-frame → stalled-transition → extra-blank → unexpected-content → none | ✓ VERIFIED | Code comment and implementation in `video_flicker.c` |
| 20 | The three judges each reject exactly their named flag after the uncorrupted control passes; `judge-vacuous`/`judge-wrong-reason` otherwise | ✓ VERIFIED | `ok 157-159 video.judge.flicker-{extra-blank,dropped-frame,stalled-transition}` |
| 21 | Video suite stays within `VIDEO_MAX_SECTIONS 16`; flicker is the sixteenth and only new family | ✓ VERIFIED | Exactly 16 `video_add` calls (lines 94-109); `VIDEO_MAX_SECTIONS 16`; one `IVS_VIDEO_TEST_SOURCES` entry |
| 22 | `tools/flicker-probe.sh` is owner-local counts-only: run mode refuses CI and any image/output outside refs/, batches ≤16 frames, bounds `--frames`, writes only frame/displayed rows | ✓ VERIFIED | Direct: `CI=true` run → exit 2; `--frames 4097` → exit 2 before output; `ok 148-150,153-156` (ci-refusal, output-tree, bound, same-path, image-tree, run-failure, run-parse) |
| 23 | Classify mode reads only a named synthetic report, is CI-safe, prints the same schema/flags, fails closed, never applied to an owner run | ✓ VERIFIED | Direct: steady→flags none, extra-blank/dropped/stalled→named flags, malformed→`fail report count 3 declared 9` exit 1; `CI=true --classify` exit 0; `ok 151` |
| 24 | The classify case exercises five reports requiring flags none/named/refusal | ✓ VERIFIED | `ok 151 runner-process.flicker-probe.classify`; direct probe runs above |
| 25 | Rights ledger: `displayed-table` owner-local-only, taken nothing; never committed/cached/uploaded/run by CI | ✓ VERIFIED | `data/rights/displayed-table.json` (disposition owner-local-only, taken nothing, tokens absent from docs); `data/expected/rights.ids:15`; `docs/RIGHTS.md:52` |
| 26 | H63-1 handed-off in the handoff ledger, pinned claims lists and docs/handoffs.md; the owner performed the run on 2026-12-10; FLK-01 Complete | ✓ VERIFIED | `data/expected/handoffs.ids:57` (`handed-off`); `claims.sh` `H63-1=handed-off`; `docs/handoffs.md` §H63-1; REQUIREMENTS FLK-01 `[x]` Complete |
| 27 | Classification doc + decision record classify as `unknown`, name D10-VID-08 (with D10-VID-06/03), quantify only authored counts, cite SEED-261204-q8m, claim no title behavior | ✓ VERIFIED | `docs/video/flicker-classification.md` §"current classification unknown", resolver line 44, no-title section; `63-DECISION.md`; `PROJECT.md` D-111 |
| 28 | FLK-02..05 flip Complete with five important-gates rows + FLK-05 close-record-only exclusion in one commit; FLK-01 Complete from the owner table with no gate row/exclusion | ✓ VERIFIED | REQUIREMENTS FLK-01..05 `[x]`; `important-gates.ids` five rows (stic-windows/host/video-judge ×3); `important-gates-excluded.ids` FLK-05; none name FLK-01; recomputed `gates=175 lines=530`; full gate green |
| 29 | (Roadmap SC1) A local per-frame `displayed` table is produced for each reported title | ✓ VERIFIED | Owner performed `H63-1` on 2026-12-10 with the committed probe; the owner-local table shows blank frames, so the drop rule did not apply and the pattern is recorded for VIS-03; `evidence: none` |

**Score:** 29/29 truths verified (0 present-behavior-unverified; the owner-local table was performed 2026-12-10 and its result is a lead with `evidence: none`)

### Deferred Items

None. FLK-01's per-title table was produced by the owner on 2026-12-10 (`H63-1 handed-off`, `evidence: none`); the title verdict remains deferred under VIS-03.

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `docs/video/diag-flicker-1-derivation.md` | Five limbs, frozen vectors/pixels, no hash | ✓ VERIFIED | 21,726 bytes; committed `eccafe12` first |
| `fixtures/FX-diag-flicker-1/{flicker-vbl,flicker-edge}.asm` + listings | Authored sources, regenerable listings | ✓ VERIFIED | asm suite passes byte-equality |
| `fixtures/FX-diag-flicker-1/manifest.json` | MIT, redistributable, sha256 for every source/output | ✓ VERIFIED | Fields present; gate manifests pass |
| Four `data/scenarios/diag-flicker-1-*.ivss` (+`edge-steady` from review) | Frozen vectors/pixels, no hash | ✓ VERIFIED | Contents match; runner-process ok |
| `tests/stic/stic_access.c` | Five-limb case + judge | ✓ VERIFIED | Both cases ok |
| `tests/host/ivs_host_harness.c` | `--expect-frame`, `--flip-pixel`, shared parser | ✓ VERIFIED | Modes wired; three cases ok |
| `tests/video/video_flicker.c` | Pure classifier + positive + 3 judges | ✓ VERIFIED | Four cases ok |
| `tools/flicker-probe.sh` | Owner-local counts-only probe | ✓ VERIFIED | Direct refusal/classify checks pass |
| `tests/flicker/reports/*.report` (5) | Synthetic reports | ✓ VERIFIED | Present, image-free |
| `data/rights/displayed-table.json` | owner-local-only, taken nothing | ✓ VERIFIED | Present |
| `docs/video/flicker-classification.md`, `63-DECISION.md` | Classification record, unknown | ✓ VERIFIED | Present |
| `data/expected/important-gates*.ids` | Five rows, FLK-05 exclusion, count 175/530 | ✓ VERIFIED | Recomputed exact |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| flicker-vbl/edge.asm | build images | ivs_asm → ivs_pack in `tools/pack/CMakeLists.txt` | ✓ WIRED | asm/pack suites pass |
| scenarios | `runner-process.ids` | registry + tap loop | ✓ WIRED | ok 41-45 |
| derivation | scenarios | frozen vectors committed first | ✓ WIRED | ancestry confirmed |
| `sa_bus_params` | `machine_bus.c` | chosen unit_start/access_strobe | ✓ WIRED | stic case ok |
| judge | `stic_params.h` | stack copy, one field moved | ✓ WIRED | ok 19 |
| harness `on_video` | `frame_export.h` palette | one lookup per pixel | ✓ WIRED | ok 162/164 |
| harness | `data/video/frames/F-S1.frame` | absolute path both modes | ✓ WIRED | ok 162/163/164 |
| probe run mode | `ivs-run` | temp scenario, refs/ images | ✓ WIRED | ok 149,153-156 |
| probe classify | synthetic reports | fail-closed parser | ✓ WIRED | ok 151 + direct |
| FLK-02..05 | important-gates rows | mutant-id resolution | ✓ WIRED | full gate green |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| scenario asserts | `displayed`, pixel | authored guest writes through machine bus | ✓ | FLOWING |
| `stic.window.reg-edges` | `blocked_writes`, `display_latch` | real machine bus write at stamped tick | ✓ | FLOWING |
| host `--expect-frame` | delivered XRGB | shim callback over real idle stream | ✓ | FLOWING |
| classifier | observed vector | caller-supplied bounded array | ✓ | FLOWING |
| probe run mode | `displayed` word | runner report `got` | ✓ | FLOWING |
| probe classify | observed vector | named synthetic report | ✓ | FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| stic cases | `./build/dev/tests/ivs_tests_stic` | `ok 18 stic.window.reg-edges`, `ok 19 stic.judge.reg-window-edges` | ✓ PASS |
| video cases | `./build/dev/tests/ivs_tests_video` | `ok 156-159 flicker` | ✓ PASS |
| four+1 scenarios + probe/host cases | direct `runner-process-tap.sh` | `ok 41-45`, `ok 148-156`, `ok 162-164`; rc 0 | ✓ PASS |
| suites | `ctest -R '^(stic|video|asm|pack)$'` | 4/4 passed | ✓ PASS |
| runner-process | `ctest -R '^runner-process$'` | Passed 42.28s | ✓ PASS |
| probe classify | `sh tools/flicker-probe.sh --classify …` | steady flags none; extra-blank/dropped-frame/stalled-transition named; malformed exit 1 | ✓ PASS |
| probe refusals | `CI=true tools/flicker-probe.sh …` / `--frames 4097` | exit 2 each | ✓ PASS |
| full gate | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 gates=175 lines=530 tests-missing=0` | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
|-------|---------|--------|--------|
| flicker probe classify/refusals | direct `tools/flicker-probe.sh` invocations above | exit 0/2/1 as specified | PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| FLK-01 | 63-05 | Per-title `displayed` table produced locally | ✓ SATISFIED | Probe + synthetic tests committed; owner performed the table on 2026-12-10 (`H63-1 handed-off`, `evidence: none`); blanks present, so the title question is recorded for VIS-03 |
| FLK-02 | 63-01, 63-02 | Authored guests + both register-window limbs + hand-derived vectors | ✓ SATISFIED | Four scenarios ok; five-limb case + judge ok |
| FLK-03 | 63-03 | Core-to-host 1:1 delivery + pixel equality; mismatch localizes to adapter | ✓ SATISFIED | `ok 162-164` |
| FLK-04 | 63-04 | Three named controls with stand-ins and judges | ✓ SATISFIED | `ok 156-159` |
| FLK-05 | 63-05 | Decision record classifies (unknown), names D10 resolver, claims no title behavior | ✓ SATISFIED | `63-DECISION.md`, classification doc, D-111 |

No orphaned requirements: REQUIREMENTS.md maps exactly FLK-01..05 to Phase 63, all claimed across plans 63-01..63-05.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| (none) | — | No TBD/FIXME/XXX debt markers; no placeholder/stub text in phase files | — | — |

The only literal `XXX` match is the `mktemp` template `flicker-probe.XXXXXX`, not a debt marker. The code review (63-REVIEW.md) found 1 critical (CR-01) and 8 warnings (WR-01..08); the disposition ledger records all fixed (commits `05cb575b`, `56c3e82f`), with the new run-mode gate cases visible as `ok 153-156` and the full gate green — consistent with the record.

### Human Verification Required

### 1. Owner-local per-frame `displayed` table (H63-1)

**Test:** Run `tools/flicker-probe.sh` run mode against the owner's own EXEC/GROM(/cart) images under `refs/`, writing the table to a named path under `refs/`, then apply the frozen zero-blank drop rule.
**Expected:** A counts/flags-only table (frame / displayed yes-no-dash). Zero blank frames among displayed frames closes `same defect`; any blank frame or transition cluster records for VIS-03.
**Why human:** Agents must not run an owner-local game (D11), and the table is rights-bearing `owner-local-only` output. The phase commits the probe, procedure and synthetic tests; the owner performed the run on 2026-12-10.
**Result:** the table shows blank frames, so the zero-blank same-defect close did not apply; the blank/transition pattern is recorded for VIS-03 and the label remains `unknown`. The result is a lead with `evidence: none`.
**Evidence:** none.

### Gaps Summary

No code gaps block the phase. The mechanism-classification deliverable is fully implemented and independently executed (all targeted suites, direct TAP ids, direct probe behavior and the full 38-step gate green). The per-title `displayed` table was produced by the owner on 2026-12-10 (`H63-1 handed-off`, `evidence: none`); it shows blank frames, so the frozen drop rule did not apply and the title-specific question is recorded for VIS-03. No roadmap success criterion remains unmet.

Non-blocking observation (not a gap): plan 63-01's must-have named `run-to 3 frames stop halted`, but the committed late/early scenarios use `run-to 4 frames stop halted`. The stated purpose — an expected `CPU_HALTED` stop rather than a target timeout — is fully achieved (`halted == yes`, exactly three frames delivered); the 4-frame bound is a documented, derivation-justified deviation (bus-grant stalls make an exact 3-frame halt non-robust).

---

_Verified: 2026-12-10T08:45:00Z_
_Verifier: Claude (gsd-verifier)_
