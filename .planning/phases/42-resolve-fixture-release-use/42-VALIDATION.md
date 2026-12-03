---
phase: "42"
slug: "resolve-fixture-release-use"
status: draft
nyquist_compliant: false
wave_0_complete: false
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
| **Estimated runtime** | About 140 seconds for the host gate on the last measured tree; cold source-route rehearsal runs after the final implementation commit |

---

## Sampling Rate

- **During each task:** Run the plan's focused checks. Each copied control tree supplies its own file list. Keep task scratch and processes isolated from other lanes.
- **After all five Wave 1 plans integrate:** Run one combined verification on the committed implementation tree. The full sh and dash gates exercise the full control inventory, so individual plans run focused checks.
- **Before `$gsd-verify-work`:** Finish the combined verification below and record results against the exact tested commit.
- **Max feedback latency:** About 140 seconds for the host gate based on the last measured tree; informational only, not a run budget.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 42-01-01 | 01 | 1 | PKG-07 | T-42-01 | The authorized positive passes. Empty, unmapped and ambiguous selections refuse, and untracked manifest evidence cannot authorize release. | integration | `sh tools/check/steps/manifests.sh` with named scratch inputs | Existing | Pending |
| 42-01-02–03 | 01 | 1 | PKG-07 | T-42-01 | The existing overlay findings and unknown-rights refusal survive. The distinct effective-yes negative fails specifically for missing release use. | focused controls | `sh tools/check/run-controls.sh` with manifest control subset | Existing | Pending |
| 42-02-01–02 | 02 | 1 | PKG-07 | T-42-03 | Recorded authorship attestation covers each output before any permission edit, with identity and schema verified separately. | evidence review and manifest validation | Targeted `git diff --check` and `cmake -P tools/check/manifests.cmake` with the plan's path lists | Existing | Pending |
| 42-03-01–03 | 03 | 1 | PKG-07 | T-42-04 | The main and good toy records and counts agree. The existing stale count still fails by one row. | targeted step and focused control | `sh tools/check/steps/important-gates.sh` and focused `sh tools/check/run-controls.sh` | Existing | Pending |
| 42-04-01–03 | 04 | 1 | PKG-07 | T-42-05 | Bad-requirement and uncovered-requirement overlays keep their exact findings and relative registry differences. | focused controls | `sh tools/check/run-controls.sh` with the plan's subset | Existing | Pending |
| 42-05-01–02 | 05 | 1 | PKG-07 | T-42-06 | Uncovered-gate and unknown-ID overlays keep their exact findings and relative registry differences. | focused controls | `sh tools/check/run-controls.sh` with the plan's subset | Existing | Pending |
| Wave exit | Combined | 1 | PKG-07 | T-42-02 | The exact committed source archive retains tracked member coverage, extracts, builds, and reaches the existing observed source route. | cold source build | `sh tools/release-rehearse.sh --no-gate --source-route` after both full local gates | Existing | Pending |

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

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Confirm each listed fixture output is covered by its existing project-authorship record before adding release permission. | PKG-07 | The checker can validate fields and hashes but cannot decide whether an attestation is sound or covers a particular output. | For the seven locked manifests, compare every `outputs[].path` with its source, recipe, note, rights-review record, and originating project-authored record. Record the disposition before editing `allowed_use`; stop only an output whose evidence does not cover it. Do not infer legal rights from a hash or checker pass. |

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency is recorded from the previous measured gate, not used as a stop budget
- [ ] `nyquist_compliant: true` set in frontmatter after final validation

**D-94 evidence precondition:** The release rule is settled; the factual output-by-output attestation coverage is not. Record each selected path's disposition during Plan 42-02 before changing its permission. An unsupported selected output keeps release permission absent and blocks the complete source release.

**Approval:** Autonomous phase execution is authorized; final validation sign-off remains pending evidence.
