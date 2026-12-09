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
| 60-01-01 | 01 | 1 | GRAM-01, GRAM-02 | T-60-01, T-60-02 | author the positive + twin guests, freeze the derivation (backing word, blocked-write counter, displayed flag, pixels) before the first run, record the scratch Exit A/B | fixture regeneration + scratch run | `ivs_asm fixtures/FX-diag-gram-1/diag-gram-1.asm … && ivs_pack --ivsc …` | ❌ W0 | ⬜ pending |
| 60-01-02 | 01 | 1 | GRAM-01 | T-60-01 | freeze the two listings, the rights-clean manifest, and the build/inventory rows (fixtures.ids, listings.ids, asm.ids, pack.ids) | image build + inventory | `cmake --preset dev && cmake --build --preset dev && test -f build/dev/images/diag-gram-1.ivsc && test -f build/dev/images/diag-gram-1-twin.ivsc` | ❌ W0 | ⬜ pending |
| 60-02-01 | 02 | 2 | GRAM-01, GRAM-02 | T-60-04 | commit the positive + twin scenarios (exit-keyed asserts; positive `# expect-detail:` on Exit A) and register them + the copy list | runner-process scenario | `ivs-run --content-dir build/dev/images data/scenarios/diag-gram-1-pass.ivss` | ❌ W0 | ⬜ pending |
| 60-02-02 | 02 | 2 | GRAM-02 | T-60-04 | commit the three mutant controls (exit-keyed first-failing clauses) and the GRAM mutant loop | runner-process mutant | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$' --output-on-failure` | ❌ W0 | ⬜ pending |
| 60-03-01 | 03 | 2 | GRAM-02 | T-60-07 | in-process `stic.disc.gram-store` case: nonzero GRAM write past `gmem_window_ticks`, observe backing and counter | stic case | `ctest --preset dev -R '^stic$' --output-on-failure` | ✅ | ⬜ pending |
| 60-03-02 | 03 | 2 | GRAM-02 | T-60-07 | dead stand-in judge `stic.judge.disc-gram-store-dead` | stic case | `ctest --preset dev -R '^stic$' --output-on-failure` | ✅ | ⬜ pending |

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
