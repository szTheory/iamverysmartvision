# Milestone v0.6.0 — context and upstream scope

**Milestone:** v0.6.0 **Every Unknown Measured**
**Opened:** 2026-11-28 · **Previous:** v0.5.0 (archived 2026-11-28, `exit B — the list is closed, nothing was decided`)
**Status:** frozen upstream artifact. Written before any phase plan. Replaced wholesale at the next
milestone opening and archived as `.planning/milestones/v0.6.0-CONTEXT.md`.
**Scope record for:** `.planning/REQUIREMENTS.md` (v0.6.0), `.planning/ROADMAP.md` (near horizon),
`.planning/ops/GUARDRAILS-v0.6.md`.
**The five scoping outputs:** `.planning/research/v0.6.0-scoping-{phases,cost,rights,verification,guardrails}.md`.

The ritual that produced this file is `.planning/ops/MILESTONE-RITUAL.md`, run end to end:
the rolling roadmap was re-triaged, every figure was recomputed from committed files, a
four-lens milestone-choice fan-out was auto-selected, and a **separate** five-point upstream
scoping pass was frozen here before any requirement or phase was written. Owner authority:
`.planning/AUTONOMY.md` sections 1, 2 and 8 (delegated 2026-11-09, restated 2026-11-24).

---

## 1. Why this milestone, and why in this order

**The question.** v0.4.0 built the instrument that tells four rival display-path rules apart and
correctly refused to prefer a setting, because an engine agreeing with itself is not an oracle.
v0.5.0 went looking for a document that prints the rule and **closed the class instead of finding
one**: nine candidates over six classes, `admissible=2`, `prints-rule=0`, six source resolvers
retired, `claims=29 provisional=28`, nothing decided. D10 — the owner's hardware — is now the only
recorded resolver for the display path, and it has never been performed.

So the project has a profile whose untested assumptions are its largest evidence limit, and a
retarget table that is a **hand-written search**: W1's per-field reasoning names 426 artefacts and
about 720 candidate cell decisions over 48 fields. [OBS] `data/profiles/intv-2609-ntsc-family-p1.json`
carries 155 fields; 48 of them are tagged `unknown-default-chosen`; **0 of the 48 has a `decision`
row**. Every one of them is a place where the core chose a default and nothing in the tree can say
which of the project's own observations would move under a different choice.

**The candidate fan-out, auto-selected (four lenses).** The choice was fanned out by lens — product/
integrator, technical/architecture, QA/evidence, rights/security/devops — each covering breadth and
depth with an adversarial pass, then one recommendation was auto-selected per
`.planning/AUTONOMY.md` section 2. What the lenses agreed on:

- **Rights and devops veto three of the mid-horizon rows outright.** `data/rights/bank-modes.json`
  reads `disposition: refused`, so FMT-01 is inadmissible as written; a shipped host reverses D-49
  and needs a core-info rights row; variant profiles and content formats each need an owner act
  (a `cleared` row with a `basis` decision id, or a D11 authorisation) that no agent may supply.
  [OBS] `data/rights/` holds 21 rows: 1 `cleared`, 4 `refused`, 16 `owner-local-only`, every one of
  the 16 with `taken: "nothing"`.
- **The QA lens found two questions hiding in the carried debt** — the gate has no vocabulary for
  "not applicable in this tree's state" (Q1), and no record of *what discharges* a rule (Q2) — and
  established that the remaining 32 rows are answers, not questions.
- **The technical lens found the roadmap's own TOOL-11 row unplannable as worded**, and measured
  why: 27 of the 48 fields have no probe; the row's named gate ("a test-only generated table that
  builds under both presets without a third configuration") is already satisfied by twelve existing
  generators; and the row's named falsifier ("a measured dependents list that differs from Phase 19's
  predictions") has a live surface of **2 of the 48 fields**.
- **The product lens proposed a new candidate** — a project-authored "reader cartridge" that would
  let the owner perform D10 on their own console. It is a genuine gap and it is recorded in the mid
  horizon, but it fails this milestone's veto: its entire value rests on an owner act that has never
  been performed, an instrument that cannot be validated without the hardware it measures, and a
  chicken-and-egg between the cartridge's correctness and the very rules it exists to discriminate.

**The decision.** v0.6.0 takes TOOL-11 in its **narrowed, measurable form** — the roadmap's own
leading candidate, now that VID-09 took Exit B — behind a bounded records phase that gives the gate
the vocabulary the ledger needs. It is the only candidate that needs **no rights row, no owner act,
no claim and no new gate step**, and it is the only one that lowers the cost of every future
decision: after it, a retarget reads a ledger row instead of a search.

**Why this order.** Phase 25 first, because every later row is written in its two vocabularies and
a ledger without them invents a fourth dialect (lesson 31). Phase 26 second, because a prediction
written after its measurement cannot be told from a fit (lesson 19). Phase 27 third, because it is
the point. Phase 29 last, because a lookup with missing rows reads as "no dependents" — Q1's defect
at the last mile. **Phase 28 is dropped at this opening** by arithmetic (§5).

**What this milestone is not.** It is not a second instrument milestone in the v0.4.0 sense: v0.4.0
built an instrument and refused to decide, and v0.5.0 went looking for a document. v0.6.0 **measures
its own profile and prints what it found**, including when it finds nothing. Its honest ceiling is
stated in §7: a measured map is not a decided default, and no field's tag moves.

---

## 2. The phase shape (frozen)

Numbering continues at **25** (v0.5.0 ended at 24). One requirement per phase. Exit lines are
**printed token strings**; the file each count is read from is named, and every plan prints its own
start commit sha beside it (W8, lesson 32 clause 2).

| # | Phase | Requirement | Droppable | The point |
|---|---|---|---|---|
| 25 | The Applicability Vocabulary | `TOOL-12` | no | makes "not applicable" and "discharged by" sayable |
| 26 | Classify, and Freeze What Each Measurement Must Show | `TOOL-13` | no | the ledger itself |
| 27 | **The Measured Set** | `TOOL-11` | **no** | **yes — the milestone's point** |
| 28 | The Per-Family Sweep | `TOOL-14` | **yes** | no — **dropped at this opening**, §5 |
| 29 | Count, Defer, and Make the Retarget Table a Lookup | `EV-10` | no | no |

**Phase 25 — The Applicability Vocabulary.** Two closed three-word vocabularies
(`generator-read | generator-unread | core-read` and `gate | review | none`), one `profile-dependents`
kind dispatched through the **existing** `profile` step, the two rights refusals W18.1 requires, Q1
and Q2's mechanisms with their stand-ins and liveness guards, and F-12's bounded directory read.
Exit: `fields=155 unknown-fields=48 applicable-vocab=3 discharge-vocab=3 denotation=3/3 fifo-refused=1`.

**Phase 26 — Classify, and Freeze What Each Measurement Must Show.** All 48 fields in exactly one
class with its evidence and its pointer, the inert proof (a copied generator with one read of an
inert key must go red), the four `policy-refused` rows, the one adjudicated row (`aliases`), and one
prediction row per measurable field, **sha256-pinned and committed before any variant runs**.
Exit: `classified=48 inert-gated=8 inert-adjudicated=1 policy-refused=4 measurable=<n> deferred=<m>
predicted=<n> partition=48/48`.

**Phase 27 — The Measured Set.** Build the variant-profile probe once (one canary variant, dev
preset, inside `c-build`), run every frozen prediction against the machine, and record per field what
moved and what did not.
Exit: `covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n>`.

**Phase 28 — The Per-Family Sweep (dropped).** Would have shown that fields within a family are
separable in one sweep. Priced 1.05 hosted cpu-s, which puts the milestone at 6.12 = 109.3 percent of
the 5.6 hard ceiling. Dropped at this opening under C5; costs the separability claim and nothing else.

**Phase 29 — Count, Defer, and Make the Retarget Table a Lookup.** Count and name every field this
tree cannot measure with its reversal condition, replace W1's hand-search with a generated lookup,
and close in a state a stranger can check.
Exit: `deferred-named=<m> lookup-rows=48` plus the invariant line.

**Sequencing.** `25 → 26 → 27 → 29`. Phase 27 is the single point of failure: if it fails, the
milestone has produced a better-worded retarget table and the close must say exactly that.

**The registered falsifier** (replaces the roadmap's retired D-52 wording, §6): *one or more of the
48 fields' measured dependents differ from the prediction frozen before the run — and the check
reports the count, so it can report both zero and non-zero.* The pre-registration is three frozen
axes: **A** a classification over all 48 (cheap), **B** an observable, **C** dependents over
`measurable ≥ 12`. Axis C's discovery is whole-result-line diffing, so `prediction-missing` can
actually fire. The title is earned only if `compared-A=48 ∧ compared-C≥12 ∧ compared-C=measurable ∧
unmeasured=0`; below that the close records the title as unearned.

---

## 3. Decisions frozen before any plan (D-67 to D-74)

Recorded in `.planning/PROJECT.md`'s Decision Register in the same commit as this file. Owner
authorization for each: delegated under `.planning/AUTONOMY.md` section 1 (self-unblocking: research,
adopt the recommendation, record the rationale and the reversal evidence).

| id | decision (one line) | reversal evidence |
|---|---|---|
| **D-67** | A variant profile lives **only** in a build-tree scratch root (`build/` or `/tmp`), never in `data/profiles/`; the gate regenerates **exactly one** canary variant in the dev preset; **no params-injection seam** is added to `ivs_create_options` | a variant must be committed to be reproducible (then it is a W9 surface with its own decision); or a consumer needs alternate params in-process (then it is an ABI addition with a digest and an API row) |
| **D-68** | The applicability and discharge vocabularies are **closed at three words each**, with `denotation=3/3` word→meaning pairs; a blank cell is a refusal, never agreement; `none` is a legal, recorded discharge and never a blank | a rule needs a fourth discharge mode (then it is an appended vocabulary line with its own commit, never an edit); or a row's evidence is absent for a reason the three words cannot express |
| **D-69** | A prediction is committed and sha256-pinned **before** the run it predicts and proved an ancestor of the first measurement commit; a difference is an **appended deviation with its own commit**, never an edit of the frozen prediction; the falsifier is a count legal in both directions | a prediction cannot be written before the run (then the field is `deferred` before the freeze, not fitted after it); or the ancestry check cannot be made in the gate (then the freeze is review-discharged and says so) |
| **D-70** | **v0.6.0 mints no claim.** `claims=29 provisional=28` is printed with its condition on the same line; every artifact this milestone produces has evidence tier `none`; `measured-hardware` stays unreachable | a ledger row is shown to be evidence for a behavioural claim (then it is a new decision with a D-50 computation, not a phase outcome); or a handoff resolves |
| **D-71** | W1's hand-written per-field retarget search is retired **only when Phase 29 prints `lookup-rows=48`**; until then W1 binds exactly as written and C7 says so | the lookup does not land (then W1 binds unchanged and the close says so in one sentence) |
| **D-72** | v0.6.0 writes **no** `data/rights/` row, opens no source page, and records **no owner-image identity** — no byte, digest, name, size or frame in any ledger, prediction, test, golden, record or commit message; every witness is a project-authored probe or a committed `redistributable: yes` fixture | a witness is shown to need an owner image (then it is a D11 owner act with its own rights row, not a phase) |
| **D-73** | **Phase 28 is dropped at this opening** by arithmetic: 6.12 hosted cpu-s is 109.3 percent of the 5.6 hard ceiling, and the ceiling binds before the 21 allowance does | the measured window at Phase 27's close shows ≥1.05 cpu-s of headroom under 5.6 (i.e. the milestone's measured charge ≤ 4.55 by then) — then Phase 28 may be restored by an appended roadmap note, never by editing this one |
| **D-74** | **Three records-debt rows are owed now** (F-12 → Phase 25; `M-04` and the `STATE.md` stale figure → the opening commit); the other 31 keep their rows, their milestones and their reasons. A milestone does not become the backlog | a carried row is shown to make a v0.6.0 check pass vacuously (then it is a mechanism, not hygiene, and it moves into a phase) |

---

## 4. Verification strategy (frozen)

The full contract is `.planning/research/v0.6.0-scoping-verification.md`; the binding summary is
`.planning/ops/GUARDRAILS-v0.6.md` I7, I12–I14 and W18–W23. The non-negotiables:

1. **Every new check ships three artifacts in one commit**: a must-fail mechanism registered in
   `data/expected/important-gates.ids` under its requirement, a **liveness guard** proving the
   compared thing happened (rows consulted > 0, variants live > 0, a difference that actually
   diverges — never "the file exists"), and a committed **scratch stand-in** showing the guard fail.
2. **`compared=0` is a gate failure, not a green.** `differed>0` is a result. A ratio's denominator
   comes from a different source than its numerator.
3. **The prediction is a frozen oracle** (lesson 19/21): committed before the run, corrected only by
   appended note, ancestry proved with `git merge-base --is-ancestor`.
4. **The registry may not overstate** (F-08's defect was in the sentence, not the code): a row names
   the mechanism that actually runs in the tree the milestone leaves behind.
5. **Nothing new goes in CI** unless it catches a distinct recurring failure class at a useful cost;
   throwaway probes are legitimate and are recorded as thrown away.
6. **Zero human UAT.** `handoffs` stays 9 and no row is re-asked. A look or a listen is never evidence
   here — `D10-VID-08` stays `not-performed`, `evidence: none`.
7. **The container gate (W16) at every phase touching C or CMake**, log copied first, or a visible
   `not run: <reason>` — never a pass. One `ivs-<purpose>` container at a time, removed after.
8. **Both shells sequentially and `cmp`-identical**, never concurrently (lesson 33).

**Automated:** every count, join, ancestry, refusal and invariant above. **Throwaway:** the wide
48-suite dependents scan (~158 local cpu-s) stays local and is recorded as thrown away if run.
**CI:** nothing new. **Handed off:** nothing new.

---

## 5. Cost (frozen)

**The window, recomputed at this opening from `.planning/ci-runs.tsv`.** The two owed rows were
appended as the opening act (`tools/ci-record.sh`): run `46201040321` (pull_request, sha `17233727`,
build 36 / gate 144 / cpu 432) and run `46201320513` (push, sha `2e0e472e`, build 36 / gate 134 /
cpu 428). The file now holds **128 data rows**; the last five are `46194980889`, `46195293244`,
`46195570451`, `46201040321`, `46201320513`, and the medians are

```
cpu_s 428   build_s 36   gate_s 140
```

The `388 / 37 / 117` figure that `STATE.md` and the v0.5.0 close carry was correct for the 122-row
file at that time and is **superseded by measurement**, not wrong; the opening commit records the
correction where the stale figure lives. [OBS]

**The allowance is a standing constant (D-58): 21 hosted cpu-s, hard ceiling 5.6.** The binding
constraint for this milestone is the **ceiling**, not the allowance.

| phase | hosted cpu-s | basis |
|---|---|---|
| 25 The Applicability Vocabulary | 1.01 | kind over 48 rows, one consolidated stand-in, the FIFO stand-in, 8 registry rows |
| 26 Classify and Freeze | 1.18 | four columns, one consolidated stand-in, the falsifier stand-in **pair**, ancestry check, 6 registry rows |
| 27 The Measured Set | 2.74 | the canary (1 variant, 1 generator, dev preset) 1.81, 27 rows, 4 probe ids, 1 stand-in, 10 registry rows |
| 28 The Per-Family Sweep | *1.05* | **dropped** — see below |
| 29 Count, Defer, Lookup | 0.14 | lookup, deferred list, 3 registry rows |
| **Σ** | **5.07** | 24.1 % of 21, **90.5 % of the 5.6 ceiling**, local equivalent 3.03 |

With Phase 28 the sum is **6.12 = 109.3 percent of the ceiling**, so it is dropped at the opening
(D-73). **The naive mechanism is 81.2 hosted cpu-s** — 1,450 percent of the ceiling and a hosted
`build_s` from 35 s to about 75 s — because a per-variant regeneration of four tables under both
presets costs 11.76 + 11.50 local per batch. The milestone fits only with the canary and the
consolidations; both are frozen here, not negotiated at plan time.

**90.5 percent of the ceiling is tight, and that is recorded as the milestone's cost risk:** a 10
percent overrun on Phase 27 (a second canary family, a probe run twice) puts it at 99.5 percent and
the next overrun crosses. The pre-committed lever order (cost scoping §4.1, L1–L6) decides; dropping
a check, oracle, golden or pinned-default test is never a lever.

**Registry delta, declared before Phase 25 and recomputed at its start commit (I13):**
`gates=162 → 167`, `lines=439 → 449`, `controls=418 → 423`, the eleven toy count files and both toy
requirement records `+5` each; `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`,
`rights-pinned=4/4`, `handoffs=9` unmoved.

**Appended 2026-11-29 — the release run's row.** The v0.5.0 tag push ran the release workflow (run
`46225765697`, `push`, `2e0e472e`, `success`, build 41 / gate 159 / cpu 519) and its row was
appended because every hosted run is a row. The window then recomputes to `cpu_s` **432** /
`build_s` **36** / `gate_s` **144** over **129 data rows**. The figures above (`428 / 36 / 140`, 128
rows) were correct for the file at the moment of the opening act and are **superseded by measurement,
not wrong**; the milestone's prices are local-measurement figures and do not move with the window
(D-55). No other line of this frozen record changes.

---

## 6. The correction this milestone owes the roadmap

The v0.5.0 mid horizon named TOOL-11's gate as *"a test-only generated table that builds under both
existing presets without a third configuration (D-52's own reversal trigger)"* and its falsifier as
*"a measured dependents list that differs from Phase 19's predictions"*. Both are measured defects
[OBS], recorded here and corrected by an **appended note** in the live roadmap (the archived
v0.5.0 roadmap is not touched, I9):

- The named gate is satisfied **twelve times** by existing test-only generators referenced only from
  `tests/CMakeLists.txt`, and this milestone's own scoping pass built a thirteenth (a 3-profile
  scratch root, `cmake --preset dev`, 1.21 s). A predicate already true cannot falsify (lesson 20).
- The named falsifier's live surface is **2 of the 48 fields**: Phase 19's per-field delta table
  covers four fields, two of which are `tier4-community` and outside the 48, and the one 16-cell
  matrix it did cover was **already confirmed** before the run.

The replacement is §2's three-axis pre-registration with a count that is legal in both directions.

---

## 7. Risks, and what this milestone refuses

| risk | counter |
|---|---|
| **The all-zero ledger** — green everywhere while nothing was measured | the four-limb guardrail: `live=<n>`, the falsifier stand-in pair (`differ=0` and `differ=1` both required), the consulted-count limb, and the close's one sentence `measured=<n> of 48` |
| The variant profile is committed "just for the test" | `profile-duplicate-id` against the duplicate-free 155-id pin; W20; R10 |
| A prediction fitted to its result | the freeze is an ancestor, sha256-pinned; a difference is an appended deviation (D-69) |
| Generator acceptance mistaken for liveness | `live=<n>` counts mutations **found in the generated table**; the four generators accepted both probe mutations with no range objection [OBS] |
| The cost ceiling crossed by a well-meaning probe | one canary, one variant, one preset (D-67, W20.1); a second variant is refused at review, not repriced |
| An owner image or its digest entering a witness | the five-part rule and the two scoped refusals W18.1 puts in the kind as an **ancestor** of the first ledger row (D-72, R14) |
| The records backlog swallowing the milestone | D-74: three rows owed now, 31 stay deferred by name |

**What it refuses, explicitly.** A params-injection seam in `ivs_create_options` (R9). A variant
profile anywhere but a scratch root (R10). One control, golden, rebuild or preset launch per field
(R11). Any claim at any tier resting on a ledger row, a prediction or a measurement, and any tag,
value, digest, snapshot-literal or golden move (R12). A `docs/formats/` page for the ledger (R13).
A new `data/rights/` row or the reuse of one (R14). Pricing or checkpointing against a quoted window
(R15). Folding the parked records backlog into a phase (R16). A D10 measurement, a D11 run, or any
statement about what the owner's own content looks or sounds like.

**What it deliberately does not do.** It does not decide a single profile field, does not raise any
claim above `provisional`, does not resolve D10 or D11, does not publish the milestone as a
capability, and does not claim that "every unknown is measured" unless the close can print the
counts that earn the title.

---

## 8. The frozen guardrails

`.planning/ops/GUARDRAILS-v0.6.md` is the binding set. It carries v0.5's W1–W13, W15–W17, I1–I11,
R1–R8 and A1–A6 forward **by citation**, supersedes W14 with W14′, adds W18–W23 (dependents ledger,
prediction freeze, variant probe, bounded directory read, discharge taxonomy, applicability), I12–I14,
C5–C7, R9–R16 and the five atomic commit shapes A7–A11. `GUARDRAILS-v0.5` is marked superseded and
its rows still bind where v0.6 cites them.

---

*Frozen 2026-11-28. The next artifact is `.planning/REQUIREMENTS.md`, then the roadmap by
`gsd-roadmapper`, then `/gsd-autonomous`.*
