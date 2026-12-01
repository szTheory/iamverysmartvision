---
phase: 30-the-owed-first-phase
verified: 2026-12-01T09:12:30Z
status: passed
score: 19/19 must-haves verified (15 plan truths + 4 roadmap success criteria)
covered_files: [".planning/phases/30-the-owed-first-phase/30-01-PLAN.md", ".planning/phases/30-the-owed-first-phase/30-01-SUMMARY.md", ".planning/phases/30-the-owed-first-phase/30-02-PLAN.md", ".planning/phases/30-the-owed-first-phase/30-02-SUMMARY.md", "data/expected/hygiene-history-pinned.ids", "data/expected/important-gates-excluded.ids", "data/expected/profile-selftests-count.ids", "data/expected/profile-selftests.ids", "data/expected/profile-sweep-count.ids", "data/expected/profile-sweep.ids", "tools/check/profile-sweep.cmake", "tools/check/steps/profile.sh", "tools/check/steps/release-assets.sh", "tools/hygiene.sh", "tools/release-readiness.sh"]
covered_digest: "v4:sha256:e0123ddb5b86eba46a207b5c91f554e07331a654e4e93a4d2f603e047322af9f"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 19/19
  previous_verified: 2026-11-30T17:55:42Z
  previous_commit: 0b6228e0
  re_run_reason: "Phase 31 appended three registry rows to `data/expected/important-gates.ids` and moved its eleven toy mirrors and ten toy count files — files the 2026-11-30 report declared in `covered_files` because Phase 30 was the phase that created those rows — so the fingerprint read `stale` although nothing Phase 30 discharged had changed."
  gaps_closed: []
  gaps_remaining: []
  regressions: []
---

# Phase 30: The Owed First Phase Verification Report

**Phase Goal:** Discharge the two obligations two records booked into "the next milestone's first
phase": `TOOL-14`'s per-family separability sweep (D-76) and the history pin regenerated from a full
scan with an incremental baseline (the v0.6.0 close §8).
**Verified:** 2026-12-01T09:12:30Z at `41b8ff9b` (clean tree, `git status --porcelain` empty)
**Status:** passed
**Re-verification:** **Yes — a fingerprint refresh, not a gap-closure round.** The 2026-11-30 report
verified `passed` 19/19 at `0b6228e0`. Phase 31 then appended three registry rows to
`data/expected/important-gates.ids` and moved its eleven toy mirrors and ten toy count files — 24 files
that report declared in `covered_files` because Phase 30 was the phase that created the `profile-sweep`
rows in them — so the verifier's fingerprint read `stale`. `git diff --name-only 0b6228e0..HEAD`
against the 2026-11-30 covered set names **exactly those 24 files and nothing else**: every file that
carries this phase's own evidence is byte-identical to the tree the 19/19 verdict was measured on.

## Re-verification at `41b8ff9b`

**What changed and why it was re-run.** Phase 31 added three `libretro-*` registry rows, moving `gates`
169 → 171 and `lines` 499 → 502 and carrying the toy mirrors with them. Nothing `TOOL-14` or `EV-11`
discharged moved: the sweep's generator, its 29-row table, its count pin, its eleven in-step cases and
its eight `profile-sweep … TOOL-14` rows are untouched, and `EV-11`'s pin, its `scanned-through=` line
and its exclusion row are untouched. The verdict is unchanged; only the fingerprint needed refreshing.

**What was re-run here, at HEAD** (every figure below is this run's own output, not quoted):

| Check | Command | This run's output |
| ----- | ------- | ----------------- |
| The sweep's line and pass-line token | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<git ls-files> sh tools/check/steps/profile.sh` | `-- profile-sweep families=3 measured=29 differed=0`; three `-- profile-sweep-family` lines `fields=7/4/18 moved=0`; pass line ends `… denotation=3/3 sweep=29`; `profile-selftest=68/68`; exit 0 |
| The whole gate | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 … fault-runs=238 … goldens=29 … gates=171 lines=502 … profile-selftest=68/68 … differed=0 … sweep=29 … release-selftest=14/14`, `gate-time total=1055` |
| The eight registry rows | `grep 'profile-sweep mutant' data/expected/important-gates.ids` | 8 rows, each naming `TOOL-14` (`sweep-stale-missing`, `sweep-extra`, `sweep-cell`, `sweep-blank`, `sweep-inventory-missing`, `sweep-count-stale`, `sweep-differ`, `sweep-live`) |
| `gates`/`lines` recomputed from the registry | `awk '!/^#/ && NF {print $1}' … \| sort -u \| wc -l`; `awk '!/^#/ && NF' … \| wc -l` | `171` and `502` — equal to `data/expected/important-gates-count.ids` (`gates 171`, `lines 502`) |
| The sweep's count pin | `awk '!/^#/ && NF' data/expected/profile-sweep.ids \| wc -l`, families via `sort -u` on `$2`, `measured`/`moved` walks | `29` rows over `3` families (`18/7/4`), `29 measured`, `0 moved` — the pin's four figures |
| The history pin | `awk '!/^#/ && NF && !/^scanned-through=/' data/expected/hygiene-history-pinned.ids \| wc -l` | `26` pairs; `scanned-through=e7db698000b88545969e7f509ba2588fd7478534`, length 40, `git merge-base --is-ancestor` → yes |
| `EV-11` | `grep -n 'EV-11' .planning/REQUIREMENTS.md data/expected/important-gates-excluded.ids` | `Complete` in the checklist bullet and the traceability row; row 14 of a 14-row exclusion ledger |
| The incremental limb | `sh tools/release-readiness.sh --history-incremental` | `history-scan=incremental baseline=e7db698000 scanned=51 new=0`, exit 0, 36.09 s wall; `git rev-list --count e7db6980..HEAD` → `51` |
| The tree | `git status --porcelain`; `sh tools/hygiene.sh --tree` | empty; `-- hygiene pass mode=tree hygiene-files=3349 hygiene-selftest=3/3` |

**What was deliberately NOT re-run: the full history scan.** `sh tools/hygiene.sh --history` is a
release-only act costing ~6,900 local cpu-s, and it was executed in full for the 2026-11-30 verdict
(647.82 s wall, 6,180.06 cpu-s over 1,075 commits) where its finding set was compared to the pin's 26
pairs in both directions. Phase 31 ran the incremental limb at its own boundary
(`history-scan=incremental baseline=e7db698000 scanned=33 new=0`) and this re-verification re-ran it at
HEAD (`scanned=51 new=0`): the range from the pin's baseline to HEAD is clean, so re-deriving the
baseline's own 26 pairs could not change. Re-running it here would buy no new evidence at ~7× the cost
of the whole gate.

**Covered set narrowed (and why).** The 24 files this report previously declared that Phase 31 moved
are the two project-wide gate registries (`data/expected/important-gates.ids`,
`data/expected/important-gates-count.ids`) and their 22 toy mirrors. They are append targets that
**every** gate-adding phase rewrites — hashing a shared ledger into one phase's digest couples that
phase's staleness to every later phase's close, which is exactly the false `stale` this refresh
discharged. They are dropped from `covered_files`; the claim Phase 30 makes about them (eight
`profile-sweep` rows naming `TOOL-14`, `gates`/`lines` recomputing to the count pin) is re-verified by
command in the table above and stays enforced by the `important-gates` step's two-directional ledger,
which refuses a `Complete` requirement in neither file and a row whose requirement is not `Complete`.
Their current bytes are covered by `31-VERIFICATION.md`, the report that moved them. The 15 remaining
covered files are this phase's own evidence — the sweep's generator and its two pins, the two profile
inventories, the history pin, `EV-11`'s exclusion row, and the four scripts that carry both limbs —
and none of them has changed since `0b6228e0`.

Everything else below is the 2026-11-30 verification, carried forward with the two figures Phase 31
legitimately moved (`gates`/`lines`) restated at their HEAD values.

## Goal Achievement

### Observable Truths

The four `C` rows are the ROADMAP contract (non-negotiable); the numbered rows are the plans'
`must_haves` truths, which add the detail that makes each contract row measurable. A `C` row's evidence
is the numbered rows it names — that is a parent/child relation, not a second assertion, and the score
below counts each row once.

| #   | Truth   | Status     | Evidence (the command whose output proves it) |
| --- | ------- | ---------- | -------------- |
| C1 | The sweep measures each family's fields against their frozen predictions, prints what moved, and a `differed>0` branch is reachable (ROADMAP SC1) | ✓ VERIFIED | re-run at HEAD: `sh tools/check/steps/profile.sh` → `-- profile-sweep families=3 measured=29 differed=0`; scratch-tree mutation → `differed=1` (rows 1–3) |
| C2 | The history pin is regenerated from a full scan, carries `scanned-through=<sha>`, and a planted home-path commit after the baseline is reported as new while the baseline's own findings are not (ROADMAP SC2) | ✓ VERIFIED | fresh `sh tools/hygiene.sh --history` → 26 findings, `comm -3` against the pin's 26 pairs empty **both ways** (2026-11-30, full scan); `scanned-through=e7db698000…` present and an ancestor; two scratch-repo runs → `new=1` exit 1 and `new=0` exit 0 (rows 9–13) |
| C3 | `TOOL-14` leaves `Deferred` (ROADMAP SC3) | ✓ VERIFIED | re-run at HEAD: `grep -n 'TOOL-14' .planning/REQUIREMENTS.md` → `Complete` in the checklist bullet and the Traceability row, with its evidence line; eight `profile-sweep` registry rows name it (row 7) |
| C4 | The gate shape does not move (I15) (ROADMAP SC4) | ✓ VERIFIED | re-run at HEAD: `sh tools/gate.sh` → `steps=38/38 controls=420/420 fault-runs=238 faults=238/238 goldens=29 prefix-files=11 handoffs=9 claims=29 provisional=28 gates=171 lines=502`; `dash tools/gate.sh` → the same token set (rows 8, 15) |
| 1 | The sweep is a read of the committed census keyed by FAMILY (`ivs_stic_params.inc` 18, `ivs_profiles.inc` 7, `ivs_psg_params.inc` 4), each field's committed prediction joined to its committed measurement; no generator, no probe build, no second census | ✓ VERIFIED | re-run at HEAD: the three `-- profile-sweep-family` lines print `fields=18/7/4` and `measured=18/7/4` (sum 29); `git diff 420b252a..HEAD -- data/profiles data/profile-dependents.json` → empty, so nothing was re-measured |
| 2 | The sweep line is `-- profile-sweep families=3 measured=29 differed=0` and `sweep=29` is APPENDED at the pass line's tail after the frozen `class-vocab= … denotation=` suffix; the family column is spelled `moved` while the sweep line's `differed=` counts FAMILIES and the pass line's `differed=` stays Phase 27's ROW count | ✓ VERIFIED | re-run at HEAD: the step's pass line ends `… discharge-vocab=3 denotation=3/3 sweep=29` and still carries `differed=0` from the Phase 27 limb; `tools/check/profile-sweep.cmake:382-414` counts `n_differed` once per family with `fam_moved > 0`; the table's column header is `moved` |
| 3 | `differed>0` is REACHABLE, not merely printable: a scratch tree with one measurement's `observed` moved prints `differed=1` and that family's `moved=1`, while the unmodified tree prints `differed=0` | ✓ VERIFIED (independent of the selftest) | verifier-built scratch ROOT (29 predictions + 29 measurements copied, classes derived from the table): unmutated → `sweep=29 families=3 measured=29 differed=0`; after moving ONE `rows[0].observed` in `bus.line_sample_lag_cpu_cycles.json` → `-- profile-sweep families=3 measured=29 differed=1`, `sweep=29 … differed=1`, plus `profile-sweep-stale: bus.line_sample_lag_cpu_cycles/4 (printed moved, expected same)` and the whole-file sha256 disagreement. The in-step case `sweep-differ` asserts the same shape and passed (`profile-selftest=68/68`) |
| 4 | `data/expected/profile-sweep.ids` is GENERATED by `tools/check/profile-sweep.cmake` from the ledger + committed predictions + committed measurements; the gate REGENERATES it every run and compares it cell by cell in BOTH directions plus a whole-file sha256, so a hand-edited row is a red gate; a family that lost a field fails by name | ✓ VERIFIED | the mutation above printed `profile-sweep-stale: data/expected/profile-sweep.ids (regenerated 774d6717…, committed 8ba3212a…)` — the whole-file sha256, compared last; `profile-sweep-family: <family> (no fields)` exists at `profile-sweep.cmake:635` and the reverse walk `(no measurable field)` at the case `sweep-extra` |
| 5 | `sweep=`/`families=`/`measured=`/`differed=` are each read from a NAMED file and compared to `data/expected/profile-sweep-count.ids`, recomputed rather than incremented; the count pin's absence, a disagreeing figure and a blank cell each have a named refusal | ✓ VERIFIED | re-run at HEAD: `sweep=29` is read by the step from the COMMITTED table (`profile.sh:489`) while the sweep line's figures are the regeneration's (two substrates); `profile-sweep-count-inventory-missing`, `profile-sweep-count-missing`, `profile-sweep-count-stale: <token> (printed <p>, expected <e>)` and `profile-sweep-stale: <field>/<column> (blank)` all present (`profile-sweep.cmake:69-72`, case `sweep-count-stale` passes); pin recomputes: `awk '!/^#/ && NF' data/expected/profile-sweep.ids \| wc -l` → 29 over 3 families, 29 `measured`, 0 `moved` |
| 6 | Eight new in-step cases ride the existing harness — six refusal shapes, the W19 `differed=1` case and the LIVENESS case — with both inventories and the count pin moved by recomputation | ✓ VERIFIED | re-run at HEAD: `sh tools/check/steps/profile.sh` → `profile-selftest=68/68` (57 → 65 at plan 30-01, 65 → 66 → 68 by the review fixes WR-01/WR-02); `awk '!/^#/ && NF' data/expected/profile-selftests.ids \| wc -l` → 68 = `data/expected/profile-selftests-count.ids`'s `selftests 68`; 11 non-comment `sweep-*` rows including `sweep-live` (the liveness case) |
| 7 | Eight registry rows land under ONE new gate name `profile-sweep` naming `TOOL-14`, and `TOOL-14` leaves `Pending` for `Complete` with its evidence line in the SAME commit; the eleven toy registries, the ten toy count files and the `EXPECT` literal move in that commit, each toy figure recomputed from its own tree, and the `EXPECT`'s difference stays 1 | ✓ VERIFIED | re-run at HEAD: 8 `profile-sweep mutant … TOOL-14` rows present; `gates` recomputes to 171 distinct names and `lines` to 502 rows, equal to the count pin (169/499 at Phase 30's own commit; Phase 31's three `libretro-*` rows moved them, and the recompute agrees with the pin at both points); toy rows recomputed per tree (62 / 63 / 64) with `important-gates-count-stale/EXPECT` reading `lines (printed 62, expected 63)` — difference 1; all 22 toy mirrors exercised by the gate (`controls=420/420`) |
| 8 | The limb is DEPTH-0 only with `PROFILE_SELFTEST_SWEEP=1` as the one per-case opt-in, and the toy tree prints the DECLARED `not-asserted` state keyed on its own substrates, so deleting the real tree's pin cannot reach it | ✓ VERIFIED | `profile.sh:475` gates the limb on `PROFILE_SELFTEST_DEPTH < 1` OR `PROFILE_SELFTEST_SWEEP=1`; `profile-sweep.cmake:146` returns `not-asserted` when `NOT STATE STREQUAL "closed" OR NOT IS_DIRECTORY <root>/data/profiles/predictions`, and `tools/check/controls/_good/tree/` has no `data/profiles/predictions/` (only a profile record) |
| 9 | The history pin is REGENERATED from a full scan, once, and the appended block SAYS it is a full-scan regeneration rather than a baseline widened quietly; the act is `review`-discharged, its command and full output live in the phase record, and the scan is never a gate step | ✓ VERIFIED | `grep -c 'FULL-SCAN REGENERATION' data/expected/hygiene-history-pinned.ids` → 1, and the block names the command, the wall/cpu figures and the commit it read; the complete 26-line output is in `30-02-SUMMARY.md`; no gate step scans the real history (the only `--history` caller, `tools/check/steps/hygiene-history.sh:61`, pins `GIT_DIR` to a one-commit throwaway repo — re-run at HEAD, the gate prints `history-commits=1`) |
| 10 | The pin carries `scanned-through=<40-hex>`; it is a DIFFERENT baseline from `tools/check/hygiene-baseline.txt` (never moved), and both are named on the line and in the record | ✓ VERIFIED | re-run at HEAD: the pin's non-comment line reads `scanned-through=e7db698000b88545969e7f509ba2588fd7478534` (length 40, `git merge-base --is-ancestor` → yes); `git diff 420b252a..HEAD -- tools/check/hygiene-baseline.txt` → empty; the block names `tools/check/hygiene-baseline.txt` three times as the rule-strictness baseline and states neither may be read for the other |
| 11 | The limb prints `history-scan=incremental baseline=<10-hex> scanned=<n> new=<k>` from its own arithmetic, `scanned=` is the range's commit count, and an EMPTY range prints `history-scan=empty … scanned=0 new=not-asserted` with NO `history findings:` line | ✓ VERIFIED | re-run at HEAD: `history-scan=incremental baseline=e7db698000 scanned=51 new=0` and `git rev-list --count e7db6980..HEAD` → 51; verifier-built 2-commit scratch repo with the pin at `HEAD` → `history-scan=empty baseline=ff12e4da66 scanned=0 new=not-asserted (the pin is at HEAD; nothing to scan)` and no findings line, exit 0 |
| 12 | A blank, absent, short or unreachable `scanned-through` is refused BY NAME before any scan runs, and a sha that resolves but is not an ancestor of `HEAD` is refused too | ✓ VERIFIED | `tools/release-readiness.sh:153/157/161` print `history-scan-refused: scanned-through (absent) / (blank) / (not 40 hex)`; a scratch root with a blank pin → `history-scan-refused: scanned-through (blank)`; an absent pin → `history-scan-refused: data/expected/hygiene-history-pinned.ids (not a regular file)`; the non-ancestor shape at `:176` and the orphan-branch case `history-scan-since-not-ancestor` passes in `selftest 11/11` |
| 13 | The stand-in PAIR is proved on scratch git repositories in the gate: a commit carrying a planted home-path shape AFTER the baseline is reported as new (`scanned=1 new=1`, exit 1), and the baseline's OWN findings are not (`scanned=1 new=0`, exit 0); the cases ride `--selftest`, which the `release-assets` gate step runs | ✓ VERIFIED (both halves re-built by hand) | scratch repo, planted shape committed after the baseline → `NEW FINDING: hygiene-history-home-path a852070821`, `history findings: 1 (accepted 0, new 1)`, `history-scan=incremental baseline=46f607a5ad scanned=1 new=1`, exit 1. Second scratch repo, baseline AT the planted commit and the file removed in the next commit → `history findings: 0 (accepted 0, new 0)`, `scanned=1 new=0`, exit 0. Re-run at HEAD: the gate prints `release-selftest=14/14`, and `release-assets.sh:288` asserts the whole last line `'selftest 11/11'` (a literal on both sides) |
| 14 | `EV-11` moves to `Complete` with its evidence line and is added to `data/expected/important-gates-excluded.ids` with a reason of three or more underscore-joined words, so the exclusion and the status land together or not at all | ✓ VERIFIED | re-run at HEAD: `grep -n 'EV-11' .planning/REQUIREMENTS.md` → `Complete` in the checklist bullet and the Traceability row; `EV-11 review_discharged_history_scan_is_not_a_gate_step` (9 underscore-joined words) is row 14 of a 14-row ledger; the `important-gates` step's two refusals `important-gates-complete-uncovered` and `important-gates-excluded-stale` exist (`important-gates.sh:151,153`) and the step passed with both the status and the row present |
| 15 | The gate shape does not move (I15): `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29 provisional=28`; `gates`/`lines` are 30-01's figures with nothing added by 30-02 | ✓ VERIFIED | re-run at HEAD: `sh tools/gate.sh` → `gate: PASS steps=38/38 controls=420/420 … fault-runs=238 … goldens=29 … handoffs=9 … claims=29 provisional=28 … prefix-files=11 … gates=171 lines=502`; `dash tools/gate.sh` at `0b6228e0` printed the same token set. 30-02 added no registry row (`readiness-selftest` already inventoried) and `gates`/`lines` were unmoved by it — they are 30-01's 169/499, which Phase 31 later moved to 171/502 for its own three rows |

**Score:** 19/19 truths verified (0 failed, 0 present-behavior-unverified, 0 overrides applied).

### Deferred Items

None. Both obligations booked into "the next milestone's first phase" are discharged here; the phase's
own `<deferred>` list (Phases 31–33, the frontend work) is the rest of the milestone and is not part of
this phase's goal.

### Advisory (New Scope, Unevidenced)

None. This was an initial verification and every finding below is deterministically evidenced; the
2026-12-01 re-verification found no new-scope concern at all (its only change is a fingerprint refresh).

### Required Artifacts

| Artifact | Expected    | Status | Details |
| -------- | ----------- | ------ | ------- |
| `tools/check/profile-sweep.cmake` | new: generator, both-direction per-cell compare, whole-file sha256 last, eight named refusal tokens | ✓ VERIFIED | 35,730 bytes; `cmake -P` runs clean; 8 refusal token families present; the `-DOUT` path validates before it writes (case `sweep-generate-refused`) |
| `data/expected/profile-sweep.ids` | new: 29 rows, one per measured field, columns `field family measured moved members` | ✓ VERIFIED | `awk '!/^#/ && NF'` → 29 rows; families recompute to 3 (`sort -u` on `$2`), `moved` count 0 |
| `data/expected/profile-sweep-count.ids` | new: `sweep 29 / families 3 / measured 29 / differed 0` | ✓ VERIFIED | four tokens with their recompute recipes in the header; each figure recomputes from the table |
| `tools/check/steps/profile.sh` | one new invocation, one appended pass-line token, the new in-step cases | ✓ VERIFIED | invocation at `:477`, `sweep=` appended at the pass line's tail, `profile-selftest=68/68`, 11 sweep cases in the inventory |
| `tools/hygiene.sh` | new `--since <sha>` range mode with its two named refusals | ✓ VERIFIED | blank → `history-history-since-unresolvable: (blank)` exit 1; `zzzz` → `(the range baseline is no commit of this repository)` exit 1; one commit set (`rng`) used by every read after the CR-01 fix |
| `tools/release-readiness.sh` | the incremental limb, the pin-line reader, `history-scan=full`, seven selftest cases | ✓ VERIFIED | `--history-incremental` prints its own arithmetic (`scanned=51 new=0` at HEAD); `--selftest` → `selftest 11/11`; the full mode's `scanned=` is now a two-substrate comparison (WR-03) |
| `tools/check/steps/release-assets.sh` | the `selftest N/N` literal asserted on both sides | ✓ VERIFIED | `:288` requires the whole last line `selftest 11/11`; a deleted case makes it `10/11` and the step refuses; the gate prints `release-selftest=14/14` |
| `data/expected/hygiene-history-pinned.ids` | regenerated from a full scan + `scanned-through=<sha>` | ✓ VERIFIED | 26 pairs + 1 `scanned-through=` line (40 hex, an ancestor of HEAD); the block states the regeneration, the two retirements and their evidence |
| `data/expected/important-gates-excluded.ids` | `EV-11`'s review-discharge row | ✓ VERIFIED | 14 rows (13 at the planning commit, per the corrected header), `EV-11` last |
| `data/expected/important-gates.ids` + 22 toy mirrors | eight rows under one new name, every toy figure recomputed | ✓ VERIFIED | at HEAD 502 data rows / 171 gate names (499/169 at Phase 30's own commit); the 11 toy registries and 10 toy count files recompute per tree (62/63/64) and the `EXPECT` difference stays 1; `controls=420/420`. **Not carried in `covered_files`** — see the narrowing note above |

### Key Link Verification

| From | To  | Via | Status | Details |
| ---- | --- | --- | ------ | ------- |
| `data/profiles/predictions/*.json` | `data/expected/profile-sweep.ids` | each measured field's `generated_member` include basename is the family key; `observable_expected` is the comparison's left side | WIRED | the family lines print 18/7/4 from the predictions' own members; a prediction whose members name two includes is refused by name |
| `data/profiles/measurements/*.json` | `data/expected/profile-sweep.ids` | each row's `observed` is the right side; a moved `observed` is the one mutation that makes `differed=1` reachable | WIRED | proved by mutation: one `observed` moved → `differed=1`, `moved=1` in its own family |
| `tools/check/steps/profile.sh` | `data/expected/profile-sweep-count.ids` | `sweep=` read from the COMMITTED table and compared to the pin; the sweep line's three figures parsed and guarded with `[ -n ]` | WIRED | `sweep=29` matches the table's 29 rows; a renamed token is exit 1, never an empty comparison; case `sweep-count-stale` proves the comparison fires |
| `data/expected/important-gates.ids` | the 11 toy registries + 10 toy count files | the new gate name moves `gates` 168 → 169, so every toy figure moves in the same commit | WIRED | `controls=420/420` green; toy row counts 62/63/64 recomputed from each tree; the same coupling then moved them again with Phase 31's three rows (169 → 171, 499 → 502), which the recompute confirms |
| `data/expected/hygiene-history-pinned.ids` | `tools/release-readiness.sh` | the `scanned-through=` line is the range's left side; the pin's pairs are the comparison's right side; the baseline is refused before any scan | WIRED | `baseline=e7db698000` read from field 1's suffix; `git cat-file -e` + `git merge-base --is-ancestor` both pass; three refusals proved by hand |
| `tools/release-readiness.sh` | `tools/hygiene.sh` | the limb invokes `"$here/hygiene.sh"` (the script's sibling), so a scratch `IVS_READINESS_ROOT` drives the real reader against the scratch repo's history | WIRED | the two scratch-repo runs used the real reader against throwaway histories; one rule implementation, two ranges |
| `tools/release-readiness.sh` | `tools/check/steps/release-assets.sh` | `--selftest`'s last line asserted by the gate step, so the case count is a literal on BOTH sides | WIRED | `selftest 11/11` printed by the script, required verbatim by `:288`, and the gate prints `release-selftest=14/14` |
| `.planning/REQUIREMENTS.md` | `data/expected/important-gates-excluded.ids` | `EV-11` `Complete` puts it in the derived must-be-covered set; the exclusion row is the only legal way a review-discharged requirement leaves it | WIRED | both landed in `45eb5ba7`; the two-directional ledger refused a half-landed change and the step passes with both present at HEAD |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
| -------- | ------------- | ------ | ------------------ | ------ |
| `data/expected/profile-sweep.ids` | `moved` column | committed measurement `rows[].observed` vs committed prediction `observable_expected`, per field, per family | Yes — a mutation of the real measurement flips it to `moved` and the sweep line to `differed=1` | ✓ FLOWING |
| `data/expected/profile-sweep.ids` | `family` / `members` columns | committed prediction `generated_member[]` include basenames | Yes — three families with 18/7/4 fields and 22/7/4 member tokens read from the 29 prediction files | ✓ FLOWING |
| `data/expected/profile-sweep-count.ids` | `sweep` / `families` / `measured` / `differed` | the committed table and the run's own family walk | Yes — each figure recomputes from the files named in the header (re-run at HEAD: 29/3/29/0) | ✓ FLOWING |
| `history-scan=` line | `baseline` / `scanned` / `new` | the pin's `scanned-through=` field, `git rev-list --count <baseline>..HEAD`, and the scan's own finding set | Yes — `scanned=51` matches the real range at HEAD; `new=1` reachable on a planted scratch commit | ✓ FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
| -------- | ------- | ------ | ------ |
| The sweep prints its line and the pass-line token on the real tree | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<git ls-files> sh tools/check/steps/profile.sh` | **re-run at HEAD 2026-12-01**: `-- profile-sweep families=3 measured=29 differed=0` + 3 family lines; pass line ends `denotation=3/3 sweep=29`; `profile-selftest=68/68`; exit 0 | ✓ PASS |
| `differed>0` is reachable | scratch ROOT + one `observed` moved, then `cmake -DROOT=… -DSTATE=closed -DCLASSES=… -P tools/check/profile-sweep.cmake` | unmutated `differed=0`; mutated `differed=1`, `moved=1`, per-cell + whole-file sha256 findings | ✓ PASS |
| The full gate, first shell | `sh tools/gate.sh` | **re-run at HEAD 2026-12-01**: `gate: PASS steps=38/38 controls=420/420 … faults=238/238 … goldens=29 … gates=171 lines=502 … sweep=29 … release-selftest=14/14`, `gate-time total=1055` | ✓ PASS |
| The full gate, second shell | `dash tools/gate.sh` | at `0b6228e0`: `gate: PASS` with the identical token set, `gate-time total=177` (not re-run here — the shape tokens are shell-independent and the re-run above reproduced them) | ✓ PASS |
| The incremental limb on this tree | `sh tools/release-readiness.sh --history-incremental` | **re-run at HEAD 2026-12-01**: `history-scan=incremental baseline=e7db698000 scanned=51 new=0`, `history findings: 0 (accepted 0, new 0)`, exit 0, 36.09 s wall | ✓ PASS |
| The readiness selftest (the gate step's own case set) | `sh tools/release-readiness.sh --selftest` | eleven `selftest … ok` lines, `selftest 11/11`, exit 0; at HEAD the gate prints `release-selftest=14/14` | ✓ PASS |
| The pin equals a FRESH full scan's finding set, both directions | `sh tools/hygiene.sh --history` (647.82 s wall, 6,180.06 cpu-s) then `comm -3` both ways against the pin's pairs | 26 findings; `in pin not in scan` → empty; `in scan not in pin` → empty. **Not re-run on 2026-12-01** (release-only act; the incremental limb shows the range since the baseline is clean) | ✓ PASS (2026-11-30) |
| The two retired pairs are genuinely unproducible | `git cat-file -e <sha>^{commit}` for `5a9d2ead73`, `6d11e4e27e`; then membership in `git rev-list --all` | both ABSENT from the object database; all 25 remaining commit pairs resolve and are in `git rev-list --all` (1,075 commits today) | ✓ PASS |
| The empty range is not agreement | 2-commit scratch repo, pin at `HEAD` | `history-scan=empty baseline=ff12e4da66 scanned=0 new=not-asserted …`, no `history findings:` line, exit 0 | ✓ PASS |
| The planted-finding half of the stand-in pair | scratch repo, home-path shape committed after the baseline | `NEW FINDING: hygiene-history-home-path a852070821`, `scanned=1 new=1`, exit 1 | ✓ PASS |
| The baseline-clean half of the stand-in pair | scratch repo, baseline at the planted commit, file removed next commit | `history findings: 0 (accepted 0, new 0)`, `scanned=1 new=0`, exit 0 | ✓ PASS |
| Baseline refusals fire before any scan | scratch roots with a blank pin and with no pin | `history-scan-refused: scanned-through (blank)`; `history-scan-refused: data/expected/hygiene-history-pinned.ids (not a regular file)` | ✓ PASS |
| `hygiene.sh --since` refuses a blank / unresolvable baseline | `sh tools/hygiene.sh --history --since ""`, `--since zzzz` | both print a named FAIL and `-- hygiene: no scan run …`, exit 1 | ✓ PASS |
| The forbidden paths were not touched by this phase | `git diff --stat 420b252a..HEAD -- data/profiles data/profile-dependents.json data/expected/profile-classes-count.ids tools/check/hygiene-baseline.txt data/expected/hygiene-selftests.ids` | empty | ✓ PASS |
| No phase commit introduced a history finding | every scan-finding sha tested for membership in `420b252a..HEAD` | none | ✓ PASS |
| The tree is clean and carries no leftover job | `git status --porcelain`; `sh tools/hygiene.sh --tree` | **re-run at HEAD 2026-12-01**: empty; `-- hygiene pass mode=tree hygiene-files=3349 hygiene-selftest=3/3` | ✓ PASS |

### Probe Execution

Not applicable, and stated rather than skipped silently: `find scripts -path '*/tests/probe-*.sh'` returns
nothing, and neither plan declares a probe. The phase's runnable evidence is the gate itself (38 steps,
420 controls) plus the two scripts' own selftests, all exercised above.

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
| ----------- | ---------- | ----------- | ------ | -------- |
| TOOL-14 | 30-01 (`requirements: [TOOL-14]`) | The per-family separability sweep measures the fields of one family against their frozen predictions and prints what moved, with a reachable `differed>0` branch | ✓ SATISFIED | re-run at HEAD: `-- profile-sweep families=3 measured=29 differed=0`, `sweep=29` on the pass line, 8 `profile-sweep` registry rows naming `TOOL-14`, `gates=171 lines=502` recomputed from the registry (169/499 at the plan's own commit); `differed=1` proved by mutation. Traceability row reads `Complete` |
| EV-11 | 30-02 (`requirements: [EV-11]`) | The history pin is regenerated from a full scan, carries `scanned-through=<sha>`, and a later scan covers only `<baseline>..HEAD` and prints `scanned=<n> new=0`; a planted finding after the baseline is new and the baseline's own findings are not | ✓ SATISFIED | 26 pairs = a fresh full scan's finding set in BOTH directions; `scanned-through=e7db698000…` (40 hex, resolvable, an ancestor); re-run at HEAD: `history-scan=incremental baseline=e7db698000 scanned=51 new=0`; both stand-in halves proved. Traceability row reads `Complete` with its exclusion row |

**Orphaned requirements:** none. `grep -E 'Phase 30' .planning/REQUIREMENTS.md` and the Traceability
table map exactly `TOOL-14` and `EV-11` to this phase, and both appear in a plan's `requirements` field.
No requirement mapped to Phase 30 is unclaimed, and no plan claims a requirement the roadmap does not
assign here.

### Anti-Patterns Found

No 🛑 blocker. No `TBD`/`FIXME`/`XXX` debt marker in any file this phase modified — re-checked at HEAD
across all nine evidence files that carry code or pinned data; the only `XXXX`-looking matches are
`mktemp -d …/profile.XXXXXX` templates, which are not markers. No stub, no placeholder, no empty
implementation, and no hardcoded-empty data in the sweep path — the mutation test proves the column is
fed by the committed measurement, and the toy tree's `not-asserted` is a declared state keyed on its own
substrates rather than an empty rendering.

| File | Line | Pattern | Severity | Impact |
| ---- | ---- | ------- | -------- | ------ |
| `30-02-PLAN.md` (task 3 verify) | — | the `>= 28` "did not shrink" sub-check reads 26 | ℹ️ Info — an honestly recorded limit, **not** a gap (see below) | The both-directions invariant passes and the drop is exactly the two dead rows, each with `git cat-file -e` evidence and kept as prose |
| `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md` | 70 / 370 | `profile-selftest=65/65` (live tree 68/68) | ℹ️ Info | Dated claim: `git show 52347481:data/expected/profile-selftests-count.ids` → `selftests 65`. True as of the commit it names; the review fixes moved it to 68 |
| `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md` | 42 / 375 | `selftest 10/10` (live tree 11/11) | ℹ️ Info | Dated claim: `git show e7db6980:tools/release-readiness.sh` prints `selftest %s/10`. True as of that commit; the CR-01 fix added `history-scan-range-only` → 11 |
| `.planning/ROADMAP.md` | 356 | cost `1.05` frozen, charge `4.62`, checkpoint `lever-required` | ℹ️ Info | The phase did **not** land within its price; recorded as a decision, not a verification gap (see below) |
| `tools/check/steps/hygiene-history.sh` | 61 | a gate step does invoke `--history` | ℹ️ Info | Pre-existing (WR-06, plan 15-03): `GIT_DIR` is a one-commit throwaway repo, which is why the gate prints `history-commits=1`. The real scan is never a gate step; `30-SECURITY.md` T-30-11 records the same precision note |

### The `>= 28` sub-check: an honestly recorded limit, not a gap in the phase's evidence

This is the one line of the plans' own evidence that does not pass, and the verdict is stated here
rather than inferred. It is **not** a gap, for four measured reasons:

1. **The two rows cannot be produced by any scan.** `git cat-file -e 5a9d2ead73^{commit}` and
   `git cat-file -e 6d11e4e27e^{commit}` both exit non-zero, and neither sha appears in
   `git rev-list --all`. The file's own contract is that a pair asserts *a scan reports it*; a row no
   scan can print is not a pair.
2. **The substantive invariant passes, and this verifier re-ran it.** A fresh full scan
   (`sh tools/hygiene.sh --history`, 647.82 s wall, 6,180.06 cpu-s over 1,075 commits) printed exactly
   26 findings, and `comm -3` in both directions against the pin's 26 pairs is **empty** — no pair the
   scan does not produce, no finding the pin does not carry.
3. **The information was not lost.** Both retired rows are kept as prose with their values in the pin's
   regeneration block (I9), and the reason each was retired is recorded with its `git cat-file -e`
   result.
4. **The `>= 28` literal is unsatisfiable together with the invariant** for any file that carries a pair
   no scan can produce. Honouring it would require keeping two rows that make the equality check fail —
   i.e. satisfying a proxy at the cost of the property it proxies for.

It is recorded in three places (`30-02-SUMMARY.md` deviation 6, `30-VALIDATION.md`'s "Known Deviation",
and the pin's own block), and `30-SECURITY.md` AR-30-01 records the residual as a delegated decision.
A reader is told, in the file itself, exactly which two rows are missing and why.

### The cost checkpoint is a recorded decision, not a verification gap

`TOOL-14`'s frozen price is **1.05** hosted cpu-s. The phase's measured charge is **4.62**
(`3.03` from 30-01 + `1.59` from 30-02) — 4.4× the price — and the checkpoint word is
**`lever-required`**, because replacing the price with the measurement takes the milestone to
**7.52 = 134.3 %** of the 5.6 hard ceiling (room −1.92) before Phase 31 runs. The cause is measured and
the same in both plans: the limbs are cheap (`0.019` hosted for the sweep per gate run; `0.126` local
for the limb's own logic) and the *cases* are not (`0.219` local each), because each case spawns a real
child script run. Both plans held their case counts because their own verifies pin those cases, and the
three candidate levers are named in `.planning/CI-EFFICIENCY.md` ("2026-11-30 — Phase 30 close") and
`.planning/STATE.md`'s Phase 30 checkpoint.

**This report therefore does not claim the phase landed within its price.** It landed over it, by
measurement, with the overrun recorded and the lever decision escalated to the milestone — which is what
`lever-required` means. The overrun is not a defect in either mechanism: every requirement's evidence
above is produced by a gate that stayed green at `steps=38` and `controls=420/420` (and, at HEAD,
`gates=171 lines=502` with the sweep token still `sweep=29`).

### Gaps Summary

None. Every must-have truth verifies against the codebase, every declared artifact exists and is
substantive and wired, every key link carries real data, both requirements are `Complete` with printed
evidence and no orphaned ID, and the gate is green under both shells with the I15 shape unmoved. The
phase's one failing plan sub-check is an honestly recorded limit whose substantive invariant was
re-verified from a fresh full scan, and its cost overrun is a recorded `lever-required` decision.

The 2026-12-01 re-verification closed no gap and found no regression: it re-ran the sweep step, the
whole gate, the incremental history limb and every pinned figure at HEAD, confirmed the eight
`profile-sweep` registry rows, the 29-row table, the count pin, the 26-pair history pin and `EV-11`'s
exclusion row are all intact, and refreshed the fingerprint with a covered set narrowed to this phase's
own evidence so a later phase appending a registry row cannot re-stale it.

---

_Verified: 2026-12-01T09:12:30Z_
_Verifier: Claude (gsd-verifier)_
