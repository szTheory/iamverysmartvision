# Toy extraction forms

The known-good control tree's frozen extraction forms. Three forms on three distinct question keys,
one per basis the positive run needs: a part on a `partial` key (accepted), `not-printed` on a `no` key
(accepted), and `unread`, which requires nothing and is accepted on a `yes`.

## Forms

ledger-sha256: 7c3954c6bf68cabeea3f4c58f938c8e442678bf9795f7736c98c31ec0720ee13
toy-candidate: backtab-format-printed basis=prints-part pages=1 accept=toy-field-layout reject=toy-address-only
toy-candidate: registers-printed basis=not-printed pages=1 accept=toy-still-absent reject=toy-address-appears
toy-candidate: rows-per-frame-printed basis=unread pages=1 accept=toy-frame-line-count reject=toy-card-rows-only

## Read order

Read the form for a question before opening the page it names.

## What is never written

No page text, no page image and no verdict.
