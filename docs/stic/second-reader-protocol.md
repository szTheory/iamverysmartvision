# STIC literal and frame second-reader protocol

This protocol is for an isolated reader that re-derives one family of the Phase 6 oracle files (the register literal, the card bit roles, the ten hand-derived frames or the geometry facts), and for the orchestrator that starts those readers.
It holds no expected value.
The sources are the STIC and system RAM pages of the 1980 General Instrument catalog (`SRC-gi-1980-catalog`, pdf 191-193 and 199, with the same text in `SRC-gi-1982-catalog`, pdf 462-464 and 470), which describe the part for tier 1 structure only, and three community wiki pages with five word-format figures (`SRC-intv-wiki`), so the reading is a cross-check of the committed files and never evidence about a console.

## Purpose

An isolated reader re-derives the content of one family from the sources and the stated conventions, without seeing the committed values, citations or derivations.
The orchestrator diffs the result with the committed file row by row; a disagreement is resolved from the source, written in the note of the literal and counted.
The record of the reading says `source-expectation, second-read` and never `independent-implementation-comparison`, because the same model family reads the same pages and a shared misreading stays possible (C43).

## Allowed inputs

This list is exhaustive.
1. The reader's own blinded copy under `build/review/blind/`, made by the orchestrator: for the register literal and the card bit roles, the grammar header of the literal with no data rows; for each frame, the header lines of the frame file up to and including the line `plane` and nothing after it (the 192 pixel rows are removed, for example with a `sed` that prints the header lines and drops everything after the `plane` line). The frame copy holds the header lines with the `sha256-text` line removed as well as the pixel rows: the key is a commitment to the sampled answer and a reader that saw it could match the hash instead of deriving the plane, so the 2026-11-12 record already removed it; for the geometry, the key list of the grammar header.
2. The page renders and saved pages under the gitignored `refs/`: the catalogs `refs/SRC-gi-1980-catalog.pdf` and `refs/SRC-gi-1982-catalog.pdf` (pdf 191-193, 199 and 462-464, 470 only; a missing render may be made with `pdftoppm -r 150` into `refs/pages/`), and the saved community pages and figures under `refs/stic/` (`stic-15008.html`, `memmap-14847.html`, `backtab-14739.html` and the five `Stic_*.png` word-format figures).
3. This protocol, including the conventions below.

Nothing else may be opened, searched or recalled for a value.

## Forbidden inputs

- Everything under `.planning/`, `data/`, `core/`, `runner/`, `tests/`, `cmake/` and `tools/`, in particular the committed literals, the rule file, the frames and the profile.
- `docs/stic/reference-notes.md`, `docs/stic/timing-notes.md`, `docs/video/` and `docs/time-base.md`, because they state the readings and the derivations.
- The output of any other reader and the git history of any path.
- Any emulator, assembler or disassembler, its source or its output, including other repositories on the machine.
- Web searches for expected values.

## Conventions that are given and not derived

- A card is 8 x 8 pixels; pattern byte y of a card is pixel row y from the top; bit 7 is the leftmost pixel; a 1 bit shows the foreground index and a 0 bit the background index.
- A card with no `gram` line in a frame, and every graphics ROM card, is all zero (a zero stand-in image).
- The plane is 12 x 20 cards, 192 rows; display row d owns TV lines 2d and 2d+1, so plane line L is TV line L. The 8th pixel of a column 19 card is not displayed and is written `-`; every row is written as 20 groups of 8 symbols separated by one space, hex digits 0-9A-F.
- BACKTAB cell (r, c) is the word at address 0200 + 20 r + c; bits 15 and 14 of a word are not used.
- In Color Stack mode the stack position is 0 at the start of the frame, advances by one (mod 4) before a card is drawn when its advance bit is set, is never reset by a row, and a column 19 card advances it too; the background of a card is the stack entry at the position after its advance.
- Colored Squares is not used in any frame.
- A BACKTAB word is masked to 14 bits. In Foreground/Background mode bits 2 to 0 are the foreground colour, bits 9, 10, 13 and 12 give the background colour as 8 b12 + 4 b13 + 2 b10 + b9, bits 8 to 3 are the card number (low six bits), and bit 11 selects graphics RAM (1) or ROM (0). In Color Stack mode a word with bit 12 set and bit 11 clear is a Colored Squares card; otherwise bit 13 advances the stack before the card is drawn, bits 2 to 0 plus 8 times bit 12 are the foreground colour, bits 10 to 3 are the card number (all eight bits for a ROM card), and the background is the stack entry after the advance; the stack position starts at 0 each frame.
- A moving object is decoded from its three authored register words. The X word bits 7 to 0 are the X coordinate (0 disables the object), bit 9 is the visible bit and bit 10 doubles the width (zx 2). The Y word bits 6 to 0 are the Y coordinate, bit 7 is the tall bit, bits 9 and 8 are the Y size code (lpr = 1, 2, 4 or 8 TV lines per pattern row), bit 10 is the X flip and bit 11 the Y flip. The attribute word bits 2 to 0 plus 8 times bit 12 are the colour, bits 10 to 3 the card number, bit 11 selects graphics RAM (1) or ROM (0), and bit 13 is the priority (no frame is given with it set). An object is 8 pattern rows, or 16 in tall mode from the even card and then the odd card; the X flip reverses the pattern columns and the Y flip the pattern rows, and the zoom applies after the flip. With the object field 8 positions left of and 8 above the plane, pattern column c covers plane columns X - 8 + zx c to X - 7 + zx c + zx - 2 and pattern row r covers TV lines 2 (Y - 8) + lpr r to 2 (Y - 8) + lpr r + lpr - 1. A set pattern bit is a visible pixel of the colour; a clear bit shows what is behind. Where two objects coincide the lower index is shown, whatever the priority bit; an object with the priority bit clear is in front of every card pixel.
- Horizontal delay h (register $30, three bits) moves every card and object pixel h columns right and vertical delay v (register $31) moves it 2 v TV lines down; content past the right or bottom edge is not published. The exposed columns and TV lines hold the border colour, unless an extension strip covers them.
- Border extension (register $32): bit 0 paints plane columns 0 to 7 of every row with the border colour and bit 1 paints the first 16 TV lines of every column, after cards, objects and delay, so everything under a strip is hidden; the cut-off column is never painted.
- For a frame whose plane depends on a moving object, the blinded copy replaces the derived `mob` record with authored input lines, one per object, carrying the MOB index, the X word, the Y word and the attribute word (for example `mobinput 0 0620 0620 080C`); the reader derives the rectangle and the pixel count itself from the words, the card bytes and the rules above. The words are copied from the project-authored scene and are inputs, never an expected value. The `unknown` records stay, because they declare positions that no rule fixes; those positions are written `-` and excluded from the comparison.

## Output

The reader writes exactly one file, once, at the end of its work, under `build/review/derived/`:
- register literal: `regs-<n>.txt`, one line per address 0000..003F in the grammar of the blinded header with the columns it can fill from the sources (`role`, `class`, `src`, `tag`); the columns `w` and `r` are answered `w=unknown r=unknown` when no source states them (they are defaults, C81 and C86);
- card bit roles: `cards-<n>.txt`, one line per variant and bit (64 lines) in the grammar of the blinded header;
- frames: `frames-<id>.txt`, the 192 plane rows of one frame, derived from the header inputs only;
- geometry: `geometry-<n>.txt`, one line per key of the blinded key list.
A fact that no page states is answered `unknown` with the missing fact in a trailing note, never with a guess; an ambiguous figure is written down with the reading chosen and the alternative.
The reader may report a derived `mob` rectangle and pixel count as a trailing note, separate from the 192 plane rows; the note is not part of the plane and a disagreement in it is resolved from the source like any other.
The reader reports only that it finished and how many lines it wrote.

## Orchestrator procedure

1. Plan 06-01 is complete and the gate is green; the blinded copies are built into `build/review/blind/`.
2. Spawn one fresh subagent per file with no prior conversation, whose prompt contains only the blinded copy path, this protocol's path and the instruction to follow it exactly; run them in parallel batches of at most 4; pass no committed value, plan text, SUMMARY text, CONTEXT text or other readers' output.
3. After each batch check that each output exists and has the expected number of lines; replace a failed reader with a new fresh subagent, never by resuming it.
4. Diff each derived file against the committed file, resolve every disagreement from the sources, record the counts in `docs/stic/second-read-record-<family>.md` and never edit a derived file afterwards.

## The page-reading family (appended 2026-11-27)

This section is appended to the page above and changes nothing in it. It names the inputs and the
output of the second family, the one that re-derives the four display-path answers of
`data/sources/verdict.json` rather than a Phase 6 oracle file.

**Blinded input.** The page render only: the pages the four questions name, 1980 pdf 191, 192, 193 and
199 and 1982 pdf 462, 463, 464 and 470, rendered at 150 dpi with
`pdftoppm -r 150 -png -f <n> -l <n> -singlefile` into the ignored `refs/pages/`. Nothing else.

**Forbidden inputs.** The committed verdict block of `docs/stic/reference-notes.md`, the forms page
`docs/stic/source-forms.md`, the verdict record `data/sources/verdict.json`, the output of any other
reader, and the git history of any path. The block is the answer being checked, so handing it to the
reader makes the check a copy of itself.

**Output.** One line per question, `<key>: (yes|no|partial) (pdf <n>)`, written into
`build/review/derived/page-reading-<n>.txt` before the committed block is opened, plus one note file
naming the pages read and the reason for each answer in a sentence that restates nothing a page says.
A page that prints none of it is answered `no` and nothing else is written. No page text, no page
image, no scan and no OCR dump is written anywhere, and nothing derived from a page is committed
beyond the row's one word, its page number, its field list and its dated note.

**Resolution rule.** A disagreement is resolved from the page and recorded: the row's `verdict` is
`resolved`, its `note` says what disagreed and which value stands. A `resolved` row blocks the rule
for that field and for no other field, so it is a finding about one question and never about the
phase.

**Isolation level is recorded, never assumed.** If the pass is not one fresh isolated reader per
family, the instance's `reader` string says which property it has: an enforced order with the answer
written first, and no isolation, is written as exactly that. A single pass that carried the expected
answer in its own context records a re-derivation under an enforced order and makes no independence
claim.
