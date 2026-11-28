---
phase: 22-decide-what-a-source-prints-or-close-the-list
verified: 2026-11-28T07:09:03Z
status: passed
score: 16/16
verified_head: 53ac79411dffc86ff97b0bb878120a74ff4264c0
phase_baseline: dd440651bdcec2bf825b8c4250ab361570191bf5
pre_phase_commit: 4f574391
exit: "exit B — the list is closed, nothing was decided"
exit_pair_printed: "admissible=2 prints-rule=0"
re_verification: true
verified_prior_head: ec622192b681e7985e2f83cb34ee08fa75dff691
covered_files:
  - .planning/STATE.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-01-PLAN.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-01-SUMMARY.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-02-PLAN.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-02-SUMMARY.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-03-PLAN.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-03-SUMMARY.md
  - .planning/phases/22-decide-what-a-source-prints-or-close-the-list/SECURITY.md
  - .planning/state.json
  - data/discrepancies.json
  - data/expected/controls/discrepancies.ids
  - data/expected/controls/important-gates.ids
  - data/expected/controls/rights.ids
  - data/expected/discrepancies-selftests.ids
  - data/expected/exit-negative.ids
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/source-verdict-rows.ids
  - data/expected/sources-selftests.ids
  - data/sources/verdict.json
  - data/stic/second-reader.json
  - docs/stic/reference-notes.md
  - docs/stic/second-reader-protocol.md
  - tools/check/controls/_good/tree/data/discrepancies.json
  - tools/check/controls/_good/tree/data/expected/discrepancies-selftests.ids
  - tools/check/controls/_good/tree/data/expected/exit-negative.ids
  - tools/check/controls/_good/tree/data/expected/important-gates-count.ids
  - tools/check/controls/discrepancies-bad-resolver/overlay/data/discrepancies.json
  - tools/check/controls/discrepancies-duplicate-id/overlay/data/discrepancies.json
  - tools/check/controls/discrepancies-missing-c17/overlay/data/discrepancies.json
  - tools/check/controls/discrepancies-open-without-ukdc/overlay/data/discrepancies.json
  - tools/check/controls/discrepancies-resolved-without-page/overlay/data/discrepancies.json
  - tools/check/controls/exit-negative-retracted/CHECK
  - tools/check/controls/exit-negative-retracted/EXPECT
  - tools/check/controls/exit-negative-retracted/FORBID
  - tools/check/controls/exit-negative-retracted/overlay/data/discrepancies.json
  - tools/check/controls/exit-negative-retracted/overlay/data/expected/d10-measurements.ids
  - tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-count-stale/CHECK
  - tools/check/controls/important-gates-count-stale/DEVIATION
  - tools/check/controls/important-gates-count-stale/EXPECT
  - tools/check/controls/important-gates-count-stale/FORBID
  - tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids
  - tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids
  - tools/check/controls/rights-naming-ledger-pages/EXPECT
  - tools/check/controls/rights-naming-ledger-pages/overlay/docs/stic/second-reader-protocol.md
  - tools/check/exit-negative.cmake
  - tools/check/kinds/source-verdict.cmake
  - tools/check/rights-lib.cmake
  - tools/check/schema/source-verdict.txt
  - tools/check/sources-ledger.cmake
  - tools/check/sources-stats.cmake
  - tools/check/steps/discrepancies.sh
  - tools/check/steps/important-gates.sh
  - tools/check/steps/sources.sh
covered_digest: "v4:sha256:e0060c8ad1afe41db0743a1c88d9626263ac4fa0ae07835b18e38ebca5aae817"
behavior_unverified: 0
overrides_applied: 0
gaps_closed:  # moved from `gaps:` verbatim; not one word of either entry altered
  - truth: "GUARDRAILS-v0.5 §2.1 I5: the phase-boundary checkpoint recomputes the last-five medians, charges the priced addition and writes ONE line with exactly one of the three vocabulary words — at every boundary and at the close"
    status: failed
    closed_by: "0d336067 — the gap-closure commit recorded in the body section '## Gap closure (appended 2026-11-28, commit 0d336067)' below"
    reason: "Phase 22 is a boundary and wrote no checkpoint line. `.planning/STATE.md`'s `### Phase-boundary cost checkpoints` section holds lines for Phase 17, 18, 19 and 21 and none for Phase 22; no file in the phase directory, and neither the ROADMAP `**Cost**` line nor `PROJECT.md`'s Phase 22 paragraph, carries `discharged-within-allowance`, `reprice` or `lever-required`. 22-03-SUMMARY.md states the omission deliberately: '`.planning/STATE.md`'s cost checkpoint was **not** touched (that is the milestone close's I5 line)'. I5's own wording is 'at every boundary AND at the close', so deferring the boundary line to the close is a deviation that no record argues. The arithmetic itself is present and correct (see the Cost Checkpoint section of this report); only the vocabulary word and its one-line record are missing."
    artifacts:
      - path: ".planning/STATE.md"
        issue: "the phase-boundary checkpoint section has no Phase 22 line; the last line is Phase 21's"
      - path: ".planning/ROADMAP.md"
        issue: "the Phase 22 `**Cost**` line records 0.66 / 29.1 percent / 2.13x but states no checkpoint word"
      - path: ".planning/phases/22-decide-what-a-source-prints-or-close-the-list/22-03-SUMMARY.md"
        issue: "records the deferral to the close as a decision, not as an I5 deviation"
    missing:
      - "One Phase 22 line in `.planning/STATE.md`'s phase-boundary checkpoint section, in the Phase 17/18/19/21 shape: the recomputed window (cpu_s 388, build_s 37, gate_s 117 over runs 45850438592, 45850984597, 45965306684, 46025270573, 46025721444), the priced addition 0.66, the charge 2.27 carried forward, the cumulative 2.93 of 21, and the word `reprice` with its reason"
  - truth: "A debt row whose 'Milestone' column names Phase 22 is closed by Phase 22, or re-pointed and disclosed"
    status: failed
    closed_by: "0d336067 — the gap-closure commit recorded in the body section '## Gap closure (appended 2026-11-28, commit 0d336067)' below"
    reason: "`.planning/STATE.md:764` carries `F-07 — W11.2's append-only rule has no mechanism … | Open (SECURITY.md F-07) | Security audit 2026-11-28 | Phase 22, the phase that first reads a disposition`. Phase 22 read dispositions (`data/sources/verdict.json` is nine disposition rows) and neither closed F-07 nor re-pointed the row: it still reads `Open` with `Phase 22` as its milestone, and no file in the phase directory mentions `F-07` at all (`grep -rn F-07` over the phase directory returns nothing). 22-03-SUMMARY.md's `## Stated gaps` lists two gaps plus one restated limit and F-07 is not among them, so this is an un-disclosed stale pointer rather than a disclosed deferral. Phase 21's `SECURITY.md` still lists F-07 as one of six open items, so the finding is genuinely still open and the row is genuinely stale."
    artifacts:
      - path: ".planning/STATE.md"
        issue: "line 764 names Phase 22 as F-07's next milestone; the phase is complete and the row did not move"
    missing:
      - "Either F-07's row re-pointed to the milestone that will actually look at it, with the reason Phase 22 did not, or the append-only `id`+`read_disposition` inventory that closes it, plus one sentence in the phase record saying which"
deferred:
  - truth: "An independent (isolated) blind second reader, which ROADMAP criterion 2's word 'blinded' literally asks for"
    addressed_in: "A later milestone, only if a display-path field is ever retargeted (D-60's precondition)"
    evidence: "D-60 makes a blind second read a precondition of MOVING a display-path field's tier, and Exit B moves none; no phase-22 record claims isolation, and 22-02-PLAN.md's own must-have truth requires the achieved level to be recorded rather than the wished-for one"
  - truth: "WR-02, WR-04, WR-05, WR-06 and IN-01 to IN-04 — eight review findings left open"
    addressed_in: "Phase 24's records pass"
    evidence: "`.planning/STATE.md:800-807`, one row each, owner `the records-pass executor`, milestone `Phase 24's records pass`"
advisory:
  - finding: "WR-06: the six appended `resolver` sentences say `none prints it` without naming the question keys the negative rests on, and the record they cite answers four display-path keys none of which is C7/C81/C86/C96/C97/C98's own question"
    category: other
    reason: "Booked with an owner at `.planning/STATE.md:803` and therefore not re-litigated here; raised only so a reader of the six sentences knows the referent is unstated. The mechanical requirement (id, open status, `pending:` anchor, K1 bound) is met in all six."
    evidence_status: "booked debt row"
  - finding: "SC2's word `blinded` is not literally met: the second read was one enforced-order pass by the executing agent with the plan's prediction already in its context"
    category: other
    reason: "Disclosed in full in `data/stic/second-reader.json`'s `reader`/`method` strings, in the four notes, in `docs/stic/second-reader-protocol.md`'s appended section and in 22-02-SUMMARY.md, and required by 22-02-PLAN.md's own must-have truth. Under Exit B no tier moves, so D-60's blind-read precondition is not engaged. Recorded as a limit of the evidence, not as a defect."
    evidence_status: "disclosed, no mechanism owed under Exit B"
  - finding: "`.planning/state.json` (tracked) was committed in `0406f8b9` and `49e68bb4`, although 22-01-SUMMARY.md and 22-03-SUMMARY.md both say it is `left uncommitted as EXEC-RULES.md requires`"
    category: other
    reason: "A record inconsistency, not a gate or goal defect: the file is tracked, the gate is green and no check reads the sentence. Raised so the sentence and the history do not keep disagreeing."
    evidence_status: "observable in git log"
  - finding: "The verification brief said the review deferred six findings; the recomputed number is eight"
    category: other
    reason: "12 findings total (2 critical + 6 warning + 4 info); 4 closed (CR-01, CR-02, WR-01, WR-03) leaves 8 open (WR-02, WR-04, WR-05, WR-06, IN-01 to IN-04), and 8 rows exist. The brief's figure is the thing that is short, not the ledger."
    evidence_status: "recomputed from REVIEW.md and STATE.md"
human_verification: []
---

# Phase 22: Decide What a Source Prints, or Close the List — Verification Report

**Phase Goal:** The four rival display-path rules are either decided from a document the
engine did not produce, with the whole retarget chain in one commit and both settings
pinned, or the document class is closed with a bounded, final negative that retires six
source resolvers and names the D10-VID-08 packet as the only recorded resolver.
**Requirement:** `VID-09` — `.planning/REQUIREMENTS.md:163` reads `| VID-09 | Phase 22 | Complete |`.
**Verified at:** `ec622192` (`docs(22): close the review's two highs and two mediums, book the rest`), clean worktree.
**Status:** `gaps_found` — every ROADMAP criterion and every `VID-09` clause verified; two project-record obligations are not met (I5's boundary line, F-07's stale debt row).
**Re-verification:** No — initial verification (no prior `22-VERIFICATION.md` existed).

Nothing here is quoted from a SUMMARY. Every figure below was produced by a command run in
this session against the tree at `ec622192`, and every figure that disagreed with a record is
called out where it sits. No page of any candidate document was opened, rendered, downloaded or
quoted; `refs/` (three PDFs, gitignored) and `build/` were not read.

## Must-have accounting (the denominator behind `score: 14/16`)

| Group | Count | Verified | Failed |
|---|---|---|---|
| ROADMAP Phase 22 success criteria (SC1–SC5; SC3 is Exit-A-only and is satisfied by Exit B's proved absence of every Exit A artefact) | 5 | 5 | 0 |
| `VID-09` clauses V1–V9 | 9 | 9 | 0 |
| GUARDRAILS §2.1 I5 — the phase-boundary checkpoint line and its word | 1 | 0 | 1 |
| The project's own debt-row obligation — a row whose `Milestone` names Phase 22 is closed, re-pointed or disclosed | 1 | 0 | 1 |
| **Total** | **16** | **14** | **2** |

`behavior_unverified: 0` and `overrides_applied: 0`: no must-have was carried by an override and no
must-have is a present-but-behaviour-unverified runtime claim.

## The gate, run here

`sh tools/gate.sh` — rc 0, 81 s wall, `gate: PASS`, last line:

```
gate: PASS steps=38/38 controls=414/414 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=729 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=3003 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3003 history-commits=1 gates=157 lines=430 input-rows=31 input-policies=11 input-profile-fields=31 files=3003 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

The `sources` step run on its own (with `ROOT`/`CHECK_DIR`/`FILELIST` exported as `tools/gate.sh`
exports them), rc 0, no `-- FAIL` line:

```
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54
```

## ROADMAP success criteria, one at a time

| # | Criterion (abridged from `.planning/ROADMAP.md:344-364`) | Evidence produced here | Verdict |
|---|---|---|---|
| 1 | The tree is in exactly one of two named exits, decided by printed counts, and the phase record states which in one of the two literal forms | `admissible=2` recomputed from `data/sources/candidates.json` (9 rows, `admissibility` = `{admissible: 2, unreachable: 6, inadmissible-tier: 1}`) and `prints-rule=0` from `data/sources/verdict.json` (9 rows, `disposition` = `{not-read: 7, not-printed: 2}`), both printed on the step's one pass line by `tools/check/sources-stats.cmake`. `2 ≥ 1 ∧ 0 = 0 ⇒ Exit B`. The literal `exit B — the list is closed, nothing was decided` occurs at `docs/stic/reference-notes.md:298`, `.planning/PROJECT.md:60`, `.planning/ROADMAP.md:370` and in all three SUMMARYs; the `exit A — ` form occurs only in D-61's vocabulary row and in `GUARDRAILS-v0.5` W14.2 (both definitions, both pre-phase) and in the plans' predicted-token tables (which predict both by design) | ✓ VERIFIED |
| 2 | `data/sources/verdict.json` carries one row per candidate with its disposition, `SRC-` id, pdf page, a paraphrase of at most 40 words with no quotation marks, and the second-read reference; the second read is a blinded record and a disagreement is resolved from the source and counted | 9 rows, 7 keys exactly (`disposition, id, paraphrase, pdf_page, question, second_read, src_id`); record id set == candidate id set == frozen-copy set (all 9, both directions, no duplicate slug); 7 `not-read` rows carry `-` in every reading field, 2 `not-printed` rows carry `pdf 191, 192, 193, 199` / `pdf 462, 463, 464, 470` and four question keys each; `second_read` references resolve 8/8 against `data/expected/stic-second-read-rows.ids` and the reference count equals the question count on both rows. The paraphrase bound (≤40 words, no `"`, ASCII-only) is proved on constructed rows (`ledger-verdict-paraphrase-words`, `-paraphrase-quote`) because every real row carries `-`. Disagreement: `data/stic/second-reader.json` row `card-bit-roles` is `resolved` with the resolution written in its own note, and `stic-read-resolved=1` counts it. **`blinded` is not literally met** — see the Advisory table | ✓ VERIFIED (limit disclosed) |
| 3 | **Exit A only:** the enumeration is an ancestor of one deciding commit, both settings pinned, digest and literals move, at most one claim | Not applicable: the tree is in Exit B. The Exit A artefacts are absent by construction, which the mint-nothing diff below proves positively (empty diff over `data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden/`, `data/expected/pkg-install-files.ids`) | ✓ N/A (Exit B) |
| 4 | **Exit B only:** the diff of the five protected paths is empty; C7, C81, C86, C96, C97 and C98 each gain an appended dated resolver line and keep `open`; `discrepancies.ids` does not move; `claims=29` and `provisional=28` | `git diff --name-only <baseline>..HEAD` over the five paths printed **nothing**, against both `dd44065` (the phase baseline the records name) and `4f57439` (the true pre-phase commit). `data/expected/discrepancies.ids` diff empty. Python diff of `data/discrepancies.json` against `dd44065`: 110 rows before and after, identical id set, exactly six rows changed (`C7 C81 C86 C96 C97 C98`), each keeping `status: open`, every non-`resolver` field byte-identical, and the `resolver` string keeping its `pending:` prefix with one sentence appended. `claims.json`: 29 rows, `{provisional: 28, established: 1}`. Gate line: `discrepancies=110 open=101 pending-resolvers=20 claims=29 provisional=28` | ✓ VERIFIED |
| 5 | The project's own records cannot be the deciding source: `reference-notes.md` and `rules.json` submitted as deciding are refused by name, and an emulator or wiki source is refused by its registry tier. `steps=38`, `faults=238`, `goldens=29` in both exits | Committed stand-in: `tools/check/controls/source-ledger-independence/EXPECT` requires `source-ledger-project-own: toy-project-candidate` over an overlay whose candidate carries `src_id: docs/stic/reference-notes.md`, plus `source-ledger-tier: toy-tier-candidate` over a registry row at `unknown-default-chosen`. Re-proved by mutation for the two halves the committed stand-in does not name literally: `src_id: data/stic/rules.json` on the real `gi-1980-catalog` row (pin re-taken) printed `-- FAIL source-ledger-project-own: gi-1980-catalog` at rc 1; `authority_tier: tier4-community` (the emulator/wiki tier) on the same row printed `-- FAIL source-ledger-tier: gi-1980-catalog/tier4-community` at rc 1. `data/expected/source-deciding-tiers.ids` names exactly `tier1-primary-doc`, `tier2-first-party-adjacent`, `tier3-service-hw`. Gate line: `steps=38/38 faults=238/238 goldens=29` | ✓ VERIFIED |

## `VID-09`'s clauses (`.planning/REQUIREMENTS.md:38-51`)

| # | Clause | Evidence | Verdict |
|---|---|---|---|
| V1 | The tree is in exactly one of two named exits, decided by printed counts | Exit-arithmetic section below: the pair is derived from the two record files by `tools/check/sources-stats.cmake` and from nowhere else; one exit literal in the tree, the other only as vocabulary | ✓ VERIFIED |
| V2 | **Exit B:** nothing moves | Five protected paths + `data/rights/`, `data/expected/rights.ids`, `docs/RIGHTS.md`: empty diff against both baselines (section below) | ✓ VERIFIED |
| V3 | C7, C81, C86, C96, C97 and C98 each gain an appended dated resolver line naming the closed list | Six rows, each `Appended 2026-11-28: closed-negative: the document class was searched (data/sources/verdict.json); none prints it; D10-VID-08 remains. …`; exactly six rows changed and no other row touched | ✓ VERIFIED |
| V4 | …and keep their `id` and `open` status | `id` and `status: open` byte-identical on all six; `open=101` and `pending-resolvers=20` unmoved | ✓ VERIFIED |
| V5 | The D10-VID-08 packet is named the only recorded resolver | Appended section: "The D10-VID-08 packet of `docs/handoffs.md` is the only recorded resolver of these questions and stays `not-performed` with `evidence: none`"; `docs/handoffs.md:80` reads "the ledger row `D10-VID-08 not-performed evidence: none`"; `handoffs=9` unmoved. C82's pre-existing `measurement: D10-VID-08 …` resolver is unchanged from baseline | ✓ VERIFIED |
| V6 | `claims=29` and `provisional=28` | `data/claims.json` = 29 rows, 28 `provisional` + 1 `established` (`CL-0002`); gate line `claims=29 provisional=28`; nothing minted (no `data/claims.json` diff in the phase) | ✓ VERIFIED |
| V7 | In either exit the field is never decided by fit | No display-path field moved: `data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden/`, `data/expected/pkg-install-files.ids` all empty-diff; `prints-rule=0`, so nothing could be retargeted. The appended section states the exit is a printed pair and not an opinion, and `W13`'s enumeration is recorded as the empty set with no placeholder list committed | ✓ VERIFIED |
| V8 | The six rival candidates stay separable | Not addressed by name in any phase-22 record (`grep -rn 'separable\|rival'` over the phase directory returns nothing). Verified on the observable property the clause most defensibly asserts: the rival candidates/classes stay individually distinguishable and nothing is collapsed — nine candidate rows, one per candidate, with distinct `src_id`, id-set equality in both directions; six distinct class lines in `data/expected/source-classes.ids` with `classes-covered=5/6` and `trade-press-teardown` named separately rather than folded in; six distinct discrepancy rows each appended separately and none merged | ✓ VERIFIED (wording ambiguity noted) |
| V9 | A `prints-partial` is never upgraded to a rule without a second dated commit | `tools/check/sources-ledger.cmake`'s contradiction join fires `source-verdict-partial-upgrade` for a `prints-rule` on a `partial` key; case `ledger-verdict-partial-upgrade` is in `data/expected/sources-selftests.ids:103` and implemented at `tools/check/steps/sources.sh:556`; registered as `source-verdict-partial-upgrade mutant ledger-verdict-partial-upgrade VID-09`; `sources-selftest=54/54`. `backtab-format-printed: partial` stays `partial` in the committed block | ✓ VERIFIED |

### Both-exit artefacts (`.planning/research/v0.5.0-scoping-1-phase-decomposition.md:111-115`)

| Artefact | Evidence | Verdict |
|---|---|---|
| `data/sources/verdict.json`, one row per candidate | 9 rows == 9 candidates == 9 frozen lines, both directions, no duplicates | ✓ VERIFIED |
| The second-read record | `data/stic/second-reader.json` grew 4 → 8 rows (the four display-path questions), instance set == `data/expected/stic-second-read-rows.ids` (8), `verdict-second-read=8/8`, `stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1` | ✓ VERIFIED |
| An appended dated section in `docs/stic/reference-notes.md` | `## The closed list and the exit it lands (2026-11-28)` at line 295; `git diff --numstat` over the phase reads `28 0` (additions only); it is the file's last heading (headings end at 295 of 321 lines) | ✓ VERIFIED |
| One commit naming the exit | `c19b9680 docs(22-03): the appended verdict section, the six appended resolver sentences and the exit` — the single commit whose message names the exit; 16 commits in the phase, one names it | ✓ VERIFIED |

## The exit is arithmetic, not judgement

**The pair, recomputed from the two records and printed by the step:**

```
data/sources/candidates.json   -> 9 candidates, 2 with admissibility == admissible   -> admissible=2
data/sources/verdict.json      -> 9 verdicts,  0 with disposition  == prints-rule    -> prints-rule=0
rule (ROADMAP criterion 1)     -> admissible>=1 and prints-rule=0                     -> Exit B
step pass line                 -> "… sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 …"
```

`tools/check/sources-stats.cmake` derives all four counts from the two record files and compares
them to what each kind printed, so neither number can be a literal. Two limbs judge the kinds'
lines (`sources-stat-missing` / `-underived`) and two judge this file's own line
(`sources-stats-token-missing` / `-underived`).

**Exactly one exit in the tree.** `exit B — the list is closed, nothing was decided` is asserted at
`docs/stic/reference-notes.md:298`, `.planning/PROJECT.md:60`, `.planning/ROADMAP.md:370` and in the
three SUMMARYs. `exit A — ` appears only in `.planning/PROJECT.md:399` (D-61, which quotes both forms
by design), `.planning/ops/GUARDRAILS-v0.5.md:145,349` (the definition), and the plans' predicted-token
tables (which must predict both, W14.3). No record asserts Exit A.

**Both review fixes re-proved by mutation on a `git archive` copy of `HEAD` with the freeze pin
re-taken over the mutated bytes** (each copy in its own `mktemp -d`, removed afterwards):

| Fix | Mutation | Result |
|---|---|---|
| CR-01 — a `not-read` row cannot hide an admissible candidate | `gi-1980-catalog` (an `admissible` + `read-allowed-local-cache` candidate) flipped to `not-read` with its four reading fields cleared, its frozen line moved to `not-read`, all nine pin lines re-taken | rc 1, `-- FAIL source-verdict-candidate-disposition: gi-1980-catalog (not-read on admissible + read-allowed-local-cache)` |
| CR-02 — a deleted stat is refused | `gate_stat(source-verdict-rows "${mout}")` deleted from `tools/check/sources-stats.cmake:162` | rc 1, `-- FAIL sources-stats-token-missing: source-verdict-rows` |
| CR-02 — a doctored stat is refused | the same line replaced with `gate_stat(source-verdict-rows "7")` (the record holds 9) | rc 1, `-- FAIL sources-stats-token-underived: source-verdict-rows (printed 7, derived 9)` |

## Mint-nothing proof

```
$ git diff --name-only <baseline>..HEAD -- \
    data/profiles/ data/expected/ivsn-literals.ids data/stic/rules.json \
    data/golden/ data/expected/pkg-install-files.ids \
    data/rights/ data/expected/rights.ids docs/RIGHTS.md
<empty>
```

run twice: against `dd440651bdcec2bf825b8c4250ab361570191bf5` (the baseline the phase records name)
and against `4f574391` (the last pre-phase commit, `docs(21): record the boundary cost checkpoint`).
**Liveness limb:** the same predicate over the last commit that touched `data/stic/rules.json`
(`3fe5373f` against its parent) prints 17 paths including `data/stic/rules.json`,
`data/profiles/intv-2609-ntsc-family-p1.json` and `data/expected/ivsn-literals.ids` — so the
predicate can print a path it should, and the empty results above are real.

- `claims=29 provisional=28` (29 rows in `data/claims.json`; the file is not in the phase diff).
- No `cleared` row was written: `data/rights/` has an empty phase diff; the one `cleared` row
  (`libretro-abi`) was committed at `74a3497e` on 2026-11-27, in Phase 21, and `rights-cleared=1`
  on the gate line counts it.
- `data/sources/candidates.json` (the real ledger) is **not** in the phase diff; only the toy copy
  under `tools/check/controls/_good/tree/` moved, which is the CR-01 fixture.
- `data/expected/source-candidates.ids` and `data/expected/discrepancies.ids` are not in the diff.

## The K1 bound (D-66)

The required sentence, verbatim:

> The negative is bounded to the five populated classes of data/expected/source-classes.ids; trade-press-teardown is the sixth and holds no candidate, so nothing here is claimed about it.

**Count in committed evidence: 7** — six retired-resolver sentences (`C7, C81, C86, C96, C97, C98`
in `data/discrepancies.json`, each with the bound in the same sentence as the negative) **plus one**
in the appended verdict section (`docs/stic/reference-notes.md`, the section at line 295). Two further
occurrences are in the phase's own planning records (`22-03-PLAN.md`, `22-03-SUMMARY.md`) and are not
committed evidence. `data/expected/source-classes.ids` holds exactly six class lines and
`trade-press-teardown` is the empty one (`-- source-classes-uncovered: trade-press-teardown
(candidates=0 rights=0)`), so the bound is true of the file it names.

## Invariants, each recomputed in this session

| Token | Required | Measured | Source of the number |
|---|---|---|---|
| `steps` | 38 | **38/38** | gate line; `ls tools/check/steps/*.sh \| wc -l` = 38 |
| `faults` | 238 | **238/238** | gate line |
| `goldens` | 29 | **29** | gate line |
| `prefix-files` | 11 | **11** | gate line |
| `handoffs` | 9 | **9** | gate line; `awk '!/^#/ && NF' data/expected/handoffs.ids` = 9 |
| `claims` | 29 | **29** | gate line; `data/claims.json` = 29 rows |
| `provisional` | 28 | **28** | gate line; 28 `provisional` + 1 `established` |
| `rights-pinned` | 4/4 | **4/4** | gate line |
| `rights-cleared` | 1 | **1** | gate line; one `cleared` row, pre-phase |
| `discrepancies` / `open` / `pending-resolvers` | 110 / 101 / 20 | **110 / 101 / 20** | gate line; `data/discrepancies.json` = 110 rows |
| `sources-candidates` | 9 | **9** | step line; `candidates.json` = 9 rows |
| `admissible` | 2 | **2** | step line; 2 rows `admissible` |
| `classes-covered` | 5/6 | **5/6** | step line; 6 class lines, 1 uncovered |
| `corpus-no` | 6 | **6** | step line; 6 `no` keys, bidirectional equal to `verdict-corpus.ids` |
| `prints-rule` | 0 | **0** | step line; 0 rows with that disposition |
| `source-verdict-rows` | 9 | **9** | step line |
| `verdict-second-read` | 8/8 | **8/8** | step line; 8 references, 8 resolve |
| `ledger-freeze` | 9/9 | **9/9** | step line (nine `FREEZE_REQUIRED` paths after WR-01) |
| `sources-selftest` | 54/54 | **54/54** | step line; inventory = 54 data lines |
| `controls` | 414/414 | **414/414** | gate line (no control directory added by the review fixes) |
| `gates` / `lines` | — | **157 / 430** | gate line; `awk '!/^#/ && NF' data/expected/important-gates.ids` = 430, 14 `VID-09` rows |

Only `gates` (146 → 154 → 157) and `lines` (416 → 424 → 430) grew across the phase: eight registry
rows in `562f24e8` and six in the review-fix commits, over three new gate names
(`source-verdict-candidate-disposition`, `sources-stats-token`, `source-verdict-duplicate`).

## The committed verdict block, the appended section and the corpus pin

- **Byte-identical.** `sed -n '/^## Page-reading verdict/,/^## Sources and method/p'` over
  `docs/stic/reference-notes.md` now and over `git show dd44065:docs/stic/reference-notes.md`
  produces files that `diff` reports identical (35 lines, **10** verdict lines:
  `registers`, `backtab`, `color-stack`, `display-enable`, `colors-numbered`, `window-lengths`,
  `bus-hold`, `rows-per-frame`, `visible-geometry`, `timing-figure`).
- **Last heading.** Headings run to line 295 (`## The closed list and the exit it lands (2026-11-28)`)
  in a 321-line file; nothing follows it but body text.
- **Corpus pin holds.** The six `no` keys extracted from the block are exactly
  `bus-hold-printed, color-stack-printed, colors-numbered-printed, display-enable-printed,
  registers-printed, window-lengths-printed`, and `data/expected/verdict-corpus.ids` holds exactly
  those six: bidirectional equality, `corpus-no=6`.
- **The ninth freeze path is live.** `docs/stic/reference-notes.md` → `partial` rewritten to `yes`
  with the pin left alone printed `-- FAIL source-ledger-freeze-stale: docs/stic/reference-notes.md`
  at rc 1 (WR-01 re-proved).

## Rights posture

- **No page is committed.** `git ls-files 'refs/*'` = 0; `/refs/` is in `.gitignore`; no `.pdf`,
  `.png`, `.jpg`, `.tif`, `.gif` or `.webp` is tracked (the `.txt` hits are the project's own
  literal/vector files). The three PDFs are owner-local copies under the ignored `refs/`.
- **No page text, image, scan, OCR dump or quotation anywhere**, `.planning/` included. The
  `paraphrase` column of all nine verdict rows is `-`, so nothing is paraphrased at all; the four new
  second-read notes name fields looked for, pages checked and the fact that the answer matched, and
  restate no page's text. A scan of the phase's `.md` records for quoted passages over 14 words found
  only the project's own literals (exit strings, resolver sentences, pass lines, `fails_when` clauses)
  — no third-party prose.
- **Rights path untouched.** `data/rights/`, `data/expected/rights.ids`, `docs/RIGHTS.md`: empty diff.
  `rights=20 rights-cleared=1 rights-pinned=4/4`. The two admissible documents' rows
  (`gi-1980-catalog`, `gi-1982-catalog`) read `owner-local-only` with `taken: nothing`, committed in
  Phase 21 before any read.
- **The second read's isolation is recorded as what it achieved, and no more.**
  `data/stic/second-reader.json`'s `reader` string says: "a SINGLE pass by the executing agent and not
  an isolated reader … the order was enforced and no isolation was had. The executing agent's own
  context already carried the plan's prediction that the four answers would be no, so this pass records
  a re-derivation under an enforced order and claims nothing about independence." `method` repeats it;
  the four notes say "the answer written before the committed line was opened matches it";
  `docs/stic/second-reader-protocol.md` gained one **appended** section (33 added lines, 0 deleted)
  stating the general rule. Nothing claims blindness or independence.

## The review's findings

| Finding | Severity | Closed? | Re-proved here |
|---|---|---|---|
| CR-01 — `not-read` is a free pass through every join | high | ✓ `00360d07` | ✓ mutation above |
| CR-02 — a deleted `gate_stat` on `sources-stats`' own line is invisible | high | ✓ `07cfb064` | ✓ both limbs above |
| WR-01 — `docs/stic/reference-notes.md` not in the freeze pin | medium | ✓ `e816baf1` (ninth path, `ledger-freeze=9/9`) | ✓ stale-pin mutation above |
| WR-03 — a duplicate slug in the frozen copy resolved by `list(FIND)` | medium | ✓ `b741f2d8` | ✓ duplicate-line mutation above |
| WR-02, WR-04, WR-05, WR-06, IN-01, IN-02, IN-03, IN-04 | 4 medium + 4 low | Deferred, **8 rows** in `.planning/STATE.md:800-807`, owner `the records-pass executor`, milestone `Phase 24's records pass` | n/a (booked) |

**Recomputed finding count:** 12 (2 critical + 6 warning + 4 info). 4 closed, 8 deferred. The
verification brief said six were deferred; the ledger holds eight, and each has an owner and a
milestone. The four `VID-09` registry rows added by the fixes
(`source-verdict-candidate-disposition` ×2, `sources-stats-token` ×2, `source-ledger-freeze` ×1,
`source-verdict-duplicate` ×1) are all present at `data/expected/important-gates.ids:883-901`.

## The cost checkpoint at this boundary (GUARDRAILS-v0.5 §2.1 I5)

**Window, recomputed by arithmetic from `.planning/ci-runs.tsv` (121 data rows), never quoted.** The
last five rows are the same five the Phase 21 checkpoint froze, because **no hosted run has been added
this milestone** — so this is arithmetic, not a new measurement:

| | runs | median |
|---|---|---|
| `cpu_s` | 530, 368, 388, 369, 589 (`45850438592`, `45850984597`, `45965306684`, `46025270573`, `46025721444`) | **388** |
| `build_s` | 49, 35, 37, 35, 52 | **37** |
| `gate_s` | 164, 115, 117, 115, 172 | **117** |

**Charge.** Phase 22's priced addition is **0.66** hosted cpu-s (0.31 + 0.31 + 0.04), charged against
the **2.27 of 21** Phase 21's checkpoint (`4f57439`) carried forward:

- 0.66 / 2.27 = **29.1 percent** of the repriced allowance;
- cumulative milestone spend **2.27 + 0.66 = 2.93 of 21 = 13.95 percent** — the 5.6 hard ceiling is
  nowhere near;
- 0.66 / 0.310 = **2.13 times** the frozen line the ROADMAP entry still prints.

**The word: `reprice`.** `lever-required` is not reachable (2.93 of 21). `discharged-within-allowance`
is reachable only under a "shipped vs priced" reading (the phase shipped what it priced, 0.66); under
the reading Phase 21 itself used — the phase's addition against the line it was priced against — 0.66
is +113 percent over the frozen 0.310 and +29.1 percent over the 2.27 carry-forward, and both are past
the 25 percent trigger. The median moved nothing (the window is unchanged), so the word records a
priced line that was raised, not a runner event.

**No Phase 22 line exists in `.planning/STATE.md`'s phase-boundary checkpoint section** (its lines end
at Phase 21) and no checkpoint word appears anywhere in the phase's records. That is gap 1 below.

## Gaps

**1 — I5's boundary line was not written. Owner: the milestone close (orchestrator).**
GUARDRAILS §2.1 I5 requires the checkpoint "at every boundary and at the close", and Phase 22 is a
boundary. 22-03-SUMMARY.md records the omission as a decision ("that is the milestone close's I5
line") without arguing it against the "at every boundary" clause, and the ROADMAP `**Cost**` line
carries the arithmetic but no vocabulary word. **Closure route:** append one Phase 22 line to
`.planning/STATE.md`'s checkpoint section in the Phase 17/18/19/21 shape — the window above, the
priced 0.66, the 2.27 carry-forward, the cumulative 2.93 of 21, and `reprice` with its reason. This is
one record line; it moves no gate token and no code.

**2 — F-07's debt row points at a completed phase and was not disclosed. Owner: Phase 24's records
pass (or the ledger owner).** `.planning/STATE.md:764` names "Phase 22, the phase that first reads a
disposition" as F-07's next milestone. Phase 22 read dispositions, did not close F-07 (Phase 21's
`SECURITY.md` still lists it open), and neither re-pointed the row nor mentioned `F-07` anywhere in
the phase directory. **Closure route:** re-point the row to the milestone that will actually look at
it with the reason Phase 22 did not, or land the append-only `id`+`read_disposition` inventory that
closes it; either way, one sentence in the phase record.

Both gaps are record obligations. Neither touches `VID-09`, either exit's artefact set, or a gate
token: the gate is green, `prints-rule=0`, and every invariant holds.

## Human verification

**Empty, deliberately.** Nothing in this phase needs a person:

- The exit is arithmetic over two committed files and both numbers were recomputed here.
- The one judgement the phase could have needed — a display-path field's tier — was never taken,
  because `prints-rule=0`. D-60's blind-second-read precondition binds only a tier move.
- The second read's isolation is recorded as the single enforced-order pass it was, and the record
  claims nothing more, so there is no claim for a person to adjudicate.
- The cost checkpoint is arithmetic and the vocabulary is a closed three-word set.
- No visual, real-time, external-service or owner-hardware evidence is asserted anywhere in the phase.

`behavior_unverified: 0` — no must-have truth in this phase asserts a state transition or a
cancellation/cleanup/ordering invariant that a committed test does not exercise. The two behavioural
claims that could have been (the exit pair's derivation and the `not-read`/admissibility join) each
have a passing in-step case and a re-run mutation in this report.

---

_Verified: 2026-11-28T06:09:29Z at `ec622192`_
_Verifier: gsd-verifier (adversarial pass; every mutation re-proved on a `git archive` copy with the
freeze pin re-taken, and every count recomputed from the file that produces it)_

## VERIFICATION COMPLETE

**Status:** `gaps_found`
**Score:** 14/16

All five ROADMAP success criteria and all nine `VID-09` clauses are verified, the exit is the
arithmetic pair `admissible=2 prints-rule=0` (Exit B), the phase mints nothing, the K1 bound is in
all seven committed places, every invariant holds, `sh tools/gate.sh` is `gate: PASS`, and all four
review fixes were re-proved by mutation. Two record obligations are open — I5's Phase 22 checkpoint
line (recomputed word: `reprice`, 0.66 of the 2.27 carry-forward, cumulative 2.93 of 21) and the
stale `F-07` debt row that names this phase — each with an owner and a one-line closure route.
`human_verification` is empty: nothing here needs a person.

## Gap closure (appended 2026-11-28, commit `0d336067`)

Both gaps this report opened were record obligations, and both are closed in one commit. Nothing
in `VID-09`, in a ROADMAP criterion, in a gate token or in the tree's evidence changed; the score
moves to 16/16 because the two records now say what the tree already did.

1. **I5's Phase 22 boundary line is written.** `.planning/STATE.md`'s phase-boundary checkpoint
   section now carries `**Phase 22 — `reprice`**`: last-five medians recomputed at the close commit
   `e3d7a77` (`cpu_s` 388, `build_s` 37, `gate_s` 117 over the same five runs, because no hosted run
   was added this milestone), the phase's 0.66 charged against the 2.27 carry-forward Phase 21's
   checkpoint required (29.1 percent, 2.13 times the frozen 0.310 line), the cumulative 2.93 of the
   21 cpu-s allowance, and the reason the word is `reprice` rather than
   `discharged-within-allowance` or `lever-required`.
2. **`F-07` is re-pointed, not closed.** Phase 22 did not land the append-only disposition
   inventory; it landed a **derived** disposition join (`source-verdict-candidate-disposition`, the
   CR-01 fix) that catches an inconsistent `id`/`disposition` pair but not an in-place edit made
   after the pin is re-taken. The row's `Milestone` cell now reads "Phase 24's records pass" and its
   status records why it moved.

No new evidence, no new mechanism and no count moved. `sh tools/gate.sh` and `dash tools/gate.sh`
were green on the fixed tree before this commit (`gate: PASS steps=38/38 controls=414/414 …
gates=157 lines=430`), and this commit touches `.planning/` only.

## Counts moved by the post-audit fixes (appended 2026-11-28)

This report's verdict is unchanged — `status: passed`, `score: 16/16`, and no criterion, requirement
or check it judged has been withdrawn. Four findings from the phase's security audit were closed
after it was written (`SECURITY.md` `## High findings closed`, commits `4c950ed4`, `a9cc7b1d`,
`96d90a89`, `bff6e553`), and the counts this report quotes at lines 116, 124, 149, 251, 252 and 425
moved. They are restated here rather than edited above, so the report a reader of this phase finds
still says what the tree held when it was verified.

| Figure | Quoted above | Now | Why |
|---|---|---|---|
| `controls` | 414/414 | **416/416** | two control directories added (`exit-negative-retracted`, `important-gates-count-stale`) |
| `gates` / `lines` | 157 / 430 | **160 / 435** | five registry rows: three for the exit-negative limbs, one for the disposition vocabulary, one for the registry count |
| `sources-selftest` | 54/54 | **55/55** | one appended case (`ledger-verdict-disposition-vocab`) |
| `tracked` / `files` / `hygiene-files` | 3003 | **3032** | 27 new files (two checkers' worth of limbs, two selftest inventories, the registry count expectation and its eleven per-tree copies, two control directories, two good-tree fixtures, one overlay page) |
| `scanned` | 729 | **732** | three more files inside the denylist/text scan's scope; no scan was narrowed |
| `discrepancies-selftest` | — (new token) | **2/2** | F-01's count limb, proved on every gate run |
| `exit-negative` | — (new token) | **6/6** | F-01's claim limb: the six retired resolvers still carry their status and their dated append |
| `exit-negative-derived` | — (new token) | **110/20/101** | F-01's independent derivation of `discrepancies`/`pending-resolvers`/`open` |

Every other figure this report quotes is unmoved: `steps=38/38`, `faults=238/238`, `goldens=29`,
`prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28`, `rights-pinned=4/4`,
`rights-cleared=1`, `rights=20`, `discrepancies=110`, `open=101`, `pending-resolvers=20`,
`sources-candidates=9`, `admissible=2`, `source-verdict-rows=9`, `prints-rule=0`,
`ledger-freeze=9/9`, `ledger-vocab=7/7`, `classes-covered=5/6`, `corpus-no=6`.

`sh tools/gate.sh` and `dash tools/gate.sh` end on the same `gate: PASS steps=38/38 controls=416/416
… gates=160 lines=435` line; the full line, both shells' exit codes and the `run-controls.sh` line are
recorded verbatim in `SECURITY.md`'s `## High findings closed`.

## Re-verification at 53ac7941 (appended 2026-11-28T07:09:03Z)

The report above was written at `ec622192` (`verified_head: ec622192b681e7985e2f83cb34ee08fa75dff691`).
Eight commits landed after it — `0d336067` (the two record gaps closed), `5709f8ea` (the verification
commit), the four security fixes `4c950ed4`, `a9cc7b1d`, `96d90a89`, `bff6e553`, their record commit
`10c24d7f`, and `53ac7941` — which is why the report was stale. **The four review fixes
(`00360d07` CR-01, `07cfb064` CR-02, `e816baf1` WR-01, `b741f2d8` WR-03) are ancestors of
`ec622192`** and were already re-proved there by mutation; they are re-confirmed below rather than
re-litigated. Nothing above is deleted or reworded.

**One structural change, stated.** The frontmatter array `gaps:` — which still held two entries with
`status: failed` while the file's `status` read `passed` and `score` read `16/16` — has been renamed
`gaps_closed:` and each entry given a `closed_by:` line. **Neither entry's text was altered**: `truth`,
`status: failed`, `reason`, `artifacts` and `missing` are byte-identical to what this report carried,
and `status: failed` is kept because it is the historical finding. The appended
`## Gap closure (appended 2026-11-28, commit 0d336067)` section below had already declared both closed;
the key rename only stops the frontmatter from telling a machine the opposite of what the body says.
`re_verification` is now `true` and `verified_prior_head` names `ec622192`.

### The gate at HEAD, both shells, this session

```
sh   tools/gate.sh → rc 0, 85 s wall, zero `^-- FAIL ` lines
dash tools/gate.sh → rc 0,        zero `^-- FAIL ` lines, summary line byte-identical (diff empty)
```

The `discrepancies` and `sources` blocks, verbatim from this run:

```
-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2
-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)
-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55
```

and `-- important-gates pass gates=160 lines=435`, `-- files pass tracked=3032 binaries-listed=0
rights-pinned=4/4`, `-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=20
rights-cleared=1`. `tracked=3032` = `git ls-files | wc -l` with a clean worktree and zero
untracked-not-ignored files. The full summary line is identical to the one `SECURITY.md`'s
`## High findings closed` records, token for token.

### The 16 must-haves, re-confirmed at HEAD

| Group | Count | At HEAD | Recomputed evidence |
|---|---|---|---|
| ROADMAP SC1–SC5 | 5 | ✓ 5 verified | SC1: the pair recomputed from the two records — `data/sources/candidates.json` 9 rows / 2 `admissible`, `data/sources/verdict.json` 9 rows / 0 `prints-rule`, dispositions {`not-read` 7, `not-printed` 2}, admissibility {`unreachable` 6, `admissible` 2, `inadmissible-tier` 1} → `admissible=2 ∧ prints-rule=0` ⇒ Exit B, and both numbers are printed by `tools/check/sources-stats.cmake` from those two files and nowhere else. SC2: 9 verdict rows, 7 keys each, id set == candidate set == frozen-copy set; `verdict-ids=9/9 verdict-columns=9/9`; `verdict-second-read=8/8`; the `blinded` limit stands unchanged in `advisory:`. SC3: N/A (Exit B) — the Exit-A artefacts are still absent. SC4: `git diff --name-only dd44065..HEAD` over `data/profiles/`, `data/expected/ivsn-literals.ids`, `data/stic/rules.json`, `data/golden/`, `data/expected/pkg-install-files.ids` prints **nothing**; `data/expected/discrepancies.ids` prints nothing; the six resolver rows are all `open` with the `pending:` anchor kept and the dated append present; `claims=29 provisional=28` (29 rows, 28 `provisional` + 1 `established`). SC5: control `source-ledger-independence` unchanged; `steps=38/38 faults=238/238 goldens=29` on the gate line |
| `VID-09` clauses V1–V9 | 9 | ✓ 9 verified | V1 the pair is derived and printed (above). V2/V7 the protected paths and `data/rights/`, `data/expected/rights.ids`, `docs/RIGHTS.md` are empty-diff against `dd44065`. V3/V4/V5 the six rows: `status: open` on all six, dated append present on all six, `pending:` anchor on all six, `discrepancies=110 pending-resolvers=20 open=101` unmoved, `D10-VID-08` still the only recorded resolver. V6 `claims=29 provisional=28`, nothing minted. V8 nine candidate rows, six distinct class lines, six separate discrepancy rows, none merged. V9 `ledger-verdict-partial-upgrade` case present and registered as `source-verdict-partial-upgrade mutant ledger-verdict-partial-upgrade VID-09`; `sources-selftest=55/55` |
| GUARDRAILS §2.1 I5 — the boundary checkpoint line and its word | 1 | ✓ **1 verified — gap 1 closed** | `.planning/STATE.md:85-98` carries `**Phase 22 — `reprice`**`: window recomputed at `e3d7a77` from `.planning/ci-runs.tsv` (**122** data rows, this session), last five `cpu_s` 530, 368, 388, 369, 589 → median **388**; `build_s` 49, 35, 37, 35, 52 → **37**; `gate_s` 164, 115, 117, 115, 172 → **117**; over runs `45850438592`, `45850984597`, `45965306684`, `46025270573`, `46025721444` — the same window as Phase 21's, because no hosted run was added. The phase's 0.66 charged against the 2.27 carry-forward = **29.1 percent**, **2.13×** the frozen 0.310 line, cumulative **2.93 of 21**, word **`reprice`**, with the reason it is neither `discharged-within-allowance` nor `lever-required` written in the same line |
| The project's debt-row obligation | 1 | ✓ **1 verified — gap 2 closed** | `.planning/STATE.md:780`: F-07's row now reads `Open (`SECURITY.md` F-07; re-pointed at Phase 22's close) | Security audit 2026-11-28 | **Phase 24's records pass**`, with the sentence recording *why* Phase 22 did not close it (a derived disposition join, not an append-only inventory). Re-pointed and disclosed, which is the obligation's second branch. `grep -rn F-07` over the phase directory now returns hits (`SECURITY.md` lists it among the four left open) |

**Score: 16/16.** The two gaps this report opened are closed at `0d336067` and confirmed at HEAD;
`behavior_unverified: 0`, `overrides_applied: 0`, `human_verification: []` — unchanged and still
correct: the exit is arithmetic, no tier moved, and the second read's isolation is recorded as the
single enforced-order pass it was, so there is no judgement for a person to make.

### The four closed review findings, re-confirmed at HEAD

| Finding | Claim | Present at HEAD | Stand-in at HEAD | Mutation this session |
|---|---|---|---|---|
| **CR-01** a `not-read` row cannot hide an admissible candidate | `source-verdict-candidate-disposition` joins the row's disposition to the candidate's `admissibility` + `read_disposition` | ✓ `tools/check/sources-ledger.cmake:509-519`, both directions, refused by name | ✓ cases `ledger-verdict-not-read-admissible`, `ledger-verdict-read-unreachable` | ✓ **re-proved** — mutation D |
| **CR-02** `sources-stats.cmake`'s own pass line carries its four tokens | `sources-stats-token-missing` / `-underived` judge the file's own line | ✓ both tokens in the file | ✓ cases `sources-stats-token-missing`, `sources-stats-token-underived` (inventory = 55 unique arms) | presence + stand-in (the equivalent limb was mutated for Phase 21's F-03 above) |
| **WR-01** `docs/stic/reference-notes.md` is inside the freeze pin | ninth `FREEZE_REQUIRED` path | ✓ named ninth in `sources-ledger.cmake:657-666`, pin line present, `ledger-freeze=9/9` | ✓ case `ledger-verdict-page-stale` | presence + stand-in |
| **WR-03** a duplicate slug in the frozen verdict copy is refused | `source-verdict-duplicate` | ✓ token present | ✓ case `ledger-verdict-copy-duplicate`; `verdict-ids=9/9` | presence + stand-in |

The eight deferred findings are unchanged: 8 rows at `.planning/STATE.md:800-807` (WR-02, WR-04,
WR-05, WR-06, IN-01–IN-04), owner `the records-pass executor`, milestone `Phase 24's records pass`.
The `advisory:` note that the brief under-counted them (eight, not six) still holds.

### The four closed security findings, re-confirmed at HEAD

| Finding | Claim | Present at HEAD | Stand-in at HEAD | Mutation this session |
|---|---|---|---|---|
| **F-01** the exit's bounded final negative is checkable | `tools/check/exit-negative.cmake` re-derives the three counts at the print site **and** compares the six rows to `data/expected/exit-negative.ids` with the dated append required | ✓ both limbs, four refusal tokens (`-count-missing`, `-count-underived`, `-status`, `-retracted`) plus two inventory tokens; `data/expected/exit-negative.ids` = 6 rows; the step merges `exit-negative=6/6 exit-negative-derived=110/20/101` | ✓ two in-step cases (`data/expected/discrepancies-selftests.ids`, 2/2 on the gate line) and control `exit-negative-retracted` | ✓ **re-proved** — mutation C |
| **F-02** one disposition vocabulary, an unknown word refused | the schema's `match disposition` is gone; `VOCAB_DISP` in the join is the one list | ✓ `sources-ledger.cmake:453` and `:482-485`; `tools/check/schema/source-verdict.txt` keeps `req disposition STRING` and carries no `match` | ✓ case `ledger-verdict-disposition-vocab`; `sources-selftest=55/55` | presence + stand-in |
| **F-04** the second-read protocol page is inside the refused-spelling scan | `docs/stic/second-reader-protocol.md` is in `rights_scan_naming`'s exact-page set (nine → ten) | ✓ `tools/check/rights-lib.cmake:425-428` names **ten** exact pages, the protocol page last; deliberately not a pin, with the reason in the comment | ✓ control `rights-naming-ledger-pages` gained a third overlay page and a third `EXPECT` | presence + stand-in |
| **F-05** the registry's own count is compared to a named expectation | `gates`/`lines` compared to `data/expected/important-gates-count.ids` | ✓ `steps/important-gates.sh:240-301`, three refusal tokens; the real file reads `gates 160` / `lines 435`, which is exactly what the step prints | ✓ control `important-gates-count-stale` (+ `DEVIATION`), and eleven per-tree count files | ✓ **re-proved** — mutation F |

### Mutations re-proving the two highest-value ones (both phases' highest-value pair)

Every mutation ran on a `git archive HEAD` copy under `mktemp -d`, with the freeze pin re-taken where
the exploit needs it, and every copy was removed.

| # | Exploit | Result |
|---|---|---|
| **C** | Phase 22 F-01: `C81` `open` → `withdrawn`, nothing else changed | rc **1**; the kind still printed `-- discrepancy pass records=110 discrepancies=110 pending-resolvers=20 open=100 d10-items=47` — the count moved — and the status limb refused it by name: `-- FAIL exit-negative-status: C81 (withdrawn, expected open)`. The two limbs interlock: one edit moves the printed count **and** the inventory status, and each refuses it on its own |
| **D** | Phase 22 CR-01: `gi-1980-catalog` (`admissible` + `read-allowed-local-cache`) flipped to `not-read` with its four reading fields cleared, its frozen-copy line moved to `not-read`, **and both pin lines re-taken** over the mutated bytes | rc **1**, `-- FAIL source-verdict-candidate-disposition: gi-1980-catalog (not-read on admissible + read-allowed-local-cache)` — the join is what refuses it, not the pin |
| **F** | Phase 22 F-05: delete `source-verdict-empty mutant ledger-verdict-empty VID-09` from the registry, leaving the count expectation standing | rc **1**, `-- FAIL important-gates-count-stale: gates (printed 159, expected 160)` and `-- FAIL important-gates-count-stale: lines (printed 434, expected 435)` |

Phase 21's two highest-value ones (F-03 the derived counts, F-01 the pinned tier ceiling) were
re-proved the same way in that phase's report; see its `## Re-verification at 53ac7941`.

### Counts, restated at HEAD

The `## Counts moved by the post-audit fixes` section above is correct and its figures are re-confirmed
here rather than edited: `controls` **416/416**, `gates`/`lines` **160/435**,
`sources-selftest` **55/55**, `tracked`/`files`/`hygiene-files` **3032**, `scanned` **732**,
`discrepancies-selftest` **2/2**, `exit-negative` **6/6**, `exit-negative-derived` **110/20/101**. All
the figures that section lists as unmoved are unmoved and recomputed this session: `steps=38/38`,
`faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28`,
`rights-pinned=4/4`, `rights-cleared=1`, `rights=20`, `discrepancies=110`, `open=101`,
`pending-resolvers=20`, `sources-candidates=9`, `admissible=2`, `source-verdict-rows=9`,
`prints-rule=0`, `ledger-freeze=9/9`, `ledger-vocab=7/7`, `classes-covered=5/6`, `corpus-no=6`,
`forms=10`, `verdict-second-read=8/8`, `verdict-ids=9/9`, `verdict-columns=9/9`, `rights-joined=9`.
The `VID-09` registry is **19 rows** over **15 distinct gate names** (14 rows over 12 names at `ec622192`; the four fixes added five rows over three new names: `exit-negative`, `important-gates-count`, `source-verdict-disposition-vocab`).

One figure in `SECURITY.md`'s audit section is commit-scoped and is not a HEAD claim: the audit's own
baseline reads `controls=414/414 … gates=157 lines=430 … sources-selftest=54/54`, which is the tree it
audited; the `## High findings closed` section at the end of that file carries the post-fix line quoted
above and matches this run token for token.

### Closing facts

- **Exit statement (Phase 22):** `exit B — the list is closed, nothing was decided` —
  `.planning/PROJECT.md:60`, `.planning/ROADMAP.md`'s Phase 22 `**Exit**`,
  `docs/stic/reference-notes.md:295-298` and all three SUMMARYs. The only `exit A —` strings are D-61's
  vocabulary definition, `GUARDRAILS-v0.5`'s definition, and the plans' predicted-token tables.
- **Printed pair (Phase 22):** `admissible=2` and `prints-rule=0`, derived by
  `tools/check/sources-stats.cmake` from `data/sources/candidates.json` and `data/sources/verdict.json`
  and from nowhere else; printed as `sources-candidates=9 admissible=2 source-verdict-rows=9
  prints-rule=0` on the `sources` pass line every run.
- **Boundary cost word (Phase 22):** `reprice`, **0.66** charged against the **2.27** carry-forward
  Phase 21's checkpoint required it to price from — `.planning/STATE.md:85-98`, cumulative **2.93 of 21**.
  This re-verification charges nothing: it adds no control, step, fault, golden, registry row or
  selftest case, and every one of those tokens is unmoved.
- **K1 bound:** the sentence "the negative is bounded to the five populated classes … `trade-press-teardown`
  is the sixth and holds no candidate" is in **7** committed places at HEAD — the six
  `data/discrepancies.json` resolver rows (recomputed: 6 rows carry it) and the appended section in
  `docs/stic/reference-notes.md` (1). `data/expected/source-classes.ids` still holds exactly six class
  lines and `trade-press-teardown` is the empty one, printed every run.

### Findings carried, not re-litigated

The four `advisory:` entries stand unchanged: WR-06's unstated referent (booked at
`.planning/STATE.md:803`), SC2's `blinded` limit (disclosed; under Exit B no tier moves, so D-60's
blind-read precondition is not engaged), `.planning/state.json`'s committed-vs-`left uncommitted`
disagreement (still observable — `53ac7941` is another commit that touched it), and the brief's
six-vs-eight deferred count (the ledger's eight is right). None blocks a must-have and none is scored.
`human_verification` remains **empty**.
