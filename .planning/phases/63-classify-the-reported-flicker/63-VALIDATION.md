---
phase: "63"
slug: "classify-the-reported-flicker"
status: draft
nyquist_compliant: false
wave_0_complete: false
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

- **After every task commit:** `ctest --preset dev -R '^(stic|video|asm)$'` plus the focused runner-process case when the task touches it.
- **After every plan wave:** `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` and the release counterpart.
- **Before `/gsd-verify-work`:** `sh tools/gate.sh` green.
- **Max feedback latency:** ~240 s.

---

## Per-Task Verification Map

Task IDs are assigned by the planner; the requirement-level checks below bind every task to an automated command.

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| TBD | 63-01 | 1 | FLK-02 | V5 | Five register-window limbs: blocked counter and latch at each exact tick | unit | `ctest --preset dev -R '^stic$'` | ❌ Wave 0 `stic_access.c` | ⬜ pending |
| TBD | 63-01 | 1 | FLK-02 | V5 | Four authored guests produce the hand-derived displayed vectors and pixels | integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 fixtures/scenarios | ⬜ pending |
| TBD | 63-01 | 1 | FLK-03 | V8 | 13-frame XRGB equality; a flipped pixel fails at the named coordinate | integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 harness args | ⬜ pending |
| TBD | 63-02 | 2 | FLK-04 | V5 | Steady vector passes; three corrupted vectors fail for exactly their flag | unit | `ctest --preset dev -R '^video$'` | ❌ Wave 0 `video_flicker.c` | ⬜ pending |
| TBD | 63-02 | 2 | FLK-01 | V8 | Probe classifies synthetic reports; refuses CI and output outside `refs/`; owner table is H63-1 | unit/integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 probe/reports | ⬜ pending |
| TBD | 63-02 | 2 | FLK-05 | V8 | Decision record exists; FLK-05 excluded; D-111 row; no title bytes | structural/gate | `sh tools/gate.sh` | ❌ Wave 0 docs/ledgers | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `tests/video/video_flicker.c` — FLK-04 positive + three judges.
- [ ] `tests/stic/stic_access.c` `stic.window.reg-edges` + `stic.judge.reg-window-edges` — FLK-02.
- [ ] `fixtures/FX-diag-flicker-1/{manifest.json,*.asm,*.listing.txt}` and the pack images — FLK-02.
- [ ] Four `data/scenarios/diag-flicker-1-*.ivss` and their runner registrations — FLK-02.
- [ ] `tests/host/ivs_host_harness.c` `--expect-frame`/`--flip-pixel` and two runner-process cases — FLK-03.
- [ ] `tools/flicker-probe.sh` + `tests/flicker/reports/*` + runner-process cases — FLK-01 probe.
- [ ] `data/rights/displayed-table.json`, `docs/RIGHTS.md`, `docs/handoffs.md`, `data/expected/handoffs.ids`, `claims.sh` pinned lists, `important-gates-excluded.ids`, `PROJECT.md` D-111 — FLK-05.

*Existing infrastructure covers the rest; no framework install, no new CI lane.*

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The per-title `displayed` table and the title verdict | FLK-01, VIS-03 | Agents must not run owner-local games (D11 hard stop); the table is owner-local and uncommitted | Run `tools/flicker-probe.sh` on the owner's images in `refs/`, read the table privately, report the classification; handoff H63-1 |

*All other phase behaviors have automated verification.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 300 s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
