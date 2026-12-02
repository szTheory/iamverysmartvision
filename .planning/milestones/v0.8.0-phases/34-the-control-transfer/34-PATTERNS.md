# Phase 34 patterns

- `data/cp1610/vectors/jump.json` — `cpu.J.jsr-r5-return` models
  a full-state JSR check with explicit READ/FETCH sequence.
- `data/cp1610/vectors/register.json` — `cpu.JR.to-r7` witnesses the
  separate register-to-PC transfer.
- `tests/runner-process-tap.sh` — the `run_mutant`/assertion case pattern
  judges a child by outcome, stop and exact assertion. The existing
  assembler and packer commands keep generated content out of the tree.
- `data/expected/important-gates.ids` — existing requirement-to-test rows
  tie BOOT-01 to the vector and cartridge transfer checks.
