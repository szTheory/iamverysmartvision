---
phase: "30"
slug: "the-owed-first-phase"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-11-30"
---

# Phase 30 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.
> Reconstructed from the two plans and their summaries (State B: no VALIDATION.md existed), because
> every task in this phase carries an `<automated>` block that is a gate-backed command — there is no
> framework to install and no Wave 0 to fill.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | the project's own gate — `tools/gate.sh` (38 steps, 420 controls, 238 fault runs, 29 goldens), CMake/ctest beneath it, plus the in-step selftests each check step carries |
| **Config file** | `CMakeLists.txt`, `CMakePresets.json`, `tools/check/steps/*.sh`, `data/expected/gate-steps/*.ids` |
| **Quick run command** | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<filelist> sh tools/check/steps/profile.sh` (30-01) / `sh tools/release-readiness.sh --selftest` (30-02) |
| **Full suite command** | `sh tools/gate.sh` — and `dash tools/gate.sh` for the second shell, `sh tools/gate-linux.sh` for the Ubuntu 24.04 container |
| **Estimated runtime** | ~2 s quick · ~113 s full gate · ~721 s container gate (measured at this phase's A15 commit) |

---

## Sampling Rate

- **After every task commit:** the task's own `<automated>` block, which is a gate step or an in-step selftest
- **After every plan wave:** `sh tools/gate.sh` and `dash tools/gate.sh`
- **Before `/gsd:verify-work`:** the full gate green under both shells, and the container gate green
- **Max feedback latency:** ~2 s for a single step, ~113 s for the whole gate

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 30-01-01 | 01 | 1 | TOOL-14 | T-30-01..T-30-07 | the sweep reads committed data only; `-DOUT` never passed by the gate; refusals print repo-relative paths; the reader stats before it opens | gate step + 4 scratch-tree probes | `sh tools/check/steps/profile.sh` with the four `profile-sweep-*` refusal probes | ✅ | ✅ green |
| 30-01-02 | 01 | 1 | TOOL-14 | T-30-01, T-30-03 | eight stand-ins, each refused by name; the inventory and the arms cannot disagree in either direction | in-step selftest | `profile-selftest=65/65` on the step's pass line + the `profile-selftest-missing` probe | ✅ | ✅ green |
| 30-01-03 | 01 | 1 | TOOL-14 | T-30-05 | eight registry rows under one name, eleven toy mirrors and ten count pins compared to their own registry | registry recompute | `gates=169 lines=499` recomputed from `data/expected/important-gates.ids`, both directions | ✅ | ✅ green |
| 30-02-01 | 02 | 2 | EV-11 | T-30-08..T-30-13 | blank/unresolvable/non-ancestor baselines refused by name; an empty range is never agreement | gate step + 6 scratch-repo probes | `sh tools/release-readiness.sh --history-incremental` over four constructed repos | ✅ | ✅ green |
| 30-02-02 | 02 | 2 | EV-11 | T-30-10, T-30-12 | the planted home-path finding is reported by pair, after the baseline only | in-step selftest | `sh tools/release-readiness.sh --selftest` → `selftest 10/10`, each case printing its own `ok` | ✅ | ✅ green |
| 30-02-03 | 02 | 2 | EV-11 | T-30-11 | the pin equals the full scan's finding set in both directions; no rights-bearing byte; no `ivs-` container left | full-scan equality + shape pins | `sh tools/hygiene.sh --history` vs the pin, both directions, plus the I15 shape pins | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework was installed and no stub file
was added: this phase lands ids inside an existing suite, consolidated controls, in-step selftests and
registry rows, which is exactly what `GUARDRAILS-v0.7` I15 requires (`steps=38`, `faults=238`,
`goldens=29` unmoved).

---

## Manual-Only Verifications

None. Both requirements are discharged by mechanisms the gate runs, and both were re-run on the clean
tree at `05b6cc9a`.

---

## Known Deviation (stated, not papered over)

`30-02` task 3's `<automated>` block asserts `>= 28` pinned pairs, and the tree reads **26**. Two
pinned rows (`5a9d2ead73`, `6d11e4e27e`) name commits that are **absent from the object database**, so
no scan can ever print them, while the file's own contract says a pair asserts that a scan reports it.
They were retired to prose with their values kept, which is why the "did not shrink" literal is the one
line of the plan's evidence that does not pass. The invariant that matters — the pin equals the full
scan's finding set **in both directions** (T-30-09) — passes, and the executor recorded this as
deviation 6 in `30-02-SUMMARY.md` rather than widening the check.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (none are MISSING)
- [x] No watch-mode flags
- [x] Feedback latency < 120 s for the full gate
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-11-30

## Validation Audit 2026-11-30

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
