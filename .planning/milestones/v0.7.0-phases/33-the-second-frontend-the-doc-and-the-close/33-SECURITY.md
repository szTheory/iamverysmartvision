---
phase: "33"
slug: "the-second-frontend-the-doc-and-the-close"
status: verified
threats_verified: "8/8"
threats_open: 0
asvs_level: 1
block_on: high
created: "2026-12-01"
register_authored_at_plan_time: true
record_findings: 1
audited_at: "fa4098dea011ea233470941131870740dd548d06"
---

# Phase 33 — Security

> `33-01-PLAN.md` authored a `<threat_model>` at plan time: **seven numbered threats** (`T-33-01`…`T-33-07`)
> plus one `T-33-SC` supply-chain row. This audit **verifies that each declared mitigation exists in the
> tree**; it does not scan for new vulnerabilities. ASVS level 1, `security_block_on: high`
> (`.planning/config.json:49-51`), so only an open threat at or above `high` would count toward
> `threats_open`.
>
> **This phase adds records, not code.** Its threats are therefore *record-integrity* and *rights-ordering*
> threats, and "the mitigation exists" means a checker, a pin, a vocabulary or a commit boundary — not a
> branch in a reader. Where a check could be executed it **was** executed in this audit's own process; where
> it is structural (an ancestry proof, a commit's contents, a pin's both-direction refusal) the command is
> named and its output is quoted. **Nothing below is taken from `33-01-SUMMARY.md` or `33-VERIFICATION.md`**
> — both were read, and both are cited only where this audit confirmed them independently.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| the sibling project → this repository | untrusted material crosses here; before `b955da92` nothing may cross, and after it only a **description** may — never a byte, a path or a digest | a description of an interface's shape, and a licence's name |
| the rights ledger → a later citation | a one-word `cleared` edit grants the right to *name* an item; the `basis` limb is the only thing between that and an unrecorded decision | a disposition, a basis id, a token list |
| `data/expected/handoffs.ids` → `tools/check/steps/claims.sh` | the ledger is the inventory; the step pins the row set and every disposition a second time, so the ledger cannot be edited away with it | 10 rows, four tokens each |
| `.planning/REQUIREMENTS.md` → `data/expected/important-gates.ids` | the accepted set is **derived** from the traceability table, so a `Complete` flip and a registry row are one authority input | one status cell, one registry line |
| a record → a reader | a count, a decision token or a release line that disagrees with the file it came from is untrusted output, not a formatting choice | printed figures, one token |
| the close record → the owner's release decision | the close states the ceiling arithmetic and the blocker; it never re-prices and never publishes | one release line, one checkpoint word |

---

## Threat Register

| Threat ID | Category | Severity | Disposition | Mitigation (as declared) | Where it exists (verified here) | Status |
|-----------|----------|----------|-------------|--------------------------|----------------------------------|--------|
| T-33-01 | Repudiation | high | mitigate | the `SRC-` id and the rights row land in a commit that is an **ancestor** of the read note's commit, proved by `git merge-base --is-ancestor` and not in prose (W12.1) | executed: `git merge-base --is-ancestor b955da92d0beee80680f84ad13c4efcb71c0420d 1398ac6ee977124ef1c008ce5b57436fc6e573f0` → **exit 0**; `… 1398ac6ee… 6be174bec763a2eacc299197edd75ca37cb30895` → **exit 0**. The row set is real, not asserted: `git cat-file -e b955da92:…/33-01-READ.md` → **absent**, and `git show 1398ac6e:.planning/PROJECT.md \| grep -c D-79` → **0**. The authorisation is `data/rights/libfuturo-interface.json:1-10` and `data/sources.json:261-274`, landed in `b955da92`; the read is `.planning/phases/33-the-second-frontend-the-doc-and-the-close/33-01-READ.md:16` | **VERIFIED** |
| T-33-02 | Information disclosure | high | mitigate | `capture: reference-only` refuses `local_path`, `sha256` and `size_bytes` **by name** and demands a note that explains why nothing is hashed; `tokens: []`; R18 plus `binaries-listed=0` plus the naming scan hold the rest | `tools/check/kinds/source.cmake:63-83` — the branch `gate_fail(source-format "<id>/sha256")` at `:65`, `/size_bytes` at `:68`, `/local_path` at `:71`, and `source-reference-only-unexplained` when the note does not contain `hash` (`:74-82`). The tree's own row: `data/sources.json:266-272` (`capture: reference-only`, all three `null`), `data/rights/libfuturo-interface.json:7-8` (`taken: "nothing"`, `tokens: []`). Executed: `-- manifests pass … rights=23 rights-cleared=3`, `-- files pass … binaries-listed=0 rights-pinned=5/5` (so `tokens: []` added no refused spelling), `-- sources pass sources=18 refs-verified=3/4` (a `reference-only` row increments neither side). The naming scan covers 12 pages, `tools/check/rights-lib.cmake:447-451`, with its own live control `tools/check/controls/rights-naming-ledger-pages/` | **VERIFIED** |
| T-33-03 | Repudiation | high | mitigate | the decision token is a closed one-to-one map from a single `read-outcome:` line; the reversal is on the same `PROJECT.md` row; C8's `[UNK]` branch was declared at the opening; `D-79` states that a read is not a consumer | executed: `grep -cxE 'read-outcome: (libretro-shaped\|not-libretro-shaped\|no-public-description)' 33-01-READ.md` → **1** (`:16`); the only other occurrence in the note is the sentence naming that line (`:53`). The decision: `.planning/PROJECT.md:424` — one row whose first cell carries `frontend-decision=second-adapter-deferred:D13` and whose **second cell is the reversal**; the evidence cell `.planning/REQUIREMENTS.md:90`. Tree-wide, `served-by-the-conforming-core` occurs only where it is a *declared alternative* (`.planning/ROADMAP.md:46,513`, the plan's branch A, `33-CONTEXT.md`, `33-RESEARCH.md`, `33-VERIFICATION.md`) and in no landed decision record. A scan for a positive compatibility adjective (`compatible\|compatibility\|works with\|tested with\|certified`) over the note, the close, the rights row, `docs/RIGHTS.md` and `docs/handoffs.md` returns **only negations** ("offers no compatibility toward …") | **VERIFIED** |
| T-33-04 | Tampering | high | mitigate | `claims.sh` pins `HANDOFF_IDS` and `HANDOFF_DISP` in both directions, all five control-tree copies move in the same commit, and the four `claims-handoff-*` controls refuse the complementary findings | `tools/check/steps/claims.sh:43` (`HANDOFF_IDS`, ten ids ending `H30-1`) and `:47` (`HANDOFF_DISP`); the both-directions `awk` at `:84-111` (`duplicate id`, `disposition`, `unknown id`, `missing id`) and the count printed from the file at `:113-117`. The row: `data/expected/handoffs.ids:50`. **All five mirrors carry it**: `tools/check/controls/_good/tree/data/expected/handoffs.ids:15` and the four overlays. Executed in this audit, one work dir per control over a fresh `_good/tree`: `claims-handoff-id-missing` → `claim-handoff-row: missing id D11`; `-id-extra` → `unknown id X-1`; `-disposition` → `disposition D10 is handed-off, pinned not-performed`; `-id-duplicate` → `duplicate id D11` — each matching its own `EXPECT` exactly, exit 1. **And the row this phase added is the one the mechanism protects**: deleting `H30-1` from a copy of the good tree prints `-- FAIL claim-handoff-row: missing id H30-1`, exit 1 | **VERIFIED** |
| T-33-05 | Repudiation | high | mitigate | `important-gates` derives the accepted set from the traceability table and refuses **both** directions, so the flip and the row are one commit; the mechanism id resolves; `FE-03` is in no exclusion ledger | `data/expected/important-gates.ids:1252` — `claims control claims-handoff-id-missing FE-03`, under the **existing** `claims` gate name; the mechanism resolves at `data/expected/controls/claims.ids:6`; `grep -c FE-03 data/expected/important-gates-excluded.ids` → **0**. Executed on scratch copies of `.planning/` + `data/expected/`: registry row present but `FE-03` not `Complete` → `-- FAIL important-gates-unknown-id: line 1252`; `FE-03` `Complete` with the row deleted → `-- FAIL important-gates-complete-uncovered: FE-03` (with `important-gates-count-stale` and `-uncovered-gate`); restored → `-- important-gates pass gates=173 lines=505`. Both directions live | **VERIFIED** |
| T-33-06 | Tampering | medium | mitigate | every toy figure is recomputed from **its own** tree, and `run-controls.sh`'s DEVIATION mechanism refuses an undeclared difference in both directions | executed in this audit, independently of the step: for each of the **10** `important-gates-count.ids` copies, the registry beside it was recomputed (`awk` over non-comment rows, distinct first field / row count) and compared — **all 10 agree** (`_good` 60/66; `bad-req-phase5` 60/67; `bad-req-phase6` 60/67; `req-uncovered-phase5` 60/65; `req-uncovered-phase6` 59/65; `req-uncovered-phase7` 59/65; `uncovered-gate` 60/65; `unknown-id` 60/67; `unknown-id-phase5` 60/67; `unknown-id-phase6` 60/67). The both-direction contract is `tools/check/run-controls.sh:1-20` (`control-toy-drift` / `control-deviation-unused`); the inventory is **420** rows and there are **421** control directories (420 + `_good/tree`), so no control was added by this phase | **VERIFIED** |
| T-33-07 | Denial of service | low | **accept** | the readers are already hardened (W21/F-12) and this phase adds **no reader** | `tools/check/steps/claims.sh:53` (`[ ! -e ]` → `no ledger`) and `:57` (`[ ! -f ] \|\| [ ! -r ]` → `unreadable`) before any `awk`; the rights and ledger readers stat-then-open in `sources-ledger.cmake`. The limb is exercised in both directions by the `sources` step's own selftest — `tools/check/steps/sources.sh:781-786` (planted FIFO), `:926-955` (a FIFO must print `fifo-refused=1` **and** its named refusal; a regular file must print `fifo-refused=0`) — and the step printed `sources-selftest=57/57` in this audit. Accepted, not mitigated further: see **AR-33-01** | **VERIFIED** (accepted risk AR-33-01) |
| T-33-SC | Tampering | high | mitigate | no package manager is invoked and no dependency is added | `git diff --stat 36640efd..fa4098de -- package.json package-lock.json requirements.txt Cargo.toml Cargo.lock pyproject.toml vendor/ CMakeLists.txt tests/CMakeLists.txt host/CMakeLists.txt` → **empty**. The phase range's non-record files are `tools/check/steps/claims.sh` (an **edit**) plus 28 toy mirror files and one `EXPECT`; `git diff --name-status` shows five additions and **not one** under `tools/check/steps/` or `tools/check/controls/<new>/`. `ls tools/check/steps/*.sh \| wc -l` → **38**, unmoved (I15) | **VERIFIED** |

*Severity order: critical > high > medium > low. With `block_on: high`, only an open `high` or `critical`
threat counts toward `threats_open`.*

**Composition of the count:** 7 numbered threats + 1 supply-chain row = **8 verified, 0 open, 0 gaps**.

---

## The seven limbs the dispatch named, one by one

| # | What had to be true | Evidence | Verdict |
|---|---------------------|----------|---------|
| 1 | the rights row and the `SRC-` id **precede** the read, proved by ancestry and not by prose | `git merge-base --is-ancestor b955da92 1398ac6e` → 0; `1398ac6e 6be174be` → 0; the note is **absent** at `b955da92`; `D-79` is **absent** at `1398ac6e` | ✓ |
| 2 | the read took **nothing** — `taken: "nothing"`, `tokens: []`, no vendored byte, no copied constant, `capture: reference-only` with no `local_path` | `data/rights/libfuturo-interface.json:7-8`; `data/sources.json:266-272` (three nulls); `git show --stat 1398ac6e` = **1 file, +55** (the note only); no 32+ hex digest and no path shape in the note; `binaries-listed=0`, `refs-verified=3/4` unmoved | ✓ |
| 3 | no absolute, sibling, home or scratch path in any record, and no licence text transcribed | `sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3381 hygiene-selftest=3/3`, rc 0. A scan for `/Users/`, `/home/`, `/tmp/`, `/private/`, `~/` over the phase directory, the close record, `docs/handoffs.md`, `docs/RIGHTS.md`, the rights row and `data/sources.json` returns only the plan's own `/tmp/scan.$$` temp-file **template** inside a `<verify>` body (not a host path, and not matched by `tools/hygiene.sh`'s `HOME_PATH`/`HOME_NEW` rules at `:36,58`). The research record's quoted path was rewritten to a **title-only** reference at `33-RESEARCH.md:1208-1219` and the commit that still carries the shape is pinned. Licence: the note **names** "Apache License, Version 2.0" (`33-01-READ.md:31`) and a scan for `Licensed under the Apache`, `TERMS AND CONDITIONS`, `Licensor` finds **nothing** — no text was transcribed | ✓ |
| 4 | the decision token cannot be read as a compatibility claim (tier `none`, `claims=29 provisional=28`) | executed: `-- claim pass records=29 claims=29 provisional=28` then `-- claims pass claims=29 provisional=28 handoffs=10`. The close prints the tier sentence with its condition on the same line (`v0.7.0-MILESTONE-CLOSE.md:67`) and states "every artifact of this milestone is evidence tier **none**" (`:69-72`); the exit line `:203` carries the one recorded token. No positive compatibility adjective anywhere (see T-33-03) | ✓ |
| 5 | `H30-1` is `evidence: none` and its precondition is gate-checked, so it cannot rot into naming a symbol the build does not produce (W27) | `data/expected/handoffs.ids:50` (`H30-1 handed-off evidence: none`); the packet `docs/handoffs.md:195-226` names `exec.bin`/`grom.bin` as **file names** and cites three existing ids as its precondition (`:224`). Those ids exist and read the **built** artifact: `data/expected/tests/runner-process.ids:343` (`.exports`), `:344` (`judge.libretro-symbols`), `:487` (`.info`, whose stem is compared to the module's own built filename). Executed: `ctest --preset dev -R '^runner-process$'` → **Passed 43.62 s**, with `# -- libretro-abi exported=25/25 extra=0 missing=0`, `ok 140 runner-process.judge.libretro-symbols`, `# -- libretro-info keys=17/17 unknown=0`, `# -- libretro-cases=11/11 negative=2`. The names are the build's names: `host/CMakeLists.txt:87-99` (`OUTPUT_NAME ivs_retro_libretro`, `PREFIX ""`, `SUFFIX .dylib/.so`) and `build/release/host/ivs_retro_libretro.dylib` exists. No second case was built | ✓ |
| 6 | the handoff row's five mirrors each still plant their own defect, so the mechanism is live | all five copies carry the row (`_good/tree:15` + the four overlays); the four controls were **re-run** in this audit and each printed exactly its own `EXPECT` (see T-33-04); and a good-tree copy with `H30-1` deleted fails on the good-tree path too (`missing id H30-1`) | ✓ |
| 7 | the close claims nothing that was not run — the container leg and both shells are recorded with their pass lines | the close record **refuses** to claim them: `v0.7.0-MILESTONE-CLOSE.md:83-89` records the container gate as "**not run by this plan's executor** … owed and owned", names the owner, the log-copied-first rule and the four expected token differences, and `:91-92` says the two shells are likewise the orchestrator's. Its own measured list (`:93-101`) is what an executor can measure, and its release line `:160` is `READY, NOT PUBLISHED: blocked by P8` — no tag, no publication claimed (`git tag --list 'v0.7.0'` prints nothing). The three runs are recorded **with their pass lines, and attributed**, in `33-VERIFICATION.md:9` and `:139-141` (`gate: PASS steps=38/38 controls=420/420 …`, `dash` identical, `gate-linux: exit 0` Ubuntu 24.04 gcc 13.3.0) — "cited and not re-run here", which is the honest form | ✓ |

---

## Executed evidence (this audit, at `fa4098de`)

Every line below was produced by this audit's own process. Scratch trees were built under `mktemp -d` and
removed; **no tracked path was written except this file**.

| # | Command (abridged) | Output | Threat |
|---|--------------------|--------|--------|
| 1 | `git merge-base --is-ancestor b955da92 1398ac6e` / `… 1398ac6e 6be174be` | exit **0** / exit **0** | T-33-01 |
| 2 | `git cat-file -e b955da92:…/33-01-READ.md`; `git show 1398ac6e:.planning/PROJECT.md \| grep -c D-79` | absent; **0** | T-33-01 |
| 3 | `sh tools/check/steps/sources.sh` (FILELIST from `git ls-files --cached --others --exclude-standard`, the gate's own recipe) | `-- sources pass sources=18 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 … rights-joined=9 fifo-refused=0 classes-covered=5/6 … sources-selftest=57/57` | T-33-02, T-33-07 |
| 4 | `sh tools/check/steps/manifests.sh` | `-- manifests pass manifests=11 effective-yes=8 effective-no=3 rights=23 rights-cleared=3` | T-33-02 |
| 5 | `sh tools/check/steps/files.sh` | `-- files pass tracked=3381 binaries-listed=0 rights-pinned=5/5` | T-33-02 |
| 6 | `sh tools/check/steps/claims.sh` | `-- claim pass records=29 claims=29 provisional=28`; `-- claims pass claims=29 provisional=28 handoffs=10` | T-33-04 |
| 7 | `sh tools/check/steps/important-gates.sh` | `-- important-gates pass gates=173 lines=505` | T-33-05, T-33-06 |
| 8 | `sh tools/check/steps/text.sh` | `-- text pass docs=69 claim-refs=27` | T-33-03 |
| 9 | the four `claims-handoff-*` controls, one work dir each (`cp -R _good/tree`, overlay, own filelist, step run) | `missing id D11` / `unknown id X-1` / `disposition D10 is handed-off, pinned not-performed` / `duplicate id D11` — each equal to its `EXPECT`, exit 1 each | T-33-04 |
| 10 | a good-tree copy with the `H30-1` line deleted | `-- FAIL claim-handoff-row: missing id H30-1`, exit 1 | T-33-04 |
| 11 | `important-gates.sh` on a scratch `.planning/` + `data/expected/`, `FE-03` de-`Complete`d | `-- FAIL important-gates-unknown-id: line 1252` | T-33-05 |
| 12 | the same, `FE-03` `Complete` and the registry row deleted | `-- FAIL important-gates-complete-uncovered: FE-03` + `important-gates-count-stale: lines (printed 504, expected 505)` + `important-gates-uncovered-gate: FE-03` | T-33-05 |
| 13 | the same, restored | `-- important-gates pass gates=173 lines=505` | T-33-05 |
| 14 | the 10 toy count files, each recomputed from the registry beside it | all **10** agree; `gates` unmoved in every tree, `lines` +1 in every tree | T-33-06 |
| 15 | `IVS_TEST_OUT_DIR=$(mktemp -d) ctest --preset dev -R '^runner-process$'` | `1/1 Test #22: runner-process … Passed 43.62 sec`; `# -- libretro-abi exported=25/25 extra=0 missing=0`; `ok 140 runner-process.judge.libretro-symbols`; `# -- libretro-info keys=17/17 unknown=0`; `# -- libretro-cases=11/11 negative=2` | T-33-05's precondition (W27) |
| 16 | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3381 hygiene-selftest=3/3`, rc 0 | T-33-02, limb 3 |
| 17 | `grep -cxE 'read-outcome: (…three-way…)' 33-01-READ.md` | **1** | T-33-03 |
| 18 | a tree-wide token scan and a compatibility-adjective scan | one recorded spelling `second-adapter-deferred:D13`; every other `served-by-the-conforming-core` hit is a declared alternative; every adjective hit is a negation | T-33-03 |
| 19 | `git diff --stat 36640efd..fa4098de -- <manifests and CMake files>`; `ls tools/check/steps/*.sh \| wc -l` | empty; **38** | T-33-SC |
| 20 | `git diff --name-status 36640efd..fa4098de \| grep '^A'` | five additions: the close record, the read note, the summary, the verification record, `data/rights/libfuturo-interface.json` — **no** step, control, fault, golden or binary | T-33-SC, R17/I15 |

---

## ASVS notes

**V1 — Architecture, design and threat modelling (level 1).** The register was authored at plan time, before
the work, with a named boundary table and a severity per row; every row resolves to a mechanism this audit
could name, and the one row whose mechanism is a *commit boundary* (T-33-01) is discharged by an ancestry
command rather than by a sentence. The phase's architecture claim — that a read's authorisation precedes the
read — is the only design decision it makes, and it is the one thing the tree can prove.

**V5 — Validation, sanitization and encoding (level 1).** Mostly Phase 32's: this phase introduces no
untrusted *input* path, no parser and no reader. The one new input file it adds,
`data/rights/libfuturo-interface.json`, is validated by a closed key set and a three-word disposition
vocabulary (`tools/check/rights-lib.cmake:71-136`, `:211`), by a blank refusal (`:249`), by a token-format
rule (`:267`), and by the `cleared` basis limb that refuses a `cleared` row naming no recorded decision
(`:239`). The registry row is validated by `tools/check/schema/source.txt:30` (`capture
^(hashed|reference-only)$`) and by the branch at `kinds/source.cmake:63-83`. Nothing is emitted into a markup
or query context, so no encoding applies.

**V7 — Error handling and logging (level 1).** Every refusal this phase's records flow through is a **named**
token (`source-format: <id>/<field>`, `rights-cleared-unexplained: <slug>`, `rights-doc-row: <id>`,
`claim-handoff-row: missing id …`, `important-gates-complete-uncovered: <REQ>`, `important-gates-unknown-id:
line <n>`, `control-toy-drift`), and no reader reports a defect twice (`rights-lib.cmake:336-339` says so
explicitly). The one place a figure is asserted without its file behind it is **F-33-01** below — a prose
tally in the close record, one off, in a record that also prints the correct mechanism-backed figure on the
same page.

**V8 — Data protection (level 1).** No third-party material entered a tracked path: the rights row says
`taken: "nothing"` with an empty token list, the registry row is `reference-only` with `sha256`,
`size_bytes` and `local_path` all `null`, `binaries-listed=0`, `refs-verified=3/4` unmoved, the read's commit
is one file and fifty-five lines of prose, and the note carries no path and no digest. The licence is
**named** and not transcribed. This is the strongest limb of the phase, because it is the one its own subject
matter is about.

**V11 — Business logic (level 1).** W12.1's ordering is a business rule, and it is enforced by two
mechanisms rather than by a sentence: the commit ancestry (proved) and the ledger's `basis` limb, which
refuses a `cleared` disposition whose basis is not a row of `.planning/PROJECT.md`'s decision table
(`rights-lib.cmake:224-252`; `| D-77 |` is present, counted **1**). A rights row that landed after the bytes
it governs could not be undone, which is why the order is checked rather than trusted.

**V14 — Configuration and dependencies (level 1).** No dependency was added, no manifest was touched
(T-33-SC), no step was added (`steps=38`), no control was added (420 inventory rows over 421 directories
including `_good/tree`), and no fault, golden, prefix file or binary moved. The phase's only executable
change is an **edit** of `tools/check/steps/claims.sh` adding one id and one disposition to two pinned lists.

---

## Record findings

| ID | Finding | Where | Severity | Status |
|----|---------|-------|----------|--------|
| **F-33-01** | **A prose tally in the close record disagrees with the file it came from.** The reconciliation row says "eight `handed-off`" and then lists **seven** ids (`H7-1`, `H7-2`, `H8-3`, `H16-1`, `H16-2`, `H16-3`, `H30-1`). `awk '!/^#/ && NF {print $2}' data/expected/handoffs.ids \| sort \| uniq -c` → `7 handed-off`, `3 not-performed`, total 10. The id list and the printed `handoffs=10` are both correct; only the word "eight" is wrong. This is a W11 defect (a count with no file named behind it) in the phase whose subject is exactly that class of defect. It is **not** a threat gap: T-33-04's mitigation is the printed, pinned, both-direction-checked figure, and that figure is right. | `.planning/milestones/v0.7.0-MILESTONE-CLOSE.md:152` | low (record integrity) | **OPEN — correction owed to the orchestrator**; below `block_on: high`, so it does not count toward `threats_open`. This audit may write only this file, so it records the defect rather than editing the close record |

**No unregistered threat flags.** `33-01-SUMMARY.md` carries no `## Threat Flags` section, `33-VERIFICATION.md`
carries none either, and this audit found no new attack surface: the phase's only executable change adds one
id and one disposition to two pinned lists, and the two new data files are a registry row and a ledger row.
The closest thing to new surface — `claims.sh`'s two variables growing — is the *same* surface T-33-04
declares, with the same four refusals.

---

## Accepted Risks Log

| Risk ID | Threat Ref | Severity | Rationale | Accepted By | Date |
|---------|------------|----------|-----------|-------------|------|
| **AR-33-01** | T-33-07 | low | The readers this phase's records flow through stat before they open (`claims.sh:53,57`; `sources-ledger.cmake`'s `file(SIZE)`-then-`test -f`), and this phase **adds no reader**, so the hang surface is exactly the one Phase 32 hardened. The limb is exercised in both directions by the `sources` step's own selftest (`sources.sh:781-786`, `:926-955`; `sources-selftest=57/57`), which plants a FIFO and requires both the named refusal and `fifo-refused=1`, then plants a regular file and requires `fifo-refused=0` — so the counter cannot pass vacuously. Accepted rather than mitigated further because the remaining exposure is a non-regular file at a *new* rights or ledger path, and the classification that refuses it is shared, not per-row. Below `block_on: high`. | delegated (`.planning/AUTONOMY.md`; the plan recorded the acceptance at plan time and this audit confirms the mechanism exists and is exercised) | 2026-12-01 |

---

## Residual Risks

| ID | Risk | Severity | Where it stands |
|----|------|----------|-----------------|
| RR-33-01 | **Three of `reference-only`'s four refusals have no planted control.** The note limb is planted (`tools/check/controls/sources-reference-only-unexplained/` → `FAIL source-reference-only-unexplained: SRC-bsr-2609`), but no control tree carries a `reference-only` row with a non-null `sha256`, `size_bytes` or `local_path`, so those three `gate_fail` calls at `kinds/source.cmake:65,68,71` are code-present and unexercised by a stand-in. The **accept** limb does run on the real row (the tree's own `SRC-libfuturo-interface` passes the same branch). | low | Mitigation is present and read in the file that judges it (ASVS L1's bar). A planted control is a one-directory addition; R17 forbids adding one mid-milestone, so it is recorded for the next milestone's control set rather than added here. |
| RR-33-02 | **Nothing in the gate maps `read-outcome:` to the decision token.** The one-to-one map is enforced by `grep -cxE` **once**, in Task 2's verify, and by a reader afterwards. A later edit could change the note's outcome line or `D-79`'s token and the other half would not move. | low | `33-01-READ.md:53` states the derivation and `PROJECT.md:424` states the token; the `text` step's claim-word tripwire does not see either. Bounded by the fact that both are frozen records and a change to either is a visible diff in a one-line row. |
| RR-33-03 | **The read's outcome is a human judgement about a description, and no tool here can re-derive it.** The sibling project's page was not fetched into this repository (by design — that is what `taken: "nothing"` means), so a misreading is unfalsifiable from inside this tree. | low | The exposure is a *wrong decision*, never a rights breach: no byte, digest, path or licence text crossed, and the reversal names three observable triggers (a public description of a loadable module, a consumer the owner names, a real frontend's observed behaviour). |
| RR-33-04 | **The reversal is prose in the same row, with no mechanism behind it.** If a later edit dropped `D-79`'s second cell, no gate would notice — `glossary.sh` reads `PROJECT.md` for terms, not for reversal cells. | low | The row is one Markdown table row and the diff that removed the cell would be a one-cell deletion in a frozen decision table; `rights-cleared-unexplained` would still pass, because the *basis id* survives. Recorded rather than mitigated. |
| RR-33-05 | **`handoffs=10` is a row count, not a count of human acts.** The ledger's own header says so ("the five ids are five rows but not five human acts"), and `F-33-01` is the demonstration that a prose tally beside it can drift. | low | The row tokens (`evidence: none`) prevent a row from ever expressing a tier, and `docs/handoffs.md:228-231` states the limit on the page a reader actually opens. |
| RR-33-06 | **The history pin is review-discharged and population-dependent.** `hygiene.sh --history --since e7db6980` scans `baseline..HEAD`; the off-pin set is empty **against the pin's pair set** (the correct comparison), but a rewrite, a rebase or a shallow clone changes the scan's population and W28 says the container is history-blind, so this can never be a gate step. | low | The pin carries three dated notes and the pair `hygiene-history-home-path 7026f019dc` plus the two commits the range scan found afterwards; `--tree` is clean, so no record carries the shape today. |

---

## State at audit time

- `git rev-parse HEAD` → `fa4098dea011ea233470941131870740dd548d06` (the verification record's commit). The
  six phase commits are `b955da92` (authorisation), `1398ac6e` (read), `6be174be` (decision), `beafe9e5`
  (handoff row), `ef742635` (`FE-03` + toy cascade), `f42fc387` (close).
- The working tree is **not clean** at this audit: `.planning/ROADMAP.md`, `.planning/STATE.md` and
  `.planning/state.json` are modified and `33-VALIDATION.md` is untracked. These are the orchestrator's
  in-flight edits, not this audit's — this audit wrote only this file. Their effect on the figures quoted
  here is that `files` prints `tracked=3381` where the close record's own run printed `3377`; the close's
  figure was correct at its commit and is not evidence of drift.
- `sh tools/hygiene.sh --tree` passes over **3381** files with `hygiene-selftest=3/3`. The history scan was
  **not** re-run by this audit (86 s, and its result is a pair set already compared to the pin in
  `33-VERIFICATION.md:135` with the off-pin set empty); the tree's own cleanliness is what this audit needed
  and what it measured.

---

## Sign-Off

- [x] All `<required_reading>` loaded before analysis (`33-01-PLAN.md`'s `<threat_model>`, `33-CONTEXT.md`,
      `33-RESEARCH.md`, `33-01-SUMMARY.md`, `33-VERIFICATION.md`, `33-01-READ.md`, `32-SECURITY.md`,
      `GUARDRAILS-v0.7.md` W12.1/W27/W22/R17/R18)
- [x] Every threat classified by disposition before verification (7 `mitigate`, 1 `accept`)
- [x] Every row cites a `file:line` or an executed command; **all 20** lines of the executed-evidence table
      were produced by this audit's own process. The two gate shells and the container leg were **not** run
      by this audit — the dispatch forbids it — and they are cited, attributed, from
      `33-VERIFICATION.md:9,139-141`, which records them with their pass lines and their owner
- [x] `## Threat Flags` checked: none in `33-01-SUMMARY.md`, none in `33-VERIFICATION.md`, none found here
- [x] Implementation files never modified; no file written except this one
- [x] Accepted risk AR-33-01 documented with its bound; six residuals recorded with where each stands
- [x] `threats_open: 0` confirmed — no open threat at or above `block_on: high`; the one open record finding
      (F-33-01) is `low` and is not a threat
- [x] `status: verified`

**Approval:** verified 2026-12-01

---

## Conclusion

Phase 33's declared surface is small and every mitigation it declares is present in the tree, not merely in
the plan. The ordering threat — the one this phase exists to answer — is closed by **ancestry** and not by a
sentence: the `SRC-` id and the `cleared` rights row landed in `b955da92`, the read note does not exist at
that commit, the read landed in `1398ac6e`, `D-79` does not exist there, and both `git merge-base
--is-ancestor` steps exit 0, so there is no shape of this phase in which the read preceded its authorisation.
The disclosure threat is closed at the strongest point available: the read took **nothing** — `taken:
"nothing"`, `tokens: []`, `capture: reference-only` with all three nulls, a one-file fifty-five-line commit,
no digest, no path, a licence that is **named** and not transcribed, and a `reference-only` branch that
refuses `sha256`, `size_bytes` and `local_path` by name in the file that judges it. The repudiation threats
around the records are held by mechanisms this audit fired rather than read: `FE-03`'s flip and its registry
row refuse each other in both directions (I watched `important-gates-unknown-id: line 1252` and
`important-gates-complete-uncovered: FE-03` and then the restored pass line), the four `claims-handoff-*`
controls each plant their own distinct defect and each printed exactly its own `EXPECT`, deleting `H30-1`
from a good-tree copy is a red gate (`missing id H30-1`), the ten toy count files each equal their own
registry's recomputation, and `H30-1`'s W27 precondition is not a citation by faith — I ran
`runner-process` and watched the three cited cases read the built module
(`exported=25/25`, `libretro-info keys=17/17`, `judge.libretro-symbols` ok), which is what stops the packet
rotting into naming a symbol the build does not produce. The close is honest in the way that mattered most:
it **refuses** to claim the container leg and the two shells it did not run, records them as owed with their
owner, and the runs that did happen are attributed to the orchestrator with their pass lines. The one defect
this audit found is the kind this phase is about, in miniature — a prose tally of "eight `handed-off`" rows
where the file holds seven — and it is recorded as **F-33-01** rather than fixed, because the figure the
*mechanism* prints (`handoffs=10`) is correct and pinned in both directions and only a word in a
reconciliation row is wrong. **`threats_verified: 8/8`, `threats_open: 0`, one low record finding open with
its correction owed to the orchestrator.**
