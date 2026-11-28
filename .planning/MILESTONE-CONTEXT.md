# Milestone v0.5.0 — context and upstream scope

**Status:** frozen upstream artifact, 2026-11-27. **This file always describes the
CURRENT milestone.** The next milestone's ritual replaces it wholesale (this copy
is archived as `.planning/milestones/<version>-CONTEXT.md` at that milestone's
close), so `gsd-new-milestone` must never read it as a proposal for the milestone
after this one. Written before any v0.5.0 phase plan exists. Produced by the
milestone ritual (`.planning/ops/MILESTONE-RITUAL.md`): a four-lens milestone-choice
fan-out followed by a five-point upstream scoping fan-out, synthesized and
auto-selected under the owner's delegation (`.planning/AUTONOMY.md` sections 1 and
2). The five scoping outputs are frozen alongside this file in
`.planning/research/v0.5.0-scoping-*.md`.

**Name:** The Source Verdict and the Way to Look
**GSD label:** v0.5.0. **Software version:** 0.5.0 if released (a minor bump under
D-30 only if a new build-only target ships, which Phase 23 is; no API break, no
format change).
**Phases:** 21 to 24. **Branch slugs:** `gsd/phase-21-…` through `gsd/phase-24-…`.
**Plans:** 11 (3 + 3 + 2 + 3).

---

## 1. Why this milestone, and why in this order

v0.4.0 built the instrument and used it honestly: the four rival display-path rules
— the register-window length, the gating rule while the display is off, whether
`$0020` strobes on a read or only a write, and whether the display latch is cleared
each frame — are **separable** (the sixteen-cell sweep is diagonal, masks `0xAAAA`,
`0xCCCC`, `0xF0F0`, `0xFF00`), and **no cell prefers a setting**. [OBS] Phase 19
took Exit B, "default unchanged, observation appended, rivals named", because the
row under test is a stack copy of the engine's own generated table and **an engine
agreeing with itself is not an oracle**. The owner's own EXEC still populates
BACKTAB and the display-enable strobe at `$0020` never latches. The only resolver
on record is physical hardware (`D10-VID-08`), an owner hard stop.

The project therefore has exactly one honest route left to the picture that is not
a fit and not the owner's hardware: **a document the engine did not produce**. The
1980 and 1982 GI catalog pages the project holds are already measured null for this
question (`registers-printed: no`, `display-enable-printed: no`,
`window-lengths-printed: no`, `bus-hold-printed: no`). What is *not* settled is
whether an obtainable tier 1–3 document — a component data sheet, a first-party
service document, a Mattel/GI patent — prints the rule. That is a factual question
with a decidable answer, and it has never been asked in a closed, pre-registered
way.

The four-lens fan-out converged on two points from four directions. The product and
QA lenses put the source route first because it is the only route to the owner's
question that needs no hardware and cannot be a fit if it is pre-registered and
closed. The architecture lens demanded the discipline that keeps it from being a
second v0.4.0: a closed list, a measured disposition per candidate, and the retarget
enumeration written **before** the read. The rights/devops lens supplied the two
facts that make the milestone admissible and closable: the source route must be
rights-first and its negative exit final, and the close currently cannot see two
named pipes at the repository root while the Ubuntu container gate has not run for
a whole milestone (docker answers again: `docker info` rc 0).

One more thing is true and was measured: the see/hear stage is closed **by policy,
not by a bug**. `docs/runner.md` refuses all five derived-art outputs for any
`scenario` naming owner content (the Phase 7 `D-31` refusal), and `tools/owner-run.sh`
passes no output option, so the only way anyone sees the owner's own run today is
an untracked throwaway probe. The milestone therefore carries one unconditional,
independent capability: a documented, rights-clean way to look at and listen to
one's own run, without shipping a host (D-49 stays) and without weakening a single
refusal (D-31 stays).

**Order: 21 (closed source ledger) → 22 (the verdict or the closed list) → 23 (a way
to look) → 24 (route, witness and close).**

| Phase | Why here, not elsewhere |
|---|---|
| 21 | The list must be closed and the rights rows must exist **before** any page is opened, and the retarget enumeration must predate the read — both boundaries live between 21 and 22, and nowhere else |
| 22 | The milestone's point. It consumes 21's freeze and can end either way: a decided field from a document, or a bounded final negative that stops the question being re-asked |
| 23 | It depends on nothing in 21/22, which is exactly why it must not sit on the critical path: a droppable phase placed first would make the evidence phase a function of the budget |
| 24 | Books every other phase's exit, pays the two carried debts (the container gate and the special-path blind spot), and recomputes the release line |

**Rejected alternatives, with the reason.** **A variant/blast-radius matrix** (the
architecture lens's own recommendation) is the leading candidate for v0.6.0 if Exit B
is taken: it lowers the cost of every future default and turns W1's predicted
retarget set into a measured lookup, but it mints nothing and it is stronger *after*
a decided rule. **An original playable program** (the rights lens's recommendation)
is the one candidate that produces a visible picture without hardware, but it proves
only that project-authored content works — seven goldens and `CL-0023` already show
that — and its only new word is one the claim ceiling exists to forbid. **Bank modes
/ container v2** is inadmissible as written: `data/rights/bank-modes.json` is
`refused`, so its first gate is an owner rights reversal. **Variant profiles** need
per-image rights reviews and PAL has no evidence at all. **A shipped host** reverses
D-49 and is not taken by any milestone on its own authority. **Scheduled fuzzing**
names no failure class. **Evidence debt alone** mints nothing.

---

## 2. The phase shape (frozen)

Each phase's success criteria are written into `.planning/ROADMAP.md`; the mechanism
that proves each one, and whether it already exists, is in
`.planning/research/v0.5.0-scoping-4-verification.md`.

| # | Phase | Requirement | Exit in one line | Tier ceiling |
|---|---|---|---|---|
| 21 | The Closed Source Ledger and the Acquisition Contract | `ORACLE-01` | One closed candidate list with one disposition per candidate, a rights row before any page is opened, pre-registered extraction forms, the second-read protocol registered as a mechanism, and the six committed `no` verdicts as the must-fail corpus; the gate prints `admissible=<k>` from the ledger | none — adds no claim |
| 22 | Decide What a Source Prints, or Close the List | `VID-09` | Exit A: one commit, the pre-committed enumeration as its ancestor, the full W1 chain, both settings pinned, the field's tag at the document's tier, at most one `source-expectation` claim. Exit B: nothing moves, six source resolvers are retired to the ledger, the packet is named the only recorded resolver | Exit B none; Exit A at most one claim, standing computed by D-50 |
| 23 | A Way to Look *(droppable, pre-authorized)* | `TOOL-10` | A build-only, operator-local present limb over the existing pure exporter: frames and audio under ignored `refs/` only, its own rights row, refused by name inside the tree, `pkg-install-files.ids` unchanged at 11, and the runner's refusals byte-identical because the limb links none of that code | none — the output is operator-local |
| 24 | Route, Witness and Close | `EV-09` | The container gate actually run with its log copied first, a clean-state limb that can see special paths, the packet and ledger reconciled for the exit taken, and the release decision recomputed | none — the packet is a handoff row |

**Depends on:** `21 → 22 → 24` is the critical path; `23` is independent of all three
and feeds `24` only as an exit record ("landed" or "dropped"). **Droppable: Phase
23**, pre-authorized. Dropping it costs no requirement coverage; it costs the
milestone its only owner-visible deliverable, and the close record says so. It is
**not** authorized to drop 21's rights-before-read row or 22's two-exit discipline.

**The entry gate sits between 21 and 22 and is a printed number.**
`admissible = count(candidates where admissibility == admissible)`, printed by the
`sources` step. `admissible ≥ 1` makes Exit A reachable, never required.
`admissible = 0` records 22's read plans `not-run` with the count as the reason and
lands Exit B's artefacts anyway. **A closed list with nothing admissible is a result,
not a skipped phase.**

**Kill conditions.** **K1** — fewer than six document classes can be named, or a
named class has no candidate: the list was closed by construction, and the milestone
must not report it as a negative result. **K2** — Exit B is taken **and** Phase 23
was dropped: nothing was minted and nothing is usable; the records land and v0.5.0 is
re-scoped to the variant matrix rather than released as a milestone. **K3** — any
D-31 regression: stop immediately; a rights regression is not repriced.

---

## 3. Decisions frozen before any plan (D-58 to D-63)

Full rows with reversal evidence are in `.planning/PROJECT.md`; the short form:

- **D-58 — the cost allowance is a standing constant, not a derivation.** 21 hosted
  cpu-s, hard ceiling 5.6, carried forward. Its original `r`-headroom derivation is
  retired by D-55 and `PLAN-LESSONS` 29 (a ratio whose denominator moves is not a
  signal), and no `cpu_s` stop line exists from which to re-derive it. A change to
  the constant is an owner-visible decision, not a checkpoint outcome.
- **D-59 — the source search is a closed, rights-first ledger with a final
  negative.** One closed candidate list, one disposition per candidate, one rights
  row **before** any page is opened, one pre-registered extraction form per question,
  a blind second read, and an append-only ledger. When the list is exhausted the
  negative is final: further searching is a re-ask, and a later finder appends a row
  and re-opens a field rather than re-running the search.
- **D-60 — a display-path field may take a document's tier, and only on a hashed
  tier 1–3 source.** A `tier1-primary-doc` or `tier3-service-hw` tag moves only when
  the source is `capture: hashed` with a `sha256`, the paraphrase is committed with a
  `SRC-` id and a pdf page, and a blind second read agrees. This supersedes
  `GUARDRAILS-v0.4` W1's last two clauses **for the display-path fields only**:
  the field does not stay `unknown-default-chosen` and a claim may move. The rest of
  W1's retarget chain is unchanged and is paid in full in one commit.
- **D-61 — the claims invariant is conditional on the exit.** `claims ∈ {29,30}` and
  `provisional ∈ {28,29}`, with the tree stating which exit it is in and the `claims`
  step refusing a count that does not match it. v0.4.0's unconditional `claims=29`
  would make this milestone's own success a gate failure — the G-01 shape.
- **D-62 — the present limb is a build-only operator-local host, not a D-31
  reversal.** It links no runner code, takes no scenario grammar, refuses any output
  inside the work tree except under ignored `refs/`, and the runner's six derived-art
  refusals stay byte-identical. D-31's reversal remains an owner decision.
- **D-63 — the clean-state check sees special paths by name, never by a directory
  walk.** `fifo.in` and `fifo.out` are named pipes that `git status`,
  `git ls-files --others` and `git check-ignore` all fail to report, and a recursive
  reader over the root blocks forever. The limb counts named paths from an ids file
  and refuses any non-regular, non-directory entry at the root.

---

## 4. Verification strategy (frozen)

The full matrix is `.planning/research/v0.5.0-scoping-4-verification.md`. The rule in
one sentence: **every capability is an id inside an existing suite; every new
equivalence gets a control whose stand-in fails it; a check enters CI only if it
catches a recurring class.**

- **Zero new gate steps.** 38 stays 38. Zero new faults (238), zero new goldens (29).
  About 2 in-process ids, 8 process-launch ids, 7 controls, 5 in-step selftests and
  17 registry rows.
- **The six committed `no` verdicts are the real must-fail corpus.** Submitting
  `display-enable-printed` (or any of the six) as `prints-rule` must be refused, and
  the corpus pin must fail if a verdict line changes. Nothing is invented.
- **The project's own record cannot be the deciding source.** `docs/stic/reference-notes.md`
  and `data/stic/rules.json` submitted as a deciding document are refused by name; an
  emulator or wiki source is refused by tier, read from the registry, never from the
  row.
- **The enumeration precedes the read.** Exit A's complete file list is committed
  before the read and proved an ancestor of the deciding commit; the deciding commit's
  file list must equal it in both directions. A file set written after the read cannot
  be told from a fit.
- **The ledger is append-only in both directions.** A row deleted after the freeze and
  a row added after the freeze are both failures, each with a committed stand-in.
- **A decided field is pinned twice**, one id per setting, each building the alternate
  parameter row explicitly as a stack copy; a judge id drives the guard on a degenerate
  row and passes only when the guard fails.
- **Not in CI, and why:** the acquisition attempt itself (network, rights-bearing
  pages, `refs/` only), the look act (operator-local output), and the retarget
  enumeration probe. These are throwaway probes, not recurring failure classes.
- **Handoffs, never criteria:** `D10-VID-08` stays `not-performed`, `evidence: none`,
  cited by no claim. `handoffs` stays 9: the look act is already `H16-2`, and the
  paraphrase judgment is a review act under a committed protocol, not a new human-only
  item. No phase exit criterion may name a handoff.

---

## 5. Cost (frozen)

The arithmetic is `.planning/research/v0.5.0-scoping-2-gate-cost.md`, recomputed from
`.planning/ci-runs.tsv`. Last-five medians at HEAD `555b3fe`: `cpu_s` **388**,
`build_s` **37**, `gate_s` **117** over runs `45850438592`, `45850984597`,
`45965306684`, `46025270573`, `46025721444`. The window spans 221 cpu-s, 57 percent
of its own median, so the hosted median cannot price a phase (D-55).

- **Allowance: 21 hosted cpu-s** (standing constant, D-58). **Hard ceiling 5.6.**
- **This milestone prices 3.44:** 21 → 1.425, 22 → 0.310, 23 → 1.335, 24 → 0.365.
  16.4 percent of the allowance; 61 percent of the ceiling; 2.05 local cpu-s at the
  frozen 1.675 factor.
- **Units, measured:** in-process id 0.065, process-launch id 0.10, control 0.31,
  in-step selftest 0.05, registry row 0.005, fault 0.44 (**unused**: `faults` stays
  238).
- **The checkpoint rule:** at each phase boundary and at the close, recompute the
  last-five medians and the token line, charge the phase's priced addition against 21,
  and record `discharged-within-allowance`, `reprice` or `lever-required`. A phase
  overrunning its line by more than 25 percent is repriced before its next plan.
  Phase 21 expects `reprice` by construction: the last four boundary movements of the
  median were −142, +205, +5, −1 cpu-s, three of them larger than its 1.425 line.
- **What would blow the allowance:** the six-`no` corpus registered as six faults
  (2.64) instead of one mechanism with six rows; a golden per candidate or per
  extracted rule (forbidden); a new gate step; a per-id rebuild (one cold build is
  about 37 s, ten times the whole price); Phase 23 becoming a host (moves
  `prefix-files` 11 → 12 and opens the whole W10 chain).

---

## 6. Risks and their counters

| Risk | Counter |
|---|---|
| The document class is empty | The pre-authorized entry gate fires at the 21→22 boundary; Exit B is a bounded, final negative that retires six resolvers, not a failure |
| A document is obtained but ambiguous or about the wrong part | Disposition `read-partial`; never upgraded without a second dated commit; the field takes Exit B's treatment |
| The milestone is right and insufficient: a decided rule is not a picture | The release line says so in one sentence; the packet stays the only recorded resolver for the fields no document prints |
| A fitted retarget written after the read | The enumeration is committed before the read and proved an ancestor; the deciding commit's file list must equal it in both directions |
| The rights judgment (is this a paraphrase? is that quotation short?) is a human one | Paraphrase only, no quotation at all this milestone; the shape is checked (≤40 words, no quotation marks, one `SRC-` id, one pdf page); the residual is recorded in `docs/provenance.md`, never claimed as checked |
| The present limb weakens D-31 | It links no runner code; the runner's six refusals stay byte-identical; a `git diff --name-only … -- runner/` must be empty across the phase |
| The close cannot see special paths | The W15 limb names paths from an ids file, plants a FIFO in its selftest, and prints `hygiene-selftest=3/3` |
| The container gate silently does not run again | Docker is probed at each phase's start commit; the log is copied before anything else; a `not run` line is written as `not run`, never a pass |

---

## 7. What this milestone does not do

- It does not ship a host artifact, a window, a prebuilt binary, a runner installer,
  a cartridge or any content byte.
- It does not claim that any real EXEC, GROM or cartridge boots, draws or sounds
  right, and it does not claim a picture is correct because a picture appeared.
- It does not close the four rival discrepancy rows: Exit B retires their *source*
  resolver, not the discrepancy, and a count going down is not evidence.
- It does not parse `.cfg`, implement bank switching, or describe any third-party
  format. `bank-modes` stays `refused`.
- It does not add a second profile, PAL, ECS, IntelliVoice, persistence or a content
  database.
- It does not add a gate step, a fault, a golden, or a second installed consumer.
- It does not re-open the closed source list after the freeze, and it does not
  re-ask any question `.planning/ops/INDEX.md`, `AUTONOMY.md` or
  `MILESTONE-RITUAL.md` already answers.

---

## 8. The frozen guardrails

`.planning/ops/GUARDRAILS-v0.5.md` holds the retarget table (W1–W10 carried forward,
W11–W17 added), the milestone rules, the tier ceilings, the definition of done, the
discuss and verify boilerplate and the close-state reconciliation. It supersedes
`GUARDRAILS-v0.4.md`, which stays byte-identical except for one appended
supersession line; its W1 to W10 rows carry forward and are cited by number, with
W1's last two clauses superseded for the display-path fields only by D-60.

**The owner runs one command after `/clear`:** `/gsd-autonomous`.
