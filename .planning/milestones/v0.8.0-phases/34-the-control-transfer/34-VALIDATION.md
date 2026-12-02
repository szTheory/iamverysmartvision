---
phase: 34
slug: the-control-transfer
status: complete
nyquist_compliant: true
wave_0_complete: true
---

# Phase 34 validation

| Requirement | Observable | Automated check |
|---|---|---|
| BOOT-01, isolated call | PC equals the encoded RAM target, R5 is the return, R3 is preserved | CPU vector with cycle and access sequence |
| BOOT-01, A18 finding | earlier blocked read changed the RAM instruction | Recorded private comparison with the same images and one access change |
| BOOT-01, synthetic route | `boot-transfer target=5054` and a cartridge-produced marker | Existing runner-process suite |
| BOOT-01, liveness | untouched marker and a started guest | Sibling case with the destination instruction removed |
| W32 | same step, fault, golden, control, prefix and binary counts | Compare clean baseline and final gate output |

The baseline was run on a local clone with `TMPDIR=/tmp`. A nested
`TMPDIR` reproduced a line-wrapping issue in the CMake diagnostic
self-test, so the baseline was rerun using the shorter default.
