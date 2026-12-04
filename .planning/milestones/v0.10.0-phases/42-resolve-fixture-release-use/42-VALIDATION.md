---
phase: "42"
slug: "resolve-fixture-release-use"
status: validated
nyquist_compliant: true
wave_0_complete: true
wave_1_complete: true
tested_implementation_commit: 97c3df56193ed5a8c238b0f1ec6fdb39e8de6612
created: "2026-12-03"
---

# Phase 42 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CMake/CTest plus the existing POSIX-shell gate and control harness |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | Run the targeted step or a focused subset through `sh tools/check/run-controls.sh` with the scratch directories defined by the plan. |
| **Full suite command** | `sh tools/gate.sh`; final parity also requires `dash tools/gate.sh`, `sh tools/hygiene.sh --tree`, and `sh tools/gate-linux.sh` |
| **Observed runtime** | Historical cc27 host gates: 133 seconds (`sh`) and 126 seconds (`dash`); post-CR-01 gates: 143.79 seconds (`sh`) and 153.43 seconds (`dash`); Ubuntu 24.04 x86_64 emulation: 588 seconds gate time |

---

## Sampling Rate

- **During each task:** Run the plan's focused checks. Each copied control tree supplies its own file list. Keep task scratch and processes isolated from other lanes.
- **After all five Wave 1 plans integrate:** Run one combined verification on the committed implementation tree. The full sh and dash gates exercise the full control inventory, so individual plans run focused checks.
- **Before `$gsd-verify-work`:** Finish the combined verification below and record results against the exact tested commit.
- **Max feedback latency:** About 154 seconds for the post-CR-01 host gates; informational only, not a run budget.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 42-01-01 | 01 | 1 | PKG-07 | T-42-01 | The authorized positive passes. Empty, unmapped and ambiguous selections refuse, and untracked manifest evidence cannot authorize release. | integration | `sh tools/check/steps/manifests.sh` with named scratch inputs | Existing | ✅ Green |
| 42-01-02–03 | 01 | 1 | PKG-07 | T-42-01 | The existing overlay findings and unknown-rights refusal survive. The distinct effective-yes negative fails specifically for missing release use. | focused controls | `sh tools/check/run-controls.sh` with manifest control subset | Existing | ✅ Green |
| 42-02-01–02 | 02 | 1 | PKG-07 | T-42-03 | Recorded authorship attestation covers each output before any permission edit, with identity and schema verified separately. | evidence review and manifest validation | Targeted `git diff --check` and `cmake -P tools/check/manifests.cmake` with the plan's path lists | Existing | ✅ Green |
| 42-03-01–03 | 03 | 1 | PKG-07 | T-42-04 | The main and good toy records and counts agree. The existing stale count still fails by one row. | targeted step and focused control | `sh tools/check/steps/important-gates.sh` and focused `sh tools/check/run-controls.sh` | Existing | ✅ Green |
| 42-04-01–03 | 04 | 1 | PKG-07 | T-42-05 | Bad-requirement and uncovered-requirement overlays keep their exact findings and relative registry differences. | focused controls | `sh tools/check/run-controls.sh` with the plan's subset | Existing | ✅ Green |
| 42-05-01–02 | 05 | 1 | PKG-07 | T-42-06 | Uncovered-gate and unknown-ID overlays keep their exact findings and relative registry differences. | focused controls | `sh tools/check/run-controls.sh` with the plan's subset | Existing | ✅ Green |
| Wave exit | Combined | 1 | PKG-07 | T-42-02 | The exact committed source archive retains tracked member coverage, extracts, builds, and reaches the existing observed source route. | cold source build | `sh tools/release-rehearse.sh --no-gate --source-route` after both full local gates | Existing | ✅ Green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing CMake/CTest, gate, manifest-control, and source-rehearsal infrastructure covers this requirement; no new test framework or dependency is needed.

## Combined Wave 1 Verification

1. Integrate every implementation commit and record the tested commit with `git rev-parse HEAD`. All checkout-relative implementation files, the new synthetic payload and manifest, and the registry and requirement changes must be committed before the check. Run the verification in a task-owned local clone under `/tmp/g42-verify.XXXXXX` detached at that exact commit so any existing real-checkout `build/` and ignored files are preserved. Set `TMPDIR` for the checks to a task-owned subdirectory. Use a cleanup trap, run long checks in background jobs with separate logs and exit statuses, and stop the task's processes on interruption.
2. Run `git diff --check` and the real `manifests` and `important-gates` steps before long checks. Supply the ordinary list from `git ls-files --cached --others --exclude-standard` and let `steps/manifests.sh` independently construct the tracked selection. Recompute the selected output paths and owners from the committed archive path semantics. The planning baseline contains 15 outputs from 10 committed records, with 9 affected paths in the seven records reviewed by Plan 42-02. Verify every selected path is release-authorized. Recompute the main and toy registry counts, and compare controlled inventories to the planning baseline `d15af6ebf0008d7da91f4eb19c0a20166913bab1`. Expect a single main row increase, 173 unique gates, and no new gate step, control ID, fault, golden, package, binary or CI lane. Record exact observed deltas. A contrary rights finding blocks a complete source release pending resolution of the named output.
3. Run `sh tools/gate.sh` and then `dash tools/gate.sh` against the same committed checkout. Require zero statuses and final `gate: PASS` lines that compare byte for byte. These runs include the expanded manifest control, pristine positive, existing control inventory and mirrored registry checks. Exercise the cheap targeted checks again before repeating a broad check after a fix.
4. Run `sh tools/hygiene.sh --tree` and `GATE_LINUX_NAME=ivs-g42-gate-linux GATE_LINUX_VOLUME=ivs-g42-gate-linux sh tools/gate-linux.sh` sequentially. Record the Linux gate exit and summary from the task-owned clone's `build/gate-linux.log`. Reuse the approved Ubuntu base image. If using an image tag for this task, name it `ivs-g42-gate-linux` and remove only task-owned tags and resources. Keep one Linux gate run active at a time. If Docker is unavailable, record the check as unexecuted and the specific reason. A skipped check supplies no passing evidence.
5. Verify the existing workflow shape, running `act push --dryrun -W .github/workflows/gate.yml -j gate -P ubuntu-24.04=ubuntu:24.04` and `act pull_request --dryrun -W .github/workflows/gate.yml -j gate -P ubuntu-24.04=ubuntu:24.04`. Require both dry runs to succeed. Record the observed workflow and job shape including the gate run step, timeout and read-only permissions. This is separate from the Ubuntu substance in step 4.
6. Run `sh tools/release-rehearse.sh --no-gate --source-route` in that exact clean checkout after both full local gates have built and verified it. The no-gate rehearsal reuses the verified release build and invokes no GitHub publication. The release tool archives HEAD and checks against `git ls-files`. Require equal source archives across the two dry runs, complete membership, a fresh extraction with independent release configure and build, and the live runner observation and golden-match line, followed by `rehearse: ok`. Retain the tested commit and conclusive lines as phase evidence. If a combined check leads to an implementation change, rebuild and reverify the new committed candidate before authorizing release.
7. Record results and task-owned cleanup in the phase evidence. Remove the clone, temporary lists, reports, logs and task-owned container resources after retaining evidence. Check that no task-owned process, scratch directory or Docker resource remains and verify the original checkout's build artifacts and worktree are preserved. Phase 42 does not require hosted release work, real EXEC/GROM, third-party firmware, or physical qualification. The existing D10 and D11 handoff evidence remains `none`.

## Historical Combined Wave 1 Validation Evidence (cc27e0e)

**Tested implementation commit:** `cc27e0e01b86e0d6efe6e3cdef2c12ee0e85782b` (detached local clone). The planning baseline for inventory comparison is `d15af6ebf0008d7da91f4eb19c0a20166913bab1`; the phase plans executed in order from the committed Phase 42 plan set.

| Check | Observed result |
|---|---|
| `git diff --check` and cheap consistency checks | Passed. Manifests: 13 records, 10 effective-yes, 3 effective-no, 24 rights entries, 3 cleared. Important-gates: 173 gates / 512 rows. |
| Tracked archive rights selection | 15 selected outputs across 10 unique owning records; every path had exactly one committed effective-yes owner with `allowed_use.release`. The per-output dispositions are in `42-02-SUMMARY.md`. |
| Registry inventory delta | Main registry: 173 / 511 → 173 / 512 (one row, same unique gates). The added row is `release-posture control manifests-unknown-committed PKG-07`. Control-ID, gate-step, and excluded-requirement inventories are unchanged. No dependency, fault, golden, package, binary, or CI lane was added. |
| Main and toy registry counts | See the per-tree table below; all pins match except the preserved `important-gates-count-stale` one-row mismatch. |
| `sh tools/gate.sh` | Exit 0; 38/38 steps, 420/420 controls; gate-time 133 s, wall 132.82 s. |
| `dash tools/gate.sh` | Exit 0; 38/38 steps, 420/420 controls; gate-time 126 s, wall 125.95 s. Final `gate: PASS` lines compared byte-for-byte equal. |
| `sh tools/hygiene.sh --tree` | Exit 0; 3,521 files; hygiene selftest 3/3. Synthetic `hygiene-history` step passed with one commit. |
| Ubuntu 24.04 gate | Exit 0; 38/38 steps, 420/420 controls; gate-time 628 s, total wall 676.10 s. Ran x86_64 under local emulation. Named container and volume were removed by the helper. |
| Act push and pull-request dry runs | Both exit 0; 0.53 s and 0.50 s. Existing job has `contents: read`, a 5-minute timeout, pinned checkout, `cmake --version`, and one `sh tools/gate.sh` run. These were workflow dry runs, not hosted CI runs. |
| Cold committed source-route rehearsal | Exit 0; source archives were byte-equal (10,416,319 bytes), archive members matched tracked paths, fresh extraction/configure/build succeeded, and the runner matched 124/124 golden lines from a 131-line report. `rehearse: ok`. Darwin install archives differed only in the documented `ranlib` timestamp field. |

The measured Ubuntu critical path was dominated by `controls` (195 s), `runner-selftest` (126 s), the overlapped `c-faults` and `c-tests` steps (135 s each), `profile` (102 s), and `sources` (77 s). The high Ubuntu wall time reflects the local x86_64 emulation environment; Act did not execute the hosted job body.

| Tree | Recomputed gates / rows | Pin | Result |
|---|---:|---:|---|
| Main registry | 173 / 512 | 173 / 512 | Pass |
| `_good` | 60 / 72 | 60 / 72 | Pass |
| `important-gates-bad-req-phase5` | 60 / 73 | 60 / 73 | Pass |
| `important-gates-bad-req-phase6` | 60 / 73 | 60 / 73 | Pass |
| `important-gates-count-stale` | 60 / 71 | inherited 60 / 72 | Expected one-row mismatch |
| `important-gates-req-uncovered-phase5` | 60 / 71 | 60 / 71 | Pass |
| `important-gates-req-uncovered-phase6` | 59 / 71 | 59 / 71 | Pass |
| `important-gates-req-uncovered-phase7` | 59 / 71 | 59 / 71 | Pass |
| `important-gates-uncovered-gate` | 60 / 71 | 60 / 71 | Pass |
| `important-gates-unknown-id` | 60 / 73 | 60 / 73 | Pass |
| `important-gates-unknown-id-phase5` | 60 / 73 | 60 / 73 | Pass |
| `important-gates-unknown-id-phase6` | 60 / 73 | 60 / 73 | Pass |

The first full `sh` run on the pre-fix candidate failed only the `hygiene` and synthetic `hygiene-history` steps because phase planning artifacts contained machine-specific home and scratch paths. Those references were generalized in the documentation-only commit `cc27e0e0`; the focused hygiene checks and all combined gates passed on the tested candidate afterward.

The rehearsal's owner-route stand-in used only locally generated zero-filled files. No physical system, third-party ROM, or owner-provided ROM was used, and no app-specific UAT applied. The original checkout's `build/` and ignored files were preserved by running the full checks in a disposable detached clone. The task clone, logs, temporary lists, task processes, Docker container, and Docker volume were removed after retaining these results. The only remaining dirty path in the main worktree is the pre-existing `.planning/state.json`, which was not staged.

## Post-CR-01 Combined Wave 1 Revalidation

**Tested implementation commit:** `d8f830273b6a2163cdc709817e9495022d96cfae` (fresh detached clone). This is the current validation candidate; the `cc27e0e0` run above remains as historical evidence. The inventory comparison baseline remains `d15af6ebf0008d7da91f4eb19c0a20166913bab1`.

| Check | Observed result |
|---|---|
| CR-01 candidate preflight and fixture-path correction | Candidate `09540f1735a601a059e1462964debeda4ee6259b` stopped at preflight with `integrity-path-charset` for `tools/check/controls/manifests-unknown-committed/overlay/fixtures/vendor+copy/payload.txt`; no full gate suite ran on that candidate. The existing malformed-shape control was corrected to charset-valid `fixtures/payload.txt` in commit `d8f83027`, with both existing control expectations/MAKE and `42-REVIEW-FIX.md` updated. Focused integrity passed (`files=3524`), the two focused controls passed (`controls=2/2`), and `git diff --check` passed. |
| Cheap committed-tree checks | Passed at `d8f83027`. Manifests: 13 records, 10 effective-yes, 3 effective-no, 24 rights entries, 3 cleared. Important-gates: 173 gates / 512 rows. Integrity: 3,524 files. |
| Tracked archive rights selection | Recomputed unchanged: 15 selected outputs across 10 unique owning records; each has one committed effective-yes owner with `allowed_use.release`. The nine scoped output dispositions remain in `42-02-SUMMARY.md`. |
| Registry inventory and per-tree counts | Recomputed unchanged from the historical table above: main registry 173 / 512; `_good` 60 / 72; all overlay pins match except the preserved stale control at 60 / 71 versus inherited 60 / 72. Control-ID, gate-step, and excluded-requirement inventories remain unchanged; no dependency, fault, golden, package, binary, or CI lane was added. |
| `sh tools/gate.sh` | Exit 0; 38/38 steps, 420/420 controls; gate-time 143 s, wall 143.79 s. |
| `dash tools/gate.sh` | Exit 0; 38/38 steps, 420/420 controls; gate-time 153 s, wall 153.43 s. Final `gate: PASS` lines were byte-identical (2,442 bytes each). |
| `sh tools/hygiene.sh --tree` | Exit 0; 3,524 files; hygiene selftest 3/3. The full gates also passed `hygiene` and `hygiene-history`. |
| Ubuntu 24.04 gate | Exit 0; 38/38 steps, 420/420 controls; `gate-time total=588` seconds on x86_64 with GCC 13.3 and CMake 3.28.3. The named container and volume were removed. |
| Linux wrapper status sidecar | The gate helper printed `gate-linux: exit 0` and a complete PASS summary. The surrounding zsh command then failed while writing its separate status file because `status` is a read-only zsh special parameter; the sidecar was recorded as `0` from the helper's explicit exit line. The gate itself passed, its complete log confirms the result, and its container/volume were already removed; no rerun was needed. |
| Act push and pull-request dry runs | Both exited 0. The existing job uses `contents: read`, a five-minute timeout, pinned checkout, `cmake --version`, and one `sh tools/gate.sh` run. These were workflow dry runs, not hosted CI runs. |
| Cold committed source-route rehearsal | Exit 0; source archives were byte-equal (10,419,746 bytes), tracked archive membership was checked, a fresh extraction/configure/build succeeded, and the runner matched 124/124 golden lines from a 131-line report. `rehearse: ok`. Darwin install archives differed only in the documented `ranlib` timestamp field. |

The measured Ubuntu critical path was `controls` (187 s), the overlapping `c-faults` and `c-tests` steps (124 s each), `runner-selftest` (116 s), `profile` (100 s), and `sources` (72 s). The Ubuntu run was local x86_64 emulation; Act validated workflow shape and did not execute the hosted job body.

## Post-CR-02 Rights-Join Revalidation

**Tested implementation commit:** `a006d4adf4891134dee5ed4845b69bf5e5bce438`.

The existing `manifests-output-anchor` control now covers a dotted fixture ID (`FX-a.b`) claiming a path under `FX-axb`, with the destination fixture listing that path as a notice/support file. The negative control failed before the checker fix because the exact refusal was absent, then passed after the literal-prefix fix (`controls=1/1`). A direct pre-fix run confirmed the release-rights step accepted the mismatched anchor while the destination support listing passed the file inventory step. This is a live negative control: the pre-fix stand-in demonstrated the bypass, and the post-fix run requires the precise refusal.

| Review remediation | Focused evidence | Result |
|---|---|---|
| CR-02: dotted fixture ID must not authorize a different fixture directory | Existing `manifests-output-anchor` control, direct pre-fix reproduction, and post-fix full gates | Green; no new control ID or gate |

| Check | Result |
|---|---|
| `git diff --check` | Pass |
| `sh tools/gate.sh` | Pass; 38/38 steps, 420/420 controls; 5,188 expected tests, 5,182 executed, 6 intentionally skipped, 0 missing; 136 seconds |
| `dash tools/gate.sh` | Pass; 38/38 steps, 420/420 controls; 5,188 expected tests, 5,182 executed, 6 intentionally skipped, 0 missing; 132 seconds |
| Shell parity | Final result lines matched byte-for-byte; per-run nonce and temporary paths differ in individual artifacts |
| Inventories | 173 gate names / 513 rows; 3,555 tracked files; no new gate, control ID, dependency, or CI lane |

The original Phase 42 verification is being refreshed because Phase 43 changed shared registry paths covered by its prior fingerprint. D10 physical measurement and D11 owner-local EXEC/GROM use remain outside milestone scope.

The rehearsal used only locally generated zero-filled owner-route stand-ins. No physical system, third-party ROM, or owner-provided ROM was used, no GitHub publication occurred, and no app-specific UAT applied. All checks ran in the detached task clone, preserving the main checkout's `build/` and ignored files. Task clones, logs, lists, processes, and Docker resources were removed after evidence was recorded. The main worktree's pre-existing dirty `.planning/state.json` remained unstaged.

## Integrated Milestone Candidate Revalidation

**Tested implementation commit:** `97c3df56193ed5a8c238b0f1ec6fdb39e8de6612`, which includes the CR-02 fix at `a006d4ad` and the fresh-checkout gate-order correction.

On a detached checkout with no build directory, the gate preflight passed 27/27 before the build;
`sh` and `dash` each passed 38/38 steps and 420/420 controls, with byte-identical final summaries.
The Ubuntu 24.04 gate also passed 38/38 and 420/420 in 650 seconds under x86_64 emulation;
`sh tools/hygiene.sh --tree` passed for all 3,555 files with 3/3 selfchecks. Both Act dry runs
passed and showed the existing read-only, five-minute gate job shape; they did not run hosted CI.
The source-route rehearsal on the same commit produced equal 10,488,638-byte source archives,
freshly extracted, configured and built the source, and matched 124/124 golden observations before
`rehearse: ok`. The full evidence, including the initial clean-checkout ordering failure and its
resolution, is recorded in [Phase 43 validation](../43-make-a-moving-object-measurable/43-VALIDATION.md).

## Multi-Source Coverage Audit

| Source | Item | Plan | Status | Evidence |
|---|---|---|---|---|
| GOAL | Full tracked source archive with verifiable fixture permissions and cold build | 42-01, 42-02, combined wave | Covered | Tracked selection, output disposition, committed source route |
| REQ | PKG-07 effective rights and explicit release, live positive and specific refusal, evidence-linked registry | 42-01 through 42-05, combined wave | Covered | Checker, control and registry reconciliation |
| RESEARCH | Separate ordinary, tracked and tree-local file lists, exact path checks and existing effective-rights helper | 42-01 | Covered | Three list producers, tracked derived-from registry, nonempty exact ownership join |
| RESEARCH | Existing negative harness, retained unknown-rights and FX-good overlay findings, no new control ID | 42-01 | Covered | Focused checker runs and same-checker falsifier |
| RESEARCH | Existing author evidence, seven permission edits, docs and cold source release | 42-02, combined wave | Covered | Per-output disposition and exact committed-head rehearsal |
| RESEARCH | Recomputed per-tree registry counts and accepted requirements | 42-03 through 42-05 | Covered | Main pair, toy record pair, ten overlays and measured stale discrepancy |
| CONTEXT | D-94 complete archive, seven scoped dispositions and prospective application | 42-01, 42-02, combined wave | Covered | Confirm exact tracking, author-attested scope and release-use gate |
| CONTEXT | Nonempty mapped selection, independent positive and effective-yes negative, preserve other controls | 42-01 | Covered | Existing preflight and harness |
| CONTEXT | Existing release-posture row and all mirrors, fixed gate inventory and no new facilities | 42-03 through 42-05, combined wave | Covered | Count and inventory deltas |
| CONTEXT | Local CMake and overlay layout discretion | 42-01 | Covered | Reused loader, wrapper and one test-only fixture under the current control |

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Result |
|----------|-------------|------------|-------------------|
| Confirm each listed fixture output is covered by its existing project-authorship record before adding release permission. | PKG-07 | The checker can validate fields and hashes but cannot decide whether an attestation is sound or covers a particular output. | Completed before permission edits. The nine path-specific dispositions across the seven locked manifests are in `42-02-SUMMARY.md`; the final archive selection audit confirms one release-authorized effective-yes owner for each of 15 selected paths. |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency is recorded from the measured host and Ubuntu gates, not used as a stop budget
- [x] `nyquist_compliant: true` set in frontmatter after final validation

**D-94 evidence precondition — resolved:** Plan 42-02 recorded all nine output-path dispositions across the seven locked manifests before permissions changed. Final committed-archive selection found 15 selected outputs across 10 owning records, each with one effective-yes owner and explicit release use. No unsupported selected output remains.

**Approval:** The Phase 42 rights checker and control suite are validated on the final Phase 42 fix commit. The refreshed GSD verifier report is required before archiving the milestone.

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
