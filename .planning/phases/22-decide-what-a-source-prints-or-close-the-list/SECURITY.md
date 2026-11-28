---
phase: 22
slug: decide-what-a-source-prints-or-close-the-list
status: findings
asvs_level: 1
block_on: high
requirement: VID-09
commit_range: 4f57439..HEAD
audited: 2026-11-28
auditor: gsd-security-auditor
exit: "exit B — the list is closed, nothing was decided"
threats_total: 17
threats_closed: 13
threats_accepted: 4
threats_open: 0
findings:
  high: 1
  medium: 4
  low: 3
  total: 8
findings_carried: 3
findings_closed:
  high: 1
  medium: 3
findings_open:
  medium: 1
  low: 3
closed_in:
  - 4c950ed4
  - a9cc7b1d
  - 96d90a89
  - bff6e553
closed_at: 2026-11-28
---

# Phase 22 — Security audit (ASVS L1)

**Phase:** 22 — Decide What a Source Prints, or Close the List
**Requirement:** `VID-09`, accepted `Complete`; exit `exit B — the list is closed, nothing was decided`
**Range audited:** `4f57439..HEAD` (20 commits)
**ASVS level:** 1 (`security_asvs_level` in `.planning/config.json:50`) · **block-on:** `high`
**Audited:** on `git archive HEAD` copies under `/tmp`, never on the tree; every copy removed.

This phase's surface is **evidence integrity and rights**, not network or authentication. No page of any
candidate document was opened, downloaded, rendered or quoted during this audit; `refs/` and `build/`
were not read. Every mutation below was made on a throwaway `git archive HEAD` copy, with the freeze pin
re-taken wherever the mutation needed it, so a "green" result means *a commit a reviewer would see no
failure from*.

**Fresh baseline (this session, `git archive HEAD` copy):** `sh tools/gate.sh` → rc 0, 91 s,
`gate: PASS steps=38/38 controls=414/414 … rights-pinned=4/4 … sources=17 refs-verified=0/4
sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9
verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9
rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8
stic-read-agree=7 stic-read-resolved=1 sources-selftest=54/54 … gates=157 lines=430`.
`refs-verified=0/4` and `tracked=3004` differ from the committed line only because an archive copy
carries neither the gitignored `refs/` cache nor anything but `HEAD`.

---

## 1. Threat-model verification (T-22-xx, one row per declared threat)

`CLOSED` = the stated mitigation is present **and** a committed stand-in fails for its own reason
(and, where it is cheap, re-proved here by mutation). `ACCEPTED` = the residual is declared by a
committed record and is not described as checked. `OPEN` = the mitigation is absent or defeatable with
the gate green, at or above `block_on`.

| Threat | Cat. | Sev. | Disposition | Mitigation present? | Tested? | Verdict |
|---|---|---|---|---|---|---|
| **T-22-01** | Tampering | high | mitigate | **Yes.** Nine named paths in `FREEZE_REQUIRED` (`sources-ledger.cmake:638-648`), each digest recomputed per run with `cmake -E sha256sum` (`:690-728`), denominator from the script never from the pin file | edit `data/sources/verdict.json` with the pin left alone → `-- FAIL source-ledger-freeze-stale: data/sources/verdict.json`, step rc 1 | **CLOSED** |
| **T-22-02** | Repudiation | high | mitigate | **Yes.** Two-direction set equality (`:432-441`), `source-verdict-empty` on record and copy (`:338-426`), disposition column equality (`:456-465`), and the copy's duplicate guard (`:409-414`) | duplicate line in the frozen copy + pin re-taken → `-- FAIL source-verdict-duplicate: gi-1980-catalog`; duplicate row id in the record → `source-verdict-duplicate-id` (`records.cmake:291-295`) | **CLOSED** |
| **T-22-03** | Spoofing | high | mitigate | **Yes.** `source-verdict-candidate` (`:476-486`), `-candidate-disposition` (`:494-500`), `-question` (`:510-516`), `-contradicts-record` (`:517-530`), `-partial-upgrade` (`:531-533`) | four mutations, each refused by its own token: `prints-rule` on four `no` keys → `-contradicts-record` ×4; `prints-rule` on `backtab-format-printed` (partial) → `-partial-upgrade`; unknown key → `-question` | **CLOSED** (with F-02, a vocabulary gap, below) |
| **T-22-04** | Info disclosure | critical | mitigate | **Partly.** The 40-word/no-quotation/non-ASCII bound is present (`kinds/source-verdict.cmake:56-74`) and every real row carries `-`; but it is enforced on the JSON *value* CMake retains, so a duplicate member key carries unbounded text past it (**F-03**). The `.planning/`-outside-every-scan residual is declared (`docs/provenance.md:103-104`) | 55-word passage with a quotation as a first `"paraphrase"` key, `-` as the second, pin re-taken → `-- sources pass`, green; the text is in the file | **ACCEPTED** (declared residual; F-03 records the bound's narrower scope) |
| **T-22-05** | Elevation of privilege | high | mitigate | **Yes.** No rights path in the diff (`git diff --name-only 4f57439..HEAD -- data/rights/ data/expected/rights.ids docs/RIGHTS.md` empty), `rights-pinned=4/4` and `rights-cleared=1` on every run, `rights-cleared-unexplained` unchanged (`rights-lib.cmake:239`) | `gi-1980-catalog` `owner-local-only → cleared` with no `basis` → `-- FAIL rights-cleared-unexplained: gi-1980-catalog` | **CLOSED** |
| **T-22-06** | DoS (of the gate) | high | mitigate | **Yes.** Toy verdict record, frozen copy, second-read instance, both inventories and the nine-line toy pin landed with the limbs; the toy satisfies every rule the real record does | `control ok   _good/sources`, `controls=414/414`, full gate rc 0 on the archive copy | **CLOSED** |
| **T-22-07** | Repudiation | high | mitigate | **Yes.** `-second-read-missing` on an unresolvable reference and on `-` for a reading row (`:580-590`), `-second-read-count` on a reference/question mismatch (`:591-593`), `verdict-second-read=<joined>/<refs>` (`:612`) | `second_read: no-such-reader-row` + pin re-taken → `-- FAIL source-verdict-second-read-missing: gi-1980-catalog/no-such-reader-row` | **CLOSED** |
| **T-22-08** | Spoofing | high | mitigate | **Yes.** `-second-read-disagrees` on a `prints-rule` row whose referenced reader row is `resolved` (`:594-608`), scoped to `prints-rule` rows | new `rows-per-frame-printed` reader row at `resolved` + a `prints-rule` row on that `yes` key + pin re-taken → `-- FAIL source-verdict-second-read-disagrees: gi-1980-catalog/rows-per-frame-printed` | **CLOSED** (but see F-08: at `prints-rule=0` the clause runs on nothing) |
| **T-22-09** | Info disclosure | critical | mitigate | **Partly.** Render and answer live in gitignored `refs/pages/` and `build/review/derived/`; the rows carry one word, a page number, a field list and a dated note; the appended protocol section forbids the block, the forms page and the notes as reader inputs (`docs/stic/second-reader-protocol.md:69-77`). The `note` field has **no** bound — stated, in the plan and the SUMMARY, as a limit | attempt 3: a page passage plus three refused spellings in `.planning/` and in the pinned `docs/stic/reference-notes.md` (pin re-taken) → six scanning steps, zero findings. The four new notes contain no quotation, no page figure and no verbatim run; they describe absence ("no hold field", "gives no duration or interval") | **ACCEPTED** (declared limit; F-04 records the unscanned page) |
| **T-22-10** | Elevation of privilege | high | mitigate | **Yes.** No rights path in `files_modified` or in the diff; the two catalogs' `owner-local-only` rows were committed by 21-02 and are untouched; `rights-pinned=4/4` measured | same re-run as T-22-05; `rights=20 rights-cleared=1` unchanged | **CLOSED** |
| **T-22-11** | DoS (of the gate) | high | mitigate | **Yes.** The toy's four reader rows and four inventory lines landed with the join; the toy verdict row's four references resolve | `control ok   _good/sources`, `controls=414/414` | **CLOSED** |
| **T-22-12** | Repudiation | high | mitigate | **Partly.** The *pair* is derived at the print site and cannot be a literal: `sources-stats.cmake` reads its own `GATE_STATS` back (`:160-204`), and deleting one `gate_stat` line is `sources-stats-token-missing` (**re-proved**). The *sentence* ↔ pair binding is a plan-time grep, not a mechanism — **and that gap is disclosed** (`22-03-SUMMARY.md:121-128`, "no recurring mechanism exists") | deleted `gate_stat(source-verdict-rows "${mout}")` from `sources-stats.cmake` → `-- FAIL sources-stats-token-missing: source-verdict-rows` plus three liveness cases, rc 1 | **ACCEPTED** (declared gap; the pair half is CLOSED) |
| **T-22-13** | Tampering | high | mitigate | **No, for both halves that matter.** The `pending:` anchor is mechanical (`schema/discrepancy.txt:24`), but (a) the six rows' `open` status is a count compared to nothing (`kinds/discrepancy.cmake:79` prints `open=`, no expected value anywhere) and (b) the appended sentence is unpinned, un-inventoried and compared to nothing. The plan's "a `python3` check asserts all six ids are still `open`" is a one-off `<verify>`, not a mechanism — the class Phase 21 graded **high** as F-03 | (a) `C81` `open → withdrawn` → `-- discrepancies pass discrepancies=110 pending-resolvers=20 open=100`, rc 0. (b) `C81`'s appended sentence retracted in place, anchor kept → `-- discrepancies pass … open=101`, rc 0 | **OPEN** — **F-01** |
| **T-22-14** | Info disclosure | critical | mitigate | **Partly.** The appended section cites only registered `SRC-` ids and restates no page content; the claim-word rule and the `data/` ASCII rule still run. The `.planning/`-outside-every-scan residual is declared. The phase's own new prose page is outside the refused-spelling scan — **F-04** | attempt 3, plus: three refused spellings planted in `docs/stic/second-reader-protocol.md` → `manifests`, `files`, `denylist`, `text`, `hygiene`, `integrity`, `sources` all green | **ACCEPTED** (declared residual; F-04 records the unscanned page) |
| **T-22-15** | Elevation of privilege | high | mitigate | **Yes.** Rights path diff empty; `rights-pinned=4/4`, `rights-cleared=1` on the printed line; no `data/rights/` path in the plan's `files_modified` | same re-run as T-22-05 | **CLOSED** |
| **T-22-16** | DoS (of the gate) | high | mitigate | **Yes.** The eight rows, the `VID-09` flip, the toy line, the two toy requirement rows and the nine overlays are one commit; `important-gates` green with `gates=157 lines=430` | `control ok   _good/important-gates`; full gate rc 0. (The registry's *completeness* is unguarded — F-05) | **CLOSED** (with F-05) |
| **T-22-SC** | Tampering (supply chain) | high | mitigate | **Yes.** `git diff --name-only 4f57439..HEAD` over `CMakeLists.txt`, `CMakePresets.json`, `cmake/`, `.github/`, `pkg/`, `runner/`, `core/`, `host/` is **empty**; no package-manager file is touched; no dependency, build target or CMake rule was added | `git diff` in this session | **CLOSED** |

**Counts:** 17 declared — **12 CLOSED**, **4 ACCEPTED** (T-22-04, T-22-09, T-22-12, T-22-14),
**1 OPEN** (T-22-13, `high`, at `block_on`). `threats_open = 1`.

**Unregistered flags.** `22-02-SUMMARY.md:469-475` declares "None"; `22-01` and `22-03` carry no
`## Threat Flags` section at all, so nothing was declared for them. Two new attack surfaces have no
threat mapping and are logged here as `unregistered_flag` (neither is a blocker):

1. **The five-word disposition vocabulary is split across two files.** The schema's `match disposition`
   alternatives (`schema/source-verdict.txt:31`) and the join's `if/elseif` branches
   (`sources-ledger.cmake:494-533`) are the same vocabulary written twice, with nothing tying them
   together. A sixth word added to the schema is accepted by every join and skips all three (F-02).
   Maps to no `T-22-xx`; it is T-22-03's class reached through a vocabulary neither file pins.
2. **The `important-gates` registry's completeness is a count with no expected value** (`gates=157
   lines=430`). Deleting a `VID-09` row is green (F-05). Loosely T-22-16's subject, but T-22-16 is about
   atomicity, not completeness.

---

## 2. Attempts 1–5 (each with a concrete demonstration)

### Attempt 1 — Elevation of a claim

| Sub-attempt | Result |
|---|---|
| `not-read` on an admissible candidate (CR-01's fix) | **Refused.** `gi-1980-catalog` → `not-read`, four reading fields cleared, frozen line moved, both pins re-taken → `-- FAIL source-verdict-candidate-disposition: gi-1980-catalog (not-read on admissible + read-allowed-local-cache)`, rc 1. **CR-01 is genuinely closed.** |
| A reading row on an unreadable candidate | **Refused.** `ay-3-8910-datasheet` (`unreachable` + `not-held`) → `not-printed` with a question, a page and a reference → `-- FAIL source-verdict-candidate-disposition: ay-3-8910-datasheet (not-printed on unreachable + not-held)`. Both directions of the join are live. |
| `prints-rule` doctored | **Refused.** On the four `no` keys → `source-verdict-contradicts-record` ×4. On `backtab-format-printed` (`partial`) → `source-verdict-partial-upgrade`. On a `yes` key whose reader row is `resolved` → `source-verdict-second-read-disagrees`. |
| A `not-printed` row upgraded | **Refused** for every upgrade direction the block cannot support (`-contradicts-record` for `not-printed`/`prints-other-part` on a non-`no`, `-partial-upgrade` for a rule on a `partial`). |
| A `partial` promoted to a rule without a second dated commit | **Refused** by `source-verdict-partial-upgrade`; the "second dated commit" half is a review property, not a gate property (the pin makes the edit a two-file diff). |
| **The six resolver sentences edited rather than appended** | **Accepted, and green.** `C81`'s appended `closed-negative:` sentence replaced in place by "the class was searched and no negative is claimed.", the `pending:` anchor kept → `-- discrepancies pass discrepancies=110 pending-resolvers=20 open=101`, rc 0. **F-01.** |
| A disposition value the joins do not branch on | **Accepted, and green.** Sixth word added to the schema's closed vocabulary, `gi-1980-catalog` set to it over four `no` keys, frozen copy moved, pin re-taken → `-- sources pass … prints-rule=0`, rc 0, no finding. **F-02.** |
| A duplicate JSON member key | **Accepted, and green** — and it defeats the paraphrase bound (F-03). |

### Attempt 2 — Tampering with the frozen object (nine paths, and what is outside them)

**The nine `FREEZE_REQUIRED` paths are the nine the brief names, and all nine are present**
(`sources-ledger.cmake:638-648`): `data/sources/verdict.json`,
`data/expected/source-verdict-rows.ids`, `data/stic/second-reader.json`,
`docs/stic/reference-notes.md`, `data/sources/candidates.json`,
`data/expected/source-candidates.ids`, `data/expected/source-classes.ids`,
`data/expected/source-deciding-tiers.ids`, plus `docs/stic/source-forms.md`. Note that
`data/expected/verdict-corpus.ids` is **not** one of the nine — the brief lists it, but it is held by a
different mechanism (below), which is why the pin reads 9/9 and not 10/10.

| Sub-attempt | Result |
|---|---|
| Edit a pinned file without re-pinning | **Refused.** `verdict.json` edit → `source-ledger-freeze-stale: data/sources/verdict.json`. |
| `data/expected/verdict-corpus.ids` (outside the pin) | **Refused.** Delete `bus-hold-printed` → `-- FAIL verdict-corpus-extra: bus-hold-printed`. Two-direction equality against the pinned block is the mechanism; adding a line would be `-stale`. |
| `data/expected/stic-second-read-rows.ids` (outside the pin) | **Refused.** Delete `frames` → `-- FAIL second-reader-stic-id-extra: frames`. Exact inventory parity against the pinned instance. |
| `docs/stic/source-ledger.md` (the vocab page, outside the pin) | **Held in-script.** `VOCAB_WORDS`, `VOCAB_ADM`/`VOCAB_RD` and `VOCAB_PAIRS` (`:974-1062`) pin word membership, vocabulary and denotation; a word dropped, a pair outside the vocabularies and a legal-but-wrong pair each have their own token. |
| A duplicate line in the frozen copy | **Refused** by name (`source-verdict-duplicate`, `:409-414`) — WR-03's fix holds. |
| A duplicate row id in either record | **Refused** generically (`records.cmake:291-295`): `source-verdict-duplicate-id`, `second-reader-stic-duplicate-id`. |
| **A duplicate JSON member key inside one row** | **Resolved silently.** `records.cmake:10` states the limit ("duplicate JSON member keys are not detectable (CMake keeps the last)") and it is real: `string(JSON …)` returns the last value, so the first is invisible to the kind, the joins and the pin alike. **F-03.** |
| **`data/expected/important-gates.ids` (an authority input outside the pin)** | **Accepted, and green.** Deleting `source-verdict-empty mutant ledger-verdict-empty VID-09` → `-- important-gates pass gates=156 lines=429`, rc 0. The registry is not pinned and `gates`/`lines` are compared to nothing. **F-05.** |
| **`data/discrepancies.json` (the exit's own negative, outside the pin)** | **Accepted, and green** — see Attempt 1. **F-01.** |
| `data/expected/sources-selftests.ids` (outside the pin, unbounded) | **Partly refused:** a name with no `case` arm is `sources-selftest-missing`. The *cost* is unbounded — Phase 21's **F-13**, carried (F-07 here). |
| Freeze-pin denominator | **Sound.** `nrequired` is `list(LENGTH FREEZE_REQUIRED)` (`:648`), never counted from the pin file, so a deleted line reads 8/9 and never 8/8. |

### Attempt 3 — Rights regression (the phase's K3)

| Sub-attempt | Result |
|---|---|
| Commit a page passage, a page image, a scan, an OCR dump or a quotation | **Accepted, and declared.** A passage naming register addresses, a pulse count and the words `page-render`/`screenshot` appended to `.planning/phases/22-…/22-03-SUMMARY.md` and to the **pinned** `docs/stic/reference-notes.md` (pin re-taken) → `denylist`, `text`, `files`, `hygiene`, `integrity`, `sources` all green, zero `-- FAIL`. This is `docs/provenance.md:103-104`'s stated residual, and it is stated, not claimed closed. |
| A refused spelling in the phase's own new prose page | **Accepted, and green.** `page-render`, `screenshot` and `cartridge-dump` appended to `docs/stic/second-reader-protocol.md` → no finding from any step. The page is outside the nine-page `rights_scan_naming` set (`rights-lib.cmake:416-418`) and is unpinned. **F-04** — Phase 21 F-08's exact shape. |
| Any rendered byte tracked | **Refuted.** `git ls-files` holds no `refs/` path and no `.pdf/.png/.jpg/.gif/.bin/.rom/.ivsc/.zip/.tif`; `binaries-listed=0`; the archive copy contains no `refs/pages/` at all. The eight 150 dpi renders and the four `build/review/derived/page-reading-*.txt` answers are in ignored paths and stay there. |
| A home path, an absolute local path or a private URL in a committed file | **Refuted for the 69 changed files.** No `/Users/`, `/home/`, `localhost`, `127.0.0.1`, `192.168.` or `file://`. The `/tmp/…` spellings in `22-0x-PLAN.md` `<automated>` blocks are transient command paths, not disclosures; `hygiene` passes over all 3004 files. |
| Page-derived text in the four new `note` fields | **Within the stated limit, not within a bound.** Longest note ≈ 60 words; content is the reader's own comparison ("all 64 rows", "96 rows", "14 sourced values") plus descriptions of absence ("the table gives set-up, overlap and turn-on and turn-off delays and no hold field"). No quotation, no page figure, no verbatim run. The absence of a bound on `note` is stated in the plan, the SUMMARY and `docs/stic/second-reader-protocol.md` — and it is why F-03 (which defeats the *bounded* column) matters. |
| A rights disposition moved to admit a read | **Refused.** `rights-cleared-unexplained` fires (Attempt 1 of T-22-05). |
| A `refs/` or `build/` path leaking into a record | **Not a leak, by design.** The spellings are project-relative cache paths (`refs/SRC-gi-1980-catalog.pdf`, `refs/pages/`, `build/review/derived/…`); they disclose no host path, and Phase 21 accepted this class. |

### Attempt 4 — Denial of service in the checker

| Sub-attempt | Result |
|---|---|
| An unbounded loop over a record file | **Refuted for records.** Every `foreach(i RANGE 0 ${last})` in the three new files is bounded by a `string(JSON … LENGTH)`; every shell loop is `while IFS= read -r` over a temp file the step built; `mktemp -d` + `trap 'rm -rf "$tmp"' EXIT` + `trap 'exit 1' HUP INT TERM` are intact (`steps/sources.sh:30-32`). |
| A `grep -r` at the repository root (two named pipes live there) | **Refuted.** No `grep -r`/`grep -R`/`find "$ROOT"` in any of the four changed check files; `fifo.in`/`fifo.out` exist at the root and are touched by nothing. `steps/sources.sh` scans `grep -E` over `$FILELIST` and one `grep -a -o -E` per file behind `[ -f "$ROOT/$f" ]`. |
| A `file(GLOB)` over a directory an attacker can fill | **Confirmed, carried, not git-reachable.** `file(GLOB right_rows "${ROOT}/data/rights/*.json")` + `file(READ)` (`sources-ledger.cmake:870-873`). Measured: a FIFO at `data/rights/zzz-fifo.json` hangs `sources-ledger.cmake` — `timeout 15` returned **rc 124** with no output. Git stores no FIFOs, so this needs a locally hand-crafted tree. Phase 21's **F-12**, still open (F-06 here). |
| Cost amplification through a tracked file | **Confirmed, carried, advisory.** `data/expected/sources-selftests.ids` is unbounded and the phase grew it 31 → 54 cases; each case builds a tree and runs five cmake scripts. Phase 21's **F-13** (F-07 here). |
| A limb the toy tree cannot satisfy | **Refuted.** `control ok   _good/sources`, `controls=414/414`, full gate rc 0. |
| A new control's `MAKE` transform as a lever | **No new lever.** The one new `MAKE` (`controls/sources-no-files/MAKE`) only `delete`s named paths inside the control's own temp tree; `run-controls.sh:163` enumerates with `find . -type f` **inside that copy**, never at the repository root. |

### Attempt 5 — Information disclosure

| Sub-attempt | Result |
|---|---|
| A home directory or absolute local path in a committed file | **Refuted.** `hygiene` passes over all 3004 files (`hygiene-files=3004`); the 69 phase-touched files carry no `/Users/`, `/home/` or `/tmp`-as-a-recorded-path. |
| A private URL | **Refuted.** No `localhost`, `127.0.0.1`, `192.168.`, `file://` in the changed files. Registry URLs remain public identity endpoints and are untouched by this phase. |
| A rights-bearing filename in a committed file | **Refuted for filenames, accepted for prose.** `binaries-listed=0`; no binary extension tracked; the refused *spellings* are the accepted residual of Attempt 3 (F-04 for the one page the phase added prose to). |
| A `refs/` path in a committed file | **By design, not a leak** (project-relative cache paths only). |
| Record inconsistency with a security effect | **None found.** `.planning/state.json` was committed in `0406f8b9` and `49e68bb4` although two SUMMARYs say it was left uncommitted (already raised in `22-VERIFICATION.md`); the file carries orchestrator state, no host path and no rights-bearing content. Noted, not counted. |

---

## 3. Confirmed findings, ordered by severity

### HIGH

**F-01 — The exit's recorded negative can be retired with the gate green: the six `resolver` rows' `open` status is a count compared to nothing and their appended sentence is compared to nothing.**
*Exploit path (two independent one-line edits, no pin re-take, no count gate):* (a) `data/discrepancies.json`,
`C81`, `"status": "open"` → `"withdrawn"` (a legal schema word, `schema/discrepancy.txt:22`) — measured
`-- discrepancies pass discrepancies=110 pending-resolvers=20 open=100`, rc 0; the `open=` count is
printed by `kinds/discrepancy.cmake:79` and compared to nothing anywhere in the tree. (b) The same row's
appended `Appended 2026-11-28: closed-negative: …` sentence replaced in place with a sentence that
claims no negative, the `^(test|measurement|pending):.+` anchor kept (`schema/discrepancy.txt:24`) —
measured `-- discrepancies pass … open=101`, rc 0. Either edit leaves `PROJECT.md`, `ROADMAP.md` and the
appended section of `docs/stic/reference-notes.md` still asserting that "C7, C81, C86, C96, C97 and C98
each keep their `id` and their `open` status". T-22-13's stated mitigation ("a `python3` check asserts
all six ids are still `open`") is a plan-time `<verify>`, which Phase 21 graded **high** as F-03 for
exactly this shape.
*Remediation:* commit `data/expected/exit-negative.ids` holding `<id> <status>` for the six rows,
compared verbatim and both ways, and derive-check the printed `open=` against the count of `open` rows
in that inventory by the `sources-stats.cmake` idiom — or add `data/discrepancies.json` to
`FREEZE_REQUIRED` as the tenth path, which makes either edit a two-file diff on a pinned path.

### MEDIUM

**F-02 — The five-word disposition vocabulary lives in two files: a word added to the schema is accepted by every join and skips all three.**
*Exploit path:* add `prints-rule-claimed` to `match disposition` (`schema/source-verdict.txt:31`), set
`gi-1980-catalog`'s disposition to it over its four `no` keys, move the frozen copy's second column and
re-take the pin — measured `-- sources pass … source-verdict-rows=9 prints-rule=0 …`, rc 0, no finding.
The joins branch on five literals (`sources-ledger.cmake:494-533`, `:565`); any other schema-legal word
falls through the `if/elseif` chain and the row is never joined to the block or to its reader. T-22-03's
four tokens are all keyed on those five words, so the mitigation is vocabulary-scoped and the
vocabulary is unpinned — the Phase 21 F-05 shape (a vocabulary checked for membership but not tied to
its meaning) on a new surface.
*Remediation:* a `VOCAB_DISP` list beside `VOCAB_PAIRS` refusing any record row whose disposition is
outside the five the joins branch on (`source-verdict-disposition-vocab: <id>`), so the schema and the
join cannot drift apart.

**F-03 — A duplicate JSON member key defeats the paraphrase bound: unbounded page-derived text and a quotation sit in a pinned file while `paraphrase` reads `-`.**
*Exploit path:* in one row of `data/sources/verdict.json`, write
`"paraphrase": "<55 words of page description including a quoted phrase>", "paraphrase": "-"` and re-take
the pin — measured `-- sources pass … prints-rule=0 …`, rc 0, `source-verdict-paraphrase` never fires,
because `string(JSON …)` returns the last value and `kinds/source-verdict.cmake:56-74` bounds only that
one. `records.cmake:10` declares duplicate-member-key non-detection as a limit, but the kind's header
calls the bound "the phase's page-text guard … the only column that could carry page text into a
tracked path", which is narrower than its wording. Same class as the accepted `.planning/` residual,
but on the one column that is supposed to be bounded.
*Remediation:* in the kind, count `"<key>":` occurrences in each row's raw text (or compare
`json_members` length to a raw occurrence count) and refuse a repeated member key by name, and state the
limit in the kind's header where the bound is claimed.

**F-04 — `docs/stic/second-reader-protocol.md` is outside the refused-spelling scan and unpinned, and it is the page this phase added its render method and page numbers to.**
*Exploit path:* append `page-render`, `screenshot` and `cartridge-dump` to
`docs/stic/second-reader-protocol.md` — measured: `manifests`, `files`, `denylist`, `text`, `hygiene`,
`integrity` and `sources` all green, zero findings. The page set is nine exact paths
(`rights-lib.cmake:416-418`) and does not include it, nor `docs/stic/reference-notes.md`, which this
phase made the ninth freeze path and appended a section to. Both pages have **0** hits for all 19
refused and owner-local tokens today, so the widening moves no finding. This is Phase 21 F-08's shape —
"the phase's own new prose page is the most likely place for a rights-bearing name to land while being
outside this scan" — recurring one phase later.
*Remediation:* add both pages to the `pages` list in `rights-lib.cmake:416-418` (a two-word change that
moves no finding today) and let `rights-naming-ledger-pages` be extended to plant a spelling in each.

**F-05 — The `important-gates` registry's completeness is compared to nothing: a `VID-09` row can be deleted with the gate green.**
*Exploit path:* delete `source-verdict-empty mutant ledger-verdict-empty VID-09` from
`data/expected/important-gates.ids` — measured `-- important-gates pass gates=156 lines=429`, rc 0. The
registry is not in `FREEZE_REQUIRED`, has no expected count, and `important-gates-complete-uncovered`
only fires when a *requirement* loses its last row, so 12 of the 13 `VID-09` rows can be deleted one at a
time. The eight rows plan 22-03 landed are what make this phase's refusals non-vacuous (I7), and the
only trace of their loss is a number in a run log.
*Remediation:* commit an expected `gates`/`lines` pair (or derive both from the registry the way
`sources-stats.cmake` derives its four counts) and add one limb refusing a `VID-09` mechanism token with
no row.

### LOW (carried — confirmed here, not new to this phase)

**F-06 — A FIFO at `data/rights/*.json` hangs `sources-ledger.cmake` indefinitely.** Phase 21 F-12.
`file(GLOB)` + `file(READ)` at `sources-ledger.cmake:870-873`; measured `timeout 15` → rc 124, no output.
Not reachable through git. *Remediation:* read only paths enumerated from `FILELIST`, or type-check each
globbed path.

**F-07 — `data/expected/sources-selftests.ids` is unbounded.** Phase 21 F-13. Each line builds a tree and
runs five cmake scripts; the phase grew it 31 → 54. *Remediation:* refuse an inventory over a named
bound.

**F-08 — At `prints-rule=0` the eight reader `verdict` cells are joined to nothing, and
`important-gates.ids:860` says otherwise.** REVIEW WR-05, booked in `STATE.md:818` with an owner
(Phase 24). Confirmed: the disagreement clause is scoped to `prints-rule` rows
(`sources-ledger.cmake:594-608`) and this tree holds `prints-rule=0`, so flipping a reader row's
`verdict` with the pin re-taken leaves the ledger green. *Remediation:* join every reading row's
references to their verdicts and print the count actually consulted, or soften the registry sentence.

---

## 4. What this phase's security posture actually is

The short statement is true and was verified, not asserted: **the phase opens pages only through the
out-of-CI second read, ships no binary, adds no network path and adds no dependency.**
`git diff --name-only 4f57439..HEAD` over every build and dependency surface is empty; no
package-manager file is touched; `git ls-files` holds no `refs/` path and no binary extension;
`binaries-listed=0`; the eight 150 dpi renders and the four derived answer files live in ignored paths
and stayed there; the rights path diff is empty and `rights-cleared` is still 1. The phase also built a
genuinely strong comparison machine, and this audit re-proved the parts that matter: the nine-path pin,
both directions of every set equality, the candidate join in both directions (CR-01), the four
contradiction tokens, the second-read referential and disagreement joins, and `sources-stats`' two
limbs turned on its own pass line (CR-02).

**That is not the whole story.** The real security object here is *what a record is allowed to say*, and
this phase's authority inputs split into three tiers:

- **Pinned and recomputed every run (nine files).** Sound, and re-proved by mutation.
- **Unpinned but held by a two-direction comparison against a pinned file** — `verdict-corpus.ids`,
  `stic-second-read-rows.ids`, and `docs/stic/source-ledger.md`'s seven-word table. Also sound: I
  deleted a line from each and each was refused by name.
- **Unpinned and compared to nothing** — `data/expected/important-gates.ids` (F-05) and
  `data/discrepancies.json` (F-01). Both were demonstrated green after a one-line edit. This is the
  Phase 21 finding class ("the policy files the machine reads are outside it, and a count is compared
  to nothing") surviving in the two places the phase did not extend the pin to.

The second half of the honest answer is the rights residual, and it is unchanged in kind from Phase 21:
a page passage committed to `.planning/` or to a page outside the nine-page naming scan is caught by
nothing. The phase declares that residual and never calls it checked — `docs/provenance.md:103-104` plus
the plan and SUMMARY's own "stated limit, not a bound" sentences for the `note` column. My attempt 3
reproduced it twice, once in `.planning/` and once in a *pinned* page with the pin re-taken. F-04 is the
one cheap narrowing the phase could have taken and did not, exactly as F-08 was for Phase 21.

**Nothing here is a rights violation.** No candidate page, image, scan, OCR dump or quotation entered a
tracked path in this phase, the four new `note` strings describe absence rather than content, and the
`refs/`-relative cache paths disclose no host path. The findings are about how strongly the *claims* are
held down — specifically about the one claim the whole phase exists to make: that a bounded, final
negative was recorded and will stay recorded.

---

## 5. Comparison against Phase 21's four closed highs

Phase 21's audit found four highs and all four were closed before this phase opened its entry gate. The
question this phase must answer is whether any of them reappears in a new surface.

| Phase 21 high | Closed by | Does it reappear in Phase 22? |
|---|---|---|
| **F-01** the deciding-tier ceiling is an unpinned policy file | fourth `FREEZE_REQUIRED` line | **No.** Every *policy file the new joins read as authority* is either pinned (nine) or held by a two-direction comparison against a pinned file. The two unpinned authority inputs I found are not policy files in that sense: a registry (F-05) and a prose record (F-01). |
| **F-02** a `cleared` rights disposition with no invariant | `rights-cleared-unexplained` + a recorded `basis` | **No.** No rights path is touched, `rights-cleared=1` is unmoved, and the invariant still fires on the one-word edit (re-proved). The phase's own grant-shaped act — the second read — is admitted by rights rows committed in 21-02, before any page was opened. |
| **F-03** the printed counts are not derived-checked | `sources-stats.cmake` + its two own-line limbs | **Partly — in a new place.** The two counts this phase *consumes* (`admissible`, `prints-rule`) are derived at the print site and the file's own line is sampled (CR-02 re-proved). But the phase's *own* new count, `open=101` in `data/discrepancies.json`, is exactly F-03's shape: printed by a kind, compared to nothing, movable by a one-word edit. **This is F-01 here, and it is the finding I would block on.** |
| **F-04** the class vocabulary is unpinned | fifth `FREEZE_REQUIRED` line | **No for that vocabulary; the shape recurs once.** The six-class vocabulary is pinned and `classes-covered=5/6` is unchanged. But the phase introduced a *new* closed vocabulary — five disposition words — split across the schema and the join with nothing tying them together (F-02). Same failure mode (a closed vocabulary whose meaning lives in a second file), different file. |

Also worth naming: Phase 21's **F-07** ("W11.2's append-only rule has no mechanism") was pointed at
"Phase 22, the phase that first reads a disposition". Phase 22 read dispositions and neither closed nor
re-pointed that row (`22-VERIFICATION.md` gap 2), **and it introduced the same shape twice**: the six
appended resolver sentences (F-01) and the second read's appended protocol section are both
append-only-by-convention with nothing comparing them to a record.

---

## 6. Recommendation

`status: findings`, `threats_open: 1`. One high finding sits at `block_on` and it is the phase's own
subject: the bounded, final negative this phase records can be retired with two one-line edits and no
gate red. Before this phase's exit is treated as evidence by a later milestone, **F-01** should be
closed — the cheapest closure in the tree is an `id`+`status` inventory for the six rows plus a
derived `open=` count, which is the shape Phase 21 already uses twice. **F-05** is the same shape one
file over and shares the mechanism. **F-02** is ~15 lines in the file that already carries
`VOCAB_PAIRS`. **F-03** and **F-04** are each a few lines and both move no finding today.

## SECURITY AUDIT COMPLETE

**Phase:** 22 — Decide What a Source Prints, or Close the List
**Status:** `findings`
**Findings:** 1 high · 4 medium · 3 low = **8** (3 of them carried from Phase 21 / the code review)
**Threats:** 17 declared — 12 closed · 4 accepted (T-22-04, T-22-09, T-22-12, T-22-14) · **1 open** (T-22-13)
**ASVS level:** 1 · **block_on:** high · **`threats_open`:** 1

---

## High findings closed

Closed on 2026-11-28 in the **main checkout** (`workflow.use_worktrees` is `false` in
`.planning/config.json`, the documented opt-out, and `.planning/ops/EXEC-RULES.md` specifies a
sequential run on the main working tree), **one commit per finding**. Every exploit below was re-run
on a scratch copy of the committed tree with its pin lines re-taken — the only evidence accepted for
a fix here — and every stand-in fails for its own reason on every gate run. The frontmatter above was
updated in the same commit as this section so the record does not read as if the high is still open:
`threats_closed` 12 → 13, `threats_open` 1 → 0, and `findings_closed`/`findings_open` added beside
the audit's own `findings` counts, which are left as the audit found them.

**Commits:** `4c950ed4` (F-01), `a9cc7b1d` (F-02), `96d90a89` (F-04), `bff6e553` (F-05).

The section heading is the brief's; it carries every finding this pass closed — the one high and the
three cheap mediums. F-03, F-06, F-07 and F-08 stay open with owners in `.planning/STATE.md`.

### F-01 — the exit's bounded final negative is a thing the gate checks

**Fix.** Two limbs, both refusals, in a new `tools/check/exit-negative.cmake` that the
`discrepancies` step runs and whose line it merges into `-- discrepancies pass`.

*Limb 1, the counts.* `discrepancies`, `pending-resolvers` and `open` are re-derived from
`data/discrepancies.json` by the new file, which shares no counter with the kind, and compared to the
values on the kind's own pass line — the line the step merges and the exit is read off. This is the
`sources-stats.cmake` idiom (REVIEW.md CR-02) applied to the one count this phase's exit reads.

*Limb 2, the recorded claim.* `data/expected/exit-negative.ids` holds `<id> <status>` for the six
rows (`C7`, `C81`, `C86`, `C96`, `C97`, `C98`, all `open`). Each must still exist with that status,
and its `resolver` must still carry the dated append `Appended 2026-11-28: closed-negative:`. An
**append is accepted** — a later legitimate re-open writes another dated line after this one and the
prefix still matches — while a **retraction** and a **status flip** are refused. The sentence is not
sacred; the point is that retiring the negative is visible.

The claim is stated once in the checker as a literal, and the six ids once in the inventory: editing
the record and the inventory together is a two-file diff, which is the property the audit asked for.
The inventory is compared one way only (each of its rows must be present and agree) because the record
holds 110 rows and only six carry the negative; the other direction is the kind's own id inventory.

**New tokens.** `exit-negative-count-missing: <token>`,
`exit-negative-count-underived: <token> (printed <p>, derived <d>)`,
`exit-negative-status: <id> (<record status>, expected <status>)` (and `<id> (no row)`),
`exit-negative-retracted: <id>`. Stats `exit-negative=<rows matched>/<rows named>` and
`exit-negative-derived=<total>/<pending>/<open>`.

**Stand-ins.** Two mechanisms, one per limb, because the two limbs fail in different ways.

* `exit-negative-count-missing` and `exit-negative-count-underived`, in-step cases of the new
  `data/expected/discrepancies-selftests.ids` (and of the good tree's copy). No tree input can
  reproduce a deleted (or literal-replaced) `gate_stat` call inside `kinds/discrepancy.cmake` — the
  record and the derivation would agree on whatever the tree holds — so each case doctors **this
  run's** kind pass line by exactly the bytes the exploit removes or moves and runs the real checker
  against the real record. The step refuses a case name it does not implement
  (`discrepancies-selftest-missing`), and the `important-gates` step resolves the two `mutant` rows
  through the same inventory (its mutant list is now five inventories), so inventory and case cannot
  disagree.
* the `exit-negative-retracted` control: the control tree's one `open` row flipped to `withdrawn`
  **and** its dated append retracted in place, both edits in one overlay (a control directory is
  priced; one directory shows two reasons). Its `FORBID` names the two count tokens, so a checker
  that refused the line rather than the rows would be caught by name. The control's overlay also
  empties `data/expected/d10-measurements.ids`, because a D10 line naming a row that is neither `open`
  nor `partial` is refused by `discrepancies-d10-unknown` — a reason this control did not mean to
  change.

Three registry rows under one new gate name (`exit-negative`), `VID-09`.

**Re-run exploits, both now refused** (the audit's two one-line edits, re-run on a scratch copy):

```
C81 `open` -> `withdrawn` (nothing else changed)
  -- discrepancy pass records=110 discrepancies=110 pending-resolvers=20 open=100 d10-items=47
  -- FAIL exit-negative-status: C81 (withdrawn, expected open)          step rc 1

C81's appended sentence retracted in place, the `pending:` anchor kept
  -- discrepancy pass records=110 discrepancies=110 pending-resolvers=20 open=101 d10-items=47
  -- FAIL exit-negative-retracted: C81                                  step rc 1
```

And the limb's other direction, which is what makes it a check rather than a wall — a **legitimate
later re-open**, a second dated line appended to `C81`'s resolver, is accepted:

```
  -- discrepancies pass discrepancies=110 pending-resolvers=20 open=101 d10-items=47
     exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2   step rc 0
```

The count limb's two stand-ins, measured on the doctored lines:

```
deleted ` open=101`            -> -- FAIL exit-negative-count-missing: open
` open=101` replaced by 100    -> -- FAIL exit-negative-count-underived: open (printed 100, derived 101)
```

(`open=100` is exactly the number the status-flip exploit printed, so the two limbs interlock: the
flip moves the printed count **and** the inventory status, and each limb refuses it on its own.)

### F-02 — the disposition vocabulary is written once, and an unknown word is refused by name

**Fix.** The vocabulary lived twice: `match disposition` in `schema/source-verdict.txt` and the
`if/elseif` chain in `tools/check/sources-ledger.cmake`. The schema's `match` is removed (its
`req disposition STRING` still requires the field; only the closed membership moved) and
`VOCAB_DISP` in the join is the one list. A record row outside it is refused **by name** and skipped
rather than joined to nothing; the refusal sits after the frozen-copy column equality (so no other
comparison is lost) and before the three joins, whose chain is that vocabulary's *semantics* and can
no longer disagree with it about membership.

**New token.** `source-verdict-disposition-vocab: <id>`.

**Stand-in.** `ledger-verdict-disposition-vocab`, an in-step case on the inventory plan 21-01 paid
for and at no new directory (A2: the unit is the inventory the harness reads), which writes exactly
the audit's row — `prints-rule-claimed` — and moves the frozen copy with it, so the vocabulary is the
only reason the limb refuses. One registry row under one new gate name
(`source-verdict-disposition-vocab`), `VID-09`.

**Re-run exploit, now refused** (the audit's own mutation: `gi-1980-catalog` set to
`prints-rule-claimed` over its four `no` keys, the frozen copy's second column moved, both pin lines
re-taken):

```
  -- FAIL source-verdict-disposition-vocab: gi-1980-catalog          step rc 1
```

Before the fix the same tree printed `-- sources pass … source-verdict-rows=9 prints-rule=0 …` at
rc 0 with the row joined to nothing.

### F-04 — the second-read protocol page is inside the refused-spelling scan

**Fix.** `docs/stic/second-reader-protocol.md` — the page plan 22-02 wrote the render method and the
page numbers into — joins the exact-page set in `rights_scan_naming`
(`tools/check/rights-lib.cmake`, nine pages → ten; never a directory glob, for the reason that
function's comment states). It is deliberately **not** a freeze-pin path: no checker reads it (only a
comment in `data/expected/stic-second-read-rows.ids` names it), so it is prose a person follows, not
an authority input a join machine-reads. That is stated in the comment so a later reader does not take
the omission for an oversight, and it is why no pin copy was widened for this finding.

**Measured hit list, before the widening** (the brief's "measured hit list recorded in the commit"):
**0 hits** in the page for all 18 refused and owner-local tokens of `data/rights/*.json` —
`.cfg bank-switch bankswitch cartridge-dump cfg-container commercial-rom disassembly-dump exec-image
flat-image game-rom grom-image inspection-dump page-render rendered-frame save-state savestate
screenshot trace-file`. The widening therefore moves no finding on the real tree; re-measured after
it, `-- files pass tracked=3032 binaries-listed=0 rights-pinned=4/4`, rc 0.

**No new token and no new registry row:** the refusal is the existing `rights-token: <token> <path>`
and its rows already exist.

**Stand-in.** The existing `rights-naming-ledger-pages` control gains a third overlay page and a third
`EXPECT` line, planting the toy ledger's refused spelling in the new page, so the widened scope is
shown live rather than assumed. No new control directory.

**Re-run exploit, now refused** (the audit's three planted spellings):

```
  -- FAIL rights-token: cartridge-dump docs/stic/second-reader-protocol.md
  -- FAIL rights-token: page-render    docs/stic/second-reader-protocol.md
  -- FAIL rights-token: screenshot     docs/stic/second-reader-protocol.md
```

Before the fix the same tree left `manifests`, `files`, `denylist`, `text`, `hygiene`, `integrity`
and `sources` all green.

### F-05 — the registry's own count is compared to a named expectation

**Fix.** `gates` and `lines` were printed by `steps/important-gates.sh` and compared to **nothing**.
They are now compared to `data/expected/important-gates-count.ids`, a committed two-line expectation
(`gates <n>`, `lines <n>`). It is **per tree**, because a control tree's toy registry is a different
registry: the good tree carries 52/56 and each of the nine controls that overlays a whole-file toy
registry carries the count **its** replacement holds, so no control gains a finding it did not mean to
change. A tree with no count file is refused by name, so deleting the expectation cannot silence the
limb.

**New tokens.** `important-gates-count-inventory-missing: <path>`,
`important-gates-count-missing: <token>`, `important-gates-count-stale: <token> (printed <p>,
expected <e>)`.

**Stand-in.** The `important-gates-count-stale` control: its overlay deletes
`toy-log fault GOOD_RUNNER AUD-02` and leaves the good tree's count standing, so the count limb is
what refuses. `gates` is unmoved (`toy-log` keeps another row) and only `lines` fires. The requirement
that row covered is then uncovered too — collateral of the same deletion, stated in the control
inventory — and the control's `FORBID` names the format token so a malformed-row finding cannot stand
in for the count finding. Its `DEVIATION` declares the deleted line, so the toy-registry drift check
stays quiet. One registry row under one new gate name (`important-gates-count`), `VID-09`.

**Re-run exploit, now refused** (the audit's deletion of one `VID-09` row):

```
  deleted `source-verdict-empty mutant ledger-verdict-empty VID-09`
    -- FAIL important-gates-count-stale: gates (printed 159, expected 160)
    -- FAIL important-gates-count-stale: lines (printed 434, expected 435)     rc 1

  the same, with the count file deleted too
    -- FAIL important-gates-count-inventory-missing:
       data/expected/important-gates-count.ids                                 rc 1
```

Before the fix the same deletion printed `-- important-gates pass gates=156 lines=429`, rc 0, with no
finding: `important-gates-complete-uncovered` fires only when a *requirement* loses its last row.

### Counts, recomputed from the files

| Figure | Before | After | Produced by |
|---|---|---|---|
| `gates` / `lines` | 157 / 430 | **160 / 435** | `awk` over `data/expected/important-gates.ids` (three rows F-01, one F-02, one F-05) |
| `controls` | 414/414 | **416/416** | two new control directories (`exit-negative-retracted`, `important-gates-count-stale`) |
| `sources-selftest` | 54/54 | **55/55** | one appended case (F-02) |
| `tracked` / `files` / `hygiene-files` | 3005 | **3032** | 27 new files: the checker, two inventories, the count expectation, 11 per-tree count files, 2 control directories, 2 good-tree fixtures, 1 overlay page |
| `discrepancies-selftest` | — | **2/2** | new token (F-01 limb 1) |
| `exit-negative` | — | **6/6** | new token (F-01 limb 2) |
| `exit-negative-derived` | — | **110/20/101** | the checker's own arithmetic (F-01 limb 1) |

`steps=38/38`, `faults=238/238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`,
`provisional=28`, `rights-pinned=4/4`, `rights-cleared=1`, `discrepancies=110`, `open=101`,
`pending-resolvers=20`, `sources-candidates=9`, `admissible=2`, `classes-covered=5/6`,
`corpus-no=6`, `prints-rule=0`, `ledger-freeze=9/9`, `ledger-vocab=7/7` are unmoved.

**Verification, recorded verbatim.** `sh tools/check/run-controls.sh` on this tree:

```
controls=416/416
```

`sh tools/gate.sh` and `dash tools/gate.sh`, sequentially, on the tree these records are committed
over — both `rc 0`, both ending on this line, `diff` of the two lines silent, neither log holding a
`-- FAIL` line:

```
gate: PASS steps=38/38 controls=416/416 api-calls=19 api-statuses=15 api-rows=61 pinned-defines=120 cc=AppleClang c-presets=2 fault-runs=238 core-imports=7 purity-selftest=7/7 ctest-runs=2 ci-runs=121 ci-uses=2 ci-workflows=2 ci-summary-selftest=11/11 claims=29 provisional=28 handoffs=9 cp1610-rows=74 patterns=1024 unclaimed=0 ambiguous=0 coincidences=1 agree=71 resolved=3 vectors=412 source=291 policy=121 rows-pending=0 policies-pending=0 bus-figure-pages=35 blind-files=12 second-read=12/12 scanned=732 waived=0 discrepancies=110 pending-resolvers=20 open=101 d10-items=47 exit-negative=6/6 exit-negative-derived=110/20/101 discrepancies-selftest=2/2 faults=238/238 tracked=3032 binaries-listed=0 rights-pinned=4/4 terms=9 doc-files=66 profile-keys=155 goldens=29 reports=31 host-dependent=3 release-only=2 mode=tree hygiene-files=3032 history-commits=1 gates=160 lines=435 input-rows=31 input-policies=11 input-profile-fields=31 files=3032 listings=7 listing-words=1386 manifests=11 effective-yes=8 effective-no=3 rights=20 rights-cleared=1 literal-rows=80 views=2 dump-lines=160 prefix-files=11 archive=members public-symbols=19 defined=141 hdr-alone=10/10 consumer-lines=164 cxx-link=ok pkg-selftest=21/21 records=155 fields=155 unknown-fields=48 psg-rules=21 psg-vectors=120 psg-policies=12 release-selftest=13/13 runner-files=18 cases=14 sources=17 refs-verified=3/4 sources-candidates=9 admissible=2 source-verdict-rows=9 prints-rule=0 ledger-ids=9/9 verdict-second-read=8/8 verdict-ids=9/9 verdict-columns=9/9 ledger-freeze=9/9 ledger-columns=9/9 rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=8 stic-read-agree=7 stic-read-resolved=1 sources-selftest=55/55 state-rows=88 state-cuts=18 tests-expected=5114 tests-executed=5108 tests-skipped=6 tests-missing=0 docs=67 claim-refs=27 stic-rules=67 stic-rows=64 video-frames=26 video-hash-ties=18 video-frame-pairs=9 tags=10 tiers=8
```

### Deviations, stated

1. **The audit's preferred F-01 remediation is the one taken**, with one change: the appended
   sentence is pinned as a **dated prefix literal** in the checker rather than as a whole-sentence
   copy, so a later legitimate re-open that appends another dated line is accepted and only a
   retraction or a reworded claim is refused. A whole-sentence copy would have refused every
   legitimate re-open that touched the claim's wording, which the brief rules out.
2. **F-04 does not pin the page.** The brief's fix names only the scan; the pin half is not taken
   because no checker reads the page, so a pin would protect nothing a join machine-reads. Stated in
   `rights-lib.cmake` and above, so the omission is a decision and not an oversight.
3. **F-05's expectation is per tree, not one file.** A single real-tree file would have made nine
   controls print a count finding they did not mean to change; eleven files (real, good tree, nine
   registry overlays) keep every control failing for its own reason. The stand-in control
   deliberately carries no count file.
4. **The audit's tree was not clean at the start of this pass**: `.planning/STATE.md` and
   `.planning/state.json` were modified by the orchestrator's phase-23 transition and `SECURITY.md`
   was untracked, so the brief's "tree clean" baseline is `HEAD` plus those three paths. `state.json`
   is left uncommitted per `EXEC-RULES.md`; `STATE.md` and `SECURITY.md` are committed with the
   records.
5. **`discrepancies-missing-key` prints `exit-negative-retracted: C1` as collateral.** That control
   deletes the `resolver` key, so the claim is gone for the same reason the control exists; its
   `EXPECT` names only its own schema finding, and the control inventory says so. The five
   `discrepancies-*` overlays that replace the record carry the fixture's dated append so they do
   **not** print it.
