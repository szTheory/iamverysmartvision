---
phase: "43"
slug: "make-a-moving-object-measurable"
status: validated
nyquist_compliant: true
wave_0_complete: true
wave_1_complete: true
wave_2_complete: true
tested_implementation_commit: 97c3df56193ed5a8c238b0f1ec6fdb39e8de6612
created: "2026-12-03"
---

# Phase 43 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake/CTest and TAP-producing shell harness |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `cmake --build --preset dev && ctest --preset dev -R runner-process` |
| **Full suite command** | `sh tools/gate.sh` |
| **Estimated runtime** | Not measured for this phase; each real runner process retains its 60-second watchdog |

---

## Sampling Rate

- **After every task commit:** Run the quick dev build and `runner-process` CTest above.
- **After every plan wave:** Run the full gate, which covers the dev and release presets and inventory checks.
- **Before phase verification:** The full gate must be green on the final implementation commit.
- **Max feedback latency:** A single runner process is bounded at 60 seconds; total build and suite time must be measured during execution.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 43-01-T1 | 43-01 | 1 | PLAY-03 | T-43-01 | Author-attested manifests and fresh positive runner evidence | Manifest + process integration | See 43-01 Task 1 `<verify>` | Existing manifest and runner tools | ✅ green |
| 43-01-T2 | 43-01 | 1 | PLAY-03 | T-43-02, T-43-03 | Bound runner execution; each suppression keeps independent predicates live | Process integration + negative controls | See 43-01 Task 2 `<verify>` | Existing `runner-process` CTest | ✅ green |
| 43-02-T1 | 43-02 | 2 | PLAY-03 | T-43-04 | Exact append-only rows preserve malformed-requirement refusals | Scoped controls | `sh tools/check/run-controls.sh` with the two named controls | Existing control runner | ✅ green |
| 43-02-T2 | 43-02 | 2 | PLAY-03 | T-43-05 | Local count pins derive from each uncovered-requirement overlay | Scoped controls | `sh tools/check/run-controls.sh` with the two named controls | Existing control runner | ✅ green |
| 43-03-T1 | 43-03 | 2 | PLAY-03 | T-43-06, T-43-07 | Uncovered-gate and unknown-ID findings retain their exact causes and pins | Scoped controls | `sh tools/check/run-controls.sh` with the named controls | Existing control runner | ✅ green |
| 43-03-T2 | 43-03 | 2 | PLAY-03 | T-43-06, T-43-07 | Phase 5/6 unknown-ID findings retain their exact causes and pins | Scoped controls | `sh tools/check/run-controls.sh` with the named controls | Existing control runner | ✅ green |
| 43-04-T1 | 43-04 | 2 | PLAY-03 | T-43-11 | Phase 7 uncovered-requirement finding remains intact | Scoped controls | `sh tools/check/run-controls.sh` with the named control | Existing control runner | ✅ green |
| 43-05-T1 | 43-05 | 2 | PLAY-03 | T-43-08 | Good-tree requirement mirrors and derived 60/73 pin agree | Good-tree checker | `sh tools/check/steps/important-gates.sh` on the good tree | Existing important-gates checker | ✅ green |
| 43-05-T2 | 43-05 | 2 | PLAY-03 | T-43-09 | Stale overlay remains exactly one row short with no local pin | Scoped controls | `sh tools/check/run-controls.sh` with stale-count control | Existing control runner | ✅ green |
| 43-05-T3 | 43-05 | 2 | PLAY-03 | T-43-08, T-43-10 | Main requirement row resolves the judge; all ten controls and full gate pass on one commit | Registry integration + full gate | `sh tools/check/run-controls.sh`; `sh tools/gate.sh` | Existing control runner and gate | ✅ green |

Task IDs and threat references mirror the five Phase 43 plans. Exact commands,
assertions, and failure signals are recorded in each task's `<verify>` block.

---

## Wave 0 Requirements

Existing CMake/CTest, the `runner-process` suite, fixture manifests and
inventory checkers cover this phase. No new test framework or Wave 0 test file
is required.

---

## Manual-Only Verifications

No manual verification is a Phase 43 exit criterion. D10 physical measurement
and D11 owner-local EXEC/GROM runs remain unperformed hard stops outside this
phase's acceptance.

---

## Validation Sign-Off

- [x] All plan tasks have an automated `<automated>` verify command.
- [x] Sampling continuity: no 3 consecutive tasks without automated verification.
- [x] Wave 0 covers all missing infrastructure references.
- [x] No watch-mode flags.
- [x] `nyquist_compliant: true` after the plan and validation map are reconciled.

**Execution evidence:** All ten task rows passed with the task-local commands recorded in their
plan summaries. After the WR-01 review fix, `runner-process` passed in dev (39.71 seconds) and
release (19.75 seconds). Its collision-objective judge now pins the exact profile, capture range,
and two input events; four independent source mutations are rejected by that same judge. The
existing response, rendering, and score suppression controls still fail as expected. All ten
Phase 43 controls passed. On final implementation commit
`6bf146ed3ec45b4db561bd59acf1008238192f0e`, both `sh tools/gate.sh` (144 seconds) and
`dash tools/gate.sh` (157 seconds) passed: 38/38 steps, 420/420 controls, 5,188 expected tests,
5,182 executed, six intentionally skipped, and zero missing. Their final result lines matched
byte-for-byte. Gate artifacts contain expected per-run nonce and temporary-path differences.

**Gap analysis:** 0 gaps found, 0 resolved, 0 escalated. Each of the ten planned tasks maps to an
automated verification command, and the committed summaries record passing execution evidence.
No manual verification is a Phase 43 exit criterion. D10 and D11 remain outside this phase.

**Approval:** validated 2026-12-04 from the automated evidence above on the final implementation
commit.

## Fresh-checkout Gate Revalidation

**Tested implementation commit:** `97c3df56193ed5a8c238b0f1ec6fdb39e8de6612`.

A clean detached checkout initially failed gate preflight because `listing.sh` was classified as a
static check even though its checker also reads the generated
`build/dev/images/mob-collision-objective.listing.txt`. The later `c-build` producer created that
file, but only after the preflight check had already failed. The step now names its generated
`build/<preset>/images` dependency in its source, which keeps the gate partition derived and places
the listing check after `c-build`. This reused the existing gate and added no control, gate ID,
dependency, or CI lane.

| Check | Result |
|---|---|
| Clean-checkout preflight | Pass; 27/27 preflight checks, 11 producers; no build directory existed at gate start |
| `sh tools/gate.sh` | Pass; 38/38 steps, 420/420 controls, 5,188 expected, 5,182 executed, six intentionally skipped, zero missing; 137 seconds |
| `dash tools/gate.sh` | Pass; same counts; 132 seconds |
| Shell parity | Final result lines matched byte-for-byte |
| Inventories | 173 gate names / 513 rows; 3,555 tracked files |
| `sh tools/hygiene.sh --tree` | Pass; 3,555 files; hygiene selftest 3/3 |
| Ubuntu 24.04 `tools/gate-linux.sh` | Exit 0; 38/38 steps, 420/420 controls; GCC 13.3, CMake 3.28.3; gate time 650 seconds under x86_64 emulation; task container and volume removed |
| Act push and pull-request dry runs | Both exit 0; read-only permissions, five-minute timeout, pinned checkout, `cmake --version`, and one `sh tools/gate.sh` step; dry-run workflow shape only, not hosted CI |
| Source-route rehearsal | Pass on the same commit: equal source archives (10,488,638 bytes), fresh extraction/configure/build, 124/124 golden matches, owner-route mutation refused, and `rehearse: ok` |

The first cold rehearsal exposed the ordering issue above and failed at `listing-unlisted`; the
post-fix clean-checkout gate and source-route rehearsal both pass. The owner-route rehearsal used
only generated zero-filled stand-ins. No owner image, third-party firmware, or hardware was used.

## Validation Audit 2026-12-04

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Validation Audit 2026-12-04

| Metric | Count |
|---|---|
| Gaps found | 1 |
| Resolved | 1 |
| Escalated | 0 |

## Validation Audit 2026-12-04

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
