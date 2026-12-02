---
phase: 36-the-boot-contract
verified: 2026-12-02T10:43:09Z
status: passed
score: 4/4
requirements: [BOOT-02]
covered_files: [".planning/milestones/v0.8.0-phases/36-the-boot-contract/36-01-PLAN.md", ".planning/milestones/v0.8.0-phases/36-the-boot-contract/36-01-SUMMARY.md", ".planning/milestones/v0.8.0-phases/36-the-boot-contract/36-SECURITY.md", "cmake/IvsSticTable.cmake", "core/src/machine/machine_bus.c", "core/src/machine/machine_inspect.c", "core/src/memmap/memsys.c", "data/expected/ivsn-literals.ids", "data/profiles/intv-2609-ntsc-family-p1.json", "tests/run/run_observe.c", "tests/stic/stic_access.c"]
covered_digest: "v4:sha256:7ad7799925dc5b6b04ce1055f310f7fc0dbbc140db9f0700c98e326893bb6ae2"
---

# Phase 36 verification

| Criterion | Evidence |
|---|---|
| The closed-window exception is limited to loaded GROM reads with the latch clear | The committed public regression failed on the old policy and passed after correction. Its active sibling still returned undriven fill and counted the block. Gate-edge, GRAM, register and peek tests passed. |
| Snapshot compatibility is explicit | The old synthetic save was restored under its own profile. The corrected profile refused it without mutating the destination. Same-build restore and continued execution matched for both encoders. The stalled continuation control failed. |
| The operator boot reached the live display latch | The release-core public STIC report first printed `stic.regs20-display=1` at tick 299572 in frame 5. The Phase 34 diagnosis and GROM regression account for the measured cause. |
| Native, Ubuntu and hygiene checks passed | Both native shell summaries matched, and Ubuntu amd64 agreed on all W32 invariants. An altered invariant was rejected. Code review raised a comment-only warning that was addressed and rechecked. |

See `36-01-SUMMARY.md` for the red-first sequence, redacted probe
invocation and measured gate exit. C94's physical question remains
open for the owner.
