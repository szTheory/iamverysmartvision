# Phase 33: The Second Frontend, the Doc and the Close - Context

**Gathered:** 2026-12-01
**Status:** Ready for planning

<domain>
## Phase Boundary

The milestone's decision phase and its close. Four deliverables, one atomic shape (**A14**):

1. **A bounded read of LibFuturo's interface and licence, with the rights row and the `SRC-` id landing
   BEFORE the first page is opened** (W12.1). The row authorises the read; it does not assert what the
   read will find.
2. **One recorded decision line** — `frontend-decision=served-by-the-conforming-core` if LibFuturo is a
   libretro frontend, or `second-adapter-deferred:D13` if it is not — with its reversal.
3. **The `H30-1` handoff row** (`evidence: none`) and its `docs/handoffs.md` section in `H16-1`'s shape,
   so the one procedure no tool on a hosted runner can perform (a real frontend loading the module) is a
   ledger row rather than a promise.
4. **The milestone close** — the state a stranger can verify, with the release decision as one recomputed
   line.

**The exit a stranger can check** (`ROADMAP.md` Phase 33):
`frontend-decision=served-by-the-conforming-core` (or `second-adapter-deferred:D13`), `handoffs=10`,
`claims=29 provisional=28` with its condition on the same line (W14′).

**Phase 33 is droppable by C8** if LibFuturo's interface has no public description. The research found
that its fallback is **already spent**: C8 says "the doc and the handoff row move into Phase 32", and
Phase 32 is closed and wrote `docs/libretro.md` complete. So C8's `[UNK]` branch is declared **in this
phase's opening commit**, and the phase still lands the decision, the handoff row and the close — it is
the *read* that is dropped, never the record.

**Not this phase:** the adapter, the harness, the page or the refusal matrix — all Phase 32's and closed.

**Every artifact is evidence tier `none`.** The milestone mints no claim: `claims=29 provisional=28`
does not move, printed with its condition on the same line (W14′).

</domain>

<decisions>
## Implementation Decisions

### The read and the rights record (W12.1, A14)
- **The `SRC-` id and the rights row land in the FIRST commit, before a single byte of the sibling tree is
  opened.** The row authorises the read; it never asserts a finding. This ordering is the whole point of
  W12.1: a rights row committed after the bytes it governs is the inversion the guardrail exists to
  prevent. — **Reversibility:** one-way — a read that happened before its rights row cannot be undone, and
  the record would be a justification written after the fact.
- **The `SRC-` entry is `capture: "reference-only"`.** The sources schema forbids `local_path`, `sha256`
  and `size_bytes` on that branch outright and demands the note explain why nothing is hashed. That is
  also why **no sibling path is quoted anywhere in the record**: the source is named by title and
  description, and a scratch or absolute path in a record is itself a hygiene finding (Phase 32's close
  proved it). — **Reversibility:** costly — a `hashed` row would need the material in `refs/`, which the
  rights rule does not permit for a sibling read.
- **The rights row is `disposition: "cleared"`, `taken: "nothing"`, `tokens: []`, `basis: "D-77"`.** A read
  that takes nothing is cleared, not owner-local-only; `basis` must resolve to a real `| D-nn |` row of
  `PROJECT.md`, and D-77 is the milestone decision that makes the read worth one row and one decision
  line. `tokens: []` is a recorded answer, and it means the naming limb gains no refused spelling. —
  **Reversibility:** costly — the disposition is what the rights step joins on, and a wrong one refuses
  every later citation.

### The decision line
- **The decision is printed as one token with one spelling**, `frontend-decision=<value>`, and its value
  is exactly one of `served-by-the-conforming-core` or `second-adapter-deferred:D13`. The reversal is
  recorded beside it, not in a separate paragraph. — **Reversibility:** costly — it is the phase's exit
  token and a claim about what this milestone built, not about the machine.
- **`served-by-the-conforming-core` is available only if the read finds a libretro-shaped interface.** If
  the interface is a library API, the answer is `second-adapter-deferred:D13` and the reason is D-13's own
  condition ("not before a real consumer exists"), not a preference. If the interface has no public
  description at all, the answer is the `[UNK]` branch with its reversal, declared in the opening commit.
  — **Reversibility:** costly — a decision line that overstates what was read is the one defect this
  phase could ship.

### The `H30-1` handoff row (W27)
- **`H30-1` is a `data/expected/handoffs.ids` row with `evidence: none`**, and its `docs/handoffs.md`
  section follows `H16-1`'s shape: the two build commands, the two file names the frontend needs, and
  **what a person judges** (the picture and the sound, which the project states nothing about). It is a
  ledger row, never a phase exit criterion. — **Reversibility:** costly — a handoff row that names a
  procedure the build cannot produce is the rot W27 refuses.
- **The precondition already exists and no new case is built.** `runner-process.libretro.exports`,
  `runner-process.libretro.info` and `runner-process.judge.libretro-symbols` already read the **built
  artifact** and compare it to committed ids, which is exactly W27's "the precondition is a gate-time
  case, so the procedure cannot rot into pointing at a name the build does not produce". The milestone is
  at 189.6 % of its cost ceiling with room −5.02, so building a second case for a precondition that is
  already gate-checked would be the wrong trade. The row **cites** the three ids in its section. —
  **Reversibility:** costly — a duplicate case would be a new id and a new cost for no new evidence.
- **Adding the row is not one file.** `tools/check/steps/claims.sh` carries `HANDOFF_IDS`/`HANDOFF_DISP`
  and there are five control-tree ledger copies; a row added without them is a red gate
  (`unknown id H30-1`). The plan names all of them. — **Reversibility:** costly — a half-added ledger row
  is a gate failure, not a partial record.

### The close and the invariants
- **`FE-03` `Complete` lands with its registry row in the same commit**, because `important-gates` refuses
  both directions (a row naming a non-`Complete` requirement and a `Complete` requirement with no row).
  The row drags the eleven toy registries, the ten toy count files and the two toy requirement records,
  each recomputed from its own tree. — **Reversibility:** costly — the gate refuses either half alone.
- **The declared deltas, each recomputed at the plan's own start commit:** `sources 17 → 18`,
  `rights 22 → 23`, `rights-cleared 2 → 3`, `handoffs 9 → 10`, `lines 504 → 505` (or 506, the plan's own
  count), and the toy `lines 65 → 66`. **Unmoved and printed:** `refs-verified 3/4`, `sources-candidates 9`,
  `admissible 2`, `source-verdict-rows 9`, `ledger-ids 9/9`, `verdict-ids 9/9`, `rights-joined 9`,
  `classes-covered 5/6`, `rights-pinned 5/5`, `gates 173`, `docs 69`, `steps 38`, `controls 420`,
  `faults 238`, `goldens 29`, `prefix-files 11`, `binaries-listed 0`, `tests-expected 5160`,
  `claims 29 provisional 28`. — **Reversibility:** costly — a count that moves without its file named is
  a defect, not a delta.
- **No lever is taken, and the phase prints the milestone's one reprice decision as a single line.** The
  ceiling is a standing constant (D-58) and re-pricing it is the owner's act. — **Reversibility:**
  one-way — re-pricing the ceiling is an owner-level act.

### Decided autonomously
- [Read] Q: 'Which `capture` for a sibling read?' → Selected: '`reference-only`, with no `local_path`, no hash, and the note explaining why' — cheap to undo: one field.
- [Rights] Q: 'Which disposition for a read that takes nothing?' → Selected: '`cleared` with `taken: "nothing"`, `tokens: []`, `basis: D-77`' — cheap to undo: one field.
- [Handoff] Q: 'Does `H30-1` need a new case?' → Selected: 'no: the three existing libretro ids already read the built artifact' — cheap to undo: a citation.
- [Close] Q: 'Where does the release decision go?' → Selected: 'one recomputed line in the milestone close, not a document' — cheap to undo: a line.
- [Cost] Q: 'Is the ceiling re-priced here?' → Selected: 'no: the phase prints the one line the owner decides on' — cheap to undo: nothing.

### Claude's Discretion
The plan may choose the order of the three records inside the first commit, the wording of the decision's
reversal, the `docs/handoffs.md` section's prose, and the close record's section order — provided the
rights row precedes the read, the decision token has exactly one spelling, `H30-1` carries `evidence:
none`, and every count names the file it is counted from.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/sources.json` + `data/expected/sources.ids` — 17 entries, a closed 13-key schema, and the pin the
  `sources` step compares both ways.
- `data/rights/*.json` + `docs/RIGHTS.md` — 22 rows; `libretro-abi.json` and `libretro-core-info.json` are
  the two `cleared` rows and the closest shapes.
- `data/expected/handoffs.ids` + `docs/handoffs.md` — 9 rows; `H16-1` is the section shape to copy.
- `tools/check/steps/claims.sh` — carries `HANDOFF_IDS`/`HANDOFF_DISP`; five control-tree copies exist.
- `tools/check/steps/important-gates.sh` — derives the accepted set from `REQUIREMENTS.md`'s traceability
  table and refuses both directions.
- `runner-process.libretro.exports`, `.info`, `judge.libretro-symbols` — W27's precondition, already green.
- `docs/libretro.md` — complete, with its unmeasured list; Phase 33 may append at most one line under
  `## Amendments`.

### Established Patterns
- Every count names the file it counts and is recomputed, never incremented.
- Records are appended to, never rewritten; a correction is a dated note.
- A handoff is `evidence: none` and is never a phase exit criterion.
- Shell files are `sh -n` and `dash -n` clean; the gate is byte-identical under both shells.

### Integration Points
- The `sources` step joins `data/sources.json` against its ids pin, the candidate ledger and the rights
  ledger by slug; a new source with no candidate row is legal (the counts above say so).
- The `rights` step counts `rights=` and `rights-cleared=` from `data/rights/*.json`; a new `cleared` row
  moves both.
- The close must leave: green `main`, one worktree, no stashes, PRs and issues triaged, the records
  reconciled, and one release-decision line.

</code_context>

<specifics>
## Specific Ideas

- The exit token's exact spelling: `frontend-decision=served-by-the-conforming-core`, or
  `frontend-decision=second-adapter-deferred:D13`, or the `[UNK]` branch — one token, one spelling.
- `handoffs=10` is the count of `data/expected/handoffs.ids`'s data rows, recomputed.
- `claims=29 provisional=28` is printed with its condition on the same line (W14′):
  `claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier,
  no handoff resolves`.
- The bounded read's scope: the interface description and the licence, and nothing else. No build, no
  test run, no vendored byte, no copy of its constants.

</specifics>

<deferred>
## Deferred Ideas

- A LibFuturo **adapter** — D-13's condition ("not before a real consumer exists") is not met by a read.
- A real-RetroArch lane in the gate — refused (R17); it is `H30-1`.
- Re-pricing the 5.6 ceiling — the owner's one line at the close (D-58).

</deferred>
