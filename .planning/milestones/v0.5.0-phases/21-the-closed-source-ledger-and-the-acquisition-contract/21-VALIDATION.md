---
phase: "21"
slug: "the-closed-source-ledger-and-the-acquisition-contract"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false)
status: validated
nyquist_compliant: false
wave_0_complete: true
score: 19/24
# Post-audit: G-01 to G-05 are closed (four `fix(21):` commits after `6b0566d`, plus the record commit); G-06 remains open.
# `nyquist_compliant` stays false because of that one gap, not because of the six the audit found.
created: 2026-11-28
audited: 2026-11-28
requirement: ORACLE-01
auditor: gsd-nyquist-auditor
---

# Phase 21 — Validation Strategy (Nyquist audit)

> Per-phase validation contract for feedback sampling during execution.
> **This file is an audit of what the phase actually samples, not a plan for what it should.**

---

## The question this audit answers

**Is every property the phase claims actually sampled, and is every new equivalence guarded by a
liveness check plus a stand-in that can fail it?**

The phase's own design is `21-RESEARCH.md` §"Validation Architecture" (its *Phase Requirements →
Test Map* and *Sampling Rate* blocks). This audit measures the built tree against that design and
against `GUARDRAILS-v0.5` **I7** — "every new check ships three things in one commit: a must-fail
mechanism registered under its requirement, a liveness guard, and a committed scratch stand-in
showing the guard fail."

**Every count in this file comes from a command run in this session.** No SUMMARY is cited as
evidence for its own claim. The two negative findings this audit adds (§6 G-01, G-02, G-03, G-04,
G-05, G-06) were each produced by mutating a copy of the real tree and observing the gate's
response, not by reading the code and inferring it.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | The project's own gate: `tools/gate.sh` (38 steps) + `tools/check/run-controls.sh` (410 controls) + `ctest` suites. There is no third-party test runner. |
| **Config file** | none — `tools/check/schema/*.txt` (the record DSL) and `data/expected/**/*.ids` (inventories) are the configuration |
| **Quick run command** | `f=$(mktemp); git ls-files > "$f"; ROOT=. CHECK_DIR=tools/check FILELIST="$f" sh tools/check/steps/sources.sh` |
| **Full suite command** | `sh tools/gate.sh` then `dash tools/gate.sh` (sequentially, compared — `GUARDRAILS-v0.5` §4 clause 1) |
| **Estimated runtime** | `gate-time total=138` local seconds (measured this session, `sh`) |
| **Phase gate result, this session** | `sh` rc 0, `dash` rc 0, zero `^-- FAIL ` lines in either log, summary lines **byte-identical** (`diff` empty), `gate: PASS steps=38/38 controls=410/410 … gates=143 lines=409` |
| **Phase-specific pass line, this session** | `-- sources pass sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4 stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26` |

---

## Sampling Rate

- **Per task commit:** the single step touched — `steps/sources.sh` or `run-controls.sh`.
- **Per wave merge:** `gate.sh` under both shells, sequentially, compared.
- **Phase gate:** full `gate.sh` green, then the verify-block limbs (ancestry, `form_sha256`
  re-derivation), then `/gsd:verify-work`.
- **Max feedback latency:** 138 s local (`sh`), the whole gate.

Everything this phase added runs on **every** gate run: the ledger limb, the freeze pin, the rights
join, the forms block, the corpus pin, the second-read family and all 26 in-step selftest cases run
inside `steps/sources.sh`; the five new control directories run inside `run-controls.sh`. There is
no watch mode, no cache, no path filter and no skipped case.

---

## §1 Clause-by-clause sampling

**Claim set = 24 properties**, derived from `ORACLE-01`'s nine clauses (`REQUIREMENTS.md:24-36`),
`ROADMAP.md` Phase 21's five Success Criteria, and the two mechanisms the phase's own records add
(the in-step selftest inventory and the `important-gates` registration). Overlapping phrasings are
merged once; nothing is counted twice.

Status key: **✅ sampled** = an executable check samples it and runs on every gate run ·
**⚠️ partial** = sampled, but a sub-property is not · **✗ unsampled** = no executable check
samples it (each ✗ was proved by mutation, not inferred) · **◐ declared one-off** = the phase itself
records it as a verify-block act, not a gate check.

| # | Property claimed | The check that samples it | Runs in the gate | Control-reachable | Status |
|---|---|---|---|---|---|
| 1 | The candidate list is frozen at the form commit | `source-ledger-freeze.ids` 3 pin lines recomputed with `cmake -E sha256sum`; `ledger-freeze=3/3` | `sources` step, every run | yes — cases `ledger-form-stale`, `ledger-freeze-missing`; controls `source-ledger-drift`, `source-ledger-freeze-ids` | ✅ |
| 2 | List ⟷ record set equality, **both** directions | `source-ledger-id-missing`, `source-ledger-id-extra` | `sources` | yes — one overlay, two `EXPECT` lines | ✅ |
| 3 | List ⟷ record **three-column** equality (`src_id`, `admissibility`) | `source-ledger-src-mismatch`, `source-ledger-admissibility-mismatch`, `ledger-columns=9/9` | `sources` | yes — cases `ledger-src-mismatch`, `ledger-admissibility-mismatch` | ✅ |
| 4 | The list's header names `candidates=<n>` **and the value equals the row count** | the file's bytes are pinned (property 1); the header **value is never compared** to `ledger-ids=9/9` | bytes only | partial | ⚠️ |
| 5 | The header names the **form-commit sha** | nothing machine-reads it: it lives in a comment in `data/expected/source-ledger-freeze.ids:12` and in `docs/stic/source-ledger.md:145`, and the verify block re-derived it **once** | no | no | ✗ |
| 6 | Every `SRC-` id named resolves against `data/sources.json` | `source-ledger-src-unresolved` (record column) + `source-unknown-ref` (token scan over `data/**/*.json`, `docs/**/*.md`) | `sources` | yes — control `source-ledger-independence` + case | ✅ |
| 7 | One disposition per candidate from a closed vocabulary | `schema/source-candidates.txt` `match admissibility` / `match read_disposition`; `source-ledger-vocab` (7/7), `-vocab-missing`, `-vocab-pair` | `sources` | yes — 3 cases | ✅ |
| 8 | W11.3's seven words denote **the pairs the table states** | `VOCAB_PAIRS` in `sources-ledger.cmake` pins each word to its pair; `source-ledger-vocab-denotation` refuses a legal-but-wrong pair by word. **Closed (G-05)**: case `ledger-vocab-denotation`; re-ran the audit's edit, refused | `sources` | yes — case `ledger-vocab-denotation` | ✅ |
| 9 | A rights row per candidate | `rights-joined=9`; `-rights-missing`, `-rights-not-clearable`, `-rights-source-mismatch`, `-rights-orphan` | `sources` | yes — one overlay, four `EXPECT` lines | ✅ |
| 10 | A rights row per **document class** | `classes-covered=5/6` printed, the uncovered class named on its own informational line | `sources` | yes (informational) | ✅ *(reports 5/6; the shortfall is the accepted D-66 override, not a sampling failure)* |
| 11 | The row's `taken` cell says what the read will produce | `rights-lib.cmake:194` requires `taken` non-blank; the rights grammar's own controls | `manifests` | yes — `rights-ledger` | ✅ |
| 12 | The rights row is committed **before** the first read | `git merge-base --is-ancestor acfd41f cfc4131` in the verify block | **no** | no | ◐ |
| 13 | One pre-registered form per question with its accept/reject shape | the block grammar (`basis=`, `pages=`, `accept=`, `reject=`), `source-form-candidate`, `-question`, `-duplicate`, `-format`, `-words`; `forms=10` | `sources` | yes — 5 cases + control `source-verdict-contradicts` | ✅ |
| 14 | `form_sha256` recomputed by the gate | the third freeze-pin line over `docs/stic/source-forms.md` + the in-block `ledger-sha256` join (`source-form-not-ancestor`) | `sources` | yes — case + control `EXPECT` | ✅ |
| 15 | The second-read protocol registered; a non-admissible reader row refused | kind `second-reader-stic` + `data/expected/stic-second-read-rows.ids` parity + `second-reader-stic-non-admissible` + `-format`; `stic-read-rows=4`; 3 registry rows | `sources` + `important-gates` | yes — 3 cases + 2 registry rows | ✅ |
| 16 | The six committed `no` verdicts as the must-fail corpus | `data/expected/verdict-corpus.ids` compared **both** directions; `corpus-no=6`; control submits all six at `prints-rule` and is refused six times | `sources` | yes — 3 cases + one control | ✅ |
| 17 | A `partial` is never upgraded to a rule | `verdict-contradicts-partial`; the control also `FORBID`s both contradiction tokens on a `prints-part` form (the liveness guard) | `sources` | yes | ✅ |
| 18 | The gate **prints** `sources-candidates=<n> admissible=<k>`, and the step cannot lose a limb silently | `sources-stats.cmake` re-derives both counts from the ledger and refuses `sources-stat-missing` / `sources-stat-underived`; the step prints the derivation. **Closed (G-04)**: cases `ledger-stat-missing`, `ledger-stat-underived`; both audit edits re-run and refused | `sources` | yes — 2 cases | ✅ |
| 19 | A row added / deleted after the freeze fails for its own stated reason | `source-ledger-id-extra` + `source-ledger-id-missing`, with a `FORBID` on the freeze token | `sources` | yes | ✅ |
| 20 | The class vocabulary is six and **cannot shrink unnoticed** | the file is the fifth `FREEZE_REQUIRED` line, recomputed every run (`ledger-freeze=5/5`). **Closed (G-01)**: case `ledger-class-vocab-stale`; the audit's deletion re-run and refused | `sources` | yes — case + control `source-ledger-freeze-ids` | ✅ |
| 21 | The deciding-tier ceiling **cannot widen unnoticed** | the file is the fourth `FREEZE_REQUIRED` line, recomputed every run, and it is still checked for membership in `source-authority-tags.ids`. **Closed (G-02)**: case `ledger-tier-ceiling-stale`; the audit's append re-run and refused | `sources` | yes — case + control `source-ledger-independence` | ✅ |
| 22 | `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `rights-pinned=4/4`, `claims=29 provisional=28` | recomputed from their own files this session and matched to the gate tokens | gate line | n/a | ✅ |
| 23 | Every new refusal token has a committed stand-in | 35/35 hook-and-limb tokens do (§2); 20 generic DSL tokens reachable through the two new kinds do not | partial | partial | ⚠️ |
| 24 | Every selftest case the harness implements is actually run | the step refuses a **name with no arm** (`sources-selftest-missing`); an **arm with no name** is silently dead, and nothing compares the two directions | — | no | ✗ **proved**: `grep -oE '^    [a-z0-9-]+\)'` over `steps/sources.sh` gives 26 labels, the inventory 26 lines, `diff` empty — but that diff is a hand act, not a check |

**Score (post-audit): 19 ✅ / 2 ⚠️ / 2 ✗ / 1 ◐ = 19 of 24 claimed properties fully sampled.**
As audited the score was 15 ✅ / 2 ⚠️ / 6 ✗ / 1 ◐. Properties 8, 18, 20 and 21 moved to ✅ when G-05,
G-04, G-01 and G-02 were closed; the two ✗ left are property 5 (the form-commit sha, F-06) and
property 24 (inventory↔arm parity, F-10), which are the two halves of the one gap still open, G-06.

---

## §2 Token-by-token stand-ins

### 2a. The 35 tokens the phase's own limbs can emit

Census: `grep -oh 'gate_fail([a-z0-9-]*'` over `tools/check/sources-ledger.cmake`,
`tools/check/kinds/source-candidates.cmake`, `tools/check/kinds/second-reader-stic.cmake` →
**35 distinct tokens**. Stand-in set: the 23 distinct `_want` strings in `steps/sources.sh` ∪ the 15
distinct `EXPECT` tokens of the five new controls. **`comm -23` of the two sets is empty: every one
of the 35 has a committed stand-in.** This confirms `REVIEW.md` **M-06** was real and is fixed —
M-06's fourteen are all covered now, and so are the 21 the review did not list.

`reg.` = registered under `ORACLE-01` in `data/expected/important-gates.ids`, via the mechanism
named in the stand-in column. `site` marks a token with more than one emission site.

| # | Token | Stand-in | Kind | `reg.` |
|---|---|---|---|---|
| 1 | `source-ledger-empty` | `ledger-empty-ids`, `ledger-empty-classes` | case | ✅ via `source-candidates-drift mutant ledger-empty-ids` — **but the third site (`data/sources/candidates.json` empty) has no case**: an emptied record prints `source-ledger-empty: data/sources/candidates.json` *plus nine* `source-ledger-id-missing` lines (measured) |
| 2 | `source-ledger-id-missing` | `source-ledger-drift` | control | ✅ |
| 3 | `source-ledger-id-extra` | `source-ledger-drift` | control | ✅ |
| 4 | `source-ledger-freeze-stale` | `ledger-form-stale`, `source-ledger-drift`, `source-ledger-freeze-ids` | case + 2 controls | ✅ |
| 5 | `source-ledger-freeze-missing` | `ledger-freeze-missing` | case | ✅ |
| 6 | `source-ledger-src-mismatch` | `ledger-src-mismatch` | case | ✅ |
| 7 | `source-ledger-admissibility-mismatch` | `ledger-admissibility-mismatch` | case | ✅ |
| 8 | `source-ledger-rights-missing` | `source-ledger-rights` | control | ✅ |
| 9 | `source-ledger-rights-not-clearable` | `source-ledger-rights` | control | ✅ |
| 10 | `source-ledger-rights-source-mismatch` | `source-ledger-rights` | control | ✅ |
| 11 | `source-ledger-rights-orphan` | `source-ledger-rights` | control | ✅ |
| 12 | `source-ledger-vocab` | `ledger-vocab-missing` | case | ✅ |
| 13 | `source-ledger-vocab-missing` | `ledger-vocab-page-missing` | case | ✅ |
| 14 | `source-ledger-vocab-pair` | `ledger-vocab-pair` | case | ✅ |
| 15 | `source-ledger-project-own` | `source-ledger-independence` | control | ✅ |
| 16 | `source-ledger-tier` | `source-ledger-independence` | control | ✅ |
| 17 | `source-ledger-src-unresolved` | `source-ledger-independence` | control | ✅ |
| 18 | `source-ledger-tier-vocab` | `ledger-tier-vocab` | case | ✅ |
| 19 | `source-candidates-unknown-class` | `ledger-class-unknown` | case | **✗ no row** — the only stand-in is an unregistered case (see G-03) |
| 20 | `source-candidates-unhashed` | `ledger-candidate-unhashed` | case | ✅ |
| 21 | `verdict-duplicate` | `ledger-verdict-duplicate` | case | ✅ |
| 22 | `verdict-corpus-missing` | `ledger-corpus-missing` | case | ✅ |
| 23 | `verdict-corpus-stale` | `ledger-corpus-stale` | case | ✅ |
| 24 | `verdict-corpus-extra` | `ledger-corpus-extra` | case | ✅ |
| 25 | `source-form-block-empty` | `ledger-form-block-empty` | case | ✅ |
| 26 | `source-form-words` | `ledger-form-words` | case | ✅ |
| 27 | `source-form-format` | `ledger-form-format` | case | ✅ |
| 28 | `source-form-candidate` | `ledger-form-off-list` | case | ✅ |
| 29 | `source-form-question` | `ledger-form-question` | case | ✅ |
| 30 | `source-form-duplicate` | `ledger-form-duplicate` | case | ✅ |
| 31 | `verdict-contradicts-record` | `source-verdict-contradicts` (6×) | control | ✅ |
| 32 | `verdict-contradicts-partial` | `source-verdict-contradicts` | control | ✅ |
| 33 | `source-form-not-ancestor` | `source-verdict-contradicts` | control | ✅ |
| 34 | `second-reader-stic-non-admissible` | `ledger-second-read-nonadmissible`, `ledger-second-read-mixed-cite` | case | ✅ |
| 35 | `second-reader-stic-format` | `ledger-second-read-bad-pdf` | case | ✅ |

**Branch-level notes** (a token can be stood in while one of its branches is not):

- `verdict-contradicts-record` has four branches. Two are sampled (`prints-rule` on `no`, six times;
  `prints-part` on `no` — no, the control's `prints-part` form sits on a **`partial`** key and is
  `FORBID`den, so it samples the *acceptance* side). The branches **`prints-part` on `no`** and
  **`not-printed` on `yes`/`partial`** are never submitted.
- `source-form-not-ancestor` has four emission sites (no block, no `ledger-sha256` line, wrong
  digest, no record); one (wrong digest) is sampled.
- `source-ledger-empty` has three sites; two are sampled (row 1).

### 2b. The generic `records.cmake` DSL tokens, newly reachable through the two new kinds

The shared DSL emits `<kind>-{schema,missing,type,blank,format,unknown-ref,unknown-topkey,missing-top,empty,duplicate-id,unknown-key,id-missing,id-extra}` for **every** kind. Two kinds are new
this phase, so those names are newly reachable. Measured: **20 of them are reachable and have no
stand-in**; I confirmed 6 of the 20 by running the check on a mutated copy.

| Kind | Reachable, no stand-in | Measured this session | Against a sibling precedent? |
|---|---|---|---|
| `source-candidates` | `-empty`, `-missing`, `-type`, `-blank`, `-unknown-key`, `-duplicate-id`, `-missing-top`, `-unknown-topkey`, `-schema` (9) | `-missing: ay-3-8910-datasheet/note`, `-duplicate-id`, `-unknown-key`, `-empty: candidates`, `-type: #0/id`, `-blank: …/note`, `-missing-top: candidates` all printed | **`-missing` yes**: the `source` kind has `source-missing` stood in by control `sources-missing-key` |
| `second-reader-stic` | the same 9, **plus** `-id-missing` and `-id-extra` (11) | `-id-missing: ghost-row` (an inventory line with no row) printed | **`-blank` and `-id-missing` yes**: the CP-1610 sibling family has `second-reader-blank` and `second-reader-id-missing` stood in |

- `source-candidates-id-missing` / `-id-extra` are **unreachable by design** (the kind carries no
  inventory line — stated in `schema/source-candidates.txt:6-8`), so they are correctly absent.
- `-format` **is** stood in for both kinds (`source-candidates-format` by
  `source-ledger-independence`; `second-reader-stic-format` by `ledger-second-read-bad-pdf`).
- `-unknown-ref` is unreachable (neither schema has a `reffrom`/`enumfrom` directive).
- The other 16 have no stand-in in **any** kind in the tree (`-schema`, `-missing-top`,
  `-unknown-topkey` have zero `EXPECT` lines across all 410 controls), so those 16 are consistent
  with project-wide practice. The 4 with a named sibling precedent are the phase's own regression
  against the precedent.

---

## §3 Recurring failure vs one-off proof

**A check that cannot fail again is not a sample.** This table separates the two, and names the
failure class each recurring check catches.

| Failure class a later phase could commit | Caught by | Recurring? | Proof this session |
|---|---|---|---|
| edit a ledger row | `source-ledger-freeze-stale: data/sources/candidates.json` **and** `source-form-not-ancestor` (the forms page cites the record's digest) | **recurring**, every run | mutated `candidates.json` note → two named tokens |
| append to `docs/stic/source-forms.md` | `source-ledger-freeze-stale: docs/stic/source-forms.md` | **recurring** | appended one sentence → refused |
| flip a verdict `no` → `yes` | `verdict-corpus-stale: registers-printed` | **recurring** | flipped the line → refused |
| remove a `no` verdict line | `verdict-corpus-stale` (pin line with no verdict) | **recurring** | case `ledger-corpus-stale` |
| add a `no` verdict with no pin line | `verdict-corpus-extra` | **recurring** | case `ledger-corpus-extra` |
| move a rights row's `source` | `source-ledger-rights-source-mismatch` | **recurring** | mutated `gi-1980-catalog.json` → refused |
| delete a candidate's rights row | `source-ledger-rights-missing` | **recurring** | control `source-ledger-rights` |
| re-take the freeze pin after an edit | the pin is a *compared* digest, not a comment; the three-column equality and the id set are independent of it | **recurring** | `ledger-columns=9/9` on every run |
| add a candidate row + re-pin, without the list | `source-ledger-id-extra` | **recurring** | control `source-ledger-drift` |
| **delete the one uncovered class line** | `source-ledger-freeze-stale: data/expected/source-classes.ids` (the file is pinned) | **recurring**, every run | case `ledger-class-vocab-stale`; the audit's deletion re-run and refused |
| **widen the deciding-tier ceiling to `tier4-community`** | `source-ledger-freeze-stale: data/expected/source-deciding-tiers.ids` | **recurring**, every run | case `ledger-tier-ceiling-stale`; the audit's append re-run and refused |
| **collapse a W11.3 word onto another word's pair** | `source-ledger-vocab-denotation: <word>` | **recurring**, every run | case `ledger-vocab-denotation`; the audit's re-pointing re-run and refused |
| **delete a `gate_stat` so a printed count disappears** | `sources-stat-missing: <token>` (and, for a literal, `sources-stat-underived`) | **recurring**, every run | cases `ledger-stat-missing`, `ledger-stat-underived`; both audit edits re-run and refused |
| **add a selftest arm with no inventory line** | **nothing** — the arm never runs | ✗ | measured: the two directions differ only by a hand `diff` |
| change the form-commit sha in any of its three records | **nothing** | ✗ | no reader |
| the acquisition attempt itself | n/a — unrepeatable by construction | one-off, recorded | §4 |
| rights-before-read ancestry | `git merge-base --is-ancestor` in the verify block | one-off per read | §4 |

**One-off proofs that the phase correctly records as one-offs** (not gaps): the ancestry proof, the
`form-commit` re-derivation, the acquisition table, the two K1 overrides, and the 28-query count.
Each is stated as an act in a committed record with its reason. **One-off facts the phase does *not*
label as one-offs**: the form-commit sha (property 5) and the inventory↔arm parity (property 24) —
both are re-derived once by hand and then trusted.

---

## §4 The three acts deliberately outside CI

Confirmed present, with their reasons recorded — none is a missing sample.

| Act | Where recorded | Why it is not a gate check | Verdict |
|---|---|---|---|
| **The acquisition attempt** (28 queries, `archive.org/advancedsearch.php` + Google Patents search) | `21-01-SUMMARY.md:102-107` ("Bounded, recorded, owner-local and outside CI"), the 28-row `Q1…Q28` table at `:110-170`, the per-class table at `:384-392`, and `:629` ("the acquisition attempt's endpoints are operator-local and outside CI") | it is a network act from one host on one date against endpoints that mutate; a gate step that re-ran it would be non-deterministic and would open the only path by which a third-party document could enter a tracked path | **recorded as a throwaway probe with its reason** ✅ |
| **The look act** (a person sees/hears their own content's run) | Phase 23's ceiling in `GUARDRAILS-v0.5 §3` ("a person's look is a handoff row"), `W6` ("a handoff row is for an act no tool and no committed procedure can perform"), `handoffs.ids` row `D11 not-performed evidence: none`, Phase 23 SC1 ("a picture or a sound a person judges is never evidence") | no tool can judge a picture or a sound; making it a check would make a subjective judgement evidence, which R2/R3 forbid | **recorded as a handoff row with `evidence: none`** ✅ |
| **The retarget enumeration** (the Exit A file list, `git show --name-only` vs the bullets, both directions) | `v0.5.0-scoping-4-verification.md` §3(e): "The real invocation is a **verify-time probe** on the real record at the phase's own commit; its output is committed, and it is not a gate step (it reads `.planning/` and two shas that only exist after the milestone)"; `W13`, `W13.1`, `W13.2`; Phase 22 SC3 | the deciding commit's sha does not exist until after the commit, and the container gate is history-blind; the *mechanism* is nevertheless committed as `hygiene-history` selftest cases (`enum-extra-file`, `enum-missing-file`, `enum-clean`, `enum-ancestry`), so only the *invocation* is one-off | **recorded as a verify-time probe with its reason** ✅ |

The pattern is consistent: each act is either (i) non-deterministic, (ii) non-machine-judgeable, or
(iii) dependent on a sha that post-dates the commit — and in each case a committed mechanism or
record exists so the act is not a hole.

---

## §5 Cost arithmetic

Recomputed this session; nothing quoted from a SUMMARY.

**Measured priced units**

| Unit | Count | How measured |
|---|---|---|
| new control directories | **5** | `git ls-tree -d --name-only 48e7a86 tools/check/controls/ \| grep -v _good \| wc -l` = 405; same at `HEAD` = 410. Δ = 5 (`source-ledger-drift`, `source-ledger-freeze-ids`, `source-ledger-independence`, `source-ledger-rights`, `source-verdict-contradicts`) |
| new in-step selftest inventories | **1** | `data/expected/sources-selftests.ids` (26 cases; 5 → 8 → 26) |
| new `important-gates` row blocks | **1** (31 rows over 20 distinct gate names) | `awk '!/^#/ && $4=="ORACLE-01"'` = 31; `\| sort -u` on column 1 = 20 |

**Unit prices** (the phase's own, from `21-01-PLAN.md:755`, `21-02-PLAN.md:506`, `21-03-PLAN.md:756`):
control directory **0.31**, in-step inventory **0.05 per inventory file** (not per case), registry
row block **0.03–0.05** (see the discrepancy below).

**Recomputation**

```
5 controls x 0.31                     = 1.55
1 selftest inventory x 0.05           = 0.05
                                      ------
                                          1.60
1 registry row block                  = 0.05  (21-03-PLAN.md:756)
                                      ------
priced addition                       = 1.65   <-- the figure the plans and VERIFICATION state

with the block at 0.03 (21-03-PLAN.md:758-762's own price)
                                      = 1.63
```

| Quantity | Value |
|---|---|
| Frozen line | 1.425 hosted cpu-s |
| Priced addition | **1.63 – 1.65** (the 0.02 spread is the row block priced twice, below) |
| Overrun | +0.205 … +0.225 = **+14.4 % … +15.8 %** |
| 25 % repricing trigger | 1.425 × 1.25 = **1.78125** — **not reached** either way |
| 21 cpu-s allowance | 1.65 / 21 = **7.9 %** (1.63 = 7.8 %) |
| Hard ceiling 5.6 | 29.5 % of it (29.1 %) |
| Hosted median (recomputed) | `{368, 369, 388, 530, 589}` → **388** cpu-s; last hosted row 2026-11-27, so the window is unmoved and no hosted run has landed since the milestone opened |

**Cost discipline, each from its own file**

| Invariant | Required | Measured | Command |
|---|---|---|---|
| gate steps | 38 | **38** | `ls tools/check/steps/*.sh \| wc -l` |
| faults | 238 | **238** | `awk '!/^#/ && NF' data/expected/faults/*.ids \| wc -l` |
| goldens | 29 | **29** | `git ls-files \| grep -E '^data/golden/[^/]+$' \| wc -l` |
| prefix-files | 11 | **11** | `awk '!/^#/ && NF' data/expected/pkg-install-files.ids \| wc -l` |
| controls | 410 → 412 | **412** | 405 at the phase's start commit + 5 (plan 21) + 2 (`rights-cleared-basis`, `rights-naming-ledger-pages`) |
| registry | 143 → 146 gates / 409 → 416 lines | **146 / 416** | `important-gates pass gates=146 lines=416`, recomputed from the file |
| new fault / new golden | 0 / 0 | **0 / 0** | the two counts are unmoved |

**Post-audit recomputation** (after the four `fix(21):` commits; the audit-time figures in the table
are kept so the audit's own arithmetic stays auditable). What the five commits add, priced by the
phase's own unit prices: **two** control directories (`rights-cleared-basis`, `rights-naming-ledger-pages`)
at `0.31` each = `0.62`; **five** in-step cases (`ledger-tier-ceiling-stale`, `ledger-class-vocab-stale`,
`ledger-stat-missing`, `ledger-stat-underived`, `ledger-vocab-denotation`) inside an inventory the phase
already paid for = `0.00`; **seven** registry rows, which are pointers read by a pure checker = `0.00`;
and **no** new step, fault or golden, so nothing the gate did not already start is started. The case
count and the row count are recomputed from the diff (`sources-selftests.ids` 26 → 31 lines;
`git diff 6b0566d..HEAD -- data/expected/important-gates.ids` adds seven rows and three gate names).

```
audit-time priced addition     1.63 – 1.65
two control directories      + 0.62
                             ---------
post-audit priced addition     2.25 – 2.27
25 % repricing trigger         1.425 x 1.25 = 1.78125
```

The trigger is therefore **reached** by this batch. That is recorded rather than argued away: the
repricing decision belongs to the milestone's cost review (`CI-EFFICIENCY.md`), not to a security fix,
and no figure in this file is quoted from a SUMMARY. Measured wall time on the fixed tree is
`gate-time total=69` (`sh`) and `73` (`dash`) against the audit's `138`; the audit ran on a loaded
host and this session did not, so the two are not comparable and neither is evidence about the other.

**Two bookkeeping defects, neither changing the conclusion**

1. **The row block is priced twice, at two different prices.** `21-03-PLAN.md:756` says "one control
   0.31 + the eleven-row registry block **0.05** = 0.36"; `:758-762` derives the same total with
   "+ **0.03** (eleven rows instead of four)". By its own deltas the derivation reads
   `1.425 − 0.065 + 0.31 − 0.05 + 0.01 = 1.63`, not 1.65 — it adds the whole block price on top of
   the frozen row charge instead of the delta. Both totals sit under the trigger, so no decision
   moves.
2. **The review's 20 extra rows and 8 extra cases are unpriced, and that is defensible under the
   unit model** (a `mutant` row is read by a pure checker; a case in an already-paid inventory adds
   no priced unit). It is not free in wall time: those cases run inside `sources` on every gate run.
   The measured total is `gate-time total=138` local seconds; no hosted row exists to compare it to,
   so the wall-time growth is **unmeasured**, not zero.

---

## §6 Remaining gaps

Each gap names the phase that owns it and the cheapest check that would close it. None is an
implementation bug in Phase 21's delivered behaviour; all six are unsampled properties.

| ID | Gap | Owned by | Cheapest closure | Price |
|---|---|---|---|---|
| **G-01 ✅ closed** | **The class vocabulary can shrink unnoticed.** Deleting `trade-press-teardown` from `data/expected/source-classes.ids` leaves the gate green at `classes-covered=5/5` — the K1 denominator that D-66's bounded negative rests on is unpinned and uncounted. Widening it (a 7th class with no candidate) is likewise invisible. | **Phase 21** (it owns the file) | add `data/expected/source-classes.ids` to `FREEZE_REQUIRED` in `tools/check/sources-ledger.cmake` — a 4th pin line. The freeze mechanism is already stood in (`ledger-freeze-missing`, `ledger-form-stale`); `ledger-freeze` moves 3/3 → 4/4. Cost: one line + re-take the pin in the good tree and in the four overlays that already re-take "all three". | **0 priced units**, 5 pin files |
| **G-02 ✅ closed** | **The deciding-tier ceiling can widen unnoticed.** Appending `tier4-community` to `data/expected/source-deciding-tiers.ids` leaves the gate green; the first tier-4 row later made `admissible` would be admitted as a deciding source — exactly the `c2` threat (`an emulator or wiki submitted as deciding`). | **Phase 21** (the file) / **Phase 22** (the phase that wants a source) | the same 4th/5th pin line, or a `source-ledger-tier-vocab` sibling that pins the ceiling's *membership set* rather than its vocabulary. The pin is cheaper and needs no new token. | **0 priced units** |
| **G-03 ✅ closed** | **`source-candidates-unknown-class` is the one token whose only stand-in is unregistered.** `ledger-class-unknown` exists and works; it has no `important-gates` row anywhere, so I7's "a must-fail mechanism **registered under its requirement**" is unmet for it. (Three other cases are unregistered too — `ledger-empty-classes`, `ledger-form-stale`, `ledger-good` — but their tokens are registered through another mechanism, and `ledger-good` is the positive limb.) | **Phase 21** | one `mutant` row under a new gate name, e.g. `source-candidates-class mutant ledger-class-unknown ORACLE-01`. `gates` 143 → 144, `lines` 409 → 410, zero new steps/faults/goldens/controls. | **0.00 priced** (a row is a pointer) |
| **G-04 ✅ closed** | **The printed counts are not pinned.** Deleting `gate_stat(admissible …)` leaves the step at rc 0 with `admissible=` gone; nothing reads the pass line's token set. `ORACLE-01` clause 7 claims the print, and Phase 22's entry gate (`C4`, `admissible ≥ 1`) consumes it. Same root as **REVIEW L-03** (a step can also exit 1 with no named token). | **Phase 21** (the step) / **Phase 22** (the consumer) | one committed pass-line token inventory (e.g. `data/expected/sources-pass-tokens.ids`) checked by `tools/gate.sh`'s existing per-step replay, which already pipes every step's output through `pass-line.sh`. One inventory + one small gate limb; no new step, fault or golden. | **~0.05** (one inventory), harness change |
| **G-05 ✅ closed** | **The W11.3 mapping table's denotations are unpinned** (**REVIEW L-06**, deferred as "the finding most worth taking next"). `read-decides: admissible + not-held` passes with `ledger-vocab=7/7`. The CONTEXT decision's stated purpose — "so no committed case citing an old word is silently re-pointed" — is therefore not sampled. | **Phase 21** | a `VOCAB_PAIRS` table inside `sources-ledger.cmake` pinning each of the seven words to its expected pair, refusing a mismatch by word. No new file; the existing `ledger-vocab-pair` case's `_want` already covers the token. | **0 priced units**, ~12 lines |
| **G-06 — OPEN** | **Two one-off facts are trusted, not checked**: (a) the form-commit sha in its three records (property 5); (b) the selftest inventory ↔ `case` arm parity — an arm with no inventory line is silently dead, while the step's comment claims "the inventory and the harness **cannot** disagree" (it refuses one direction only). | **Phase 21** | (a) a pure cross-check that the three records carry the same sha (gateable, needs no git — the container gate is history-blind); (b) a `sources-selftest-dead: <name>` token in `steps/sources.sh` for an arm absent from the inventory, with one `mutant` row. | **0 priced units** each |

### Closure of G-01 to G-05 (post-audit, four `fix(21):` commits after `6b0566d`)

Each row above keeps the gap as audited; this table is what closed it. Every closure is one mechanism
plus one committed stand-in, and every stand-in was verified by re-running the audit's own mutation on
a `git archive HEAD` copy. The full evidence, including the verbatim refusal lines, is the
`## High findings closed` section of `SECURITY.md`.

| Gap | Commit | Mechanism | New token | Stand-in | Re-run of the audit's edit |
|---|---|---|---|---|---|
| **G-01** | `fix(21): pin the deciding-tier ceiling and the class vocabulary` | `data/expected/source-classes.ids` is the fifth `FREEZE_REQUIRED` line; `ledger-freeze=5/5` | none (`source-ledger-freeze-stale`) | case `ledger-class-vocab-stale` | refused: `source-ledger-freeze-stale: data/expected/source-classes.ids` |
| **G-02** | same commit | `data/expected/source-deciding-tiers.ids` is the fourth `FREEZE_REQUIRED` line | none (`source-ledger-freeze-stale`) | case `ledger-tier-ceiling-stale` | refused: `source-ledger-freeze-stale: data/expected/source-deciding-tiers.ids` |
| **G-03** | `fix(21): pin the W11.3 denotations, register the class gate, widen the naming scan` | one `mutant` row under the new gate name `source-candidates-class` | none (row only) | the existing case `ledger-class-unknown` | n/a — a registration, not a refusal |
| **G-04** | `fix(21): derive the two ledger counts at the print site` | `tools/check/sources-stats.cmake` re-derives both counts and the step prints the derivation | `sources-stat-missing`, `sources-stat-underived` | cases `ledger-stat-missing`, `ledger-stat-underived`; `ledger-good` is the liveness limb | refused: `sources-stat-missing: admissible` and `sources-stat-underived: admissible (printed 2, ledger 3)` |
| **G-05** | `fix(21): pin the W11.3 denotations, register the class gate, widen the naming scan` | `VOCAB_PAIRS` pins each word's pair | `source-ledger-vocab-denotation` | case `ledger-vocab-denotation` | refused: `source-ledger-vocab-denotation: read-decides` |

Two findings the security audit raised that are not gaps of this file were closed by the same
mechanism and are recorded in `SECURITY.md`: **F-02** (a `cleared` rights row now needs a recorded
basis; token `rights-cleared-unexplained`, control `rights-cleared-basis`) and **F-08** (the two pages
this phase created joined `rights_scan_naming`'s page set; control `rights-naming-ledger-pages`).

**G-06 stays open** and is the only thing keeping `nyquist_compliant: false`. Its two halves are
`SECURITY.md` **F-06** (the `form-commit` sha is machine-read by nothing) and **F-10** (an arm with no
inventory line is silently dead). Both are carried as debt rows in `STATE.md`; neither is a defect in
Phase 21's delivered behaviour and neither blocks `ORACLE-01`'s text.

### Graded partials (⚠️), for the record

- **Property 4** — the frozen list's header `candidates=9` is correct today (9 data lines, `ledger-ids=9/9`) and its bytes are pinned, so the *value* can only drift in a commit that also re-takes the pin. It is unchecked, not unchecked-and-wrong.
- **Property 23** — 35/35 hook tokens stood in; the 20 generic DSL tokens of §2b are the residue, 4 of them against a named sibling precedent.

### Explicitly not gaps

- `classes-covered=5/6` and the per-class rights reading are **sampled and report the truth**; the shortfall is D-66's accepted override, which is an owner decision, not a coverage hole.
- The three acts in §4 are **recorded one-offs**, not missing samples.
- The `important-gates` `mutant` mechanism resolves an id to the inventory but does not check that the case fails *for the row's gate name*. That is a project-wide property of the registry (it is a pointer, not a proof) and predates this phase; it is stated here so it is not mistaken for Phase 21 coverage.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|---|---|---|---|
| — | — | — | — |

**None.** Every property the phase claims is either machine-sampled (§1, 15 of 24), machine-sampled
with a stated partial (2), reported-and-overridden by a recorded owner decision (1), or unsampled
(6, each with a cheap closure in §6). Nothing in this phase needs a human judgement: there is no
visual output, no user flow, no timing feel and no page was opened. The one item a person could
decide — whether K1 binds the claim or the phase — is already recorded as **D-66** with its reversal
clause, and re-asking it is what `GUARDRAILS-v0.5` **R8** forbids.

---

## Validation Sign-Off

- [x] Every claimed property is either sampled, graded partial, an accepted override, or named as a gap
- [x] Sampling continuity: no property is sampled only by a plan-time command that the phase does not label as a one-off, except G-06(a)
- [x] Both shells run on the final tree this session, sequentially, compared byte for byte
- [x] Zero `^-- FAIL ` lines in either log
- [x] Every new equivalence has a stand-in (35/35 hook tokens) — the residue is the generic DSL layer, and G-03's one exception is registered now
- [x] No watch-mode flags, no cache, no path filter, no skipped case
- [x] Implementation files **not modified** by this audit; the only file written is this one
- [ ] `nyquist_compliant: true` — **not set**: 2 unsampled properties remain (G-06's two halves, F-06 and F-10)

**Approval:** audit complete 2026-11-28 · `nyquist_compliant: false` (PARTIAL) · G-01 to G-05 closed
post-audit, G-06 open

---

## Validation Audit

| Gaps found | Resolved | Escalated |
|---|---|---|
| 6 | 5 (G-01 to G-05) | 1 (G-06, open) |

Findings by severity, for the routing decision: **G-01** and **G-02** are the two that matter — both
leave a *policy file that decides whether a source may decide a field* mutable with no failure, and
Phase 22 is the phase that would move them. **G-03**, **G-04**, **G-05**, **G-06** are coverage
hygiene with zero or near-zero price. None blocks `ORACLE-01`'s delivered text, which is why the
score is a sampling score and not a requirements score.

## VALIDATION AUDIT COMPLETE

**Phase:** 21 — The Closed Source Ledger and the Acquisition Contract
**Requirement:** `ORACLE-01` (accepted `Complete` under D-66)
**Score:** **19/24** claimed properties fully sampled (+2 partial, +1 declared one-off, +2 unsampled)
**`nyquist_compliant`: false** — one gap left (G-06), not six

**Gate on the audited tree, both shells, this session:** `sh` rc 0, `dash` rc 0, zero `-- FAIL`
lines, summary lines byte-identical, `gate: PASS steps=38/38 controls=410/410 … sources-candidates=9
admissible=2 ledger-freeze=3/3 ledger-columns=9/9 rights-joined=9 classes-covered=5/6
ledger-vocab=7/7 corpus-no=6 forms=10 sources-selftest=26/26 … gates=143 lines=409`.

**Gate on the fixed tree, both shells, this session:** `sh` rc 0, `dash` rc 0, zero `-- FAIL` lines,
summary lines byte-identical, `gate: PASS steps=38/38 controls=412/412 … sources-candidates=9
admissible=2 ledger-freeze=5/5 ledger-columns=9/9 rights-joined=9 classes-covered=5/6
ledger-vocab=7/7 corpus-no=6 forms=10 sources-selftest=31/31 … gates=146 lines=416`.

**Gaps — 1 closed, 1 open**

1. **G-06 — OPEN.** Two one-off facts are trusted: the form-commit sha in its three records (now `SECURITY.md` F-06), and the selftest inventory ↔ `case` arm parity, where an arm with no inventory line is silently dead while the step's comment claims the two "cannot disagree" (now F-10). Cheapest closure: a three-record sha cross-check, which needs no git so the history-blind container gate can run it, and a `sources-selftest-dead` token with one `mutant` row. Carried as two debt rows in `STATE.md`.

**Gaps closed post-audit**, each with its commit, token and stand-in in §6's closure table: **G-01** (the class vocabulary is the fifth freeze-pin line), **G-02** (the deciding-tier ceiling is the fourth), **G-03** (`source-candidates-class mutant ledger-class-unknown ORACLE-01`), **G-04** (`sources-stats.cmake` derives both printed counts and refuses `sources-stat-missing` / `sources-stat-underived`), **G-05** (`VOCAB_PAIRS` pins each word's denotation, refused as `source-ledger-vocab-denotation`). Every one was verified by re-running the audit's own mutation on a `git archive HEAD` copy; the verbatim refusal lines are in `SECURITY.md`'s `## High findings closed`.

**Not gaps:** `classes-covered=5/6` and the per-class rights reading are sampled and report the truth (D-66's accepted override); the acquisition attempt, the Phase 23 look act and the Phase 22 retarget enumeration are each recorded as a throwaway probe or handoff row with its reason; `REVIEW.md` M-06's fourteen tokens all have committed stand-ins today (35/35 hook tokens measured), and the review's 20 added rows and 8 added cases are all registered and all run.
