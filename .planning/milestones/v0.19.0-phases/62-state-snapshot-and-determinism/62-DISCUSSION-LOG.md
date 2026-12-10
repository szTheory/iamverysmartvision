# Phase 62: State, Snapshot and Determinism - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-10
**Phase:** 62-state-snapshot-and-determinism
**Areas discussed:** INV-2 and snapshot round-trip, digest/golden/benchmark verification, liveness stand-in (old unconditional close), shared constants (frame length and GRAM base), scope/rights/registration

---

## INV-2 and snapshot round-trip

| Option | Description | Selected |
|--------|-------------|----------|
| Extend `state.restore.roundtrip-fixed-point` | Add an explicit blank/post-`GMEM_CLOSE`/selector-3/gmem-open guard and an inline gmem-flip must-fail to the existing case | ✓ |
| New `state.restore.gate-open-survives` | Separate case id for the same cut; duplicates an already-running case and adds inventory/fault mapping | |
| New `state.cut.blank-frame` | Stronger stream-level oracle, but needs a new cut row, hard-point predicate, witness and ledger reconciliation | |

**Choice:** Extend the existing round-trip case; no core edit. **Notes:** Phase 61-02 already corrected INV-2 and the top-of-clock mirror, so the phase adds assertions and a same-judge control, not a fix.

---

## Digest, golden and benchmark verification

| Option | Description | Selected |
|--------|-------------|----------|
| Verification-and-record only | Run the existing digest-asserted checks, record the post-fix literals and the non-vacuity chain | ✓ |
| Regenerate literals/goldens again | Re-bless the Phase 61 values "to be safe"; erases the Phase 61 classification evidence | |
| New digest-mutation case | Add a second `mem.gate_open` sensitivity test; `machine.digest.sensitivity-mem` already covers it | |

**Choice:** Verification-and-record only. **Notes:** `machine.digest.coverage`, `machine.digest.sensitivity-mem` with the `DIGEST_SKIPS_RAM` fault, and `state.sweep.row-omission` already prove the row is hashed, sensitive and live. Performance is one informational measured release run; no threshold or new baseline.

---

## Liveness stand-in (old unconditional close)

| Option | Description | Selected |
|--------|-------------|----------|
| `stic.judge.disc-gram-store-old-close` under selector 2 | Same authored witness under the exact pre-fix shipped policy; asserts the blank store drops | ✓ |
| New test-only selector mimicking the old close | Adds a production-facing selector value and generator vocabulary for no new fidelity | |
| Forced gate close in a judge | Bypasses `GMEM_CLOSE`, so it does not test the code that changed | |
| Re-run the Phase 60 scenario on an old-close build | Needs a second profile/build; not a minimal in-process stand-in | |

**Choice:** New STIC judge under selector 2. **Notes:** Selector 2 (`grom-read-while-blank`) was the shipped profile value before D61-02 and closes the graphics gate at `GMEM_CLOSE` exactly as the removed unconditional close did. Pairing it with `stic.disc.gram-store` under selector 3 makes the observable take both values under the policy field.

---

## Shared constants (frame length and GRAM base)

| Option | Description | Selected |
|--------|-------------|----------|
| One deriving check + bounded literal derivation + deliberate-literal record | `machine.stic.params.shared-constants` derives both values; input literals use helpers; independent oracles are documented | ✓ |
| Assert `SC_FRAME == sp->frame_ticks` only | Circular with respect to the STIC generator | |
| Derive the STIC opcode words from `cp1610_decode.c` | Inverts the oracle; those words are the test's independent expectation | |
| New generated profile include for the state suite | Unnecessary machinery for a runtime-derivable value | |

**Choice:** Derive from the three registry primitives (`4 * 57 * 262`) and the generated memmap decode; keep independent oracles (host harness, hand memmap table, opcode words, boundary probes) as documented deliberate literals.

---

## Scope, rights and registration

| Option | Description | Selected |
|--------|-------------|----------|
| Test-only; register GRAM-06 with the new judge id | No core behavior, no dependency/lane; `lines` 524 -> 525 | ✓ |
| Add a new CI lane for the new evidence | GRAM-05 forbids it; existing suites already run the cases | |
| Mark GRAM-06 Complete without an important-gates row | Leaves the requirement uncovered in the registry | |

**Choice:** Test-only, existing suites, one registry row. **Notes:** The owner-local BurgerTime observation stays `evidence: none`; no claim, release or package change.

---

## Claude's Discretion

None — every area was decided from the fan-out synthesis under the owner's standing autonomous delegation.

## Deferred Ideas

- Flicker classification and the display-on out-of-window census (Phase 63).
- The owner checkpoint D-110 BurgerTime re-run.
- A dedicated selector-2 blank-GROM-read test (residual gap, unchanged old behavior).
- Consolidating every remaining `59736` literal outside the named sites.

## Decided autonomously

[auto] [INV-2 round-trip] — Q: "Add a new snapshot gate-open case or extend the existing round-trip?" → Selected: "extend state.restore.roundtrip-fixed-point with an explicit blank/post-close guard and an inline gmem-flip must-fail" (reversible technical — decided autonomously: the case already runs the blank cut, so a new id duplicates it and churns the inventory)
[auto] [Digests/goldens] — Q: "Regenerate the literals and goldens again or verify the Phase 61 values?" → Selected: "verification-and-record only" (reversible technical — decided autonomously: Phase 61-04 already regenerated every moved value and the gate is green)
[auto] [Liveness stand-in] — Q: "New test-only selector, forced gate close, or selector 2?" → Selected: "stic.judge.disc-gram-store-old-close under selector 2" (reversible technical — decided autonomously: selector 2 is the exact pre-fix shipped policy and the STIC suite owns the witness)
[auto] [Shared constants] — Q: "Derive from sp->frame_ticks or from the registry primitives?" → Selected: "the three registry primitives and the generated memmap decode" (reversible technical — decided autonomously: deriving from the generator output would be circular)
[auto] [Performance] — Q: "Add a benchmark threshold or new baseline?" → Selected: "no; digest-asserted bench in both presets plus one informational measured release run" (reversible technical — decided autonomously: the docs forbid a numeric gate and the host is not idle)
[auto] [Registration] — Q: "How is GRAM-06 registered?" → Selected: "the new judge id as the mutant row, lines 524 -> 525" (reversible technical — decided autonomously: important-gates accepts only judge/mutant ids)
