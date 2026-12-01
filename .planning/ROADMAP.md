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
rules apart and correctly refused to prefer a setting. v0.5.0 asked the one question left that neither a fit nor the owner's hardware could answer: does a document the engine did not produce print the rule? It answered no — the document class is closed, `prints-rule=0`, and the hardware packet is the only recorded resolver. v0.6.0 turns to what that leaves: the profile's 48 `unknown-default-chosen` fields are still assumptions nothing in the tree can test, and the retarget table is a hand-written search. It measures them against predictions frozen before the run, prints what moved — including when nothing did — and makes a retarget read a ledger row instead of a search.

This file is a **rolling roadmap**: a recommendation register, labelled `[REC]`,
re-triaged at every milestone opening per `.planning/ops/MILESTONE-RITUAL.md`.
It is not a promise and not a requirement list — requirements are minted per
milestone in `.planning/REQUIREMENTS.md`. Archived milestone roadmaps live under
`.planning/milestones/<version>-ROADMAP.md` and are append-only.

**Every row names what gates it.** An item with no named gate is a wish.

## Horizons

### Near — v0.7.0 "Playable through Frontends"

Opened 2026-11-30, immediately after v0.6.0 shipped. **Chosen by the owner's direction** ("it
shouldn't be hard for us to get this working with RetroArch"), captured as
`.planning/seeds/frontend-adapters.md`; the milestone-choice fan-out was collapsed by that decision,
and the upstream scoping pass (`.planning/research/v0.7.0-scoping-frontends.md`) turned it into the
phase shape. Phases continue the numbering at **30**. Obeyable set: `.planning/ops/GUARDRAILS-v0.7.md`.

**Why this one, in one line:** the core is already the shape a libretro core wants — bytes in, bytes
out, no file I/O, a frame-event stop, deterministic digests — so what is missing is a **conforming**
adapter, a **content story that embeds no rights-bearing byte**, and a harness independent of the
adapter's author; the owner's own two cores measure the split at a 543-line adapter against a
5,718-line harness.

| # | Phase | Goal | Requirement | Gate |
|---|-------|------|-------------|------|
| 30 | The Owed First Phase | `TOOL-14`'s per-family separability sweep (restored by D-76) and the history pin regenerated from a full scan (the v0.6.0 close §8 lesson) | TOOL-14, EV-11 | **A measurement and a mechanism:** `sweep=<n> families measured=<n> differed=<k>` from the generated table; `history-scan=incremental baseline=<sha> scanned=<n> new=0` with a planted-finding stand-in |
| 31 | A Conforming Core and Its Metadata | The `MODULE` target over the unchanged static core, the `retro_*` surface, the project-authored ABI declaration, the export/import/shape pins, the 31-bit input mapping, `retro_serialize*` over IVSN, the `.info` under test | FE-01 | **Two pins, both directions, plus a shape pin:** `libretro-abi exported=25/25 extra=0 missing=0`, `libretro-imports outside=0`, `libretro-abi-shape <n>/<n>`, `libretro-input mapped=31/31 unmapped=0`; the module dlopens and runs one frame |
| 32 | The Content Envelope and the Fake Frontend | The system-directory envelope, the named refusal matrix with per-case interposition counts, the full fake frontend, and `docs/libretro.md` | FE-02 | **A named refusal, counted:** `libretro-refusals named=6/6 intercepted=<n>`; `libretro-cases=<n>/<n>`; `libretro-info keys=<n>/<n> unknown=0`; `libretro-state roundtrip=1 determinism=1 cross-build=refused` |
| 33 | The Second Frontend, the Doc and the Close | A bounded read of LibFuturo's interface and licence **before** any use, the recorded decision, the unmeasured list, the `H30-1` handoff row, the close | FE-03 | **A decision and a ledger:** `frontend-decision=served-by-the-conforming-core` (or `second-adapter-deferred:D13`), `handoffs=10`, `claims=29 provisional=28` with its condition on the same line |

**Cost:** ≈**3.95** hosted cpu-s of the 5.6 hard ceiling (70.5 %, room 1.65), priced per unit and per
phase in the scoping record §2.3. No lever at the opening; three pre-committed levers named with their
measured savings.

**Droppable:** Phase 33 (C8), if LibFuturo's interface has no public description — the decision then
lands in the opening commit as an `[UNK]`. **Not droppable:** 31 (the only evidence independent of the
harness) and 32 (without it the adapter's only evidence is its own source).

**Entry gate.** `GUARDRAILS-v0.7.md` is the file `INDEX.md` points at; this horizon names the phases
and the droppable one; `REQUIREMENTS.md` carries the four requirements and the traceability table; the
tree is clean with one worktree and no stashes; `hygiene.sh --history` reads `new=0` against the pin's
baseline; both shells and the container gate are green at the opening commit.

### Shipped — v0.6.0 "Every Unknown Measured" (closed and archived 2026-11-30)

Selected 2026-11-28 by a four-lens fan-out and a **separate** five-point upstream scoping pass
(`.planning/MILESTONE-CONTEXT.md`; the five scoping outputs are frozen in
`.planning/research/v0.6.0-scoping-*.md`). Phases continue the numbering at **25**.

**Why this one, in one line:** v0.5.0 closed the document class instead of finding a rule
(`prints-rule=0`, `claims=29`, nothing decided), so D10 is the only recorded resolver and the
profile's **48 `unknown-default-chosen` fields** are still assumptions nothing in the tree can
test; v0.6.0 measures them against predictions frozen **before** the run and prints what moved —
including when nothing did.

| # | Phase | Goal | Requirement | Gate |
|---|-------|------|-------------|------|
| 25 | The Applicability Vocabulary | Two closed three-word vocabularies (applicability, discharge) with denotation pins, a `profile-dependents` kind inside the existing `profile` step, Q1/Q2's mechanisms, the two rights refusals, and F-12's bounded directory read | TOOL-12 | **A closed vocabulary with a mechanism**: `denotation=3/3` pairs, a stand-in per refusal value, and a consulted-count limb so an empty comparison cannot read as agreement. **A measured host condition:** the planted-FIFO stand-in refuses by name (`fifo-refused=1`) |
| 26 | Classify, and Freeze What Each Measurement Must Show | All 48 fields in exactly one class with evidence, discharge and pointer; inertness proved by a generator read; the four policy refusals; one adjudicated row; one prediction row per measurable field, sha256-pinned **before** any variant runs | TOOL-13 | **A frozen oracle before its measurement** (W19): the prediction set is an ancestor of the first measurement commit, proved with `git merge-base --is-ancestor`. **Arithmetic:** `partition=48/48` recomputed, never asserted |
| 27 | **The Measured Set** *(the milestone's point)* | One build-tree variant-profile probe (one canary variant, dev preset, inside `c-build`), and every frozen prediction run against the machine with per-field deltas recorded | TOOL-11 | **Liveness, not acceptance**: `live=<n>` counts mutations found in the generated table, because the generators accepted both probe mutations with no range objection. **A falsifier legal in both directions**: the stand-in pair proves `differ=0` and `differ=1` can both be reported |
| 28 | The Per-Family Sweep | *(dropped at the opening, D-73)* separability of fields within a family | TOOL-14 *(Deferred)* | **Cost:** 1.05 hosted cpu-s puts the milestone at 6.12 = 109.3 % of the 5.6 hard ceiling. Reversal: measured charge at Phase 27's close ≤ 4.55 |
| 29 | Count, Defer, and Make the Retarget Table a Lookup | Every field this tree cannot measure is counted and named with its reversal condition; W1's hand-search becomes a generated 48-row lookup; the milestone closes in a state a stranger can check | EV-10 | **A named count and a named file:** `deferred-named=<m>` equals Phase 26's `deferred`, `lookup-rows=48` is read from the file the lookup reads. **W16:** the container gate ran with its log copied first, or a visible `not run: <reason>` |

**Rationale for the order, in one line each:** **25** first because every later row is written in its
two vocabularies and a ledger without them invents a fourth dialect (lesson 31); **26** second because
a prediction written after its measurement cannot be told from a fit (lesson 19); **27** is the
milestone's point; **29** last because a lookup with missing rows reads as "no dependents" — Q1's
defect at the last mile. **28** is dropped by arithmetic, not preference.

**Entry gate.** Eight conditions, all checkable by a stranger, listed in `GUARDRAILS-v0.6` §5.1: the
two owed hosted rows are in `.planning/ci-runs.tsv` and the window is printed; the v0.5.0 release
decision is one line; the opening commit is merged with its push run recorded; `GUARDRAILS-v0.6` is
the file `INDEX.md` points at; this horizon names the phases and the drop; `REQUIREMENTS.md` carries
the five requirements and the traceability table; the tree is clean with one worktree and no stashes.

**Droppable:** Phase 28, dropped at the opening (D-73); restoring it needs the measured headroom
named above. **Not droppable:** 25's vocabulary (every later row is written in it) and 27's
measurement (the milestone's point).

**Kill conditions:** **K1** the all-zero ledger — every count green and nothing measured; caught by
`live=<n>`, the falsifier stand-in pair, the consulted-count limb and the close's `measured=<n> of 48`
sentence. **K2** Phase 27 fails: the milestone has produced a better-worded retarget table and the
close says exactly that. **K3** the 5.6 hosted ceiling is crossed: the pre-committed lever order
decides, and no check, oracle, golden or pinned-default test is ever the lever.

**Correction appended 2026-11-28 (re-triage, not an edit of the archived v0.5.0 roadmap).** The
previous TOOL-11 row named two gates that cannot fail, both measured at this opening: its
"test-only generated table builds under both presets without a third configuration" is satisfied
**twelve times** by existing generators (and a thirteenth was built by the scoping pass in 1.21 s),
and its "measured dependents list differs from Phase 19's predictions" has a live surface of **2 of
the 48 fields**, one 16-cell matrix of which was already confirmed before the run. Both are replaced
by W19's count falsifier, which is legal in both directions. `D-52`'s trigger is therefore retired
**as a milestone gate**; it remains a valid reversal condition for the inspection surface it was
written about.
### Mid — the next two or three milestones `[REC]` (re-triaged 2026-11-28, at the v0.6.0 opening)

Re-triaged, not appended. Rows are ordered by what the project can actually finish, and every gate
below is the gate the tree supports today, not the gate a prior entry wished for.

| Candidate milestone | Delivers | Gate |
|---|---|---|
| **The next real-content cause** (TOOL-04 remainder) | Whatever the owner-local D11 route names as the next black-screen cause after `$0020`, pinned and retargeted | **Owner-local images present in the ignored `refs/` and D11 authorised** — an owner act, not delegated (`AUTONOMY.md` §1). Such a run mints no claim; D10 remains the resolver for the display rules |
| **A playable original program, end to end** | One project-authored program, text only, built in-tree, driven by a committed logical-input log through the build-only shim, exercising CPU, STIC, PSG and both controllers | **D-49** (no prebuilt host ships) and the claim ceiling — `playable-guest-progress`, provisional, "for this original program only" (CL-0023). Two gate renegotiations first: it needs a new golden (`goldens=29` is a standing invariant) and a **committed** `.ivsl`, which `docs/formats/ivsl-v1.md` currently forbids by policy |
| **The reader cartridge** — a project-authored D10 measurement kit, **raised at the v0.6.0 opening and not taken** | The owner could perform D10 on their own console, starting with `D10-VID-08`, the only recorded resolver for the display path; 20 pending resolvers become performable | **An owner act that has never been performed**, and an instrument that cannot be validated without the hardware it measures (chicken-and-egg between the cartridge and the rules it exists to discriminate). Reversal: an owner statement that D10 will be performed, plus a prototype whose self-check can fail in-tree against a committed stand-in |
| **Every Unknown Measured, part two** — the fields v0.6.0 defers | The deferred fields bound to a named witness or shown inert, if v0.6.0's ledger leaves a meaningful measurable remainder | **`partition=48/48`'s `deferred=<m>`** and the missing mechanism each row names. If v0.6.0 defers few, this is a phase; if it defers many, the missing mechanism (a params-injection seam, R9) is the real milestone and needs its own decision |
| **Variant profiles** (VAR-01..04) | Alias vs distinct profile decided by image comparison; the first profiles beyond the family-level 2609 NTSC | User-supplied system images plus a per-image rights review and a `cleared` row with a `basis` decision id; **PAL has no evidence at all** and stays `[UNK]`, not a plan. v0.6.0's variant-profile table is the instrument VAR-01 needs, which is why this row moves up |
| **Content formats with persistence** (FMT-02, FMT-03) | Intellicart/CC3/JLP/LTO Flash shapes and their persistence; a hash-keyed content database | A rights review per format, and a persistence story that reverses OQ8. Larger than one milestone and still rights-gated |
| **Bank modes as profile data** (FMT-01, narrowed) — **mis-gated, and now parked** | A typed refusal for every bank mode the profile does not name, one generated original fixture per accepted mode | **`data/rights/bank-modes.json` reads `disposition: refused`.** The row is inadmissible as written: the first gate is an **owner rights reversal of that ledger row**. Parked rather than listed as schedulable, because a mid-horizon slot invites a plan written against a `refused` row |
| **Scheduled fuzzing and extended sanitizers** (TOOL-05) | A recurring robustness class the one headless job does not catch | A named failure class that no current gate step catches; the out-of-gate libFuzzer target exists, so the trigger is a failing case found on demand |
| **A shipped host** (D-49 reversal) | The libretro-shaped shim installed, a prebuilt binary obtainable, core-info strings | Reverses D-49: it moves the eleven-file prefix, needs a rights row for core-info strings, and puts the trademark in a binary. Not taken without an owner instruction. Moved to the long horizon |

**Rows that left the mid horizon, and why:** "Evidence and record debt alone" is **deleted as a
candidate**, not because the debt is unreal but because it is now *assigned* — v0.5.0's close booked
the mechanism rows into v0.6.0's records pass by name and v0.6.0's opening dispositions the rest in
`STATE.md`, so keeping it as a horizon row would let the same work be "chosen" twice. "A shipped
host" moved to long for the reason in its row. The second frontend / LibFuturo adapter (TOOL-03)
remains gated on D13 and on a consumer that does not exist.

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

<details open>
<summary>🚧 v0.7.0 Playable through Frontends (Phases 30 to 33) — scoped 2026-11-30</summary>

- [x] Phase 30: The Owed First Phase — TOOL-14 (restored), EV-11 — complete 2026-11-30 (`TOOL-14` and
  `EV-11` `Complete`; measured cost 4.62 hosted cpu-s against a frozen 1.05 — `lever-required`)
- [x] Phase 31: A Conforming Core and Its Metadata — FE-01 — complete 2026-12-01 (3 of 3 summaries;
  `gates=171 lines=502`, `rights=22 rights-cleared=2`, exit line printed from the gate's own TAP file;
  measured cost 3.94 hosted cpu-s against a frozen 1.63 — `lever-required`, and the phase did not land
  inside its price)
- [x] Phase 32: The Content Envelope and the Fake Frontend — FE-02 — **complete 2026-12-01**, verified `passed` 21/21, then the code review's 2 Critical + 5 Warning findings closed in their own commits (`32-REVIEW-FIX.md`); measured 2.06-2.08 hosted cpu-s against a frozen 1.19 — `lever-required`, and the phase did not land inside its price
- [x] Phase 33: The Second Frontend, the Doc and the Close — FE-03 — **complete 2026-12-01**, verified `passed` 10/10; the bounded read returned `not-libretro-shaped`, so `frontend-decision=second-adapter-deferred:D13` on D-13's own condition; `handoffs 9 → 10`

</details>

<details>
<summary>✅ v0.6.0 Every Unknown Measured (Phases 25 to 29) — SHIPPED and archived 2026-11-30</summary>

- [x] Phase 25: The Applicability Vocabulary (3 plans) — TOOL-12 — complete 2026-11-29, verified `passed` 7/7 at `2b3cb95a`
- [x] Phase 26: Classify, and Freeze What Each Measurement Must Show (3 plans) — TOOL-13 — complete 2026-11-29, verified `passed` 7/7 at `8eb11aab`
- [x] Phase 27: The Measured Set (4 plans) — TOOL-11 · **the milestone's point** — complete 2026-11-30, verified `passed` 48/48 at `2860d7c7`
- [ ] Phase 28: The Per-Family Sweep — **DROPPED at the opening** (D-73); TOOL-14 `Deferred`
- [x] Phase 29: Count, Defer, and Make the Retarget Table a Lookup (3 plans) — EV-10 — complete 2026-11-30 at `e13f734d` (3 of 3 summaries; the close record is `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md`)

</details>

<details>
<summary>✅ v0.5.0 The Source Verdict and the Way to Look (Phases 21 to 24) — SHIPPED 2026-11-28</summary>

- [x] Phase 21: The Closed Source Ledger and the Acquisition Contract (3/3 plans) — completed 2026-11-28
- [x] Phase 22: Decide What a Source Prints, or Close the List (3/3 plans) — completed 2026-11-28
- [x] Phase 23: A Way to Look (2/2 plans) — completed 2026-11-28
- [x] Phase 24: Route, Witness and Close (3/3 plans) — completed 2026-11-28

</details>

**The open milestone is v0.6.0 “Every Unknown Measured”**, scoped by this roadmap on
2026-11-28 and not started. v0.5.0 was **archived** on 2026-11-28: the milestone record is
`.planning/milestones/v0.5.0-ROADMAP.md`, its requirements `v0.5.0-REQUIREMENTS.md`, its frozen
scope `v0.5.0-CONTEXT.md`, its four phase directories under `v0.5.0-phases/`, and the close record
`v0.5.0-MILESTONE-CLOSE.md`. Eleven plans over four phases, `claims=29 provisional=28`, and 3.435
of the 21 hosted cpu-s allowance priced. v0.6.0 continues the numbering at 25, **drops Phase 28 at
the opening** (D-73), mints no claim, adds zero new gate steps, faults or goldens, and prices
**5.07** of the allowance — 90.5 percent of the 5.6 hard ceiling.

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
| D-67 A variant profile lives only in a build-tree scratch root; one canary variant; no params-injection seam | Architecture + cost | Delegated decision 2026-11-28 | Phase 27 (adopted at the opening) |
| D-68 The applicability and discharge vocabularies are closed at three words each, with denotation pins | Evidence + architecture | Delegated decision 2026-11-28 | Phase 25 |
| D-69 A prediction is committed and pinned before its run; a difference is an appended deviation; the falsifier is a count legal in both directions | Evidence | Delegated decision 2026-11-28 | Phase 26 |
| D-70 v0.6.0 mints no claim; the pair is printed with its condition; every artifact is tier none | Evidence + rights | Delegated decision 2026-11-28 | Every phase |
| D-71 W1's hand-written retarget search is retired only by `lookup-rows=48` | Architecture | Delegated decision 2026-11-28 | Phase 29 (C7) |
| D-72 v0.6.0 writes no rights row, opens no source page and records no owner-image identity | Rights | Delegated decision 2026-11-28 | Every phase |
| D-73 Phase 28 is dropped at the opening by arithmetic (6.12 > 5.6) | Architecture + CI | Delegated decision 2026-11-28 | Phase 27's close (reversal condition) |
| D-74 Three records-debt rows are owed now; the other 31 keep their owners | Records | Delegated decision 2026-11-28 | Phase 25 / the opening commit |
| OQ8 Snapshot persistence policy | Architecture | Delegated decision (Phase 8) | Done |
| OQ11 Performance targets | Architecture | Delegated decision (PRF-01 sets none) | Done |

## Phase Details

**Milestone v0.6.0 "Every Unknown Measured".** The phase shape, exit lines, decisions (D-67 to D-74),
verification strategy, tier ceilings and risks are frozen in `.planning/MILESTONE-CONTEXT.md`; the
retarget table and the definition of done are `.planning/ops/GUARDRAILS-v0.6.md`; the requirement-to-
mechanism matrix is `.planning/research/v0.6.0-scoping-verification.md`. The frozen plan count is
**thirteen**: 3 + 3 + 4 + 3, over nine waves.

Seven rules hold across every phase below. **Zero new gate steps, faults or goldens:** `steps=38`,
`faults=238`, `goldens=29` stay, and every capability lands as an id inside an existing suite, a
consolidated control, an in-step selftest or a registry row. **`prefix-files` stays 11**,
`rights-pinned=4/4` and `handoffs=9` stay, and `data/profiles/` gains no profile file. **The
milestone mints no claim:** `claims=29 provisional=28` is printed with its condition on the same
line (W14′). **A prediction precedes its measurement** and a difference is an appended deviation
(W19). **Liveness is measured, not assumed:** a variant's mutation must be found in the generated
table, and a compared count of zero is a gate failure. **A blank is a refusal, never agreement**
(W23). **Every count gate names the file it counts and every baseline names the plan's own start
commit sha** (D-56, lesson 32).

**Depends on:** `25 -> 26 -> 27 -> 29` is the critical path. **Droppable:** Phase 28, dropped at the
opening by arithmetic (D-73). **Not droppable:** 25's vocabulary and 27's measurement. **Entry
gate:** the eight conditions in `GUARDRAILS-v0.6` §5.1. **The milestone's single point of failure:**
Phase 27 — if it fails, the milestone delivers a better-worded retarget table and the close must say
so.

**Cost:** the allowance is 21 hosted cpu-s carried forward as a standing constant (D-58), hard
ceiling **5.6**, and the **ceiling** is the binding constraint. This milestone prices **5.07**
(25 = 1.01, 26 = 1.18, 27 = 2.74, 29 = 0.14) — 24.1 % of the allowance and **90.5 % of the
ceiling** — with Phase 28's 1.05 excluded by the drop. The naive mechanism (a per-variant
regeneration under both presets) is 81.2 hosted cpu-s, 1,450 % of the ceiling. A phase is priced
from an alternated local measurement times 1.675 and the hosted row is recorded to monitor, not to
decide (D-55).

### Phase 30: The Owed First Phase

**Goal**: Discharge the two obligations two records booked into "the next milestone's first phase":
`TOOL-14`'s per-family separability sweep (D-76) and the history pin regenerated from a full scan with
an incremental baseline (the v0.6.0 close §8).
**Requirement**: TOOL-14 (restored), EV-11
**Depends on**: nothing (first phase of v0.7.0)
**Exit line**: `-- profile pass … sweep=<n> families measured=<n> differed=<k>` plus
`history-scan=incremental baseline=<10-hex> scanned=<n> new=0`
**Success criteria**: (1) the sweep measures each family's fields against their frozen predictions and
prints what moved, with a `differed>0` branch reachable; (2) the history pin is regenerated from a full
scan, carries `scanned-through=<sha>`, and a planted home-path commit after the baseline is reported as
new while the baseline's own findings are not; (3) `TOOL-14` leaves `Deferred`; (4) the gate shape does
not move (I15).
**Tier ceiling**: none. **Cost**: 1.05 hosted cpu-s (18.8 % of 5.6) — **frozen, and exceeded by the
measurement: the phase's charge is 4.62 hosted cpu-s (`3.03 + 1.59`), 4.4 times the price, which takes
the milestone to 7.52 = 134.3 % of the ceiling. The checkpoint word is `lever-required` and the three
candidate levers are named in `.planning/CI-EFFICIENCY.md` ("2026-11-30 — Phase 30 close").**
**Measured by 30-01**: the sweep limb costs **0.019 hosted cpu-s** per gate run (0.0113 local, median of
10, resource child cpu); the **eight selftest cases add 3.01 hosted** (1.80 local, median of three
alternated pairs against a zero-case inventory) because each case spawns a full child `profile.sh` run —
eight PRE-EXISTING cases measured the same way cost 1.75 local, so the harness's unit cost is 0.219 local
per case and the plan's 0.02-0.05 estimate was 4-10x low. The frozen 1.05 covers the limb and not the
cases; the overrun is recorded in `30-01-SUMMARY.md`, and the case count was held because eight
`profile-sweep` registry rows are pinned by that plan's own verify. The phase's charge against 5.6 is
30-02's to state.
**Plans**: 2, two waves.

- [x] `30-01` the per-family separability sweep and its registry rows (wave 1) — complete 2026-11-30,
  `TOOL-14` `Complete`, `gates=169 lines=499`, `profile-selftest=65/65`
- [x] `30-02` the history pin's regeneration, its incremental limb and its stand-in pair (wave 2, atomic
  shape **A15**, dependent on 30-01 because the pin's `scanned-through=<sha>` is a claim about a tree
  that a concurrent commit would falsify) — complete 2026-11-30, `EV-11` `Complete`,
  `history-scan=incremental baseline=e7db6980 scanned=1 new=0`, pin 26 pairs = the full scan's finding
  set in both directions, `selftest 10/10`

### Phase 31: A Conforming Core and Its Metadata

**Goal**: A `MODULE` target over the unchanged static core with the whole `retro_*` surface, a
project-authored ABI declaration, the export/import/shape pins, the 31-bit input mapping, and the
`.info` under test.
**Requirement**: FE-01
**Depends on**: Phase 30 (the opening commit's counts)
**Exit line**: `libretro-abi exported=25/25 extra=0 missing=0 libretro-imports allowed=<n> outside=0
libretro-abi-shape <n>/<n> libretro-input mapped=31/31 unmapped=0`
**Success criteria**: (1) the exported set is generated from a committed ids file and checked in both
directions; (2) sizes/offsets/enum values are pinned in a second file and compared by a case (W24);
(3) the module dlopens and runs one frame; (4) `pkg-install-files=11` and `binaries-listed=0` unmoved
(I16); (5) no vendored header and no copied constant table (R17).
**Tier ceiling**: none. **Cost**: 1.63 hosted cpu-s (29.1 %). The milestone's remaining room at this
phase's start is **0.98** hosted cpu-s against the 5.6 ceiling (`STATE.md`, the Phase 30 checkpoint), so
the plan prices from its own start commit and takes **lever 1** — the four pin cases run inside one
`runner-process` suite with **eight child spawns per preset**, and the input case spawns none.
**Plans**: 3, three waves.
Atomic shape **A12**. The third wave is a correction to the two-wave shape
scoped at the opening, and the reason is checkable: A12's registry rows are `mutant` rows, and
`tools/check/steps/important-gates.sh:231-234` resolves a `mutant` id out of `data/expected/tests/*.ids`,
so a row cannot land in the same wave as the case that creates its id. All three commits stay green; the
halves that must be atomic (the list and the object; the rows and the requirement's status) are atomic
within 31-01 and 31-03 respectively.
**Measured cost: 3.94 hosted cpu-s against the frozen 1.63 — `lever-required`, and the phase did NOT
land inside its price.** The arithmetic is `1.31` (31-01, predicted 0.30) `+ 2.61` (31-02, predicted
0.55) `+ 0.02` (31-03, predicted 0.15) `= 3.94`, which is 2.42 times the frozen price and **2.96 over
the 0.98 the milestone had left** at this phase's start. The milestone's charge recomputes to
`4.62` (Phase 30) `+ 3.94` `= 8.56` hosted cpu-s of the 5.6 hard ceiling (**152.9 %**, room
**−2.96**). Two causes, both measured rather than guessed: a duplicate compile of
`runner/frame_export.c` (removed by one shared `OBJECT` library, which took 31-01 from 3.74 to 1.31) and
a case count of twelve child spawns per preset where the plan priced eight (31-02). 31-03 added records
and mirrors only — no case, no step — and its three pure checkers moved `+0.01` local cpu-s in total,
which is inside their own measurement noise.

- [x] `31-01` the `MODULE` target over the unchanged static core, the project-authored 25-entry
declaration, the export-list generation and the three ids files (wave 1, A12's first third) — the shape
file and the 31-bit input table land here too, each with its own comparison script — **complete
2026-12-01 at `033231fa`**, gate PASS under `sh` and `dash`; measured 1.31 hosted cpu-s against the
plan's predicted 0.30 (see `.planning/phases/31-a-conforming-core-and-its-metadata/31-01-SUMMARY.md`)
- [x] `31-02` the four pin cases and their three `judge` stand-ins inside the existing `runner-process`
suite, each printing its exit token as a `# --` TAP comment (wave 2, A12's second third, depends on 31-01)
— **complete 2026-12-01 at `de1218d6`**, gate PASS under `sh` and `dash`, `steps=38` `faults=238`
`goldens=29` `controls=420` `prefix-files=11` `handoffs=9` unmoved and `tests-expected` 5126 → **5140**
(recomputed, `7 × 2`); `runner-process` ids 173 → **180**; measured **2.61** hosted cpu-s against the
plan's predicted 0.55, because the twelve added children per preset cost 0.78 local each pair rather
than the eight the plan priced — the lever that would have to be taken is named in
`.planning/phases/31-a-conforming-core-and-its-metadata/31-02-SUMMARY.md`
- [x] `31-03` the registry rows under `libretro-abi` and `libretro-input`, the eleven toy mirrors, the
rights row for the `.info` that Phase 32 will land, the records and the phase's exit line (wave 3, A12's
third third, depends on 31-01 and 31-02) — **complete 2026-12-01**, gate PASS under `sh` and `dash`,
`gates` 169 → **171** and `lines` 499 → **502** (recomputed), `rights` 21 → **22** and `rights-cleared`
1 → **2**, `FE-01` **Complete** in the same commit as its three rows, the eleven toy registries and the
ten toy count files recomputed from their own trees, `steps=38` `faults=238` `goldens=29`
`controls=420` `prefix-files=11` `handoffs=9` `binaries-listed=0` unmoved and `tests-expected=5140`;
measured **0.02** hosted cpu-s against the plan's predicted 0.15 (see
`.planning/phases/31-a-conforming-core-and-its-metadata/31-03-SUMMARY.md`)

> **Correction appended 2026-12-01 (plan 32-03), under the block and not into it:** the two lines above
> print `tests-expected=5140`, and the file computed **2572 × 2 = 5144** at that close — the two
> `31-REVIEW-FIX` ids × the two presets. `31-REVIEW-FIX.md`'s "Figures that moved" table already carries
> 5144, so the two records disagreed and this note is the reconciliation. The `5140` was written from a
> plan's **prediction rather than recomputed** from the file, which is `PLAN-LESSONS.md` lesson 32's
> clause 2 in its planning form: a figure a correct implementation cannot satisfy because the baseline
> was quoted instead of measured. The phase's own words are left exactly as printed. **No current figure
> is given here on purpose** — the file's count moves with every phase that appends an id, and Phase
> 32's own two plans moved it twice, so the command is the durable thing: `awk '!/^#/ && NF' data/expected/tests/*.ids | wc -l`, times the two presets. Every
> gate line carries the value as `tests-expected=`, printed by the step that computes it, and that is
> where a reader should read it. There is **no gate mechanism** that would have caught this: the gate
> compares executed to expected within a run, never a record against the file.

### Phase 32: The Content Envelope and the Fake Frontend

**Goal**: The system-directory envelope (EXEC + GROM from the frontend's system directory, cartridge
from the content path), the named refusal matrix with per-case interposition counts, the full fake
frontend, and `docs/libretro.md`.
**Requirement**: FE-02
**Depends on**: Phase 31
**Exit line**: `libretro-refusals named=6/6 intercepted=<n> libretro-cases=<n>/<n>
libretro-info keys=<n>/<n> unknown=0 libretro-state roundtrip=1 determinism=1 cross-build=refused`
**Success criteria**: (1) every absence is refused by name and each case prints the calls it actually
interposed (W25); (2) the 31 controller bits are mapped or declared `unmapped: <reason>` (I17);
(3) the `.info`'s keys are committed data, parsed and compared (W26); (4) no EXEC, GROM, cartridge or
palette is embedded anywhere (D-78, R18); (5) the harness is independent of the adapter's author.
**Tier ceiling**: none. **Cost**: 1.19 hosted cpu-s (21.3 %).
**Plans**: 3, two waves. Atomic shape **A13**.

- [x] `32-01` the typed content reader and the named refusal matrix — `host/libretro/ivs_libretro.c`'s
reader becomes a typed outcome, `tests/ivs_libretro_refusals.c` includes the adapter and counts calls on
its own planted path, the probe gains `--mode frame|av|input|state` and the system-info line, and
`data/expected/libretro-refusals.ids` / `libretro-state.ids` are the two new pins (wave 1, A13's first
third) — **complete 2026-12-01**, gate PASS under `sh` and `dash`, `tests-expected` 5144 → **5154**
(recomputed, `5 ids × 2`), `runner-process.ids` 180 → **187**; measured **1.81** hosted cpu-s against
the plan's predicted share of 1.19 (see `32-01-SUMMARY.md`)
- [x] `32-02` the tracked `.info`, its closed-vocabulary pin and the checker that reads keys from the pin,
plus the `libretro-cases` view and two `mutant` registry rows (wave 2, A13's second third, depends on
32-01) — **complete 2026-12-01**, gate PASS under `sh` and `dash`, `tests-expected` 5154 → **5160**
(recomputed, `3 ids × 2`), `rights-pinned` 4 → **5**, `gates` 171 → **173** and `lines` 502 → **504**
(recomputed from the registry), `keys` 0 → **17**; measured **0.25** hosted cpu-s against the plan's
predicted 0.55 (see `32-02-SUMMARY.md`)
- [x] `32-03` `docs/libretro.md` written complete and put **inside** the rights naming scan, with one
control overlay proving the new scope live, and the phase's two record corrections (wave 2, A13's third
third, depends on 32-01) — **complete 2026-12-01**, `docs` 68 → **69** (recomputed by
`tools/check/steps/text.sh`), the naming page set 11 → **12**, `controls=420` **unmoved** (the control
gains a limb, not an id), `rights-pinned` **not asserted here** (32-02 owns the 4 → 5 move); predicted
**0.02** hosted cpu-s and recorded as **predicted** — this plan adds no child process, so the alternated
protocol has no child to price (see `32-03-SUMMARY.md`)

**The phase's exit line is the boundary's to print**, after both wave-2 plans are committed: it is a view
of two presets' TAP files, recomputed at that moment from `data/expected/libretro-refusals.ids`,
`data/expected/tests/runner-process.ids`, `data/expected/libretro-info.ids` and the results file. No plan
of this phase claims it, because 32-02 and 32-03 run in the same wave.

**Two rules the page carries have no mechanism, and they are recorded as such** (W22 requires every rule
row to state `gate`, `review` or `none` with a pointer; lesson 31 is why a rule with no mechanism is
quoted rather than obeyed):

| rule | disposition | pointer |
|---|---|---|
| the page states no count literal and transcribes no key table | `review` | `docs/libretro.md`'s `## The metadata file`, and the header of `data/expected/libretro-info.ids` |
| the page names `H30-1` by id only and writes no procedure | `review` | `docs/handoffs.md` and Phase 33's `A14` row |

**No gate mechanism backs either row.** The only two automated limbs this page has are the `text` step's
claim-word list (every claim-word line carries `[nc]`) and the `files` step's rights naming scan (the page
joined it at 11 → 12); neither can see a count literal or a written procedure, so a later reader must not
mistake these `review` rows for checks.

### Phase 33: The Second Frontend, the Doc and the Close

**Goal**: A bounded read of LibFuturo's interface and licence **before** any use, the recorded decision,
the unmeasured list, the `H30-1` handoff row, and the milestone close.
**Requirement**: FE-03
**Depends on**: Phases 31 and 32
**Exit line**: `frontend-decision=served-by-the-conforming-core` (or `second-adapter-deferred:D13`),
`handoffs=10`, `claims=29 provisional=28   # …` with its condition on the same line.
**Success criteria**: (1) the `SRC-` id and rights row precede the read (W12.1); (2) the decision is one
recorded line with its reversal; (3) `docs/libretro.md` names what is **unmeasured**; (4) `H30-1` is a
handoff row with `evidence: none` and a gate-checked precondition (W27); (5) the close is written as the
state a stranger can verify, with one recomputed release line.
**Droppable (C8)**: if the interface has no public description, the decision lands in the opening commit
as an `[UNK]` and the doc and handoff row move into Phase 32.
**Tier ceiling**: none. **Cost**: 0.08 hosted cpu-s (1.4 %).
**Plans**: 1, one wave. Atomic shape **A14**.

| plan | wave | what it moves |
|---|---|---|
| 33-01 | 1 | the bounded read under a committed rights row (`sources` 17 → 18, `rights` 22 → 23, `rights-cleared` 2 → 3); the decision (`frontend-decision=second-adapter-deferred:D13`, `D-79`); the `H30-1` handoff row with its five mirrors (`handoffs` 9 → 10) and its packet section; `FE-03` `Complete` with its registry row (`lines` 504 → 505, toy `lines` 65 → 66) and the full toy cascade; and the close. `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `prefix-files=11`, `tests-expected=5160`, `claims=29 provisional=28` all unmoved |

**Appended 2026-12-01 (plan 33-01), reconciling `A14`'s contents list by note and never by edit.** `A14` names two contents this phase does **not** build, and neither is owed. (1) "The precondition case" is already built and gate-checked: `runner-process.libretro.info`, `runner-process.libretro.exports` and `runner-process.judge.libretro-symbols` read the **built artifact** on every gate run and compare it to committed ids, which is `W27`'s precondition exactly, so `H30-1` **cites** those three ids and a fourth case would read the same artifact for a suffix and a directory literal. (2) `docs/libretro.md`'s unmeasured list was written **complete** by plan 32-03, including its `## What is unmeasured` section, so `A14`'s clause about it is discharged and appending to it would be a second copy of a record that already exists; the page's own rule allows at most one appended line and **zero** were appended. The block's own words above are kept as written.

**Closed 2026-12-01.** `FE-03` is `Complete`, the milestone is closed at `.planning/milestones/v0.7.0-MILESTONE-CLOSE.md`, and the next horizon is the v0.8.0 re-triage.

### v0.6.0 "Every Unknown Measured" — SHIPPED 2026-11-30 (archived)

Four phases, thirteen plans, thirty-six tasks: 25 (the applicability vocabulary), 26 (classify and
freeze the predictions), 27 (the measured set), 29 (count, defer, and the lookup). Phase 28 was
dropped at the opening (D-73) and restored by appended note into the next milestone (D-76).
**Title: EARNED** — `measured=29 of 48`, `unmeasured=0`.

Frozen copies: `.planning/milestones/v0.6.0-ROADMAP.md` (the detail below, as scoped),
`v0.6.0-REQUIREMENTS.md`, `v0.6.0-CONTEXT.md`, `v0.6.0-MILESTONE-CLOSE.md`,
`v0.6.0-MILESTONE-AUDIT.md` (`tech_debt`, nine rows, none blocking), and `v0.6.0-phases/`.

Exit line as shipped:
`-- profile pass … covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run deferred=0 deferred-named=19 lookup-rows=48`
and `-- gate: PASS … steps=38 faults=238 goldens=29 claims=29 provisional=28 prefix-files=11`.

## Coverage (v0.7.0)

| Requirement | Phase | The evidence a stranger checks |
|---|---|---|
| `TOOL-14` | 30 | the per-family separability sweep's own generated table, with `differed>0` reachable |
| `EV-11` | 30 | the regenerated history pin with `scanned-through=<sha>` and an incremental scan that reports `new=0` against its baseline, with a planted finding proving it can fail |
| `FE-01` | 31 | the export/import/shape pins in both directions and the 31-bit input totality |
| `FE-02` | 32 | the refusal matrix with per-case interposition counts, the `.info` key parse, and the savestate round-trip |
| `FE-03` | 33 | the frontend decision line, `handoffs=10`, and `docs/libretro.md`'s unmeasured list |

## Coverage (v0.6.0)

| Requirement | Phase |
|-------------|-------|
| TOOL-12 | 25 |
| TOOL-13 | 26 |
| TOOL-11 | 27 |
| TOOL-14 | 28 — **Deferred** (dropped at the opening, D-73) |
| EV-10 | 29 |

Mapped: 5/5 v0.6.0 requirements, each to exactly one phase. No orphans, no duplicates. The deferred
requirement is TOOL-14: dropping its phase touches no other requirement's status, and the
requirement is recorded `Deferred` with its reversal condition — never `Complete`, never silently
lost. If Phase 27 fails, the milestone's title is unearned (K2) and the close says so; the
requirements still resolve, because a measurement that finds no difference is a result and an
appended deviation is the record of it.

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

### v0.6.0 — scoped 2026-11-28

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 25. The Applicability Vocabulary | 3/3 | Complete | — |
| 26. Classify, and Freeze What Each Measurement Must Show | 3/3 | In progress | — |
| 27. The Measured Set | 4/4 | Complete    | 2026-11-29 |
| 28. The Per-Family Sweep | 0/0 | Dropped at the opening (D-73) | 2026-11-28 |
| 29. Count, Defer, and Make the Retarget Table a Lookup | 3/3 | Complete | 2026-11-30 |

**v0.6.0 is scoped and not started.** Thirteen plans over four delivered phases, one phase dropped
by arithmetic, zero new gate steps, faults or goldens, no claim, and 5.07 of the 21 hosted cpu-s
allowance — 90.5 percent of the 5.6 hard ceiling. The window is recomputed from
`.planning/ci-runs.tsv` at each plan's own start commit; after the v0.5.0 release run's row it reads
`cpu_s` 432 / `build_s` 36 / `gate_s` 144 over 129 data rows (the opening figure `428 / 36 / 140` was
correct for the 128-row file before that row).

**Appended 2026-11-30 (plan 29-02, EV-10):** the charge sentence above is **superseded by
measurement**. It was written at the 2026-11-28 opening from the frozen per-phase prices
(`1.01 + 1.18 + 2.74 + 0.14 = 5.07`), and it was correct for that arithmetic. Two measurements have
since replaced two of its terms: Phase 25 shipped **1.425** and Phase 26 **1.165** (cumulative
**2.590**, `.planning/STATE.md` §"Phase-boundary cost checkpoints"), and Phase 27 shipped **1.06**
rather than 2.74 after D-75 took C6's debt row for the canary. The figure that holds is
**`2.590 + 1.06 + 0.14 = 3.79` hosted cpu-s** — **67.7 percent** of the 5.6 hard ceiling, leaving
**1.81** of room — and `5.07` / `90.5 percent` is the figure it supersedes. The window, recomputed
from `.planning/ci-runs.tsv` at this plan's start commit `e685c4e4` over 129 data rows, is
`cpu_s` 432 / `build_s` 36 / `gate_s` 144. R15 forbids pricing against either figure until the close
re-prices from its own start commit; the close (29-03) does that.

**Phase 28 restoration note, appended 2026-11-30 (plan 29-03, D-76; W9/I9: an appended note, never an
edit of the frozen row above).** Phase 28's reversal condition is **met by measurement**, and the phase
is restored **into the next milestone, not into this one**. The condition C5/D-73 names is the measured
charge at Phase 27's close being ≤ 4.55 hosted cpu-s; that charge is measured at **1.06**
(`0.93 + 0.13`, `.planning/STATE.md` §"Phase-boundary cost checkpoints", Phase 27) — **1.06 ≤ 4.55**,
with 3.49 of headroom under the condition and 1.81 under the 5.6 hard ceiling after the milestone's
`2.590 + 1.06 + 0.14 = 3.79`. Restoring a whole phase *inside* the frozen v0.6.0 scope would breach the
milestone's frozen shape and its cost line, and D-73's own wording is that the phase is restored "by an
appended roadmap note, never by editing the frozen record" — which is this note. **Phase 28 / TOOL-14 is
therefore the first phase of the next milestone.** The Phase 28 row above keeps its
`Dropped at the opening (D-73)` text word for word; `TOOL-14` in `.planning/REQUIREMENTS.md` stays
**`Deferred`** until that phase runs and is **never** marked `Complete` at this close, and its reversal
condition is kept verbatim with one appended line pointing at D-76. The decision is recorded in
`.planning/PROJECT.md` as D-76, with its own reversal evidence.

### v0.7.0 — scoped 2026-11-30

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 30. The Owed First Phase | 2/2 | Complete    | 2026-11-30 |
| 31. A Conforming Core and Its Metadata | 3/3 | Complete    | 2026-12-01 |
| 32. The Content Envelope and the Fake Frontend | 3/3 | Complete    | 2026-12-01 |
| 33. The Second Frontend, the Doc and the Close | 1/1 | Complete    | 2026-12-01 |

**Added 2026-11-30 at the start of the autonomous run (a records repair, not a scope change).** The
opening commit wrote the horizon block, the `## Phases` checklist and the four `### Phase N:` detail
sections, but no version-leading `### v0.7.0 …` heading under `## Progress`. The milestone reader
resolves the active milestone from STATE.md's `milestone:` scalar and then wants a level 1–3 heading
that *leads* with that version (`roadmap-parser.cjs`, `locateMilestoneHeadings` and its
`MILESTONE_LEADING_PREFIX` rule; `### Near — v0.7.0 …` does not lead with the version and does not
count); with none it falls back to the `<summary>`/`(Phase Details)` form this roadmap does not use,
so `query init.manager` answered `phases: []` and `phase_count: 0` while `query roadmap.analyze`
answered the correct four. Every earlier milestone carries this heading (`### v0.5.0 — scoped
2026-11-27`, `### v0.6.0 — scoped 2026-11-28`), so this block restores the shape the reader expects.
No phase, price, gate, requirement or checkbox moves, and the four `### Phase N:` detail sections
above are unchanged.
