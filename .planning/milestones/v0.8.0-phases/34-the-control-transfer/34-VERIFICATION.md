---
phase: 34-the-control-transfer
verified: 2026-12-02T10:43:09Z
status: passed
score: 4/4
requirements: [BOOT-01]
covered_files: [".planning/milestones/v0.8.0-phases/34-the-control-transfer/34-01-PLAN.md", ".planning/milestones/v0.8.0-phases/34-the-control-transfer/34-01-SUMMARY.md", ".planning/ops/SMOKE-2026-12-02-retroarch.md", "data/cp1610/vector-review.json", "data/cp1610/vectors/boot-transfer.json", "tests/CMakeLists.txt", "tests/runner-process-tap.sh"]
covered_digest: "v4:sha256:07f562ea3824296acc395a051f42baece096d7e0baea767cd5092d403e92f60b"
---

# Phase 34 verification

| Criterion | Verified evidence |
|---|---|
| Source-correct isolated call | `cpu.J.jsr-ram-target` executed in both presets. The blind reading's R5 disagreement is resolved from the primary manual in the review ledger. |
| A18 earlier producer | The smoke correction records the blocked read at `$1F44`, the store at `$1F4B`, and the subsequent fetch from RAM. The comparison changed that read alone and reached a display strobe. |
| Complete synthetic path | The positive and live missed-target cases passed in both presets. Only the positive fetch after the RAM instruction reaches `$5054` and sets the destination marker. |
| Phase boundary | Matching native shell verdicts, Ubuntu amd64, tree hygiene, and unchanged W32 counts. Scoped independent code review found no issues. |

Full gate evidence and deviations are summarized in `34-01-SUMMARY.md`.
Phase 36 owns the approved production change and its compatibility checks.

Phase 37 extended the runner-process script. Both retained native
preset reports pass the original transfer witness and its missed-jump
judge, as well as the new picture case.

The Phase 38 rights review removed private material from the smoke
note. The recorded producer diagnosis and its project-authored
regression remain intact.
