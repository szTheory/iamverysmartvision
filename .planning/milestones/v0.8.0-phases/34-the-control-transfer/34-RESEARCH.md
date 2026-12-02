# Phase 34 research

The source oracle is the General Instrument CP-1600 User's Manual,
Fig. 3.3.5 and pp. 52, 53 and 56 (PDF page numbers in the project source
ledger). The JSR fetch is three words, the target is split across the
two operands, and BB=01 saves the following PC in R5. MOVR R3,R7 is a
separate one-word register transfer. This makes an expectation of
PC=$5054 immediately after the sampled JSR incorrect.

The isolated step, operator RAM-write trace and temporary comparison
are recorded in the Phase 34 correction in
`.planning/ops/SMOKE-2026-12-02-retroarch.md`. The two independent Phase 34
advisers agreed to keep the architectural JSR result distinct from a
RAM-to-cartridge witness. W29 requires red-before-fix where code changes
behavior. A18 provides the route for this observed upstream cause.

The existing vector generator supports R3 preservation, R5 return, R7
result, total cycles and the three bus accesses. Use an independently
encoded immediate RAM target and a differing R3. The runner contract can
use an original cartridge program under the existing boot stub and
checked execution budget. Store a JR instruction in RAM, call it, and
assert a marker produced at the cartridge destination. Flip the RAM
instruction in a sibling case so the marker remains absent. Verify
both the failing assert and that the guest started so load refusal
cannot satisfy the stand-in.

## Validation Architecture

Use the existing CPU JSON vector suite and runner-process TAP inventory.
Pin any new ids in their existing expected files and register BOOT-01
against the executed mechanisms in `data/expected/important-gates.ids`.
The full shell/container gates and inventory totals anchor the phase.
Keep setup inputs synthetic and any runner build artifacts in the
existing scratch area. BOOT-01 introduces no runtime interface, package
surface, third-party input or special permission.
