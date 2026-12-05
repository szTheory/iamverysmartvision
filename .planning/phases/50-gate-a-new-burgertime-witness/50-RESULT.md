# Phase 50 Result: BurgerTime Witness Gate

**Outcome:** bounded no-go for the BurgerTime witness route documented in the reviewed project records.

## Evidence and decision

[OBS] The [commercial cartridge rights row](../../../data/rights/commercial-rom.json) records `disposition: refused`, `source: null`, and `taken: nothing`. It prohibits committing the cartridge, copying it into a fixture, recording its digest, or naming it as a shipped artifact. This row describes that commercial-cartridge item; it does not determine permission for a separate future source route or for retaining expected geometry from such a route.

[OBS] Phase 47's [result](../../milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-RESULT.md) records historical project-authored native and callback observations. Its positive authored scene passed the recorded pixel and progress checks. The GROM omission case failed its six named foreground samples while progress and unaffected pixels remained live; the stalled-progress case failed its marker while its early frame and sprite observations remained live. The callback path recorded positive sample agreement and rejection of omission, no-callback, and NULL-data stand-ins. No relevant geometry defect was reproduced in those authored paths. The [Phase 47 verification](../../milestones/v0.12.0-phases/47-localize-missing-playfield-geometry/47-VERIFICATION.md) says these were historical results: scratch probes, generated media, captures, and raw reports were removed, and no fresh rerun was made there.

[OBS] The owner report is a symptom report, and the local RetroArch retry is informal feedback. Phase 47 leaves the BurgerTime scene, exact content revision, trigger, raw failing output, and host GUI presentation unverified. None is title evidence for VIS-04.

[INF] The authored Phase 47 routes show that their recorded positive and negative controls worked for those authored scenes. They do not identify a permitted BurgerTime witness, establish title-specific expected geometry, or show where a title discrepancy occurs. The reviewed project records do not establish a permitted, independently judgeable BurgerTime witness. Availability of a route beyond those records remains unknown.

## Witness prerequisites

| Criterion | What the reviewed records establish | BurgerTime-specific gap |
|---|---|---|
| Permission and retention | The commercial-cartridge row refuses the item and names the four handling prohibitions; it records no source and that nothing was taken. | No documented permission for an exact BurgerTime witness and retention of its expected geometry is established in the reviewed records. The row does not resolve a separate route. |
| Exact profile and revision | Phase 47 names its authored fixtures and synthetic scene; it explicitly leaves the title and exact media revision unverified. | No privacy-safe exact BurgerTime profile and content revision are established. |
| Operation and frame schedule | Phase 47 froze and recorded operation bounds, inputs, and frame observations for its authored scene. | No repeatable title operation/input sequence or title frame ordinals are established. |
| Independent expected geometry | Phase 47 used hand-derived expected pixels for an authored scene, with the derivation frozen before its run. | No independent permitted source for expected BurgerTime pixels, regions, or events is established. Same-core or repeated-run agreement would not supply this expectation. |
| Guest and output liveness | Phase 47 records live guest progress and native/callback output for its authored positive case, plus bounded authored controls. | No BurgerTime guest progress and output are established under explicit tick/frame and process-time limits. Progress, display state, native output, callback delivery, and host presentation remain separate observations. |
| Same-judge controls | Phase 47 records omission and stalled-progress controls for its authored scene and callback path. | No title-specific judge is established that accepts the positive witness, rejects its named geometry omission while unaffected output stays live, and separately rejects stalled or non-producing output through a liveness predicate. |

## Reopening condition

All six prerequisites must be established together for the same exact witness before any title output is interpreted: documented permission covering use of that witness and retention of its expected geometry; a permission-compatible, privacy-safe exact profile and content revision; a frozen deterministic operation/input sequence and frame ordinals; an independent, predeclared source for expected named pixels, regions, or events; bounded guest progress and output with explicit tick/frame and process-time limits; and one judge that accepts the live positive case, fails the named expected geometry in a live omission while unaffected output remains live, and rejects a stalled or non-producing run through a separate liveness predicate. Same-core agreement and repeat runs cannot provide the independent expectation.

Keep logical input and guest progress, display state, raw native video, callback delivery, and host presentation as distinct observations. Once the gate is satisfied, localization may proceed only to the first supported disagreement.

VIS-02 geometry repair remains deferred until a permitted reproduction shows the missing feature with live progress, working controls, the affected consumer identified, and same-judge omission/stall rejection. VIS-03 transition investigation remains separately deferred until a permitted before/during/after sequence has independent expected display state and frame behavior with live controls. Phase 50 does not activate either requirement.

[REC] Close VIS-04 with this records-limited no-go and the conjunctive reopening condition above. No title run, owner-media access, or title-derived evidence was used.

[UNK] Whether a permitted route exists outside the reviewed project records, the BurgerTime title behavior and exact revision, the cause of the reported scene, and host GUI presentation remain unknown.
