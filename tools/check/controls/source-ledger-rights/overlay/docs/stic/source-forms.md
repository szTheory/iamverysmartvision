# Toy extraction forms

The known-good control tree's frozen extraction forms. Three forms on three distinct question keys,
one per basis the positive run needs: a part on a `partial` key (accepted), `not-printed` on a `no` key
(accepted), and `unread`, which requires nothing and is accepted on a `yes`.

## Forms

ledger-sha256: 99d95050b5e9209fe5ea55d53e07a708f21d538230327e1f2838f545418f9c80
toy-candidate: backtab-format-printed basis=prints-part pages=1 accept=toy-field-layout reject=toy-address-only
toy-candidate: registers-printed basis=not-printed pages=1 accept=toy-still-absent reject=toy-address-appears
toy-candidate: rows-per-frame-printed basis=unread pages=1 accept=toy-frame-line-count reject=toy-card-rows-only

## Read order

Read the form for a question before opening the page it names.

## What is never written

No page text, no page image and no verdict.
