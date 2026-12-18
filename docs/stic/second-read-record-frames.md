# STIC hand-derived frames second-read record

Tier: `source-expectation, second-read` (never an independent implementation comparison).
Date: 2026-11-12.
Readers: two isolated model readers (`stic-blind-frames-a` for F-A1..F-A5, `stic-blind-frames-b` for F-B1..F-B3, F-D1 and F-D2), from blinded copies holding the frame header up to the line `plane` (the 96 pixel rows and the `sha256-text` line removed).
Frames read: 10.
Frames identical to the committed plane (all 96 rows): 10.
Answered `unknown`: 0. Disagreements: 0.
Scope: the headers carry the decoded card fields (foreground, background, type, card), so this reading re-derives the plane (card geometry, bit order, zero stand-in cards, Color Stack advance, the cut-off column) from the header and the stated conventions; the BACKTAB bit decode is the cards literal's job (see its record).

Limits: the same model family read the same pages, so a shared misreading stays possible; this is a cross-check of the committed oracle file, not evidence about hardware. All register, card-field and window facts remain tier 4 or `unknown-default-chosen` (C86 onward stay open). The reader's derived file is kept in the gitignored `build/review/derived/` only; one reader handled the whole family (frames: five frames per reader).

## The 192-row second read (2026-12-18)

Tier: `source-expectation, second-read` (never an independent implementation comparison).
Date: 2026-12-18.
Frames read: 26 (F-A1..A5, F-B1..B3, F-D1, F-D2, F-M0..M9, F-S1..S6).
Planes identical to the committed literal (all 192 rows, every published column): 26.
Answered `unknown`: 0. Disagreements: 0.

Readers and isolation form: no fresh isolated reader was available to this harness — the executing agent has no subagent-spawn tool — so the read is one pass by the executing agent under an enforced order: the 26 blinded copies were built first (each the header lines up to the line `plane` with the `sha256-text` line and the pixel rows removed, plus, for the MOB frames, the authored MOB input words, the authored GRAM card bytes and one `delay` line), and the 26 derived planes were written into `build/review/derived/frames-<id>.txt` before the committed literals were opened for the row-by-row diff. The executing agent's own context had already read the F-A1 and F-M8 committed literals while amending the protocol in task 1, so this is a re-derivation under an enforced order and no independence is claimed. The reader was never resumed and no derived file was edited after the diff.

Scope: the 192-row plane, derived from the blinded header inputs and the protocol's stated conventions (BACKTAB word decode, card geometry and bit order, zero stand-in cards, Color Stack advance, the cut-off column, the object-field origin, the MOB size/zoom/flip/card/colour decode, the delays, the exposed fill and the border-extension strips). The `sha256-text` key was withheld and is not re-derived; the even-line sampling hash is the row-16..191 identity of the transform, not this read's subject.

MOB-input note: the MOB frames F-M1..F-M9 carried authored `mobinput` words and GRAM card bytes, never the derived `mob` record. The rectangles and counts the reader derived from those words match the committed records exactly: F-M1 `0 150 180 9 12 color=4 pixels=76`; F-M2 `0 24 48 16 32 color=4 pixels=288`, `1 64 48 16 32 color=5 pixels=288`, `2 104 48 16 32 color=6 pixels=288`; F-M3 `0 20 40 8 64 color=4 pixels=288`, `1 24 56 16 32 color=5 pixels=488`, `2 76 96 16 16 color=9 pixels=144`; F-M4 `0 8 16 12 8 color=4 pixels=72`; F-M5 `0 63 80 16 16 color=4 pixels=144`; F-M6 `0 60 86 16 16 color=4 pixels=144`; F-M7 `0 62 86 16 16 color=4 pixels=144`; F-M8 `0 24 48 16 8 color=4 pixels=72`; F-M9 `0 40 48 8 16 color=4 pixels=72`. F-M0 has no MOB. The two F-M7 `unknown` rectangles stay declared and those positions were excluded from the comparison (`0 0 2 192`, `2 0 157 6`).

Limits: as in the 2026-11-12 section, and in addition this pass is not an isolated read (one enforced-order pass by the executing agent, whose context had seen two committed literals) and it shares one model family with the author, so a shared misreading stays possible (C43); agreement is a cross-check of the committed oracle file, never evidence about a console and never a hardware claim. The plane model used here (object-field origin, MOB decode, delays and strips) is stated as convention in `docs/stic/second-reader-protocol.md`; it is a project-rule reading of one tier 4 lineage, not a printed-page fact, and C105 stays open.
