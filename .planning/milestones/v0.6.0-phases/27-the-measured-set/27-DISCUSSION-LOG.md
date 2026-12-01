# Phase 27: The Measured Set - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-11-29
**Phase:** 27-The Measured Set
**Areas discussed:** the probe and the canary, what is measured and what `live` means, the comparison/deviation/stand-ins, cost and counts
**Mode:** autonomous smart discuss with the `.planning/AUTONOMY.md` §2 fan-out (two research points in parallel with an adversarial pass), one recommendation auto-selected per point. No owner question was asked: every decision is delegated or settled by a record.

---

## The probe and the canary

| Option | Description | Selected |
|--------|-------------|----------|
| One canary in the gate; the 29-variant census is a throwaway local act | Measured: 29 variants cost 19.79 local user cpu-s ≈ 33 hosted, 12× the line; the memmap generator caps a root at 18 profiles so the census needs two batches | ✓ |
| Build 29 variant targets in the gate | "Every prediction run against the machine" read literally; 33–42 hosted cpu-s against a 2.74 line and a 3.01 milestone headroom | |
| No canary at all | Cheapest; loses the only limb that re-reads a generated table | |

**Choice:** the canary plus the local census. **Notes:** `covered=4/4` is read from the four `*_PROFILE_COUNT` macros against the scratch root's own glob count (two substrates, so 3/4 is reachable); the existing `machine.create.tables-cover-registry` test is necessary but not sufficient because all four macros fall together.

| Option | Description | Selected |
|--------|-------------|----------|
| Extend `GEN_`/`CONSUMER core:<src>` to four consumers per probe | Measured: one includer per generated include; rebuilding one leaves `ivs_stic_params_get(1)` NULL | ✓ |
| Rebuild only the STIC consumer | Cheaper; the probe would read NULL rows for three families | |

---

## What is measured, and what `live` means

| Option | Description | Selected |
|--------|-------------|----------|
| `live` = a table diff against the base row | Measured: a dropped mutation and a typo'd field key both generate rc=0 with a row identical to the base | ✓ |
| `live` = the generator's exit code | Free; proves nothing (the generators range-check nothing) | |

**Choice:** the table diff, with the canary's `live` able to be 0.

| Option | Description | Selected |
|--------|-------------|----------|
| A separate pinned `profile-live.ids` | The falsifier's `variant=` prints the dependent id (19 of 29 print `-`); re-freezing a shipped contract is a W9 append with its own decision | ✓ |
| Change the falsifier's frozen row schema | One file; re-freezes a contract Phase 26 shipped | |

| Option | Description | Selected |
|--------|-------------|----------|
| `measured` = a field count from the measurements directory | `compared` counts keys (31); `measured` can only be 29 — two sources, so one cannot restate the other | ✓ |
| `measured` = `compared` | One figure; makes `measured=29` a restatement of `compared=31` | |

---

## The comparison, the deviation and the stand-ins

| Option | Description | Selected |
|--------|-------------|----------|
| A `differ=1` row is an appended deviation with its own commit | A10; the frozen prediction is never edited and the pins still recompute | ✓ |
| Edit the prediction | One file; makes the prediction a fit to its result (lesson 19) | |

**Choice:** the appended deviation, plus the raw probe stdout committed beside the rows so a transcription cannot pass as a measurement.

| Option | Description | Selected |
|--------|-------------|----------|
| Two in-step cases (`variant-not-live`, `probe-member-absent`) | 0.10 hosted; `steps=38` and `controls=420` hold | ✓ |
| A control directory | 0.31 and the controls are budgeted for Phase 29 | |

**Notes:** today a probe naming an absent member is a *compile* error, not a named refusal, so the case is a source-text/accessor-shape probe rather than a build.

---

## Cost and counts

| Option | Description | Selected |
|--------|-------------|----------|
| Price from 2.590 cumulative and correct the frozen canary figure where it lives | Phase 26 left 3.01 under 5.6; 27 + 29 are priced 2.88, so 0.13 of spare. The frozen 1.81 and the scoping pass's 1.71 local (2.86 hosted) disagree | ✓ |
| Average the two canary figures | Hides a defect instead of correcting it (R15) | |

**Choice:** the correction in 27-01's own checkpoint.

---

## Claude's Discretion

Scratch root layout, the probe executable's name and output format, and the two-batch split of the 29 — provided each batch's commands are recorded and the rows are committed with their raw probe output.

## Deferred Ideas

- The lookup, the deferred list and the close (Phase 29); `deferred=0` stands and Phase 29 names the 13 policy-refused and 6 inert fields as "this tree cannot measure" with their reversals.
- D1 and D2 stay accepted debt rows; the 31 parked records-debt rows stay parked.

---

## Decided autonomously

[auto] [Probe] — Q: "Is the 29-variant census a gate act?" → Selected: "no — a throwaway local act with the rows committed" (reversible technical — decided autonomously: the census is a command, not a mechanism)
[auto] [Probe] — Q: "One generator run per variant or per root?" → Selected: "per root" (reversible technical — decided autonomously: a loop bound in one script)
[auto] [Live] — Q: "Can live be the generator's exit code?" → Selected: "no — a table diff against the base row" (reversible technical — decided autonomously: one comparison in the probe)
[auto] [Live] — Q: "Change the falsifier's frozen schema to carry the variant id?" → Selected: "no — a separate pinned file" (reversible technical — decided autonomously: a new inventory is a one-commit append)
[auto] [Measured] — Q: "Is measured the falsifier's compared?" → Selected: "no — a field count from the measurements directory" (reversible technical — decided autonomously: one more stat)
[auto] [Unmeasured] — Q: "Is a field without an accessor measured behaviourally?" → Selected: "only if a committed read reaches it; otherwise unmeasured with its reversal" (reversible technical — decided autonomously: a class word and a pointer)
[auto] [Stand-ins] — Q: "New control directory for the not-live case?" → Selected: "no — two in-step cases" (reversible technical — decided autonomously: a here-doc in an existing harness)
