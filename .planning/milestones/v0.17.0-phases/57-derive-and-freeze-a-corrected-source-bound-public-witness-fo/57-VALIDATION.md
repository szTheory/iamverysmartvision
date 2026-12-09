---
phase: "57"
slug: "derive-and-freeze-a-corrected-source-bound-public-witness-fo"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-08"
---

# Phase 57 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest; disposable shell driver; no new framework or dependency |
| **Config file** | `tests/CMakeLists.txt` (existing `runner-process` registration) |
| **Quick run command** | `sh "$phase57_scratch/feasibility.sh" positive` (scratch driver; created and frozen before the run) |
| **Controls command** | `sh "$phase57_scratch/feasibility.sh" controls` (only after a positive pass) |
| **Full suite command** | `ctest --preset dev -R '^runner-process$' --output-on-failure` |
| **Full gate** | Not required for Phase 57 (local-only feasibility gate, no production edit): narrowed to the `runner-process` regression above — see guardrail 12. |
| **Estimated runtime** | Positive/controls: ≤ 15 s per child (armed watchdog); full `runner-process`: existing baseline |

---

## Sampling Rate

- **Before the positive:** `sh -n` the wrapper; verify the oracle commit/SHA-256 and comparator hashes; run the
  watchdog self-control (quiet stop + one-second expiry with marker-before-TERM and reap).
- **Positive:** one child, 8 calls, 15-second bound. On failure, record the first failed predicate and stop.
- **Controls:** only after the positive; four fresh children, same judge, 15-second bound each.
- **Before `/gsd-verify-work`:** the `runner-process` regression green with the Phase 55 cases unchanged. The full `sh tools/gate.sh` + `dash tools/gate.sh` gate is explicitly out of scope for Phase 57: the phase makes no production edit (guardrails 5, 10, 11) and adds no CI lane or gate step by default (guardrail 12), so exercising the entire suite and both shell dialects is disproportionate to confirming one preserved test group.
- **Max feedback latency:** 15 s per child.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 57-01-01 | 01 | 1 | PLAY-04 | T-57-01 | Every oracle value traces to source; schedule maps to the IVSS consumer | static derivation review | inspect `57-ORACLE.md` against cited lines; `git diff --check` | ❌ W0 | ⬜ pending |
| 57-01-02 | 01 | 1 | PLAY-04 | T-57-02 / T-57-05 | Frozen schedule reaches the objective; digest binding precedes the run | integration feasibility | `sh "$phase57_scratch/feasibility.sh" positive` | ❌ W0 (scratch) | ⬜ pending |
| 57-01-03 | 01 | 1 | PLAY-04 | T-57-03 / T-57-04 | Same judge rejects suppressed action, beacon stall, video blank, audio blank with liveness live | integration feasibility | `sh "$phase57_scratch/feasibility.sh" controls` | ❌ W0 (scratch) | ⬜ pending |
| 57-02-01 | 02 | 2 | Phase 55 preservation | T-57-08 | Exact-null Lamp Tone, no-file-access, ordinary-content lifecycle/refusal | integration regression | `ctest --preset dev -R '^runner-process$' --output-on-failure` | ✅ existing | ⬜ pending |
| 57-02-02 | 02 | 2 | Repo hygiene | T-57-09 | No production/recurring-test edits; scratch removed | static | `git status --porcelain`; `sh -n` on wrapper; verdict record non-empty | ✅ existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `.planning/phases/57-.../57-ORACLE.md` — the frozen corrected schedule, XRGB/PCM witness and control matrix,
      derived from the cited source lines.
- [ ] `$phase57_scratch/feasibility.sh` and the scratch driver/capture implementation — disposable, hashed before the
      positive, removed at handoff.
- [ ] `$phase57_scratch/build/` — disposable sanitized Ninja build (`Debug`, `-O1 -g`, `IVS_SAN=ON`, `IVS_WERROR=ON`,
      `IVS_FAULT_CONTROLS=ON`), matching the Phase 56 recipe (`56-ORACLE.md:14-21`).
- [ ] No recurring test/CMake/probe edit until the gate passes; if it passes, a later phase decides recurring
      coverage and cost.

---

## Security Domain

> `security_enforcement` is enabled (`security_asvs_level: 1`).

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No identity or session in this test seam. |
| V3 Session Management | no | No session state. |
| V4 Access Control | no | Local disposable test; no authorization boundary. |
| V5 Input Validation | yes | Validate every callback's width/height/pitch/extent before indexing; `memcpy` unaligned pixel words; check `frames × 2` and buffer bounds before the audio loop; reject malformed geometry/size as an infrastructure finding. |
| V6 Cryptography | yes (integrity only) | SHA-256 (`shasum -a 256` or `cmake -E sha256sum`) binds the oracle and comparator; no confidentiality or authentication claim. |

### Known Threat Patterns for this stack

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malformed video callback (wrong pitch/size) → out-of-bounds read | Tampering / DoS | Check `width==159`, `height==96`, `pitch>=636` before indexing; refuse and record. |
| Malformed audio batch (huge/zero extent) | DoS | Validate the batch frame count and global range before indexing; return the consumed count. |
| Untrusted content path / FIFO block | DoS | The module stats before opening (`host/libretro/ivs_libretro.c:269-329`); the test uses only manifested project-authored files in a `mktemp` scratch dir. |
| Leftover child process / hung module | DoS | Armed 15-second watchdog, marker before TERM, reap; self-control before the positive. |
| Digest mismatch / edited oracle after the run | Tampering | Commit and hash the oracle and comparator before the positive; verify the digests in the verdict record. |
| Path injection into scratch commands | Tampering | Quote paths; use `mktemp -d`; never `eval` untrusted values. |

---

## Manual-Only Verifications

All phase behaviors have automated verification. No owner-local observation is required to decide the feasibility
gate; the positive and controls are machine-judged through public callbacks only.

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 15 s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending

---

## Closing note (appended 2026-12-09, Phase 58)

The frozen `feasibility_status: passed` verdict from Phase 57 stands. Phase 58's
committed case (`tests/ivs_libretro_probe.c` `--mode objective`, the source-cited
`data/expected/libretro-objective.ids` and `tests/libretro-objective.sh`)
supersedes this disposable validation. This draft record is not rewritten; the
note is appended.
