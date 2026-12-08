# Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in `56-CONTEXT.md` — this log preserves the evidence and alternatives considered.

**Date:** 2026-12-07
**Phase:** 56-Prove Beacon Catch Through the Dynamically Loaded Module
**Areas discussed:** runtime and test seam, schedule and callback oracle, feasibility and scope

---

## Runtime and test seam

| Option | Description | Selected |
|--------|-------------|----------|
| Add a production-facing debug or guest-memory surface | Would expose guest progress to the frontend, but changes a public production surface and exceeds the frozen scope. | |
| Reuse the existing dynamically loaded fake frontend with ordinary project content | Tests the current public module contract and uses the registered callbacks and path-based content loader. | ✓ |

**User's choice:** No prompt; selected autonomously under project owner delegation and the frozen v0.17 scope.
**Notes:** Read-only code review found the module samples input once at the start of `retro_run`, advances at most one frame, delivers XRGB video and converted PCM callbacks, and exposes no RAM view. The existing fake frontend already loads the module and project-generated content.

---

## Schedule and callback oracle

| Option | Description | Selected |
|--------|-------------|----------|
| Reuse the IVSS input ticks as written | Those events are mid-frame and do not represent frontend polling at each `retro_run` boundary. | |
| Derive and freeze a separate frame-aligned schedule and callback predicates | Relates offered input and guest servicing to the merged module's actual frame cadence, then judges objective pixels and converted PCM separately. | ✓ |
| Use input bits, callback counts, memory, or serialized state as the objective | These do not independently show guest progress and memory export is absent; this conflicts with the frozen evidence contract. | |

**User's choice:** No prompt; selected autonomously under project owner delegation and the frozen v0.17 scope.
**Notes:** Parallel read-only research found the authored KEY_3 → neutral → KEY_9 sequence is statically plausible and identifies a distinct score pixel and tone. First-call alignment, callback sample/block semantics and exact marker tolerances still need derivation before the first positive run. A six-call cap is only a candidate.

---

## Feasibility and scope

| Option | Description | Selected |
|--------|-------------|----------|
| Implement recurring tests or change the module before proving the objective | Would commit an oracle before the actual callback seam proves it can reach the objective. | |
| Run a bounded test-only feasibility gate first, then implement only if its positive and live controls pass | Preserves the explicit no-go path and limits changes to what the current public seam demonstrates. | ✓ |

**User's choice:** No prompt; selected autonomously under project owner delegation and the frozen v0.17 scope.
**Notes:** The phase remains conditional. A failed schedule, content route, callback oracle or live control results in `56-NO-GO.md` before implementation, with exact reopening evidence.

---

## Decided autonomously

[auto] [Runtime and test seam] — Q: "Which consumer path should exercise the module?" → Selected: "Reuse the current dynamically loaded fake frontend and ordinary content route" (reversible technical — test-only changes do not alter the module contract)

[auto] [Schedule and callback oracle] — Q: "How should module input timing relate to the existing IVSS schedule?" → Selected: "Derive separate frame-call transitions from the merged module and guest source" (reversible technical — the schedule can be regenerated before recurring use)

[auto] [Schedule and callback oracle] — Q: "What evidence can establish the guest objective without a memory view?" → Selected: "Predeclared callback pixels and converted PCM, judged separately from offered input and callback delivery" (reversible technical — the predicates remain test-only until frozen)

[auto] [Feasibility and scope] — Q: "When may recurring tests or production code change?" → Selected: "Only after the test-only feasibility gate passes" (reversible technical — this is the explicit phase sequencing boundary)

## the agent's Discretion

The exact test-only probe shape, frame ordinals, pixel extraction, PCM window and tolerances are for the phase planner/executor to derive from the current source and callback conversion behavior before the first positive run.

## Deferred Ideas

No new ideas were raised. Existing deferred work remains listed in `56-CONTEXT.md` and the frozen v0.17 milestone scope.
