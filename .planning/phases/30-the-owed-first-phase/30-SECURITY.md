---
phase: "30"
slug: "the-owed-first-phase"
status: verified
threats_open: 0
asvs_level: 1
created: "2026-11-30"
---

# Phase 30 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.
> Both plans authored a `<threat_model>` at plan time, so this audit **verifies that each mitigation
> exists** rather than scanning for new threats (ASVS L1, `security_block_on: high`).

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| the gate ↔ committed evidence | every check step reads committed data under `data/expected/` and `data/profiles/`; nothing in the gate may write into `data/` | field ids, include basenames, member names, count pins |
| the generator ↔ the tree | `tools/check/profile-sweep.cmake` regenerates the table and compares it to the committed one; its only write path is `-DOUT`, which the gate never passes | the 29-row sweep table |
| the history reader ↔ git history | `tools/hygiene.sh --history` walks the real object database; `tools/release-readiness.sh --history-incremental` walks `<baseline>..HEAD` only | commit shas, file paths, matched findings |
| the pin ↔ the scan | `data/expected/hygiene-history-pinned.ids` is an assertion about what a scan reports, so a pair may enter only from the scan's own output | pinned `(token, sha10)` pairs |
| the selftest ↔ the tree | eight profile cases and six history cases build scratch trees under `mktemp -d` with a trap; the real tree is asserted untouched afterwards | fixtures only |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-30-01 | Tampering | `profile.sh` selftest fixtures | high | mitigate | every fixture path under one `mktemp -d` with the harness's own trap; each child run passes `ROOT=$_t`; Task 2's probe asserts the real tree is still 65 rows and a pin of 65 after the run. Verified: `tools/check/steps/profile.sh` trap + `profile-selftest=65/65` at `05b6cc9a` | closed |
| T-30-02 | Tampering | `data/expected/profile-sweep.ids` | high | mitigate | the gate regenerates and compares cell by cell in **both** directions plus a whole-file sha256 compared last (`profile-sweep.cmake:598-599`), so a hand-edited row is a named finding | closed |
| T-30-03 | Repudiation | `sweep=` on the pass line | medium | mitigate | the figure is read from the committed table and compared to `profile-sweep-count.ids`; reading it from the regeneration is refused in the action text | closed |
| T-30-04 | Information disclosure | the table, the count pin, every refusal token | medium | mitigate | field ids, include basenames and member names only; refusal tokens print repo-relative paths; `hygiene --tree` clean in the SUMMARY | closed |
| T-30-05 | Denial of service | `profile-sweep.cmake` at a pinned path | high | mitigate | stat before open (W21): `not a regular file` refusals at `:229`, `:461`, `:655`, never an `fopen` that can block on a FIFO | closed |
| T-30-06 | Elevation of privilege | the `-DOUT` write path | medium | mitigate | the generator writes only under `-DOUT`; `grep -c DOUT tools/check/steps/profile.sh` = 0, so the gate passes none, and the selftest passes one under its own `$_t` | closed |
| T-30-07 | Tampering | `important-gates.ids` and its toy mirrors | high | mitigate | one commit carries the rows, 11 toy registries, 10 toy count files and the `EXPECT` literal; the verify recomputes every toy count from its own registry and refuses a dirty tree | closed |
| T-30-08 | Spoofing | `scanned-through=` in the pin | high | mitigate | three proofs before any scan: 40-hex shape (`release-readiness.sh:148`), `git cat-file -e` (`:159`), `git merge-base --is-ancestor`; an empty range prints `new=not-asserted` and no findings line | closed |
| T-30-09 | Tampering | the pin's pairs | high | mitigate | a pair enters only from the full scan's output; Task 3 compares the pin to a fresh full scan in both directions (`FULL` = `PINS`), so a hand-added and a dropped pair are each a failure | closed |
| T-30-10 | Information disclosure | the pin's block, the SUMMARY, the commit message, the plan | high | mitigate | the planted shape is assembled at run time (`release-readiness.sh:319`, `printf '%s/%s/x' "/Users" "planted"`), so no tracked file carries the concatenated path; `hygiene --tree` runs before every commit | closed |
| T-30-11 | Denial of service | the full scan reaching the gate | high | mitigate | `steps=38` unmoved and the real history is never scanned by a step: the one step that invokes `--history` (`tools/check/steps/hygiene-history.sh:61`) sets `GIT_DIR` to a throwaway one-commit repository, which is why the gate prints `history-commits=1`. **Precision note:** the register's wording ("never from a step") is broader than the mechanism — a step does invoke `--history`, on a fixture repo. The threat is closed by the `GIT_DIR` scoping and the measured `history-commits=1`, not by the absence of a caller | closed |
| T-30-12 | Tampering | the selftest's scratch repositories | medium | mitigate | `GIT_CONFIG_GLOBAL=/dev/null`, `GIT_CONFIG_NOSYSTEM=1`, `git init --template=`, fixed identity with `commit.gpgsign=false`; every repo under `mktemp -d` with its trap | closed |
| T-30-13 | Repudiation | the finding comparison | medium | mitigate | the token's `new=` and the prose line's `new` are parsed separately and asserted equal before printing; `history_compare` deduplicates by pair, never by token alone | closed |
| T-30-SC | Tampering | npm/pip/cargo installs | high | mitigate | no package manager is invoked and no dependency is added: the phase's diff is one cmake generator, one step, two shell scripts, three data files and the records. No `[ASSUMED]`/`[SUS]` row is needed | closed |

*Severity: critical > high > medium > low — only open threats at or above `security_block_on` count toward `threats_open`*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-30-01 | T-30-09 | Two pinned pairs (`5a9d2ead73`, `6d11e4e27e`) were retired to prose because their commits are absent from the object database, so the plan's `>= 28` literal reads 26. The both-directions invariant passes; the residual is that the pin now records two findings it cannot re-derive | Delegated decision (autonomous run, `30-02-SUMMARY.md` deviation 6) | 2026-11-30 |

*Accepted risks do not resurface in future audit runs.*

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-11-30 | 14 | 14 | 0 | orchestrator (ASVS L1 mitigation-existence audit; auditor not spawned — the workflow's short-circuit applies at `threats_open: 0`, `register_authored_at_plan_time: true`, `asvs_level: 1`) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-11-30
