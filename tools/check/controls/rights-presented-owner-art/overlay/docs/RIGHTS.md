# Rights policy (control tree)

This is the control tree's copy of the operator-facing rights page.
The `manifests` step requires one row here for every ledger row in `data/rights/`, keyed on the row's `item` phrase.

## Questions this milestone touches

| Item | Disposition | What that means |
|------|-------------|-----------------|
| a toy candidate document | `owner-local-only` | may be read from a local copy only; nothing from it may be named |
| a toy owner image | `owner-local-only` | may be named; the bytes stay with the owner |
| a toy presented artifact | `owner-local-only` | written to a path the operator names, outside the work tree or under the ignored `refs/` directory, and never committed |
| a toy reference document | `cleared` | may be named; nothing is vendored |
