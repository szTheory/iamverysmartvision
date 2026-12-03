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
| **Quick run command** | `sh tools/check/run-controls.sh` |
| **Full suite command** | `sh tools/gate.sh`; final parity also requires `dash tools/gate.sh`, `sh tools/hygiene.sh --tree`, and `sh tools/gate-linux.sh` |
| **Estimated runtime** | About 140 seconds for the host gate on the last measured tree; cold source-route rehearsal runs after the final implementation commit |

---

## Sampling Rate

- **After every task commit:** Run `sh tools/check/run-controls.sh`.
- **After every plan wave:** Run `sh tools/gate.sh` and `dash tools/gate.sh` with byte-identical final summaries.
- **Before `$gsd-verify-work`:** Run the full local gate, hygiene check, Ubuntu gate, and cold source-route rehearsal on the exact committed tree.
- **Max feedback latency:** About 140 seconds for the host gate based on the last measured tree; informational only, not a run budget.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 42-01-01 | 01 | 1 | PKG-07 | T-42-01 | Empty, unmapped, or non-release-authorized selected outputs are refused; the authorized positive passes. | integration/control | `sh tools/check/run-controls.sh` | ✅ existing; extend existing manifest control | ⬜ pending |
| 42-01-02 | 01 | 1 | PKG-07 | T-42-02 | The exact committed source archive extracts and builds through the existing cold route. | cold source build | `sh tools/release-rehearse.sh --source-route` | ✅ existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing CMake/CTest, gate, manifest-control, and source-rehearsal infrastructure covers this requirement; no new test framework or dependency is needed.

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

**Approval:** pending
