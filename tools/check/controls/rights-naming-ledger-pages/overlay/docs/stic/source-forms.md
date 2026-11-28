# Toy extraction forms

The known-good control tree's frozen extraction forms. Three forms on three distinct question keys,
one per basis the positive run needs: a part on a `partial` key (accepted), `not-printed` on a `no` key
(accepted), and `unread`, which requires nothing and is accepted on a `yes`.

## Forms

ledger-sha256: c7c3b6856b1bd3b3f0cd6b8c01cda95679d3c47fc2436dc932d92b0b9f8443d6
toy-candidate: backtab-format-printed basis=prints-part pages=1 accept=toy-field-layout reject=toy-address-only
toy-candidate: registers-printed basis=not-printed pages=1 accept=toy-still-absent reject=toy-address-appears
toy-candidate: rows-per-frame-printed basis=unread pages=1 accept=toy-frame-line-count reject=toy-card-rows-only

## Read order

Read the form for a question before opening the page it names.

## What is never written

No page text, no page image and no verdict.

The toy ledger's refused spelling appears here once: toy-image.
