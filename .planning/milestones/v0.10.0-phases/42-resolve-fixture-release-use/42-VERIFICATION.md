---
phase: 42-resolve-fixture-release-use
verified: 2026-12-04T09:33:18.978Z
status: passed
score: 7/7 must-haves verified
covered_files:
  - .planning/REQUIREMENTS.md
  - .planning/phases/42-resolve-fixture-release-use/42-01-PLAN.md
  - .planning/phases/42-resolve-fixture-release-use/42-01-SUMMARY.md
  - .planning/phases/42-resolve-fixture-release-use/42-02-PLAN.md
  - .planning/phases/42-resolve-fixture-release-use/42-02-SUMMARY.md
  - .planning/phases/42-resolve-fixture-release-use/42-03-PLAN.md
  - .planning/phases/42-resolve-fixture-release-use/42-03-SUMMARY.md
  - .planning/phases/42-resolve-fixture-release-use/42-04-PLAN.md
  - .planning/phases/42-resolve-fixture-release-use/42-04-SUMMARY.md
  - .planning/phases/42-resolve-fixture-release-use/42-05-PLAN.md
  - .planning/phases/42-resolve-fixture-release-use/42-05-SUMMARY.md
  - .planning/phases/42-resolve-fixture-release-use/42-REVIEW-DISPOSITION.md
  - .planning/phases/42-resolve-fixture-release-use/42-REVIEW-FIX.md
  - .planning/phases/42-resolve-fixture-release-use/42-REVIEW.md
  - .planning/phases/42-resolve-fixture-release-use/42-SECURITY.md
  - .planning/phases/42-resolve-fixture-release-use/42-VALIDATION.md
  - .planning/phases/43-make-a-moving-object-measurable/43-VALIDATION.md
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - docs/fixture-manifest.md
  - fixtures/FX-beacon-catch-1/manifest.json
  - fixtures/FX-beacon-catch-scenario-1/manifest.json
  - fixtures/FX-boot-stub/manifest.json
  - fixtures/FX-diag-cpu-1/manifest.json
  - fixtures/FX-diag-ctrl-psg-1/manifest.json
  - fixtures/FX-diag-stic-1/manifest.json
  - fixtures/FX-ivsc-vectors/manifest.json
  - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
  - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/_good/tree/fixtures/FX-good/manifest.json
  - tools/check/controls/files-unlisted-fixture-file/EXPECT
  - tools/check/controls/files-unlisted-fixture-file/MAKE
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
  - tools/check/controls/manifests-derived-from-unknown/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-output-anchor/CHECK
  - tools/check/controls/manifests-output-anchor/EXPECT
  - tools/check/controls/manifests-output-anchor/overlay/data/expected/fixtures.ids
  - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-a.b/manifest.json
  - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-axb/manifest.json
  - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-axb/payload.txt
  - tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-recipe-source-digest/overlay/fixtures/FX-good/manifest.json
  - tools/check/controls/manifests-unknown-committed/EXPECT
  - tools/check/controls/manifests-unknown-committed/overlay/data/expected/fixtures.ids
  - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/manifest.json
  - tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-committed-missing-release/payload.txt
  - tools/check/controls/manifests-unknown-committed/overlay/fixtures/payload.txt
  - tools/check/files.cmake
  - tools/check/listing.cmake
  - tools/check/manifest-lib.cmake
  - tools/check/manifests.cmake
  - tools/check/run-controls.sh
  - tools/check/steps/c-build.sh
  - tools/check/steps/listing.sh
  - tools/check/steps/manifests.sh
  - tools/gate.sh
covered_digest: "v4:sha256:2ba38655b5e8b066faa3854ac4415aaa5e5927f3e815f8085003ded9fcafa0dd"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 1
  total: 1
  not_honored: []
---

# Phase 42: Resolve Fixture Release Use — Verification Report

**Phase Goal:** A maintainer can verify fixture release permission for the full tracked-file source archive, and a consumer can build from a fresh extraction of that archive.
**Verified:** 2026-12-04T09:33:18.978Z
**Status:** passed
**Re-verification:** Yes — includes the integrated Phase 43 gate-order fix, source-route run, and current cross-platform evidence.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The complete tracked-file source archive still supports a cold configure, build, and runner observation from a fresh extraction. | ✓ VERIFIED | The integrated milestone candidate `97c3df56` produced equal 10,488,638-byte source archives, passed tracked membership checks, and freshly extracted, configured and built the archive; its runner matched 124/124 golden observations and `rehearse: ok`. The full result is in the integrated candidate revalidation in `42-VALIDATION.md` and `43-VALIDATION.md`. |
| 2 | The seven author-attested manifests permit release only after output-by-output scope review; an unsupported output remains unauthorized and blocks the complete release. | ✓ VERIFIED | All seven named manifests contain `allowed_use.release`. Their nine output paths have path-specific scope dispositions in the Phase 42 rights review record, recorded before those permission edits; current manifests retain the attestation/evidence fields and the release checker requires effective rights for each joined output. No contrary provenance is recorded. |
| 3 | Release selection is nonempty and exact: each selected archive path must have one tracked committed owner with effective `yes` and explicit release use; empty, malformed, unmapped, ambiguous, or unauthorized paths fail closed. | ✓ VERIFIED | `manifests.cmake` loads `SOURCE_FILELIST`, rejects malformed fixture paths, deduplicates selection, refuses empty and non-unique ownership, and checks effective rights plus explicit release use. Fixture ownership is anchored with a literal directory prefix, so dotted ID `FX-a.b` cannot claim `fixtures/FX-axb/...`. `steps/manifests.sh` gets the tracked source list from `git ls-files`; the targeted output-anchor control and current full gate pass. |
| 4 | An authorized committed output passes, while an effective-yes output missing release use produces a path-specific refusal and the original unknown-rights refusal remains active. | ✓ VERIFIED | `manifests-unknown-committed/EXPECT` requires both `manifest-committed-not-redistributable` for `FX-sample-rights-unknown` and `manifest-committed-missing-release` for the exact synthetic payload path. The independent `_good/manifests` positive passes. Current targeted control run passed this control. |
| 5 | Existing manifest and fixture-file controls still detect their intended findings after the release rule is added, including malformed fixture-root paths. | ✓ VERIFIED | The good-manifest overlays retain their intended mutations. CR-01 malformed-path controls and the CR-02 dotted-ID output-anchor control pass with exact refusal tokens; the integrated clean-checkout `sh` and `dash` gates pass 420/420 controls each. |
| 6 | The manifest documentation describes the prospective archive-use rule and its fail-closed path semantics. | ✓ VERIFIED | `docs/fixture-manifest.md:65-71` specifies tracked source selection, unique exact ownership, effective redistributability, explicit release use, fail-closed cases, and prospective application without rewriting v0.7.1. |
| 7 | PKG-07 traceability, the release-posture registry row, the 173-name / 513-row main count, and all toy registry mirrors/count controls agree while preserving their intended refusals. | ✓ VERIFIED | The integrated gate passes with 173 names / 513 rows and 420/420 controls. The intentionally stale overlay continues to fail by exactly one row, while the good-tree requirement mirrors and all declared overlay refusals pass. PKG-07 is Complete in the project and both good-tree requirement records, and the row names `release-posture control manifests-unknown-committed`. |

**Score:** 7/7 truths verified (0 present, behavior-unverified)

### Required Artifacts

GSD artifact queries passed all declared artifacts in the five plans (13/13; all exist with no reported stub or missing-pattern issue). The key files were also inspected directly for substance and wiring.

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `tools/check/manifests.cmake` | Archive selection, unique path owner join, effective-rights and release-use refusals | ✓ VERIFIED | Substantive CMake implementation at lines 82-269; current preflight passes and targeted negative control fails for the expected reason. |
| `tools/check/steps/manifests.sh` | Tracked archive list passed separately from the general file list | ✓ VERIFIED | Uses `git -C "$ROOT" ls-files`, then passes `ROOT`, `FILELIST`, and `SOURCE_FILELIST` to the checker. |
| `tools/check/controls/manifests-unknown-committed/EXPECT` | Independent unknown-rights and missing-release refusals | ✓ VERIFIED | Requires the original unknown-rights token and exact missing-release ID/path. |
| `fixtures/FX-beacon-catch-1/manifest.json` | Release permission for reviewed source and generated listing | ✓ VERIFIED | Exact source/listing outputs remain declared; `release` is present. |
| `fixtures/FX-ivsc-vectors/manifest.json` | Release permission for reviewed project-authored vectors | ✓ VERIFIED | Both `data/cart/ivsc-parse.json` and `data/cart/ivsc-load.json` remain declared; `release` is present. |
| `docs/fixture-manifest.md` | Prospective source-archive use policy | ✓ VERIFIED | Documents path selection, owner join, effective rights, refusal conditions, and unchanged historical artifacts. |
| `data/expected/important-gates.ids` | PKG-07 under existing release-posture gate | ✓ VERIFIED | Exact row is present; count and checker pass. |
| `tools/check/controls/_good/tree/data/expected/important-gates.ids` | Good-tree PKG-07 registry mirror | ✓ VERIFIED | Shared `toy-libretro` row is present; both toy requirement ledgers contain PKG-07. |
| `tools/check/controls/important-gates-count-stale/EXPECT` | Intentional one-row stale-count refusal | ✓ VERIFIED | Still asserts the intended one-row mismatch; the integrated control suite passes. |
| `tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids` | PKG-07 row alongside the existing bad-requirement mutation | ✓ VERIFIED | Row is present; plan inventory and full-gate evidence cover the corresponding count pin and refusal. |
| `tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids` | Independently recomputed overlay count | ✓ VERIFIED | The integrated control run passes this overlay's declared negative. |
| `tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids` | PKG-07 row alongside the existing uncovered-gate mutation | ✓ VERIFIED | Row is present; plan inventory and full-gate evidence cover its count pin and refusal. |
| `tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids` | Independently recomputed overlay count | ✓ VERIFIED | The integrated control run passes this overlay's declared negative. |

### Key Link Verification

The generic key-link query returned false for several data-driven links because paths are passed as runtime file lists or compared by the control harness, not named as source imports. Manual tracing and focused controls confirm those links are connected.

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `tools/check/steps/manifests.sh` | `tools/check/manifests.cmake` | `ROOT`, `FILELIST`, `SOURCE_FILELIST` | WIRED | Step invokes the CMake checker with all three values. |
| `tools/check/manifests.cmake` | `tools/check/manifest-lib.cmake` | exact membership, tracked registry reload, effective rights | WIRED | Includes the library and calls `manifest_registry_clear`, `manifest_load_all`, and `manifest_effective`. |
| `tools/check/run-controls.sh` | `tools/check/steps/manifests.sh` | generated per-tree file list | WIRED | `run_step` sets both file lists to the copied tree list and invokes `steps/$2.sh`. |
| `docs/fixture-manifest.md` | `tools/check/manifests.cmake` | documented rule equals implementation | WIRED | Documentation lines 67-71 match the selection and refusal branches. |
| `fixtures/FX-ivsc-vectors/manifest.json` | `data/cart/ivsc-load.json` | exact output declaration and evidence scope | WIRED | The output path is listed in the manifest and validated by the manifest checker; the authored output exists. |
| `data/expected/important-gates.ids` | `.planning/REQUIREMENTS.md` | accepted requirement and named control | WIRED | The Complete PKG-07 record and registry row agree; live important-gates check passes. |
| Good-tree registry | `important-gates-count-stale` overlay | shared PKG-07 row and declared stale discrepancy | WIRED | Harness compares overlay with good tree and the stale-count control passes at the expected one-row delta. |
| Bad-requirement phase 5 overlay | Good-tree registry and its count pin | shared PKG-07 row, recomputed count | WIRED | Data row/count exist; the integrated 420-control gate exercises this overlay. |
| Uncovered-gate overlay | Good-tree registry and its count pin | shared PKG-07 row, recomputed count | WIRED | Data row/count exist; the integrated 420-control gate exercises this overlay. |
| Each remaining phase 5/6/7 requirement and unknown-ID overlay | Good-tree registry and per-tree count pin | shared row plus preserved declared defect | WIRED | All remaining overlays are in the tested control inventory; the integrated gate passes 420/420. |

### Data-Flow Trace (Level 4)

No rendered UI values are part of this tooling phase. The release decision itself is derived from tracked paths and committed manifest data:

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| `tools/check/steps/manifests.sh` → `manifests.cmake` | selected output paths | `git ls-files` `SOURCE_FILELIST` plus committed manifest output/primary-path declarations | Yes; exact archive paths and JSON fields | ✓ FLOWING |
| `tools/check/manifests.cmake` | authorization decision | tracked manifest owner → `manifest_effective` rights evidence → `allowed_use.release` | Yes; selected paths join to effective-yes records | ✓ FLOWING |
| `tools/check/steps/important-gates.sh` | accepted requirement/gate counts | project requirement traceability and registry/count files | Yes; independently recomputed registry facts | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Manifest and gate preflights accept the current tracked tree | `sh tools/gate.sh` on commit `97c3df56` | `manifests=15 effective-yes=12 effective-no=3 rights=24 rights-cleared=3`; `gates=173 lines=513` | ✓ PASS |
| Dotted-ID output-anchor refusal | Existing `manifests-output-anchor` control, direct pre-fix reproduction, and post-fix full gates | Before the literal-prefix fix, `FX-a.b` could claim a path under `FX-axb` when the destination listed it as support; the expected refusal was absent. After the fix the control passes (`controls=1/1`), and both full gates pass | ✓ PASS |
| Authorized positive, missing-release and malformed-path refusals, plus stale-count control | Existing controls in the integrated `sh` and `dash` suites | All intended manifest, fixture-file and registry refusals pass; 420/420 controls in each shell | ✓ PASS |
| Cold source extraction/build/runner observation | `sh tools/release-rehearse.sh --no-gate --source-route` on commit `97c3df56` | Equal 10,488,638-byte source archives; fresh extraction/configure/build; 124/124 golden comparisons; `rehearse: ok` | ✓ PASS |
| Full cross-shell gate and inventory suite | Clean detached clone with no build directory, commit `97c3df56` | Both shells pass 38/38 steps and 420/420 controls; 5,188 expected, 5,182 executed, six intentional skips, zero missing; final summaries byte-identical | ✓ PASS |
| Ubuntu gate, tree hygiene, and workflow shape | Current integrated validation on commit `97c3df56` | Ubuntu 24.04 gate passes 38/38 and 420/420 in 650 seconds; hygiene passes for 3,555 files; Act push and pull-request dry runs pass and confirm the read-only five-minute job shape (not hosted CI) | ✓ PASS |

### Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| No Phase 42 probe declared or conventionally present | Checked Phase 42 plans/summaries and `scripts/*/tests/probe-*.sh` | Phase 42 does not declare probe-based criteria and the repository has no `scripts/` directory | N/A |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PKG-07 | 42-01 through 42-05 | Effective redistributability plus explicit release permission for each tracked archive output; positive/negative controls; preserved full source archive and cold source-build route; registered evidence | ✓ SATISFIED | Current checker and registry preflights pass; missing-release/unknown-rights and malformed-path controls pass; exact-candidate cold-build and full-gate results are recorded in `42-VALIDATION.md`. No other requirement is mapped to Phase 42 without a plan. |

### Test Quality Audit

| Test File | Linked Req | Active | Skipped | Circular | Assertion Level | Verdict |
|---|---|---:|---:|---:|---|---|
| `tools/check/controls/manifests-unknown-committed/EXPECT` | PKG-07 | 1 | 0 | 0 | Behavior/value: exact refusal tokens and output path; harness also requires a passing positive | PASS |
| `tools/check/controls/files-unlisted-fixture-file/EXPECT` | PKG-07 | 1 | 0 | 0 | Behavior/value: exact malformed-path and unlisted-fixture findings | PASS |
| `tools/check/controls/important-gates-count-stale/EXPECT` | PKG-07 | 1 | 0 | 0 | Value: exact one-row mismatch; count checker runs through harness | PASS |

**Disabled tests on requirements:** 0. **Circular patterns detected:** 0. **Insufficient assertions:** 0.

### Decision Coverage

All trackable CONTEXT.md decisions are honored by shipped artifacts. The decision-coverage gate found 1/1 honored and no unhonored decisions.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| None | — | None | — | No actual debt markers, placeholders, empty implementations, or static-data stubs found in changed implementation files. Two broad `XXX` matches are `XXXXXX` `mktemp` templates, not debt markers. |

### Human Verification Required

N/A — this is a build/release-tooling phase with no end-user interface. The required per-output authorship-scope review was completed before the permission edits and is recorded by path in the Phase 42 rights review evidence; no additional UAT item remains.

### Gaps Summary

No gaps found. CR-01 malformed fixture paths are rejected by both manifest selection and fixture-file inventory. CR-02 dotted fixture IDs are anchored literally and cannot inherit another manifest's release permission. The integrated clean-checkout gates and fresh source-route rehearsal pass. The pre-existing `.planning/state.json` modification was not changed.

---

_Verified: 2026-12-04T09:33:18.978Z_
_Verifier: orchestrator, inline re-verification after verifier-agent timeout_
