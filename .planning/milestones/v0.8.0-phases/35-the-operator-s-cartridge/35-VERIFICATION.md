---
phase: 35-the-operator-s-cartridge
verified: 2026-12-02T10:43:09Z
status: passed
score: 4/4
requirements: [BOOT-03]
covered_files: [".planning/milestones/v0.8.0-phases/35-the-operator-s-cartridge/35-01-PLAN.md", ".planning/milestones/v0.8.0-phases/35-the-operator-s-cartridge/35-01-SUMMARY.md", "data/expected/release-assets-selftests.ids", "data/rights/raw-cartridge-reader.json", "docs/owner-images.md", "tools/check/steps/release-assets.sh", "tools/flatwrap/flatwrap.c", "tools/owner-run.sh"]
covered_digest: "v4:sha256:8af80caf28726b2883eae35f18870a17791f52cbdbffc0923958bf084a2c17d9"
---

# Phase 35 verification

| Criterion | Evidence |
|---|---|
| Rights before use | Git ancestry confirms the original flat-image rights row precedes its reader and the Phase 35 row precedes route changes. |
| Raw input reaches the core | The existing reader reproduced the previous container bytes and the operator route printed `flatwrap-core-load=pass`. The two synthetic liveness cases passed in both presets. |
| Reader stays build-only | The planted archive member was rejected and the real package contained the exact 11 installed files. Both archives excluded the compiled reader. |
| Phase exit | Independent review passed. Native shell summaries match, Ubuntu amd64 passed and before/after invariants agree. |

See `35-01-SUMMARY.md` for the recomputed exit figures.
