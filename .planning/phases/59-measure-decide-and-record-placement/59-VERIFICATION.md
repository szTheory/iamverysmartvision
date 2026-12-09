---
phase: 59-measure-decide-and-record-placement
verified: 2026-12-09T13:10:00Z
status: passed
score: 8/8 applicable must-haves verified
covered_files:
  - ".planning/PROJECT.md"
  - ".planning/REQUIREMENTS.md"
  - ".planning/ci-runs.tsv"
  - ".planning/phases/59-measure-decide-and-record-placement/59-01-PLAN.md"
  - ".planning/phases/59-measure-decide-and-record-placement/59-01-SUMMARY.md"
  - ".planning/phases/59-measure-decide-and-record-placement/59-02-PLAN.md"
  - ".planning/phases/59-measure-decide-and-record-placement/59-02-SUMMARY.md"
  - "data/expected/important-gates-excluded.ids"
  - "host/libretro/ivs_libretro.c"
covered_digest: "v4:sha256:aa9476f2ab36f7fb0304b946380131d4f65a12740c609f2e608c28e2f2bf1b97"
behavior_unverified: 0
overrides_applied: 0
human_verification: []
---

# Phase 59: Measure, Decide and Record Placement Verification Report

**Phase Goal:** Measure the case and the full `runner-process` suite in matched alternated conditions (both dev and release presets, warm trees, at least seven alternating pairs), apply the pre-committed placement rule in v0.18.0-CONTEXT.md, and commit a new decision row that supersedes D57-06 — naming the recurring home or recording `declared-not-run` with its reason. A local-only outcome is a named, valid exit.
**Verified:** 2026-12-09T13:10:00Z
**Status:** passed
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | 59-MEASUREMENT.md records ≥7 alternating (base, base+case) pairs for `dev` and 7 for `release`, each with both arms' `real`/`user`/`sys` seconds, and every median/max is command-derived | ✓ VERIFIED | Rows block (`59-MEASUREMENT.md:65-78`) holds 7 dev + 7 release rows with 11 fields; order alternates `base-first`/`case-first`. Recomputing `d_real=$7-$4` and `d_cpu=($8+$9)-($5+$6)` reproduced all 14 recorded deltas to 2 dp. Sorted per-preset medians/maxima reproduce `median_d_real dev 1.74`, `max dev 3.24`, `median_d_cpu dev 2.01`, `release 0.40 / 0.85 / 0.33`, `pooled max 3.24`. |
| 2 | Base = focused `runner-process` suite alone; base+case = same suite then wrapper `positive`/`controls`/`corrupted` in the same shell, `IVS_TEST_NONCE=none`, warm trees | ✓ VERIFIED | Protocol section states exactly this; every one of the 28 arm summary lines reads `executed=200 skipped=3 failed=0`, and all 14 case arms carry the same seven verdict lines (positive pass; four control rejects; two corrupted rejects). Warm trees and the single `/bin/sh` shell are recorded. |
| 3 | The named Phase 56-class mutation is applied, both actual result lines are recorded, and `host/libretro/ivs_libretro.c` is byte-identical to HEAD after | ✓ VERIFIED (findings recorded as actual) | The one-line mutation diff, `grep -c` = 1 proof, mutated-suite line (`failed=5`, exit 8), mutated-case probe line (`first=liveness`), and restore proof are recorded. `git diff --exit-code -- host/libretro/ivs_libretro.c` exits 0 at HEAD, and the file still reads `libretro.sched[...].at_tick = libretro.info.time_ticks;`. The plan's optimistic prediction (suite green, case fails at `initial`/`beacon-move`) was falsified; the plan body's designated fallback ("record the actual labelled lines and stop … must not be claimed as one") was followed, and the correction is appended, not hidden. This is the value-gate finding, not a phase gap (see Gaps Summary). |
| 4 | Last-five hosted `gate_s`/`cpu_s`/`total_s` medians and `cpu_s` threshold are derived from `.planning/ci-runs.tsv`, never typed, and supersede the CONTEXT illustrative figures | ✓ VERIFIED | Recomputing from `tail -n 5 .planning/ci-runs.tsv`: `gate_s` sorted 162/169/191/242/246 → 191; `cpu_s` 460/466/561/744/749 → 561; `total_s` 179/184/199/252/253 → 199; threshold `561×0.01=5.61`. Matches the derived block and the recorded supersession note (CONTEXT's 179/466/169/4.66). |
| 5 | The frozen rule is applied threshold by threshold from the Plan 01 rows; value, cost and durability are each recorded met/not with a named measured decision | ✓ VERIFIED | "Rule application" records Value: not-met, Cost: not-met (each sub-threshold met/not), Durability: met, ci-efficiency not-required; "Decision" names `declared-not-run` with the deciding gates. Every figure matches the derived block. |
| 6 | PROJECT.md carries a `D59-01` row superseding `D57-06`, with measured cost, retained predicate/controls and reversal evidence — or `declared-not-run` with reason and nothing registered | ✓ VERIFIED | `PROJECT.md:798` D59-01 row exists, states it supersedes D57-06's local-only placement, names the failing thresholds and figures, and gives concrete reversal evidence (a distinct suite-missing mutation + pooled max Δ ≤ 3.0 s and projected `gate_s` ≤ 2.0 s). No registry/wiring/token/provenance added. |
| 7 | COV-05 is Complete in both REQUIREMENTS.md places, in the same commit as its important-gates exclusion row | ✓ VERIFIED | `REQUIREMENTS.md:15` checkbox `[x]` and `:60` traceability `Complete`. Commit `1df7f7ef` changes both REQUIREMENTS lines plus `data/expected/important-gates-excluded.ids`. Exclusion row `COV-05 value_gate_not_met_…_nothing_registered` is present and matches the ledger grammar (2 fields, id grammar, ≥3 underscore-joined words, no doubled/leading/trailing underscore). |
| 8 | Declared-not-run: no inventory row, suite wiring, token, provenance file or registry row; case stays local/scheduled; gate green at `lines=517 tests-expected=5202` | ✓ VERIFIED | `grep runner-process.libretro.objective data/expected/tests/runner-process.ids` → no match; `grep libretro-objective tests/runner-process-tap.sh` → no match; `data/expected/libretro-objective.provenance.ids` absent; `grep libretro-objective data/expected/important-gates.ids` → no match. `sh tools/gate.sh` at HEAD: `gate: PASS … gates=175 lines=517 … tests-expected=5202 tests-executed=5196 tests-skipped=6 tests-missing=0 controls=420/420`. |
| 9 | Conditional (admitted-only): registration + gate green | N/A | The declared-not-run branch was taken; the admission truth's antecedent is false. Its complement (truth 8) is verified. |

**Score:** 8/8 applicable truths verified (1 conditional admitted-only truth not applicable and correctly not taken); 0 present-but-behavior-unverified.

### Prohibitions (must-NOT)

| Statement | Status | Evidence |
|-----------|--------|----------|
| Plan 01 adds no edit to any registration surface | PASS | Plan 01 commits touch only `59-MEASUREMENT.md` and the summary. |
| No predicate/liveness bound/window/tolerance/control weakened or skipped | PASS | Phase diff `b50ceb2a..HEAD` touches only planning docs, REQUIREMENTS, ROADMAP, and one exclusion row; `tests/libretro-objective.sh`, `data/expected/libretro-objective.ids`, the adapter and suite are unchanged. |
| No generated content/mutation/capture/scratch tracked; adapter restored | PASS | `git diff host/libretro/ivs_libretro.c` exit 0; phase diff lists no generated artifacts; working tree clean apart from orchestrator-owned `.planning/STATE.md`/`state.json`. |
| No claim/package/release/version/tag/dependency/machine-behaviour change | PASS | Phase diff contains no package, source, release, version, tag or dependency file. |
| No typed median/threshold in the decision record | PASS | Derived block prints every value from the recorded rows; D59-01 `figures:` equals the derived block verbatim. |

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `59-MEASUREMENT.md` | protocol, raw rows, derived values, hosted window, projection, mutation evidence, rule application, decision | ✓ VERIFIED | 365 lines; all sections present; figures recompute. |
| `.planning/PROJECT.md` | D59-01 row superseding D57-06 | ✓ VERIFIED | Row present at line 798. |
| `.planning/REQUIREMENTS.md` | COV-05 Complete in both places | ✓ VERIFIED | Lines 15 and 60. |
| `data/expected/important-gates-excluded.ids` | COV-05 exclusion row | ✓ VERIFIED | Row present and grammar-valid; consumed by `tools/check/steps/important-gates.sh`. |
| `data/expected/tests/runner-process.ids` / `tests/runner-process-tap.sh` / provenance / `important-gates.ids` | MUST NOT change (declared-not-run) | ✓ VERIFIED ABSENT | No objective id, token, wiring, provenance or registry row. |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `59-MEASUREMENT.md` | `v0.18.0-CONTEXT.md` | raw rows/derived medians feed the frozen rule; rule text not re-derived | ✓ WIRED | Rule text and thresholds match the milestone context; no edit to the frozen rule. |
| `59-MEASUREMENT.md` | `.planning/ci-runs.tsv` | last-five medians and threshold computed from the file | ✓ WIRED | Recomputed independently: 191/561/199, threshold 5.61. |
| `59-MEASUREMENT.md` | `host/libretro/ivs_libretro.c` | mutation diff + revert proof name the one sampling line | ✓ WIRED | Diff hunk matches the actual line; source restored. |
| `59-MEASUREMENT.md` | `.planning/PROJECT.md` | D59-01 figures cite the derived block | ✓ WIRED | Every `figures:` value equals the derived block. |
| `runner-process.ids` | `runner-process-tap.sh` token | adjacent `# -- libretro-objective` token | N/A | Correctly absent on the declared-not-run branch. |

### Data-Flow Trace (Level 4)

Not applicable: this is a documentary/measurement phase. The artifacts are records whose "data" (raw timing rows, hosted rows) were traced back to their sources above and reproduced by recomputation.

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Derived row arithmetic | recompute `d_real`/`d_cpu` from raw seconds for all 14 rows | all 14 match to 2 dp | ✓ PASS |
| Derived medians/maxima | sort per-preset columns | 1.74/3.24/2.01 and 0.40/0.85/0.33, pooled 3.24 | ✓ PASS |
| Hosted window | `tail -n 5 ci-runs.tsv` middle value | 191/561/199, threshold 5.61 | ✓ PASS |
| Projection | `2.01 × 1.675`; `199 + 3.37` | 3.37; 202.37 | ✓ PASS |
| Absence of registration | greps over ids/tap/registry/provenance | all absent | ✓ PASS |
| Full gate at HEAD | `sh tools/gate.sh` (run once) | `gate: PASS steps=38/38 controls=420/420 … gates=175 lines=517 … tests-missing=0` | ✓ PASS |

### Probe Execution

Not applicable: no `scripts/*/tests/probe-*.sh` probes are declared or implied by this phase.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|-------------|-------------|--------|----------|
| COV-05 | 59-01, 59-02 | Cost measured in matched conditions; a frozen rule decides placement; the decision is recorded in a new decision row with reversal evidence | ✓ SATISFIED | 14-pair matched A/B + derived values; rule applied threshold by threshold; D59-01 row with reversal evidence; COV-05 Complete via the exclusion ledger. |

No orphaned requirements: REQUIREMENTS.md maps only COV-05 to Phase 59 and both plans declare it.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| — | — | none (no TBD/FIXME/XXX, no stub returns, no placeholder values in phase-modified files) | — | — |

### Human Verification Required

None. Every phase deliverable is a committed record whose figures were independently recomputed and whose claimed green gate was re-run at HEAD.

### Gaps Summary

No gaps block the phase goal. The one apparent shortfall — the plan's optimistic value-mutation prediction (current suite passes the mutation; the case fails at `initial`/`beacon-move`) did not hold — is the phase's intended finding, not a missing deliverable: the plan body explicitly designates "record the actual labelled lines and stop; … must not be claimed as one" for this branch, the actual lines and the appended plan-assumption correction are committed, no mutation/predicate/control was altered to force a pass, and the frozen rule names `declared-not-run` as a valid exit. The phase measured in matched alternated conditions, applied the frozen rule with each threshold recorded met/not from derived figures, and committed D59-01 superseding D57-06 with its reason and reversal evidence, registering nothing.

### Deferred Items

None. A future admission (a distinct suite-missing mutation plus a sub-3.0 s pooled max pair Δ) is the D59-01 reversal clause, not a milestone obligation.

---

_Verified: 2026-12-09T13:10:00Z_
_Verifier: Claude (gsd-verifier)_
