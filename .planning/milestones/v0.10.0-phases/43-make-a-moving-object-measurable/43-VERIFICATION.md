---
phase: 43-make-a-moving-object-measurable
verified: 2026-12-04T13:37:08.183Z
status: passed
score: 4/4 must-haves verified
covered_files:
  - .planning/REQUIREMENTS.md
  - .planning/phases/43-make-a-moving-object-measurable/43-01-PLAN.md
  - .planning/phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-02-PLAN.md
  - .planning/phases/43-make-a-moving-object-measurable/43-02-SUMMARY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-03-PLAN.md
  - .planning/phases/43-make-a-moving-object-measurable/43-03-SUMMARY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-04-PLAN.md
  - .planning/phases/43-make-a-moving-object-measurable/43-04-SUMMARY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-05-PLAN.md
  - .planning/phases/43-make-a-moving-object-measurable/43-05-SUMMARY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-REVIEW-DISPOSITION.md
  - .planning/phases/43-make-a-moving-object-measurable/43-REVIEW.md
  - .planning/phases/43-make-a-moving-object-measurable/43-SECURITY.md
  - .planning/phases/43-make-a-moving-object-measurable/43-VALIDATION.md
  - data/expected/fixtures.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/listings.ids
  - data/expected/runner-scenarios.ids
  - data/expected/tests/asm.ids
  - data/expected/tests/pack.ids
  - data/expected/tests/runner-process.ids
  - data/scenarios/mob-collision-objective.ivss
  - fixtures/FX-mob-collision-objective-1/manifest.json
  - fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm
  - fixtures/FX-mob-collision-scenario-1/manifest.json
  - tests/runner-process-tap.sh
  - tools/check/controls/_good/tree/.planning/REQUIREMENTS.md
  - tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/_good/tree/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids
  - tools/check/listing.cmake
  - tools/check/steps/c-build.sh
  - tools/check/steps/listing.sh
  - tools/gate.sh
  - tools/pack/CMakeLists.txt
covered_digest: "v4:sha256:d3efc6c7c7883011174deb37de653ace1512252103b1df3d9a01fea3aa718004"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 4
  total: 4
  not_honored: []
---

# Phase 43: Make a Moving Object Measurable Verification Report

**Phase Goal:** A maintainer can observe an authored objective respond to input, move a visible STIC MOB and advance when the guest observes a collision.
**Verified:** 2026-12-04T13:37:08.183Z
**Status:** passed
**Re-verification:** Yes — the integrated clean-checkout, Linux, hygiene, workflow-shape, and source-route evidence is now included.

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | The authored objective and its schedule have documented rights, recipes, hashes and local build provenance. | ✓ VERIFIED | Separate manifests attest original MIT ASM and IVSS; independently recomputed digests and sizes matched. CMake builds generated image/listing in each preset. |
| 2 | Input produces observable guest response and visible MOB movement at distinct displayed checkpoints. | ✓ VERIFIED | Fresh dev runner invocation passed; scenario asserts consumed KEY_3 and neutral input, guest state changes, MOB coordinates change, and corresponding raw pixels change across frame checkpoints. Both dev and release TAP cases passed in the committed validation evidence. |
| 3 | A guest-observed STIC collision advances the objective, and the judge rejects suppression controls. | ✓ VERIFIED | Assembly reads STIC C0 at `$0018`, masks the collision bit and conditions score increment on the stored result. Same judge has collision-to-progress, response, movement and rendering suppression falsifiers; schedule contract mutations are also rejected. |
| 4 | PLAY-03 and all scenario, registry, fixture and control inventories reconcile. | ✓ VERIFIED | Requirement is Complete; scenario/judge registry mapping exists; validation records 173 gate names / 513 rows, four expected executions across presets, and passing mirrored inventory/refusal controls. |

**Score:** 4/4 truths verified (0 present, behavior-unverified)

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `data/scenarios/mob-collision-objective.ivss` | Scheduled, asserted user-visible objective | ✓ VERIFIED | Substantive input schedule, three checkpoints, 21 assertions including guest state, displayed frame, raw pixel, C0 and score. |
| `fixtures/FX-mob-collision-objective-1/mob-collision-objective.asm` | Original guest program using real collision observation | ✓ VERIFIED | Reads C0 from STIC, branches on masked collision, increments guest score only on collision. |
| `tests/runner-process-tap.sh` | Same-judge behavioral controls | ✓ VERIFIED | Includes scenario execution and negative controls for response, visibility, rendering, collision progress, and schedule suppression. |
| `tools/pack/CMakeLists.txt` | Preset build wiring | ✓ VERIFIED | Existing assembly and pack targets build the authored source into each preset output. |
| Inventory and manifest overlays | Stable counts and rights metadata | ✓ VERIFIED | Main and mirrored expected inventories reconcile; manifests document source, recipe, allowed use and digests. |

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| IVSS scenario | runner-process CTest | registered scenario ID and test tap | ✓ WIRED | The objective is run in both dev and release presets with the 60-second watchdog and bounded capture. |
| Guest input | guest response and MOB state | scheduled KEY_3 / neutral samples, assembly input path | ✓ WIRED | Assertions observe input consumption, guest state and two distinct MOB coordinates. |
| STIC C0 | guest score | assembly reads/masks C0 and conditionally updates guest RAM | ✓ WIRED | Score follows guest-observed collision; it is not a host-synthesized keyed result. |
| MOB coordinates | rendered output | raw video pixel assertions | ✓ WIRED | Pixels at moved and prior locations are asserted; a rendering suppression control leaves state live while the pixel assertion fails. |
| Source fixture | dev/release packed images | CMake assembly and packing targets | ✓ WIRED | Both presets use the authored source; generated images remain build outputs. |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| Scenario report | guest response, MOB coordinates, pixels, C0, score | runner-process execution of packed authored guest | Yes | ✓ FLOWING |
| Guest score | collision bit | STIC C0 register read by guest program | Yes | ✓ FLOWING |
| Packed image | guest instructions | committed original ASM via preset build | Yes | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command/evidence | Result | Status |
|---|---|---|---|
| Scenario assertions pass on dev runner | Existing dev runner with `mob-collision-objective.ivss` | exit 0; objective passed; input 2/2; 5 video slots; movement, old/new pixels and final score assertions pass | ✓ PASS |
| CTest behavior in dev and release presets | Committed `43-VALIDATION.md` final focused runs | Objective and judge TAP cases pass in both presets; negative controls produce expected failures | ✓ PASS |
| Full project gate and shell parity | Committed validation evidence | 38/38 steps, 420/420 controls; sh and dash final results byte-identical | ✓ PASS |
| Ubuntu gate, tree hygiene, and workflow shape | `43-VALIDATION.md`, integrated candidate `97c3df56` | Ubuntu 24.04 gate passes 38/38 and 420/420; hygiene passes for 3,555 files; both Act dry runs pass for the existing read-only five-minute job shape (not hosted CI) | ✓ PASS |

The generic workflow regression resolver fell back to `true` because this CMake project does not define `workflow.test_command`; it is not treated as test evidence. The focused and full project gates above provide the relevant execution evidence.

### Probe Execution

No phase-declared probe was required by the plans or success criteria.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| PLAY-03 | 43-01 through 43-05 | Measurable authored input, visible movement and collision-driven objective | ✓ SATISFIED | Runtime scenario, same-judge suppression controls, registry mapping, reconciled inventories and both preset runs. |

No orphaned Phase 43 requirement mapping found.

### Decision Coverage

All four recorded phase decisions are honored by the artifacts and execution evidence (4/4).

### Test Quality Audit

The checks assert meaningful guest state and raw pixels rather than only report presence. Negative controls preserve other live observations while suppressing the targeted response, movement/rendering or collision progress. The WR-01 schedule coverage repair is in commit `6bf146ed`; four schedule contract mutations are rejected. The six skips in the overall gate are unrelated owner-local cases; the new objective executions are required in both presets and do not use skip allowances.

The post-verification clean-checkout revalidation also confirms the gate creates the generated
MOB listing before checking it: on commit `97c3df56`, a fresh clone with no build directory passed
preflight and both full shell gates; their summaries matched byte-for-byte. The source-route
rehearsal on that commit freshly extracted and built the archive and matched 124/124 golden lines.
The refreshed code review found no remaining issue in the gate-order fix or the objective judge.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| — | — | None found affecting Phase 43 | — | No incomplete implementation markers or empty behavior paths found in the phase artifacts. |

### Human Verification Required

None. The phase's exit criteria are machine-observable. Owner-local image execution and physical/hardware qualification are explicitly outside this phase's scope.

### Gaps Summary

No blocking gaps found. The authored guest responds to scheduled input, moves a visible MOB with raw-pixel evidence, reads the real STIC collision register and advances its guest objective. Same-judge negative controls and inventory checks establish that the assertions detect the targeted regressions.

---

_Verified: 2026-12-04T13:37:08.183Z_
_Verifier: orchestrator, inline recovery after verifier-agent timeout_
