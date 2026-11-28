# Roadmap: iamverysmartvision

## Overview

The project is building a deterministic, headless Intellivision machine core in
which every compatibility claim cites an exactly named profile and an evidence
tier. v0.1.0 delivered the machine and the evidence apparatus. v0.2.0 made the
core **reachable** (a person builds and runs it from the source archive),
**replayable** (a run reproduces from an input log) and **durable** (the gate's
evidence cannot rot, and its cost is measured). v0.3.0 turned to the question the
project had never been able to answer: **can a person put real content in and
drive it?** — a rights-clean content path, a build-only host surface, and the
owner's own files as a handoff row rather than a promise. It shipped that, and it
left the picture black. v0.4.0 built the instrument that tells the four rival
rules apart and correctly refused to prefer a setting. v0.5.0 asks the one question
left that neither a fit nor the owner's hardware can answer: does a document the
engine did not produce print the rule? If it does, the default is decided from it; if
it does not, the class is closed and the hardware packet is the only resolver. While
it looks, a person gets a documented, rights-clean way to see their own run.

This file is a **rolling roadmap**: a recommendation register, labelled `[REC]`,
re-triaged at every milestone opening per `.planning/ops/MILESTONE-RITUAL.md`.
It is not a promise and not a requirement list — requirements are minted per
milestone in `.planning/REQUIREMENTS.md`. Archived milestone roadmaps live under
`.planning/milestones/<version>-ROADMAP.md` and are append-only.

**Every row names what gates it.** An item with no named gate is a wish.

## Horizons

### Near — v0.5.0 "The Source Verdict and the Way to Look"

Selected 2026-11-27 by a four-lens fan-out and a five-point upstream scoping pass
(`.planning/milestones/v0.5.0-CONTEXT.md`; the five scoping outputs are frozen in
`.planning/research/v0.5.0-scoping-*.md`). Phases continue the numbering at 21.

**Why this one, in one line:** v0.4.0 separated the four rival display-path rules
and correctly refused to prefer a setting, because the row under test is the
engine's own generated table and an engine agreeing with itself is not an oracle;
the only remaining resolver on record is physical hardware (D10), so the project
must either find an oracle it did not produce or say plainly that the class is
empty — and while it is looking, the owner's own run should be something a person
can actually look at.

| # | Phase | Goal | Requirements | Gate |
|---|-------|------|--------------|------|
| 21 | The Closed Source Ledger and the Acquisition Contract | One closed candidate list with one disposition per candidate, rights rows before any page is opened, pre-registered extraction forms, the second-read protocol registered, and the six committed `no` verdicts as the must-fail corpus | ORACLE-01 | **Rights:** every candidate needs a rights row before the read (W12), and only verdicts and short paraphrases may be written down (D-24). **Evidence:** the ledger's size is a count gate on a named file at a named sha (W8, W11.1) |
| 22 | Decide What a Source Prints, or Close the List | Exit A: one commit, the pre-committed enumeration as its ancestor, the W1′ chain, both settings pinned, the field's tag at the document's tier, at most one claim. Exit B: nothing moves, six source resolvers retired, the packet named the only recorded resolver | VID-09 | **An independent oracle** (D-54's named route): the deciding document must not be one the engine produced, and the tier must be tier1 or tier3 (D-50). **Cost:** one commit's worth, priced locally (D-55) |
| 23 | A Way to Look *(droppable)* | A build-only, operator-local present limb over the existing pure exporter: frames and audio under ignored `refs/` only, its own rights row, refused by name inside the tree, `prefix-files` unchanged at 11 | TOOL-10 | **Rights:** a new `owner-local-only` row and a `PROJECT.md` row recording the Phase 7 D-31 refusal as unchanged (W17). **Packaging:** D-49 — never installed, never shipped |
| 24 | Route, Witness and Close | The container gate actually run and recorded, a clean-state limb that can see special paths, the packet and ledger updated, the release decision recomputed | EV-09 | **A measured host condition:** `docker info` at the phase's start commit (W16). **A measured tree condition:** no FIFO, socket or device at the root (W15) |

Rationale for the order, in one line each: **21** first because a read with no
rights row and no closed list is the one act this project may not improvise;
**22** is the milestone's point and consumes 21's freeze; **23** moves no field and
is independent, which is why it is the droppable one; **24** closes the loop and
pays the two hygiene debts v0.4.0 carried out.

**The entry gate sits between 21 and 22** and is a printed number:
`admissible = count(candidates where admissibility == admissible)`. `admissible ≥ 1`
makes Exit A reachable, never required; `admissible = 0` records the read plans
`not-run` with the count as the reason and lands Exit B's artefacts anyway. A closed
list with nothing admissible is a result, not a skipped phase.

**Droppable:** Phase 23, pre-authorized; dropping it costs no requirement coverage
and leaves the see/hear stage closed by policy, recorded in the close. **Not
droppable:** 21's rights-before-read row and 22's two-exit discipline.

**Kill conditions:** K1 the list was closed by construction (fewer than six document
classes, or a class with no candidate); K2 Exit B taken **and** Phase 23 dropped
(nothing minted, nothing usable — re-scope to the variant matrix); K3 any D-31
regression (stop immediately).

**The v0.4.0 detail is archived** in `.planning/milestones/v0.4.0-ROADMAP.md`
(phases 17 to 20, shipped 2026-11-27, all four complete; Phase 19 took Exit B and the
disassembly limb was not dropped).
### Mid — the next two or three milestones `[REC]` (re-triaged 2026-11-27, at the v0.5.0 opening)

Re-triaged, not appended. Rows are ordered by what the project can actually finish,
and every gate below is the gate the tree supports today, not the gate a prior entry
wished for.

| Candidate milestone | Delivers | Gate |
|---|---|---|
| **Every Unknown Measured** — the variant / measured-dependents matrix (TOOL-11) — **the leading v0.6.0 candidate if VID-09 takes Exit B** | Each `unknown-default-chosen` field either bound to a named witness or shown inert against the authored probes; W1's retarget cell becomes a measured lookup; a per-family sweep and a judge that can fail | **A test-only generated table that builds under both existing presets without a third configuration** (D-52's own reversal trigger), and a probe set per family. Mints nothing; its falsifier is a measured dependents list that differs from Phase 19's predictions |
| **The next real-content cause** (TOOL-04 remainder) | Whatever the owner-local D11 route names as the next black-screen cause after `$0020`, pinned and retargeted | **Owner-local images** (present in the ignored `refs/`; the D-51 diagnostic route is authorised) **and** D10 remains the resolver for the display rules — such a run mints no claim |
| **A playable original program, end to end** | One project-authored program, text only, built in-tree, driven by a committed logical-input log through the build-only shim, exercising CPU, STIC, PSG and both controllers | **D-49** (no prebuilt host ships) and the claim wording ceiling — `playable-guest-progress`, provisional, "for this original program only" (CL-0023). The defect burn is unpriceable; the durable evidence is the defects pinned, capped at six faults |
| **Variant profiles** (VAR-01..04) | Alias vs distinct profile decided by image comparison; the first profiles beyond the family-level 2609 NTSC | User-supplied system images plus a per-image rights review for the first three; **PAL has no evidence at all** — it needs a primary data sheet or a D10 measurement, so a PAL row is `[UNK]`, not a plan |
| **Content formats with persistence** (FMT-02, FMT-03) | Intellicart/CC3/JLP/LTO Flash shapes and their persistence; a hash-keyed content database | A rights review per format, and a persistence story that reverses OQ8. Larger than one milestone and still rights-gated |
| **Bank modes as profile data** (FMT-01, narrowed) — **mis-gated today, corrected** | A typed refusal for every bank mode the profile does not name, one generated original fixture per accepted mode | **`data/rights/bank-modes.json` reads `disposition: refused`.** The row is inadmissible as written: the first gate is an **owner rights reversal of that ledger row**, and only then a mode description the project may write itself. The v0.4.0 row named the cheap gates and omitted the blocking one |
| **Scheduled fuzzing and extended sanitizers** (TOOL-05) | A recurring robustness class that the one headless job does not catch | A named failure class that no current gate step catches; the out-of-gate libFuzzer target exists, so the trigger is a failing case found on demand |
| **A shipped host** (D-49 reversal) | The libretro-shaped shim installed, a prebuilt binary obtainable, core-info strings | Reverses D-49: it moves the eleven-file prefix, needs a rights row for core-info strings, and puts the trademark in a binary. Not taken without an owner instruction |
| **Evidence and record debt alone** | The 101 open discrepancies, the pending resolvers, the stale verification records | **Mints nothing.** It became a phase last time it was proposed, and it is a phase again — a milestone needs a question, not a backlog |

**Rows that left the mid horizon, and why:** the second frontend / LibFuturo adapter
(TOOL-03) is gated on D13 and on a real consumer that does not exist; "the picture on
a real frontend" is absorbed by v0.5.0's Phase 23 and by the source verdict.
### Long — standing intent and explicit non-goals

**Intent.** A high-quality, accurate and useful Intellivision emulator whose
every claim is bound to a profile and evidence: one canonical deterministic
machine core, a narrow headless interface, raw video/audio/input as distinct
observations, exact-build snapshots, a reproducible evidence pipeline, and hosts
that integrate the core rather than reimplement it. Performance work is a goal
only after representative workloads and correctness baselines exist (OQ11 sets
no target today).

**Explicit non-goals** (from `.planning/PROJECT.md` "Out of Scope" and
`.planning/AUTONOMY.md` section 1 — the reasons there are load-bearing):

- Redistributing EXEC, GROM, MTE-201 or any commercial ROM, manual or overlay.
- Copying code, tables or constants from MAME, jzIntv or other emulators.
- Unqualified compatibility labels or percentages.
- Overlays, remapping, accessibility, netplay, rewind, physical device discovery
  or windowing inside the core.
- Keyboard Component, TutorVision, FujiNet mailbox, ECS UART.
- Silent peripheral fallbacks or default memory maps — always explicit refusal.
- "Intellivision" in a package, product or repository name (trademark).

**Owner hard stops that shape the long horizon:** D10 (physical hardware
measurement, 47 items handed off) and D11 (owner-local real EXEC/GROM runs).
Until they are performed, no claim rises above `provisional` and no
`measured-hardware` tier exists. They are the single largest evidence limit in
the project, and no milestone can retire them without the owner's hardware and
files.

## Phases

<details>
<summary>✅ v0.5.0 The Source Verdict and the Way to Look (Phases 21 to 24) — SHIPPED 2026-11-28</summary>

- [x] Phase 21: The Closed Source Ledger and the Acquisition Contract (3/3 plans) — completed 2026-11-28
- [x] Phase 22: Decide What a Source Prints, or Close the List (3/3 plans) — completed 2026-11-28
- [x] Phase 23: A Way to Look (2/2 plans) — completed 2026-11-28
- [x] Phase 24: Route, Witness and Close (3/3 plans) — completed 2026-11-28

</details>

**No milestone is open.** v0.5.0 "The Source Verdict and the Way to Look" was scoped by
this roadmap on 2026-11-27 and **archived** on 2026-11-28: the milestone record is
`.planning/milestones/v0.5.0-ROADMAP.md`, its requirements are
`v0.5.0-REQUIREMENTS.md`, its frozen scope is `v0.5.0-CONTEXT.md`, its four phase
directories are under `v0.5.0-phases/`, and the close record is
`v0.5.0-MILESTONE-CLOSE.md` in the same directory. Eleven plans over four phases. The
milestone adds zero new gate steps, faults or goldens; `claims ∈ {29,30}` and
`provisional ∈ {28,29}` were **conditional on the exit**, and the exit the tree closed in
is `exit B — the list is closed, nothing was decided` (`claims=29`, `provisional=28`); and
it prices 3.435 of the 21 hosted cpu-s allowance with a hard ceiling of 5.6. The next
version is v0.6.0, started with `/gsd-new-milestone`.

<details>
<summary>✅ v0.1.0 Machine Core Foundations (Phases 1 to 8) — SHIPPED 2026-11-24</summary>

- [x] Phase 1: Evidence, Profile and Rights Foundations (14/14 plans) — completed 2026-11-09
- [x] Phase 2: CP-1610 CPU Core (18/18 plans) — completed 2026-11-10
- [x] Phase 3: Memory Map, Content Loading and Refusal (14/14 plans) — completed 2026-11-11
- [x] Phase 4: Headless Runner and Installed Consumer, Slice 0 (27 plans) — completed 2026-11-11
- [x] Phase 5: Hand Controllers and PSG Sound (12/12 plans) — completed 2026-11-12
- [x] Phase 6: STIC Video First Pass (14/14 plans) — completed 2026-11-12
- [x] Phase 7: First Visible Original Scenario (12/12 plans) — completed 2026-11-13
- [x] Phase 8: STIC Completion, Save State and Performance Baselines (21/21 plans) — completed 2026-11-24

</details>

<details>
<summary>✅ v0.4.0 Inspectable Machine, One Default Decided (Phases 17 to 20) — all four phases complete 2026-11-27</summary>

- [x] Phase 17: Records, Cost Window and the Count-Gate Contract (3/3 plans) — completed 2026-11-26
- [x] Phase 18: The Inspection Surface (3/3 plans) — completed 2026-11-27
- [x] Phase 19: Discriminating the Display Path (3/3 plans) — completed 2026-11-27
- [x] Phase 20: Route, Witness and Release Posture (2/2 plans) — completed 2026-11-27

</details>

<details>
<summary>✅ v0.3.0 Owner-Supplied Content and a Driveable Host (Phases 13 to 16) — SHIPPED 2026-11-26</summary>

- [x] Phase 13: Rights Ledger and Enforced Claim Ceiling — one question-shaped rights row per content question, an unsourced-`cleared` refusal, a refused-spelling refusal, D-32's `established`-claim check, and the ten D-09-06 mechanisms registered
- [x] Phase 14: Cartridge Route and Real-Content Conformance — a build-only wrap at an operator-stated base with seven typed refusals each beside its positive, a cartridge role in the owner-local route, and the first real-content blocker fixed, pinned and retargeted
- [x] Phase 15: Build-Only Host and the Fake-Frontend Harness — a shared object outside the core and the install list, proved by a harness that reproduces the runner's nine digest lines, guarded three ways (droppable)
- [x] Phase 16: Owner Route, Claim and Release Posture — one documented route from the source archive, handoff rows, shared objects refused by name, and a recomputed release decision

</details>

<details>
<summary>✅ v0.2.0 Registered Evidence, Reachable Runs, Replayable Input (Phases 9 to 12) — SHIPPED 2026-11-25</summary>

- [x] Phase 9: Registered Evidence and Gate Cost — land the cost lever and trims, take the hosted row that settles the level, then register the 17 already-faulted requirements and make the gap unrepeatable
- [x] Phase 10: Reachable Runs and Presentation Policy — a person builds and runs the demo cartridge from the released source archive with documented commands; the presentation policy is frozen and enforced; the look/listen handoff is recorded
- [x] Phase 11: Input Record and Replay — an input-only, rights-clean log whose replay reproduces the recorded run's digest chain and applied-event chain, with the vacuity guards proved live
- [x] Phase 12: Bank Modes and External Import — **DROPPED**, not delivered: the rights review cannot clear the importer (its only source is a GPL one) and the recorded cost level is above the stop line; entry-gate decision in `.planning/phases/12-bank-modes-and-external-import/12-ENTRY-GATE.md`, FMT-01 and FMT-04 `Deferred` with their reversal conditions — bank-mode profile data with a typed refusal for every unmapped mode, and `.bin`/`.cfg` import outside the core only where a per-mode rights review clears it; droppable

</details>

## Decision Gate Timeline

D1 to D9, D12, D14 to D16 and the OQ rows are delegated decisions (recorded in
PROJECT.md); D10 and D11 are open owner hard stops and were not performed; D13
is deferred. "Before" means the phase could not start, or cannot exit, until the
gate is resolved by its named authority.

| Gate | Authority | Status | Must be resolved |
|------|-----------|--------|------------------|
| D1 Language/build (C17 + CMake) | Owner | Delegated decision 2026-11-09 | Done |
| D2 CPU-cycle unit, time base, crystal constant | Architecture | Delegated decision 2026-11-09 | Done |
| D3 First profile (2609 NTSC family) | Owner | Delegated decision 2026-11-09 | Done |
| D4 Fixture assembler policy | Owner (licence) + architecture | Delegated decision 2026-11-11; re-evaluated in Phase 7: project mini-assembler `ivs_asm`, never shipped | Done |
| D5 System-image policy and project boot stub | Owner | Delegated decision 2026-11-11 | Done |
| D6 Controller core-input representation | Owner + architecture | Delegated decision 2026-11-11 | Done |
| D7 Reference PCM location | Architecture | Delegated decision 2026-11-12 | Done |
| D8 Raw framebuffer geometry (159 x 96) | Architecture + evidence | Delegated decision 2026-11-12 | Done |
| D9 Licence, visibility, naming, publication | Delegated (MIT, public, working name kept); trademark clearance stays an owner item | Applied; `v0.1.0` published as a pre-release | Ongoing at each release |
| D10 Physical hardware measurement | Owner gate | **Open, not performed** (47 items handed off) | Before any measured-tier claim |
| D11 Owner-local real EXEC/GROM runs | Owner gate | **Open, not performed** | Before any real-EXEC result is recorded |
| D12 CI shape | Architecture | Delegated decision 2026-11-11 (one ubuntu-24.04 job) | Done |
| D13 LibFuturo adapter | Owner gate | Deferred | Not before a real consumer exists |
| D14 The runner is not installed in 0.2.x; the person route is the documented build | Architecture + rights | Delegated decision 2026-11-24 (`.planning/MILESTONE-CONTEXT.md` §3) | Phase 10 |
| D15 The replay log is an input artifact (text, no content-digest field) | Architecture + rights | Delegated decision 2026-11-24 | Phase 11 |
| D16 The `.bin`/`.cfg` importer lives outside the core; its refusals are tool tokens | Architecture + rights | Delegated decision 2026-11-24; **narrowed by D-47** — a flat image at an operator-stated address is accepted, `.cfg` stays refused by name | Phase 14 |
| D-46 The rights ledger is a second, question-shaped ledger | Rights + architecture | Delegated decision 2026-11-26 (`.planning/MILESTONE-CONTEXT.md` §3) | Phase 13 |
| D-47 The flat wrap states bytes, never a format | Rights + architecture | Delegated decision 2026-11-26 | Phase 14 |
| D-48 The host is build-only with a project-authored ABI subset | Rights + architecture | Delegated decision 2026-11-26 | Phase 15 |
| D-49 The package stays static and eleven files; shared objects refused by name | Architecture + rights | Delegated decision 2026-11-26 | Phase 16 |
| D-50 The claim ceiling is enforced mechanically | Evidence | Delegated decision 2026-11-26 | Phase 13 |
| D-52 The inspection surface wraps existing seams; the core gains no sink | Architecture + rights | Delegated decision 2026-11-26 | Phase 18 |
| D-53 Trace and disassembly output is operator-local and rights-bearing | Rights | Delegated decision 2026-11-26 | Phase 18 |
| D-54 A display-path default is decided by discrimination, never by fit | Evidence + architecture | Delegated decision 2026-11-26 | Phase 19 |
| D-55 Cost is priced locally and monitored hosted; `r` stays retired | Architecture + CI | Delegated decision 2026-11-26 | Phase 17 (adopted at the opening) |
| D-56 The count-gate contract is a planner obligation with a mechanism | Architecture | Delegated decision 2026-11-26 | Phase 17 |
| D-57 The display path's three unmovable settings become parameters whose value 1 is today's bytes | Evidence + architecture | Delegated decision 2026-11-27 (plan 19-01) | Phase 19 |
| D-58 The cost allowance is a standing constant; its `r`-headroom derivation is retired | Architecture + CI | Delegated decision 2026-11-27 | Phase 21 (adopted at the opening) |
| D-59 The source search is a closed, rights-first ledger with a final negative | Evidence + rights | Delegated decision 2026-11-27 | Phase 21 |
| D-60 A display-path field may take a document's tier only on a hashed tier 1–3 source | Evidence + architecture | Delegated decision 2026-11-27; supersedes W1's last two clauses for the display-path fields only | Phase 22 (Exit A) |
| D-61 The claims invariant is conditional on the exit | Evidence | Delegated decision 2026-11-27 | Phase 22 |
| D-62 The present limb is a build-only operator-local host, not a D-31 reversal | Rights + architecture | Delegated decision 2026-11-27 | Phase 23 |
| D-63 The clean-state check sees special paths by name, never by a directory walk | Architecture | Delegated decision 2026-11-27 | Phase 24 |
| D-64 The ledger stores two axes; W11.3's seven-word vocabulary is superseded for that field by an appended line | Evidence + rights | Delegated decision 2026-11-27; supersedes W11.3 for the disposition field only, and W11.3's words survive as the mapping table in `docs/stic/source-ledger.md` | Phase 21 |
| D-65 The extraction forms carry a frozen machine-readable block; the candidate row gains no eighth key | Evidence + rights | Delegated decision 2026-11-27 (plan 21-03); the row's seven keys are frozen and the row shape is a W9 surface | Phase 21 |
| D-66 K1 fired, and the milestone's negative is bounded rather than the phase withheld | Evidence + rights | Delegated decision 2026-11-27 (plan 21-03); K1 constrains the **claim**, not the phase, so `ORACLE-01` is accepted on its own text and per-class coverage is recorded as `classes-covered=5/6` | Phase 21 |
| OQ8 Snapshot persistence policy | Architecture | Delegated decision (Phase 8) | Done |
| OQ11 Performance targets | Architecture | Delegated decision (PRF-01 sets none) | Done |

## Phase Details

**Milestone v0.5.0 "The Source Verdict and the Way to Look".** The phase shape, exit
criteria, decisions (D-58 to D-63), verification strategy, tier ceilings and risks are
frozen in `.planning/MILESTONE-CONTEXT.md`; the retarget table and the definition of
done are `.planning/ops/GUARDRAILS-v0.5.md`; the requirement-to-mechanism matrix is
`.planning/research/v0.5.0-scoping-4-verification.md`. The frozen plan count is
eleven: 3 + 3 + 2 + 3.

Seven rules hold across every phase below. **Zero new gate steps, faults or goldens:**
`ls tools/check/steps/*.sh | wc -l` reads 38, `faults=238` and `goldens=29` stay, and
every capability lands as an id inside a suite that already exists. **`prefix-files`
stays 11** and every build-only limb is proved absent from it. **The claim count is
conditional on the exit** (`claims ∈ {29,30}`, `provisional ∈ {28,29}`), and every
phase record says which exit the tree is in. **Rights before bytes, now including
documents:** no page is opened before its `data/rights/` row exists, and only a
verdict line and a short paraphrase are ever written down. **An enumeration precedes
the read:** the deciding commit's file list is committed before the read and equals
the enumeration in both directions. **A default is decided by discrimination or an
independent oracle, never by fit.** **Every count gate names the file it counts and
every baseline names the plan's own start commit sha** (D-56, lesson 32).

**Depends on:** `21 -> 22 -> 24` is the critical path; `23` is independent and feeds
`24` only as an exit record. **Droppable, pre-authorized:** Phase 23. Dropping it costs
no requirement coverage and leaves the see/hear stage closed by policy. **Not
droppable:** 21's rights-before-read row and 22's two-exit discipline. **Entry gate:**
`admissible=<k>` printed by the `sources` step between 21 and 22; `admissible=0`
records the read plans `not-run` and lands Exit B's artefacts anyway.

**Cost:** the allowance is 21 hosted cpu-s carried forward as a standing constant
(D-58; its `r`-headroom derivation is retired), hard ceiling 5.6. This milestone prices
3.435 (21 = 1.425, 22 = 0.310, 23 = 1.335, 24 = 0.365, summed). A phase is priced from an
alternated local measurement times 1.675 and the hosted row is recorded to monitor, not
to decide (D-55).

### Phase 21: The Closed Source Ledger and the Acquisition Contract

**Goal**: The milestone's search for a document the engine did not produce is a
closed, rights-first object committed before any page is opened: one candidate list
frozen at the form commit, one disposition per candidate, one rights row per document
class committed before the first read, one pre-registered extraction form per question,
the existing second-read protocol registered as a mechanism, and the six committed `no`
page-reading verdicts as the must-fail corpus.
**Depends on**: Nothing (first phase of v0.5.0; continues from the shipped Phase 20)
**Requirements**: ORACLE-01
**Success Criteria** (what must be TRUE):
  1. `data/expected/source-candidates.ids` is committed with one line per candidate
     (`<slug> <SRC-id> <admissibility>`) and a header naming the form commit sha and
     `candidates=<n>`; the `sources` step prints `sources-candidates=<n>
     admissible=<k>` from that file; the ledger's set equality with `data/rights/`
     is checked in both directions (each direction with a committed stand-in that
     fails for its own reason), and every `SRC-` id it names resolves against
     `data/sources.json`.
  2. The class vocabulary names **at least six** document classes before the search,
     and every class has at least one candidate row; fewer than six is kill condition
     K1, not a degradation.
  3. Every candidate that is read has a `data/rights/<slug>.json` row committed
     **before** the first page is opened (the ancestry proved in the verify block), the
     row's `taken` cell says what the read will produce, and a read submitted with no
     row, a `refused` row, or a mismatched `SRC-` id is refused by name.
  4. `docs/stic/source-forms.md` carries one pre-registered extraction form per
     question with its accept/reject shape, its `form_sha256` is recomputed by the
     gate, and the second-read protocol is registered as a mechanism whose reader row
     for a non-admissible candidate is refused.
  5. The six committed `no` verdicts in `docs/stic/reference-notes.md` cannot be
     submitted as `prints-rule`: a control submits all six and is refused six times,
     a near-miss (`partial`) is refused, and the corpus pin fails if a `no` line is
     removed. `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
     `rights-pinned=4/4` all hold, and the claim count is `29` at this phase's
     boundary because nothing can be minted before Phase 22's deciding commit.
**Plans**: 3/3 plans complete
**Wave 1**
- [x] 21-01-PLAN.md — the closed list, the dispositions, the inventory and the two new `sources` stats (wave 1)

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 21-02-PLAN.md — the rights rows, the naming-limb corrections and the `docs/RIGHTS.md` scope correction (wave 2, serial in commit after 21-01)
- [x] 21-03-PLAN.md — the frozen forms, the second-read registration and the six-`no` corpus (wave 2, serial in commit after 21-02)
**Tier ceiling**: none - this phase adds no claim.
**Cost**: 1.425 hosted cpu-s against the 21 allowance. The phase expects `reprice` by
construction: the last four boundary movements of the median were -142, +205, +5 and
-1 cpu-s, three larger than its line. The three plans price 0.98 + 0.31 + 0.36 = 1.65,
15.8 percent over the line and inside the 25 percent repricing trigger (1.78125), so
the band imposes nothing; the I5 line at this boundary records `reprice` as the
expected word and not as a consequence of the band.
**Exit**: `exit B — the list is closed, nothing was decided`. The closed list prints
`sources-candidates=9 admissible=2` and `classes-covered=5/6`, with the class
`trade-press-teardown` uncovered. The list was closed by construction; this is not a
negative result. What would unblock it is one document of that class whose identity can
be established at a deciding tier: an identity endpoint or archive that returns such a
document, or an owner act that obtains one.
**K1 and the flip** (D-66): K1's clause fired and its consequence binds the **claim** —
the milestone must not report an unbounded negative — so the list is closed at nine
candidates and the vocabulary stays at six, with no row fabricated to reach it.
`ORACLE-01` is therefore accepted on its own text, and the eleven registry rows over ten
distinct gate names land with the flip in one commit: `gates=133 lines=389`, and
Phase 22's Exit B wording is bounded to the five populated classes and names
`trade-press-teardown` as a class with no candidate. Reversal: a later finder appends a
candidate row, a registry row and a rights row in one commit and re-runs
`classes-covered`; nothing is edited in place.

### Phase 22: Decide What a Source Prints, or Close the List

**Goal**: The four rival display-path rules are either decided from a document the
engine did not produce, with the whole retarget chain in one commit and both settings
pinned, or the document class is closed with a bounded, final negative that retires
six source resolvers and names the D10-VID-08 packet as the only recorded resolver.
**Depends on**: Phase 21 (the `admissible` count, the read dispositions, the frozen form and the second-read mechanism)
**Requirements**: VID-09
**Success Criteria** (what must be TRUE):
  1. The tree is in exactly one of two named exits, decided by printed counts
     (`admissible=0 => B`; `admissible>=1 and prints-rule=0 => B`; `prints-rule>=1 =>
     A`), and the phase record states which in one of the two literal forms.
  2. `data/sources/verdict.json` carries one row per candidate with its disposition,
     `SRC-` id, pdf page, a paraphrase of at most 40 words with no quotation marks, and
     the second-read reference; the second read is a blinded record and a disagreement
     is resolved from the source and counted.
  3. **Exit A only:** the pre-committed enumeration is an ancestor of one deciding
     commit, that commit's file list equals the enumeration in both directions, the
     field's tag moves to the document's tier on a `capture: hashed` source, both
     settings are pinned by one id each building the alternate parameter row
     explicitly, the parameter digest and every snapshot literal move in that commit,
     and at most one `source-expectation` claim cites the field with its standing
     computed by D-50.
  4. **Exit B only:** the diff of `data/profiles/`, `data/expected/ivsn-literals.ids`,
     `data/stic/rules.json`, `data/golden/` and `data/expected/pkg-install-files.ids`
     is empty; C7, C81, C86, C96, C97 and C98 each gain an appended dated resolver line
     and keep their `open` status; `discrepancies.ids` does not move; `claims=29` and
     `provisional=28`.
  5. The project's own records cannot be the deciding source: `reference-notes.md` and
     `rules.json` submitted as deciding are refused by name, and an emulator or wiki
     source is refused by its registry tier. `steps=38`, `faults=238`, `goldens=29`
     hold in both exits.
**Plans**: 3/3 plans complete
- [x] 22-01-PLAN.md — the read pass over the admissible set; the only committed output is `verdict.json` (wave 1)
- [x] 22-02-PLAN.md — the blind second read, one enforced-order pass and its recorded isolation level (wave 2)
- [x] 22-03-PLAN.md — the exit commit: the appended resolver lines, the appended verdict section, the `VID-09` acceptance and its registry rows (wave 3)
**Exit**: exit B — the list is closed, nothing was decided. `admissible=2` and `prints-rule=0` are printed by the `sources` step from `data/sources/candidates.json` and `data/sources/verdict.json`; `W13`'s retarget enumeration is the empty set and no placeholder list is committed.
**Tier ceiling**: Exit B none; Exit A at most one claim, `source-expectation`,
standing computed by D-50. Nothing reaches `measured-hardware`.
**Cost**: 0.310 hosted cpu-s against the 21 allowance, priced at the more expensive
exit. The boundary checkpoint (`4f57439`) recorded `reprice` at 2.27 charged against
21 and required the next phase to price from there; the three plans price 0.31 + 0.31 +
0.04 = 0.66, which is 29.1 percent of that repriced allowance and 2.13 times the
frozen 0.310 line this entry still prints.

### Phase 23: A Way to Look

**Goal**: A person can see and hear their own content's run through one documented,
build-only, operator-local command, without shipping a host and without weakening a
single refusal.
**Depends on**: Nothing (independent of 21 and 22; it feeds Phase 24 only as an exit record)
**Requirements**: TOOL-10
**Success Criteria** (what must be TRUE):
  1. `docs/presenting.md` is committed before `tools/present/` exists, proved by
     `git merge-base --is-ancestor <doc commit> <first tool commit>`; it states the
     command surface, the containment rule, the "operator preview palette, not STIC
     colour data" label, the sentence "a picture or a sound a person judges is never
     evidence", and the statement that the limb is not a D-31 reversal.
  2. The limb writes at most two operator-named files and refuses, each beside its
     positive: an output whose physical parent is inside the work tree except under the
     ignored `refs/` (literal, `..` and symlink spellings), an existing path (left
     byte-identical), and any extension but `.ppm` and `.wav`. Three committed ids run
     on zero-filled files the test makes, never an owner image.
  3. The limb links no runner code: the built artifact imports no `ivs_runner_*`
     symbol, a stand-in that links the runner is rejected, and
     `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` is empty.
     The runner's two owner-content refusal blocks still name exactly the five
     derived-art options, and `frame-ppm-user-content` is still before `ex_create`.
  4. `data/rights/presented-owner-art.json` (`owner-local-only`, `source: null`,
     nothing taken, tokens `presented-art`/`presented-frame`), `rights.ids`,
     `docs/RIGHTS.md` and the naming limb's scope land in one commit, and
     `rights-pinned` stays 4/4.
  5. The limb is build-only and nothing it touches moves:
     `data/expected/pkg-install-files.ids` stays 11 with a `pkg-install` selftest that
     the binary is absent, one `release-assets` case refuses it as an archive member,
     no new binary extension or `.gitignore` line is added, and no frame, audio, trace
     or disassembly artifact is tracked. `steps=38`, `faults=238` and `goldens=29`
     hold, and the claim count is unchanged from the exit the tree is in (`29`/`28`
     on Exit B, `30`/`29` on Exit A).
**Plans**: 2/2 plans complete
**Wave 1**
- [x] 23-01-PLAN.md - wave 1: freeze `docs/presenting.md` alone, with the ancestry proof

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 23-02-PLAN.md - wave 2, three commits: the rights row before any byte, then the tool `ivs-present`
  with its sources list, its two build-only proofs and one process id, then the five remaining
  `runner-process.present.*` ids, the three `present` registry rows and the `TOOL-10` flip with the toy
  mirror
**Tier ceiling**: none - the limb is build-only and its output is operator-local.
**Cost**: 1.335 hosted cpu-s against the 21 allowance; the largest line of the
milestone. Droppable: dropping it returns 1.335 and costs the only owner-visible
deliverable.

### Phase 24: Route, Witness and Close

**Goal**: The milestone closes on a state a stranger can check: the Ubuntu container
gate has actually run with its log copied first, a clean-state limb can see the special
paths `git status` cannot, the packet and ledger are reconciled for the exit taken, and
the release decision is one recomputed line.
**Depends on**: Phases 21, 22 and 23-or-its-drop-record
**Requirements**: EV-09
**Success Criteria** (what must be TRUE):
  1. `docker info` is probed at the phase's start commit; `tools/gate-linux.sh` runs
     with its container, image and volume named `ivs-gate-linux`; `build/gate-linux.log`
     is copied before anything else runs; its summary token string equals the macOS
     gate's byte for byte, or a visible `not run` line with the probe's rc and a carried
     debt row is recorded - never a pass. The `ivs-*` container, image and volume are
     gone afterwards.
  2. A clean-state limb inside the existing `hygiene` step counts named paths from an
     ids file, fails on a planted FIFO for its own stated reason, passes on a cleaned
     tree, and prints its own selftest count. `fifo.in`, `fifo.out` and `two.bin` are
     removed, or each is accepted as debt with the reason and an owner-facing line.
  3. The packet, the ledger and the six resolver rows are reconciled for the exit the
     tree is in: on Exit A the packet says the probe now confirms rather than decides
     and the row stays `not-performed` with `handoffs=9`; on Exit B the packet is named
     the only recorded resolver and the six rows are still `open` with an appended
     pointer.
  4. Every sentence the milestone falsified is corrected inline **and** by an appended
     amendment: `docs/handoffs.md` H16-2, `docs/owner-images.md` "What this route does
     not do", `docs/runner.md`'s "the only way anyone sees the owner's own run", and
     the D11 "state of this host" line made host-independent.
  5. The cost window is recomputed by arithmetic at the close commit and charged
     against the 21 hosted cpu-s allowance with one checkpoint word per phase; the
     release decision is one recomputed line, `RELEASE-OPS.md` (i.4) appended only if
     Phase 23 shipped; and the close record carries the nine sections of
     `GUARDRAILS-v0.5` §7 with the four dispositions this milestone owes.
**Plans**: 3/3 plans complete
**Wave 1**
- [x] 24-01-PLAN.md — the container gate actually run and the `ivs-` naming (wave 1)
- [x] 24-02-PLAN.md — the special-path limb and the three root files (wave 1, different files)

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 24-03-PLAN.md — records, packet/ledger, stale-text sweep, release line, close (wave 2)
**Tier ceiling**: none - the packet is a handoff row and the dispositions are records.
**Cost**: 0.365 hosted cpu-s against the 21 allowance.
## Coverage (v0.5.0)

| Requirement | Phase |
|-------------|-------|
| ORACLE-01 | 21 |
| VID-09 | 22 |
| TOOL-10 | 23 (droppable) |
| EV-09 | 24 |

Mapped: 4/4 v0.5.0 requirements, each to exactly one phase. No orphans, no
duplicates. The droppable phase is 23: dropping it touches no other requirement's
status, and TOOL-10 is recorded `Dropped` with its reversal condition. VID-09's Exit B
is `Complete` on its own stated terms - a bounded, final negative is a result. If
VID-09 takes Exit B **and** TOOL-10 is dropped, kill condition K2 fires: the records
land and the milestone is re-scoped to the variant matrix rather than released.

## Coverage (v0.4.0)

| Requirement | Phase |
|-------------|-------|
| EV-08 | 17 |
| TOOL-02, TOOL-09 | 18 (disassembly limb droppable) |
| VID-07 | 19 |
| VID-08 | 20 |

Mapped: 5/5 v0.4.0 requirements, each to exactly one phase. No orphans, no
duplicates. The droppable limb is Phase 18's `18-03`: dropping it touches no
requirement's status, and TOOL-02 exits with the reduced surface named. Dropping
the trace limb is not authorized - it defers Phase 19 whole to v0.4.1, where
VID-07 is recorded `Deferred` with its reversal condition, never silently lost and
never `Complete`. Phase 19's second exit ("default unchanged, observation
appended, rivals named") is `Complete` for VID-07 on its own stated terms.

## Coverage (v0.3.0)

| Requirement | Phase |
|-------------|-------|
| RTS-01, RTS-02, EV-06, EV-07 | 13 |
| TOOL-07, SCN-03, CPU-06 | 14 |
| TOOL-08 | 15 (droppable) |
| PKG-06 | 16 |

Mapped: 9/9 v0.3.0 requirements, each to exactly one phase. No orphans, no
duplicates. If Phase 15 is dropped, TOOL-08 is recorded `Deferred` with its
reversal condition — never lost, never `Complete`.

## Coverage (v0.2.0 — archived)

| Requirement | Phase |
|-------------|-------|
| EV-01..EV-04 | 9 |
| EV-05, PKG-05, TOOL-04 (narrowed) | 10 |
| TOOL-01 | 11 |
| FMT-01 (narrowed), FMT-04 | 12 (dropped) |

Mapped: 10/10 v0.2.0 requirements; FMT-01 and FMT-04 were dropped at Phase 12's
entry gate and are `Deferred` with their reversal conditions.

## Coverage (v0.1.0 — archived)

| Category | Requirements | Phase |
|----------|--------------|-------|
| Foundations | FND-01..07 | 1 |
| CPU | CPU-01..05 | 2 |
| Core contract | API-01..06 | 2, 3, 4, 5 |
| Memory/loading | MEM-01..05 | 3 |
| Runner | RUN-01..06 | 2, 4 |
| Packaging/CI | PKG-01..04 | 2, 4 |
| Controllers | INP-01..03 | 5 |
| Sound | AUD-01, AUD-02 | 5 |
| Video | VID-01..06 | 6, 8 |
| Scenario | SCN-01, SCN-02 | 7 |
| State/perf | STA-01, STA-02, PRF-01 | 8 |
| Release practice | REL-01 | 8 |

Mapped: 50/50 v0.1.0 requirements, all Complete. No orphans, no duplicates.

## Progress

**v0.1.0 is shipped.** Phases 1 to 8 are complete, archived under
`.planning/milestones/v0.1.0-phases/`, and the release `v0.1.0` is published as a
pre-release on the artifact commit `3fe5373`.

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Evidence, Profile and Rights Foundations | 14/14 | Complete | 2026-11-09 |
| 2. CP-1610 CPU Core | 18/18 | Complete | 2026-11-10 |
| 3. Memory Map, Content Loading and Refusal | 14/14 | Complete | 2026-11-11 |
| 4. Headless Runner and Installed Consumer (Slice 0) | 25 planned / 27 executed | Complete | 2026-11-11 |
| 5. Hand Controllers and PSG Sound | 12/12 | Complete | 2026-11-12 |
| 6. STIC Video First Pass | 14/14 | Complete | 2026-11-12 |
| 7. First Visible Original Scenario | 12/12 | Complete | 2026-11-13 |
| 8. STIC Completion, Save State and Performance Baselines | 21/21 | Complete | 2026-11-24 |

**Milestone audit:** `.planning/milestones/v0.1.0-MILESTONE-AUDIT.md` — status
`tech_debt`: 50/50 requirements, 8/8 phases, 10/10 integration seams, 10/10
end-to-end flows; the debt is the recorded, accepted register, not new gaps.

### v0.2.0 — scoped 2026-11-24 (shipped 2026-11-25)

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 9. Registered Evidence and Gate Cost | 9/9 | Complete    | 2026-11-24 |
| 10. Reachable Runs and Presentation Policy | 6/6 | Complete    | 2026-11-25 |
| 11. Input Record and Replay | 5/5 | Complete    | 2026-11-25 |
| 12. Bank Modes and External Import (conditional) | 0/0 | Dropped (three-phase fallback) | 2026-11-25 |

**v0.2.0 is shipped and archived.** Phases 9 to 11 complete, Phase 12 dropped at
its entry gate, release `v0.2.0` published as a pre-release on the artifact
commit `8f017e7`. Its phase details are collapsed above.

### v0.3.0 — scoped 2026-11-26 (shipped 2026-11-26)

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 13. Rights Ledger and Enforced Claim Ceiling | 5/5 | Complete    | 2026-11-25 |
| 14. Cartridge Route and Real-Content Conformance | 4/4 | Complete    | 2026-11-25 |
| 15. Build-Only Host and the Fake-Frontend Harness | 3/3 | Complete    | 2026-11-26 |
| 16. Owner Route, Claim and Release Posture | 5/5 | Complete    | 2026-11-26 |

**v0.3.0 is shipped and archived:** scoped and detailed by this roadmap on 2026-11-26.
All four phases are executed and verified. Phase 15 was droppable under the pre-authorized fallback and
was delivered inside its priced line, so no degradation clause was triggered.
The milestone adds zero new gate steps, faults or goldens, and at most one claim,
`provisional`.



### v0.5.0 — scoped 2026-11-27, closed 2026-11-28

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 21. The Closed Source Ledger and the Acquisition Contract | 3/3 | Complete | 2026-11-28 |
| 22. Decide What a Source Prints, or Close the List | 3/3 | Complete | 2026-11-28 |
| 23. A Way to Look | 2/2 | Complete | 2026-11-28 |
| 24. Route, Witness and Close | 3/3 | Complete | 2026-11-28 |

**v0.5.0 closed 2026-11-28:** eleven plans, four phases, zero new gate steps,
faults or goldens, `claims ∈ {29,30}` conditional on the exit, and 3.435 of the 21
hosted cpu-s allowance recomputed from the four phase prices
(`1.425 + 0.310 + 1.335 + 0.365`). This block is reconciled with the authoritative
phase table above at the v0.5.0 close (plan 24-03), and the four rows above are the same four
rows as that table: all four phases `Complete` on 2026-11-28.
