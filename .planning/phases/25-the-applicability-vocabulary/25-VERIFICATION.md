---
phase: 25-the-applicability-vocabulary
status: passed
score: 7/7 must-haves verified
date: 2026-11-29
verified: 2026-11-29T10:26:04Z
head: 412d0e102a8666c96d27df5ac9630bc13c4c31d9
requirement: TOOL-12
verifier: Claude (gsd-verifier)
mode: re-verification
must_haves_total: 7
must_haves_verified: 7
blocking_gaps: 0
warnings: 1
advisories: 5
accepted_debt: 1
behavior_unverified: 0
overrides_applied: 0
covered_files:
  - .planning/ops/GUARDRAILS-v0.6.md
  - .planning/phases/25-the-applicability-vocabulary/25-01-PLAN.md
  - .planning/phases/25-the-applicability-vocabulary/25-01-SUMMARY.md
  - .planning/phases/25-the-applicability-vocabulary/25-02-PLAN.md
  - .planning/phases/25-the-applicability-vocabulary/25-02-SUMMARY.md
  - .planning/phases/25-the-applicability-vocabulary/25-03-PLAN.md
  - .planning/phases/25-the-applicability-vocabulary/25-03-SUMMARY.md
  - data/discharge.json
  - tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md
covered_digest: "v4:sha256:e4b4e196c62f6181dce962b35e6ea74e37be767e60d9d1888d43762912de85ca"
re_verification:
  previous_status: gaps_found
  previous_score: 6/7
  previous_head: 78a16d309c418970cfbe21ec6228c1dbaad7239e
  gaps_closed:
    - "Every one of the 21 discharge rows names the mechanism that actually discharges its rule (G1, W14-prime)"
  gaps_remaining: []
  regressions: []
  new_findings:
    - "W2 — the `_good` control tree's copy of the W14-prime row still names `…MILESTONE-CLOSE.md#7`, so the mirror's own note (\"the review and none rows carry the SAME pointers as the real record\") is now false and the control stays green over a non-discharging pointer"
accepted_debt:
  - id: D1
    item: "`profile-dependents-consulted` has no committed stand-in and cannot fire today: `gate_incr(pd-rows)` is the first statement of `hook_record` and every one of the eleven return paths (two digest, owner-observable, applies, discharge, five empty-evidence branches) plus the success path increments `pd-consulted`, so nc == nr for every parseable ledger"
    status: accepted-debt
    owner: "Phase 26 — the consolidated stand-in work (the 48-row dependents ledger is where the comparison first has a non-trivial denominator)"
    reversal: "a doctored-hook case in `data/expected/profile-selftests.ids`: a scratch CHECK_DIR whose hook skips the increment for one row must print `profile-dependents-consulted: <n> (rows <rows>)`"
    not_a_pass: "M3 certifies the print and the coded comparison, not that the refusal has ever fired. This row is the record of that difference."
warnings:
  - id: W2
    item: "`tools/check/controls/_good/tree/data/discharge.json:8` still points W14-prime at `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md#7` while `data/discharge.json:8` points at `.planning/ops/GUARDRAILS-v0.6.md#1`; the mirror's own note (line 3) states the review/none rows carry the SAME pointers as the real record"
    severity: warning
    impact: "the control is green (11/11) either way, so the drift has no effect-detector — it also falsifies the phase record's item 5 assumption that a rotted mirror is 'caught by its effect'"
    fix: "one line, in place: `_good/tree/data/discharge.json:8` -> `.planning/ops/GUARDRAILS-v0.6.md#1`; measured green on a patched scratch copy (11/11), so nothing else moves"
advisory:
  - id: A1
    finding: "the summaries quote verify commands that do not reproduce at HEAD: an absent FILELIST is a refusal since MD-04"
    category: other
    reason: "measured exit 1 with both review rows refused; exact lines and the fix are in the body — not edited by this verifier"
    evidence_status: "measured"
  - id: A2
    finding: "`debt-sources=2` is `gate_stat(debt-sources 2)`, the size of the named pair `PD_DEBT_LEDGERS`, not a value read from a file"
    category: other
    reason: "would need a third ledger to move; the pair itself is named in the kind"
    evidence_status: "read in source"
  - id: A3
    finding: "`profile-selftest=<ok>/<total>` is inventory-derived: deleting a case name shrinks the total silently (one case, `dependents-open-stale`, is registry-pinned; the other six are not)"
    category: other
    reason: "the same shape as `sources-selftest`; a pinned total is a Phase 26+ decision"
    evidence_status: "read in source"
  - id: A4
    finding: "the appended 2026-11-29 note in GUARDRAILS §1 says every phase record prints the pair with its condition on the same line; two lines print the bare pair inside a transcribed gate summary (`25-01-SUMMARY.md:504`, `25-02-SUMMARY.md:470`)"
    category: other
    reason: "both are transcriptions of the gate's own line shape and each record prints the condition separately (`:532`, `:507`); the note's word 'record' is looser than the evidence"
    evidence_status: "measured"
  - id: A5
    finding: "the container run's summary differs from the host run in four tokens: `cc=GNU` vs `AppleClang`, `core-imports=5` vs `7`, `archive=sha256` vs `members`, `refs-verified=0/4` vs `3/4`"
    category: other
    reason: "identical in both container runs (04:36 and 05:12), so platform-dependent and not caused by this commit; none is in this phase's token set"
    evidence_status: "measured"
---

# Phase 25: The Applicability Vocabulary — Verification Report

**Phase goal (ROADMAP.md):** give the gate a closed vocabulary for *this rule does not apply in
this tree's state, and here is why* and for *what discharges this rule*, and make the source ledger
refuse a non-regular file before it reads it.
**Requirement:** TOOL-12.
**Verified:** 2026-11-29 at `412d0e10` (clean tree apart from this report, one worktree, no stash).
**Status:** `passed` — 7/7 must-haves, G1 closed by `412d0e10`, one accepted debt row (D1) and one
warning (W2) recorded rather than absorbed, five advisories, none of them a pass.
**Re-verification:** Yes — after gap closure at `412d0e10` (previous: `gaps_found` 6/7 at `78a16d30`).

## Gap closure

| # | Previous gap | Disposition at `412d0e10` | Evidence (re-run by me, not quoted) |
|---|---|---|---|
| G1 | `W14-prime`'s `review` pointer named `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md#7`, a section that prints the claims pair **bare** — the finding the row exists to name | **CLOSED** | `data/discharge.json:8` now `.planning/ops/GUARDRAILS-v0.6.md#1`; §1 (lines 15–188) states the condition at §1.3 line 46–53 and carries the appended 2026-11-29 note at line 184 (inside §1, before §2 at 191); `steps/profile.sh` with a real 3142-entry FILELIST → rc 0, `discharge-resolved=11/11`, `discharge-derived=18+3=21`; histogram `gate=11 review=2 none=8`; `data/expected/discharge-rules.ids` == the JSON ids (21, `diff` empty); the `_good` GUARDRAILS mirror `cmp`s identical to the source |
| W1 (was warning) | `profile-dependents-consulted` cannot fire and has no committed stand-in | **ACCEPTED DEBT — D1**, owned by Phase 26, reversal named | re-read `tools/check/kinds/profile-dependents.cmake:163-277`: `gate_incr(pd-rows)` at 164, `gate_incr(pd-consulted)` on all eleven refusal returns (177, 184, 211, 222, 229, 238, 245, 254, 260, 269) and on the success path (276); `records.cmake:284-287` `continue`s a non-OBJECT record **before** `hook_record`, so `pd-rows` is not incremented there either — nc == nr on every path, measured 1/1, 2/2, 3/3, 7/7 and 8/8. Not a pass: see D1 below |

`git show --stat 412d0e10` is three files (`data/discharge.json`, `.planning/ops/GUARDRAILS-v0.6.md`,
its `_good` mirror); the derived set, both counts and the registry are unmoved — the appended note is
prose inside §1 and the derivation reads §1.3's rows, not the section's text.

## Must-haves

| # | Must-have | Mechanism | Evidence (re-run, not quoted) | Verdict |
|---|---|---|---|---|
| M1 | A cell whose evidence is absent reads `not-applicable: <reason>` from the closed three-word vocabulary; a blank cell is refused by name | `kinds/profile-dependents.cmake` (Q1), `data/expected/profile-applicability.ids` | scratch ledger: `not-applicable: generator-read` passes; `not-applicable: nonsense-reason` → `-- FAIL profile-dependents-not-applicable: pd-b/evidence`; bare `not-applicable` → `-empty-evidence: pd-c/evidence`; `""` → `-empty-evidence: pd-b/evidence`; `consulted=3/3` | ✓ VERIFIED |
| M2 | A fourth word is refused by the denotation pin, and the three discharge refusals fire each by its own token | `tools/check/profile-vocab.cmake` (`VOCAB_PAIRS`), `kinds/profile-discharge.cmake` | fourth word → `-- FAIL profile-vocab-pair: core-writes` + `-count-stale: applicable-vocab (printed 4, expected 3)`; re-pointed meaning → `-- FAIL profile-vocab-denotation: core-read` + `denotation=2/3`; `gated` → `-- FAIL profile-discharge-unregistered: W18/gated`; unregistered triple → `-unregistered: W18/no-such-gate control nothing`; missing record → `-review-missing: I9/.planning/nonexistent-record.md`; no reversal → `-none-unrecorded: W11.2` | ✓ VERIFIED |
| M3 | The kind prints the number of rows it consulted against the row count, so an empty comparison cannot read as agreement | `hook_finish`'s `consulted=<n>/<rows>` + `-consulted` | `profile-dependents-consulted=2/2`, `3/3`, `7/7` (six refusals in the 7-row run) and `8/8` in the committed control; printed twice on purpose (pass line + STATUS on a failing run). **The refusal itself has never fired — D1, not a pass** | ✓ VERIFIED (mechanism; see D1) |
| M4 | A FIFO planted in a scratch `data/rights/` is refused by name in under a second while the legitimate rows are still read | `sources-ledger.cmake` one classification, two limbs; `steps/sources.sh` two pass-branch selftest cases | scratch FIFO: `-- source-ledger-fifo-refused: data/rights/planted.json` + `rights-joined=9 fifo-refused=1`, `rc=0`, `real 0.47`; clean tree `fifo-refused=0` in both my gate logs and the container log; committed carrier `sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2` | ✓ VERIFIED |
| M5 | `steps=38`, `fields=155`, `unknown-fields=48` unmoved on the same pass line, and the exit token printed from files | the existing `profile` step, no new step | the exit token reproduced verbatim (below); `ls tools/check/steps/*.sh` = 38; the profile JSON holds 155 fields and 48 `unknown-default-chosen` (recomputed with python from `data/profiles/intv-2609-ntsc-family-p1.json`) | ✓ VERIFIED |
| M6 | Every one of the 21 discharge rows names the mechanism that actually discharges its rule | `data/discharge.json` + the three resolvers | G1 closed: the two `review` rows now read `GUARDRAILS-v0.6.md#1` (condition at §1.3, note at 184) and `v0.5.0-MILESTONE-CLOSE.md#5`; the two MD-05 rows (`W21`/`W21.1`) and the three worked conversions unchanged; `discharge-resolved=11/11` on the real tree. The other 17 rows were checked for resolution only (the resolver's job) and are not claimed content-audited; `412d0e10` touches no other row (`git show`) | ✓ VERIFIED |
| M7 | The five refusals the review recorded as accepted gaps now have committed stand-ins, and the in-step harness's cases are real | `steps/profile.sh`'s `profile_selftest_case`, `data/expected/profile-selftests.ids` | `profile-selftest=7/7` on my run and in both gate logs; each case builds a here-doc tree, mutates it, runs the step as a bounded child and requires the exact token; `vocab-good` is the liveness limb; a doctored expectation in a copied `CHECK_DIR` reddens the step (`-- FAIL profile-selftest-vocab-count-missing`, rc 1) | ✓ VERIFIED |

**Score: 7/7.**

## TOOL-12's five success criteria

| # | Criterion | Verdict | Evidence |
|---|---|---|---|
| 1 | A row whose evidence is absent reads `not-applicable: <reason>` from a closed three-word vocabulary, and a blank cell is refused by name | ✓ | M1's four near-misses; the vocabulary file holds exactly `generator-read`, `generator-unread`, `core-read`, each with its meaning |
| 2 | A fourth word is refused by the denotation pin, and `gate`/`review`/`none` rows are each refused by their own token | ✓ | M2's six near-misses; the committed control `profile-vocab-discharge` EXPECTs `-pair`, `-denotation`, `-count-stale`, `-unregistered` (two spellings), `-review-missing`, `-none-unrecorded`, `discharge-rules-id-extra` — 8 of the 8-token cap |
| 3 | The kind prints the rows it consulted, compared to the row count | ✓ (with D1) | `consulted=<n>/<rows>` on every run with rows; `-consulted` fires only on a disagreement and no path produces one today (D1) |
| 4 | A planted FIFO is refused by name in under a second while legitimate rows are still read | ✓ | M4: 0.47 s, named, counted, `rights-joined=9` unmoved, and the regular-file-with-the-planted-name case proves it is a stat and not a name test |
| 5 | `steps=38`, `fields=155`, `unknown-fields=48` unmoved on the same pass line | ✓ | the exit token; the three figures also appear in the gate summary line of both shells and the container run |

## The exit token, from files

```
$ ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<3142 tracked+untracked entries> \
    sh tools/check/steps/profile.sh
-- profile-dependents open rows=0 until=phase-26-freeze
-- discharge-derived=18+3=21
-- profile pass records=155 fields=155 unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 \
   debt-sources=2 debt-rows=7 profile-selftest=7/7 applicable-vocab=3 discharge-vocab=3 denotation=3/3
rc=0
```

Each token names its file: `records`/`fields`/`unknown-fields` the profile record (155 / 155 / 48,
recomputed); `discharge-rows` `data/discharge.json` (21 rows: gate 11, review 2, none 8, recounted
with python at HEAD); `discharge-resolved` the registry join (11/11 gate pointers are triples
`data/expected/important-gates.ids` holds); `debt-sources`/`debt-rows` the named pair
`.planning/STATE.md` + `.planning/milestones/v0.5.0-MILESTONE-AUDIT.md` (7 distinct ids:
`F-07 M-09 R-04 T-07 T-08 T-10 T-11`); `profile-selftest` `data/expected/profile-selftests.ids`
(7 cases, 7 passed); `applicable-vocab`/`discharge-vocab` the two `.ids` row counts; `denotation` the
pinned-word count over the stored pin (a lost word prints `2/3`, measured, never `2/2`).

The FIFO limbs: the clean tree prints `fifo-refused=0` on `-- sources pass`; the planted value is
reachable from a **committed artifact** — `tools/check/steps/sources.sh:946` prints
`sources-selftest-fifo-refused: fifo-refused=1 rights-joined=2`, which lands before the step's pass
line, so my run, both shells' gate logs and the container log carry it. Not hand-only evidence.

## Token → three artifacts (I7)

Registered must-fail ids under TOOL-12 in `data/expected/important-gates.ids` (7 rows; each resolves
through its own inventory — controls through `data/expected/controls/*.ids`, the two FIFO ids through
`data/expected/sources-selftests.ids`, `dependents-open-stale` through
`data/expected/profile-selftests.ids`):

| Token | Registered must-fail id (under TOOL-12) | Liveness guard | Committed stand-in |
|---|---|---|---|
| `profile-vocab-pair` | `profile-vocab control profile-vocab-discharge` | `applicable-vocab=` beside `denotation=` | control EXPECT `-pair: core-writes` |
| `profile-vocab-denotation` | same row | `denotation=2/3` (denominator = stored pin) | control EXPECT `-denotation: core-read` |
| `profile-vocab-count-stale` | same row | `denotation=3/3` stays whole | control EXPECT `-count-stale: applicable-vocab` |
| `profile-vocab-missing` | same row (mechanism granularity) | `denotation=2/3` | selftest `vocab-word-missing` |
| `profile-vocab-count-missing` | same row | other token still compares | selftest `vocab-count-missing` |
| `profile-vocab-count-inventory-missing` | same row | `denotation=3/0` (A-25-03) | selftest `vocab-count-inventory-missing` |
| `profile-dependents-digest` | `profile-dependents control profile-dependents-rights` | `consulted=n/n` + FORBID cross on the clean row | control EXPECT; recursive walk measured (`evidence[0]`, `evidence/sha`, key name) |
| `profile-dependents-owner-observable` | same row | FORBID cross | control EXPECT; measured `Picture …`, `per-frame-hash` |
| `profile-dependents-empty-evidence` | same row | `consulted=n/n` | control EXPECT |
| `profile-dependents-not-applicable` | same row | `consulted=n/n` | control EXPECT |
| `profile-dependents-applies` | same row | `consulted=n/n` | control EXPECT `-applies: pd-g/nonsense-word` |
| `profile-dependents-discharge` | same row | `consulted=n/n` | control EXPECT `-discharge: pd-h/gated` |
| `profile-dependents-consulted` | **none** (no row of its own; the control FORBIDs it) | the comparison itself | **none — D1, accepted debt** |
| `profile-discharge-unregistered` | `profile-discharge control profile-vocab-discharge` | `discharge-resolved=11/11` | control EXPECT (prose pointer and `gated`) |
| `profile-discharge-review-missing` | same row | `discharge-resolved=11/11` | control EXPECT |
| `profile-discharge-none-unrecorded` | same row | `debt-rows=7` | control EXPECT |
| `discharge-rules-id-extra` | same row | `discharge-derived=18+3=21` | control EXPECT |
| `discharge-rules-id-missing` | same row | `discharge-derived` printed | selftest `discharge-rules-id-missing` |
| `discharge-rules-derivation-missing` | same row | `discharge-derived=0+0=0` | control MAKE deletes the guardrail |
| `profile-discharge-resolved-zero` | same row | `0/0` printed | selftest `discharge-resolved-zero` |
| `profile-dependents-open-stale` | `profile-dependents mutant dependents-open-stale` | `open rows=0 until=…` line | selftest `dependents-open-stale` |
| `profile-selftest-missing` | none (the harness's own guard) | `profile-selftest=n/n` | none — the inventory's own absence is the trigger |
| `source-ledger-fifo-refused` | `source-ledger-rights mutant sources-ledger-fifo-refused` | `rights-joined=2` beside `fifo-refused=1` | selftest case + committed carrier line |
| `source-ledger-fifo-regular-not-refused` | `source-ledger-rights mutant sources-ledger-fifo-regular-not-refused` | `fifo-refused=0` on a regular file of the same name | selftest case |
| `source-ledger-fifo-unclassified` | **none — recorded I7 deviation** (`25-03-SUMMARY.md`) | none | none (informational `STATUS` line, no `FAIL` prefix) |

**The five review-accepted gaps are closed** (`25-REVIEW-FIX.md` → commit `4aaa305f`): each of
`profile-vocab-missing`, `-count-missing`, `-count-inventory-missing`, `-open-stale`,
`-resolved-zero` now has a committed in-step case, and the harness's cases are real (falsified above).
**The one remaining unstood-in refusal** is `profile-dependents-consulted` — D1.

## Accepted debt (D1) — not a pass

| Field | Value |
|---|---|
| Token | `profile-dependents-consulted` |
| Why it cannot fire | `gate_incr(pd-rows)` is the first statement of `hook_record` (`kinds/profile-dependents.cmake:164`) and every return path increments `pd-consulted` (177, 184, 211, 222, 229, 238, 245, 254, 260, 269) as does the success path (276). `records.cmake:284-287` skips `hook_record` for a non-OBJECT record before `pd-rows` is incremented, so the two counts cannot disagree. Measured `1/1 2/2 3/3 7/7 8/8` |
| Owner | Phase 26's consolidated stand-in work (the 48-row dependents ledger is where the comparison first has a non-trivial denominator) |
| Reversal | a doctored-hook case in `data/expected/profile-selftests.ids`: a scratch `CHECK_DIR` whose hook skips the increment for one row must print `profile-dependents-consulted: <n> (rows <rows>)` |
| What this report does **not** claim | that the refusal has ever fired, or that its stand-in exists. M3's ✓ covers the print and the coded comparison only |

This row stays visible in the frontmatter (`accepted_debt:`) so it survives any later status change.

## New finding this round (W2) — the mirror kept the old pointer

`412d0e10` re-pointed `data/discharge.json:8` and re-rendered the `_good` **GUARDRAILS** mirror
(`cmp` silent), but not the `_good` copy of the discharge record itself:

- `data/discharge.json:8` → `.planning/ops/GUARDRAILS-v0.6.md#1`
- `tools/check/controls/_good/tree/data/discharge.json:8` → `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md#7` (unchanged)

That file's own note (`:3`) states the contract the commit breaks: *"The review and none rows carry
the SAME pointers as the real record, because those resolvers read prose … so the derived set, the two
dated sections and the seven debt ids are identical in both trees."* Measured: all nine other
`review`/`none` pointers are identical; W14-prime is the only drift.

It is silent, not red. The `_good` tree still prints `discharge-resolved=11/11` (my run with a real
120-entry FILELIST for that subtree), because the v0.5.0 close is mirrored there too and its §7 carries
a dated line — so the control now green-lights a `review` pointer at the section that prints the bare
pair, which is precisely the defect G1 closed in the real record. This is the measured counterexample
to open item 5's assumption that "a rotted mirror is caught by its effect": here the effect is
invisible, because both pointers resolve.

**Fix (one line, in place):** `_good/tree/data/discharge.json:8` → `.planning/ops/GUARDRAILS-v0.6.md#1`.
Measured safe: a patched scratch copy of that tree prints `-- profile pass records=6 … discharge-rows=21
discharge-resolved=11/11 …` (rc 0), so no EXPECT, count or registry row moves. Until it lands, treat
the `_good` row as evidence for the resolver and not for the content standard.

## Gate evidence on this HEAD (`412d0e10`)

| Limb | Result | Evidence |
|---|---|---|
| `sh tools/gate.sh` (re-run by me) | rc 0, `gate: PASS steps=38/38 controls=420/420 … gates=165 lines=446 … records=155 fields=155 unknown-fields=48 discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=7/7 applicable-vocab=3 discharge-vocab=3 denotation=3/3 … rights-joined=9 fifo-refused=0 sources-selftest=57/57 …`, **0** `^-- FAIL` lines, `gate-time total=153`, summary line 2112 bytes | `/tmp/ivs-verify25-gate-sh.log` |
| `dash tools/gate.sh` (re-run by me, sequentially, never concurrently) | rc 0, **0** `^-- FAIL` lines, `gate-time total=225`; its `gate: PASS …` line is **byte-identical** to the `sh` one (`cmp` silent, 2112 bytes each) | `/tmp/ivs-verify25-gate-dash.log` |
| Container gate (Ubuntu 24.04, gcc 13.3.0, cmake 3.28.3, `linux/amd64` under emulation) | `gate: PASS … steps=38/38 controls=420/420 … gates=165 lines=446 … discharge-resolved=11/11 profile-selftest=7/7 denotation=3/3 sources-selftest=57/57`, **0** `^-- FAIL`, `fifo-refused=0`, `gate-time total=713`; first line `gate-linux: x86_64, gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, cmake version 3.28.3` | `build/gate-linux.log` == `/tmp/ivs-gate-linux-final-1795947151.log` (`cmp` silent, 25171 bytes), mtime 05:12 — **after** the 05:00 commit. **Read, not re-run by me**; consistency checked instead: its token set is identical to the 04:36 container run on `78a16d30` except `tracked`/`files`/`hygiene-files` 3141 → 3142, which is this untracked report entering FILELIST |
| `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3142 hygiene-selftest=3/3` | re-run by me |
| `git diff --name-only c0eee96f..HEAD -- data/profiles/` | empty (I12, R14) | re-run |
| `git status --porcelain` | only `?? .planning/phases/25-the-applicability-vocabulary/25-VERIFICATION.md` | re-run, after the gate and after every scratch tree was removed |
| `git worktree list` / `git stash list` | one worktree at `412d0e10 [main]`; no stash | re-run |
| `docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'`, `docker volume ls --filter name=ivs-` | all empty — the container run cleaned up after itself | re-run |

Both shells' summary lines carry the same token set; the only lines that differ between two shells'
logs are `step-time` / `gate-cpu` / `gate-time`, which `tools/gate.sh:4-6` declares are measurement
lines and not tokens. On "0 `-- FAIL`": the string occurs on two `-- runner-selftest proof …` lines in
each log — the harness printing the observation it is proving (a control's pass line not last, and a
missing case caught). Both are proofs, not failures; the anchored count `^-- FAIL` is 0 in all three
logs.

The container run is not byte-identical to the host run: `cc=GNU` vs `AppleClang`, `core-imports=5` vs
`7`, `archive=sha256` vs `members`, `refs-verified=0/4` vs `3/4` (A5). All four are identical in both
container runs, so they are platform-dependent and untouched by this commit; none is in this phase's
token set.

## Advisories

**A1 — the summaries' quoted commands no longer reproduce (record defect, not edited).** MD-04
(`25-REVIEW-FIX.md:26`) made an absent `FILELIST` a refusal, because the `review` resolver must see the
pointer as a FILELIST member. Measured at HEAD: `ROOT=$PWD CHECK_DIR=$PWD/tools/check sh
tools/check/steps/profile.sh` → rc 1, `-- FAIL profile-discharge-review-missing: W14-prime/.planning/ops/GUARDRAILS-v0.6.md`
and `… I9/.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`; `cmake -DROOT=$PWD -DKIND=profile-discharge -P
tools/check/records.cmake` → rc 1, the same two lines, `CMake Error at tools/check/lib.cmake:40`. The
`_good`-tree command refuses the same way without a FILELIST. The numbers these blocks quote are still
what the gate prints — the command shape is what rotted.

| File:line | Command as quoted | Defect |
|---|---|---|
| `25-01-SUMMARY.md:187` | `ROOT=$PWD CHECK_DIR=$PWD/tools/check sh tools/check/steps/profile.sh` | no `FILELIST` → rc 1 |
| `25-01-SUMMARY.md:203` | same | no `FILELIST` → rc 1 |
| `25-02-SUMMARY.md:127` | same, `\| tail -1` | no `FILELIST` → rc 1 |
| `25-02-SUMMARY.md:129` | `cmake -DROOT=$PWD -DKIND=profile-discharge -P tools/check/records.cmake` | no `FILELIST` → rc 1 |
| `25-03-SUMMARY.md:266` | `… FILELIST="$FL" …` | `$FL` is never assigned in that record → `FILELIST=` → rc 1 |
| `25-03-SUMMARY.md:268` | `ROOT=$PWD/tools/check/controls/_good/tree …` | no `FILELIST` → rc 1 |

**The fix** (documentation only, do not apply silently): quote the command as run, with the list the
gate builds — e.g. `FL=$(mktemp); git -c core.quotePath=false ls-files --cached --others
--exclude-standard > "$FL"; ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST="$FL" sh
tools/check/steps/profile.sh` — or state `FILELIST=<the gate's filelist>` as this report does. The
phase's own evidence is unaffected: every gate and step run passes a FILELIST.

**A2–A5** are in the frontmatter: `debt-sources=2` is a `gate_stat` of the named pair; the
`profile-selftest` total is inventory-derived; the appended note's word "record" is looser than the two
transcribed bare-pair lines (`25-01-SUMMARY.md:504`, `25-02-SUMMARY.md:470`); and the container run's
four platform tokens.

## Invariants, each from its own file

| Invariant | Value | File / command |
|---|---|---|
| `steps` | 38 | `ls tools/check/steps/*.sh \| wc -l` |
| `faults` | 238 | `cat data/expected/faults/*.ids \| grep -v '^#' \| awk 'NF' \| wc -l` |
| `goldens` | 29 | `ls data/golden/ \| wc -l` |
| `prefix-files` | 11 | gate summary line |
| `rights-pinned` | 4/4 | gate summary line |
| `handoffs` | 9 | `data/expected/handoffs.ids` |
| `claims` / `provisional` | 29 / 28 | `data/claims.json` (29 rows, 28 `provisional`, 1 `established`) |
| `fields` / `unknown-fields` | 155 / 48 | `data/profiles/intv-2609-ntsc-family-p1.json`, recomputed |
| `gates` / `lines` | 165 / 446 | `awk` over `data/expected/important-gates.ids` == `data/expected/important-gates-count.ids` (`gates 165`, `lines 446`) |
| `controls` | 420 | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` == `data/expected/controls/*.ids` (420) |
| `sources-selftest` | 57/57 | `data/expected/sources-selftests.ids` (57) |
| `profile-selftest` | 7/7 | `data/expected/profile-selftests.ids` (7) |
| `discharge` histogram | `gate=11 review=2 none=8` (21) | `data/discharge.json`, recounted with python; `data/expected/discharge-rules.ids` identical |
| `rights` / `rights-joined` | 21 / 9 | `ls data/rights/*.json`; gate summary line |

Registry delta declared at plan 25-01 and carried through 25-04: `gates 162 → 165` (three new names:
`profile-vocab`, `profile-dependents`, `profile-discharge`), `lines 439 → 446` (+7), `controls
418 → 420` (+2, the phase cap). Inside I13's milestone end state (`gates 162→167`, `lines 439→449`,
`controls 418→423`). `412d0e10` moves none of them.

## The claims condition (W14′)

Every Phase 25 record prints the pair with its condition on the same line:
`25-01-SUMMARY.md:532`, `25-02-SUMMARY.md:507`, `25-03-SUMMARY.md:352`, `25-CONTEXT.md:22`,
`25-01-PLAN.md:278`/`:828`, `25-02-PLAN.md:218`/`:652`, `25-03-PLAN.md:186` — each
`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.
Two lines print the bare pair as a **statistic inside a transcribed gate line**
(`25-01-SUMMARY.md:504`, `25-02-SUMMARY.md:470`), which is the gate's own summary line shape, not a
claims statement; the condition is printed separately in the same record (A4).
With `412d0e10` the row that discharges this rule (`W14-prime`) now points at the section that states
the condition (GUARDRAILS §1.3, note at §1 line 184) instead of at the v0.5.0 close's §7, which is the
bare-pair finding itself.

## Open items, with owners

| # | Item | Owner | Status here |
|---|---|---|---|
| 1 | G1 — `W14-prime`'s pointer | closed by `412d0e10` | **closed, verified** |
| 2 | D1 — `profile-dependents-consulted` unreachable and unstood-in | Phase 26's consolidated stand-in work; reversal a doctored-hook case in `profile-selftests.ids` | **accepted debt, not a pass** |
| 3 | W2 — the `_good` copy of the W14-prime row still names `#7`, contradicting its own note; the control is green either way | the phase that next touches the `_good` mirror (one line; measured safe) | **open — warning, new this round** |
| 4 | A deleted `data/expected/profile-dependents-open.ids` is not refused by name (measured: a tree with the pin removed and one clean row passes with the open state undeclared) | Phase 26 (which flips the pin to `rows 48`) | open, correctly recorded as open in `25-01-SUMMARY.md` §Open items 3 and `25-02-SUMMARY.md` §Open items 2 — **not** recorded as a pass |
| 5 | `source-ledger-fifo-unclassified` is unregistered (confirmed: no registry row names it) | the phase that next touches the classifier | open, recorded as an I7 deviation in `25-03-SUMMARY.md` and in the `important-gates.ids` comment block |
| 6 | The mirror-drift limb (`ascii-render <src> \| cmp - <mirror>`) is a verify, not a committed check — and W2 is the measured case where the drift has **no** effect (both pointers resolve) | the next mechanism-adding phase (R16) | open, recorded; the previous "caught by its effect" wording is now falsified for review pointers |
| 7 | A1 — the summaries' quoted verify commands exit 1 at HEAD (absent `FILELIST`) | the phase record (doc touch) / the milestone close | advisory, exact lines and fix above, **not edited** |
| 8 | A2/A3/A5 — `debt-sources` is a `gate_stat`; the selftest total is inventory-derived; four container tokens are platform-dependent | Phase 26+ | advisory |
| 9 | Container-gate obligations discharged: the Linux limb of `file(SIZE)`/`test -f` is settled by the Ubuntu run (`fifo-refused` measured there too) | — | closed |

## Honesty check

- `passed` here means the seven declared must-haves are met at `412d0e10` and no human test is
  outstanding. It does **not** mean every declared refusal has a stand-in: D1 is that difference,
  named with an owner and a reversal, and M3's verdict says so in its own row.
- The one thing this round found and did not fix is W2 — a real drift introduced by the gap-closure
  commit itself, green in every gate because both pointers resolve. It is a warning with a measured
  one-line fix, not a pass and not a blocker.
- The gap-closure commit's message ("the `_good` mirror was re-rendered from the amended source and
  `cmp`s identical") is true of the GUARDRAILS mirror and silent about the discharge mirror — which is
  where W2 lives.
- Nothing in the phase record claims a pass for an open item: items 4, 5 and 6 above are recorded as
  open in the summaries and are still open (item 4's silent pass was reproduced in the first round).
- The review's five "accepted gaps" are genuinely closed by `4aaa305f`; the harness is falsifiable and
  its `vocab-good` case is a real liveness limb.
- The three summaries' commands are stale at HEAD (A1): the numbers they quote are the ones the gate
  still prints, but the commands as written now exit 1 — measured, lines listed, left unedited.

## Is the phase's title claim earned?

*The gate can say not-applicable and discharged-by, and cannot hang on a planted FIFO* — **yes, all
three clauses, at `412d0e10`**: `not-applicable` is a closed, denotation-pinned vocabulary whose blank
and unknown-reason refusals fire by name; the FIFO limb is a named and counted refusal in 0.47 s with
the legitimate rows still read and a regular file of the same name not refused; and `discharged-by` is
a real three-word taxonomy with three named refusals and 21 rows that all resolve **to what discharges
them** — the row that made this sentence false last round (W14-prime → the bare-pair section) now names
the section that states its condition. The two qualifications are stated rather than absorbed: one
refusal (`profile-dependents-consulted`) cannot fire and is accepted debt (D1), and one control-tree
copy of the fixed row was left stale (W2).

---

_Verified: 2026-11-29T10:26:04Z_
_Verifier: Claude (gsd-verifier)_
