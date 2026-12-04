# Phase 43: Make a Moving Object Measurable - Pattern Map

**Mapped:** 2026-12-03
**Files analyzed:** 37 planned paths
**Analogs found:** 37 / 37

The exact new fixture and scenario slugs are left to planning discretion. The patterns below map the source, manifest, runner and bookkeeping roles without adding a test suite, gate name, gate step, or control ID.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `fixtures/FX-<cart-id>/<cart>.asm` | model | transform | `fixtures/FX-beacon-catch-1/beacon-catch.asm`; STIC details from `fixtures/FX-diag-stic-2/diag-stic-2.asm` | role-match |
| `fixtures/FX-<cart-id>/<cart>.listing.txt` | model | transform | `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | role-match |
| `fixtures/FX-<cart-id>/manifest.json` | model | batch | `fixtures/FX-beacon-catch-1/manifest.json` | role-match |
| `data/scenarios/<scenario-id>.ivss` | config | batch | `data/scenarios/beacon-catch-objective.ivss`, `data/scenarios/diag-stic2-mob-pass.ivss`, `data/scenarios/diag-stic2-collision-pass.ivss` | role-match |
| `fixtures/FX-<scenario-id>/manifest.json` | model | batch | `fixtures/FX-beacon-catch-scenario-1/manifest.json` | role-match |
| `data/expected/fixtures.ids` | config | batch | `data/expected/fixtures.ids` current exact-set inventory | exact |
| `tools/pack/CMakeLists.txt` | config | batch | Beacon Catch image rule in the same file | exact |
| `tests/runner-process-tap.sh` | test | request-response | Beacon Catch scenario judge and existing direct `runner-process.judge.*` cases in the same file | role-match |
| `data/expected/runner-scenarios.ids` | config | batch | Existing Beacon Catch scenario row in the same file | exact |
| `data/expected/tests/runner-process.ids` | config | batch | Existing judge and scenario IDs in the same file | exact |
| `data/expected/important-gates.ids` | config | batch | Existing `runner-process` judge rows in the same file | exact |
| `data/expected/important-gates-count.ids` | config | batch | Existing main count pin in the same file | exact |
| `.planning/REQUIREMENTS.md` | config | batch | Existing `PLAY-03` description and traceability row in the same file | exact |
| `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md`, `tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md` | config | batch | Matching toy traceability rows in each file | exact |
| `tools/check/controls/_good/tree/data/expected/important-gates.ids`, `tools/check/controls/_good/tree/data/expected/important-gates-count.ids` | config | batch | Toy registry row and that tree's count pin | exact |
| `tools/check/controls/<id>/overlay/data/expected/important-gates.ids` for the ten IDs listed below | config | batch | Each control's existing overlay registry; consolidated pattern in `42-PATTERNS.md` | exact |
| `tools/check/controls/<id>/overlay/data/expected/important-gates-count.ids` for the nine IDs listed below | config | batch | Each control's own existing count pin; consolidated pattern in `42-PATTERNS.md` | exact |
| `tools/check/controls/important-gates-count-stale/EXPECT` | test | batch | Existing intentional stale-count finding in the same file | exact |

The ten overlay registry IDs are `important-gates-bad-req-phase5`, `important-gates-bad-req-phase6`, `important-gates-count-stale`, `important-gates-req-uncovered-phase5`, `important-gates-req-uncovered-phase6`, `important-gates-req-uncovered-phase7`, `important-gates-uncovered-gate`, `important-gates-unknown-id-phase5`, `important-gates-unknown-id-phase6`, and `important-gates-unknown-id`.

The nine overlay count-file IDs are the same list except `important-gates-count-stale`. That control intentionally has no local `important-gates-count.ids`; preserve the finding through its `EXPECT` file.

## Pattern Assignments

### Authored cartridge and local image

**Primary analog:** `fixtures/FX-beacon-catch-1/beacon-catch.asm`
**Complementary STIC analog:** `fixtures/FX-diag-stic-2/diag-stic-2.asm`

Beacon Catch shows the project-authored guest-state pattern: the guest reads logical input, records it in its own memory, changes state, advances progress and updates the visible scene. Its input path is lines 74-93; progress is lines 54-60; its autonomous object update is lines 126-161. For example:

```asm
        MVI   PORT0, R0
        ANDI  #$00FF, R0
        MVO   R0, V_PORT
        MOVR  R0, R1
        ANDI  #$0081, R1
        TSTR  R1
        BNZE  try_lane1
```

The existing program moves a card between lanes rather than moving a STIC MOB. Use it for the guest-owned input/progress structure, not as evidence of MOB behavior. The STIC diagnostic supplies the hardware-specific complement: `COLL0 EQU $0018` names MOB 0's collision register (`diag-stic-2.asm:34-40`); its collision routine copies masked collision words from the register bank into guest RAM (`diag-stic-2.asm:144-173`). Its scene tables show the packed X/Y/attribute layout for MOBs (`diag-stic-2.asm:266-288`). The new source must remain an original objective and demonstrate the dynamic collision-to-progress transition frozen in the phase context.

The existing image rule is the direct build analog. `tools/pack/CMakeLists.txt:100-109` sets the Beacon Catch listing and `${IVS_IMAGES_DIR}/beacon-catch.ivsc`, then packs the tracked listing into the build tree; lines 110-122 show the parallel STIC diagnostic image and the existing `ivs_images` target. Add the new generated cartridge through this target pattern. Do not commit the generated `.ivsc` image.

**Source manifest analog:** `fixtures/FX-beacon-catch-1/manifest.json` records the project-authored origin and `ivs_asm` recipe (lines 8-33), lists assembly and listing as digested outputs (lines 35-46), and records MIT evidence, redistribution, allowed use and author attestation (lines 48-64). Mirror that evidence for the new source and recipe before its first committed runner execution. `fixtures/FX-beacon-catch-scenario-1/manifest.json:3-20,23-39` is the separate IVSS-manifest shape: its output path is `data/scenarios/...ivss`, with independent source, digest and rights fields.

`data/expected/fixtures.ids:1-14` defines an exact one-ID-per-manifest inventory. Add both new fixture manifest IDs there. Keep the source fixture manifest and IVSS-scenario manifest separate so their provenance and output digests each identify the correct authored file.

### IVSS scenario and observable predicates

**Analog:** `data/scenarios/beacon-catch-objective.ivss`
**MOB syntax analog:** `data/scenarios/diag-stic2-mob-pass.ivss`
**Collision syntax analog:** `data/scenarios/diag-stic2-collision-pass.ivss`

Beacon Catch lines 64-77 show the IVSS v1 header, profile, local content references, bounded capture and scheduled input. Lines 90-119 show staged `run-to` checkpoints with separate guest-memory and raw-pixel assertions. The STIC2 scenario shows displayed-frame and pixel predicates at `diag-stic2-mob-pass.ivss:15-38`; its collision scenario asserts the guest-copied collision words and visible frames at `diag-stic2-collision-pass.ivss:16-41`. Reuse the existing directive grammar, but use the Phase 43 frozen schedule: KEY_3 at tick 160,000, neutral input at 220,000, and checkpoints at 150,000, 260,000 and 320,000.

Keep the observations separate: consumed scheduled input and guest response; MOB coordinates in guest memory; corresponding raw pixels on displayed frames; collision state; and later guest progress. Capture no more than 16 frames. Do not add a video golden. The probe's recorded result is historical input to the phase, not a new runner result.

### Runner-process judge and inventories

**Objective/stand-in analog:** `tests/runner-process-tap.sh:955-979,982-1031`
**Direct judge-ID analog:** `tests/runner-process-tap.sh:2021-2048`

The Beacon Catch helper runs source and IVSS variants through the same `run_one`/`judge` path and checks the exact expected assertion failures (`runner-process-tap.sh:955-979`). `beacon_case` keeps the positive observations live while proving input-response, progress and motion suppressions fail the corresponding assertion (`982-1031`). For a distinct judge inventory ID, follow the direct-case shape: run the scenario, judge its expected report, check the intended failure precisely, and emit a `runner-process.judge.<slug>` result (`2028-2048`). Keep every required negative limb under this one judge ID; do not split it into new CTest cases.

`runner-process-tap.sh:1077-1121` reads each row from the scenario inventory, resolves `data/scenarios/<id>.ivss`, executes it through the existing runner and emits `runner-process.scenario.<id>`. The exact-set scenario inventory declares that contract at `runner-scenarios.ids:1-8`; the current Beacon row is line 58. `data/expected/tests/runner-process.ids:488-493` has the existing judge/scenario ID convention, including `runner-process.judge.boot-transfer-missed` and `runner-process.scenario.beacon-catch-objective`; add one scenario ID and one judge ID in those existing inventories.

The CTest boundary stays as registered at `tests/CMakeLists.txt:779-787`: one `runner-process` test invokes `tests/runner-process-tap.sh`. Use its existing dev and release preset runs, 60-second watchdog and capture bound. No CTest registration or new test suite is needed.

### Important-gate and requirement mirrors

**Main analogs:** `data/expected/important-gates.ids`, `data/expected/important-gates-count.ids`, `.planning/REQUIREMENTS.md`
**Mirror analog:** `.planning/phases/42-resolve-fixture-release-use/42-PATTERNS.md:25-26,149` and `42-03-PLAN.md:99-108`

The main registry's existing row form is `runner-process mutant runner-process.judge.<id> <REQ>`; for example, `data/expected/important-gates.ids:1258` maps `runner-process.judge.boot-transfer-missed` to BOOT-01. Add PLAY-03 under the existing `runner-process` gate name. The current count pin is `gates 173` / `lines 512` at `important-gates-count.ids:166-167`; the expected shape is 173 unique gate names and one additional registry row after recomputation (513 rows), not a new gate. Recount from the edited registry itself.

`.planning/REQUIREMENTS.md:19-21,28` carries PLAY-03 and its exit evidence; its current traceability status is Active. Preserve that status until the implementation evidence exists. The two toy requirement records are `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md` and `tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md`. Phase 42 demonstrates keeping both accepted sets aligned with the toy registry in the same change. The good-tree toy registry reuses `toy-libretro control toy-control` (for example, `important-gates.ids:98-103`); add the new requirement row using that existing toy mechanism rather than inventing a toy gate or control. Recompute `important-gates-count.ids` from that tree's own registry; its current format and pins are lines 1-4 of the toy count file.

Phase 42's tracked pattern enumerates the same ten overlay registries and nine local count files (`42-PATTERNS.md:25-26`). Apply the new row to all ten registries and recalculate each of the nine extant count files from its own overlaid registry. Keep the `important-gates-count-stale` overlay without a count file. Its tracked `tools/check/controls/important-gates-count-stale/EXPECT:1` contains the intended one-line mismatch; update the expectation to the newly printed and expected line counts while retaining that mismatch. The Phase 42 implementation records this exact behavior in `42-03-PLAN.md:99-108`.

## Shared Patterns

### Rights and build outputs

**Sources:** `fixtures/FX-beacon-catch-1/manifest.json:14-19,35-64`; `fixtures/FX-beacon-catch-scenario-1/manifest.json:14-39`; `tools/pack/CMakeLists.txt:100-122`.

Keep assembly and IVSS schedule as tracked, project-authored source records with separate manifests, MIT evidence, digests and author attestation. Generate the cartridge under the preset build tree's `images` directory. Do not add a committed cartridge image.

### Cross-layer runner evidence

**Sources:** `data/scenarios/beacon-catch-objective.ivss:64-119`; `data/scenarios/diag-stic2-mob-pass.ivss:15-38`; `data/scenarios/diag-stic2-collision-pass.ivss:16-41`; `tests/runner-process-tap.sh:955-979,982-1031`.

Use one scenario and one judge in the current runner-process path. The same judge must fail when guest response is suppressed, rendered motion is suppressed, or collision-to-progress is suppressed; for the collision-to-progress stand-in, keep input and visible motion live. Leave machine input, guest memory, raw video and collision observations distinct. Keep the 60-second process bound and the 16-frame maximum.

### Inventory and mirror accounting

**Sources:** `data/expected/runner-scenarios.ids:1-8,58`; `data/expected/tests/runner-process.ids:488-493`; `data/expected/important-gates.ids:1258`; `data/expected/important-gates-count.ids:166-167`; Phase 42 patterns at `42-PATTERNS.md:25-26,149`.

Add only the scenario row, judge row, existing `runner-process` requirement row, fixture IDs and required requirement/count mirrors. The mirror shape is fixed: ten control-overlay registries, nine overlay count files, and no local count file for `important-gates-count-stale`; that control preserves its finding through `EXPECT`. Recompute every real count from its own registry. Do not add a gate name, test suite, gate step, or control ID.

## No Analog Found

No existing file demonstrates the complete Phase 43 combination of a moving STIC MOB, logical input, collision-to-progress guest logic and a live same-judge falsifier. The closest implementation is the combination of the Beacon Catch guest objective and the STIC2 MOB/collision register examples above; each planned file role has a tracked pattern source.

## Metadata

**Analog search scope:** `fixtures/`, `data/scenarios/`, `data/expected/`, `tests/`, `tools/pack/`, `tools/check/controls/`, and Phase 42 pattern/plan artifacts.
**Tracked-source gate:** every named existing analog was checked with `git ls-files`; all are tracked.
**Pattern extraction date:** 2026-12-03
