# Phase 30: The Owed First Phase — Context

**Gathered:** 2026-11-30 (autonomous smart discuss, `.planning/AUTONOMY.md` §1; `.planning/ops/INDEX.md`
read first).
**Status:** Ready for planning.

<domain>
## Phase Boundary

Discharge the **two obligations two records booked into "the next milestone's first phase"** — and
nothing else. This is not a frontend phase.

1. **`TOOL-14` — the per-family separability sweep**, restored by D-76 because the measured charge met
   C5's condition (1.06 ≤ 4.55).
2. **`EV-11` — the history pin regenerated from a full scan, with an incremental baseline**, which is
   the v0.6.0 close §8 lesson made a rule (W28).

Exit line: `-- profile pass … sweep=<n> families measured=<n> differed=<k>` plus
`history-scan=incremental baseline=<10-hex> scanned=<n> new=0`.

It moves no profile field, no tag, digest, snapshot literal or golden, mints no claim, and adds no gate
step (`steps=38` holds).
</domain>

<decisions>
## Implementation Decisions

### The sweep (`TOOL-14`)

- **The sweep is a second measurement over the same frozen predictions, keyed by FAMILY, not a second
  census.** The 29 measured fields fall into four families by the include that carries their dependent
  (`ivs_stic_params.inc` 18, `ivs_profiles.inc` 7, `ivs_psg_params.inc` 4). `TOOL-14`'s claim is
  *separability*: two fields in one family can be told apart, so a later change to one does not require
  re-measuring both. The evidence is the committed census (29 rows, 29 logs, `differed=0`) **read by
  family**, not a new run.
- **`differed=<k>` must be reachable.** The sweep's own figure is the count of family-level deltas that
  the census's rows already carry; a scratch-tree stand-in with one row moved must print `differed=1`.
  A token that can only print 0 is refused (W19, PLAN-LESSONS 20) — the same defect `deferred` had.
- **Cost: the frozen `TOOL-14` price is 1.05 hosted cpu-s and this phase takes no more.** The sweep is
  a read of committed files inside the existing `profile` step; no generator runs, no probe builds.
- **`TOOL-14` leaves `Deferred`** and becomes `Complete` with its evidence line, in the same commit as
  the sweep's registry row and the eleven toy mirrors.

### The history pin (`EV-11`, W28)

- **Regenerate from a full scan, once, as its own commit**, labelled a regeneration (the v0.6.0 close
  already did the first half: the pin now holds 28 rows).
- **Carry `scanned-through=<sha>`** in the pin, so the next scan is a range and every commit is covered
  exactly once.
- **The limb is incremental and prints its own arithmetic:** `scanned=<n> new=0`, with the baseline sha
  proved **reachable** (`git cat-file -e`) and a refusal when it is not — the `HEAD..HEAD` defect
  `29-03` recorded.
- **Not in the gate.** The full scan is 5,114 local cpu-s and the container is history-blind, so the
  scan is `review`-discharged: the command and its output live in the phase record and in
  `release-readiness.sh`'s history limb. What *is* gate-checkable is the **limb's own logic** — a
  planted home-path commit after the baseline must be reported as new, and the baseline's own findings
  must not be.

### Counts

- `gates`/`lines` move by the sweep's registry rows and are recomputed at the plan's own start commit,
  never incremented; the eleven toy registries and ten toy count files move in the same commit, and the
  count-stale `EXPECT` literal moves with them (the difference stays 1).
- `profile-selftest` moves by the new cases and both inventories and their count pins move with it.
- `handoffs=9`, `claims=29 provisional=28` (with its condition), `steps=38`, `controls=420`,
  `faults=238`, `goldens=29`, `prefix-files=11` all stay unmoved (I15).

### Decided autonomously
- [Sweep] Q: "Re-run the census per family?" → "No — read the committed rows by family" — the census is a throwaway local act (D-75) and `TOOL-14` is a separability claim, not a second measurement.
- [Sweep] Q: "New gate step?" → "No — inside the existing `profile` step" — I1, L3.
- [History] Q: "Put the scan in the gate?" → "No — `review` with a recorded command" — 5,114 cpu-s and the container is history-blind (W28).
- [History] Q: "Pin the new findings silently?" → "No — one appended block that says it is a full-scan regeneration" — a widened baseline is the defect W28 exists for.

### Claude's Discretion
The sweep table's file name and column order, the family key's spelling, and the incremental limb's
exact placement inside `release-readiness.sh` are the planner's, provided each count names its file and
its start commit and each new refusal has its stand-in.
</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `data/profile-dependents.json` — 48 rows with `generated_member`, which carries the include family.
- `data/profiles/predictions/*.json` (29) and `data/profiles/measurements/*.json` (29) + their logs.
- `data/expected/profile-live.ids`, `profile-measurements-open.ids`, `profile-predictions.ids`.
- `tools/check/steps/profile.sh` — the one pass line and the in-step selftest harness (57 cases).
- `tools/release-readiness.sh` — the release checks P1–P8, where the history limb lives.
- `data/expected/hygiene-history-pinned.ids` — 28 rows at the opening commit.
- `tools/hygiene.sh --history` — the full scan (5,114 local cpu-s; never a gate step).

### Established Patterns
- A measurement is a printed comparison; a count is read from a file; a pin has a `-stale` refusal; a blank is a refusal (W23).
- Recompute, never quote; a token that can only print one value is refused (W19).
- An empty range is not agreement: capture the sha, prove it reachable, refuse otherwise.

### Integration Points
`tools/check/steps/profile.sh`, `data/expected/profile-sweep*.ids` (new), `tools/release-readiness.sh`,
`data/expected/hygiene-history-pinned.ids`, `data/expected/important-gates.ids` + its pin + the eleven
toy mirrors, `.planning/REQUIREMENTS.md` (TOOL-14, EV-11), `.planning/ROADMAP.md`, `.planning/STATE.md`.
</code_context>

<specifics>
## Specific Ideas

- The sweep prints its families and their field counts beside its delta count, so a family that lost a
  field fails rather than shrinking quietly.
- The history limb's stand-in is a commit, made in a scratch clone, carrying a planted home-path shape —
  it must be reported as new; the baseline's own findings must not be.
</specifics>

<deferred>
## Deferred Ideas

- Phase 31–33 (the frontend work) are the rest of the milestone, not this phase.
- The `.info`'s keys, the ABI pins and the harness are Phases 31–32's.
</deferred>
