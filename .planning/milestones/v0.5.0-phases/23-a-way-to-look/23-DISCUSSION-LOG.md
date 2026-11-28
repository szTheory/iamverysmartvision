# Phase 23: A Way to Look - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-28
**Phase:** 23-a-way-to-look
**Areas discussed:** none asked — every area was answered by a frozen upstream record or decided autonomously as a reversible technical question

---

## Why nothing was asked

Smart discuss classifies every grey area before presenting it. In this phase all
candidate questions fell into one of two classes:

- **Answered by a record.** The limb's boundary (D-62), its command surface and
  refusal tokens (`v0.5.0-scoping-3-rights-format-packaging.md` §3.2), its rights row
  and naming scope (§3.1), its link-closure proof (§3.3–3.4), its packaging deltas
  (§3.5, §4.4) and its five must-have page contents (ROADMAP criterion 1) are all
  frozen before this phase. Re-asking them would be the "never re-ask what a record
  already answers" defect.
- **Reversible technical.** The seven residual choices are recorded in CONTEXT.md's
  "Decided autonomously" block and in the `[auto]` lines below. Undoing any of them
  is local.

No hard-to-reverse question and no product / UX / preference question was left
unanswered, so no AskUserQuestion call was made and no area was presented.

## Decided autonomously

[auto] [Output content] — Q: "Which frame does the one `.ppm` hold?" → Selected: "the last delivered frame, matching `ivs-run --frame-ppm`'s documented `the LAST delivered frame`" (reversible technical — decided autonomously: one write-site choice, and no golden, claim or test reads the file)
[auto] [Bounds] — Q: "Truncate or refuse at the caps?" → Selected: "refuse, D-21 shape, with the file removed by device and inode identity" (reversible technical — decided autonomously: two constants and their tokens, no consumer)
[auto] [Module layout] — Q: "How is `tools/present/` split?" → Selected: "`present.c` (CLI, containment, refusal order), `present_run.c` (machine drive and capture), `present.h`, plus a `present-sources` writer for `c-build`" (reversible technical — decided autonomously: internal layout, the sources list is the only reader)
[auto] [Refusal order] — Q: "In what order do the refusals fire?" → Selected: "CI, then arguments, then containment, then extension, then existence, then bounds, mirroring `tools/disc-sweep.sh`" (reversible technical — decided autonomously: the tokens are the contract, not the order)
[auto] [Run loop] — Q: "How does it drive the machine without the runner?" → Selected: "`ivs_machine_run` in unit steps with caller video and audio buffers sized from `ivs_info`, the frame read from the slot header and never re-derived" (reversible technical — decided autonomously: implementation shape, held by the import check)
[auto] [Sound format] — Q: "What WAV parameters?" → Selected: "mono 16-bit at 48000 Hz, the runner's documented `--wav-rate` default, via `ivs_refpcm_feed` and `ivs_refpcm_wav_header`" (reversible technical — decided autonomously: one constant, nothing reads the file)
[auto] [Test inputs] — Q: "What do the three committed ids run on?" → Selected: "zero-filled images the case makes at test time, never an owner image" (reversible technical — decided autonomously: test-only construction)

## Claude's Discretion

None. Every answer came from a frozen upstream record or from the reversible-technical
block above.

## Deferred Ideas

- Input driving ("an operator wants to drive the run") — deferred with that reversal condition.
- A `.wav` rate option, a still-frame index, a frame strip or a multi-frame picture — not in the frozen surface.
- A presented file as a handoff row — rejected; `H16-2` already covers the look act and `handoffs` stays 9.
- `ivs-present` in the release archive or the installed prefix — refused by name; a shipped host remains D-49's reversal.
