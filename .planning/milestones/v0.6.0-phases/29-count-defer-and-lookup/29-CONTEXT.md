# Phase 29: Count, Defer, and Make the Retarget Table a Lookup — Context

**Gathered:** 2026-11-30 (autonomous smart discuss, `.planning/AUTONOMY.md` §1)
**Status:** Ready for planning

<domain>
## Phase Boundary

Count and name every field this tree cannot measure, replace W1's hand-written retarget search with a
lookup generated from the ledger, and close the milestone in a state a stranger can check. It moves no
profile field, no tag, digest, snapshot literal or golden, and mints no claim.

Exit line: `-- profile pass … deferred-named=<m> lookup-rows=48 release=READY|PUBLISHED|NOT-PUBLISHED`
plus `-- gate: PASS … steps=38 faults=238 goldens=29 claims=29 provisional=28 prefix-files=11`.
Atomic shape **A11** (the lookup + the deferred list with reversals + the stale-text sweep + the close
rows + the recomputed release line).
</domain>

<decisions>
## Implementation Decisions

### The deferred count

- **`deferred-named=19`, not 0, and the roadmap's equality clause is superseded by measurement.** The
  ROADMAP's success criterion 1 says `deferred-named=<m>` "equals Phase 26's `deferred` count", which
  is **0** by construction (`data/expected/profile-classes-count.ids`: `deferred 0`). A token that
  must equal a constant cannot fail, which is the vacuous-check shape W19 and PLAN-LESSONS 20 refuse.
  The phase's own goal is to *name every field this tree cannot measure*: **13 `policy-refused` +
  6 `inert`** (`inert-gated 5` + `inert-adjudicated 1`) = **19**, each with its missing mechanism
  (`reason` from `data/expected/profile-deferral.ids`) and its **reversal condition**. `deferred=0`
  stays printed and unchanged beside it, so the two figures cannot be confused. The correction is
  recorded where the roadmap line lives, by appended note.
- **The 19 are named from the ledger, not from a second list.** The deferred list is derived from
  `data/profile-dependents.json` (`reason != none` or `applies == generator-unread`), joined to the
  class pin, and refused `-stale` against both. A hand-typed list of 19 is a second source of truth.

### The lookup

- **The lookup is generated and pinned, never hand-written.** `tools/check/profile-retarget.cmake`
  reads `data/profile-dependents.json` and writes `data/expected/profile-retarget.ids` — one row per
  field, **48 rows**, `<field> <applies> <discharge> <dependents|none-measured>`. The step regenerates
  it and compares byte-for-byte (`profile-retarget-stale` refuses), so the committed file cannot drift
  from the ledger. `lookup-rows=48` is printed **from the file the lookup reads** (W11), and a field
  with no measured dependents reads `none-measured`, never a blank (W23).
- **W1 retires only when the token prints (C7).** If the lookup does not land, W1 binds as written and
  the close says so in one sentence. The retirement is recorded in the guardrail's own file by an
  appended note naming `lookup-rows=48`.

### The close

- **The release decision is one recomputed line**, from the exact tested commit:
  `PUBLISHED vX.Y.Z (prerelease)` or `READY, NOT PUBLISHED: blocked by P<n>`; never assumed.
- **The title sentence is earned and stated:** `measured=29 of 48`, `unmeasured=0`, so TOOL-11's title
  condition is met — and the sentence still says the rows were taken once and pinned and that the gate
  no longer re-reads a generated variant table (I14, D-75).
- **The 31 parked records-debt rows keep their owners** (R16, D-74): `STATE.md`'s Deferred Items table
  names, for each, the milestone that will look at it and why this one does not.

### The decision this phase must carry to the close

- **D-73's restoration condition is met by measurement, and Phase 28 is restored by an appended note
  into the next milestone, not into this one.** C5 restores Phase 28 when the measured charge at Phase
  27's close is ≤ 4.55 hosted cpu-s; the measured charge is **1.06** (0.93 + 0.13), so the condition
  holds. Restoring a whole phase *inside* the frozen v0.6.0 scope would breach the milestone's frozen
  shape and its cost line; the record's own wording is "restored by an appended roadmap note, never by
  editing the frozen record". The close appends that note (Phase 28 / TOOL-14 scheduled as the first
  phase of the next milestone) and records `D-76` in `PROJECT.md`. `TOOL-14` stays `Deferred` until
  that phase runs — never `Complete`, never silently lost.

### Decided autonomously
- [Deferred] Q: "Is `deferred-named` the class pin's `deferred` count?" → "No — 19 named fields, with `deferred=0` beside it" — an equality with a constant cannot fail.
- [Lookup] Q: "Hand-write the 48-row lookup?" → "No — generate it from the ledger and pin it" — a hand-typed table is a second source of truth and drifts.
- [Lookup] Q: "New gate step for the lookup?" → "No — inside the existing `profile` step" — `steps=38` holds; one `cmake -P` per kind (L3).
- [Close] Q: "Restore Phase 28 into v0.6.0?" → "No — appended note into the next milestone" — the frozen scope and the cost line bind; D-73's own wording is an appended note.
- [Close] Q: "Release this milestone?" → "Decided at the close from the tested commit by P1–P8, recomputed" — never assumed here.

### Claude's Discretion
The lookup's exact column order and separator, the deferred list's file name and its pin, and the
sweep's mechanical form are the planner's, provided each count names its file and its start commit and
each new refusal has its stand-in.
</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/profile-dependents.json` — the 48-row ledger (id, field, applies, discharge, reason, evidence, observable).
- `data/expected/profile-classes-count.ids` — `classified 48 / inert-gated 5 / inert-adjudicated 1 / policy-refused 13 / measurable 29 / deferred 0 / predicted 29`.
- `data/expected/profile-deferral.ids` — the four deferral words and their meanings.
- `tools/check/profile-predictions.cmake` — the falsifier idiom (stat before open, pin + `-stale`, both directions).
- `tools/check/steps/profile.sh` — the one pass line, `gate_fail`/`gate_finish`, the in-step selftest harness (47 cases at this writing).
- `.planning/ops/RELEASE-OPS.md` — the release step order and checks P1–P8.

### Established Patterns
- A measurement is a printed comparison; a count is read from a file; a pin has a `-stale` refusal; a blank is a refusal (W23).
- The gate is history-blind; ancestry is `review`-discharged with a recorded probe.
- Recompute, never quote: every figure names its file and the plan's own start commit.

### Integration Points
`tools/check/profile-retarget.cmake` (new), `data/expected/profile-retarget.ids` (new),
`data/expected/profile-deferred.ids` (new) + its count pin, `tools/check/steps/profile.sh` and its
inventory/count pins, `data/expected/important-gates.ids` + its pin + the eleven toy mirrors,
`.planning/ROADMAP.md`, `.planning/STATE.md`, `.planning/REQUIREMENTS.md` (TOOL-11/TOOL-14/EV-10),
`.planning/PROJECT.md` (D-76), `.planning/RETROSPECTIVE.md`, `.planning/MILESTONES.md`, the milestone
archive.
</code_context>

<specifics>
## Specific Ideas

- Both figures print on one line and cannot be read for each other: `deferred=0 deferred-named=19 lookup-rows=48`.
- The lookup's refusal pair: a ledger row missing from the lookup and a lookup row missing from the ledger are both refused, so a short file is reachable.
- The close's own recomputation is printed, not narrated: `git rev-parse HEAD` beside every count.
</specifics>

<deferred>
## Deferred Ideas

- Phase 28's per-family sweep — restored by appended note into the next milestone (D-76), not built here.
- The 31 parked records-debt rows keep their owners (R16).
</deferred>
