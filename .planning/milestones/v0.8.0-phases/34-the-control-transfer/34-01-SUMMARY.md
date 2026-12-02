---
phase: 34-the-control-transfer
plan: "01"
subsystem: cpu
tags: [cp1610, runner, boot]
requires: []
provides: [source-checked-jump, synthetic-ram-transfer, measured-upstream-cause]
affects: [35, 36]
requirements-completed: [BOOT-01]
completed: 2026-12-02
---

# Phase 34 Plan 01 Summary
## Outcome

The control transfer into RAM is architecturally correct. The isolated
instruction saved the return address and preserved the unrelated entry
register. On the operator trace, a closed graphics-ROM read supplied an
undriven value to the earlier RAM-code write. The temporary comparison
served the read and observed a display strobe. The measurement and its
limits are in the Phase 34 correction to the smoke record. Phase 36
owns the production fix and the W29 red-first regression.

The original CPU vector checks the encoded call, saved return, and bus
sequence. The synthetic runner observes `boot-transfer target=5054`.
With only the stored JR changed, the runner returns to the caller and
the destination marker assertion reports zero. Inspection is scoped to
the first fetch after the RAM instruction, because its stepping trace
can continue beyond the runner halt.

The supplemental vector leaves the earlier reviewed file byte-identical.
An isolated primary-source reading and the mechanical diff found one
disagreement on R5. The manual's BB field and JSR summary resolved it in
the supplemental vector's review ledger. The runner and CMake review
reported no findings.

## Verification

The baseline from the opening commit and the final implementation
were compared on the same native toolchain. The original scratch
`TMPDIR` was too long for a CMake error-line self-test. The baseline
and final runs used `TMPDIR=/tmp`.

The native `sh` and `dash` gates produced identical summaries. The
Ubuntu amd64 gate also passed. A planted change to the registry count
failed the before/after comparison. The tested implementation ends at
`5d331660`.

The one-field temporary comparison and the synthetic transfer have
separate records. The temporary comparison is diagnostic evidence only.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=507 claims=29 provisional=28 handoffs=10 rights=23 rights-cleared=3
tests-expected=5166 tests-executed=5160 tests-missing=0 docs=69
invariants-unchanged=yes
operator-run: temporary comparison set display_latch=1 at frame 5
```
