# Requirements: iamverysmartvision

**Milestone:** v0.16.0 No-Content Libretro Demo
**Defined:** 2026-12-06
**Scope:** [Frozen context](milestones/v0.16.0-CONTEXT.md) and
[execution guardrails](ops/GUARDRAILS-v0.16.md)

## Active requirements

- [x] **DEMO-01 — Start a project-authored demo without content.** A frontend
  can load the build-only module without a content path and receive a bounded
  Lamp Tone demonstration through the normal video and input callbacks. The
  result shows live output from the project-owned generated fixture; it makes
  no real-game, EXEC/GROM or hardware claim.
- [x] **DEMO-02 — Keep no-content mode independent of user files.** The demo
  path runs from generated `FX-boot-stub-2` and `FX-demo-lamp-tone-1` assets,
  uses the existing in-memory zero-GROM setup, and performs no content or
  system-directory file access. Its file-access negative control fails the
  same judge if an access is attempted.
- [x] **DEMO-03 — Preserve the actual-content contract.** The ordinary IVSC
  path retains its existing firmware and content requirements, named
  refusals, lifecycle behavior and metadata pins other than the truthful
  `supports_no_game` value. Existing refusal cases remain covered.

## Future requirements

- A real RetroArch GUI/session result, if a useful isolated route is available.
- Any package/install path for the module.
- Any original-game, external-emulator, hardware, owner-firmware or
  compatibility result.

## Out of scope

- BurgerTime repair or transition-flicker judgment; VIS-02/VIS-03 keep their
  existing accepted-debt gates.
- MAME or another external emulator comparison; ORACLE-04 keeps its rights,
  closure, schedule and observation gates.
- User EXEC/GROM, commercial or third-party media, external software installs,
  third-party code, title art, screenshots or copied fonts/music.
- Module install rules, package contents, release assets, software-version
  changes, tags, release publication, claim-ledger changes or claim-tier
  movement.
- A new CI lane or gate step unless the existing adapter suite cannot expose
  this distinct recurring contract at a useful cost.

## Traceability

Phase 55 covers all three active requirements. Its entry gate, success criteria
and planning status are in the [roadmap](ROADMAP.md#phase-55-launch-a-project-owned-demo-without-content).

| Requirement | Phase | Status |
|---|---|---|
| DEMO-01 | Phase 55 | Complete |
| DEMO-02 | Phase 55 | Complete |
| DEMO-03 | Phase 55 | Complete |
