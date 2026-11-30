# Phase 29: the stale-text sweep

**Written by:** plan 29-02 (EV-10), 2026-11-30.
**Swept at:** `e685c4e4dc318846ceeb26a7cb440d9f238a452a` — this plan's own start commit.
**Tier:** `none`. **Claims:** `claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.

Every record this milestone touched that states **the count**, **the equality clause** or **the cost
figure** has a row here: the file and line, the sentence **as the file renders it**, the command that
finds it, and its disposition. Every command below returns the hit it claims — a row whose command
returned nothing was deleted rather than kept, because a sweep row that finds nothing is the
"check that cannot fail" in its records form.

**The quote is the rendering, not a re-joining.** Six of the sentences below wrap across lines in
their files. A literal assembled from two wrapped lines matches nothing and the row would be dead,
so each row quotes the line-local fragment the file really holds and greps exactly that.

**Dispositions** are one of three, and nothing else:

- `appended note` — a dated note added under the stale sentence, which stays word for word;
- `confirmed unchanged` — the sentence is still true at this commit, with the command that shows it;
- `frozen projection, left alone with its reason` — the file is a frozen upstream artifact or an
  archived record (I9 / `INDEX` rule 4); it is not edited, and the measured figure is recorded here
  instead.

---

## The sweep table

| # | file:line | the sentence (quoted as rendered) | the command that finds it | disposition |
|---|---|---|---|---|
| 1 | `.planning/ROADMAP.md:447` | ``1. `deferred-named=<m>` equals Phase 26's `deferred` count, and each row carries its missing`` | `grep -n 'equals Phase 26' .planning/ROADMAP.md` | **appended note** — superseded by measurement |
| 2 | `.planning/ROADMAP.md:45` | ``**A named count and a named file:** `deferred-named=<m>` equals Phase 26's `deferred`, `lookup-rows=48` is read from the file the lookup reads.`` | `grep -n 'equals Phase 26' .planning/ROADMAP.md` (second hit, on line 45) | **appended note** — the same clause in the near-horizon table; the ONE note appended under Phase 29's criterion 1 names both occurrences |
| 3 | `.planning/REQUIREMENTS.md:26` | ``and `deferred-named=<m>` is printed from the ledger file, equal to Phase 26's`` (the sentence continues on line 27 as `` `deferred` count.``) | `grep -n 'equal to Phase 26' .planning/REQUIREMENTS.md` | **appended note** — superseded by measurement, pointing at `29-DEFERRED.md` |
| 4 | `.planning/REQUIREMENTS.md:145` | ``closed vocabularies are unchanged, `deferred=0` is the honest measured outcome (three of the four`` | ``grep -n '`deferred=0` is the honest measured outcome' .planning/REQUIREMENTS.md`` | **confirmed unchanged** — the sentence is true at this commit and the close repeats it |
| 5 | `data/expected/profile-classes-count.ids:19` | `# The split is 13 policy-refused + 5 inert-gated + 1 inert-adjudicated + 29 measurable + 0 deferred` (line 19) and `# = 48, and `classified 48` is COMPARED like the other five because a printed figure nothing` (line 20) — the `= 48` half is **not** on the same line as `0 deferred` | `grep -n '0 deferred$' data/expected/profile-classes-count.ids` | **confirmed unchanged** — the figure is unmoved and the file is a pin this phase must not edit |
| 6 | `.planning/ROADMAP.md:640` | `by arithmetic, zero new gate steps, faults or goldens, no claim, and 5.07 of the 21 hosted cpu-s` (line 640) with `allowance — 90.5 percent of the 5.6 hard ceiling.` (line 641) — the joined phrase `5.07 of the 21 hosted cpu-s allowance` matches nothing | `grep -n '5\.07 of the 21 hosted cpu-s$' .planning/ROADMAP.md` | **appended note** — recomputed; see §2 |
| 7 | `.planning/MILESTONE-CONTEXT.md:103` | ``Exit: `classified=48 inert-gated=8 inert-adjudicated=1 policy-refused=4 measurable=<n> deferred=<m>`` | `grep -n 'inert-gated=8' .planning/MILESTONE-CONTEXT.md` | **frozen projection, left alone with its reason** — measured is 5 / 13, not 8 / 4 |
| 8 | `.planning/MILESTONE-CONTEXT.md:206` | ``| 29 Count, Defer, Lookup | 0.14 | lookup, deferred list, 3 registry rows |`` | `grep -n '3 registry rows' .planning/MILESTONE-CONTEXT.md` | **frozen projection, left alone with its reason** — the measured registry delta is ten rows (nine `mutant` rows plus the count row they live in), recorded here rather than edited there |
| 9 | `.planning/phases/26-classify-and-freeze/` — 9 files, 27 hits of `deferred=0` | the class-pin pass line and the sentences around it, e.g. `inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=0 partition=48/48` (`26-01-SUMMARY.md:128`) | `grep -rc 'deferred=0' .planning/phases/26-*/*.md` | **confirmed unchanged** — each conditions its own sentence and each is a dated record; a correction would be an edit of a record that was true when written |
| 10 | `.planning/phases/27-the-measured-set/` — 7 files, 8 hits of `deferred=0` | e.g. `- `deferred=0` stands from Phase 26; Phase 29 repeats it and names the 13 policy-refused and 6 inert` (`27-CONTEXT.md:179`) | `grep -rc 'deferred=0' .planning/phases/27-*/*.md` | **confirmed unchanged** — same reason; the sentence already points at this phase's own job |
| 11 | `.planning/research/v0.6.0-scoping-phases.md:471` | ``deferred-named=<m>` equals Phase 26's `deferred` count and each row carries its missing`` | `grep -n 'equals Phase 26' .planning/research/v0.6.0-scoping-phases.md` | **frozen projection, left alone with its reason** — a frozen upstream scoping artifact of the 2026-11-28 opening (I9) |
| 12 | `.planning/research/v0.6.0-scoping-verification.md:476` | ``every `deferred` row names a reason from the 4-word vocabulary **and** a ≥3-word reversal condition; `deferred-named` equals Phase 26's `deferred` count`` | `grep -n 'equals Phase 26' .planning/research/v0.6.0-scoping-verification.md` | **frozen projection, left alone with its reason** — same file class; the reversal-condition half of the sentence is delivered by `data/expected/profile-reversals.ids` |
| 13 | `.planning/REQUIREMENTS.md:217` | ``| EV-10 | 29 | Pending | `deferred-named=<m> lookup-rows=48` + the invariant line |`` | `grep -n 'deferred-named=<m> lookup-rows=48' .planning/REQUIREMENTS.md` | **confirmed unchanged** — `Pending` is correct at this commit; the close (29-03) owns the flip |
| 14 | `.planning/ROADMAP.md:444` | ``**Exit line**: `-- profile pass … deferred-named=<m> lookup-rows=48 release=READY|PUBLISHED|NOT-PUBLISHED`` | `grep -n 'deferred-named=<m> lookup-rows=48' .planning/ROADMAP.md` | **confirmed unchanged** — a token shape, not a figure; the figure is `deferred-named=19` in §2 |

### Row 15 — the `deferred-named` inventory, so the sweep is an inventory and not a sample

`grep -rn 'deferred-named' .planning/ docs/ data/` returns **130 hits across 20 files** at this
commit — 26 of them in this plan's own two records (`29-DEFERRED.md` 11, this file 15). Every hit
falls into one of these sets, and a hit outside them would be a finding to explain before the
commit:

| set | files | disposition |
|---|---|---|
| **the phase's own new sentences** | `29-CONTEXT.md`, `29-DISCUSSION-LOG.md`, `29-01-PLAN.md`, `29-01-SUMMARY.md`, `29-02-PLAN.md`, `29-03-PLAN.md`, `29-DEFERRED.md`, this file | **confirmed unchanged** — these are the phase's own record; 29-01 and 29-02 are the two independent derivations and 29-03's close compares them |
| **the two records this plan appends to** | `.planning/ROADMAP.md` (3 hits at the start commit: lines 45, 444, 447 — plus 2 the appended notes add), `.planning/REQUIREMENTS.md` (2 hits: line 26 and line 217, plus 2 the appended notes add) | rows 1, 2, 3, 13, 14 above |
| **the phase's carried state** | `.planning/STATE.md` (4 hits) — including the 29-01 decision line at `:1004` | **confirmed unchanged** — `STATE.md` is the orchestrator's to write; this plan must not touch it |
| **the frozen upstream artifacts** | `.planning/MILESTONE-CONTEXT.md:118`, `.planning/research/v0.6.0-scoping-*.md` (4 hits) | rows 7, 8, 11, 12 above |
| **the generated `data/` files** | `data/expected/profile-deferred.ids` (2 hits), `data/expected/profile-retarget-count.ids` (4 hits), `data/expected/profile-selftests.ids` (1 hit) | **confirmed unchanged** — 29-01's generated files; the count pin's `deferred-named 19` is the figure this record independently derives |
| **phase 26's research and verification records** | `26-RESEARCH.md` (2 hits), `26-VERIFICATION.md` (1 hit) | **frozen projection, left alone with its reason** — dated records of a closed phase |

---

## 1. The two appended notes in `ROADMAP.md`

Both are ADDITIONS under the sentence they supersede. Neither edits a frozen line: the diff of this
plan's commit over `ROADMAP.md` contains no removed line, every superseded sentence is still present
word for word, and the file only grew.

**1a — under Phase 29's success criteria (supersedes rows 1 and 2).**

```markdown
**Appended 2026-11-30 (plan 29-02, EV-10):** success criterion 1's equality is **superseded by
measurement**. It required `deferred-named=<m>` to equal Phase 26's `deferred` count, which is `0`
by construction (`data/expected/profile-classes-count.ids`: `deferred 0`) — a token that must equal
a constant cannot fail, which is the vacuous-check shape W19 and `PLAN-LESSONS` 20 refuse. The
measured figures are **`deferred-named=19`** (the 19 fields this tree cannot measure: 13
`policy-refused` + 5 `inert-gated` + 1 `inert-adjudicated`, derived in
`.planning/phases/29-count-defer-and-lookup/29-DEFERRED.md`) and **`deferred=0`** unchanged beside it.
The two answer different questions and are printed adjacent so neither can be read for the other.
The clause stands above as written (this note is an addition, never an edit) and the same
supersession applies to the near-horizon row for Phase 29 in this file's table.
```

**1b — under the `### v0.6.0` block's cost sentence (supersedes row 6).**

```markdown
**Appended 2026-11-30 (plan 29-02, EV-10):** the charge sentence above is **superseded by
measurement**. It was written at the 2026-11-28 opening from the frozen per-phase prices
(`1.01 + 1.18 + 2.74 + 0.14 = 5.07`), and it was correct for that arithmetic. Two measurements have
since replaced two of its terms: Phase 25 shipped **1.425** and Phase 26 **1.165** (cumulative
**2.590**, `.planning/STATE.md` §"Phase-boundary cost checkpoints"), and Phase 27 shipped **1.06**
rather than 2.74 after D-75 took C6's debt row for the canary. The figure that holds is
**`2.590 + 1.06 + 0.14 = 3.79` hosted cpu-s** — **67.7 percent** of the 5.6 hard ceiling, leaving
**1.81** of room — and `5.07` / `90.5 percent` is the figure it supersedes. The window, recomputed
from `.planning/ci-runs.tsv` at this plan's start commit `e685c4e4` over 129 data rows, is
`cpu_s` 432 / `build_s` 36 / `gate_s` 144. R15 forbids pricing against either figure until the close
re-prices from its own start commit; the close (29-03) does that.
```

## 2. The cost figure, recomputed with its terms

```sh
git rev-parse HEAD                     # e685c4e4dc318846ceeb26a7cb440d9f238a452a
awk 'NR>1 && NF' .planning/ci-runs.tsv | wc -l      # 129
tail -5 .planning/ci-runs.tsv | cut -f8  | sort -n | sed -n 3p   # build_s 36
tail -5 .planning/ci-runs.tsv | cut -f10 | sort -n | sed -n 3p   # gate_s 144
tail -5 .planning/ci-runs.tsv | cut -f13 | sort -n | sed -n 3p   # cpu_s 432
```

| term | figure | its file |
|---|---|---|
| Phase 25, measured | 1.425 | `.planning/STATE.md` §"Phase-boundary cost checkpoints" (Phase 25) |
| Phase 26, measured | 1.165 | same section (Phase 26); cumulative **2.590** |
| Phase 27, measured | 1.06 | same section (Phase 27): `0.93 + 0.13` |
| Phase 29, frozen price | 0.14 | `.planning/MILESTONE-CONTEXT.md`'s cost table; `.planning/ROADMAP.md`'s Phase 29 block |
| **the milestone** | **3.79** | `2.590 + 1.06 + 0.14` = 67.7 % of 5.6, room **1.81** |
| the superseded figure | 5.07 | `1.01 + 1.18 + 2.74 + 0.14`, the 2026-11-28 opening's frozen prices; 90.5 % of 5.6 |

Phase 28's 1.05 stays excluded by its drop (D-73). No figure here is averaged: each names its file.

## 3. The two appended notes in `REQUIREMENTS.md`

**3a — under EV-10 (supersedes row 3).**

```markdown
  **Appended 2026-11-30 (plan 29-02, EV-10):** the equality clause above is **superseded by
  measurement**. `deferred-named=<m>` was required to equal Phase 26's `deferred` count, which is
  `0` by construction — a token that must equal a constant cannot fail (W19, `PLAN-LESSONS` 20). The
  measured figure is **`deferred-named=19`**: the 19 fields this tree cannot measure, each with its
  missing mechanism from an already-committed closed vocabulary and its reversal key resolved by
  name in `data/expected/profile-reversals.ids`, named in
  `.planning/phases/29-count-defer-and-lookup/29-DEFERRED.md`. `deferred=0` prints unchanged
  immediately before it, so the two figures cannot be read for each other. The clause stands above
  as written; this note is an addition, never an edit.
```

**3b — under TOOL-13's existing appended note (confirms row 4).**

```markdown
  **Appended 2026-11-30 (plan 29-02, EV-10):** the sentence above is **confirmed**, not corrected.
  `deferred=0` is still the honest measured outcome at this plan's start commit `e685c4e4`
  (`awk '!/^#/ && NF && $1=="deferred"{print $2}' data/expected/profile-classes-count.ids` prints
  `0`), three of the four deferral words are still committed with no row citing them, and this
  phase's record repeats the figure rather than replacing it: `29-DEFERRED.md` prints `deferred=0`
  beside `deferred-named=19` and explains that the two are different quantities. The close (29-03)
  repeats it on the exit line. No edit was made to the note above.
```

---

## 4. What this sweep does not do

- It **edits no frozen record**: `MILESTONE-CONTEXT.md`, `GUARDRAILS-v0.6.md`, the phase 25/26/27
  records, the `research/v0.6.0-scoping-*.md` artifacts and the class pin are read, never written.
- It **removes no line**: both files it appends to only grew, and the requirements diff contains no
  removed line at all.
- It **touches no file another plan in this wave owns**: `.planning/STATE.md`, `.planning/PROJECT.md`,
  `.planning/ops/` and `data/` are untouched (`git status --porcelain -- …` is empty).
- It **mints no claim** and **flips no requirement**: EV-10 stays `Pending`; the close owns the flip.
