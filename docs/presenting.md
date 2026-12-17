# The presentation limb

`ivs-present` is the project's build-only presentation limb: one binary, six options, no window, never
installed, driven by an operator from a shell and by nothing else. It turns an owner-local run of the
operator's own images into at most two files the operator names on the command line - one `.ppm` picture
and one `.wav` sound - and it refuses, by name, to write either one anywhere inside the work tree except
under the ignored `refs/`. It links no runner code. It adds no core function, no sink, no file access
inside the core and no installed file, and it mints no claim.

This page is the oracle of plan 23-01. It is committed before any path under `tools/present/` exists, and
the ordering is the whole of its evidentiary value: the command surface, the containment rule, the three
refusal tokens with their positive boundaries, the liveness guards, the rights paragraph and the statement
of what the limb is not are frozen here first, so plan 23-02 implements them rather than inventing them
while implementing. A prose difference discovered later is an appended note under `## Amendments` and a
recorded deviation, never an edit of the frozen text, because the freeze check is a byte-prefix comparison
over everything above that section.

## What it is built on

Three seams, each named with the file that declares it, and no runner link to reach any of them.

- the core's published API, `ivs_machine_*` (`core/include/ivs/ivs_machine.h`): `ivs_machine_info` sizes
  the two buffers the limb allocates, `ivs_machine_storage_requirements` and `ivs_machine_create` own the
  instance, `ivs_machine_load` validates the three images before the first byte of output exists, and
  `ivs_machine_run` delivers whole video slots and audio blocks into buffers the caller owns. Every buffer
  size is read from `ivs_info`; no frame width, frame height, slot size or block size is written as a
  literal here or in the tool.
- the pure frame converter of `runner/frame_export.c`: `ivs_frameppm_convert`, `ivs_frameppm_bound` and
  `ivs_frameppm_palette`. That translation unit is **compiled into** the target rather than linked from
  `ivs_runner_lib`, which is what keeps the limb's dependency on the runner at one pure file with no I/O,
  no allocation and no globals. The slot's 32-byte header is `IVS_FRAME_HEADER_BYTES`, the index plane
  starts immediately after it, and the header's index field is the cross-check that the slot is a frame
  and never a re-derivation of one.
- `tools/pcm`'s `ivs_refpcm`: `ivs_refpcm_init`, `ivs_refpcm_feed`, `ivs_refpcm_out_bound` and
  `ivs_refpcm_wav_header`, pure integer conversion in an already separate static library, initialised from
  the profile's own `crystal_hz_num`, `crystal_hz_den` and `audio_sample_ticks`. The 44-byte WAV header is
  that library's helper, so no runner WAV code is needed or reachable.

One registered profile is the fixed input, `intv-2609-ntsc-family-p1`, read from
`data/profiles/intv-2609-ntsc-family-p1.json`. There is no scenario argument to carry a profile, so the
profile is a constant of the limb and not a choice an operator makes at the command line.

## Command surface

One binary, `ivs-present`, and six options. There is no directory option, no scenario argument and no
scenario parser; a positional argument is a usage error, never a quiet input.

```
ivs-present --exec <path> --grom <path> [--cart <path>] --frames <n> --frame-out <path.ppm> --audio-out <path.wav>
```

- `--exec <path>` and `--grom <path>` are required. `--cart <path>` is optional: an invocation without it
  loads an EXEC and a GROM and no cartridge, and an invocation with it loads all three.
- `--frames <n>` is the number of machine frames the limb advances before it writes anything.
- `--frame-out <path.ppm>` and `--audio-out <path.wav>` are the two files the limb may create, each named
  in full on the command line. The extension each one carries is the extension the token block below
  requires of it.

Three exit statuses, and only three.

- 0 when the work is done: both named outputs exist and are closed.
- 1 for a named refusal. Exactly one stderr line of the shape `ivs-present: <token>: <detail>`, nothing on
  stdout, and no file left behind that this invocation created.
- 2 for a usage, bound or file error, which carries no token: an unknown option, a missing or repeated
  option, a positional argument, a frame count above the bound of `## Liveness guards`, a file larger than
  the byte bound of `## Liveness guards`, an unreadable image or an image the loader refuses.

`--help` is part of the surface and is pinned here by name. It names the six options on stdout, prints no
refusal token, writes no file and exits 0.

The picture is the **last delivered** frame of the run, matching `ivs-run --frame-ppm`'s documented "the
LAST delivered frame": the limb keeps the most recent whole slot the core delivered and converts that one
slot, so a run of many frames yields one picture and not a strip. The `.ppm` is binary `P6` at the width
and height `ivs_info` reports, and its exact byte length is `ivs_frameppm_bound` for those two numbers.

The sound is mono, 16-bit, at 48000 Hz - the rate `ivs-run`'s documented `--wav-rate` default uses -
written through `ivs_refpcm_feed` into a buffer sized by `ivs_refpcm_out_bound` and headed by one
`ivs_refpcm_wav_header` call carrying the same rate and the total sample-frame count.

The palette is the operator preview palette, and its label is the literal string `not STIC colour data`.
The label travels with the picture and with the tool's own header comment. The clause that fixes it is
`docs/presentation.md` clause 2, cited here by number and not restated, so the frozen policy keeps one
home; the label is quoted because the label itself is the thing being frozen.

## Refusal tokens

Three tokens, each as the first text on its own line, with the condition that raises it and the boundary
that must still be accepted. A later id reads this block between its two headings and compares it with the
token literals the tool's own sources carry, in both directions, so each token appears exactly once here
and this block holds nothing else of that shape.

`present-output-tree`
An output whose physical parent lies inside the work tree and not under `refs/` is refused, whatever the
spelling of the path - literal, with `..`, or through a symlink. A parent that cannot be resolved is a
refusal and never a blind write. An output outside the tree, and any path under `refs/`, is accepted.

`present-output-exists`
A path that exists is refused, a dangling symlink included, and the refused invocation leaves the existing
path byte-identical. A path that does not exist is created exclusively.

`present-output-extension`
A name that does not end in `.ppm` or `.wav` is refused, letter case included, so `.PPM` and a name with no
extension are both refusals. A name that ends in either extension is accepted.

The order the refusals fire in is: the CI refusal, then the arguments, then containment, then the
extension, then existence, then the bounds. The **tokens** are the contract and the order is a
convenience, mirroring `tools/disc-sweep.sh`; a later id asserts the tokens by exact text and never the
order.

`CI` or `GITHUB_ACTIONS` set is refused before anything else, with no token, one stderr line and exit 2.
The reason is the one every owner-image tool in this project already gives: owner images are never used in
CI, so a run that reaches a container is a mistake worth stopping rather than a case worth supporting.
A variable that is **empty** is treated as unset, exactly as `tools/disc-sweep.sh:46`'s
`[ -z "${CI:-}" ]` treats it, so `env "CI="` is a permitted invocation and `CI=1` is a refusal. The
refusal prints its one line, writes no token and creates no file.

## Liveness guards

Each refusal above is falsifiable rather than merely present, and these are the guards that show it.

- Three committed ids run on zero-filled images the test makes at test time and never on an owner image.
  Each refusal is asserted beside its positive: the `refs/` write that must succeed, the fresh path that
  must be created, and the `.ppm` and `.wav` names that must be accepted. A limb that refused everything
  would fail on the positive limb, and a limb that accepted everything would fail on the refusal.
- The link closure is a symbol predicate over the built artifact: no imported symbol carries the runner's
  prefix, the same predicate fires on `ivs-run` as its stand-in, and the symbol set it reads is non-empty
  and holds at least one core name, so a predicate that read nothing cannot pass as a clean result.
- The two bounds are a bound and never a truncation. A cap that is reached is a harness failure, never a
  short file and never a warning, and a partial file this invocation created is removed only when its
  device and inode pair still matches the pair kept from the create, so a file someone else put at that
  path is never deleted by this limb. `--frames` is at most `3600` and a count above it is a usage error;
  each output is at most `4194304` bytes and a larger output is a bound error raised before the first
  write. A long run is therefore refused by whichever cap binds first, and neither cap ever truncates.

No committed check reads a presented file - not a pixel, not a sample, not a digest of either. The only
readings any committed case is permitted is the `.ppm`'s `P6` header and its exact byte bound, the `.wav`'s
`RIFF` marker with its rate and its declared length, and non-emptiness. Anything beyond those four
readings would convert a judgement into an oracle.

## Rights

The artifact class is one paragraph. A presented picture or a sound of an owner's own run is
`owner-local-only`: it is written to a path the operator names, either outside the work tree or under the
ignored `refs/`, and it is never committed as a golden, a fixture, a CI artifact or a claim artifact,
whatever its content. The extensions `ppm` and `wav` are **already** binary-by-name in
`tools/check/binary-ext.txt` and already ignored in `.gitignore`, so this limb adds no extension, no
`binary-ext.txt` line and no `.gitignore` line; the extension refusal above exists to stop an output being
given a **text** extension and staged as text. The ledger row for this class, its line in
`data/expected/rights.ids` and its row in `docs/RIGHTS.md` land in plan 23-02, in one commit and before
this page joins the naming limb's page set.

`a picture or a sound a person judges is never evidence`. That sentence is `docs/presentation.md` clause
5, cited here by number and not restated: the evidence for this machine is the index plane, the digest
chain and the hand-derived frames, and a look or a listen through this limb is a convenience for an
operator and not an observation of hardware behaviour.

## What this limb is not

- It is not a D-31 reversal, and the page says so in one place because the difference matters. The
  runner's refusal is not "owner content may never be rendered"; it is "a derived file of owner content
  may exist only outside every tracked path, and an option that accepts any path cannot guarantee that".
  `ivs-inspect` already proves that exception for a trace under `refs/`, and this limb is the same class
  with a picture and a sound. D-31's reversal stays an owner decision and this phase does not take it.
- It does not weaken the runner. The runner's six derived-art refusals stay byte-identical, no path under
  `runner/` moves for this limb, and the limb links no runner code - so it cannot reach the runner's own
  export callbacks, which `runner/ivs_runner.h` documents as never for a scenario that names owner
  content.
- It is never installed and never a release member. It is absent from the eleven-path installed prefix and
  refused by name as an archive member.
- It is not a frontend, not a window, not a device output and not a shipped host; a shipped host remains
  D-49's reversal and an owner decision. It opens nothing and draws nothing.
- It takes no scenario grammar, no replay and no input driving. It presents a run; it does not play one.
- A look or a listen through it is never evidence and is not an exit criterion of any phase.

## Amendments

Appended, never edited in place, because the freeze check is a byte-prefix comparison and no sentence
above may move. Each note names the section it corrects, quotes the sentence it supersedes where there is
one, and states what shipped.

**2026-12-16 (Phase 87), "Command surface" and the palette label.** Superseded sentence: "The palette is the
operator preview palette, and its label is the literal string `not STIC colour data`." The palette now holds
project-chosen approximate colours following the cited names, and the label is the literal string
`project-chosen approximate colours`. `docs/presentation.md` clause 2 remains its one home.
