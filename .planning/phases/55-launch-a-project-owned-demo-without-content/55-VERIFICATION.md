---
phase: 55-launch-a-project-owned-demo-without-content
verified: 2026-12-07T04:40:26Z
status: passed
score: 7/7 must-haves verified
covered_files:
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-01-PLAN.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-01-SUMMARY.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-02-PLAN.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-02-SUMMARY.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-03-PLAN.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-03-SUMMARY.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-REVIEW-FIX.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-REVIEW.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-SECURITY.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/55-VALIDATION.md
  - .planning/phases/55-launch-a-project-owned-demo-without-content/deferred-items.md
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/libretro-abi-shape.ids
  - data/expected/libretro-info.ids
  - data/expected/rights-pinned.ids
  - data/expected/tests/runner-process.ids
  - docs/handoffs.md
  - docs/libretro.md
  - host/CMakeLists.txt
  - host/libretro/ivs_libretro.c
  - host/libretro/ivs_libretro.h
  - host/libretro/ivs_retro_libretro.info.in
  - tests/CMakeLists.txt
  - tests/ivs_libretro_probe.c
  - tests/ivs_libretro_refusals.c
  - tests/ivs_libretro_shape.c
  - tests/runner-process-tap.sh
  - tools/check/libretro-info.sh
covered_digest: "v4:sha256:9959e97f22d83a846b4e4c9e7c71a7d59f9cd9d1154a1e44e4d232f1423b72a3"
behavior_unverified: 0
overrides_applied: 0
decision_coverage:
  honored: 0
  total: 0
  not_honored: []
prohibitions:
  - statement: "The no-content mode must never inspect, identify, log or transmit user content or firmware paths, including when the demo refuses."
    status: verified
    verification: test
    evidence: "The source-included live null lifecycle records zero intercepted file calls, zero system-directory queries and zero content/firmware path logs; injected stat and query controls fail the same judge."
  - statement: "The generated demo must never use owner media, actual EXEC/GROM, third-party content, source or assets, or represent the project test stub as Mattel firmware."
    status: verified
    verification: judgment
    evidence: "The phase decision selects only the manifested project-authored inputs; both manifests record original-source provenance and author attestation, and docs/libretro.md labels the boot fixture as a project test stub, not Mattel firmware."
  - statement: "Do not present same-core project demo evidence as independent emulator accuracy, actual EXEC/GROM validation, commercial title support, hardware qualification, host presentation or audio accuracy."
    status: verified
    verification: judgment
    evidence: "docs/libretro.md names each evidence limit explicitly; the frozen phase context requires those limits and no unsupported accuracy claim appears in the handoff."
  - statement: "Do not advertise content-free support ahead of observed real-module behavior, or present the build-tree pair as an installable or released frontend product."
    status: verified
    verification: test
    evidence: "The true runtime advertisement is checked before init and paired with the live exact-null launch; the source template changed from false to true only after Plan 55-02 behavior work, and the source/install inventories exclude runtime pair members."
---

# Phase 55: Launch a Project-Owned Demo Without Content Verification Report

**Phase Goal:** A frontend can start, observe and reload a bounded project-authored Lamp Tone demo through the build-only libretro module without supplying content or system files.
**Verified:** 2026-12-07T04:40:26Z
**Status:** passed
**Re-verification:** No

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|---|---|---|
| 1 | A fake frontend dynamically loads the build-only module with exact NULL and receives bounded, nonblank Lamp Tone video with the required geometry, derived samples and live KEY_1 response. The same output judge rejects blank, missing, stuck-idle and invalid-geometry controls by their named reasons. | ✓ VERIFIED | The isolated fresh-start probe printed support=true before init, then passed 11 callbacks/runs with 159×96 geometry accepted by the comparator, KEY_1 samples=4, idle words 002222AA/002222AA/00000000 and held words 00AA2222/002222AA/00000000. The shared controls remain registered in runner-process. |
| 2 | The no-content path uses build-generated FX-boot-stub-2 and FX-demo-lamp-tone-1 bytes plus in-memory zero GROM; it makes no content or system-file attempts and reveals no content or firmware paths. Its access judge rejects injected file and directory access. | ✓ VERIFIED | CMake generates the include from the two manifested inputs. The fresh probe reports zero directory queries and path logs; the source-included lifecycle reports zero file calls and queries, and its stat/query controls fail separately. |
| 3 | Demo unload/reload works after one init; the ordinary IVSC path still reloads, requires its content and EXEC firmware, shows missing-GROM substitution, and preserves named refusals. | ✓ VERIFIED | runner-process covers two exact-null sessions and two ordinary sessions after one init, plus silent unloaded runs, the null-path refusal and the existing refusal matrix. The post-fix full CTest run passed. |
| 4 | The module advertises no-content support through its environment callback before init, the generated adjacent .info agrees, and the remaining metadata and ABI pins hold. | ✓ VERIFIED | The dynamic probe requires exactly one valid true announcement before init and then launches exact NULL. The generated metadata checker passed all 17 pins; the independent ABI-shape inventory reports 62 rows. |
| 5 | Consumers can find the demo, controls, fixture provenance and evidence limits; the module and runtime .info exist beside each other in the build tree and stay out of install and release assets. | ✓ VERIFIED | docs/libretro.md links both manifests and distinguishes synthetic evidence from accuracy claims. The dev build tree contains the module, generated .info and generated image include. The source archive contains the template only; the post-fix gate passed exact staged-install membership. The release script builds its source and install assets from those checked inventories. |
| 6 | The test-only feasibility gate ran before adapter implementation; a failed gate would have left a bounded no-go before any module edit. | ✓ VERIFIED | The phase commit order puts the test harness changes before the adapter changes; the no-go artifact is absent. The positive and negative liveness judges remain active in runner-process. The historical PASS is recorded in 55-01-SUMMARY.md. |
| 7 | The existing runner and project gate registry account for demo output, access controls and ordinary regressions against all three requirements. | ✓ VERIFIED | important-gates.ids maps DEMO-01/02/03 to live runner judges; its measured pin is 175 gate names and 517 rows. The post-fix local gate passed 38/38 steps and 420/420 controls. |

**Score:** 7/7 truths verified (0 present, behavior-unverified)

## Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| host/libretro/ivs_libretro.c | Exact-null generated demo load, shared image path and reload-safe lifecycle | ✓ VERIFIED | Exact NULL branches before game path, system-directory query or file reads; unload rebuilds an unloaded machine over retained init storage. |
| host/CMakeLists.txt | Build-generated fixture include and adjacent .info | ✓ VERIFIED | ivs_pack generates the include from the two image targets; the module depends on the generator; configure_file creates the sibling metadata. |
| tests/CMakeLists.txt | Generated-image ordering for module and source-included probes | ✓ VERIFIED | Both adapter test targets depend on ivs_libretro_demo_images. |
| tests/ivs_libretro_probe.c | Live callback observer, expected-value judge and dynamic module modes | ✓ VERIFIED | Checks geometry before reading pixels, samples through pitch, bounds callbacks, requires input sampling/transition, and tests exact-null module behavior. |
| tests/ivs_libretro_refusals.c | Source-included file/query counters and access judge | ✓ VERIFIED | Counts stat/fopen/fread/fclose calls and GET_SYSTEM_DIRECTORY separately; applies the same zero-access comparison to live and injected cases. |
| tests/runner-process-tap.sh | Watchdog-backed execution of output, access, lifecycle and metadata cases | ✓ VERIFIED | CTest runner-process invokes the supplied probe target paths and requires exact output/result tokens. |
| data/expected/tests/runner-process.ids | Runner case inventory | ✓ VERIFIED | Includes the output/access controls and real null, no-files, ordinary reload and metadata cases. |
| host/libretro/ivs_retro_libretro.info.in | Pinned frontend metadata template | ✓ VERIFIED | supports_no_game is true; generated build-tree copy matches the template and all other pinned values. |
| data/expected/important-gates.ids | Requirement-to-control registration | ✓ VERIFIED | Four Phase 55 rows map output, access, refusal and metadata judges to DEMO-01/02/03. |
| docs/libretro.md | Consumer instructions, provenance and synthetic evidence limits | ✓ VERIFIED | Names the build pair, first joypad use, zero GROM, both fixture manifests, and the limits on emulator and hardware claims. |
| build/dev/host/ivs_retro_libretro.dylib and build/dev/host/ivs_retro_libretro.info | Frontend-consumable build-tree pair | ✓ VERIFIED | Both artifacts exist beside the generated image include; dynamic execution loaded the module and accepted the true capability announcement. |

## Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| tests/runner-process-tap.sh | tests/ivs_libretro_probe.c | CMake target path passed to runner, run_one invokes it | WIRED | CMake passes ivs_libretro_probe as positional target 13; runner-process resolves it and runs the probe under watchdogs. |
| tests/runner-process-tap.sh | tests/ivs_libretro_refusals.c | CMake target path passed to runner, run_one invokes it | WIRED | CMake passes ivs_libretro_refusals as positional target 15; the runner drives the source-included harness for access and refusal cases. |
| tests/ivs_libretro_probe.c | docs/video/demo-lamp-tone-1-derivation.md | Frame-6 pixel indices and KEY_1 mapping | WIRED | The judge samples the derived frame-6 locations; the values align with the project palette and KEY_1 is pinned to joypad B. |
| host/libretro/ivs_libretro.c | host/CMakeLists.txt | Generated include and zero GROM | WIRED | The adapter includes ivs_libretro_demo_images.inc; CMake creates that exact output from the manifested fixtures. |
| tests/CMakeLists.txt | host/CMakeLists.txt | Generated-image dependency | WIRED | Both source-included test targets depend on the generator target declared by the host build. |
| tests/runner-process-tap.sh | host/libretro/ivs_retro_libretro.info.in | Build sibling compared to template | WIRED | Runner derives the .info name from the module target path, requires regular files and compares the generated file byte-for-byte with the template. |
| host/libretro/ivs_libretro.c | tests/ivs_libretro_probe.c | True environment callback before null launch | WIRED | The real callback sends bool true; the dynamic frontend observes exactly one true value before init and then calls load_game(NULL). |
| host/libretro/ivs_retro_libretro.info.in | data/expected/libretro-info.ids | Generated metadata comparison | WIRED | Existing checker reads the generated sibling, checks the pin and built version, and exercises its negative controls. |
| data/expected/important-gates.ids | data/expected/tests/runner-process.ids | Registered live judge cases | WIRED | Every Phase 55 mutant ID resolves to a runner-process case; the measured gate registry passes. |

The generic key-link query could not follow positional CMake arguments or dynamic callback registration for five links. Manual tracing above verified those connections through the actual CMake target list, runner argument parser and callback/load sequence.

## Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| host/libretro/ivs_libretro.c | ivs_img_boot_stub_2 and ivs_img_lamp_tone | Build-generated C include produced from FX-boot-stub-2 and FX-demo-lamp-tone-1 manifests | Yes; project-authored bytes compiled into the build-only module | ✓ FLOWING |
| host/libretro/ivs_libretro.c | demo_grom | Zero-initialized 2048-byte in-memory array | Yes; intentionally synthetic zero GROM | ✓ FLOWING |
| host/libretro/ivs_libretro.c | libretro.xrgb frame passed to video callback | Loaded machine output converted through the shared project palette | Yes; live callback samples are compared with the independent derivation | ✓ FLOWING |
| Exact-null dispatch | content/system path | No data source is read or queried | Not applicable; zero calls are measured by the source-included observer | ✓ ZERO ACCESS |

## Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| Fresh dynamic exact-null launch and bounded live output | gsd_run run-with-timeout 10 -- build/dev/tests/ivs_libretro_probe build/dev/host/ivs_retro_libretro.dylib --mode demo-null | Exit 0; true support before init; 11 callbacks/runs; expected idle and held words; zero directory queries and path logs | ✓ PASS |
| Full dev CTest suite after final code fix | cmake --build --preset dev && ctest --preset dev --output-on-failure | Recorded 22/22 tests passed in 55-REVIEW-FIX.md | ✓ PASS (recorded) |
| Full project local gate after final code fix | sh tools/gate.sh | Recorded 38/38 steps and 420/420 controls passed in 55-REVIEW-FIX.md and 55-VALIDATION.md | ✓ PASS (recorded) |
| Metadata and ABI checks | runner-process metadata case and libretro shape check in the final suite | 17 metadata pins; 62 ABI-shape rows; no unknown metadata keys | ✓ PASS (recorded) |

No other test suite was rerun. Source inspection found the fresh-start dynamic mode was not invoked by the registered runner, so that single bounded probe was run directly.

## Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| Fresh exact-null dynamic probe | gsd_run run-with-timeout 10 -- build/dev/tests/ivs_libretro_probe build/dev/host/ivs_retro_libretro.dylib --mode demo-null | Exit 0; support=true before init; launch returned 1; output judge passed with 11 callbacks and the expected samples | PASS |
| Runner-process output/access and lifecycle probes | ctest --preset dev --output-on-failure | Included in the recorded 22/22 passing suite after the final code fix | PASS (recorded) |

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| DEMO-01 | 55-01, 55-02, 55-03 | Start the project-authored demo without content and observe bounded live video/input output. | ✓ SATISFIED | Fresh dynamic exact-null probe, same-judge negative controls and live runner cases. |
| DEMO-02 | 55-01, 55-02, 55-03 | Use generated fixtures and zero GROM with no content/system file access; reject injected access. | ✓ SATISFIED | Manifests, CMake generation, source-included zero-access lifecycle and stat/query controls. |
| DEMO-03 | 55-01, 55-02, 55-03 | Preserve ordinary content, firmware, refusal, lifecycle and metadata contracts. | ✓ SATISFIED | Ordinary one-init reload, visible missing-GROM substitution, refusal matrix, metadata/ABI pins and exact install inventory. |

No Phase 55 requirement is orphaned from the plans or gate registry.

## Test Quality Audit

| Test File | Linked Requirement | Active | Skipped | Circular | Assertion Level | Verdict |
|---|---|---:|---:|---:|---|---|
| tests/ivs_libretro_probe.c | DEMO-01, DEMO-03 | Yes | 0 | No | Behavioral and exact-value | PASS; expected pixel indices come from the frozen derivation and project palette; live output is not used to generate expectations. |
| tests/ivs_libretro_refusals.c | DEMO-02, DEMO-03 | Yes | 0 | No | Behavior, count and named refusal | PASS; real intercepted attempts and environment queries are negative controls against the same judge. |
| tests/runner-process-tap.sh | DEMO-01, DEMO-02, DEMO-03 | Yes | 0 | No | End-to-end and negative-control | PASS; calls the built module/probes under watchdogs and requires exact result tokens. |
| tests/ivs_libretro_shape.c | DEMO-03 | Yes | 0 | No | Value-level ABI pin | PASS; emitted values are computed from the header and compared to an independent committed inventory. |

Disabled requirement-linked tests: 0. Circular expected-value generation: 0. Insufficient assertions: 0. The scratch writes in the refusal harness create test inputs; they do not derive expected output from the implementation.

## Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---:|---|---|---|
| None | — | No debt markers, placeholders in product behavior, empty implementations or console-only implementations found. | — | Harmless uses of XXXXXX are mktemp templates; “placeholder” in rights-pinned.ids describes operator argument placeholders. |

## Decision Coverage

No trackable decisions in CONTEXT.md.

## Human Verification Required

None. The phase criteria are covered by machine-observable checks. The optional RetroArch GUI smoke remains supplemental and is not a phase gate.

## Gaps Summary

No gaps found. All seven merged roadmap/plan truths are verified, including the fresh dynamic null launch, file-access controls, ordinary reload behavior, metadata agreement and build-only packaging boundary. The verification did not generate a release asset or require a GUI smoke.

---

_Verified: 2026-12-07T04:40:26Z_  
_Verifier: the agent (gsd-verifier)_
