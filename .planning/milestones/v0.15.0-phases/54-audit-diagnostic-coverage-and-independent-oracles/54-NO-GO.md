# Phase 54 Bounded No-Go: No source-ready diagnostic case

Outcome: no-go
Source commit: a5971c36f320a816e89d85d2809a6cea41c437d8
Runtime evidence: not run

This decision applies the frozen D-107 gate to the Phase 54 source census. It is bounded to the discrepancies, claims, assertions and source records listed below. It does not say that the emulator is hardware-accurate or inaccurate, and it is not a diagnostic result.

## Coverage gap

The pinned [coverage map](54-COVERAGE-MAP.json) contains all 110 discrepancy rows (101 open, 7 partial and 2 resolved-primary context rows) and all 29 claims. Its coverage tally is 65 direct, 2 partial and 43 none for discrepancies, and 15 direct, 5 partial and 9 none for claims. Direct or partial source coverage describes the linked predicate and its lineage; it does not establish hardware truth. A `none` row is a lead for source review, not by itself a missing diagnostic.

The complete non-direct discrepancy crosswalk is: C8, C9, C11, C13, C17, C18, C19, C20, C22, C24, C26, C27, C28, C29, C30, C31, C32, C33, C34, C35, C36, C37, C39, C40, C42, C43, C44, C45, C46, C47, C48, C49, C50, C51, C53, C54, C55, C56, C57, C58, C59, C62, C87, C88 and C106. The non-direct claim crosswalk is CL-0001 through CL-0005, CL-0013 through CL-0015, CL-0020, CL-0022 through CL-0024, CL-0027 and CL-0029. Each is either screened below or excluded by the listed family disposition.

The strongest actionable-looking row is C87: it has a real project-authored scenario and specific, unasserted read/write subconditions. C11 is a part-identity question rather than a program-visible behavior. C88 and the CPU timing rows C29/C30 describe plausible behavior gaps, but lack a permitted independent expected result. No candidate passes all of the coverage, independent-expectation, bounded-observation, guest-liveness and live same-judge-control gates.

## Candidate screen

The rows below were screened against the same D-107 rule: an apparent gap is not enough without an independent expected result and a live, bounded falsifier.

### C87 — collision-register read/clear and CPU-written own bit

The pinned row and [collision derivation](../../../../docs/video/diag-stic-2-derivation.md) identify genuinely unasserted subconditions: whether a read clears a collision bit, whether a CPU write of a nonzero value stores the own bit, and the pinned X=0, border, offscreen and display-off cases. The [existing scenario](../../../../data/scenarios/diag-stic2-collision-pass.ivss) is the closest path: profile `intv-2609-ntsc-family-p1`, power-on run through boot-stub-2 with zero-grom, KEY_5 at tick 0, and a bounded run to tick 640000. It checks the guest marker `mem 02F0 == 03C5`, frame counter `mem 02F1 == 000A`, collision read-outs and ten delivered frames. Its same-judge scene mutant `STIC2-COLLIDE-APART` and the collision predicate/fault `video.judge.collision-truth-table-corrupt` / `COLLISION_NOT_STICKY` establish controls for the currently asserted collision behavior, not for read side effects or own-bit writes.

The expected collision table was hand-derived before the program and is correctly labeled `independent-derivation`, but its author also wrote the source rules, diagnostic and core, and the blind second reader was from the same model family. The golden explicitly excludes read/clear semantics and CPU writes of nonzero values. The manufacturer/first-party pages record no collision set/clear behavior; the only cited behavior description is one community lineage. The profile's selected no-read-effect and write-mask behavior is policy, not independent truth. This is the first concrete disqualifier: there is no permitted independent expected value for the uncovered subconditions. The D10-VID-10 owner handoff remains not-performed and cannot be performed by this phase.

If a permitted source later resolves these semantics, the source must first say what the first and repeated reads return, and what read-back follows a CPU write with the own bit set. Only then can one result be frozen. A future case could reuse the exact profile, reset, boot-stub-2, zero-grom, tick-0 KEY_5 setup and 640000-tick ceiling, but must arrange two reads of the same source-populated register and an own-bit write/read-back. Keep the independent assertions separate from guest progress: preserve the 03C5 end marker, counter 000A and frame delivery. The same judge must fail a named stand-in that removes the documented read side effect or own-bit write result while those progress observations remain live. The present scenario and mutant do not prove that control.

### C88 — STIC register decay without interrupts

C88 is a behavioral lead, but the ledger records only one community statement, no model behavior or test, and an unresolved outcome. The current profile's persistence is an `unknown-default-chosen` policy. No source defines whether decay occurs, its conditions, or a duration, so no expected value, schedule or run bound can be specified without inventing the oracle. Reopening requires a permitted independent second source or the existing owner-only D10 long-run measurement, with an exact profile, reset and interrupt schedule, an observed register value at predeclared checkpoints, a guest counter that stays live, and a same-judge control that prevents the documented decay while the counter continues. No such evidence exists in this audit.

### C29 and C30 — branch and interrupt-entry timing

The [CP-1610 reference notes](../../../../docs/cp1610/reference-notes.md) record that the CP-1600 manual prints branch cycles as `7/9` without identifying taken versus not-taken, and does not tabulate interrupt-entry cycles. The Phase 2 vector families exercise the chosen schedule, but those tests do not resolve the manual's missing labels or establish timing on the modeled CP-1610. A new program using the same policy would repeat the selection. No already-supported IVSS observation exposes the intra-instruction bus cycle trace these rows need. The first missing evidence is either a permitted primary timing source with the exact labels/counts and applicability to this part, or a future owner-performed D10 hardware bus trace. Before planning a diagnostic, the current IVSC/IVSS path must also expose the target observation without changing the runner or core. A later case must pin the profile and branch/interrupt stimulus, freeze the exact bus-stamp observation and bound, keep a guest progress counter live, and use a same-judge altered-stamp or target-removed stand-in that fails while progress remains live.

### C11 and CL-0003 — part identity and nominal frame duration

C11's STIC identity is supported by a manufacturer catalog, while the PSG identity remains unresolved: the project labels it AY-3-8914-class and the ledger calls for a primary data-sheet search, die analysis or measurement. A guest program cannot observe a manufacturer's part marking. A permitted first-party document or board schematic that identifies the PSG on the selected board could resolve identity as a source fact, but would not itself justify a new emulator behavior case. A variant-specific behavior would need its own uncovered, source-backed predicate and control.

CL-0003 states `262 × 57 × 4 = 59736` ticks. The multiplication is reproducible, but its profile inputs are not independent hardware facts: `scanlines_per_frame` and `cpu_cycles_per_scanline` are tier-4 community fields and `ticks_per_cpu_cycle` is an inference. [The timing notes](../../../../docs/stic/timing-notes.md) explicitly describe those values as defaults rather than measured findings. A primary timing source that applies to this profile or an owner-performed D10 measurement would be needed before that frame duration could serve as an independent expected result.

### Resolved and already-covered context

C17 and C58 are marked `resolved-primary` in the pinned source ledger and remain context, not candidates. Source review also located their existing hand-derived CPU vectors despite the map's empty test join for these rows: `cpu.PSHR.write-then-increment`, `cpu.PULR.decrement-then-read`, `cpu.PSHR.then-PULR-round-trip`, and `cpu.J.jsr-r4-return`, `cpu.J.jsr-r5-return`, `cpu.J.jsr-r6-return`. The named fault controls `PUSH_DIRECTION`, `PULL_DIRECTION` and `JSR_RETURN_ADDR` are in `data/expected/faults/cpu.ids`. Their value derivations cite the CP-1600 manual pages, read directly as images; application to the modeled part remains the recorded family inference. These assertions mean stack direction and JSR return are not new uncovered behavior for a diagnostic. The audit did not alter the pinned map or run these tests.

The remaining non-direct discrepancy rows were excluded from the candidate set by family, with exact IDs preserved here:

- C8, C9, C13, C32, C51 and C62 are clock, profile, PAL, reset-bus or cartridge-hardware questions whose selected values need the listed first-party source or owner-only measurement; a same-profile guest result cannot identify the physical oscillator, reset source or non-GI cartridge span.
- C18, C19, C33, C34, C35, C36, C37, C39, C40, C42, C45, C46, C47, C48, C49, C50, C53, C54, C55, C56, C57 and C59 point to existing CPU vector/policy families in their discrepancy resolvers. A vector can test the selected model policy, but it cannot settle the source gaps these rows name; any row still requiring a hardware result remains behind its explicit D10 resolver. C31 separately requires a CP-1610 primary source, and C43 is a shared-reading risk requiring genuinely independent source review, not another self-derived expected value.
- C20, C22, C24, C26, C27, C28, C44 and C106 are respectively owner EXEC/board evidence, assembler architecture, CI shape, visible-scenario sequencing, project boot-stub contract, emulator-source licensing, an unmodeled external PCIT input and assembler range behavior. They are not an uncovered machine behavior suitable for the frozen guest diagnostic path; D11, rights, physical input and toolchain boundaries remain in force. C106's assembler limits already have `asm.boundary.branch-03ff` and `asm.neg.asm-branch-range` checks, neither of which implies machine branch behavior.

The claim rows CL-0001 and CL-0005 concern manual-derived CPU behavior and the checked opcode-family table; CL-0001's stack result is already represented by the vectors above. CL-0002 is a source-backed static part identity, not a guest behavior. CL-0004 includes manual-silent interruptibility cases and remains a policy/unknown question. The already-existing diagnostic claims CL-0014, CL-0020, CL-0023 and CL-0027 describe the project's authored scenarios; their hand-derived values disclose shared authorship and do not add hardware truth. CL-0013, CL-0015, CL-0022, CL-0024 and CL-0029 are repeatability or installed-consumer claims, which do not provide an independent machine oracle. These dispositions account for the remaining non-direct claim IDs without treating the coverage label as evidence of accuracy.

## Missing source or oracle

The missing fact is candidate-specific, not a missing emulator test count:

| Candidate | First missing evidence | Acceptable evidence to reopen source review |
|---|---|---|
| C87 read/clear and own-bit writes | Expected read sequence and CPU write read-back are not stated by a permitted independent source. | A rights-cleared manufacturer/service source that states the exact collision register semantics for the applicable part, or the existing owner-performed D10-VID-10 measurement. A community emulator or a new golden derived from the core is insufficient. |
| C88 register decay | One community lineage does not establish whether or when decay occurs. | A second permitted independent technical source addressing the exact condition and timing, or the existing owner-only D10 long-run probe. |
| C29 branch timing | `7/9` has no taken/not-taken labels. | A part-applicable primary table/figure with those labels, or an owner-performed D10 taken/not-taken bus trace. |
| C30 interrupt-entry timing | No independent entry cycle count is tabulated for the modeled part. | A part-applicable primary cycle statement or owner-performed D10 trace of interrupt acceptance, plus an existing IVSC/IVSS observation path for the exact stamp. |
| C11 PSG identity | No primary record maps the selected console board to the PSG variant. | A rights-cleared first-party PSG data sheet together with a board schematic or a documented physical marking; die analysis/measurement remains owner-gated. |
| CL-0003 frame duration | Two timing inputs are community tier and the tick conversion is inferred. | A primary timing source for the selected part/profile, or owner-performed D10 timing evidence resolving the same frame boundary. |

No acceptable replacement evidence was available in the pinned records. D10, D11, P2, rights and package-readiness stops are unchanged.

## Exact reopening condition

Phase 55 stays dropped before planning. Reconsider DIAG-02 only after a source review pins a permitted primary source or traceable independent derivation to the exact behavior and profile, states its applicability and limits, and identifies an assertion that is absent from the project corpus. Then, before implementation, freeze all of the following in a new case contract:

1. A fixed profile and reset/setup sequence, source-built project fixture, logical input schedule and source-supported expected values. For C87, this includes the exact repeated-read and own-bit-write results; for C88, the decay condition and timing; for C29/C30, the exact cycle observation and schedule; for CL-0003, the frame boundary and profile applicability. C11 part identity alone does not reopen a diagnostic case.
2. An observation the existing IVSC/IVSS runner can make without a core or runner change, a finite execution bound, and a separate live guest marker/counter. Tick progress, sampled input, raw video, raw audio and host presentation remain distinct.
3. A same-judge, predeclared must-fail stand-in that removes only the target result and still demonstrates unrelated guest progress. Classify timeout, unsupported/skipped input and a stalled guest separately. If the case uses equivalence or round-trip logic, add an independent stand-in proving its liveness guard can fail.
4. Rights clearance for all fixture source and generated-use paths, with D10/D11 or any other owner-only act performed only by the owner under its existing boundary.

Only a verified Phase 54 go under these conditions would make Phase 55 eligible to be planned. No new phase plan, diagnostic, claim, dependency, test run or implementation is authorized by this no-go.

## Limits and evidence

This is a source-only decision over `54-COVERAGE-MAP.json` at the exact pin above, the cited project records, source ledgers, scenario/golden and expected test IDs. The map records `runtime_evidence: not-run`; no emulator, build, project test, external emulator, network operation, owner media or hardware was used. The existing scenario contracts and named fault controls were inspected as source, not executed. The selected-profile policies and same-project tests are not independent hardware evidence.

No implementation path changed. The result is bounded to v0.15.0 D-107 and the current project-owned diagnostic inventory. Applicable prior accepted debt remains cited in `.planning/milestones/v0.14.0-ACCEPTED-DEBT.md`; this record does not clear its publication, rights, D10/D11 or package gates.
