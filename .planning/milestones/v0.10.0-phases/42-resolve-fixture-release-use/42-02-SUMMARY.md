---
phase: 42-resolve-fixture-release-use
plan: "02"
subsystem: fixtures, release
tags: [fixtures, source-archive, rights]
requires:
  - phase: 42-01
    provides: tracked source-archive rights enforcement
provides:
  - Per-output source scope review for all nine selected outputs across seven manifests
  - Prospective source-archive release use for the covered author-attested outputs
affects: [fixture-manifest-policy, source-release]
tech-stack:
  added: []
  patterns: [exact-path-rights-ownership, tracked-index-source-selection]
key-files:
  created:
    - .planning/phases/42-resolve-fixture-release-use/42-02-SUMMARY.md
  modified:
    - .planning/phases/42-resolve-fixture-release-use/42-02-PLAN.md
    - docs/fixture-manifest.md
    - fixtures/FX-beacon-catch-1/manifest.json
    - fixtures/FX-beacon-catch-scenario-1/manifest.json
    - fixtures/FX-boot-stub/manifest.json
    - fixtures/FX-diag-cpu-1/manifest.json
    - fixtures/FX-diag-ctrl-psg-1/manifest.json
    - fixtures/FX-diag-stic-1/manifest.json
    - fixtures/FX-ivsc-vectors/manifest.json
decisions:
  - Review each exact manifest output against its source, recipe where present, note, and historical authoring record before changing release use.
  - Apply release use prospectively; preserve the published v0.7.1 artifacts.
metrics:
  duration: 15m 37s
  completed: 2026-12-03
status: complete
actuals:
  tokens: 2232.75
  tasks: 2
  commits: 4
commits: 4
plan_head_before: 4d98875a77bf5e1897b878a6263d60543576e17a
plan_head_after: f2d369f591789420b76d0887cf99aa058f0abe65
---

# Phase 42 Plan 02: Resolve fixture release use Summary

**Per-output authorship review for all nine outputs across seven author-attested manifests, completed before changing any release permission.**

Execution started from `4d98875a77bf5e1897b878a6263d60543576e17a` on `gsd/phase-42-resolve-fixture-release-use`. The plan read set was corrected in `13252a08` to include the Phase 03 Plan 03-11 summary for the separate `ivsc-load.json` output.

## Output-by-output scope dispositions

| Output path | Evidence scope reviewed | Disposition |
|---|---|---|
| `fixtures/FX-beacon-catch-1/beacon-catch.asm` | The manifest identifies a project-authored Beacon Catch program and names this exact assembly source. Phase 40 Plan 40-01 records creating it; Plan 40-02 pairs it with the scenario and its separate provenance record. | Covered by the existing project-contributor author attestation. |
| `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` | The manifest recipe consumes the exact assembly path. The declared assembler reproduced this tracked listing byte-for-byte in task scratch; Phase 40 Plans 40-01 and 40-02 record the generated listing as part of the same project-authored program. | Covered by the existing project-contributor author attestation. |
| `data/scenarios/beacon-catch-objective.ivss` | Its separate manifest describes the project-authored bounded schedule and predicates and records `recipe: null`. Phase 40 Plans 40-01 and 40-02 record the authored, frozen schedule and its pairing with the separately manifested source-built program. | Covered by the existing project-contributor author attestation. |
| `fixtures/FX-boot-stub/boot-stub.listing.txt` | The manifest identifies the project boot stub listing. Phase 04 Plan 14 records the exact output as a 22-word hand-assembled annotated text listing and documents the word derivations; the image is generated only in the build tree. | Covered by the existing project-contributor author attestation. |
| `fixtures/FX-diag-cpu-1/diag-cpu-1.listing.txt` | The manifest identifies the CPU diagnostic listing. Phase 04 Plan 16 records this exact 56-word project-authored hand-assembled listing and a manual-derived derivation committed before the first program run; no copied diagnostic implementation is described. | Covered by the existing project-contributor author attestation. |
| `fixtures/FX-diag-ctrl-psg-1/diag-ctrl-psg-1.listing.txt` | The manifest identifies the controller/PSG diagnostic listing. Phase 05 Plan 11 records this exact project-authored hand-assembled listing and that its oracle derivation preceded it; it says the expected values were typed from that derivation. | Covered by the existing project-contributor author attestation. |
| `fixtures/FX-diag-stic-1/diag-stic-1.listing.txt` | The manifest identifies the STIC diagnostic listing. Phase 06 Plan 13 records this exact hand-assembled original diagnostic and describes its four card patterns as project-authored geometric patterns, with no third-party image. | Covered by the existing project-contributor author attestation. |
| `data/cart/ivsc-parse.json` | The manifest identifies project-authored IVSC v1 vectors. Phase 03 Plan 07 records this exact parse-level JSON fixture and its positive/negative vector authoring within the project's own container specification. | Covered by the existing project-contributor author attestation. |
| `data/cart/ivsc-load.json` | The manifest identifies project-authored IVSC v1 vectors from Plans 03-07 and 03-11. The file itself says `source: project-authored`; Phase 03 Plan 11 records the exact new load-level JSON output and describes records authored as segment specifications assembled by project test code. | Covered by the existing project-contributor author attestation. |

Disposition uses the authorship note and its scope alongside the historical implementation records and declared source/recipe relationships. Digests, byte sizes, and MIT evidence were checked as record identity/license fields, not treated as proof of authorship. No contrary provenance was found in the reviewed records or outputs; this is a scope disposition under the owner's authorization, not a legal conclusion. The table was recorded before any release permission was changed.

## Outcome and verification

After recording the nine dispositions, `release` was added to the allow lists of all seven covered manifests. No output bytes, output paths, digests, recipes, review records, rights evidence, or other uses changed. `docs/fixture-manifest.md` now documents the distinction between the normal gate list, tracked-index release selection, source archive HEAD membership, and synthetic control lists; it describes exact-path ownership, effective rights, explicit release use, and fail-closed empty/unresolved selections.

- Reproduced `fixtures/FX-beacon-catch-1/beacon-catch.listing.txt` from its declared assembler recipe into task scratch and matched it byte-for-byte.
- Parsed all seven edited manifests and compared their JSON records to the prior commit: only `allowed_use` changed, with `release` appended.
- Ran the focused manifest checker with normal tracked-plus-untracked `FILELIST` and tracked-index `SOURCE_FILELIST`: `manifests=13 effective-yes=10 effective-no=3 rights=24 rights-cleared=3`; it passed.
- `git diff --check` passed for each task's changed manifests and the policy documentation.
- Scratch output and path-list directories were removed by traps and verified absent. No task-owned process, Docker resource, external evidence, physical work, or third-party/owner ROM use was involved; no UAT was required.

## Task commits

| Task | Commit | Result |
|---|---|---|
| Plan correction | `13252a08` | Add the Phase 03 Plan 03-11 summary to the read set for the separately added `ivsc-load.json` output. |
| Task 1 | `a0bfc8f2` | Authorize source, listing, scenario, boot-stub, and CPU diagnostic outputs after scope review. |
| Task 2 | `1857459f` | Authorize controller, STIC, and IVSC outputs; add prospective source archive policy documentation. |
| Documentation correction | `f2d369f5` | Distinguish `tools/release.sh` HEAD archive validation from the gate's tracked-index source list. |

## Deviations from Plan

- The Task 2 read set did not name the Phase 03 Plan 03-11 summary for `data/cart/ivsc-load.json`. Added that record to `<read_first>` before the rights review and confirmed its exact output scope; commit `13252a08`.
- Clarified the archive/index relationship in the policy documentation after checking `tools/release.sh` and `tools/check/steps/manifests.sh`; commit `f2d369f5`.

No contrary provenance was found, so every planned permission was applied. No threat surface was added.

## Self-Check: PASSED

- The nine reviewed outputs and seven manifests are present and listed in the disposition table.
- All four plan commits are ancestors of current `HEAD`: `13252a08`, `a0bfc8f2`, `1857459f`, and `f2d369f5`.
