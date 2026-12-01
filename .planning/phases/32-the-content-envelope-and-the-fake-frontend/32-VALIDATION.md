---
phase: "32"
slug: "the-content-envelope-and-the-fake-frontend"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: true) (#2117)
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-01"
---

# Phase 32 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Seeded from `32-RESEARCH.md` §14 (Validation architecture) and §8 (Verification strategy).

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | the project gate (`tools/gate.sh`, 38 steps) + `ctest`, presets `dev` and `release` |
| **Config file** | `CMakePresets.json` (presets `dev`, `release`); no per-suite config file |
| **Quick run command** | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev -R runner-process --output-on-failure` |
| **Full suite command** | `sh tools/gate.sh`, then `dash tools/gate.sh` (**sequential**, lesson 33), then `sh tools/gate-linux.sh` |
| **Estimated runtime** | the gate's own `gate_s` median, recomputed from `.planning/ci-runs.tsv` at the plan's start commit (never quoted) |

---

## Sampling Rate

- **After every task commit:** the quick run command above.
- **After every plan wave:** the full gate under `sh` **and** `dash`, byte-identical after normalising
  `step-time`, `gate-time`, `gate-cpu`.
- **Before `/gsd:verify-work`:** the full suite plus the Ubuntu container leg (`tools/gate-linux.sh`, log
  copied first — W16) green.
- **Max feedback latency:** the quick run's wall time; a `runner-process` case that spawns per child is
  the measured cost driver, so a case must not add a child per planted path (lever 1).

---

## Per-Task Verification Map

Reconciled 2026-12-01 against the three committed plans (32-01: 3 tasks, 32-02: 3 tasks, 32-03: 2 tasks)
and `32-VERIFICATION.md` (21/21). The earlier draft carried a per-item map whose IDs did not match the
plans' task count and put `libretro-cases` in 32-03; the view lives in 32-02 Task 2.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|--------|
| 32-01-01 | 01 | 1 | FE-02 | T-32-01 | stat-before-open; the typed reader names absent / open / read / too-long distinctly; one refusal end to end with its own interposed count | integration | `ctest --preset dev -R '^runner-process$'` then `grep 'libretro-refusals' build/gate/dev/runner-process.txt` | ✅ green |
| 32-01-02 | 01 | 1 | FE-02 | T-32-01 | the other five classes, each refused by name with its own per-path count; the `io` limb's route measured (`fmemopen`) | integration | the same | ✅ green |
| 32-01-03 | 01 | 1 | FE-02 | T-32-02 | the fake frontend's three modes: geometry against the runner's own report, 31 bits driven through the module, the round-trip / determinism / cross-build refusal with `S1 != S2` liveness | integration | the same | ✅ green |
| 32-02-01 | 02 | 2 | FE-02 | T-32-04 | the `.info` parses against a closed vocabulary; `unknown=0`; blank refused; `display_version` equals the built artifact's own answer | integration + one child | the same, plus `sh tools/check/libretro-info.sh` | ✅ green |
| 32-02-02 | 02 | 2 | FE-02 | T-32-04 | the four judge limbs refuse a missing key, a blank, an unknown key and an out-of-vocabulary value, each by its own token; `libretro-cases` equals the inventory both ways | integration | the same | ✅ green |
| 32-02-03 | 02 | 2 | FE-02 | T-32-10 | the two registry rows land with `FE-02` `Complete`; the eleven toy registries and ten toy count files recomputed from their own trees | unit (registry) | `sh tools/check/run-controls.sh` and the `important-gates` step | ✅ green |
| 32-03-01 | 03 | 2 | FE-02 | T-32-05 | the page is inside the rights naming scan (11 → 12), shown live by an overlay limb | unit (control) | `sh tools/check/run-controls.sh rights-naming-ledger-pages` | ✅ green |
| 32-03-02 | 03 | 2 | FE-02 | — | the two appended ROADMAP corrections, anchored on phrases absent at HEAD | unit (records) | `sh tools/check/steps/records.sh` via the gate | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `tests/ivs_libretro_refusals.c` — the interposing TU (one include, four function-like macros)
- [x] `tools/check/libretro-info.sh` — the `.info` checker (awk inside, one child)
- [x] `data/expected/libretro-refusals.ids` — one row per planted path, per case
- [x] `data/expected/libretro-info.ids` — 17 keys with closed vocabularies, `@version` the one metavariable
- [x] `data/expected/libretro-state.ids` — the state case's expectations
- [x] The `io` limb's portability measurement (`fmemopen` route vs a fifth `ferror` macro), recorded before
      it is written — the one mechanism whose route is `[ASSUMED]` until measured.

*No framework install: the gate exists.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| none in this phase | — | — | — |

*All phase behaviors have automated verification. The real-RetroArch session is `H30-1`, a Phase 33
handoff row with `evidence: none`, and is **not** a phase exit criterion (W27).*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency under the quick run's wall time
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-01 (reconciled against the three committed plans and 32-VERIFICATION.md)
