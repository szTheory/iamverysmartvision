# Compatibility-ROM Patterns for an Intellivision Diagnostic Cartridge

**Researched:** 2026-12-05
**Confidence:** MEDIUM (verified web sources, per the research confidence seam)
**Scope:** Test-ROM organization, result protocols, and rights boundaries. Documentation and source metadata only; no ROM binaries were fetched or run. This is research only, not a requirement or roadmap change.

Labels: **[OBS]** source observation · **[INF]** inference · **[REC]** recommendation · **[UNK]** unresolved.

## Existing patterns

| Suite | Selection and execution | Observable result | Rights and limits |
|---|---|---|---|
| **AccuracyCoin (NES)** | **[OBS]** A single NROM cartridge provides a menu for individual tests, a page, or the whole suite. The operator can mark tests to skip if they crash; some cases declare multiple acceptable outcomes. It targets a named NTSC CPU/PPU revision. [README](https://github.com/100thCoin/AccuracyCoin) | **[OBS]** Each test displays `PASS`/`FAIL` and an error code; a debug menu can expose selected memory values. Informational `DRAW` entries are explicitly not pass/fail tests. | **[OBS]** The repo includes assembly source and an MIT license: [source](https://github.com/100thCoin/AccuracyCoin/blob/main/AccuracyCoin.asm), [license](https://github.com/100thCoin/AccuracyCoin/blob/main/LICENSE). **[INF]** A suite-wide license should not substitute for checking separately bundled tools or assets. |
| **Mooneye (Game Boy)** | **[OBS]** Named test ROMs are grouped as acceptance, emulator-only, manual-only, and miscellaneous; README also identifies hardware behavior groups. The author documents runs on multiple physical models. [README](https://github.com/Gekkio/mooneye-test-suite/blob/main/README.markdown) | **[OBS]** Most tests report a pass signature through registers, an `LD B,B` marker, and serial output; failure substitutes `0x42`. [Result routine](https://github.com/Gekkio/mooneye-test-suite/blob/main/common/lib/quit.s) | **[OBS]** The suite has an MIT license. [LICENSE](https://github.com/Gekkio/mooneye-test-suite/blob/main/LICENSE) **[INF]** Separate ROMs make a single failing case easy to isolate, while the protocol makes bulk automation practical. |
| **dmg-acid2 (Game Boy)** | **[OBS]** One ROM exercises a bounded set of PPU behaviors. [README](https://github.com/mattcurrie/dmg-acid2/blob/master/README.md) | **[OBS]** Success is a rendered image matching the reference image. Its author says a simple line renderer is sufficient and that it is not a cycle-accuracy torture test; failure examples map visible defects to selected PPU behaviors. | **[OBS]** The repository has an MIT license. [LICENSE](https://github.com/mattcurrie/dmg-acid2/blob/master/LICENSE) |
| **Blargg NES PPU tests** | **[OBS]** The suite README says each ROM runs several subtests. It includes main source for each test but not all common support code. [PPU test README](https://github.com/christopherpow/nes-test-roms/blob/master/blargg_ppu_tests_2005.09.15b/readme.txt) | **[OBS]** Status and per-test error codes appear on screen and via beeps; the README records successful runs on a real NES. | **[UNK]** The cited aggregator and per-suite README do not provide a blanket redistribution grant. Check each artifact's terms before use; a public mirror is not a license. |
| **Mattel MTE-201 (Intellivision)** | **[OBS]** The Model 2609 service manual documents automatic startup checks followed by keypad/controller and disc interaction, sound checks, visual/color checks, then a game check. The operator advances with keypad input and confirms sound/video results. [Subassembly Service Manual, §I](https://manuals.plus/m/39adb0760a769c7a84c82b3e66a154cb92eebe8a9165fefac36430f5c4efaab5.pdf) | **[OBS]** Failure is shown as a diagnostic display or “Failure at Test” letter; a successful sequence reaches Baseball. The manual requires operator judgment for sound and picture checks. | **[UNK]** This manual establishes historical diagnostic workflow, not permission to reuse the MTE-201 ROM, source, graphics, or manual figures. |

## Recommendation for this emulator

**[REC]** Use a hybrid pattern: one project-authored cartridge with an AccuracyCoin-style menu, while keeping each test as a small, independently selectable case. Provide individual, category, and full-suite runs; rerun and skip controls; and a persistent result table. A test that hangs, is skipped, is unsupported by the selected profile, or cannot decide its expected result must remain distinguishable from `PASS`.

**[REC]** Give each case a stable ID and visible status/error code on the cartridge. For automated runs, expose a documented guest-written result record through a general emulator observation path, alongside bounded machine progress and raw video/audio observations. Keep this protocol separate from the visible UI so a graphics failure cannot silently turn a failed test into a pass. Run each case from a declared reset/setup state with deterministic input and an execution bound.

**[REC]** Store one source module and one manifest entry per case. Each entry should name: behavior under test; exact hardware/profile and revision assumptions; reset/setup and input schedule; expected observation and its evidence source; timeout; output protocol; source/build recipe and tool versions; artifact identity; license, notices, and allowed uses; and whether the result is automated, visual, audio, or physical-only. Keep the suite runner thin so a single case can be rebuilt and reproduced without running the rest.

**[REC]** Keep the diagnostic cartridge project-authored. The project’s existing record says no permissively redistributable Intellivision conformance suite was found in a bounded search, and that MTE-201 is category-discovery material only; it also already prefers original source-built diagnostics over third-party test ROMs ([PROJECT.md](../PROJECT.md), research and recommendation sections). Use historical manuals only to identify categories. Give the new source and generated ROM explicit project terms, preserve notices, and commit or redistribute each artifact only when its documented rights and allowed use cover that action. Do not bundle MTE-201, EXEC/GROM images, or other third-party ROMs as fixtures without separate permission.

## Portable and non-portable lessons

- **[INF] Portable:** menu-driven selection and skip; one-case repros; visible IDs and failure codes; a machine-readable status channel; explicit hardware/revision groupings; separate automated and human-observed checks; reproducible source/build provenance.
- **[INF] Not portable:** NES CPU/PPU/APU assumptions, NROM layout, result RAM addresses, test IDs, and timing; Game Boy register signatures, `LD B,B` breakpoints, and serial protocol; or dmg-acid2’s exact pixels and component expectations. These are platform-specific contracts, not generic emulator APIs.
- **[REC] Intellivision-specific test content should be authored from the selected Intellivision profile and primary evidence.** MTE-201’s service flow suggests useful categories—startup, hand controllers, sound, color/image, and integrated game progress—but not its implementation or expected values. Keep human visual/audio checks as explicit diagnostics until an independent, rights-clean expected result and automated observation exist.

## Adversarial limitations

- **[INF] A test can pass while the emulator is wrong:** its author may encode a mistaken hardware hypothesis, the case may not exercise the named behavior, or the output reader may accept a stale signature. Use an independent expectation where possible and a named negative control that must fail.
- **[OBS] Crashes and revision differences are real suite concerns:** AccuracyCoin documents skip controls for crashing tests and hardware-revision skips; Mooneye separates hardware behavior groups. **[REC]** Pin the profile and suite revision, report skipped/unsupported separately, and guard each run for liveness.
- **[INF] A diagnostic program depends on the components it uses to report results.** No screen does not localize a fault; a visually plausible image does not prove timing, sound, CPU, or input behavior. Compare raw machine outputs separately from host presentation, and label manual sound/color judgments as such.
- **[OBS] Visual golden tests have bounded scope:** dmg-acid2 documents selected failure modes and says its examples are not exhaustive. **[REC]** Treat every pass as evidence for named cases only, never as a blanket accuracy score.

## Sources

- [AccuracyCoin README](https://github.com/100thCoin/AccuracyCoin), [assembly source](https://github.com/100thCoin/AccuracyCoin/blob/main/AccuracyCoin.asm), [MIT license](https://github.com/100thCoin/AccuracyCoin/blob/main/LICENSE)
- [Mooneye README](https://github.com/Gekkio/mooneye-test-suite/blob/main/README.markdown), [result routine](https://github.com/Gekkio/mooneye-test-suite/blob/main/common/lib/quit.s), [MIT license](https://github.com/Gekkio/mooneye-test-suite/blob/main/LICENSE)
- [dmg-acid2 README](https://github.com/mattcurrie/dmg-acid2/blob/master/README.md), [MIT license](https://github.com/mattcurrie/dmg-acid2/blob/master/LICENSE)
- [Blargg PPU test README in the NES test-ROM archive](https://github.com/christopherpow/nes-test-roms/blob/master/blargg_ppu_tests_2005.09.15b/readme.txt)
- [Mattel Electronics, Intellivision Model 2609 Subassembly Service Manual](https://manuals.plus/m/39adb0760a769c7a84c82b3e66a154cb92eebe8a9165fefac36430f5c4efaab5.pdf), Diagnostic Routine §I
