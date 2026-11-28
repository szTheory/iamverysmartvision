# Rights policy (control tree)

This is the control tree's copy of the operator-facing rights page.
The `manifests` step requires one row here for every ledger row in `data/rights/`, keyed on the row's `item` phrase.

## Questions this milestone touches

| Item | Disposition | What that means |
|------|-------------|-----------------|
| a toy candidate document | `owner-local-only` | may be read from a local copy only; nothing from it may be named |
| a toy candidate whose rights row cites another document | `owner-local-only` | planted here so its row is not the finding the join reports |
| a toy owner image | `owner-local-only` | may be named; the bytes stay with the owner |
| a toy refused candidate document | `refused` | planted here so its disposition is the finding the join reports |
| a toy reference document | `cleared` | may be named; nothing is vendored |
| a toy rights row for a document the closed list owns | `owner-local-only` | planted here so its own row is not the finding; the reverse join is |
