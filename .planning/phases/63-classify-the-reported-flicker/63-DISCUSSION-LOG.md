# Phase 63: Classify the Reported Flicker - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-10
**Phase:** 63-classify-the-reported-flicker
**Areas discussed:** rights boundary and title table, authored strobe guests, core-to-host delivery, flicker classifier and controls, decision record and requirements

---

## Rights boundary and title table

| Option | Description | Selected |
|--------|-------------|----------|
| Owner handoff, commit the probe only | Agents do not run owner-local games; the table is produced by the owner and never committed | ✓ |
| Agent runs the owner-local title | Violates the D11 hard stop and the rights boundary | |
| Commit the title table | Title-derived counts are not committable and the project keeps no derived data | |
| New runner observation mode | Bumps the closed report format and every golden for a local observation | |

**Choice:** Owner handoff (`H63-1 not-performed`); commit `tools/flicker-table.sh`, its synthetic-report tests and the rights ledger row. **Notes:** The title classification is `unknown`; the drop rule is pre-committed but not applied without the owner table.

---

## Authored strobe guests

| Option | Description | Selected |
|--------|-------------|----------|
| Two selector images, four scenarios, one in-process edge case | `flicker-vbl` + `flicker-edge`, selected by the controller word; covers all four limbs | ✓ |
| Four separate images | Larger diff for the same vectors | |
| In-process cases only | FLK-02 asks for authored guests and displayed vectors; FLK-03 needs the runner path | |
| Frame hashes as expectations | Hashes are repeatability only, not accuracy | |

**Choice:** Two selector images and four scenarios plus `stic.window.reg-edges`. **Notes:** The early limb's displayed vector is masked; the in-process blocked counter is the discriminator. The derivation is committed before the first run.

---

## Core-to-host delivery

| Option | Description | Selected |
|--------|-------------|----------|
| Extend the host harness with the F-S1 expected plane | Reuses the steady Lamp Tone idle guest; compares every delivered XRGB word | ✓ |
| New steady guest | Unnecessary; the idle guest is already steady with foreground and background pixels | |
| Runner pixel asserts | They never see host XRGB | |
| Libretro probe as the home | Stronger adapter artifact but needs a new mode/process; mirror later if needed | |

**Choice:** Extend `ivs_host_harness.c` with `--expect-frame` and `--flip-pixel`. **Notes:** The check proves adapter fidelity, not rendering correctness; the runner idle case anchors the core side.

---

## Flicker classifier and controls

| Option | Description | Selected |
|--------|-------------|----------|
| Pure `video` classifier with three judges | Input domain is a vector; no suite runtime; existing judge family | ✓ |
| `runner-process` mutants | Duplicates FLK-02's guests and adds runtime | |
| New local classifier tool | Two implementations of one rule risk divergence | |
| Classifier emits the five-category verdict | A vector cannot distinguish mechanism; the decision record combines the evidence | |

**Choice:** `tests/video/video_flicker.c` with `video.flicker.steady` and three judges. **Notes:** The five-category vocabulary belongs to the decision record, not the classifier.

---

## Decision record and requirements

| Option | Description | Selected |
|--------|-------------|----------|
| Phase record + durable PROJECT.md row | `63-DECISION.md`, `docs/video/flicker-classification.md`, D-111; FLK-05 excluded from gate coverage | ✓ |
| Phase record only | No durable one-hop row | |
| Claim FLK-01 Complete from the tool | A tool is not a produced title table; unperformed stays unperformed | |

**Choice:** Both records, FLK-02..05 Complete, FLK-01 not-performed with H63-1. **Notes:** No claim, release or package change; VIS-03 deferred.

---

## Claude's Discretion

None — every area was decided from the fan-out synthesis under the owner's standing autonomous delegation.

## Deferred Ideas

- The per-title table and verdict: H63-1, then VIS-03.
- Death/respawn transition classification: needs a permitted deterministic input schedule (VIS-03).
- A libretro-module delivery check if FLK-05 must classify the actual RetroArch path.

## Decided autonomously

[auto] [Title table] — Q: "Run the owner-local title table in the phase or record it as an owner handoff?" → Selected: "owner handoff (H63-1 not-performed), commit the probe and synthetic tests only" (reversible technical — decided autonomously: agents running owner-local games is a D11 hard stop and the table is not committable)
[auto] [Authored guests] — Q: "One image per guest or two selector images?" → Selected: "two selector images with four scenarios plus one in-process edge case" (reversible technical — decided autonomously: smaller diff, follows the diag-stic-2 precedent, and the in-process case covers the masked early limb)
[auto] [Core-to-host] — Q: "New steady guest or reuse Lamp Tone idle?" → Selected: "reuse the authored idle guest and F-S1 plane" (reversible technical — decided autonomously: it is already steady with foreground and background pixels and the harness already runs it)
[auto] [Controls] — Q: "Runner-process mutants or a pure video-suite classifier?" → Selected: "pure video classifier with three judges" (reversible technical — decided autonomously: the input domain is a vector, not a scenario, and it adds no suite runtime)
[auto] [Decision record] — Q: "Phase record only or phase record plus PROJECT.md row?" → Selected: "both, with FLK-05 excluded from the gate coverage set" (reversible technical — decided autonomously: the durable row is one hop from the claim ledger)
[auto] [Requirement status] — Q: "Claim FLK-01 Complete from the tool or record it not-performed?" → Selected: "record FLK-01 not-performed with H63-1" (reversible technical — decided autonomously: a tool is not a produced title table, and the project never converts an unperformed handoff into a pass)
