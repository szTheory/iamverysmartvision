# The reported flicker: classification record

This page is the committed record of Phase 63's classification of the flicker reported against the title cited here only as `SEED-261204-q8m`. It classifies the **mechanism** the flicker can come from, quantifies that mechanism with project-authored guests, and names the owner act and the D10 resolver that would settle the title itself. It claims no title behavior and carries no title count and no title name.

## Method and schema

Per-frame observation is reduced to one word per frame: `yes` (the display was on for that frame), `no` (it was blank) or `-` (the frame was never delivered). The record's schema is the pure classifier's (`tests/video/video_flicker.c`): `frames`, `blank`, `content`, `missing`, `blank-runs`, `content-runs`, `transitions`, `first-blank`, `last-blank`, `terminal-blank`, `pattern` (one letter per frame: `B` blank, `C` content, `M` missing), `match`, and `flags`. The per-index decision rule is fixed: [nc]

- expected content observed as missing (`-`) -> `dropped-frame`;
- expected content observed blank (`no`) with no later expected content -> `stalled-transition`;
- expected content observed blank with later expected content -> `extra-blank`;
- expected blank observed as content -> `unexpected-content`;
- otherwise -> `none`.

The same schema and flags are printed by `tools/flicker-probe.sh --classify` over the committed synthetic reports under `tests/flicker/reports`, which are image-free test inputs. That mode is the classifier's stand-in on a text report, not a route for an owner run: a real runner report carries non-assert lines and is refused by the synthetic grammar, and the owner applies the drop rule below to the probe's durable table instead. The classification vocabulary is exactly: **same defect**, **authentic guest intent**, **policy default**, **host presentation**, **unknown**.

## The authored mechanism

Four authored, project-owned scenarios drive the display-enable strobe through the machine path and assert hand-derived `displayed` vectors and per-frame content-versus-border pixels (`data/scenarios/diag-flicker-1-{steady,skip,late,early}.ivss`, derived before the first run in `docs/video/diag-flicker-1-derivation.md`). An in-process case (`stic.window.reg-edges`) reads the blocked-write counter and the display latch at the exact register-window boundary, because the runner report has no blocked-write key. Since Phase 89 `tools/flicker-probe.sh --counts` reads the counter per frame through the public API (`docs/video/diag-flicker-1-derivation.md` section (e)). [nc]

The boundary has five limbs: before open (`S_k - 4`), at open (`S_k`), last inside (`S_k + reg_window_ticks - 4`), at close (`S_k + reg_window_ticks`), after close (`S_k + reg_window_ticks + 4`). Two of them are the ones a first reading confuses, so they are named here once:

- **early** is the *before-open blocked* limb: the strobe lands just before the register window opens and its write is dropped, so the frame stays blank.
- the **accepted twin** is the distinct *last-inside* limb: the same stamp relation placed just inside the window is accepted, so the frame is displayed. It is not the early limb and is not the late limb.

The census below is the frame-9 `$0020` question, and every figure is an **authored count** of the project's own guests, never a count of the reported title:

- late write, out of window: `blocked_writes 1`, frame blank;
- accepted last-inside twin: `blocked_writes 0`, frame displayed.

That pair is what makes the register-window boundary a live mechanism rather than a narrative: the same write moves from dropped to accepted by its stamp alone, and only the blocked counter (not the displayed word) distinguishes the early limb, whose displayed vector is masked.

The mechanism is also proven at the seams around it: the core-to-host path delivers one-to-one (`runner-process.host.delivery-1to1`: every delivered XRGB word of all 13 frames equals the hand-derived plane through the one project palette, with `runner-process.judge.host-delivery-1to1` failing at exactly one shifted coordinate), so a display difference is localized to the adapter and not left as "something in the pipeline".

## The drop-rule disposition

The title verdict is decided by an owner act, not by an agent, so the rule is committed before the measurement:

- **Zero blank frames** in the owner table among displayed frames closes **same-defect**: the title does not show the flicker this mechanism reproduces. The Phase 61 display-path fix alone is **not** evidence for this outcome.
- **Any blank frame**, or a cluster of transition frames, is recorded for `VIS-03`, which owns title-specific transition flicker under its own gate. This record classifies the mechanism only; it does not assert the title flickers.

## The D10 resolver

The hardware-level question behind the mechanism is the display latch's persistence and strobe semantics. The resolver is `D10-VID-08` (the display strobe and the latch, at swept offsets), supported by `D10-VID-06` and `D10-VID-03`. D10 remains open and unperformed: this phase names the resolver and does not answer it, and no tool on this host can (it needs physical hardware).

## The handoff

The title table itself is handoff `H63-1`, recorded `handed-off` in `data/expected/handoffs.ids` with its packet at `## H63-1` in `docs/handoffs.md`. The owner performed the run on 2026-12-10 with `tools/flicker-probe.sh` in run mode against their own images and applied the drop rule above to the durable table; the result is a lead with `evidence: none`, and `VIS-03` stays deferred. Agents do not run owner-local games (D11), so this phase records the handoff honestly rather than claiming the title run. [nc]

## Current classification

**unknown.** The mechanism is classified and quantified with authored evidence, and the resolver and the owner procedure are named, but the title itself has not been observed, so no label among same-defect, authentic guest intent, policy default or host presentation is asserted for it.

## No title counts, no title name

This page carries no count of the reported title and no title name; it cites the title only as `SEED-261204-q8m`. Every figure above is an authored count of a project-owned guest. The rights posture is the `displayed-table` ledger row (`owner-local-only`, `taken: nothing`): the owner table is written only under `refs/`, is never committed, cached, uploaded or run by CI, and is counts and flags only.

## The owner run (appended 2026-12-10)

The owner performed `H63-1` on 2026-12-10 with `tools/flicker-probe.sh` against their own images under `refs/`. The table is owner-local and uncommitted; only its qualitative disposition is recorded here, with no title count, byte, digest, capture or name.

The frozen drop rule was applied to the table: it shows blank frames, so the zero-blank **same-defect** close did not apply, and the observed blank/transition pattern is recorded for `VIS-03`, which owns title-specific transition flicker under its own gate. The classification label remains **unknown**: the authored mechanism and the owner observation together make the register-window/`$0020` policy the leading candidate rather than the graphics-RAM gate, but that is not asserted for the title without the D10 resolver and the `VIS-03` analysis. The result is a lead with `evidence: none`; it changes no claim, package or release member.

## The observation protocol (appended 2026-12-19)

This section is an **observation protocol**, not an explanation of flicker. It adds no mechanism, closes no C1 question and tunes no default: C1 stays open at tier 4, no golden is pinned (`goldens=29`) and no default is tuned. [nc]

The protocol compares the same frame at three rungs, each classifying its own frames as uniform or not:

- the **runner** rung reads frame k from `ivs-run --video-raw`, whose slot header carries the frame index;
- the **callback** rung reads frame k and the PCM stream from `ivs_libretro_probe --mode capture-k`;
- the **frontend** rung reads the pinned headless capture's frame image and PCM.

A rung classifies a frame as uniform when fewer than two palette indices are present and records the count. One misaligned control runs in the same pass: runner frame 3 against frontend frame 4 must **mismatch**, so a comparison that cannot fail is refused by name rather than recorded. The lane's counts on the authored `demo-lamp-tone-pass` scenario are a separate authored measurement and are never conflated with the owner observation below. [nc]

### The owner's 21-uniform-frame observation

On **2026-12-18** the owner observed **21 uniform frames** in a post-start window of the tested retail cartridge image on the tested setup (the content is unnamed here; the source is `.planning/ops/DECK-QA-2026-12-18.md`). The first-pass environment was a **Steam Deck** running the **published v0.10.0** through **RetroArch Flatpak**. This is an owner observation with `evidence: none`, recorded once: it is never re-derived as a golden, never a claim, and never a project-derived title count. The page's earlier "No title counts, no title name" rule forbids a project-derived count of the reported title; the 21 here is the owner's observation count with `evidence: none`, which is a different thing. [nc]

The owner's **second pass** on the same day is recorded separately and does not carry the 21 count: through the regular Intellivision ES-DE entry the ladders rendered clearly and flicker was still perceived. That is a separate observation, not the 21 count and not a claim. [nc]

The citation limit is exact: this is an observation protocol, never an explanation of flicker, never a C1 closure and never a tuned default. [nc]
