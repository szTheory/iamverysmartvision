# Guardrails v0.6.0 — Every Unknown Measured

**Status:** current, 2026-11-28. Supersedes `GUARDRAILS-v0.5.md`; **its rows still bind wherever this
file cites them**, and its text is kept as recorded.
**Scope:** every phase of v0.6.0 (25, 26, 27, 29; 28 dropped) and every agent working on it.
**Companion records:** `.planning/milestones/v0.6.0-CONTEXT.md` (frozen scope, D-67..D-74),
`.planning/research/v0.6.0-scoping-{phases,cost,rights,verification,guardrails}.md` (the reasoning
and the measurements). This file is the **obeyable** set; the scoping files are the **argument**.

Do not re-ask the owner anything this file, `.planning/AUTONOMY.md` or `.planning/ops/INDEX.md`
already answers. Recompute every figure; never quote one.

---

## 1. The row set

### 1.1 Carried forward, by citation only (not restated — read the source)

| rows | where | note |
|---|---|---|
| **W1–W13** | `GUARDRAILS-v0.5.md` §1 | W1's retarget chain binds as written until Phase 29 prints `lookup-rows=48` (C7); W9's append-only shape governs the two new `.ids` files; W11's count-gate contract governs every printed count here; W12/W13 are untriggered (no page is opened, no enumeration precedes a read) |
| **W15, W16, W17** | `GUARDRAILS-v0.5.md` §1 | W15's named-path clean-state limb and W16's container-gate-as-a-phase-exit are binding on every phase; W17 is carried as the present limb's row, unchanged |
| **I1–I11** | `GUARDRAILS-v0.5.md` §1.4 | I1 (no new gate step, fault or golden), I2 (`prefix-files=11`), I4/I5 (price from the plan's own start commit), I7 (three artifacts in one commit), I9 (archives append-only), I11 (`rights-pinned=4/4`, `handoffs=9`) bind in full |
| **R1–R8** | `GUARDRAILS-v0.5.md` §1.4 | R1 (a measurement is not a decision), R3 (no third-party byte or digest in a tracked path), R4 (no bank-mode/`.cfg`/container-v2 plan), R8 bind in full |
| **A1–A6** | `GUARDRAILS-v0.5.md` §1.5 | the six atomic commit shapes of v0.5; A7–A11 below are this milestone's |

### 1.2 Superseded / retired by name

| retired | reason | replacement |
|---|---|---|
| **W14** | the claims pair is no longer conditional on an exit: this milestone mints nothing | **W14′** (§1.3) |
| the roadmap's **D-52 falsifier** ("the variant tables build") | satisfied twelve times before the work starts (a predicate already true cannot falsify) | **W19**'s count falsifier |
| the **hand-written per-field retarget search** | it is a search, not a check, and cannot be re-run | **W18**'s lookup, **conditional** on Phase 29 printing `lookup-rows=48` (C7) |
| **`r = cpu_s / build_s`** | retired at v0.2.0 (lesson 29); carried retired so no plan re-derives it | `cpu_s` with the per-step profile |
| the **`claims-exit.ids` mechanism** (designed, never built) | building it is a new capability, refused by this milestone's scope | parked by name (`M-08`); W14′ carries the prose half and states the gap |

**Zero checks are retired by this milestone.** The 13 `*.default-pinned.*` ids, the 16-cell
`stic.disc.*` sweep and `goldens=29` all stay.

### 1.3 New rows

Each row is one sentence of rule, its discharge, and the thing that proves the mechanism can fail.
Every stand-in is committed (I7) and every liveness guard is shown doing the work, not the comparison
(lesson 20).

**W14′ — the claims line carries its condition.**
*Rule:* every phase record, SUMMARY, close record or gate tail that prints the pair prints it **with
its condition on the same line** — `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag
moves, no source is read, no handoff resolves` — and the three acts that could move it are named as
stops. *Discharge:* **review** (the numbers are the `claims` step's; the condition is a reader's) —
stated as a gap, never implied away. *Stand-in:* a record printing the bare pair is refused at verify
and the refusal is recorded. No registry row is minted for the condition.
*W14′.1:* the three stops are a field tag moving to a document's tier (W1′, needs a hashed tier 1–3
read), a measurement treated as a decision (R1), and a handoff resolving (`kinds/claim.cmake` refuses
`handoffs.ids`). `measured-hardware` is unreachable (`claim-measured-without-d10`).
*W14′.2:* every artifact here has evidence tier **`none`**. A ledger row is a classification, a
prediction is a pre-registration, a measurement row is an observation of this tree against itself.

**W18 — a retarget reads a row, not a search.**
*Rule:* when a field's dependents are written or changed, the ledger row, its `applies` and
`discharge` cells, the denotation pins, the ids inventory, the kind's header grammar, the registry
row and the eleven toy mirrors move in **one** commit — and a field with no measured dependents may
not be written as if it had them. *Discharge:* **gate** — the `profile-dependents` kind dispatched
through the **existing** `profile` step (`steps=38`), set equality with
`data/expected/profile-dependents.ids` in both directions, `partition=48/48` recomputed
arithmetically, and the **consulted count printed and compared to the row count**.
*Stand-in:* `profile-dependents-empty-evidence` (a row with an empty evidence cell is refused by
name); the liveness guard is the consulted-count comparison, so an empty comparison cannot read as
agreement.
*W18.1:* the kind's **two rights refusals are an ancestor of the first ledger row**, proved with
`git merge-base --is-ancestor`: `profile-dependents-digest: <row>/<column>` (a 64-hex token in any
cell except the frozen-prediction `sha256` column) and `profile-dependents-owner-observable: <row>`
(an observable naming a picture, frame, pixel, `.ppm`, `.wav`, `.vraw`, `.ivsn`, `.ivst` or a path
outside the work tree). W17's ordering, applied to a ledger.
*W18.2:* a sixth column, a fourth vocabulary word or a changed separator is a **W9-shaped append**
with its own commit, never an edit of a frozen row set.

**W19 — a prediction is never fitted to its measurement.**
*Rule:* a prediction row is committed and sha256-pinned **before** the run it predicts and proved an
ancestor of the first measurement commit; a measurement that differs is an **appended deviation with
its own commit**, never an edit of the frozen prediction — and the falsifier is a count that can
report both zero and non-zero. *Discharge:* **gate** for the pin and the ancestry limb; **review** for
"was it written before the run". *Stand-in:* `profile-predictions-stale`; the falsifier's stand-in is
a **pair** — one predicts X and measures Y and must report `differed=1`, one predicts X and measures
X and must report `differed=0`. A falsifier that can only report `differed=0` is refused at plan
review.
*W19.1:* the freeze names its commit: `data/expected/profile-predictions.ids` carries path + sha256,
the phase record names the freeze commit, and the plan proves the order.
*W19.2:* `none-predicted` is a **token, not an absence**: a measurable field with no credible
prediction is re-classed `deferred` **before** the freeze, and the count prints it.

**W20 — the variant probe lives in a scratch root, and liveness is measured.**
*Rule:* a variant profile lives only in a scratch root (`build/` or `/tmp`) and never in
`data/profiles/`; the gate regenerates **exactly one** canary variant; the probe loads only committed
project-authored fixtures; and no per-field control, golden, rebuild or preset launch exists.
*Discharge:* **gate** — `profile-duplicate-id`, the canary inside `c-build`, and `covered=4/4` read
from the four generated includes' own `*_PROFILE_COUNT` macros; plus each phase's printed
`git diff --name-only <start>..HEAD -- data/profiles/`. *Stand-in:* a variant planted in
`data/profiles/` is refused against the duplicate-free 155-id pin. *Liveness:* `live=<n>` counts
variants whose mutation was **found in the generated table** — the four generators accepted both
probe mutations with no range objection, so acceptance proves nothing.
*W20.1:* one variant is the cap, not a preference: two is 7.48 hosted cpu-s = 134 percent of the 5.6
ceiling. A plan that regenerates a second variant is refused at review, not repriced.
*W20.2:* the probe is a `GEN_`-shaped target with `CONSUMER core:<src>` under `tests/` or `cmake/` —
**never under `tools/`**, which would trigger W4's packaging chain for a tool that installs nothing.

**W21 — a directory reader stats before it opens.**
*Rule:* a reader that globs a directory **stats before it opens**, refuses a non-regular file **by
name**, and never takes a recursive content read over a directory — so a FIFO at a globbed path is a
named refusal in under a second, never a hang. *Discharge:* **gate** — an in-step selftest of
`sources-ledger.cmake` printing `fifo-refused=1`, riding the existing `sources-ledger` step.
*Stand-in:* a FIFO planted in a scratch copy of `data/rights/` is refused by name (today `timeout 15`
returns 124 with no output). *Liveness:* the same run reads the same directory's legitimate rows and
prints the count, so a reader that refuses everything is itself refused.
*W21.1:* this is W15's **model, not a second copy of it** — W15 lists named paths at the root, this
reads a directory; two limbs, two stand-ins.

**W22 — every rule row states what discharges it.**
*Rule:* every rule row states `gate`, `review` or `none` with a pointer: `gate` → a
`<gate> <kind> <id>` triple the registry actually holds, `review` → a committed record plus a dated
line in it, `none` → the debt row id **and** a reversal condition. *Discharge:* **gate** — the
`profile-discharge` kind, `denotation=3/3` word→meaning pairs (W11.3's `VOCAB_PAIRS` shape, reused),
and three named refusals. *Stand-ins:* one per value —
`profile-discharge-unregistered: <rule>/<pointer>`, `profile-discharge-review-missing`,
`profile-discharge-none-unrecorded`. *Liveness:* `denotation=3/3` is a **pair** count, so a vocabulary
that lost a word fails rather than shrinking quietly.
*W22.1:* one spelling — the stored tokens are `gate | review | none`; no plan writes the long form.
*W22.2:* the worked conversions are the acceptance test: `W11.2 → none` (pointers `F-07`, `M-09`;
reversal = an append-only `id`+`read_disposition` inventory with a subset check), `I9 → review`,
`ci-runs.tsv → none` (`R-04`). A `review` row whose pointer does not resolve is refused, so `review`
cannot become the polite word for `none`.

**W23 — a blank is a refusal, never agreement.**
*Rule:* a cell whose evidence is absent reads `not-applicable: <reason>` from the closed three-word
vocabulary (`generator-read`, `generator-unread`, `core-read`); a blank is a refusal; the kind prints
how many rows it consulted. *Discharge:* **gate** — the same kind, `applicable-vocab=3`,
`denotation=3/3`, and `profile-dependents-empty-evidence` (one mechanism serving W18 and W23, **not**
a second registration). *Stand-in:* an empty evidence cell is refused by name; a fourth word is
refused by the denotation pin. *Liveness:* the consulted count printed against the row count.

### 1.4 New invariants, conditionals, refusals

**Invariants**

| # | invariant | mechanism |
|---|---|---|
| **I12** | `data/profiles/` gains exactly two directories — `predictions/` and `measurements/` — and **no profile file**. `profile-fields.ids` stays **155**, `unknown-fields=48` unmoved, no field tagged, valued or retagged | gate (`profile-duplicate-id`, the 155-id pin) + the printed `git diff --name-only <start>..HEAD -- data/profiles/` limb in every phase's verify block |
| **I13** | the registry delta is declared before Phase 25 and recomputed at its start commit: `gates=162→167`, `lines=439→449`, `controls=418→423`, eleven toy count files and both toy requirement records `+5`. The four new counts (`partition=48/48`, `applicable-vocab=3`, `discharge-vocab=3`, `lookup-rows=48`) each name their file **and the plan's own start commit sha** | gate (`important-gates-count.ids` + the eleven toy mirrors, two-direction) + I10. Every figure recomputed at that commit, never incremented |
| **I14** | the measurement is **printed, never implied**: Phase 27's exit and the close carry `covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n>`, and the close adds one sentence saying the rows were taken once and pinned, so a later generator or profile change can invalidate a row without the gate noticing | gate (counts read from files) + **review** (the sentence). The sentence is the honest half: re-measuring all fields is 77.9 hosted cpu-s, so the canary narrows the gap and does not close it |

**Conditionals** (a plan names its branch before it starts)

| # | conditional |
|---|---|
| **C5** | **Phase 28 is dropped at the opening** by arithmetic (6.12 > 5.6, D-73). Dropping costs the separability claim and nothing else; the close records the drop and the price. Restoration requires the measured charge at Phase 27's close to be ≤ 4.55, by an appended roadmap note |
| **C6** | **The canary is one variant.** If it cannot fit inside `c-build`'s budget, the pre-committed lever order decides (cost scoping §4.1, L1–L6) and the phase writes `canary: not run: <reason>` as a **debt row** — never a pass |
| **C7** | **W1's hand-search is retired only by Phase 29's `lookup-rows=48`.** If the lookup does not land, W1 binds as written and the close says so in one sentence |

**Refusals** (a plan proposing one is rejected at review)

| # | refused |
|---|---|
| **R9** | a params-injection seam in `ivs_create_options` to make the deferred fields measurable — an ABI addition with a digest and an `api-effects` consequence, and a different milestone with its own decision row |
| **R10** | a variant profile anywhere but a scratch root — including "just for the test" in `data/profiles/` |
| **R11** | one control, golden, rebuild or preset launch **per field** (48 controls is 14.9 hosted cpu-s; 48 goldens breaks `goldens=29` for no new evidence class) |
| **R12** | any claim at any tier resting on a ledger row, a prediction or a measurement, and any tag, value, digest, snapshot-literal or golden move |
| **R13** | a `docs/formats/` page for the ledger — a format page is for a byte format with an outside reader; this ledger's audience is this repository's gate |
| **R14** | a new `data/rights/` row for a v0.6.0 artifact, the reuse of an existing one, and any cell naming an owner image, its digest, size, name or frame |
| **R15** | pricing or checkpointing against a quoted window — `STATE.md`'s `388 / 37 / 117` or the committed `387 / 35 / 120` before the owed rows landed. Both are defects; I5 is the rule |
| **R16** | folding the parked records-debt backlog into a phase. Three rows are owed now (F-12 → 25; `M-04` and the stale window → the opening commit); the other 31 keep their rows, milestones and reasons |

### 1.5 The atomic commit shapes (what may not be split)

| shape | commit contents | phase |
|---|---|---|
| **A7 the vocabulary commit** | the two closed vocabularies + `denotation=3/3` pins + the `profile-dependents` and `profile-discharge` kinds + their `schema/` entries + the **two rights refusals** + the consolidated stand-in and its liveness guard + the registry row + the eleven toy mirrors. **An ancestor of the first ledger row** (W18.1) | 25 |
| **A8 the ledger freeze** | the 48 rows at their closed size + `partition=48/48` + `profile-dependents.ids` + the `docs/profile-dependents.md` page *if taken* + the two-path append to `kinds/claim.cmake`'s artifact predicate | 26 |
| **A9 the prediction freeze** | one prediction row per measurable field + `profile-predictions.ids` (path + sha256) + the falsifier's registry row + its stand-in **pair**. **An ancestor of the first measurement commit** (W19.1) | 26 |
| **A10 a measurement** | the measurement row(s) + the appended per-field delta + (on a difference) an **appended deviation** with its own commit, never an edit of A9 | 27 |
| **A11 the lookup and the close** | the generated lookup + the deferred list with reversal conditions + the stale-text sweep + the close rows + the recomputed release line | 29 |

A commit that carries the left column of W18/W19/W20 and not its partners is a stop, not a re-bless.

**Appended 2026-11-29 (Phase 25, W22):** W14-prime's condition is stated in the rule above, and every
phase record of this milestone prints the pair with that condition on the same line, so a `review`
discharge of W14-prime points here. The v0.5.0 close prints the pair bare in its section 7: that record
is the finding W14-prime exists to name, never its discharge.

---

## 2. The retarget checklist a phase planner must walk

Paste into every plan's `<context>` and walk it in this order.

1. **Recompute, do not quote.** Print `git rev-parse HEAD` beside the five medians recomputed from
   `.planning/ci-runs.tsv`. A figure that disagrees with the file is a defect to correct where it lives.
2. **Name the rows.** Which of W1–W23 fire, which I/C/R rows bind, which atomic shape (A7–A11) the
   commit takes. A plan that names none is not yet a plan.
3. **Name the counts and their files.** For each count that moves: the file, the value at the start
   commit, the predicted value, the arithmetic. Every one obeys I10: file named, start commit sha
   named, no outcome by a pipeline tail.
4. **Predict both branches where a branch exists** (the falsifier, the drop, the refusal).
5. **Prove the predicate before committing the plan** (lesson 34, two limbs: an accept case and a
   near-miss), with the exact command.
6. **Never re-ask.** Cite `.planning/ops/INDEX.md`; a question a record answers is a defect.
7. **Name the container-gate obligation** for the phase (W16) and the hygiene limbs (W15, W21).
8. **Name the deferral records** — every row not closed names its next owner.
9. **Name the tier ceiling** the phase's artifacts sit under (here: `none`).
10. **Price from the plan's own start commit** against the frozen line, and say which lever (if any)
    was taken.

---

## 3. Tier ceilings

| artifact | highest tier it may reach | why |
|---|---|---|
| a ledger row (classification) | `none` | it is a statement about this tree, not about the machine |
| a prediction row | `none` | a pre-registration is not evidence |
| a measurement row | `none` | an observation of this tree against itself; an engine agreeing with itself is not an oracle |
| the lookup | `none` | it repeats ledger rows |
| any claim | **none may be minted** (W14′) | no tag moves, no source is read, no handoff resolves |

`measured-hardware` stays unreachable (`claim-measured-without-d10`). `CL-0002` remains the only
`established` claim.

---

## 4. Definition of done

### 4.1 What "done" means for a measurement milestone

A phase is done when **a printed comparison exists that a stranger can check**, not when a feature
exists. Concretely: the exit token string is printed from files, each count names its file and the
plan's start commit, every new check has its three artifacts, the falsifier can report both zero and
non-zero, the invariants print unmoved, both shells are green and `cmp`-identical, the container gate
ran or recorded `not run: <reason>`, the tree is clean, and every row not closed names its next owner.

### 4.2 The verify block (copy into every plan)

```sh
# 0. the window at THIS plan's start commit — printed before any pricing sentence (I4/I5)
git rev-parse HEAD; tail -5 .planning/ci-runs.tsv | cut -f8,10,13
# 1. both shells, sequentially, compared — never concurrently (lesson 33)
sh tools/gate.sh > /tmp/ivs-gate-sh.log 2>&1; echo "sh rc=$?"
dash tools/gate.sh > /tmp/ivs-gate-dash.log 2>&1; echo "dash rc=$?"
cmp /tmp/ivs-gate-sh.log /tmp/ivs-gate-dash.log && echo cmp-silent
# 2. the container gate (W16) — log copied FIRST, one ivs-<purpose> at a time
sh tools/gate-linux.sh; cp build/gate-linux.log /tmp/ivs-gate-linux-$(date -u +%s).log
docker ps -a --filter name=ivs-; docker images --filter reference='ivs-*'; docker volume ls --filter name=ivs-
#   if docker does not answer: `not run: <reason>`, never a pass
# 3. hygiene, the special-path limbs (W15) and the directory reader (W21)
sh tools/hygiene.sh --tree
# 4. the profile tree and the tree itself (I12, R14)
git diff --name-only "$(git rev-parse HEAD)"..HEAD -- data/profiles/
git status --porcelain
# 5. the invariants, each from its own named file (I1, I2, I11, I13)
#    steps=38 faults=238 goldens=29 prefix-files=11 rights-pinned=4/4 handoffs=9 gates lines controls
# 6. THE COMPARISON — this milestone's real exit (I14)
#    field=<id> variant=<id> member=<name> predicted=<token> observed=<token> differ=<0|1>
#    covered=4/4 live=<n> measured=<n> differed=<k> unmeasured=<n>
#    a differ=0 and a differ=1 row are both required in the stand-in pair
# 7. the claims line, WITH its condition (W14′)
#    claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves
```

### 4.3 Discuss-phase boilerplate

Every discuss session runs the fan-out of `.planning/AUTONOMY.md` section 2 (one research subagent
per decision point, breadth and depth through every role lens, an adversarial pass), synthesizes one
opinionated recommendation, **auto-selects it**, and records it in the phase's DISCUSSION-LOG. It
does not present a menu and does not stop for approval on a delegated decision. It answers in
writing: which W/I/C/R rows fire; the phase's exit token and the file each count comes from; the
three artifacts per new check; what is automated, throwaway, CI or handed off; the cost line and the
lever; and every `[UNK]` with what settles it.

### 4.4 The never-re-ask list

`.planning/ops/INDEX.md` is the one-hop index. Specifically never re-ask: the display-path question
(closed by D-59/D-66, D10 is the only resolver); whether to publish (`.planning/ops/RELEASE-OPS.md`);
whether to add a gate step (I1); whether a variant may be committed (D-67/R10); whether a measurement
is evidence (R1/W14′); whether an owner image may be a witness (D-72/R14); the cost allowance (D-58);
or anything `STATE.md`'s Deferred Items table already dispositions.

### 4.5 Verify-work boilerplate

`workflow.human_verify_mode = end-of-phase`: no mid-flight human checkpoints. The verifier checks the
exit token against files, the three artifacts per check, the falsifier's two directions, the
invariants, and the claims condition. Zero human UAT is expected; if an item is genuinely not
automatable it becomes a `handoffs.ids` row with `evidence: none` — never a pass, never a blank.

---

## 5. The opening acts (ordered and owned)

All are **orchestrator** acts; `.planning/ops/EXEC-RULES.md` forbids `gh`, pushes and tags to
executors.

| act | owner | contents |
|---|---|---|
| **Act 0 — the two owed rows and the window** | orchestrator | **done at this opening**: `sh tools/ci-record.sh 46201040321` and `46201320513` appended; window recomputed to `cpu_s 428 / build_s 36 / gate_s 140` over 128 data rows; one checkpoint line written in `.planning/CI-EFFICIENCY.md` |
| **Act 1 — the v0.5.0 release decision** | orchestrator | P1 is discharged (run `46201320513`, push, `2e0e472e`, success). Remaining blocker **P4**: no `v0.5*` tag exists. Order: tag `v0.5.0` on `2e0e472e` → the workflow creates the draft pre-release → `gh release view --json` → check P1–P8 → publish, or write `READY, NOT PUBLISHED: blocked by P<n>` with the evidence that clears it. **The decision is one line and it is recorded before v0.6.0's first phase starts** |
| **Act 2 — the opening commit** | orchestrator | this guardrail file + `.planning/milestones/v0.6.0-CONTEXT.md` + `REQUIREMENTS.md` + the roadmap near horizon and the appended falsifier correction + the `STATE.md` switch and the stale-window correction + `PROJECT.md` (current milestone and D-67..D-74) + the `INDEX.md` pointer + `M-04`'s restated skip reason and its Deferred Items row. Green before pushed: both shells compared, the container gate with its log copied first, hygiene, clean tree |
| **Act 3 — Phase 25's first plan** | `/gsd-autonomous` | A7 is a **phase deliverable, not a record**: it changes gate code, needs a committed stand-in and a liveness guard, and must be an ancestor of the first ledger row |

**What must be true before Phase 25 starts:** the two owed rows are in the ledger and the window is
printed; the v0.5.0 release decision is one line; the opening commit is merged with its push run
recorded; `GUARDRAILS-v0.6` is the file `INDEX.md` points at; the roadmap's near horizon names
phases 25–29 with 28 recorded as dropped; `REQUIREMENTS.md` carries the five requirements and the
traceability table; the tree is clean with one worktree and no stashes.

---

## 6. The close-state checklist

1. **Evidence and cost**: the arithmetic in `.planning/CI-EFFICIENCY.md` recomputed from
   `ci-runs.tsv`; the milestone's measured charge against the 5.07 line and the 5.6 ceiling; one
   checkpoint line per phase boundary with its three-word vocabulary.
2. **Tree and processes**: `git status --porcelain` empty on `main`; one worktree; no stashes; no
   `ivs-` container, image or volume; no background job, temp tree or open connection; the
   special-path limbs re-read (W15, W21).
3. **Debt re-booking**: the 34 distinct rows dispositioned — taken/closed (`F-12`, `M-04`, `T-03`),
   closed by the opening act (`T-01`), re-booked (the records-pass mechanism rows), parked by name
   with reversal conditions (`M-08`, `F-13`, `R-04`, `M-09`, `T-07`, `T-08`, `T-10`, `T-11`).
4. **Records reconciled**: `REQUIREMENTS.md` traceability, `STATE.md`, the roadmap archive, one
   CI-EFFICIENCY entry per run, `RETROSPECTIVE.md`, `ACCEPTED-DEBT` for every deferral, every handoff
   row dispositioned, a stale-text sweep over every record this milestone touched.
5. **The release decision, one line**: `PUBLISHED vX.Y.Z (prerelease)` or
   `READY, NOT PUBLISHED: blocked by P<n>`, recomputed, never assumed.
6. **The title sentence**: `measured=<n> of 48` and, if the title was not earned, one sentence saying
   so plainly.

**The order (do not reorder — each step can destroy the previous one's evidence):** copy the
container log first → `git status` → the ledger row → containers removed → processes and temp trees
removed → the tree clean → the records.

**Hygiene checklist:** every image, container and volume named `ivs-<purpose>` and removed; one
container gate at a time; log copied before anything else touches the tree; `/tmp` entries this
project made removed; no watcher, fuzzer or dev server left running; `git status` clean.

---

## 7. The silent failure this milestone must not have

**The all-zero ledger**: every count green, every stand-in passing, and nothing measured. The four
limbs that catch it — `live=<n>` read from the generated table, the falsifier's `differ=0` /
`differ=1` stand-in pair, the consulted-count comparison, and the close's `measured=<n> of 48`
sentence — are the reason this file exists. A phase that cannot print them has not finished, whatever
its other counts say.

---

## 8. Appended note (plan 25-01, 2026-11-29): I13's toy-file figure

Correction (a), recorded as an appended note because a frozen row is append-only (INDEX rule 4,
W9/I9). I13's row in section 1.4 says "eleven toy count files". Measured at plan 25-01's start
commit there are **eleven toy registries and ten toy count files**. The eleventh registry is the
`important-gates-count-stale` overlay, which deliberately carries no count file and inherits
`_good`'s; that inheritance is exactly what makes it a stale-count case, because its registry prints
one line fewer than the pin it inherits.

The measuring commands, run at the repository root:

    find tools/check/controls -name important-gates.ids | wc -l          # 11
    find tools/check/controls -name important-gates-count.ids | wc -l    # 10

The frozen I13 row is **not** edited. No other figure in I13 is restated here and no new count is
introduced: this note corrects one word ("count") in one row and states the two commands that
measure it.

## 9. Appended note (plan 29-03, 2026-11-30): W1's hand-written retarget search is retired — C7's condition is met

Appended, never an edit (INDEX rule 4, W9/I9). §1.2's retirement row for **W1's hand-written per-field
retarget search** is *conditional on Phase 29 printing `lookup-rows=48`* (C7). The token prints, so the
condition is met and the row is discharged — and the frozen §1.2 row keeps its `conditional` wording
word for word, because this note is what says the condition held.

**The token, read from the file the lookup reads.** `data/expected/profile-retarget.ids` was generated by
plan 29-01 in commit **`a54b696b`** (`feat(29-01): generate the retarget lookup and the deferred list from
the ledger`) and is regenerated and compared on every gate run by
`tools/check/profile-retarget.cmake`, cell by cell in both directions and by whole-file sha256 last. The
close's own run prints, on the `profile` step's one pass line:

    -- profile pass … measurable=29 deferred=0 deferred-named=19 lookup-rows=48 predicted=29 partition=48/48 …
    -- profile-retarget rows=48 named=19 none-measured=19 dependents=12 reversal-words=3

The commands that re-derive the figure, from the repository root:

    awk '!/^#/ && NF' data/expected/profile-retarget.ids | wc -l          # 48
    awk '!/^#/ && NF' data/expected/profile-deferred.ids | wc -l          # 19
    sh tools/gate.sh 2>&1 | grep -c 'lookup-rows=48'                      # 1

**What replaced the search.** The hand-written per-field reasoning was a search over 426 named artefacts
per field decision across 48 fields, and it could not be re-run. The generated lookup is a **row read**:
48 rows derived from `data/profile-dependents.json` joined to the committed prediction files and to the
`profile-dependents` kind's own class words, with a row that has no measured dependents reading
`none-measured` and never a blank (W23). A hand-edited row is a red gate, not an update.

**C7's other branch, stated so it cannot be taken silently.** Had `lookup-rows=48` failed to print (plan
29-01's branch (d)), this note would not exist: W1 would bind exactly as written and the close record
would carry one sentence saying so. A retirement recorded without its token is the defect C7 exists to
name, so the token above is the whole authority for this note.

**What did not move.** No gate name, step, control, fault or golden: `gates=168`, `lines` 490 → **491**
(one `mutant` row under the existing `profile-retarget` name, registered by plan 29-03 in the same commit
as EV-10's flip), `steps=38`, `controls=420`, `faults=238`, `goldens=29`. The eleven toy registries and
their ten count files are unmoved, because the toy row already covers this gate name and no toy
requirement record names EV-10.
