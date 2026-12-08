# v0.17.0 execution guardrails — Libretro Gameplay Integration

These guardrails govern the scoped milestone. General requirements remain in
`AGENTS.md`, `.planning/AUTONOMY.md`, and earlier guardrails where this file
does not narrow them.

1. **One purpose.** Prove one project-authored Beacon Catch objective through
   the dynamically loaded, build-only libretro module. Do not describe the
   result as fixing BurgerTime, supporting commercial titles, or validating
   emulator accuracy.
2. **Safe base first.** Do not create or execute Phase 56 work on the current
   unsanitized v0.16 feature history. Use the v0.16 close's sanitized snapshot
   route, verify the exact history range and PR gate, merge to green `main`,
   and record that exact push run first. This operational prerequisite does
   not clear P2 release readiness.
3. **Retarget to merged code.** At the Phase 56 start, inspect the actual
   merged module's input, callbacks, ordinary-content loading, unload/refusal,
   and build-only metadata behavior. Preserve the separate exact-null
   no-content checks and ordinary-content refusals.
4. **Freeze a distinct witness.** Keep the committed Beacon Catch IVSS
   unchanged. Derive and freeze a new frame-aligned input table, objective
   frame deadline, expected pixel marker, PCM signature, and tolerances from
   project-authored source, selected profile, and conversion rules before the
   first positive execution. Arithmetic candidate boundaries and a six-call
   cap are not acceptance values until callback/block semantics are checked.
5. **Test-only feasibility comes first.** Before recurring test-path or
   production-module edits, show that the generated project cartridge and, if
   required, the project boot stub load through the public ordinary-content
   route and that the frozen schedule reaches a distinguishable objective
   within fixed frame and process bounds. If not, write `56-NO-GO.md` with the
   missing witness and exact reopening evidence, then drop Phase 56 before
   implementation.
6. **No hidden progress API.** The module currently exposes no memory region.
   Do not add production RAM/debug callbacks or use serialized state, input
   bits, callback counts, or run counts as guest-objective proof.
7. **One bounded judge, explicit failures.** The positive and controls use
   fresh module sessions, the same bounded judge, and separate named
   predicates for input schedule, callback delivery, pixel content and PCM
   content. Require: (a) an accepted positive catch/score objective, (b) live
   suppressed action with callbacks and pre-action movement but no score,
   (c) an objective-progress-stall stand-in using the existing `beacon-frozen`
   mutation, with callbacks live but its earlier XRGB movement marker absent,
   and (d) video and audio omission/blanking controls that fail their
   respective content predicate while the other lane remains live. Keep the
   existing `runner-process` watchdog and its self-control.
8. **Output meaning stays bounded.** XRGB and PCM prove adapter callback
   content only. They do not establish raw STIC/PSG state, physical display or
   sound, a GUI result, independent accuracy, hardware behavior, or title
   compatibility. No human handoff is needed for this scope.
9. **Project-authored bytes only.** Use manifested Beacon Catch source and
   scenario, and `FX-boot-stub-2` only when the current content path requires
   it. The stub is a synthetic test image, not Mattel EXEC firmware. Use no
   owner, commercial, third-party or external-emulator content or code.
10. **Generated content stays temporary.** Keep generated `.ivsc`/`.exec`,
    GROM substitutes, mutated carts, captures, traces, logs, and scratch
    system directories in the build tree or a per-task temporary directory.
    Do not track or package these outputs. Preserve only the small reproducible
    source-level schedule/oracle contract and concise verdict evidence.
11. **No packaging or claim expansion.** The module and `.info` remain
    build-only, uninstalled and outside release assets. Add no package member,
    version, tag, release asset, dependency, compatibility claim, claim-ledger
    movement, or external publication as part of this milestone.
12. **Cost decides promotion.** Add no CI lane or gate step by default. Measure
    the new case and full `runner-process` cost in matched conditions,
    including controls. Keep it in the existing fast gate only if its distinct
    recurring failure value and measured incremental cost justify it. Never
    drop its objective predicate, liveness bound, or negative controls to meet
    a time budget.
13. **Keep prior no-go and release gates separate.** Phase 50 BurgerTime,
    Phase 53 MAME, and Phase 54 diagnostic-coverage dispositions stay closed
    under their existing reversal conditions. Phase 56 does not clear P2,
    D10/D11, rights, or package readiness.
14. **Clean autonomous execution.** Follow `.planning/AUTONOMY.md`: cheap
    consistency checks first, local gates before hosted CI, inspect every CI
    run's measured efficiency, and remove task-owned processes, scratch files,
    temporary directories, and resources before handoff. Close only after all
    milestone records agree with evidence, `main` is green with the push run
    recorded, PRs/issues are triaged, rulesets are dispositioned, and the tree
    is clean.
