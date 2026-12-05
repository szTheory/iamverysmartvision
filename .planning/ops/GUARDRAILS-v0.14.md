# v0.14.0 Execution Guardrails

**Status:** Frozen upstream policy for MAME Playability Reference. The phase
sequence and evidence contract are in
[v0.14.0-CONTEXT.md](../milestones/v0.14.0-CONTEXT.md); the five scoping notes
are linked from that context.

## Phase activation and retarget checklist

1. **Phase 53 is the only phase in the initial active queue.** Phase 54 is
   conditional. Do not plan or run it unless Phase 53 has a verified go against
   every source, rights, media, guest-input, progress, observation, repeatability
   and control condition. A Phase 53 no-go drops Phase 54 before planning and
   leaves ORACLE-04 deferred.
2. Before any phase plan or execution, compare the target phase number,
   requirement, exit and artifact names with the frozen context and
   `.planning/REQUIREMENTS.md`. Phase numbers 51/52 are reserved for visual
   candidates; do not reuse them. A changed candidate, source revision, media,
   fixture, schedule or project-core work requires a recorded scope amendment.
3. Before source acquisition or build, resolve the official `mame0289` tag and
   review exact-revision `COPYING`, selected-target file notices, bundled
   components, linked system libraries and required dependency terms. Stop
   before checkout/build if the use/notice/dependency closure is unclear or
   restricted. A hash establishes identity, not rights.
4. Before each run, confirm the single task-owned temporary directory exists
   outside the repository, the predeclared build/resource cap and watchdog are
   active, the fixture and schedule match the context, and no prohibited
   content or host changes are needed. If any item fails, record the first
   blocker and stop before the dependent action.

## Execution invariants

5. **Use only authored Beacon Catch material.** The boot stub, fixture source
   and committed IVSS schedule are the complete allowed inputs. Any stub named
   `exec.bin` is a test-only substitute, not the real EXEC. Do not use
   commercial or owner-held images, restricted firmware, title captures,
   screenshots, manuals or third-party reference media. Do not contact an
   external rights holder as part of this milestone.
6. **Keep the candidate disposable.** MAME source, build tree, executable,
   converted cartridge, scripts, configuration, logs, traces and raw outputs
   stay in one task-owned temporary directory. Use installed tools only; do not
   install globally, alter system packages, add a project dependency, integrate
   or patch MAME, or create persistent host state. Stop task-owned processes
   and remove the temporary directory before handoff. No automatic retry or
   hosted build after the resource cap is reached.
7. **Judge the guest, not the host.** A scheduled host input is not a guest
   sample; an advancing clock, live window, changing pixels or repeated digest
   is not proof of progress or correctness. Preserve the frozen input/sample
   ticks and separately observe guest input, `V_PROGRESS`, semantic state,
   raw video, raw audio and host presentation. Missing values are unavailable
   evidence, never agreement.
8. **Use live controls through the same judge.** Phase 53 requires the live
   positive route plus a frozen-progress stand-in and a live `KEY_9`-suppressed
   input/semantic stand-in. Each negative must fail for its named reason while
   unrelated activity remains live. If the route stops before runtime, mark
   controls not run with the preceding blocker. Phase 54 needs its own positive
   and live negative comparison controls; reuse a stand-in only if it proves
   that same comparison judge is live.
9. **Freeze comparison interpretation before paired runs.** Phase 54 compares
   only predeclared common semantic observations. Raw video/audio are compared
   only when signal, mapping and tolerance are justified in advance. Agreement
   is not an oracle; a mismatch identifies a lead, not which implementation is
   wrong. A missing raw channel does not invalidate otherwise useful semantic
   observations.
10. **Do not promote exploratory evidence.** Add no claim, compatibility label,
    persistent gate/check, CI lane, test ID, fault, golden, dependency,
    package member, version, tag, release asset or product change. A later
    automation or implementation proposal needs its own decision, a distinct
    recurring failure, measured useful cost and live controls.

## Stop conditions and authority limits

Stop at the first applicable boundary and record the evidence and reversal
condition:

- The exact source identity, required notice/license terms, dependency closure
  or local use terms are unclear or restricted: stop before source checkout or
  build.
- Startup requires the real EXEC, owner-held firmware or other unpermitted
  media: stop before acquisition or guest execution.
- The authored cartridge format, conversion, address mapping, guest input
  schedule, sampled state or named observation is unsupported or unclear: do
  not interpret a run as a go.
- Guest-sampled input, `V_PROGRESS=8`, the named semantic checkpoints,
  repeatability, the watchdog or the same-judge controls fail: record a
  candidate-specific no-go. Do not generalize to another MAME revision or
  emulator.
- The local resource cap is reached: stop with the bounded result and no
  automatic retry, alternate candidate or hosted build.
- Phase 53 is not verified go: drop Phase 54 before planning. Keep ORACLE-04
  deferred with its current reopening condition.
- Comparison suggests a graphics defect, title behavior, new core work or a
  recurring regression: retain the bounded observation and stop before
  expanding into VIS-02, VIS-03, controller work or CI.

P2 remains a software-publication blocker; this milestone does not rewrite
published history. D10 physical qualification and D11 owner-held EXEC/GROM use
remain hard stops. VIS-02 requires its own permitted title witness, live
progress and same-judge omission/stall controls. VIS-03 requires its own
independently expected transition sequence and live controls. Controller work
remains gated on readable representative gameplay geometry. None of these
gates is satisfied by Beacon Catch.

No public software release, rights-bearing media/source commit, tag, package
change, physical measurement, owner-file run, paid service or external
permission request is part of this milestone. Stop before such an action.

## Discussion, verification and definition of done

- **Discuss:** begin from the frozen context, name only the current phase's
  open assumptions and acceptance criteria, and check all changed scope against
  the retarget checklist above. Use the project multi-lens/adversarial
  discussion protocol only for a material unresolved decision. Follow the
  frozen recommendation or document an authorized scope amendment; do not ask
  for an acknowledgement of a delegated decision.
- **Verify:** work backward from the phase exit. Use machine-observable checks
  for every observable criterion, with bounded execution and a live negative
  control where the check could pass vacuously. Do not substitute a project
  core check, clock advance, screenshot or repeated hash for the independent
  MAME/guest observation. No human UAT or handoff is required for these
  machine-judged outcomes.
- **Phase 53 done:** record the exact candidate pin, rights/preflight result,
  route boundary, guest input/progress/semantic observations, controls run or
  not run, first blocker and reversal condition. Use `53-RESULT.md`,
  `53-ROUTE.md` and `53-VERIFICATION.md` as applicable. Remove all candidate
  processes and temporary materials, then verify cleanup.
- **Phase 54 done:** only after Phase 53 go, record the frozen comparison
  protocol, paired scalar semantic results, channel availability, controls and
  narrow conclusion in `54-COMPARISON.md`, `54-VERIFICATION.md` and
  `54-RESULT.md`. Keep agreement/mismatch limits explicit and clean all
  candidate processes and temporary materials.
- **Milestone close:** reconcile ORACLE-05/04 traceability and any dropped
  phase, accepted debt, STATE, roadmap/archive, CI ledger if a hosted run
  occurred, rights dispositions and one release-decision line. The release
  remains `READY, NOT PUBLISHED: blocked by P2` unless the existing P2, rights,
  package, qualification and authority gates are independently cleared. Apply
  the full clean-state checklist in
  [MILESTONE-RITUAL.md](MILESTONE-RITUAL.md) before closing.
