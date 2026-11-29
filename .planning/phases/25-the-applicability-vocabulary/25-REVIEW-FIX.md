# Phase 25: Code Review Fix Report

**Fixed at:** 2026-11-29
**Source review:** `.planning/phases/25-the-applicability-vocabulary/25-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 12 (6 medium, 6 low)
- Fixed: 12
- Accepted rather than fixed: 5 sub-limbs of MD-06 (see "Accepted gaps") — the finding
  itself is fixed as far as the two-directory, eight-token control cap allows.

Every fix below carries a stand-in or an assertion that makes it FAIL, which is the
phase's own thesis ("a check that can pass without its mechanism running is the
defect"). Measurements were taken with the cheap step-level verifies only
(`steps/profile.sh`, `steps/sources.sh`, `steps/important-gates.sh`) plus throwaway
scratch trees; every scratch tree, FIFO and copy was removed and its absence shown.

## Fixed issues

| Finding | Fix | Command that proves it | Measured output |
|---|---|---|---|
| MD-01 | `profile-dependents.cmake`: the W18.1 digest scan is a recursive walk of every cell — nested object members, array elements and KEY NAMES — with only the record's top-level `sha256` exempt | `steps/profile.sh` on a scratch tree with three doctored rows (removed) | `FAIL profile-dependents-digest: n1/evidence/sha`, `n2/evidence[0]`, `n3/<64 hex key name>`; before the fix the first two produced no refusal |
| MD-02 | `applies`/`discharge` compared to the two closed vocabularies, loaded from `data/expected/profile-applicability.ids` and `data/expected/profile-discharge.ids` (a loader, not a second list) | `sh tools/check/run-controls.sh` lane for `profile-dependents-rights` | `FAIL profile-dependents-applies: pd-g/nonsense-word`, `FAIL profile-dependents-discharge: pd-h/gated` |
| MD-03 | owner-observable rule lower-cases the cell, treats `-` as a separator, and recognises `<tilde>/`, `file:` and `C:/` as paths; `frames-per-second` firing is stated in the comment | same scratch tree, one row per spelling | `FAIL profile-dependents-owner-observable:` for `Picture of the title screen`, `per-frame-hash`, `file:///…`, `<tilde>/private/title`, `C:<home>/title`, `frames-per-second` |
| MD-04 | `review` resolver requires a relative path, no `..`, and a FILELIST member; absent FILELIST is a refusal. `steps/profile.sh` passes `-DFILELIST` | scratch trees: an in-tree dated file that is not a member, an escaping path, and an empty FILELIST | `FAIL profile-discharge-review-missing: W14-prime/build/scratch.md`, `… I9/../../../../tmp/evil.md`, and every review row refused with `FILELIST=`; real tree still `discharge-resolved=11/11` |
| MD-05 | `data/discharge.json`: W21 and W21.1 point at `source-ledger-rights mutant sources-ledger-fifo-refused` | scratch copy with that registry row deleted (removed) | `FAIL profile-discharge-unregistered: W21/…-fifo-refused` and `W21.1/…-fifo-refused`; histogram unmoved (`gate=11 review=2 none=8`), `discharge-resolved=11/11` |
| MD-06 | two committed stand-ins added inside the existing directories (see the gap note): `core-read` re-pointed → denotation pin; W22.1 spells `gated` → closed-token branch | `run-controls.sh` lane for `profile-vocab-discharge` | `FAIL profile-vocab-denotation: core-read`, `FAIL profile-discharge-unregistered: W22.1/gated`; deleting either branch in a scratch CHECK_DIR removes its token |
| LO-01 | directory/dangling symlink classified before `file(SIZE)` | scratch tree with a planted directory, dangling symlink and FIFO | three `source-ledger-fifo-refused:` lines, then `sources pass … rights-joined=9 fifo-refused=3`; before, a raw CMake `file(SIZE)` abort |
| LO-02 | names the protocol cannot carry are refused by a named count; every classifier record must be `r `/`n ` and the counts must agree; a relative path no longer aborts `file(RELATIVE_PATH)` | scratch tree with `a;b.json` and `h<newline>i.json` | `FAIL source-ledger-fifo-unclassified: data/rights (2 entry name(s) the protocol cannot carry)`, `… (record 'i.json' is neither r nor n)` |
| LO-03 | a failing classifier is `gate_fail`, not a STATUS note | scratch CHECK_DIR with the classifier doctored to `exit 3` | `FAIL source-ledger-fifo-unclassified: data/rights (sh rc 3)`, `… (0 of 1 entries classified)` |
| LO-04 | dead `pstats`/`dstats` removed; header states `consulted=` is informational only | `steps/profile.sh` on the real tree | pass line unchanged (`… denotation=3/3`), no dead assignment remains |
| LO-05 | every refusal increments `pd-consulted` before returning | `profile-dependents-rights` control | `profile-dependents-consulted=8/8` (was `1/6`), and the control FORBIDs the cascade token |
| LO-06 | (a) every non-`-` debt id must be found; (b) a dated line must be a plausible date | scratch trees | `T-08 NOPE-99` → `FAIL profile-discharge-none-unrecorded: W19` while W11.2's `F-07 M-09` still resolves; `1234-56-78` refused a member file, `2026-11-29` resolved it |

## Accepted gaps (recorded, not implied)

MD-06 asked for stand-ins for ten declared refusals inside the two existing control
directories. The cap is **eight `EXPECT` tokens per control and two directories**
(`25-CONTEXT.md` "New controls are capped at two"), i.e. 16 tokens total; 12 were
already in use and the ten wanted tokens do not fit. Eight of the ten landed (MD-02's
two plus `-denotation`, the closed-token branch, and `-derivation-missing` in the
dependents control's `MAKE`). These five remain without a stand-in and are the phase's
recorded gap, not a silent one:

- `profile-vocab-missing`
- `profile-vocab-count-missing`
- `profile-vocab-count-inventory-missing`
- `profile-dependents-open-stale` (it fires only on the `rows 0` branch, and that branch
  suppresses the kind — so it cannot share a control with the kind's own tokens)
- `profile-discharge-resolved-zero`

Closing them needs a third control directory (refused by the phase cap) or an in-step
selftest limb in `steps/profile.sh` (the `sources.sh` `selftest_case` idiom). That is a
scope decision, so it is recorded here for the phase record rather than taken.

## Verification scope

Every measurement above is a step-level verify (`steps/profile.sh`,
`steps/sources.sh`) or a single control lane run through the same `build_tree` /
`run_step` shape `run-controls.sh` uses. **`sh tools/gate.sh` and `dash tools/gate.sh`
were not run by this fixer** — the orchestrator's phase-exit block runs them. Scratch
trees lived under `/tmp` and were removed; each removal was echoed in the run.

## Counts (recomputed from their files, unmoved)

- `fields=155`, `unknown-fields=48` (`-- profile pass` line, real tree)
- `discharge-rows=21 discharge-resolved=11/11 debt-sources=2 debt-rows=7`
- `applicable-vocab=3 discharge-vocab=3 denotation=3/3`
- `gates=165 lines=445` (`awk '!/^#/ && NF {n++; x[$1]=1} END {for (y in x) ng++; print ng, n}' data/expected/important-gates.ids`) — no registry row moved
- `controls=420`, no third control directory; `steps=38`, `faults=238`, `goldens=29` unmoved (no new step, fault or golden)
- `rights-joined=9 fifo-refused=0 … sources-selftest=57/57` on the clean tree
- `EXPECT` tokens: `profile-dependents-rights` 6 → 8, `profile-vocab-discharge` 6 → 8 (both at the cap)
- `data/profiles/` untouched; no non-ASCII byte under `data/` or `tools/`

---

_Fixed: 2026-11-29_
_Fixer: Claude (gsd-code-fixer)_
_Iteration: 1_
