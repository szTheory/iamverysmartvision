# Phase 29 — Discussion Log

**Mode:** autonomous smart discuss (`.planning/AUTONOMY.md` §1; `.planning/ops/INDEX.md` read first).
**Rule:** never re-ask what a record answers. Every question below was checked against
`PROJECT.md`, `GUARDRAILS-v0.6.md`, `MILESTONE-CONTEXT.md`, `REQUIREMENTS.md` and phases 25–27's
records before being classified.

## Questions classified and auto-decided (reversible, logged)

| # | Question | Classification | Decision | Why the record did not already answer it |
|---|---|---|---|---|
| 1 | Is `deferred-named` the class pin's `deferred` count (0)? | reversible technical | No — `deferred-named=19` (13 `policy-refused` + 6 `inert`), with `deferred=0` printed beside it | The ROADMAP's criterion 1 states an equality with a constant; that equality cannot fail, and W19/lesson 20 refuse a check that can only report one value |
| 2 | Hand-write the 48-row lookup? | reversible technical | No — generate it from `data/profile-dependents.json` and pin the output; regenerate-and-compare with a `-stale` refusal | C7 fixes only that the lookup must print `lookup-rows=48` from the file it reads; the mechanism was the planner's |
| 3 | A new gate step for the lookup? | reversible technical | No — inside the existing `profile` step; `steps=38` holds | L3 (one `cmake -P` per kind) and I1 (no new gate step) |
| 4 | Does the lookup's absence block the phase? | reversible technical | No — C7: if it does not land, W1 binds as written and the close says so in one sentence | C7 fixes both branches |
| 5 | Restore Phase 28 into v0.6.0 now that the measured charge is 1.06 ≤ 4.55? | **costly** (changes the milestone's frozen shape and its cost line) | No — the condition is recorded as met and Phase 28 is restored by an **appended roadmap note** into the next milestone; `TOOL-14` stays `Deferred` until that phase runs | D-73's own reversal wording is "restored by an appended roadmap note, never by editing the frozen record"; C5 states the condition, not the milestone that hosts the work |
| 6 | Publish a release from this close? | costly, but delegated | Decided at the close by P1–P8 from the exact tested commit, recomputed; `PUBLISHED` / `READY, NOT PUBLISHED: blocked by P<n>` | `AUTONOMY.md` §1 delegates releases; `RELEASE-OPS.md` fixes the order |
| 7 | Which figures does the close print? | reversible technical | `measured=29 of 48`, `unmeasured=0`, the I14 sentence in its D-75 form, `claims=29 provisional=28` with its condition | I14 and W14′ fix the words; the numbers are recomputed |

## Questions NOT asked (the record answers them)

- *Where does the lookup live?* — the ledger and the `data/expected/` pin convention (W11, A11).
- *Does the phase mint a claim?* — no (D-70, W14′); every artifact is tier `none`.
- *Do the 31 parked records rows move?* — no (R16, D-74); each names its milestone and reason.
- *Does the phase touch `data/profiles/`?* — no (I12).
- *Is the container gate optional?* — no (W16): it ran with its log copied, or a visible `not run: <reason>`.

## Preference questions asked of the owner

**None.** No product, UX or preference grey area survives the milestone's frozen records; the two
costly questions (5 and 6) are delegated decisions with recorded reversal evidence, and both are
decided by the record's own wording rather than by taste.

## Relationship to `discuss-phase`

This log is the autonomous variant (CTRL-03): the same grey-area classification, with reversible
technical choices decided and logged instead of prompted, and every non-technical question resolved
from `.planning/ops/INDEX.md` rather than re-asked.
