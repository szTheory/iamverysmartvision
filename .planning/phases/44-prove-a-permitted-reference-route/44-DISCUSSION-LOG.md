# Phase 44: Prove a Permitted Reference Route - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-04  
**Phase:** 44-prove-a-permitted-reference-route  
**Areas discussed:** Candidate identity and rights, feasibility protocol, conditional fallback

---

## Candidate identity and rights

| Option | Description | Selected |
|--------|-------------|----------|
| Pin the current jzIntv fork commit | Review exact revision and license before any possible local-only build. | ✓ |
| Use the moving `main` ref | Candidate identity could change between review and execution. | |
| Use a prebuilt binary | Version and build provenance would not be tied to the reviewed source pin. | |

**User's choice:** Existing frozen D-96/D-97 direction selects jzIntv first and allows a pinned local-only source build after license review; the phase discussion auto-selected the exact immutable revision.
**Notes:** [OBS] Commit `fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700` identifies the inspected source. Its `COPYING.txt` is GPL v2 and README states GPL v2-or-later. The host has the documented native build prerequisites; no package installation is needed.

---

## Feasibility protocol

| Option | Description | Selected |
|--------|-------------|----------|
| Build and try boot/cart first, then investigate input timing | Could answer custom-media loading, but cannot satisfy the route if deterministic scheduled input is unavailable. | |
| Inspect the pinned candidate's input interfaces and stop at the first required missing capability | Avoids a build that cannot provide the phase's central input evidence. | ✓ |
| Add a local patch or project harness to inject input | Changes the independent candidate path and exceeds the frozen phase boundary. | |

**User's choice:** The existing phase contract requires deterministic input at the committed logical event ticks and forbids adding reference source as a project dependency; the discussion selected the no-go branch using the candidate's specific input-interface evidence.
**Notes:** [OBS] At the pinned source, `--gui-mode` accepts only pause, quit and reset. Debugger scripts expose run/step/state inspection but no controller-event schedule. The committed Beacon schedule maps KEY_3 / neutral / KEY_9 / neutral to guest bytes `$DE` / `$FF` / `$DB` / `$FF` at the named service samples. Host key presses do not establish that schedule.

---

## Conditional fallback

| Option | Description | Selected |
|--------|-------------|----------|
| Treat MAME as an automatic replacement | Would bypass the frozen candidate order and its pre-existing executable gate. | |
| Consider MAME only if a permitted pre-existing binary and authored-media route are available | Preserves the frozen conditional alternative. | ✓ |
| Install MAME to continue | Requires a new environment setup and does not meet the pre-existing-binary condition. | |

**User's choice:** Existing frozen D-96 direction keeps MAME conditional; no alternate executable was found on PATH in the current eligibility check.
**Notes:** Phase 41's MAME finding remains historical and is not repeated as new evidence. The current check only evaluates whether the conditional pre-existing candidate is present; no emulator was installed or run.

---

## the agent's Discretion

- Keep the scope source-only and local. Record exact pin/license, the missing scheduled-input prerequisite and reversal condition; do not build a boot-only route that cannot satisfy the frozen input protocol.

## Deferred Ideas

- Phase 45 / ORACLE-04 is deferred until a permitted independent candidate exposes deterministic tick-scheduled input and the named guest observations using project-authored media.
