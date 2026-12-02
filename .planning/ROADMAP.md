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
rules apart and correctly refused to prefer a setting. v0.5.0 asked the one question left that neither a fit nor the owner's hardware could answer: does a document the engine did not produce print the rule? It answered no — the document class is closed, `prints-rule=0`, and the hardware packet is the only recorded resolver. v0.6.0 turns to what that leaves: the profile's 48 `unknown-default-chosen` fields are still assumptions nothing in the tree can test, and the retarget table is a hand-written search. It measures them against predictions frozen before the run, prints what moved — including when nothing did — and makes a retarget read a ledger row instead of a search. v0.7.0 made the core **conforming** — a libretro-shaped module a real frontend loads, with every absence refused by name — and then a smoke test with a real RetroArch showed the whole host chain working while **three commercial cartridges drew nothing**. v0.8.0 is the answer to that: the Executive ROM has never actually run, the fault is localized to one control transfer in its boot, and this milestone makes a commercial cartridge draw a picture without a rights-bearing byte entering the tree.

This file is a **rolling roadmap**: a recommendation register, labelled `[REC]`,
re-triaged at every milestone opening per `.planning/ops/MILESTONE-RITUAL.md`.
It is not a promise and not a requirement list — requirements are minted per
milestone in `.planning/REQUIREMENTS.md`. Archived milestone roadmaps live under
`.planning/milestones/<version>-ROADMAP.md` and are append-only.

**Every row names what gates it.** An item with no named gate is a wish.

## Horizons

### Shipped — v0.7.0 "Playable through Frontends" (closed and archived 2026-12-01)

Opened 2026-11-30 on the owner's direction ("it shouldn't be hard for us to get this working with
RetroArch"); four phases 30-33, **none dropped**. **Archived roadmap:**
`.planning/milestones/v0.7.0-ROADMAP.md`. **Audit:** `tech_debt`, nine rows, none blocking.
**Close:** `v0.7.0-MILESTONE-CLOSE.md`. **Integration:** `v0.7.0-INTEGRATION.md`.
**Released:** `v0.6.0` (prerelease, 2026-12-02, on `4525884d`) — the software version, not the milestone
label (D-80); one release carries this milestone and v0.6.0 because neither was published on its own.

**What it shipped, in one line each:** a **conforming** libretro adapter over the unchanged static core
(`libretro-abi exported=25/25 extra=0 missing=0`, `libretro-abi-shape 61/61`, `libretro-imports
allowed=15 outside=0`); a content envelope that embeds no rights-bearing byte and refuses every absence by
name (`libretro-refusals named=6/6 limbs=7 intercepted=20`); a fake frontend independent of the adapter's
author (`libretro-cases=11/11`, `libretro-state roundtrip=1 determinism=1 cross-build=refused`); and a
**decision** rather than a second adapter (`frontend-decision=second-adapter-deferred:D13`, because the
bounded read found an experimental C source API, not a libretro-shaped frontend).

**What it did not do, and said so:** it minted **no claim** (`claims=29 provisional=28`), it did not run a
real frontend (`H30-1`, `evidence: none`), and it closed **over its cost ceiling** — 10.62-10.70 of the
5.6 hard ceiling, checkpoint word `reprice`, no lever taken for a recorded reason. The one decision it
hands the owner is that line.

**The lesson it produced, made a rule at the next opening:** the container gate caught a gcc-only
`-Wformat-truncation` defect and a scratch path in a record that the host gate could not see. Both are
why W16 and the hygiene limbs are not optional.

### Shipped — v0.6.0 "Every Unknown Measured" (closed and archived 2026-11-30)

Selected 2026-11-28 by a four-lens fan-out and a **separate** five-point upstream scoping pass
(`.planning/milestones/v0.6.0-CONTEXT.md`; the five scoping outputs are frozen in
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
### Near — v0.8.0 "The Real Executive" (scoped 2026-12-02) `[REC]`

**The one sentence:** a commercial cartridge boots this machine and draws a picture, and that statement is
checkable without a rights-bearing byte in the tree. Frozen upstream set:
`.planning/milestones/v0.8.0-CONTEXT.md` (D-81 to D-85), amended by
`.planning/milestones/v0.8.0-SCOPE-AMENDMENT.md` (D-87). Guardrails: `.planning/ops/GUARDRAILS-v0.8.md`. Evidence the
milestone starts from: `.planning/ops/SMOKE-2026-12-02-retroarch.md`.

| # | Phase | Exits with | Gate |
|---|---|---|---|
| **34** | The Control Transfer | an isolated `cp1610` result and the measured source of the bad RAM instruction, plus a synthetic transfer to `$5054` | **D-82**, **A18**, and **W29** for any production fix |
| **35** | The Operator's Cartridge | the required build-only reader removes the throwaway wrapper from the operator route (D-87); rights row **before** its first line | **W12.1**, **R19**, `prefix-files=11` unmoved, an absence case in `release-assets` |
| **36** | The Boot Contract | the Executive ROM reaches its display-enable write: `stic.regs20-display=1` on the operator run, every cause named as a test or a recorded gap | **W31** (a boot is measured by state, not by the absence of a fault) |
| **37** | The Picture | `frame=<n> distinct-colours=<m>` with `m>1` from the runner's own PPM, plus `H31-1` (a person sees it) with its precondition | **W27/W30** (the GUI check is a handoff row; the operator image is never a gate input) |
| **38** | The Close, the Claim and the Release | at most one `provisional` claim with its condition, the rights record, the archive, one release line | **D-85**, **C10**, `MILESTONE-RITUAL.md` §7 |

**Success criteria** (each is checked against the phase's own output):

- **34:** the jump vector agrees with the instruction encoding, the measured upstream cause is recorded under A18, and the synthetic program reports that it reached `$5054`.
- **35:** the raw-file rights row predates the reader's first line; the reader reports its pass line after handing the operator bytes to the core; packaging checks show `prefix-files=11`, `binaries-listed=0`, and the reader absent from the archive.
- **36:** the operator run reports `stic.regs20-display=1`; every cause between the control-transfer fix and that state is a named test or a gap with an owner and reversal.
- **37:** the runner prints a named frame index with `distinct-colours>1`; `H31-1` records `evidence: none` and that printed figure as its precondition.
- **38:** no more than one allowed `provisional` claim appears and its condition is on the same line; the rights record states no operator image was committed, digested, or shipped; the archive and clean-state reconciliation are complete; one allowed release-decision line is recorded.

**What this milestone explicitly does not do:** claim playability, measure input or audio, add a gate step, ship
anything, or commit a byte of the operator's images. **Cost:** no budget and no checkpoint words (`D-86`
retired them on the owner's instruction); hosted runs keep one row each in `.planning/ci-runs.tsv` and a run
over 300 s gets one look.

### Mid — the next two or three milestones `[REC]` (re-triaged 2026-12-02, at the v0.8.0 opening)

Re-triaged, not appended. **Two rows moved because v0.8.0 is taking their work**, and one row is new because
the smoke test created it. Every gate below is the gate the tree supports today, not the gate a prior entry
wished for.

| Candidate milestone | Delivers | Gate |
|---|---|---|
| **The next real-content cause, after the boot** (TOOL-04 remainder, successor to v0.8.0) | Whatever the operator route names as the next cause **after** the display is enabled and a frame has colour: input reaching the machine, audio reaching the PSG, progression past a title screen | **v0.8.0's `BOOT-04` passing first** — a milestone cannot chase the second cause while the first is open. Owner-local images and D11 remain the gate; such a run mints no claim, and D10 remains the resolver for the display rules |
| **The picture a person can drive** (new, from the smoke test) | The host layer's missing half: a committed input-mapping story for a real pad, and a save/load round trip that survives a frontend restart | **v0.8.0's `BOOT-04`** plus a named consumer's report; the claim ceiling is `playable-guest-progress`, provisional, for this profile only. The `libretro` input table already maps all 31 bits, so this is a *host* question, not a core one |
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
| D14 The runner is not installed in 0.2.x; the person route is the documented build | Architecture + rights | Delegated decision 2026-11-24 (`.planning/milestones/v0.2.0-CONTEXT.md` §3) | Phase 10 |
| D15 The replay log is an input artifact (text, no content-digest field) | Architecture + rights | Delegated decision 2026-11-24 | Phase 11 |
| D16 The `.bin`/`.cfg` importer lives outside the core; its refusals are tool tokens | Architecture + rights | Delegated decision 2026-11-24; **narrowed by D-47** — a flat image at an operator-stated address is accepted, `.cfg` stays refused by name | Phase 14 |
| D-46 The rights ledger is a second, question-shaped ledger | Rights + architecture | Delegated decision 2026-11-26 (`.planning/milestones/v0.3.0-CONTEXT.md` §3) | Phase 13 |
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

**Milestone v0.7.0 is closed and archived.** Its four phase blocks (30-33), their goals, exit lines,
success criteria, tier ceilings and costs, and its coverage table are frozen in
`.planning/milestones/v0.7.0-ROADMAP.md`; the milestone's requirement set is
`.planning/milestones/v0.7.0-REQUIREMENTS.md`, its audit `v0.7.0-MILESTONE-AUDIT.md`, its integration
check `v0.7.0-INTEGRATION.md` and its close `v0.7.0-MILESTONE-CLOSE.md`.

## v0.8.0 — The Real Executive

- [x] Phase 34: The Control Transfer (completed 2026-12-02)
- [x] Phase 35: The Operator's Cartridge (completed 2026-12-02)
- [x] Phase 36: The Boot Contract (completed 2026-12-02)
- [x] Phase 37: The Picture (completed 2026-12-02)
- [x] Phase 38: The Close, the Claim and the Release (completed 2026-12-02)

### Phase 34: The Control Transfer

**Goal**: Isolate the cause of the Executive's failed transfer to the cartridge and verify the corrected CPU path with synthetic code.
**Requirements**: BOOT-01
**Plans**: 1/1 plans complete

- [x] 34-01-PLAN.md — Verify the isolated call and the synthetic RAM transfer

**Success Criteria**:
1. The isolated jump agrees with the primary instruction encoding. If the measured defect is outside the jump, record the event and the earlier producer under D-82 and A18.
2. Any production fix in this phase has an isolated regression committed before the fix.
3. An original synthetic program reaches `boot-transfer target=5054` through a RAM instruction. Its unprepared counterpart misses the target.

### Phase 35: The Operator's Cartridge

**Goal**: Give the operator a build-only path from a raw cartridge to the existing core input.
**Requirements**: BOOT-03
**Depends on**: Phase 34
**Plans**: 1/1 plans complete

- [x] 35-01-PLAN.md — Verify the build-only cartridge route and archive absence

**Success Criteria**:
1. The rights row precedes the reader's implementation.
2. The operator route accepts the supported raw format and test inputs use synthetic data.
3. The release archive excludes the reader and the installed file count stays fixed.

### Phase 36: The Boot Contract

**Goal**: Measure the Executive reaching the display-enable write on the local operator route.
**Requirements**: BOOT-02
**Depends on**: Phase 35
**Success Criteria**:
1. The operator run reports `stic.regs20-display=1`.
2. Every intervening cause has a named regression or a gap with an owner and reversal condition.

### Phase 37: The Picture

**Goal**: Measure a frame drawn by operator content and record the visual handoff.
**Requirements**: BOOT-04
**Depends on**: Phase 36
**Success Criteria**:
1. The runner reports a named frame and more than one distinct colour in its PPM.
2. Handoff H31-1 records the printed precondition and `evidence: none`.

### Phase 38: The Close, the Claim and the Release

**Goal**: Reconcile the milestone evidence, record the rights disposition, and close with a release decision.
**Requirements**: BOOT-05
**Depends on**: Phase 37
**Success Criteria**:
1. Any new provisional claim meets D-85 and includes its condition.
2. The rights record, milestone archive, and clean-state checks are complete.
3. The close records one release decision under the existing publication gates.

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

### v0.8.0 — active

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 34. The Control Transfer | 1/1 | Complete | 2026-12-02 |
| 35. The Operator's Cartridge | 1/1 | Complete | 2026-12-02 |
| 36. The Boot Contract | 0/0 | Pending | — |
| 37. The Picture | 0/0 | Pending | — |
| 38. The Close, the Claim and the Release | 0/0 | Pending | — |
