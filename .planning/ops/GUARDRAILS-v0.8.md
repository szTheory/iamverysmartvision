# Guardrails v0.8.0 — The Real Executive

**Status:** current, 2026-12-02. Supersedes `GUARDRAILS-v0.7.md`; **its rows still bind wherever this file
cites them**, and its text is kept as recorded.
**Scope:** every phase of v0.8.0 (34, 35, 36, 37, 38 — all required under D-87) and every agent working on it.
**Companion records:** `.planning/milestones/v0.8.0-CONTEXT.md` (frozen scope, D-81 to D-85),
`.planning/milestones/v0.8.0-SCOPE-AMENDMENT.md` (D-87),
`.planning/ops/SMOKE-2026-12-02-retroarch.md` (the smoke test and the spike that localized the fault). This
file is the **obeyable** set.

Do not re-ask the owner anything this file, `.planning/AUTONOMY.md` or `.planning/ops/INDEX.md` already
answers. Recompute every figure; never quote one.

---

## 1. The row set

### 1.1 Carried forward, by citation only (not restated — read the source)

| rows | where | note |
|---|---|---|
| **W1–W28** | `GUARDRAILS-v0.7.md` §1 (which cites v0.6 §1, v0.5 §1, v0.4 §1 and v0.3 §1 for W1–W17, I1–I11, R1–R8, A1–A6) | they bind in full. **W14′** (a claim line carries its condition), **W19** (a prediction precedes its measurement), **W21** (a reader stats before it opens), **W23** (a blank is a refusal, never agreement), **W25** (a reader that can hang names its refusal before it opens), **W27** (a GUI-dependent procedure is a handoff row with a gate-checkable precondition) and **W28** (a history pin is regenerated from a scan) do most of the work here |
| **I12–I17** | `GUARDRAILS-v0.7.md` §1.4 | `data/profiles/` gains no profile file; the registry delta is declared and recomputed; **I15** refuses a new gate row for a decision; I14's honest sentence keeps printing |
| **C8–C9** | `GUARDRAILS-v0.7.md` §1.4 | C8 fired (Phase 33 was droppable and ran); C9 still refuses `supports_no_game = "true"` without a project-authored cartridge |
| **R9–R18** | `GUARDRAILS-v0.7.md` §1.4 | R9 (no params-injection seam, no interface seam inside the core), R12 (no claim, no tag/digest/golden move), R13 (no format page for a schema someone else parses), R17 (no new mechanism mid-milestone), R18 (no owner image in a tracked path) bind |
| **A12–A15** | `GUARDRAILS-v0.7.md` §1.5 | the v0.7 atomic shapes; A16–A18 below are this milestone's |
| **the v0.7.0 close's lesson** | `.planning/RETROSPECTIVE.md`, "Carried Into the Next Milestone" | *a figure that must not move needs its non-movement asserted, not assumed* — made a rule as **W32** |

### 1.2 New rows

Each row is one sentence of rule, its discharge, and the thing that proves the mechanism can fail. Every
stand-in is committed (I7) and every liveness guard is shown doing the work, not the comparison.

**W29 — a fault localized to an instruction sequence is fixed with a vector that fails first.**
*Rule:* the reproducing check is committed **red, in its own commit, before the fix**, and the fix's commit
comes after it. The run passing is never the evidence; the vector is. A test written after the fix is not
evidence and may not be described as one. *Discharge:* **gate** — the `cp1610` step's new vector id, whose
red commit is an ancestor of the fix commit, proved by `git merge-base --is-ancestor`. *Stand-in:* the
project's existing vector machinery already proves a vector can fail for its own reason; the ancestry check is
the new part and it is proved by a planted pair on a scratch tree. *Reversal:* a defect that cannot be
reproduced in isolation at all — then the phase records that as its finding and follows the corruption instead
of widening the patch (D-82).

**W30 — an operator's image is never a gate input.**
*Rule:* the gate's oracle for a boot or a picture is a **committed synthetic program** that reproduces the
contract; the run on the operator's own images is an orchestrator act whose figures are **printed** and whose
procedure is a handoff row with a gate-checked precondition (W27). No byte, digest, path or fixture of an
operator image enters the tree, and no case may be named after one. *Discharge:* **review** — the phase's
records show the printed figure and the handoff row; the `hygiene` and `files` steps prove nothing of the
images is tracked. *Stand-in:* a planted copy of an operator-shaped file in a tracked path fails `files`; the
control is the same file in `refs/`, which passes. *Reversal:* an owner decision to commit a redistributable
image with documented permission — a rights decision, not a phase.

**W31 — a boot is measured by state, never by the absence of a fault.**
*Rule:* a phase exit that says "the machine booted" must print the **state** it reached (a register written, a
frame index, a colour count), because this core reports `cpu.fault_reason none` while executing `FFFF` for
ever — the smoke record's own finding. "No fault" is not a boot. *Discharge:* **gate** — the exit figure is an
id or a printed token, never a sentence. *Stand-in:* the spike's own run: `outcome pass`, `fault_reason none`,
and a black frame. That pair is the proof the rule exists. *Reversal:* none.

**W32 — a figure that must not move needs its non-movement asserted, not assumed.**
*Rule:* when a count is declared an invariant for a phase (`steps`, `faults`, `goldens`, `controls`,
`prefix-files`, `binaries-listed`), the phase's own verify block asserts the value **before and after** its
change, not just after. Three times in v0.7.0 a count that should have stayed put was reasoned about instead of
measured. *Discharge:* **gate** — the verify block's two comparisons. *Stand-in:* a planted registry edit that
moves `gates` by one fails the before/after assertion.

### 1.3 Invariants for this milestone

`steps=38`, `faults=238`, `goldens=29`, `controls=420`, `prefix-files=11`, `binaries-listed=0` — each
**recomputed** at every phase boundary and asserted unchanged (W32). A move requires a named retirement in the
same commit and a row in the phase's `SUMMARY.md` saying which mechanism left.

### 1.4 Refusals

[D-88](../milestones/v0.8.0-SCOPE-AMENDMENT.md#d-88--phase-36-compatibility-exception)
limits the R12 exception to Phase 36's verified graphics-memory correction
and affected compatibility checks.

| id | refuses |
|---|---|
| **I18** | a new gate step, fault, golden or control without a named retirement. New checks are **ids** inside existing steps |
| **C10** | **retired 2026-12-02 (D-86): no per-milestone cost budget, no checkpoint word, no per-phase cost line.** `tools/ci-record.sh` keeps appending one row per hosted run because it is free and it is the only record of gate duration; a run whose `total_s` exceeds **300 s** gets one look. Nothing else |
| **R19** | an operator-supplied format reader without its rights row **first** (W12.1), without being build-only, or as an archive member. No `.cfg`, no bank switching, no persistence, no content database |

### 1.5 Atomic shapes

| id | shape |
|---|---|
| **A16** | the red vector, alone, with its own message saying what it reproduces and that it fails |
| **A17** | the fix, with the vector green and nothing else moved — a second defect in the same commit is a second commit |
| **A18** | the finding, when the vector passes in isolation: the corruption's location, the instruction that produced it, and the phase's decision to follow it rather than widen the patch |

---

## 2. The exit block for every phase

Every phase's `SUMMARY.md` ends with these, each recomputed from its own step's output:

```
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=<n> lines=<n> claims=<n> provisional=<n> handoffs=<n> rights=<n> rights-cleared=<n>
tests-expected=<n> tests-executed=<n> tests-missing=0 docs=<n>
invariants-unchanged=yes|<list>
operator-run: <the printed figure this phase reached, or "none this phase">
```

A phase that cannot fill the `operator-run` line and is not Phase 34, 35 or 38 says so and why.

---

## 3. The close-state order (unchanged from `MILESTONE-RITUAL.md` §7)

Green `main` with the push run recorded; clean tree, one worktree, no stashes, no stray branches; PRs and
issues triaged to zero or dispositioned; rulesets applied (`28169379`, `28169381`) with their ids recorded;
records reconciled (REQUIREMENTS traceability, STATE, ROADMAP archive, one CI-EFFICIENCY entry per run,
RETROSPECTIVE, ACCEPTED-DEBT, every handoff row dispositioned); a stale-text sweep; and **one** release
decision line.

**No cost decision is handed over.** The per-milestone cost budget and its checkpoint words were retired by
the owner on 2026-12-02 (`D-86`); see `.planning/milestones/v0.8.0-CONTEXT.md` §5 for what survives (a row per hosted run and one
alarm at 300 s) and why.
