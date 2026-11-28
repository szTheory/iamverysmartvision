# Phase 24: Route, Witness and Close - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-28
**Phase:** 24-route-witness-and-close
**Areas discussed:** none asked — every area was answered by a frozen upstream record or decided autonomously as a reversible technical question

---

## Why nothing was asked

Smart discuss classifies every grey area before presenting it. Every candidate question in
this phase fell into one of two classes:

- **Answered by a record.** The five criteria are written into ROADMAP Phase 24; the close
  procedure is `GUARDRAILS-v0.5` §7's nine sections and four dispositions; the special-path
  limb's shape, tokens and three selftest cases are `v0.5.0-scoping-4-verification.md` row
  `i1` and `v0.5.0-scoping-3-rights-format-packaging.md`; W15/W16 fix the naming and the
  `not run` rule; D-63 fixes "named paths, never a directory walk"; D-59 fixes the closed
  list; D-61 makes the claim figures conditional on the exit. Re-asking any of them would be
  the "never re-ask what a record already answers" defect.
- **Reversible technical.** The six residual choices (the ids file, the limb's placement, the
  selftest fixtures' location, the container naming, the root paths' disposition, when the
  push row is written) are recorded in CONTEXT.md's "Decided autonomously" block and below.

No hard-to-reverse question and no product / UX / preference question was left unanswered, so
no AskUserQuestion call was made and no area was presented.

## Decided autonomously

[auto] [Ids file] — Q: "What names the root paths the limb counts?" → Selected: "`data/expected/root-paths.ids`, one relative path per line, comments allowed" (reversible technical — decided autonomously: one inventory file, and only the limb reads it)
[auto] [Limb placement] — Q: "A new step or a limb in `hygiene`?" → Selected: "an in-step selftest case in `tools/check/steps/hygiene.sh`, with its rows in the existing hygiene selftest inventory" (reversible technical — decided autonomously: `steps` stays 38 and the inventory rule is already enforced)
[auto] [Selftest fixtures] — Q: "Where do the planted FIFO and the two controls live?" → Selected: "under `mktemp -d`, created and removed by the case itself" (reversible technical — decided autonomously: no control directory can carry a FIFO; `MAKE` has no FIFO verb and `build_tree` copies with `cp -R`)
[auto] [Container naming] — Q: "One name or three?" → Selected: "`ivs-gate-linux` for the container, the image and the volume alike" (reversible technical — decided autonomously: one name is one grep to verify removal)
[auto] [The three root paths] — Q: "Remove or accept as debt?" → Selected: "remove, and record the removal with its before-state in the close record" (reversible technical — decided autonomously: untracked throwaway probe leftovers, and the limb's selftest recreates the defect on demand)
[auto] [Push row] — Q: "When is the push row written?" → Selected: "after the push, from the run's own id" (reversible technical — decided autonomously: a row written before the push would be a prediction)

## Claude's Discretion

None. Every answer came from a frozen upstream record or from the reversible-technical block
above.

## Deferred Ideas

- Re-running the closed source list — refused by D-59.
- Marking a discrepancy resolved because a source route closed — refused; a count going down is not evidence.
- A tenth handoff row for the look act — refused; `H16-2` already covers it and `handoffs` stays 9.
- A new gate step for the special-path limb — refused; `steps` stays 38.
- Scheduled fuzzing, a second profile, PAL, ECS, IntelliVoice, a shipped host — out of this milestone.
