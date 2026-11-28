---
phase: "24"
slug: "route-witness-and-close"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-28"
---

# Phase 24 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `ctest` + the project's TAP shell suites + the `tools/gate.sh` step/control runner |
| **Config file** | `tests/CMakeLists.txt`, `tools/gate.sh`, `tools/check/run-controls.sh` |
| **Quick run command** | `f=$(mktemp); git ls-files > "$f"; ROOT="$PWD" CHECK_DIR=tools/check FILELIST="$f" sh tools/check/steps/hygiene.sh; rm -f "$f"` |
| **Full suite command** | `sh tools/gate.sh` |
| **Estimated runtime** | ~82–160 s full gate (host-dependent; the per-task loop is seconds) |

---

## Sampling Rate

- **After every task commit:** the affected step plus the four consistency steps (`files`, `manifests`, `integrity`, `important-gates`) and `sh tools/check/run-controls.sh`
- **After every plan wave:** `sh tools/gate.sh`, both shells compared byte for byte
- **Before `/gsd:verify-work`:** full suite green, plus the container gate's copied log and the W15 limb run on the cleaned tree
- **Max feedback latency:** 90 s per task (the two-shell gate is the wave exit, not per task)

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 24-01-01 | 01 | 1 | EV-09 (criterion 1) | — | the container gate ran, its log copied first, its summary line equal to the macOS gate's | verify-block probe | `docker info` rc; `cmp` of the two last lines; `docker ps -a`/`docker images`/`docker volume ls` carry no `ivs-` name | ❌ W0 | ⬜ pending |
| 24-02-01 | 02 | 1 | EV-09 (criterion 2) | T-24-01 | the limb fails on a planted FIFO for its own stated reason and passes on a cleaned tree | in-step selftest | `hygiene` selftest cases + `hygiene-selftest=N/N` on the pass line | ❌ W0 | ⬜ pending |
| 24-02-02 | 02 | 1 | EV-09 (criterion 2) | T-24-01 | a plain tracked file at the same name does not fire; an ignored regular file at depth 1 does | in-step selftest | the two specificity limbs, same inventory | ❌ W0 | ⬜ pending |
| 24-02-03 | 02 | 1 | EV-09 (criterion 2) | — | the three root paths are gone and the cleaned tree passes | verify-block probe | `ls fifo.in fifo.out two.bin` → three "No such file"; the limb prints no token | ✅ existing | ⬜ pending |
| 24-03-01 | 03 | 2 | EV-09 (criterion 3) | — | packet named the only recorded resolver; six rows still `open` with an appended pointer; `handoffs=9` | gate pass line + file assertions | `handoffs=9`, `pending-resolvers=20 open=101`, the appended pointers present | ✅ existing | ⬜ pending |
| 24-03-02 | 03 | 2 | EV-09 (criterion 4) | — | each falsified sentence corrected inline **and** by an appended amendment | source assertions | `grep` for each corrected sentence and its amendment | ✅ existing | ⬜ pending |
| 24-03-03 | 03 | 2 | EV-09 (criterion 5) | — | the cost window recomputed, one checkpoint word per phase, the release line one recomputed line | arithmetic + source assertions | the recomputed medians from `.planning/ci-runs.tsv`; `RELEASE-OPS.md` (i.4) present, (i.2) byte-unchanged | ✅ existing | ⬜ pending |
| 24-03-04 | 03 | 2 | EV-09 (criterion 5) | — | the close record carries the nine sections and the four dispositions | source assertions | nine `## ` sections in `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`; the four dispositions named | ❌ W0 | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `data/expected/root-paths.ids` — the named paths the limb counts, one per line.
- [ ] `data/expected/hygiene-selftests.ids` — the selftest inventory the step reads, if it does not already exist; plus the sixth-inventory registration in `tools/check/steps/important-gates.sh:220-221` and its two prose sites, or the `hygiene mutant` row cannot resolve.
- [ ] `build/gate-linux.log` — copied from the container run **before** anything else.
- [ ] `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md` — the close record itself.
- Framework install: none.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| None | — | Every behaviour in this phase is a machine observation: a run's rc, a byte comparison, a token, a count, an appended sentence | — |

*All phase behaviors have automated verification.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 90s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
