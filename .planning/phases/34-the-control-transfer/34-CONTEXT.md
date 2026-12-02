# Phase 34 — The Control Transfer

**Status** — Ready for planning

<domain>
## Phase Boundary

Determine whether the CP-1610 jump or its upstream setup causes the failed
cartridge transfer. Use the existing D-82 reversal and A18 if the isolated
instruction agrees with its encoding. Leave boot-path production changes to
Phase 36. The sustained boot and frame measurements belong to later phases.
</domain>

<decisions>
## Implementation Decisions

### Decided autonomously

- [CPU oracle] Q: "What does the isolated jump prove?" → Selected: "Assert the encoded RAM address, return register, and preservation of the cartridge entry register." The expectation is local to the vector and derives from General Instrument Fig. 3.3.5.
- [Causal diagnosis] Q: "What separates decode from setup?" → Selected: "Observe the first bad graphics-memory read, the write to the RAM instruction, and the actual jump as separate events." The local diagnostic uses existing observation APIs and has no install surface.
- [Synthetic witness] Q: "How is the transfer verified without operator images?" → Selected: "Use an original program that stores a register jump in RAM and calls through it. Write a different RAM instruction in its stand-in and require the target assertion to fail." The program can be replaced inside the existing runner-process gate.
- [Phase boundary] Q: "Where does the upstream repair belong?" → Selected: "Land the A18 finding here. Carry the graphics-memory gate and display-strobe measurement into Phase 36." D-82 already preserves this reversal path.

</decisions>

<code_context>
## Existing Code Insights

- `data/cp1610/vectors/jump.json` contains the jump decoder's reference vectors.
- `tests/runner-process-tap.sh` drives original programs through the build-only assembler, packer, runner and inspect tool.
- `core/src/machine/machine_bus.c` applies the graphics-memory gate at each access. C94 records the open display-off policy question.
</code_context>

<specifics>
## Specific Ideas

An isolated probe entered the jump at its executed PC and observed
`PC=02D3 R5=1F7C R3=5054 cycles=12`. The full operator trace reached the same
state. A blocked graphics-memory read during the earlier RAM preparation
supplied the value that was reduced and written at the RAM destination.

Controlled comparison prediction. With only CPU graphics-ROM reads allowed
while the display is off, the same boot run will load a driven value during
the RAM preparation and will either reach the cartridge entry or expose a
later stop. The unchanged baseline remains the negative input. Any different
outcome is recorded as a deviation.
</specifics>

<deferred>
## Deferred Ideas

Phase 36 owns the production change, policy review, red-first regression for
the earlier defect, and the display-enable latch observation.
</deferred>
