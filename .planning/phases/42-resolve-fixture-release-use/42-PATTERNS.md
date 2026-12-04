# Phase 42: Resolve Fixture Release Use - Pattern Map

**Mapped:** 2026-12-03  
**Files analyzed:** 43 existing targets plus 2 anticipated negative-control fixture files  
**Analogs found:** 45 / 45 (the two new fixture files have role/template analogs; no exact missing-release behavior exists yet)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `tools/check/manifests.cmake` | utility | batch | `tools/check/manifests.cmake` current checker | exact |
| `tools/check/manifest-lib.cmake` | utility | batch | `tools/check/manifest-lib.cmake` shared helpers | exact |
| `tools/check/steps/manifests.sh` | controller | batch | `tools/check/steps/manifests.sh` current step | exact |
| `docs/fixture-manifest.md` | config | batch | `tools/check/manifests.cmake` and current policy text | role-match |
| `.planning/REQUIREMENTS.md` | config | batch | Existing traceability rows in the same file | exact |
| `data/expected/important-gates.ids`, `data/expected/important-gates-count.ids` | config | batch | Existing `release-posture` / PKG rows in the same files | exact |
| `fixtures/FX-beacon-catch-1/manifest.json`, `fixtures/FX-beacon-catch-scenario-1/manifest.json`, `fixtures/FX-boot-stub/manifest.json`, `fixtures/FX-diag-cpu-1/manifest.json`, `fixtures/FX-diag-ctrl-psg-1/manifest.json`, `fixtures/FX-diag-stic-1/manifest.json`, `fixtures/FX-ivsc-vectors/manifest.json` | model | batch | `tools/check/controls/_good/tree/fixtures/FX-good/manifest.json` | role-match |
| `tools/check/controls/_good/tree/fixtures/FX-good/manifest.json` and the three `FX-good` overlay copies in `manifests-derived-from-unknown`, `manifests-output-anchor`, and `manifests-recipe-source-digest` | model | batch | The known-good `FX-good` manifest | exact |
| `tools/check/controls/manifests-unknown-committed/EXPECT` | test | batch | Existing expected finding in the same control | exact |
| `tools/check/controls/manifests-unknown-committed/overlay/fixtures/<new-id>/manifest.json` | model | batch | `tools/check/controls/_good/tree/fixtures/FX-good/manifest.json` | role-match |
| `tools/check/controls/manifests-unknown-committed/overlay/fixtures/<new-id>/<payload>` | test | batch | `tools/check/controls/_good/tree/fixtures/FX-good/payload.txt` | role-match |
| `tools/check/controls/_good/tree/.planning/REQUIREMENTS.md`, `tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md` | config | batch | Existing toy traceability rows in each file | exact |
| `tools/check/controls/_good/tree/data/expected/important-gates.ids`, `tools/check/controls/_good/tree/data/expected/important-gates-count.ids` | config | batch | Existing toy registry rows and its count pin | exact |
| `overlay/data/expected/important-gates.ids` under `important-gates-bad-req-phase5`, `important-gates-bad-req-phase6`, `important-gates-count-stale`, `important-gates-req-uncovered-phase5`, `important-gates-req-uncovered-phase6`, `important-gates-req-uncovered-phase7`, `important-gates-uncovered-gate`, `important-gates-unknown-id-phase5`, `important-gates-unknown-id-phase6`, and `important-gates-unknown-id` | config | batch | Each control's own overlay registry plus the `_good/tree` registry | exact |
| `overlay/data/expected/important-gates-count.ids` under the same nine controls other than `important-gates-count-stale` | config | batch | Each control's own count pin | exact |
| `tools/check/controls/important-gates-count-stale/EXPECT` | test | batch | Existing stale-count expectation and `.planning` count commentary | exact |

The registry paths above are under `tools/check/controls/<control>/`. Phase guardrails call for all ten overlay registries and their existing per-tree counts. The count-stale control intentionally has no count file; keep its registry-versus-EXPECT discrepancy live.

## Pattern Assignments

### `tools/check/manifests.cmake` (utility, batch)

**Analog:** `tools/check/manifests.cmake` itself; the current checker contains the validation, named finding, and end-of-check patterns to extend.

**Imports and inputs** (lines 25-45):

```cmake
foreach(required ROOT FILELIST)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "manifests.cmake is missing ${required}")
  endif()
endforeach()
include("${CMAKE_CURRENT_LIST_DIR}/lib.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/manifest-lib.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/rights-lib.cmake")
set(USES local-test ci repo release)
```

**Allowed-use validation** (lines 212-229): the checker verifies each array member is a string in `USES` and accumulates known uses into `uses`. Keep the schema validation here; a recognized `release` value is not itself an authorization check for every output.

**Effective-right gate and named finding** (lines 290-306):

```cmake
manifest_local_yes(loc "${doc}")
manifest_effective(eff "${doc}")
set(needs_yes FALSE)
if(committed OR "repo" IN_LIST uses OR "release" IN_LIST uses)
  set(needs_yes TRUE)
endif()
if(needs_yes AND NOT eff STREQUAL "yes")
  gate_fail(manifest-committed-not-redistributable "${lbl}")
endif()
```

**Committed output handling** (lines 315-357): committed outputs are enumerated from the document; each path is checked with `path_ok`, must exist below `ROOT`, and is verified against its recorded byte size and SHA-256. Uncommitted outputs are checked against the exact file-list membership helper. Reuse these document/output conventions for an output-to-manifest authorization join.

**Inventory loop** (lines 424-481): `manifest_load_all(TRUE)` registers the manifests, then the checker iterates sorted `MANIFEST_PATH_<i>` / `MANIFEST_DOC_<i>` properties and calls `check_manifest`; duplicate IDs and equality with `fixtures.ids` are checked before the final stats and `gate_finish(manifests)`.

**Error handling source:** `tools/check/lib.cmake` lines 8-11 records `FAIL <token>: <detail>` through `gate_fail`; lines 35-44 makes `gate_finish` return failure if any finding was recorded and otherwise prints the pass line. Use named findings through these helpers so controls can assert them.

### `tools/check/manifest-lib.cmake` (utility, batch)

**Analog:** `tools/check/manifest-lib.cmake` shared path selection and effective-right functions.

**Exact file-list membership** (lines 12-26):

```cmake
function(manifest_filelist_read)
  file(READ "${FILELIST}" txt)
  set_property(GLOBAL PROPERTY MANIFEST_FILELIST_TEXT "\n${txt}\n")
endfunction()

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

`manifest_listed_outputs` (lines 48-52) extracts output paths from a parsed document. `manifest_load_all` (lines 172-216) reads only manifest paths listed in `FILELIST`, sorts them, parses object documents, registers rights dependencies, and exposes each document by global property. `manifest_effective` (lines 154-170) applies local evidence and recursively requires each `derived_from` record to be effective yes; unknown ids and cycles fail closed in `_manifest_eff_id` (lines 121-152).

This is the nearest join substrate, but no current helper joins each selected committed output path back to the manifest that lists it. Keep membership exact-line based and reuse `manifest_effective`; do not create a second rights evaluator.

### `tools/check/steps/manifests.sh` (controller, batch)

**Analog:** `tools/check/steps/manifests.sh` itself.

**Runner contract** (lines 1-8):

```sh
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
cmake -DROOT="$ROOT" -DFILELIST="$FILELIST" -P "$CHECK_DIR/manifests.cmake" 2>&1
```

The step is already the gate boundary for manifest validation. Keep the existing step name and CMake entry point; preserve the passed tree root and file-list contract so the control runner can invoke the same step.

### Positive and negative manifest controls (test/model, batch)

**Positive analog:** `tools/check/controls/_good/tree/fixtures/FX-good/manifest.json` lines 16-38 has a committed output, MIT evidence, `redistributable: yes`, `author-attested` review, and the current allowed-use array `local-test`, `ci`, `repo`. Its committed payload is `tools/check/controls/_good/tree/fixtures/FX-good/payload.txt`. Add release permission to this positive and its three overlay copies while keeping each overlay's intended mutation intact.

**Existing negative analog:** `tools/check/controls/manifests-unknown-committed/CHECK` selects `manifests`; its `EXPECT` currently names `manifest-committed-not-redistributable: FX-sample-rights-unknown`. Its overlay manifest remains a separate committed, unknown-rights record with no outputs (manifest lines 3-29). Keep that finding live and add the effective-yes missing-release stand-in as a separate fixture manifest and payload.

**Control harness** (`tools/check/run-controls.sh`):

- Lines 152-171 copy `_good/tree`, apply the named overlay/MAKE edits, create a sorted tree-local `find` file list, then invoke the existing step with that tree and list.
- Lines 197-252 require a nonzero step exit, require every nonblank `EXPECT` token, and reject any token in `FORBID`.
- Lines 328-359 run every distinct control step against the pristine good tree as a positive pass.

The synthetic tree-local list is intentional: the new negative control must select its generated fixture output from this list, while the real source check follows committed archive membership.

### Rights records and policy documentation (model/config, batch)

The seven manifest records named in CONTEXT are the existing JSON model to edit: `FX-beacon-catch-1`, `FX-beacon-catch-scenario-1`, `FX-boot-stub`, `FX-diag-cpu-1`, `FX-diag-ctrl-psg-1`, `FX-diag-stic-1`, and `FX-ivsc-vectors`. For example, `fixtures/FX-diag-cpu-1/manifest.json` lines 31-35 records effective-yes intent, allowed uses, and author-attested review. The output arrays and digest records remain in their existing shape; the scope changes only after source-attestation coverage is reviewed for each listed output. Stop a specific output if that evidence does not cover it.

`docs/fixture-manifest.md` lines 30-32 documents the allowed-use enum; lines 41-59 explains effective rights and the existing committed/repo/release effective-yes rule. Extend the policy text to state the archive-specific per-output `release` requirement alongside effective redistributability.

### Source archive and registry references (batch / file I/O)

These tracked files establish semantics and are supporting references, not expected edit targets for Phase 42:

**Release source list:** `tools/release.sh` lines 170-171 archives `HEAD`; lines 200-203 writes `git ls-files` to `src.list` and supplies it to the existing source archive-member check.

**Release asset gate step:** `tools/check/steps/release-assets.sh` lines 7-18 documents that source archive membership uses the tracked list once changes are committed and runs the existing asset checker. `tools/check/release-assets.sh` lines 212-239 sorts the archive members and supplied list, then reports extra and missing members. Preserve complete archive membership and use the same tracked-file semantics for the real output selection.

**General gate list distinction:** `tools/gate.sh` lines 83-96 creates `FILELIST` from `git ls-files --cached --others --exclude-standard`; it includes untracked, nonignored files. Therefore the general gate list is wider than `git archive HEAD` plus `git ls-files`. The source-selection handoff to the existing manifests step must retain that distinction. `run-controls.sh` continues to use its generated tree-local list for synthetic outputs.

**Registry shape and completeness:** `data/expected/important-gates.ids` uses `<gate> <kind> <mechanism> <requirement>` rows. Existing `release-posture` PKG-06 entries are at lines 608-620; the final current row is `release-posture control release-assets-source-binary BOOT-05` at line 1258. Reuse the existing `release-posture` gate and a control mechanism already in the inventory; do not add a gate name or control ID.

`tools/check/steps/important-gates.sh` lines 177-187 derives accepted requirements from `Complete` rows across `.planning/REQUIREMENTS.md` and milestone requirement records. Lines 243-265 validates a per-tree `important-gates-count.ids`; lines 287-322 checks registry row shape, completeness, unique gate names, and line count. Recompute each tree's values from its own registry. The main registry currently pins `gates 173` and `lines 511`; one PKG-07 row should leave the unique gate count at 173 and raise registry lines by one. Recheck both values during implementation.

The `_good/tree` has its own toy `important-gates.ids`, count file, and two requirement records. Keep its `Complete` requirement set equal to its toy registry. Update all ten control overlay registries and the nine existing overlay count files from each tree's actual files. `important-gates-count-stale` intentionally has no count file; its `EXPECT` should move with the printed line count while preserving the one-line discrepancy.

## Shared Patterns

### Manifest selection and effective rights

**Sources:** `tools/check/manifest-lib.cmake` lines 12-26, 121-170, 172-216; `tools/check/manifests.cmake` lines 212-229 and 290-357.  
**Apply to:** manifest selection, output-to-record joining, and release-use validation.

Select paths using exact file-list membership, load manifest documents in sorted order, and reuse the established effective-right computation. Effective yes and explicit `release` use are separate facts: the existing `USES` enum accepts `release`, while the current per-record rights rule only enforces effective yes. The new selected set must be explicitly nonempty, every selected path must join to a manifest, and that manifest must pass both facts.

**D-94 (`42-CONTEXT.md`):** preserve the complete tracked-file source archive and require every included committed fixture output to join to an effective-yes manifest with explicit `allowed_use.release`. Apply this prospectively; stop any output whose author-attestation review does not cover it, and do not rewrite v0.7.1.

### Fail-closed findings and controls

**Sources:** `tools/check/lib.cmake` lines 8-11 and 35-44; `tools/check/run-controls.sh` lines 197-252 and 328-359.  
**Apply to:** the missing-release branch and existing manifest controls.

Emit named `gate_fail` findings through the shared CMake helper. Extend the existing `manifests-unknown-committed` `EXPECT` with its original unknown-rights finding plus a distinct, output-specific missing-release finding. The exact missing-release token proposed in RESEARCH (`manifest-committed-missing-release`) is not defined in current source; treat it as a naming proposal until implementation selects the stable token. Preserve the good-tree pass and unrelated manifest-control findings.

### Exact source and toy registry accounting

**Sources:** `tools/release.sh` lines 170-171 and 200-203; `tools/gate.sh` lines 83-96; `tools/check/run-controls.sh` lines 152-171; `tools/check/steps/important-gates.sh` lines 177-187 and 243-322.  
**Apply to:** real source archive selection, synthetic controls, requirement mirrors, and count pins.

The release set comes from `HEAD` and `git ls-files`; the ordinary gate list also includes untracked nonignored files; toy controls derive their own list after copying `_good/tree` and applying overlays. Keep those three set sources distinct. Requirement-completeness and count files are per tree, so update/recompute each mirror independently and preserve deliberately faulty control behavior.

## No Analog Found

| File or behavior | Role | Data Flow | Reason |
|------------------|------|-----------|--------|
| The new effective-yes committed manifest whose selected output lacks `release` | model/test | batch | No current control has this exact rights state. Use the `FX-good` manifest schema and control harness, but make the new refusal target the missing permission specifically while retaining the separate unknown-rights case. |

## Metadata

**Analog search scope:** `tools/check/`, `tools/check/controls/`, `tools/release.sh`, `tools/gate.sh`, `fixtures/`, `data/expected/`, `docs/`, and the phase/project requirements records.  
**Files scanned:** 21 primary analog files plus the listed fixture and registry mirrors.  
**Tracked-source gate:** every named existing analog path was verified with `git ls-files`; all are tracked.  
**Pattern extraction date:** 2026-12-03
