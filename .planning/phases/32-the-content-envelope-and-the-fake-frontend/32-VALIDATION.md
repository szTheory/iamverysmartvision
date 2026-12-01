---
phase: "32"
slug: "the-content-envelope-and-the-fake-frontend"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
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

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 32-01-01 | 01 | 1 | FE-02 | T-32-01 | stat-before-open, refuse non-regular by name under a second | integration (artifact limb) | `ctest --preset dev -R runner-process` | ❌ W1 | ⬜ pending |
| 32-01-02 | 01 | 1 | FE-02 | T-32-01 | the typed reader names absent / open / read / too-long distinctly | integration | the same | ❌ W1 | ⬜ pending |
| 32-01-03 | 01 | 1 | FE-02 | T-32-01 | each of the six classes refused by name, each printing its own interposed count | integration (one spawn, per-path limbs) | `ctest --preset dev -R runner-process` then `grep 'libretro-refusals' build/gate/dev/runner-process.txt` | ❌ W1 | ⬜ pending |
| 32-01-04 | 01 | 1 | FE-02 | T-32-02 | a plant at a path the adapter never opens reports `intercepted=0` and is refused | integration (judge) | the same | ❌ W1 | ⬜ pending |
| 32-02-01 | 02 | 2 | FE-02 | — | geometry equals the runner's own observation for the same profile | integration | the same, plus `grep '^video.geometry ' "$IVS_TEST_OUT_DIR/runner/demo-lamp-tone-pass.report"` | ❌ W2 | ⬜ pending |
| 32-02-02 | 02 | 2 | FE-02 | — | all 31 bits move the snapshot | integration | the same | ❌ W2 | ⬜ pending |
| 32-02-03 | 02 | 2 | FE-02 | T-32-03 | round-trip, determinism, cross-build refusal, with `S1 != S2` liveness | integration | the same | ❌ W2 | ⬜ pending |
| 32-02-04 | 02 | 2 | FE-02 | T-32-04 | the `.info`'s 17 keys parse and compare; `unknown=0`; blank refused | integration + one child | the same, plus `sh tools/check/libretro-info.sh …` | ❌ W2 | ⬜ pending |
| 32-02-05 | 02 | 2 | FE-02 | T-32-04 | `display_version` equals the built artifact's own answer | integration | the same | ❌ W2 | ⬜ pending |
| 32-02-06 | 02 | 2 | FE-02 | T-32-04 | missing / blank / unknown each refused by name, and the restored file passes | integration (judge) | the same | ❌ W2 | ⬜ pending |
| 32-03-01 | 03 | 2 | FE-02 | — | `libretro-cases` view equals the inventory, both directions | integration (pure shell) | the same | ❌ W2 | ⬜ pending |
| 32-03-02 | 03 | 2 | FE-02 | T-32-05 | the page is inside the rights naming scan, shown live by an overlay | unit (control) | `sh tools/check/run-controls.sh rights-naming-ledger-pages` | ❌ W2 | ⬜ pending |
| 32-03-03 | 03 | 2 | FE-02 | T-32-04 | `savestate` in the `.info` is a recorded pin pair with a stale check | integration | the full gate's `files` step | ❌ W2 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `tests/ivs_libretro_refusals.c` — the interposing TU (one include, four function-like macros)
- [ ] `tools/check/libretro-info.sh` — the `.info` checker (awk inside, one child)
- [ ] `data/expected/libretro-refusals.ids` — one row per planted path, per case
- [ ] `data/expected/libretro-info.ids` — 17 keys with closed vocabularies, `@version` the one metavariable
- [ ] `data/expected/libretro-state.ids` — the state case's expectations
- [ ] The `io` limb's portability measurement (`fmemopen` route vs a fifth `ferror` macro), recorded before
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

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency under the quick run's wall time
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
