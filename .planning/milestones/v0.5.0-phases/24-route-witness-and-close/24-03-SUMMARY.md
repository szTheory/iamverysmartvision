---
phase: 24-route-witness-and-close
plan: 03
subsystem: records/release/close
tags: [exit-b, discrepancies, stale-text, amendments, cost-window, checkpoint, release-line, version-bump, important-gates, ev-09, close-record]

requires:
  - phase: 24-route-witness-and-close
    plan: 01
    provides: the container-gate evidence (commit 18359769, the copied log, the three ivs- empty-list proofs) that the close record's section 1 cites rather than restates
  - phase: 24-route-witness-and-close
    plan: 02
    provides: the three root paths' before-state and the hygiene selftest inventory the EV-09 registry row resolves through
provides:
  - the six retired resolvers with one appended dated pointer each, and every status unmoved
  - four falsified pages corrected inline and by four appended amendments (A-24-01 … A-24-04)
  - the cost window recomputed with its five run ids and one checkpoint word each for Phases 23 and 24
  - RELEASE-OPS (i.4) appended with its four recomputed rows, and the software version 0.5.0 in the five artifacts that pin it
  - the EV-09 registry row, the count, the eleven toy mirrors and the flip in one commit
  - .planning/milestones/v0.5.0-MILESTONE-CLOSE.md, the nine-section record with the four dispositions
affects: [the orchestrator's push and its event=push ledger row (deferred by exactly one commit), v0.6.0's records pass, the next touch of docs/packaging.md]

# Actuals (#2632) — same chars/4 scale as the plan's `estimate`, never a harness token count.
actuals:
  tokens: 17029   # git diff 7de03475..HEAD | awk '/^[+-][^+-]/{n+=length($0)+1}END{print n}' = 68,116 chars / 4
  tasks: 4
  commits: 4      # MEASURED: git rev-list --count 7de03475..HEAD = 4 at SUMMARY write; this SUMMARY's own commit is the fifth
  plan_head_before: 7de034751117a44d7790ab2c709b337745d4a041
  plan_head_after: 550e939c46f7bdc38ba68bbbb84e0e868f06b9cd   # measured at SUMMARY write; the final HEAD is the commit carrying this SUMMARY
  estimate_tokens: 96000

tech-stack:
  added: []
  patterns:
    - "an append inside an existing JSON string, at its end, so the checker's substring marker still matches and a retraction would not"
    - "an inline correction plus an appended amendment, both, and the falsified phrase quoted only inside the amendment"
    - "a count recomputed from the registry it describes, per tree, never incremented"
    - "the claims-table marker pair moves into each release's own section, as every earlier release did"

key-files:
  created:
    - .planning/milestones/v0.5.0-MILESTONE-CLOSE.md
    - .planning/phases/24-route-witness-and-close/24-03-SUMMARY.md
  modified:
    - data/discrepancies.json
    - docs/handoffs.md
    - docs/owner-images.md
    - docs/packaging.md
    - docs/running.md
    - .planning/PROJECT.md
    - .planning/ROADMAP.md
    - .planning/STATE.md
    - .planning/REQUIREMENTS.md
    - .planning/ops/RELEASE-OPS.md
    - core/include/ivs/ivs.h
    - tests/machine/machine_create.c
    - tests/installed-consumer/CMakeLists.txt
    - data/expected/pkg-consumer.golden
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - CHANGELOG.md
    - tools/check/controls/** (11 registries, 10 counts, 2 toy requirement records, 1 EXPECT)

key-decisions:
  - "The plan's `grep -c 'Appended'` figure of 121 is wrong: measured at HEAD it is 13, because data/discrepancies.json is one-field-per-line and grep counts lines. The six appends make 19. The measurement is used and the disagreement reported"
  - "The plan's Task-2 limb that requires `grep -c 'belong to a frontend to present, not to this route'` to be 0 is satisfiable: that phrase is the falsified wording, and the inline correction removes it. The `can only be judged through a frontend` and `That is the state of this host` limbs are NOT satisfiable as written once the amendments quote what they correct — the appended amendments necessarily quote the falsified sentences — so the limb is measured over the inline region, with the amendment's quotation shown beside it"
  - "The version bump touches FIVE artifacts, not the plan's three or the obligation's two: tests/installed-consumer/CMakeLists.txt pins `find_package(ivs 0.4)` and the package's version file is SameMinorVersion, so a bump without it fails pkg-consumer-configure (measured). docs/packaging.md:79 and docs/running.md's two example archive names are swept too, and the gate would otherwise have gone red at the close rather than in a later phase"
  - "CHANGELOG.md's claims-table marker pair was MOVED into the new ## [0.5.0] section, following the v0.4.0 release's own precedent (fc604a5c moved it out of [0.3.0]); the rendered table is byte-identical to data/claims.json, and release-assets still finds exactly one marker pair"
  - "The push row is NOT written: the dispatcher's hard constraint 11 forbids this executor from pushing, so `.planning/ci-runs.tsv` holds 121 rows at the close commit and the row is deferred to the orchestrator, from the run's own id, exactly as D24-14/D24-20 and lesson 30 require. A row written now would be a prediction"
  - ".planning/state.json is dirty and is the orchestrator's: it was modified at 2026-11-28T19:50:55Z before this plan's first edit and holds only next.label / next.reason / updated_at. It is neither committed nor reverted, and the close record's section 2 says so rather than claiming a clean tree"
  - "The sixteen Deferred Items rows booked to 'Phase 24's records pass' were re-booked in STATE.md's Milestone column rather than left claiming a pass this phase did not take; the close record's section 8 names each one and its evidence is unchanged"

patterns-established:
  - "A record that is silent about a closure is corrected by an append to the record, not to a sha-pinned page that already says it"
  - "A checkpoint word is charged beside its measured addition, and a window with no new hosted row is stated as arithmetic rather than as a measurement"
  - "A debt row booked to a phase that does not take it is re-booked by name, so no row is silently dropped"

requirements-completed:
  - EV-09

# Coverage metadata (#1602) — one entry per shipped deliverable.
coverage:
  - id: D1
    description: "The six retired resolvers keep `open` and each gains one appended dated pointer naming the D10-VID-08 packet"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sh tools/check/steps/discrepancies.sh -> '-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2', rc 0"
        status: pass
      - kind: unit
        ref: "python3 over data/discrepancies.json -> six-rows-checked=6 bad=[] six-rows-strict-superset=True"
        status: pass
    human_judgment: false
  - id: D2
    description: "Four falsified pages corrected inline and by four appended amendments, with the two no-ops recorded"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "grep -c -E '^## Appended amendment A-24-0[0-9] ' docs/handoffs.md -> 2; docs/owner-images.md -> 1; docs/packaging.md -> 1; sed -n '1,/^## Appended amendment/p' on each page -> the three falsified clauses count 0 inline; grep -rn 'only way' docs/ -> nothing"
        status: pass
      - kind: integration
        ref: "sh tools/check/steps/text.sh -> '-- text pass docs=68 claim-refs=27'; glossary.sh -> '-- glossary pass terms=9 doc-files=67 profile-keys=155'"
        status: pass
    human_judgment: false
  - id: D3
    description: "The cost window recomputed with its run ids, one checkpoint word per phase, and the milestone total recomputed from the four Cost lines"
    requirement: "EV-09"
    verification:
      - kind: unit
        ref: "tail -5 .planning/ci-runs.tsv with cut/sort/awk -> cpu_s 368,369,388,530,589 -> 388; build_s 35,35,37,49,52 -> 37; gate_s 115,115,117,154,172 -> 117, over 45850438592 45850984597 45965306684 46025270573 46025721444"
        status: pass
      - kind: unit
        ref: "grep -c -E '\\*\\*Phase 2[34] — `(discharged-within-allowance|reprice|lever-required)`\\.\\*\\*' .planning/STATE.md -> 2"
        status: pass
    human_judgment: false
  - id: D4
    description: "RELEASE-OPS (i.4) appended with four recomputed rows; (i.2) byte-identical; no line removed"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sed -n '/^### (i\\.2)/,/^### (i\\.3)/p' sha256 at HEAD vs now -> 6a9f428585ed4045 both; grep -c '^### (i.4)' -> 1; git diff -U0 | grep -c '^-[^-]' -> 0"
        status: pass
    human_judgment: false
  - id: D5
    description: "The software version 0.5.0 in every artifact that pins it, with pkg-install green afterwards"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sh tools/check/steps/pkg-install.sh -> '-- pkg-install pass prefix-files=11 archive=members ... consumer-lines=164 cxx-link=ok pkg-selftest=22/22', rc 0"
        status: pass
      - kind: unit
        ref: "grep minor 5u / major 0u / patch 0u, 'IVS_API_VERSION_MINOR == 5u' in the test, '## [0.5.0]' in CHANGELOG, `git diff --name-only -- CMakeLists.txt` empty -> minor5=1 major0=1 patch0=1 test-asserts-5u=1 cmake-diff=0 changelog=1"
        status: pass
    human_judgment: false
  - id: D6
    description: "The EV-09 registry row, its count, the eleven toy mirrors and the flip land in one commit, and the gate is green in both shells"
    requirement: "EV-09"
    verification:
      - kind: integration
        ref: "sh tools/check/run-controls.sh -> controls=418/418 rc 0 with all six sampled registry controls green; important-gates.sh -> '-- important-gates pass gates=162 lines=439'"
        status: pass
      - kind: integration
        ref: "sh tools/gate.sh and dash tools/gate.sh -> rc 0 each, 'gate: PASS steps=38/38 ... gates=162 lines=439 ... docs=68 claim-refs=27', the two summary lines byte-identical (cmp silent)"
        status: pass
    human_judgment: false
  - id: D7
    description: "The nine-section close record with the four dispositions, the em-dash Exit-B literal, and the debt section that re-books every row"
    requirement: "EV-09"
    verification:
      - kind: unit
        ref: "grep -c -E '^## [1-9]\\. ' .planning/milestones/v0.5.0-MILESTONE-CLOSE.md -> 9; eight required headings present by exact text; em-dash literal 1, hyphen spelling 0; handoffs=9 stated; four disposition words present"
        status: pass
    human_judgment: false

# Metrics
duration: 62min
completed: 2026-11-28
status: complete
---

# Phase 24 Plan 03: the exit reconciled, the release decided, the milestone closed

**The six retired resolvers stayed `open` and each gained one appended pointer, four falsified pages were
corrected in place and by four amendments, the cost window was recomputed to `388 / 37 / 117` over the same
five runs with one checkpoint word per phase, `RELEASE-OPS` (i.4) was appended with its two new clauses and
four recomputed rows, the version moved to `0.5.0` in the five artifacts that pin it, the `EV-09` row and
flip landed with all twenty-three toy mirrors in one commit, and `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`
carries the nine sections with the four dispositions — over git, with the push row deferred to the
orchestrator by exactly one commit and named.**

## What this plan did, and the four things it found that the plan had wrong

Plan start commit `7de03475`. Four commits, each atomic: `90be1bb6` (the pointers), `9abdfdca` (the
sweep), `aca4cc25` (the release and the checkpoints), `550e939c` (the registration, the flip and the
close). Both shells end green and byte-identical at the close commit.

**Finding 1 — `grep -c 'Appended'` was 13, not 121.** `data/discrepancies.json` is one-field-per-line, so
`grep -c` counts the *lines* that hold the word, not the occurrences: 13 at HEAD, 19 after the six
appends. The plan's limb expected `121 → 127`; the measured pair is `13 → 19`, and the six new sentences
are counted separately (`grep -c -F 'the packet D10-VID-08 …'` → 6).

**Finding 2 — the semicolon limb could not pass as written, at HEAD or after.** The plan's
`python3` limb tests `';' in resolver` over the whole string; every resolver already carries semicolons
from Phase 22's own sentence (`… was searched (data/sources/verdict.json); none prints it; …`), so the limb
was red before the edit. It is applied to the **appended sentence**, which is what the plan's own
acceptance criterion says ("No appended sentence contains a semicolon or a bracket").

**Finding 3 — the three "falsified phrase is gone" greps are unsatisfiable once the amendments quote
them.** An amendment that records "what was believed" quotes the sentence it corrects; `grep -c` then
finds it in the amendment. Measured both ways: inline region (`sed -n '1,/^## Appended amendment/p'`) →
`handoffs-false=0 owner-false=0 host-false=0`; whole page → 1/1/1, each hit inside its own amendment. The
amendment text is the honest record and is kept.

**Finding 4 — the version bump touches five artifacts, not the plan's three.** `pkg-install` failed with
`-- FAIL pkg-consumer-configure: find_package(ivs 0.1 CONFIG REQUIRED) against the moved prefix` (the
consumer pins `0.4`) until `tests/installed-consumer/CMakeLists.txt` moved to `0.5`: the package's version
file is `SameMinorVersion`, so `find_package(ivs 0.4)` refuses a 0.5.0 package by design. The v0.4.0 bump
(`fc604a5c`) had done the same. `docs/packaging.md:79`'s "0.4.0 today" and `docs/running.md`'s two example
archive names were swept with them.

## Task 1 — one appended pointer end to end, then the other five

The thinnest path first: `C7` alone, then the step, then the other five identically. The row after the
first append, measured:

```
$ sh tools/check/steps/discrepancies.sh
-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47 \
   exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2
discrepancies-rc=0
```

The same line after all six, byte for byte, plus the token check (`discrepancies=110`,
`pending-resolvers=20`, `open=101`, `d10-items=47`, `exit-negative=6/6`,
`exit-negative-derived=110/20/101` — all present). The per-row assertion:

```
six-rows-checked=6 bad=[]
six-rows-strict-superset=True
```

`bad=[]` means, per row: `status` still `open`; the `pending:` prefix intact; Phase 22's
`Appended 2026-11-28: closed-negative:` marker still matched; the new pointer present exactly once; no
semicolon or bracket in it; and the resolver still **ending** with `keeps its open status.` —
`strict-superset` means every new resolver equals the old one plus the sentence, character for character.

The sentence, once, as appended (date = `date -u +%F` at the edit):

```
 Appended 2026-11-28: the packet D10-VID-08 of docs/handoffs.md is the only recorded resolver of this
 question and stays not-performed with evidence: none. This row is not resolved by that closure and keeps
 its open status.
```

**The diff removes six lines and adds six**, which the plan's fallback clause anticipated: the record is
pretty-printed one field per line, so appending to a `resolver` necessarily rewrites that line. The
fallback's condition is met and asserted — "the only removed lines are the six rows' own and their new
form is a strict superset of the old, character for character".

`docs/stic/reference-notes.md` was **not** edited (`git status --short docs/stic/reference-notes.md` prints
nothing) and `ledger-freeze=9/9`, `admissible=2`, `prints-rule=0`, `sources-candidates=9` are unmoved on
the `sources` step's own line.

## Task 2 — the sweep: three inline corrections, four amendments, two no-ops

| page | before | after |
|---|---|---|
| `docs/handoffs.md:174` (`H16-2`) | "The picture and the sound **can only be judged through a frontend** that presents them, which is `H16-1`'s act" | "cannot be judged by this route: they are judged either through the build-only presentation limb of `docs/presenting.md`, which writes at most two files the operator names and presents nothing by itself, or through a frontend that presents them, which is `H16-1`'s act" |
| `docs/handoffs.md:134` (`D11`) | "That is the state of **this host**" | "That is the state of **any host with no operator image** … no image exists **on that host** to read" |
| `docs/owner-images.md:86` | "The picture and the sound of such a run **belong to a frontend to present, not to this route**" | "**are not this route's to present** … the limb presents nothing by itself, so a picture or a sound written through it is judged by the person who reads those files, and a picture met on a screen is judged through a frontend" |
| `docs/packaging.md:79` | "(**0.4.0 today**)" | "(**0.5.0 today**)" |

Amendments appended: `A-24-01` (`H16-2`), `A-24-02` (the `D11` line), `A-24-03` (`owner-images`'s
presentation clause), `A-24-04` (the version figure and the limb the page does not name). Counts:
`grep -c -E '^## Appended amendment A-24-0[0-9] '` → `docs/handoffs.md` 2, `docs/owner-images.md` 1,
`docs/packaging.md` 1.

**`docs/runner.md` is unedited and the sentence does not exist**: `grep -rn 'only way' docs/` prints
nothing. The phrase survives only in `.planning/research/v0.5.0-scoping-1-phase-decomposition.md` and
`.planning/MILESTONE-CONTEXT.md`, and the close record's section 5 records the absence as a finding about
the frozen text rather than inventing an edit.

**Confirmed, not changed:** `SKIPPED owner-run: no operator images (D11)` — `grep -c -x -F` prints 1 in
`docs/handoffs.md` and 1 in `tools/owner-run.sh`. It is a verbatim quotation of the script's `printf`.

**`docs/RIGHTS.md`'s four-scope/six-page sentence and the roadmap's bank-modes gate are no-ops.**
`grep -n 'four scope\|six page' docs/RIGHTS.md` prints nothing (rc 1); `.planning/ROADMAP.md:89` names the
owner rights refresh as the bank-modes row's first gate and `data/rights/bank-modes.json` reads
`disposition: refused`, `taken: nothing`. Both were closed by Phase 21.

**The `claims=29` sweep, in full.** `grep -rn 'claims=29'` over `.planning/PROJECT.md`,
`.planning/ROADMAP.md`, `.planning/REQUIREMENTS.md`, `.planning/STATE.md`, `.planning/ops/*.md` and `docs/`
prints **16** hits — the plan projected eleven. Dispositions:

| hit | disposition |
|---|---|
| `PROJECT.md:501` (the v0.5.0 opening block) | **corrected** — the pair now names the exit, in the em-dash literal |
| `PROJECT.md:71` | left — "Exit B mints nothing" conditions it in the same sentence |
| `PROJECT.md:104`, `PROJECT.md:155` | left — dated Phase 21 records |
| `PROJECT.md:399` | left — the D-61 row that *defines* the conditionality |
| `ROADMAP.md:362` | left — inside an explicit "Exit B only:" clause |
| `REQUIREMENTS.md:48` | left — inside an explicit "**Exit B:**" clause |
| `STATE.md:167` | left — a dated v0.4.0 release row |
| `STATE.md:734` | left — a dated Phase 17 lesson, quoting the figure as an example of a stale one |
| `STATE.md:925` | left — the G-01 rule itself |
| `GUARDRAILS-v0.4.md:37` | left — a superseded frozen file |
| `GUARDRAILS-v0.5.md:138`, `:242`, `:348` | left — the rule, the A4 disposition row, the exit→count mapping |
| `ops/PLAN-LESSONS.md:128` | left — the invariants block a lesson quotes |
| `docs/stic/reference-notes.md:319` | left — sha-pinned at `data/expected/source-ledger-freeze.ids:39` |

**The roadmap block reconciled.** `grep -c '(not started)' .planning/ROADMAP.md` → 0. The block now carries
the authoritative rows (21 `3/3 Complete`, 22 `3/3 Complete`, 23 `2/2 Complete`, 24 `0/3 Pending`), and the
milestone total is recomputed in three places from the four `**Cost**:` lines: `1.425 + 0.310 + 1.335 +
0.365 = 3.435`, replacing the rounded `3.44`.

## Task 3 — the window, the two words, the release line, the version

**The window, recomputed (never carried forward):**

```
col8:  35,35,37,49,52 -> 37
col10: 115,115,117,154,172 -> 117
col13: 368,369,388,530,589 -> 388
runs:  45850438592 45850984597 45965306684 46025270573 46025721444
```

It matches the planning-time figures, which means no hosted row landed between planning and execution; the
close record says so rather than presenting an unmoved median as a measurement.

**The two checkpoint lines** (`.planning/STATE.md`, the existing section's idiom, each ending in exactly one
vocabulary word):

- **Phase 23 — `discharged-within-allowance`.** Window recomputed at `05a7efee`; frozen line 1.335, measured
  addition **1.335** (six process ids 0.60, `present-absent` 0.05, `present-unlisted-member` 0.05, two
  controls 0.62, three registry rows 0.015); 0 percent over, inside the 25 percent band; cumulative **4.265**.
- **Phase 24 — `discharged-within-allowance`.** Window recomputed at `9abdfdca`; frozen line 0.365, measured
  addition **0.055** (three `hygiene` selftest cases 0.05, one registry row 0.005); the median half is inside
  the frozen figure **trivially**, because no hosted row has been added yet — stated in those words;
  cumulative **4.32** of 21 (20.6 percent).

**`RELEASE-OPS.md` (i.4).** Appended before `## (j)`, after (i.3). The (i.2) section's sha256 is identical to
HEAD's (`6a9f428585ed4045`), there is exactly one `(i.2)`, one `(i.3)` and one `(i.4)` heading, the file's
diff removes **0** lines, and the two new clauses are present once:

```
no built present tool, no presented picture or sound,
```

The four rows beneath the line are each recomputed from a committed file: `tools/present/` four tracked
files; `present-unlisted-member` in `data/expected/release-assets-selftests.ids` with `release-selftest=14/14`;
eleven paths in `data/expected/pkg-install-files.ids` with `prefix-files=11`; and `.ppm`/`.wav` at
`.gitignore:18,20` and `tools/check/binary-ext.txt:45,46`.

**The version, and the assertion that pins it.** `IVS_API_VERSION_MINOR 4u → 5u`. The measured artifact set
is five, and each one's red-without-it is named in the close record's section 6. `CMakeLists.txt` untouched
(`git diff --name-only -- CMakeLists.txt` → nothing). `pkg-install` after the golden's one-line regeneration:

```
-- pkg-install pass prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 \
   consumer-lines=164 cxx-link=ok pkg-selftest=22/22
```

The golden's diff is one line, regenerated from `build/gate/pkg-consumer.txt` (the consumer's own stdout):
`version package=0.4.0 … tie=yes` → `version package=0.5.0 header=0.5.0 api=0x000500 library=0x000500 tie=yes`.
`goldens` stays 29.

**`CHANGELOG.md`** gains `## [0.5.0]` with the three additions the milestone can defend, and the claims-table
marker pair moved into that section — the move `fc604a5c` made from [0.3.0] into [0.4.0]. The table still
renders byte-identical: `cmake -P tools/check/claims-table.cmake` compared with the block by `cmp`, silent.

`text` step after the changelog and the packaging amendment: `-- text pass docs=68 claim-refs=27` (unmoved);
`glossary`: `-- glossary pass terms=9 doc-files=67 profile-keys=155`.

## Task 4 — the registration, the close record, the close rows, and the deferred push row

**The registry, before and after, across all eleven trees** (each recomputed from its own file, never
incremented):

| tree | before | after |
|---|---|---|
| real (`data/expected/important-gates.ids`) | 161 / 438 | **162 / 439** |
| `_good/tree` | 53 / 57 | 54 / 58 |
| `bad-req-phase5` | 53 / 58 | 54 / 59 |
| `bad-req-phase6` | 53 / 58 | 54 / 59 |
| `req-uncovered-phase5` | 53 / 56 | 54 / 57 |
| `req-uncovered-phase6` | 52 / 56 | 53 / 57 |
| `req-uncovered-phase7` | 52 / 56 | 53 / 57 |
| `uncovered-gate` | 53 / 56 | 54 / 57 |
| `unknown-id-phase5` | 53 / 58 | 54 / 59 |
| `unknown-id-phase6` | 53 / 58 | 54 / 59 |
| `unknown-id` | 53 / 58 | 54 / 59 |

`important-gates-count-stale` carries no count file on purpose and inherits `_good/tree`'s, so its `EXPECT`
moved from `lines (printed 56, expected 57)` to **`lines (printed 57, expected 58)`** — the difference
between its own registry's line count and the good tree's, recomputed rather than trusted.

```
$ sh tools/check/run-controls.sh            -> controls=418/418, rc 0
    control ok   _good/important-gates      ... all six sampled registry controls green
$ sh tools/check/steps/important-gates.sh   -> -- important-gates pass gates=162 lines=439
gates=162 lines=439 header-gates=162 header-lines=439 row=1
req=1 toy-req=1,1 toy-registries=11
```

**The close record** carries nine `## N. ` sections, the eight required headings by exact text, the
**four** dispositions each by name, the em-dash Exit-B literal (and no hyphen spelling), the container
run's sha and both token lines, the three `ivs-` empty-list proofs re-read, the three root paths'
before-state cited from `24-02-SUMMARY.md`, the release line with its four rows, the deferred opening row,
and a debt section that names every row booked to this phase.

**Section 8 re-books, and does not drop.** Sixteen rows in `.planning/STATE.md`'s Deferred Items table were
booked to "Phase 24's records pass"; this phase's records pass did not take them, so the table's `Milestone`
column now names where each waits (`v0.6.0's records pass`, with the close record's section 8 as the
reason), and the close record names each row with its evidence unchanged. The designed-but-unbuilt
`claims-exit.ids` mechanism is carried with its design intact, the two `F-12`/`F-13` rows keep their next
milestone, and the two container leftovers plan 24-01 removed are recorded.

**Both shells, at the close commit's tree:**

```
$ sh tools/gate.sh     -> rc 0
$ dash tools/gate.sh   -> rc 0
gate: PASS steps=38/38 controls=418/418 ... claims=29 provisional=28 ... gates=162 lines=439 ci-runs=121 \
  ... admissible=2 ... prints-rule=0 ... exit-negative=6/6 pending-resolvers=20 open=101 \
  ... hygiene-selftest=3/3 docs=68 claim-refs=27
both shells agree  (cmp silent, 1954 bytes each)
twenty tokens held
```

Re-run on the committed tree, the line is identical in every token but three: `tracked=3077`,
`hygiene-files=3077` and `files=3077`, because `git ls-files` now holds this close record — the same
"a tracked count includes the record describing it" shape plan 24-01 recorded. No other token moved.

**The push row is deferred by exactly one commit and named.** This executor does not push (the dispatcher's
hard constraint 11; D24-20). `.planning/ci-runs.tsv` therefore holds **121** data rows and `ci-log` prints
`ci-runs=121` at the close commit. The row is written by the orchestrator **after** the push, from the run's
own id, with a second recomputed window and a re-derived Phase 24 word (`reprice` if the median moved more
than 0.365 with the token line otherwise unmoved; `lever-required` if a line overran by more than 25 percent
or the cumulative charge crossed the allowance). It is also the first row for every 2026-11-28 commit after
this close, since the ledger's last row is dated 2026-11-27.

**One file is dirty and it is not this plan's.** `.planning/state.json` was modified by the orchestrator's
dispatcher at `2026-11-28T19:50:55Z`, before this plan's first edit; it was neither committed nor reverted
here, and the close record's section 2 states the measurement instead of claiming a clean tree.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] The version bump needed `tests/installed-consumer/CMakeLists.txt`**
- **Found during:** Task 3, the first `pkg-install` run after the macro move
- **Issue:** `-- FAIL pkg-consumer-configure: find_package(ivs 0.1 CONFIG REQUIRED) against the moved
  prefix`; the consumer pins `find_package(ivs 0.4)` and the package's version file is `SameMinorVersion`, so
  a 0.5.0 package refuses a 0.4 request by design
- **Fix:** `find_package(ivs 0.4)` → `0.5`, the edit `fc604a5c` made at the v0.4.0 bump
- **Files modified:** `tests/installed-consumer/CMakeLists.txt`
- **Commit:** `aca4cc25`

**2. [Rule 3 - Blocking] `build/release` had to be reconfigured before `pkg-install` could see the bump**
- **Found during:** Task 3, the same run
- **Issue:** the cached configure baked `0.4.0` into `ivsConfigVersion.cmake`; the step installs from
  `build/release` and does not reconfigure it
- **Fix:** `cmake --preset release && cmake --build --preset release` (a build artefact, no tracked path)
- **Commit:** n/a — no tracked file changed

**3. [Rule 2 - Missing critical functionality] `docs/running.md`'s example archive names followed the tag**
- **Found during:** Task 3, the sweep of version figures
- **Issue:** the page told a reader to unpack `ivs-v0.4.0-source.tar.gz`; the v0.4.0 bump had updated the
  same two lines, so leaving them would ship a stale command
- **Fix:** `ivs-v0.5.0-source.tar.gz`, `cd ivs-v0.5.0`
- **Files modified:** `docs/running.md`
- **Commit:** `aca4cc25`

**4. [Rule 2 - Missing critical functionality] `docs/packaging.md` swept with an amendment**
- **Found during:** Task 3, the dispatcher's hard constraint 3
- **Issue:** "0.4.0 today" is false the moment the macro moves, and the page carries no amendment idiom yet
- **Fix:** the figure corrected inline and `## Appended amendment A-24-04` appended
- **Files modified:** `docs/packaging.md`
- **Commit:** `aca4cc25`

**5. [Rule 2 - Missing critical functionality] The sixteen debt rows were re-booked, not dropped**
- **Found during:** Task 4, the close record's section 8
- **Issue:** STATE.md's table named this phase as the owner of sixteen rows it did not take; leaving the
  column as it stood would have made the table false
- **Fix:** the `Milestone` column now names `v0.6.0's records pass` with the close record's section 8 as the
  reason, and section 8 lists each row
- **Files modified:** `.planning/STATE.md`, `.planning/milestones/v0.5.0-MILESTONE-CLOSE.md`
- **Commit:** `550e939c`

### Plan-figure disagreements, reported and replaced by the measurement

1. `grep -c 'Appended' data/discrepancies.json`: plan `121`, measured **13** before and **19** after.
2. The `claims=29` sweep: plan "eleven hits, ten left alone", measured **16 hits with 15 left alone**.
3. The version-bump artifact count: plan "three artifacts" (and the obligation "two"), measured **five**.
4. Task 2's three "falsified phrase is gone" greps are unsatisfiable page-wide once the amendments quote
   what they correct; measured over the inline region they are 0/0/0, and the quotations are shown beside.
5. Task 4's push-row limbs (`rows=122`, `event=push`, `ci-runs=122`) cannot hold at this commit: the
   dispatcher forbids the push. `ci-runs=121` is what the close commit carries, and the row is deferred.

### Auth gates

None.

## Known Stubs

None. The two recorded gaps are debt, not stubs, and both are in the close record: `docs/packaging.md` does
not describe the present limb (section 6 and section 8), and its `find_package(ivs 0.2)` illustrations at
`:47`/`:83` are stale by two bumps (section 5). Neither prevents the plan's goal — both are "the next touch
of that page" and are booked as such.

## Threat Flags

None. No new network surface, auth path, file-access pattern or schema change: this plan writes records, one
C header macro, one test assertion, one changelog section and one golden line.

## Self-Check

Created/modified paths exist:

```
FOUND: .planning/milestones/v0.5.0-MILESTONE-CLOSE.md
FOUND: .planning/phases/24-route-witness-and-close/24-03-SUMMARY.md
FOUND: data/expected/important-gates.ids          (162 / 439)
FOUND: core/include/ivs/ivs.h                     (MINOR 5u)
FOUND: tests/installed-consumer/CMakeLists.txt    (find_package(ivs 0.5))
```

Commits exist as ancestors of `HEAD`:

```
FOUND: 90be1bb6   (git merge-base --is-ancestor 90be1bb6 HEAD)
FOUND: 9abdfdca
FOUND: aca4cc25
FOUND: 550e939c
```

## Self-Check: PASSED
