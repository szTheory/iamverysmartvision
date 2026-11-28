# Phase 23: A Way to Look - Context

**Gathered:** 2026-11-28
**Status:** Ready for planning

<domain>
## Phase Boundary

A build-only, operator-local **present limb**: one binary `ivs-present` (target `ivs_present`, under `tools/present/`) that turns an owner-local run of the operator's own images into at most two operator-named files — one `.ppm` picture and one `.wav` sound — under ignored `refs/` or outside the work tree, and refuses by name anywhere else. It links no runner code, takes no scenario grammar, is never installed and never ships, and the runner's six derived-art refusals stay byte-identical.

**In scope:** `docs/presenting.md` frozen alone in wave 1 with its ancestry proof; the tool and its sources list; three containment/existence/extension refusals each beside its positive; the CI refusal; the bounds; one `data/rights/presented-owner-art.json` row with `rights.ids` and `docs/RIGHTS.md` in one commit; the link-closure id over the built artifact; the D-31 non-regression id; the `pkg-install` selftest, the `release-assets` case and the `c-build` control that keep it build-only.

**Out of scope:** any input driving or replay (deferred with its reversal condition), any window or device output, any scenario argument or scenario parser, any sixth `ivs-run` output option, any fifth `ivs-inspect` subcommand, any change under `runner/`, any installed file, any golden, claim, digest or CI upload that reads a presented file. The four rival display-path rows stay open: a picture appearing is not a picture being right.

**Not a D-31 reversal.** D-62 is the recorded decision. The runner's refusal is not "owner content may never be rendered"; it is "a derived file of owner content may exist only outside every tracked path, and an option that accepts any path cannot guarantee that." `ivs-inspect` already proves that exception for a trace under `refs/`; this limb is the same class with a picture and a sound. D-31's reversal remains an owner decision and this phase does not take it.

</domain>

<decisions>
## Implementation Decisions

> **The `D23-NN` ids are phase-local and carry no provenance.** Smart discuss records decisions
> without ids, but `check.decision-coverage-plan` hard-blocks a phase whose `<decisions>` block is
> decision-shaped and holds no `- **D…-NN:**` bullet, so each decision below is given a local id in
> the parser's phase-prefixed grammar. They are a tracking handle, not a claim: the authority for
> each one is the upstream record it names in its own text (D-62, D-49, D-31, D-21, D-56, D-8, the
> scoping rows, the ROADMAP criteria) or, for `D23-17`–`D23-23`, the reversible-technical block
> itself. Renumbering them changes no decision.

### The limb's boundary
- **D23-01:** One separate binary `ivs-present` (target `ivs_present`) under `tools/present/`, build-only, no install rule, its own sources-list writer for `c-build` — **Reversibility:** costly — the name is cited by `pkg-install`, `release-assets`, the rights naming limb and the sources list, so renaming it is a coordinated four-file change, and making it installed would move `prefix-files` 11 → 12 and open the whole W10 chain (D-49).
- **D23-02:** It links **no** runner code and no internal header: it sizes buffers from `ivs_info`, runs `ivs_machine_run` with video and audio buffers, and converts with the two pure helpers `ivs_frameppm_convert` and `ivs_refpcm` (`ivs_refpcm_feed` + `ivs_refpcm_wav_header`). — **Reversibility:** one-way — a limb that links the runner can reach the runner's own export callbacks for owner content, which contradicts `runner/ivs_runner.h`'s documented "never for a scenario that names owner content"; that is the D-31 regression K3 says to stop on, not to reprice.
- **D23-03:** No scenario argument and no scenario parser: `--exec --grom [--cart] --frames <n> --frame-out <path> --audio-out <path>`, and a positional argument is a usage error. — **Reversibility:** costly — the surface is frozen by `docs/presenting.md`, which is committed before the tool exists, so a later surface change is a recorded deviation from the phase's own oracle.

### The output files and their bounds
- **D23-04:** At most two operator-named files per invocation, each named on the command line, with **no directory option**: one `.ppm` and one `.wav`. — **Reversibility:** costly — a directory option would make "an option that accepts any path" the thing the containment limb exists to refuse.
- **D23-05:** The picture is the operator preview palette, **not** STIC colour data, and it carries that label in the page and in the tool's own header comment. — **Reversibility:** one-way — a palette presented as STIC colour data would be a claim about display colour that no evidence in this project supports (D-8's index plane is the evidence; a hue is not).
- **D23-06:** A picture or a sound a person judges is never evidence: no golden, claim, digest, CI upload or test reads either file. — **Reversibility:** one-way — the first test that reads a presented file converts an operator's judgement into an oracle, which is lesson 34's fourth shape.

### The refusal surface
- **D23-07:** Three tokens, each beside its positive: `present-output-tree` (physical parent inside the work tree and not under `refs/`, whatever the spelling — literal, `..`, symlink; an unresolvable parent refuses), `present-output-exists` (a path that exists, dangling symlink included, left byte-identical), `present-output-extension` (any name not ending `.ppm` or `.wav`). — **Reversibility:** costly — the tokens are the refusal contract the ids assert by exact text.
- **D23-08:** `CI`/`GITHUB_ACTIONS` set is refused before anything else, `disc-sweep`-shaped. — **Reversibility:** reversible in principle, kept because it is the same rule the project already applies to every owner-image tool.
- **D23-09:** Bounds are a **bound, never a truncation** (D-21): a byte cap per output and a frame-count cap, and a passing cap is a harness failure, with the file removed by device and inode identity. — **Reversibility:** reversible — two constants.
- **D23-10:** No new binary extension, no `binary-ext.txt` line, no `.gitignore` line: `ppm` and `wav` are already binary-by-name and already ignored, so the extension limb exists to stop an output being given a **text** extension and staged as text. — **Reversibility:** costly — adding an extension or an ignore line moves three mechanisms that are counted (`binaries-listed`, `hygiene-files`).

### Rights, by name
- **D23-11:** One new row `data/rights/presented-owner-art.json`: `disposition: owner-local-only`, `source: null`, `taken: "nothing"`, tokens `["presented-art", "presented-frame"]`, `item: "a presented picture or sound of an owner run"`. It reuses none of `rendered-frame` (a page render), `save-state` (state) or `inspection-output` (a trace). — **Reversibility:** costly — the tokens are scanned by the naming limb over four prefixes and eight pages (194 files), and `rights.ids`, `docs/RIGHTS.md` and `rights-pinned` 4/4 move in the same commit or not at all.
- **D23-12:** The row, `rights.ids`, `docs/RIGHTS.md` and the naming limb's widened scope land in **one** commit; `rights-pinned` stays 4/4. — **Reversibility:** one-way — a rights row committed after the bytes it governs is the rights-before-bytes inversion W12 exists to prevent.

### The D-31 non-regression proof
- **D23-13:** Four limbs, all already committed, must be shown green **and** the diff empty: the posture pin (`runner-process.record.command-line`, both blocks naming exactly the five options and no log option), the behaviour ids (`frame-ppm-refused-user-content` and `refuse-user.{audio-raw,psg-log-out,audio-wav}`), all three user roles (`cart-user.*`), and `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` empty. `runner/exec.c`'s `frame-ppm-user-content` guard stays before `ex_create`. — **Reversibility:** one-way — a weakened refusal is K3, a stop, not a reprice.
- **D23-14:** The link closure is mechanical: `tools/check/host-symbols.sh` on the built artifact shows no `ivs_runner_*` import, with a stand-in that links the runner and is rejected. — **Reversibility:** costly — it is the only static fact that keeps the limb from becoming a second route into the runner's export callbacks.

### Packaging and counts
- **D23-15:** `data/expected/pkg-install-files.ids` stays **11** with a `pkg-install` selftest asserting the binary is absent; one `release-assets` case (`present-unlisted-member`) refuses an extensionless `bin/ivs-present` archive member and requires the two negative limbs not to fire. — **Reversibility:** costly — an installed or archived binary is the one outcome that turns a look limb into a shipped host.
- **D23-16:** `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9` and the claim count of the exit the tree is in (`claims=29`, `provisional=28` — the tree is in **Exit B**) all hold. Zero new steps, faults or goldens: every capability is an id inside a suite that already runs, a control directory, an in-step selftest, or a registry row. — **Reversibility:** costly — the count-gate contract (D-56) makes a moved count a planning defect.

### Decided autonomously
- **D23-17:** [Output content] Q: "Which frame does the one `.ppm` hold?" → Selected: "the last delivered frame, matching `ivs-run --frame-ppm`'s documented `the LAST delivered frame`" — one write-site choice and nothing reads the file.
- **D23-18:** [Bounds] Q: "Truncate or refuse at the caps?" → Selected: "refuse, D-21 shape, with the file removed by device and inode identity" — two constants and their tokens, no consumer.
- **D23-19:** [Module layout] Q: "How is `tools/present/` split?" → Selected: "`present.c` (CLI, containment, refusal order), `present_run.c` (machine drive and capture), `present.h`, plus a `present-sources` writer for `c-build`" — internal layout; the sources list is the only reader.
- **D23-20:** [Refusal order] Q: "In what order do the refusals fire?" → Selected: "CI, then arguments, then containment, then extension, then existence, then bounds, mirroring `tools/disc-sweep.sh`" — the tokens are the contract, not the order.
- **D23-21:** [Run loop] Q: "How does it drive the machine without the runner?" → Selected: "`ivs_machine_run` in unit steps with caller video and audio buffers sized from `ivs_info`, the frame read from the slot header and never re-derived" — implementation shape, held by the import check.
- **D23-22:** [Sound format] Q: "What WAV parameters?" → Selected: "mono 16-bit at 48000 Hz, the runner's documented `--wav-rate` default, via `ivs_refpcm_feed` and `ivs_refpcm_wav_header`" — one constant and nothing reads the file.
- **D23-23:** [Test inputs] Q: "What do the three committed ids run on?" → Selected: "zero-filled images the case makes at test time, never an owner image" — test-only construction.

### Claude's Discretion
None — the owner delegated no question to discretion in this phase; every recorded answer came from a frozen upstream record (D-62, the scoping §3 rows, the ROADMAP criteria) or from the reversible-technical block above.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `runner/frame_export.h` — `ivs_frameppm_convert`, `ivs_frameppm_bound`, `ivs_frameppm_palette`: **pure** (no I/O, no allocation, no globals), and it is the one file under `runner/` the limb compiles in. It carries the operator-preview-palette sentence the page must repeat.
- `tools/pcm/ivs_refpcm.h` — `ivs_refpcm_init/feed/out_bound/wav_header`, pure integer conversion, already a separate static library (`ivs_refpcm`) that `host/libivs_retro` links. The WAV header is a 44-byte pure helper, so no runner WAV code is needed.
- `core/include/ivs/ivs_machine.h` — `ivs_info` carries `video_format`, `video_width`/`video_height`, `video_slot_bytes`, `video_header_bytes`, `audio_format`, `audio_sample_ticks`/`audio_sample_bytes`; buffers are sized from it, never hard-coded.
- `tools/check/host-symbols.sh` — the import/export checker with `--allow-prefix` (needed because `ivs_san` links ASan/UBSan on the dev preset), used by `runner-process.host.exports` and by controls.
- `tools/disc-sweep.sh` — the operator-local tool precedent: CI refusal first, `TMPDIR` honoured, one `stderr` line per refusal, exit 2.
- `tools/inspect/` — the second build-only binary precedent: its own `CMakeLists.txt`, its own sources-list writer, no install rule, and its page (`docs/inspection.md`) frozen before its first source file.

### Established Patterns
- One page committed before any code under the tool's directory, with `git merge-base --is-ancestor` as the proof (`docs/inspection.md` / plan 18-01).
- Every refusal token has a committed control whose `EXPECT` names the token and whose stand-in plants the defect, plus a positive limb so a limb that refuses everything fails.
- Every capability is an id inside an existing suite: no new gate step (`steps=38`), no new fault (`faults=238`), no new golden (`goldens=29`).
- Build-only tools are absent from the eleven-file prefix and refused as an archive member by an extensionless `bin/<tool>` member case.

### Integration Points
- `tools/check/steps/c-build.*` — the sources list: a tracked source not compiled is `c-build-unlisted-source`, so `tools/present/*.c` needs its writer or the step refuses.
- `tools/check/release-assets.sh` — the extra-member limb plus its negative limbs; the new case goes in `release-assets-selftests.ids`.
- `tools/check/pkg-install*` — `check_inventory` over a copy of the prefix; `present-absent` is the new in-step case.
- `tools/check/files.cmake` + `rights-lib.cmake` — the naming limb's prefix/page scope and `rights-pinned.ids`.
- `tests/runner/` (`runner-process` suite) — where the `present.*` process ids and the D-31 non-regression id live; they run the built binary, never an owner image.

</code_context>

<specifics>
## Specific Ideas

- The page's five frozen contents, quoted from ROADMAP criterion 1: the command surface, the containment rule, the "operator preview palette, not STIC colour data" label, the sentence "a picture or a sound a person judges is never evidence", and the statement that the limb is not a D-31 reversal.
- The three committed ids run on **zero-filled files the test makes** — the phrase is criterion 2's own, and it is what keeps an owner image out of CI.
- The audio limb may be dropped while the frame limb lands; a limb that cannot be built without linking the runner is **dropped, not shipped**.
- The tool's own vocabulary must not collide with the two rights tokens: measured at HEAD over the 193 scoped files, `presented-art` and `presented-frame` both read 0. Anything containing `preview` was rejected because it already fires in scope.

</specifics>

<deferred>
## Deferred Ideas

- **Input driving** ("an operator wants to drive the run"): deferred with that reversal condition. This phase presents a run, it does not play one.
- **A `.wav` rate option, a still-frame index option, a frame strip or a multi-frame picture**: not in the frozen surface; a later milestone re-opens the page if an operator asks.
- **A presented file as a handoff row**: rejected — `H16-2` already covers the look act and `handoffs` stays 9.
- **`ivs-present` in the release archive or the installed prefix**: refused by name in this phase; a shipped host remains D-49's reversal and an owner decision.

</deferred>
