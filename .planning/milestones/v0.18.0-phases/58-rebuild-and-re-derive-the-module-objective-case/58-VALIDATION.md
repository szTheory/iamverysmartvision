---
phase: "58"
slug: "rebuild-and-re-derive-the-module-objective-case"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-09"
---

# Phase 58 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest; committed shell wrapper `tests/libretro-objective.sh`; no new framework or dependency |
| **Config file** | `tests/CMakeLists.txt` (existing probe/module/images targets); no new recurring case registration this phase |
| **Quick run command** | `sh tests/libretro-objective.sh self-control` (synthetic reports, `set -u`) |
| **Full suite command** | `IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset dev -R '^runner-process$' --output-on-failure` |
| **Estimated runtime** | wrapper self-control < 5 s; every per-task verify < 15 s; five module sessions ≤ 15 s each (armed watchdog); full `runner-process` at its existing baseline; the full local gate is the phase-boundary check and its measured duration is recorded in `58-RECEIPT.md` |

---

## Sampling Rate

- **After every task commit:** Run that task's own fast `<automated>` verify (the greps/build, or the wrapper `self-control`); every one is well under 15 s.
- **After every plan wave:** Run the full `runner-process` regression with `IVS_TEST_OUT_DIR` set, confirming Phase 55 cases unchanged.
- **Before `/gsd-verify-work`:** Positive + four controls + two corrupted-expectation stand-ins green; `58-RECEIPT.md` digest-bound.
- **Max feedback latency:** 15 s per task verify. The full local gate (`sh tools/gate.sh` and `dash tools/gate.sh`) is a PHASE-BOUNDARY check, not a per-task one: plan 58-03 task 2 runs it once and records its measured wall-clock duration in `58-RECEIPT.md`. The suite run (`ctest --preset dev -R '^runner-process$'`) is the wave-boundary check at its existing baseline runtime.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 58-01-01 | 01 | 1 | P2-01, P2-02 | T-58-01 | Census carries tokens/short SHAs only; the `H18-1` row is registered in the claims step and its five mirrors | static | `git diff --check 0a298adc^..0a298adc` + `grep` over `58-P2-CENSUS.md`/ledger/mirrors + `ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/claims.sh` | ✅ | ✅ green |
| 58-01-02 | 01 | 1 | COV-01 | T-58-02 | Expected values re-derived from source; ids frozen by digest before first run | build | `cmake --build --preset dev --target ivs_libretro_probe` + `grep` over the ids file | ✅ | ✅ green |
| 58-01-03 | 01 | 1 | COV-04 | T-58-05 | Wrapper parses under `sh` and `dash`, carries SPDX and `set -u`, and its self-control discriminates | unit | `sh -n tests/libretro-objective.sh` + `dash -n tests/libretro-objective.sh` + `sh tests/libretro-objective.sh self-control` | ✅ | ✅ green |
| 58-02-01 | 02 | 2 | COV-02 | T-58-03 | Four controls each reject exactly their named predicate; liveness live | integration | `IVS_OBJECTIVE_DERIVATION_COMMIT=<ancestor> IVS_OBJECTIVE_IDS_SHA256=<digest> sh tests/libretro-objective.sh positive <module> <probe> <images> <ids> fixtures/FX-beacon-catch-1 <ivs-asm> <ivs-pack>` then `… controls …` (same eight arguments) | ✅ | ✅ green |
| 58-02-02 | 02 | 2 | COV-03 | T-58-04 | Corrupted expectation fails at its named predicate; rest pass | integration | `… corrupted …` (same eight arguments and environment) + `sh tests/libretro-objective.sh self-control` | ✅ | ✅ green |
| 58-03-01 | 03 | 3 | COV-04 | T-58-05 | Wrapper exits 0 on synthetic all-pass, non-zero on forced rejection under `set -u` | unit | `sh tests/libretro-objective.sh self-control` and `dash tests/libretro-objective.sh self-control` | ✅ | ✅ green |
| 58-03-02 | 03 | 3 | preservation | T-58-10 | Phase 55 ordinary-content cases unchanged and green; requirement flips and exclusion rows land together | integration | `IVS_TEST_OUT_DIR=$(mktemp -d) IVS_TEST_NONCE=none ctest --preset dev -R '^runner-process$' --output-on-failure` then `sh tools/gate.sh` and `dash tools/gate.sh` (phase boundary) | ✅ | ✅ green |

The `positive`/`controls`/`corrupted` rows require the configured `dev` build tree (`build/dev/host/ivs_retro_libretro.dylib`, `build/dev/tests/ivs_libretro_probe`, `build/dev/images`, `build/dev/tools/asm/ivs_asm`, `build/dev/tools/pack/ivs_pack`), the frozen ids digest, and a derivation commit that is an ancestor of `HEAD`; the wrapper refuses by name otherwise. These commands are local by design and are not fast-gate registered (Phase 59 owns placement).

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Validation Audit 2026-12-09

**Result:** Nyquist-compliant. All seven tasks have an automated verify that was executed against the current tree (HEAD `d2d08a80`) and passed. No new test file was needed: the phase's evidence is the committed probe mode, wrapper, ids witness and records, all of which the plans' own verifies exercise.

| Task ID | Executed | Observed |
|---------|----------|----------|
| 58-01-01 | `git diff --check 0a298adc^..0a298adc`; census greps (four token/SHA pairs, the one relative path, reachability, three dispositions); no `/Users/` or Windows home path; `H18-1` in the ledger and all five mirrors; `claims.sh`; `PROJECT.md`/`57-ORACLE.md`/`57-VALIDATION.md` greps | clean; `-- claims pass claims=29 provisional=28 handoffs=12` |
| 58-01-02 | `cmake --build --preset dev --target ivs_libretro_probe`; 38-row count; every required ids row and citation; no `57-FEASIBILITY`/`57-ORACLE` reference | build up to date; all greps match |
| 58-01-03 | `sh -n`; `dash -n`; `self-control`; `set -u`/SPDX greps; case absent from `runner-process.ids` | both parses clean; `self-control result=pass forced-exit=1 … controls=4 stand-ins=4`, exit 0 |
| 58-02-01 | `positive` then `controls` with the full eight-argument invocation and `IVS_OBJECTIVE_DERIVATION_COMMIT=df48cd99…`, `IVS_OBJECTIVE_IDS_SHA256=a55f94a8…` | `positive result=pass first=none`; controls reject at `score`, `beacon-move`, `initial`, `pcm-tone`; exit 0 |
| 58-02-02 | `corrupted` then `self-control` | `corrupted video-lane result=reject first=initial`; `corrupted pcm-lane result=reject first=pcm-tone`; self-control pass; exit 0 |
| 58-03-01 | `sh` and `dash` self-control; receipt greps | both exit 0 with `self-control result=pass`; receipt carries the result and forced-rejection evidence |
| 58-03-02 | `ctest --preset dev -R '^runner-process$'`; `sh tools/gate.sh`; `dash tools/gate.sh`; receipt/exclusion/Complete greps | suite `100% tests passed` (38.84 s); both gates `gate: PASS` (sh 140.93 s, dash exit 0) with `steps=38/38 controls=420/420 faults=238/238 goldens=29 tests-expected=5202 handoffs=12 gates=175 lines=517`; all six exclusion rows and `Complete` flips present |

**Notes (not gaps):**

- Row 58-01-01's plan-time verify used `git diff --check HEAD^..HEAD`; a retroactive audit anchors it to the records commit `0a298adc` so the check still targets the records act rather than a later docs commit. All other commands ran as written.
- The `positive`/`controls`/`corrupted` verifies are only meaningful with the eight positional arguments and the two environment variables; the map now records the full invocation. The plans' abbreviated forms (`sh tests/libretro-objective.sh positive`) exit 1 with the usage line by design.
- The two gate runs are phase-boundary checks and each takes about 141 s, well above the per-task 15 s budget; the Sampling Rate section already classifies the gate this way. The `runner-process` suite took 38.84 s.
- The objective case stays unregistered from the fast gate by design; Phase 59 owns the placement decision. This is deferred coverage, not an unverified requirement.

---

## Wave 0 Requirements

- [x] `tests/ivs_libretro_probe.c` — `--mode objective` + `--objective-ids` + `--objective-role` (new mode)
- [x] `data/expected/libretro-objective.ids` — source-cited witness, digest-frozen
- [x] `tests/libretro-objective.sh` — wrapper with positive/controls/corrupted/self-control subcommands
- [x] `58-P2-CENSUS.md`, `58-RECEIPT.md` — records

*Existing infrastructure covers the build, module, probe and generated images.*

---

## Manual-Only Verifications

*All phase behaviors have automated verification. No owner-local observation is required.*

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency: per-task < 15 s; the full gate is measured once at the phase boundary
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** approved 2026-12-09

## Validation Audit 2026-12-09 — counts

| Metric | Count |
|---|---|
| Gaps found | 7 |
| Resolved | 7 |
| Escalated | 0 |
