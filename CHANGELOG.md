# Changelog

All notable changes are recorded here in the style of Keep a Changelog: one section per release, headed with the version in square brackets, and the release body is the matching section verbatim.
The text step scans this file for claim words like the README and `docs/`.

## [Unreleased]

## [0.10.4]

Prerelease for Linux x86_64. The source archive adds a machine regression for the intv-2609-ntsc-family-p1 profile. [nc]

- The test checks whether a one-cycle difference lets the CPU enter the interrupt handler before the STIC takes the bus. It verifies the saved PC, first handler instruction and resumption. [nc]
- It tracks the guest across two frames and checks the delivered headers, including a blank second frame with interrupts masked. [nc]

<!-- claims-table-begin -->
| Claim | Tier | Standing | Artifact |
|---|---|---|---|
| CL-0001 | source-expectation | provisional | docs/cp1610/reference-notes.md |
| CL-0002 | source-expectation | established | data/profiles/intv-2609-ntsc-family-p1.json |
| CL-0003 | source-expectation | provisional | data/profiles/intv-2609-ntsc-family-p1.json |
| CL-0004 | source-expectation | provisional | docs/cp1610/reference-notes.md |
| CL-0005 | source-expectation | provisional | data/cp1610/opcode-families.json |
| CL-0006 | source-expectation | provisional | data/memmap/intv-2609-ntsc-family-p1.literal.txt |
| CL-0007 | source-expectation | provisional | docs/formats/ivsc-v1.md |
| CL-0008 | original-diagnostic | provisional | fixtures/FX-diag-cpu-1/diag-cpu-1.listing.txt |
| CL-0009 | source-expectation | provisional | data/input/intv-2609-ntsc-family-p1.literal.txt |
| CL-0010 | source-expectation | provisional | data/input/intv-2609-ntsc-family-p1.literal.txt |
| CL-0011 | deterministic-repeatability | provisional | docs/input/controller-notes.md |
| CL-0012 | source-expectation | provisional | data/psg/rules.json |
| CL-0013 | deterministic-repeatability | provisional | docs/psg/reference-notes.md |
| CL-0014 | original-diagnostic | provisional | fixtures/FX-diag-ctrl-psg-1/diag-ctrl-psg-1.listing.txt |
| CL-0015 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0016 | source-expectation | provisional | data/stic/intv-2609-ntsc-family-p1.regmap.literal.txt |
| CL-0017 | deterministic-repeatability | provisional | docs/stic/timing-notes.md |
| CL-0018 | source-expectation | provisional | data/video/geometry.literal.txt |
| CL-0019 | source-expectation | provisional | docs/video/frame-derivations.md |
| CL-0020 | original-diagnostic | provisional | fixtures/FX-diag-stic-1/diag-stic-1.listing.txt |
| CL-0021 | deterministic-repeatability | provisional | docs/stic/reference-notes.md |
| CL-0022 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0023 | playable-guest-progress | provisional | data/golden/demo-lamp-tone-pass.expect |
| CL-0024 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0025 | source-expectation | provisional | tests/video/video_mob.c |
| CL-0026 | source-expectation | provisional | tests/video/video_collision.c |
| CL-0027 | original-diagnostic | provisional | fixtures/FX-diag-stic-2/diag-stic-2.listing.txt |
| CL-0028 | deterministic-repeatability | provisional | tests/state/state_cut.c |
| CL-0029 | deterministic-repeatability | provisional | tests/host/ivs_host_harness.c |

Claims: 29 in total, 28 provisional, 1 established; none at tier measured-hardware.
<!-- claims-table-end -->

## [0.10.3]

Prerelease for Linux x86_64. The source archive adds a machine timing regression for the intv-2609-ntsc-family-p1 profile. [nc]

- The regression checks a display-enable write one CPU cycle before, at and one CPU cycle after the first frame boundary. It checks the delivered frame header, blocked writes and the display latch. [nc]
- The test also rejects stalled progress, a missing write, shifted timing and reversed event ordering. [nc]
- The independent decoder comparison is deferred because the reference tool omits selector operands and rejects a reverse branch form. [nc]

## [0.10.2]

Prerelease player preview for Linux x86_64. This patch changes the host/player surface only; the machine core, the input path, the profile, the snapshot schema and the claim ledger are unchanged. The package member list stays eleven files, and no shared object is shipped. [nc]

- The D-pad moves the disc by default, and the left stick is the second 16-way movement input. [nc]
- The first action-set profile ships with a per-content remap, so a player can give one program its own button layout without editing a tracked file. [nc]
- A legacy remap shim is refused or migrated by name, and the card tells the player which file to remove. [nc]
- No EXEC, GROM, commercial cartridge, manual scan or overlay was read, named or copied, and the mapping is a project-authored default, never a hardware claim. [nc]
- No claim is minted or promoted: the ledger stays at `claims=29 provisional=28`, nothing is at measured-hardware, and every statement is given as profile plus evidence tier plus artifact. [nc]
- D10 (physical measurement), D11 (the owner's real EXEC and GROM), D-124 (graphical frontend pause) and C105 (object-field and border origin) keep their standing dispositions. [nc]

## [0.10.1]

Prerelease player preview for Linux x86_64. The guest-visible change is `none`: this patch ships evidence tooling and records and changes no picture, sound, input or save-state behaviour. The published frame stays 159x192, the package member list stays eleven files, and no shared object is shipped. [nc]

- Maintainers: the audio non-silence, press-to-frame and load-every-frame checks now each have a committed must-fail stand-in that the gate refuses by name, so a check that silently proves nothing turns the gate red. [nc]
- Maintainers: the headless capture capability gate proved frame bytes and PCM captured from the shipped module; the capture lane is a dispatch and weekly job, is never required, and is not cited as release evidence. [nc]
- Maintainers: the runner, callback and frontend flicker protocol ships with one deliberately misaligned control; no golden moved and no default was tuned to the observation. [nc]
- Maintainers: the owner-content sweep is a local, `refs/`-only instrument with `evidence: none`; it commits no owner image, digest, title or frame and supports no claim. [nc]
- Maintainers: the maintenance lane is a dispatch and weekly job, is never required, and is not cited as release evidence. [nc]
- No claim is minted or promoted: the ledger stays at `claims=29 provisional=28`, nothing is at measured-hardware, and every statement is given as profile plus evidence tier plus artifact. [nc]
- D10 (physical measurement), D11 (the owner's real EXEC and GROM), D-124 (graphical frontend runs) and C105 (object-field and border origin) stay open. [nc]

## [0.10.0]

Prerelease player preview for Linux x86_64. The published frame is now 159x192: every display row is shown as both of its television lines, one TV line per published row. A half-height (one-line) moving object is drawn on the line it occupies at both parities instead of vanishing on odd lines. Save states made by 0.9.0 and earlier builds are refused, because the profile-parameter digest moved. [nc]

- The published frame is 159x192, one television line per published row, with a slot of 30,560 bytes. The 192 lines are an inference from the printed 96 display rows over 192 active lines; no hardware check and no graphical frontend check was done. [nc]
- A half-height (one-line) moving object is now drawn on the line it occupies at both even and odd parities. Before this release it vanished on odd lines, because only one of its two lines was sampled. [nc]
- Save states made by 0.9.0 and earlier builds are refused because the profile-parameter digest moved. Create new saves with this build. [nc]
- The library package member list is unchanged at eleven files, and no shared object is shipped. The heights are an inference, not a hardware measurement, and object-field and border origin (C105) stays open. [nc]
- Every statement is given as profile plus evidence tier plus artifact; no compatibility label is used. [nc]

## [0.9.0]

Prerelease player preview for Linux x86_64. This release changes when the video chip's interrupt request ends. Some blank frames remain during controller input in at least one title, and their cause is not known. No hardware check and no graphical frontend check was done. Save states made by 0.8.0 and earlier builds are refused. [nc]

- The video chip's interrupt request is now released when the processor accepts it. This removes the periodic blank frames that came from the same request interrupting twice. It does not remove every blank frame: some remain during controller input, and their cause is not known. [nc]
- The release of the request is a default chosen by this project. The hardware behaviour has not been measured. [nc]
- Save states made by 0.8.0 and earlier builds are refused because the saved state gained a field. [nc]

## [0.8.0]

Prerelease player preview for Linux x86_64. This release changes what the libretro module draws, fixes two input defects and the reporting of guest faults, and ships the licence file. The colours are approximations chosen by this project, and the picture defaults below are not verified on hardware. Save states made by 0.7.x builds are refused. [nc]

- The libretro module and the operator PPM export use a project-chosen palette following the colour names in GI's AY-3-8915 table. The values are approximations and are not hardware colours. [nc]
- Areas exposed by the delay registers now take the border colour. This is a chosen default, not verified on hardware. [nc]
- In Foreground/Background mode sprites now use the low six bits of the card number. This follows a community rule and is not verified on hardware. [nc]
- A button no longer stays stuck after a save-state load with nothing held, and a button held across a reset is no longer lost. [nc]
- When the guest faults, the libretro module logs the reason once and keeps delivering one video callback per run. [nc]
- The player archive and the core information file now carry the MIT licence. Earlier published archives lack the LICENSE file. [nc]
- Save states made by 0.7.x builds are refused because a picture default changed the profile parameters. [nc]
- Maintainers can count, per frame, the STIC writes that a closed gate refused (`tools/flicker-probe.sh --counts`, build from source). A nonzero count is a lead, not proof of a dropped write. [nc]

## [0.7.10]

Prerelease player preview for Linux x86_64. The runner-process suite exercises an ordinary libretro cartridge load with an authored EXEC stub present and absent. The missing EXEC returns the documented diagnostic and produces no video. The paired load with the stub installed delivers frames.

## [0.7.9]

Prerelease player preview for Linux x86_64. The runner-process suite checks the documented refusal when an ordinary directory occupies the cartridge path. The test observes both firmware loads, an unattempted cartridge and no guest step. The same scenario with the authored regular cartridge reaches its halt and satisfies its assertions.

## [0.7.8]

Prerelease player preview for Linux x86_64. The runner-process suite now verifies the ordinary libretro load when the frontend declines the system directory request. The source-included adapter returns the named refusal with zero file or video calls through a bounded follow-up run. With a directory available, the same authored cartridge loads and produces frames.

## [0.7.7]

Prerelease player preview for Linux x86_64. The runner process suite now verifies that an unsupported IVSL version reports the exact refusal and leaves the requested video output absent. The supported replay consumes six authored events and writes its requested output. The existing player archive includes the libretro module, its metadata and `ivs_flatwrap`. The library install archive contains eleven paths.

## [0.7.6]

Prerelease player preview for Linux x86_64, a patch release from green `main`. The separate `ivs-<tag>-linux-x86_64-libretro.tar.gz` asset keeps its ten members and its inner `SHA256SUMS` keeps nine lines; the library install archive keeps eleven paths and no shared object. Every change is in the host and verification layer; the only change under `core/` is the version macro. No compatibility claim or evidence tier is added.

### Player

- The module reads two RetroPad ports. RetroPad 1 fills controller word 0 and RetroPad 2 fills controller word 1 with the same mapping; a port set to NONE reads nothing.
- The module hands the frontend 31 control descriptors and two left-stick summaries for each port, and declares four core options: `ivs_start_button`, `ivs_disc_mode`, `ivs_disc_deadzone` and `ivs_dpad_first`. The metadata file states `core_options = "true"`; an unknown option value is named in one warning line and the default applies.
- A generic controls card, written for this project and naming no title, is in the asset README and in `docs/controls.md`.
- The generated remap file uses the key form `input_player1_btn_<joypad-id>` and the helper writes into `config/remaps/ivs/`, keeping a file already there only when it equals the generated table.

### Verification and records

- A local script that would load the staged module in a frontend and compare frame geometry and input response with the runner's own report was not performed for this release: the owner paused real-frontend use while a crash investigation of the frontend is open, and its reopening gate is `control-core-mouse-moved-isolation`. The script is checked against a stub frontend only, no release step launches a frontend, and real-frontend input is not observed. This statement is a project note, not a gate, not a tag precondition and not evidence for any claim.
- One command writes a note of fixed fields to a path the operator names outside the repository: the lane result and its reason, the pinned frontend version, the host class, the module version, the attempt and crash counts and a yes, no or not-observed answer for load, frames, state snapshot, option registration and geometry; input is always not-observed. It refuses a home path, a digest, owner media and any field outside the set by name, and nothing it writes is committed.
- The full gate and the release rehearsal check the planning record at the committed `.planning` revision and refuse a dirty, skewed or absent record by name; the tag job checks a committed attestation of that revision. Each phase record declares its validation and security state in `data/expected/phase-declarations.ids`.
- Stale statements in `docs/libretro.md`, `docs/packaging.md` and `docs/RIGHTS.md` and two pins are corrected.

### Rights

No EXEC, GROM, commercial ROM, manual, overlay or third-party emulator source or binary is included or required. The player needs the owner's own EXEC (`exec.bin`, 8192 bytes) and GROM (`grom.bin`, 2048 bytes) in the frontend's system directory, and the owner's own cartridges wrapped into IVSC v1 containers with the included `ivs_flatwrap`. The module is build-only and is not installed by the library package. The frontend a local lane would use is the operator's own installation; it is neither included nor required.

## [0.7.5]

Patch release from green `main` carrying the three deferred Phase 68 review findings and the D-119 history-pin re-baseline, with no behaviour change. The libretro shipped-byte comment now states what the check proves: tar round-trip fidelity between the archive and the staging tree that produced it, with the extracted-module probe named as the separate check of usability. The rehearsal's `members=` requirement is matched as a whole token, so `members=100` no longer satisfies an expected `10`, and one readiness selftest case covers that boundary (count moved 15 to 16). The unreachable trailing refusal after `provenance_check` is removed, because the library exits by name on every failure path. `data/expected/hygiene-history-pinned.ids` is re-baselined under D-119: 19 dead-ref pairs removed, the two accepted history-message pairs appended, and `scanned-through` moved, proved by one full scan printing `new=0`. The player package (ten members, inner `SHA256SUMS` of nine lines) and the library install archive (eleven paths, no shared object) are unchanged beyond the version; no compatibility claim or evidence tier is added.

### Rights

No EXEC, GROM, commercial ROM, manual, overlay or third-party emulator source or binary is included or required. The player needs the owner's own EXEC (`exec.bin`, 8192 bytes) and GROM (`grom.bin`, 2048 bytes) in the frontend's system directory, and the owner's own cartridges wrapped into IVSC v1 containers with the included `ivs_flatwrap`. The module is build-only and is not installed by the library package.

## [0.7.4]

Prerelease player preview for Linux x86_64. A separate `ivs-<tag>-linux-x86_64-libretro.tar.gz` asset carries the ten-member player package: the build-only libretro module (`ivs_retro_libretro.so`), its matching `.info`, the `ivs_flatwrap` cartridge wrapper, the two remap members (`remap/ivs-core.rmp` and `remap/make-content-remap.sh`), a README with Steam Deck / ES-DE install and launch instructions, `es_systems.xml`, `install.sh`, `SOURCE-REVISION.txt` and the inner `SHA256SUMS`. The library install archive and the installed API are unchanged (eleven paths, no shared object); no compatibility claim or evidence tier is added.

### Rights

No EXEC, GROM, commercial ROM, manual, overlay or third-party emulator source or binary is included or required. The player needs the owner's own EXEC (`exec.bin`, 8192 bytes) and GROM (`grom.bin`, 2048 bytes) in the frontend's system directory, and the owner's own cartridges wrapped into IVSC v1 containers with the included `ivs_flatwrap`. The module is build-only and is not installed by the library package.

## [0.7.3]

Prerelease player preview for Linux x86_64. A separate `ivs-<tag>-linux-x86_64-libretro.tar.gz` asset carries the build-only libretro module (`ivs_retro_libretro.so`), its matching `.info`, the `ivs_flatwrap` cartridge wrapper, a README with Steam Deck / ES-DE install and launch instructions, and the exact source revision. The library install archive and the installed API are unchanged; no compatibility claim or evidence tier is added.

### Rights

No EXEC, GROM, commercial ROM, manual, overlay or third-party emulator source or binary is included or required. The player needs the owner's own EXEC (`exec.bin`, 8192 bytes) and GROM (`grom.bin`, 2048 bytes) in the frontend's system directory, and the owner's own cartridges wrapped into IVSC v1 containers with the included `ivs_flatwrap`. The module is build-only and is not installed by the library package.

## [0.7.1]

Prerelease source update for `intv-2609-ntsc-family-p1`. The source archive carries the project-authored fixture and validation updates from v0.9.0. The installed API and 11-member inventory are unchanged; no compatibility claim or evidence tier is added.

### Rights

No EXEC, GROM, commercial ROM, manual, overlay or third-party emulator source or binary is included or required. The project-authored fixture follows its redistributable manifest.

## [0.7.0]

Prerelease of the core and its static package for
`intv-2609-ntsc-family-p1`. This release carries The Real Executive
milestone.

### Core and tools

- CPU reads of loaded graphics ROM now succeed with the display
  latch clear, including after the graphics-memory window closes.
- The corrected profile has a new IVSN parameter digest. A saved
  state from the earlier profile is refused with a parameter
  mismatch. Create new saves with the corrected build.
- The owner guide now shows the existing build-only flat cartridge
  wrapper. It takes one explicitly addressed segment and a chosen
  byte order.

### Rights

Build the emulator from the source archive. Supply any system images
and cartridge files through the local operator routes. The release
includes project-authored material and the existing claim table.

## [0.6.0]

Pre-release of a deterministic, headless machine core, its installed package, its build-only inspection instrument, its build-only presentation limb and a build-only libretro-shaped frontend module for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program, and a person builds the emulator from the source archive.
This section is the pre-release of the exact commit tagged v0.6.0; the release's own date is on the releases page.

**This one release carries two milestones.** The software version is `0.6.0` because `0.5.0` is the last published one; the two milestones whose work it contains are v0.6.0 "Every Unknown Measured" and v0.7.0 (the frontend milestone), and neither was released on its own. The milestone labels are planning records and are not versions (D-30), so `0.6.0` here is the software version and nothing else.

### What this release adds

- **The last unknown field became a partition, and every measurement has a prediction older than its run.** 48 `unknown-default-chosen` fields each sit in exactly one class - 29 measurable, 13 policy-refused, 6 inert, 0 deferred - and the 29 that were measured were frozen and sha256-pinned before any variant ran, with a falsifier that reports both directions. The milestone's own line is `measured=29 unmeasured=0 differed=0`.
- **A conforming frontend surface, build-only, over an unchanged core.** The libretro-shaped module is a `MODULE` target over the same objects the runner links; its exported names are pinned by the linker in both directions (`exported=25/25 extra=0 missing=0`), its import set is bounded (`allowed=15 outside=0`), its call shape is a case (`61/61`), and all 31 controller bits are mapped (`mapped=31/31`). Nothing under `core/` changed to make room for it.
- **The content envelope embeds no rights-bearing byte and refuses every absence by name.** The cartridge is the content; EXEC and GROM come from the frontend's system directory; six absences are refused by name and each fault case prints the calls it actually interposed (`named=6/6 limbs=7 intercepted=20`), counted per path rather than reported as a total.
- **A fake frontend that links no core.** A dlopen probe drives the real module end to end in three modes - a plain run, a state round trip and a refusal (`libretro-cases=11/11`, `roundtrip=1 determinism=1 cross-build=refused`) - and the metadata file beside the module is parsed and compared against a pin (`keys=17/17 unknown=0`). `docs/libretro.md` says how to build it, copy the metadata beside it and load it.
- **The second frontend was decided, not built.** A bounded read of another project's interface, authorised by a rights row and a source id that are ancestors of the read, found an experimental C source API and no stable binary or plugin ABI, so the adapter is deferred on this project's own stated condition (`frontend-decision=second-adapter-deferred:D13`). No licence text, source excerpt or vendored byte crossed from that project into this one.
- **One procedure is handed over instead of faked.** A real frontend loading the module is recorded as a handoff row with no evidence (`handoffs=10`), and its precondition is a gate check rather than a promise.

### What this release does not claim

No claim is minted: `claims=29 provisional=28`, and none reaches `measured-hardware`, which needs a physical measurement this project has not made. The module is **build-only**: it is not installed, it is not an archive member, and no `.so`, `.dylib` or `.dll` is shipped, so nothing in this archive is a plugin a frontend can be pointed at without building it first. The profile's `unknown-default-chosen` fields are classified and, where measurable, measured - not decided. It contains no EXEC, GROM or commercial cartridge, and it asserts nothing about what any of them would do on this core. [nc]

### Rights

No EXEC, GROM, MTE-201 image, commercial ROM, manual or overlay is included, redistributed or required by any check. The operator's own files stay on the operator's machine, and the instrument's and the limb's outputs are never committed.
iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.

## [0.5.0]

Pre-release of a deterministic, headless machine core, its installed package, its build-only inspection instrument and its build-only presentation limb for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program, and a person builds the emulator from the source archive.
This section is the pre-release of the exact commit tagged v0.5.0; the release's own date is on the releases page.

### What this release adds

- **The closed source ledger, with one disposition per candidate.** Every candidate the source list carried now has a recorded reading disposition in `data/sources/verdict.json`, and the closed list prints its own size: `sources-candidates=9`, `admissible=2`, `classes-covered=5/6`. The sixth class, `trade-press-teardown`, holds no candidate - the negative is bounded to the five populated classes and says so instead of inventing a row to reach six.
- **A bounded final negative that retires six resolvers and closes no discrepancy.** Six source resolvers are retired with one appended dated sentence each and keep their `open` status, so `discrepancies=110`, `pending-resolvers=20` and `open=101` are where they were: a count going down is not evidence, and the gate now refuses a row whose status moved or whose sentence was retracted in place. The exit is `exit B — the list is closed, nothing was decided`, and the milestone mints no claim.
- **A build-only presentation limb, and it is never installed or shipped.** `ivs-present` writes at most two files the operator names, outside the work tree or under the ignored `refs/`; it has no install rule, it is not an archive member, and both absences are gate cases rather than prose (`present-absent` in `pkg-install`, `present-unlisted-member` in `release-assets`). It presents nothing by itself: a picture or a sound written through it is judged by the person who reads those files.
- **A clean-state limb that names its paths instead of walking the tree.** The `hygiene` step counts three named root paths from an inventory file, fires by name on a planted FIFO, and prints its own selftest count; a directory walk over the root would hang on the very defect the limb exists to find. The three inherited root paths this milestone found are removed, and their before-state is on the close record.
- **The container gate restored as a phase exit, with its evidence kept.** The Ubuntu 24.04 container gate ran under one `ivs-` name for its container, image and volume, its log was copied before any other command ran, and the four `-Werror=format-truncation` sites its first run found were bounded by construction rather than silenced by a flag. No `ivs-` container, image or volume remains.

### What this release does not claim

It contains no EXEC, GROM or commercial cartridge, and it asserts nothing about what any of them would do on this core. The display-path field stays `unknown-default-chosen`: the milestone closed the candidate list and decided nothing, so no claim reaches the `measured-hardware` tier, which needs a physical measurement this project has not made. [nc]

### Rights

No EXEC, GROM, MTE-201 image, commercial ROM, manual or overlay is included, redistributed or required by any check. The operator's own files stay on the operator's machine, and the instrument's and the limb's outputs are never committed.
iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.

## [0.4.0]

Pre-release of a deterministic, headless machine core, its installed package and its build-only inspection instrument for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program, and a person builds the emulator from the source archive.
This section is the pre-release of the exact commit tagged v0.4.0; the release's own date is on the releases page.

### What this release adds

- **A cost window that is measured rather than quoted.** The hosted run window is recomputed by arithmetic from the committed run log at each plan's own start commit before anything is priced, and every phase boundary records exactly one checkpoint token. Three `reprice` checkpoints and one `discharged-within-allowance` were recorded this milestone, and no lever was invented to explain a runner event.
- **The write side of the container format, documented.** `docs/formats/ivsc-v1.md` carries the eight typed refusal tokens of the wrap tool, in the append-only inventory's order, and one committed test id guards the join between the tool that writes a container and the shim that consumes it.
- **An inspection instrument, and it is build-only.** `ivs-inspect` offers `trace`, `break`, `dis` and `step` over seams the core already exposed; it is never installed, it is outside the eleven-path prefix, and its output is an operator-local, rights-bearing artifact refused inside the work tree except under `refs/`. Its contract was frozen in `docs/inspection.md` before any code existed, and every later correction is a dated amendment rather than an edit.
- **A reconciled trace, not a second report.** The instrument's cycle-stamped access trace reconciles with the runner's own report: the records are non-empty, their ticks are non-decreasing and not all equal, the last record's tick equals the report's own step end, and all nine digest lines are byte-identical to the same scenario run untraced. Breakpoints are asserted as a hit and a non-hit pair, and disassembly round-trips through the assembler.
- **The four rival display-path rules separated, and the honest exit taken.** Four authored guests, swept as sixteen parameter rows, are diagonal: each moves under its own field and no other. Because a diagonal shows the rules separable while an engine agreeing with its own table is not an oracle, the record takes the second exit - the default is unchanged, the observation is appended, and the rivals are named. The field stays `unknown-default-chosen`.
- **A hardware question written as a packet, not a wish.** The `D10-VID-08` handoff row names the exact trace lines a physical probe must contradict, with its disposition `not-performed` and its evidence `none`. No claim cites it, and no phase of this milestone required it to be answered.
- **The release-decision line, recomputed.** Every clause is re-derived from a freshly built archive rather than quoted from an earlier record.

### What this release does not claim

It contains no EXEC, GROM or commercial cartridge, and it asserts nothing about what any of them would do on this core. The display-path default is unchanged and its field remains `unknown-default-chosen`: the milestone separated the rival rules but did not decide one, and an observation is not a hardware probe. No claim reaches the `measured-hardware` tier, which needs a physical measurement this project has not made. [nc]

### Rights

No EXEC, GROM, MTE-201 image, commercial ROM, manual or overlay is included, redistributed or required by any check. The operator's own files stay on the operator's machine, and the instrument's output is never committed.
iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.
## [0.3.0]

Pre-release of a deterministic, headless machine core and its installed package for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program, and a person builds the emulator from the source archive.
This section is the pre-release of the exact commit tagged v0.3.0; the release's own date is on the releases page.

### What changed since 0.2.0

- **A rights ledger, and a claim ceiling the gate enforces.** `data/rights/` holds one question-shaped row per third-party-content item the milestone touched, each with a disposition of `cleared`, `refused` or `owner-local-only`; a `cleared` row must cite a resolvable `SRC-` id, and a row missing its disposition, its source or its "what was taken" cell is refused by name. A refused item's spellings are refused inside `core/src`, `runner/`, `tools/` and the seven operator pages, with four pre-existing hits pinned by a `(token, path)` pair and a stale pin treated as a failure. Independently, an `established` claim must now be a `source-expectation` claim resting on a `tier1-primary-doc` dependency, checked mechanically rather than quoted.
- **The ten previously-unregistered must-fail mechanisms now have registry rows** over selftests that already existed, with **zero new faults**: six `control` rows over existing control directories, four `mutant` rows over a new runner-selftest inventory, and the baseline re-derived in the same commit.
- **A cartridge route for the operator's own content.** `tools/flatwrap` wraps a flat cartridge image of the operator's own, at an address the operator states, into this project's container. It is build-only, it parses no other tool's format, it auto-detects nothing, and it refuses eight malformed inputs by typed token with a boundary positive beside each. Its output is derived material: never committed, never a golden, never a fixture, and never created by CI. The owner-local route gained a cartridge role, with every derived-output refusal extended to it.
- **The first real-content blocker, fixed rather than recorded.** A run with the owner's own images showed that accepting an interrupt did not clear the CPU's interrupt enable, so the EXEC re-entered its handler on every instruction boundary and died at `$FFFF`. The default is now resolved from that observation, a project-authored test pins **both** settings, and the profile parameter digest, every snapshot literal and every dependent expectation moved in the same commit. The field stays tagged `unknown-default-chosen`: an observation is not a hardware probe and mints no claim.
- **A build-only host, and the harness that proves it.** One shared object lives outside the core and outside the installed package, exporting exactly nine libretro-shaped entry points and nothing else, with the export surface enforced by the linker on both platforms. A headless fake frontend loads it, drives a project cartridge, and reproduces the runner's nine digest lines byte for byte; the equality is guarded three ways, including a stub that prints the golden with no frame and a mutant with the input poll dropped. No libretro header is vendored and the host holds no palette of its own.
- **The owner route, documented and rehearsed.** One route from the source archive to a project-cartridge golden, in three commands, with the transcript recorded. The questions only the owner can answer are handoff rows, not criteria.
- **The concurrency lever, once, cost only.** Two independent gate steps now overlap: wall time falls, the summary token line is byte-identical, and the evidence does not move.

### What a release contains

- The source archive of the tested commit.
- The install archive: eleven files, namely the static library `libivs_core.a`, the five public headers, the CMake package files and the licence. The archive name states the operating system and architecture it was built on. **No shared object, no host shim and no content is in it or beside it.**
- `SHA256SUMS`, the SHA-256 of both archives.

### What this release does not claim

It contains no EXEC, GROM or commercial cartridge, and it asserts nothing about what any of them would do on this core. That question is the owner's own run, recorded as a handoff row with no evidence and cited by no claim. No claim reaches the `measured-hardware` tier, which needs a physical measurement this project has not made. [nc]

### Rights

No EXEC, GROM, MTE-201 image, commercial ROM, manual or overlay is included, redistributed or required by any check. The operator's own files stay on the operator's machine.
iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.

| Claim | Tier | Standing | Artifact |
|---|---|---|---|
| CL-0001 | source-expectation | provisional | docs/cp1610/reference-notes.md |
| CL-0002 | source-expectation | established | data/profiles/intv-2609-ntsc-family-p1.json |
| CL-0003 | source-expectation | provisional | data/profiles/intv-2609-ntsc-family-p1.json |
| CL-0004 | source-expectation | provisional | docs/cp1610/reference-notes.md |
| CL-0005 | source-expectation | provisional | data/cp1610/opcode-families.json |
| CL-0006 | source-expectation | provisional | data/memmap/intv-2609-ntsc-family-p1.literal.txt |
| CL-0007 | source-expectation | provisional | docs/formats/ivsc-v1.md |
| CL-0008 | original-diagnostic | provisional | fixtures/FX-diag-cpu-1/diag-cpu-1.listing.txt |
| CL-0009 | source-expectation | provisional | data/input/intv-2609-ntsc-family-p1.literal.txt |
| CL-0010 | source-expectation | provisional | data/input/intv-2609-ntsc-family-p1.literal.txt |
| CL-0011 | deterministic-repeatability | provisional | docs/input/controller-notes.md |
| CL-0012 | source-expectation | provisional | data/psg/rules.json |
| CL-0013 | deterministic-repeatability | provisional | docs/psg/reference-notes.md |
| CL-0014 | original-diagnostic | provisional | fixtures/FX-diag-ctrl-psg-1/diag-ctrl-psg-1.listing.txt |
| CL-0015 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0016 | source-expectation | provisional | data/stic/intv-2609-ntsc-family-p1.regmap.literal.txt |
| CL-0017 | deterministic-repeatability | provisional | docs/stic/timing-notes.md |
| CL-0018 | source-expectation | provisional | data/video/geometry.literal.txt |
| CL-0019 | source-expectation | provisional | docs/video/frame-derivations.md |
| CL-0020 | original-diagnostic | provisional | fixtures/FX-diag-stic-1/diag-stic-1.listing.txt |
| CL-0021 | deterministic-repeatability | provisional | docs/stic/reference-notes.md |
| CL-0022 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0023 | playable-guest-progress | provisional | data/golden/demo-lamp-tone-pass.expect |
| CL-0024 | installed-host-behavior | provisional | tests/installed-consumer/main.c |
| CL-0025 | source-expectation | provisional | tests/video/video_mob.c |
| CL-0026 | source-expectation | provisional | tests/video/video_collision.c |
| CL-0027 | original-diagnostic | provisional | fixtures/FX-diag-stic-2/diag-stic-2.listing.txt |
| CL-0028 | deterministic-repeatability | provisional | tests/state/state_cut.c |
| CL-0029 | deterministic-repeatability | provisional | tests/host/ivs_host_harness.c |

Claims: 29 in total, 28 provisional, 1 established; none at tier measured-hardware.

Claims: 29 in total, 28 provisional, 1 established; none at tier measured-hardware.

## [0.2.0]

Pre-release of a deterministic, headless machine core and its installed package for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program, and a person builds the emulator from the source archive.
This section is the pre-release of the exact commit tagged v0.2.0; the release's own date is on the releases page.

### What changed since 0.1.0

- **Registered evidence.** Seventeen requirements whose named faults already executed in every gate (FND-01..07, CPU-01..05, MEM-01..05) now have a registered cannot-pass-vacuously mechanism: `data/expected/important-gates.ids` grew to 337 non-comment rows naming 110 gates, with no new test id, control or fault. The must-be-covered set is derived from the requirement records and a two-directional exclusion ledger accompanies it, so deleting a registry line is a failure rather than a silent loss of coverage.
- **Gate cost, settled before the gate grew.** Lever (3) and trims (a), (c) and (d) landed in cost-only commits, a hosted row was recorded after them, and trim (b) was declined by measurement. The preflight partition takes local time-to-first-signal from 79 s to 31 s with byte-identical normalised output. The gate is 38 steps, before and after.
- **The documented person route.** `docs/running.md` names three commands and the exact expected stdout tail, measured in a clean extraction of the source archive; `tools/release-rehearse.sh --source-route` unpacks that archive, builds cold, executes `demo-lamp-tone-pass` and compares 124 of 124 golden lines.
- **Presentation policy.** `docs/presentation.md` freezes six clauses that keep colour, scaling and aspect out of the core and out of every claim; the refusal that enforces the load-bearing clause is the existing `core-symbols` rule.
- **Input record and replay.** IVSL v1 (`docs/formats/ivsl-v1.md`) is a new format: an ASCII, input-only log of the events a run applied, with no field able to hold a content digest, an image name, a length, a frame byte, an audio byte or a path. Two new runner options write and apply it. A replay of a recorded log reproduces the recorded report's nine digest lines and its applied-event chain, with the liveness guards and the two named faults that make a vacuous match impossible.
- **Handoff ledger.** `data/expected/handoffs.ids` records every human-only item with `evidence: none`, and a claim can no longer cite a handoff artifact.
- **Dropped, not delivered.** The `.bin`/`.cfg` importer and the bank-mode model (FMT-01, FMT-04) were dropped at a written entry gate before any third-party file was read: the only description of the `.cfg` container the project could find is a GPL implementation, which this project's research rules exclude. Both requirements are recorded `Deferred` with their reversal conditions.

### What a release contains

- The source archive of the tested commit.
- The install archive: eleven files, namely the static library `libivs_core.a`, the five public headers, the CMake package files and the licence. The archive name states the operating system and architecture it was built on.
- `SHA256SUMS`, the SHA-256 of both archives.

### Format and API versions

- The API version is 0.2.0, the version macros of `ivs.h`; the installed package reports the same version. The minor bump is the new format and the two new runner options; no API call changed or was removed.
- The formats are the cartridge container IVSC v1, the snapshot container IVSN v1 with schema version 1, the video slot format INDEX8_FRAMES_V1 with its 32-byte slot header, and the new input log IVSL v1.
- The state digest composite is version 3.

### How to check a download

- Compare the SHA-256 of each archive with the lines of `SHA256SUMS`.
- Unpack the install archive and configure a host project with `find_package(ivs 0.2 CONFIG REQUIRED)` and `CMAKE_PREFIX_PATH` set to the unpacked directory.
- `docs/running.md` is the route from the source archive to a completed original program, and `docs/packaging.md` lists the installed files.

### What a release does not contain

- No EXEC, GROM, ROM, manual or overlay of any kind, and none was used by any check.
- No runner, assembler or pack tool. A reader builds those from the source archive.
- No cartridge of any third-party program, and no way to load one: the core accepts the project's own IVSC v1 container, and the `.bin`/`.cfg` importer is deferred.
- No binary for any system other than the one named in the install archive.

### Not qualified

- No measured-hardware claim: nothing was measured on a console (D10 not performed).
- No run with a real EXEC or GROM image: no owner-supplied system image was used (D11 not performed).
- No person has looked at a frame or listened to the sound.
- The controller, STIC and PSG rules rest on community sources (tier 4) or on inference.

### Name and rights

iamverysmartvision is a working name and has not been cleared as a trademark.

iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.

The claim table below is rendered from `data/claims.json`; a claim stands as provisional unless the table says established.

The claim table is in the `[0.3.0]` section above, rendered from `data/claims.json`; one marker pair in this file, as the release-assets check requires.

## [0.1.0]

Pre-release of a deterministic, headless machine core and its installed package for the profile `intv-2609-ntsc-family-p1`; nothing downloadable executes a program.
This section is the pre-release of the exact commit tagged v0.1.0; the release's own date is on the releases page.

### What a release contains

- The source archive of the tested commit.
- The install archive: eleven files, namely the static library `libivs_core.a`, the five public headers, the CMake package files and the licence. The archive name states the operating system and architecture it was built on.
- `SHA256SUMS`, the SHA-256 of both archives.

### Format and API versions

- The API version is 0.1.0, the version macros of `ivs.h`; the installed package reports the same version.
- The formats are the snapshot container IVSN v1 with schema version 1, the cartridge container IVSC v1 and the video slot format INDEX8_FRAMES_V1 with its 32-byte slot header.
- The state digest composite is version 3.

### How to check a download

- Compare the SHA-256 of each archive with the lines of `SHA256SUMS`.
- Unpack the install archive and configure a host project with `find_package(ivs 0.1 CONFIG REQUIRED)` and `CMAKE_PREFIX_PATH` set to the unpacked directory.
- `docs/packaging.md` lists the installed files and describes the installed consumer that the release job builds against the very archive it ships.

### What a release does not contain

- No EXEC, GROM, ROM, manual or overlay of any kind, and none was used by any check.
- No runner, assembler or pack tool. A reader builds those from the source archive.
- No binary for any system other than the one named in the install archive.

### Not qualified

- No measured-hardware claim: nothing was measured on a console (D10 not performed).
- No run with a real EXEC or GROM image: no owner-supplied system image was used (D11 not performed).
- No person has looked at a frame or listened to the sound.
- The controller, STIC and PSG rules rest on community sources (tier 4) or on inference.

### Name and rights

iamverysmartvision is a working name and has not been cleared as a trademark.

iamverysmartvision is not affiliated with or endorsed by Mattel, Intellivision Entertainment, Atari or any other rights holder.
"Intellivision" and related names are trademarks of their respective owners.

The claim table below is rendered from `data/claims.json`; a claim stands as provisional unless the table says established.

The claim table of this release was rendered from `data/claims.json` when the release was cut.
The current table is in the `[0.2.0]` section, which is the release body of that release; the ledger itself is `data/claims.json`.
