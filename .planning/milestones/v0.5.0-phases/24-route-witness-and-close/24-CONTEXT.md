# Phase 24: Route, Witness and Close - Context

**Gathered:** 2026-11-28
**Status:** Ready for planning

<domain>
## Phase Boundary

The milestone's closing phase, and the only one whose deliverable is **evidence about the project itself** rather than a capability. Five things must be true at the close commit and each is a record a stranger can check:

1. The **Ubuntu container gate actually ran** — `docker info` probed at the start commit, `tools/gate-linux.sh` run with its container, image and volume named `ivs-gate-linux`, `build/gate-linux.log` copied **before** anything else runs, its summary token string equal to the macOS gate's byte for byte, the `ivs-*` container/image/volume gone afterwards. A gate that did not run is written as `not run` with the probe's rc and a carried debt row — never a pass.
2. A **clean-state limb inside the existing `hygiene` step** counts named paths from an ids file (never a directory walk, which hangs on a FIFO), fails on a planted FIFO for its own stated reason, passes on a cleaned tree, and prints its own selftest count. The three named root paths (`fifo.in`, `fifo.out`, `two.bin`) are removed or accepted as debt with the reason and an owner-facing line.
3. The **packet, the ledger and the six resolver rows are reconciled for the exit the tree is in**. The tree is in **Exit B** (`admissible=2 prints-rule=0`): the packet is named the only recorded resolver, the six rows stay `open` with an appended pointer, and `handoffs` stays 9.
4. Every sentence the milestone **falsified is corrected inline *and* by an appended amendment**: `docs/handoffs.md` H16-2, `docs/owner-images.md` "What this route does not do", `docs/runner.md`'s "the only way anyone sees the owner's own run", and the D11 "state of this host" line made host-independent.
5. The **cost window is recomputed by arithmetic** at the close commit and charged against the 21 hosted cpu-s allowance with one checkpoint word per phase; the **release decision is one recomputed line**, `RELEASE-OPS.md` (i.4) appended only because Phase 23 shipped; and the close record carries the nine sections of `GUARDRAILS-v0.5` §7 with the four dispositions the milestone owes.

**In scope:** `tools/gate-linux.sh` and its log; one limb and one selftest inventory inside `hygiene`; the ids file naming the root paths; the three root paths' disposition; the packet/ledger/resolver reconciliation; the four stale-sentence corrections (inline + appended amendment); the cost window and the checkpoint words; the release line; the close record; one `ci-runs.tsv` push row; the close-rows commit.

**Out of scope:** any new capability, any new gate step, fault or golden, any claim, any content byte, any re-opening of the closed source list (D-59: a later finder appends a candidate and re-opens a field, it does not re-run the search), any change to the four rival display-path rows' `open` status, and any reversal of D-31, D-49 or D-62. The milestone's software version bump is **this phase's release decision**, not phase 23's.

</domain>

<decisions>
## Implementation Decisions

> **The `D24-NN` ids are phase-local tracking handles, not provenance** — same convention as phase 23's `D23-NN`, adopted because `check.decision-coverage-plan` hard-blocks a decision-shaped `<decisions>` block with no `- **D…-NN:**` bullet. The authority for each is the record named in its own text (GUARDRAILS-v0.5 §7, the ROADMAP criteria, W15/W16, D-63).

### The container gate (W16, criterion 1)
- **D24-01:** `docker info` is probed at the phase's start commit and its rc recorded before anything runs; the run's log is copied to `build/gate-linux.log` **first**, and the log's `gate: PASS` line and token string are compared to the macOS gate's byte for byte. — **Reversibility:** one-way — a gate that ran but was not recorded cannot be told from one that did not run, which is exactly the debt W16 exists to discharge.
- **D24-02:** The container, image and volume are all named `ivs-gate-linux` and all three are removed after the run; a leftover `ivs-*` container, image or volume is a close blocker. — **Reversibility:** costly — a leaked container holds the owner's CPU and disk and makes the next run's evidence ambiguous.
- **D24-03:** If docker does not answer, a visible `not run` line carrying the probe's rc plus a carried debt row is written, and the phase still closes. — **Reversibility:** reversible — the line is a record, not a mechanism.

### The clean-state limb (W15, D-63, criterion 2)
- **D24-04:** The limb lives **inside the existing `hygiene` step** as an in-step selftest case — never a new gate step (`steps` stays 38). It counts named paths from `data/expected/root-paths.ids`, never a directory walk: `fifo.in` and `fifo.out` are named pipes that `git status`, `git ls-files --others` and `git check-ignore` all fail to report, and a recursive reader over the root blocks forever. — **Reversibility:** costly — a directory-walking limb hangs on the very defect it is meant to find, which is the failure mode the scoping measured.
- **D24-05:** Two tokens: `hygiene-special-path: <rel>` for a named path that exists and is a FIFO/socket/device/dangling symlink, and `hygiene-root-leftover: <rel>` for a named ignored **regular** file at depth 1. The step prints `hygiene-selftest=3/3`: the planted FIFO must fire, a plain tracked file at the same name must **not**, and an ignored regular file at depth 1 must. — **Reversibility:** costly — the three limbs are one guard and its two specificity controls; dropping one makes the other two unfalsifiable.
- **D24-06:** The three named root paths are **removed**, not accepted as debt: they are untracked throwaway probe leftovers (two FIFOs from 2026-11-25 and a 2-byte `two.bin` hidden by `*.bin`), nothing reads them, and the limb's own selftest plants its own FIFO under `mktemp -d`, so removal costs no evidence. — **Reversibility:** reversible — the limb's selftest recreates the defect on demand; the files themselves are untracked and worthless.

### The packet, the ledger and the six rows (criterion 3, Exit B)
- **D24-07:** On **Exit B** the packet (`D10-VID-08`) is named the **only recorded resolver** and its row stays `not-performed` with `evidence: none`; the six retired source resolvers stay `open` in `data/discrepancies.json` with one appended dated pointer each, never marked resolved, and `pending-resolvers` stays 20 while `open` stays 101. — **Reversibility:** one-way — marking a discrepancy resolved because a source route closed would be the count-going-down-is-not-evidence defect the milestone exists to refuse.
- **D24-08:** `handoffs` stays **9** and no new handoff row is added: the look act is already `H16-2` and the paraphrase judgment is a review act under a committed protocol. No claim cites a handoff. — **Reversibility:** costly — a tenth handoff row would move a pinned count and re-introduce a human-only item as an exit criterion.

### The stale-text sweep (criterion 4)
- **D24-09:** Each falsified sentence is corrected **inline and by an appended amendment**, never one or the other: `docs/handoffs.md` H16-2, `docs/owner-images.md` "What this route does not do", `docs/runner.md`'s "the only way anyone sees the owner's own run", and the D11 "state of this host" line made host-independent. — **Reversibility:** costly — an inline-only correction loses the record of what was believed and why it was wrong; an appended-only amendment leaves the false sentence standing where a reader finds it first.
- **D24-10:** The sweep also covers every other recorded fact this milestone changed: `docs/handoffs.md`'s "SKIPPED (D11)" line, the roadmap's bank-modes gate, and any `claims`/`provisional` figure quoted **unconditionally** (D-61 makes them conditional on the exit). — **Reversibility:** reversible — one grep and one correction each.

### The cost window and the release line (criterion 5)
- **D24-11:** The cost window is recomputed **by arithmetic** at the close commit from `.planning/ci-runs.tsv` — last-five medians and the token line — and charged against the 21 hosted cpu-s allowance with **one checkpoint word per phase** (`discharged-within-allowance` / `reprice` / `lever-required`). No figure is quoted from a document. — **Reversibility:** costly — a quoted figure that disagrees with the file is a defect to correct, and the checkpoint vocabulary is the milestone's own cost record.
- **D24-12:** The release decision is **one recomputed line**: the `RELEASE-OPS.md` (i.2) line, plus **(i.4)** appended (never (i.2) edited) because Phase 23 shipped, plus the claim table regenerated only on Exit A — which this tree is not, so the claims table does not move. The software version bump (a minor bump under D-30 because a new build-only target shipped) is decided and recorded here. — **Reversibility:** one-way — a release line written after the fact, or one that names an artifact the archive does not carry, is a false claim about what ships.

### The close itself
- **D24-13:** The close record carries the **nine sections** of `GUARDRAILS-v0.5` §7 and the **four dispositions** the milestone owes: which exit Phase 22 took (with the ledger's closed size), whether Phase 23 was dropped (it was not), the six resolver rows (still `open` with an appended pointer), and the statement that no new handoff row was added and no claim cites one. — **Reversibility:** one-way — the close record is the only document a stranger reads to decide whether the milestone is real.
- **D24-14:** The close rows land in **one** commit, and its push row is recorded as an `event=push` row in `.planning/ci-runs.tsv`; the merge/push row that would open the next milestone is deferred by exactly one commit and named as such (lesson 30). — **Reversibility:** costly — an unrecorded run is a close blocker, and a row attributed to the wrong commit is a false record.

### Decided autonomously
- **D24-15:** [Ids file] Q: "What names the root paths the limb counts?" → Selected: "`data/expected/root-paths.ids`, one relative path per line, comments allowed, and the three names it carries are the ones the tree actually has" — one inventory file; nothing but the limb reads it.
- **D24-16:** [Limb placement] Q: "A new step or a limb in `hygiene`?" → Selected: "an in-step selftest case in `tools/check/steps/hygiene.sh`, with its rows in the existing hygiene selftest inventory" — `steps` stays 38 and the inventory rule is the one the project already enforces.
- **D24-17:** [Selftest fixtures] Q: "Where do the planted FIFO and the two controls live?" → Selected: "under `mktemp -d`, created and removed by the case itself — no control directory, because `MAKE` has no FIFO verb and `build_tree` copies with `cp -R`" — the scoping measured that no control directory can carry this defect.
- **D24-18:** [Container naming] Q: "One name or three?" → Selected: "`ivs-gate-linux` for the container, the image and the volume alike, and the cleanup names all three" — one name is one grep to verify removal.
- **D24-19:** [The three root paths] Q: "Remove or accept as debt?" → Selected: "remove, and record the removal with its before-state in the close record" — see D24-06.
- **D24-20:** [Push row] Q: "When is the push row written?" → Selected: "after the push, from the run's own id, appended to `.planning/ci-runs.tsv` in a follow-up commit that names the row" — a row written before the push would be a prediction.

### Claude's Discretion
None — every answer came from a frozen upstream record (GUARDRAILS-v0.5 §7, the ROADMAP criteria, W15/W16, D-59/D-61/D-63) or from the reversible-technical block above.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tools/gate-linux.sh` — the container gate helper, already carrying the `ivs-gate-linux` naming and a `not run` path; it is a local pre-push helper, not a gate step.
- `tools/hygiene.sh` and `tools/check/steps/hygiene.sh` — the clean-state step; its `--tree` mode is the fourth limb's host.
- `data/expected/hygiene-selftests.ids` (or the inventory the step actually reads) — where the three new selftest rows go, in the same commit as the cases.
- `tools/check/important-gates.ids` — the registry; the limb's row is one row, and its count file moves with it.
- `.planning/ci-runs.tsv` — the run ledger the cost window is computed from.
- `RELEASE-OPS.md` — the (i.2) line and the (i.4) append.
- `data/expected/handoffs.ids` and `docs/handoffs.md` — the nine rows and their prose.

### Established Patterns
- Every capability is an id inside a suite that already runs: no new gate step, fault or golden.
- A pinned count is compared to a named expectation file, never to nothing.
- A stale sentence is corrected inline **and** by an appended dated amendment; the amendment is never a rewrite of the original.
- A run is recorded from its own id, after it happened.
- The close is a commit a stranger can check: `git status --porcelain` empty, one worktree, no stashes, no FIFO at the root.

### Integration Points
- `tools/check/steps/hygiene.sh` ← the new limb and its three selftest cases.
- `data/expected/important-gates.ids` + its count file ← the limb's registry row.
- `.planning/ci-runs.tsv` ← the container run and the push row.
- `docs/handoffs.md`, `docs/owner-images.md`, `docs/runner.md` ← the four stale sentences.
- `RELEASE-OPS.md` ← (i.4).
- The milestone archive path ← the close record.

</code_context>

<specifics>
## Specific Ideas

- **The tree is in Exit B** and every record this phase writes must say so in the tree's own literal form: `exit B — the list is closed, nothing was decided` (`admissible=2 prints-rule=0`). A record that prints `claims=29` unconditionally is the G-01 defect.
- **`claims=29`, `provisional=28`** and they do not move: Exit B mints no claim.
- **`pending-resolvers` stays 20 and `open` stays 101**; the six rows gain an appended dated pointer, never a status change.
- **The three root paths exist now**: `fifo.in` and `fifo.out` are named pipes dated 2026-11-25, `two.bin` is a 2-byte regular file hidden by `*.bin`. The close record records them as they were found and as removed.
- **The push row is deferred by exactly one commit and named** (lesson 30).
- **`build/gate-linux.log` is copied first**, before any other command runs, so a later failure cannot destroy the only evidence that the gate ran.

</specifics>

<deferred>
## Deferred Ideas

- **Re-running the closed source list** — refused by D-59; a later finder appends a candidate and re-opens a field.
- **Marking any discrepancy resolved because a source route closed** — refused; a count going down is not evidence.
- **A tenth handoff row for the look act** — refused; `H16-2` already covers it and `handoffs` stays 9.
- **A new gate step for the special-path limb** — refused; `steps` stays 38.
- **Scheduled fuzzing, a second profile, PAL, ECS, IntelliVoice, a shipped host** — all out of this milestone; a shipped host remains D-49's reversal and an owner decision.

</deferred>
