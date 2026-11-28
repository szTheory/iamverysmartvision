---
phase: 22-decide-what-a-source-prints-or-close-the-list
plan: 01
subsystem: evidence-and-rights
tags: [vid-09, source-verdict, exit-b, prints-rule, admissible, w14, record-pass]
requires:
  - 21-01 (the closed candidate list, the in-step selftest harness, the freeze pin)
  - 21-03 (the committed verdict block, the second-read family, the form commit)
provides:
  - data/sources/verdict.json (the read-disposition record, one row per candidate)
  - data/expected/source-verdict-rows.ids (its frozen two-column copy)
  - the printed exit pair `admissible=<k>` / `prints-rule=<m>`, both derived at the print site
  - an eight-path freeze pin (the record, its copy and the second-read instance are new)
affects:
  - 22-02 (the second-read join reads the third new pin path and the record's `second_read` column)
  - 22-03 (the registry rows, the `VID-09` flip and the six retired-resolver lines)
tech-stack:
  added: []
  patterns:
    - "a second record file whose two counts are derived at the print site, not asserted"
    - "a two-column frozen copy compared in both directions and column by column"
    - "a per-tree pin whose denominator is the named set in the script, never the line count"
key-files:
  created:
    - data/sources/verdict.json
    - data/expected/source-verdict-rows.ids
    - tools/check/schema/source-verdict.txt
    - tools/check/kinds/source-verdict.cmake
    - tools/check/controls/_good/tree/data/sources/verdict.json
    - tools/check/controls/_good/tree/data/expected/source-verdict-rows.ids
  modified:
    - tools/check/sources-stats.cmake
    - tools/check/sources-ledger.cmake
    - tools/check/steps/sources.sh
    - data/expected/source-ledger-freeze.ids
    - tools/check/controls/_good/tree/data/expected/source-ledger-freeze.ids
    - tools/check/controls/sources-no-files/MAKE
    - four control overlays' whole-file pin copies
---

# Phase 22 Plan 01: The record pass and the printed exit pair Summary

## Baselines

`start-commit: dd440651bdcec2bf825b8c4250ab361570191bf5` (measured with `git rev-parse HEAD` before
the first edit; the tree was clean). Every figure below was measured from its own file or its own
command in this session, before any edit, and none is quoted from a plan or an earlier record.

| Baseline | Value | How measured |
|---|---|---|
| `sources` pass line | `-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=5/5 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=31/31` | `sh tools/check/steps/sources.sh` on the real tree |
| control directories | `412` | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| steps | `38` | `ls tools/check/steps/*.sh \| wc -l` |
| `sources-selftest` inventory | `31` | `awk '!/^#/ && NF' data/expected/sources-selftests.ids \| wc -l` |
| `source-candidates.ids` | `9` | `awk '!/^#/ && NF' data/expected/source-candidates.ids \| wc -l` |
| `important-gates` pass line | `-- important-gates pass gates=146 lines=416` | `sh tools/check/steps/important-gates.sh` |
| gate summary line | the `sh tools/gate.sh` line in `## Both `gate: PASS` lines, verbatim` below | one `sh tools/gate.sh` run at the start commit |

No tracked-file count is quoted as a baseline: it moves with every record this phase commits
(lesson 32 clause 2).

<!-- gsd:write-continue -->
