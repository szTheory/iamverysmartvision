# Phase 35 — The Operator's Cartridge

<domain>
## Phase boundary

Use the supported flat big-endian 10-bit decle format at an explicit
load address for the operator route. Provide repeatable conversion and
core-loading evidence and verify the compiled tool's archive absence.
</domain>

<decisions>
### Decided autonomously

- [Reader] Q: "Reuse or implement a new reader?" → Selected: "Reuse ivs_flatwrap and owner-run.sh --cart." Both existing commands implement the supported format and avoid a second parser.
- [Packaging] Q: "How is built-tool absence proved?" → Selected: "Use the existing exact installed inventory and add one planted binary member case in release-assets." The source archive keeps the existing build recipe.
- [Rights] Q: "Which record applies?" → Selected: "Land raw-cartridge-reader before changing the route and prove that the original flat reader also had its original rights record first." Use the existing validated ledger shape.
</decisions>

<code_context>
- `tools/flatwrap/flatwrap.c` implements the reader and writes an IVSC container.
- `tools/owner-run.sh` passes a wrapped cartridge to the runner.
- `runner-process.judge.flatwrap-roundtrip` already checks that the wrapper's synthetic output loads through the core.
</code_context>

<specifics>
Use the identical local raw input and base as the historical wrapper.
Only print a scalar outcome. Use original synthetic inputs for the gate.
</specifics>

<deferred>
Display strobe behavior belongs to Phase 36.
</deferred>
