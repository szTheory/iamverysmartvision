---
phase: 38-the-close-the-claim-and-the-release
verified: 2026-12-02T10:39:48Z
status: passed
score: 5/5
requirements: [BOOT-05]
covered_files: [".planning/milestones/v0.8.0-MILESTONE-CLOSE.md", ".planning/ops/SMOKE-2026-12-02-retroarch.md", ".planning/phases/38-the-close-the-claim-and-the-release/38-01-PLAN.md", ".planning/phases/38-the-close-the-claim-and-the-release/38-01-SUMMARY.md", "CHANGELOG.md", "core/include/ivs/ivs.h", "data/claims.json", "data/expected/handoffs.ids", "data/expected/hygiene-history-pinned.ids", "data/expected/important-gates.ids", "docs/packaging.md"]
covered_digest: "v4:sha256:e7b2d89e6537b712d45f61ccc659335e6a6a20c181fff87574dc4dbf68b04589"
---

# Phase 38 verification

| Criterion | Measured evidence |
|---|---|
| Tier and rights | The existing claim table stayed fixed. The source archive matches the reviewed redacted source, and the rights disposition acknowledges the earlier public note. |
| Stable release artifact | Native sh and dash passed with matching summaries. Ubuntu, the PR gate and the exact main push passed. The cold archive matched its recorded synthetic expectations. |
| Version and restore | Tag, header and downloaded package use 0.7.0. Phase 36's verified prior-profile mismatch is documented in both version guides. |
| Publication | The draft and published readbacks match the notes, complete asset inventory, archive checksums, package version and exact source merge. |
| Close | The measured publication, artifact main push, rulesets, tool ownership, H31-1 disposition and history findings are recorded. The protected records merge remains the last clean-main check during close. |

See `.planning/milestones/v0.8.0-MILESTONE-CLOSE.md` for the
published artifact and recorded close obligations.
