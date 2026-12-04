# Phase 42: Resolve Fixture Release Use - Research

**Researched:** 2026-12-03  
**Domain:** Source release packaging, fixture-manifest policy, CMake and shell gate controls  
**Confidence:** MEDIUM

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-94:** Preserve the complete tracked-file source archive and require effective redistributability plus explicit `allowed_use.release` for every included committed fixture output. Add the missing use to the seven records identified below, based on their existing project-authorship attestations and MIT evidence; stop an affected output if review finds its attestation does not cover it. Do not rewrite v0.7.1. — **Reversibility:** one-way — already distributed source bytes cannot be recalled, so the decision applies prospectively.
- The seven records are `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, `FX-boot-stub`, `FX-diag-cpu-1`, `FX-diag-ctrl-psg-1`, `FX-diag-stic-1`, and `FX-ivsc-vectors`. Their current manifest notes describe the listed source, schedule, listing, or text-vector outputs as project-authored; the records carry effective-yes MIT evidence and `author-attested` reviews. No contrary provenance was found in this record review.

### the agent's Discretion
Choose local CMake factoring and fixture-control file layout that follow the current manifest checker and control harness, provided the frozen paths, findings, and recomputed counts remain exact.

### Deferred Ideas (OUT OF SCOPE)
Phase 43's authored moving-object objective remains conditional on its post-Phase-42 entry probe and is out of scope for this phase.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PKG-07 | Every committed fixture output included in the complete tracked-file source archive has effective redistributability and explicit `allowed_use.release` permission in its joined manifest. Preserve the full source archive and the cold source-build route. The existing `manifests` checker must assert a nonempty selected output set, a positive authorized output, and refuse an effective-yes committed fixture whose included output lacks `release`. Correct the seven author-attested MIT records before another release; stop any specific record whose authorship evidence does not cover its output. | Existing manifest loader, effective-rights helper, release asset member list, and negative-control runner provide the enforcement seams. Seven current records need the permission value after checking their author-attestation coverage; `FX-good` and its three overlays need to remain authorized positives. Main and toy gate registries/counts mirror completed requirements. Cold source route is already provided by release rehearsal. [VERIFIED: .planning/REQUIREMENTS.md:14-15] |
</phase_requirements>

## Summary

Keep the complete tracked-file source archive. For each included committed fixture output, extend the existing `manifests` check to join its path to a manifest and require effective redistributability plus explicit `release` permission. This correction applies prospectively to future releases; do not rewrite v0.7.1. The checker already recognizes `release` as an allowed-use value and computes effective rights; the missing rule is the per-output archive-use requirement. Add no gate step, dependency, CI lane, new control id, fault, or golden. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:17; tools/release.sh:170-171,200-203; tools/check/manifests.cmake:36-41,290-305; .planning/ops/GUARDRAILS-v0.10.md:22,30]

The path-set distinction needs explicit treatment in the plan: a release archives `HEAD` and compares members to `git ls-files`, while the general gate `FILELIST` includes tracked and untracked non-ignored paths. Use the existing source-archive list semantics for the real selected output set; keep synthetic controls on their generated tree-local file list. Add the seven locked permissions only after confirming each attestation covers every listed output, then run the existing controls, important-gates mirror checks, and cold extracted-source route on the resulting commit. [VERIFIED: tools/release.sh:170-171,200-203; tools/check/release-assets.sh:15-18,213-239; tools/gate.sh:83-96; tools/check/run-controls.sh:152-171; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:16-23]

**Primary recommendation:** Implement one archive-output selection/join limb inside `tools/check/manifests.cmake`, using existing manifest/effective-right helpers and named fail-closed findings. Prove it with the existing authorized good-tree positive and an added effective-yes missing-`release` fixture inside `manifests-unknown-committed`; preserve that control's unknown-rights finding and all unrelated manifest-control findings. [VERIFIED: tools/check/manifests.cmake:424-481; tools/check/manifest-lib.cmake:121-169,172-216; tools/check/run-controls.sh:197-252,328-343; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23]

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Select source-archive fixture outputs and enforce release authorization | Build/release tooling | Repository fixture records | `tools/release.sh` creates the source archive and its source-member list; CMake manifest checks own the decision and findings. [VERIFIED: tools/release.sh:170-171,200-203; tools/check/steps/manifests.sh:3-8] |
| Record rights evidence, output paths, and allowed uses | Repository source data | Build/release tooling | Each fixture's JSON manifest is the policy record; the checker validates schema, effective rights, and output bytes. [VERIFIED: docs/fixture-manifest.md:14-39,41-63; tools/check/manifests.cmake:200-229,290-357] |
| Prove positive and negative behavior | Repository verification tooling | Build/release tooling | The existing control runner copies `_good/tree`, overlays fixtures, invokes the named check, and asserts expected findings. [VERIFIED: tools/check/run-controls.sh:152-171,197-252,328-359] |
| Build from an extracted source archive | Build/release tooling | Runner | Release rehearsal extracts the archived source, configures and builds with the release preset, then compares a demo report with its committed digest fixture. [VERIFIED: tools/release-rehearse.sh:164-209] |

## Standard Stack

### Core

| Library / tool | Version | Purpose | Why Standard |
|----------------|---------|---------|--------------|
| CMake | Project minimum 3.25; local 4.4.3 | Existing manifest checker, JSON shape/value validation, effective rights flow, and root build. | The project sets `cmake_minimum_required(VERSION 3.25)` in both the root project and manifest checker. [VERIFIED: CMakeLists.txt:1-4; tools/check/manifests.cmake:25-34] |
| POSIX shell, Git, tar, gzip, awk | Existing host tools | Release archive creation, path-list generation/comparison, and check/control orchestration. | The release path uses `git archive`, `git ls-files`, gzip, and the shell asset checker; the project gate also needs CMake, Ninja, and a C compiler. [VERIFIED: tools/release.sh:170-171,200-203; tools/check/release-assets.sh:7-18; tools/gate.sh:79-96] |
| Existing CMake manifest library | In-repository | Load and validate fixture manifests and compute effective rights. | `manifest_load_all` selects manifest files from `FILELIST`; `manifest_effective` applies local evidence and `derived_from` checks. [VERIFIED: tools/check/manifest-lib.cmake:121-169,172-216] |

### Supporting

| Tool | Version | Purpose | When to Use |
|------|---------|---------|-------------|
| CTest | Comes with CMake | Run the existing project test presets after the manifest/gate changes. | Full project verification; phase-specific authorization behavior is exercised by the existing manifest check and controls. Root instructions document `ctest --preset dev`. [VERIFIED: CMakeLists.txt:1-4,56-57] |
| `tools/check/run-controls.sh` | In repository | Run all positive and negative checker controls, including manifest and toy-registry checks. | After changing expected findings, synthetic fixtures, or mirrored registries. [VERIFIED: tools/check/run-controls.sh:3-17,328-359] |
| `tools/release-rehearse.sh` | In repository | Reproduce release packaging and, with `--source-route`, extract and build the full source archive. | After the fix is committed, so the archive built from `HEAD` includes the exact changes under review. [VERIFIED: tools/release-rehearse.sh:7-20,164-189] |

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Existing CMake manifest check | Separate release-only script or new gate step | Not permitted by the phase scope and would split the policy from the current control harness. Reuse the existing path. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23] |
| Full tracked source archive | Curated or narrowed archive | Not permitted; the archive stays complete and the permission check applies to its committed fixture outputs. [VERIFIED: .planning/REQUIREMENTS.md:14-15; .planning/ops/GUARDRAILS-v0.10.md:22,38-47] |

**Installation:** None. The phase adds no package or external dependency. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23]

## Architecture Patterns

### System Architecture Diagram

```mermaid
flowchart LR
  A[Committed source tree] --> B[git archive HEAD]
  A --> C[git ls-files source list]
  B --> D[Existing release-assets membership check]
  C --> D
  C --> E[Existing manifests check selection]
  E --> F[Join each selected fixture output to manifest]
  F --> G{Nonempty and all mapped?}
  G -- no --> H[Fail closed with named finding]
  G -- yes --> I{Effective yes and release allowed?}
  I -- no --> H
  I -- yes --> J[Manifest check passes]
  B --> K[Cold extraction]
  K --> L[cmake release configure and build]
  L --> M[Runner demo observation and digest comparison]
  N[Synthetic control tree and its own file list] --> E
```

The archive-membership check and manifest permission decision are separate limbs: the former proves which paths are in the archive; the latter proves permission for selected fixture outputs. The control harness uses each generated toy tree's own list so its expected paths remain local to that fixture. [VERIFIED: tools/check/release-assets.sh:15-18,213-239; tools/check/run-controls.sh:152-171; tools/release-rehearse.sh:164-209]

### Recommended Project Structure

```text
tools/check/
├── manifests.cmake                 # Add archive-output selection/join and release-use finding
├── manifest-lib.cmake              # Reuse manifest loading and effective-right helpers
├── steps/manifests.sh              # Keep the existing manifests step boundary
└── controls/
    ├── _good/tree/                 # Authorized positive manifest
    └── manifests-unknown-committed/ # Existing unknown case plus missing-release stand-in
fixtures/<record>/manifest.json     # Seven locked allow-list edits after attestation review
data/expected/important-gates.ids   # Existing release-posture gate row extended for PKG-07
```

This is a planning map, not an instruction to create any new gate step, control id, or external package. The existing `manifests.sh` step passes `ROOT`, `CHECK_DIR`, and `FILELIST` to `manifests.cmake`. [VERIFIED: tools/check/steps/manifests.sh:3-8; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23]

### Pattern 1: Exact-path selection and effective-right reuse

**What:** Reuse the exact-line `FILELIST` membership helper, existing sorted manifest loading, and `manifest_effective`; add selection validation only inside the existing checker. The checker must fail if no committed fixture output is selected, if a selected output has no manifest join, or if its joined manifest lacks either effective-yes rights or `release`. [VERIFIED: tools/check/manifest-lib.cmake:12-26,121-169,172-216; tools/check/manifests.cmake:290-357,424-481]

The existing enum already admits `release`; this exact source definition is the code value to preserve:

```cmake
set(USES local-test ci repo release)
```

[VERIFIED: tools/check/manifests.cmake:36-41]

`manifest_in_filelist` is an exact path-line check rather than a substring match:

```cmake
function(manifest_in_filelist out path)
  get_property(txt GLOBAL PROPERTY MANIFEST_FILELIST_TEXT)
  string(FIND "${txt}" "\n${path}\n" pos)
  if(pos EQUAL -1)
    set(${out} FALSE PARENT_SCOPE)
  else()
    set(${out} TRUE PARENT_SCOPE)
  endif()
endfunction()
```

[VERIFIED: tools/check/manifest-lib.cmake:12-26]

### Pattern 2: Preserve release path semantics

`tools/release.sh` builds the archive from `HEAD` and then supplies the source list used to check archive membership:

```sh
git archive --format=tar --prefix="ivs-$tag/" HEAD > "$work/src.tar"
git ls-files > "$work/src.list"
sh tools/check/release-assets.sh source "$out/$src_name" "ivs-$tag" "$work/src.list"
```

[VERIFIED: tools/release.sh:170-171,200-203]

The ordinary gate list is broader: it includes tracked and untracked non-ignored paths. Therefore, do not let an untracked file silently satisfy the real release-output selection. Preserve control trees' generated `find`-based lists so their local synthetic committed outputs can exercise the same checker. [VERIFIED: tools/gate.sh:83-96; tools/check/run-controls.sh:152-171]

### Pattern 3: Named negative control with an independent positive

Keep the existing `manifests-unknown-committed` control id and require both the current unknown-rights refusal and a distinct missing-release refusal for an effective-yes committed output. The control runner requires every `EXPECT` token, rejects a zero exit, and separately runs the relevant step on `_good/tree` to prove the positive still passes. [VERIFIED: data/expected/controls/rights.ids:1-4; tools/check/controls/manifests-unknown-committed/EXPECT:1; tools/check/run-controls.sh:197-252,328-359]

**Finding-token proposal:** `manifest-committed-missing-release` follows the existing `manifest-committed-not-redistributable` naming pattern, but no current source file defines that token. Treat the proposed token as `[ASSUMED]` until implementation chooses and locks the exact finding string. [VERIFIED: tools/check/manifests.cmake:300-305; ASSUMED: proposed new finding token]

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Effective redistributability, including `derived_from` | A second rights evaluator | `manifest_local_yes` and `manifest_effective` from `manifest-lib.cmake` | Existing helper fails closed for missing evidence, unreviewed status, unknown ids, and cycles. [VERIFIED: tools/check/manifest-lib.cmake:62-85,121-169] |
| Path membership and safe path handling | Substring matches or a new path parser | `manifest_in_filelist` and `path_ok` | Existing helpers use exact-line membership and reject absolute/parent-segment paths. [VERIFIED: tools/check/manifest-lib.cmake:12-26; tools/check/manifests.cmake:95-102] |
| Archive completeness | Rebuild an archive checker | `tools/check/release-assets.sh source` and its existing release-assets gate step | It compares normalized archive members against the supplied source list and refuses extra or missing members. [VERIFIED: tools/check/release-assets.sh:15-18,213-239] |
| Positive and negative control infrastructure | A one-off test runner or a new control id | Existing `run-controls.sh` plus `manifests-unknown-committed` | The runner already checks the expected token set and positive pass for each involved step. [VERIFIED: tools/check/run-controls.sh:197-252,328-359] |

**Key insight:** Effective rights and release use are distinct facts. A manifest can currently be effectively redistributable while its `allowed_use` omits `release`; the check must test both conditions for each selected output. The schema currently lists the allowed-use values and separately requires effective yes for committed records, but it does not require `release` for source-archive inclusion. [VERIFIED: docs/fixture-manifest.md:30-32,41-59; tools/check/manifests.cmake:212-229,290-305]

## Common Pitfalls

### Pitfall 1: A vacuous success on an empty selected set

**What goes wrong:** A loop over zero selected outputs passes without proving the phase requirement.  
**Why it happens:** The existing manifest inventory validates all loaded manifest documents, but does not assert that the archive-output selection itself is nonempty.  
**How to avoid:** Add an explicit nonempty assertion before accepting the output-authorization limb, and preserve a positive control with at least one authorized selected output.  
**Warning signs:** The checker passes after selection wiring is broken or no fixture output matches. [VERIFIED: tools/check/manifests.cmake:424-481; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-22]

### Pitfall 2: Using the general gate list as if it were the archive list

**What goes wrong:** An untracked non-ignored output can be counted as part of the source release even though archive creation is based on `HEAD`.  
**Why it happens:** `tools/gate.sh` includes untracked files in `FILELIST`; release packaging uses `git archive HEAD` and checks against `git ls-files`.  
**How to avoid:** Make the real source-output selection use the source-release path semantics and rely on archive-membership validation; retain generated tree-local lists for synthetic controls.  
**Warning signs:** Selection results change when adding an untracked fixture file, or the control copy cannot select its synthetic output. [VERIFIED: tools/gate.sh:83-96; tools/release.sh:170-171,200-203; tools/check/run-controls.sh:152-171]

### Pitfall 3: Treating effective yes as release permission

**What goes wrong:** An output with valid MIT evidence and an `author-attested` review passes without explicit release permission.  
**Why it happens:** Existing `needs_yes` checks effective yes for committed records, but does not apply an archive-specific `release` requirement.  
**How to avoid:** Check `release` separately for every selected output after joining its manifest; keep the positive and missing-release fixtures distinct.  
**Warning signs:** A missing-release stand-in is refused only as `manifest-committed-not-redistributable`. [VERIFIED: tools/check/manifests.cmake:290-305; docs/fixture-manifest.md:56-61]

### Pitfall 4: Breaking unrelated control findings while fixing positives

**What goes wrong:** New release enforcement causes a control intended to fail for a different reason to fail early for missing release permission.  
**Why it happens:** The good `FX-good` manifest and the copies used by three overlays currently omit `release`.  
**How to avoid:** Add the authorized permission to the good control fixture and those copies, preserve each overlay's targeted mutation, and assert intended finding tokens after the change.  
**Warning signs:** `manifests-derived-from-unknown`, `manifests-output-anchor`, or `manifests-recipe-source-digest` reports only the new release finding. [VERIFIED: tools/check/controls/_good/tree/fixtures/FX-good/manifest.json:31-38; tools/check/controls/manifests-derived-from-unknown/overlay/fixtures/FX-good/manifest.json:31-39; tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-good/manifest.json:32-44; tools/check/controls/manifests-recipe-source-digest/overlay/fixtures/FX-good/manifest.json:38-44; .planning/ROADMAP.md:108-112]

### Pitfall 5: Updating only the main gate registry

**What goes wrong:** `important-gates` rejects the new requirement row or its controls report toy-registry drift/count-stale findings.  
**Why it happens:** The main accepted requirement set comes from `Complete` rows, each fixture tree has its own registry/count, and the controls compare toy registries against `_good/tree`.  
**How to avoid:** At completion, update PKG-07 traceability and the main gate row/count, all 10 control-overlay toy registries and their effective per-tree count expectations, plus both good-tree requirement records and the good-tree count. Recompute every count from its actual registry; preserve the count-stale control's intended discrepancy while updating its expected finding.  
**Warning signs:** `important-gates-complete-uncovered`, `important-gates-count-stale`, or `control-toy-drift`. [VERIFIED: tools/check/steps/important-gates.sh:177-187,243-265,287-322; tools/check/run-controls.sh:300-325; .planning/ops/GUARDRAILS-v0.10.md:28-30]

### Pitfall 6: Running the cold route before the source commit exists

**What goes wrong:** The cold extraction builds the prior `HEAD`, not the new manifest/checker changes.  
**Why it happens:** The rehearsal's source archive comes from `tools/release.sh`, which archives `HEAD`.  
**How to avoid:** Commit the authorized phase changes first, then run the source route against that commit; record the exact tested commit in phase evidence.  
**Warning signs:** Gate results reflect working-tree edits, but the extracted source route omits them. [VERIFIED: tools/release.sh:170-171; tools/release-rehearse.sh:154-189]

## Code Examples

Verified patterns from the existing repository and official documentation:

### Existing archive construction and member-list validation

```sh
git archive --format=tar --prefix="ivs-$tag/" HEAD > "$work/src.tar"
git ls-files > "$work/src.list"
sh tools/check/release-assets.sh source "$out/$src_name" "ivs-$tag" "$work/src.list"
```

[VERIFIED: tools/release.sh:170-171,200-203]

### Existing manifest effective-right helper

```cmake
function(manifest_effective out doc)
  manifest_local_yes(loc "${doc}")
  if(NOT loc STREQUAL "yes")
    set(${out} no PARENT_SCOPE)
    return()
  endif()
  manifest_derived(deps "${doc}")
  foreach(d IN LISTS deps)
    _manifest_eff_id(r "${d}" "")
    if(NOT r STREQUAL "yes")
      set(${out} no PARENT_SCOPE)
      return()
    endif()
  endforeach()
  set(${out} yes PARENT_SCOPE)
endfunction()
```

[VERIFIED: tools/check/manifest-lib.cmake:154-169]

### CMake JSON operations used by the current checker

The checker already uses `string(JSON ... TYPE|GET|LENGTH ...)` to inspect manifest fields and arrays. CMake's official documentation defines these JSON operations for string values and arrays/objects. [VERIFIED: tools/check/manifests.cmake:212-229,321-335; CITED: https://cmake.org/cmake/help/v3.25/command/string.html]

## Phase-Specific Findings and Plan Guidance

1. Review the seven locked manifest records output-by-output. Their current notes describe authored source, schedule, listing, or text-vector outputs, and their records show effective-yes MIT evidence plus `author-attested` review; the phase records explicitly require stopping any output not covered by that evidence. Do not infer an independent legal conclusion from the hash, MIT label, or checker pass. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:16-18; docs/fixture-manifest.md:72-78]
2. Add `release` to `allowed_use` only on those seven records after the attestation coverage review. The exact locked IDs are `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, `FX-boot-stub`, `FX-diag-cpu-1`, `FX-diag-ctrl-psg-1`, `FX-diag-stic-1`, `FX-ivsc-vectors`. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:18]
3. Extend only the current `manifests` checker and existing control. Keep `_good/tree` authorized and add one separate effective-yes committed output lacking release to the existing unknown-rights fixture/control. Its `EXPECT` must include both the original unknown-rights refusal and a path-specific missing-release refusal. The proposed new finding name is not yet source-defined. [VERIFIED: tools/check/controls/manifests-unknown-committed/EXPECT:1; tools/check/controls/manifests-unknown-committed/overlay/fixtures/FX-sample-rights-unknown/manifest.json:3-29; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23; ASSUMED: proposed finding token and exact detail format]
4. Preserve the three good-manifest overlay copies' intended mutations by authorizing their otherwise-good `FX-good` fixture as well; do not change the test mutation itself. [VERIFIED: .planning/ROADMAP.md:108-112; tools/check/controls/manifests-derived-from-unknown/overlay/fixtures/FX-good/manifest.json:31-39; tools/check/controls/manifests-output-anchor/overlay/fixtures/FX-good/manifest.json:32-44; tools/check/controls/manifests-recipe-source-digest/overlay/fixtures/FX-good/manifest.json:38-44]
5. Update the main `release-posture` gate row to cover PKG-07, plus the mirrored registries and per-tree counts required by guardrails. The current row and count are:

   ```text
   release-posture control release-assets-source-binary BOOT-05
   gates 173
   lines 511
   ```

   After one new PKG-07 row it should have 512 rows and remain at 173 names. These are recomputed from the current registry and are opening values, not values to copy blindly at implementation time. [VERIFIED: data/expected/important-gates.ids:1258; data/expected/important-gates-count.ids:166-167; .planning/ops/GUARDRAILS-v0.10.md:28-30]
6. Add PKG-07 to the traceability `Complete` set only once the evidence is present. The `important-gates` step derives its acceptance set from requirement rows marked `Complete`; update both `_good/tree` requirement records and the mirrored count files to match their own registries. [VERIFIED: .planning/REQUIREMENTS.md:25-28; tools/check/steps/important-gates.sh:177-187; .planning/ops/GUARDRAILS-v0.10.md:30]
7. Update `docs/fixture-manifest.md` so it says source-archive inclusion requires explicit `release` use in addition to effective rights; current docs explain the allowed-use enum and effective-yes rule but not the archive-specific requirement. [VERIFIED: docs/fixture-manifest.md:30-32,41-61; .planning/REQUIREMENTS.md:14-15]
8. Run the normal local gate/control path, then `sh tools/release-rehearse.sh --source-route` after commit. The latter repeats source packaging, extracts the archive into a temporary workspace, configures and builds with `cmake --preset release`, and compares the runner demo report. It writes no repository files and cleans its one temporary directory on exit. [VERIFIED: tools/release-rehearse.sh:7-20,164-209; .planning/ops/GUARDRAILS-v0.10.md:38]

## Project Constraints (from AGENTS.md)

- Use the current project-owned GSD records as policy; dated bootstrap research is input to verify, not a source of new requirements. [VERIFIED: AGENTS.md:3-5]
- Shift verification left; preserve exact inventories and meaningful negative controls. Keep throwaway checks local unless they catch a distinct recurring failure class at useful cost. [VERIFIED: AGENTS.md:14-24; .planning/AUTONOMY.md:140-168]
- Keep the local fast path aligned with the PR gate. Reproduce CI locally with `act` or the project Linux gate where relevant; do not add a CI lane for this phase. Clean up task-owned processes, temp trees, and Docker resources. [VERIFIED: AGENTS.md:25-35; .agents/skills/ops-hygiene/SKILL.md:8-87]
- Do not re-ask decisions already recorded; recompute every count from committed source files. [VERIFIED: AGENTS.md:54-60; .planning/ops/GUARDRAILS-v0.10.md:7,28-30]
- Stop a specific output whose authorship/right evidence does not cover it; do not treat a matching hash as proof of permission. [VERIFIED: AGENTS.md:82-90; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:16-18; docs/fixture-manifest.md:72-78]
- Do not rewrite published v0.7.1 history/artifacts to fix a prospective manifest mismatch. [VERIFIED: .planning/ops/GUARDRAILS-v0.10.md:41-47]

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Archive-member validation proves only the archive's content matches its path list. | Phase 42 adds a separate manifest authorization check for each committed fixture output selected from that release path set. | Phase 42, v0.10.0 | Preserve archive membership while preventing an effective-yes record without explicit release use from passing. [VERIFIED: .planning/ops/GUARDRAILS-v0.10.md:22,38; tools/check/release-assets.sh:15-18; docs/fixture-manifest.md:56-61] |

**Deprecated/outdated:** None identified for the scoped code path. The phase is an additive use-policy check in existing tooling. [VERIFIED: tools/check/manifests.cmake:212-229,290-305]

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | `manifest-committed-missing-release` is the desired new failure token. | Pattern 3; plan guidance | Control and consumers may depend on a different stable finding name; settle it before locking expected output. |
| A2 | The selected output list can be fed the source-release path set without creating a new gate step, while control trees retain their generated file list. | Summary; path pattern | Incorrect wiring could authorize an untracked path or prevent synthetic control outputs from being selected. |
| A3 | Existing author attestations cover every output in each of the seven locked records. | Phase-specific findings | If an attestation does not cover a specific output, that output must be stopped from the release path rather than authorized by assumption. |

## Open Questions (RESOLVED)

1. **Does each of the seven author attestations explicitly cover every output in its manifest?**
   - What we know: Phase records describe the listed source, schedule, listing, or text-vector outputs as project-authored and say the records contain MIT evidence and `author-attested` reviews. This research has not proved output-by-output coverage. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:16-18]
   - Resolution: Task 42-02 assesses the source evidence path by path before editing each record. No `allowed_use.release` permission is added for an unsupported output; any unsupported selected output blocks a complete source release pending resolution. Make no legal conclusion. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-02-PLAN.md:67-72,86,110-115]
2. **How should the existing manifests step expose the actual release path set to `manifests.cmake`?**
   - What we know: The release script archives `HEAD` and supplies `git ls-files` to its archive-membership helper, while gate `FILELIST` also includes untracked non-ignored paths. [VERIFIED: tools/release.sh:170-171,200-203; tools/gate.sh:83-96]
   - Resolution: Keep a separate tracked `SOURCE_FILELIST` generated from `git ls-files` for real archive-output selection; retain the general `FILELIST` for the existing gate, and keep each synthetic control on its tree-local file list. Run the cold source route after commit so it builds the `HEAD` that contains the changes. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-02-PLAN.md:83,86; .planning/phases/42-resolve-fixture-release-use/42-VALIDATION.md:60; tools/check/steps/manifests.sh:3-8; tools/check/run-controls.sh:152-171; tools/release.sh:170-171; tools/release-rehearse.sh:164-189]

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|-------------|-----------|---------|----------|
| Git | Source archive and tracked member list | ✓ | 2.41.0 | — |
| CMake | Manifest check and cold source build | ✓ | 4.4.3 (project minimum 3.25) | — |
| Ninja and C compiler | Root gate/build | ✓ | Ninja 1.13.2; Apple clang 21 | — |
| POSIX shell, awk, tar, gzip | Gate, release and asset checks | ✓ | `/bin/sh` and `/bin/dash`; tool versions not recorded | — |

**Missing dependencies with no fallback:** None observed in this environment. Availability was probed; no gate, test, build, or release rehearsal was run during this research task. [VERIFIED: local command availability probes, 2026-12-03]

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | CMake/CTest; root build enables testing. [VERIFIED: CMakeLists.txt:1-4,56-57] |
| Config file | `CMakePresets.json`; its configure/build/test presets define dev and release. [VERIFIED: CMakePresets.json:1-4,13-50] |
| Quick run command | `sh tools/check/run-controls.sh` — exercises positive and negative controls for each listed step. [VERIFIED: tools/check/run-controls.sh:328-359] |
| Full suite command | `cmake --preset dev && cmake --build --preset dev && ctest --preset dev`; this is the documented developer loop. [VERIFIED: CMakeLists.txt:1-4] |

### Phase Requirements → Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| PKG-07 | Nonempty archive-selected committed outputs join to effective-yes manifests with release permission; authorized positive passes; specific effective-yes missing-release output fails; original unknown-rights and unrelated control findings remain. | Integration/control | `sh tools/check/run-controls.sh` then `sh tools/gate.sh` | Existing controls and gate; extend existing `manifests-unknown-committed`. [VERIFIED: tools/check/run-controls.sh:197-252,328-359; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23] |
| PKG-07 | Fresh extraction of source archive configures/builds and reaches the existing runner digest comparison. | Cold source build | `sh tools/release-rehearse.sh --source-route` after commit | Existing rehearsal route. [VERIFIED: tools/release-rehearse.sh:164-209] |

### Sampling Rate

- **Per task commit:** `sh tools/check/run-controls.sh` plus the focused gate step during development.
- **Per wave merge:** `sh tools/gate.sh` and the documented dev CTest loop where changes touch build/test paths.
- **Phase gate:** Run local project gate, then the source-route rehearsal on the exact committed tree before another release. No CI lane is added by this scope. [VERIFIED: .planning/ops/GUARDRAILS-v0.10.md:22,30,38; AGENTS.md:25-35]

### Wave 0 Gaps

None — the existing manifest check/control harness supplies positive and negative verification. Extend that harness; do not add a new test framework, dependency, control id, or CI lane. [VERIFIED: tools/check/steps/manifests.sh:3-8; tools/check/run-controls.sh:328-359; .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-23]

## Security Domain

Security enforcement is enabled in `.planning/config.json`; the phase handles source paths, archive membership, and permission metadata, not authentication or sessions. [VERIFIED: .planning/config.json:42-53]

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Validation and Business Logic (ASVS 5.0.0) | Yes | Fail closed for empty, unmapped, or unauthorized selected paths; retain a specific negative control. [CITED: https://asvs.owasp.org/downloads/] |
| V5 File Handling (ASVS 5.0.0) | Yes | Reuse repository-relative path validation and source archive member checks; do not accept untracked-only paths as release members. [CITED: https://asvs.owasp.org/downloads/; VERIFIED: tools/check/manifests.cmake:95-102; tools/check/release-assets.sh:15-18,213-239] |

### Known Threat Patterns for CMake / release shell tooling

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Untracked or non-archive path accidentally treated as an authorized release output | Tampering | Select against source-release path semantics and retain archive-member comparison. [VERIFIED: tools/gate.sh:83-96; tools/release.sh:170-171,200-203] |
| Empty selection or missing manifest join appears successful | Tampering | Explicitly refuse empty and unmapped selected outputs; prove with fail-closed controls. [VERIFIED: .planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md:20-22] |
| Path traversal or ambiguous path matching | Tampering | Reuse `path_ok` and exact-line `manifest_in_filelist` semantics. [VERIFIED: tools/check/manifests.cmake:95-102; tools/check/manifest-lib.cmake:12-26] |

## Sources

### Primary (HIGH confidence)

- `.planning/phases/42-resolve-fixture-release-use/42-CONTEXT.md` — locked phase boundary, seven records, controls, exact scope.
- `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`, `.planning/ops/GUARDRAILS-v0.10.md` — PKG-07 exit evidence, count mirrors, and explicit refusals.
- `tools/release.sh`, `tools/check/release-assets.sh`, `tools/gate.sh` — actual archive creation and path-list semantics.
- `tools/check/manifests.cmake`, `tools/check/manifest-lib.cmake`, `tools/check/steps/manifests.sh` — manifest schema, selection, effective rights, and existing gate boundary.
- `tools/check/run-controls.sh` and existing `manifests-unknown-committed` / `_good/tree` fixtures — positive, negative, and mirror behavior.
- `docs/fixture-manifest.md` — manifest field meaning and effective-rights rule.

### Secondary (MEDIUM confidence)

- [Git `git-archive` documentation](https://git-scm.com/docs/git-archive) — archive tree and attributes semantics.
- [CMake 3.25 `string()` documentation](https://cmake.org/cmake/help/v3.25/command/string.html) — JSON and string operations used by the checker.
- [OWASP ASVS downloads](https://asvs.owasp.org/downloads/) — current version and verification category reference.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH — project source defines CMake minimum and commands; no new dependencies are recommended.
- Architecture: HIGH — archive, checker, helper, and control data flow are directly inspected.
- Pitfalls: HIGH — path-list mismatch and count/positive-control requirements are explicit in code and current guardrails.
- Rights coverage: MEDIUM — current records and context describe author-attested project-authored outputs, but output-by-output evidence coverage remains a required implementation review.

**Research date:** 2026-12-03  
**Valid until:** 2027-01-02 (repository implementation details are stable; re-check before changing the phase scope)
