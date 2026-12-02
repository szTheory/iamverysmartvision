---
phase: 36-the-boot-contract
plan: "01"
subsystem: machine
tags: [grom, stic, ivsn, boot]
requires: [validated-raw-cartridge-route]
provides: [executive-display-enable]
affects: [37, 38]
requirements-completed: [BOOT-02]
completed: 2026-12-02
---

# Phase 36 Plan 01 Summary

The closed graphics-memory window now serves a CPU read of loaded GROM
while the display latch is clear, under the approved D-88 policy. The
decision runs after STIC catch-up and uses the generated read-view
decode. Public peek shares the const read. Register and GRAM access,
writes, timing and gate flags retain their existing rules. C94 remains
open for a physical probe.

## Red first and compatibility

`cmake --build --preset dev --target ivs_tests_stic` succeeded on the
opening policy. The selected TAP invocation below exited 1 and printed
`not ok 1 stic.boot.grom-read-while-blank`. Both the blank and active
programs copied and peeked `FFFF` and counted one blocked read. The red
commit `aa67fec3` contains just the test and its inventory line. It is
an ancestor of the implementation commit `4c8fe000`. The reversed
ancestry is false.

```sh
build/dev/tests/ivs_tests_stic --only stic.boot.grom-read-while-blank
```

After the fix the same test printed `display=0 copy=0003 peek=0003
blocked=0` and `display=1 copy=FFFF peek=FFFF blocked=1`. Both rows
ran beyond the two access windows in frame zero and checked instance
bytes, digests and time across the peeks. The existing closed-gate
checks keep the blank register and GRAM cases and test active-display
GROM at the edge. The full gate also exercises the closed-gate peek
fault oracle.

The STIC generated body changed one selector from 1 to 2. The generated
memory-map, PSG and controller files compare byte for byte with the
opening build. An independent `IVSP` preimage calculation produced the
new parameter digest. The four snapshot hashes were repinned from the
canonical writer diagnostics. The IVSN version, schema digest, sizes
and offsets match the opening pins.

A throwaway public-API probe linked against the Phase 35 release core
and the corrected release core. It loaded an original two-word branch
loop and a project-authored GROM, ran through tick 200 (six units), and
saved each cut. Each build restored its own cut over a distinct state
advanced past tick 500, saved byte-identically, and continued both
original and restored instances independently to tick 1200. Both
instances advanced and their saved bytes agreed. Suppressing the
restored instance's continuation returned 1 with progress and equality
both zero. The corrected build gave `IVS_E_STATE_MISMATCH` with
`IVS_REASON_SNAP_PROFILE_PARAMS` for the old encoder's untouched
bytes, and the destination save before and after the refusal was
byte-identical. Existing development and release snapshot tests passed.

## Operator boot

The orchestrator wrapped the owner-local image with the Phase 35 tool,
then linked the boot probe directly against the corrected release core.
The probe ran one unit per call and sampled the public STIC report up to
2,000,000 master ticks. It printed the scalar at the first zero-to-one
transition of `display_latch`, the state controlled by the `$0020`
write. The probe uses no raw register storage as its oracle.

```sh
ivs_flatwrap <owner-flat> 5000 <private-ivsc> --word-order hi-first
boot-corrected <owner-exec> <owner-grom> <private-ivsc>
```

Phase 34's vector and transfer test cover the CPU instruction and RAM
path. The Phase 36 regression covers the boot read that corrupted the
RAM producer in Phase 34's trace. C94's remaining hardware question
requires a physical display-off access trace. That observation belongs
to the owner under D10.

## Gate evidence

The first integrated run exposed three record-format or freeze errors
and a peek check that still expected a closed gate to block GROM while
blank. The frozen source note was restored, the record schemas were
satisfied and the peek check now tests active-display gating. The final
gate tested `07f81a7b`. The review follow-up changed comments and
evidence only, and both affected development suites passed again.

`tools/gate.sh` passed under both native shells. The tree hygiene
check and `tools/gate-linux.sh` passed. Native summaries match byte for
byte. The W32 comparison matched the Phase 35 opening tree to all
three closing runs and refused a disposable line with a changed
golden count.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=509 claims=29 provisional=28 handoffs=10 rights=24 rights-cleared=3
tests-expected=5168 tests-executed=5162 tests-missing=0 docs=69
invariants-unchanged=yes
operator-run: stic.regs20-display=1 tick=299572 frame=5
```
