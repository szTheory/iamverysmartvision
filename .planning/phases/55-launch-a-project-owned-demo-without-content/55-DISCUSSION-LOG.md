# Phase 55: Launch a Project-Owned Demo Without Content - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-06
**Phase:** 55-Launch a Project-Owned Demo Without Content
**Areas discussed:** entry gate, null-content machine setup, output and verification, lifecycle, metadata and packaging

---

## Entry gate

| Option | Description | Selected |
|--------|-------------|----------|
| Start adapter implementation immediately | Add the null-content and no-file-access checks alongside the module change. | |
| Prove judgeability first | Extend only the existing test route, demonstrate expected-output and no-file-access judges plus live negative controls, then change the module only if the gate passes. | ✓ |
| Drop the phase now | Current cases lack null-content coverage, so treat the entry gate as failed without testing whether the harness can be extended. | |

**Decision:** Prove judgeability first. The frozen scope makes this an entry condition; the read-only review found reusable harness seams but no current test evidence. Absence of coverage is not evidence that the route cannot be extended.
**Notes:** The entry gate must stop before adapter implementation and produce a bounded no-go if the current route cannot make the contract observable.

---

## Null-content machine setup

| Option | Description | Selected |
|--------|-------------|----------|
| Reuse the ordinary file-loading path | Continue to query the system directory and read content or firmware files. | |
| Add an exact null-request branch | For `game == NULL`, use only generated manifested demo assets and in-memory zero GROM before any content-path or system-directory lookup. | ✓ |
| Treat a null path on a non-null request as a demo | Broaden the content contract to infer a demo from `game->path == NULL`. | |

**Decision:** Add an exact `game == NULL` branch; preserve the current refusal for a non-null game with no path.
**Notes:** The branch, fixture provenance, zero-GROM behavior and content-path separation were frozen in the v0.16.0 context and guardrails.

---

## Output and verification

| Option | Description | Selected |
|--------|-------------|----------|
| Count callbacks and distinct colors | Keep the current frame smoke threshold without checking the Lamp Tone oracle. | |
| Check expected output and liveness | Check finite callbacks, expected geometry and named Lamp Tone pixels, plus progress or input response; prove the same judge rejects blank output. | ✓ |
| Use GUI appearance as the phase gate | Require a real frontend session and subjective visual judgment. | |

**Decision:** Check the project-derived callback output and liveness in the fake frontend; keep an isolated GUI run supplemental and optional.
**Notes:** The current generic frame check does not prove the Lamp Tone output. The frozen verification strategy requires same-judge negative controls and no accuracy claim.

---

## Lifecycle

| Option | Description | Selected |
|--------|-------------|----------|
| Require `retro_init()` between loads | Accept a direct reload refusal after `retro_unload_game()`. | |
| Test direct unload and reload | Verify `load(NULL) → run → unload → load(NULL) → run` without another `retro_init()`, and regress ordinary content behavior. | ✓ |

**Decision:** Test direct unload/reload. This follows the frozen success criterion and the Libretro core lifecycle contract; no API signature changes.
**Notes:** The existing unload path destroys machine storage, so the direct reload sequence is a shared lifecycle seam that needs explicit regression coverage.

---

## Metadata, documentation, and packaging

| Option | Description | Selected |
|--------|-------------|----------|
| Advertise no-content support before behavior exists | Change the metadata pin separately from runtime implementation. | |
| Change metadata with tested behavior | Set the `.info` value and pin only after the no-content launch is judged; keep the build-only, uninstalled boundary. | ✓ |
| Install or release the module | Add package/release behavior as part of the demo. | |

**Decision:** Keep metadata aligned with tested behavior and preserve the build-only boundary.
**Notes:** No release, version, package, claim, third-party content, or new CI lane is in scope.

---

## the agent's Discretion

- Internal helper names and the smallest source/build/test structure that satisfies the frozen boundary.

## Deferred Ideas

- None added during discussion.

## Decided autonomously

[auto] [Entry gate] — Q: "When can the module change begin?" → Selected: "Only after a test-only feasibility gate passes" (reversible technical — decided autonomously: the sequence can be changed before production code lands)
[auto] [Test route] — Q: "Where should recurring checks live?" → Selected: "Extend the existing dynamically loaded fake frontend and source-included access harness" (reversible technical — decided autonomously: the verification can be reorganized before its cases are pinned)
[auto] [Demo inputs] — Q: "How should the demo source its machine images?" → Selected: "Use the existing manifested project fixtures as build-generated inputs" (reversible technical — decided autonomously: generated inputs change without a public format or API migration)
