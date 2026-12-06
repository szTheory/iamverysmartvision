# Intellivision Homebrew and Test-Content Options

**Research date:** 2026-12-05
**Confidence:** MEDIUM
**Scope:** Candidate content sources and rights posture only. No ROM or binary was downloaded or run; no one was contacted; no requirements, roadmap, rights ledger, or fixture manifest was changed.

## Finding

[OBS] The repository already has project-authored, redistributable guest programs with source, build recipes, hashes, and expected behavior. `FX-demo-lamp-tone-1` and `FX-beacon-catch-1` are committed MIT source fixtures whose generated IVSC images stay in the build tree; their manifests explicitly permit local tests, CI, repository use, and release. `FX-diag-ctrl-psg-1` and `FX-diag-stic-2` are similarly project-authored diagnostics. See [Lamp Tone manifest](../../fixtures/FX-demo-lamp-tone-1/manifest.json), [Beacon Catch manifest](../../fixtures/FX-beacon-catch-1/manifest.json), [fixture manifest policy](../../docs/fixture-manifest.md), and [rights policy](../../docs/RIGHTS.md).

[INF] I found no *ready third-party* homebrew or diagnostic target with all of: traceable source, an explicit grant covering the particular program and its assets, a reproducible source-to-image recipe, and clear permission for this project’s CI and release. A compiler’s license does not establish rights to bundled examples or bitmap/audio assets. A source license also does not, by itself, answer whether a generated ROM has a separate grant or whether system images are required.

[REC] Keep current verification on the project-authored fixtures. Treat the third-party options below as leads for a future, separately scoped rights review. The active v0.14.0 decision D-106 is narrower still: it permits only the project-authored Beacon Catch fixture and its schedule in the MAME feasibility work, and excludes third-party or owner media. This report does not amend that decision.

## Ranked candidates

| Rank | Candidate | Expected signal | Current suitability |
|---|---|---|---|
| 1 | Existing project-authored Lamp Tone, Beacon Catch, and diagnostics | Deterministic CPU, input, STIC/MOB, and PSG paths with project-owned expected values | **Use now.** Their manifests and tracked source/build records already cover CI and release. They are not independent hardware or emulator oracles. |
| 2 | IntyBASIC compiler used with **new project-authored source** | Higher-level guest programs for input, frame synchronization, sound, and graphics | **Good future toolchain option.** The compiler has a BSD-style grant; use a pinned compiler and separately pinned assembler. Do not import bundled sample programs or assets without checking their own terms. |
| 3 | SDK-1600 source examples (`hello`, `handdemo`, `mob_test`, `mem_test`) | Real CP-1600 programs exercising basic display, controller scan, MOB, or memory paths | **Conditional source lead.** Official SDK material says source and examples exist, and a current mirror documents build commands, but the mirror is a fork and the exact upstream archive, file-level terms, build closure, and generated-image rights are not settled. |
| 4 | pkIntvMCP’s six small CP-1600 assembly examples | Narrow CPU instruction and expected-register-state cases | **Possible source-only lead.** The author’s repo states MIT and includes example traces, but calls itself alpha, reports no external jzIntv validation, and says test-ROM creation remains work. It is not a ready full-system fixture. |
| 5 | IntyBASIC `samples/controller.bas`, `samples/game1.bas`, and other samples | Controller reporting; simple input, frame, sound, and moving-object paths | **Do not adopt yet.** The files are visible and some name their author, but no per-sample reuse grant was found; image files are separate assets. |
| 6 | FW Diagnostics and MTE-201 V4.1b products | Broad physical controller, CPU, memory, STIC/video, PSG/audio, and console-revision diagnostics | **Owner-local lead only, if separately authorized and obtained.** The product pages offer downloadable ROM packages but no source or redistribution terms. They also target physical diagnosis and do not provide this project with independent expected outputs. |
| 7 | IntellivisionRevolution homebrew database and forum/catalog links | Discovery of titles, publishers, and released package variants | **Index only.** It inventories physical releases and packaging; it does not grant ROM, source, art, manual, or audio rights. |

## Candidate details and rights questions

### IntyBASIC compiler and its samples

[OBS] The author’s site says IntyBASIC translates BASIC source into CP1610 assembly and documents the chain `intybasic` → `as1600` → `jzintv`; it recommends v1.5.1, dated 2025-04-27. The author’s GitHub repository contains source and a Makefile. Its `LICENSE` is BSD-style and titled for the IntyBASIC compiler. The `samples/` tree contains controller/game examples and BMP files; the sample source identifies authors in comments, but the compiler license is not an explicit per-item sample or asset grant. The author’s site also says the 1.5.1 package is distributed through AtariAge. [IntyBASIC author page](https://nanochess.org/intybasic.html), [author repository](https://github.com/nanochess/IntyBASIC), [compiler license](https://raw.githubusercontent.com/nanochess/IntyBASIC/master/LICENSE), [compiler Makefile](https://raw.githubusercontent.com/nanochess/IntyBASIC/master/Makefile), [sample inventory](https://github.com/nanochess/IntyBASIC/tree/master/samples), [controller sample](https://raw.githubusercontent.com/nanochess/IntyBASIC/master/samples/controller.bas).

- [REC] The cleanest route is to use the compiler as a tool and write a new test program in this repository. Pin compiler version/source digest, assembler version/source digest, commands, and all owned source in the fixture manifest. Keep built ROM/container bytes in the build tree.
- [UNK] Does the compiler license cover only the compiler or also any generated-code/runtime components? What grant covers each individual sample, contributor library, BMP, tune, or sound sequence? What terms govern redistributing compiled sample output? Which exact `as1600` package/version is part of the recipe, and does it need system firmware?
- **Local run:** compiler source/build use is covered by the compiler’s stated license with its conditions; rights to run or compile an individual sample are not established merely because the file is public. A newly authored fixture can follow the project’s existing local/CI path.
- **Redistribution:** do not ship sample sources, sample-derived ROMs, BMPs, audio data, or tool binaries until the scope and notices are confirmed for each. The current source page has a version mismatch: the author page recommends 1.5.1 while the repository README text still says 1.5.0; pin an exact source revision rather than a moving `master`.

[OBS] The controller sample displays controller state and keypad information; `game1.bas` combines frame waits, input, moving objects, and sound. [INF] These could produce useful guest-visible signals, but they are demos, not a reference test suite: visible output is not an independent correctness oracle, and art/sound/firmware dependencies are not settled by the compiler license.

### SDK-1600 examples

[OBS] The SDK-1600 landing page says the kit includes programming examples and source code and credits Left Turn Only and Joe Zbiciak. A current GitHub mirror lists short examples, `handdemo`, `mob_test`, and `mem_test`; documents `make -C src` to rebuild tools and an `as1600` command to assemble an example into `.bin`/`.cfg`/`.lst` or `.rom`; and states that included programs are GPL-licensed, not public domain. The mirror is under a different GitHub account, identifies itself as a fork, and labels its repository GPL-3.0. The related jzIntv fork states GPLv2-or-later for jzIntv itself. These pages do not establish that a particular mirror revision is byte-for-byte the official SDK archive or that one license file covers every tool, library, sample, and replacement system image. [SDK-1600 page](https://www.intellivisionrevolution.com/jzintv-sdk-1600-software-developer), [current mirror and recipe](https://github.com/intelliputer/sdk1600), [jzIntv source/license note](https://github.com/FujiNetWIFI/jzintv).

- [REC] If this remains valuable, use source-only examples first and pin the original author-linked SDK archive or a verified source commit. Avoid bundled `.bin`, `.rom`, `.cfg`, and prebuilt tool binaries. Build only from the reviewed source and save the exact commands/tool hashes.
- [UNK] Which SDK release is the official source package? What license/version applies separately to `hello`, `handdemo`, `mob_test`, `mem_test`, common include libraries, `as1600`, generated images, and the mini-EXEC/GROM replacements? Does a license grant local testing, derivative fixtures, CI use, and repository/release distribution? Are generated images coupled to third-party system images or assets?
- **Local run:** not cleared by the landing page alone. A verified GPL-licensed source file may be usable under that file’s actual terms, but current source identity and included dependencies need checking first.
- **Redistribution:** not cleared for this project. The README’s statement that examples are GPL-licensed is useful evidence to follow up, not a substitute for pinning and examining the official source package and each component’s notice. The repository’s MIT fixture policy also requires a manifest that states the exact license and permitted uses.

[INF] `handdemo` could provide controller scan coverage, `mob_test` could reach MOB behavior, and `mem_test` could stress RAM accesses. These programs are diagnostic demonstrations; without independent predicates and expected values, running them to a screen is not a pass/fail oracle. Some examples may rely on SDK libraries, a specific cartridge map, or the SDK’s mini system images, which would narrow compatibility claims.

### pkIntvMCP examples and historical Air Strike

[OBS] Peter Kaminski’s repository is MIT-licensed and lists six documented CP-1600 assembly examples with expected state/trace notes. The same repository marks itself alpha, says external validation against jzIntv is incomplete, and lists creation of test ROMs as an open contribution area. It separately credits the historical Air Strike test ROM to Peter Kaminski at APh Technological Consulting in the 1980s, and explicitly says the `resources/` folder has different copyright terms and is outside the open-source distribution. [pkIntvMCP repository](https://github.com/peterkaminski/pkintvmcp).

- [REC] Review the six example *source files* as a candidate instruction-case corpus only after pinning the repository revision and verifying each file falls under the MIT license. Do not take the historical Air Strike binary/source or anything under `resources/` based on the repository-wide MIT statement.
- [UNK] Is there a reproducible source-to-cartridge build recipe for these examples? Are the example expected states independently derived or self-checked against pkIntvMCP? Which examples can run through the project’s cartridge path without Exec/GROM images? Does the MIT grant cover generated program images, and what notices must accompany them?
- **Local run:** source review is a lead; no ROM or binary was fetched or run here. Treat actual built artifact use as unresolved until the build and firmware dependencies are identified.
- **Redistribution:** MIT may cover the repository’s own source files, subject to its notice; it does not extend to the separately excluded resource set or historical Air Strike content.

[INF] The small CPU examples could test arithmetic, branches, stack handling, and bit operations, but they are not a system-level target for controllers, STIC, PSG, or boot behavior. Their documented state traces are not an independent oracle until their provenance and an external comparison are established.

### Published diagnostic products

[OBS] Freewheel Diagnostics’ product page describes controller, audio, video calibration, and console-identification routines, and lists artwork files in the package. MTE-201 V4.1b describes 13 tests spanning hand controllers, CPU, GROM/GRAM, memory, PSG, and STIC and is sold with ROM formats, artwork, and a manual. The product pages identify publishers and downloadable packages but provide no public source repository or explicit redistribution grant. [FW Diagnostics product](https://www.intellivisioncollector.com/roms/freewheel-games/fw-diagnostics-free.html), [MTE-201 product](https://www.intellivisioncollector.com/roms/roms/intellivision-collector/mte-201-v4.1b-rom.html).

- [REC] These are potentially useful *physical-console* diagnostic targets if a future owner-directed local test is separately scoped. A paid download is not evidence of source permission or a right to package it in CI/release. Keep any owner-provided copy out of fixtures and records under D-83 unless a new rights decision explicitly permits more.
- [UNK] Who owns the diagnostic code, ROM, artwork, manual, and accompanying audio? What terms permit local emulator use, derivative testing, screenshots/output capture, or redistribution? Does the package require copyrighted EXEC/GROM or specific hardware behavior?
- **Local run:** not concluded from the product page; any use would require an owner-obtained copy and a separate reading of purchase/use terms. The page’s diagnostic claims are publisher statements, not an executed test result here.
- **Redistribution:** no permission found; do not copy or include the ROM, artwork, manual, or generated outputs.

### Catalogs and IntyBASIC forum samples

[OBS] The IntellivisionRevolution database records physically released titles and whether box, manual, overlay, and cartridge packages existed. It does not link a source license or grant rights to a cartridge dump. Publicly posted IntyBASIC samples such as `controller.bas` are traceable to a primary code repository and author credit, but the inspected files do not carry a per-sample license statement. [Homebrew database](https://www.intellivisionrevolution.com/intellivisionhomebrew-database), [controller sample source](https://raw.githubusercontent.com/nanochess/IntyBASIC/master/samples/controller.bas).

- [REC] Use catalogs and forum threads only for candidate discovery. Follow each title to its programmer/publisher’s source release and terms before considering it as a fixture.
- [UNK] For any selected title: exact source owner, source release pin, sample code contributors, use rights, generated ROM rights, bitmap/artwork rights, music/audio rights, EXEC/GROM dependence, and explicit CI/release permission.
- **Local run:** no permission inferred from a catalog, post, or downloadable ROM link. A title’s availability is not a license.
- **Redistribution:** no. The current project refuses commercial cartridges and images by default; D-83 allows only a title name in a local-run record and forbids bytes, hashes, in-tree paths, fixture entries, goldens, and case names.

## Exact rights gate before adopting a third-party fixture

1. Pin the primary author/publisher page, source revision or archive, and exact file set. Distinguish authored source, compiler/assembler and linked libraries, generated ROM/container, system images, artwork, music, and samples.
2. Confirm the license is an explicit grant from the relevant rights holder for each part; capture required notices. A repository badge, “public” visibility, source availability, purchase, or hash is not enough by itself.
3. Resolve permitted uses separately: local execution, modification, compilation, CI execution, committing source, committing generated ROM, publishing a source archive, and release artifact distribution.
4. Confirm the build recipe and dependencies do not add unreviewed bytes or hidden firmware requirements. Record the fixture manifest and `allowed_use` narrowly; its effective redistribution must be `yes` and include `release` before a committed output is shipped.
5. Derive expected states and liveness independently. A repeated run proves repeatability; it does not prove accuracy. Include a failing stand-in for every new equivalence or round-trip guard, following project policy.

## Adversarial pass

- [INF] A quick “IntyBASIC sample is in an open repository” argument fails because the compiler license names the compiler, the sample files include author/contributor material, and bitmap files are separate works. Do not let a compiler package’s license become an assumption that its whole tree or built output is cleared.
- [INF] A quick “SDK examples say GPL” argument fails the project’s evidence bar until the official archive/revision, per-file notice scope, supporting libraries, generated output, and any mini-EXEC/GROM replacement are matched. The current mirror is useful for build discovery, but its fork status and license label are not proof about another release archive.
- [INF] A quick “MIT debug project includes a test ROM” argument fails because pkIntvMCP distinguishes its repo license from resources and names Air Strike as historical APh material. Its own README also says external validation is incomplete and new ROM creation remains open work.
- [INF] A product sale/download is not a redistribution grant, and running a physical diagnostic to completion would still not independently qualify this emulator’s rendering, timing, or accuracy.
- [REC] Keep a test fixture as a tuple of source, recipe/toolchain, generated guest image, system-image dependencies, expected observations, and allowed uses. Do not collapse those into a single “homebrew ROM” rights decision.

## Gaps

- [UNK] I did not inspect or acquire the official SDK archive, compiler/sample binaries, commercial diagnostic packages, or any downloaded homebrew ROM. Exact package hashes, build success, and output contents remain unverified.
- [UNK] No third-party sample’s author was contacted; this report makes no legal conclusion about personal use or licensing authority.
- [REC] If a future milestone needs a new outside target, start from the author’s source release and its explicit file-by-file grant. Otherwise, expand the project-owned diagnostics and expected-state corpus, which is already reproducible and release-cleared by its manifests.
