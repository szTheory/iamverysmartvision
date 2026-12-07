# Roadmap: iamverysmartvision

## Milestones

- 🚧 **v0.16.0 No-Content Libretro Demo** — Phase 55 is ready for planning. [Frozen context](milestones/v0.16.0-CONTEXT.md) · [Upstream scope](milestones/v0.16.0-UPSTREAM-SCOPE.md)
- ✅ **v0.15.0 Project-Owned Diagnostic Coverage** — Closed 2026-12-06. Phase 54 passed its documentation-only verification; no candidate met the independent evidence and falsification gates, so Phase 55 / DIAG-02 was dropped before planning. [Archive](milestones/v0.15.0-ROADMAP.md) · [Requirements](milestones/v0.15.0-REQUIREMENTS.md) · [Audit](milestones/v0.15.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Phase records](milestones/v0.15.0-phases/)
- ✅ **v0.14.0 MAME Playability Reference** — Closed 2026-12-05 with a candidate-specific bounded no-go before checkout/build. [Archive](milestones/v0.14.0-ROADMAP.md) · [Close](milestones/v0.14.0-MILESTONE-CLOSE.md)
- ✅ **v0.13.0 BurgerTime Visual Recheck and Localization** — Closed 2026-12-05 with a bounded reviewed-records no-go. [Archive](milestones/v0.13.0-ROADMAP.md) · [Close](milestones/v0.13.0-MILESTONE-CLOSE.md)
- ✅ **v0.12.0 Playfield Visual Fidelity** — Closed 2026-12-05 with known evidence gaps. [Archive](milestones/v0.12.0-ROADMAP.md) · [Close](milestones/v0.12.0-MILESTONE-CLOSE.md)
- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04 with a candidate-specific source-level no-go. [Archive](milestones/v0.11.0-ROADMAP.md) · [Close](milestones/v0.11.0-MILESTONE-CLOSE.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md)
- ✅ **v0.8.0 The Real Executive** — Closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Phases

<details>
<summary>✅ v0.15.0 Project-Owned Diagnostic Coverage — closed 2026-12-06</summary>

- [x] Phase 54: Audit diagnostic coverage and independent oracles — completed 2026-12-06 (2/2 plans; verification passed 10/10)

</details>

## v0.16.0 — No-Content Libretro Demo

A frontend can start a synthetic Lamp Tone demonstration through the build-only
libretro module using project-authored assets. Verification uses the existing
fake frontend and file-access harness. An isolated local smoke with an
already-installed RetroArch is optional supplemental evidence. Phase exit and
CI use automated checks. [Execution guardrails](ops/GUARDRAILS-v0.16.md)

### Phase Checklist

- [x] **Phase 55: Launch a Project-Owned Demo Without Content** - Deliver visible, bounded Lamp Tone output through libretro callbacks without requiring user files. (completed 2026-12-06)

### Phase Details

### Phase 55: Launch a Project-Owned Demo Without Content

**Goal**: A frontend can start, observe and reload a bounded project-authored Lamp Tone demo through the build-only libretro module without supplying content or system files.
**Depends on**: Nothing
**Requirements**: DEMO-01, DEMO-02, DEMO-03
**Success Criteria** (what must be TRUE):

1. The fake frontend dynamically loads the module, launches it with `retro_load_game(NULL)` and receives video callbacks within a finite run. The callbacks have the expected geometry and named nonblank Lamp Tone pixel samples. The run exposes a live input response or guest-progress marker, and the same judge rejects missing or blanked output.
2. The demo runs solely on generated assets traceable to the `FX-boot-stub-2` and `FX-demo-lamp-tone-1` manifests and uses zero-filled GROM in memory. The no-content run makes zero content or system-file access attempts, including opens or stats, and never queries or logs their paths. An injected attempt fails the same file-access judge.
3. The frontend can unload and reload the demo cleanly. Ordinary IVSC loads retain their existing firmware and content requirements, visible missing-GROM substitution, named refusals and lifecycle behavior, as checked by the existing normal-load and refusal cases.
4. The module advertises no-content support and its pinned `.info` reports `supports_no_game = true` in agreement with the tested null-content launch. All other metadata pins hold.
5. A consumer can find the synthetic demo and its project test boot stub documented with fixture provenance and scope. Evidence covers this project-authored demo only. The module and `.info` are available in the build tree and absent from the install inventory and release assets.

**Plans**: 3/3 plans complete
**Wave 1**
- [x] 55-01-PLAN.md

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 55-02-PLAN.md

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 55-03-PLAN.md

### Progress

| Phase | Plans Complete | Status | Completed |
|---|---|---|---|
| 55. Launch a Project-Owned Demo Without Content | 3/3 | Complete    | 2026-12-06 |

### Rolling roadmap [REC]

| Horizon | Priority | Candidate | Gate |
|---|---:|---|---|
| Near | 1 | Phase 55. Launch the build-only Lamp Tone demo. | Before implementation, the existing harness must be able to judge null-content startup, bounded visible output, file access and ordinary-content refusals. If it cannot, record the specific blocker and the evidence that would reopen the phase, then drop it before implementation. [Upstream scope](milestones/v0.16.0-UPSTREAM-SCOPE.md) |
| Mid | 1 | BurgerTime visual fidelity remains the highest future product priority. Restore missing geometry (VIS-02) and investigate transition flicker separately (VIS-03). | For VIS-02, establish all six prerequisites for one witness: permission to use it and retain the expectation, a privacy-safe exact profile and revision, a frozen operation/input schedule and frame ordinals, independent expected geometry, live guest progress and output with tick/frame and process-time bounds, and one judge that accepts the live case and rejects a live omission and a stalled run. Repair only after the permitted reproduction shows the missing geometry and identifies the affected consumer. VIS-03 requires a separately permitted before/during/after sequence with independent expected display state and frames, plus live controls that reject an extra blank/drop and a stalled transition. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 2 | Compare the project-authored Beacon Catch objective with an independent emulator (ORACLE-04). | A permitted pinned independent candidate must accept the committed input schedule and expose the required bounded guest observations on project-authored media, or provide an independently reproducible equivalent within the frozen rights boundary. MAME 0.289 also needs exact source/object/link/SDL closure and terms before checkout or build, followed by a verified go and both live controls before comparison. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 3 | Make controller profiles easier to pick up and play once representative gameplay is readable. | A permitted, readable representative objective with exact title/profile and scene must independently verify movement, action, player start, fresh-launch selection and effective frontend inputs. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) · [Controller seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) |
| Long | 1 | Extend accurate, deterministic machine behavior and lightweight playability feedback. The diagnostic audit is closed and DIAG-02 remains deferred because no candidate cleared its gates. | Keep input, progress, raw video, raw audio and presentation separately observable. New diagnostics need an independently supported uncovered behavior for the exact profile, a frozen bounded observation and a same-judge live failure control. Recurring playability checks also need a distinct objective and measured value. D10 authority and evidence gate physical measurement and hardware accuracy. [Diagnostic debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. A second frontend and module packaging remain deferred. | A real consumer gates a second adapter. Installed-consumer evidence gates packaged integration. Title claims require independent evidence for the exact profile and applicable D11 owner-local firmware authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Keep source-only software v0.7.2 release readiness deferred while publication gates remain open. | Resolve P2 history hygiene without rewriting published history, establish applicable D10 physical measurement and D11 owner-local EXEC/GROM authority and evidence boundaries, document permission for each included artifact, and pass package and release checks on the exact tested `main` commit. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) · [Release checks](ops/RELEASE-OPS.md) |
