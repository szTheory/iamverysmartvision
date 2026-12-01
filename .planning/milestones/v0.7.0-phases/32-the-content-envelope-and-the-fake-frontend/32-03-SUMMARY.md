---
phase: 32-the-content-envelope-and-the-fake-frontend
plan: 03
subsystem: docs
tags: [libretro, docs, rights-naming-scan, control-limb, no-count-literal, w26, w27, w22, w15, i15,
       r17, r18, fe-02, a13-third-third]

# Dependency graph
requires:
  - phase: 32-01
    provides: the typed content reader, the named refusal matrix with per-case interposition counts, the
      probe's four modes and the two ids (`libretro.refusals`, `libretro.input-bindings`) the page's
      refusal and controls sections describe
  - phase: 32-02
    provides: host/libretro/ivs_retro_libretro.info and data/expected/libretro-info.ids — the pin the page
      NAMES and deliberately does not transcribe — plus the `rights-pinned` 4 → 5 move this plan does not
      assert
  - phase: 23-02
    provides: the exact shape this plan copies for a page joining the naming scan — one `set()` entry, one
      dated paragraph, one control overlay and one `EXPECT` line, with the control id unmoved
provides:
  - docs/libretro.md — twelve sections, no count literal, no key-table transcription, no rights token, a
    `[nc]` on every claim-word line, and the two negative sections that make a build-only artifact's page
    safe to read
  - the rights naming page set at twelve, with a dated paragraph that spells no refused token
  - the `rights-naming-ledger-pages` control's fifth limb — an overlay page carrying the planted spelling
    once, and its `EXPECT` line
  - the Phase 31 `tests-expected` correction as an appended dated note with its arithmetic and a recompute
    command instead of a volatile figure
  - Phase 32's plan list, its honest per-plan statuses, and the two `review` rows its page's unmechanised
    rules need
affects: [33 (its `## Amendments` line is the one append the page allows, and its `A14` row is the pointer
          the second `review` row names)]

actuals:
  tokens: 5700
  tasks: 2
  commits: 2
  plan_head_before: 358e59eb91df2a4031226a46837ad61486bd6a9f
  plan_head_after: 74a234505fb407909ada44e36151361abadcd85a

tech-stack:
  added: []
  patterns:
    - "the page names the pin and never transcribes it: a transcription is a second copy that rots, and on
      this page it would also spell the .info's own rights-bearing key name into the scanned scope, which
      would need a second rights-pinned pair and move a frozen figure to 6"
    - "a widening is proved live by the control's overlay page and NOT by a copy in the _good tree:
      rights_scan_naming skips a page that does not exist (`if(NOT EXISTS ...) continue`), so a good-tree
      copy would demonstrate nothing while an overlay file cannot pass unless the new page is in scope"
    - "the measurement that matters is taken BEFORE the widening, over the gate's own FILELIST (tracked
      plus untracked-not-ignored) — a plain `git ls-files` would not list the page this task had written
      but not yet committed, so every line would pass on an unscanned file"
    - "a correction to a quoted figure is an appended dated note under the block, keeping the phase's words,
      carrying the arithmetic, and naming the command that recomputes the current value instead of printing
      one a sibling plan in the same wave could stale"

key-files:
  created:
    - docs/libretro.md
    - tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md
  modified:
    - tools/check/rights-lib.cmake
    - tools/check/controls/rights-naming-ledger-pages/EXPECT
    - .planning/ROADMAP.md
---

# Phase 32 Plan 03: The Page and the Scan That Covers It Summary

One Markdown page written complete and put inside the rights naming scan in the same commit, with one
control limb proving the new scope live, plus the phase's two record corrections — both appends.

## What was built

### `docs/libretro.md` — the page `FE-02` names, written complete

Twelve sections in `docs/presenting.md`'s order, adapted for a build-only, never-installed artifact. As
committed (`grep -n '^## ' docs/libretro.md`):

| # | heading | what it carries |
|---|---|---|
| 1 | (untitled intro) | the module is build-only and never installed; the page states no count; the claim state is `data/claims.json` and the claims step's token; nothing here is evidence and nothing carries a tier |
| 2 | `## What it is built on` | the `MODULE` over the unchanged static core; the project-authored, libretro-shaped declaration and what it is not; the three pins by file name — `libretro-symbols.ids`, `libretro-imports.ids`/`libretro-import-denies.ids`, `libretro-abi-shape.ids` |
| 3 | `## Controls` | the controller bits as **a set the page does not count**, `data/expected/libretro-input.ids` and `data/expected/input-bits.ids`, the generated-at-build-time table, and the disc's ratio-class idea in words |
| 4 | `## The device mapping` | one joypad port, the left analog pair, and that the physical-control decision is the frontend's own remapping; `H30-1` **by id only**, no procedure |
| 5 | `## The content story` | the cartridge is the content path; `exec.bin`/`grom.bin` from the frontend's system directory; the absent-`grom.bin` substitution logged by name; nothing embedded |
| 6 | `## Refusals` | the named classes with `open error` as a second limb of read-error; the two load-bearing strings quoted exactly; the per-path interposition count and never a whole-run total; reasons resolved through `data/expected/api-reasons.ids` |
| 7 | `## The metadata file` | the `.info`'s path, the stem agreement, the pin's path — **and no transcription**, with the reason stated |
| 8 | `## Snapshots are exact-build` | the params-digest refusal, what the harness proves (round trip, determinism, and that the comparison is not self-referential) and what it does not |
| 9 | `## What is unmeasured` | no real frontend has loaded this module; no picture or sound judgement; the key spellings are an assumption; the two timing values have no second reader |
| 10 | `## Claims` | `data/claims.json` and the claims token; **this phase mints no claim**, condition on the same line |
| 11 | `## What this page is not` | not a compatibility claim, not a handoff packet, not evidence; tier `none` |
| 12 | `## Amendments` | empty; Phase 33 may append at most one line and may not rewrite a section |

The page states **no count literal**: not the controller-bit count, not a claim count, not the `.info`'s
key count, not a version. It names the files and the tokens instead. It carries `[nc]` on every line that
holds a claim-tripwire word, so the `text` step's own word list is satisfied rather than waived.

### The measurement taken BEFORE the widening

Run with the step that now owns the page, over the `FILELIST` `tools/gate.sh:85` builds (tracked **plus**
untracked-not-ignored, so the page was scanned while still uncommitted):

```
$ git -c core.quotePath=false ls-files --cached --others --exclude-standard > "$T-fl"
$ ROOT="$PWD" CHECK_DIR="$PWD/tools/check" FILELIST="$T-fl" sh tools/check/steps/files.sh
-- files pass tracked=3366 binaries-listed=0 rights-pinned=5/5
```

Zero `rights-token` findings, against the token set recomputed from `data/rights/*.json` at that moment
(twenty refused and owner-local tokens; the figure is not quoted in the paragraph that records the
widening, because it is recomputed there too). `rights-pinned=5/5` is **32-02's** move, not this plan's:
**this plan asserts no `rights-pinned` figure**, and it adds no pair, because the page transcribes no key
and therefore spells neither snapshot token.

### The widening, the paragraph and the control limb

- `tools/check/rights-lib.cmake`: `"docs/libretro.md"` joins `set(pages ...)` — **11 → 12** — with a dated
  **"Twelve pages since Phase 32"** paragraph in the style of the eleven before it. The paragraph spells
  no refused token, because that file is itself inside the scanned scope (`tools/`, minus
  `tools/check/controls/`); the `files` step passing after the widening is the proof it does not. The
  descriptive "eleven exact operator pages" in the function's own header comment moved to "twelve" in the
  same edit, because a quoted count that disagrees with the set is a defect.
- `tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md`: a small page in
  `overlay/docs/presenting.md`'s shape carrying the toy tree's planted spelling **once**.
- that control's `EXPECT` gains exactly one line, `FAIL rights-token: toy-image docs/libretro.md`.
  `controls=420` is **unmoved** — the control gains a limb, not an id — and the finding token is unmoved.
- `tools/check/controls/_good/tree/docs/` gains **nothing**: `rights_scan_naming` skips a page that does
  not exist, so a good-tree copy would prove nothing. The overlay file is the proof.

The control's own run (the plan's verify reads this, not a comment):

```
$ cp -R tools/check/controls/_good tools/check/controls/rights-naming-ledger-pages "$T/"
$ CONTROLS_DIR="$T" sh tools/check/run-controls.sh | grep -qx 'control ok   rights-naming-ledger-pages'
control ok   rights-naming-ledger-pages        (exit 0; the runner's own final line: controls=1/1)
```

### The counts

| count | read from | before | after | arithmetic |
|---|---|---|---|---|
| `docs` | `tools/check/steps/text.sh`'s own scan of its `FILELIST` | 68 | **69** | `68 + 1`; printed by the step as `-- text pass docs=69 claim-refs=27`, never typed |
| the rights naming page set | `set(pages ...)` in `tools/check/rights-lib.cmake` | 11 | **12** | `11 + 1` |
| `rights-token` findings on the page | the `files` step, **before** the widening | — | **0** | measured above |
| `controls` | `ls tools/check/controls` minus `_good` | 420 | **420 unmoved** | one control id, one more limb |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 5 (32-02's) | **not asserted by this plan** | the page spells neither snapshot token |
| `tracked` | `git ls-files --cached --others --exclude-standard` | 3366 at the `files` run | +2 tracked files | the page and the overlay page |
| `steps`/`faults`/`goldens`/`prefix-files`/`handoffs`/`binaries-listed`/`claims` | their own files | 38/238/29/11/9/0/29+28 | **unmoved** | I15, I16 |

`doc-files` in the glossary step recomputes its own scan and moves likewise; it is not asserted here.

## The retarget checklist, recomputed at this plan's start commit `358e59eb`

```
$ git rev-parse HEAD                                    358e59eb91df2a4031226a46837ad61486bd6a9f
$ awk 'NR>1 && NF' .planning/ci-runs.tsv | wc -l        129 data rows
$ for c in 8 9 10 11 13; do tail -5 ... cut -f$c | sort -n | sed -n 3p; done
                                                        build_s=36 test_s=108 gate_s=144 total_s=156 cpu_s=432
$ ... | grep -c -E '^(README[.]md|CHANGELOG[.]md|docs/.*[.]md)$'   68
$ sed -n '/set(pages /,/)/p' tools/check/rights-lib.cmake | grep -o '"[^"]*"' | wc -l   11
$ ls tools/check/controls | awk '$0 != "_good"' | wc -l  420
$ awk '!/^#/ && NF' data/expected/rights-pinned.ids | wc -l   5   (32-02's move, already landed)
$ cat data/expected/faults/*.ids | grep -v '^#' | awk 'NF' | wc -l   238
$ ls data/golden | wc -l                                 29
$ cat data/expected/gate-steps/*.ids | grep -v '^#' | awk 'NF' | wc -l   38
```

Every figure agrees with the plan's planning-commit table except `rights-pinned`, which is **5** because
32-02 landed the `.info` pair in this same wave — the one disagreement the plan anticipated, and the
reason this plan asserts no figure for it.

## The two appended record corrections (Task 2)

`ROADMAP.md`'s Phase 31 block prints `tests-expected=5140`; the file computed **2572 × 2 = 5144** at that
close (the two `31-REVIEW-FIX` ids × the two presets), and `31-REVIEW-FIX.md`'s "Figures that moved" table
already carried 5144. The correction is a **dated note under the block**, never an edit: the block keeps
`5126 → **5140**` exactly as printed. The note says the `5140` was written from a plan's **prediction
rather than recomputed** from the file (lesson 32 clause 2 in its planning form), prints **no current
figure** because the file's count moves with every phase that appends an id, and names the command
instead:

```
awk '!/^#/ && NF' data/expected/tests/*.ids | wc -l     # × the two presets
```

Every gate line carries the value as `tests-expected=`, and the note states plainly that **no gate
mechanism** would have caught the disagreement: the gate compares executed to expected within a run, never
a record against the file.

Phase 32's block gained its three plans (each with wave, surface, ids and counts, measured where measured
and `predicted` where not), the statement that the phase's exit line is the boundary's to print, and the
two `review` rows the page's rules need with their pointers — plus the plain statement that no gate
mechanism backs either, since the `text` step's word list and the `files` step's rights scan are the
page's only automated limbs and neither can see a count literal or a written procedure.

## Verification

Task 1's verify, run exactly as the plan writes it:

```
$ ROOT=... FILELIST="$T-fl" sh tools/check/steps/text.sh | grep -q '^-- text pass docs=69 '
$ ROOT=... FILELIST="$T-fl" sh tools/check/steps/files.sh | grep -qxE -- '-- files pass tracked=[0-9]+ binaries-listed=0 rights-pinned=[0-9]+/[0-9]+'
$ grep -qx 'FAIL rights-token: toy-image docs/libretro.md' tools/check/controls/rights-naming-ledger-pages/EXPECT
$ CONTROLS_DIR="$T" sh tools/check/run-controls.sh | grep -qx 'control ok   rights-naming-ledger-pages'
TASK1 VERIFY PASS
```

(`run-controls.sh` reports `printf: write error: Broken pipe` on the line after the match, because `grep
-q` closes the pipe; the matched line is printed and the predicate exits 0. No predicate was weakened.)

Task 2's verify, run exactly as the plan writes it:

```
$ grep -qF '5126 → **5140**' .planning/ROADMAP.md
$ sed -n '/^### Phase 31:/,/^### Phase 32:/p' .planning/ROADMAP.md | grep -qF '5144'
$ grep -qF 'prediction rather than recomputed' .planning/ROADMAP.md
$ grep -qF 'no gate mechanism' .planning/ROADMAP.md
$ for p in 32-01 32-02 32-03; do sed -n '/^### Phase 32:/,/^### Phase 33:/p' ... | grep -q "$p"; done
$ git diff --quiet HEAD -- .planning/REQUIREMENTS.md docs/handoffs.md docs/RIGHTS.md data/expected/
TASK2 VERIFY PASS
```

`sh tools/hygiene.sh --tree | tail -1` before each commit:
`-- hygiene pass mode=tree hygiene-files=3367 hygiene-selftest=3/3`.

**Not run by this plan, by the orchestrator's instruction:** `tools/gate.sh`, `dash tools/gate.sh` and
`tools/gate-linux.sh` — the orchestrator runs the gate once after this plan. No shell file was modified,
so no `sh -n`/`dash -n` obligation arises here.

## Measured cost, from this plan's own start commit

This plan adds **no child process at all**: one Markdown page, one `set()` entry, one overlay file and one
`EXPECT` line, all read by steps that already ran. The alternated protocol therefore has no child to
price, and the honest record is the two steps' own totals, three runs each:

| step | run 1 (user+sys) | run 2 | run 3 | median |
|---|---|---|---|---|
| `text.sh` | 0.81 | 0.70 | 0.74 | **0.74** |
| `files.sh` | 1.18 | 0.90 | 0.69 | **0.90** |

Both are the steps' **total** cost, not a delta: they were already in the gate before this plan, and one
page's bytes are inside their noise. **Predicted 0.02 hosted cpu-s** (Phase 31's records-only plan
measured 0.02 against a predicted 0.15), recorded as **predicted**, beside the phase's frozen **1.19**.
**No lever is taken** — there is nothing to lever, and that is stated rather than claimed as a saving.
The phase's own measured price is the boundary's sum of `1.81` (32-01) `+ 0.25` (32-02) `+` this plan.

## Tier ceiling

`claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no
handoff resolves`

Every artifact of this plan is evidence tier **none**. A page is a description, not evidence, and an
adapter agreeing with its own harness is not an oracle. Nothing was minted.

## The phase's exit line is the boundary's to print

Both wave-2 plans must be committed before the line means anything, so this plan claims no part of it.
At the boundary, recompute it from the two presets' TAP files and the pins:

```
libretro-refusals named=6/6 intercepted=<n>   # data/expected/libretro-refusals.ids
libretro-cases=<n>/<n>                        # data/expected/tests/runner-process.ids
libretro-info keys=<n>/<n> unknown=0          # data/expected/libretro-info.ids
libretro-state roundtrip=1 determinism=1 cross-build=refused
```

## Deviations from Plan

**None material.** Two small judgement calls, recorded rather than absorbed:

**1. [Rule 2 — a quoted count that disagrees] the function's header comment moved "eleven" → "twelve"**
- **Found during:** Task 1, the widening
- **Issue:** `tools/check/rights-lib.cmake:392` described the scope as "four path prefixes plus eleven
  exact operator pages". Widening `set(pages ...)` without it would leave a quoted figure disagreeing with
  the set it describes.
- **Fix:** the word in the descriptive comment, in the same edit as the `set()` entry and the dated
  paragraph. The eleven historical paragraphs are untouched — they are history, not a live figure.
- **Files:** `tools/check/rights-lib.cmake`

**2. [Rule 2 — the paragraph must not quote a token count] the "Twelve pages" paragraph states no number
of tokens**
- **Found during:** Task 1
- **Issue:** the eleven paragraphs before it quote "20 refused and owner-local tokens"; the plan's own
  count table says the token set is "recomputed at that moment, never quoted".
- **Fix:** the paragraph says "every refused and owner-local token of `data/rights/*.json` (the set is
  recomputed from the ledger and never quoted here)". The measurement is the same; the figure is not
  frozen into a comment that a new ledger row would stale.

## Known Stubs

None. No stub, no placeholder and no `TODO` was introduced; the page's `## Amendments` section is empty by
design and says so.

## Threat Flags

None new. The page joined the rights naming scan and the claim tripwire in the same commit it was written
(T-32-12, T-32-13), the widening's paragraph spells no refused token (T-32-14), and the ROADMAP correction
is an append that prints no volatile figure (T-32-15). No package manager was invoked (T-32-SC).

## Self-Check: PASSED

- `docs/libretro.md` exists — FOUND
- `tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md` exists — FOUND
- commit `acc7977a` is an ancestor of HEAD — FOUND
- commit `74a23450` is an ancestor of HEAD — FOUND
- `git rev-list --count 358e59eb..74a23450` = 2, equal to the two tasks
- `.planning/state.json` unmodified (`git status --short` clean of it throughout)
