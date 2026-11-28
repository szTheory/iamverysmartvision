---
phase: 21-the-closed-source-ledger-and-the-acquisition-contract
plan: 03
subsystem: evidence-and-rights
tags: [oracle-01, closed-source-ledger, extraction-forms, verdict-join, second-read, k1, exit-b]
requires:
  - 21-01 (the closed candidate list, the class vocabulary, the in-step selftest harness)
  - 21-02 (the rights rows, the rights join in both directions, the seven-word mapping table)
provides:
  - docs/stic/source-forms.md (ten pre-registered extraction forms, frozen, digest-pinned)
  - data/expected/verdict-corpus.ids (the per-tree `no` corpus pin)
  - data/stic/second-reader.json + data/expected/stic-second-read-rows.ids (the second-read family)
  - the form-commit definition Phase 22's ancestry proof descends from
affects:
  - Phase 22 (consumes the form commit, the admissible count, the read dispositions)
tech-stack:
  added: []
  patterns:
    - "two prose blocks machine-read with the `##`-range idiom, each under its own grammar"
    - "a question-key map rather than a candidate-keyed map, so ten forms cannot collapse onto five"
    - "a second schema instance inside an existing step, with prefixed stat names"
    - "a per-tree pin, so the positive run proves the comparison and not the constant"
key-files:
  created:
    - docs/stic/source-forms.md
    - data/expected/verdict-corpus.ids
    - data/stic/second-reader.json
    - data/expected/stic-second-read-rows.ids
    - tools/check/schema/second-reader-stic.txt
    - tools/check/kinds/second-reader-stic.cmake
    - tools/check/controls/source-verdict-contradicts/{CHECK,EXPECT,FORBID}
    - tools/check/controls/source-verdict-contradicts/overlay/docs/stic/source-forms.md
    - tools/check/controls/source-verdict-contradicts/overlay/data/expected/source-ledger-freeze.ids
    - tools/check/controls/_good/tree/docs/stic/source-forms.md
    - tools/check/controls/_good/tree/data/expected/verdict-corpus.ids
    - tools/check/controls/_good/tree/data/stic/second-reader.json
    - tools/check/controls/_good/tree/data/expected/stic-second-read-rows.ids
  modified:
    - tools/check/sources-ledger.cmake
    - tools/check/steps/sources.sh
    - tools/check/steps/important-gates.sh
    - data/expected/source-ledger-freeze.ids
    - data/expected/sources-selftests.ids
    - data/expected/controls/source-ledger.ids
    - docs/stic/source-ledger.md
    - docs/stic/reference-notes.md
    - docs/provenance.md
    - .planning/PROJECT.md
    - .planning/ROADMAP.md
decisions:
  - "Task 3 ran Branch B (K1) at b557cc1, then Branch A on the recorded delegated decision D-66: classes-covered=5/6 with trade-press-teardown uncovered, but K1 constrains the claim and not the phase, so ORACLE-01 is accepted on its own text and the eleven rows land (40fa551)"
  - "eleven rows over ten distinct gate names: the two independence refusals, both rights directions and the three verdict mechanisms each share one control directory; verdict-contradicts-partial keeps its own gate name because a partial upgraded to a rule is a different defect with its own token and its own EXPECT line"
  - "the form commit is defined as the commit that landed docs/stic/source-forms.md plus its pin line, and its sha is written afterwards in three named places (W1/W2)"
  - "the committed verdict block is judged under the loose grammar it satisfies; the strict shape rules bind only lines appended after the dated marker"
metrics:
  duration: "single session, three commits"
  completed: 2026-11-28
status: complete
actuals:
  tokens: 21832
  tasks: 3
  commits: 4
  plan_head_before: d2736aa
  plan_head_after: 40fa551
form-commit: cfc413157cb26e31166ae2d75deb5ec3e3a88d7c
---

# Phase 21 Plan 03: The frozen forms, the second read, and the closed list's exit Summary

Ten pre-registered extraction forms keyed by question key and pinned by their own digest, a form-to-verdict
join judged under the grammar the ten committed verdict lines actually satisfy with six `no` members
refused by name and the near-miss `partial` refused and accepted from one overlay, the second-read family
registered as a schema instance inside the existing `sources` step, and the phase's conditional close:
Branch B (K1) recorded at `b557cc1` and then Branch A landed at `40fa551` under the recorded delegated
decision D-66, with `ORACLE-01` accepted on its own text and the eleven registry rows over ten distinct
gate names in the same commit as the flip.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.
Printed numbers read from the ledger file and from the step: `sources-candidates=9 admissible=2`,
`classes-covered=5/6`. The exit names what the search delivered; it is not the requirement's status.
`ORACLE-01` is `Complete` because every clause of its own text is met, and what is not delivered —
universal per-class coverage — is recorded as `classes-covered=5/6` with the empty class named, never
smoothed into the count.

## Task 1 — the frozen forms and the verdict join (commit `cfc4131`)

- `docs/stic/source-forms.md`: a title, the prose section saying what a form is and that it is written
  before the page is opened, `## Forms`, `## Read order` (with the dated marker `Appended after
  2026-11-28:`), and `## What is never written`. The `## Forms` block carries one `ledger-sha256:` line
  (`0d98dd76…`, the digest of `data/sources/candidates.json`) and ten form lines over the ten question
  keys the verdict block carries. Every real form is `basis=unread`: nothing was read for this phase.
- `tools/check/sources-ledger.cmake`: the verdict block is extracted between `## Page-reading verdict` and
  the next `## ` heading and parsed under the **loose** grammar those lines satisfy (`<key>: <yes|no|partial> (`);
  the forms block is extracted between `## Forms` and the next `## ` heading and builds a **question-key**
  map (each entry keeping its slug, so the join tokens stay `<slug>/<key>`). New tokens
  `source-form-block-empty`, `source-form-format`, `source-form-candidate`, `source-form-question`,
  `source-form-words`, `source-form-duplicate`, `source-form-not-ancestor`, `verdict-contradicts-record`,
  `verdict-contradicts-partial`, `verdict-corpus-missing`, `verdict-corpus-stale`, `verdict-corpus-extra`.
  New stats `forms=` (map size) and `corpus-no=`.
- The join: `prints-rule` needs `yes` (`no` → `verdict-contradicts-record`, `partial` →
  `verdict-contradicts-partial`); `prints-part` needs `yes` or `partial`; `not-printed` needs `no`;
  `unread` requires nothing.
- `data/expected/verdict-corpus.ids`: the six committed `no` keys, sorted, compared in both directions,
  with a missing pin refused. Per tree: the toy tree carries its own seven.
- `docs/stic/source-forms.md` joined `FREEZE_REQUIRED` as the **third** path, so `ledger-freeze` reads
  `<matched>/3` and the file's bytes are compared there and **nowhere else** — one comparison, one name
  (`source-ledger-freeze-stale`). There is no `source-form-stale` token.
- `tools/check/controls/source-verdict-contradicts/`: `CHECK` reads `sources`; the overlay submits **all
  six** corpus members at `basis=prints-rule`, a seventh form at `basis=prints-rule` on the second
  `partial` key, an eighth at `basis=prints-part` on the first `partial` key, and a ninth `basis=unread`
  on a `yes`; its `ledger-sha256` line carries a wrong digest. `EXPECT` holds **eight** lines, `FORBID`
  three.
- The toy tree gained the two `##` delimiters its verdict block lacked, three changed verdict values
  (seven `no`, two `partial`, one `yes`), its own forms page (three forms on three distinct keys) and its
  own corpus pin.
- `tools/check/steps/sources.sh`: the scratch tree the in-step harness builds gained
  `docs/stic/source-forms.md` (digest re-filled from the case's own bytes), `docs/stic/reference-notes.md`,
  `data/expected/verdict-corpus.ids`, a `data/stic/` directory, and a three-path pin re-take.

Measured: `forms=10`, `corpus-no=6`, `ledger-freeze=3/3`, `controls=410/410`.

## Task 2 — the second read inside the step (commit `9961c9a`)

- `tools/check/schema/second-reader-stic.txt`: its own `file` and its own one-column `inventory`
  (`data/expected/stic-second-read-rows.ids`), not `stic-rules.ids` — an exact inventory taken from that
  file would force sixty-seven second-read rows.
- `tools/check/kinds/second-reader-stic.cmake`: the `pdf [0-9]+` grammar, `stic-read-agree` /
  `stic-read-resolved` (prefixed so the CP-1610 family's `agree`/`resolved` are not shadowed on the one
  merged pass line), `stic-read-rows=<n>`, and `second-reader-stic-non-admissible: <id>/<src>` for a row
  whose note cites no `admissible` candidate.
- `data/stic/second-reader.json`: four rows — `register-literal` (agree), `card-bit-roles` (resolved, two
  convention differences named), `frames` (agree on all ten planes), `geometry` (agree on the sourced
  values, six keys unknown) — each citing `SRC-gi-1980-catalog`. **No handoff row**: a review act under a
  committed protocol with a committed dated answer is not a handoff.
- `tools/check/steps/sources.sh`: the third `records.cmake` invocation in the same filtered,
  stat-extracted shape, and three more selftest cases (`ledger-form-stale`, `ledger-corpus-stale`,
  `ledger-second-read-nonadmissible`), each failing for its own token on a constructed tree.
- Two appends and no edit above them: `docs/stic/reference-notes.md` gained its second dated section,
  `docs/provenance.md` gained one paragraph in `## Honest limits` recording the paraphrase judgment as a
  residual and never as a checked property.

Measured: `stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1`, `sources-selftest=8/8`, `handoffs=9`.

## Task 3 — the conditional close: Branch B (K1) at `b557cc1`, then Branch A at `40fa551`

**Arm selection, read before anything was written.** The `sources` step prints
`classes-covered=5/6` and `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`.
The condition this plan imposed on Branch A (`classes-covered=6/6` **and** no uncovered line) does not
hold, so **Branch B (K1)** ran and landed at `b557cc1`: `ORACLE-01` stayed `Pending`, **no** row was
added to `data/expected/important-gates.ids` (measured `ORACLE-01 rows: 0`), no toy line and no toy
requirement row was added, no candidate row was fabricated, and the tree stayed at `gates=123
lines=378`.

**The arm was then re-read against its own frozen source, and the condition was wrong.** The plan's
Branch-B gate was stricter than the records it reads. `K1` is a constraint on the **claim** — the
milestone must not report an unbounded negative — and not a bar on the phase, which is what
`.planning/PROJECT.md` row **D-66** now records, with D-64 and D-65 beside it and its reversal evidence.
`ORACLE-01`'s own text is satisfied: every candidate carries a disposition, every candidate carries a
rights row committed before any read, every question carries a pre-registered form, the second read is
registered as a mechanism, the six committed `no` verdicts are the must-fail corpus, and the gate prints
`sources-candidates=9 admissible=2` from the ledger file. What is not delivered is universal per-class
coverage. The arm was not re-selected as though it were undecided: the decision is D-66, recorded, with
its reversal evidence.

**K1, in the milestone's own words: the list was closed by construction; this is not a negative result.**
The class `trade-press-teardown` ends with `candidates=0 rights=0` after 21-01's bounded attempt, so the
list is closed at nine candidates, the vocabulary stays at six, and no row was fabricated to reach it.
What would unblock it is one document of that class whose identity can be established at a deciding
tier: an identity endpoint or archive that returns such a document, or an owner act that obtains one.
Phase 22's Exit B wording is therefore bounded to the five populated classes and names
`trade-press-teardown` as a class with no candidate.

### Branch A, landed at `40fa551`

- `data/expected/important-gates.ids`: a new commented section and **eleven** `ORACLE-01` rows over
  **ten** distinct gate names — `source-candidates-drift control source-ledger-drift`,
  `oracle-project-authored control source-ledger-independence`,
  `oracle-tier-insufficient control source-ledger-independence`,
  `source-ledger-freeze control source-ledger-freeze-ids`,
  `source-ledger-rights control source-ledger-rights`,
  `source-ledger-rights-orphan control source-ledger-rights`,
  `verdict-contradicts-record control source-verdict-contradicts`,
  `verdict-contradicts-partial control source-verdict-contradicts`,
  `source-form-not-ancestor control source-verdict-contradicts`,
  `verdict-corpus-stale mutant ledger-corpus-stale` and
  `source-candidates-drift mutant ledger-empty-ids`. The section says why each group shares a control
  directory (a directory is priced at 0.31 hosted cpu-s and one overlay carries several findings with a
  distinct reason each), why `verdict-contradicts-partial` keeps its own gate name, why the empty-list
  guard shares the drift gate name, and why `verdict-corpus-stale` is a `mutant` row resolved to the
  in-step case.
- `.planning/REQUIREMENTS.md`: the `ORACLE-01` checkbox checked and the traceability row
  `| ORACLE-01 | Phase 21 | Complete |`. Nothing else in that file moved — measured `2 2` numstat, the
  two lines of the flip.
- `tools/check/controls/_good/tree/data/expected/important-gates.ids`: the `toy-source-corpus mutant
  ledger-corpus-stale ORACLE-01` line in a new commented section, and `| ORACLE-01 | Phase 21 |
  Complete |` in **both** toy requirement records.
- `docs/stic/source-ledger.md`: the K1 amendment appended as a new dated section; the paragraphs above
  it are not edited (`8 0` numstat).
- `.planning/PROJECT.md` and `.planning/ROADMAP.md`: D-65 and D-66 recorded, the Phase 21 decision rows
  mirrored, and the Phase 21 exit line corrected from "`ORACLE-01` stays `Pending`, no registry row was
  added" to the accepted flip.

**Measured, recomputed from the file that produces it:** `gates=133 lines=389`, eleven `ORACLE-01`
rows. The plan predicted exactly `gates=133 lines=389`; the file agrees, so no deviation is recorded.
The arithmetic is the ten new gate names on top of `gates=123` and the eleven rows on top of
`lines=378`, both re-derived by
`awk '/^#/ {next} NF==0 {next} {lines++; if (!($1 in g)) {g[$1]=1; n++}} END {...}'` over the registry
file and by the step's own pass line, which agree.

What also landed at `b557cc1` and stands unchanged:
- `tools/check/steps/important-gates.sh`: `data/expected/sources-selftests.ids` joined the mutant reader
  loop (the plan's step (1), unconditional), and the header's inventory list was extended to match. No
  token and no row added there, so the step printed `gates=123 lines=378` until the eleven rows landed at
  `40fa551` and it prints `gates=133 lines=389` after.
- `docs/stic/source-ledger.md`: a `## The form commit` section defining the form commit, stating that
  Phase 22's ancestry proof descends from it and not from the phase close, recording that a commit cannot
  name itself, and recording the W2 one-commit-freeze deviation.
- `data/expected/source-ledger-freeze.ids`: the header now carries `form-commit=cfc413157cb26e31166ae2d75deb5ec3e3a88d7c`.
- `.planning/PROJECT.md` and `.planning/ROADMAP.md` record the exit and the K1 sentence.

**The form commit:** `form-commit: cfc413157cb26e31166ae2d75deb5ec3e3a88d7c`, found with
`git log --diff-filter=A --format=%H -- docs/stic/source-forms.md`, exactly one commit, proved an
ancestor of HEAD with `git merge-base --is-ancestor`. The same sha is written in three places: this
summary, the pin file's header (`form-commit=<sha>`) and `docs/stic/source-ledger.md`
(`form-commit: <sha>`).

**Every candidate rights row predates the form commit:** all nine `data/rights/<slug>.json` rows were
introduced by exactly one commit and each is an ancestor of `cfc4131`. The probe is vacuous for this
phase in the sense that no page is opened here, and it was run and recorded anyway, because Phase 22
inherits a proof rather than an assertion.

## Every `<verify>` command and its result

26 commands and 26 `fails_when` clauses — the counts are equal.

### Task 1 (8 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh` on the real tree | rc=0; tail `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)` then `-- sources pass … sources-selftest=5/5` |
| 2 | `grep forms=10 ` and `corpus-no=6 ` | rc=0 |
| 3 | `sed … \| awk 'no lines'` | `no lines: 6`, rc=0 |
| 4 | `awk 'pin lines' … && … 'forms:'` | `pin lines: 6`, `forms: 10`, rc=0 |
| 5 | both digests and `ledger-freeze=3/3` | `h=2bd9d8b7a731cc5aabd188513c2c9ea02fe618e3c55ce9ecfb67ddab5e13c79e`, `l=0d98dd765aeee46575ba99d74d914b91ed2d90ae4e03aaa06fc2d6bc6a307ee1`, `three pins compared and both digests match`, rc=0 |
| 6 | `run-controls.sh` + the control's shape | `controls=410/410`, `refusal lines: 6 of 8`, `six corpus refusals, one partial refusal, one accepted near-miss`, rc=0 |
| 7 | `text.sh` | `-- text pass docs=66 claim-refs=27`, rc=0 |
| 8 | `sh` and `dash tools/gate.sh` | both rc=0, last lines byte-identical, `gate: PASS`, `controls=410/410` |

### Task 2 (7 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh` on the real tree | rc=0 |
| 2 | `stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1` and `sources-selftest=8/8` | rc=0 |
| 3 | reader inventory 4 rows, `handoffs.ids` 9 lines | `four reader rows, handoffs unmoved`, rc=0 |
| 4 | `run-controls.sh` + `_good/sources` | `controls=410/410`, `control ok   _good/sources` |
| 5 | `git diff HEAD --numstat` on the two appended pages | `3 0 docs/provenance.md`, `19 0 docs/stic/reference-notes.md`, `appends only` |
| 6 | `text.sh` | `-- text pass docs=67 claim-refs=27`, rc=0 |
| 7 | `sh` and `dash tools/gate.sh` | both rc=0, identical, `gate: PASS`, `handoffs=9` |

### Task 3 (11 commands, run at `b557cc1` and then at `40fa551`)

| # | Command (abbreviated) | Result at `b557cc1` | Result at `40fa551` |
|---|---|---|---|
| 1 | `sources.sh`, arm evidence | `classes-covered=5/6`, `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`, rc=0 | identical, rc=0 |
| 2 | `important-gates.sh` | `-- important-gates pass gates=123 lines=378`, rc=0 | `-- important-gates pass gates=133 lines=389`, rc=0 |
| 3 | `ORACLE-01 rows: 11` and `gates=133 lines=389` | fails by design on Branch B (`ORACLE-01 rows: 0`) | **passes**: `ORACLE-01 rows: 11`, `pass line literal ok` |
| 4 | requirement `Complete` and checkbox `[x]` | fails by design on Branch B (`Pending`, `- [ ]`) | **passes**: `ORACLE-01 Complete` |
| 5 | form commit is one commit, an ancestor, in both places | `form-commit: cfc4131… (n=1)`, rc=0 | identical, rc=0 |
| 6 | every candidate rights row predates the form commit | rc=0 | identical, rc=0 |
| 7 | Branch A gate (`classes-covered=6/6`, no uncovered line) | fails as stated by its own `fails_when` | **still fails, correctly**: the arm gate is about coverage, and coverage is `5/6`. Branch A was taken on D-66, not on this command — the plan's condition was stricter than its own frozen source, and the plan records that defect below. |
| 8 | Branch B gate | `Branch B (K1): uncovered class named, no registry row added, requirement still Pending`, rc=0 | **fails, correctly**: D-66 supersedes this arm's premise. |
| 9 | toy registry + both toy requirement records + `ledger-corpus-stale` | fails by design on Branch B | **passes**: `toy registry and both toy requirement records carry the new accepted requirement` |
| 10 | `run-controls.sh` + `_good/important-gates` | `controls=410/410`, `control ok   _good/important-gates` | `controls=410/410`, `control ok   _good/important-gates`, zero `-- FAIL ` lines |
| 11 | `sh` and `dash tools/gate.sh` + eight invariants | both rc=0, identical, `gate: PASS`, `invariants hold` | both rc=0, identical, `gate: PASS`, `invariants hold` |

Three of Task 3's eleven commands (#3, #4, #9) are Branch-A-only and the plan does not label them as
such, unlike #7 whose `fails_when` says it is expected to fail on Branch B. Recorded as a plan defect,
not a tree defect: on Branch B the correct behaviour is exactly what #3, #4 and #9 report as failure,
and on Branch A the correct behaviour is exactly what #7 and #8 report as failure. The two arms are
mutually exclusive by construction, so **some** command in this table always reports failure; the pair
(#7, #8) is what makes that visible rather than silent, and D-66 is what chose between them.

## Measured before and after, for every predicted count

Baseline is this plan's start commit `d2736aa` (as inherited from the orchestrator's state block); the
after column is measured at `40fa551`, the commit that landed the eleven rows and the flip.

| Token | Before | After | Predicted | Match |
|---|---|---|---|---|
| `controls` | 409/409 | 410/410 | 410/410 | yes |
| `gates` / `lines` | 123 / 378 | **133 / 389** | 133 / 389 (Branch A) | yes |
| `forms` | absent | **10** | 10 | yes |
| `corpus-no` | absent | **6** | 6 | yes |
| `stic-read-rows/-agree/-resolved` | absent | **4 / 3 / 1** | 4 / 3 / 1 | yes |
| `sources-selftest` | 5/5 | **8/8** | 8/8 | yes |
| `ledger-freeze` | 2/2 | **3/3** | 3/3 | yes |
| `verdict-contradicts-record` refusals | absent | 6 | 6 | yes |
| `verdict-contradicts-partial` refusals | absent | 1 | 1 | yes |
| `source-verdict-contradicts` `EXPECT` lines | absent | 8 | 8 | yes |
| `classes-covered` | 5/6 | 5/6 | `<n>/6` | yes |
| `docs` (gate) / `doc-files` | 65 / 64 | **67 / 66** | +1 / +1 | +2 / +2 measured |
| `claims` / `provisional` | 29 / 28 | 29 / 28 | 29 / 28 | yes |
| `sources` / `sources-candidates` / `admissible` | 17 / 9 / 2 | 17 / 9 / 2 | unmoved | yes |
| `rights` / `rights-joined` | 20 / 9 | 20 / 9 | unmoved | yes |
| `tracked` | 2935 | **2951** | measured at the end | — |
| `steps` / `faults` / `goldens` / `prefix-files` / `handoffs` | 38/38, 238/238, 29, 11, 9 | identical | unmoved | yes |
| `rights-pinned` / `rights-cleared` | 4/4, 1 | 4/4, 1 | unmoved | yes |

`docs`/`doc-files` moved by two rather than one: `docs/stic/source-forms.md` is the new page and
`docs=67` counts one more scanned file than the git-level `docs/**/*.md` count (64 → 65 measured with
`git ls-tree`), so the gate's two doc counters are not the same quantity. Recorded rather than rounded.

## Both `gate: PASS` lines, verbatim

Task 2's run (the last one whose tree is byte-identical to `9961c9a3`):

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2950 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2950 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2950 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Task 3's Branch A run (the tree at `40fa551`, after the eleven rows and the flip), `sh tools/gate.sh`
and `dash tools/gate.sh`, last lines byte-identical:

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2951 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2951 history-commits=1 gates=133 lines=389 input-rows=31 input-policies=11 input-profile-fields=31 files=2951 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

## Control totals

`controls=410/410` at every run of this plan that finished, measured four times (`/tmp/c2103.out`,
`/tmp/c2103t2.out`, `/tmp/c2103t3.out`, `/tmp/c2103c.out`). One intermediate run read `controls=405/410`:
that is deviation 8 below, the nine toy registries that needed the new toy line, and it was fixed rather
than accepted. One control directory was added (`source-verdict-contradicts`, 409 → 410) and three
existing controls needed a line each so the widened pin and the new instance would not fire on them:
`text-no-files` and `glossary-no-files` (which delete every `docs/**/*.md`, so they needed the new page
added to their `MAKE`) and `source-ledger-independence` (whose overlay re-took two pin lines and needed
the third), plus `sources-no-files` (whose `MAKE` deletes every `data/**/*.json`, so it needed
`data/stic/second-reader.json`). All four are consequences of this plan's own additions, not
pre-existing defects.

## Deviations from plan

**1. [Rule 2 — missing critical functionality] Four existing controls needed one line each.**
Found during Task 1 and Task 2 when the control runner reported `control-token-missing:
glossary-no-files`, `control-token-missing: text-no-files`, `control-forbidden-token:
source-ledger-independence` and `control-token-missing: sources-no-files`. Cause: three of them enumerate
every file of a kind they delete, and one re-takes the freeze pin. Fix: one `MAKE` line in each of the
first two and the fourth, one pin line in the third. Files: `tools/check/controls/text-no-files/MAKE`,
`tools/check/controls/glossary-no-files/MAKE`, `tools/check/controls/sources-no-files/MAKE`,
`tools/check/controls/source-ledger-independence/overlay/data/expected/source-ledger-freeze.ids`.
Commit `cfc4131` (the first three) and `9961c9a3` (the fourth).

**2. [Rule 3 — blocking issue] The in-step harness needed a `data/stic/` directory.**
The scratch tree the `sources` selftest builds had no `data/stic/`, so the new second-read instance
could not be written and `ledger-second-read-nonadmissible` failed for the wrong reason. Fix: one
`mkdir -p` target. File `tools/check/steps/sources.sh`. Commit `9961c9a3`.

**3. [W2 — recorded deviation, as the plan requires] The one-commit freeze is impossible.**
`21-CONTEXT.md` asks the candidate list, the classes, the forms, the rights rows and the second-read
registration to land in one commit. The frozen three-plan split makes that impossible (the rights rows
need the list, the forms need the rights rows), so the form commit is **defined** as Task 1's commit and
Phase 22 descends from it. Recorded in `docs/stic/source-ledger.md` under `## The form commit`.

**4. [W1 — recorded deviation] A commit cannot name itself.**
`data/expected/source-candidates.ids` carries `candidates=<n>` and not a sha; the form-commit sha is
written afterwards in three named places (this summary, the pin file's header, the ledger page).

**5. [the two-grammar verdict split — recorded deviation]**
The strict shape rules (at most 40 words, no quotation mark of either kind, one `SRC-` id, one page
number) are enforced on lines appended after the dated marker only. The ten committed verdict lines are
judged under the loose grammar they actually satisfy, and the committed block was **not** rewritten: its
bytes are identical to `d2736aa`.

**6. [observation, not fixed] Three of Task 3's eleven verify commands are Branch-A-only and unlabelled.**
See the Task 3 table. On Branch B they report failure for correct behaviour. The plan's #7 carries an
explicit `fails_when` saying it is expected to fail on the other arm; #3, #4 and #9 do not. Resolved in
practice by D-66, not by the plan: the two arms are mutually exclusive, so #7 and #8 are what make the
choice visible and #3, #4 and #9 are the commands that prove the chosen arm actually landed.

**7. [observation, not fixed] `21-02-SUMMARY.md` records `controls=408/408` in both of its gate lines,
while the orchestrator's inherited state block for `d2736aa` reads `controls=409/409`.** The two disagree
by one control. This plan did not reconcile them: it measured its own baseline-independent invariants and
left the older record as written, so the discrepancy is visible rather than silently corrected.

**8. [Rule 2 — the step's own header] Nine controls that overlay a whole-file toy registry needed the
`toy-source-corpus` line.** The plan's action (3) states "No control overlays the toy registry, so no
`DEVIATION` file is needed". That is false: nine control directories carry a whole-file
`overlay/data/expected/important-gates.ids`, and the step's own header prescribes the toy line for
"every control that overlays a whole-file toy registry". The first control run printed nine
`control-toy-drift` findings and five `control-forbidden-token` findings (`controls=405/410`). Fix: one
commented toy line appended to each of the nine overlays —
`important-gates-bad-req-phase5`, `-bad-req-phase6`, `-req-uncovered-phase5`, `-req-uncovered-phase6`,
`-req-uncovered-phase7`, `-uncovered-gate`, `-unknown-id`, `-unknown-id-phase5`, `-unknown-id-phase6`.
The two line-number `EXPECT`s (`line 19`, `line 24`) are unmoved because the append is at the end.
Measured after the fix: `controls=410/410`, zero `-- FAIL ` lines. `important-gates-complete-uncovered`
overlays only the requirement record and needed nothing, because the base milestones record still
accepts `ORACLE-01`.

**9. [Rule 1 — a wrong claim in the dispatch, not in the plan] The K1 amendment is not claim-word free.**
The dispatch states the amendment text "contains none of them". It contains `runs`, inside the compound
"re-runs `classes-covered`", which the tripwire matches as a word (`-w` treats the hyphen as a boundary). The
gate caught it: `-- FAIL text-claim-untagged: docs/stic/source-ledger.md:152`, `steps=37/38`. Fix: the
project's own `[nc]` waiver at the end of that sentence, which adds no word and removes none, so the
record stays verbatim in substance. Measured after: `-- text pass docs=67 claim-refs=27`, and the two
shells end on the same `gate: PASS`.

**10. [observation] The amendment introduces the page's first em dash, and it is kept.** The section
heading carries one, because the text is a record and the instruction was verbatim. `text.sh` sets
`LC_ALL=C` for collation only and enforces no ASCII rule (checked: no such branch in the step), and
non-ASCII already exists in the docs corpus (`docs/cp1610/reference-notes.md` 79 lines,
`docs/formats/ivsl-v1.md` 3, `docs/stic/timing-notes.md` 1). Recorded rather than silently normalised,
because normalising a record's typography is a quiet edit to a record.

**11. [recorded] `D-65` and `D-66` were mirrored into the ROADMAP decision table.** Both rows were
uncommitted in `.planning/PROJECT.md` when this close began, and `D-64` (the precedent) landed in both
files in one commit (`1e3e635`). The two rows are shortened restatements that point at the full rows, so
the mirror stays a mirror and one source of truth is kept.

## Known stubs

None. Every form carries `basis=unread` by design and that is the plan's stated intent, not a stub: a form
is a pre-registration and a form that claimed a basis would be a claim submitted before its evidence. The
second-read instance's four rows are real rows with committed dated record pages behind them.

## Threat flags

None new. The surface this plan adds is a checker limb and a schema instance over files that already
existed; no network endpoint, no auth path, no schema change at a trust boundary. The threat register's
T-21-12..T-21-17 dispositions are all covered by a committed stand-in or by an executable condition.

**T-21-16 (elevation of privilege — a requirement flipped while a class holds no candidate) resolved by
a recorded decision, not by an executable condition alone.** The plan's condition
(`classes-covered=6/6` with no uncovered line) did not hold, so under the plan's own text the flip was
barred and Branch B wrote nothing. D-66 re-read the condition against its frozen source and found the
plan stricter than the records: K1 binds the **claim**, so the milestone must not report an unbounded
negative, and `ORACLE-01`'s own clauses are each satisfied and each has a stand-in that fails for its
own stated reason. The flip therefore rests on four things that are all committed and all checkable — the
eleven rows and the flip in one commit, the step's two-directional derived accepted set, the recorded
decision with its reversal evidence, and the empty class still printed by name. What it does **not**
rest on is per-class coverage, and that is why the number is `5/6` in the record rather than a claim that
the search was exhaustive.

## Cost, the I5 line, and what this phase deliberately did not do

Three plans price `0.98 + 0.31 + 0.36 = 1.65` hosted cpu-s against Phase 21's frozen `1.425` line: 15.8
percent over, inside the 25 percent repricing trigger of `.planning/MILESTONE-CONTEXT.md` §5 (`1.78125`),
so the band imposes nothing and **no reprice is triggered by it**.

**I5 line, recomputed from `.planning/ci-runs.tsv` and written once:** the last five hosted runs' `cpu_s`
are `530, 368, 388, 369, 589`; sorted `368, 369, 388, 530, 589`; the median is **388 cpu-s**. Charged
against the 21 allowance: `1.65` priced against `1.425`, `+0.225` over. **Word: `reprice`** — the
**expected** word by `.planning/MILESTONE-CONTEXT.md` §5 and `ROADMAP.md` ("The phase expects `reprice` by
construction"), not a consequence of the band. The last four boundary movements of the hosted median were
`-142, +205, +5, -1` cpu-s, three of them larger than this phase's whole line.

**The Branch A commit moves no priced quantity.** It adds no control directory (the eleven rows resolve to
eight existing directories and two existing in-step cases), no step, no fault and no golden, so
`0.98 + 0.31 + 0.36 = 1.65` stands and the 15.8 percent figure is unchanged. The one thing it does add is
a second full gate run at the boundary; that is wall time, not the priced quantity, and it is not added to
the phase's line.

**Measured plan cost, same scale as the plan's own estimate:** `git diff d2736aa..40fa551 | wc -c` =
87330 characters over 1298 added and 33 deleted lines, so `chars/4` = **21832 tokens** against an
estimate of 88000. The estimate was a context budget and the actual is a diff measurement; the two scales
are not the same quantity and this is recorded rather than presented as a four-fold saving. The figure
excludes this summary file's own 28843 characters, so it is the same quantity the earlier `15891`
measured; including the summary the range is 116173 characters and 29043 tokens.

**What this phase deliberately did not do:** open a page, decide a field, mint a claim, or write a
`cleared` disposition. `claims=29 provisional=28` is the correct pair for this boundary.

## Commits

- `cfc4131` feat(21-03): freeze the extraction forms and judge a form against the verdict it names
- `9961c9a3` feat(21-03): register the second read inside the sources step and add three selftest cases
- `b557cc1` docs(21-03): define the form commit, read the fourth mutant inventory, and record exit B (K1)
- `40fa551` docs(21-03): register the phase's mechanisms and accept ORACLE-01 under the K1 amendment

## Self-Check: PASSED

Files verified present: `docs/stic/source-forms.md`, `data/expected/verdict-corpus.ids`,
`data/stic/second-reader.json`, `data/expected/stic-second-read-rows.ids`,
`tools/check/schema/second-reader-stic.txt`, `tools/check/kinds/second-reader-stic.cmake`,
`tools/check/controls/source-verdict-contradicts/{CHECK,EXPECT,FORBID}`.
Commits verified ancestors of HEAD: `cfc4131`, `9961c9a3`, `b557cc1`, `40fa551`.

The eleven rows and the flip were verified by re-reading the files that produce them, not by trusting the
summary: `awk` over `data/expected/important-gates.ids` prints `measured gates=133 lines=389` and
`ORACLE-01 rows: 11`, and that agrees with the step's own pass line
`-- important-gates pass gates=133 lines=389`; the traceability row is
`| ORACLE-01 | Phase 21 | Complete |` and the checkbox is `- [x] **ORACLE-01**`; the toy registry carries
`toy-source-corpus mutant ledger-corpus-stale ORACLE-01` and both toy requirement records carry the row;
the form commit is `cfc413157cb26e31166ae2d75deb5ec3e3a88d7c`, exactly one commit by
`--diff-filter=A`, an ancestor of HEAD, and named in both the pin file's header and the ledger page.

**Post-summary confirmation.** This file is committed in this plan's metadata commit after the gate was
re-run in both shells on the tree that contains it, so the final measurement is not a pre-summary one:
`sh` and `dash` rc=0, last lines byte-identical, `gate: PASS`, and the measured tokens are
`steps=38/38 controls=410/410 … faults=238/238 rights-pinned=4/4 goldens=29 gates=133 lines=389
rights-cleared=1 prefix-files=11 ledger-freeze=3/3 classes-covered=5/6 corpus-no=6 forms=10
stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 claims=29 provisional=28
handoffs=9`. The worktree is clean and no temp tree or scratch file is left behind.

## Post-review amendments (2026-11-28, appended — the paragraphs above are not edited)

The phase's code review (`REVIEW.md`, 2 high / 7 medium / 7 low) was answered by `gsd-code-fixer` in
three commits: `a259e99`, `77b8ac6`, `2794ad9`. Both HIGH findings and all seven MEDIUM findings are
closed; six LOW findings are deferred with a stated reason and one is accepted-and-stated. The full
per-finding record, its evidence and the recomputation table are in `21-REVIEW-FIX.md`.

**What moved, and why.** Two of the closed findings were "green while the record disagrees" holes, and
closing them changed the numbers this summary quotes above:

- `data/expected/source-candidates.ids` is a three-column copy of the record and only its first column
  was compared to anything (H-01). All three columns are now compared, under two new tokens, and a new
  `ledger-columns=<compared>/<ledger rows>` stat prints `9/9` so a vacuous comparison is visible.
- the extracted verdict block accepted two lines for one question key, and both readers of the block
  resolve a key to one value (H-02). A repeated key is now refused as `verdict-duplicate`.
- fourteen tokens the three limbs can emit had no committed stand-in (M-06). Each now has an in-step
  case on the inventory 21-01 paid for, and twenty `mutant` rows register them under `ORACLE-01`.

**Recomputed counts, from the file that produces each** (not quoted from the paragraphs above):

| Quantity | Before | After | Source of the number |
|---|---|---|---|
| `sources-selftests.ids` cases | 8 | **26** | `awk '!/^#/ && NF' … \| wc -l` |
| `gates` | 133 | **143** | `important-gates` pass line and `awk '!/^#/ && NF {print $1}' … \| sort -u \| wc -l` |
| `lines` | 389 | **409** | `important-gates` pass line and `awk '!/^#/ && NF' … \| wc -l` |
| `ORACLE-01` rows | 11 | **31** | `awk '!/^#/ && NF && $4=="ORACLE-01"' … \| wc -l` |
| `controls` | 410 | **410** (unchanged) | `ls -d tools/check/controls/*/ \| wc -l` = 411, minus `_good` |
| `sources-selftest` | 8/8 | **26/26** | `sources` pass line |
| `ledger-columns` | — (did not exist) | **9/9** | `sources` pass line |
| `ledger-freeze` | 3/3 | **3/3** (unchanged) | `sources` pass line, `FREEZE_REQUIRED` length 3 |
| freeze pin lines | 3 | **3** | `awk '!/^#/ && NF' data/expected/source-ledger-freeze.ids \| wc -l` |
| `admissible` | 2 | **2** (unchanged) | `sources` pass line, arithmetic over the record |

Unchanged, recomputed: `sources-candidates=9`, `ledger-ids=9/9`, `rights-joined=9`,
`classes-covered=5/6`, `ledger-vocab=7/7`, `corpus-no=6`, `forms=10`, `stic-read-rows=4`,
`stic-read-agree=3`, `stic-read-resolved=1`, `rights=20`, `rights-cleared=1`, `steps=38`,
`faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28`,
`rights-pinned=4/4`.

**Gate, both shells, on the tree these amendments are committed over (recorded verbatim):**

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2960 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2960 history-commits=1 gates=143 lines=409 input-rows=31 input-policies=11 input-profile-fields=31 files=2960 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

**Post-amendment confirmation.** The gate was re-run in both shells after this section's last content
change, on the tree that contains it, so the measurement is not a pre-record one: `sh tools/gate.sh`
rc 0 and `dash tools/gate.sh` rc 0, sequentially, zero `-- FAIL` lines in either log, and `diff` of the
two `gate: ` summary lines prints nothing, so both shells end on the same line. Only wall time moves
between runs (observed `gate-time total` 122–137 s across the runs of this pass, which is a measurement
of the host and not of the tree); every summary-line token — including `gates=143 lines=409` and
`sources-selftest=26/26` — was identical in all of them. Zero `-- FAIL` lines in either log.
`sh tools/check/run-controls.sh` printed `controls=410/410`. `tools/gate-linux.sh` was **not run**: this
pass changed no C, no build file and no preset, and it is recorded as a visible not-run line rather than
a pass.

**Cost.** The three commits add no control directory, no step, no fault and no golden, so the priced
`0.98 + 0.31 + 0.36 = 1.65` line is unchanged and no reprice is triggered. The fourteen new in-step
cases cost wall time inside the existing `sources` step and no hosted cpu-s of their own: measured on
this host, the step went from 1.91 s for 8 cases to 4.6 s for 26 (`/usr/bin/time -p`, two runs,
4.66 / 4.58 s), and the gate's own `step-time sources` line reads 7 s (`sh`) and 5 s (`dash`) against
2 s before. That is wall time inside a step the gate already runs, not a new priced quantity.

**Nothing was opened.** `admissibility` is untouched, so `admissible=2` stands; no candidate carries
`cleared`; no page text, image, scan, OCR dump or quotation was added to any tracked path. The two
catalog rows' `read_disposition` moved from `not-held` to `read-allowed-local-cache` because the record
already documented earlier-milestone reads of them (M-07), and their notes say so and say that this
phase opened no page.

**Open items carried forward:** `source-candidates-format` prints twice for one value (L-01, accepted
and stated); `sources-inner-pass-line` does not exist (L-03); five copies of the three-column reader
(L-04); the rights-row path is built from an unvalidated slug (L-05); `read-partial` and `read-decides`
are indistinguishable in the stored pair (L-06).
