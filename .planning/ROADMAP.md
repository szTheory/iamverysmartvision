# Roadmap: iamverysmartvision

## Milestones

- 🚧 **v0.20.0 Deck Player Preview: ES-DE, Self-Description and Release Integrity** — Active 2026-12-10; make the published libretro player work end to end on a Steam Deck through ES-DE, describe controls/display/firmware, and prove every prerelease comes from a green `main` commit (Phases 64–67; Phase 67 droppable). Host-layer only; no core, package, version or claim change. [Requirements](REQUIREMENTS.md) · [Upstream scope](milestones/v0.20.0-UPSTREAM-SCOPE.md) · [Guardrails](ops/GUARDRAILS-v0.20.md)
- ✅ **v0.19.0 Visible Playfield** — Closed 2026-12-10; the display-off GRAM witness reproduced, the open-while-blank fix landed content-agnostically, state/snapshot/determinism reconciled, and the flicker classified as `unknown` (owner table performed; title verdict deferred under VIS-03). No claim, package or release change. [Archive](milestones/v0.19.0-ROADMAP.md) · [Requirements](milestones/v0.19.0-REQUIREMENTS.md) · [Audit](milestones/v0.19.0-MILESTONE-AUDIT.md) · [Phase records](milestones/v0.19.0-phases/)
- ✅ **v0.18.0 Durable Objective Coverage** — Closed 2026-12-09; the Phase 57 witness became a committed, source-derived case, and the frozen placement rule recorded `declared-not-run` (the case stays local). No package, release or claim change. [Archive](milestones/v0.18.0-ROADMAP.md) · [Requirements](milestones/v0.18.0-REQUIREMENTS.md) · [Audit](milestones/v0.18.0-MILESTONE-AUDIT.md) · [Phase records](milestones/v0.18.0-phases/)
- ✅ **v0.17.0 Libretro Gameplay Integration** — Closed 2026-12-08; Phase 57's corrected public-witness gate passed and PLAY-04 is fulfilled. Phase 56 is a preserved bounded no-go. Software release remains withheld by P2 and the other release gates. [Archive](milestones/v0.17.0-ROADMAP.md) · [Requirements](milestones/v0.17.0-REQUIREMENTS.md) · [Audit](milestones/v0.17.0-MILESTONE-AUDIT.md) · [Close](milestones/v0.17.0-MILESTONE-CLOSE.md) · [Accepted debt](milestones/v0.17.0-ACCEPTED-DEBT.md) · [Phase records](milestones/v0.17.0-phases/)
- ✅ **v0.16.0 No-Content Libretro Demo** — Closed 2026-12-07; Phase 55 verified all three requirements. Software release remains withheld by P2 and other release gates. [Archive](milestones/v0.16.0-ROADMAP.md) · [Requirements](milestones/v0.16.0-REQUIREMENTS.md) · [Audit](milestones/v0.16.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.16.0-ACCEPTED-DEBT.md) · [Close](milestones/v0.16.0-MILESTONE-CLOSE.md) · [Phase records](milestones/v0.16.0-phases/)
- ✅ **v0.15.0 Project-Owned Diagnostic Coverage** — Closed 2026-12-06 with a bounded documentation-only no-go. [Archive](milestones/v0.15.0-ROADMAP.md) · [Requirements](milestones/v0.15.0-REQUIREMENTS.md) · [Audit](milestones/v0.15.0-MILESTONE-AUDIT.md) · [Accepted debt](milestones/v0.15.0-ACCEPTED-DEBT.md) · [Phase records](milestones/v0.15.0-phases/)
- ✅ **v0.14.0 MAME Playability Reference** — Closed 2026-12-05 with a candidate-specific bounded no-go. [Archive](milestones/v0.14.0-ROADMAP.md) · [Close](milestones/v0.14.0-MILESTONE-CLOSE.md)
- ✅ **v0.13.0 BurgerTime Visual Recheck and Localization** — Closed 2026-12-05 with a bounded reviewed-records no-go. [Archive](milestones/v0.13.0-ROADMAP.md) · [Close](milestones/v0.13.0-MILESTONE-CLOSE.md)
- ✅ **v0.12.0 Playfield Visual Fidelity** — Closed 2026-12-05 with known evidence gaps. [Archive](milestones/v0.12.0-ROADMAP.md) · [Close](milestones/v0.12.0-MILESTONE-CLOSE.md)
- ✅ **v0.11.0 Independent Playability Reference** — Closed 2026-12-04 with a candidate-specific source-level no-go. [Archive](milestones/v0.11.0-ROADMAP.md) · [Close](milestones/v0.11.0-MILESTONE-CLOSE.md)
- ✅ **v0.10.0 Visible Objects, Measurable Playability** — Closed 2026-12-04. [Archive](milestones/v0.10.0-ROADMAP.md)
- ✅ **v0.9.0 The Playability Feedback Loop** — Closed 2026-12-03. [Archive](milestones/v0.9.0-ROADMAP.md)
- ✅ **v0.8.0 The Real Executive** — Closed 2026-12-02. [Archive](milestones/v0.8.0-ROADMAP.md)
- ✅ **v0.7.0 Playable through Frontends** — Closed 2026-12-01. [Archive](milestones/v0.7.0-ROADMAP.md)
- ✅ **v0.6.0 Every Unknown Measured** — Closed 2026-11-30. [Archive](milestones/v0.6.0-ROADMAP.md)
- ✅ **v0.5.0 The Source Verdict and the Way to Look** — Closed 2026-11-28. [Archive](milestones/v0.5.0-ROADMAP.md)
- ✅ **v0.4.0 Inspectable Machine, One Default Decided** — Closed 2026-11-27. [Archive](milestones/v0.4.0-ROADMAP.md)
- ✅ **v0.3.0 Owner-Supplied Content and a Driveable Host** — Closed 2026-11-26. [Archive](milestones/v0.3.0-ROADMAP.md)
- ✅ **v0.2.0 Registered Evidence, Reachable Runs, Replayable Input** — Closed 2026-11-25. [Archive](milestones/v0.2.0-ROADMAP.md)
- ✅ **v0.1.0 Machine Core Foundations** — Closed 2026-11-24. [Archive](milestones/v0.1.0-ROADMAP.md)

## Phases

<details open>
<summary>🚧 v0.20.0 Deck Player Preview — active 2026-12-10</summary>

- [ ] Phase 64: ES-DE Launch Path — project-authored `es_systems.xml` custom-system fragment (`.ivsc`, `-L %CORE_RETROARCH%/ivs_retro_libretro.so`), idempotent installer, corrected asset README; four rights rows + D-113 land first
- [ ] Phase 65: Host Self-Description — seven `.info` firmware keys, `RETRO_DEVICE_ANALOG` on the disc port (keep `JOYPAD`), `SET_INPUT_DESCRIPTORS` from the pinned table, derived display aspect under a pinned policy
- [ ] Phase 66: Release Integrity — P2 pin re-baseline with fail-closed stale pairs, tag-on-green-`main` provenance, corrected asset README, root `SECURITY.md` and Phases 60–63 retro security records
- [ ] Phase 67: Deck Controls for the First Two Titles — pinned action tables and per-title remaps, D-pad→disc spike with a pre-committed fallback (droppable)
- [ ] Close checkpoint: owner Deck check (`evidence: none`), triage and next patch from `main` (never a phase exit criterion)

**Frozen rules:**
- Host-layer only: no file under `core/` changes behavior; no snapshot, digest, golden, fault or install-package member changes; `claims=29 provisional=28` unmoved. A Deck symptom that proves a core defect stops host work and opens a core milestone.
- Phase 64's first commit is the four rights rows + D-113 + `rights.ids`, and no other file. No ES-DE or RetroArch page is opened before it.
- Phase 66 is a release blocker under D-112 and is not droppable. Phase 67 is the only droppable phase; its fallback is a generic table plus `declared-not-run` title remaps.
- `v0.7.3` is off-main and immutable; the forward fix is the next patch from `main` (`0.7.4`). The full P2 rescan stays release-time, never in the gate.
- The close checkpoint depends on the owner's report and is never a phase exit criterion.

</details>

<details>
<summary>✅ v0.19.0 Visible Playfield — closed 2026-12-10</summary>

- [x] Phase 60: Freeze the Display-Off Graphics-RAM Witness — project-authored diagnostic ROM + scenario + manifest, display-on out-of-window twin control, frozen backing/counter (or a bounded no-reproduction) (completed 2026-12-09)
- [x] Phase 61: Unify the Gate and Implement Blank-Display Ownership — one effective gate, `open-while-blank` policy and profile field, re-derived expectations and controls (conditional on Phase 60 reproducing) (completed 2026-12-09)
- [x] Phase 62: State, Snapshot and Determinism — INV-2, digests/goldens including `mem.gate_open`, sliced-run equality, benchmark, liveness stand-in (completed 2026-12-09)
- [x] Phase 63: Classify the Reported Flicker — bounded per-frame `displayed` table and authored strobes; title verdict deferred under VIS-03 (completed 2026-12-10)
- [x] Owner checkpoint (D-110): the owner ran the post-fix core and the flicker probe on 2026-12-10; recorded as a lead with `evidence: none` (never a claim)

**Conditional and drop rules (frozen):**
- Phase 61 runs only if Phase 60 reproduces the dropped write. If the authored guest passes on the old core, Phase 60 records a bounded no-reproduction, changes no behavior, and Phases 61-63 do not run.
- Phases 62 and 63 run after Phase 61's fix. Phase 63 carries a pre-committed drop rule: if, after Phase 61, the reported titles show zero blank (`displayed == no`) frames, the phase closes as "same defect, no display-path change" and keeps only the durable harness. The title verdict stays deferred under VIS-03.

</details>

<details>
<summary>✅ v0.18.0 Durable Objective Coverage — closed 2026-12-09</summary>

- [x] Phase 58: Rebuild and Re-derive the Module Objective Case — completed 2026-12-09 (3/3 plans; verification 12/12; the case stays local)
- [x] Phase 59: Measure, Decide and Record Placement — completed 2026-12-09 (2/2 plans; verification 8/8; `D59-01` declared-not-run)

Closed 2026-12-09: the Phase 57 witness became a committed, source-derived case (one positive, four controls, two corrupted stand-ins, fixed wrapper), and the frozen placement rule recorded `declared-not-run` — the value and cost gates failed, so the case stays local. No package, release or claim change. [Archive](milestones/v0.18.0-ROADMAP.md) · [Requirements](milestones/v0.18.0-REQUIREMENTS.md) · [Audit](milestones/v0.18.0-MILESTONE-AUDIT.md) · [Phase records](milestones/v0.18.0-phases/)

</details>

<details>
<summary>✅ v0.17.0 Libretro Gameplay Integration — closed 2026-12-08</summary>

- [x] Phase 57: Derive and Freeze a Corrected Source-Bound Public Witness for Beacon Catch — completed 2026-12-08 (2/2 plans; verification passed 11/11)
- Phase 56: Prove Beacon Catch Through the Dynamically Loaded Module — de-scoped 2026-12-07 (bounded no-go; preserved history)

</details>

<details>
<summary>✅ v0.16.0 No-Content Libretro Demo — closed 2026-12-07</summary>

- [x] Phase 55: Launch a Project-Owned Demo Without Content — completed 2026-12-07 (3/3 plans; verification passed 7/7)

</details>

<details>
<summary>✅ v0.15.0 Project-Owned Diagnostic Coverage — closed 2026-12-06</summary>

- [x] Phase 54: Audit diagnostic coverage and independent oracles — completed 2026-12-06 (2/2 plans; verification passed 10/10)

</details>

## Phase Details

### Phase 64: ES-DE Launch Path
**Goal**: Make ES-DE list and launch the core's `.ivsc` cartridges through a project-authored custom-system fragment and an idempotent installer, with the rights rows landed first and the asset README corrected.
**Depends on**: Nothing
**Requirements**: ESDE-01, ESDE-02, ESDE-03
**Success Criteria** (what must be TRUE):
1. The four rights rows (`es-de-system-definitions`, `retroarch-interface`, `es-de-launch-fragment`, `player-install-script`) + D-113 + `data/expected/rights.ids` land in the first commit, before any ES-DE or RetroArch page is opened.
2. The installer run twice against a fresh temp `HOME` leaves a byte-identical file set; `--dry-run` and `--uninstall` work; `HOME` unset or `/` is refused; no sudo, no network.
3. The fragment parses with `<name>intellivision</name>`, `.ivsc` and `-L %CORE_RETROARCH%/ivs_retro_libretro.so %ROM%`; a malformed fixture (wrong extension, wrong core, foreign block) is refused by name.
4. The asset README no longer claims ES-DE lists `.ivsc`; it states that the system comes from the project's custom-system fragment.
5. Owner check H64-1 is recorded as a handoff with `evidence: none`; no claim cites it.

### Phase 65: Host Self-Description
**Goal**: Make the frontend able to describe the core's controls, display and firmware — seven firmware keys, analog disc input, input descriptors and a derived display aspect — without a core or package change.
**Depends on**: Phase 64 (best validated against a running frontend)
**Requirements**: DESC-01, DESC-02, DESC-03, DESC-04
**Success Criteria** (what must be TRUE):
1. The `.info` carries the seven firmware keys (`exec.bin` required, `grom.bin` optional); the pin grows 17 → 24 and the checker prints `keys=24/24` with `m` read from the pin.
2. All 16 disc directions read under `RETRO_DEVICE_ANALOG` and none under `JOYPAD`/none; every other device is refused by name.
3. `SET_INPUT_DESCRIPTORS` answers one descriptor per `mapped` row with matching labels; `descriptors=<n>/<m>` with `m` derived from the pin.
4. The aspect equals an independently derived literal and the old `159/96` (1.656) value is refused by name; the result is recorded as a presentation policy, not a claim.
5. Each new check has a live must-fail stand-in; no file under `core/` changes and the install package stays 11 files.

### Phase 66: Release Integrity
**Goal**: Make release provenance fail closed and the release records current after the history rewrite: a resolvable P2 pin, tag-on-green-`main` enforcement, a corrected asset README, and the missing security records.
**Depends on**: Phase 64 (asset contents); green `main`
**Requirements**: REL-01, REL-02, REL-03, REL-04
**Success Criteria** (what must be TRUE):
1. `history-scan=full` equals the regenerated pin in both directions; a stale or absent pair is refused by name (`history-scan-refused: …`), not exited 0.
2. `release.sh` refuses a tag whose commit is not an ancestor of `origin/main`, by name, exit 2; a failed `main` fetch refuses; a synthetic off-main tag in a one-commit repo proves the refusal.
3. The asset README is generated from a tracked template and covered by the claim/naming scans; the ten members and inner `SHA256SUMS` are pinned.
4. Root `SECURITY.md` exists and Phases 60–63 have retro security records with `threats_open: 0` or a named accepted risk; the Phase 61 `VALIDATION.md` / Phase 60 Nyquist gap is reconciled without editing frozen records.
5. `claims=29 provisional=28` is unmoved and the full gate is green.

### Phase 67: Deck Controls for the First Two Titles (droppable)
**Goal**: Give the first two titles usable Deck controls through pinned action tables and per-title remaps, or record the pre-committed generic fallback — without a title claim or copied art.
**Depends on**: Phase 64; ideally Phase 65 and owner-confirmed geometry
**Requirements**: DECK-01, DECK-02
**Success Criteria** (what must be TRUE):
1. Both action tables are pinned with provenance; no manual or overlay art is copied and no title claim is minted.
2. Every generated `.rmp` target exists in `data/expected/libretro-input.ids`; the parser check passes and prints `remaps=<n> targets=<n>`.
3. The D-pad→disc spike result is recorded; if 16 directions are unreachable, the pre-committed generic table and `declared-not-run` title remaps are used; the spike is deleted.
4. No file is named after a commercial title; title names stay in tracked prose only.
5. Owner check H64-2 is recorded as a handoff with `evidence: none`; no claim cites it.

### Phase 60: Freeze the Display-Off Graphics-RAM Witness
**Goal**: Freeze a project-authored witness that reproduces, on the old core, the dropped graphics-RAM write that hides playfield geometry: a GRAM card written while the display latch is clear and past the modeled graphics-memory window, with its expected backing and blocked-write counter frozen before any run and a display-on out-of-window twin control; or record a bounded no-reproduction.
**Depends on**: Nothing
**Requirements**: GRAM-01, GRAM-02
**Success Criteria** (what must be TRUE):
  1. A committed project-authored diagnostic ROM plus an IVSS scenario and rights-clean manifest writes a GRAM card outside the modeled graphics-memory window while the display latch is clear, then strobes the display and draws a BACKTAB card referencing it; the expected backing bytes and blocked-write counter are frozen before the first run.
  2. A display-on out-of-window twin control performs the same write with the display on, showing the expected behavior and isolating the defect to the display-off + out-of-window condition.
  3. On the old core, the raw frame and a `mem` observation show the card absent and the drop recorded at the split gate (the counter/effect report one state while the store path still drops the word) — the mechanism, not only the symptom, is reproduced.
  4. The first disagreeing layer is recorded in order — gate state, blocked-write counter, GRAM word, row latch, then rendered pixel — showing the drop happens at the store path behind the split-open gate.
  5. The owner-local observation is recorded as a lead with `evidence: none`, never as project evidence.
**Conditional**: If the authored guest passes on the old core, the phase records a bounded no-reproduction (test, controls and layer record only), changes no behavior, and Phases 61-63 do not run.
**Plans**: 3/3 plans complete

Plans:
**Wave 1**
- [x] 60-01-PLAN.md — Author the display-off Graphics-RAM witness (positive + display-on twin) with the hand-derived expectations frozen first, scratch-reproduce the dropped write on the old core, and register the rights-clean fixture in the build graph

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 60-02-PLAN.md — Commit the positive and twin runner scenarios and the three named mutant controls (dropped-write, stall, wrong card)
- [x] 60-03-PLAN.md — Add the in-process stic stored-word observation so the counter/store divergence (D60-08) is observable

### Phase 61: Unify the Gate and Implement Blank-Display Ownership
**Goal**: Replace the split gate with one effective gate that the blocked-write counter, the effect and the store path all observe; close gates only when the display latch is set for the frame (or reflect `windows_active`), add the `open-while-blank` policy value and profile field, and regress the fix content-agnostically.
**Depends on**: Phase 60
**Requirements**: GRAM-03, GRAM-04, GRAM-05
**Success Criteria** (what must be TRUE):
  1. One effective gate is observed by the blocked-write counter, the effect and the store path alike: a GRAM word written with the display off and the latch clear lands, and selecting `open-while-blank` does not merely zero the counter — the store no longer loses the word.
  2. Gates close only when the display latch is set for the frame (or the configured `windows_active` reflection), so a display-off write past the every-frame `GMEM_CLOSE` boundary is honored rather than dropped.
  3. The fix is content-agnostic and the policy selectable: a second, different card number and byte pattern pass, and no card number, title, pattern or capture is special-cased.
  4. `stic.window.gmem-edges` and `stic.blocked.gram-write` are re-derived with independent rationale; D-88 (`grom-read-while-blank`) is recorded as subsumed; and G2 in `stic_disc.c` is strengthened to observe the store, not only the counter.
  5. The authored witness and its controls — dropped write, stall, wrong card, still gated — are registered in an existing suite with measured runtime, and the owner-local re-run showing the ladders is recorded as the visible checkpoint with `evidence: none`.
**Conditional**: Runs only if Phase 60 reproduces the dropped write (Exit A). On Phase 60's bounded no-reproduction (Exit B), this phase — and the phases after it — do not run.
**Plans:** 4/4 plans complete

Plans:
**Wave 1**
- [x] 61-01-PLAN.md — Trace the blank-display GRAM store end to end: add the `open-while-blank` policy selector and profile value, realize the one policy-bearing gate at REG_CLOSE/GMEM_CLOSE, and remove the counter-only bypass so the counter, effect and store observe one gate

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 61-02-PLAN.md — Re-derive `stic.events.edges`, `stic.window.gmem-edges` and `stic.blocked.gram-write`, repair every access/event/peek case that encoded the old display-off gating, add the display-on drop control and the second-card/pattern case, and correct both gate replays (INV-2 and the top-of-clock round-trip) so the state cases are green

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 61-03-PLAN.md — Flip the positive witness to pass, register the dropped/stall/wrong-card/still-gated controls, re-derive the oracle and policy records, and withdraw the mistaken IN-01 warning

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 61-04-PLAN.md — Regenerate the policy-moved runner goldens (using each golden's own `# scenario:` producer) and the parameter/snapshot literals with their independent classification, then make the benchmark and full gate green; Phase 62 retains the deeper state verification

### Phase 62: State, Snapshot and Determinism
**Goal**: Reconcile the machine's state invariants, snapshot/digest goldens and determinism regressions after the Gate change — including the now-live `mem.gate_open` — with no determinism or performance regression, and a liveness stand-in that the old unconditional close keeps honest.
**Depends on**: Phase 61
**Requirements**: GRAM-06
**Success Criteria** (what must be TRUE):
  1. INV-2 in `machine_snapshot_restore.c` is updated so the gate-open state added by the fix survives a snapshot restore, and a snapshot round-trip equals the uninterrupted run.
  2. Digests and goldens are regenerated and recorded including `mem.gate_open`; the digest-asserted benchmark and the snapshot/digest checks pass with no determinism regression.
  3. Sliced-run equality and reset/power-on behavior hold after the fix, and a liveness stand-in using the old unconditional close is committed so the fix's effect is not vacuous.
**Planning note (2026-12-09)**: Phase 61's plans 02 and 04 already corrected INV-2, the top-of-clock replay and the policy-moved goldens/literals. Phase 62 verifies and extends that work; it must not redo it. Add one check that derives the duplicated frame length (`59736`) and GRAM base from the profile/core where tests hardcode them, or records why each literal is deliberate (`intel/EMULATOR-LESSONS.md` section 10.2 item 4).
**Plans:** 2/2 plans complete

Plans:
**Wave 1**
- [x] 62-01-PLAN.md — Extend the blank-frame snapshot round-trip with the gate-open guard and inline INV-2 must-fail, add the selector-2 old-close liveness judge, and add the shared-constants derivation check

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 62-02-PLAN.md — Derive the duplicated frame-length and GRAM-base literals, record the deliberate literals, register GRAM-06's gate row and run the full verification set

### Phase 63: Classify the Reported Flicker
**Goal**: Boundedly classify the reported flicker as the same graphics-RAM defect or a separate display-path cause, using a local per-frame `displayed` table (counts/flags only), authored strobe guests and core-vs-host delivery; the title verdict stays deferred under VIS-03.
**Depends on**: Phase 61
**Requirements**: FLK-01, FLK-02, FLK-03, FLK-04, FLK-05
**Success Criteria** (what must be TRUE):
  1. A local per-frame `displayed` table is produced for each reported title from counts and flags only (no bytes, digests or captures), classifying blank versus content frames, the pattern, and any transition cluster.
  2. Authored steady, skip, late-strobe and early-strobe guests produce hand-derived displayed vectors covering both limbs of the register-window boundary.
  3. An authored steady guest proves core-to-host 1:1 delivery with pixel equality; a mismatch localizes the defect to the host adapter.
  4. The three named controls — extra blank frame, dropped frame, stalled transition — are committed with stand-ins and judges that reject them.
  5. A decision record classifies the reported flicker as the same defect, authentic guest intent, a policy default, host presentation, or unknown; it names the D10 resolver, quantifies the related display-on out-of-window write drop (the frame-9 `$0020` strobes), and claims no title behavior.
**Drop rule**: If, after Phase 61, the reported titles show zero blank (`displayed == no`) frames, close as "same defect, no display-path change" and keep only the durable harness. The title verdict stays deferred under VIS-03.
**Plans:** 5/5 plans complete

Plans:
**Wave 1**
- [x] 63-01-PLAN.md — Author the flicker derivation, the two selector images and the four scenarios; run the steady path end-to-end (FLK-02)
- [x] 63-04-PLAN.md — Add the pure flicker classifier, the steady positive and the three named judges to the video suite (FLK-04)

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 63-02-PLAN.md — Add `stic.window.reg-edges` and `stic.judge.reg-window-edges` for all five register-window limbs (FLK-02)
- [x] 63-03-PLAN.md — Add `--expect-frame`/`--flip-pixel` and the three host delivery cases over the idle stream (FLK-03)

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 63-05-PLAN.md — Commit the owner-local probe, synthetic-report tests, rights/handoff/decision records and the FLK registration and flips (FLK-01, FLK-05)

## Rolling Roadmap [REC]

Re-triaged 2026-12-10 for v0.20.0. Near is the active milestone; mid keeps the
playability-feedback, controller, visual-witness and independent-comparison candidates;
long keeps the standing intent. Every row names the gate that releases it.

| Horizon | Priority | Candidate | Gate |
|---|---:|---|---|
| Near | 1 | v0.20.0 Deck Player Preview: ES-DE, Self-Description and Release Integrity — the ES-DE launch path, host self-description, release integrity and droppable Deck controls (Phases 64–67). | Active; run under [requirements](REQUIREMENTS.md). Host-layer only: no core, package, version or claim change. Phase 64's first commit is the rights rows + D-113. Phase 66 is the release blocker; Phase 67 is droppable with a pre-committed generic fallback. The owner Deck check is `evidence: none`; `v0.7.3` is immutable and the forward fix is the next patch from `main`. |
| Mid | 1 | Automate the playability feedback loop (SEED-261202-0ih). | A reproducible trigger, an independent expectation and a same-judge live failure control; recurring value measured before any CI placement. [Playability seed](seeds/SEED-261202-0ih-playability-feedback-loop.md) |
| Mid | 2 | Complete the remaining controller shortlist beyond the pinned per-title remaps (SEED-261204-pqj). | Verified cartridge identity, permitted manual facts, a pinned action table and an owner check; reopen only after representative gameplay geometry is readable (VIS-02/VIS-03). [Controller seed](seeds/SEED-261204-pqj-intellivision-pick-up-and-play-controls.md) |
| Mid | 3 | Establish a permitted deterministic visual witness for the reported missing geometry and transition flicker (VIS-02/VIS-03). | Permission to use and retain the expectation, a privacy-safe exact profile and revision, a frozen operation/input schedule and frame ordinals, independent expected geometry/display state, bounded live guest progress and output, and one judge that accepts the live case and rejects omission and stall controls. [Witness result](milestones/v0.13.0-phases/50-gate-a-new-burgertime-witness/50-RESULT.md) · [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Mid | 4 | Compare the project-authored Beacon Catch objective with an independent emulator (ORACLE-04). | A permitted pinned candidate must accept the committed schedule and expose bounded guest observations on project-authored media, or an independently reproducible equivalent must fit the rights boundary. MAME 0.289 also needs exact source/object/link/SDL closure before checkout/build, then a verified go and both live controls. [Accepted debt](milestones/v0.14.0-ACCEPTED-DEBT.md) |
| Long | 1 | Extend accurate, deterministic machine behavior. | New diagnostics need an independently supported uncovered behavior for the exact profile, a frozen bounded observation and a same-judge live failure control. D10 authority gates physical measurement. [Diagnostic debt](milestones/v0.15.0-ACCEPTED-DEBT.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. | A real consumer gates a second adapter. Installed-consumer evidence gates packaging. Title claims require independent evidence for the exact profile, applicable D11 authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Reassess software release readiness, currently blocked by P2 and the standing rights and qualification gates. | Require history findings equal the approved pin, clean tree/secrets/email checks, applicable D10/D11 authority, documented rights, exact package inventory and a green tested `main` commit. The owner authorized a one-time history rewrite and force-push on 2026-12-08; any further history action remains owner-only, and the release check must be re-run after the rewrite. [Release checks](ops/RELEASE-OPS.md) |
| Long | 2 | Deliver reproducible host integration and exact-profile compatibility evidence. | A real consumer gates a second adapter. Installed-consumer evidence gates packaging. Title claims require independent evidence for the exact profile, applicable D11 authority and content rights. [Project decisions](PROJECT.md#decision-register) |
| Long | 3 | Reassess software release readiness, currently blocked by P2 and the standing rights and qualification gates. | Require history findings equal the approved pin, clean tree/secrets/email checks, applicable D10/D11 authority, documented rights, exact package inventory and a green tested `main` commit. The owner authorized a one-time history rewrite and force-push on 2026-12-08; any further history action remains owner-only, and the release check must be re-run after the rewrite. [Release checks](ops/RELEASE-OPS.md) |
