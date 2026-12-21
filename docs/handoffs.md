# Handoff packet

This page is the packet for the human-only items of `data/expected/handoffs.ids`: for every row of that ledger it gives the exact command, the artefact path and the deterministic identities (byte size, file mode, the one digest line) that a person would compare, so the owner can perform the item without rebuilding the procedure from a phase record.
It is not a check, not a gate step, not evidence and not citable by a claim: no gate step opens this page, no test reads it, and no `data/claims.json` record points at it.
Amended 2026-12-11 (Phase 69, plan 01): the `packet` case in the `release-assets` step now reads only the §H64-1 fenced commands, to compare them with the committed member and `.info` pins; it reads no prose, and the page is still not evidence and mints no claim.
The ledger is the inventory; this page is only the instruction sheet for it.
Phase 16 added three rows to that inventory — `H16-1`, `H16-2` and `H16-3` — and their sections below are this page's newest ones; the page states no count of rows anywhere, because the ledger is the inventory and the claims step prints that count as `handoffs=<n>` from the file itself.

## The one rule to carry away

An answer of yes or no is a handoff **result**.
It is recorded in the ledger as `evidence: none` either way, it never becomes a claim and it never carries a tier.
No row records an act that a human has performed: `handed-off` records that the packet below exists and the item is offered, and it is not a result; `not-performed` records that the item needs hardware or owner-local images that no tool on this host can supply.
A row stays `not-performed` unless a human reports back, and even then its last two tokens stay the literal words `evidence: none`.

## H7-1: the exported audio of the pass scenario

From the repository root:

```
sh tools/listen-demo.sh demo-lamp-tone-pass
```

The helper builds the release preset, renders the scenario through the runner's `--audio-wav` option and prints the path, the size and the digest line below.
It refuses, before building anything, a scenario whose text carries a `content ... user` line, because derived audio of rights-bearing content stays out of shared records.

- Artefact: `build/listen/demo-lamp-tone-pass.wav`, **21674 bytes**, mode `0644`.
- The directory `build/` is ignored: the file is never committed, and `wav` is a binary extension that the files step refuses, so a `.wav` cannot enter the tree by accident.
- Compare this line, printed by the helper and recorded in `build/listen/demo-lamp-tone-pass.report`:

```
refpcm.sha256 e3b6638887947d64f7fa7d2be5687aff0eca85981b0ea79cfcfd3c74d057f1ad
```

That digest is the deterministic identity of the file: the SHA-256 of the WAV as it lies on disk, produced by the reference converter (label `reference conversion v1, converter repeatability only`), and the same command on any host prints the same line.
The converter is an aliasing reference, not chip truth and not a high-fidelity renderer.
What a person judges is whether the tone is the one the program intends — a judgement of what they hear, not a measurement, and not a statement about a real console.

## H7-2: the exported frame of the pass scenario

```
build/release/runner/ivs-run --content-dir build/release/images --frame-ppm build/h7-2-pass.ppm data/scenarios/demo-lamp-tone-pass.ivss
```

The last argument is the scenario; the `--frame-ppm` path is the operator's own choice and must not exist yet (the file is created exclusively and an existing path is refused, exit 14, with no report).
`build/release/images` is what `cmake --preset release` and `cmake --build --preset release --target ivs_images` produce; `sh tools/listen-demo.sh demo-lamp-tone-pass` builds both targets first if they are missing.

- Expected: exit 0, a report whose last line is `report.end 130` for this scenario, and a file of **91599 bytes** with mode `0600` whose header is `P6`, then `159 192`, then `255` — a binary PPM of the last delivered frame, 159 by 192 pixels.
- Compare this line, recorded in the committed golden `data/golden/demo-lamp-tone-pass.expect`:

```
assert frame 12 hash == 9f84abed2de6bea8db97b1f68611842b7df7ef446d50b0eb03e39de41efeff6a
```

`--frame-ppm` adds no report key of its own, so that golden line is the only deterministic identity of the picture and it is what ties the exported file to the frame the project already pins.
The preview palette is arbitrary: sixteen project-chosen colours plus one for a blank position, **operator preview palette, not STIC colour data**.
What a person judges is whether the picture is the one the program intends; the colours in the file are not STIC colour data, and a judgement about them is not a statement about the chip.

Amendment 2026-12-16 (Phase 87): the two sentences above about an arbitrary palette are superseded.
The palette now holds project-chosen approximate colours following the cited colour names (`docs/presentation.md` clause 2).
They are not measured chip colours, and a judgement about them is still not a statement about the chip.

## H8-3: the Phase 8 close record's id for the same two acts

H8-3 is not a third act.
The Phase 8 close record (`.planning/milestones/v0.1.0-phases/08-stic-completion-save-state-performance-baselines/08-MILESTONE-CLOSE.md`, section K) uses it for the same two acts as H7-1 and H7-2 plus a look at the STIC pictures of a `diag-stic2-` scenario, so one sitting discharges H8-3 and both Phase 7 rows; a later milestone must not book a third act on the strength of the row count.
The picture limb, for a person who wants those extra frames:

```
build/release/runner/ivs-run --content-dir build/release/images --frame-ppm build/h8-3-stic.ppm data/scenarios/diag-stic2-mob-pass.ivss
```

- Expected: exit 0, `report.end 81`, a file of **91599 bytes** with mode `0600` and the same `P6` / `159 192` / `255` header.
- No golden pins this picture, so the size, the mode and the header are its whole deterministic identity; the pixels are what a person judges.

## D10: the physical measurements

The `D10-*` items are held in `data/expected/d10-measurements.ids`, one line per item, `<id> | <discrepancy id> | <what the owner records> | <anchor>`; this page cites that file by path and never restates how many rows it holds, because the row count is the inventory's business and a quoted count is a figure that goes stale.
The procedure is `docs/input/d10-procedure.md`, and `docs/stic/d10-procedure.md` for the `D10-VID-*` items and for `D11-EXEC-03`; the anchor in the fourth column names the section of those documents that the item belongs to.
The third column says what the owner records, and a recorded measurement is a fact about one console under the conditions the procedure asks for.
These items need physical hardware, so no tool on this host can perform them and the ledger row is `not-performed`.

## D10-VID-08: the display strobe and the latch, at swept offsets

This section is the packet for the ledger row `D10-VID-08 not-performed evidence: none`.
Its procedure is `docs/stic/d10-procedure.md` `### stic-strobe`, with `### stic-window-probes` beside it for the gating candidate's window edges, and the row it belongs to in `data/expected/d10-measurements.ids` carries the anchor `#stic-strobe`.
It is a row and not a gate: no criterion of any phase requires its answer, no claim cites it, and an answer recorded here would still carry `evidence: none`.

### The record fields a capture is compared field for field

The names below are the frozen page's own, quoted from `docs/inspection.md` `## The trace file` and from nowhere else, so a capture recorded in the `## Record format` shape of the procedure can be laid beside them field for field.

- An access record, one per bus access: `tick`, `kind`, `addr`, `value`, `wait`, `cycle`, `unit_start`, `unit_end`.
- A step record, one per run-to: `step`, `target`, `end`, `stop`.
- The end record, last in the file: `tick`, `records`, `units`, `steps`, `break_pc`, `break_hits`, `other_pc`, `other_hits`.

### The comparison list

One row per guest. The third column is the trace line that separates the two candidate values, the fourth is the observable line with its shipped value and its rival value, and the fifth is the guest's alternate-value mask as `stic.disc.sweep-diagonal` measured it.

| guest | the field it separates | the trace lines that carry it | the observable line, shipped then rival | the mask |
|---|---|---|---|---|
| `G1` | `stic.reg_window_cpu_cycles` `2000` then `2900` CPU cycles | one `write` record at `addr=0020` whose `tick=` lies strictly inside `8000 < tick < 11600` - 2000 and 2900 CPU cycles at four ticks per cycle - with no earlier strobe in the invocation, plus the `end` record's `tick=`, `records=` and `units=` | registered observable `blocked_writes` `1` then `0` (machine state, with no report line at all, which the packet says plainly); witness `frame 0 displayed` `no` then `yes` | `0xAAAA` |
| `G2` | `stic.access_gating_when_off` `apply` then the windows open while the display is off | one `write` record at `addr=0020` whose `tick=` lies strictly inside `11600 < tick < 15120` - 2900 and 3780 CPU cycles at four ticks per cycle - made with the display latch clear across the frame boundary, plus the `end` record's `tick=`, `records=` and `units=` | registered observable `blocked_writes` `1` then `0`; witness `frame 0 displayed` `no` then `yes` | `0xCCCC` |
| `G3` | the `$0020` READ row of `stic.access_effects`, `none` then `arm` | one `read` record at `addr=0020` and no `write` at that address in the same frame | registered observable `frame 0 displayed` `no` then `yes` | `0xF0F0` |
| `G4` | `stic.display_latch_cleared_each_frame` `1` then `0` | exactly one `write` record at `addr=0020` in the whole invocation | registered observable `frame 0 displayed` `yes` then `yes`, `frame 1 displayed` `no` then `yes`, `frame 2 displayed` `no` then `yes` | `0xFF00` |

### Why the frame value alone does not separate the four

Phase 19 measured that the single-strobe reading of the frame-0 word moves under the gating field as well; its committed stand-in `stic.judge.disc-diagonal-two-fields` rejects that reading at cell `0x2`, bits `0x2`, observed `1`.
A capture must therefore record the access's stamp and the display latch's state beside the frame value: the separation is the pair (stamp, registered observable), never the frame value alone.
The consequence is the first thing a reader will notice, so it is said here: `G1` and `G2` carry the same witness pair, for the reason that one guest writes `$0020` once and the frame word reads the same under both rules, and what separates those two rules is the **stamp band** - `8000 < tick < 11600` for `G1` and `11600 < tick < 15120` for `G2` - together with the display latch's state, so a capture that records no stamp cannot separate them at all.
`G3`'s and `G4`'s registered observables are the frame words themselves, which is why those two rows need no separate witness.
The masks above were measured by `stic.disc.sweep-diagonal` over its sixteen stack-copied cells, so the table is traceable to a committed measurement rather than asserted.

### Status

Status: `G1` `0xAAAA`, `G2` `0xCCCC`, `G3` `0xF0F0` and `G4` `0xFF00` are the four rival candidates; each guest's two values are measured at the default of the other three fields, so every row is a comparison a capture is laid against and none of them is an answer. The row stays `not-performed` because no hardware probe has produced an answer.

### What this packet does not carry

It names trace lines and profile keys only. It carries no digest, no size, no path and no name of any file: a hash establishes identity and not rights, and this row is not about anyone's file.

### No claim cites this row

A claim may not cite this row or the ledger that holds it, and the mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which is demonstrated rather than promised: the committed stand-in `tools/check/controls/claims-handoff-artifact` is run in plan 20-02 and prints `-- FAIL claim-handoff-artifact: CL-0005` and no `claim-dangling-path` for that id, and a copy whose `CL-0005` is repointed to another existing path stops being refused while the other rows are still refused.

## D11: the owner-local system image

The procedure is `docs/owner-images.md` and the helper is `tools/owner-run.sh`.
The images live in the ignored `refs/` directory (`refs/FX-owner-exec.bin` and `refs/FX-owner-grom.bin`); they are never committed, cached, uploaded or loaded by CI, and a tracked path under `refs/` fails the files step.
On a host with no operator image the helper prints exactly

```
SKIPPED owner-run: no operator images (D11)
```

and exits `77`.
That is the state of any host with no operator image, and it is why the ledger row is `not-performed` rather than a gap in the inventory: the item is named, the procedure exists, and no image exists on that host to read.
The owner-local invocation, once the images and the digest lock are in place, is `sh tools/owner-run.sh refs/FX-owner-exec.bin refs/FX-owner-grom.bin`.

## H16-1: a real frontend loading the build-only shared object

The object is build-only: it has no install rule, it is never installed and never shipped, and it is not one of the installed package's paths (`docs/packaging.md`).
From the repository root, with the release preset:

```
cmake --preset release
cmake --build --preset release --target ivs_retro_shim
```

The target is `ivs_retro_shim` and its output name is `ivs_retro`, so the artefact is the shared object that target writes in the preset's own build tree: `build/release/host/libivs_retro.dylib` on this host, `build/release/host/libivs_retro.so` on Linux.

- Compare before and after the frontend is pointed at it, because a rebuild is a different object and its identity says so:

```
cmake -E sha256sum build/release/host/libivs_retro.dylib
ls -l build/release/host/libivs_retro.dylib
```

- The deterministic identity is that digest and that byte size, and nothing about the object is a statement about any frontend.
- The project's own reproducible statement about the object is the nine digest lines its own fake frontend prints. That frontend is `tests/host/ivs_host_harness.c`, whose usage line is the command, and the release preset's object, content directory and no mode flag are all it needs:

```
build/release/tests/ivs_host_harness build/release/host/libivs_retro.dylib build/release/images
```

Those nine lines are what a person with a real frontend can hold their frontend's own answer against; they are the project's answer through the object's entries, not a statement about anyone else's frontend.
What a person judges is whether their frontend accepts the object and presents something from it.
The project states nothing about any frontend: it has no frontend of its own, it offers no compatibility toward any other project's frontend ABI, and a frontend that refuses the object is a fact about that frontend.

## H16-2: an owner image's picture and its sound

The procedure is the three-command route of `docs/owner-images.md` ("The route from the source archive, in three commands"), and its rehearsal transcript is `.planning/ops/RELEASE-OPS.md` section (j), cited by path and section letter rather than restated here.
The route loads the owner's EXEC image, GROM image and wrapped cartridge container through `tools/owner-run.sh`; the images stay in the ignored `refs/` directory and are never committed.

- The deterministic identity of such a run is that run's own report: its loader lines and its outcome, read on the owner's machine.
- It is not any picture or sample file: for a scenario with a `content <role> user` line the runner refuses the frame, video, golden, audio and psg-log output options, so the route writes no file of what the images caused, and no derived file of owner content may be written into the repository. The one exception since plan 23-02 is the build-only presentation limb of `docs/presenting.md`: it writes at most two files the operator names, outside the work tree or under the ignored `refs/`, and never into a tracked path.
- The picture and the sound cannot be judged by this route: they are judged either through the build-only presentation limb of `docs/presenting.md`, which writes at most two files the operator names and presents nothing by itself, or through a frontend that presents them, which is `H16-1`'s act: the object plus the owner's images in a frontend the owner chooses.

What a person judges is whether the picture is the one their program intends and whether the sound is the one it intends.
The project states nothing about either: it names no digest of any owner image, it says no real EXEC, GROM or commercial cartridge is known to behave in any particular way on this core, and a judgement of a picture or a sound is a judgement about one person's observation on one day.

## H16-3: the word order of the owner's flat image

The procedure is the wrap command of that same route, run twice into two containers, once at its default `hi-first` and once with `lo-first`, followed by loading each container and comparing the loader lines and the outcome.
The base address is a required input that the owner states as four hex digits without a prefix, `$4000` to `$FFFF`, and nothing is auto-detected: the tool takes the base and the word order from the command line and reads no other format.

```
build/release/tools/flatwrap/ivs_flatwrap refs/FX-owner-flat.bin 4000 refs/FX-owner-cart.ivsc
build/release/tools/flatwrap/ivs_flatwrap refs/FX-owner-flat.bin 4000 refs/FX-owner-cart-lo.ivsc --word-order lo-first
sh tools/owner-run.sh --cart refs/FX-owner-cart.ivsc refs/FX-owner-exec.bin refs/FX-owner-grom.bin
sh tools/owner-run.sh --cart refs/FX-owner-cart-lo.ivsc refs/FX-owner-exec.bin refs/FX-owner-grom.bin
```

Each wrap prints the digest of the container it wrote, and each run publishes the container's own digest as `slot.cart.sha256`, so the container a run loaded is the container the tool wrote.
What a person judges is which of the two orders makes their image mean what they expect — a judgement of their own dump, not a measurement.
The project makes no statement about any real dump's byte layout: it does not know whether a given flat file matches this container without conversion, and this page does not say that it does.

## H30-1: a real libretro frontend loading the build-only module

The module and its metadata are available in the build tree and the separate player archive. The library install archive excludes both (see `docs/packaging.md`).
From the repository root, with the release preset:

```
cmake --preset release
cmake --build --preset release --target ivs_retro_libretro
```

The target's output name is `ivs_retro_libretro` and its prefix is empty, so the artefact is the module that target writes in the preset's own build tree: `build/release/host/ivs_retro_libretro.dylib` on this host, `build/release/host/ivs_retro_libretro.so` on Linux.
The tracked metadata template is `host/libretro/ivs_retro_libretro.info.in`. CMake copies it byte for byte
to `build/release/host/ivs_retro_libretro.info` beside the module, and a person copies that build-tree pair
into the frontend's own core directory together. Their stems match, so the frontend can keep the pair
together. The runtime `.info` is not tracked, installed or released; the gate's `libretro-info` case reads
the generated copy and checks it against the tracked template.
The two file names the module asks a frontend's system directory for are `exec.bin` and `grom.bin`.
They are file names, not images: the project states nothing about either, names no digest of either, and ships neither.

- Compare before and after the frontend is pointed at it, because a rebuild is a different object and its identity says so:

```
cmake -E sha256sum build/release/host/ivs_retro_libretro.dylib
ls -l build/release/host/ivs_retro_libretro.dylib
```

- The deterministic identity is that digest and that byte size, and nothing about the object is a statement about any frontend.
- What a person judges is whether their frontend accepts the object and presents something from it.
- The project states nothing about any frontend: it has no frontend of its own, it offers no compatibility toward any other project's frontend ABI, and a frontend that refuses the object is a fact about that frontend.

### The precondition is gate-checked, and no second case is built

Three cases already read the **built** artefact on every gate run and compare it to committed ids: `runner-process.libretro.info` (the metadata file parses and its values are the pinned ones), `runner-process.libretro.exports` (the module's exported entry set is exactly the pinned one) and `runner-process.judge.libretro-symbols` (the judgement surface is the pinned one).
That is the precondition this procedure needs, and it is why the two commands above cannot rot into naming an artefact the build does not produce: a gate run fails first, at the names, at the export set and at the metadata parse.
A second case would read the same artefact for a suffix and a directory literal and would add no evidence, so none is built (W27); this milestone is at 189.6 % of its cost ceiling with room −5.02, and a duplicate case is the one trade it cannot make.

## These rows are never a result

A row is never a pass, never evidence and never a claim's support: an answer of yes or no is a handoff result, recorded as `evidence: none` either way, and these three change no exit criterion of any phase.
They are offered, not performed, and a later milestone opens this packet and cites the row instead of asking the owner the same question again.

## When a person does report back

The row's disposition changes and the note names what was judged, the row still carries `evidence: none`, and a claim that wants to rest on the result must be raised by a separate decision — never by editing this packet and never by editing a row's last two tokens.
A reported result is a fact about one person's judgement on one day; the project records it as such and does not promote it to a tier.

## Appended amendment A-24-01 (Phase 24, 2026-11-28): `H16-2`'s "only through a frontend" clause is corrected

**What was believed.** `H16-2` said the picture and the sound "can only be judged through a frontend that presents them, which is `H16-1`'s act". That was true when it was written: the route wrote no file of what the images caused, and a screen or a speaker was the only place a picture or a sound could be met.

**What changed.** Plan 23-02 shipped the build-only presentation limb of `docs/presenting.md` — the target `ivs_present`, no install rule, no archive member — which writes at most two files the operator names, outside the work tree or under the ignored `refs/`. The limb presents nothing by itself: it writes files and stops, so the judgement of a picture or a sound written through it is made by the person who reads those files, and `H16-1`'s frontend act remains the other route. "Only through a frontend" is therefore false, and the clause above is rewritten in place to name both routes.

**What did not change.** The row stays `not-performed` with `evidence: none`, no claim cites it, no exit criterion of any phase rests on it, and `handoffs` is still 9. The correction is a statement about which route a person may take, not a result about anyone's image.

## Appended amendment A-24-02 (Phase 24, 2026-11-28): the D11 line is about a host with no operator image, not about this host

**What was believed.** The `D11` section said "That is the state of this host", which reads as a status for the item rather than as a property of one machine. The item's status is `not-performed` because no hardware probe and no owner image have produced an answer; a host that happens to carry no image is a fact about that host.

**What changed.** The sentence above now says it of any host with no operator image, and the reason it gives — the item is named, the procedure exists, and no image exists on that host to read — is unchanged in substance. The `SKIPPED owner-run: no operator images (D11)` line above it is a verbatim quotation of `tools/owner-run.sh:45` and is left alone: it was true when it was written and it is true now.

**What did not change.** `D11` stays `not-performed` with `evidence: none`, `handoffs` is still 9, and no claim cites the row.

## Appended amendment A-33-01 (Phase 33, 2026-12-01): the opening's "newest ones" clause is corrected, and `H30-1` is added

**What was believed.** The opening said Phase 16's three sections "are this page's newest ones". That was true when it was written and it is not true now: Phase 33 appended `H30-1`, whose section is the newest one, and a later milestone will append another.

**What changed.** The clause above is corrected here rather than edited in place, because records are appended to and never rewritten. The section `## H30-1` follows `H16-1`'s five elements in `H16-1`'s order: membership, the build commands, the artefact path and the two system-directory file names, the deterministic identity, and what a person judges. It cites `runner-process.libretro.info`, `runner-process.libretro.exports` and `runner-process.judge.libretro-symbols` by id as its gate-checked precondition, and it builds no second case.

**What did not change.** The page still states no count of rows anywhere, and this amendment writes none either: the ledger is the inventory, the `claims` step prints the figure as `handoffs=<n>` from that file on every run, and a number written here would be a second copy of a figure that goes stale. `H30-1` is `evidence: none`, it is never a pass and it is never a criterion of any phase. No row of this ledger changed its disposition, and no claim cites any of them.

## H31-1: an operator-local frame in RetroArch

`H31-1 not-performed evidence: none`

The corrected release build reached `frame=5 distinct-colours=9`
with the operator's own system images and cartridge. The build-only
presenter uses the runner's PPM converter. The observed colours are
preview palette entries. The gate exercises an original Lamp Tone
program and rejects a complete one-colour frame under
`runner-process.judge.picture-nonblank`.

For the optional visual check, use the build and frontend setup under
H30-1 and the locally wrapped cartridge route in `docs/owner-images.md`.
Point the frontend to the operator's own system images. The owner can
then judge the picture shown in their own frontend. The recorded
precondition is the named frame above. The owner has yet to perform
the visual check.

## H18-1: the P2 published-occurrence disposition

`H18-1 handed-off evidence: none`

This row is the owner's choice among the three lawful dispositions for the P2
published-occurrence record. Its procedure, the three options and each
consequence live in the owner-packet section of
`.planning/phases/58-rebuild-and-re-derive-the-module-objective-case/58-P2-CENSUS.md`;
the executed-rewrite record in that same file states what was already done and
what a fresh post-rewrite check shows.
Unlike the rows above, this item is a decision rather than a measurement, so it
names no command, artefact or digest: its identity is the recorded choice in the
decision register, and that record carries no name, path or matched text. A later
milestone opens the packet in `58-P2-CENSUS.md` and cites this row instead of
re-asking the owner. The row stays `handed-off` with `evidence: none`, is never a
pass, never evidence and never a criterion of any phase.

## H63-1: the owner-local per-frame displayed table for the reported flicker

`H63-1 handed-off evidence: none`

This row is the owner's local act for the flicker reported against the title cited here only as `SEED-261204-q8m`. The project may never run an owner-local game (D11), so no tool on this host can produce the table; the owner performed the run on 2026-12-10 with `tools/flicker-probe.sh` and the table stays owner-local and uncommitted. The frozen drop rule was applied to it: the table shows blank frames, so the drop rule did not apply and the title-specific transition question is recorded for `VIS-03`; the classification label remains `unknown`. The result is a lead with `evidence: none`, never a pass, never evidence and never a criterion of any phase. [nc]

The procedure is the section "The flicker probe" of `docs/owner-images.md`. The owner runs, on their own machine, from the unpacked tree or the checkout, with the release preset built: [nc]

```sh
sh tools/flicker-probe.sh --preset release --frames <n> --out refs/flicker-table.txt <exec> <grom> [<cart>]
```

where the two required positional files are the owner's own EXEC and GROM images and the optional third is an IVSC cartridge, all kept under the ignored `refs/` directory. If the title reaches the reported flicker only after input, the owner may add `--replay-input <owner-local ivsl log>`, also kept under `refs/`: the log holds input words and no content byte. `--frames` is bounded to 1 through 4096 and the probe runs in batches of at most 16 frames; the table holds one `frame <k> displayed <yes|no|->` row per frame and nothing else. [nc]

### The drop rule

The table is applied by hand, not by the tool: classify mode reads only the committed synthetic reports and is not part of this procedure. The owner counts the rows recorded `yes` (the display was on for the frame) and the rows recorded `no` (it was blank). The rule is stated before the measurement so it cannot be chosen after the result is seen:

- **Zero blank frames** among the displayed frames closes same-defect: the title does not show the flicker the authored mechanism reproduces, and no further action is needed. The Phase 61 display-path fix alone is not evidence for this outcome.
- **Any blank frame**, or an observed cluster of transition frames, is recorded for `VIS-03`, which owns title-specific transition flicker under its own gate. This record does not classify the flicker as a defect; it only says the table shows one.

### The fields the owner keeps

The owner keeps the table and a private note of the profile, the frame count and whether any blank frame appeared. Nothing derived from the images is kept in the repository. No digest, size, path, capture or pixel is part of this row.

### What this packet does not carry

It names the command, the procedure section and the drop rule, and it cites the reported title only by `SEED-261204-q8m`. It carries no digest, no size, no path and no name of any file, and no title name: a hash establishes identity and not rights, and this row is not about anyone's file.

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.

## H64-1: the owner Deck/ES-DE launch and first-run visibility check

`H64-1 handed-off evidence: none`

The owner performed the launch-and-visibility check on 2026-12-18 with RetroArch Flatpak and the published `v0.10.0` asset; the row is `handed-off evidence: none`, never a pass and never evidence. See `.planning/ops/DECK-QA-2026-12-18.md`.

This row is the owner's local act on their own Steam Deck: install the release player asset, open ES-DE and launch an owner-wrapped `.ivsc`, and judge whether the system appears and the picture shows on first run. It needs the owner's hardware, a real ES-DE install and the owner's own images, which no tool on this host may supply (D11), so the agent cannot perform it. The result is a lead with `evidence: none`, never a pass, never evidence and never a criterion of any phase. [nc]

The procedure is the release player archive for the owner's host: unpack it, check it against its own digest file and run its installer, which writes only under `$HOME` and is safe to run again. From the directory that holds the published asset: [nc]

```sh
asset=ivs-v0.7.6-linux-x86_64-libretro &&
tar -xzf "$asset.tar.gz" &&
(cd "$asset" && sha256sum -c SHA256SUMS) &&
sh "$asset/install.sh" --from "$asset" &&
cp <owner-exec-dump> "$HOME/.var/app/org.libretro.RetroArch/config/retroarch/system/exec.bin" &&  # required
{ cp <owner-grom-dump> "$HOME/.var/app/org.libretro.RetroArch/config/retroarch/system/grom.bin" || true; } &&  # optional
"$asset/ivs_flatwrap" <owner-flat-dump> 5000 <name>.ivsc --word-order hi-first &&
es-de
```

The two firmware images are owner-supplied and placed in the frontend's system directory, `$HOME/.var/app/org.libretro.RetroArch/config/retroarch/system/`; the project ships neither, and the `exec.bin` line is required while the `grom.bin` line is optional. The wrapper writes the container the owner names; `es-de` opens the frontend, and the Intellivision system appears with the owner-wrapped `.ivsc` cartridges. The installer merges the project-authored `es_systems.xml` fragment into the ES-DE custom-systems file; whether the frontend uses that entry depends on its custom-system feature and on the entry name matching the overridden system, and the asset checks neither. `--dry-run` prints what it would write, and `--uninstall` removes the files it wrote and strips its system block. [nc]

The result vocabulary is committed here, before the run, so the answer cannot choose its own words:

```
owner-run: not-performed evidence: none
owner-run: reported asset=v0.7.6 result=<launched|no-system|no-picture|error> evidence: none
```

A reported result is written as that second line on its own; it is never a tier, a verdict or a claim, and it changes no release decision.

The block above is one command: each line but the last ends in `&&`, so a failing step stops the rest, and the optional firmware copy is a brace group that cannot stop the chain. The asset it names exists only after publication; an unpublished release leaves the row not performed for the next patch to re-offer. [nc]

### The fields the owner keeps

The owner keeps a private note of the host, the asset tag, whether the system appeared and whether the first frame showed. Nothing from that run is kept in the repository. No digest, size, path, capture or pixel is part of this row. [nc]

### What this packet does not carry

It names the installer command and the check the owner performs. It carries no digest, size or path of any owner image, and no claim: a person's answer of yes or no is a handoff result recorded here as `evidence: none` either way, and it never becomes a claim. [nc]

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.

## H64-2: the owner Deck analog-disc feel and descriptor display check

`H64-2 not-performed evidence: none`

This row is the owner's local act on their own Steam Deck: drive the disc through the analog lane and judge whether the 16 directions feel right under the stick and whether the frontend's control-settings screen shows the generated descriptors. It needs the owner's hardware and a real frontend, which no tool on this host may supply (D11), so the agent cannot perform it. The result is a lead with `evidence: none`, never a pass, never evidence and never a criterion of any phase. [nc]

The procedure is to launch the installed player asset in a real frontend on the Deck, open its control configuration for the Intellivision system, and confirm the descriptor labels appear as the generated `mapped` rows (control name with `IVS_CTRL_` stripped and `_` replaced by a space). Then move the disc through all 16 directions and judge whether each registers under the analog device. Whether a physical Y inversion is needed, and whether the frontend renders the descriptors, are the owner's observations; the asset checks neither. [nc]

### The fields the owner keeps

The owner keeps a private note of the host, the asset tag, whether the descriptors appeared, whether all 16 directions registered and whether any axis needed a physical inversion. Nothing from that run is kept in the repository. No digest, size, path, capture or pixel is part of this row. [nc]

### What this packet does not carry

It names the check the owner performs. It carries no digest, size or path of any owner image, and no claim: a person's answer is a handoff result recorded here as `evidence: none` either way, and it never becomes a claim. [nc]

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.

**Amended 2026-12-11 (Phase 67, plan 03).** Per-title playability is now the Phase 67 remap surface: the generic `remap/ivs-core.rmp` plus the content-stem generator `remap/make-content-remap.sh`. Both title profiles (`profile-a` and `profile-b`) are `declared-not-run` until the owner confirms an action set, so the generic fallback is what the owner tests. This row stays `not-performed evidence: none`: it is never a pass, never evidence, never a criterion and never a claim citation. [nc]

## H64-3: the firmware-missing UX check in a real frontend

`H64-3 not-performed evidence: none`

This row is the owner's local act in a real frontend: load the module with no `exec.bin` and judge whether the frontend surfaces the required firmware and points the owner at the expected path, then load it again with both images present. It needs a real frontend, which no tool on this host may supply, so the agent cannot perform it. The result is a lead with `evidence: none`, never a pass, never evidence and never a criterion of any phase. [nc]

The procedure is to start the frontend with an empty firmware directory for the Intellivision system, confirm it reports that `exec.bin` is required and `grom.bin` is optional from the `.info` declarations, then place both images and confirm the system starts. Whether the frontend's message is clear and whether it names the right path are the owner's observations; the asset checks the declarations, not the frontend's display of them. [nc]

### The fields the owner keeps

The owner keeps a private note of the host, the asset tag, whether the missing-firmware message appeared and whether it named the expected path. Nothing from that run is kept in the repository. No digest, size or path of an owner image, capture or pixel is part of this row. [nc]

### What this packet does not carry

It names the check the owner performs. It carries no digest, size or path of any owner image, and no claim: a person's answer is a handoff result recorded here as `evidence: none` either way, and it never becomes a claim. [nc]

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.

## H87-1: the owner's look at the sixteen colours

`H87-1 not-performed evidence: none`

The owner may look at the sixteen colours in a real frontend. It needs the owner's eyes and a real frontend, so no tool on this host performs it. The answer is a lead with `evidence: none`, never an exit criterion of any phase and never a claim citation. [nc]

Nothing from the look is kept in the repository: no image, digest or path. A later milestone does not ask for it again. [nc]

## H88-1: the owner's look at scrolling

`H88-1 not-performed evidence: none`

The owner may look at scrolling in a real frontend. It needs the owner's eyes and a real frontend, so no tool on this host performs it. The answer is a lead with `evidence: none`, never an exit criterion of any phase and never a claim citation. [nc]

Nothing from the look is kept in the repository: no image, digest or path. A later milestone does not ask for it again. [nc]

## H90-1: the flicker probe packet's one-command owner run

`H90-1 not-performed evidence: none`

This row is the owner's one-command run of the authored strobe-offset probe on the Deck. The packet is committed and the run has not been performed, so the row stays `not-performed evidence: none`, never a pass, never evidence and never a criterion of any phase. [nc]

From the repository root, with the release preset built: [nc]

```sh
sh tools/flicker-sweep.sh --preset release
```

The command builds the probe and images, drives the authored guest headlessly, and writes `refs/flicker-sweep/report.txt`. The `refs/` tree is ignored, so the report is never committed and nothing from the run enters the repository. [nc]

The report carries one row per swept frame in the form `offset <cycles> frame <k> displayed <yes|no|->`, plus a header naming the derivation page and the affine law. It sweeps 18 frames, closing the register window at 2,000 CPU cycles. [nc]

A transition in the report is an observation of the authored guest and this profile only. It resolves no C1 question and no title, and a later milestone does not read it as evidence. [nc]

### What this packet does not carry

It names the command, the artifact path and the row form. It carries no digest, size or committed artifact, and no claim: the answer is a handoff result recorded in the ledger as `evidence: none` either way. [nc]

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.

## H96-1: the physical Xbox labels (single-setup observation)

`H96-1 not-performed evidence: none`

The owner asked the physical Xbox labels of the tested setup to be recorded. They are an observation of one frontend on one setup, not a core contract: the answer is `evidence: none` either way, never a claim and never an exit criterion of any phase. The source is `ops/DECK-QA-2026-12-18.md`; this packet is the public record of it.

| Physical control | Sends |
|---|---|
| View + A | keypad 1 |
| Menu | Enter |
| D-pad | the disc (moves the chef), after `ivs_dpad_first=enabled` |

**Clarification (Phase 101).** Since the default moved to `ivs_dpad_first=enabled`, the option now selects the keypad-first scheme when it is set to `ivs_dpad_first=disabled`. The historical row above answered the option explicitly and is unchanged. [nc]

The environment is the published v0.10.0 asset, on a Steam Deck, through the regular Intellivision ES-DE/RetroArch entry. The native D-pad-first option was disabled for the tested retail cartridge image and a legacy v0.7.3 button shim was still present; Deck QA enabled D-pad-first for the tested cartridge and backed up the shim. The new mapping has not had its one physical confirmation yet.

The core-side equivalents are already pinned in `data/expected/libretro-options.ids`: `dpad-select-b` (`SELECT+B`) sends `KEY_1`, `dpad-start` (`START`) sends `KEY_ENTER`, and the `dpad-*` rows map the D-pad to the disc directions when `ivs_dpad_first=enabled`. `docs/controls.md` speaks in these RetroPad control names and deliberately carries no device observation, so this packet is the only place the physical labels appear.

The one physical confirmation is: with D-pad-first enabled, View + A sends keypad 1, Menu sends Enter, and the D-pad moves the chef. Until that run is reported, the ledger row stays `not-performed`. It names no commercial title (the content is "the tested retail cartridge image on the tested setup"), no digest, no frame and no `refs/` path.

### No claim cites this row

A claim may not cite this row or the ledger that holds it. A single-setup observation is a lead with `evidence: none`, never a compatibility guarantee and never evidence for any profile.

## H97-1: the owner-content sweep run (single local observation)

`H97-1 not-performed evidence: none`

This row is the owner's single local run of the owner-content sweep over the owner's own images. The packet exists and the run has not been performed, so the row stays `not-performed evidence: none`: it is never a pass, never evidence and never an exit criterion of any phase. [nc]

From the repository root, with the release preset built: [nc]

```sh
sh tools/owner-sweep.sh --exec <file> --grom <file> <image>...
```

With the release preset built, the command drives one bounded window per image and writes one ordinal-only report at `refs/owner-sweep/report.tsv`. The `refs/` tree is ignored, so the report is never committed and nothing from the run enters the repository. [nc]

The procedure is: build the runner and the blank probe (`cmake --build --preset release`), run the sweep over the owner's own images, read the report privately, then remove it or keep it under `refs/`. The report carries one row per image, identified by an ordinal only, plus the outcome class, the first load-refusal or fault reason code, the delivered frame count, the blank-frame count and the unknown-memory-map flag; it names no image path, basename, title, digest, frame or pixel. [nc]

### What this packet does not carry

It names the command, the default output path and the row form. It names no owner image path, basename, title, digest or frame: the only path it names is the project's own default output `refs/owner-sweep/report.tsv`. It is a measurement with `evidence: none` either way, never a claim, never a compatibility conclusion, never an exit criterion and never a fault cause. [nc]

### No claim cites this row

A claim may not cite this row or the ledger that holds it. The mechanism is the claim-artifact predicate's refusal of `data/expected/handoffs.ids`, which the committed stand-in `tools/check/controls/claims-handoff-artifact` demonstrates.
