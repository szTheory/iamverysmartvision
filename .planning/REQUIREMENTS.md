# Requirements: iamverysmartvision

**Milestone:** v0.10.0 Visible Objects, Measurable Playability
**Defined:** 2026-12-03
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified “it runs Intellivision games” label.
**Scope:** `.planning/MILESTONE-CONTEXT.md`; **guardrails:** `.planning/ops/GUARDRAILS-v0.10.md`.

The v0.9.0 set is archived at `.planning/milestones/v0.9.0-REQUIREMENTS.md`. Earlier milestone sets are archived under `.planning/milestones/`.

## Active requirements

### Fixture release authorization

- [x] **PKG-07** — Every committed fixture output included in the complete tracked-file source archive has effective redistributability and explicit `allowed_use.release` permission in its joined manifest. Preserve the full source archive and the cold source-build route. The existing `manifests` checker must assert a nonempty selected output set, a positive authorized output, and refuse an effective-yes committed fixture whose included output lacks `release`. Correct the seven author-attested MIT records before another release; stop any specific record whose authorship evidence does not cover its output.
  *Exit evidence* — All selected committed fixture outputs join to valid effective-yes release-authorized manifests. The same checker accepts an authorized positive and reports the specific missing-release stand-in, while the original unknown-committed and other existing manifest controls preserve their intended findings. A `release-posture` registry row names the extended control and reconciles with the existing registry count checks. The correction applies to future releases.

### Conditional authored moving-object objective

- [x] **PLAY-03** — If the pre-planning differential proves a distinct failure class, a project-authored objective crosses logical input, guest response, visible STIC MOB motion, collision observation and guest progress through the existing `runner-process` path. Require consumed input plus guest-state change, different MOB coordinates with corresponding raw pixels at two displayed checkpoints, a nonzero collision observation, and a later objective result. A same-judge stand-in preserves input and visible motion while suppressing collision-to-progress and must fail for that result. Keep the fixture rights-cleared, within the runner's watchdog and 16-frame capture limit.
  *Retention gate* — After Phase 42 and before writing the Phase 43 plan, run the local probe against frozen inputs and expected checkpoints. The existing low-level MOB/collision checks, STIC collision diagnostic and Beacon Catch must pass when the proposed collision-to-progress transition is suppressed, while the proposed same-judge objective fails for that result and input/motion remain live. If the probe fails to demonstrate this distinction, move `PLAY-03` to Out of Scope with the observed reason and reversal condition, and omit Phase 43.
  *Exit evidence* — The existing `runner-process` CTest reports separate observations from the bounded scenario and detects the targeted failure in the same-judge stand-in in both presets. A `runner-process` registry row names the judge and reconciles with the existing registry count checks.

## Traceability

| Requirement | Phase | Status | Evidence |
|---|---|---|---|
| PKG-07 | Phase 42 | Complete | `release-posture` → `manifests-unknown-committed` in [`important-gates.ids`](../data/expected/important-gates.ids), checked by [`important-gates.sh`](../tools/check/steps/important-gates.sh); final committed-tree evidence is recorded in [Phase 42 plan 42-05](phases/42-resolve-fixture-release-use/42-05-SUMMARY.md). |
| PLAY-03 | Phase 43 | Complete | The [important-gates checker](../tools/check/steps/important-gates.sh) resolves the exact [`runner-process mutant runner-process.judge.mob-collision-objective PLAY-03`](../data/expected/important-gates.ids) row. Fresh dev and release runs, including the input-response, rendered-motion, and collision-to-progress suppressions, are recorded in [Phase 43 plan 43-01](phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md); the frozen retention differential is in the [entry probe](phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md). |

## Out of scope for v0.10.0

| Refused | Why |
|---|---|
| Phase 43 if the entry differential does not prove distinct coverage | D-95; drop before phase planning rather than add a redundant fixture |
| Independent emulator comparison | No permitted pinned executable and repeatable firmware/input/semantic observation path is established; keep as a gated mid-horizon candidate |
| Commercial-title compatibility claims, real-title fixes or owner-local EXEC/GROM runs | D11 remains a hard stop and owner-held content stays private |
| Physical measurement or hardware qualification | D10 remains a hard stop and no hardware evidence is produced here |
| Narrowing or rewriting the already published source archive/history without a specific rights finding | The mismatch is fixed prospectively; current evidence does not establish a legal violation or a need to rewrite v0.7.1 |
| New CI lane, dependency, gate step, fault, golden, or control ID | This milestone uses existing manifest and runner paths and the registry deltas in the frozen scope |
| Frontend UX/remapping, a second adapter, savestate restart, package surface change, or any new installed artifact | Outside the selected guest-playability and release-record scope |
