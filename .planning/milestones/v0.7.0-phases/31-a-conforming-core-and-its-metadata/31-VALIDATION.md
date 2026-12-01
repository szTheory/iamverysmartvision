---
phase: "31"
slug: "a-conforming-core-and-its-metadata"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-01"
---

# Phase 31 — Validation Strategy

> Reconstructed from the three plans, their summaries and the review's fix report (State B: no
> VALIDATION.md existed). Every task carries an `<automated>` block that is a gate-backed command, and
> the code review's CR-01 added the one behavioural case the phase was missing.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | the project's own gate — `tools/gate.sh` (38 steps, 420 controls, 238 fault runs, 29 goldens), CMake/ctest beneath it, plus each check step's in-step selftests |
| **Config file** | `CMakeLists.txt`, `CMakePresets.json`, `tools/check/steps/*.sh`, `data/expected/gate-steps/*.ids` |
| **Quick run command** | `./build/dev/tests/ivs_libretro_input` (the 39-probe binding case), `sh tools/check/libretro-shape.sh`, `sh tools/check/libretro-input.sh`, `tests/runner-process-tap.sh --only libretro` |
| **Full suite command** | `sh tools/gate.sh` · `dash tools/gate.sh` · `sh tools/gate-linux.sh` |
| **Estimated runtime** | ~1 s quick · 2-12 min full gate (cache dependent) · ~11-12 min container gate |

---

## Sampling Rate

- **After every task commit:** the task's own `<automated>` block
- **After every plan wave:** `sh tools/gate.sh` and `dash tools/gate.sh`
- **Before the phase exit:** both shells green and `cmp`-identical after the three timing families are
  normalised, plus the container gate
- **Max feedback latency:** ~12 min for the whole gate

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 31-01-01 | 01 | 1 | FE-01 | T-31-01..T-31-06 | the module links the unchanged core; the declaration vendors nothing; the import set bounds the filesystem surface | gate step + linker pin | `sh tools/check/host-symbols.sh` both directions, `libretro-abi exported=25/25 extra=0 missing=0` | ✅ | ✅ green |
| 31-01-02 | 01 | 1 | FE-01 | T-31-02 | the shape pin reads a different file from the export pin; a swapped pair is refused | checker + stand-in | `sh tools/check/libretro-shape.sh` → `libretro-abi-shape 61/61`; `libretro-abi-shape-stale` stand-in | ✅ | ✅ green |
| 31-01-03 | 01 | 1 | FE-01 | T-31-07 | the input table is total over the 31 bits and the adapter's mapping is generated from it | checker + stand-in | `sh tools/check/libretro-input.sh` → `mapped=31/31 unmapped=0 total=31`; `libretro-input-unreachable` stand-ins | ✅ | ✅ green |
| 31-02-01 | 02 | 2 | FE-01 | T-31-08..T-31-10 | four pin cases inside `runner-process`, each printing its token as a TAP comment, with a stand-in that fails | suite case | `runner-process.libretro.exports` / `.shape` / `.input` / `.one-frame` → seven new ids, `tests-expected +7×2` | ✅ | ✅ green |
| 31-02-02 | 02 | 2 | FE-01 | T-31-11, T-31-12 | the one-frame case reads the pixels, not just the call count (WR-07) | suite case | `-- libretro-frame frames=2 audio=1602 api=1 reload=0 distinct=2` | ✅ | ✅ green |
| 31-02-03 | 02 | 2 | FE-01 | T-31-09 | the bit that is neither mapped nor declared is refused by name | stand-in | `libretro-input` on a copy with an unreachable row → `-- FAIL libretro-input-unreachable` | ✅ | ✅ green |
| 31-03-01 | 03 | 3 | FE-01 | T-31-15 | the rights row lands before the artifact it governs | record + gate | `rights=22 rights-cleared=2` recomputed from `data/expected/rights.ids` | ✅ | ✅ green |
| 31-03-02 | 03 | 3 | FE-01 | T-31-13, T-31-14 | three registry rows with eleven toy mirrors in one commit; `FE-01` `Complete` in the same commit | registry recompute | `gates=171 lines=502` recomputed, eleven toy registries compared to their own counts | ✅ | ✅ green |
| 31-03-03 | 03 | 3 | FE-01 | T-31-16, T-31-17 | the exit line is assembled from the gate's own TAP files; the container leg is the recorded replay | full gate + container | `sh`/`dash` pass lines `cmp`-identical; `gate-linux: exit 0` | ✅ | ✅ green |
| 31-FIX-01 | fix | — | FE-01 | T-31-04 | the content path is stat-ed before it is opened, so a FIFO is a named refusal in 0.074 s (CR-03's review finding WR-02) | behavioural case | `mkfifo f.ivsc; ivs_libretro_probe … f.ivsc` → `retro_load_game refused: the content path is not a regular file`, exit 1 | ✅ | ✅ green |
| 31-FIX-02 | fix | — | FE-01 | T-31-07 | the 31 bindings have a behavioural case, so a direction bug cannot ship (CR-01/WR-01) | behavioural case | `./build/dev/tests/ivs_libretro_input` → `libretro-input-bindings rows=31 probes=39 ok=39` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements. No framework was installed. The phase landed ids
inside the existing `runner-process` suite, two non-gate-step checkers, one behavioural C case and
registry rows, which is what I15 requires (`steps=38`, `faults=238`, `goldens=29`, `controls=420`).

---

## Manual-Only Verifications

None. The one procedure no hosted tool can perform — a real RetroArch session — is deliberately **not**
a phase exit criterion (W27); it becomes `H30-1`'s handoff row in Phase 33 with a gate-checked
precondition.

---

## Known Deviation (stated, not papered over)

The code review found **three Critical defects in the adapter** — a direction bug that delivered a
nearly-vertical stick as ENE, a log-level enum off by one, and a second `retro_load_game` that killed a
running game — plus eight warnings. All eleven are fixed (`31-REVIEW-FIX.md`), and the phase's evidence
is stronger for it: the binding case that would have caught the first one now exists. What this means
for validation is that the phase's **original** automated coverage was incomplete in the one place the
plans did not reach — the adapter's own behaviour — and the gap is now closed by `31-FIX-01/02` rather
than by an argument.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (none are MISSING)
- [x] No watch-mode flags
- [x] Feedback latency < 12 min for the full gate
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-01

## Validation Audit 2026-12-01

| Metric | Count |
|---|---|
| Gaps found | 1 |
| Resolved | 1 |
| Escalated | 0 |
