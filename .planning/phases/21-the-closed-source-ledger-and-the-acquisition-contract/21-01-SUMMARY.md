---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
plan: 01
subsystem: source-ledger
tags: [closed-ledger, frozen-list, class-vocabulary, deciding-tier-ceiling, two-file-pin, printed-count, toy-mirror, acquisition-attempt]
status: in-progress
---

# Phase 21 Plan 01: The Closed Source Ledger Summary

In progress: Task 1 committed.

## Baselines

start-commit: b3391d1263b4247a2c51bcd57d1cd1a8095c8fd0

Measured at `start-commit` before the first edit of this plan, each count read from the file that
produces it:

| Count | Value | Read from |
|---|---|---|
| gate steps | 38 | `ls tools/check/steps/*.sh \| wc -l` |
| control directories (excluding `_good`) | 405 | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| rights ledger rows | 11 | `awk '!/^#/ && NF' data/expected/rights.ids \| wc -l` |
| registry ids | 13 | `awk '!/^#/ && NF' data/expected/sources.ids \| wc -l` |

The first gate run **at `start-commit` was red**, `gate: FAIL steps=36/38 controls=405/405`, with two
`-- FAIL` lines:

```
-- FAIL hygiene-home-path: .planning/phases/21-the-closed-source-ledger-and-the-acquisition-contract/21-RESEARCH.md
-- FAIL gate-step-failed: hygiene
-- FAIL hygiene-history-home-path: 616a0c15d4
-- FAIL gate-step-failed: hygiene-history
```

Both are one defect: the phase research record quoted an absolute home prefix in its own citation of
`.planning/REQUIREMENTS.md`. `hygiene-history` commits the FILELIST into a throwaway repository, so the
same literal also produced the history finding under that throwaway commit's short sha. The fix is
commit `9b7fd1a` (a Rule 3 deviation, recorded below), after which the baseline gate line is:

```
gate: PASS steps=38/38 controls=405/405 ... sources=13 refs-verified=3/4 ... claims=29 provisional=28 ... faults=238/238 ... goldens=29 ... prefix-files=11 ... rights-pinned=4/4 ...
```

`refs-verified=3/4` at the baseline: three of the four `capture: hashed` registry rows have a cached
copy under the gitignored `refs/` on this host, and `kinds/source.cmake` verifies a copy only when one
is present.
