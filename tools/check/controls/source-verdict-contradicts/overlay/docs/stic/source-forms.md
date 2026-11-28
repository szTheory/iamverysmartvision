# Toy extraction forms (contradiction stand-in)

This overlay submits **all six** committed `no` keys as `basis=prints-rule`, so a verdict join keyed to
a single corpus key cannot pass this suite; it also submits the toy block's **second** `partial` key at
`basis=prints-rule` (a partial upgraded to a rule, refused by its own token) and the toy block's
**first** `partial` key at `basis=prints-part` (the near-miss, accepted, and named in `FORBID` so the
step is proved not to be refusing every form). The `ledger-sha256` line carries a value that is not
this tree's ledger digest, which is the one finding `source-form-not-ancestor` reports.

## Forms

ledger-sha256: 0000000000000000000000000000000000000000000000000000000000000000
toy-candidate: registers-printed basis=prints-rule pages=1 accept=toy-address-printed reject=toy-absent
toy-candidate: color-stack-printed basis=prints-rule pages=1 accept=toy-stack-named reject=toy-absent
toy-candidate: display-enable-printed basis=prints-rule pages=1 accept=toy-enable-control reject=toy-absent
toy-candidate: colors-numbered-printed basis=prints-rule pages=1 accept=toy-color-table reject=toy-absent
toy-candidate: window-lengths-printed basis=prints-rule pages=1 accept=toy-window-length reject=toy-absent
toy-candidate: bus-hold-printed basis=prints-rule pages=1 accept=toy-hold-figure reject=toy-absent
toy-candidate: timing-figure-readable basis=prints-rule pages=1 accept=toy-countable-figure reject=toy-schematic
toy-candidate: backtab-format-printed basis=prints-part pages=1 accept=toy-field-layout reject=toy-address-only
toy-candidate: rows-per-frame-printed basis=unread pages=1 accept=toy-frame-line-count reject=toy-card-rows-only

## Read order

Read the form for a question before opening the page it names.

## What is never written

No page text, no page image and no verdict.
