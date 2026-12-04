# v0.12.0 guardrails — MAME Playability Reference

**Status:** Frozen upstream scope for v0.12.0. Read with
.planning/AUTONOMY.md and .planning/ops/GUARDRAILS-v0.11.md. These rows do not
replace standing policy.

| ID | Guardrail | Reversal / disposition |
|---|---|---|
| V12-1 | MAME 0.289 is the required Phase 45 candidate under delegated D-100. Resolve the tag to a full SHA and review exact COPYING, file notices and dependencies before source checkout/build. | Unclear terms or unsupported prerequisite means candidate-specific no-go; do not acquire/build. |
| V12-2 | Build only in one task-owned temporary directory, with existing tools/dependencies. Use the authored boot stub, Beacon Catch and IVSS only. An exec.bin-named stub is a test substitute, not real EXEC. | Restricted/owner media, system changes, unreviewed dependencies or source patches/injectors outside scope mean stop. |
| V12-3 | A route go requires exact scheduled input to be sampled by the guest, V_PROGRESS=8 and named semantic state. Emulator clock/output alone is not liveness. | Missing any required observation is a no-go, not an inferred pass. |
| V12-4 | Keep a 10-second scenario bound and 60-second outer watchdog. A frozen-progress stand-in must fail the same judge while time/output advance. A KEY_9/score-suppression stand-in must fail the semantic judge while run liveness remains. | If either stand-in is accepted or cannot reach its predicate, no go. |
| V12-5 | Phase 46 is conditional on Phase 45 go; freeze build/model/media/mapping/timing/checkpoints/tolerances first. Compare shared semantic observations and only equivalent raw A/V channels. | On a Phase 45 no-go, remove Phase 46 before planning and retain ORACLE-04 deferred. |
| V12-6 | No new recurring gate, CI, test ID, fault, golden, package content, claim, compatibility label, tag or release by default. Do not commit source, binaries, generated media or raw outputs. | Revisit CI only for a stable rights-clean route, a distinct recurring failure class, live negative control and useful measured cost. |
| V12-7 | P2, D10, D11, no-PII and published-history rewrite stops remain in force. | No release, owner-image run, hardware qualification or history rewrite is part of this milestone. |

**Milestone decision reconciliation:** D-92 initially chose MAME first; D-96
later selected jzIntv first for v0.11; D-97 granted a jzIntv-specific build
permission. D-100 now selects and narrowly authorizes the MAME route for v0.12.
D-99's protected-main records boundary remains in force and does not authorize
runtime output publication.
