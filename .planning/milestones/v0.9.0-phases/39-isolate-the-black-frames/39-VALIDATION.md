---
phase: "39"
slug: "isolate-the-black-frames"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-02"
---

# Phase 39 — Validation Strategy

> Reconciled against the executed plan and `39-01-SUMMARY.md` on 2026-12-02.

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | C17 project with CMake/CTest, plus a disposable C probe and judge |
| **Config file** | Root `CMakeLists.txt` and `CMakePresets.json`; no new permanent test configuration |
| **Quick run command** | Task-local positive observation and same-judge controls; see the per-task verification map |
| **Existing gate for a tracked product or vector change** | `sh tools/gate.sh` then `dash tools/gate.sh` |
| **Probe bounds and runtime** | 13 frames, 806568 runner ticks, 10000 ms runner wall cap, 198848 raw output bytes. Configure 0.32 s, build 0.92 s, and each capture/control command completed within one second. |

## Sampling Rate

- Run `observe` after the end-to-end path is wired and `controls` after the judge's falsifiers are wired. Use the unchanged judge for original observations and task-local controls.
- Run `verify-result` after a fresh bounded observation and controls. Any tracked product change uses the same captured failure before and after the fix and the existing gate on the final green tree.
- If the CPU branch applies, require the exact selected vector to fail for the intended reason before the fix and pass afterward. Verify its commit is an ancestor of the fix and check that the ancestry predicate detects a planted unrelated pair.
- Measured feedback latency stayed below 60 seconds for each observation and control command. Build and any conditional existing-gate runtime remain separate from the bounded 13-frame measurement.

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 39-01-01 | 39-01 | 1 | PLAY-01 guest, raw slot, and adapter capture | T-39-01, T-39-02, T-39-03, T-39-SC | Observe the authorized fixture, enforce slot and callback bounds, copy data during callback, and align after exact counts agree | Integration probe | `sh "${IVS_PHASE39_TMP:?}/probe.sh" observe` | ✅ task-local; three runs preserved | ✅ green after startup expectation calibration |
| 39-01-02 | 39-01 | 1 | PLAY-01 same-judge failure controls | T-39-01, T-39-02 | Detect missing, empty and truncated raw slots, blank active frame, display flag, frozen progress, missing and altered callback, invalid pitch | Negative controls | `sh "${IVS_PHASE39_TMP:?}/probe.sh" controls` | ✅ task-local; two control sets preserved | ✅ green; nine intended negatives per set |
| 39-01-03 | 39-01 | 1 | PLAY-01 bounded outcome and conditional W29 | T-39-02, T-39-03 | Recheck live evidence, narrow attribution and protect invariants. Require intended vector results and ancestry for a CPU fix | Outcome verification | `sh "${IVS_PHASE39_TMP:?}/probe.sh" verify-result` | ✅ task-local; result retained | ✅ green; unchanged invariants and bounded non-reproduction |

For planning validation, `observe` is `[UNVALIDATABLE: Task 39-01-01 creates probe.sh]`, `controls` is `[UNVALIDATABLE: Task 39-01-02 adds that mode]`, and `verify-result` is `[UNVALIDATABLE: Task 39-01-03 adds that mode]`. All three commands run during execution.

The runner captures raw slots and guest checkpoints together. The equivalent adapter run supplies callbacks. Both counts must equal 13 before comparing by ordinal, and any disagreement remains unlocalized until isolated. A rights-cleared same-occurrence callback and frontend result would distinguish a later presentation symptom.

Conditional commands inside the last task use the existing suite. Build with `cmake --build "$IVS_PHASE39_TMP/build" --target ivs_tests_cpu_vectors`, require one named listing from `"$IVS_PHASE39_TMP/build/tests/ivs_tests_cpu_vectors" --list --only "$vector_id"`, and check `"$IVS_PHASE39_TMP/build/tests/ivs_tests_cpu_vectors" --only "$vector_id"` before and after the fix. Record `git merge-base --is-ancestor "$red" "$fix"` and the bare scratch ancestry control. The non-reproduction branch retains zero product diffs and reports unrun suites explicitly.

## Wave 0 Requirements

Existing infrastructure covers the phase's project behavior. The tracer creates its own disposable probe in Wave 1. The conditional independently derived CPU vector uses existing vector and test inventories. No permanent probe fixture, gate step, control, fault, or golden is needed.

## Manual-Only Verifications

All in-scope software-path observations are machine-checkable. Later frontend, monitor, and physical-console presentation are outside this phase and will not be inferred from callback evidence.

## Validation Sign-Off

- [x] All tasks have an automated verify command and explicit failure criteria
- [x] Sampling continuity: every task has automated verification
- [x] Wave 0 covers all missing permanent references (none)
- [x] No watch-mode flags
- [x] Feedback latency < 60s
- [x] `nyquist_compliant: true` set in frontmatter after validation

**Evidence status:** All three task commands passed; two control sets rejected nine negative cases each; three complete authored captures agree across guest, raw, and callback observations; invariant manifests are unchanged. No machine-observable behavior remains manual-only.

**Approval:** validated 2026-12-02 from the recorded automated evidence.

## Validation Audit 2026-12-02

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |

## Verification Follow-up 2026-12-02

The phase verifier found that the planned adapter watchdog was absent. The task-local recorder now bounds the 13-call retro_run loop to 10 seconds, and its deliberate hang stand-in exits through the watchdog at 1 second. A separate 5-second KILL timeout bounds the control process if the internal watchdog fails.

| Check | Command | Result |
|---|---|---|
| Fresh watchdog-enabled capture | sh "$IVS_PHASE39_TMP/probe.sh" observe | Accepted; 13 guest checkpoints, raw slots, and copied callbacks |
| Existing negative controls | sh "$IVS_PHASE39_TMP/probe.sh" controls | Pass; nine intended negative predicates and live positives before/after |
| Adapter liveness stand-in | sh "$IVS_PHASE39_TMP/probe.sh" watchdog | Pass; internal exit 124 and watchdog marker before the independent outer timeout |
| Final evidence and invariants | sh "$IVS_PHASE39_TMP/probe.sh" verify-result | Pass; four runs, three control sets, one watchdog; only the summary and security record were added to the tracked pathset after the original baseline |

All in-scope machine behavior remains automated. Frontend presentation and physical-console behavior remain outside this phase's evidence boundary.

## Validation Audit 2026-12-02

| Metric | Count |
|---|---|
| Gaps found | 1 |
| Resolved | 1 |
| Escalated | 0 |

## Validation Audit 2026-12-03

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
