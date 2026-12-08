---
phase: "56"
slug: "prove-beacon-catch-through-the-dynamically-loaded-module"
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-12-07"
---

# Phase 56 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Existing CMake + CTest; no new framework or dependency |
| **Config file** | `tests/CMakeLists.txt` |
| **Quick run command** | `sh "$phase56_scratch/beacon-catch-smoke.sh" positive` on the warmed dev build after the feasibility pass. The scratch driver accepts an individual control mode or `all` for the positive and all four controls. |
| **Full runner-process command** | `ctest --preset dev -R '^runner-process$' --output-on-failure` |
| **Full suite command** | `sh tools/gate.sh` followed by `dash tools/gate.sh` |
| **Feedback targets** | Measure warmed probe rebuild plus direct smoke against the 30-second iteration target. The historical full runner-process baseline was 34.90 seconds. Measure baseline and candidate again in matched conditions. |

---

## Sampling Rate

- **During implementation:** After a recorded feasibility pass, use `sh -n` and the inventory check for shell changes, rebuild only `ivs_libretro_probe` when its source changes, and run the direct positive smoke plus any controls affected by the edit. Use the ordinary dynamic load and the frozen judge in each fresh watchdog-bounded process. Record actual iteration time and investigate infrastructure overhead if it exceeds 30 seconds. Remove the scratch driver and outputs at handoff.
- **At wave and task boundaries:** Wave 1 ends with the disposable feasibility verdict. A no-go ends execution. After a pass, run the full runner-process before changing recurring code as the wave-transition baseline, again with all candidate cases, and on the final selected tree. Use the GSD consistency checks for planning-only commits.
- **Before `$gsd-verify-work`:** Full runner-process and both local gate forms must be green. Require the named rejection and unaffected-lane evidence for all four candidate controls. Run the approved workflow-shape and Ubuntu-substance checks before any hosted push.
- **Cost measurement:** Time the direct smoke, the positive plus all four controls as a case group, and the whole runner-process suite separately. Compare the newly matched full-suite baseline and candidate measurements. Preserve the distinct 34.90-second historical full-suite baseline as context.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 56-01-01 | 01 | 1 | PLAY-04 | T-56-01 / — | Generated project content only; no hidden memory/debug observation | Static derivation | Source/profile review; no positive run until the schedule and callback predicates are frozen | ❌ W0 | ⬜ pending |
| 56-01-02 | 01 | 1 | PLAY-04 | T-56-01 / — | Bounded ordinary-content session with separate input, callback, XRGB and PCM observations; beacon-lane stall fails its earlier movement marker with callbacks live | Integration feasibility | Disposable task-scratch probe; positive plus four same-judge live controls; each session watchdog-bounded | ❌ W0 | ⬜ pending |
| 56-02-01 | 02 | 2 | PLAY-04 | T-56-05 / T-56-06 / T-56-07 | Recurring checks use manifested project fixtures and retain a live falsifier for every acceptance predicate | Direct smoke / integration / negative control | `sh "$phase56_scratch/beacon-catch-smoke.sh" positive` for iteration, `all` for the candidate group, and `ctest --preset dev -R '^runner-process$' --output-on-failure` at the boundary | ❌ W0 | ⬜ pending |
| 56-02-02 | 02 | 2 | PLAY-04 | T-56-01 / — | Phase 55 contracts and build-only packaging remain intact | Regression / consistency | `sh tools/gate.sh` and `dash tools/gate.sh` | ✅ existing | ⬜ pending |

---

## Wave 0 Requirements

Existing infrastructure covers this phase: the dynamic fake frontend, `ivs_libretro_probe`, CMake/CTest `runner-process` registration, and the existing watchdog. The feasibility driver and generated content remain disposable until feasibility passes. No new dependency or framework installation is planned.

---

## Manual-Only Verifications

All phase behaviors have automated verification. No human UAT, GUI check, owner media, physical measurement, or external emulator is in scope.

---

## Validation Sign-Off

- [ ] All tasks have automated verification or a defined planning-only review.
- [ ] Every positive objective predicate has a live same-judge stand-in that makes it fail.
- [ ] Suppressed-input, beacon-lane-stall, video omission/blanking, and audio omission/blanking controls retain callback liveness and their required other output lane.
- [ ] No three consecutive implementation tasks lack automated verification.
- [ ] No watch-mode flags.
- [ ] `nyquist_compliant: true` set in frontmatter after phase validation.

**Approval:** pending

## Control amendment (2026-12-07)

The objective-progress control freezes the beacon lane transition using the
existing scratch-only `beacon-frozen` source mutation. Judge the earlier
XRGB movement marker as missing while the ordinary input schedule, frame calls,
and callbacks remain live. Do not use the hidden `V_PROGRESS` counter mutation:
the counter does not affect callback output and the module exports no memory
view. The positive, suppressed-action, video-blanking, and audio-blanking
controls remain unchanged.
