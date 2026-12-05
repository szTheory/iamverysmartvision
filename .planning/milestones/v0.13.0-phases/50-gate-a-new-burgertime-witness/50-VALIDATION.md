---
phase: "50"
slug: "gate-a-new-burgertime-witness"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-05"
---

# Phase 50 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | None added; this phase changes evidence and planning records only |
| **Config file** | `.planning/config.json` |
| **Quick run command** | `git diff --check && sh tools/hygiene.sh --tree` |
| **Full suite command** | `sh tools/gate.sh` and `dash tools/gate.sh` at the PR boundary; no title runtime suite applies |
| **Estimated runtime** | Not estimated for this records-only phase; record the actual full-gate duration if run |

---

## Sampling Rate

- **After every task commit:** Run `git diff --check` and `sh tools/hygiene.sh --tree`.
- **After every plan wave:** Run `sh tools/gate.sh` and `dash tools/gate.sh` on the final phase candidate before any push.
- **Before `$gsd-verify-work`:** The final local gate must be green; documentary predicates are checked against tracked sources and requirements.
- **Max feedback latency:** Not estimated; no build or runtime probe is in scope.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 50-01-01 | 01 | 1 | VIS-04 | T-50-01 | No private media, paths, captures, raw outputs, or derived hashes enter tracked records | static-record | Inline VIS-04 record assertions and `git diff --cached --check HEAD && git diff --check HEAD && sh tools/hygiene.sh --tree` from Task 1 | Existing tools; phase records are outputs | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing shell and GSD tooling cover the phase's static evidence and traceability checks. No test framework, fixture, runtime binary, or CI change is required.

---

## Manual-Only Verifications

None. Title visuals are not a Phase 50 pass criterion; they remain unverified under the bounded no-go, and no owner action is required to accept that outcome.

---

## Validation Sign-Off

- [x] The plan task has an automated static verify command.
- [x] Sampling continuity: one task and one wave; the local gate runs on the final candidate.
- [x] Wave 0 covers all missing infrastructure references; none are required.
- [x] No watch-mode flags.
- [x] Feedback latency recorded: final static check and hygiene pass completed in about 12 seconds; no build/runtime suite applies.
- [x] `nyquist_compliant: true` set after validation.

**Approval:** validated — the bounded no-go is covered by tracked-source reconciliation and static record assertions; no persistent test or CI lane is needed.

## Validation Audit 2026-12-05

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
