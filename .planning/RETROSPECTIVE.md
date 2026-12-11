# Project Retrospective

*A living document updated after each milestone. Lessons feed forward into future planning.*

## Milestone: v0.13.0 — BurgerTime Visual Recheck and Localization (closed 2026-12-05)

**Phases:** 1 | **Plans:** 1 | **Tasks:** 1
**Outcome:** VIS-04 closed as a bounded no-go over the reviewed project records; Phase 50 passed all 5 must-haves. No title runtime, owner media, title input, or host presentation was used. VIS-02/VIS-03 remain deferred under their separate gates. No emulator code or compatibility claim changed.

### What Worked

- The phase kept the question at the records boundary and named the six missing prerequisites and conjunctive reopening condition. That produced a useful result without crossing title-content or owner-media authority boundaries.
- The first candidate's generated `.planning/state.json` diff was caught before merge. Rebuilding the candidate from `main` preserved the phase archive while excluding the generated path; the clean PR merged and the superseded PR was closed.
- Local and hosted verification agreed: `sh`, `dash`, and Ubuntu 24.04/GCC 13.3 each passed 38/38 steps and 420/420 controls; `act pull_request --dryrun` passed the workflow-shape check. Phase verification passed 5/5 must-haves.

### What Cost Time

- The final Ubuntu gate took 863 seconds under amd64 emulation. This is local-emulation overhead; the hosted PR gate and exact main push completed in 179 and 221 seconds. Both hosted totals remain under the 300-second review trigger, and their c-faults/c-tests overlap and coverage were unchanged, so no CI scheduling change was indicated.
- The first artifact PR required a corrected replacement because it included generated state. Keep an explicit changed-path check for `.planning/state.json` before publishing records branches.

### Carry Forward

- Keep VIS-02 and VIS-03 separate; reopen only when their accepted-debt evidence gates are met. D10/D11, content rights, package readiness, and P2 continue to block a software release.
- Reconcile the final records PR's own CI rows at the next records boundary, as required by the established self-recording convention.

## Milestone: v0.1.0 — Machine Core Foundations

**Shipped:** 2026-11-24
**Phases:** 8 | **Plans:** 130 | **Tasks:** 151
**Release:** `v0.1.0` pre-release on the artifact commit `3fe5373`

### What Was Built

A deterministic, headless Intellivision (2609-family NTSC) machine core and the
evidence apparatus around it.

- **Core**: CP-1610 CPU (all 74 opcode family rows, interrupts, bus request, SDBD), a profile-driven memory map with typed content loading and typed refusals, IVSC v1 cartridges, both hand controllers as first-class input, an AY-3-8914-class PSG with raw audio and a cycle-stamped write log, and a STIC producing a raw 159 x 96 palette-index framebuffer with MOBs, collisions, delay and border extension.
- **Exact-build snapshots**: IVSN v1 with an 88-row hidden-state oracle, 18 named hard-point cuts, and corruption/fuzz families that refuse bad input without touching the instance.
- **Host surfaces**: a headless runner with a scripted scenario language, an installed consumer proving the package independently of the source tree, and `ivs-bench` with four digest-asserted workloads.
- **Evidence apparatus**: a claim ledger bound to profile + evidence tier + artifact, a discrepancy log with pinned defaults, fixture manifests with recipe digests, a blind-second-read discipline, and one local gate command (`tools/gate.sh`, 38 steps) mirrored by hosted CI.
- **Release machinery**: a strict tag glob, a draft-first release workflow, a version policy that refuses tag/header/package skew, and a content-based release asset checker.

### What Worked

- **Oracle before code.** Deriving the expected values (frames, vectors, assertion blocks) and committing them before any implementation caught every divergence on the first run and made "the program is wrong" distinguishable from "the oracle is wrong".
- **Blind second reads.** Two independent reads of the CP-1610 family table and the hidden-state checklist, each frozen by a named commit, turned agreement into a countable fact (`second-read=12/12`, `state: closed` with 0 corrections).
- **Negative controls as first-class artifacts.** 380 controls, 235 named faults and a self-testing control runner meant that "this check can fail" was itself checked, which is what kept the gate from rotting into ceremony.
- **Installed-consumer proof.** Building the consumer against the installed archive (and, at release, against the shipped archive) caught packaging and include-path drift that source-tree tests cannot see.
- **One table, one serializer.** Driving the writer, reader, validator and restore commit from a single field table made snapshot completeness a machine-checked property (every instance byte covered exactly once) rather than a review exercise.
- **Cost measured as a normalised ratio.** `r = cpu_s / build_s` with a last-five median kept the CI conversation about code rather than about runner speed, and every checkpoint ended with a recorded decision instead of a feeling.

### What Was Inefficient

- **Plan prose vs the frozen specification.** Twice the plan sentence and the oracle disagreed (restore check order, witness selection) and the specification won after the plan had been written against the other reading. Lesson 19 exists because this cost rework.
- **Heavy suites priced by id count.** Wave B was planned at 12 to 16 hosted cpu-s and measured 21.4, because one suite of 61 ids costs 3.3 local cpu-s on the sanitized preset. Lesson 22.
- **Checks that could pass vacuously.** A round-trip hook that did nothing, a benchmark stand-in that never handed on the cadence, and three inert witnesses were all found late. Lesson 20 turned "give every equivalence check a liveness guard" into policy.
- **Container gate stalls.** Three runs were lost to docker or emulation stalls, once by starting a second run that destroyed the first log. Lesson 18.
- **Stale verification at the close.** Seven of eight phase verification records read `stale` at milestone completion because later phases legitimately edited shared files (`README.md`, `data/claims.json`, `tools/gate.sh`). The override was bounded and stated, but a milestone that re-verifies at the end would have avoided the bookkeeping.

### Patterns Established

- **Appended-note corrections to frozen oracles** (`data/expected/state-sweep-notes.ids`, the as-built sections of `docs/formats/ivsn-v1.md`), never edits of frozen lines.
- **One shared rule list per rule family** (`ivs_snap_inv_rules[]`), so a predicate cannot exist in two compositions that drift apart.
- **Derived constants over guessed ones**: the snapshot clock slack is `psg.max_unit_ticks`, re-proved by a bounds test, not a hand-picked number.
- **`[claim:CL-NNNN]` / `[nc]` tagging** as the price of writing a claim-shaped word in public text, with a tripwire and a control.
- **A tier identifier is not a claim** (the one exemption in the text scan).
- **Cost checkpoint → recorded decision** (`no-lever` / `lever-required` / `lever-applied`) at every wave boundary.

### Key Lessons

1. Put the order, the reasons and the witnesses in the oracle document first; when plan prose and the specification differ, the specification wins and the plan sentence is recorded as a deviation.
2. Every equivalence, round-trip or witness check needs a guard that the compared thing actually happened, and a scratch stand-in showing it fail.
3. Price a new heavy suite by measurement in the plan that adds it, and read the median of the last five hosted rows, not one row.
4. A recorded condition the host did not meet is kept as taken and said plainly (the benchmark baseline at load 5.96).
5. Never start a second container gate to read the first; copy the log first.
6. Reference figures are not as-built figures: derive timing asserts and mutant patches from the words and cycles actually emitted.
7. A skipped id is a counted id, declared in both inventories with a control in each direction.
8. A frozen oracle takes corrections as appended notes with their own commit.

### Cost Observations

- **Model mix:** one model family wrote the derivations, the programs, the checklist and the core; executors ran one plan at a time with an orchestrator spot-check between plans. No per-model cost split was recorded.
- **Sessions:** many; the project ran as a long autonomous sequence with explicit pause and resume handoffs (`.planning/HANDOFF.json`, `.continue-here.md`), both of which proved worth writing.
- **Notable:** the hosted gate's normalised cost stayed flat across the milestone (`r` median 7.78 at the Phase 7 close, 7.80 at the Phase 8 close, 7.86 after the stage-2 rows) while absolute work grew (235 faults, 4,958 expected tests). That is the metric doing its job: the median moved less than the spread of a single row (7.20 to 8.39).

---

## Milestone: v0.2.0 — Registered Evidence, Reachable Runs, Replayable Input

**Shipped:** 2026-11-25
**Phases:** 4 resolved (9, 10, 11 delivered; 12 dropped at its entry gate) | **Plans:** 20
**Release:** `v0.2.0` pre-release on the artifact commit `8f017e7`, published 2026-11-26 after
the housekeeping pass cleared P5.

### What Was Built

- **The gate's cost level settled by measurement.** Lever (3) and trims (a), (c), (d) landed in
  cost-only commits, a hosted row followed them and their ancestry was proved, and trim (b) was
  declined with its measurement. The preflight partition takes local time-to-first-signal from
  79 s to 31 s with byte-identical normalised output.
- **The invisible evidence gap closed.** 17 requirements whose named faults already ran were
  registered (306 to 337 rows, 90 to 110 gates) against mechanisms that already existed, with the
  must-be-covered set derived from the requirement records and a two-directional exclusion ledger.
- **A person can obtain and run it.** `docs/running.md` names three measured commands;
  `tools/release-rehearse.sh --source-route` takes the released archive to 124 of 124 golden lines
  in a clean extraction.
- **Colour kept out of the core and out of every claim.** `docs/presentation.md` freezes six
  clauses; the refusal that enforces the load-bearing one already existed.
- **What a human owes became a ledger.** Five `evidence: none` rows, and a claim can no longer cite
  a handoff artifact.
- **A run is recordable and replayable.** IVSL v1 is input-only by construction; replay reproduces
  the nine digest lines and the applied-event chain with the vacuity closed three ways.
- **Phase 12 was dropped with its reason written before any third-party file was read.**

### What Worked

- **Oracle before code, again.** `docs/formats/ivsl-v1.md` came before the tracer, and its grammar
  made "no content digest" a property of the bytes rather than a promise.
- **Priced levers.** Measuring before changing kept the gate at 38 steps and spent 4.5 of the 21
  hosted cpu-s the milestone opened with.
- **Derived inventories.** The must-be-covered set and the preflight partition are computed, so a
  deleted line fails instead of silently shrinking coverage.
- **The droppable phase.** Phase 12 absorbed a rights refusal and a cost reading at its own entry
  gate instead of at the close.

### What Was Inefficient

- **Three executors stopped at a 1800 s dispatch limit** and their plans were closed by the
  orchestrator, including the Phase 9 cost measurement that was never taken.
- **Four review rounds found 3 blockers and 13 warnings in work already `passed`**, two in a phase's
  central deliverable.
- **The cost metric was read as authoritative in one record and untrustworthy in another**, and the
  decisive arithmetic was printed only at the close.
- **A frozen-oracle rule designed for archives was applied to a live specification**, leaving a false
  sentence in the document an operator reads until the close added a pointer.

### Patterns Established

- A **termination rule** for the CI-row regress (one records PR; its merge push is the next
  milestone's opening row).
- A **question-shaped rights ledger** as the answer to "what may be named", distinct from the
  byte-set fixture manifest.
- **`mutant` registry rows over existing selftests** instead of new faults when a must-fail mechanism
  already has a stand-in.
- **A build-only host surface** proved by a headless fake frontend, so the window never becomes the
  evidence.

### Key Lessons

See `PLAN-LESSONS.md` 28 to 31: a review is load-bearing; a ratio whose denominator moves is not a
signal; a self-feeding process needs a termination rule; a rule with no mechanism is quoted, not
obeyed.

### Cost Observations

Hosted: 4.5 of 21 cpu-s spent. `cpu_s` at the close (359–360) equals the figure that settled Phase 9
(339–360) while `build_s` fell from 42–49 to 33–34, so `r` rose and the work did not; `r` is retired
as a decision input.

---

## Milestone: v0.14.0 — MAME Playability Reference (closed 2026-12-05)

**Phases:** 1 | **Plans:** 1 | **Tasks:** 3

### What Was Built
Phase 53 recorded and verified the first supported blocker for the pinned MAME 0.289 route. The exact executable and dependency closure, including installed SDL path terms, was unresolved before checkout or build. Phase 54 was dropped before planning; no candidate runtime evidence was produced.

### What Worked
The frozen preflight boundary made the no-go precise and kept candidate source, build, conversion and runtime out of the workspace. The documentary verification checked the route, requirement, phase drop and reopening condition as one chain.

### What Was Inefficient
The selected candidate stopped at source/object/link and dependency closure, so the planned runtime route and controls remained untested. The activation gate prevented spending time on a comparison phase that could not run.

### Patterns Established
A candidate-specific no-go records the first supported blocker and the exact evidence needed to reopen it. Source identity and technical possibility remain separate from permission and dependency terms.

### Key Lessons
Resolve the exact executable and dependency closure before any checkout or build. When a phase's entry condition fails, close it with bounded evidence and drop its conditional successor before planning.

### Cost Observations
- Model mix: not separately measured in project records.
- The phase completed in 15 minutes with three documentary tasks; no project code, tests, or CI changed in the phase.
- No gate-cost or coverage claim is made from this records-only milestone.

## Milestone: v0.15.0 — Project-Owned Diagnostic Coverage (closed 2026-12-06)

**Phases:** 1 | **Plans:** 2 | **Tasks:** 4  
**Outcome:** DIAG-01 passed documentary verification (10/10) as a pinned coverage census and bounded no-go. DIAG-02 / Phase 55 was dropped before planning. No diagnostic implementation, project test, runtime evidence, compatibility claim, or software release was added.

### What Was Built

- A source-pinned map of 110 discrepancy rows and 29 claims, with coverage depth, evidence lineage, judges, and unknowns kept distinct.
- A candidate-specific bounded no-go naming the missing independent source or observable behavior and exact conditions for reopening diagnostic work.

### What Worked

- The source pin and exact-ID reconciliation made the census inspectable without treating repeated model behavior as an independent oracle.
- The same source, liveness, observation, and same-judge control gates were applied to each candidate, so the strongest apparent gap could be rejected with explicit evidence.
- The milestone stayed within its documentation-only phase boundary; verification reported no runtime, hardware, or third-party media result.

### What Was Inefficient

- Plan summaries retained pending-verification status after the later phase close. Appended status corrections and a refreshed fingerprint resolved the stale text while preserving the time-of-writing record.
- The integration review found duplicated C87 citations and stale validation prose; both were corrected before the final verification and milestone audit.

### Patterns Established

- Keep coverage depth, independent expected-result lineage, source observations, and unknown behavior as separate fields in the audit map.
- A no-go must preserve candidate-specific reopening evidence and make the absence of runtime evidence explicit.

### Key Lessons

Do not promote an uncovered assertion to a diagnostic until its expected result comes from permitted independent evidence and a live same-judge control can reject a false result. When the plan summary predates phase verification, label its earlier status as historical and carry the verified completion forward explicitly.

### Cost Observations

- No project tests, builds, or runtime checks were run during the phase; no test inventory, gate step, or CI lane changed. No CI cost is attributed to the documentary phase.
- Model mix and session cost were not separately measured. Milestone-close CI measurements, if any, belong to the close record and CI efficiency log.

## Milestone: v0.16.0 — No-Content Libretro Demo (closed 2026-12-07)

**Phases:** 1 | **Plans:** 3 | **Tasks:** 7
**Outcome:** DEMO-01..03 passed verification (7/7). The build-only module advertises and launches a project-authored Lamp Tone demo from exact NULL, with bounded input-sensitive output and zero content/system-file access. Ordinary content reload and named refusals remain covered. No package, release, version or compatibility claim changed.

### What Worked

- The feasibility gate and same-judge negative controls ran before the adapter change. Existing runner-process and registry mechanisms covered the new path without a gate step or CI lane.
- A fresh dynamic probe covered the actual module capability, reload lifecycle and generated metadata; the synthetic demo remained separate from game compatibility evidence.
- The close audit found no integration or end-to-end gaps. Two hygiene notes were acknowledged and recorded; the phase verification was refreshed after its tracked deferred-items file changed.

### What Cost Time

- The focused runner measured 34.90 seconds against a 30-second feedback target. Keep this as a measured optimization opportunity; do not trade away the callback, liveness or access controls.
- The incremental actual-history scan found 25 path findings after the recorded baseline; a range scan found 21 in the unpublished phase branch. Current-tree hygiene did not reveal the commit-history issue early enough. The sanitized PR and exact main-push gates passed in 179 and 199 seconds; neither reached the 300-second review trigger, and the existing gate layout stayed unchanged.

### Key Lessons

- Run history-range hygiene before the first push of every unpublished branch. A later clean file cannot erase a private path already committed earlier in the branch.
- Keep the existing phase branch intact when findings appear. A separately created and independently scanned branch may carry only a sanitized final tree; do not push a failing branch or rewrite published history.
- Continue to separate the GSD milestone close from software versioning and release readiness. P2, D10/D11 authority, rights and package checks remain independent gates.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| P2 history hygiene | The original phase branch remains unsafe to publish; the sanitized snapshot merged through PR #84. The next release attempt must still run the full actual-history check and match the approved pin; see v0.16.0-ACCEPTED-DEBT.md. |
| Focused runner latency | Recompute during a later measured cost review; current 34.90-second result is complete but above the 30-second feedback target. |
| VIS-02/VIS-03, ORACLE-04 and controller usability | Re-triage under their existing permission, independent-expectation, progress and control gates. No scope was selected for the next milestone. |
| D10/D11, content rights and package readiness | Preserve the existing owner and release boundaries; no v0.16.0 evidence changes their status. |

## Milestone: v0.17.0 — Libretro Gameplay Integration (closed 2026-12-08)

**Phases:** 1 in-scope (Phase 56 de-scoped) | **Plans:** 2 | **Tasks:** 5
**Outcome:** PLAY-04 passed verification (11/11). Phase 56's bounded positive missed the frozen slot-1 catcher-top XRGB witness and was de-scoped. Phase 57 explained the miss as an input-timing off-by-one-frame, froze a corrected source-derived oracle and comparator digests before the run, and passed one bounded ordinary-content positive plus four same-judge controls. No production source, package, release, version or compatibility claim changed.

### What Worked

- Freezing the corrected oracle and its digest before any run made the verdict auditable even though the disposable comparator was removed at handoff.
- The same judge rejected all four controls at exactly their named predicates (`score`, `beacon-move`, `initial`, `pcm-tone`) while liveness and the unaffected lane stayed live.
- Plan 57-02 independently re-ran the Phase 55 `runner-process` regression (200 executed, 3 skipped, 0 failed) and re-hashed every production input the oracle cites.

### What Cost Time

- Phase 56's single positive was live but missed the witness by one frame: KEY_3 at run 1 was consumed by the frame-1 ISR, erasing the catcher top. The corrected schedule offers KEY_3 at run 2 and KEY_9 at run 4.
- The disposable wrapper's `positive` subcommand exits 1 after printing `result=pass` because of a `set -u`/subshell defect. The verdict is valid and was not retried, but a wrapper that lies about its exit status costs confidence.
- The original phase branch accumulated private-path findings in two files. Range hygiene caught them only at close; the fix was a two-file relative rename plus a sanitized snapshot, not a history rewrite that would invalidate the cited commit SHAs.

### Key Lessons

- A live positive can still miss a frozen witness by a single frame boundary. Derive the input schedule from the ISR's actual consumption order, not from a plausible run ordinal.
- Freeze the oracle and the comparator hashes before the run; the receipt then remains checkable after the disposable harness is gone.
- Run range hygiene before the first push. When a leaked path is cited as evidence, prefer a sanitized snapshot over rewriting history: a rewrite changes every cited commit SHA.
- Keep a de-scoped phase out of the milestone's completed-phase count, and state the exclusion explicitly in the close record.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| Recurring Beacon Catch coverage | A later phase may promote the passed gate into recurring coverage only from `feasibility_status: passed`; preserve the objective predicate, liveness bound and four controls (guardrail 12, D57-06). |
| Disposable-harness exit-code defect | Fix the `set -u`/subshell defect before reusing the wrapper pattern; it does not affect the recorded verdict. |
| `57-ORACLE.md` citation range | Correct the profile line citation (`ticks_per_cpu_cycle` is at lines 87-95, not 80-82) during the next documentation pass. |
| P2 history hygiene, D10/D11, rights and package readiness | Preserve the existing release boundaries; no v0.17.0 evidence changes their status. |
| VIS-02/VIS-03, ORACLE-04 and controller usability | Re-triage under their existing gates; no scope was selected for the next milestone. |

## Milestone: v0.18.0 — Durable Objective Coverage (closed 2026-12-09)

**Phases:** 2 | **Plans:** 5 | **Tasks:** 6
**Outcome:** Phase 57's passed but disposable witness became a committed, source-derived case (the opening records act, the P2 census and owner packet, the source-cited ids, the `--mode objective` probe and the fixed wrapper; one positive, four controls, two corrupted stand-ins). Phase 59 measured the case and the full `runner-process` suite in 7+7 alternating pairs across both presets, applied the frozen placement rule and recorded `D59-01` superseding D57-06 as `declared-not-run`. The owner-authorized history rewrite was executed. No production source, package, release, version or claim changed.

### What Worked

- The 3-plan phase-58 split (records act + derivation + probe/wrapper; run + receipt; exit-code + preservation) kept each plan's verify independently runnable.
- The frozen rule was applied honestly: the value gate failed because the prescribed adapter mutation is already caught by the suite, and the cost gate failed on the max-pair Δ. The honest outcome is `declared-not-run`, a named valid exit.
- The code review found a real out-of-bounds read (CR-01) in the new objective coordinate reader; the fix, the re-review, the wrapper-digest correction and the appended receipt note are all recorded.
- The history rewrite was completed with the ruleset and classic protection lifted for the force-push and restored immediately after.

### What Cost Time

- Phase 59's prescribed value mutation was the wrong witness: the existing suite covers the adapter input seam, so the mutation failed the suite instead of passing it. The plan's Task 3 assumption was falsified and recorded as the value-gate finding.
- The matched A/B max-pair Δ (3.24 s) is dominated by host jitter on a loaded machine (~2.3 s between identical suite arms), not the case's ~0.3–0.8 s cost.
- Several records-format mismatches surfaced (SUMMARY `requirements_completed` absent; handoff count stale in STATE; threat-ID duplicates; audit-move staging) and were corrected in flight.

### Key Lessons

- A value mutation must be chosen against what the suite actually covers. The adapter input seam is covered by the libretro cases; the case's unique value is the module XRGB/PCM delivery path.
- Measure matched A/B on an unloaded host; a max-pair threshold is dominated by suite jitter, not the case.
- Append corrections to frozen records; never rewrite the pre-run binding. The receipt's post-review note is the pattern.
- The history rewrite changes every cited SHA; record evidence by content and digest.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| Recurring coverage of the objective case | A future phase may re-apply the frozen rule with a distinct mutation the suite misses and an unloaded-host max-pair Δ ≤ 3.0 s. The case stays local until then. |
| P2 post-rewrite check | The findings are removed from published history; a fresh P2 check is needed before any release. |
| REQ/guardrail wording | P2-01 "no absolute path" vs the census's `/tmp` backup record; P2-02 disposition labels — reconcile in a records pass. |
| Five Info-level review items (IN-01..IN-05) | Open by scope; none affects a must-have. |
| D10/D11, rights, package readiness | Unchanged release boundaries. |

## Milestone: v0.19.0 — Visible Playfield (closed 2026-12-10)

**Phases:** 4 | **Plans:** 14 | **Tasks:** 14
**Outcome:** Phase 60 authored a project-owned display-off GRAM witness, reproduced the dropped out-of-window write on the old core (Exit A), and froze its backing/counter and display-on twin before the first run. Phase 61 replaced the split gate with one effective gate, shipped the `open-while-blank` policy, re-derived the two old-policy expectations and kept the display-on drop. Phase 62 extended the blank-cut snapshot round-trip, made the fix non-vacuous with the selector-2 old-close judge, and derived the duplicated frame length/GRAM base from the registry. Phase 63 delivered the four authored strobe guests, the core-to-host 1:1 proof, the pure flicker classifier with three judges, the owner-local probe and the classification record: the owner performed the per-title table on 2026-12-10 (H63-1, `evidence: none`), it shows blank frames, so the drop rule did not apply and the title verdict stays deferred under VIS-03. No claim, package or release member changed.

### What Worked

- The fan-out discuss (one researcher per decision, multi-lens plus adversarial) produced a coherent, rights-safe plan; the owner-local lane was correctly identified as a hard stop rather than something an agent should run.
- The plan checker caught real, load-bearing defects before execution: the selector-0 register-gate expectation, the missing expected-plane input for `--flip-pixel`, and the scenario stop semantics. Fixing them in planning was far cheaper than in execution.
- The code review caught a data-loss risk in the new owner-facing probe (an `--out` equal to an input image truncated it); the fix and the same-path/symlink gate cases landed before close.
- The full gate stayed the single source of truth: every plan re-ran it, and the final close is `gates=175 lines=531`, `tests-missing=0`.
- The owner run was reduced to one command: the extraction and IVSC wrap were done in-session, and only the probe itself was left to the owner.

### What Cost Time

- The planner hit a provider rate limit once and was retried; the phase 63 plan loop took four checker passes, three of them on real model/interface defects rather than style.
- The first owner-facing procedure asked the owner to run four commands; the user pushed back and it became one.
- The post-owner-run record updates made the verification stale twice (the covered set includes the decision docs), so the verifier was re-run twice.
- Two stale prose lines and one title name survived the first close pass and were caught by the integration checker and audit.

### Key Lessons

- For a test-only phase, the review is still worth it: the probe's output-path bug was a real data-loss defect that the green gate could not see.
- A plan's "same-judge" control must be checked against the exact gate model before it is written. The selector-0 register-gate expectation was wrong in the first plan and the checker caught it.
- Owner-local acts should be presented as one command. Do the mechanical prep (extract, wrap) in-session; leave only the run to the owner.
- An append-only decision record needs its post-run append, and the live ledgers must be updated in the same change; otherwise the frozen body reads as the current state.
- The drop rule worked as designed: the owner table showed blanks, so the record did not force `same-defect`; the title verdict stayed deferred.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| Nyquist coverage for Phases 60/61 | Run `/gsd-validate-phase 60` and `/gsd-validate-phase 61`; 62/63 are compliant. |
| Security records for Phases 62/63 | No `SECURITY.md`; run `/gsd-secure-phase 62`/`63` if a retroactive record is wanted. |
| Title verdict | Owner-local table shows blanks; the blank/transition pattern is recorded for VIS-03, and `D10-VID-08` remains the physical resolver. |
| `63-DECISION.md` frozen body | The pre-append body still says `not-performed`/Pending; the append and the ledgers carry the performed state. Append-only by design. |
| Release boundary | v0.7.1 remains the latest prerelease; P2/D10/D11/rights/package gates unchanged. |

## Cross-Milestone Trends

### Selected process reference points

| Milestone | Phases | Plans | Gate steps | Controls | Faults | Tests expected | Cost note |
|-----------|--------|-------|-----------|----------|--------|----------------|-----------|
| v0.1.0 | 8 | 130 | 38 | 380 | 235 | 4,958 | 7.86 at the close; 8.34 across the close-out window (stop line fired) |
| v0.2.0 | 4 (3 delivered, 1 dropped) | 20 | 38 | 395 | 238 | 4,990 | `r` retired as a decision input; `cpu_s` 361 median at the close, `build_s` 34 |
| v0.9.0 | 3 | 4 | 38 | 420 | 238 | 5,178 | D-86: no budget; five reviewed hosted runs were all below 300 seconds |
| v0.13.0 | 1 | 1 | 38 | 420 | 238 | 5,188 | Last-five hosted medians: 212s gate, 221s total; all five totals below 300s |
| v0.14.0 | 1 | 1 | 38 | 420 | 238 | 5,188 | No code or gate delta; exact-tree Ubuntu gate passed in 782s under amd64 emulation |
| v0.16.0 | 1 | 3 | 38 | 420 | 238 | 5,202 | Final snapshot sh/dash: 141s/137s; Ubuntu emulation: 575s; hosted PR/main gates: 162s/191s; focused runner: 34.90s |
| v0.17.0 | 1 in-scope | 2 | 38 | 420 | 238 | 5,202 | Planning-only: no code or gate delta. Phase 55 runner-process re-run: 200 executed, 3 skipped, 0 failed. No hosted run recorded at close. |

### Recurring Failure Classes

| Class | First seen | Guard now in place |
|-------|-----------|--------------------|
| Vacuous or inert check | Phase 8 | Liveness guards + scratch stand-ins (lesson 20) |
| Plan prose vs frozen oracle | Phase 8 | Oracle-first ordering + deviation record (lesson 19) |
| Hosted-only toolchain divergence | Phase 2 | Container gate + `r` metric (lessons 11, 12) |
| Cost estimated by id count | Phase 8 | Measure heavy suites at plan time (lesson 22) |
| Interrupted run leaving partial state | Phase 8 | Visible not-run line, re-validate partials (lesson 24) |

### Carried Into the Next Milestone

From the milestone audit's tech-debt register and the integration pass:

0. **The gate cost rule (binding, do this first) — reading corrected 2026-11-24.** The close-out entry quoted a last-five median `r` of **8.34**, above the 8.3 stop line. **That figure is stale**: four hosted rows recorded after the entry moved the window with no code change. Recomputed by arithmetic from the committed `.planning/ci-runs.tsv`, the last five values are **7.327, 7.521, 7.826, 8.233, 8.338**, so the median is **7.826** — 0.47 under the stop line and 0.026 over the 7.8 budget. The stop line did not fire. [OBS]
   **The rule still stands, because it is recorded policy and not an evidence claim.** No new test id, control, fault or gate step may enter the gate until lever (3) — fold `demo-lamp-tone-swap` and `demo-lamp-tone-shift` into repeat variants of one mutant — and trims (a), (c) and (d) have landed, with a hosted row recorded after them. Trim (b) is **declined by measurement** (0.09 local cpu-s, 0.03 % of the gate, against the only sanitized execution of the 65-cut loop). Dropping a check, an oracle, a golden or a pinned-default test is not a lever. [OBS/REC]
   **The allowance is computed, not assumed:** at `build_s` 46 the 0.47 `r` of headroom is worth about **21 hosted cpu-s** of new gate work for the whole milestone. That is the ceiling, not a target. Entry: the "next-milestone opening" entry in `.planning/CI-EFFICIENCY.md`, which also fixes the window arithmetic: after one new row the maximum possible median is 8.233, so a single row cannot re-fire the rule.
1. **Evidence durability (W1)**: 17 requirements (FND-01..07, CPU-01..05, MEM-01..05) have named faults that run but no lines in `data/expected/important-gates.ids`, so they lack registered "cannot pass vacuously" evidence. Best done as a focused quick task with the Phase 1 gate-hardening items.
2. **Gate hardening (Phase 1, Phase 3)**: the `SRC-` token match, zero-document failures, per-step pass lines, manifest output anchoring, the memmap generator controls.
3. **Bookkeeping**: seven `VALIDATION.md` files still `status: draft`; one stale composite-version comment; two bench golden commands missing from `docs/runner.md`.
4. **Settings**: the branch and tag rulesets recommended in `.planning/AUTONOMY.md` section 1 are still not applied. [OBS]
   Also stale as of 2026-11-24: `PROJECT.md` D-31 says the `git.create_tag` key "reads `true` … the change is still to be made", but `.planning/config.json` reads `false` and the close record attributes the change to `6f800cc`. `.planning/ops/RELEASE-OPS.md` likewise says `create_tag: true` and "ten files" where the install list is eleven. Bookkeeping for the next milestone's Phase 9, not a new decision.
5. **Owner hard stops**: D10 (47 hardware items) and D11 (owner-local real EXEC/GROM runs) remain unperformed; every claim stays provisional until they are.

## v0.3.0 — Owner-Supplied Content and a Driveable Host (closed 2026-11-26)

**What worked, measured.** Four phases, 17 plans, nine requirements, one claim,
**zero new gate steps, faults or goldens** — every capability landed as an id
inside a suite that already existed, which is the discipline the milestone was
built to test. Every phase's verify chain ran locally first (`sh`, `dash`, then
the Ubuntu container) and **every hosted run in the milestone was green on its
first attempt**; the container leg earned its keep twice in Phase 15, finding a
non-PIC archive and four ELF crt stubs that do not reproduce on Darwin.

**What cost the most, and what to do about it.** Planning, not execution. Phase
13's plan took three checker passes (4 → 2 → 0 blockers); Phase 14's took four
(6 → 2 → 1 → 0); Phase 16's took three. Almost every blocker was the same class:
**an `<automated>` gate that a correct implementation cannot satisfy** — a count
read from a file the tool does not write, an exit status decided by a trailing
`tail`, a baseline measured at the wrong commit, a literal in the wrong token
order. Each phase's executor then re-found the same class in the plan's own
prose (nine recorded plan defects in Phase 16 alone). The lesson is concrete and
belongs in the planner's contract, not in a retrospective: **every count gate
must name the file it counts, and every baseline must be measured at the plan's
own start commit.**

**What the milestone deliberately did not do.** It did not claim that any real
content boots, plays, looks or sounds right. Eight handoff rows carry
`evidence: none`; D10 and D11 stay `not-performed`; no claim rises above
`provisional`. That restraint held under pressure — the first real-content run
produced a genuine, exciting result (the EXEC populating BACKTAB), and it was
still recorded as an observation that mints no claim.

**Carried into the next milestone.** The wrap→shim join is measured but
unguarded by a case; the eight wrap tokens are undocumented under `docs/`; and
the `reprice` verdict fired at every phase boundary because the frozen 361/34/118
figures were stale from the start — the next milestone should recompute the
window before it prices anything, not after.

## Milestone: v0.6.0 — Every Unknown Measured (closed 2026-11-30)

**What worked.** The upstream freeze did the heavy lifting. Every phase arrived at plan time with its
vocabularies, its row shapes, its atomic commit shapes and its cost arithmetic already decided in
`.planning/milestones/v0.6.0-CONTEXT.md` and `GUARDRAILS-v0.6.md`, so discuss was cheap and planning started from
constraints rather than from a blank page. Four phases, thirteen plans, thirty-six tasks, no
mid-phase redesign.

The other thing that worked is **the plan checker earning its keep every single time**. Across phases
25–29 it found, at plan time and before a single executor minute was spent: eleven `<automated>`
predicates that a correct implementation could not satisfy (anchored `live=1$` on a row ending
`table=…`; an `observed=` extraction that swallowed `base=`; `ivs_machine_create("<id>")` against a
signature the tree does not have; `lines=461` where three appended rows give 462; a scratch tree that
copied `data` but not `cmake/`; a `HEAD..HEAD` range that can only report agreement), one missing
control artifact that would have made `controls=419/420`, and a plan whose Task 2 asserted a figure
its own Task 3 produced. That class — *a gate the tree cannot satisfy* — is the single most expensive
defect this project produces, and it is caught for the price of one subagent.

**What was inefficient.** Planning, again, and specifically the revision loops: phase 27 took three
revisions (7 blockers → 3 → 1) and phase 29 took one (5 blockers), and every blocker was a literal
that had been *reasoned about* rather than *measured against the tree*. The fix is mechanical and
should become habit: **a plan author should run the grep before writing the assertion.** The
`[VALIDATED: …]` line the checker now asks for is the cheapest possible forcing function for that.

Two operational costs are worth recording because they are not the code's fault. Long executor
dispatches hit the 30-minute tool ceiling three times (27-02, 27-04, 29-01, 29-03); each time the
work was complete and committed, and completion reconciliation by artifact + commit was correct, but
the orchestrator lost the executor's narration. Short dispatches with a "commit each task as soon as
it is green" instruction, and reconciliation as the default rather than the exception, are the
mitigation.

**The decision that mattered.** The canary measured 4.12 hosted cpu-s against 1.94 of room under a
5.6 hard ceiling. The tempting move was to reprice the ceiling — the check is obviously worth 4
cpu-s on a 432-cpu-s run. The records refused it: W20.1 says a second variant is "refused at review,
not repriced" and C6 says a canary that cannot fit writes a debt row, "never a pass". So the debt row
was taken (D-75), the mechanism kept, the gate prints `canary=not-run` with the reason, and I14's
honest half got *stronger* — it now says plainly that the gate no longer re-reads a generated variant
table. A pre-commitment is only worth writing down if it is honoured when it is inconvenient.

**What the audits caught that the gate could not.** The Nyquist audit proved the phase's own headline
could have been faked: deleting all 29 raw probe logs left the gate green with every token unchanged,
and flipping one `live` cell plus its count pin also stayed green. Both were closed with one limb
(the logs are now stat-ed, pinned and joined to their rows, and `live` is recomputed from the logs'
own `live=1` rows) for about 0.03 hosted cpu-s. That is the shift-left rule paying for itself: the
audit found a durability gap that no amount of re-running the gate would have found.

**Carried into the next milestone.** Phase 28's per-family sweep, restored by appended note (D-76) —
the separability claim depends on it. Two accepted-debt rows from phase 27's review: `live` is
single-substrate for the seven `ivs_profiles.inc` rows (the memmap blocks encode a root-global region
index, so the block-diff half cannot discriminate there), and the probe TU is compiled by no gate step
under D-75. And the release posture: `READY, NOT PUBLISHED: blocked by P4`, cleared by a version bump
across the five files that carry it, a tag on the artifact commit, and a verified draft.

## Milestone: v0.7.0 — Playable through Frontends (closed 2026-12-01)

> **Corrected 2026-12-01 at the close.** This heading read "The Conforming Core", which is the *title the
> milestone earned*, not its name. `.planning/milestones/v0.7.0-CONTEXT.md`, the ROADMAP, `REQUIREMENTS.md` and
> `MILESTONES.md` all name it **Playable through Frontends**; the integration check found the two spellings
> and the name wins. The earned title is recorded in `MILESTONES.md` as "EARNED — a conforming frontend
> surface whose every claim is refused".

**What worked.** The upstream freeze again, and one thing on top of it that v0.6.0 did not have: **the
ordering rule was made a commit boundary rather than a sentence.** `W12.1` says a rights row precedes the
first page of a source, and Phase 33 turned that into two commits whose relationship is checked by
`git merge-base --is-ancestor`, with the read note's own `<verify>` refusing while `PROJECT.md` carries a
decision token. A rule that lives in prose is quoted; a rule that lives in an ancestry check is obeyed.

The second thing that worked is **the plan executing itself against a scratch tree before it was
committed**. Thirty-three mirror files had to move together and each had to be recomputed from its own
tree, and the plan's `[VALIDATED]` lines were written from real runs against `git archive HEAD | tar -x`.
The cost of that was one scratch copy; the saving was a cascade that landed on the first attempt.

**What was inefficient.** Two things, and the first is the same one v0.6.0 named. **A plan literal that
was reasoned about rather than measured against the tree**: plan 33-01's task 3 said the toy row reuses "a
gate name every toy tree already carries" and named `toy-libretro`, which is true — but the first attempt
appended the *real* gate name `claims`, which no toy tree carries, so every toy `gates` figure moved by
one instead of staying put. The registry recompute caught it immediately (the plan's own per-tree figures
did not match), and the fix was mechanical. The lesson is not new; it is lesson 34 applied one level
deeper: **a figure that must not move needs its non-movement asserted, not assumed.**

The second is the container gate. It was deferred to the orchestrator by the dispatch, so the plan's one
container obligation is owed rather than discharged at the close. That is a correct trade under a
time budget and a bad habit under none: the gate that found Phase 32's `snprintf` defect was the
container, and a milestone that closes without one has closed on the host's compiler only.

**The patterns established.**
- **The decision token is a one-to-one map from a single closed line.** `read-outcome:` has three legal
  values, `grep -cxE` must return exactly 1, and each value maps to exactly one `frontend-decision=`
  spelling. A decision that cannot be re-derived from one line is a decision nobody can check.
- **A handoff row's precondition is a citation, not a new case.** `H30-1` cites three existing cases that
  read the built artifact; building a fourth would have cost `tests-expected +4`, a second toy cascade and
  a new id, for no new evidence. `W27` was written for exactly this and it paid.
- **A "half-landed" pair is a red gate, so the pair is one commit.** Six pairs in this milestone refuse in
  both directions; the commit boundary is the enforcement, not a convention.

**The decision that mattered.** The bounded read found a **C source API, not a frontend-facing module**,
and the tempting move was to call that a near miss and reach for `served-by-the-conforming-core` on the
strength of the word "interface". `D-13`'s condition settled it: an adapter is gated on a real consumer
existing, and **a read is not a consumer**. So the token is `second-adapter-deferred:D13`, the reason is
the gate's own condition and not a preference, and `D-79`'s reversal names the one thing that would change
it. The milestone's exit token is therefore a deferral with a named owner rather than a claim with a
suffix — which is the whole difference between a record and an advertisement.

**Carried Into the Next Milestone.**

| the row | its next owner |
|---|---|
| a LibFuturo adapter | the milestone that meets `D-13`'s condition (a named consumer) |
| `H30-1` — a real frontend loading the module | the owner, from `docs/handoffs.md` |
| re-pricing the 5.6 hosted cpu-s ceiling | the owner (`D-58`); the close prints the line |
| `TOOL-14` (Phase 28, dropped) | the next roadmap re-triage (`D-76`) |
| the `trade-press-teardown` class (`classes-covered=5/6`) | a source-acquisition phase (`K1`/`D-66`) |
| the pinned history row `7026f019dc` | the owner, who may veto and choose a rewrite |
| the alternated cost measurement of plan 33-01, the push row, the `<stage2>` placeholders, triage, the ruleset read, the tag | the orchestrator |

**Appended 2026-12-01 at the milestone close — the audit's nine tech-debt rows, each with its owner.**
The table above was written by the phase-33 close; this block adds the rows the *audit* raised, so the
carry-forward list is the audit's and not a subset of it.

| the row | its next owner |
|---|---|
| **the 5.6 ceiling is breached by measurement (≈190 %, room ≈ −5.0)** — reprice, or record the milestone as over | the owner (`D-58`), from the close's one line |
| the 17 `.info` key spellings are `[ASSUMED]` — no in-tree file can prove a key name | the milestone that ships a host, or a real-RetroArch session |
| eleven history findings pinned, not rewritten (a scratch path in a Phase 32 record) | the owner, who may veto and choose a rewrite |
| `frontend-decision` is not a gate token — a decision, not a printed figure | recorded; adding a token would be a new gate row, which `I15` refuses |
| two host adapters coexist and are not cross-compared | accepted: two different contracts by design; what matters *is* cross-compared |
| the archived v0.6.0 ROADMAP block still says "four phases, five plans" | the next roadmap re-triage (append-only archive) |
| the decision-coverage gate cannot parse a smart-discuss CONTEXT | the next milestone: a harness change with its own stand-in and cost accounting |
| `TOOL-14`'s sweep found `differed=0` | a *result*, not a gap — printed with its falsifier |
| `H30-1` unperformed | the owner, from `docs/handoffs.md` |

**The lesson this milestone would make a rule, if the next opening writes one:** *a figure that must not
move needs its non-movement asserted, not assumed.* Three times in this milestone a count that should have
stayed put was reasoned about instead of measured — the toy `gates` figure, the `tests-expected=5140` in
the ROADMAP, and the `eight handed-off` in the close — and each was caught by a mechanism that recomputed
it from a file. The mechanisms worked; the lesson is that the *author* keeps reaching for arithmetic it has
not run.

## v0.8.0 — The Real Executive

The transfer trace separated a correct CPU jump from an earlier
graphics-memory read. Future boot checks should pair the observed
state transition with the first producer that could change it. A
live latch and a frame index give better witnesses than an
unfaulted run or a stored strobe register.

The save-state change used a cut from the older build. This verified
the refusal path and the absence of destination mutation without
treating a changed digest as a restore test.

The gate reads project-authored frames. Owner-local inspection uses
the same converter in a private route and returns a scalar. The
source release review keeps excerpts and private setup details out
of the archive. Keep the physical C94 trace and the optional visual
observation in the ledger until their owners supply evidence.

## v0.9.0 — The Playability Feedback Loop

The phase work kept observations separate: guest progress, raw video,
presentation callbacks, PSG records and delivered audio remained distinct. The
authored objective reused the existing runner-process seam and carried its own
live negative controls. The comparison phase preserved a candidate-specific
MAME no-go and its reversal condition instead of extending it to candidates it
did not check.

The final close was delayed by an uncommitted generated GSD state update even
though every phase had passed and software v0.7.1 was published. The update was
preserved and committed separately, then the close proceeded through the
records PR and hygiene sequence. Check generated manager state during the
first clean-state audit so the archive does not reach its final step with
unreconciled local state.

The milestone added no gate step, fault, golden or compatibility claim. Five
hosted runs were reviewed under D-86's 300-second trigger; none required a gate
change. The one acknowledged item is the dormant playability seed, carried into
the next opening as an input under the milestone ritual.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| `SEED-261202-0ih` — Make playability measurable with lightweight tests | Use as an input at the next milestone opening; re-triage the roadmap and scope before phase planning. The seed remains dormant. |
| D10 physical measurement and D11 owner-local real EXEC/GROM runs | Remain owner hard stops; no v0.9.0 evidence changes their status. |

## v0.10.0 — Visible Objects, Measurable Playability (closed 2026-12-04)

### What Was Built

Phase 42 made release permission explicit for each selected committed fixture
output in the full tracked-file source archive and preserved the cold source
build. Phase 43 added an authored moving-object objective through the existing
runner-process path, with separate input, guest-response, pixel, collision and
progress observations. Both requirements passed the milestone audit.

### What Worked

- Keeping the source archive unchanged and tightening the manifest join made
  release permission testable without changing package membership.
- The Phase 43 entry differential established a distinct collision-to-progress
  failure before planning; the final same-judge stand-in kept input and motion
  live while proving that the objective rejected missing progress.
- Reusing existing registry and runner-process mechanisms kept the installed
  surface and gate-step inventory stable.

### What Was Inefficient

The full history hygiene scan ran at the release boundary and found new private-
path findings in commit snapshots reachable through merged PR #69, even though
the current main tree is clean. This delayed the release decision until after
the artifact PR had merged. The P2 result and owner hard stop are recorded in
the v0.10.0 close record.

### Patterns Established

- A release permission row must be joined to every output selected for the
  actual source archive, not merely to each fixture manifest in isolation.
- A cross-layer playability claim needs an independent observation at every
  seam and a live negative that preserves earlier observations while removing
  the targeted outcome.

### Key Lessons

- A clean working tree does not establish clean public history; P2 must be read
  separately from tree hygiene.
- Keep release readiness tied to the exact tested software version and record
  blocked publication without implying a release exists.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| `SEED-261202-0ih` — Make playability measurable with lightweight tests | Re-triage at the next milestone opening; the seed remains dormant and acknowledged. |
| Private-path findings in PR #69 history | Release remains blocked until a safe P2 disposition is established; rewriting published history requires owner direction. See the close record. |
| D10 physical measurement and D11 owner-local real EXEC/GROM runs | Remain owner hard stops; no v0.10.0 evidence changes their status. |

## v0.11.0 — Independent Playability Reference (closed 2026-12-04)

### What Was Built

Phase 44 inspected the pinned jzIntv source and established a candidate-specific
no-go: the inspected interfaces did not provide the frozen tick-scheduled
logical controller input. ORACLE-03 is complete as that feasibility decision.
Phase 45 was removed before planning, and ORACLE-04 remains explicitly
deferred. The milestone added planning evidence only; no emulator build,
runtime comparison, compatibility claim, or third-party media was introduced.

### What Worked

- The phase recorded its source pin, license limits, missing interface, and
  reversal condition before attempting a build or runtime probe.
- Verification kept the no-go bounded to the inspected candidate and left the
  independent-comparison requirement unchecked.
- Archiving the phase and milestone records through the protected PR flow
  preserved the owner boundary: project-owned records can be published while
  software output and a release remain withheld.
- A sanitized snapshot branch passed tree and range hygiene, then merged
  through protected PR #84; the original phase branch stayed local.

### What Was Inefficient

The first full gate run found that completed ORACLE-03 had no recurring
important-gate row or exclusion. The source-level no-go is a documentary
decision, so adding a synthetic test would have misrepresented its evidence.
The exclusion ledger was the correct disposition, but the cheap coverage
check should run before the full gate whenever a phase completes a requirement
through a no-go branch.

The local Ubuntu gate took 675 seconds on this Apple host because the required
amd64 image ran under emulation. It passed the same gate inventory as the host
checks; the hosted PR and push runs remained below the 300-second review
trigger. The close kept the Ubuntu toolchain match and made no CI scheduling or
coverage change.

### Patterns Established

- A candidate-specific source refusal can satisfy a feasibility requirement
  only when the reference record names the inspected candidate, the missing
  capability, the evidence boundary, and a concrete reversal condition.
- A deferred comparison stays unchecked and belongs in accepted debt with its
  reopening gate; it must not be represented as a compatibility result.

### Key Lessons

- Classify documentary no-go requirements in the coverage ledger before
  running the full suite. Keep recurring coverage strict without inventing a
  runtime test for an observation that was not made.
- Repeatability or shared-core agreement cannot replace an independent
  reference result. The next comparison must first meet the recorded rights,
  input-schedule, and guest-observation conditions.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| ORACLE-04 — independent comparison | The next milestone planner may reopen only after a permitted independent candidate accepts the committed input schedule and exposes the required guest observations, or an independently reproducible equivalent fits the frozen rights boundary. See `v0.11.0-ACCEPTED-DEBT.md`. |
| `SEED-261202-0ih` — Make playability measurable with lightweight tests | Re-triage at the next milestone opening; the seed remains dormant and acknowledged. |
| P2 history-hygiene findings | Software release remains blocked until a safe disposition is established; rewriting published history requires owner direction. |
| D10 physical measurement and D11 owner-local real EXEC/GROM runs | Remain owner hard stops; no v0.11.0 evidence changes their status. |

## v0.12.0 — Playfield Visual Fidelity (closed with known gaps 2026-12-05)

### What Was Built

Phase 47 localized the available evidence boundary with authored native and
callback observations and live negative controls. The witnesses passed, so no
relevant geometry defect was reproduced and no product behavior changed.
VIS-02 and VIS-03 remain deferred under their original activation gates.

### What Worked

- Keeping the original BurgerTime report separate from the authored witness
  prevented the bounded result from turning into a title-specific claim.
- The phase recorded independent expected geometry and liveness controls at
  both seams, then removed disposable probes and reports after preserving the
  scalar results.
- The milestone audit made the conditional requirement gaps visible while
  preserving the evidence-backed recommendation to close without planning a
  speculative repair.

### What Was Inefficient

The GSD milestone close retains `current_phase: 47` as the last completed
phase, while `state.validate` searches only active `.planning/phases/` folders.
After archival it reports S004 even though the archived phase is present and
the pre-archive validation passed. Record that limitation at close; do not
duplicate an archived phase into the active directory to satisfy the validator.

### Key Lessons

- A passing authored witness can close a localization requirement as an
  evidence-gap result; it does not establish that an unobserved commercial
  scene works or that a host GUI presents frames correctly.
- Conditional repair and transition work stay deferred until their separate
  permitted witnesses and independent expectations exist.

### Carried Into the Next Milestone

| Item | Owner / next action |
|---|---|
| VIS-02 — restore missing playfield geometry | Reopen only with a permitted witness that reproduces missing geometry under live progress and same-judge omission and stall controls. |
| VIS-03 — transition flicker | Reopen only with a separate permitted before/during/after sequence and independent expected display state and frame behavior. |
| `SEED-261204-pqj` — pick-up-and-play controls | Re-triage after representative gameplay geometry is visible; seed remains dormant. |
| `SEED-261204-q8m` — BurgerTime rendering and flicker | Re-triage only on its permitted geometry witness or separately judgeable transition sequence; seed remains dormant. |
| ORACLE-04/05 comparison debt | Keep the v0.11 accepted-debt and displaced v0.12 scope reversal conditions; no independent reference was run. |
| P2 history findings, D10, D11 and content rights | Keep software publication withheld until each applicable release and authority gate clears. Rewriting published history remains an owner hard stop. |
