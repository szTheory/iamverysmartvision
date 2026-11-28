---
phase: 21
slug: the-closed-source-ledger-and-the-acquisition-contract
status: findings
asvs_level: 1
block_on: high
requirement: ORACLE-01
commit_range: b3391d1..HEAD
audited: 2026-11-28
auditor: gsd-security-auditor
threats_total: 18
threats_closed: 12
threats_accepted: 4
threats_open: 2
findings:
  high: 4
  medium: 4
  low: 5
  total: 13
---

# Phase 21 — Security audit (ASVS L1)

**Phase:** 21 — The Closed Source Ledger and the Acquisition Contract
**Requirement:** `ORACLE-01`, accepted `Complete` under **D-66**
**Range audited:** `b3391d1..HEAD` (24 commits)
**ASVS level:** 1 (`security_asvs_level` in `.planning/config.json:50`)
**Block-on threshold:** `high` (`security_block_on` in `.planning/config.json:51`)

This phase's threat surface is **evidence integrity and rights**, not network or authentication. Every
attempt below was run on a `git archive HEAD` copy under `/tmp`, never on the tree, and no page of any
candidate document was opened, fetched or quoted.

**Fresh end-to-end baseline (this session, on the archive copy of `HEAD`):**
`sh tools/gate.sh` → rc 0, `gate: PASS steps=38/38 controls=410/410 … rights-cleared=1 … sources=17
refs-verified=0/4 sources-candidates=9 admissible=2 ledger-ids=9/9 ledger-freeze=3/3 ledger-columns=9/9
rights-joined=9 classes-covered=5/6 ledger-vocab=7/7 corpus-no=6 forms=10 stic-read-rows=4
stic-read-agree=3 stic-read-resolved=1 sources-selftest=26/26 … gates=143 lines=409`.
`refs-verified=0/4` and `history-commits=1` differ from the committed line only because an archive copy
carries neither the gitignored `refs/` cache nor the repository history. The five new controls plus the
positive `_good/sources` control were run separately: `control ok _good/sources`,
`controls=5/5`.

---

## 1. Threat-model verification (T-21-xx, one row per declared threat)

`CLOSED` = the stated mitigation is present **and** a committed stand-in fails for its own reason.
`ACCEPTED` = the residual is recorded as an accepted risk by a committed decision or record.
`OPEN` = the mitigation is absent or defeatable with the gate green.

| Threat | Cat. | Sev. | Disposition | Mitigation present? | Tested? | Verdict |
|---|---|---|---|---|---|---|
| **T-21-01** | Tampering | high | mitigate | **Yes.** `cmake -E sha256sum` recomputed per run against `FREEZE_REQUIRED` (`tools/check/sources-ledger.cmake:184-187, 230-268`); denominator named in the script, not counted from the pin file | control `source-ledger-drift` (3 EXPECT incl. `source-ledger-freeze-stale: data/sources/candidates.json`, FORBID the ids file) + case `ledger-form-stale`; re-ran: `control ok` | **CLOSED** |
| **T-21-02** | Repudiation | high | mitigate | **Yes.** two-direction set equality with distinct tokens (`:213-222`), `source-ledger-empty` on all three files (`:150-176`), three-column equality (`:299-334`) | control `source-ledger-drift` (id-missing + id-extra) and `source-ledger-freeze-ids` (list-only edit, FORBID the record's token); cases `ledger-empty-ids/-classes`, `ledger-src-mismatch`, `ledger-admissibility-mismatch` | **CLOSED** |
| **T-21-03** | Spoofing | high | mitigate | **Defeatable.** The rule is present (`source-candidates.cmake:222-225`) but its input `data/expected/source-deciding-tiers.ids` is **not** in `FREEZE_REQUIRED` and no count is enforced — see **F-01** | control `source-ledger-independence` proves the token fires; my mutation proves the *ceiling itself* moves with no failure | **OPEN** |
| **T-21-04** | Info disclosure | critical | mitigate | **Yes, as recorded.** No page opened (registry-only commits, `refs/` gitignored); `binary-ext.txt`, the NUL rule and the denylist unchanged; the residual is written at `docs/provenance.md:103-104` and never called checked | Attempt 3 below reproduces the residual and confirms it is declared, not claimed closed | **ACCEPTED** (declared residual) |
| **T-21-05** | DoS (of the gate) | high | mitigate | **Yes.** The toy mirror satisfies every new limb; its ceiling names only tiers its own tag file holds (`steps/sources.sh:404-412`), its pin is over its own bytes (`:429-437`) | fresh run: `control ok _good/sources`, `controls=5/5`, full gate 38/38 | **CLOSED** |
| **T-21-06** | Info disclosure | critical | mitigate | **Yes.** three forward tokens (`sources-ledger.cmake:369-400`), row grammar kept in `rights-lib.cmake` | control `source-ledger-rights` (4 EXPECT, FORBID the id-set tokens) | **CLOSED** |
| **T-21-07** | Elevation of a claim | high | mitigate | **No mechanism.** The stated mitigation is a *state* (`rights-cleared` stays 1), not a rule: nothing refuses a new `cleared` row — see **F-02** | mutation: `rights-cleared=1 → 2`, `manifests` and `sources` both green | **OPEN** |
| **T-21-08** | Repudiation | medium | mitigate | **Yes.** `rights-doc-row` requires the `item` phrase verbatim (`rights-lib.cmake:262-276`) | control `rights-ledger`; the phrase is committed in `docs/RIGHTS.md` in the same commit | **CLOSED** |
| **T-21-09** | Tampering | medium | mitigate | **Yes.** `source-ledger-rights-orphan` reverse direction (`sources-ledger.cmake:402-427`) | control `source-ledger-rights` EXPECT line `toy-orphan-rights` | **CLOSED** |
| **T-21-10** | Tampering | medium | mitigate | **Yes.** The scope sentence matches the code: four prefixes (`core/src/`, `runner/`, `tools/`, `host/`) and seven pages (`rights-lib.cmake:359-381`); the token count recomputes to **18** from `data/rights/*.json` | recomputed 18 and 4/7 by hand this session; `files` step green | **CLOSED** |
| **T-21-11** | Repudiation | high | mitigate | **Partly.** `classes-covered=<n>/<total>` and the per-class informational line are present (`sources-ledger.cmake:434-505`); the clause "21-03 refuses to flip while the numerator is short" does **not** exist in code and was superseded by D-66 | the count prints `5/6` and the uncovered class by name; the *flip* is an owner decision | **ACCEPTED** (D-66) |
| **T-21-12** | Repudiation | high | mitigate | **Yes**, with one gap. Forms digest is the third compared pin; `ledger-sha256` joins the form set to the record (`sources-ledger.cmake:700-728`); the form-commit sha is machine-read by nothing — **F-06** | case `ledger-form-stale`, control `source-verdict-contradicts` (`source-form-not-ancestor`) | **CLOSED** (F-06 recorded) |
| **T-21-13** | Tampering | high | mitigate | **Yes.** `verdict-contradicts-record` + `-partial` join form basis to extracted verdict (`:640-664`) | control `source-verdict-contradicts`: **8** EXPECT (six `no` keys, one `partial` upgraded, one wrong digest) + 3 FORBID; re-ran green | **CLOSED** |
| **T-21-14** | Tampering | medium | mitigate | **Yes.** `verdict-corpus.ids` compared both directions with a distinct token each, missing pin refused (`:600-620`) | cases `ledger-corpus-stale`, `-missing`, `-extra`; `verdict-duplicate` guard (`:585-592`) | **CLOSED** |
| **T-21-15** | Spoofing | medium | mitigate | **Yes.** every cite in a reader row must be `admissible` (`kinds/second-reader-stic.cmake:74-98`) | cases `ledger-second-read-nonadmissible`, `ledger-second-read-mixed-cite` | **CLOSED** |
| **T-21-16** | Elevation of privilege | critical | mitigate | **The stated condition does not exist.** Nothing refuses the `Complete` flip at `classes-covered=5/6`; the registry/flip atomicity half *is* present (`important-gates.sh:161-244`) | the flip is recorded as a delegated decision (**D-66**) with reversal evidence, not as an executable condition | **ACCEPTED** (D-66) |
| **T-21-17** | Info disclosure | critical | mitigate | **Yes, as recorded.** No page opened; strict shape rules on appended lines; residual at `docs/provenance.md:103-104`; `binary-ext.txt`, NUL rule and denylist unchanged | Attempt 3 reproduces it; the record declares it | **ACCEPTED** (declared residual) |
| **T-21-SC** | Tampering (supply chain) | high | mitigate | **Yes.** `git diff --name-only b3391d1..HEAD` over build/dependency surfaces returns only four `tools/check/*.cmake` files: no `CMakeLists.txt`, no `cmake/`, no package manager, no new dependency, no build target | `git diff` in this session | **CLOSED** |

**Counts:** 18 declared threats — **12 CLOSED**, **4 ACCEPTED** (T-21-04, T-21-11, T-21-16, T-21-17),
**2 OPEN** (T-21-03, T-21-07). Both open threats are `high`, i.e. at or above the `block_on` threshold,
so `threats_open = 2`.

**Unregistered flags.** `21-03-SUMMARY.md:426` carries a `## Threat flags` section stating "None new".
I disagree in one respect: the phase introduced a machine-read **rights disposition** (`cleared` vs
`owner-local-only`) as an authority input to the read rule, and that input has no invariant behind it
(F-02). It maps to T-21-07 rather than to a new threat, so it is not counted as an unregistered flag —
but the "None new" line is thinner than the surface.

---

## 2. Attempts 1–5 (each with a concrete demonstration)

### Attempt 1 — Elevation of a claim

| Sub-attempt | Result |
|---|---|
| An `admissible` row whose registry source is not `capture: hashed` | **Refused.** `"capture": "fetched"` on `SRC-gi-1980-catalog` → `source-candidates-unhashed: gi-1980-catalog/SRC-gi-1980-catalog` (plus `source-format: …/capture`). Also stood in by case `ledger-candidate-unhashed`. |
| A form whose `basis` contradicts the committed verdict | **Refused.** `gi-1980-catalog: registers-printed basis=prints-rule` on a committed `no` → `verdict-contradicts-record: gi-1980-catalog/registers-printed`. A `partial` upgraded to a rule → `verdict-contradicts-partial` (control `source-verdict-contradicts`). |
| A duplicated verdict line | **Refused.** A second `rows-per-frame-printed` line after the first → `verdict-duplicate: rows-per-frame-printed`. |
| A disposition changed in place rather than appended | **Accepted once the pin is re-taken.** `read_disposition: read-allowed-local-cache → not-held` on `gi-1980-catalog`, with the freeze pin and the forms page's `ledger-sha256` re-taken → **`sources` pass, rc 0**. See **F-07**. |
| A `cleared` rights disposition for a document nobody reviewed | **Accepted.** `owner-local-only → cleared` on `data/rights/gi-1980-catalog.json` → `manifests pass … rights-cleared=2` and `sources` pass. See **F-02**. |
| The frozen list's header count inflated (`candidates=9 → 12`) and re-pinned | **Accepted.** `ledger-ids=9/9`, step green. See **F-11**. |

### Attempt 2 — Tampering with the frozen object (the six Nyquist paths)

| Gap | Confirm / refute (from the code **and** a mutation) | Severity |
|---|---|---|
| **G-01** the classes file is unpinned | **CONFIRMED.** `FREEZE_REQUIRED` names three paths and `data/expected/source-classes.ids` is not one of them (`sources-ledger.cmake:184-187`). Deleting `trade-press-teardown` → `classes-covered=5/5`, rc 0. | **high** (F-04) |
| **G-02** the deciding-tier ceiling is unpinned | **CONFIRMED, and exploitable.** `data/expected/source-deciding-tiers.ids` is checked only for membership in `source-authority-tags.ids` (`source-candidates.cmake:230-238`). Appending `tier4-community` and making a hashed tier-4 row `admissible` → `admissible=3`, rc 0. | **high** (F-01) |
| **G-04** the printed counts are unpinned | **CONFIRMED, and worse than reported.** Deleting `gate_stat(admissible …)` → `admissible=` gone, rc 0; `pass-line.sh` checks only that a pass line exists and is last. Replacing the arithmetic with a literal → `admissible=2` while the ledger holds **3** admissible rows, rc 0. | **high** (F-03) |
| **G-05** the mapping-table denotations are unpinned | **CONFIRMED.** `VOCAB_ADM`/`VOCAB_RD` are membership sets, never word→pair pins (`sources-ledger.cmake:511-555`). `read-decides: admissible + not-held` → `ledger-vocab=7/7`, rc 0. | **medium** (F-05) |
| **G-03** `source-candidates-unknown-class`'s only stand-in is unregistered | **CONFIRMED.** `grep 'ledger-class-unknown\|unknown-class' data/expected/important-gates.ids` is empty; 31 `ORACLE-01` rows over 143 gate names exist and none covers it. | **low** (F-09) |
| **G-06** two one-off facts trusted | **CONFIRMED both halves.** (a) zeroing the `form-commit` sha in `data/expected/source-ledger-freeze.ids:10,12` and `docs/stic/source-ledger.md:145` → green; (b) adding a `case` arm with no inventory line → `sources-selftest=26/26`, green. | **medium** (F-06) / **low** (F-10) |

A seventh path the audit looked for and did **not** find: the pin file itself is not pinned, but a
re-taken pin is only meaningful together with a visible diff of the file it pins, so that is a review
property, not a gate property. It is recorded here so it is not mistaken for coverage.

### Attempt 3 — Rights regression (the phase's K3)

| Sub-attempt | Result |
|---|---|
| Commit a page image, a scan, an OCR dump or a passage — in `docs/stic/` and in `.planning/` | **Accepted, and declared.** A long passage with a quotation, plus the refused spellings `page-render`, `screenshot` and `cartridge-dump`, appended to `docs/stic/source-ledger.md` and to a `.planning/` phase record: `denylist`, `hygiene`, `text`, `integrity`, `files` and `sources` all green. This is `docs/provenance.md:103-104`'s stated residual — but see **F-08**: the phase's own two new pages are outside the refused-spelling scan, which is the cheapest possible widening and was not taken. |
| Bypass the `SRC-` whole-token scan by an unmatched spelling | **Refuted for the record, limited for prose.** A dotted `src_id` in the ledger is refused by the schema shape rule (`schema/source-candidates.txt:24`, the `match src_id` rule admitting only `SRC-[a-z0-9-]+` or `-`) → `source-candidates-format`. Dotted tokens in prose are caught as their prefix (`SRC-not-a-real-document.pdf` → `source-unknown-ref: SRC-not-a-real-document`), so the dot exclusion is the *safer* class, not a hole. Residual: a prose citation of a **registered** id with a dot suffix (`SRC-gi-1980-catalog.1997-reprint`) resolves to the registered prefix and is not reported — advisory, no rights effect. |
| A rights row with `tokens` non-empty | **Refused where it can bite.** A non-empty `tokens` array is a legal recorded answer (`rights-lib.cmake:192-194`) and *is* enforced: `rights_scan_naming` refuses the spelling in `core/src/`, `runner/`, `tools/`, `host/` and seven named pages (`rights-lib.cmake:352-412`). It is **not** enforced in `docs/` generally, `docs/stic/` or `.planning/` — the same residual as above. |
| A `cleared` disposition with no review | **Accepted.** See F-02. |

### Attempt 4 — Denial of service in the checker

| Sub-attempt | Result |
|---|---|
| A `while read` over an attacker-controlled file | **Bounded.** `steps/sources.sh` reads `$tmp/cand`, `$tmp/scan` and `$tmp/selftest.names`, each a temp file it built; every loop is `while IFS= read -r`, none re-reads its own output. No unbounded loop exists in the three new files; every `foreach(i RANGE 0 ${last})` is bounded by a JSON `LENGTH`. |
| A `grep -r` that blocks on `fifo.in` / `fifo.out` at the repository root | **Refuted.** There is no `grep -r`/`grep -R`/`find` at `$ROOT` in the new code or in `tools/gate.sh`, `tools/hygiene.sh`, `tools/check/binscan.sh`. The scan is `grep -E` over `$FILELIST` and one `grep -a -o -E` per file, each behind `[ -f "$ROOT/$f" ]`. Measured: with `fifo.in` added to `FILELIST` and a FIFO created at the root, `steps/sources.sh` completes and passes. |
| A temp file in a shared location without a trap | **Refuted.** `mktemp -d "${TMPDIR:-/tmp}/sources.XXXXXX"` + `trap 'rm -rf "$tmp"' EXIT` + `trap 'exit 1' HUP INT TERM` (`steps/sources.sh:30-32`); the selftest trees live under that one dir. |
| A FIFO where the checker opens a file it does not enumerate itself | **Confirmed, not git-reachable.** `file(GLOB right_rows "${ROOT}/data/rights/*.json")` then `file(READ)` (`sources-ledger.cmake:410-413`) — a FIFO named `data/rights/*.json` hangs `sources-ledger.cmake` indefinitely (measured: killed at 20 s). Git cannot store a FIFO, so the path needs a local hand-crafted file. See F-12. |
| Cost amplification through a tracked file | **Confirmed, advisory.** `data/expected/sources-selftests.ids` is unbounded: N lines build N trees and run 3 cmake scripts each (`steps/sources.sh:489-500`). F-13. |

### Attempt 5 — Information disclosure

| Sub-attempt | Result |
|---|---|
| An absolute local path or a home directory in a committed file | **Refuted.** `hygiene` over the 58 phase-touched files: `hygiene pass mode=tree hygiene-files=58`; over the whole phase directory plus those files: `hygiene-files=71`, pass. The one home prefix that existed (`21-RESEARCH.md`) was removed in the phase's own first commit `9b7fd1a`. |
| A private URL | **Refuted.** No `localhost`, `127.0.0.1`, `192.168.`, `file://`, `/Users/` or `/home/` in any of the 58 files. Registry URLs are public identity endpoints (`archive.org`, patent search). |
| The `refs/` cache path leaking into a record | **Refuted as a leak, by design.** `git ls-files | grep -E '(^|/)refs/'` is empty. The `refs/<SRC-id>.<ext>` spelling in `docs/stic/second-read-protocol.md` and in registry `local_path` values is a *project-relative* cache path that `source-candidates.cmake:212-220` requires; it discloses no host path and no home directory. |
| A rights-bearing filename in a committed file | **Refuted for names; see F-08 for prose.** `files` step: `binaries-listed=0`; no `.ivsc/.bin/.rom/.pdf/.png` tracked. |

---

## 3. Confirmed findings, ordered by severity

### HIGH

**F-01 — The deciding-tier ceiling can be widened with the gate green, admitting a community source as `admissible`.**
*Exploit path:* append `tier4-community` to `data/expected/source-deciding-tiers.ids` (one line; the file
is not in `FREEZE_REQUIRED`, `tools/check/sources-ledger.cmake:184-187`, and no count is enforced), add
one hashed registry row at `tier4-community`, make the matching candidate row `admissible` in both the
record and the frozen list, add its rights row, and re-take the three pin lines. Measured on an archive
copy: without the ceiling line → `source-ledger-tier: community-wiki/tier4-community`; with it →
`-- sources pass … sources-candidates=10 admissible=3 …`, rc 0. The tier rule itself is sound
(`tools/check/kinds/source-candidates.cmake:222-225`); only its *input* is mutable. This is T-21-03 —
"an emulator, a wiki or the project's own notes submitted as a deciding source" — reached through the
file the rule reads.
*Remediation:* add `data/expected/source-deciding-tiers.ids` (and `data/expected/source-classes.ids`)
to `FREEZE_REQUIRED` as a fourth and fifth pin line, and re-take the pin in `_good/tree` and in the
four overlays that already re-take "all three".

**F-02 — A `cleared` rights disposition is accepted with no evidence of any review, turning "nothing may be named" into "facts may be named".**
*Exploit path:* `data/rights/<candidate>.json` `disposition: owner-local-only → cleared`, with `note`
rewritten to anything non-blank. `rights-lib.cmake:185-190` only counts `cleared`; `:226-228` only
requires the `source` to resolve in the registry; `sources-ledger.cmake:381` explicitly *accepts*
`cleared` for a candidate. Measured: `manifests pass … rights-cleared=2`, `sources` pass, rc 0 — no
pin, no count gate, no invariant. `rights-cleared` is printed and compared to nothing, and the
`important-gates` registry has no row for it. The plan's T-21-07 mitigation ("every candidate row is
`owner-local-only` … `rights-cleared` stays 1") is a statement of today's state, not a mechanism.
*Remediation:* pin the cleared set — a `data/expected/rights-cleared.ids` inventory compared in both
directions, so a second `cleared` row is a named failure rather than a moved count.

**F-03 — The `sources` pass-line counts are not derived-checked: `admissible=<k>` can vanish or be replaced by a literal while the step and the gate stay green.**
*Exploit path:* (a) delete `gate_stat(admissible "${k}")` (`kinds/source-candidates.cmake:242`) — the
step still exits 0, the pass line is still last, `admissible=` is simply gone; (b) replace
`"${k}"` with `"2"` and add a third admissible row — measured output
`… sources-candidates=10 admissible=2 …` with three admissible rows in the record. `pass-line.sh:19-24`
checks presence and position only. `ORACLE-01` clause 7 claims the print and Phase 22's entry gate
(`admissible ≥ 1`) consumes it, so the value Phase 22 reads is a free variable.
*Remediation:* commit `data/expected/sources-pass-tokens.ids` and have `tools/gate.sh`'s per-step
replay compare the pass line's token set (not just its prefix) to that inventory.

**F-04 — The six-class vocabulary is unpinned: deleting the uncovered class dissolves the K1 denominator D-66's bounded negative rests on.**
*Exploit path:* delete the `trade-press-teardown` line from `data/expected/source-classes.ids`
(`sources-ledger.cmake:68` reads it; `:184-187` does not pin it). Measured: `classes-covered=5/5`, rc 0,
no uncovered-class line — the record would then read as complete per-class coverage, which is exactly
the unbounded negative D-66 forbids. Widening is symmetric and equally silent.
*Remediation:* the same fourth/fifth pin line as F-01, plus (optionally) a `classes=<n>` count compared
to the printed denominator.

### MEDIUM

**F-05 — The W11.3 mapping table's denotations are unpinned, so a committed case citing an old word can be silently re-pointed.**
*Exploit path:* `docs/stic/source-ledger.md` is not in `FREEZE_REQUIRED` and
`sources-ledger.cmake:511-555` checks membership in `VOCAB_ADM`/`VOCAB_RD` only. Rewriting
`read-decides: admissible + read-allowed-local-cache` to `admissible + not-held` → `ledger-vocab=7/7`,
rc 0. The CONTEXT decision's stated purpose ("so no committed case citing an old word is silently
re-pointed") is therefore not sampled.
*Remediation:* a `VOCAB_PAIRS` table inside `sources-ledger.cmake` pinning each of the seven words to
its expected pair and refusing a mismatch by word (~12 lines, no new file).

**F-06 — The `form-commit` sha is machine-read by nothing, and both records that carry it are unpinned.**
*Exploit path:* zero the sha in `data/expected/source-ledger-freeze.ids:10,12` (the pin file is not
itself pinned) and in `docs/stic/source-ledger.md:145` (not pinned). Measured: step green. Phase 22's
W13 ancestry proof would then descend from a sha no record names.
*Remediation:* a pure cross-check that the two committed records carry the same `form-commit` value,
refused by name (needs no git, so the history-blind container gate can run it).

**F-07 — W11.2's append-only rule has no mechanism: an in-place disposition edit passes once the pin is re-taken.**
*Exploit path:* change one candidate's `read_disposition` in place (understating what was read),
re-take `data/sources/candidates.json`'s pin line and the forms page's `ledger-sha256`. Measured:
`-- sources pass …`, rc 0. `data/sources/candidates.json:3` states "A row is appended, never edited"
and W11.2 requires it; nothing compares the file to its own history (the gate is history-blind by
design), so the rule rests entirely on review of the diff.
*Remediation:* state the rule as a review act in the ledger page rather than as a gate property, or
append a `data/expected/source-candidates.append-only.ids` list of `id`+`read_disposition` pairs that
may only ever grow.

**F-08 — The phase's two new documentation pages are outside the refused-spelling scan.**
*Exploit path:* `rights_scan_naming`'s page set is seven fixed paths (`rights-lib.cmake:359-360`) and
does not include `docs/stic/source-ledger.md` or `docs/stic/source-forms.md` — the two pages this phase
created. Measured: the refused spellings `page-render`, `screenshot` and `cartridge-dump` typed into
`docs/stic/source-ledger.md` produce no finding from `files`. The residual is declared
(`docs/provenance.md:103-104`), but the cheapest closure in the tree was not taken, and the phase's own
new prose pages are the most likely place for a rights-bearing name to appear.
*Remediation:* add both new pages to the `pages` list in `rights-lib.cmake:359-360` (a two-word change
that moves no finding today).

### LOW

**F-09 — `source-candidates-unknown-class` has no `important-gates` row (G-03).** Its only stand-in is
`ledger-class-unknown`, an unregistered in-step case, so GUARDRAILS-v0.5 **I7** ("a must-fail mechanism
registered under its requirement") is unmet for that one token. *Remediation:* one `mutant` row,
`gates` 143 → 144, `lines` 409 → 410.

**F-10 — A selftest `case` arm with no inventory line is silently dead (G-06b).** Measured: adding
`ledger-dead-arm)` to `steps/sources.sh` leaves `sources-selftest=26/26` and the step green, while the
step's own comment claims "the inventory and the harness cannot disagree" — it refuses one direction
only. *Remediation:* a `sources-selftest-dead: <name>` token for an arm absent from the inventory, plus
one mutant row.

**F-11 — The frozen list's header count `candidates=<n>` is compared to nothing.** Setting it to 12 over
a 9-row list and re-pinning → `ledger-ids=9/9`, green. The bytes are pinned, so only a re-pinned edit can
move it, which is why this is low. *Remediation:* one comparison of the header value to `ledger-ids`'
first field, refused by name.

**F-12 — A FIFO at `data/rights/*.json` hangs `sources-ledger.cmake` indefinitely.** `file(GLOB)` +
`file(READ)` (`sources-ledger.cmake:410-413`); measured, killed at 20 s. Not reachable through git (git
stores no FIFOs) and not reachable from `FILELIST`, so this needs a locally hand-crafted tree.
*Remediation:* guard the glob with `if(IS_DIRECTORY)`-style type checks, or read only paths enumerated
from `FILELIST`.

**F-13 — The in-step selftest inventory is unbounded.** `data/expected/sources-selftests.ids` has no
line bound, and each line builds a tree and runs three cmake scripts (`steps/sources.sh:489-500`), so a
tracked-file edit is a linear cost multiplier on every gate run. Advisory: an actor who can edit tracked
files has larger levers. *Remediation:* refuse an inventory over a named bound.

---

## 4. What this phase's security posture actually is

The phase opens no page, ships no binary, adds no network path and adds no dependency — verified, not
asserted: `git diff --name-only b3391d1..HEAD` over build and dependency surfaces returns only four
`tools/check/*.cmake` files; no `.ivsc/.bin/.rom/.pdf/.png` is tracked; `binaries-listed=0`;
`git ls-files | grep refs/` is empty; the two named pipes at the repository root are touched by nothing.

**That is not the whole story, and the phase is honest about the part that is missing.** The real
security object here is a set of *authority inputs* — which document may decide a field, which class
must be covered, what a rights disposition permits, what count Phase 22 reads — and four of those
inputs are policy files that no pin and no count protects: the deciding-tier ceiling (F-01, high), the
class vocabulary (F-04, high), the rights `cleared` disposition (F-02, high), and the printed
`admissible` count (F-03, high). Each was demonstrated with the gate green. The pattern is uniform and
worth naming: this phase built a very strong *comparison* machine (three compared pins, two-direction
set equality, three-column equality, a form-to-verdict join, a both-direction corpus pin — twelve of
eighteen threats are closed with a stand-in that fails for its own reason) and left the *policy files
that machine reads* outside it. A pin is only as strong as the set of files in `FREEZE_REQUIRED`, and
that set is named in a script and checked by nothing.

The second half of the honest answer is the rights residual: no page was opened, and the record says so
in `docs/provenance.md:103-104` in words that never claim a check. My attempt 3 reproduced exactly that
residual — a passage and three refused spellings committed in `docs/stic/` and in `.planning/` with six
scanning steps green — so the residual is real, declared, and *not* described as covered. The one place
it could have been cheaply narrowed (F-08, the phase's own two new pages) was not.

`ORACLE-01` is `Complete` under **D-66** at `classes-covered=5/6`, and D-66 is a recorded, reversible
owner decision that explicitly corrects the plan's stricter self-imposed flip condition. I classify
T-21-11 and T-21-16 as **accepted risk on that decision**, not as code defects — but the plan's threat
register still carries `mitigate` for both, which is now stale text and should be amended to `accept`
with the D-66 pointer.

**Nothing here is a rights violation.** No candidate page, image, scan, OCR dump or quotation entered a
tracked path in this phase, and the registry's `refs/`-relative cache paths disclose no host path. The
findings are about how strongly the *claims* are held down, not about material that escaped.

---

## 5. Recommendation

`status: findings`. Two open threats (T-21-03, T-21-07) and two more high findings (F-03, F-04) sit at
or above `block_on: high`. The four high findings share one cheap shape — **extend the frozen set and
pin the counts** — and the medium findings are each a few lines. Before Phase 22 consumes
`admissible=<k>` as its entry gate, F-01, F-02, F-03 and F-04 should be closed, because Phase 22 is the
phase that would move the ceiling and read the count.

## SECURITY AUDIT COMPLETE

**Phase:** 21 — The Closed Source Ledger and the Acquisition Contract
**Status:** `findings`
**Findings:** 4 high · 4 medium · 5 low = **13**
**Threats:** 18 declared — 12 closed · 4 accepted (T-21-04, T-21-11, T-21-16, T-21-17) · **2 open** (T-21-03, T-21-07)
**ASVS level:** 1 · **block_on:** high · **`threats_open`:** 2
