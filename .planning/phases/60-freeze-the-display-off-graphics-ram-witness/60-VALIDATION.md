---
phase: "60"
slug: "freeze-the-display-off-graphics-ram-witness"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-09"
---

# Phase 60 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CTest + in-repo TAP suites (`ctest --preset dev`) |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `ctest --preset dev -R '^(stic|runner-process)$' --output-on-failure` |
| **Full suite command** | `sh tools/gate.sh` |
| **Estimated runtime** | targeted ~45 s; full gate ~125–190 s |

---

## Sampling Rate

- **After every task commit:** Run the targeted `stic` and `runner-process` suites.
- **After every plan wave:** Run the targeted suites plus `video`.
- **Before `/gsd-verify-work`:** `sh tools/gate.sh` must be green.
- **Max feedback latency:** ~60 s for the targeted loop; ~190 s for the full gate.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 60-01-01 | 01 | 1 | GRAM-01 | — | N/A | fixture regeneration | `ivs_asm …; cmp` listing digest | ❌ W0 | ⬜ pending |
| 60-01-02 | 01 | 1 | GRAM-01 | — | N/A | scenario (old core red) | `ivs-run … diag-gram-1-pass.ivss` | ❌ W0 | ⬜ pending |
| 60-01-03 | 01 | 1 | GRAM-02 | — | N/A | in-process observation | `ctest --preset dev -R '^stic$'` | ✅ | ⬜ pending |
| 60-01-04 | 01 | 1 | GRAM-01, GRAM-02 | — | N/A | controls | `ivs-run` on the mutant scenarios | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `fixtures/FX-diag-gram-1/diag-gram-1.asm` and the committed listing
- [ ] `fixtures/FX-diag-gram-1/manifest.json` with the rights-clean recipe
- [ ] `data/scenarios/diag-gram-1-pass.ivss` plus the twin and control variants
- [ ] `data/expected/runner-scenarios.ids` and `data/expected/fixtures.ids` rows
- [ ] `tools/pack/CMakeLists.txt` image rule and `ivs_images` dependency

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Owner-local BurgerTime lead (`evidence: none`) | GRAM-02 | Commercial content and owner files are rights-bearing and stay outside the repo/CI | Run locally with the owner's IVSC/EXEC/GROM via the existing owner route; record only counts/flags and the result as a lead, never bytes, digests or captures. |

*All other phase behaviors have automated verification.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 190 s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
