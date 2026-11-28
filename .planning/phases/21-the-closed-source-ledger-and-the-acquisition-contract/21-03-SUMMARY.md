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
  - "Task 3 ran Branch B (K1): classes-covered=5/6 with trade-press-teardown uncovered, so ORACLE-01 stays Pending and no registry row landed"
  - "the form commit is defined as the commit that landed docs/stic/source-forms.md plus its pin line, and its sha is written afterwards in three named places (W1/W2)"
  - "the committed verdict block is judged under the loose grammar it satisfies; the strict shape rules bind only lines appended after the dated marker"
metrics:
  duration: "single session, three commits"
  completed: 2026-11-28
status: complete
actuals:
  tokens: 15891
  tasks: 3
  commits: 3
  plan_head_before: d2736aa
  plan_head_after: b557cc1
form-commit: cfc413157cb26e31166ae2d75deb5ec3e3a88d7c
---

# Phase 21 Plan 03: The frozen forms, the second read, and the closed list's exit Summary

Ten pre-registered extraction forms keyed by question key and pinned by their own digest, a form-to-verdict
join judged under the grammar the ten committed verdict lines actually satisfy with six `no` members
refused by name and the near-miss `partial` refused and accepted from one overlay, the second-read family
registered as a schema instance inside the existing `sources` step, and the phase's conditional close taken
on Branch B (K1) with `ORACLE-01` left `Pending`.

**Exit, in the one literal form that applies:** `exit B — the list is closed, nothing was decided`.
Printed numbers read from the ledger file and from the step: `sources-candidates=9 admissible=2`,
`classes-covered=5/6`.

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

## Task 3 — the conditional close, Branch B (K1) (commit `b557cc1`)

**Arm selection, read before anything was written.** The `sources` step prints
`classes-covered=5/6` and `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`.
The condition for Branch A (`classes-covered=6/6` **and** no uncovered line) does not hold, so **Branch B
(K1)** ran.

Under K1 nothing was written: `ORACLE-01` stays `Pending`, **no** row was added to
`data/expected/important-gates.ids` (measured `ORACLE-01 rows: 0`), no toy registry line and no toy
requirement row was added, no candidate row was fabricated, and the tree stays at `gates=123 lines=378`.

**K1, in the milestone's own words: the list was closed by construction; this is not a negative result.**
The class `trade-press-teardown` ends with `candidates=0 rights=0` after 21-01's bounded attempt. What
would unblock it is one document of that class whose identity can be established at a deciding tier: an
identity endpoint or archive that returns such a document, or an owner act that obtains one.

What did land:
- `tools/check/steps/important-gates.sh`: `data/expected/sources-selftests.ids` joined the mutant reader
  loop (the plan's step (1), unconditional), and the header's inventory list was extended to match. No
  token and no row added; the step still prints `gates=123 lines=378`.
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

### Task 3 (11 commands)

| # | Command (abbreviated) | Result |
|---|---|---|
| 1 | `sources.sh`, arm evidence | `classes-covered=5/6`, `-- source-classes-uncovered: trade-press-teardown (candidates=0 rights=0)`, rc=0 |
| 2 | `important-gates.sh` | `-- important-gates pass gates=123 lines=378`, rc=0 |
| 3 | `ORACLE-01 rows: 11` and `gates=133 lines=389` | **fails by design on Branch B** — measured `ORACLE-01 rows: 0`, `gates=123 lines=378`. Branch A's command. |
| 4 | requirement `Complete` and checkbox `[x]` | **fails by design on Branch B** — measured `\| ORACLE-01 \| Phase 21 \| Pending \|` and `- [ ]`. Branch A's command. |
| 5 | form commit is one commit, an ancestor, in both places | `form-commit: cfc413157cb26e31166ae2d75deb5ec3e3a88d7c (n=1)`, rc=0 |
| 6 | every candidate rights row predates the form commit | `every candidate rights row predates the form commit …`, rc=0 |
| 7 | Branch A gate (`classes-covered=6/6`, no uncovered line) | **fails as stated by its own `fails_when`** — this is the arm not taken |
| 8 | Branch B gate | `Branch B (K1): uncovered class named, no registry row added, requirement still Pending`, rc=0 |
| 9 | toy registry + both toy requirement records + `ledger-corpus-stale` | **fails by design on Branch B** — Branch B's action (4) forbids exactly these lines. Branch A's command. |
| 10 | `run-controls.sh` + `_good/important-gates` | `controls=410/410`, `control ok   _good/important-gates` |
| 11 | `sh` and `dash tools/gate.sh` + eight invariants | both rc=0, identical, `gate: PASS`, `invariants hold` |

Three of Task 3's eleven commands (#3, #4, #9) are Branch-A-only and the plan does not label them as
such, unlike #7 whose `fails_when` says it is expected to fail on Branch B. Recorded as a plan defect,
not a tree defect: on Branch B the correct behaviour is exactly what #3, #4 and #9 report as failure.

## Measured before and after, for every predicted count

Baseline is this plan's start commit `d2736aa` (as inherited from the orchestrator's state block); the
after column is measured at `b557cc1`.

| Token | Before | After | Predicted (Branch B) | Match |
|---|---|---|---|---|
| `controls` | 409/409 | 410/410 | 410/410 | yes |
| `gates` / `lines` | 123 / 378 | **123 / 378** | 123 / 378 | yes |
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
| `tracked` | 2935 | **2950** | measured at the end | — |
| `steps` / `faults` / `goldens` / `prefix-files` / `handoffs` | 38/38, 238/238, 29, 11, 9 | identical | unmoved | yes |

`docs`/`doc-files` moved by two rather than one: `docs/stic/source-forms.md` is the new page and
`docs=67` counts one more scanned file than the git-level `docs/**/*.md` count (64 → 65 measured with
`git ls-tree`), so the gate's two doc counters are not the same quantity. Recorded rather than rounded.

## Both `gate: PASS` lines, verbatim

Task 2's run (the last one whose tree is byte-identical to `9961c9a3`):

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2950 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2950 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2950 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

Task 3's run (the tree at `b557cc1`), `sh tools/gate.sh` and `dash tools/gate.sh`, last lines
byte-identical:

```
gate: PASS steps=38/38 controls=410/410 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=726 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 faults=238/238 tracked=2950 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=2950 history-commits=1 gates=123 lines=378 input-rows=31 input-policies=11 input-profile-fields=31 files=2950 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

## Control totals

`controls=410/410` at every run of this plan, measured three times (`/tmp/c2103.out`, `/tmp/c2103t2.out`,
`/tmp/c2103t3.out`). One control directory was added (`source-verdict-contradicts`, 409 → 410) and three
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
explicit `fails_when` saying it is expected to fail on the other arm; #3, #4 and #9 do not.

**7. [observation, not fixed] `21-02-SUMMARY.md` records `controls=408/408` in both of its gate lines,
while the orchestrator's inherited state block for `d2736aa` reads `controls=409/409`.** The two disagree
by one control. This plan did not reconcile them: it measured its own baseline-independent invariants and
left the older record as written, so the discrepancy is visible rather than silently corrected.

## Known stubs

None. Every form carries `basis=unread` by design and that is the plan's stated intent, not a stub: a form
is a pre-registration and a form that claimed a basis would be a claim submitted before its evidence. The
second-read instance's four rows are real rows with committed dated record pages behind them.

## Threat flags

None new. The surface this plan adds is a checker limb and a schema instance over files that already
existed; no network endpoint, no auth path, no schema change at a trust boundary. The threat register's
T-21-12..T-21-17 dispositions are all covered by a committed stand-in or by an executable condition, and
T-21-16's condition resolved to Branch B, which writes nothing.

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

**Measured plan cost, same scale as the plan's own estimate:** `git diff d2736aa..HEAD | wc -c` = 63564
characters over 827 added and 31 deleted lines, so `chars/4` = **15891 tokens** against an estimate of
88000. The estimate was a context budget and the actual is a diff measurement; the two scales are not the
same quantity and this is recorded rather than presented as a 5.5x saving.

**What this phase deliberately did not do:** open a page, decide a field, mint a claim, or write a
`cleared` disposition. `claims=29 provisional=28` is the correct pair for this boundary.

## Commits

- `cfc4131` feat(21-03): freeze the extraction forms and judge a form against the verdict it names
- `9961c9a3` feat(21-03): register the second read inside the sources step and add three selftest cases
- `b557cc1` docs(21-03): define the form commit, read the fourth mutant inventory, and record exit B (K1)

## Self-Check: PASSED

Files verified present: `docs/stic/source-forms.md`, `data/expected/verdict-corpus.ids`,
`data/stic/second-reader.json`, `data/expected/stic-second-read-rows.ids`,
`tools/check/schema/second-reader-stic.txt`, `tools/check/kinds/second-reader-stic.cmake`,
`tools/check/controls/source-verdict-contradicts/{CHECK,EXPECT,FORBID}`.
Commits verified ancestors of HEAD: `cfc4131`, `9961c9a3`, `b557cc1`.

**Post-summary confirmation.** This file was then committed in this plan's metadata commit and the gate
re-run in both shells on the tree that contains it, so the final measurement is not a pre-summary one:
`sh` and `dash`
rc=0, last lines byte-identical, `gate: PASS`, and the measured tokens are
`steps=38/38 controls=410/410 … faults=238/238 tracked=2951 rights-pinned=4/4 goldens=29 gates=123
lines=378 rights-cleared=1 prefix-files=11 ledger-freeze=3/3 classes-covered=5/6 corpus-no=6 forms=10
stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=8/8 claims=29 provisional=28
handoffs=9`. `tracked` moved 2950 → 2951 by exactly this one file, which is the only difference from the
Task 3 line quoted above, and the worktree is clean.
