---
phase: "55"
slug: "launch-a-project-owned-demo-without-content"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-06"
---

# Phase 55 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | CMake/CTest; C17 test executables |
| **Config file** | `CMakePresets.json` |
| **Quick run command** | `cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` |
| **Full suite command** | `ctest --preset dev` |
| **Estimated runtime** | Target under 30 seconds for `runner-process`; measured 34.90 seconds during the feasibility gate |

---

## Sampling Rate

- **After every task commit:** Run the quick `runner-process` command after cheap consistency checks.
- **After every plan wave:** Run `ctest --preset dev`.
- **Before `$gsd-verify-work`:** Run the full local project gate and confirm it is green.
- **Max feedback latency:** 30 seconds for the focused test; record actual timing during execution.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 55-01-01 | 01 | 1 | DEMO-01, DEMO-02 | T-55-01, T-55-02, T-55-03 | Positive stand-ins pass while blank, missing and stuck-idle output and injected stat and query fail the same judges. Production source stays unchanged. | Integration / negative control | `sh -n tests/runner-process-tap.sh && cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` | Existing harnesses, new controls | green — focused runner passed; 34.90 s |
| 55-01-02 | 01 | 1 | DEMO-01, DEMO-02, DEMO-03 | T-55-01, T-55-02, T-55-03 | Unchanged module passes the Lamp Tone oracle through ordinary content and preserves the null-path refusal. Real exact-null refusal provides fail-first evidence. | Integration / refusal | `cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` | Existing harnesses, new live modes | green — same focused runner; wave suite 22/22 |
| 55-02-01 | 02 | 2 | DEMO-01, DEMO-02, DEMO-03 | T-55-04–T-55-07 | Both exact-null launches in one init pass bounded output and input checks, observe zero file calls and directory queries, and preserve ordinary reload and refusals. | Integration / lifecycle | `sh -n tests/runner-process-tap.sh && cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` | Existing behavior tests, new runtime cases | green — focused and full 22-test suite passed |
| 55-02-02 | 02 | 2 | DEMO-03 | T-55-08 | The real module and generated .info pair agree on the stem, and the actual .info matches the template and all current pins. | Build artifact / metadata regression | `sh -n tests/runner-process-tap.sh && cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` | Existing checker, new build output | green — generated copy matched; all 17 metadata pins passed |
| 55-03-01 | 03 | 3 | DEMO-01, DEMO-03 | T-55-09 | Runtime true capability and generated metadata agree with passing null behavior, and every other metadata pin and ordinary refusal holds. | ABI / metadata regression | `cmake --build --preset dev && ctest --preset dev -R '^runner-process$'` | Existing checker and probe | green — live advertisement, exact-null reload, and metadata checks passed |
| 55-03-02 | 03 | 3 | DEMO-01, DEMO-02, DEMO-03 | T-55-10 | The docs carry the provenance and synthetic scope. The build contains the runtime pair and source/install archive inventories exclude it. | Source and staged install membership | `phase55_members=$(mktemp -d) && (trap 'rm -rf "$phase55_members"' EXIT; git archive --format=tar --output="$phase55_members/source.tar" HEAD -- host/libretro && tar -tf "$phase55_members/source.tar" > "$phase55_members/members" && grep -qFx 'host/libretro/ivs_retro_libretro.info.in' "$phase55_members/members" && if grep -qE -e '/ivs_retro_libretro\.info$' -e '/ivs_retro_libretro\.so$' -e '/ivs_retro_libretro\.dylib$' "$phase55_members/members"; then exit 1; else test "$?" -eq 1; fi)`<br>`sh tools/gate.sh` | Existing archive and install routes | green — archive, staged install, and full gate passed; 38/38 steps |
| 55-03-03 | 03 | 3 | DEMO-01, DEMO-02, DEMO-03 | T-55-11 | Curated registry rows resolve to live existing-suite test IDs and exact recomputed counts. | Registry / inventory | `phase55_registry=$(mktemp -d) && (trap 'rm -rf "$phase55_registry"' EXIT; git -c core.quotePath=false ls-files --cached --others --exclude-standard > "$phase55_registry/files" && ROOT="$PWD" CHECK_DIR="$PWD/tools/check" FILELIST="$phase55_registry/files" sh tools/check/steps/important-gates.sh)` | Existing registry checker | green — all requirement mappings and recomputed counts passed |

The wave-1 entry tasks recorded feasibility PASS before wave 2 began. Test-only stand-ins prove judge liveness; shipped behavior is covered by the later live dynamic and source-included results. The no-go contingency was not triggered.

---

## Test-only Entry Gate (Wave 1)

- [x] Add a test-only feasibility gate before adapter changes; demonstrate a positive demo-shaped callback passes the output judge and a blank or missing-output stand-in fails that same judge.
- [x] Demonstrate the file-access judge rejects an injected access attempt; count frontend system-directory queries separately from intercepted module file calls.
- [x] Keep the module source unchanged until both negative controls and the positive stand-in pass.
- [x] No-go contingency was not triggered; the existing runner judged the contract before adapter implementation.

---

## Manual-Only Verifications

All phase behaviors have automated verification. A GUI smoke is optional supplemental evidence and cannot replace or gate the fake-frontend checks.

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verification
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] The test-only entry gate ran before any adapter source change
- [x] No watch-mode flags
- [ ] Feedback latency under 30 seconds for the focused test (observed 34.90 seconds)
- [x] `nyquist_compliant: true` set in frontmatter after the plan's requirements are satisfied

**Approval:** validated by recorded automated evidence. All DEMO requirements have passing behavioral and packaging checks. The focused runner exceeded the 30-second target; it remains a feedback-latency improvement opportunity, not a coverage gap.

## Post-Review Verification

- The no-game ABI command value is independently pinned at 18; the live ABI shape comparison passed 62/62 rows.
- The dash-prefixed relative-path form is covered by `runner-process.libretro.dash-paths`; the post-fix full dev suite passed 22/22 tests.
- The post-cleanup local gate passed 38/38 steps and 420/420 controls, including exact staged install membership.

## Validation Audit 2026-12-07

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
