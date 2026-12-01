---
phase: 33-the-second-frontend-the-doc-and-the-close
verified: 2026-12-01T22:48:43Z
status: passed
score: 10/10 must-haves verified
requirement: FE-03
tree: f42fc38748944805eaba50c9b434ccbdbf4f5110
phase_start_commit: 36640efd
gate: "sh tools/gate.sh -> gate: PASS steps=38/38 controls=420/420 claims=29 provisional=28 handoffs=10 faults=238/238 binaries-listed=0 rights-pinned=5/5 goldens=29 gates=173 lines=505 rights=23 rights-cleared=3 prefix-files=11 sources=18 tests-expected=5160 tests-executed=5154 tests-missing=0 docs=69 (the orchestrator's run at this head, cited and not re-run here); dash tools/gate.sh -> PASS with identical figures after normalising the timing families; sh tools/gate-linux.sh -> gate-linux: exit 0 (Ubuntu 24.04, gcc 13.3.0) with exactly four allowed host tokens differing. This verification re-ran the five individual steps whose figures the exit line prints (sources, manifests, files, text, claims, important-gates) and re-derived every count from its own file; the full gate was not re-run, by instruction"
covered_files: [".planning/PROJECT.md", ".planning/REQUIREMENTS.md", ".planning/milestones/v0.7.0-MILESTONE-CLOSE.md", ".planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-PLAN.md", ".planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-READ.md", ".planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-SUMMARY.md", ".planning/phases/33-the-second-frontend-the-doc-and-the-close/33-RESEARCH.md", "data/expected/handoffs.ids", "data/expected/hygiene-history-pinned.ids", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/rights.ids", "data/expected/sources.ids", "data/rights/libfuturo-interface.json", "data/sources.json", "docs/RIGHTS.md", "docs/handoffs.md", "tools/check/controls/_good/tree/.planning/REQUIREMENTS.md", "tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md", "tools/check/controls/_good/tree/data/expected/handoffs.ids", "tools/check/controls/_good/tree/data/expected/important-gates-count.ids", "tools/check/controls/_good/tree/data/expected/important-gates.ids", "tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids", "tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids", "tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids", "tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids", "tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-count-stale/EXPECT", "tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids", "tools/check/steps/claims.sh"]
covered_digest: "v4:sha256:87835d5d2fb83a63f6d55927642af8ab0e5fdbe5dde2fc2f8305c1cd6f6e9202"
behavior_unverified: 0
overrides_applied: 0
next_action: "Proceed to the v0.8.0 milestone: run the standing ritual (roadmap re-triage, state recompute, lens fan-out, upstream scoping pass) at this head. Carried into its opening: the owner's one line re-pricing the 5.6 ceiling or recording the milestone as over (10.62 of 5.6, 189.6 %, room -5.02; the pre-committed lever set is exhausted); this plan's alternated cost measurement and this milestone's push row (orchestrator, tools/ci-record.sh); the close record's six <stage2> items; PR/issue triage and the ruleset read; the tag and publication (P8); TOOL-14 (D-76); the trade-press-teardown class (K1/D-66); the two pinned history rows the owner may veto; H30-1 as a ledger row only; and the seven record findings this verification lists (the SUMMARY's pin=40, the 3377 figures, the research's two relative sibling-path literals, the missing W22 review row, the MILESTONES SHIPPED heading, the FE-03 evidence cell's 'both from the claims pass line', and the bare claims pair inside enumerations)"
---

# Phase 33: The Second Frontend, the Doc and the Close — Verification Report

**Phase Goal (ROADMAP.md):** a bounded read of LibFuturo's interface and licence **before** any use, the
recorded decision, the unmeasured list, the `H30-1` handoff row, and the milestone close.
**Requirement:** FE-03. **Plans:** 1, one wave, atomic shape A14. **Tier ceiling:** none.
**Verified:** 2026-12-01T22:48:43Z at `f42fc387` (phase start `36640efd`).
**Status:** passed — **Re-verification:** No — initial verification.

This is a **records phase**. Every mechanism it needed was built between Phases 9 and 32, so the two things
that could actually fail are **ordering** (W12.1: the rights row before the first page of the source) and
**arithmetic** (every count recomputed from its own file). Both were re-derived in this verification's own
process: the ordering by `git merge-base --is-ancestor` in this shell, and every count by reading the file
that holds it at both `36640efd` and this head. Nothing below is quoted from a SUMMARY without a command
beside it. The full gate was **not** re-run here (by instruction); the orchestrator's run at this head is
cited, and the six individual steps whose figures the exit line prints were re-run, so the exit line is
reproduced by this verification and not merely trusted.

## Goal Achievement

### Observable Truths (the merged must-have set)

Merged from the ROADMAP's five success criteria and the plan's seven `must_haves.truths` (12 statements,
deduplicated to 10 — a plan truth that restated a success criterion keeps the criterion's wording, and no
plan truth was allowed to reduce the roadmap's scope). The four questions the dispatch named — W12.1 by
ancestry, the decision token's spelling and reason, C8's branch, and `H30-1`'s shape — are truths 1, 2, 3
and 5.

| # | Truth | Status | Evidence (the command or file whose output proves it) |
|---|-------|--------|------------------------------------------------------|
| 1 | **The rights row and the `SRC-` id are an ancestor of the read** (W12.1, ROADMAP SC1): the record that authorises a read precedes the read, proved by ancestry and not by prose | ✓ VERIFIED | run in this shell: `git merge-base --is-ancestor b955da92 1398ac6e` → **0**; `git merge-base --is-ancestor 1398ac6e 6be174be` → **0**; `b955da92` is an ancestor of HEAD. `data/rights/libfuturo-interface.json` and the `SRC-libfuturo-interface` row both first exist at `b955da92` (`git show b955da92 --stat` → 7 files, the rights row, the registry row, both id pins, the `docs/RIGHTS.md` cell, the research correction, the history pin); `33-01-READ.md` first exists at `1398ac6e`; `D-79` first exists at `6be174be` |
| 2 | **The decision is one token with one spelling, chosen from a closed three-way read outcome, and its reason is D-13's own condition rather than a preference** (SC2) | ✓ VERIFIED | `grep -cxE 'read-outcome: (libretro-shaped\|not-libretro-shaped\|no-public-description)'` over `33-01-READ.md` → **1** (line 16, `not-libretro-shaped`); the one `frontend-decision=` value in a record is `second-adapter-deferred:D13` (`PROJECT.md:424`, the close's exit line, `REQUIREMENTS.md:90`, `STATE.md:1296`); a tree-wide sweep for variant spellings found only prose placeholders (`…`, `<word>`, a trailing backtick) and the legal alternatives, never a second value; `D-79` carries its reversal in the same table row, not a separate paragraph; the condition is a committed row of its own — `ROADMAP.md:276` `\| D13 LibFuturo adapter \| Owner gate \| Deferred \| Not before a real consumer exists \|`, quoted again at `REQUIREMENTS.md:111` |
| 3 | **C8's `[UNK]` branch does not apply, the record says which branch and why, and the already-spent fallback is not silently claimed** | ✓ VERIFIED | the read note records a description and an outcome, so branch **B** and not branch **C**: `33-01-READ.md` states the interface "does not present itself as" a frontend-facing module and names the licence; `D-79` says the read "returned `read-outcome: not-libretro-shaped`"; the `[UNK]` token appears nowhere in a record (`grep -rn 'frontend-decision=\[UNK\]'` over the tree → only `33-RESEARCH.md`'s and the plan's conditional branches); `git diff 36640efd..HEAD -- .planning/PROJECT.md` is **one added row** (`D-79`), so the open question C8 would have extended gained no `[UNK]` extension; C8's second half (the doc and the handoff row moving into Phase 32) is recorded as **already spent** in `33-CONTEXT.md`, the plan's Branch C and the ROADMAP's appended note, and `H30-1` still landed |
| 4 | **`handoffs=10` is printed by the step that owns the figure and pinned in both directions** (SC4's count half) | ✓ VERIFIED | this verification's own run: `-- claims pass claims=29 provisional=28 handoffs=10`; the figure is `awk '/^[[:space:]]*#/{next} NF==0{next}{n++} END{print n+0}' data/expected/handoffs.ids` → **10**, and `data/expected/handoffs.ids` has 10 data rows; `claims.sh:43,47` carry `HANDOFF_IDS`/`HANDOFF_DISP` with `H30-1` in both, and the step's own `awk` prints `unknown id <id>` for a row not in the set and `missing id <id>` for an id in the set with no row (`claims.sh:84-105`); a deleted `H30-1` is therefore a red gate, not a number that moved |
| 5 | **`H30-1` is a ledger row with `evidence: none`, never a phase exit criterion, its precondition cited and not rebuilt, and its packet in `H16-1`'s shape** (W27, SC4) | ✓ VERIFIED | `data/expected/handoffs.ids`'s last row is `H30-1 handed-off evidence: none`; all **five** control-tree mirrors carry it and each still plants its own defect (`_good` = the same ten rows; `id-missing` omits `D11`; `id-extra` adds `X-1`; `disposition` flips `D10`; `id-duplicate` repeats `D11`); `docs/handoffs.md`'s `## H30-1` section has `H16-1`'s five elements in `H16-1`'s order (membership, the two build commands, the artefact path **and the two file names `exec.bin` and `grom.bin`**, the deterministic identity, what a person judges) and cites `runner-process.libretro.info`, `runner-process.libretro.exports` and `runner-process.judge.libretro-symbols` by id (all three present in `data/expected/tests/runner-process.ids` at :343, :344, :487); **no second case was built**: `git diff 36640efd..HEAD -- data/expected/tests/ tests/` is empty, so `tests-expected` is unmoved at 2580 × 2 = **5160**, and no file was added under `tools/check/steps/` |
| 6 | **`FE-03` `Complete` and its registry row land in one commit, `gates=173 lines=505` is recomputed, and every toy mirror is recomputed from its own tree** (SC5's arithmetic half) | ✓ VERIFIED | `git show ef742635` carries **both** `.planning/REQUIREMENTS.md`'s `\| FE-03 \| 33 \| Complete \|` row (:90) and `data/expected/important-gates.ids`'s `claims control claims-handoff-id-missing FE-03` (:1252); `awk '!/^#/ && NF {n++; x[$1]=1} END{for(y in x) ng++; print "gates="ng, "lines="n}'` → **gates=173 lines=505**, matching `important-gates-count.ids` (`gates 173`, `lines 505`) and this verification's own `-- important-gates pass gates=173 lines=505`; `gates` is unmoved because the row reuses the existing `claims` name (registry already holds it twice). All **11** toy registries recomputed from their own file give exactly the SUMMARY's table (good 60/66; bad-req 60/67 ×2; count-stale 60/65; req-uncovered-phase5 60/65; req-uncovered-phase6/7 59/65; uncovered-gate 60/65; unknown-id ×3 60/67), all **10** toy count files equal their own registry, and `important-gates-count-stale/EXPECT` reads `lines (printed 65, expected 66)` — both sides +1, difference still 1 |
| 7 | **Every count names its file, its value at this start commit and the arithmetic; no count this phase does not move moved** (W11) | ✓ VERIFIED | the invariant table below: each of the five declared deltas recomputed from its file at **both** `36640efd` and this head, and each of the 22 unmoved figures recomputed at both. `tracked` is the one figure that moved without being a declared delta and is explained: `git diff --diff-filter=A --name-only 36640efd..HEAD` → exactly four added files (`33-01-READ.md`, `33-01-SUMMARY.md`, `v0.7.0-MILESTONE-CLOSE.md`, `data/rights/libfuturo-interface.json`), 0 deleted, and the close record's `3377` is the figure at the tree it names (`git ls-tree -r --name-only ef742635 \| wc -l` → 3377) |
| 8 | **`docs/libretro.md` names what is unmeasured, and this phase appended nothing to it** (SC3, A14's clause) | ✓ VERIFIED | `grep -n '^## What is unmeasured' docs/libretro.md` → :168; `git diff --stat 36640efd..HEAD -- docs/libretro.md` → **empty**; the ROADMAP's Phase 33 block carries the reconciliation as an **appended dated note** ("zero were appended"), never as an edit of A14's row |
| 9 | **The close is the state a stranger can verify**: one recomputed release-decision line, one checkpoint word from the three-word vocabulary, the clean-state limbs, and every open row naming its next owner (SC5) | ✓ VERIFIED | `v0.7.0-MILESTONE-CLOSE.md` carries `READY, NOT PUBLISHED: blocked by P8` as one line (:160) and no second release verdict; `checkpoint: reprice` (:49) is one of the three words (`discharged-within-allowance`, `reprice`, `lever-required`) with its arithmetic beside it, and the close states `lever-required` is **not** reached and **no lever is taken**; §3's eleven-row table gives every open row an owner, §7 restates the clean-state limbs; `git tag --list 'v0.7.0'` is empty, so the `PUBLISHED` spelling is not claimed and the record says so; the two shells and the container leg are recorded as **owed and owned**, never as a pass |
| 10 | **The tier ceiling holds**: every artifact is evidence tier `none`, and `claims=29 provisional=28` is printed with its condition on the same line (W14′, I15) | ✓ VERIFIED | `git log --oneline 36640efd..HEAD -- data/claims.json data/golden data/expected/claims.ids` → **empty**; `data/claims.json` → 29 rows, 28 `provisional`; this verification's own `-- claims pass claims=29 provisional=28 handoffs=10` and `-- claim pass records=29 claims=29 provisional=28`; the condition-bearing line appears in `33-01-SUMMARY.md` (:277), the close (:67 and the exit line :203), `STATE.md` (:1302) and `MILESTONES.md` (:265). The four tier sentences are restated in order below |

**Score: 10/10 truths verified** (0 present-behaviour-unverified, 0 overrides). **No truth in this set is
behaviour-dependent**: truth 1 is an ordering invariant proved by a deterministic ancestry query (not a
runtime transition), truth 4's liveness is the step's own two-directional `awk`, and truths 6, 7 and 10 are
arithmetic over committed files. There is therefore nothing here that presence-checks alone could certify —
every truth's evidence is a command whose output this verification read, or a file it opened.

## The exit line, token by token

`ROADMAP.md`'s Phase 33 exit line, as printed by the steps that own each figure — reproduced by this
verification's own runs, not quoted from the SUMMARY:

| Token (as the ROADMAP spells it) | As printed | Recomputed from | Status |
|---|---|---|---|
| `frontend-decision=served-by-the-conforming-core` (or `second-adapter-deferred:D13`) | `frontend-decision=second-adapter-deferred:D13` | `33-01-READ.md`'s one `read-outcome: not-libretro-shaped` line → `PROJECT.md:424`'s `D-79` row, whose condition is `ROADMAP.md:276`'s `D13 … Not before a real consumer exists`. A `review`-discharged record line (W22), which is the home `33-RESEARCH.md` §6.2 priced and recommended | ✓ |
| `handoffs=10` | `-- claims pass claims=29 provisional=28 handoffs=10` | `data/expected/handoffs.ids`'s 10 data rows, printed by the step from the file | ✓ |
| `claims=29 provisional=28   # …` with its condition on the same line | `claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no handoff resolves` | `data/claims.json` → 29 rows / 28 provisional; the condition is on the same line in the close's exit line (:203) and in the tier sentence (:67) | ✓ |

Three supporting figures the phase's own block declares, each recomputed above: `gates=173 lines=505`,
`sources=18`, `rights=23 rights-cleared=3`.

## The invariants, and the declared deltas

Every figure below is read from the file that holds it, at **both** the phase's start commit `36640efd` and
this head `f42fc387`, and appears on this verification's own step runs.

| Figure | File that holds it | At `36640efd` | Now | Verdict |
|---|---|---|---|---|
| `sources` | `data/sources.json` → `sources[]` | 17 | **18** | **+1**, the `SRC-libfuturo-interface` row |
| `rights` | `data/rights/*.json` selected by the step's own pattern | 22 | **23** | **+1** (`libfuturo-interface.json`) |
| `rights-cleared` | rows whose `disposition` is `cleared` | 2 | **3** | **+1** (the new row is `cleared`; the `owner-local-only` alternative would have left it at 2) |
| `handoffs` | `data/expected/handoffs.ids`, printed by `claims.sh` | 9 | **10** | **+1** (`H30-1`) |
| `lines` | `data/expected/important-gates.ids` | 504 | **505** | **+1**, one row under the **existing** `claims` name |
| `gates` | the same registry | 173 | **173** | **unmoved** — no new name |
| toy `lines` (good) | `tools/check/controls/_good/tree/data/expected/important-gates.ids` | 65 | **66** | **+1**, each toy figure recomputed from its own tree (table in truth 6) |
| `tracked` | `git ls-tree -r --name-only` | 3374 | **3379** | **+4 files added, 0 deleted** — two records, one close record, one rights row; the SUMMARY and the close record were written after the figure the close quotes (finding F2) |
| `refs-verified` | the `sources` pass line (`<verified>/<hashed>`) | 3/4 | **3/4** | unmoved — a `reference-only` row increments neither side |
| `sources-candidates` | `data/sources/candidates.json` | 9 | **9** | unmoved — no candidate row (a `reference-only` entry can never satisfy the deciding-source rule) |
| `admissible` | the same file | 2 | **2** | unmoved |
| `source-verdict-rows` | `data/sources/verdict.json` | 9 | **9** | unmoved |
| `ledger-ids` / `verdict-ids` | the two id pins vs their records | 9/9 / 9/9 | **9/9 / 9/9** | unmoved |
| `rights-joined` | the `sources` pass line | 9 | **9** | unmoved — the new row's `source` is on no candidate line |
| `classes-covered` | `data/expected/source-classes.ids` | 5/6 | **5/6** | unmoved (K1/D-66, `trade-press-teardown`) |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 5 | **5/5** | unmoved — `tokens: []` gains no refused spelling |
| `docs` / `claim-refs` | the `text` step's own scan | 69 / 27 | **69 / 27** | unmoved — no page added, no `CL-` id cited |
| `claims` / `provisional` | `data/claims.json` | 29 / 28 | **29 / 28** | unmoved (W14′/R12) |
| `steps` | `ls tools/check/steps/*.sh` | 38 | **38** | unmoved — `claims.sh` is edited, not added |
| `controls` | `data/expected/controls/*.ids` data rows | 420 | **420** | unmoved — no new control id |
| `faults` / `goldens` / `prefix-files` / `binaries-listed` | their own files | 238 / 29 / 11 / 0 | **238 / 29 / 11 / 0** | unmoved (I15/I16) |
| `tests-expected` | Σ unique first-field ids over `data/expected/tests/*.ids`, × 2 presets | 2580 × 2 = **5160** | **5160** | unmoved — no new case id, which is the no-second-case decision |
| `manifests` / `effective-yes` / `effective-no` | the fixture manifests | 11 / 8 / 3 | **11 / 8 / 3** | unmoved |
| `hygiene-files` | the `hygiene` step | 3374 | **3379** | tracks `tracked` |

## Prohibitions (the must-NOT block)

| # | Prohibition | Status | Evidence |
|---|---|---|---|
| P1 | **R17/I15** — no new gate step, case, control, fault, golden or toy inventory | ✓ HELD | `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `prefix-files=11`, `binaries-listed=0` unmoved in my own runs; `git diff --diff-filter=A --name-only 36640efd..HEAD -- tools/check/steps/` → empty; the only `tools/check/controls` changes are one appended row in each of 11 toy registries and 10 toy count files plus one `EXPECT` line, all inside existing controls |
| P2 | **No candidate row and no verdict row** for the read | ✓ HELD | `data/sources/candidates.json` → 9 candidates, 2 admissible (unmoved); `data/sources/verdict.json` → 9 (unmoved); `git diff 36640efd..HEAD -- data/sources/` → empty |
| P3 | **No `local_path`, no `sha256`, no `size_bytes`, no `hashed` capture on the new source row**, and no absolute path quoted anywhere | ✓ HELD — **one recorded exception** | the row carries all 13 grammar keys with `capture: reference-only` and `sha256`/`size_bytes`/`local_path` all `null` (`node -e` over `data/sources.json`), `rights: unknown`, a note containing `hash`; `sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3379 hygiene-selftest=3/3`, rc 0, so **no absolute host path** anywhere in the tree. **The exception:** `33-RESEARCH.md` quotes the *relative* sibling path `../libfuturo/src/api.h` twice, as the constructed near-miss in its eight-invocation refusal table (:220, :221). It carries no host, user or absolute component, it is a test input rather than a record of the read, and the tree hygiene rule does not match it — but the plan's prohibition says "no sibling-checkout path quoted anywhere", so it is recorded as finding F3 rather than smoothed over. No committed data row, no packet, no read note and no close record quotes any path |
| P4 | **No edit of `docs/libretro.md`** | ✓ HELD | `git diff --stat 36640efd..HEAD -- docs/libretro.md` → empty; the reconciliation is an appended note in `ROADMAP.md`'s Phase 33 block |
| P5 | **No edit of a frozen or archived record, no rewrite of published history, no tag** | ✓ HELD | the phase's diff touches no `milestones/v0.*-*` file except the new close record; the one history finding is **pinned** (`data/expected/hygiene-history-pinned.ids`, +2 pairs) with a dated note, never rewritten; `git tag --list` → `v0.3.0`, `v0.4.0`, `v0.5.0` and no `v0.7.0` |
| P6 | **No claim minted** (W14′/R12); no tag, digest or golden moved; no compatibility adjective; no owner image, EXEC, GROM or commercial cartridge named (R18); no forbidden spelling in `docs/handoffs.md` | ✓ HELD | `git log 36640efd..HEAD -- data/claims.json data/golden data/expected/claims.ids` → empty; `git ls-files \| grep -iE '\.(bin\|rom\|itv\|cfg\|png\|jpg\|jpeg\|wav\|zip\|dylib\|so\|a)$'` → none; `data/rights/{exec-image,grom-image}.json` unchanged; `grep -niE 'savestate\|exec-image\|grom-image\|game-rom\|cartridge-dump\|commercial-rom' docs/handoffs.md` → no hit; the packet names `exec.bin` and `grom.bin` as **file names** and says the project states nothing about either |
| P7 | **The read took nothing** (`taken: "nothing"`, `tokens: []`), and the sources entry is `capture: reference-only` | ✓ HELD | the rights row's eight keys exactly (`id, item, disposition, basis, source, taken, tokens, note`), `taken: "nothing"`, `tokens: []`; the read note's "What was not read" section: no build, no test, no source beyond the description, no constants table, no vendored byte, no digest, no file copied into this repository; `sources=18` with `refs-verified=3/4` unmoved, i.e. nothing was cached under `refs/` |
| P8 | **No `TBD`/`FIXME`/`XXX` in a phase-modified file** | ✓ HELD | scanned all 51 changed files; the only match is `tools/check/steps/claims.sh:50`'s `mktemp "${TMPDIR:-/tmp}/claims.XXXXXX"` template (a false positive of the same class Phase 32 recorded) |
| P9 | **No absolute or sibling path in any record, comment or commit message** (W28, R6) | ✓ HELD with F3's exception | `grep -rnE '/Users/\|/home/\|/tmp/\|~/\|LibFuturo/'` over the phase directory, the close record, `docs/handoffs.md`, `docs/RIGHTS.md`, `data/rights/libfuturo-interface.json` and `data/sources.json` → the only hits are the plan's own `/tmp/scan.$$` scratch-file names inside a `<verify>` script body (a temp-file template, not a host path, and not matched by the hygiene rule); the research's two relative literals are F3 |

## Behavioral spot-checks (run in this verification's own process)

| Behavior | Command | Result | Status |
|---|---|---|---|
| W12.1's ordering | `git merge-base --is-ancestor b955da92 1398ac6e` | exit 0; and `1398ac6e` is an ancestor of `6be174be` | ✓ PASS |
| the `sources` line | `sh tools/check/steps/sources.sh` | `-- sources pass sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 ledger-ids=9/9 verdict-ids=9/9 rights-joined=9 classes-covered=5/6 sources-selftest=57/57` | ✓ PASS |
| the `manifests` line | `sh tools/check/steps/manifests.sh` | `-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=23 rights-cleared=3` | ✓ PASS |
| the `files` line | `sh tools/check/steps/files.sh` | `-- files pass tracked=3379 binaries-listed=0 rights-pinned=5/5` | ✓ PASS |
| the `text` line | `sh tools/check/steps/text.sh` | `-- text pass docs=69 claim-refs=27` | ✓ PASS |
| the `claims` line | `sh tools/check/steps/claims.sh` | `-- claim pass records=29 claims=29 provisional=28` then `-- claims pass claims=29 provisional=28 handoffs=10` | ✓ PASS |
| the `important-gates` line | `sh tools/check/steps/important-gates.sh` | `-- important-gates pass gates=173 lines=505` | ✓ PASS |
| the tree hygiene (W15) | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3379 hygiene-selftest=3/3`, rc 0 | ✓ PASS |
| the history boundary (W28), **compared as a pair set and never as a count** | `sh tools/hygiene.sh --history --since e7db6980`, then `comm -23` of the scan's pairs against the pin's pairs | `scan=14 pin=41`, and the off-pin set is **empty**. The three Phase 33 commits the scan reports (`7026f019`, `d940235c`, `36640efd`) are all on the pin. Note: the SUMMARY records `pin=40` (finding F1) — the pair-set comparison, which is the claim that matters, holds | ✓ PASS |
| the decision token's spelling, tree-wide | `grep -rnoE 'frontend-decision[[:space:]]*[=:][^ ,\|)]*'` | one value in records (`second-adapter-deferred:D13`); every other hit is a placeholder or a legal alternative | ✓ PASS |
| the read note's outcome token | `grep -cxE 'read-outcome: (…three-way…)'` | **1** | ✓ PASS |
| the toy cascade | `awk` over all 11 toy registries and 10 toy count files, each from its own tree | every figure equals the SUMMARY's table; `EXPECT` = `lines (printed 65, expected 66)` | ✓ PASS |
| the whole gate, `sh` | the orchestrator's run at this head (cited, not re-run: the instruction forbids it and the ~25-minute budget is the orchestrator's) | `gate: PASS steps=38/38 controls=420/420 claims=29 provisional=28 handoffs=10 faults=238/238 … gates=173 lines=505` | ✓ PASS (cited) |
| the whole gate, `dash`, and the two shells' identity | the orchestrator's run, normalised over the three timing families | `PASS`, identical figures | ✓ PASS (cited) |
| the Ubuntu container leg (W16) | the orchestrator's `sh tools/gate-linux.sh` | `gate-linux: exit 0` (Ubuntu 24.04, gcc 13.3.0), exactly four allowed host tokens differing | ✓ PASS (cited) |

**Probe execution:** SKIPPED — this phase ships no `scripts/*/tests/probe-*.sh` and its plan declares none;
it adds no executable mechanism at all. The runnable evidence is the six steps and the gate's own suite,
run above.

## What is genuinely unmeasured

Named as a list, with the evidence that does **not** exist. None of these is a gap: each is a
`review`-discharged record claim, refused as a claim, or handed off.

1. **The interface's shape was read, not independently re-derived.** `read-outcome: not-libretro-shaped`
   rests on the read note, and re-reading the sibling project to check it would be a second read outside
   the rights row this phase committed. What *does* exist is a pre-existing, in-tree corroboration that
   predates this phase: `PROJECT.md`'s project description already characterises LibFuturo's interface as
   "Its experimental C API (instance lifecycle, single content span + config id, 32-bit logical button mask
   sampled at advance start, bounded execution, caller-owned A/V buffers, profile-defined persistence)" —
   i.e. a source API a host links, not a run-time-loadable module. The outcome is also the conservative
   branch: a false `not-libretro-shaped` defers an adapter rather than claiming a capability.
2. **The licence's identity has no second reader.** "Apache License, Version 2.0" is named in the read note
   and echoed in `D-79`; nothing in this tree corroborates it, and by design nothing was copied. Naming a
   licence is a naming fact the `cleared` row permits, and the row's own note states the ledger's limit (it
   cannot decide whether the author of a licence statement had the authority to give it).
3. **The description's *public* availability was not checked.** The `SRC-` row says plainly that no URL was
   fetched and nothing was published-checked, and the read note calls the interface "published" on the
   strength of what the working copy's own description says. C8's `[UNK]` branch is about the absence of a
   description; a description was read, so branch B applies — but the word "public" is review-only.
4. **The decision line is not printed by a step.** It is a `review`-discharged record line (W22), because a
   printed token would have cost a new gate name, a new control, and the whole toy cascade — 174 gates and
   two new ids against room −5.02 (`33-RESEARCH.md` §6.2 priced both branches and recommended this one). A
   stranger checks its three parts separately: the token in `D-79`, `handoffs=10` on the `claims` pass line,
   and the claims pair on the gate summary with its condition.
5. **No frontend was run.** `H30-1` is the row for that act, `evidence: none`, and its precondition (the
   export set, the metadata parse, the stems) is gate-checked so the procedure cannot rot.
6. **No compatibility result of any kind.** `claims=29 provisional=28` is unmoved; this phase mints nothing.
7. **The cost is not measured.** Phase 33's own addition is recorded as owed (frozen 0.08, predicted 0.02);
   the alternated measurement runs the gate shells, which the orchestrator owns. The milestone's charge,
   `4.62 + 3.94 + 2.06 = 10.62` of 5.6 (189.6 %, room −5.02), is arithmetic over three recorded terms.

## What is owed forward

| # | Item | Owner | State at this tree |
|---|---|---|---|
| 1 | **The owner's one cost line** — re-price the 5.6 hard ceiling or record the milestone as over (D-58) | **the owner**, at the close's §1 line | printed as one line in `v0.7.0-MILESTONE-CLOSE.md` §1 and `STATE.md`; **no lever taken and no saving claimed** |
| 2 | **The alternated cost measurement** and this milestone's **push row** in `ci-runs.tsv` | the orchestrator (`tools/ci-record.sh` is executor-forbidden) | owed; the close's `<stage2>` names it |
| 3 | **The close record's six `<stage2>` items** (merged sha, push-run id, the recomputed hosted window, PR/issue counts, the ruleset read, the tag and the prerelease) | the orchestrator's records-close PR | placeholders, each naming its owner |
| 4 | **PR/issue triage** and the **ruleset read** | the orchestrator (`release-readiness.sh --hosted`) | owed; `gh` was never called |
| 5 | **The tag and the release publication** (P8) | the orchestrator/owner | `git tag --list 'v0.7.0'` is empty and `CHANGELOG.md` has no `## [0.7.0]` section, so `READY, NOT PUBLISHED` is the honest word |
| 6 | **`H30-1`** — a real libretro frontend loading the build-only module | **the owner**, from `docs/handoffs.md`'s `## H30-1` section | a ledger row with `evidence: none`; never a phase exit criterion |
| 7 | **`TOOL-14`** (Phase 28, dropped) | the next milestone's roadmap re-triage (D-76) | carried by D-76 |
| 8 | **The `trade-press-teardown` class** | a source-acquisition phase (K1/D-66) | `classes-covered=5/6` |
| 9 | **The pinned history rows** (`7026f019dc`, `d940235ccc`, `36640efd72`) | **the owner**, who may veto the disposition and choose a rewrite | pinned with two dated notes; the pair set is clean |
| 10 | **The seven record findings below** (F1–F7) | the next milestone's re-triage | each is a one-line record correction; none moves a count, a gate, a token or a claim |

## Findings that do not change the verdict

| # | Finding | Severity | Why it is not a gap |
|---|---|---|---|
| F1 | **`33-01-SUMMARY.md`'s deviation 2 records `scan=14 pin=40`; the pin holds 41 pairs at that commit.** The pin was 39 after Task 1 and gained **two** pairs in the same commit that wrote the SUMMARY (`git show <c>:data/expected/hygiene-history-pinned.ids \| awk '!/^#/ && NF' \| wc -l` → 39 at `b955da92`, 41 at `f42fc387`) | ℹ️ Info — a quoted figure that disagrees with its file | the claim the sentence exists to support — the `comm -23` of the scan's pair set against the pin's pair set is **empty** — is true and re-derived here (`scan=14 pin=41`, off-pin empty). The SUMMARY itself says to compare the **pair set**, never a count, which is exactly why the stale figure is harmless. Recorded rather than reused, per the project's recompute rule |
| F2 | **The close record and `STATE.md` quote `tracked=3377` / `hygiene-files=3377`; the tree prints 3379** | ℹ️ Info — a figure true for a named tree | `git ls-tree -r --name-only ef742635 \| wc -l` → **3377**: the close was written at `ef742635`, and the close record and the SUMMARY landed in the commit after it. Accurate for the tree it names; recorded so the figure is not reused as today's |
| F3 | **`33-RESEARCH.md` quotes the relative sibling path `../libfuturo/src/api.h` twice** (:220, :221), as the constructed near-miss in the eight-invocation refusal table | ℹ️ Info — a pre-existing literal in a research record | it carries no host, user or absolute component; it is a **test input** proving a predicate can fail (lesson 34's two limbs), not a record of where the material is; the tree hygiene step — the rule's own mechanism — passes; and no committed data row, packet, read note or close record quotes any path. The plan's "no sibling-checkout path quoted anywhere" limb is nonetheless breached in the letter, so it is recorded and owed a one-line correction |
| F4 | **The W22 `review` row `33-RESEARCH.md` §6.2 recommended for the `frontend-decision` line is not written** as a `gate`/`review`/`none` rule row with a pointer — the shape `ROADMAP.md`'s Phase 32 block set for its two mechanism-less rules | ℹ️ Info — a missing statement of the discharge tier, not a missing record | the discharge itself is satisfied: `D-79` is a committed, dated `### Delegated decisions` row, which is W22's `review` requirement ("a committed record plus a dated line in it"). The decision line is also named as a `review`-discharged record in the research and the plan, so nothing is claimed as gate-checked that is not |
| F5 | **`.planning/MILESTONES.md`'s heading reads `v0.7.0 … — SHIPPED 2026-12-01 (closing)`** while the same section's last sentence reads `Release: READY, NOT PUBLISHED: blocked by P8`, and no `v0.7.0` tag exists | ℹ️ Info — a record word that overstates the release state | the section corrects itself in place, and the authoritative record (`v0.7.0-MILESTONE-CLOSE.md` §5) says NOT PUBLISHED. This is the only place in the phase's records where a word claims more than the tree shows; it is a one-word correction |
| F6 | **`REQUIREMENTS.md`'s FE-03 evidence cell says the token and `handoffs=10` are "both from the `claims` pass line"** | ℹ️ Info — an evidence cell that misdirects one of its two readers | only `handoffs=10` is on that line; `frontend-decision=` is a `review`-discharged record line, exactly as `33-RESEARCH.md` §6.2 priced it. The cell then states the token's real home (`D-79`), so a stranger is not left without a pointer |
| F7 | **Bare `claims=29 provisional=28` appears inside the SUMMARY's unmoved-figures list (:158) and inside verbatim step output** (:215, the close :97) | ℹ️ Info — W14′ applied strictly | W14′ asks a **claim line** to carry the condition, and every claim line in this phase does: the SUMMARY's tier sentence (:277), the close's tier sentence (:67) and exit line (:203), `STATE.md` (:1302) and `MILESTONES.md` (:265). The bare occurrences are an enumeration of unmoved counts and a quoted tool line — the same shape Phase 32's accepted register carried |

## Anti-patterns found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | `TBD`/`FIXME`/`XXX` in any phase-modified file | none found | P8's scan (one `mktemp` template is a false positive) |
| — | — | stub shapes (`return null`, hardcoded empty props, `=> {}`, "not yet implemented") | none found | no code is delivered; this phase's artifacts are records, and each names the file or step that reads it |
| `33-RESEARCH.md` | 220, 221 | a relative sibling-checkout path used as a refusal near-miss | ℹ️ Info | F3 — no host component, no data row affected, hygiene green |

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| FE-03 | 33-01 | the second frontend is decided by a bounded read of its interface and licence **before any use** — one `SRC-` id, one rights row, one decision line with its reversal; the outcome is `served-by-the-conforming-core` or `second-adapter-deferred` on D-13's condition; the real-RetroArch session is a handoff row with `evidence: none` whose precondition is gate-checked, never a phase exit criterion | ✓ SATISFIED | `frontend-decision=second-adapter-deferred:D13` (truth 2), `handoffs=10` on the `claims` pass line (truth 4), the ancestry proof (truth 1), `H30-1` and its three cited precondition ids (truth 5), `sources=18`, `rights=23 rights-cleared=3`, `gates=173 lines=505` (truths 6–7). The read's authorisation, `SRC-libfuturo-interface` and `libfuturo-interface`, both land at `b955da92`, an ancestor of the read note's `1398ac6e` |

**Orphaned requirements:** none. `REQUIREMENTS.md`'s traceability table maps exactly one requirement to
Phase 33 (`FE-03`), and the phase's one plan declares `requirements: [FE-03]`. The requirement's own
checkbox is left `- [ ]` while the traceability row reads `Complete` — the same shape `FE-02` carries from
Phase 32, i.e. this file's convention, and the table is the authority.

**A boundary correction a reader must carry.** ROADMAP success criterion **(3)** — "`docs/libretro.md`
names what is **unmeasured**" — was landed by plan **32-03**, not here: the page was written complete,
including `## What is unmeasured`, and this phase appended **zero** lines to it (truth 8). A14's contents
list named that list as Phase 33's; the reconciliation is an **appended dated note** in the ROADMAP's
Phase 33 block, never an edit of A14's row. The same note reconciles A14's other absent content — "the
precondition case" — which the three existing `runner-process.libretro.*` ids already provide.

## The four evidence-tier sentences, in `v0.7.0-scoping-frontends.md` §4.5's order

1. **Every artifact of this phase is evidence tier `none`.** A registry row, a rights row, a decision line,
   a handoff row, a packet section and a close record are **records**; a record is not evidence. This is
   the milestone's ceiling (`GUARDRAILS-v0.7` §3) and nothing here raises it.
2. **An adapter passing its own harness is not a compatibility claim.** This phase ran no adapter and no
   harness: it read one interface description and one licence name, and decided **not** to build a second
   adapter. Agreement between a project and its own records is `deterministic-repeatability` at best, and
   "shared-core agreement is not an independent oracle" (`AGENTS.md`).
3. **`installed-host-behavior` is unreachable**, because nothing is installed (`D-35`/`D-49`): the module
   and its metadata file are build-only non-members (`binaries-listed=0`, `prefix-files=11` unmoved).
4. **`playable-guest-progress` and `measured-hardware` are unreachable**, because no owner content runs
   (`D-11` `not-performed`) and no hardware is measured (`D-10` `not-performed`). `H30-1` is the row for the
   one act that could touch the first of those, and it is `evidence: none`.

`claims=29 provisional=28` therefore stays unmoved, printed with its condition on the same line (W14′):

`claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no handoff resolves`

## Gaps Summary

**No gaps.** All five ROADMAP success criteria, all 10 merged must-have truths and all nine prohibitions
resolve to VERIFIED or HELD at `f42fc387`, each with a command or a committed file behind it, and the exit
line's three tokens were **reproduced by this verification's own runs** rather than quoted from the
SUMMARY.

What this phase actually had to get right, and did: **the order** — the rights row and the `SRC-` id are an
ancestor of the read, and the read is an ancestor of the decision, proved with `git merge-base
--is-ancestor` in this shell and not asserted in prose; **the token** — one `read-outcome:` line from a
closed three-way set, one `frontend-decision=` value with one spelling, and a deferral whose reason is
D-13's own committed condition ("Not before a real consumer exists", `ROADMAP.md:276`) rather than a
preference; **the branch** — a description existed, so C8's `[UNK]` branch was not taken, the record says
so, and the branch's already-spent fallback is not claimed; **the row** — `H30-1` with `evidence: none`,
five mirrors that each still plant their own defect, and a packet that **cites** the three gate-checked
`runner-process.libretro.*` ids instead of buying a fourth case for the same artifact; and **the
arithmetic** — five declared deltas and 22 unmoved figures, each recomputed from its own file at both the
start commit and this head.

Two things a reader must not take from this report. First, **`10/10` certifies the must-have set as
planned**: that the records are ordered, spelled, counted and owned as the phase promised. It certifies
**nothing** about LibFuturo, about any frontend, or about the machine — the read's finding is a
`review`-discharged record claim with one in-tree corroboration (`PROJECT.md`'s pre-existing
characterisation of the same interface) and no independent oracle, and the licence's identity has no second
reader at all. That is what tier `none` means. Second, **the milestone is over its ceiling** at 10.62 of
5.6 hosted cpu-s (189.6 %, room −5.02), no lever from the pre-committed set remains, and the act available
is the owner's one re-pricing line — recorded, not decided, and not a verification gap.

The seven findings (F1–F7) are record defects of one line each: a stale `pin=40`, a `3377` true for an
earlier tree, two relative sibling-path literals in a research refusal table, an unwritten W22 `review`
row, a `SHIPPED` heading over a `NOT PUBLISHED` release line, an evidence cell that says "both" where only
one figure comes from the line it names, and a bare claims pair inside an enumeration. None of them moves a
count, a gate, a token, a claim or a truth; each is owed to the next milestone's re-triage, and none was
smoothed over.

---

_Verified: 2026-12-01T22:48:43Z at `f42fc387`_
_Verifier: Claude (gsd-verifier)_
