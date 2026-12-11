# iamverysmartvision

## What This Is

iamverysmartvision (owner-selected working name; not trademark-cleared) is a new
emulator for the Mattel Intellivision family. It aims to be accurate,
reproducible and useful: a single canonical, deterministic, headless machine
core whose CPU/device behavior, controller input, guest progress, raw video and
raw audio can each be tested independently, and which well-designed hosts can
integrate. It is for the owner and for future host/frontend integrators; support
claims are always tied to an exactly named hardware/content profile and the
evidence that backs it.

## Core Value

A deterministic, observable machine core whose every compatibility claim is
bound to an exactly named profile and independent evidence — never an
unqualified "it runs Intellivision games" label.

## Current State

v0.20.0 Deck Player Preview opened on 2026-12-10. The owner's critical path is
the published libretro player on a Steam Deck through ES-DE. The four-lens
milestone-choice fan-out and the five-point upstream scoping pass found the
blockers at the host and release layers: ES-DE's bundled system definition
lists no `.ivsc` and launches `freeintv`, the core answers neither
`SET_INPUT_DESCRIPTORS` nor `RETRO_DEVICE_ANALOG` on the disc port, the `.info`
omits the seven firmware keys, and the release path accepts an off-main tag
while the P2 history pin resolves to nothing after the 2026-12-09 rewrite. The
milestone adds the project-authored ES-DE fragment and idempotent installer,
host self-description, release integrity and (droppably) Deck control tables —
host-layer only, with no core, package, claim or version change. The title
verdict stays deferred under VIS-03.

v0.19.0 Visible Playfield closed on 2026-12-10. The owner reported BurgerTime
still missing its ladders. A headless reproduction with the owner-local IVSC,
EXEC and GROM localized it to dropped graphics-RAM writes while the display is
blank: BACKTAB references GRAM cards whose contents are zero, and a diagnostic
build that honors graphics-memory writes with the display latch clear fills
GRAM and renders the ladders. The milestone proves the mechanism with a
project-authored guest, fixes the proven layer, re-derives the two expectations
that encode the old policy, and classifies the reported flicker. It mints no
claim and changes no package, version or release member.

v0.18.0 Durable Objective Coverage closed on 2026-12-09. Phase 58 converted the
passed Phase 57 module-driven Beacon Catch witness into a committed,
source-derived case (the opening records act, the P2 census and owner packet,
the source-cited witness ids, the `--mode objective` probe and the fixed
wrapper; one positive, four controls and two corrupted stand-ins). Phase 59
measured the case and the full `runner-process` suite in 7+7 alternating pairs
across both presets, applied the frozen placement rule and recorded `D59-01`
superseding D57-06 as **`declared-not-run`** — the value and cost gates failed,
so the case stays local/scheduled and nothing is registered in the fast gate.
The milestone changed no production source, package member, version or claim.
The owner-authorized history rewrite was executed on 2026-12-09: all branches
and `main` were rewritten to remove the four published `/Users/<name>` findings
and force-pushed, with the ruleset and classic protection lifted for the push
and restored. Software release remains blocked by a fresh post-rewrite P2
check; D10/D11 authority, rights and package-readiness gates remain unresolved.

## Last Closed Milestone: v0.17.0 Libretro Gameplay Integration (2026-12-08)

**Goal:** Drive and observe one project-authored Beacon Catch objective through
the dynamically loaded, build-only libretro module using a separately derived
frame-aligned schedule and predeclared video/audio callback content.

**Outcome:** Phase 56 was de-scoped after its bounded positive missed the frozen
slot-1 catcher-top XRGB witness. Phase 57 explained the failure as an
input-timing off-by-one-frame, froze a corrected source-derived oracle by commit
and digest before any run, and passed one bounded ordinary-content positive
(every XRGB/PCM predicate) plus four same-judge controls that each rejected
exactly their named predicate with liveness and the unaffected lane live.
PLAY-04 is fulfilled. No production source, package member, compatibility claim,
version, tag or release was changed. See the
[audit](milestones/v0.17.0-MILESTONE-AUDIT.md),
[accepted debt](milestones/v0.17.0-ACCEPTED-DEBT.md),
[close record](milestones/v0.17.0-MILESTONE-CLOSE.md), and
[phase records](milestones/v0.17.0-phases/).

The playability-feedback seed remains an input for the next milestone. The
milestone advanced only the module-consumer seam; it did not advance BurgerTime
visual evidence, independent accuracy, hardware qualification, title support,
packaging or release readiness. Preserve the existing VIS-02/VIS-03, ORACLE-04,
D10/D11 and P2 gates.

## Previous Closed Milestone: v0.16.0 No-Content Libretro Demo (2026-12-07)

**Goal:** Let a frontend launch the build-only libretro adapter without content
or system files and receive a bounded project-authored Lamp Tone demonstration.

**Outcome:** Phase 55 verified all three requirements. The generated Lamp Tone
demo is advertised through the no-content capability and renders bounded,
input-sensitive output without reading content or system files. Ordinary
content reloads and named refusals remain covered. The module and generated
metadata remain build-only; no compatibility claim, hardware qualification,
package change, software version, tag or release was added. See the milestone
[audit](milestones/v0.16.0-MILESTONE-AUDIT.md), [accepted debt](milestones/v0.16.0-ACCEPTED-DEBT.md),
and [close record](milestones/v0.16.0-MILESTONE-CLOSE.md).

## Earlier Closed Milestone: v0.15.0 Project-Owned Diagnostic Coverage (2026-12-06)

**Goal:** Establish a pinned, reviewable map of existing diagnostic coverage
and either select a defensible uncovered behavior or record a bounded no-go.
**Outcome:** Phase 54 passed verification (10/10) with a pinned census of 110
discrepancies and 29 claims. No candidate met the independent-source,
observation, liveness, and same-judge control gates, so Phase 55 / DIAG-02 was
dropped before planning. The source tree was unchanged from the audit pin; no
test, runtime result, compatibility claim, hardware qualification, or software
release was added. DIAG-02 and release-readiness gates remain deferred. See the
[milestone audit](milestones/v0.15.0-MILESTONE-AUDIT.md),
[requirements archive](milestones/v0.15.0-REQUIREMENTS.md),
[accepted debt](milestones/v0.15.0-ACCEPTED-DEBT.md), and
[Phase 54 verification](milestones/v0.15.0-phases/54-audit-diagnostic-coverage-and-independent-oracles/54-VERIFICATION.md).

## Earlier Closed Milestone: v0.14.0 MAME Playability Reference (2026-12-05)

**Goal:** Decide whether the pinned MAME 0.289 candidate offers a permitted,
bounded route for the project-authored Beacon Catch objective, or record its
first supported blocker and exact reopening condition.
**Outcome:** Phase 53 passed documentary verification as a candidate-specific
bounded no-go because the executable and dependency closure was unresolved
before checkout/build. Phase 54 was dropped before planning. ORACLE-04 remains
deferred; no MAME runtime, title result, compatibility claim, or hardware
qualification is established. See the [milestone audit](milestones/v0.14.0-MILESTONE-AUDIT.md),
[requirements archive](milestones/v0.14.0-REQUIREMENTS.md),
[accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md), the [close record](milestones/v0.14.0-MILESTONE-CLOSE.md), and
[Phase 53 verification](milestones/v0.14.0-phases/53-prove-a-permitted-mame-0-289-route/53-VERIFICATION.md).

## Earlier Closed Milestone: v0.13.0 BurgerTime Visual Recheck and Localization

**Goal:** Decide whether a permitted, independently judgeable BurgerTime visual
witness can be used; if not, record the exact gap and reopening condition.
**Outcome:** Phase 50 passed verification with a bounded no-go limited to the
reviewed records. The exact six-part reopening condition is recorded; no title
runtime, owner media, title controls, or host presentation were verified. VIS-02
and VIS-03 remain conditional. See the [milestone audit](milestones/v0.13.0-MILESTONE-AUDIT.md),
[close record](milestones/v0.13.0-MILESTONE-CLOSE.md),
[requirements archive](milestones/v0.13.0-REQUIREMENTS.md), and [Phase 50 result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md).

## Earlier Closed Milestone: v0.12.0 Playfield Visual Fidelity (2026-12-05)

**Goal:** Find where missing background geometry first arises and repair the
demonstrated mechanism. Use the original BurgerTime report to direct the
investigation and project-authored evidence to drive the fixes.

**Outcome:** Phase 47 passed verification and recorded a bounded no-reproduction
result at the native and callback seams. No source behavior changed, no
compatibility claim was added, and no software release was made. VIS-02 remains
deferred until a permitted witness reproduces missing geometry under live
progress; VIS-03 remains deferred until a separate transition sequence has
independent expected frames. See the
[milestone audit](milestones/v0.12.0-MILESTONE-AUDIT.md),
[close record](milestones/v0.12.0-MILESTONE-CLOSE.md), and
[requirements archive](milestones/v0.12.0-REQUIREMENTS.md).

The scope amendment and visual guardrails remain archived at
[`v0.12.0-visual-CONTEXT.md`](milestones/v0.12.0-visual-CONTEXT.md) and
[`GUARDRAILS-v0.12-visual.md`](ops/GUARDRAILS-v0.12-visual.md).

## Earlier Closed Milestone: v0.11.0 Independent Playability Reference

**Goal:** Establish whether a permitted, pinned, repeatable independent
emulator route can run the project-authored Beacon Catch objective with
deterministic input and named semantic observations; compare only if the route
passes.

**Target features:**
- Phase 44 recorded the candidate-specific no-go and reversal condition before
  any build or runtime probe.
- Independent comparison remains deferred under ORACLE-04.

**Progress:** Closed with Phase 44 verified and its no-go, reopening condition,
and milestone audit archived under `milestones/v0.11.0-*`. No reference build
or guest run occurred. ORACLE-04 remains deferred.

## Closed milestone: v0.10.0 Visible Objects, Measurable Playability (2026-12-04)

Two phases, ten plans and twelve tasks completed. Phase 42 made fixture release
permission verifiable for every selected committed output in the tracked-file
source archive and preserved the cold source-build route. Phase 43 added a
project-authored moving-object objective that observes input, guest response,
visible STIC MOB motion, collision and guest progress through the existing
runner-process path. PKG-07 and PLAY-03 are complete on their documented terms.
The audit passed with 2/2 requirements, 2/2 phases, 3/3 integration seams and
2/2 end-to-end flows. Claims remain 29 (28 provisional, one established), the
installed package remains 11 files, and nothing was measured on hardware.
Release: `READY, NOT PUBLISHED: blocked by P2`; see the milestone close record.

## Shipped: v0.7.0 Playable through Frontends (closed 2026-12-01)

Four phases, nine plans, twenty-four tasks; **nothing dropped** (Phase 33 was droppable by C8 and ran).
**Title EARNED — a conforming frontend surface whose every claim is refused.** Audit `tech_debt` (nine
rows, none blocking); integration `integrated` after its one blocker was fixed.

A conforming libretro core as a **build-only `MODULE` over the unchanged static core** — the exported
surface pinned twice (names by the linker in both directions, shape by a case), the import set bounded, the
31 controller bits total — a content envelope that reads EXEC and GROM from the frontend's system directory
and **embeds nothing**, every absence refused **by name** with each fault case printing the calls it
actually interposed, a fake frontend that links no core and drives the real module end to end, and
`docs/libretro.md`. The second frontend was **decided, not built**: the bounded read found an experimental
C source API rather than a frontend-facing module, so `D-13`'s own condition defers the adapter
(`D-79`, `frontend-decision=second-adapter-deferred:D13`), and the one procedure no tool can perform is
`H30-1`, a ledger row with `evidence: none` whose precondition is gate-checked.

**It mints no claim** (`claims=29 provisional=28`), **installs and ships nothing** (`prefix-files=11`,
`binaries-listed=0`), and **closed over its cost ceiling** — 10.62-10.70 of the 5.6 hard ceiling,
checkpoint word `reprice`, no lever taken for a recorded reason. The one decision it hands the owner is
that line. Archived under `.planning/milestones/v0.7.0-*`.

**It was released, as `v0.6.0`** (prerelease, 2026-12-02, on `4525884d`): the software version is the next
one after the last *published* `0.5.0`, not the milestone label, and the one release carries this milestone
and v0.6.0 because neither was published on its own (D-80).

## Shipped: v0.8.0 The Real Executive (2026-12-02)

The isolated call reached its encoded target. The upstream
graphics-memory access had fed a bad instruction into RAM. The
corrected profile reached the Executive display-enable write, and
the operator-local preview measured nine colours in frame 5. The
synthetic gate covers the boot read, the build-only cartridge route
and the blank-frame rejection. The optional visual observation is
recorded in H31-1 with evidence none.

Software v0.7.0 published from the verified main commit. The
corrected profile refuses older-profile snapshots with a parameter
mismatch. The claims ledger retained its existing scope. The
[milestone close](milestones/v0.8.0-MILESTONE-CLOSE.md) records the
release, rights and verification evidence.

## Shipped: v0.9.0 The Playability Feedback Loop (closed 2026-12-03)

Three phases, four plans and seven tasks. Phase 39 records bounded
non-reproduction across guest progress, raw video and host presentation. Phase
40 verifies the project-authored Beacon Catch objective through separate input,
guest-state, raw-video, PSG and raw-audio observations. Phase 41 records a
candidate-specific MAME no-go; jzIntv was not evaluated and no independent
comparison ran. The close audit passed with 4/4 requirements and 3/3 expected
product seams. See the [archived milestone close](milestones/v0.9.0-MILESTONE-CLOSE.md).

It published software v0.7.1 as a prerelease from verified main commit
`3a5b9d5d`. Claims remain 29 (28 provisional, 1 established), the package
inventory remains 11 files, and all 11 handoffs retain `evidence: none` where
no tool can perform the action. No new gate step or compatibility claim was
introduced. The acknowledged seed remains a next-milestone input.

## Shipped: v0.6.0 Every Unknown Measured (closed 2026-11-30)

Four phases, thirteen plans, thirty-six tasks; **title EARNED** — `measured=29 of 48`, `unmeasured=0`;
audit `tech_debt` (nine rows, none blocking). The profile's 48 `unknown-default-chosen` fields became a
partition (29 measured, 13 `policy-refused`, 6 `inert`), every measurement bound to a prediction frozen
before the run, W1's hand-written search retired by a generated 48-row lookup, and the canary's cost
decided against the ceiling rather than repriced (D-75). Archived under `.planning/milestones/v0.6.0-*`.

## Shipped Milestone: v0.5.0 The Source Verdict and the Way to Look (SHIPPED 2026-11-28)

**Goal:** Find an oracle the engine did not produce — a document that prints the display-path rule —
and decide the default from it, or close the document class with a bounded, final negative; and while
it looked, give a person a documented, rights-clean way to see and hear their own run.

**Exit taken:** `exit B — the list is closed, nothing was decided`. Nine candidates over six classes,
`admissible=2`, `prints-rule=0`, six source resolvers retired with one appended dated sentence each,
the D10-VID-08 packet named the only recorded resolver, `claims=29 provisional=28`, and no default
chosen. K1's second clause fired (`trade-press-teardown` holds no candidate) and was recorded rather
than filled; D-66 bounds the negative to the five populated classes. `TOOL-10` shipped the build-only
present limb with its own rights row and `prefix-files=11` unmoved. Eleven plans over four phases,
zero new gate steps, faults or goldens, and 4.32 of the 21 hosted cpu-s allowance charged against a
frozen 3.435. **Release:** `READY, NOT PUBLISHED` at the close, blocked by P1 (the close rows were not
yet pushed); the tag is the orchestrator's opening act for v0.6.0.

**Archive:** `.planning/milestones/v0.5.0-{ROADMAP,REQUIREMENTS,CONTEXT,MILESTONE-CLOSE,MILESTONE-AUDIT}.md`
and `v0.5.0-phases/`.

## Shipped Milestone: v0.4.0 Inspectable Machine, One Default Decided (SHIPPED 2026-11-27)

**Goal:** Give the core a build-only, scripted, headless inspection surface —
disassembly, breakpoints and a cycle-stamped access trace over the seams that already
exist — and then use it to decide, by discrimination rather than by fit, the
display-path default that leaves the owner's own EXEC showing a black picture; or
record honestly that no rival rule discriminates.

**Delivered:**
- The inspection surface (`TOOL-02`): `ivs-inspect` with `trace`, `break`, `dis`,
  `step`, reconciling a cycle-stamped access trace against the runner's own report,
  asserting breakpoints as a hit/non-hit pair, and round-tripping disassembly through
  `ivs_asm`; build-only, never installed, outside the eleven-file prefix.
- Its rights posture (`TOOL-09`): `inspection-output`, `owner-local-only`, nothing
  taken, `ivst` refused by name in two lists and inside the tree; never a golden,
  fixture, CI artifact or claim artifact.
- The display path discriminated (`VID-07`): the sixteen-cell sweep is diagonal
  (masks `0xAAAA`, `0xCCCC`, `0xF0F0`, `0xFF00`) and **no cell prefers a setting**, so
  the phase took **Exit B** — *default unchanged, observation appended, rivals named*
  — because an engine agreeing with itself is not an oracle.
- The hardware question as a named packet (`VID-08`): the exact trace lines a
  D10-VID-08 probe must contradict, as a handoff row no claim cites.
- A clean ledger (`EV-08`): the cost window recomputed before anything was priced, the
  eight wrap refusal tokens documented, the wrap-to-shim join guarded, the
  source-archive letter corrected, and the count-gate contract a lesson with a
  mechanism.

**Released:** `v0.4.0` as a source-only pre-release from the exact tested commit
`c11fc30` on 2026-11-27. **Mints no claim:** `claims=29` and `provisional=28` held.
**Audit:** `.planning/milestones/v0.4.0-MILESTONE-AUDIT.md` — `tech_debt`: 5/5
requirements delivered and gate-covered, 4/4 phases, 11/11 plans, cost 4.93 of 21.

## Current Milestone: v0.20.0 Deck Player Preview — ES-DE, Self-Description and Release Integrity

**Status:** Opened 2026-12-10. Four phases (64–67) plus a close checkpoint; Phase 67 is
droppable. Host-layer only: no core behavior, snapshot, digest, package member, version or
claim change.

**Goal:** Make the published libretro player work end to end on a Steam Deck through
ES-DE, with a frontend that can describe its controls, display and firmware, and with
every prerelease provably coming from a green `main` commit whose P2 pin and security
records are current.

**Target features:**
- A project-authored ES-DE custom-system fragment overriding `intellivision` with
  `.ivsc` and `-L %CORE_RETROARCH%/ivs_retro_libretro.so`, an idempotent installer
  (`--dry-run`, `--uninstall`, temp-`HOME` testable, no sudo, no network) and a corrected
  asset README. The four rights rows and D-113 land first.
- Host self-description: the seven `.info` firmware keys (`exec.bin` required, `grom.bin`
  optional), `RETRO_DEVICE_ANALOG` accepted on the disc port while `JOYPAD` stays,
  `SET_INPUT_DESCRIPTORS` answered from the pinned binding table, and the display aspect
  derived under a pinned presentation policy with the old `159/96` value refused.
- Release integrity: the P2 history pin re-baselined after the rewrite, a stale/absent
  pair refused by name, tag-on-green-`main` provenance enforced fail-closed in
  `release.sh`, the asset README's unverified ES-DE sentence corrected, and root
  `SECURITY.md` plus the Phases 60–63 retro security records.
- Droppable Deck controls: pinned action tables and per-title remaps for the first two
  titles, with a D-pad→disc spike and a pre-committed generic fallback; no title claim and
  no copied manual or overlay art.
- One owner Deck check (`evidence: none`, handoff H64-1) and a release decision from the
  next patch cut from `main`; `v0.7.3` is never moved or deleted.

**Scope records:** [requirements](REQUIREMENTS.md) and the [roadmap](ROADMAP.md);
frozen upstream contract in [v0.20.0-UPSTREAM-SCOPE.md](milestones/v0.20.0-UPSTREAM-SCOPE.md);
execution rules in [GUARDRAILS-v0.20.md](ops/GUARDRAILS-v0.20.md). The candidate and
five scoping notes are under [ops](ops/NEXT-MILESTONE-CANDIDATE.md) and
[ops/scoping-v0.20.0](ops/scoping-v0.20.0/).

## Completed Milestone: v0.19.0 Visible Playfield

**Status:** Complete 2026-12-10. GRAM-01..06 and FLK-01..05 are all Complete; the owner-local per-title table was performed (H63-1, `evidence: none`) and the title verdict stays deferred under VIS-03. No claim, package or release member changed.

**Goal:** Prove and fix, with project-authored witnesses, the blank-display
graphics-bus gating defect that hides playfield geometry, and classify the
reported flicker as the same defect or a separate display-path cause — without
a title claim, commercial content in the repository, or a release.

**Target features:**
- A reproduce-or-falsify authored guest: a GRAM write while the display is
  blank, a display strobe, a BACKTAB card referencing the card, raw-frame and
  memory observations, and a still-gated control. A guest that passes on the
  old core exits a bounded no-reproduction.
- A content-agnostic fix at the proven layer: one effective gate observed by
  the blocked counter, the access effect and the memory store; graphics-memory
  and register access owned by the CPU while the display is blank; an
  `open-while-blank` policy value with D-88 reconciled. The two expectations
  that encode the old policy are re-derived and a control keeps out-of-window
  writes with the display on blocked.
- State, snapshot and determinism integrity: INV-2 follows the new rule, the
  `mem.gate_open` digest and affected goldens are regenerated and recorded, and
  sliced-run, reset and snapshot checks pass with a liveness stand-in.
- A bounded flicker classification phase: a local per-frame `displayed` table,
  authored steady/skip/late/early strobes, core-vs-host delivery, and the three
  named controls; the title verdict stays deferred under its existing gate.
- Durable regressions in existing suites, no new CI lane or dependency, and the
  digest-asserted benchmark and snapshot checks green.

**Scope records:** [requirements](REQUIREMENTS.md) and the roadmap. No
commercial bytes, digests, captures or title-specific expectations enter the
tree; the owner-local BurgerTime run remains a lead, never evidence.

## Requirements

### Validated

Each capability below is complete on documented terms (requirement text met by
gate evidence, recorded in the phase VERIFICATION record and the REQUIREMENTS
close-out notes), its claims are provisional (one claim, CL-0002, is
established) and nothing was measured on hardware: D10 and D11 are not
performed. REL-01 completes at stage 2 (the records pull request after the merge,
Phase 8 D-28), which is recorded: the push run on the artifact commit, the
GitHub reads and the release decision. The Active and Deferred sections
describe work not yet completed; v0.12.0 and v0.11.0 final traceability are
archived in `milestones/v0.12.0-REQUIREMENTS.md` and
`milestones/v0.11.0-REQUIREMENTS.md`.

- Evidence, profile and rights foundations (FND-01..07, Phase 1): complete on
  documented terms, claims provisional, nothing measured.
- CP-1610 CPU (CPU-01..05, Phase 2): complete on documented terms, claims
  provisional, nothing measured.
- Memory map, content loading and refusal (MEM-01..05, Phase 3): complete on
  documented terms, claims provisional, nothing measured.
- Core contract and host independence (API-01..06, Phases 2 to 5): complete on
  documented terms, claims provisional, nothing measured.
- Headless runner and verification (RUN-01..06, Phases 2 and 4): complete on
  documented terms, claims provisional, nothing measured.
- Packaging, local gate and CI (PKG-01..04, Phases 2 and 4): complete on
  documented terms, claims provisional, nothing measured.
- Source archive fixture release use (PKG-07, Phase 42): complete on documented
  terms; every selected committed fixture output joins to an effective-
  redistributable manifest with explicit release permission, and the fresh
  source extraction route passed.
- Authored moving-object objective (PLAY-03, Phase 43): complete on documented
  terms through the existing runner-process path; input, guest response, raw
  pixels, collision and objective progress remain separately observed. No
  compatibility claim or hardware qualification was added.
- Independent-reference feasibility (ORACLE-03, Phase 44): complete as a
  candidate-specific source-level no-go for the pinned jzIntv interfaces. No
  build or guest run was performed; the evidence and reversal condition are in
  the archived [reference decision](milestones/v0.11.0-phases/44-prove-a-permitted-reference-route/44-REFERENCE.md).
- Visual evidence localization (VIS-01, Phase 47): complete as a bounded
  evidence-gap result. Authored native and callback observations passed, but no
  relevant defect was reproduced; the reported BurgerTime scene and host GUI
  remain unverified. See the [v0.12.0 close record](milestones/v0.12.0-MILESTONE-CLOSE.md).
- BurgerTime witness decision (VIS-04, Phase 50): complete as a bounded no-go
  within the reviewed project records. The six missing prerequisites and exact
  conjunctive reopening condition are recorded; no title runtime or owner media
  was used. See the [v0.13.0 audit](milestones/v0.13.0-MILESTONE-AUDIT.md) and
  [Phase 50 result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md).
- Independent MAME feasibility (ORACLE-05, Phase 53): complete as a
  candidate-specific verified bounded no-go. The executable/dependency closure
  stopped the route before checkout/build; this is not MAME runtime evidence or
  a compatibility result. See the [v0.14.0 audit](milestones/v0.14.0-MILESTONE-AUDIT.md).
- Diagnostic coverage and independent-oracle feasibility (DIAG-01, Phase 54):
  complete as a verified, pinned coverage audit with a bounded no-go because
  no candidate met every source and falsification gate. DIAG-02 was dropped
  before planning; no diagnostic test or runtime result was added. See the
  [v0.15.0 audit](milestones/v0.15.0-MILESTONE-AUDIT.md) and
  [Phase 54 verification](milestones/v0.15.0-phases/54-audit-diagnostic-coverage-and-independent-oracles/54-VERIFICATION.md).
- No-content Libretro demo (DEMO-01..03, Phase 55): complete on documented
  terms. The generated project-authored demo has bounded visible output,
  input response and no content or system-file access; ordinary content reloads
  and named refusals remain covered. The module stays build-only, with no
  compatibility claim, package or software-release change. See the
  [v0.16.0 audit](milestones/v0.16.0-MILESTONE-AUDIT.md) and
  [Phase 55 verification](milestones/v0.16.0-phases/55-launch-a-project-owned-demo-without-content/55-VERIFICATION.md).
- Module-driven Beacon Catch objective (PLAY-04, Phase 57): complete on
  documented terms through the build-only libretro module's ordinary-content
  route. A corrected source-derived oracle was frozen and digest-bound before
  the run; one bounded positive accepted every XRGB/PCM predicate and four
  same-judge controls rejected their named predicates with liveness live. The
  disposable gate is intentionally not reproducible from the tree; no
  production, package or release change was made. See the
  [v0.17.0 audit](milestones/v0.17.0-MILESTONE-AUDIT.md) and
  [Phase 57 verification](milestones/v0.17.0-phases/57-derive-and-freeze-a-corrected-source-bound-public-witness-fo/57-VERIFICATION.md).
- Hand controllers (INP-01..03, Phase 5): complete on documented terms, claims
  provisional, nothing measured.
- PSG sound (AUD-01, AUD-02, Phase 5): complete on documented terms, claims
  provisional, nothing measured.
- STIC video (VID-01..06, Phases 6 and 8): complete on documented terms, claims
  provisional, nothing measured; the unresolved STIC behaviours stay on the
  `unknown-default-chosen` list of the discrepancy log.
- Visible original scenario (SCN-01, SCN-02, Phase 7): complete on documented
  terms, claims provisional, nothing measured; SCN-02 is the documented
  owner-local route only, with no real EXEC or GROM run (D11 not performed).
- Snapshots, restore and performance baselines (STA-01, STA-02, PRF-01,
  Phase 8): complete on documented terms, claims provisional, nothing
  measured; the committed benchmark baseline is informational because it was
  taken on a host that was not idle.
- Rights ledger, cartridge route and build-only host (RTS-01, RTS-02, EV-06,
  EV-07, TOOL-07, SCN-03, TOOL-08, PKG-06, CPU-06, Phases 13 to 16): complete on
  documented terms, claims provisional, nothing measured; the first real-content
  blocker is fixed and pinned, and no real EXEC result or tier exists (D11).
- Inspection surface, rights posture, display-path discrimination and the hardware
  packet (EV-08, TOOL-02, TOOL-09, VID-07, VID-08, Phases 17 to 20): complete on
  documented terms. VID-07 took Exit B — the four rivals are separable and no cell
  prefers a setting — so every display-path field stays `unknown-default-chosen`,
  `claims=29` and `provisional=28` held, and nothing was measured (D10).
- Milestone close and release (REL-01, Phase 8): complete on documented terms.
  Main green at the artifact commit, 0 open pull requests and 0 open issues, no
  ruleset applied, and `v0.1.0` published as a pre-release of that exact commit
  after checks P1 to P8 held. Claims provisional, nothing measured.

**v0.2.0 (shipped 2026-11-25, release `v0.2.0` on the artifact commit `8f017e7`).**
Eight requirements Complete on documented terms and two Deferred, recorded in
`.planning/milestones/v0.2.0-REQUIREMENTS.md`; 20 plans over Phases 9 to 11;
Phase 12 dropped at a written entry gate.

- Registered evidence and gate cost (`EV-01`..`EV-04`, Phase 9): complete. Lever
  (3) and trims (a), (c), (d) landed cost-only, a hosted row followed them, and
  the registry grew to 337 rows naming 110 gates without a new fault or test id.
- Handoff ledger (`EV-05`, Phase 10): complete. Five rows, every one
  `evidence: none`, and a claim may not cite one.
- Reachable runs and presentation policy (`PKG-05`, `TOOL-04` narrowed, Phase
  10): complete. `docs/running.md` is measured, the release rehearsal takes the
  source archive to 124 of 124 golden lines, and `docs/presentation.md` freezes
  six clauses.
- Input record and replay (`TOOL-01`, Phase 11): complete. IVSL v1, fifteen new
  ids, two named faults, and the vacuity closed three ways.
- Bank modes and `.bin`/`.cfg` import (`FMT-01`, `FMT-04`, Phase 12): **Deferred**
  at the entry gate — the only known `.cfg` description is a GPL implementation
  this project's research rules exclude. v0.3.0 narrows the question with
  `TOOL-07` rather than answering it.
- Every claim stays `provisional` except `CL-0002` (source-expectation, tier 1
  primary doc); D10 and D11 remain unperformed.

**v0.9.0:** PLAY-01, PLAY-02, ORACLE-02 and EV-12 are Complete on their
bounded terms. Phase 39 records the bounded black-frame non-reproduction and
raw/host boundary; Phase 40 verifies the project-authored Beacon Catch
objective through separate input, guest-state, raw-video, PSG and raw-audio
observations, including a tone-transition negative control. Phase 41 records
the MAME-specific local no-go; jzIntv was not evaluated and no independent
comparison ran. These results add no compatibility claim or hardware
qualification; see the [milestone audit](milestones/v0.9.0-MILESTONE-AUDIT.md)
and [integration record](milestones/v0.9.0-INTEGRATION.md).

### Active

v0.20.0 Deck Player Preview opened on 2026-12-10. Its requirements are
ESDE-01..03, DESC-01..04, REL-01..04 and DECK-01..02 in
[`REQUIREMENTS.md`](REQUIREMENTS.md), mapped to Phases 64–67. The milestone is
host-layer only: no core behavior, snapshot, digest, package member, version or
claim change. Phase 67 (Deck controls) is droppable; the close is a checkpoint,
never a phase exit criterion. v0.19.0 Visible Playfield closed on 2026-12-10; its
GRAM-01..06 and FLK-01..05 are Complete and the archived
[`v0.19.0-REQUIREMENTS.md`](milestones/v0.19.0-REQUIREMENTS.md) holds the final
traceability. It proved the graphics-RAM write/render mechanism with a
project-authored guest, fixed the proven layer content-agnostically, and
classified the flicker mechanism; the owner-local observation is a lead with
`evidence: none`.

### Deferred

- [ ] **ORACLE-04 — Compare Beacon Catch.** Remains inactive because Phase 53
  did not pass its go gate; Phase 54 was dropped before planning. Reopen only
  when a permitted independent candidate accepts the committed schedule and
  exposes the required guest observations on project-authored media, or an
  independently reproducible equivalent fits the frozen rights boundary. The
  pinned MAME route also requires exact preflight closure, a verified go and
  both live controls. See [v0.14.0 accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md).
- [ ] **VIS-02** — Repair and verify localized geometry only after a permitted
  deterministic witness reproduces the failure under live progress and the
  same judge rejects omission and stall controls. v0.19.0 targets the
  content-agnostic graphics-RAM mechanism behind the reported symptom; the
  title-specific verdict stays deferred.
- [ ] **VIS-03** — Resolve transition flicker only after a separate permitted
  sequence has independent expected display state and frame behavior. v0.19.0
  classifies the authored display path and keeps the title verdict deferred.
- [ ] **Controller usability** — Reopen the
  [controller defaults seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md)
  once gameplay geometry is readable.

### Historical requirement records

The legacy checklists below retain earlier opening snapshots. The v0.9.0
requirements, including EV-12, are archived with final traceability under
`.planning/milestones/v0.9.0-REQUIREMENTS.md`.

- [x] A rights ledger records one row per third-party-content question the
      milestone touches, with a disposition, a resolvable source when cleared,
      and a naming rule that a refused spelling cannot escape (`RTS-01`,
      `RTS-02`) — **Phase 13**, verified 2026-11-25 (18/18 must-haves).
- [x] The claims step refuses an `established` claim that is not a
      `source-expectation` claim resting on a `tier1-primary-doc` dependency
      (`EV-06`, D-32, D-50) — **Phase 13**.
- [x] The ten must-fail mechanisms that have a guard and a re-runnable stand-in
      but no registry row are registered, with zero new faults (`EV-07`) —
      **Phase 13**, as six `control` + four `mutant` rows rather than ten
      `mutant` rows; the deviation from the requirement's literal wording is
      recorded in `13-04-SUMMARY.md`, `STATE.md` and beside the unchanged
      `REQUIREMENTS.md` sentence.
- [x] A person can wrap a flat cartridge image of their own, at an address they
      state, into the project's cartridge container with one build-only command,
      and every malformed input is refused by a typed token beside a positive
      case (`TOOL-07`) — **Phase 14**, verified 2026-11-25 (eight refusals, one
      more than planned, because a zero-byte input produced a container the core
      rejects).
- [x] The owner-local route accepts a cartridge image, with every derived-output
      refusal extended and the pass path exercised on project-made files
      (`SCN-03`) — **Phase 14**.
- [x] The core can be driven in real time by a host that loads it as a shared
      object outside the installed package, proved by an automated frontend that
      reproduces the runner's nine digest lines (`TOOL-08`) — **Phase 15**, and
      Phase 15 delivered inside its priced line, so no degradation clause fired.
- [x] A tracked shared object is refused by name, the installed package stays
      eleven files, and the release-decision line states that no host artifact
      and no content ships (`PKG-06`) — **Phase 16**.

**v0.5.0 (Phases 21 to 24) — SHIPPED 2026-11-28; archived under
`.planning/milestones/`.** All four delivered: `ORACLE-01` (the closed source ledger,
accepted under D-66), `VID-09` (Exit B — the list is closed, nothing decided),
`TOOL-10` (the present limb, `closed`) and `EV-09` (the container gate and the
clean-state limb, `closed_with_two_unmet_literal_clauses`). `claims=29 provisional=28`
and no default chosen.

**Historical v0.6.0 opening snapshot (superseded by
`.planning/milestones/v0.6.0-REQUIREMENTS.md`).** Its unchecked rows below record
the opening state; they do not remain active in v0.9.0.

- [ ] The gate can say *this rule does not apply in this tree's state* and *this is what
      discharges this rule*: two closed three-word vocabularies with denotation pins, a
      `profile-dependents` kind inside the existing `profile` step, three named refusals
      per vocabulary, a consulted-count limb, the kind's two rights refusals as an
      ancestor of the first ledger row, and a bounded directory read that refuses a
      planted FIFO by name (`TOOL-12`).
- [ ] Every one of the 48 `unknown-default-chosen` fields sits in exactly one class with
      its evidence, its discharge and its pointer — inertness proved by a generator
      read, the policy refusals named by line, the one undecidable field adjudicated —
      and one sha256-pinned prediction row per measurable field is committed **before**
      any variant runs (`TOOL-13`).
- [ ] Each measurable field is measured against its frozen prediction through one
      build-tree variant-profile probe, printing `covered=4/4 live=<n> measured=<n>
      differed=<k> unmeasured=<n>`, with every difference an appended deviation and a
      stand-in pair proving the falsifier can report both zero and non-zero
      (`TOOL-11` — the milestone's point).
- [ ] The deferred fields are counted and named with their reversal conditions, a
      generated 48-row lookup replaces W1's hand-search, and the milestone closes on a
      state a stranger can check (`EV-10`).
- [ ] *(Deferred, `TOOL-14`)* the per-family separability sweep, restored only if the
      measured charge at Phase 27's close leaves ≥ 1.05 hosted cpu-s of headroom under
      the 5.6 ceiling.

### Out of Scope (for now — not permanent ceilings)

- Redistributing EXEC, GROM, MTE-201 or any commercial ROM/manual/overlay —
  rights-bearing; no documented permission.
- Copying code from MAME, jzIntv or other emulators without deliberate license
  review — jzIntv is GPL-2.0-or-later; MAME licensing is per-file and must be
  checked; their behavior is also not an independent oracle.
- Promising IntelliVoice, ECS, keyboard component, Intellivision II or clone
  (e.g. Sears Super Video Arcade) support in the first slice — existence in
  another emulator does not imply required support; each is a later roadmap
  decision.
- Physical controller discovery, remapping, accessibility, windowing and audio
  device output inside the core — host-layer responsibilities. **v0.3.0 note:** a
  *build-only* host surface outside `core/` and outside the installed package is
  in scope (`TOOL-08`, D-48); a shipped or installed host is not (D-49), and a
  window is never the evidence.
- Vendoring the libretro header, or claiming libretro compatibility (D-48). The
  shim states only the subset it implements and is *libretro-shaped*.
- Parsing or describing the `.cfg` container, or implementing bank switching
  (D-16, D-47). A flat image at an operator-stated address is accepted; `.cfg`
  is refused by name.
- Committing, golden-ing or CI-creating a wrapped image or any third-party
  content byte (D-47). The wrap output is derived material.
- Unqualified compatibility labels or percentage claims — contradicts Core
  Value.
- Trademark clearance, physical hardware testing, owner-local EXEC/GROM runs
  and third-party content without explicit owner action — these are owner
  gates. The licence (MIT), repository visibility and release publication are
  delegated decisions (D9, `.planning/AUTONOMY.md`), no longer owner gates.

## Context

- **Second brain (2026-12-09):** [`LLMWIKI.md`](LLMWIKI.md) indexes the canonical
  records; [`intel/EMULATOR-LESSONS.md`](intel/EMULATOR-LESSONS.md) records 78
  cited lessons from a read-only survey of 20 sibling emulator projects
  (determinism, API, rights, CI, release, footguns) with an adopt-now/next/defer
  plan.
- **v0.18.0 close (2026-12-09):** Phase 58 rebuilt the passed Phase 57 witness
  as a committed, source-derived case — the opening records act (P2 census,
  owner packet, `57-ORACLE.md` citation note, `57-VALIDATION.md` reconcile,
  executed-rewrite record), the source-cited `data/expected/libretro-objective.ids`,
  the `--mode objective` probe with an out-of-range-coordinate refusal, and the
  committed `tests/libretro-objective.sh` whose parent-initialised exit path
  fixes the Phase 57 `set -u` defect. One positive, four same-judge controls and
  two corrupted-expectation stand-ins pass and discriminate; the receipt is
  digest-bound with an appended post-review correction. Phase 59 measured the
  case and the full `runner-process` suite in 7+7 alternating pairs across both
  presets and applied the frozen placement rule. The value gate failed (the
  prescribed adapter mutation is already caught by the suite) and the cost gate
  failed on the max-pair Δ (3.24 s > 3.0 s under host jitter); durability passed.
  `D59-01` supersedes D57-06 as **`declared-not-run`**: the case stays
  local/scheduled and nothing is registered in the fast gate. No claim, package,
  release, version, tag or dependency changed. The owner-authorized history
  rewrite was executed; a fresh post-rewrite P2 check, D10/D11 authority, rights
  and package readiness still block a release. See the
  [audit](v0.18.0-MILESTONE-AUDIT.md) and the archived
  [ROADMAP](milestones/v0.18.0-ROADMAP.md) /
  [requirements](milestones/v0.18.0-REQUIREMENTS.md) /
  [phase records](milestones/v0.18.0-phases/).
- **v0.17.0 close (2026-12-08):** Phase 56 was de-scoped after its bounded
  public-callback positive missed the frozen slot-1 catcher-top XRGB witness.
  Phase 57 explained the miss as an input-timing off-by-one-frame, froze a
  corrected source-derived oracle and comparator digests before the run, and
  passed one bounded ordinary-content positive plus four same-judge controls.
  PLAY-04 is fulfilled. The milestone changed no production source or package
  member; the original phase branch remains local because its history carries
  private-path findings, so publication uses a sanitized snapshot. Software
  release remains blocked by P2. See the
  [audit](milestones/v0.17.0-MILESTONE-AUDIT.md),
  [accepted debt](milestones/v0.17.0-ACCEPTED-DEBT.md), and
  [close record](milestones/v0.17.0-MILESTONE-CLOSE.md).
- **v0.16.0 close (2026-12-07):** Phase 55 verified the build-only
  project-authored Libretro no-content demo, its no-file-access behavior, and
  preservation of the ordinary content contract. The module, metadata and
  generated fixtures remain outside installed and release packages. The
  close-time actual-history scan found 25 new path findings in 173 commits
  since its recorded baseline, including 21 findings in the 36 commits unique
  to the phase branch, so P2 remains blocked; no history rewrite or software
  release was made. These are historical scan figures, not a fresh check. See
  the [milestone audit](milestones/v0.16.0-MILESTONE-AUDIT.md),
  [accepted debt](milestones/v0.16.0-ACCEPTED-DEBT.md), and
  [close record](milestones/v0.16.0-MILESTONE-CLOSE.md).
- **v0.14.0 close (2026-12-05):** Phase 53 verified the first supported
  blocker for the pinned MAME 0.289 route before checkout/build: the exact
  executable and dependency closure, including installed SDL path terms, was
  unresolved. Phase 54 was dropped before planning, ORACLE-04 stays deferred,
  and no candidate runtime or independent comparison exists. Publication
  remains blocked by P2, D10/D11 authority, content rights, and package
  readiness. See the [audit](milestones/v0.14.0-MILESTONE-AUDIT.md),
  [accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md), and
  [Phase 53 result](milestones/v0.14.0-phases/53-prove-a-permitted-mame-0-289-route/53-RESULT.md).
- **v0.12.0 close (2026-12-05):** Phase 47 passed verification with a
  project-authored native/callback witness and named controls, but no relevant
  geometry defect was reproduced. VIS-02 and VIS-03 remain deferred under
  their original activation gates. No source code, compatibility claim, or
  software release was produced. The two dormant controller and BurgerTime
  seeds remain inputs for future roadmap retriage; see the
  [close record](milestones/v0.12.0-MILESTONE-CLOSE.md) and
  [accepted-debt record](milestones/v0.12.0-ACCEPTED-DEBT.md).
- **v0.11.0 opening (2026-12-04):** The acknowledged playability seed had
  already produced the Beacon Catch objective and a moving-object/collision
  regression. Phase 44 inspected the pinned jzIntv source and recorded a
  candidate-specific no-go because it exposed no tick-scheduled controller
  input. Phase 45 was removed before planning; ORACLE-04 remains deferred.
  Opening inventories and source limits are recorded in
  [`v0.11.0-CONTEXT.md`](milestones/v0.11.0-CONTEXT.md).
- **v0.10.0 close (2026-12-04):** The fixture release-use contract and the
  authored MOB/collision objective are complete. The package inventory remains
  11 files, the claim ledger remains 29 (28 provisional, one established), and
  D10/D11 remain unperformed. Software v0.7.1 is still the latest published
  version; the v0.7.2 release is blocked by P2 history hygiene. See the
  [milestone close](milestones/v0.10.0-MILESTONE-CLOSE.md) for the evidence.

- **Project state at kickoff (verified 2026-11-09):** directory contained only
  `AGENTS.md`, `.planning/config.json` and `.planning/bootstrap/`
  (START-HERE, PROJECT-SEED, EMULATOR-DNA). No code, no git repository (git
  initialized at kickoff), no ROMs, system images, saves or binaries. GSD
  installed: `@opengsd/gsd-core` 1.20.1 (identity verified).
- **Bootstrap research is dated input** (EMULATOR-DNA.md, 2026-11-09). Its
  Intellivision source table (MAME driver, 2609 service manual scan, Blue Sky
  Rangers 2609 overview, GI 1977 data catalog, owner-manual scan,
  intellivision.us hand-controller notes, jzIntv/FujiNet fork) has mixed
  authority. Primary manuals and component data sheets must be checked before
  freezing timing/register requirements. Claims from another emulator do not
  establish Intellivision behavior.
- **Sibling emulator projects and LibFuturo** supply method-level lessons
  (exact test inventories, named-fault controls, fixture provenance, evidence
  tiers, installed-consumer proof, CI critical-path measurement). Their
  hardware assumptions, APIs, performance budgets, gates and licenses do not
  transfer.
- **LibFuturo** is a *candidate* integration only. Its experimental C API
  (instance lifecycle, single content span + config id, 32-bit logical button
  mask sampled at advance start, bounded execution, caller-owned A/V buffers,
  profile-defined persistence) has no Intellivision profile. Fit for keypad +
  disc combinations, content + system images, variable output and
  memory-backed saves is unconfirmed.
- **Bounded search found no permissively redistributable Intellivision
  conformance ROM suite** (evidence limit, not proof of absence). MTE-201 may
  be used only to discover diagnostic categories.
- **Evidence tiers are distinct:** source expectation, public vector, original
  diagnostic, independent implementation comparison, measured hardware,
  deterministic repeatability, playable guest progress, installed-host
  behavior. One tier does not imply the next; repeated hashes prove
  repeatability, not accuracy; shared-core agreement is not an independent
  oracle.

## Constraints

- **Determinism / host independence:** machine behavior must not depend on
  host clocks, filesystems, physical controller discovery, windows, A/V
  presentation or persistence policy — owner North Star.
- **Rights:** binaries, diagnostic ROMs, EXEC/GROM images, manuals and overlays
  are rights-bearing; nothing committed or redistributed without documented
  permission. A hash establishes identity, not rights — AGENTS.md.
- **Dependencies:** small dependency surface; add a dependency only for a
  concrete capability whose maintenance cost is justified — AGENTS.md.
- **Performance:** high runtime performance is a goal, but only after
  representative workloads and correctness baselines exist — North Star.
- **CI:** one local command aligned with the fast PR gate; a CI check is added
  only for a distinct recurring failure class at useful cost; measure
  queue/setup/build/test before changing caches/concurrency/matrix — AGENTS.md.
- **Milestones vs versions:** GSD milestones and software versions are separate.
  Release only the exact tested artifact when rights, package readiness,
  qualification and authority permit — AGENTS.md.
- **Autonomy boundary:** routine reversible work proceeds autonomously; stop for
  material owner choices, unresolved rights, external publication, physical
  qualification or another explicit safety boundary — AGENTS.md.

## Decision Register

Kept deliberately separate so that a recommendation is never mistaken for an
owner decision.

### Owner decisions (accepted)

| Decision | Source |
|----------|--------|
| Domain is the Mattel Intellivision family | START-HERE / PROJECT-SEED |
| Working name `iamverysmartvision` (not trademark clearance) | START-HERE |
| Goal is high-quality, accurate, useful emulation; first delivery is sequencing, not a ceiling | AGENTS.md |
| Routine reversible GSD work runs autonomously (config `mode: yolo`, `auto_advance: true`) | AGENTS.md / config |
| Bootstrap stops at project initialization — no phase planning or implementation | START-HERE / kickoff prompt |
| Third-party ROMs/manuals/overlays treated as rights-bearing | AGENTS.md |
| Release, license, visibility, third-party content, external qualification and hardware testing are explicit owner gates | PROJECT-SEED (superseded in part by the next row: the licence is MIT, visibility is public and release publication follows the delegated flow, D9; third-party content, external qualification, physical measurement and owner-local EXEC runs remain owner gates) |
| Autonomous operation: decision gates are delegated to researched recommendations (recorded below as "Delegated decision"); public GitHub repo via `gh`, frequent releases, green `main` and PR auto-triage are authorized. Third-party content, PII/credentials, physical measurement, owner-local EXEC runs, destructive history changes and the trademark name stay hard stops | Owner, 2026-11-09 — `.planning/AUTONOMY.md` |
| Discuss = per-decision subagent fan-out (multi-lens, adversarial, primary sources) → one coherent auto-selected recommendation; "another copy-paste is better than another dependency" | Owner, 2026-11-09 — `.planning/AUTONOMY.md` §2 |
| Verification shifts left toward zero human UAT; CI only for checks with recurring value; review CI efficiency after every run | Owner, 2026-11-09 — `.planning/AUTONOMY.md` §3–4 |
| Prioritize missing visible gameplay geometry and transition flicker before further controller usability. Retriage the unstarted MAME scope and run a new upstream fan-out. | Owner, 2026-12-04 — [graphics report and priority](seeds/SEED-261204-q8m-burgertime-graphics-fidelity.md) |
| Authorize a history rewrite and force-push to remove the four published `/Users/<name>` path findings, after a local backup. The backup is a 15 MB full-refs bundle at `refs/backups/ivs-pre-rewrite-2026-12-08.bundle` plus a `/tmp` copy and a refs manifest. The rewrite is a separate owner act, not milestone work; it changes every cited SHA after the earliest finding and does not by itself purge GitHub PR refs. **Status 2026-12-09: executed.** The agent's `git filter-repo` call was blocked by the session's auto-mode classifier, so the owner must run the one-line command (or add a Bash permission rule). The prepared replacement is `/tmp/ivs-replace.txt`; the rewrite touches 81 commits on `main` and six published branches, and no release tag. **Executed 2026-12-09:** the rewrite ran locally with `git filter-repo --replace-text /tmp/ivs-replace.txt`; all branches and `main` were force-pushed after temporarily lifting ruleset `28169379` and the classic `main` protection, and both were restored. The post-rewrite tip recorded at the rewrite was `f7d934b2` (later records commits follow it). The pre-rewrite backups are `/tmp/ivs-pre-rewrite-2026-12-08.bundle` and `/tmp/ivs-pre-rewrite-final-2026-12-08.bundle`. | Owner, 2026-12-08 — direct instruction |

### Delegated decisions (owner authorization 2026-11-09, `.planning/AUTONOMY.md`)

These come from a researched fan-out recommendation that was auto-adopted. Each is reversible through the same protocol, and the reversal evidence is listed. Details are in `.planning/phases/01-evidence-profile-and-rights-foundations/01-CONTEXT.md`.

| Gate | Decision | Would reverse it |
|------|----------|------------------|
| v0.17.0 milestone selection | **Select a module-driven Beacon Catch gameplay witness** through the build-only libretro module, with a corrected source-derived oracle, one bounded positive and four same-judge controls. Phase 56's no-go is preserved and superseded by Phase 57; no production, package, release or claim change. This is a delegated milestone choice under owner authorization 2026-11-09. | Reverse before implementation if the public module cannot reach and expose the objective without a RAM/debug API or a weakened oracle, or if the frozen witness cannot be derived from the authored source. See `.planning/milestones/v0.17.0-DISCUSSION-LOG.md`. |
| D57-01..06 | **The Phase 56 miss was input timing, not a pixel/palette/slot/emulator defect**; the corrected schedule offers KEY_3 at run 2 and KEY_9 at run 4. The frozen witness is slot-1 `(35,48)=0x00228822` and `(91,48)=0x0022AAAA`; slot-2 catcher-move; slot-3 beacon-move; slot-4/7 score `0x00AA22AA`; PCM 3,190=0, 4,292 in [8738,8958], 4,295 in [-1267,-1047], stereo equal. One bounded positive passed every predicate and four same-judge controls rejected exactly their named predicates; PLAY-04 is fulfilled. Phase 57 stays local-only and disposable (guardrail 12). | A second source-derived witness that contradicts the frozen values, or a public-module change that removes the ordinary-content callback seam. |
| v0.16.0 milestone selection | **Select a build-only no-content libretro demo** using only generated, manifested project boot-stub and Lamp Tone assets. Keep the ordinary IVSC/firmware path and package/release boundary unchanged; make no game or EXEC claim. This is a delegated milestone choice under owner authorization 2026-11-09. | Reverse before implementation if the existing adapter harness cannot prove null-content liveness and visible output, no filesystem access, and unchanged ordinary-content refusals, or if the fixture manifests no longer authorize the selected uses. See `.planning/milestones/v0.16.0-DISCUSSION-LOG.md`. |
| D1 | C17 + CMake 3.25+/Presets/Ninja/CTest, in-repo test harness, no runtime deps (~75%) | Recurring UB despite integer rules; stable Rust sanitizers; Rust-first consumer |
| D2 | Canonical machine time = master tick (one crystal period), `uint64_t` from reset; CPU cycle = profile ratio (NTSC 4); core never reads Hz. Details: `docs/time-base.md`. | Evidence of a device clock not an integer divisor of the crystal |
| D3 | First profile `intv-2609-ntsc-family-p1`: family-level 2609 NTSC, AY-3-8900-1 STIC, AY-3-8914-class PSG (tier 4), zero power-on fill, single-slot ROM-only cartridge, per-field tags | Owner unit measurement (D10) → new board-pinned profile id |
| D9 | MIT licence; public GitHub repo `szTheory/iamverysmartvision` after hygiene check; keep working name; never "Intellivision" in product/package name; README non-affiliation notice | Owner instruction |

| D5 | System images are user-supplied only; project boot stub through the EXEC slot; no built-in/HLE image (Phase 3 D-24) | Permission to redistribute an image, or owner wants a labelled HLE |
| D-cart | Core cartridge format is the project container IVSC v1 (`docs/formats/ivsc-v1.md`); `.rom`/`.bin+.cfg` importers live outside core and later (Phase 3 D-29) | Owner wants third-party cartridges in this milestone, or a permissive full `.rom` spec |

| D4 | Fixture assembler policy: project mini-assembler `ivs_asm` (C, `tools/asm/asm.c`, never installed or shipped, no dependency) generates the committed listing from a project-syntax `.asm` source (the source of truth, committed with the generated listing, both named in the fixture manifest with the recipe); the listing stays checked by the `listing` step and the pack suite (`ivs_pack` unchanged); the four legacy listings stay hand-assembled and are reproduced byte for byte by `.asm` twins kept as test data; as1600 rejected (GPL), libasm an optional non-gating cross-check (Phase 4 D-25, re-evaluated in Phase 7 D-16, D-19; Delegated decision, owner authorization 2026-11-09) | Reversal evidence: two encoding escapes found only by a run, the tool passing 1,200 lines of source, a call for macros, or a program so small that the tool costs more than it saves; then stop and hand-assemble (the generated listings remain valid, hand-checkable artifacts) |
| D6 | Controller core input is logical switch state per PSG port; the electrical byte is derived in-core from profile data (Phase 4 D-12) | Evidence the output is not a function of switch state plus port drive, or a need for raw port injection |
| D7 | Reference PCM is outside the core and outside every installed artifact: a pure integer converter in `tools/pcm/` is linked only by the runner's operator-side `--audio-wav` and its own tests; raw audio is per-channel level samples every 16 master ticks plus a cycle-stamped write log (Phase 5 D-15, D-21) | An adapter that needs bit-identical PCM across hosts (promote to an installed `ivs::refpcm` target, still outside the core) |
| D8 | Framebuffer geometry: the raw framebuffer of `intv-2609-ntsc-family-p1` is 159 x 96 display rows (19 x 8 + `video.last_card_column_px` = 7 columns by 12 x 8 rows; the tier 1 count from the GI 1980 and 1982 catalog pages, 159 of a 167 x 105 grid), one byte per position holding the 4-bit STIC color number 0..15 or `0xFF` for a position not displayed; a slot of a 32-byte header plus the plane (15,296 bytes) per frame, completed at the frame event (`E_k`), delivered into a caller-owned buffer (NULL plus 0 means not requested) with the run flag `IVS_RUN_F_STOP_ON_FRAME` and a per-frame digest chain (domain 16); palette, scaling, aspect and border painting stay outside the core (Phase 6 D-12..D-17; Delegated decision, owner authorization 2026-11-09, decided 2026-11-12) | One-field reversal: `video.last_card_column_px` = 8 gives 160 columns, then re-bless the goldens as one classified diff; or a new format id if pixels outside the window are wanted (hardware or primary-page evidence, D10-VID-01, C10 stays `partial`, C101, C105) |
| D12 | CI shape: one ubuntu-24.04 job, no matrix, no cache, no artifacts, no macOS leg, job summary from the gate, run record file (Phase 4 D-41..D-45) | An Apple-only failure reaching main, a shared library, or a median hosted gate above budget after levers |
| D10 | Physical hardware measurement: OPEN, a hard stop and not performed; the 47 items of `data/expected/d10-measurements.ids` (42 before the five collision, priority, delay, extension and half-height items of Phase 8) are handed off and no claim uses the `measured-hardware` tier | Owner-approved measurement evidence (D10), ingested per `docs/input/d10-procedure.md` and `docs/stic/d10-procedure.md` |
| D11 | Owner-local run of a real EXEC and GROM image through the runner (the SCN-02 route, `docs/owner-images.md`): OPEN, a hard stop and not performed; SCN-02 is complete on documented-route terms only (the route page, a counted skipped template scenario, the owner-run helper with tested refusals, the refusal of derived audio and log output for user content, manifests labelled not redistributable); no EXEC or GROM digest is recorded, and no result, claim or tier exists | The owner runs the helper with their own images (never committed, never in CI) and records the outcome as D11 items; documented redistribution permission would be needed before any image or digest enters the repository |
| OQ8 | Snapshot persistence policy (open question 8; Phase 8 D-19, plan 08-17; Delegated decision, owner authorization 2026-11-09): the core returns bytes and nothing else, so it writes no file and chooses no name, slot, location, compression, encryption or autosave, and no machine behaviour depends on a file; where a snapshot goes is a host's policy, with no default save location; the runner has no snapshot file option in this phase (`--snapshot-out` and `--snapshot-in` are deferred and, when added, are runner-only, take an explicit path and are refused for a `content user` scenario); the container IVSN v1 is exact-build and not archival (one pair of format version and schema version per build, any other pair refused as unsupported, no migration before 1.0); `.ivsn` is rights-bearing by name | Reversal evidence: a consumer that needs archival snapshots (a migration story and a versioning policy), a default location, or battery-backed cartridge RAM; reversible by adding sections and raising the section count and the schema version together |
| OQ11 | Performance targets (open question 11; Phase 8 PRF-01; Delegated decision, owner authorization 2026-11-09): PRF-01 sets none. The benchmark tool asserts a workload's digest before it reports any figure, a figure is repeatability-only information about one build on one host and never a claim, no check compares a figure with a threshold, and Phase 8 optimized nothing; the committed baseline record is informational | Reversal evidence: a consumer states a frame-rate need (then a target, a workload that represents it and a baseline taken on an idle host) |
| REL-01 / D-29 | First release: a draft pre-release, published by the orchestrator only after read-only checks. The tag-triggered release workflow creates `v0.1.0` with `--draft --prerelease --verify-tag --latest=false`, and the orchestrator publishes the draft only after the checks P1 to P8 (green `main` at the artifact commit, hygiene, rights, version agreement, notes from the claim ledger, the history disposition, the release machinery, a read of the draft with `gh release view --json`); the tag goes on the Phase 8 merge commit (the artifact commit) and never on a records commit; a failing check is recorded as `ready, not published: blocked by P<n>`; deleting a published release is a hard stop (`.planning/AUTONOMY.md` section 1), and the draft is the cheap reversible step before it, an amendment of the draft-first detail of the section 5 design, which is untouched (Phase 8 D-29; plans 08-01, 08-02 and 08-21; Delegated decision, owner authorization 2026-11-09). **Status, 2026-11-24:** at the Phase 8 close the release had not started (the owner paused the flow, relayed by the orchestrator); the owner then resumed it, the orchestrator drove the close-out to the end of the milestone, and `v0.1.0` was published as a pre-release on the artifact commit `3fe5373` after every check P1 to P8 held. This row records the decision and is not rewritten by that outcome | Reversal evidence: the draft step finds no defect in two releases and costs more than it saves (drop the draft flag, one line of `tools/release.sh`); or a published release is ever wrong and the owner chooses a delete-and-recreate policy |
| REL-01 / D-30 | Three separate version numbers, never conflated: the GSD milestone label (planning only, never a git tag), the software version 0.1.0 (the three `IVS_API_VERSION_*` macros of `core/include/ivs/ivs.h`, equal to the CMake `ivs_VERSION` and to the installed package version) and the format versions (IVSC v1, IVSN v1 with schema version 1, the video slot header, the state digest composite version 3). The tag is strictly `vMAJOR.MINOR.PATCH` and must equal the macros: the release script and the version policy check refuse a skew, and the release trigger is the glob `v[0-9]*.[0-9]*.[0-9]*`. For 0.x a patch means no API or format change and a minor means anything else, consistent with `SameMinorVersion`; the first release is 0.1.0 because nothing was ever tagged, and the snapshot calls are additive inside 0.1 (Phase 8 D-30, D-32; plans 08-01 and 08-02; Delegated decision, owner authorization 2026-11-09) | Reversal evidence: a consumer needs a pre-release suffix or build metadata in the version, a breaking format change before 1.0 that the minor rule handles badly, or a tag is made in another form; then the policy and the check change in the same commit |
| REL-01 / D-31, D-42 | The milestone tool must not create a tag. `.planning/config.json` carries `git.create_tag: true`, which would make `gsd-complete-milestone` create, and offer to push, a milestone-style tag such as `v1.0`: that is not a 0.x software version and would match a wide release trigger. The release trigger is the strict glob and the release checks refuse a tag that is not the header version; changing that one key to false is an orchestrator-only change in a separate commit with no other file in it, and executors never stage `.planning/config.json` or `.planning/state.json` (Phase 8 D-31, D-42; `.planning/ops/RELEASE-OPS.md` item a; Delegated decision, owner authorization 2026-11-09). The key reads `true` in the working-tree copy at the Phase 8 close, so the change is still to be made. **Correction, plan 09-09 (2026-11-25), measured:** the key now reads `"create_tag": false` at `.planning/config.json:15`, set by `e0c88b4` (the records commit that closed stage 2 of REL-01, 2026-11-24) before the milestone tool was used, so the D-31 item was a **prose** fix only; the historical sentence above is kept as written (lesson 21) and the reversal evidence is the key's current value | Reversal evidence: the milestone tool gains a no-tag flag or a configurable tag name that cannot match the release glob, or the owner wants a milestone tag; then the key can stay as it is |
| REL-01 / D-33 | History disposition: six old planning commits on public `main` trip `sh tools/hygiene.sh --history` on the shape of a scratch-directory path (five commits by the token `hygiene-history-home-path` and one commit message by `hygiene-message-home-path`; the matched text carries no user, host or session content). They are **accepted without a rewrite and not cleared**: pinned by (token, short sha) pair in `data/expected/hygiene-history-pinned.ids`, a finding that is not on the list fails the release check, the baseline file `tools/check/hygiene-baseline.txt` is not moved, no rule is widened, and the readiness record prints each finding with its disposition and never says that the history check passed (Phase 8 D-33; plan 08-02 and the full scan of plan 08-21, six findings and none new; Delegated decision, owner authorization 2026-11-09). **The owner may veto this disposition and choose a rewrite**, which is an owner-only hard stop (`.planning/AUTONOMY.md` section 1) and would not purge the pull request refs that GitHub keeps | Reversal evidence: an owner veto; a finding whose matched text carries identifying content (a user name, a host, a session id); or a request to purge the objects (a GitHub Support action) |
| D14 | The runner is **not** installed in 0.2.x; the person route is the documented build from the source archive (`.planning/milestones/v0.2.0-CONTEXT.md` §3; Delegated decision, owner authorization 2026-11-09, decided 2026-11-24). Installing it is structurally blocked, not merely expensive: an installed `ivs-run` has nothing to run, because every cartridge is a build product of `ivs_pack`/`ivs_asm` and both are never shipped, and any release member with an extension in `tools/check/binary-ext.txt` is refused by `release-assets` whatever the list says | Reversal evidence: a named consumer who wants a downloadable binary **and** an images story that survives the release-asset check — concretely a runner-synthesised symbolic content name (like `zero-grom`) for the boot stub plus a project-authored cartridge the runner can make; that is the correct trigger to reopen, and it is not this milestone's |
| D15 | The replay log is an **input artifact**: ASCII, input events and ticks only, no field able to hold a content digest or path, a `content project\|user` line, not in `binary-ext.txt`, not gitignored (`.planning/milestones/v0.2.0-CONTEXT.md` §3; Delegated decision, decided 2026-11-24). Under D11 it is sufficient: an input log holds nothing the images produced, so it is not derived material, and a replay of an owner-image run still needs the images locally and produces no result, claim or tier in the repository | Reversal evidence: a consumer that needs content identity inside the format (then reuse the existing `expect-sha256` directive, not a new field), or a defect found only at the process boundary (then promote two or three in-process cases to the command line) |
| D16 | The `.bin`/`.cfg` importer lives **outside the core**; its refusals are closed append-only tool tokens pinned in `data/expected/cfg-refusals.ids`, its output is operator-side and refused inside the work tree, and it is rights-gated **per mode** (`.planning/milestones/v0.2.0-CONTEXT.md` §3; Delegated decision, decided 2026-11-24). No new `IVS_E_*` reason, no core change, no `api-effects` retarget; a mode the review did not clear appears as `cfg-bank-mode-unmapped`, not as a default | Reversal evidence: a consumer that needs import inside the installed core (then D-cart is revisited first), or a primary permissively described source that makes the description provably clean (then the importer can be un-gated per mode) |
| EV-scope | The milestone adds **zero new gate steps**: `ls tools/check/steps/*.sh \| wc -l` stays 38 and every new capability lands as ids inside an existing suite (`.planning/milestones/v0.2.0-CONTEXT.md` §4; Delegated decision, decided 2026-11-24). The stop rule is a policy stop, and a step is the expensive unit while an id is the cheap one | Reversal evidence: new ids exceed about 15 percent of an existing suite, a suite's measured per-id cost rises above the Phase 9 unit-cost table, or a defect is found only at the seam between two capabilities' cases; then a step is justified — after a hosted row, never before |
| D-46 | **The rights ledger is a second, question-shaped ledger** (v0.3.0, Delegated decision 2026-11-26): `data/rights/<slug>.json`, one file per item, `disposition` in {`cleared`, `refused`, `owner-local-only`}, a `SRC-` id or null, a "what was taken" cell and the spellings a refused item must never appear as. Enforced as ids inside `files`/`manifests`; zero new steps. The naming limb is token+scope with a `(token, path)` pinned baseline, never a global grep, because `cfg` and `ivsc` already sit in `binary-ext.txt` and `.gitignore` as refusal surfaces and removing them would delete a refusal | Reversal evidence: a question whose answer is a byte set becomes a fixture manifest instead |
| D-47 | **The flat wrap states bytes, never a format** (v0.3.0, Delegated decision 2026-11-26): `tools/flatwrap <flat> <base> <out> --word-order hi-first\|lo-first` takes a byte length, a word order and an address the operator states; nothing is auto-detected and nothing is described from another implementation. `.cfg` is refused by name. The output is derived material of rights-bearing content: never committed (`*.ivsc` is already ignored and refused), never a golden, fixture, CI-created or claim artifact, and no digest of it but on stdout | Reversal evidence: an owner shows a flat image neither word order expresses |
| D-48 | **The host is build-only with a project-authored ABI subset** (v0.3.0, Delegated decision 2026-11-26): no libretro header is vendored — the shim needs about six `retro_*` entry points, so `host/` states only the subset it implements and says *libretro-shaped*, never compatible. If an exact header is ever required, its licence text is read first and recorded as `licence_evidence {url, text_sha256, accessed}`, and the manifest's effective-`yes` rule governs it | Reversal evidence: a real frontend loads the shim, or an exact header is needed |
| D-49 | **The package stays static and eleven files** (v0.3.0, Delegated decision 2026-11-26): the build-only shared target is the only place `IVS_API` is defined; installed headers keep it empty; `binary-ext.txt` gains `so`, `dylib`, `dll`, `bundle` so a tracked shared library is refused by name; `pkg-install-files.ids` stays 11 with a selftest that the shared object is absent. The release-decision line reads: the release ships the static package and the source archive; no shared object, no host shim, no content | Reversal evidence: a decision to ship a shared core, which moves `pkg-install-files.ids` and `docs/packaging.md` in the same commit |
| D-51 | **An owner-local observation may resolve an `unknown-default-chosen` field, and the retarget is part of the change** (v0.3.0, Delegated decision 2026-11-26). The owner supplied their own EXEC, GROM and a cartridge collection and authorised a local diagnostic run, which the D11 route now executes. That run showed `cpu.interrupt_accept_clears_intff = 0` producing an interrupt storm that ends the program counter at `$FFFF` within about 1.3 frames; with the field at 1 the handler runs linearly and the EXEC populates BACKTAB. The field becomes 1, stays tagged `unknown-default-chosen` (the observation is not a hardware probe and mints no claim), and the commit that changes it carries the profile parameter digest, every snapshot literal, the boot-stub-2 interrupt expectations and the C41 note. **No digest of any owner image is recorded anywhere**, and an observation that cannot be turned into a project-authored test is recorded, not acted on | Reversal evidence: a D10 hardware probe of the interrupt-accept state (the C41 resolver), or a second real-content run in which clearing the enable makes an image behave worse than leaving it set |
| D-50 | **The claim ceiling is enforced mechanically** (v0.3.0, Delegated decision 2026-11-26): an `established` claim must be `source-expectation` resting on a `tier1-primary-doc` dependency; no other tier may stand `established`. `CL-0002` is the only claim this permits, and it is checked rather than assumed. This is the mechanical half of D-32 and it closes audit gap G-09 | Reversal evidence: D10 or D11 performed, after which behavioural claims may legitimately rise above `provisional` |
| D-32 | **The provisional ceiling is a behavioural-claim ceiling, and it is stated as one** (v0.3.0 housekeeping 2026-11-26, closing audit gap G-09's ambiguity; Delegated decision, owner authorization 2026-11-09). GUARDRAILS-v0.2 §2.8 said "a claim never rises above `provisional` while D10 and D11 are unperformed", and `tools/check/kinds/claim.cmake` does not enforce it, so every phase quoted `claims=28 provisional=27` as if it discharged the rule. The rule was written one class too wide: D10 (hardware measurement) and D11 (owner-local EXEC/GROM runs) gate claims about **what the machine does**. `CL-0002` is a `source-expectation` claim that a printed figure names the STIC part and crystal, its three fields carry `tier1-primary-doc` tags, and no run, hardware measurement or owner image is involved — so its `established` standing is correct and is **not** an exemption from the ceiling. The ceiling applies unchanged to every `original-diagnostic`, `deterministic-repeatability`, `installed-host-behavior`, `playable-guest-progress`, `public-vector` and `independent-implementation-comparison` claim, all of which rest on runs. The mechanical check that makes this distinction enforceable — an `established` claim must be `source-expectation` resting on a `tier1-primary-doc` dependency, and no other tier may stand `established` — is the first row of the next gate-hardening pass, priced as gate content, not smuggled in as a housekeeping edit | Reversal evidence: an owner-approved hardware measurement (D10) or a performed D11 run, after which behavioural claims may legitimately rise above `provisional`; or a `source-expectation` claim shown to rest on a page the project never read |

| D-52 | **The inspection surface wraps existing seams; the core does not grow a sink** (v0.4.0, Delegated decision 2026-11-26). The trace reads through the side-effect-free `ivs_machine_peek` path and the per-unit access trace the core already has, whose own contract states the machine state, the log and the samples do not depend on it. The tool is a build-only executable shaped like `tools/flatwrap`: its own target under the existing presets, no install rule, never installed, outside the eleven-path prefix, its source shipped in the source archive. **No new core function, no new sink, no file I/O in the core, no new installed file** — which is what keeps the phase off the retarget table entirely. If an exact ABI is ever needed by a host, that is a separate decision with its licence text read first | Reversal evidence: a consumer needs the trace in-process inside the core (then it is a core feature with a digest and an API row, priced as such); or `c-build` cannot build the tool under both existing presets without a third configuration |
| D-53 | **Trace and disassembly output is an operator-local rights-bearing artifact** (v0.4.0, Delegated decision 2026-11-26). One question-shaped row, `data/rights/inspection-output.json`, `disposition: owner-local-only`, `source: null`, `taken: "nothing"`, tokens `trace-file`, `disassembly-dump`, `inspection-dump`. The tool refuses an output path inside the work tree except under the ignored `refs/` (token `inspect-output-tree`), refuses an existing file, and refuses any extension but `ivst`; `ivst` joins `.gitignore` and `binary-ext.txt` in the same commit and the claim-artifact predicate refuses it. **No trace or disassembly is ever committed, whatever its content** — project-authored or operator. The naming limb widens by one exact page (`docs/inspection.md`) and by zero tokens; `rights-pinned.ids` stays at four pairs | Reversal evidence: a text-integrity need for a committed `.ivst` moves the rule to a dedicated path refusal with its own control; or a page that must spell a rights token becomes a priced pin |
| D-54 | **A display-path default is decided by discrimination, never by fit** (v0.4.0, Delegated decision 2026-11-26). A default may change only when an authored guest's observation moves under that field **and under no other**, at the default of the remaining three, across the 16-cell sweep of the four rival fields; pairwise-distinct traces alone prove nothing, because different guests differ trivially. A flip that merely makes a frame appear is a probe result, not a decision. If no rule discriminates, the milestone exits "default unchanged, observation appended, rivals named" — a success, not a failure. A decided value is pinned by two ids, one per setting, each building the alternate parameter row explicitly, and the field stays tagged `unknown-default-chosen` because the observation is not a hardware probe (D-51) | Reversal evidence: a D10 hardware probe (the D10-VID-08 resolver) that settles the rule directly; or a discriminating instrument that turns out to perturb the run it observes, which would make every trace result inadmissible |
| D-55 | **Cost is priced locally and monitored hosted** (v0.4.0, Delegated decision 2026-11-26). The hosted last-five `cpu_s` window spans 221 cpu-s, 60 percent of its own median, so a phase's 1 to 3 cpu-s addition is at most 1.4 percent of the span: **the hosted median cannot price a phase.** A phase is priced from an alternated local measurement (before and after, times 1.675 for the hosted scale) against the allowance recomputed from `.planning/ci-runs.tsv`, and the hosted row is recorded to monitor, not to decide. `r` stays retired as a decision input; the standing figures are `cpu_s` and the measured per-step profile. The allowance for v0.4.0 is 21 hosted cpu-s and the milestone prices 4.72 | Reversal evidence: a hosted runner whose `build_s` is stable across a milestone (then `r` becomes a usable normaliser again), or a local-to-hosted scale factor measured to differ from 1.675 by more than 25 percent on three consecutive rows |
| D-56 | **The count-gate contract is a planner obligation with a mechanism** (v0.4.0, Delegated decision 2026-11-26). Every count gate names the file it counts; every baseline names the plan's own start commit sha and is measured there; no verify block decides an outcome by a pipeline tail. v0.3.0's nine recorded plan defects were all this one class — an automated gate a correct implementation cannot satisfy — and three checker passes per phase did not catch them, so the rule becomes a numbered lesson (`PLAN-LESSONS` 32) with a `mutant` row over an existing selftest as its mechanism rather than a paragraph in a retrospective | Reversal evidence: two consecutive phases whose plans produce no gate-satisfiability defect without the mechanism (then the mechanism is retired by measurement, not by preference) |
| D-57 | **The display path's three unmovable settings become parameters whose value 1 is today's bytes** (v0.4.0, Delegated decision 2026-11-27, plan 19-01; W1 chain). `stic.display_latch_cleared_each_frame` joins the profile (value 1: the latch is cleared at every frame start; the alternate 0 is the persist rule), `stic.access_gating_when_off` starts producing a member of the same name (1 = the accepted `apply` policy), and the `$0020` READ row of `stic.access_effects` becomes reachable through an exact-address READ match that keeps the register-index match for `stic.mode_select_addrs` (C84). Each branch's value 1 reproduces the bytes of the commit before the change, which is why no golden, claim, rule statement or C id moved; the parameter digest and all five snapshot literals of `data/expected/ivsn-literals.ids` were retargeted in the same commit, and the old digest was reproduced from the start commit's profile before the new one was accepted. The field stays `unknown-default-chosen`: an observation is not a hardware probe (D-51). This row pays W1's field-addition half; a decided value would pay the value-decision half in plan 19-03's commit | Reversal evidence: the D10-VID-08 hardware probe, or a second discriminating run, settles the sustain rule directly; or a branch whose value 1 turns out not to reproduce the previous bytes, which is a defect to revert rather than a decision to keep |

| D-58 | **The cost allowance is a standing constant, and its `r`-headroom derivation is retired** (v0.5.0, Delegated decision 2026-11-27). The allowance is **21 hosted cpu-s**, hard ceiling **5.6**, carried forward as recorded policy. Its original derivation (`0.47 r` of headroom × `build_s` 46) is void because `r` is retired (D-55, `PLAN-LESSONS` 29) and no `cpu_s` stop line exists from which to re-derive it; a fraction chosen to reproduce 21 would be a fitted constant. Consistency, not derivation: 21 is 5.74 / 3.67 / 5.41 percent of the v0.3.0, v0.4.0-opening and HEAD medians while median `r` moved from 7.7 to 10.7. **No `cpu_s` stop line is named.** | Reversal evidence: the owner names a `cpu_s` stop line (then the constant becomes a derivation and `v0.5.0-scoping-2-gate-cost.md` §2 is superseded); or a hosted runner whose `build_s` is stable across a milestone (then `r` returns as a normaliser) |
| D-59 | **The source search is a closed, rights-first ledger with a final negative** (v0.5.0, Delegated decision 2026-11-27). One candidate list frozen at the form commit (`data/expected/source-candidates.ids`), one disposition per candidate in a closed vocabulary, one `data/rights/` row per document class committed **before** the first page is opened, one pre-registered extraction form per question, a blind second read, and an append-only ledger. When the list is exhausted the negative is **final**: further searching is a re-ask, and a later finder appends a candidate and re-opens a field rather than re-running the search. A wiki, an emulator tree or another implementation is never a deciding source. | Reversal evidence: a named candidate class the closed list did not name, or a document whose pages print the rule and whose rights review clears it |
| D-60 | **A display-path field may take a document's tier, and only on a hashed tier 1–3 source** (v0.5.0, Delegated decision 2026-11-27). A `tier1-primary-doc` or `tier3-service-hw` tag moves only when the source is `capture: hashed` with a `sha256`, the paraphrase is committed with a `SRC-` id and a pdf page, and a blind second read agrees. This **supersedes `GUARDRAILS-v0.4` W1's last two clauses for the display-path fields only**: the field does not stay `unknown-default-chosen` and at most one `source-expectation` claim may cite it, its standing computed by D-50 from the dependency tier. The rest of W1's retarget chain is unchanged and paid in full in one commit. | Reversal evidence: the D10-VID-08 hardware probe contradicts the document (then the tag returns to `unknown-default-chosen` with an appended note); or the deciding source turns out to be `reference-only` (then the tag may not move at all) |
| D-61 | **The claims invariant is conditional on the exit** (v0.5.0, Delegated decision 2026-11-27). `claims ∈ {29,30}` and `provisional ∈ {28,29}`, with every phase record stating which exit the tree is in (`exit B — the list is closed, nothing was decided` or `exit A — <sha> decided <field> from <SRC-id>`), and the `claims` step refusing a count that does not match the declared exit. v0.4.0's unconditional `claims=29` would make this milestone's own success a gate failure — the G-01 shape. | Reversal evidence: a milestone that mints no claim and can say so unconditionally (then the pair returns to a single number); or an exit that mints more than one claim (then the set widens with a new row) |
| D-62 | **The present limb is a build-only operator-local host, not a D-31 reversal** (v0.5.0, Delegated decision 2026-11-27). `ivs-present` under `tools/present/` links no runner code (the built artifact imports no `ivs_runner_*` symbol), takes no scenario grammar, writes at most two operator-named files, and refuses any output whose physical parent is inside the work tree except under the ignored `refs/`, an existing path, and any extension but `.ppm` and `.wav`. The Phase 7 `D-31` / `T-07-29` refusals in `runner/main.c` and `runner/exec.c` stay **byte-identical** and `git diff -- runner/` is empty across the phase; its output is a rights-bearing operator-local artifact (`presented-owner-art`), never a golden, fixture, CI artifact or claim artifact. **D-31's reversal remains an owner decision.** | Reversal evidence: the limb cannot be built without linking `ivs_runner_lib` (then it is dropped, not shipped — relaxing the library guard is a rights regression); or an operator needs input driving (then a separate row and a separate cost) |
| D-63 | **The clean-state check sees special paths by name, never by a directory walk** (v0.5.0, Delegated decision 2026-11-27). `fifo.in` and `fifo.out` are named pipes at the repository root that `git status --porcelain`, `git ls-files --others --exclude-standard` and `git check-ignore` all fail to report, and a recursive reader over the root blocks forever (`grep -r` returns 124); `two.bin` is hidden by `*.bin`. The limb counts named paths from an ids file, refuses any non-regular, non-directory entry at the root, prints the path, and uses a bounded read. `*.bin` stays in `.gitignore` — removing it to make `two.bin` visible would delete a rights refusal. | Reversal evidence: a special path class the named list does not cover; or a bounded directory walk proven safe on a tree containing a FIFO |
| D-64 | **The ledger stores two axes, and W11.3's seven-word vocabulary is superseded for that field by an appended line** (v0.5.0, Delegated decision 2026-11-27, plan 21-01; supersession recorded, not edited). `GUARDRAILS-v0.5` W11.3 defines one closed disposition vocabulary of seven words (`not-held`, `held-unread`, `read-partial`, `read-decides`, `refused-tier`, `refused-project-own`, `refused-rights`) and none of them can produce the number Phase 22's entry gate reads, so `admissibility` (five values) and `read_disposition` (three values) are the **stored** fields and `admissible = count(admissibility == admissible)` is arithmetic over `data/sources/candidates.json` and from no other store. Conflating the two axes is what the rights ledger forbids, and one source of truth beats a drift check, so the two shapes are not both stored. W11.3's seven words survive as the **mapping table** in `docs/stic/source-ledger.md` (21-02) that says which pair of axis values each old word denotes, so no committed case citing an old word is silently re-pointed; W11.3 is superseded by an appended line and never by an edit. Owner authorization: delegated under `.planning/AUTONOMY.md` section 1 (self-unblocking, adopt the researched recommendation). | Reversal evidence: a printed `admissible` count that no stored axis can produce, or a case that must cite an old word and cannot |
| D-65 | **The extraction forms carry a frozen machine-readable block, and the candidate row gains no eighth key** (v0.5.0, Delegated decision 2026-11-27, plan 21-03). `ORACLE-01` requires a candidate submitted as `prints-rule` while its committed page reading says `no` to be refused, and `docs/stic/reference-notes.md`'s verdict block is the only committed page reading — so `docs/stic/source-forms.md` carries one line per form in a fixed grammar (`<candidate-slug>: <question-key> basis=<unread|prints-rule|prints-part|prints-other-part|not-printed>`), extracted with the tree's `sed -n '/^## …/,/^## …/p'` idiom, and the refusal joins it to the extracted verdict by question key. The alternative — an eighth key on the candidate row — was rejected because the row's seven keys are frozen, the row shape is a W9 surface, and one source of truth beats a drift check. | Reversal evidence: a question that needs two bases at once (then the grammar widens with an appended form line, never an edited one); or a form whose key has no committed verdict (then the join reports `verdict-corpus-missing` and the form is not judged) |
| D-66 | **K1 fired, and the milestone's negative is bounded rather than the phase withheld** (v0.5.0, Delegated decision 2026-11-27, plan 21-03). The six-class vocabulary was named before the search. Five classes yielded a candidate after 28 recorded queries across two programmatic identity endpoints, 18 of them aimed at this one class; `trade-press-teardown` yielded none, so K1's clause fired (`classes-covered=5/6`) and its consequence binds: **the milestone must not report an unbounded negative.** The list is closed at nine candidates, the vocabulary stays at six, no row is fabricated, and `ORACLE-01` is accepted on its own text — every candidate carries a disposition and a rights row committed before any read, every question carries a pre-registered form, the second read is registered as a mechanism, the six committed `no` verdicts are the must-fail corpus, and the gate prints `sources-candidates=9 admissible=2` from the ledger file. What is **not** delivered is universal per-class coverage, and Phase 22's Exit B wording must be bounded to the five populated classes and must name `trade-press-teardown` as a class with no candidate. This corrects the stricter condition this phase's plan imposed on its own flip; the frozen records make K1 a constraint on the claim, not a bar on the phase. | Reversal evidence: a later finder who names a trade-press teardown appends a candidate row, a registry row and a rights row in one commit and re-runs `classes-covered`; nothing is edited in place. Or an owner reading that K1 forbids the flip (then `ORACLE-01` returns to `Pending` with this row's reason recorded) |
| D-67 | **A variant profile lives only in a build-tree scratch root, and the core gains no params seam** (v0.6.0, Delegated decision 2026-11-28). The variant-profile probe copies `data/profiles/*.json` into a scratch root under `build/` or `/tmp`, writes one variant per requested field change, and runs the four profile-table generators against it; the gate regenerates **exactly one** canary variant in the dev preset. **No profile file enters `data/profiles/`** (`profile-duplicate-id` against the duplicate-free 155-id pin refuses one), and **no params-injection seam** is added to `ivs_create_options` — that is an ABI addition with a digest and an `api-effects` consequence, and a different milestone with its own decision row (R9). The generators accepted both probe mutations with no range objection, so acceptance is not liveness; `live=<n>` counts mutations found in the generated table | Reversal evidence: a variant that must be committed to be reproducible (then it is a W9 surface with its own decision and its own rights row); or a consumer that needs alternate params in-process (then it is a core feature priced as an ABI change); or a second canary variant measured inside the 5.6 ceiling |
| D-68 | **The applicability and discharge vocabularies are closed at three words each** (v0.6.0, Delegated decision 2026-11-28). Applicability is `generator-read`, `generator-unread`, `core-read`; discharge is `gate`, `review`, `none`. A cell whose evidence is absent reads `not-applicable: <reason>` from the first, a blank is a refusal and never agreement, and `none` is a legal, recorded discharge that names its debt row and its reversal condition. `denotation=3/3` pins word→meaning pairs, so a vocabulary that lost a word fails rather than shrinking quietly; a fourth word is refused; a `gate` row with no registered mechanism, a `review` row whose pointer resolves to nothing and a `none` row with no reversal condition are each refused by their own token. **One spelling**, stored as the short form; no plan writes the long form. `not-applicable` is not an invention — 53 of the 74 CP-1610 rows already carry it — it becomes a contract | Reversal evidence: a rule that needs a fourth discharge mode (then it is an appended vocabulary line with its own commit, never an edit); or a row whose evidence is absent for a reason the three words cannot express without losing a distinction |
| D-69 | **A prediction is committed before its measurement, and a difference is an appended deviation** (v0.6.0, Delegated decision 2026-11-28). One prediction row per measurable field is committed and sha256-pinned in `data/expected/profile-predictions.ids` **before** any variant runs and proved an ancestor of the first measurement commit with `git merge-base --is-ancestor`. A measurement that differs is an appended deviation with its own commit, never an edit of the frozen prediction (lesson 21). The falsifier is a **count legal in both directions**: a stand-in pair must show it reporting `differ=0` and `differ=1`, and a check that can only report zero is refused at plan review (lesson 20). A measurable field with no credible prediction is re-classed `deferred` **before** the freeze, never fitted after it | Reversal evidence: a prediction that cannot be written before its run (then the field is deferred before the freeze); or an ancestry check the gate cannot make (then the freeze is review-discharged and the record says so) |
| D-70 | **v0.6.0 mints no claim, and the pair carries its condition** (v0.6.0, Delegated decision 2026-11-28). `claims=29` and `provisional=28` are printed with their condition on the same line (`GUARDRAILS-v0.6` W14′): no tag moves, no source is read, no handoff resolves. Every artifact this milestone produces has evidence tier `none` — a ledger row is a classification, a prediction is a pre-registration, a measurement row is an observation of this tree against itself. The three acts that could move the pair are named as stops, `measured-hardware` is unreachable (`claim-measured-without-d10`), and the `claims-exit.ids` mechanism stays parked by name rather than built (M-08) | Reversal evidence: a ledger row shown to be evidence for a behavioural claim (then it is a new decision with a D-50 computation, not a phase outcome); or a handoff that resolves |
| D-71 | **W1's hand-written retarget search is retired only by a measured lookup** (v0.6.0, Delegated decision 2026-11-28). The per-field retarget reasoning is a search — 426 named artefacts per field decision over 48 fields — and it cannot be re-run. It is replaced by a generated lookup whose 48 rows are printed from the file the lookup reads (`lookup-rows=48`), and **only then** does W1 stop binding as written. A row with no measured dependents reads `none-measured`, never a blank. Until the lookup lands, W1 binds exactly as written and the close says so in one sentence (C7) | Reversal evidence: the lookup does not land (then W1 binds unchanged and the close records it); or a field whose dependents a single row cannot hold (then the row grows by a W9-shaped append with its own commit) |
| D-72 | **v0.6.0 writes no rights row, opens no source page, and records no owner-image identity** (v0.6.0, Delegated decision 2026-11-28). The milestone's artifacts are project-authored text and generated tables; no third-party-derived byte class exists in it, so `data/rights/` gains no row and reuses none. Every witness is a project-authored probe or a committed `redistributable: yes` fixture. **No owner-image byte, digest, name, size or frame** appears in any ledger, prediction, test, golden, record or commit message; the kind's two scoped refusals (`profile-dependents-digest`, `profile-dependents-owner-observable`) are committed as an ancestor of the first ledger row. This is W12 and D-51 applied to a measurement milestone, not a relaxation of either | Reversal evidence: a witness shown to need an owner image (then it is a D11 owner act with its own rights row, not a phase); or a legitimate 64-hex value the digest refusal cannot distinguish from an owner digest (then the refusal is scoped by column with a recorded reason) |
| D-73 | **Phase 28 is dropped at the opening by arithmetic** (v0.6.0, Delegated decision 2026-11-28). The per-family sweep is priced at 1.05 hosted cpu-s, which puts the milestone at 6.12 — 109.3 percent of the 5.6 hard ceiling — while the milestone without it is 5.07 (90.5 percent). The ceiling binds before the 21 allowance does. Dropping it costs the separability claim and nothing else: the lookup is keyed on per-field measurements, so a later change to two fields in one family must re-measure both. `TOOL-14` is `Deferred` with its reversal condition, never `Complete` and never silently lost | Reversal evidence: the measured charge at Phase 27's close is ≤ 4.55 hosted cpu-s, leaving ≥ 1.05 of headroom under 5.6 — the phase is then restored by an appended roadmap note, never by editing the frozen record |
| D-74 | **Three records-debt rows are owed now; the other 31 keep their owners** (v0.6.0, Delegated decision 2026-11-28). F-12 (the unbounded `data/rights/*.json` read) is a mechanism and lands in Phase 25; `M-04`'s restated skip reason and `STATE.md`'s stale cost window are records and land in the opening commit. The remaining mechanism and hygiene rows stay in `STATE.md`'s Deferred Items table with the milestone that will look at them and the reason this one does not. **A milestone is not the backlog** — evidence and record debt alone mints nothing and needs a question, not a list | Reversal evidence: a carried row is shown to make a v0.6.0 check pass vacuously (then it is a mechanism, not hygiene, and it moves into a phase); or a carried row's subject is touched by a v0.6.0 phase and would be left inconsistent |
| D-75 | **The v0.6.0 canary is not run in the gate; the debt row is taken and the mechanism is kept** (v0.6.0, Delegated decision 2026-11-30, after plan 27-01's measurement). The canary measured **4.12 hosted cpu-s** end to end (2.46 local × 1.675, three alternated pairs at `f8393a20`, release delta zero) against the **1.94** of room the 5.6 hard ceiling leaves, so the milestone would stand at 7.78 — 139 percent of the ceiling. C6's pre-committed outcome is taken: `canary: not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining`, never a pass. The lever order is exhausted for a measured reason, not an assumed one: L1's literal "one generator" clause cannot be taken, because the probe creates the machine by variant id and the variant must therefore be present in the **memmap** registry, so `IvsMemmapTable` (0.45) and the mutated family's own table (1.04) are two generators before any compile — 2.50 hosted, already over the 1.94 of room. Repricing the ceiling to fit a check is what W20.1 ("refused at review, not repriced") and C6 forbid. The probe, `cmake/IvsProfileVariant.cmake`, the committed name→read mapping and the two in-step cases remain; the target moves out of the default dev build (`EXCLUDE_FROM_ALL`), the census builds and runs it on demand as a throwaway local act, and the gate prints the declared state with the reason. Measured arithmetic this leaves: Phase 27 = 0.93 + 0.13 = 1.06, milestone = 2.590 + 1.06 + 0.14 = **3.79** hosted against 5.6 (1.81 of room), which also meets C5's ≤ 4.55 condition for restoring Phase 28 — a separate close decision, not this row. I14's honest half gets stronger, not weaker: a later generator, value or range change can make a committed measurement row false and the gate will not notice | Reversal evidence: a measured canary whose build delta is ≤ 1.94 hosted (a cheaper registry path, a generator fast enough that two fit, or a canary that does not need the memmap registry), or an owner decision to raise the 5.6 ceiling; either re-opens this row by an appended note and never edits the frozen text |
| D-76 | **Phase 28's restoration condition is met by measurement, and Phase 28 is restored into the NEXT milestone — not into this one** (v0.6.0, Delegated decision 2026-11-30, at the close, plan 29-03). C5/D-73 restore the phase when the measured charge at Phase 27's close is **≤ 4.55 hosted cpu-s**, and that charge is measured at **1.06** (`0.93 + 0.13`, `.planning/STATE.md` §"Phase-boundary cost checkpoints", Phase 27: the frozen non-canary part plus 27-02's declared-not-run limb, with 27-03's census a throwaway local act charged `0.00`), so **the condition holds** and the phase is not left dropped for want of a measurement. Restoring it *inside* the frozen v0.6.0 scope would breach the milestone's frozen shape and its cost line, and D-73's own wording is that the phase is "then restored by an appended roadmap note, never by editing the frozen record" — so the restoration is **an appended note in `.planning/ROADMAP.md`**, naming Phase 28 as the **first phase of the next milestone**, and the frozen Phase 28 row keeps its `Dropped at the opening (D-73)` text word for word. Consequence, stated so nothing is inferred: `TOOL-14` stays **`Deferred`** until that phase runs, it is **never** marked `Complete` at this close, and its reversal condition is kept verbatim with one appended line pointing here. The milestone's charge after the recompute is `2.590 + 1.06 + 0.14 = 3.79` hosted of the 5.6 ceiling (1.81 of room), so the restoration adds no cost to v0.6.0: the 1.05 Phase 28 was priced at is charged to the milestone that runs it | Reversal evidence: a later measurement that puts the charge at Phase 27's close **above 4.55** hosted cpu-s (which would un-meet C5's condition and return the phase to `Dropped`), or an owner decision to re-open v0.6.0's frozen scope and run the sweep inside it; either re-opens this row by an appended note and never edits the frozen text |

| D-77 | **v0.7.0 is the conforming core, not a second adapter** (v0.7.0, Delegated decision 2026-11-30, opening). `D-13` already gates a LibFuturo adapter on "a real consumer exists" and none does, so the milestone builds the libretro-shaped surface once and answers the owner's conditional with a **bounded read** (Phase 33, droppable by C8) rather than a shrug. The read costs one `SRC-` id, one rights row and one decision line, and it happens **before** any use (W12.1) | Reversal evidence: the read finds a public interface that is **not** libretro-shaped and a consumer that exists (then the second adapter is a milestone of its own, priced separately); or the owner names a consumer |
| D-78 | **The content envelope: the cartridge is the content, EXEC and GROM come from the frontend's system directory, nothing is embedded** (v0.7.0, Delegated decision 2026-11-30, opening). Every absence is refused by name. `supports_no_game = "false"`, because the core refuses a zero-length cartridge (`core/src/content/ivsc.c:84`) and embedding one is D-72's shape; the distributable path is a **project-authored content triple**, not a no-content path. The module and the `.info` stay build-only and non-members (D-35/D-48/D-49; `prefix-files=11` unmoved) | Reversal evidence: a project-authored cartridge that loads with no embedded third-party byte (then `supports_no_game` flips with its own commit and stand-in, C9); or the owner supplies a distributable system image (a rights decision, not a phase) |
| D-79 | **The frontend decision: the second adapter is deferred on `D-13`'s own condition, because the read found a C source API and not a frontend-facing module** (v0.7.0, Delegated decision 2026-12-01, Phase 33, from plan 33-01's bounded read). `frontend-decision=second-adapter-deferred:D13`. The bounded read `D-77` buys was performed under the rights row `libfuturo-interface` and the registry id `SRC-libfuturo-interface`, both committed before the first page of the source was opened (W12.1), and it returned `read-outcome: not-libretro-shaped`: the published interface is an experimental C source API whose description states in terms that no stable binary or plugin ABI is promised, whereas a frontend-facing module is a single object loaded at run time by a third-party frontend, its stem matching a metadata file beside it and its exports being that frontend's fixed entry set. **The reason this is a deferral and not a preference is `D-13`'s own condition** — an adapter is gated on a real consumer existing, and **a read is not a consumer** — so no adapter is built, no adapter is priced, and no second frontend lane is opened in this milestone (`R17`). Nothing else follows from the read: it is a fact about an interface's shape, read from its description, and it is not a statement about any frontend's behaviour, about any machine, or about this project's own module, which is unchanged and remains Phase 32's. The licence was named in the read note (Apache License, Version 2.0) and no licence text, source excerpt, constant table or vendored byte crossed from that project into this one, which is what the rights row's `taken: nothing` records. The milestone's exit token and this row are the same token with one spelling | Reversal evidence: a consumer exists and is named by the owner, which is `D-13`'s condition and the only thing that re-opens the second adapter; or a public description of a run-time-loadable frontend module appearing in that project, which would make `served-by-the-conforming-core` the available answer; or a real frontend that accepts and refuses this project's own module in a way this project can observe. Any of the three re-opens this row by an appended note and never edits the frozen text |
| D-80 | **The release version is `0.6.0`, and the milestone label is not its input** (2026-12-02, delegated decision at the release). `v0.6.0` is published on `4525884d`, carrying two milestones - v0.6.0 "Every Unknown Measured" and v0.7.0 - because neither was released on its own and `0.5.0` is the last **published** version. D-30 already said the planning label and the software version are two numbers; this is the first release where conflating them was tempting, and the tempting answer (`0.7.0`, to match the milestone that shipped it) would have made the software series a function of the planning label and left a permanent hole where a `0.6.0` artifact belongs. **The rule this row adds:** the next version is derived from the last published one, never from the milestone label, and a milestone that ships no release leaves no version behind. The bump touches six files and the gate refuses a skew in two of them by name (`libretro-info-version` for the tracked `.info`'s `display_version`, and `pkg-consumer-configure` for the installed consumer's `SameMinorVersion` request) | Reversal evidence: a published artifact whose version must match its milestone label for a consumer's benefit, named by that consumer; or an owner decision that the series should track milestones, which would need every future milestone to release or to record the skipped version by name |
| D-81 | **v0.8.0's goal is "commercial content boots and draws", and the acceptance oracle is a state figure plus a colour count, never a compatibility label** (v0.8.0, Delegated decision 2026-12-02, opening). `BOOT-02` exits on `stic.regs20-display=1`; `BOOT-04` on `frame=<n> distinct-colours=<m>` with `m>1` from the runner's own PPM. A cartridge reaching both is **not** playable and no record may say it is: input, progression, audio and playability are a different milestone with a different oracle. The reason for two separate figures rather than one is the project's own method — a machine state and a picture are not the same observation, and a phase that passes with a black-but-enabled screen must be able to say so | Reversal evidence: a milestone that can measure playability end to end (input reaching the machine, progression past a title screen, audio reaching the PSG) with its own oracle; or an owner instruction to state a compatibility label, which would need a claim tier that does not exist yet |
| D-82 | **The Executive ROM's control transfer is fixed as a CPU defect, never worked around in the adapter or by patching the image** (v0.8.0, Delegated decision 2026-12-02, opening, from the spike's own finding). The spike recorded the exact failure: the EXEC computes the cartridge entry `$5054` into `R3`, holds a return address `$1F7C` in `R5`, and transfers to `$02D3` — the *value* of the word at `$1F7B` in its own instruction stream, which is system RAM. The phase's deliverable is a `cp1610` vector that reproduces that sequence in isolation and **fails before the fix**, plus the measured answer to whether the defect is the jump's decode or an earlier register corruption. No adapter shim, no image patch, no "skip the boot", because each of those would make the picture appear while leaving the machine wrong, which is the opposite of this project's method | Reversal evidence: the sequence decodes correctly in isolation and the register is corrupted earlier — which the phase then records as its own finding (A18) and follows rather than widening the patch; or a defect that cannot be reproduced in isolation at all, which the phase records with its evidence |
| D-83 | **The operator's images stay in the ignored `refs/` tree and the gate never reads them** (v0.8.0, Delegated decision 2026-12-02, opening). The gate's oracle for a boot or a picture is a **committed synthetic program** that reproduces the contract (W30); the run on the operator's own EXEC, GROM and cartridge is an orchestrator act whose figures are printed and whose procedure is the handoff row `H31-1`. A cartridge may be **named by title** in a record, because a reader needs to know which one was tried; nothing else about it may be written down — no byte, no digest, no path inside the tree, no fixture, no golden, no case name. The redacted smoke record and Phase 38 rights disposition document this boundary | Reversal evidence: an owner decision to commit a redistributable image with documented permission — a rights decision, not a phase; or a frontend-provided system image whose licence permits redistribution, which would still need its own rights row before any byte |
| D-84 | **The raw-cartridge reader is build-only and droppable** (v0.8.0, Delegated decision 2026-12-02, opening). Phase 35 exists to remove the owner's setup friction — a throwaway Python wrapper was needed to put an operator's cartridge into the project's container — and not to become a format surface: no `.cfg`, no bank switching, no Intellicart/CC3/JLP/LTO, no persistence, nothing installed or shipped, an absence case in `release-assets` proving it is not an archive member, and its rights row landed **before** its first line (W12.1, R19). It is droppable by `C11` if the cost line says so, because the boot contract can be found with the wrapper if it must be | Reversal evidence: a milestone that takes content formats seriously (FMT-02/FMT-03), which needs its own rights review per format and reverses OQ8; or an owner instruction that the reader become a shipped capability, which would move the eleven-file prefix |
| D-85 | **This milestone mints at most one `provisional` claim, and only if `BOOT-04` passes** (v0.8.0, Delegated decision 2026-12-02, opening). Its wording is the project's only allowed form for this tier — boots and draws a picture for the operator's own cartridge on the operator's own images, for the named profile — with the condition on the same line (W14′). `claims=29` and `provisional=28` are the starting figures and are printed with their condition. Nothing reaches `measured-hardware`, which needs a physical measurement this project has not made (D10), and `CL-0002` remains the only `established` claim. If `BOOT-04` fails, the milestone mints nothing and says so | Reversal evidence: a physical measurement (D10) or a second independent oracle, either of which would let a row rise above `provisional`; or `BOOT-04` passing for a cartridge the project itself authors, which would be a different row under `CL-0023`'s existing wording |
| D-86 | **The per-milestone hosted-cost budget and its ceremony are retired** (2026-12-02, owner decision, in the owner's own words: "i dont know what u mean bu these cost is this like CPU or something i dont get it dont want to be pestere by something that is not providing value ceremony i dont care about"). The figure was hosted CI CPU-seconds - how much compute GitHub burns running this project's gate for a milestone - and for three milestones it carried a `5.6 hard ceiling`, a `21 cpu-s allowance`, three checkpoint words and a standing `reprice` decision, none of which produced a decision the owner wanted. **What survives:** `tools/ci-record.sh` appends one row per hosted run to `.planning/ci-runs.tsv` (free, tool-written, the only record of gate duration), and a run whose `total_s` exceeds 300 s gets one review. **What is gone:** the ceiling, the allowance, the checkpoint words, the pre-committed lever order, the per-phase cost line, and any owner decision about re-pricing. `D-58`'s ceiling is retired by this row. Historical entries that cite it stay as written, because archives are append-only | Reversal evidence: the gate's wall time regressing in a way the 300 s alarm catches repeatedly, which would justify one named performance rule with a number in it; or an owner instruction to track hosted spend again, which would need a figure the owner actually reads |

| D-87 | **Phase 35 is required, not droppable** (v0.8.0, delegated and auto-selected 2026-12-02). D-86 retired the cost line that D-84 named as the only drop condition; C11 is a discrepancy identifier, not a droppable-phase rule. The build-only reader removes the throwaway conversion step used by the operator route for BOOT-02 and BOOT-04, so keeping it makes those runs repeatable without widening format or packaging scope. This supersedes only D-84's droppable clause; the rights-first row, build-only boundary, and non-member status remain. See `.planning/milestones/v0.8.0-SCOPE-AMENDMENT.md` | Reversal evidence: the rights-first review refuses the operator format, or evidence shows the reader no longer removes setup friction from the operator route; any refusal is recorded before implementation and does not relax W12.1/R19 |
| D-88 | The owner approved the narrow Phase 36 graphics-memory compatibility update on 2026-12-02. The authority and verification bounds are recorded in `.planning/milestones/v0.8.0-SCOPE-AMENDMENT.md`. | Revisit on a contradictory controlled reproduction or primary hardware evidence. |

| D-89 | **v0.9.0 is “The Playability Feedback Loop”: one bounded black-frame isolation, one original objective fixture, and an independent-comparison feasibility/reconciliation.** No compatibility claim or hardware qualification is minted. This scope follows the open playability seed and the milestone ritual; delegated under owner authorization 2026-11-09. | A controlled result shows the symptom lies outside the observed machine/host path, or evidence demonstrates this scope cannot produce its stated evidence; record a scoped amendment and its evidence before widening. |
| D-90 | **The required sequence is Phase 39 isolate, Phase 40 objective fixture, Phase 41 compare and close.** All phases are required; an infeasible comparator is a named outcome and does not permit skipping reconciliation. | Evidence before planning proves a phase unnecessary or unable to produce its stated evidence; amend the frozen scope before affected work. |
| D-91 | **IVSS is the sole committed logical-input schedule; IVSL remains operator-produced.** No duplicate schedule or committed `.ivsl` is added. Delegated selection under owner authorization 2026-11-09. | IVSS cannot express a needed event and no build-only translator preserves its meaning; an amendment must replace the IVSL rule explicitly and include a must-fail control. |
| D-92 | **MAME is the first independent-emulator feasibility candidate; comparison remains local and exploratory.** Pin version, model, firmware role, cartridge mapping, input timing, observation points and tolerances before use. If no rights-clean repeatable setup exists, record the failed boundary without a gate or claim. | A bounded probe shows another candidate is more independent/reproducible, or the MAME path requires restricted firmware or unstable host behavior; revise candidate choice before Phase 41 planning. |
| D-93 | **Select v0.10.0 “Visible Objects, Measurable Playability.”** The milestone first reconciles fixture source-release permission and then retains a project-authored dynamic MOB/collision objective only if the entry probe proves a distinct cross-layer failure class. The owner selected the dormant playability seed to carry forward at the v0.9.0 close. Delegated under owner authorization 2026-11-09. | A rights review contradicts the existing project-authorship attestations, or the entry probe shows the proposed objective is redundant; revise the affected scope before planning it. |
| D-94 | **Keep the complete tracked-file source archive and require explicit fixture release permission before the next release.** Correct the seven author-attested MIT fixture manifests that omit `release`, and make the existing manifest check refuse an included committed fixture output without effective redistributability and `allowed_use.release`. This records a project-contract mismatch, not an established legal violation; it does not rewrite v0.7.1. Delegated under owner authorization 2026-11-09. | Evidence that a tracked fixture is third-party, intentionally withheld, or not covered by its author attestation changes the rights posture; stop that material's release and revisit the archive policy before publication. |
| D-95 | **Phase 43 is droppable before phase planning.** Keep the moving-object phase only when a bounded project-authored probe demonstrates that a collision-to-guest-progress failure passes existing low-level MOB/collision and Beacon Catch checks but fails the proposed same-judge objective while input and visible motion remain live. | If this differential does not reproduce, omit Phase 43 and its requirement; do not add a redundant fixture or machinery. |
| D-96 | **Select v0.11.0 “Independent Playability Reference,” jzIntv first and MAME conditional; Phase 44 proves a permitted route and Phase 45 compares only if it passes.** | A bounded candidate no-go or a separately evidenced uncovered playability failure; amend scope before changing the phase shape. (Delegated decision, owner authorization 2026-11-09.) |
| D-97 | **Permit a source-pinned, local-only jzIntv build in a task-owned temporary directory after exact source/license review.** No global install, system-package change, linking/copying source, restricted firmware, or source/binary/output in Git, CI, package or release. | License/source ambiguity, restricted firmware, required system changes, or inability to clean up the source/build; stop and record the missing condition. (Delegated decision, owner authorization 2026-11-09.) |
| D-98 | **Keep the comparison local and exploratory; no new claim, compatibility label, CI lane, gate step or golden.** Require a liveness guard and same-judge must-fail control. | A stable permitted route and distinct recurring failure class with useful measured cost may support a later CI proposal. (Delegated decision, owner authorization 2026-11-09.) |
| D-99 | **Complete v0.11.0 through the protected-main PR flow for project-owned planning and closeout records; keep the software release withheld.** Owner direction after the Phase 44 audit (2026-12-04) supersedes the local-only pause at the close boundary. It does not permit candidate source, binaries, runtime outputs, compatibility claims, tags or a software release; the frozen comparison remains local and exploratory. | A new PII, rights-bearing artifact or history-hygiene finding in the records PR stops it before merge; software release remains blocked until P2 passes. |
| D-100 | **Select v0.12.0 “MAME Playability Reference,” with pinned MAME 0.289 as the required feasibility candidate and comparison conditional on a go.** Permit only a task-local source build after exact source identity and license/notice review; use project-authored media. This supersedes D-96 candidate ordering for this milestone only; D-97 remains jzIntv-specific. (Delegated under owner authorization 2026-11-09.) | Exact source/license ambiguity, restricted media, unavailable guest-sampled input/observations, or non-repeatable bounded behavior means a candidate-specific no-go. Another candidate needs a later recorded scope amendment. |
| D-101 | **Keep the v0.12 comparison local and exploratory; add no new claim, compatibility label, gate step, CI lane, test ID, fault, golden, package member, tag or software release by default.** Preserve only pin/license provenance and minimal scalar conclusions. (Delegated under owner authorization 2026-11-09.) | A stable rights-clean route demonstrates a distinct recurring failure class with useful measured cost, live controls and a reproducible setup; then propose a separate CI change. |
| D-102 | **Retarget the unstarted v0.12.0 milestone to Playfield Visual Fidelity.** Park the MAME-only scope, including D-100 and D-101, as a preserved proposal. Use new phase IDs and keep independent comparison debt open. See the [choice synthesis](milestones/v0.12.0-visual-DISCUSSION-LOG.md). | Reopen MAME when a permitted independent route can answer a specific comparison need. |
| D-103 | **Require a localized failing graphics witness before patching, and track flicker separately.** Apply the [visual guardrails](ops/GUARDRAILS-v0.12-visual.md) to authored repair evidence and consumer verification. | A no-reproduction disposition stays open until a permitted observation distinguishes the affected boundary. A title-specific success requires exact-title evidence under its own authority. |
| D-104 | **Close v0.12.0 with known gaps after Phase 47 verifies the bounded evidence outcome.** Keep VIS-02 and VIS-03 incomplete; archive their activation gates without claiming a repair or transition result. This is a lifecycle closeout, not a product fix or software release. Delegated under owner authorization 2026-11-09. | Reopen geometry work only on its permitted live-progress witness, and transition work only on its separate independently judged sequence. Release remains blocked until P2, rights/package readiness, and applicable D10/D11 gates clear. |
| D-105 | **Select v0.13.0 “BurgerTime Visual Recheck and Localization,” with Phase 50 as its only active phase.** Phase 50 decides whether a permitted independent title witness can be frozen or records a bounded no-go and exact reopening condition. Keep VIS-02 repair and VIS-03 transition work conditional. The owner's requested local RetroArch install/retry remains separate informal feedback; do not attach it to H16-2 or H31-1. Auto-selected under the standing milestone ritual and owner delegation (2026-12-05). **Outcome:** Phase 50 recorded and verified the bounded no-go; VIS-02/VIS-03 remain gated, with no title runtime or owner media used. | A new permitted deterministic witness with independent expected geometry and live falsifiers available before planning changes the phase gate; a demonstrated localized defect can open VIS-02 only after Phase 50. |
| D-106 | **Select v0.14.0 “MAME Playability Reference.”** Phase 53 is the required feasibility decision for official MAME 0.289 using only the project-authored Beacon Catch fixture and schedule; Phase 54 is conditional on a verified Phase 53 go. Review exact source, notice and dependency terms before checkout/build. Keep all candidate material task-local. Do not use third-party or owner media, a fallback emulator, core changes, claims, persistent CI, package changes, tags or releases. This auto-selection follows the split four-lens fan-out: the title-specific visual priority remains on the roadmap behind its permission and independent-witness gates; the authored comparison route is selected to avoid another records-only pass and to advance the playability seed. No public BurgerTime reuse grant was found and no external permission request was sent. Delegated under owner authorization and the standing milestone ritual (2026-12-05). | A source/license/dependency, firmware, media, mapping, guest-input, observation, repeatability or control blocker produces a candidate-specific no-go and reversal condition; it does not authorize another emulator. A separately permitted BurgerTime witness may retarget later title work. A different candidate or implementation phase requires a recorded scope amendment. |
| D-107 | **Select v0.15.0 “Project-Owned Diagnostic Coverage.”** First map existing diagnostic coverage to compatibility discrepancies and claims. Add a minimal project-authored case only if an uncovered behavior has an independent permitted expectation and a live same-judge falsifier; otherwise record a bounded no-go and the exact source or hardware evidence that would reopen it. Use the current fixture/IVSC/IVSS path. The four-lens fan-out and separate five-point scoping pass found no cleared third-party fixture or external emulator route that should be a prerequisite. Keep owner smoke optional and supplemental. No title or owner media, new dependency, compatibility claim, persistent CI lane, release, tag, or hardware qualification is selected. Auto-selected under the owner-authorized milestone ritual (2026-12-05). | A qualifying case requires a reviewable coverage gap, an independently derived expected result, a bounded observation and a must-fail live control. If absent, do not encode an implementation's current behavior as an oracle. Reopen external/title routes only after their specific rights, format, schedule, observation, and control gates clear; preserve D10/D11 and P2. |
| D-108 | **Select v0.17.0 “Libretro Gameplay Integration,” with Phase 56 as its only value-bearing phase.** Prove one project-authored Beacon Catch objective through the dynamically loaded build-only module, using a separately derived frame-aligned schedule and predeclared video/audio callback content. Start only after safe v0.16 sanitized integration to green `main`; drop Phase 56 before implementation if the bounded public-module feasibility gate cannot reach and judge the objective with live same-judge controls. No RAM/debug API, independent-accuracy claim, package/release change, or new CI lane by default. Auto-selected after the milestone-choice fan-out and separate five-point upstream scoping pass under the owner-authorized ritual (2026-12-07). | A deterministic frame schedule and distinct objective callback oracle with positive and live negative controls are required before implementation. If unavailable, record the exact missing schedule/oracle in `56-NO-GO.md`, remove the phase from the active queue, and retain reopening evidence; do not weaken the oracle or widen rights/packaging scope. |

| D-109 | **Select v0.18.0 "Durable Objective Coverage."** Convert the passed v0.17 Phase 57 module-driven Beacon Catch witness into a committed, source-derived case with one positive and four same-judge controls, a corrupted-expectation control and a fixed wrapper; then measure its cost and decide its placement by a rule frozen before the measurement, with a new decision row that supersedes D57-06's local-only choice. Fold the exact P2 census (tokens, short SHAs and path reachability only) into the opening records act. Keep BurgerTime VIS-02/VIS-03, ORACLE-04, controller usability and release readiness behind their existing gates; mint no claim, add no package or release member, and perform no history action. Auto-selected after the four-lens milestone-choice fan-out and the five-point upstream scoping pass under the owner-authorized ritual (2026-12-08). | A rebuilt comparator that cannot reproduce the frozen four-control verdict within bound, or a measured cost that makes every placement unaffordable, produces a bounded no-go or a declared local-only line; a permitted independent BurgerTime witness or a cleared P2 release path re-opens the roadmap priority. |
| D59-01 | **The Phase 58 module objective case is declared-not-run: it stays local/scheduled and nothing is registered.** This row supersedes D57-06's local-only placement. The pre-committed placement rule was applied threshold by threshold to the Plan 01 matched A/B in `59-MEASUREMENT.md`. Value gate not met: the named adapter input-sampling mutation is already caught by five existing `runner-process.libretro.*` cases (`mutated-suite-result failed=5`, `mutated-suite-exit 8`), and the new case's first failing predicate is `liveness`, not `initial`/`beacon-move`, so the mutation is not one the current suite fails to see. Cost gate not met: `max_d_real_pooled` is 3.24 s against the frozen 3.0 s ceiling (the dev max pair Δ), and the projected `gate_s`/`cpu_s` delta is 3.37 s against the 2.0 s ceiling; the median Δfocused-runner is 1.74 s (dev) and 0.40 s (release), both within bound. The 3.24 s excess is suite-runner jitter, not the case's own ~0.3–0.8 s cost, but the frozen rule is applied as written. Durability gate met: the case, oracle, receipt, ids and controls are committed and the case can fail. No inventory row, suite wiring, `# -- libretro-objective` token, provenance file or registry row was added; COV-05 is recorded Complete through the exclusion ledger. figures: median_d_real_dev=1.74 median_d_real_release=0.40 max_d_real_dev=3.24 max_d_real_release=0.85 median_d_cpu_dev=2.01 median_d_cpu_release=0.33 hosted_cpu_s_median=561.00 cpu_s_threshold=5.61 projected_gate_s=3.37 projected_cpu_s=3.37 projected_total_s=202.37 | A distinct mutation on a recurring path that the current `runner-process` suite does not fail and the new case rejects at `initial`/`beacon-move` (no existing case sees it), together with a matched A/B whose pooled max pair Δ is ≤ 3.0 s and projected `gate_s` ≤ 2.0 s — e.g. re-measured on an unloaded host — would admit it. A module or consumer change that removes the ordinary-content callback seam, or a witness that cannot be reproduced from source, re-opens this row by an appended note and never edits the frozen text. |
| D-110 | **Every milestone ends with an owner-runnable build and a named owner check** (owner-supplied cross-project advice, 2026-12-09; delegated adoption). The evidence is the installed-core gap: all Phase 61 gates were green and the post-fix module `6dfad34d…` existed at 21:24, but the core installed in the owner's RetroArch was the pre-fix `abd14afe…` from 14:01, so the owner could not see the fix. The close records the installed artifact's identity and the owner check as a lead with `evidence: none`; a milestone with no visible surface records why instead. This adds no claim, package or release member and does not relax the rights stops. | Reversal evidence: the owner states that a runnable build is not useful for a milestone, or the milestone has no owner-visible surface at all (then only the recorded reason is required). |
| D-111 | **Classify the reported flicker as a mechanism, without a title claim; the title verdict remains `unknown` after the owner's 2026-12-10 run, and it is never inferred from the Phase 61 fix.** The four evidence limbs are the authored register-window guests with hand-derived vectors, the core-to-host 1:1 delivery proof, the pure classifier with its three named must-fail judges, and the owner-local counts-only probe with synthetic-report tests. The frame-9 `$0020` census is quantified only as authored counts (late write blocked, `blocked_writes 1`, frame blank; accepted last-inside twin, `blocked_writes 0`, frame displayed), and the record cites the reported title only as `SEED-261204-q8m`. The resolver is `D10-VID-08` (supported by `D10-VID-06` and `D10-VID-03`); D10 stays open. The owner act is handoff `H63-1`; the owner performed it on 2026-12-10, so FLK-01 is `Complete`, and the title verdict remains `unknown` with the result recorded as a lead (`evidence: none`). This adds no claim, no package or release member and no new dependency or CI lane, and it changes no rights disposition: the per-frame displayed table is `owner-local-only`, `taken: nothing`, written only under `refs/` and never committed. | Drop-rule reversal, frozen before the owner run: zero blank frames in the owner table among displayed frames closes same-defect; an observed blank frame or a cluster of transition frames re-opens VIS-03 under its own gate. A permitted owner table that shows the mechanism is the only path to a title-specific label, and it arrives by a later appended record, never by editing this row. |
| D-112 | **Release cadence: publish a GitHub prerelease at each milestone close, from the verified commit, after the gate and hygiene; cut small patch prereleases between milestones as fixes land.** Each release carries the source and install archives and, since v0.7.2, the separate libretro player archive (`ivs_<tag>_<os>_<arch>_libretro` with the module, `.info`, `ivs_flatwrap`, README and source revision). The library install archive still carries no shared object. No claim, D10/D11, rights or package gate changes. (Owner instruction 2026-12-10.) | A release that cannot pass the gate or the asset checks is not published; a rights or hardware finding stops the specific asset and reopens the release decision. |
| D-113 | **The ES-DE and RetroArch schema reads are bounded, take nothing, and vendor nothing; the fragment, installer and remaps are project-authored.** The four rows (`es-de-system-definitions`, `retroarch-interface`, `es-de-launch-fragment`, `player-install-script`) and a `title-remap-table` row land in `data/expected/rights.ids` and `docs/RIGHTS.md` before any governed page is opened or any governed byte is committed (W12.1). The reads learn element and field names only; no third-party text, comment, header or XML block is copied. (Delegated under owner authorization 2026-11-09.) | Reversal: a read finds a schema that cannot be expressed without copying its text, or a source's terms refuse even a bounded read; then stop that item and record the missing permission. |
| D-114 | **Select v0.20.0 “Deck Player Preview: ES-DE, Self-Description and Release Integrity,” with four phases (64–67) and a close checkpoint.** Phase 64 is the ES-DE launch path, 65 host self-description, 66 release integrity, and 67 the droppable Deck controls; the close is a checkpoint, never a phase exit criterion. Host-layer only: no core behavior, snapshot, digest, package member, version or claim change. Release integrity precedes the droppable controls; `v0.7.3` is immutable and the forward fix is the next patch from `main` (`0.7.4`). Auto-selected after the four-lens milestone-choice fan-out and the five-point upstream scoping pass under the owner-authorized ritual (2026-12-10). | A Deck report showing a core defect stops host work and opens a core milestone; unavailable ES-DE custom systems fall back to a documented manual install, never a fork; a real P2 leak not on the pin stops the release and the history action is owner-only. |

**D-112 name correction (2026-12-10):** the shipped player asset name is
`ivs-<tag>-<os>-<arch>-libretro.tar.gz` (hyphens), as `tools/release.sh` and
`docs/packaging.md` emit it. The underscore spelling in the D-112 row above is
corrected here; no filename changes.

**D-95 result (2026-12-03):** the Phase 43 entry differential passed before
planning; the low-level STIC/MOB suites, static diagnostics, and Beacon Catch
passed, while the same judge rejected the collision-to-score stand-in with
input and visible movement still live. Phase 43 is retained. See
[`43-ENTRY-PROBE.md`](milestones/v0.10.0-phases/43-make-a-moving-object-measurable/43-ENTRY-PROBE.md).

**Phase 54 notes (2026-12-06; D-107 outcome):** the pinned census covered 110
discrepancies and 29 claims. No candidate had both a permitted independent
expected result and a live same-judge falsifier, so the phase recorded a
bounded no-go and dropped DIAG-02 / Phase 55 before planning. Verification
passed 10/10 documentary must-haves; no diagnostic, runtime evidence, claim,
or source change was added. D10/D11 and the existing release gates remain
unchanged. See the [Phase 54 no-go](milestones/v0.15.0-phases/54-audit-diagnostic-coverage-and-independent-oracles/54-NO-GO.md)
and [verification](milestones/v0.15.0-phases/54-audit-diagnostic-coverage-and-independent-oracles/54-VERIFICATION.md).

D4, D6 and D12 were decided by the fan-out protocol on 2026-11-11; D7 on 2026-11-12 (Phase 5), D8 on 2026-11-12 (Phase 6) (Delegated decision, owner authorization 2026-11-09).

Phase 5 notes on the register above (plan 05-12, 2026-11-12; Delegated decision, owner authorization 2026-11-09; nothing here is a new owner decision and each row is reversible by the evidence in its last column):

- **D3 (note):** the PSG part stays `AY-3-8914-class` at tier 4 (profile field `psg.part`). The PSG function rules (tone, mixer, noise, envelope, amplitude) are read from the AY-3-8910 pages of the 1980 and 1982 catalogs and tagged `inference` (C11, C12, C69), so every claim that depends on them (CL-0012, CL-0013) stays `provisional`. No tier 1 page for the 8914 was found; a primary data sheet of the console part or a D10 capture is the resolver.
- **D4 (note):** D4 stands after the second original diagnostic (`ivs-diag-ctrl-psg-1`, 89 hand-assembled words, derivation committed before the listing). The project mini-assembler trigger is a third diagnostic or the need for labels and macros, expected in Phase 7; the two listings so far needed neither.
- **D6 (note):** the controller words are guest-visible from Phase 5: the in-core byte function reads the generated control table (31 rows on two ports, tier 4, byte table per Phase 5 D-02, `data/input/intv-2609-ntsc-family-p1.literal.txt`) and the electrical combinations follow the ground-union rule (inference). The reversal evidence is unchanged: output that is not a function of switch state plus port drive, or a need for raw port injection. The wiring is unmeasured (C16, C63 to C66, D10).
- **D7 (confirmed, not changed):** the row above reads as decided and matches Phase 5 D-21: reference PCM outside the core and every installed artifact, raw audio as per-channel level samples every 16 master ticks plus a cycle-stamped write log, reversal trigger an adapter that needs bit-identical PCM across hosts (promote to an installed `ivs::refpcm` target, still outside the core). The Phase 5 listening handoff (D-22) was not performable and is recorded as a deferred item: no Phase 5 artifact has a listenable tone.

Phase 6 notes on the register above (plan 06-14, 2026-11-12; Delegated decision, owner authorization 2026-11-09; nothing here is a new owner decision and each row is reversible by the evidence in its last column):

- **D8 (decided and corrected in place):** the D8 row above is the decision of Phase 6 (D-12..D-17): the published raw framebuffer is 159 x 96 positions, not a 160-column plane, because the only tier 1 count for the `-1` part is the 159 x 96 of the GI catalog pages, while a 160-column nominal grid appears in the Blue Sky Rangers page and a 160th column in community material about the STIC1A. The choice rests on one profile field, so the reversal is cheap and is stated in the last column; discrepancy C10 stays `partial`, never `resolved-primary`, with the owner capture D10-VID-01 as its resolver. Which seven pixels of the last card column are displayed (C101), the border and window origin (C105) and the content of a display-off frame (C99) are labelled defaults. Claims CL-0018 and CL-0019 stay `provisional`.
- **D3 (note):** the STIC is pinned as the AY-3-8900-1 NTSC part (profile field `stic.part`, tier 1, CL-0002). The geometry counts, the 14-bit bus width, the 12 rows and the 240 BACKTAB words are tier 1 (GI 1980 and 1982 catalog pages); the register map, the strobe and alias behaviour, the access windows, the interrupt width, the bus-window table and the card word layout are tier 4 community material, inference or labelled defaults, so register-level behaviour is tier 4 and every claim that depends on it (CL-0016 to CL-0022) is `provisional`. The PAL AY-3-8900 part and the STIC1A variant are out of scope. A tier 1 to 3 register description or a D10 capture is the resolver.
- **D4 (note):** D4 stands after the third original diagnostic (`ivs-diag-stic-1`, 133 hand-assembled words: 101 code and 32 pattern data, five listed branches, a listing of 220 lines; the derivation was committed before the listing). The crossing rule of plan 06-13 was evaluated and not crossed (more than 170 words or more than 8 branches: no; an error found only by a run: none; a second STIC cartridge: no; a second author: no), and a count of three is not above three. Effort data: zero errors caught by the listing checker, two slips caught by hand before it, zero escapes found by a run. Caveats recorded with it: the checker decodes a data table as program (a data directive is the one thing this diagnostic asks of an assembler), the boot stub has no interrupt routine so exactly one picture exists (a project interrupt routine is a Phase 7 need), the derivation's cycle budget ran 31 cycles above the observed run (an inference gap), and the `BITS` column came from a scratch formatter so the `listing-bits-mismatch` check was not exercised by it. The project mini-assembler decision is expected to be re-evaluated at the start of Phase 7, when a fourth diagnostic, labels or macros, or the interrupt routine make the trigger fire.

Phase 7 notes on the register above (plan 07-12, 2026-11-13; Delegated decision, owner authorization 2026-11-09; nothing here is a new owner decision and each row is reversible by the evidence in its last column):

- **D4 (re-evaluated, decided: build `ivs_asm`):** the D4 trigger fired on three independent counts at the Phase 7 start (a fourth project-authored program, labels for the interrupt entry and the loop heads, and a program of about ten branches), so the project mini-assembler of the D4 reversal clause was built (Phase 7 D-16, D-17, D-19; plans 07-03 and 07-04). The D4 row above carries the wording. Effort data: 1,137 lines of C (hard stop 1,200); an encoding table written from `docs/cp1610/reference-notes.md` and the cited manual pages with no outside code; checked by the listing step against `data/cp1610/opcode-families.json`, a corpus of 304 hand-derived pairs, byte-for-byte twins of the four legacy listings and the pinned refusals; the Lamp Tone source (110 statements, 198 words, 17 labels, 15 relative branches, 3 absolute jump targets) assembled at the first attempt with zero encoding errors caught, zero escapes found by a run and zero hand slips, so the reversal evidence (two escapes found only by a run) is absent. `tools/asm/asm.c` and `tools/pack/pack.c` are pinned by the recipe digests of the manifests.
- **D5 (extended):** the project boot stub gained a second contract (`boot-stub-2`: cartridge reset entry `$5000`, cartridge interrupt entry `$5004`, a `JD` at the interrupt vector); contract 1 is unchanged, so no earlier diagnostic, golden or mutant moved. It is still a stub, not an EXEC.
- **SCN-01 and the first playable-tier claim:** the original program Lamp Tone (`ivs-demo-lamp-tone-1`, fixture `FX-demo-lamp-tone-1`, MIT, `redistributable: yes`, tracked source only) is recorded by CL-0023 (tier `playable-guest-progress`) and CL-0024 (tier `installed-host-behavior`), both provisional by the weakest-field rule; the only allowed wording is "playable guest progress, for this original program only". No person has looked at the picture or listened to the sound, no timing is claimed, no commercial content or real EXEC or GROM is involved, and nothing was measured (D10).
- **SCN-02 and D11:** SCN-02 is complete on documented-route terms (Phase 5 and 6 close-out precedent); D11 stays open and not performed, so there is no claim-ledger entry and no tier for any real-EXEC result, and no known EXEC or GROM digest is recorded in the repository.
- **D9 (applied to stale text):** the licence is MIT and release publication is a delegated flow; the lines that still called the licence an owner gate (the Out of Scope list, the owner-gate row above, REL-01) were corrected at the Phase 7 transition. A release ships the program only as tracked source; neither the runner nor `ivs_pack` nor `ivs_asm` is installed, so nothing downloadable is runnable yet (`docs/packaging.md`, "Release content").

Phase 13 notes on the register above (plan 13-03, 2026-11-25; Delegated decision, owner authorization 2026-11-09; nothing here is a new owner decision and each row is reversible by the evidence in its last column):

- **D-32 (note):** the mechanical half landed as two findings in tools/check/kinds/claim.cmake — claim-established-non-source and claim-established-without-tier1 — with two must-fail controls and one legal positive; CL-0002 is asserted unchanged and is the only live established claim the rule permits.

D5 and the cartridge format were decided by the fan-out protocol on 2026-11-11 (Delegated decision, owner authorization 2026-11-09). D6, D7, D8 and D12 were not decided in Phase 1; each was decided by the fan-out protocol in the phase that needed it (rows above). D10 and D11 remain hard stops with evidence marked missing (D-05) and were not performed.

### Recommendations (not owner decisions)

| Recommendation | Rationale | Status |
|----------------|-----------|--------|
| Early end-to-end slice: one explicitly named Master Component profile + original diagnostic fixture + independent headless consumer | Exercises core, runner, fixture provenance and consumer boundary together | ✓ Phase 4: Slice 0, an original diagnostic through the runner and the relocated installed consumer |
| 2609-family Master Component as the candidate first profile | Original NTSC console; best-documented; MAME/jzIntv/manuals all reference it | ✓ Adopted as D3, `intv-2609-ntsc-family-p1` (delegated decision); a board revision stays unmeasured (D10) |
| Keep one playable/homebrew scenario visible early | Prevent research-only drift | ✓ Phase 7: the original program Lamp Tone (tracked source, CL-0023), no third-party title |
| Original source-built diagnostics over third-party test ROMs | No cleared conformance suite found | ✓ Applied: project-authored diagnostics and the Lamp Tone program, no third-party test ROM |

### GSD-generated decisions (reversible defaults)

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Keep owner-provided `.planning/config.json` unchanged rather than re-asking auto-mode config questions | Owner pre-set the established emulator-project defaults | ✓ Applied at init |
| Project structure mode: vertical MVP slices | GSD `--auto` default; matches seed's "verified vertical slices" | ✓ Applied at init |
| Do not set `workflow._auto_chain_active` at init | Kickoff explicitly stops before discuss/plan-phase | ✓ Applied at init |

### Open questions (unresolved — preserve, do not silently decide)

1. Exact first console/variant profile; region and TV timing (NTSC/PAL).
2. CPU, STIC, PSG and memory/timing architecture; required raster and audio
   precision.
3. How EXEC/GROM system images are supplied, if at all (user-supplied path,
   original replacement, or none), and their identity verification.
4. Cartridge formats and unusual memory maps to support first.
5. Controller electrical representation vs logical host mapping; overlays as
   metadata vs feature.
6. Whether IntelliVoice, ECS, keyboard component, Intellivision II and clones
   are first-release, later-roadmap or out of scope.
7. Implementation language and build system; public API/ABI; error, ownership
   and versioning policy.
8. Debugger/headless runner shape; save-state and battery-backed persistence.
   (Persistence policy decided in Phase 8: Decision Register row OQ8.)
9. Initial original/cleared fixture and independent oracle; first playable or
   homebrew scenario.
10. First consumer and supported runtime/platforms; whether/when to pursue a
    LibFuturo adapter.
11. Dependency policy details, new-code license, repository visibility, release
    artifacts, performance targets. (Licence MIT and visibility public: D9;
    release content: `docs/packaging.md`; performance targets: PRF-01 sets none,
    Decision Register row OQ11.)
12. Remediation of private-path findings in already-published PR history before
    another release. Rewriting published history remains an owner hard stop;
    the v0.10.0 close records the current P2 evidence and disposition.

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to the Decision Register (correct category)
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state
5. Main green, open PRs triaged, rolling roadmap and lessons updated, release
   of exact tested artifact targeted when rights/readiness/authority permit

---
**Historical v0.6.0 opening record (2026-11-28):** The milestone ritual
ran end to end: the rolling roadmap was re-triaged, the two owed hosted rows were appended and the
window recomputed by arithmetic from `.planning/ci-runs.tsv` (128 data rows) to `cpu_s` 428 /
`build_s` 36 / `gate_s` 140, a four-lens milestone-choice fan-out was auto-selected, and a
five-point upstream scoping pass was frozen in `.planning/milestones/v0.6.0-CONTEXT.md` and the five
`.planning/research/v0.6.0-scoping-*.md` files. The frozen set: four phases (25, 26, 27, 29) and one
dropped by arithmetic (28); `TOOL-11` to `TOOL-14` and `EV-10`; decisions D-67 to D-74;
`GUARDRAILS-v0.6`. It mints no claim (`claims=29`, `provisional=28`, every artifact tier `none`),
adds zero new gate steps, faults or goldens, and prices 5.07 of the 21 hosted cpu-s allowance — 90.5
percent of the 5.6 hard ceiling. The v0.5.0 release run's row, appended after this opening, moves the window
to `cpu_s` 432 / `build_s` 36 / `gate_s` 144 over 129 data rows; the opening figure is kept as recorded
and marked superseded by measurement.

*Last updated: 2026-12-10 after the v0.19.0 milestone close.*
