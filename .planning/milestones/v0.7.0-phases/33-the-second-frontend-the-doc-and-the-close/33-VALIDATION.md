---
phase: "33"
slug: "the-second-frontend-the-doc-and-the-close"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-01"
---

# Phase 33 — Validation Strategy

> Per-phase validation contract. Written at the phase close (the phase is a records-and-decision phase,
> so its validation is a set of record predicates rather than a test suite), reconciled against the
> committed plan and `33-VERIFICATION.md` (10/10).

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | the project gate (`tools/gate.sh`, 38 steps) + `ctest`; no new test framework and no new case |
| **Config file** | `CMakePresets.json` (presets `dev`, `release`) |
| **Quick run command** | the individual steps the plan names: `tools/check/steps/sources.sh`, `manifests.sh`, `files.sh`, `text.sh`, `claims.sh`, `important-gates.sh`, `hygiene.sh --tree` |
| **Full suite command** | `sh tools/gate.sh`, then `dash tools/gate.sh` (sequential, lesson 33), then `sh tools/gate-linux.sh` |
| **Estimated runtime** | the gate's own `gate_s` median, recomputed from `.planning/ci-runs.tsv` |

---

## Sampling Rate

- **After every task commit:** the step(s) that task's `<verify>` names.
- **After the plan:** the full gate under `sh` **and** `dash`, then the Ubuntu container leg.
- **Before `/gsd:verify-work`:** all three green.
- **Max feedback latency:** a step invocation; this phase adds **no child process and no new case**.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|--------|
| 33-01-01 | 01 | 1 | FE-03 | T-33-01 | the rights row and the `SRC-` id exist **before** any page of the source is opened (W12.1), proved by `git merge-base --is-ancestor` | record (ancestry) | `git merge-base --is-ancestor b955da92 1398ac6e` | ✅ green |
| 33-01-02 | 01 | 1 | FE-03 | T-33-02 | the bounded read takes nothing, quotes no absolute path, and records one outcome token from a closed set | record | `tools/check/steps/sources.sh` + `hygiene.sh --tree` | ✅ green |
| 33-01-03 | 01 | 1 | FE-03 | T-33-03 | the decision token has exactly one spelling tree-wide and its value is legal | record | `tools/check/steps/records.sh` via the gate | ✅ green |
| 33-01-04 | 01 | 1 | FE-03 | T-33-04 | `H30-1` carries `evidence: none`, its five mirrors plant their own defects, and its section cites the three gate-checked precondition ids (no new case) | record + ledger | `tools/check/steps/claims.sh` and the `claims-handoff-*` controls | ✅ green |
| 33-01-05 | 01 | 1 | FE-03 | T-33-05 | `FE-03` `Complete` with its registry row, and the eleven toy registries and ten toy count files recomputed from their own trees | record | `tools/check/steps/important-gates.sh` + `run-controls.sh` | ✅ green |
| 33-01-06 | 01 | 1 | FE-03 | — | the close prints one release-decision line and one checkpoint word, and claims nothing that was not run | record | the close record's own headings, asserted by the plan's Task 4 verify | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] None. This phase adds **no case, no child process and no new suite** — its validation is record
      predicates over files the gate already reads, plus the three environments it must leave green.

*Existing infrastructure covers all phase requirements.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| a real frontend loading the module, and the picture and the sound it produces | FE-03 | needs a GUI, and the project states nothing about picture or sound | `H30-1` — a ledger row with `evidence: none`, whose precondition is gate-checked by `runner-process.libretro.exports`, `.info` and `judge.libretro-symbols` |

---

## Validation Sign-Off

- [x] All tasks have an automated verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (there are none)
- [x] No watch-mode flags
- [x] Feedback latency under one step invocation
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-01 (reconciled against the committed plan and `33-VERIFICATION.md`)
