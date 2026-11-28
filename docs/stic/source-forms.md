# The extraction forms

A form is the written answer to one question, fixed before the page that would answer it is opened.
It names the document that would settle the question, the question key the verdict block in
`docs/stic/reference-notes.md` already carries, the basis the answer is expected to rest on, the pages
that would carry it, and the shape that would settle the question each way. Writing it first is the
whole point: a form written after the read is a fitted answer, and the only things standing between the
two are the digest pin on this file and the ancestry relation between this file's commit and the read.

Every form below carries `basis=unread`, because nothing has been read for this phase. A form is a
pre-registration; a form that claimed a basis would be a claim submitted before its evidence. The
`ledger-sha256` line names the digest of `data/sources/candidates.json` at the moment the forms were
registered, so a form set that outlived an edit to the closed list is refused rather than believed.

## Forms

ledger-sha256: 44bb3516f8de6e62a5d5e2acf86b286baaea1d75c36094e159befec22a1cf597
gi-1980-catalog: registers-printed basis=unread pages=191,192,193 accept=register-address-and-bit-field reject=no-register-address
gi-1982-catalog: backtab-format-printed basis=unread pages=470 accept=word-field-layout reject=address-and-extent-only
gi-1980-catalog: color-stack-printed basis=unread pages=191,192,193 accept=stack-name-and-count reject=no-word-stack
gi-1982-catalog: display-enable-printed basis=unread pages=462,463,464 accept=program-visible-enable-control reject=sr1-event-only
gi-1980-catalog: colors-numbered-printed basis=unread pages=191 accept=numbered-color-table reject=count-only
gi-1982-catalog: window-lengths-printed basis=unread pages=464 accept=window-length-in-a-named-unit reject=no-length-printed
gi-1980-catalog: bus-hold-printed basis=unread pages=193,199 accept=hold-duration-or-cycle-count reject=no-hold-figure
gi-1982-catalog: rows-per-frame-printed basis=unread pages=462 accept=frame-line-count reject=card-rows-only
gi-1980-catalog: visible-geometry-printed basis=unread pages=191 accept=grid-and-visible-extent reject=no-geometry
gi-1982-catalog: timing-figure-readable basis=unread pages=464 accept=countable-sync-figure reject=schematic-only

## Read order

Read the form for a question before opening the page that would answer it, and read the pages in the
order the form lists them. Answer in the verdict block in `docs/stic/reference-notes.md`, which is the
one place a verdict is kept; never restate a verdict here.

Appended after 2026-11-28:

Every line of the block above is judged under ONE grammar, whether it is one of the ten committed
lines or a line appended later, and that grammar is the whole of what the `sources` step checks: the
`<slug>: <question-key> basis=<word> pages=<comma-separated numbers> accept=<slug> reject=<slug>`
shape, at most 40 words, and no quotation mark of either kind. The word and quotation rules are
checked BEFORE the shape, which is the only order in which they can fire: a line that satisfies the
shape carries seven whitespace-separated tokens. A line that is too long or carries a quotation mark
is therefore refused as page text whatever else is wrong with it.

Two rules an earlier revision of this page stated are NOT implemented, and this page no longer claims
them: a count of the `SRC-` ids a line carries, and a rule that a line carries exactly one page
number. The block above is frozen by the digest pin, so a grammar narrowed or widened here is a
visible diff; a rule the checker does not implement is a sentence the gate cannot see, which is why
it was removed rather than left standing (phase-21 code review, REVIEW.md M-04).

## What is never written

No page text, no page image, no scan and no quotation. No paraphrase of a page. No claim, and no
verdict: a verdict belongs in the verdict block, which this page cites by key and never copies.

The shape rules stated above are the whole of the grammar the `sources` step enforces on this block,
and they bind every line of it, not only lines appended later. Nothing in this page is a licence to
widen them, and nothing in it records what a page printed, because no page was opened to write it.
