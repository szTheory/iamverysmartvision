# Phase 36 — The Boot Contract

<domain>
## Phase boundary

Correct the C94 behavior measured in Phase 34 under the narrow D-88
approval. Serve a closed-window CPU graphics-ROM read while display is
off. Measure the operator display-enable strobe. Make the save-state
compatibility consequence explicit.
</domain>

<decisions>
### Decided autonomously

- [Access] Q: "Which accesses does the exception cover?" → Selected: "Only loaded GROM reads or fetches while the display latch is clear. Use the profile's read-view decode." Keep STIC and GRAM gating, timing and writes as measured.
- [Observation] Q: "Does peek see the same value?" → Selected: "Use the same pure memory read rule in the CPU bus and peek." Do not change gate flags or add a snapshot field.
- [Compatibility] Q: "How is the new policy selected?" → Selected: "Use one selected profile policy and its existing parameter digest." The old state must refuse with a profile parameter mismatch and leave the instance unchanged.
- [Verification] Q: "Which seam catches the real regression?" → Selected: "Run an original guest with the existing public machine API and inspect the copied GROM value and STIC state." The active-display sibling must still report the blocked read.
</decisions>

<code_context>
- `core/src/machine/machine_bus.c` owns access timestamps and blocked counters.
- `core/src/memmap/memsys.c` owns memory view and width, with pure reads.
- `core/src/machine/machine_inspect.c` owns the public side-effect-free peek.
- `cmake/IvsSticTable.cmake` selects the closed-set C94 policy.
</code_context>

<specifics>
The scratch guest with display off and both windows closed copied
`FFFF` with one blocked read under the current profile. A temporary
GROM-read-only comparison copied `0003` with zero blocked reads. With
display enabled, both rows copied `FFFF` with one blocked read.
The official operator result is the live display latch at the strobe.
</specifics>

<deferred>
Phase 37 owns the picture evidence and handoff.
</deferred>
