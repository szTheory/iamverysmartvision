# Phase 39: Isolate the Black Frames - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log records the alternatives considered.

**Date:** 2026-12-02
**Phase:** 39-Isolate the Black Frames
**Areas discussed:** Probe Input and Bounds, Observation and Attribution, Failure Controls and Outcome

## Research synthesis

| Area | Option considered | Finding |
|------|-------------------|---------|
| Probe input | Existing Lamp Tone idle scenario | Selected: authored, rights-clean, bounded to 13 raw frames; frame 0 is intentionally undisplayed. |
| Probe input | New project-only frame-train fixture | Deferred: would require source, recipe, manifest, and new expected behavior before the existing fixture is tried. |
| Observation seam | Raw runner output only | Rejected for this question: it cannot locate a mismatch introduced by the Libretro adapter. |
| Observation seam | Task-local raw-slot to callback comparison | Selected: record every slot and callback, paired by ordinal, while keeping raw and converted pixels distinct. |
| Failure controls | Aggregate hashes or distinct-color count | Rejected: an isolated blank frame can be hidden by other frames. |
| Failure controls | Per-frame pixel/state assertions and live stand-ins | Selected: include missing frame, blank active frame, frozen progress, and callback failure through the same judge. |

## Decided autonomously

[auto] [Probe Input and Bounds] — Q: "Which project-authored input should bound the check?" → Selected: "Reuse the 13-frame Lamp Tone idle scenario." (reversible technical — the local probe input can be changed without altering a public contract)
[auto] [Probe Input and Bounds] — Q: "How many frames should the task-local capture inspect?" → Selected: "Inspect the existing complete 13-frame stream, below the 16-frame cap." (reversible technical — this is a local capture parameter)
[auto] [Probe Input and Bounds] — Q: "How should the first undisplayed frame be interpreted?" → Selected: "Keep frame 0 as the expected startup baseline and inspect frames 1–12 as active frames." (reversible technical — the local expectations can be regenerated from the existing scenario)
[auto] [Probe Input and Bounds] — Q: "Should the probe create a new fixture?" → Selected: "No; use the existing authored fixture and keep all new probe material temporary." (reversible technical — no tracked fixture contract is introduced)
[auto] [Observation and Attribution] — Q: "How should raw slots and frontend callbacks be paired?" → Selected: "Join them by ordinal and require a one-to-one count." (reversible technical — the pairing rule is local to this probe)
[auto] [Observation and Attribution] — Q: "Which synchronized values should each raw-slot row contain?" → Selected: "Guest progress, event tick, frame index, display flag, and expected pixel probes." (reversible technical — the report schema is task-local)
[auto] [Observation and Attribution] — Q: "Which callback values should be recorded separately?" → Selected: "Callback ordinal, geometry, pitch, and matching converted pixel probes." (reversible technical — these fields do not change the Libretro interface)
[auto] [Observation and Attribution] — Q: "What should distinguish an active valid frame from a blank one?" → Selected: "Use derived marker-pixel expectations and the displayed flag for each active frame." (reversible technical — expected pixels can be regenerated without a contract migration)
[auto] [Failure Controls and Outcome] — Q: "Which failure stand-ins should exercise the same judge?" → Selected: "Missing frame, blank active frame, frozen guest progress, and missing or altered callback." (reversible technical — stand-ins remain temporary judge inputs)
[auto] [Failure Controls and Outcome] — Q: "What should happen if the authored path does not reproduce the symptom?" → Selected: "Record bounded non-reproduction and the next discriminating observation; do not change the core." (reversible technical — this follows the already frozen W34 boundary)
[auto] [Failure Controls and Outcome] — Q: "What ordering applies if a CPU instruction sequence is implicated?" → Selected: "Land an independently derived red vector by itself before any fix and prove ancestry." (reversible technical — W29 already defines this conditional order)
[auto] [Failure Controls and Outcome] — Q: "Should this probe become a permanent gate?" → Selected: "No; retain no new gate or golden unless recurring value is demonstrated and a retirement is named." (reversible technical — the throwaway probe can be discarded without CI changes)

## the agent's Discretion

No open product or interface preferences.

## Deferred Ideas

Observe what a frontend displays after the Libretro callback only if a reproducible downstream discrepancy is available.
