# The closed source ledger (control tree)

This is the control tree's copy of the closed source ledger page.
The `sources` step reads the `## Disposition words` block below and requires all seven words, so this
copy carries the same seven as the real page. Its two files are `data/sources/candidates.json` and
`data/expected/source-candidates.ids`, and its rights rows live under `data/rights/`.

## Disposition words

```
refused-tier: inadmissible-tier
refused-project-own: not-a-document
refused-rights: inadmissible-rights
not-held: unreachable + not-held
held-unread: admissible + not-held
read-partial: admissible + read-allowed-local-cache
read-decides: admissible + read-allowed-local-cache
```

## The read rule

A `cleared` row admits a citable read, an `owner-local-only` row admits a local read only, and a
`refused` row admits no read at all.

## The classes

The control tree's class vocabulary is the real six.

## The freeze

Both ledger files are pinned as `<path> <sha256>` lines in `data/expected/source-ledger-freeze.ids`,
re-taken over this tree's own bytes.

## What this ledger does not decide

No field, no claim, no page.

The toy ledger's refused spelling appears here once: toy-image.
