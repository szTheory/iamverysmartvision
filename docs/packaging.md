# The installed package (`ivs::core`)

The machine core installs as a static CMake package named `ivs` with one imported target, `ivs::core` (PKG-01, D-33).
A host builds against the installed headers and archive alone; it needs neither this repository nor its build tree.
The gate step `pkg-install` installs the package, moves it, builds an independent consumer project against the moved copy and compares that consumer's output with the headless runner's golden for the same scenario (plans 04-22 and 04-23).

## Install

Build the `release` preset, then install that tree to a prefix of your choice:

```
cmake --preset release
cmake --build --preset release
cmake --install build/release --prefix <dir>
```

Install from the `release` tree only.
A sanitized tree (the `dev` preset, `IVS_SAN`) refuses to install, because its archive would need the sanitizer runtimes at the consumer's link (D-34).

## Installed layout

The prefix holds exactly these eleven files, five headers, the static library, four CMake package files and the licence (the list is pinned by `data/expected/pkg-install-files.ids`):

| Path | Content |
|---|---|
| `include/ivs/ivs.h` | the umbrella header a host includes; the API version macros |
| `include/ivs/ivs_machine.h` | sizing, create, destroy, info, load, unload, reset, state digest |
| `include/ivs/ivs_run.h` | bounded run, input events, CPU state, peek |
| `include/ivs/ivs_state.h` | snapshot size, save, restore and the instance-free describe, the snapshot report layout |
| `include/ivs/ivs_status.h` | status codes, `IVS_API` |
| `lib/libivs_core.a` | the static library |
| `lib/cmake/ivs/ivsConfig.cmake` | the package config (hand-written, no paths) |
| `lib/cmake/ivs/ivsConfigVersion.cmake` | the version rule below |
| `lib/cmake/ivs/ivsTargets.cmake`, `ivsTargets-release.cmake` | the exported target |
| `share/doc/ivs/LICENSE` | the licence |

Nothing else is installed: no internal header, no runner, no image, no `pkg-config` file and no package registry entry.
The development tools `ivs_pack` (tools/pack), `ivs_asm` (tools/asm, the project mini-assembler, D-17), `ivs_flatwrap` (tools/flatwrap, the wrap tool of D-47, which writes the container the core already parses from bytes the operator states) and `ivs-inspect` (tools/inspect, the inspection tool of TOOL-02, whose report and access records are written only under a path the operator names) have no library install rule and live outside the core. The separate player archive includes the built `ivs_flatwrap`.
The host shim in `host/` is build-only in the same sense (plan 15-01, plan 15-02, D-48, D-49): one shared object built over the unchanged static core, with no install rule and never installed, and not an install-archive member: the library release ships the static package and the source archive, which carries the source of the build-only tools and of the build-only host shim; no shared object and no built host shim are in the install archive. Since v0.7.2 the libretro module is published as a separate player asset (see below). The subset it declares is *libretro-shaped* — the project authored it and nothing was vendored for it — and it offers no compatibility toward that project's frontend ABI. The eleven paths above are the whole installed package; a file of the kind `tools/check/binary-ext.txt` names is refused by name in the tree, in an archive and in a copy of the installed prefix.
The exported include directory is `${_IMPORT_PREFIX}/include`, computed from where the config file lies, so the prefix can be moved after installation.

## Consume

```
cmake_minimum_required(VERSION 3.25)
project(my_host LANGUAGES C)
find_package(ivs 0.6 CONFIG REQUIRED)
add_executable(my_host main.c)
target_link_libraries(my_host PRIVATE ivs::core)
```

Configure with `-DCMAKE_PREFIX_PATH=<dir>`.
Include `<ivs/ivs.h>`; it brings in the other four headers.
`tests/installed-consumer/` is a complete example: it sizes and creates an instance in storage it owns, loads the boot stub, a zero GROM and the diagnostic cartridge from files named on its command line, shows two refusals, resets, makes two bounded run calls with two input events and prints the per-domain digests; since plan 05-11 it takes a third image, the second diagnostic, and replays its seven controller events through the same headers with audio and write-log buffers sized from `ivs_info`, printing the peeked `$01FE` after the first event and `ctrl.digest.<domain>` lines; since plan 06-13 it takes a fourth image, the third diagnostic, and replays it with video, audio and write-log buffers sized from `ivs_info` (the video buffer includes `video_slack_frames`), checks the first frame slot (header, hand-derived pixels, two rectangles, byte count, index and tick order), repeats the run with `IVS_RUN_F_STOP_ON_FRAME` on a fresh instance and prints `stic.`-prefixed lines and `stic.digest.<domain>` lines; since plan 07-09 it takes a fifth and a sixth image, the project boot stub contract 2 and the original program "Lamp Tone" (six images in all), and replays the pass scenario of that program the way a host would (see the fourth replay below); since plan 08-16 the same six images feed a fifth replay of the snapshot calls (see the fifth replay below). It contains no SHA-256 code and no content bytes: every image is a file named on its command line.

### The fourth replay (plan 07-09)

The fourth replay loads the stub-2 image as the EXEC role, the zero GROM and the program as the cartridge through the installed headers, applies the six controller events of `data/scenarios/demo-lamp-tone-pass.ivss` (both controller words each) over four run-to steps that never stop at a halt, peeks the guest words `02F0` to `02F5` at each stop, and prints `scn.`-prefixed lines and one `scn.digest.<domain>` line for each of the nine domains (all observed: video, audio, input and the write log included). Every buffer is sized from `ivs_info`, the video buffer with `video_slack_frames`.
Besides the digests it checks, with code that shares nothing with the runner, figures taken from `docs/video/demo-lamp-tone-1-derivation.md`: the 13 delivered slot headers, the six lamp pictures read from the index planes, a region diff over the seven declared frame pairs of `data/expected/video-frame-pairs.ids` (the positions that differ outside each declared rectangle must be 0, inside it the declared count), the 4-byte audio samples (silence before the first gate write, level C 15 with A and B 0 inside the gate windows) and the 16-byte write-log records (the register, value and frame of all 30 writes).
A second pass on a fresh instance is a host-style frame loop: it calls the run function with `IVS_RUN_F_STOP_ON_FRAME`, one video slot of capacity per call, resubmits the unconsumed suffix of the events on each call, and must end with the same delivered streams and the same digests as the single run (`scn.frame-stop equal=yes`).

### The fifth replay (plan 08-16, D-18)

The fifth replay takes a snapshot of the same program through the public calls of the installed `ivs/ivs_state.h` and nothing else (no new command-line argument, no file, no path, no timing).
Machine A replays the first two run-to steps of the fourth replay and then a further run to a tick in the middle of a frame (a constant derived by arithmetic from the frame length and the event ticks, and checked against the machine: frame 7, 31,880 ticks in, three events applied), and `ivs_machine_snapshot_size` and `ivs_machine_snapshot_save` write its snapshot into a buffer of exactly the reported size.
`ivs_snapshot_describe` reads the same bytes without an instance, and the profile id, the total and the three image slots it reports equal the machine's.
Machine B (the same three images, powered) is dirtied by an idle run to another tick, so the target of the restore is poisoned through the public API only; it refuses a copy of the snapshot with one byte flipped (the trailer, with the nine digests of B unchanged), restores the real snapshot with `ivs_machine_snapshot_restore`, and then has the same nine digests and the same CPU and STIC reports as A, and a save of B is the snapshot.
B goes on through the last two steps with the events resubmitted from the applied count that A's run calls reported (the instance keeps the count in its state but has no call that reports it, so a host keeps it next to the snapshot).
The streams that the two legs delivered, concatenated, pass the checks of the fourth replay, the nine final digests are those of the straight run, and its `snap.digest.<domain>` lines and observed domains (every domain observed) equal those of `data/golden/demo-lamp-tone-pass.digests` through the same comparison as the `scn.` lines; a second instance repeats it (`snap.second-instance equal=yes`).
That agreement is agreement of one core with itself: it shows repeatability of one build and one profile, not accuracy, and not that a snapshot is portable to another build [nc].

Static only (D-35): the package has no shared library, and `IVS_API` expands to nothing.
A shared build would export no symbol until `IVS_API` is defined (visibility or `dllexport`) before any `ivs/` header is included; that is a later decision, not a build switch.

## Version rule

Three separate numbers exist, and none stands for another (D-30):

- The software version is the `IVS_API_VERSION_MAJOR`, `_MINOR` and `_PATCH` macros of `ivs.h` (0.10.4 today). The root `CMakeLists.txt` parses them before `project()` (D-34), so this is the one place the software version is written.
- The installed package version is the `PACKAGE_VERSION` of the installed `lib/cmake/ivs/ivsConfigVersion.cmake`. It is `ivs_VERSION` as a consumer sees it, and it equals the software version because the root `CMakeLists.txt` hands the parsed macros to `project()`.
- The GSD milestone label and the data-format versions (the container, frame header and scenario grammar numbers) are other numbers. They move by their own rules and never name a tag or a release.

The config version file uses `SameMinorVersion`: `find_package(ivs 0.10)` accepts the 0.10.x line and refuses other minor lines.
Before 1.0 a minor step may change the API; struct sizes and the append-only status and reason numbers let additions land without a break.

Three values must agree, and the consumer prints all three on its `version` line:

- `ivs_VERSION`, the version the package config reports to CMake;
- `IVS_API_VERSION`, the packed version of the headers the host compiled against (`major << 16 | minor << 8 | patch`);
- `ivs_api_version()`, the packed version the archive was built with.

A host that compares `ivs_api_version()` with `IVS_API_VERSION` at start-up detects a header and library mismatch.

### The release check

A release tag has exactly the form `v<digits>.<digits>.<digits>` (`v0.4.0`; `v1.0`, `vfoo` and `1.0.0` are refused).
`tools/release.sh` calls `sh tools/check/release-assets.sh version <tag> core/include/ivs/ivs.h <staged prefix>/lib/cmake/ivs/ivsConfigVersion.cmake` on the staged install, before the install archive is written.
The tag, the header macros and the installed package version must be equal; a skew or an ill-formed tag stops the script with the finding printed (`release-version-skew`, `release-version-tag-form`).
When no tag is given the script derives it from the header macros, so a dry run of a clean tree always agrees.
The gate step `release-assets` keeps this check alive: its in-step selftest feeds the library a skewed tag, an ill-formed tag and an agreeing triple on synthetic inputs and requires two refusals and one acceptance.

A second release-only check concerns the notes: `sh tools/check/release-assets.sh changelog <version> CHANGELOG.md` requires a section headed `## [<version>]`, and `tools/release.sh --release` (implied by `--publish`) halts first, before the gate or any asset, when the section is absent.
A plain dry run and the gate do not need the section.

Before either of those, the release establishes provenance. `tools/release.sh --release` sources `tools/release-provenance.sh`, fetches `origin/main` with a forced update of `refs/remotes/origin/main`, and requires the candidate commit to be an ancestor of the fetched commit. A candidate that is not an ancestor is refused by name (`release-provenance-off-main`, exit 2); a failed or unreadable fetch is `release-provenance-main-unreadable` and is never treated as success. The check is per candidate tag, so no tag is special-cased. The asset's `SOURCE-REVISION.txt` gains `main_tip=` and `provenance=ancestor-of-main` only after the check succeeds; a plain dry run writes `provenance=not-checked` and no `main_tip=` line, so packaging on a branch still works locally.

### Release workflow

- A push of a tag with the strict form above starts `.github/workflows/release.yml`; nothing else does, and a milestone label such as v1.0 does not match its trigger.
- The release job checks out the full history (`fetch-depth: 0`), not the default shallow clone, so the provenance ancestry read sees `origin/main`'s history. The `origin/main` fetch itself stays inside `tools/release.sh` (through `tools/release-provenance.sh`), so the ci-parity allowlist of the workflow's two `run:` lines is unchanged.
- Before the release job, the workflow calls `.github/workflows/platforms.yml` (macOS: the public gate; Linux is covered by the release job's own gate run). The release job declares `needs: platforms` and no job may say `if:`, so a failed or skipped macOS job means nothing is created. ci-parity holds this.
- Windows is not required for a release: there is no Windows build yet, and a release has not been checked on Windows. `.github/workflows/windows.yml` (MSVC build, tests and installed consumer) runs only by manual dispatch (`gh workflow run windows.yml --ref main`) and blocks nothing. [nc]
- Release tags are immutable, so run the macOS job on the candidate commit before tagging: `gh workflow run platforms.yml --ref main` while the candidate is the tip of `main` (otherwise push a temporary branch at that commit and pass it as `--ref`), and check that the run's head commit is the candidate.
- Publishing the draft is a manual act outside the workflow, so `needs:` does not guard that step. The draft exists only after the macOS job passed; a release created by hand is not covered.
- The release job calls `sh tools/release.sh --publish`. The script performs the gate, builds the source archive of the tested commit and the install archive, checks the members of both archives, writes `SHA256SUMS` and builds the installed consumer against the very install archive that ships, comparing its output with `data/expected/pkg-consumer.golden`.
- The member check (`tools/check/release-assets.sh source|install`) judges the members of an archive and never its outer file name: the source members must equal the tracked file list, the install members must equal `data/expected/pkg-install-files.ids`, and no member may have an extension on `tools/check/binary-ext.txt`.
- Only after every check does the script create the release, as a draft pre-release with the three archives and `SHA256SUMS`. A person reads the draft and publishes it; nothing is published from this repository outside GitHub Actions, and `--publish` is refused anywhere else (exit 2).
- `sh tools/release.sh` without `--publish` is a dry run that never calls the GitHub CLI and leaves the four assets under `build/release-assets`.
- `sh tools/release-rehearse.sh` rehearses the job locally, again without the GitHub CLI: it repeats the dry run, requires the two source archives to be byte-equal, reports whether the two install archives are equal, and tries the tag glob of the workflow on sample tags. With `--source-route` it also rehearses the source route, which is what makes the document above checkable rather than merely correct: the source archive a release carries is extracted into a clean directory, configured and built cold with the release preset, the demo scenario is run against the images that build produced, and its report is compared with the committed golden. The mode is release-time only; it adds no gate step and no control, and it writes nothing into the repository. `sh tools/release-readiness.sh` prints the computable sections of the milestone close record (identity, the claim table rendered from `data/claims.json`, the rights and package audit, hygiene); it only reads the repository.

## Release content (D-33)

This is the statement for the release notes. It describes what a release contains; it makes no claim of its own.

- A release carries five things: the source archive of the tested commit, the install archive (the eleven files of the pinned list above, from the release preset only), the libretro player archive (ten members: the module, its `.info`, `ivs_flatwrap`, the `es_systems.xml` custom-system fragment, the `install.sh` installer, a README, the source revision, the two remap members and the inner `SHA256SUMS`), the checksum file `SHA256SUMS` and the release notes, which are the matching section of `CHANGELOG.md` verbatim. The source archive carries the public source tree. The release attestation identifies the private planning commit, whose files stay in its submodule.
- It is created as a draft pre-release by `.github/workflows/release.yml`, a workflow that fires only on a strict version tag (see Release workflow), and the installed consumer is built against the very install archive that ships before the draft is created. A pre-release is a release of an exact tested commit that makes no promise of stability.
- The installed headers include `ivs/ivs_state.h` (plans 08-11 to 08-13): the snapshot size, save and restore calls, the instance-free describe call and the layout of the snapshot report. A snapshot is exact-build state of one profile written into a buffer the host owns; it never carries an image byte, it is not an archival format and it says nothing about hardware. The container is specified in `docs/formats/ivsn-v1.md`.
- The first original program, `ivs-demo-lamp-tone-1`, ships only as tracked source (`fixtures/FX-demo-lamp-tone-1/lamp-tone.asm` and its generated listing, MIT licence, manifest `redistributable: yes`). No program image is committed or released.
- Build the runner, `ivs_pack`, `ivs_asm` and `ivs-inspect` from the source archive. Build `ivs_flatwrap` from that archive or use the binary in the player archive.
- No shared object is in the library install archive or the source archive: the library release ships the static package and the source archive, which carries the source of the build-only tools and of the build-only host shim. The build-only object of `host/` has no install rule, so it is not one of the eleven install-archive members, and the install member check refuses any archive member whose extension is on `tools/check/binary-ext.txt` (`so`, `dylib`, `dll`, `bundle`) whatever the list names. Since v0.7.2 the same object is published in the separate libretro player archive, whose member list is checked by `tools/release.sh` against its own expected list. The release-decision line the milestone close carries is in `.planning/ops/RELEASE-OPS.md` section (i).
- A release carries no trace or disassembly output, and no path of one: the inspection instrument (`docs/inspection.md`) is build-only and never installed, its output is refused inside the work tree except under the ignored `refs/`, `refs/` is not a member of either archive, the `ivst` extension is binary by name in `tools/check/binary-ext.txt` so a tracked trace is refused in the tree, in an archive and in a copy of the installed prefix, and nothing the instrument writes is ever committed.
- No EXEC, GROM or commercial content is in a release, and none was used by any check. The owner-local route for user-supplied images (`docs/owner-images.md`) is not part of a release and has not been performed (D11).
- Claims in the notes are stated as profile, evidence tier and artifact: the program is playable guest progress, for this original program only [claim:CL-0023], and its installed-package replay is [claim:CL-0024]. The other replays of the installed consumer are [claim:CL-0015] and [claim:CL-0022], and the snapshot behaviour of one build and one profile is repeatability only [claim:CL-0028], held by the core's own state suite and not by the consumer's fifth replay. Each of these claims is provisional.

The commands that build the emulator from the source archive and take the demo program to its expected output are in `docs/running.md`. This statement is about what a release contains, not about how to build from it.

## What the gate step checks

`pkg-install` (in `tools/check/steps/pkg-install.sh`) installs `build/release` into a temporary prefix, moves the prefix into a path that contains a space and deletes the original, then:

1. the moved prefix equals the pinned file list, its headers equal `core/include/ivs`, its archive equals the build tree's archive, and no installed file contains a repository path;
2. every `IVS_API` name of the installed headers is defined in the archive, the set equals the call list of `data/api/api-effects.json`, and every external definition starts with `ivs_`; each installed header compiles alone as C17 and as C++17;
3. the consumer in `tests/installed-consumer/` is copied outside the repository and configured with only the moved prefix (package registries off, path variables unset), built with strict C17 flags (`-Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror`, with the package headers not treated as system headers) and run on `build/release/images/boot-stub.exec`, `diag-cpu-1.ivsc`, `diag-ctrl-psg-1.ivsc`, `diag-stic-1.ivsc`, `boot-stub-2.exec` and `lamp-tone.ivsc`;
4. its output equals `data/expected/pkg-consumer.golden` (a regression pin; the emulator is the oracle), and its `digest.<domain>` lines equal those of `data/golden/diag-input-pass.digests`, which the headless runner produced for the same scenario through the build tree; its `stic.digest.<domain>` lines and observed domains (video and audio observed, the write log and the input not) equal those of `data/golden/diag-stic-fgbg-pass.digests` in the same way [claim:CL-0022]; its `scn.digest.<domain>` lines and observed domains (every domain observed) equal those of `data/golden/demo-lamp-tone-pass.digests` in the same way [claim:CL-0024], and so do its `snap.digest.<domain>` lines (the fifth replay, plan 08-16); its `ctrl.digest.<domain>` lines and observed domains (audio and the write log included) equal those of `data/golden/diag-ctrl-psg-pass.digests` in the same way [claim:CL-0015];
5. the consumer's build records show where its inputs came from: `ninja -t deps` lists `ivs.h`, `ivs_machine.h`, `ivs_run.h`, `ivs_state.h` and `ivs_status.h` under the moved prefix and nothing under the repository; the link line names `<prefix>/lib/libivs_core.a` and no other copy of the library; `ivs_DIR` lies under the moved prefix; the `ivs_*` names the consumer object references equal `data/expected/pkg-consumer-calls.ids`;
6. a small C++17 program (`tests/installed-consumer/main.cpp`) compiles and links directly against the installed headers and archive, so a missing `extern "C"` would show at link time (a visible skip without a C++ compiler);
7. nineteen in-step selftests (`data/expected/pkg-selftests.ids`) mutate copies and require each check to fail for its intended reason, among them a consumer build that adds the repository's `core/src` include directory (the dependency check must report `pkg-leak`) and a consumer output with one digest nibble changed (`pkg-golden-diff`); three more concern the second replay: a changed `ctrl.digest` nibble, a dropped `ctrl.digest.psglog` line (`pkg-runner-golden-diff`) and a changed peeked `$01FE` (`pkg-golden-diff`); two more concern the third replay: a dropped `stic.digest.video` line (the observed domains differ) and a changed `stic.digest` nibble (`pkg-runner-golden-diff`); two more concern the fourth replay: a dropped `scn.digest.audio` line (the observed domains differ) and a changed `scn.digest.video` nibble (`pkg-runner-golden-diff`); two more concern the fifth replay: a dropped `snap.digest.audio` line (the observed domains differ) and a changed `snap.digest.video` nibble (`pkg-runner-golden-diff`).

Only the consumer's stdout is kept, as `build/gate/pkg-consumer.txt`; everything else lives in a temporary directory outside the repository and is removed when the step ends.

## What the gate step does not prove

- Independence of the build graph and of paths, not of the toolchain or the author: the consumer is compiled by the same compiler, on the same machine and from the same hands as the package.
  A package built on one host and consumed on another is not exercised: the release job builds its consumer against the install archive on the same host that built the archive (see Release workflow).
- Agreement of two paths through the same core, not correctness: the consumer and the runner compute the same digests through the same library, so a core defect would appear in both.
  The digests are self-recorded repeatability values; independent expected values live in the scenario assertions and the CPU vectors.
- The figures that the fourth replay checks beyond the digests (region diff, lamp pictures, audio levels, write-log records) are a hand derivation written by the author of the program and of the core; agreement shows that the program does what its specification says, not what a console does.
- The fifth replay exercises the snapshot calls of one build in one process: a snapshot written by another build, another profile or another version of the format is not tried here (the corruption and fuzz suites of the core try hostile bytes, and the format is exact-build state by its specification).
- Static linking only: no shared library is built or tested.
- The CMake floor: 3.25 is the declared minimum of the project, its presets and the consumer, but only 3.28.3 (the hosted Ubuntu image) and 4.4.3 (the local machine) are exercised (D-35).
- Platforms: the consumer is built on macOS with Apple clang and on Ubuntu with GCC, both 64-bit; the frozen size of the run request (64 bytes) holds only where pointers are 64 bits wide, and the consumer prints a visible skip for that size elsewhere.

## Appended amendment A-24-04 (Phase 24, 2026-11-28): the version figure, and the limb this page does not name

**What moved.** The `## Version rule` section above said the software version is `0.4.0 today`. Plan 24-03 moved
`IVS_API_VERSION_MINOR` from `4u` to `5u` under D-30's minor-bump rule, because Phase 23 shipped a new
build-only target, so the figure is now `0.5.0` and the sentence above says so. The rule it illustrates did not
move: the macros in `ivs.h` are still the one place the software version is written, and the root
`CMakeLists.txt` still derives the project and package versions from them, so the package version and the
header version agree without a second edit.

**What a bump touches here.** Three committed files move with the macro and this page is not one of them beyond
its figure: `core/include/ivs/ivs.h` (the macro), `tests/machine/machine_create.c` (the assertion that pins it,
which would otherwise turn the suite red) and `data/expected/pkg-consumer.golden` (the consumer's own
`version package=0.5.0 header=0.5.0 api=0x000500 library=0x000500 tie=yes` line, which the `pkg-install` step
compares byte for byte). `CMakeLists.txt` is untouched because it derives the version rather than stating it.

**What this page still does not name.** It does not mention the build-only presentation limb of
`docs/presenting.md` (`grep -n 'present' docs/packaging.md` prints nothing before this note), so a reader who
comes here to learn what a release carries will not learn that `ivs-present` exists, that it has no install
rule, or that it is never an archive member. That is recorded as debt at the v0.5.0 close rather than written
here: a documentation page for the limb is a capability, and the closing phase's out-of-scope list refuses new
capabilities. What is true today is stated in `.planning/ops/RELEASE-OPS.md` section (i.4) with the check that
holds each clause.

## Appended amendment A-26-01 (the v0.6.0 release, 2026-12-01): the version figure, and why it is `0.6.0`

**What moved.** `IVS_API_VERSION_MINOR` moves from `5u` to `6u`, so the software version is `0.6.0` and the
`## Version rule` section's figure says so. The rule did not move: the macros are still the one place the
software version is written, and the root `CMakeLists.txt` still derives the project and the package
version from them.

**Why `0.6.0` and not `0.7.0`, which is the milestone that shipped it.** D-30 says the GSD milestone
label and the software version are two numbers and are never conflated, and this is the first release where
the two would have been easy to conflate: two milestones (v0.6.0 "Every Unknown Measured" and v0.7.0, the frontend one)
accumulated behind a published `0.5.0` and neither was released on its own.
The last **published** version is `0.5.0`, so the next one is `0.6.0`; naming it `0.7.0` would make the
software series a function of the planning label, which is exactly what D-30 forbids, and it would leave a
permanent hole where a `0.6.0` artifact should be. **A consumer upgrading from `0.5.0` gets `0.6.0`, and
that release carries both milestones.** `0.6.0` is not the milestone v0.6.0 and nothing in this project
should read it that way.

**What the bump touches, measured — six files, not the three A-24-04 named.** A-24-04 said three; that was
true of the 0.5.0 bump and it is not true of this one, because two more readers of the version now exist
and both refuse a skew by name. Measured set, each moved in the same commit:
`core/include/ivs/ivs.h` (the macro); `tests/machine/machine_create.c:800` (the assertion that pins it,
which otherwise turns the `machine` suite red); `data/expected/pkg-consumer.golden` (the consumer's own
`version package=0.6.0 header=0.6.0 api=0x000600 library=0x000600 tie=yes` line, compared byte for byte by
the `pkg-install` step); `host/libretro/ivs_retro_libretro.info:55` (`display_version`, whose pin is the
metavariable `@version` and which the `libretro.info` case compares across three readers - the header the
build reads, this tracked file and the built module, failing with `libretro-info-version: display_version
(printed 0.5.0, the built artifact answers 0.6.0)`); `tests/installed-consumer/CMakeLists.txt:14`
(`find_package(ivs 0.6)`, because the version file is `SameMinorVersion` and refuses 0.6.0 to a 0.5
request - the same class of failure the v0.5.0 close recorded); and this page's own figure. `CMakeLists.txt`
is untouched because it derives the version rather than stating it, and the `0.2` illustrations at `:47`
and `:83` - stale since the 0.3.0 bump and carried as debt - are corrected here because this bump touched
the page that owns them.

## Appended amendment A-38-01

The software version is 0.7.0. The last published version was 0.6.0,
and the graphics-ROM policy changes the profile parameter digest
used to restore saved states. Earlier-profile saves return a parameter
mismatch. Create new snapshots with the corrected build. The release uses the 0.x minor bump
under D-30 and D-80. The header, installed package metadata,
consumer expectation and build-only frontend metadata carry this
version.


## Appended amendment A-39-01

The software version is 0.7.3, the next patch after the last published 0.7.1. The v0.19.0 milestone adds the separate libretro player asset but no installed member, target or API, so D-30 and D-80 select a patch bump. The package member list remains at eleven. The current version figure, header, consumer expectation and build-only frontend metadata carry 0.7.3.

## Appended amendment A-66-03 (Phase 66, 2026-12-11): the player member contract and inner checksum

**The member contract.** The libretro player archive's members are pinned in
`data/expected/libretro-asset-members.ids`, one path per line, with the module line carrying the
`@SOEXT@` placeholder. `tools/release.sh` renders the placeholder through the same `sed` as the
README template, sorts the result, and compares it with the archive members in both directions,
exactly as the install list is compared. The printed `members=<n>` is the non-comment, non-blank
row count of that file, never a typed literal.

**The inner checksum.** The player archive now carries an inner `SHA256SUMS` over the other
members of the extracted archive; it cannot hash itself, so it holds `members-1` lines, sorted. The
outer `SHA256SUMS` still covers the tarball. `sh tools/check/release-assets.sh inner <archive>
<prefix> <listfile>` recomputes every digest and requires the line count to be the list's data rows
minus one; its must-fail cases in the `release-assets` step prove that a short file and a wrong
digest are refused by name.

**Phase-current count.** The archive is **eight** members: `README.txt`, `SHA256SUMS`,
`SOURCE-REVISION.txt`, `es_systems.xml`, `install.sh`, `ivs_flatwrap`,
`ivs_retro_libretro.<soext>` and `ivs_retro_libretro.info`. The two remap members are contingent
on Phase 67; the phase-current count is eight, and no check encodes a future count.

**Generated-prose claim scan.** The rendered `README.txt`, the staged `es_systems.xml` and the
staged `install.sh` are the whole generated-prose surface. `tools/release.sh` calls the checker's
`claims` mode on those three files; a line that carries a claim word without a `[claim:CL-` tag or
`[nc]` is refused by file and line, so the rendered bytes are scanned where the tracked template
alone cannot see them.

## Appended amendment A-67-01 (Phase 67, 2026-12-11): the two remap members and the ten-member count

**The member contract is now ten.** The player archive carries ten members. The two new members are
`remap/ivs-core.rmp` and `remap/make-content-remap.sh`, both project-authored and optional.
`data/expected/libretro-asset-members.ids` carries ten data rows, and the printed `members=<n>` remains
the non-comment, non-blank row count of that file, never a typed literal; no check encodes ten.

**The inner checksum.** The inner `SHA256SUMS` covers the other members, so it holds nine lines.

**The claim scan widens.** The release-time `claims` scan now covers the staged
`remap/make-content-remap.sh` and `remap/ivs-core.rmp`, beside the rendered README and the
staged fragment and installer.

**The target set.** Every assignment in the generic `.rmp` names a `mapped` joypad row of
`data/expected/libretro-input.ids`; DOWN is absent because no control uses it. The per-title profiles
live in the generator as neutral selectors and are `declared-not-run` with reason `action-set-pending`
until an owner-confirmed pass. The analog disc is not expressible in a `.rmp`.

## Appended amendment A-68-01 (Phase 68, 2026-12-11): the 0.7.4 patch bump

**The version figure is 0.7.4.** The patch bump moves six files in one commit:
`core/include/ivs/ivs.h` (`IVS_API_VERSION_PATCH` to `4u`),
`tests/machine/machine_create.c` (`IVS_API_VERSION_PATCH == 4u`),
`data/expected/pkg-consumer.golden` (`package=0.7.4 header=0.7.4 api=0x000704 library=0x000704`),
`host/libretro/ivs_retro_libretro.info.in` (`display_version`), `docs/packaging.md` (this figure and
this amendment) and `CHANGELOG.md` (the `## [0.7.4]` section). `tests/installed-consumer/CMakeLists.txt`
requests the minor `0.7` and does not move for a patch. Every existing check derives the figure from the
macros or the tag; no typed count is introduced. The only `core/` diff is the one version-macro line.

**The release gate mode when `.planning` is absent.** `tools/release.sh` invokes `sh tools/gate.sh --public`
when the private `.planning` directory is absent and prints `gate-planning: absent`; with `.planning`
present it invokes the full gate and prints no such line.

**The ten-member asset.** The player archive stays at ten members, pinned in
`data/expected/libretro-asset-members.ids`; the inner `SHA256SUMS` holds nine lines and the library
install archive stays at eleven paths with no shared object.

## Appended amendment A-71-01 (Phase 71, 2026-12-11): the 0.7.5 patch bump

**The version figure is 0.7.5.** The patch bump moves six files in one commit:
`core/include/ivs/ivs.h` (`IVS_API_VERSION_PATCH` to `5u`),
`tests/machine/machine_create.c` (`IVS_API_VERSION_PATCH == 5u`),
`data/expected/pkg-consumer.golden` (`package=0.7.5 header=0.7.5 api=0x000705 library=0x000705`),
`host/libretro/ivs_retro_libretro.info.in` (`display_version`), `docs/packaging.md` (this figure and
this amendment) and `CHANGELOG.md` (the `## [0.7.5]` section). `tests/installed-consumer/CMakeLists.txt`
requests the minor `0.7` and does not move for a patch. Every existing check derives the figure from the
macros or the tag; no typed count is introduced. The only `core/` diff is the one version-macro line.

**What the patch carries beyond the version.** The non-version content is the three deferred Phase 68
review fixes (the libretro shipped-byte comment corrected, the `members=` requirement matched as a whole
token with one new readiness selftest case and its count moved 15 to 16, and the unreachable trailing
refusal after `provenance_check` removed) and the D-119 history-pin re-baseline of
`data/expected/hygiene-history-pinned.ids`, proved by one full scan printing `new=0`.

**What does not move.** The player archive stays at ten members, pinned in
`data/expected/libretro-asset-members.ids`; its inner `SHA256SUMS` holds nine lines, and the library
install archive stays at eleven paths with no shared object. No claim or evidence tier is added.

## Appended amendment A-74-01 (Phase 74, 2026-12-14): the planning record and its attestation

This amendment supersedes the paragraph headed "The release gate mode when `.planning` is absent" in
the appended amendments above: an absent `.planning` no longer selects the public gate for a local
caller.

**The check.** `tools/release.sh` judges the planning record itself with
`tools/check/planning-state.sh`, also with `--no-gate`, and refuses a dirty, skewed or absent record
by name. Only CI publish (`--publish` on a checkout without `.planning/PROJECT.md`) takes the public
path, and its public gate prints `gate-planning: absent`. Release mode (`--release`) also refuses a
planning commit that is not on the planning repository's `origin/main`
(`release-planning-unpushed`, `release-planning-main-unreadable`).

**The attestation.** The tag job has no private submodule, so it reads a committed file,
`data/expected/planning-attestation.ids`, holding the one line
`planning=checked commit=<P> outer=<O>`. `tools/release.sh --release`, and so the tag job, refuses
with `release-planning-absent`, `release-planning-mismatch` or `release-planning-stale` unless P is
the `.planning` gitlink of the candidate, O is an ancestor of it, and nothing but the file differs
between O and the candidate.

**The release-prep order.**

1. Commit every piece of release content first: the six-file version bump with its CHANGELOG section,
   and any other change.
2. Sync the gitlink.
3. Push the planning repository and the public branch.
4. `sh tools/check/planning-state.sh attest` (it refuses an unclean tree, `release-planning-dirty`,
   and an unpushed `HEAD`).
5. Commit the attestation file alone.
6. Merge with a merge commit. A squash or a rebase is refused.

No other commit follows `attest`: any later change is refused as `release-planning-stale`, and a fix
made after that point means attesting again. The attestation file is separate from the six-file
version bump.

**Records.** The release decision records both the local `gate-planning: checked commit=<sha>` line
and the tag job's `gate-planning: absent` line. The milestone close verifies against the tag
(`sh tools/release-readiness.sh --release` verifies `v<header version>` when that tag is an ancestor of
`HEAD` and only the gitlink differs from it, else `HEAD`), because the closing records commit moves the
gitlink.

**The stated limit.** The attestation shows the planning state at O and that nothing drifted later. It
does not show that the full gate succeeded there; the rehearsal is that evidence. It is a convention
that catches accidents. It is not proof against a hand-written line.

## Appended amendment A-75-01 (Phase 75, 2026-12-15): the remap form, the remap directory and core options

**The remap key form.** Each assignment in the generic `.rmp` and in a generated file reads
`input_player1_btn_<joypad-id>`. This supersedes the earlier key form.

**The remap directory.** `remap/make-content-remap.sh` writes into `config/remaps/ivs/` under the
frontend's configuration directory. It keeps a file already there only when the file equals the generated
table; a different file is classified by the Phase 100 ladder, which reports it by name and refuses or
migrates it before the `--force` arm, so `--force` does not bypass the ladder's refusal. It writes through a
temporary file in that directory and renames it into place, and refuses a symlinked `config`, `remaps` or
`ivs` component.

**DOWN.** The statement under A-67-01 that no control uses DOWN holds for the keypad-first scheme
(`ivs_dpad_first=disabled`); under `ivs_dpad_first=enabled` the D-pad, DOWN included, drives the disc.

**The stick.** The generic file carries no stick entry. This supersedes the sentence under A-67-01 that
says the analog disc is not expressible in a `.rmp`: no statement about what the format can express is
made here. [nc]

**The metadata file.** `ivs_retro_libretro.info` states `core_options = "true"`.

**Member counts.** The player archive stays at ten members and the library install archive at eleven
paths.

## Appended amendment A-76-01 (Phase 76, 2026-12-15): the 0.7.6 patch bump

**The figure.** The software version is 0.7.6. The bump touches exactly six files in one commit: the `IVS_API_VERSION_PATCH` macro of `ivs.h` (the only change under `core/` for the milestone), the matching assertion in `tests/machine/machine_create.c`, the package golden line, the `display_version` of the metadata template, the version-today figure in this page, and `CHANGELOG.md`. The installed-consumer minor request (0.7) does not move.

**Members.** No member changes: the player archive stays at ten members and the library install archive at eleven paths.

**The claims block.** It moved from the 0.7.4 section of `CHANGELOG.md` to the new 0.7.6 section, so it appears once. The already published 0.7.4 notes are unchanged. The release-contents bullet was corrected in place by plan 76-03.

**After the tag.** The only outer changes after the tag are the records pull request's gitlink bump and the requirement REL-01's own two registry rows with their count line (option A, by design, after the readiness run recorded at the merge commit). `tools/release-readiness.sh --release` judges the tag at the merge commit and later judges HEAD, so it refuses `release-planning-stale` by design; the durable offline answer is `sh tools/check/planning-state.sh verify v0.7.6`.

## Appended amendment A-fix-01 (2026-12-17): the LICENSE member

The player archive gains `LICENSE`, the repository's licence text staged from `HEAD`, so
`data/expected/libretro-asset-members.ids` carries eleven rows and the inner `SHA256SUMS` holds ten
lines. The core information template gains `license = "MIT"`. Published archives are not rebuilt.
The library install archive does not change. [nc]

## Appended amendment A-89-01 (Phase 89, 2026-12-17): the 0.8.0 minor bump

**The version figure is 0.8.0.** Save states made by 0.7.x builds are refused (`IVS_E_STATE_MISMATCH`, measured by
restoring a state saved by a 0.7.10 build), so the next release is a minor step. The bump moves the version macros,
the matching assertion, the package golden line, the module metadata `display_version`, the installed-consumer
request (`find_package(ivs 0.8 CONFIG)`), the version-today figure above, the supported line of `SECURITY.md` and
`CHANGELOG.md`, which now holds the claims block in its 0.8.0 section. The package member list does not change.

## Appended amendment A-90-01 (2026-12-17): the 0.9.0 minor bump

**The version figure is 0.9.0.** The C91 interrupt release added a state field and moved the snapshot schema
version, so save states made by 0.8.0 and earlier builds are refused. Under D-30 a format change before 1.0 is a
minor step. The bump moves the same files as A-89-01. The package member list does not change. [nc]

## Appended amendment A-93-01 (Phase 93, 2026-12-18): the 0.10.0 minor bump

**The version figure is 0.10.0.** The last published version was 0.9.0. The published frame is now 159x192 (one
television line per published row, slot 30,560 bytes), so the public frame height and the profile-parameter digest
moved. Under D-30 a format change before 1.0 is a minor step. Save states made by 0.9.0 and earlier builds are
refused (`IVS_E_STATE_MISMATCH`, reason 74 `SNAP_PROFILE_PARAMS`). The bump moves the same version-bearing files the
0.9.0 bump moved in `b1393610` — the macros, the matching assertion, the package golden line, the module metadata
`display_version`, the installed-consumer request, the version-today figure above, the supported line of
`SECURITY.md` and `CHANGELOG.md` — plus the four gate-visible pins: the `claims.sh` `## Supported versions` token and
the supported line of the good control tree and the two security-policy overlays. The package member list stays
eleven files. Object-field and border origin (C105) stays open. [nc]

## Appended amendment A-99-01 (Phase 99, 2026-12-20): the 0.10.1 patch bump

**The version figure is 0.10.1.** The last published version was 0.10.0. This is a patch because no public header, target, installed member, player-asset member, frame or profile field and no snapshot schema changed (D-139). The bump touches exactly six files in one commit: the `IVS_API_VERSION_PATCH` macro of `core/include/ivs/ivs.h` (`0u` to `1u`, with `_MAJOR` and `_MINOR` unchanged), the matching assertion in `tests/machine/machine_create.c`, the byte-compared `version` line of `data/expected/pkg-consumer.golden`, the `display_version` of `host/libretro/ivs_retro_libretro.info.in`, the version-today figure in this page, and `CHANGELOG.md`, which gains the `## [0.10.1]` section. The installed-consumer minor request (`find_package(ivs 0.10 CONFIG REQUIRED)`) and the `0.10.x` pins of `SECURITY.md` and `tools/check/steps/claims.sh` do not move.

**Members.** No member changes: the library install archive stays at eleven paths with no shared object, and the player archive is unchanged. [nc]

**The claims block.** It moved from the `## [0.10.0]` section of `CHANGELOG.md` to the new `## [0.10.1]` section, so it appears once. The already published 0.10.0 notes are otherwise unchanged, and no claim is minted or promoted (`claims=29 provisional=28`). [nc]

## Appended amendment A-103-01 (Phase 103, 2026-12-21): the 0.10.2 patch bump

**The version figure is 0.10.2.** The last published version was 0.10.1. This is a patch because no public header, target, installed member, player-asset member, frame or profile field and no snapshot schema changed (D-80). The bump touches exactly six files in one commit: the `IVS_API_VERSION_PATCH` macro of `core/include/ivs/ivs.h` (`1u` to `2u`, with `_MAJOR` and `_MINOR` unchanged), the matching assertion in `tests/machine/machine_create.c`, the byte-compared `version` line of `data/expected/pkg-consumer.golden`, the `display_version` of `host/libretro/ivs_retro_libretro.info.in`, the version-today figure in this page, and `CHANGELOG.md`, which gains the `## [0.10.2]` section. The installed-consumer minor request (`find_package(ivs 0.10 CONFIG REQUIRED)`) and the `0.10.x` pins of `SECURITY.md` and `tools/check/steps/claims.sh` do not move.

**Members.** No member changes: the library install archive stays at eleven paths with no shared object, and the player archive stays at eleven members. [nc]

**The claims block.** It moved from the `## [0.10.1]` section of `CHANGELOG.md` to the new `## [0.10.2]` section, so it appears once. The already published 0.10.1 notes are otherwise unchanged, and no claim is minted or promoted (`claims=29 provisional=28`). [nc]

## Appended amendment A-107-01 (Phase 107, 2026-12-24)

The 0.10.3 patch adds a source regression for frame timing. The installed file list, public interfaces and snapshot format retain the 0.10.2 contract. The header, version assertion, consumer golden, frontend metadata, this version figure and changelog move together. The existing claims table moves to the new section. [nc]

## Appended amendment A-111-01 (Phase 111, 2026-12-24)

Version 0.10.4 adds the interrupt and bus handoff regression to the source archive. The six version carriers move together under D-80. The installed file list and snapshot format retain the 0.10.3 contract. [nc]
