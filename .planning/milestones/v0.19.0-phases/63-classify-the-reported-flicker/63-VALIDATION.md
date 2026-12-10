---
phase: "63"
slug: "classify-the-reported-flicker"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-10"
---

# Phase 63 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CTest (dev/release presets) + repo shell TAP harnesses |
| **Config file** | `CMakePresets.json`, `tests/CMakeLists.txt` |
| **Quick run command** | `ctest --preset dev -R '^(stic|video|asm)$'` |
| **Full suite command** | `sh tools/gate.sh` |
| **Estimated runtime** | ~240 s full gate; runner-process ~50 s |

---

## Sampling Rate

- **After every task commit:** the targeted subset for the plan — `ctest --preset dev -R '^stic$'` (63-02), `ctest --preset dev -R '^video$'` (63-04), `ctest --preset dev -R '^asm$'` plus the named scenario (63-01), or the focused `runner-process` cases (63-03, 63-05).
- **After every plan wave:** `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` and the release counterpart.
- **Before `/gsd-verify-work`:** `sh tools/gate.sh` green.
- **Max feedback latency:** ~240 s for the full gate, which is reserved for the wave/phase boundary. The 63-05 record-only tasks (63-05-02/03) run it per task deliberately: the pinned claim/rights/handoff and important-gates/requirements checks have no sanctioned single-step entry point and no targeted ctest reads those records.

---

## Per-Task Verification Map

Task IDs are assigned by the planner; the requirement-level checks below bind every task to an automated command.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 63-01-01 | 63-01 | 1 | FLK-02 | T-63-01, T-63-02 | Derivation committed first; the steady tracer asserts the hand-derived vector `no,yes,yes,yes` and pixels 0/2 | integration | `ctest --preset dev -R '^asm$'` then `ivs-run … diag-flicker-1-steady.ivss` | ❌ Wave 0 `fixtures/FX-diag-flicker-1/` + scenarios | ✅ green |
| 63-01-02 | 63-01 | 1 | FLK-02 | T-63-01, T-63-03 | `flicker-edge` plus the skip/late/early scenarios assert the frozen vectors and pixels | integration | `ivs-run … diag-flicker-1-{skip,late,early}.ivss` | ❌ Wave 0 fixtures/scenarios | ✅ green |
| 63-02-01 | 63-02 | 2 | FLK-02 | T-63-04 | Five register-window limbs: blocked counter and latch at each exact tick | unit | `ctest --preset dev -R '^stic$'` | ❌ Wave 0 `stic_access.c` | ✅ green |
| 63-02-02 | 63-02 | 2 | FLK-02 | T-63-05, T-63-06 | Judge moves before-open/at-close/after-close to accepted; at-open and last-inside stay accepted | unit (judge) | `ctest --preset dev -R '^stic$'` | ❌ same case | ✅ green |
| 63-03-01 | 63-03 | 2 | FLK-03 | T-63-07, T-63-08 | 13-frame XRGB equality; bounded fail-closed F-S1 parser | integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 harness args | ✅ green |
| 63-03-02 | 63-03 | 2 | FLK-03 | T-63-09 | `--flip-pixel` fails only at frame 6, x 51, y 35 | integration (judge) | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ same case | ✅ green |
| 63-04-01 | 63-04 | 1 | FLK-04 | T-63-10, T-63-12 | Pure classifier; steady vector passes with flags none | unit | `ctest --preset dev -R '^video$'` | ❌ Wave 0 `video_flicker.c` | ✅ green |
| 63-04-02 | 63-04 | 1 | FLK-04 | T-63-11 | Three corrupted vectors fail for exactly their named flag | unit (judge) | `ctest --preset dev -R '^video$'` | ❌ same case | ✅ green |
| 63-05-01 | 63-05 | 3 | FLK-01 | T-63-13, T-63-15 | Probe refuses CI and output outside `refs/`, batches, and classifies synthetic reports | unit/integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 probe/reports | ✅ green |
| 63-05-02 | 63-05 | 3 | FLK-05 | T-63-14, T-63-17 | Rights/handoff/decision records; D-111; no title bytes | structural/gate | `sh tools/gate.sh` (~240 s deliberate; record-only task) | ❌ Wave 0 docs/ledgers | ✅ green |
| 63-05-03 | 63-05 | 3 | FLK-05 | T-63-16 | FLK-02..05 Complete; five gate rows; FLK-05 exclusion; count recomputed | structural/gate | `awk …` count check then `sh tools/gate.sh` (~240 s deliberate; phase boundary) | ❌ Wave 0 registries | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] `tests/video/video_flicker.c` — FLK-04 positive + three judges.
- [x] `tests/stic/stic_access.c` `stic.window.reg-edges` + `stic.judge.reg-window-edges` — FLK-02.
- [x] `fixtures/FX-diag-flicker-1/{manifest.json,*.asm,*.listing.txt}` and the pack images — FLK-02.
- [x] Four `data/scenarios/diag-flicker-1-*.ivss` and their runner registrations — FLK-02.
- [x] `tests/host/ivs_host_harness.c` `--expect-frame`/`--flip-pixel` and two runner-process cases — FLK-03.
- [x] `tools/flicker-probe.sh` + `tests/flicker/reports/*` + runner-process cases — FLK-01 probe.
- [x] `data/rights/displayed-table.json`, `docs/RIGHTS.md`, `docs/handoffs.md`, `data/expected/handoffs.ids`, `claims.sh` pinned lists, `important-gates-excluded.ids`, `PROJECT.md` D-111 — FLK-05.

*Existing infrastructure covers the rest; no framework install, no new CI lane.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The per-title `displayed` table and the title verdict | FLK-01, VIS-03 | Agents must not run owner-local games (D11 hard stop); the table is owner-local and uncommitted | Run `tools/flicker-probe.sh` on the owner's images in `refs/`, read the table privately, report the classification; handoff H63-1 |

*All other phase behaviors have automated verification.*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 300 s
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-10 (automated audit; all eleven tasks green; FLK-01 title table is the H63-1 owner handoff)

## Validation Audit 2026-12-10

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
