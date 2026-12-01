---
phase: "32"
slug: "the-content-envelope-and-the-fake-frontend"
status: verified
threats_verified: "18/18"
threats_open: 0
asvs_level: 1
block_on: high
created: "2026-12-02"
register_authored_at_plan_time: true
---

# Phase 32 — Security

> All three plans authored a `<threat_model>` at plan time (15 numbered threats plus one `T-32-SC` row per
> plan), so this audit **verifies that each mitigation exists in the code** rather than scanning for new
> threats. ASVS level 1, `security_block_on: high` (`.planning/config.json:50-51`): only an open threat at
> or above `high` would count toward `threats_open`.
>
> **Method, and what "verified" means here.** Every row below was checked against the working tree, not
> against a SUMMARY. Where a check could be executed it **was** executed in this audit's own process against
> the built artifacts at `4fc93658` (macOS arm64, `build/release`), and the command and its output are in the
> row's evidence. Where a check is structural (an allowlist, a pin, a commit's contents) the grep or the
> `git diff` is named. Nothing is carried over on the strength of a record.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| the frontend's content path → the adapter's reader | a path the frontend names crosses into `stat` then `fopen`/`fread`; a truncated, oversized, non-container or non-regular path is untrusted input | a path string, file bytes, a typed outcome |
| the frontend's system directory → the adapter | `exec.bin` and `grom.bin` are read from a directory the frontend names; only an *absent* `grom.bin` is a logged substitution | a path string, 8192 + 2048 bytes |
| the test TU → the shipped artifact | the interposition lives in a TU that **includes** the adapter; if it ever became a hook the shipped bytes and their pins would move | the adapter's own source, at compile time only |
| the frontend's own parser → the `.info` | a file a third party's parser reads crosses out of this repository; a key it cannot parse or a value that overstates is untrusted output | 17 key/value cells |
| the pin → the checker → the built artifact | three readers of one version; if any two were the same program a run could agree with itself | a version string, a key count, a vocabulary |
| the module → the core | the module is a build target over the same static objects; no seam enters `core/` | the core's existing public API only, plus one utility TU in the *probe* |
| the scanned tree → the rights naming scan | `docs/libretro.md` joined the page set; the `.info` sits in the `host/` prefix; `tools/check/rights-lib.cmake` is inside its own scope | page text, token/path pairs |
| the tracked tree → the build tree | the matrix, the probe and the `.info` are build-time or build-only; a tracked binary, an install rule or a release asset would make them members | nothing tracked |

---

## Threat Register

| Threat ID | Category | Severity | Disposition | Mitigation (as declared) | Where it exists | Status |
|-----------|----------|----------|-------------|--------------------------|-----------------|--------|
| T-32-01 | Denial of service | high | mitigate | stat **before** open on all three paths (W21/W25); a non-regular path is refused by name before anything can block; every read capped one byte above the size the core accepts; `TOO_LONG` is a named refusal, never a truncation; the matrix's non-regular limb uses a **directory** and the FIFO limb lives in the suite, under the watchdog | `host/libretro/ivs_libretro.c:271-280` (`lr_stat_kind`), `:298-326` (`lr_read_file`: `stat` at `:304`, `fopen` at `:310`, `fread(cap+1)` at `:314`, `TOO_LONG` at `:320-322`); three call sites `:978`, `:999`, `:1021`; FIFO limb `tests/runner-process-tap.sh:3439-3460`; directory limb `tests/ivs_libretro_refusals.c:325,406` | **VERIFIED** |
| T-32-02 | Tampering | high | mitigate | the count is per planted path, never a total; the binary refuses **itself** on `intercepted=0`; `--misplant` is the committed stand-in; the shipped `MODULE` is byte-identical (no `#ifdef`, no hook) and its export/import/shape pins are unmoved | `tests/ivs_libretro_refusals.c:88-90` (per-path counters), `:121-176` (four wrappers delegating to the real calls), `:178-188` (function-like macros, `#include "libretro/ivs_libretro.c"`, the four `#undef`s), `:495-500` (self-refusal), `:555-556` (`--misplant`); `tools/check/libretro-refusals.sh:172-176`; `grep -n '#ifdef\|#ifndef' host/libretro/ivs_libretro.c` → the single hit is a comment (`:39`) | **VERIFIED** |
| T-32-03 | Repudiation | high | mitigate | both `refuse:` and `retro_unserialize` print `IVS_REASON_<n>` from the core's own report and invent no name; the case resolves the number through `api-reasons.ids`; a row expecting the adapter's own refusal refuses a case that prints a reason | `host/libretro/ivs_libretro.c:1102` (load path, from `srep.reason`), `:838-848` (unserialize, report zeroed and `struct_size` set first); `tools/check/libretro-refusals.sh:127-160` (`resolve_reason`/`compare_reason`, both directions); `data/expected/api-reasons.ids:7,9`; `data/expected/libretro-refusals.ids` reason column | **VERIFIED** |
| T-32-04 | Tampering | medium | mitigate | the offset, widths, frame count and expected reason are committed data; every offset is **anchored** against `ivsn-literals.ids` before use; reason pinned to 74 **and** the unresealed flip must report a different nonzero reason; the reseal uses the tree's own SHA-256 TU | `tests/ivs_libretro_probe.c:942-1025` (anchors: length/`total-bytes`, `header-prefix-hex`, `params-digest-sha256` at offset 120, the committed words row, `trailer+32 == len`), `:1068-1090` (`unsealed == sealed` refused; `ivs_sha256_digest(d, trailer, d + trailer)` at `:1079`); `data/expected/libretro-state.ids:33-38`; `tests/CMakeLists.txt:795` | **VERIFIED** |
| T-32-05 | Elevation of privilege | medium | **accept** | the allowlist bounds the whole filesystem surface to `fopen`/`fread`/`fclose`/`stat`/`ferror`; the deny set refuses `open`, `openat`, `opendir`, `readdir`, `socket`, `connect`, `getenv`, `clock_gettime`, `time`, `system`, `popen` **even when listed**; this phase adds no name to either file | `data/expected/libretro-imports.ids` (five filesystem rows, each with its reason), `data/expected/libretro-import-denies.ids` (11 names); enforcement `tools/check/host-symbols.sh:39-45` (`--deny`), plumbed at `tests/runner-process-tap.sh:3017-3019`; `git diff d5e10a8f..HEAD -- data/expected/libretro-imports.ids data/expected/libretro-import-denies.ids` → empty; `grep -rn 'opendir\|readdir\|openat\|scandir\|realpath' host/libretro/ tests/ivs_libretro_refusals.c tests/ivs_libretro_probe.c` → no hit | **VERIFIED** (accepted risk AR-32-01) |
| T-32-06 | Information disclosure | medium | mitigate | the strings name `exec.bin`, `grom.bin` and the content path's **class**, never a directory or a user name; `hygiene --tree` runs before each commit and its verdict is in the SUMMARY | `host/libretro/ivs_libretro.c:980-1050` (six + six + six sentences, none carrying a path); `sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3371 hygiene-selftest=3/3`, exit 0; `git diff d5e10a8f..HEAD` over non-record files → no `/Users/`, `/home/`, `/tmp/` line added | **VERIFIED** in the tree — see RR-32-02 for the history |
| T-32-07 | Repudiation | high | mitigate | W26's four mechanisms in one place: a closed vocabulary per key in the pin; a **pair** count that fails when a vocabulary loses a word; a blank refused by the row's own separator; `display_version` cross-checked against the **built artifact's** own answer | `host/libretro/ivs_retro_libretro.info:44,55`; `data/expected/libretro-info.ids:79,87` (third column `true\|false`, `@version`); `tools/check/libretro-info.sh:140` (`-blank`), `:143` (one-side quote), `:161` (vocabulary), `:171` (expected cell), `:178` (built ≠ header), `:189` (pair count) | **VERIFIED** |
| T-32-08 | Tampering | high | mitigate | no key name appears in the checker — it reads keys from the pin only; the pin's row count is the denominator; four judge limbs prove each refusal live, each declaring its complete token set | `tools/check/libretro-info.sh` — the only key-name hit is a **comment** (`:28`); judging code is key-agnostic (`:114-183`); judge limbs `tests/runner-process-tap.sh:4441-4527` (`missing`/`blank`/`unknown`/`value`, each vacuity-guarded on "changed nothing") | **VERIFIED** |
| T-32-09 | Information disclosure | medium | mitigate | `savestate` is an `owner-local-only` token and the file sits in `host/`, so exactly one appended `rights-pinned.ids` pair carries a stale check; `savestate_features` does not fire because `_` is in the boundary class; the file carries no owner image name, digest or absolute path | `data/expected/rights-pinned.ids:34`; `tools/check/rights-lib.cmake:496-500` (bounded match `[^A-Za-z0-9_-]`, so `_` is a boundary), `:526-534` (`rights-pinned-malformed`, `rights-pinned-stale`); a token scan over all 20 `refused`/`owner-local-only` tokens finds **one** hit in the `.info` (`savestate`) and **none** in the page | **VERIFIED** |
| T-32-10 | Tampering | medium | mitigate | the denominator is the ids file's own count minus the printer named by **one literal**, judge ids excluded by the **regex**; the numerator is read with a previous-line variable, never `getline`; both sets come from one population; two negative limbs prove each refusal | `tests/runner-process-tap.sh:4536-4596` (`_self=runner-process.libretro.cases`, `prev` retained, `^runner-process[.]libretro[.]`), `:4601-4658` (`libretro-cases-token` / `-missing` / `-extra` / `-vacuous`, both near-misses required) | **VERIFIED** |
| T-32-11 | Denial of service | low | mitigate | the checker stats before it opens (W21) and refuses a non-regular file by name in under a second; the file is small and read once; no unbounded read, no directory walk | `tools/check/libretro-info.sh:69-74` (`[ ! -f … ]` over all three inputs before any read); executed: a FIFO as the `.info` → `-- FAIL libretro-info-inventory-missing: …/info.fifo`, exit 2, **0.00 s**; a directory as the pin → same token, exit 2 | **VERIFIED** |
| T-32-12 | Information disclosure | high | mitigate | the page joins the scan **in the same commit it is written**, measured clean before the widening, and the control's overlay page proves the new scope is live rather than assumed | `tools/check/rights-lib.cmake:447-451` (`docs/libretro.md` in the 12-entry `set(pages …)`); one commit `acc7977a` carries the page, the `set()` entry, the control's `EXPECT` line and its overlay; `tools/check/controls/rights-naming-ledger-pages/{EXPECT,overlay/docs/libretro.md}`; a scan of the page against all 20 tokens → **0 hits** | **VERIFIED** |
| T-32-13 | Repudiation | high | mitigate | the claim tripwire's ten-word list is live on `docs/**/*.md` and every claim-word line carries `[nc]` or a claim tag; the `## Claims` paragraph names `data/claims.json` and the token and states the phase mints nothing, condition on the same line; two negative sections say what the page is not | `tools/check/steps/text.sh:37-58` (the ten words, the `[nc]`/`[claim:CL-nnnn]` waiver, `FILELIST` scope); `docs/libretro.md:182-194` (`## Claims` with `[nc]`, `## What this page is not`); executed: the step's own grep over the page → **no untagged hit** | **VERIFIED** |
| T-32-14 | Tampering | medium | mitigate | the widening is one `set()` entry plus a dated paragraph that **spells neither refused token**; `if(NOT EXISTS …) continue` means the `_good` tree needs no copy, so a widening cannot be silent | `tools/check/rights-lib.cmake:442-451` (dated paragraph, no token spelled — a scan finds **0** hits in this file), `:344-350` (`NOT EXISTS` → `continue`), `:415-420` (the control named as the stand-in) | **VERIFIED** |
| T-32-15 | Repudiation | medium | mitigate | the correction is an **appended dated note** that keeps the phase's words, carries the arithmetic, cites the record that already held it, and names the recompute command instead of a figure a sibling plan could stale | `.planning/ROADMAP.md:438-442` (`2572 × 2 = 5144`, the `31-REVIEW-FIX.md` citation, the `awk … \| wc -l` command, "no current figure is given here on purpose") | **VERIFIED** |
| T-32-01-SC | Tampering | high | mitigate | no package manager is invoked and no dependency is added; the matrix links the tree's own `ivs_core`/`ivs_refpcm`, the probe links no core library and compiles one core utility TU | `tests/CMakeLists.txt:795-797,833-838`; `git diff d5e10a8f..HEAD -- package.json package-lock.json requirements.txt Cargo.toml Cargo.lock pyproject.toml vendor/ CMakeLists.txt` → empty; `grep -nE '\b(npm\|pip\|cargo\|brew\|apt-get)\b' tools/check/libretro-*.sh` → no hit | **VERIFIED** |
| T-32-02-SC | Tampering | high | mitigate | the `.info` checker is `awk` and `sh` over committed files; the case spawns one child; no install task exists | `tools/check/libretro-info.sh` (no subprocess other than `awk`/`sed`/`mktemp`), `tests/runner-process-tap.sh:4411-4527` | **VERIFIED** |
| T-32-03-SC | Tampering | high | mitigate | the plan writes one Markdown page, one `set()` entry, one overlay file and one `EXPECT` line; no dependency and no install | `git show --stat acc7977a` (4 files, +219/−2, no manifest) | **VERIFIED** |

*Severity order: critical > high > medium > low. With `block_on: high`, only an open `high` or `critical`
threat would count toward `threats_open`.*

**Composition of the count:** 15 numbered threats (`T-32-01`…`T-32-15`) + 3 supply-chain rows (each plan's
`T-32-SC`, disambiguated here by plan) = **18 verified, 0 open, 0 gaps**.

---

## Executed evidence (this audit, at `4fc93658`)

Every line below was produced by this audit's own process. Scratch fixtures were built under one
`mktemp -d` and are removed; no tracked path was written except this file.

| # | Command (abridged) | Output | Threat |
|---|--------------------|--------|--------|
| 1 | probe + module, content path = **FIFO with no writer** | `LOG: ivs: retro_load_game refused: the content path is not a regular file`; `-- libretro-load rc=0 ms=0`; wall clock **0.003 s** — the stat refused it, nothing blocked | T-32-01 |
| 2 | content path = **directory** | same named refusal, `ms=0` | T-32-01 |
| 3 | content path = 131 257-byte file (cap 131 256) | `the content is larger than the container maximum` | T-32-01 |
| 4 | `exec.bin` = 8 193 bytes (cap 8 192) | `exec.bin is longer than 8192 bytes` | T-32-01 |
| 5 | `ivs_libretro_refusals <sys> <work>` then the comparator | `-- libretro-refusals named=6/6 limbs=7 intercepted=20`, exit 0; the run prints `reason=IVS_REASON_1` for `truncated/short` and `IVS_REASON_3` for `wrong-signature/magic` | T-32-02, T-32-03 |
| 6 | `… --misplant` then the comparator | binary exit **1**, seven `-- FAIL libretro-refusals-nothing: case=… intercepted=0` | T-32-02 |
| 7 | `ivs_libretro_probe --mode state` | `-- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1 input=1`, exit 0 | T-32-04 |
| 8 | `sh tools/check/libretro-info.sh <.info> <pin> <ivs.h> 0.5.0` | `-- libretro-info keys=17/17 unknown=0`, exit 0 | T-32-07, T-32-08 |
| 9 | the same, built version `0.5.1` | `-- FAIL libretro-info-version: the built artifact answers 0.5.1 and the header states 0.5.0`, exit 1 | T-32-07 |
| 10 | `.info` with `savestate = "portable"` / an extra key / a blank `authors` / a duplicated key | `libretro-info-value: savestate (printed portable, allowed true\|false)`; `libretro-info-unknown: compatibility_rating`; `libretro-info-blank: authors`; `libretro-info-duplicate: is_experimental` — four refusals, four names, exit 1 each | T-32-07 |
| 11 | FIFO / directory as the `.info` or the pin | `-- FAIL libretro-info-inventory-missing: …`, exit 2, immediate | T-32-11 |
| 12 | the claim-word grep over `docs/libretro.md` | no untagged hit (`[nc]` on the two claim sections) | T-32-13 |
| 13 | a token scan over all 20 `refused`/`owner-local-only` tokens | page **0**, `.info` **1** (`savestate`, the pinned pair), `rights-lib.cmake` **0** | T-32-09, T-32-12, T-32-14 |
| 14 | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3371 hygiene-selftest=3/3`, exit 0 | T-32-06 |

---

## The two review Criticals

Both were reproduced as **open** by `32-REVIEW.md` and both are **closed** in the code, with the near-miss
re-run by this audit rather than taken from `32-REVIEW-FIX.md`.

| Finding | What was open | Where it is closed now | Near-miss this audit ran |
|---|---|---|---|
| **CR-01** | the matrix printed `reason=IVS_REASON_<n>` and **nothing read it**: `truncated/short` and `wrong-signature/magic` share one expected text on purpose, so `wrong-signature` passed on a truncated image and any number at all passed | `tools/check/libretro-refusals.sh:127-160` resolves the printed number to a **name** through `data/expected/api-reasons.ids` and compares names in both directions; a `-` row refuses a case that suddenly prints a reason; `case_field` reads a last-position field by prefix (`:100-118`) | a run whose `wrong-signature/magic` reports `IVS_REASON_1` → `-- FAIL libretro-refusals-reason: … printed=IVS_REASON_1 resolved=IVS_REASON_TRUNCATED expected=IVS_REASON_MAGIC`, exit 1; `IVS_REASON_999` → `resolved=nothing`, exit 1 |
| **CR-02** | the expected text was compared with `grep -F` (a substring), and the `absent` sentence was a strict **prefix** of the read-error sentence — the one distinction the typed reader exists to make, unenforced by the mechanism judging it | `tools/check/libretro-refusals.sh:121-125` (`case_detail`: the fixed channel prefix and the ` (IVS_REASON_<n>)` suffix removed, neither by search) and `:180` (`grep -q -F -x`, whole-line equality) | the accept run's own bytes with the `absent` echo replaced by the read-error echo → `-- FAIL libretro-refusals-text: absent/absent`, exit 1 |

**Did either fix leave a new surface?** No, and this is the part that had to be checked rather than assumed:

- CR-01's fix added a **third argument** to the comparator — a new input file, so a new potential blocking
  read. It is stat-ed before it is opened (`tools/check/libretro-refusals.sh:65-74`, the same `[ ! -f ]`
  shape T-32-11 verifies), and the only thing read from it is a name matched against a digits-only pattern
  (`resolve_reason`, `:127-134`) — a non-numeric `reason=` field resolves to nothing rather than being
  interpolated anywhere.
- CR-01's fix deliberately pins **no number**: the pin carries a name, the number lives only in
  `api-reasons.ids`, so the fix removed a second copy of a fact rather than adding one.
- CR-02's fix does not weaken the comparison to make the accept run pass: it reduces each echo to the
  refusal's own **sentence** by two fixed removals, and a detail that does not carry the adapter's prefix is
  compared whole and fails.
- Neither fix touched `host/libretro/ivs_libretro.c`'s filesystem surface, and the four pins that bound it
  (`libretro-imports.ids`, `libretro-import-denies.ids`, `libretro-symbols.ids`, `libretro-abi-shape.ids`)
  are byte-unmoved across the whole phase: `git diff d5e10a8f..HEAD -- <those four>` is empty.
- The two Warning fixes that did touch the adapter are behaviour changes with no new surface: WR-01 changed
  one log sentence and moved its pin cell in the same commit (`be6d4fac`); WR-04 zeroes `sched_n`,
  `consumed` and `words` after a successful restore (`host/libretro/ivs_libretro.c:1075-1077`), which is a
  clear of three in-struct counters and allocates, opens and reads nothing.

---

## ASVS notes

**V5 — Validation, Sanitization and Encoding (level 1).** The phase's whole untrusted-input surface is a
path string the frontend names and a file it names as content. Both are validated by *kind* before use
(`stat` → `S_ISREG`, `ivs_libretro.c:271-280`) and by *size* on every read (`cap + 1`, `:314`), and every
failure is a distinct named outcome rather than a shared branch (`:286-293`, six outcomes, three exhaustive
`switch`es). Output that leaves the repository — the 17 `.info` cells a third party's parser reads — is
validated against a closed vocabulary per key, with the version cross-checked against the built artifact
(`libretro-info.sh:171,178`). No string from an untrusted source reaches a format string: the only `printf`
family call with a `%` and a variable is the reason number, printed as `%u` into a bounded `detail[96]`
(`ivs_libretro.c:845,1102`). No encoding or escaping is needed anywhere in this phase because nothing is
emitted into a markup or query context.

**V6 — Stored Cryptography (level 1).** One digest is used: SHA-256 over the snapshot trailer. The phase
adds no cryptographic implementation — the probe **compiles the tree's single** `core/src/common/ivs_sha256.c`
(`tests/CMakeLists.txt:795`) rather than writing a second one, which is the control that matters here: a
second hand-written SHA-256 would be a copied constant table (R17) and a second implementation of a
security-relevant digest. The digest is not used as a secret, a MAC or a key; it is an identity check whose
purpose is to make a cross-build restore refuse with reason 74 rather than accept silently, and the audit
confirmed both directions live (reason 74 resealed, reason 70 unresealed, `unsealed != sealed` enforced at
`ivs_libretro_probe.c:1087-1090`). No key, credential or random value exists in this phase's surface.

---

## Accepted Risks Log

| Risk ID | Threat Ref | Severity | Rationale | Accepted By | Date |
|---------|------------|----------|-----------|-------------|------|
| AR-32-01 | T-32-05 | medium | The module's filesystem surface is bounded by an **allowlist** (five names, each with a stated reason) and a **deny set** that refuses 11 capability names even when the allowlist lists them, so a new capability requires two visible edits and not one. The residual is that the bound *is* the allowlist: a name added to both files in one commit would pass the gate. It is accepted rather than mitigated further because the alternative — deriving the surface from the source — would be a second implementation of the compiler's own answer, and because the deny set makes the interesting names (`open`, `openat`, `opendir`, `readdir`, `socket`, `connect`, `getenv`, `clock_gettime`, `time`, `system`, `popen`) fail loudly. No name was added in this phase (the diff is empty). Below `block_on: high`, so it does not count toward `threats_open`. | delegated (`.planning/AUTONOMY.md`; the plan recorded the acceptance at plan time and this audit confirms the bound exists) | 2026-12-02 |

---

## Residual Risks

| ID | Risk | Severity | Where it stands |
|----|------|----------|-----------------|
| RR-32-01 | **The seventeen `.info` key spellings are `[ASSUMED]`.** No spelling is committed anywhere in this tree and plan 32-02's session read no network page, so a wrong spelling cannot fail this gate (`libretro-info-unknown` only refuses a key the pin does not carry). | low | Recorded in `data/expected/libretro-info.ids`'s `[ASSUMED]` block with its consequence and its one-line fix. Bounded by non-membership: the file is never installed, never a release asset and named by no `install(` rule (`grep -n 'install(' host/CMakeLists.txt` → no hit) — a wrong spelling is a recorded defect in this repository, not a shipped one. |
| RR-32-02 | **The tree is clean; eleven commits of this phase's history are not.** `hygiene --tree` passes (`hygiene-files=3371`), and `hygiene --history --since e7db6980…` prints **11** `hygiene-history-home-path` findings — a scratch path inside `32-VERIFICATION.md`'s own pre-`347253d1` text, carried by the eleven commits that included the file. | low | Re-measured by this audit (11, not quoted). Only a pin append or an owner rewrite can close it; the tree carries no such path today (`grep` over the phase records finds only the **pattern text** of the check itself). Carried to Phase 33's close as forward obligation 7, which owns `tools/release-readiness.sh` and `data/expected/hygiene-history-pinned.ids`. |
| RR-32-03 | **`T-32-06`'s mitigation is a *procedure* (`hygiene` before each commit), not a mechanism on the sentence strings themselves.** A future log line could name a directory and nothing in the gate would refuse it by name. | low | The six-per-path sentences are static literals in one function and the matrix's comparator now refuses any detail that is not whole-line equal to its pin, so a changed sentence fails `libretro-refusals-text` — an accidental widening is caught, a deliberate one is a review question. |
| RR-32-04 | **`rights-pinned.ids`'s fifth pair is the acceptance, not a mitigation.** The `.info` must carry `savestate` to be parseable, so the token is suppressed rather than renamed; the stale check turns a later deletion into a failure. | low | `data/expected/rights-pinned.ids:34` with its justification; `rights-pinned-stale` is a FAILURE (`rights-lib.cmake:533`). No owner image, digest or absolute path is in the file (`grep -Ei '[0-9a-f]{16,}\|\.png\|\.jpg\|screenshot\|owner'` → no hit). |
| RR-32-05 | **The interposition can only ever be as faithful as four wrappers.** `wrap_fread`/`wrap_fclose` attribute a call through a single `f_is_planted` flag rather than by stream identity, which is sound only because the adapter reads one file at a time. | low | Stated in the file's own header (`tests/ivs_libretro_refusals.c:88-95`); the four wrappers delegate to the real calls, the macros are function-like so `struct stat sb;` survives, and the wrappers are defined **before** the macros so they cannot recurse. A future adapter that opened two files concurrently would make the attribution ambiguous, and the per-case `total=` column would be the first thing to look at. |

---

## Sign-Off

- [x] All `<required_reading>` loaded before analysis (`32-0{1,2,3}-PLAN.md` threat models, `32-REVIEW.md`,
      `32-REVIEW-FIX.md`, `32-RESEARCH.md` §15, `31-SECURITY.md`, `GUARDRAILS-v0.7.md` W21/W25/R17/R18)
- [x] Every threat classified by disposition before verification (17 `mitigate`, 1 `accept`)
- [x] Every row cites a `file:line` in the tree; 12 of the 18 threats were **re-executed** in this audit
      (T-32-01/02/03/04/06/07/08/09/11/12/13/14) and the other 6 were verified structurally (an allowlist, a
      pin diff, a commit's contents)
- [x] `## Threat Flags` checked: `32-03-SUMMARY.md:295` says "None new", and 32-01's and
      32-02's summaries carry no flags section at all; none was found here either — the review's two Criticals were *comparison* defects inside
      already-declared boundaries (T-32-02/T-32-03/T-32-01's judged text), not new surface
- [x] Implementation files never modified; no file written except this one
- [x] Accepted risk AR-32-01 documented with its bound
- [x] `threats_open: 0` confirmed — no open threat at or above `block_on: high`
- [x] `status: verified`

**Approval:** verified 2026-12-02

---

## Conclusion

Phase 32's declared surface is real and every declared mitigation is present in the code, not merely in the
plans: the typed reader stats before it opens and caps every read one byte above the core's limit
(`ivs_libretro.c:271-326`), so a FIFO handed to the module is refused by name in **0.003 s** rather than
blocking a frontend that has no watchdog, and a directory, an oversized cartridge and an oversized
`exec.bin` are each refused by their own sentence; the interposition is an **include** and not a hook, with
per-path counters, a self-refusal on `intercepted=0` and a committed `--misplant` stand-in, while the four
pins that bound the shipped bytes are unmoved across the phase; the `.info`'s claims are held by a closed
vocabulary, a blank refusal, an unknown-key refusal and a three-reader version cross-check that this audit
fired four times with four distinct tokens; the rights surface gained exactly one page and one pin pair, both
proved live by a control overlay; and the reseal's cross-build case cannot be satisfied by a trailer mismatch
because the probe requires **both** reason 74 (resealed) and a different nonzero reason (unresealed) and
refuses a reseal that changed nothing. The review's two Criticals were genuine and were the most interesting
finding of the phase — both lived in the **comparison** rather than in the code under test, so the gate was
green while the matrix could pass a truncated image as a signature defect and an absent path as a read
error — and both are closed with near-misses this audit re-ran and watched fail, without leaving a new input
un-statted, a number pinned twice or a comparison relaxed to make the accept run pass. The one accepted risk
(T-32-05, medium) is below the blocking threshold and is recorded with the bound that makes it tolerable; the
five residuals are recorded with where each one stands, and the one that is a real (if low) exposure — eleven
history commits carrying a scratch path that the tree no longer contains — is a Phase 33 close obligation
rather than a Phase 32 gap, because no code, pin, case or token can move it. **`threats_verified: 18/18`,
`threats_open: 0`.**
