# The libretro frontend module

`host/libretro/ivs_libretro.c` is the project's libretro adapter: one shared module, built by the host
preset, that a libretro frontend loads at run time and that speaks the `retro_*` surface and nothing else.
The module is **build-only and never installed by the library package**: no install rule names it and no
package-file inventory lists it, so the way to check that is that no non-comment line of
`host/CMakeLists.txt` installs one. Since v0.7.2 it is published as a **separate release asset**
(`ivs-<tag>-<os>-<arch>-libretro.tar.gz`) beside its `.info`, the `ivs_flatwrap` wrapper and a README;
the library install archive still does not carry it. The metadata file is a non-member of the install
package for the same reason.

This page describes the module the tree builds. It states no count of anything: every figure it would
otherwise quote is printed by a step that computes it, and each section below names the file that holds
the data. The artifact's claim state is `data/claims.json` and the token the claims step prints, not a
number transcribed here. [nc]

Nothing on this page is evidence and no sentence on it carries a tier: an adapter agreeing with its own
harness is a statement about this tree, not about any console, any frontend or any cartridge. [nc]

## What it is built on

The module is a `MODULE` target over the **unchanged** static core: it links the same `ivs_core` and
`ivs_refpcm` objects the runner links, and it adds no core function, no callback, no sink and no option
bag. The one file it compiles rather than links is `runner/frame_export.c`, so the index-to-XRGB
conversion and the palette are the tree's single copy rather than a second one inside the adapter.

The declaration, `host/libretro/ivs_libretro.h`, is **project-authored and libretro-shaped**. It was
written from the documented shape of the interface and is never a claim that this module is a libretro
core in the sense another frontend would recognise; no header was vendored and no constant table was
copied, which is why the shape can be pinned without shipping anyone else's text.

Three pins hold the shape, each by file name and none of them by a figure in this page:

- `data/expected/libretro-symbols.ids` is the export list, and the linker's exported-symbol list is
  **generated from it** at configure time, so the artifact and the pin cannot disagree about what the
  module exports.
- `data/expected/libretro-imports.ids` is the module's whole import surface, and
  `data/expected/libretro-import-denies.ids` names what it may not import. The adapter's file access is
  the content path plus two firmware paths inside the frontend's system directory, which is the entire
  filesystem surface the imports file allows.
- `data/expected/libretro-abi-shape.ids` is the ABI shape, read back out of the declaration by a probe
  that links no core and includes only that declaration. [nc]

## Controls

The controller bits are a **set this page does not count**. Each bit of the machine's logical controller
word has exactly one row in `data/expected/libretro-input.ids`, and every one of them is either mapped to
a frontend input or declared `unmapped: <reason>` — a bit that is neither is refused by name. The bit
indices themselves are pinned in `data/expected/input-bits.ids`, which is append-only: an index never
moves and is never reused, because scenarios and goldens record input by these bits. [nc]

The binding table the artifact uses is **generated at build time** from `data/expected/libretro-input.ids`,
so the table the module reads and the table the check compares are the same bytes. There is no
hand-written second copy anywhere in the tree, and a hand-edited row is a build change rather than a
silent divergence between the pin and the artifact.

The disc is a set of directions read from the left analog axis pair, not a set of buttons. With `x` and
`y` the frontend's signed axis values, a direction is chosen by the **ratio** of the two magnitudes
against four thresholds, and the ratio class decides which sectors the direction spans: a near-flat pair
is the horizontal axis, a near-vertical pair is the vertical axis, and the classes between them are the
shallow, diagonal and steep directions. Every test is integer arithmetic — the module links no maths
library and computes no angle — and the thresholds are the tangents of the sector boundaries rather than
the angles themselves. The threshold-and-class table lives in `data/expected/libretro-input.ids`'s own
header, which is where a reader should read it.

The input descriptors the module answers `SET_INPUT_DESCRIPTORS` with are generated from the `mapped`
rows of `data/expected/libretro-input.ids` — one descriptor per mapped row, at build time — and each
label is its control name with `IVS_CTRL_` stripped and `_` replaced by a space. [nc]

## The device mapping

One joypad port carries the machine's controller word. The module maps the frontend's first controller
port to the machine's first PSG port and reads no further port, so a frontend that hands it a second port
gets no input through it. The disc directions are the exception to the joypad mapping: they are read from
the left analog axis pair, as described above, and the same ratio class selects the sector.

Which physical control on which controller reaches which id is **the frontend's own remapping decision**,
not this module's. A frontend's remapping screen is where a person decides that; the module only names
the ids it reads. The handoff row for a person who wants to check that against a real frontend is
`H30-1`, and this page names it by id and writes no procedure, because a procedure here would rot into a
name the build may not produce. [nc]

**The analog Y sign is libretro's convention, applied to test input.** A negative Y points north and a
positive Y points south, because libretro's `RETRO_DEVICE_ID_ANALOG_Y` is positive downward: the
convention is the interface's, not a coincidence of this pin, and `data/expected/libretro-input.ids`'s
`sy` column and `tests/ivs_libretro_input.c`'s direct negative-Y→north assertion both follow it. The
magnitudes the probe drives along the axes are test inputs, not a measurement of any physical controller.
A physical inversion between a real stick and this convention is handoff `H64-2` - a person checking the
hardware - and never a gate assertion. [nc]

## The content story

The **cartridge is the content path**: the single file the frontend names when it asks the module to load
a game. The module opens that path and reads it bounded — one byte above the container maximum — so a
streaming or oversized source is a named refusal rather than a silent truncation.

The two firmware images are **not** content and are **not** embedded: `exec.bin` and `grom.bin` are read
from the system directory the frontend names on its environment channel, and nothing of either is
compiled into the module. A frontend that names no system directory is refused by name rather than
searched for.

An absent `grom.bin` is the one substitution the module makes, and it is made **visibly**: a zero-filled
GROM is built in memory and the substitution is logged by name on the frontend's log channel, so a
default nobody can see never happens. An `exec.bin` that is absent, unreadable or the wrong length is a
refusal, because a machine with no EXEC has nothing to execute. [nc]

## The build-only no-content demo

The module also supports the exact `retro_load_game(NULL)` request and starts the project-authored [nc]
synthetic **Lamp Tone** demo without a content path. Build it from this checkout with:

```sh
cmake --preset dev
cmake --build --preset dev
```

In this macOS `dev` build, the frontend pair is
`build/dev/host/ivs_retro_libretro.dylib` and
`build/dev/host/ivs_retro_libretro.info`; CMake places the generated metadata beside the module. A
Linux build uses the platform module suffix in the same `build/<preset>/host/` directory. Select that
module in a libretro frontend and launch it without choosing content. The module advertises no-content
support from `retro_set_environment` and loads the generated demo bytes only for an exact NULL request.

The demo uses generated `FX-boot-stub-2` bytes and `FX-demo-lamp-tone-1` bytes, plus the existing
zero-filled in-memory GROM. The boot fixture is a **project test stub, not Mattel EXEC firmware**;
neither generated image nor GROM is read from a user's content or system directory. The fixture
provenance is recorded in the [boot stub manifest](../fixtures/FX-boot-stub-2/manifest.json) and the
[Lamp Tone manifest](../fixtures/FX-demo-lamp-tone-1/manifest.json).

Use the frontend's first joypad and its mapped directional controls to change the Lamp Tone display;
the adapter reads the first controller port, while the frontend owns the physical button mapping. The
project's bounded fake-frontend checks observe callback geometry, named Lamp Tone samples and an input
response for this synthetic demo. They do not establish independent emulator accuracy, actual EXEC or
GROM validation, commercial-title support, hardware qualification, host presentation or audio accuracy.

Note appended 2026-12-18 (Phase 91): the module takes its geometry from `ivs_info`, so it now delivers
the published 159x192 plane at one television line per row (slot 30,560 bytes, `video_row_lines` 1).
The presentation aspect stays the policy literal `1.333333`; no width/height division is used. The probe
reads each slot's width and height from the 32-byte header, so a geometry literal is written nowhere in
this page.

The ordinary IVSC content route remains separate: it still needs a content file and `exec.bin` in the
frontend's system directory. A missing `grom.bin` follows the visible, in-memory zero-GROM substitution
described in [The content story](#the-content-story); missing or invalid EXEC is still refused by name.

## Refusals

Every absence is refused **by name**, on the frontend's log channel, under the channel name
`retro_load_game refused`. The named classes are absent content, a path that is not a regular file, a
read error, a truncated image, an oversized image and a wrong signature; the open-error outcome is a
second limb of the read-error class rather than a class of its own, so no named string is left untested
and the matrix's own class count is the requirement's list.

The strings a reader should carry away are quoted here exactly:

- `the content path is absent: no such file, a dangling symlink, or an unreachable directory component` —
  the file the frontend named is not there. It is a different sentence from the read-error one below
  because a user with a typo'd filename can act on "absent" and cannot act on "could not be read". [nc]
- `the content path could not be read after it was opened` — the path existed and was opened, and the
  read failed. The two are never reported as one sentence, and the harness compares each of them whole.
- `the content path is not a regular file` — a path is **stat'ed before it is opened**, always. A
  frontend hands this module a path and keeps no watchdog, and opening a FIFO with no writer blocks
  forever, so a path that is not a regular file is refused in under a second and is never opened. [nc]
- `grom.bin absent` — the substitution above, at warn level, never at debug level and never silently.

Each case of the refusal matrix prints **the number of calls it actually interposed on its own planted
path** — never a whole-run total, because a total would move the day the firmware read changed while a
per-path count is a property of one case's own control flow. The expectation for each case is one row of
`data/expected/libretro-refusals.ids`, carrying that case's own count and the exact text the module must
name. [nc]

Where the core has already judged something, the module prints the core's own reason as
`IVS_REASON_<n>` and the case resolves the number through `data/expected/api-reasons.ids`. This page
names neither the number nor that table's contents: a second copy of a reason number is a number that can
disagree with the reason table.

## The metadata file

`host/libretro/ivs_retro_libretro.info.in` is the tracked source template for the file a libretro
frontend's own parser reads. CMake generates `ivs_retro_libretro.info` beside the module under
`build/<preset>/host/`; that generated copy and the module have matching stems. The frontend consumes either
the build-tree pair or the pair in the separate player archive. Both are outside the library install archive.

Every value in it is a fact this tree can print, and every value is a double-quoted string — the spelling
a frontend's parser reads. The keys are pinned in `data/expected/libretro-info.ids`: one row per key,
with the expected value and, where the value is drawn from a closed set of words, that set. A key the
file carries that the pin does not is refused by name, and a key the pin carries that the file does not
is refused by name, so neither direction can drift.

**The pin is the claim surface and this page does not transcribe it.** A transcription would be a second
copy that rots the day a key is added, and it would also put the file's own spelling of a rights-bearing
key name onto a page a person reads — a copy the tree would then have to pin a second time. The pin is
the copy; the page is the pointer to it. [nc]

The version cell is neither hand-typed nor compared to a label: it is checked against the header the
build reads **and** against the built artifact's own answer, so a version bump that leaves the cell
behind is a refusal until the cell is edited.

The `.info` now carries the seven firmware declarations — `firmware_count`, `firmware0_desc`,
`firmware0_path`, `firmware0_opt`, `firmware1_desc`, `firmware1_path` and `firmware1_opt` — naming
`exec.bin` as required and `grom.bin` as optional, so a frontend can name the missing file before the
core refuses. This page names the declarations but transcribes no value: the pin is still the claim
surface and the only place an expected value enters the check. The seven key spellings were pinned from
a bounded read of the RetroArch core-info documentation performed on 2026-12-11 under the committed
`retroarch-interface` rights row (basis D-113, `taken: nothing`); nothing was copied, vendored or
committed from that read. [nc]

## Snapshots are exact-build

A snapshot the module writes is an `.ivsn` state document, and a snapshot is **exact-build**: it carries
a digest over the profile parameters that produced it, and a snapshot from a different build is refused
at that digest rather than half-loaded. The refusal names the core's own reason, so a caller can tell an
exact-build mismatch from a corrupt snapshot instead of seeing one word for both.

The harness proves three things, and this page states them as the harness's own: a snapshot written and
read back inside one process is the same state, the same work twice produces the same bytes, and a
snapshot whose parameters were changed is refused. It also proves that the comparison is not
self-referential — the two serialized buffers must differ before the round trip is counted, so a
constant serializer cannot slip through. [nc]

A restored snapshot re-reads the controller state on the next frame rather than replaying the input of
the frame before it: the module's cached controller word and its pending event schedule belong to the
timeline the load replaced, so both are cleared, and a button the frontend is still holding is delivered
again instead of being dropped until it is released and pressed a second time. The harness holds one
row of the input table across a load and requires the same input row on the next frame. [nc]

What the harness does **not** prove is that a snapshot travels between builds, machines or versions of
this module. It does not, and the refusal above is the design decision that says so rather than a gap to
be closed later.

## What is unmeasured

- **The local frontend lane was not run in this release: `not-run: owner-paused`.** No frontend has been
  observed loading this module, and real-frontend input has not been observed (`input=not-observed`).
  Every case in this tree drives the artifact through the project's own probe, which `dlopen`s it and
  answers its callbacks with counting stubs. The owner paused real-frontend trials while a crash
  investigation of the frontend on the maintainer's host is open. The reopening gate is
  `control-core-mouse-moved-isolation`: a control run of an authored no-op core, taken only after the
  owner clears that investigation. This is a project statement about what has not been measured, not a
  statement about any frontend, not evidence and not a gate. [nc]
- **No picture or sound judgement exists.** The harness compares digests and geometry the core already
  produces; nothing in this tree judges what a frame or a tone is worth. [nc]
- **The metadata file's key spellings are an assumption** against the cited source row, not an
  observation of a parser accepting them. The pin records the assumption where it can be read.
- **The two timing values the geometry case reports have no second reader.** They are printed and
  required to be finite and strictly positive, and nothing compares them to a measurement; only the
  geometry is compared, and it is compared to the runner's own `video.geometry` for the same profile.
  `runner/report.c` carries no `fps` or sample-rate row, so there is nothing to compare them to.

## Claims

The claim ledger is `data/claims.json`, and the claim state of this project is the token the claims step
prints from that file — `-- claims pass claims=<n> provisional=<n> handoffs=<n>` — never a number written
here. **This phase mints no claim:** no row of `data/claims.json` is added, no tier moves and no source is
read into a tier, so the token is unmoved and this page is cited by nothing. [nc]

## What this page is not

It is **not a compatibility claim**. It is not a statement that this module is a libretro core in the
sense a real frontend would accept, and it is not a statement about any frontend, any console or any
cartridge. [nc]

It is **not a handoff packet**. The handoff packet is `docs/handoffs.md`, whose rows are the human-only
items and which is the only page that carries an instruction sheet; this page names `H30-1` by id and
writes no procedure.

It is **not evidence**. No gate step opens this page as an authority, no case reads it and no claim points
at it. It is prose a person reads, and it is tier `none`.

## Amendments

Empty. A prose difference found later is an appended line under this heading and a recorded deviation,
never an edit of the text above it. Phase 33 may append at most one line here; it may not rewrite a
section.

**Appended 2026-12-15 (Phase 75, D-122), superseding "Controls".** The module reads the left stick on a
port set to JOYPAD, the default, and on a port set to ANALOG; a port set to NONE reads nothing. Under the
default scheme it hands over 31 control descriptors and 2 left-stick summaries for each of two ports.
Under the `ivs_dpad_first` option a hand-written table in the module replaces the generated button rows
and the descriptors follow it. The controls card is [controls.md](controls.md). [nc]

**Appended 2026-12-15 (Phase 75, D-122), superseding "The device mapping" and the sentence about the first
controller port in "The build-only no-content demo".** The module reads two joypad ports: RetroPad 1
fills controller word 0 and RetroPad 2 fills controller word 1, with the same mapping. Words 2 and 3 stay
zero. [nc]

**Appended 2026-12-15 (Phase 75, D-122), on core options.** The module answers the three core-option
calls (`SET_VARIABLES`, `GET_VARIABLE`, `GET_VARIABLE_UPDATE`) with four options: `ivs_start_button`,
`ivs_disc_mode`, `ivs_disc_deadzone` and `ivs_dpad_first`, whose values and defaults are in
[controls.md](controls.md). An unknown value is named in one warning line and the default applies. [nc]

**Appended 2026-12-15 (Phase 76, D-123), on the lane result.** The first bullet of the list headed
"What is unmeasured" is edited in place to carry the bounded lane result `not-run: owner-paused`. The
lane procedure follows. [nc]

The command is `sh tools/frontend-lane.sh <extracted-asset-dir>`, whose single argument is an extracted
staged player archive directory of this host, outside the work tree. An optional environment variable
names a directory outside the work tree for the result note. The lane starts no frontend process unless
the operator sets the confirmation variable to the value of the `launch-confirm` row of the lane pin, so
the default result is `not-run: owner-paused`. The frontend path is the one named in the frontend-path
variable and, when that variable is set, no other location is considered; a PATH or application-bundle
lookup, used only when it is unset, only tests for an executable file and starts nothing before the
confirmation. [nc]

The lane prints one stdout line in one of two forms, `lane: ran ...` or `lane: not-run: <reason>`. It
exits 0 for a result, 77 for a not-run reason that is a skip and 2 for a refusal. The closed reason set
is read from the lane pin: nine reasons, `owner-paused` among them. [nc]

The harness rules are these. The frontend's status command is never sent. The null menu driver is never
used. Only the extracted release module is loaded. One bounded attempt set of three applies, the version query
included, and nothing loops: a manifest kept after a crash blocks the next launch until the operator removes it. The local run
manifest records the pid, executable, module, config and log path, is written before content loads, is
kept outside the repository only after a crash, is never read by any tool and is never committed or put
in a packet. The window title is `RetroArch - IamVerySmartVision - <check>` where the frontend allows
setting it. The lane is local-only, never a gate, never a tag precondition and has no schedule. Nothing
from a run is kept. The lane never reads a crash report. A macOS run can leave crash reports in the
user's diagnostic-report folder, which the lane cannot redirect; the owner may delete them. [nc]

What the lane's words mean. `loaded=yes` records that the frontend's own log carried the core's geometry
line. `frames=yes` records that the same line was present and that the bounded launch then ended with exit
status zero; the lane reads no frame count, so the word is not a measurement of frames shown, and the
`frames_ran` field of the result note carries the same meaning. `state` and `options` are read from the
frontend's log and options file, `geometry` compares the logged size with the runner's size, and `input`
is always `not-observed`. The frontend child is started with a reduced environment: only the path, the
locale and display hints pass through, and its home, temporary and base directories point into the
lane's own temporary tree. A frontend path with no slash is run from the directory it was tested in. [nc]

The reopening gate of the lane itself is `control-core-mouse-moved-isolation`, a next-patch item. The
reopening gate of a real-frontend input stage is a Linux X host with synthetic key events, or the owner
act H64-1. [nc]

**Appended 2026-12-21 (Phase 101, CTL-03), superseding the descriptor count in the Phase 75 amendment above.**
Under the default (D-pad-first) scheme the module hands over 32 control descriptors and 2 left-stick summaries
for each of two ports; under `ivs_dpad_first=disabled` it hands over 31 and 2. The labels are in
[controls.md](controls.md). [nc]
