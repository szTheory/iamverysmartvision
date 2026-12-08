# Requirements: iamverysmartvision

**Milestone:** v0.17.0 Libretro Gameplay Integration  
**Defined:** 2026-12-07  
**Scope:** [Frozen context](milestones/v0.17.0-CONTEXT.md) and
[execution guardrails](ops/GUARDRAILS-v0.17.md)

## Active requirements

None. PLAY-04 was fulfilled by Phase 57 on 2026-12-08 and is no longer deferred; the
evidence is [57-FEASIBILITY.md](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md)
and [57-ORACLE.md](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md).

## Fulfilled requirements

- [x] **PLAY-04 — Drive and observe one project-authored objective through the
  dynamically loaded module.** Through the build-only libretro module's
  ordinary content route, a bounded frame-aligned logical-input schedule must
  reach one Beacon Catch catch/score objective and expose its predeclared
  movement/score marker through video callback pixels and a separately judged
  score-tone PCM signature. The schedule and output contract must be frozen
  before the first positive run. The same bounded judge must reject a live
  suppressed-action run, a scratch-only objective-progress stall that freezes
  beacon movement, and video/audio observation omissions while reporting
  offered input, callback delivery, video content, and PCM content separately.
  If the existing public module cannot meet this contract without a RAM/debug
  API or weakened oracle, retain the precise feasibility no-go and require a
  new reviewed plan before any re-entry. **Fulfilled 2026-12-08:** the corrected
  source-bound oracle was frozen and digest-bound before the run; one bounded
  ordinary-content positive passed every predicate; the four same-judge
  controls each rejected exactly their named predicate with liveness and the
  unaffected lane live.

## Deferred requirements

None.

## Future requirements

- A permitted independent emulator comparison for the Beacon Catch objective
  (ORACLE-04), only after its existing source, rights, schedule, observation,
  and live-control gates clear.
- BurgerTime geometry and transition-flicker evidence or repair (VIS-02 and
  VIS-03), only after each has its own permitted independent witness and live
  falsifiers.
- Controller usability after representative gameplay is readable and a
  permitted exact profile/title can verify effective frontend inputs.
- Software release readiness after P2 history, rights, D10/D11, package, and
  all other applicable release gates clear.

## Out of scope

- Changing the existing Beacon Catch IVSS scenario or using a live-derived
  callback capture as the expected oracle.
- Adding a production memory/debug API, changing module exports, or altering
  the exact-null Lamp Tone/no-content behavior.
- Using owner, commercial, third-party, or external-emulator media or code;
  running a real title; or presenting the project boot stub as firmware.
- Independent accuracy, retail title support, raw hardware behavior,
  physical display/audio, GUI, owner-media, or D10/D11 qualification results.
- Module installation, package changes, release assets, version changes,
  tags, release publication, claim-ledger changes, or a new CI lane by default.

## Traceability

| Requirement | Phase | Status |
|---|---|---|
| PLAY-04 | Phase 57 | Fulfilled — 2026-12-08 (positive + four controls) |

The bounded positive evidence, the frozen oracle and the control results are recorded in
[Phase 57 feasibility](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-FEASIBILITY.md)
and [Phase 57 oracle](phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-ORACLE.md).
The earlier Phase 56 no-go is preserved as history; it does not complete the requirement, and the
corrected Phase 57 derivation supersedes it without deleting its evidence.
