---
phase: 27-the-measured-set
verified: 2026-11-30T00:00:00Z
status: passed
score: 48/48 must-haves verified
covered_files:
  - .planning/phases/27-the-measured-set/27-01-PLAN.md
  - .planning/phases/27-the-measured-set/27-01-SUMMARY.md
  - .planning/phases/27-the-measured-set/27-02-PLAN.md
  - .planning/phases/27-the-measured-set/27-02-SUMMARY.md
  - .planning/phases/27-the-measured-set/27-03-PLAN.md
  - .planning/phases/27-the-measured-set/27-03-SUMMARY.md
  - .planning/phases/27-the-measured-set/27-04-PLAN.md
  - .planning/phases/27-the-measured-set/27-04-SUMMARY.md
  - cmake/IvsProfileVariant.cmake
  - core/src/memmap/memsys.c
  - core/src/memmap/memsys.h
  - data/expected/important-gates-count.ids
  - data/expected/important-gates.ids
  - data/expected/profile-deviations.ids
  - data/expected/profile-live-count.ids
  - data/expected/profile-live.ids
  - data/expected/profile-measurements-open.ids
  - data/expected/profile-selftests.ids
  - data/expected/profile-variant-canary.ids
  - tests/profile/profile_variant.cmake
  - tests/profile/profile_variant_members.h
  - tests/profile/profile_variant_probe.c
  - tools/check/steps/profile.sh
covered_digest: "v4:sha256:8c30a08b9b6779e90929ed70e669c2b689cb78fbbb752f3b6d8d12fbba8384aa"
behavior_unverified: 0
overrides_applied: 0
---

# Phase 27: The Measured Set Verification Report

**Phase Goal:** One build-tree variant-profile probe (one canary variant, dev preset, inside
`c-build`), and every frozen prediction run against the machine with per-field deltas recorded.
**Verified:** 2026-11-30 (initial verification, at HEAD `be537e8b`, phase start commit `923aab39`)
**Status:** passed
**Re-verification:** No — initial verification

## How this verification was conducted (time discipline)

The orchestrator ran the full gate (`tools/gate.sh`, `dash tools/gate.sh`) and the container gate
(`tools/gate-linux.sh`) at HEAD `be537e8b` and recorded them:

- both shells: `gate: PASS steps=38/38 controls=420/420 … gates=167 lines=476 …
  profile-selftest=42/42 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`,
  `cmp`-silent after normalising the timing lines;
- container gate: `gate: PASS`, `gate-linux: exit 0`, log copied first to
  `/tmp/ivs-gate-linux-20261129T192752Z.log` — the only two `-- FAIL` lines in it are the two
  `runner-selftest` **proof** lines (`control-pass-line-not-last`, `runner-selftest-missing`).

This verifier did **not** re-run those three. Instead it re-measured their substance with targeted,
cheap commands, all on the real tree at `be537e8b`:

1. **The `profile` step alone**, on the gate's own FILELIST construction (3280 tracked+untracked
   paths), 8.2 s wall / 3.5 s user: exit **0**, last line
   `-- profile pass records=155 fields=155 unknown-fields=48 classified=48 inert-gated=5
   inert-adjudicated=1 policy-refused=13 measurable=29 deferred=0 predicted=29 partition=48/48
   inert-keys=6 policy-rows=13/13 inert-reads=0 class-join=48/48 discharge-rows=21
   discharge-resolved=11/11 debt-sources=2 debt-rows=7 profile-selftest=42/42 covered=4/4 live=29
   measured=29 differed=0 unmeasured=0 canary=not-run class-vocab=5 deferral-vocab=4
   applicable-vocab=3 discharge-vocab=3 denotation=3/3`
2. Every count recomputed from its **own file** (see the count table below).
3. The **falsifier alone**, driven with the step's own derived measurable set: `compared=31
   differed=0`, `predictions=29/29`.
4. A **clean dev configure** (1.0 s) and a **clean release configure** for the D-75 question, plus
   `ninja -t graph all` (see D-75 below).
5. `git` ancestry, `git diff --name-only` ranges, `tools/hygiene.sh --tree`, and the docker/state
   probes.

## Goal Achievement

### Observable Truths

#### Plan 27-01 — the probe, one variant, one field, end to end (12 truths)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | The build-tree script writes a scratch root with the base profile plus exactly the manifest's variants, rewrites one `fields.<f>.value` per variant with the prediction's own `variant_value`, runs the four generators once per root, and removes the root before it writes it | ✓ VERIFIED | `cmake/IvsProfileVariant.cmake:152` `file(REMOVE_RECURSE "${OUT}")` precedes every write (all writes under `OUT`); the four generators are invoked once per root, not per variant (`tests/profile/profile_variant.cmake:47-60`, one custom command per root) |
| 2 | An object-valued `variant_value` is a MERGE into the shipped object, not a replacement | ✓ VERIFIED | `cmake/IvsProfileVariant.cmake:228-268` — `set(pv_merged "${pv_shipped}")` then `string(JSON pv_merged SET …)` per key; the comment names the siblings (`cart_span.hi`, `device.*.bits/rmask/store`, `noise.lfsr.width/galois_mask/out_bit/invert`, `mixer.port_dir_bits.A/B`, `power_on.registers/mode`, `border_ext_strip.rows`) |
| 3 | One dev-only probe executable compiles its own copies of the four consumer TUs (variant gen dir FIRST, base last), links every other core TU from the plain fault copies, never links `ivs_core`, and is not `EXCLUDE_FROM_ALL` so `cmake --build --preset dev` builds it | ✓ VERIFIED **as amended by D-75** | The compile/link shape is delivered exactly as stated (`tests/profile/profile_variant.cmake:76-127`, four `OBJECT` libs + `add_executable(ivs_pv_probe_canary …)`, include order variant-first). The **last clause is superseded by D-75** (`.planning/PROJECT.md`; `27-CONTEXT.md`'s appended note): the whole chain is now `EXCLUDE_FROM_ALL`, measured below. The amended behaviour is what ships and what was measured |
| 4 | The probe TU includes the variant `ivs_profiles.inc` (eight file-scope `static const` tables), exactly one read, all eight named in `(void)` references on one line so the TU recompiles with zero warning lines under `-Werror` | ✓ VERIFIED | `tests/profile/profile_variant_probe.c:351-356` — one `(void)` line naming all eight (`ivs_mm_regions; ivs_mm_devices; ivs_mm_rd_region; ivs_mm_wr_region; ivs_mm_hook_rd; ivs_mm_hook_wr; ivs_mm_profiles; ivs_mm_body_digest`); `ivs_mm_devices` is the one read (the four `fill` rows). The chain compiles under both presets' `-Werror` (the binary exists from an explicit `--target` build, `build/dev/tests/ivs_pv_probe_canary`, 144 208 bytes) |
| 5 | The probe drives the machine through the real create call (`ivs_machine_storage_requirements` → `aligned_alloc` → `ivs_machine_create` with `struct_size/flags/profile_id`), prints `machine=ok profile-index=` from `ivs_machine_info`, and refuses an id its table does not carry as `profile-variant-missing: <id>` exit 1 | ✓ VERIFIED | `tests/profile/profile_variant_probe.c:412-460` (`ivs_storage_requirements req; ivs_machine_storage_requirements(variant_id,&req); … st == IVS_E_UNKNOWN_PROFILE → pv_refuse("profile-variant-missing", detail)`); the committed logs' first line is `machine=ok profile-index=<n>` (e.g. `profile-index=10` in the canary's log) |
| 6 | The probe prints `field=<id> variant=<vid> member=<label> observed=<token-label>=<token> base=<token-label>=<token> live=<0\|1> table=<inc>`, `<label>` the prediction's `observable` verbatim and `<token-label>` that label without its leading dot | ✓ VERIFIED | All 29 committed logs carry exactly that 7-column shape; e.g. `field=video.mob_line_sample … member=.video_mob_line_sample observed=video_mob_line_sample=1 base=video_mob_line_sample=0 live=1 table=ivs_stic_params.inc` (dot in `member=`, no dot in `observed=`/`base=`) |
| 7 | `live=1` requires BOTH a variant-piece-vs-base-piece difference in the same include AND the named member's compiled value differing from base | ✓ VERIFIED **as amended by 27-REVIEW H-1** | The AND is implemented for the 22 parameter-table rows; for the **seven** `ivs_profiles.inc` rows the generated-piece half is a constant 1 (root-global region index), so those are documented **single-substrate** in the pin's live column, the probe header, the members header and `STATE.md`, and appended as a dated note to the three SUMMARY files. The verdict is unchanged: a dropped mutation still reads `live=0` (proved by the `variant-not-live` case, 42/42). Not a silent pass — the claim was corrected to what the mechanism does |
| 8 | `covered=<n>/4` is read from the four includes' own `#define IVS_*_PROFILE_COUNT <n>u` against the scratch root's own `data/profiles/*.json` glob — two substrates, so `covered=3/4` is reachable | ✓ VERIFIED | `tests/profile/profile_variant_probe.c:218-240, 480`; measured on the real canary root: all four macros read `2u` and the root's glob reads 2 → `covered=4/4`; the `variant-not-live` stand-in prints `covered=3/4` and the step refuses it |
| 9 | The canary is ONE variant named in `data/expected/profile-variant-canary.ids` as `<field> <variant-id>`, and the script refuses a manifest of more than 17 fields by name (memmap caps a root at 18 profiles) | ✓ VERIFIED | `data/expected/profile-variant-canary.ids` holds exactly one row (`video.mob_line_sample … not-run`) plus its `# reason:` line; `cmake/IvsProfileVariant.cmake:136-137` `if(pv_count GREATER 17) message(FATAL_ERROR … 14 regions x 18 = 252 …)`; `canary-fields-two` is a committed stand-in |
| 10 | The release preset never configures or builds the probe: the target is wired inside `if(IVS_FAULT_CONTROLS)`, which only the dev preset sets | ✓ VERIFIED | `tests/CMakeLists.txt:678,682` — `include("…/profile/profile_variant.cmake")` sits inside `if(IVS_FAULT_CONTROLS)`; a **clean release configure** (`-DCMAKE_BUILD_TYPE=Release -DIVS_WERROR=ON`) produces `0` occurrences of `ivs_pv` in `build.ninja` |
| 11 | The phase's cost is priced from a measurement taken at this plan's own start commit, the disagreeing published figures are corrected where they live, and `2.590 + 2.88 = 5.47` under 5.6 with `0.13` spare is printed | ✓ VERIFIED **as amended by D-75** | `27-01-SUMMARY.md` records the measurement at its start commit and the three corrected figures in place; D-75 then re-priced the phase (`0.93 + 0.13 = 1.06`, milestone `3.79` under 5.6) in an appended note, never an edit of the frozen text — and the canary's 4.12-vs-1.94 measurement is the recorded reason the canary is `not-run` |

#### Plan 27-02 — the 29-row mapping, the render contract, the declared state (14 truths)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 12 | The mapping header holds exactly 29 rows, one per prediction file, and its field-id set equals the prediction-stem set **29/29 in both directions** | ✓ VERIFIED | Recomputed: `ivs_pv_members[]` has **29** rows; `set(rows) == set(prediction stems)` → **True**; rows-only `{}`, stems-only `{}` |
| 13 | Each row's reader is a compiled expression (21 designated-member reads, 8 symbolic reads), so an absent member is a compile error | ✓ VERIFIED | `tests/profile/profile_variant_members.h:177-238` — every row's fourth field is a function pointer `ivs_pv_read_*`; the 8 symbolic rows read `ivs_profile_get(i)->interrupt_accept_clears_intff / ->cart_lo / ->undriven_fill`, `ivs_psg_params_get(i)->port_dir_output`, `ivs_mm_devices[i][IVS_MEMSYS_DEVICE_*].fill` |
| 14 | `observed` is rendered to the frozen token's own spelling (hex zero-padded to the token's digit count, else decimal), with three self-check triples printed as `render=3/3` on every run | ✓ VERIFIED | `tests/profile/profile_variant_probe.c:551` prints `covered=<n>/4 render=%d/3 rows=%zu`; all 29 logs end `covered=4/4 render=3/3 rows=29`; hex tokens render `$0000`/`$FFFF`/`$00001` matching their predictions |
| 15 | For the canary variant exactly ONE of the 29 rows is `live=1` and 28 are `live=0`, so `live=0` prints on every run | ✓ VERIFIED | The canary's committed log has 28 `live=0` rows and exactly one `live=1` (`field=video.mob_line_sample … base=…=0 live=1`) |
| 16 | `covered=<n>/4` is a mismatch-refused figure from the four includes' `PROFILE_COUNT` against the root glob | ✓ VERIFIED | As #8; `profile-variant-covered: <n>/4` is the named refusal and `variant-not-live` exercises it |
| 17 | `data/expected/profile-live.ids` is a 4-column pin (`<field> <variant-id> <member> <live 0\|1>`) with a header saying the member column is a label and nothing joins on it; `profile-live-count.ids` holds `rows`/`live` recomputed with `awk` | ✓ VERIFIED | Both files present with their argument headers; recomputed `rows 29` / `live 29`; the step recomputes both in **both** declared states and refuses `profile-live-count-stale` |
| 18 | `data/expected/profile-deviations.ids` declares the `differ=1` count and the step refuses `differed != rows` **in both directions** | ✓ VERIFIED | `rows 0` in the pin; the step's live run printed `differed=0` and did not refuse; `variant-deviation-unrecorded` and the `predictions-differ-zero`/`predictions-differ-one` pair are committed stand-ins for the two directions |
| 19 | `ivs_pv_probe_canary` and EVERY target in its chain are `EXCLUDE_FROM_ALL` inside `if(IVS_FAULT_CONTROLS)`, so a plain `cmake --build --preset dev` builds none of them while `--target ivs_pv_probe_canary` builds all of them | ✓ VERIFIED | `tests/profile/profile_variant.cmake:76,107,166,193` all carry `EXCLUDE_FROM_ALL`; the gen custom target is not in `ALL` (documented at `:20, :59`). **Measured on a clean dev configure**: `ninja -t graph all \| grep -c ivs_pv` = **0**, while `ninja -t query ivs_pv_probe_canary` resolves (`tests/ivs_pv_probe_canary`). Release configure: `0` |
| 20 | `profile-variant-canary.ids` carries `<field> <variant-id> <run\|not-run>` plus a `# reason:` line, this tree commits `not-run` with the debt-row reason verbatim, and the step refuses absent / multi-row / non-three-column / blank-or-unknown-state / reason-absent by name | ✓ VERIFIED | The committed file is one row `… not-run` + `# reason: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining`; the step's live run printed `-- profile-variant not-asserted canary=… (not run: <that reason>) covered=4/4`; the 14 refusal tokens each have a committed stand-in (H-2 closed) |
| 21 | On `not-run` the limb prints `-- profile-variant not-asserted canary=<variant-id> (not run: <reason>) covered=<n>/4` and refuses nothing about the canary (no pin-row lookup, no `-member-absent`, no probe run) | ✓ VERIFIED | Exactly that line is line 94 of the live step output, with `covered=4/4` |
| 22 | On `run` the full path stays live: absent probe, absent member, short table and live disagreement each refuse by name; the line is `-- profile-variant covered=<n>/4 live=<pin-count> canary-live=<probe-value> canary=<variant-id>` | ✓ VERIFIED | `variant-not-live` and `probe-member-absent` are in-step cases that plant their **own** `run` manifest, so both refusal paths stay live while the shipped tree declares `not-run`; both are registered in `profile-selftests.ids` and pass inside the 42/42 |
| 23 | `covered=<n>/4` is a real two-substrate read in BOTH states — the probe's variant root when `run`, the four REAL base includes' `PROFILE_COUNT` against the base root's glob when `not-run`; an absent include refuses as `profile-variant-covered-include` | ✓ VERIFIED | The live `not-run` run reads `covered=4/4` from `build/dev/core/gen/ivs_*_{profiles,psg_params,ctrl_lines,stic_params}.inc` against `data/profiles/*.json`; `covered-include-missing` is a committed stand-in. Its failure mode is a **stale** include, so it is not vacuous |
| 24 | `profile-live.ids` and its count pin are stat-ed, read and RECOMPUTED in both states, because 27-04's exit reads `live=` from this pin | ✓ VERIFIED | Recomputed `rows 29` / `live 29`; `live-count-stale` and `live-inventory-missing` are committed stand-ins; the exit printed `live=29` from the pin while `canary-live=` is separate |
| 25 | A tree whose manifest declares no canary at all prints `-- profile-variant not-asserted canary=none` and refuses nothing (a declared absence, not a blank) | ✓ VERIFIED | The toy tree and every scratch selftest tree take this branch; `not-asserted canary=none` is the declared-absence word (W23), not an empty comparison |
| 26 | Two in-step harness cases prove the run path and no control directory is added; each plants its OWN `run` manifest, so `steps=38` and `controls=420` hold by construction | ✓ VERIFIED | `steps=38` (38 step scripts), `controls=420` (420 non-`_good` control dirs) recomputed; `variant-not-live` and `probe-member-absent` both present in `profile-selftests.ids`; no control directory was added (`git diff --name-only 923aab39..HEAD` shows only overlays inside existing control dirs) |

#### Plan 27-03 — the 29-variant census (12 truths)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 27 | The census is a throwaway LOCAL act: two build-tree roots (18 and 13 profiles) built by targets whose entire chain is `EXCLUDE_FROM_ALL`, so the default dev build builds neither root; the roots are removed after the commit with the removal recorded | ✓ VERIFIED | `tests/profile/profile_variant.cmake:166,193` (`EXCLUDE_FROM_ALL` on census object libs and executables); clean dev configure's `all` closure has **0** `ivs_pv`; `27-CENSUS.md:165-169, 280-286` records the removal and re-measures it at the plan's exit. The census roots are **absent** from `build/dev/profile-variant/` today (only `fields-a.ids`, `fields-b.ids` and the canary root remain) — the removal happened |
| 28 | With D-75 in force the census is the ONLY place a generated variant table is read, once, off the gate path; the record says so in one sentence naming the reversal | ✓ VERIFIED | The gate's live run reads no variant table (`canary=not-run`, `-- profile-variant not-asserted`); `27-CENSUS.md` and the I14 sentence carry the reversal (D-75's evidence) |
| 29 | Each measurement row is copied from a committed raw probe log — one `<variant-id>.log` per variant holding one process's full stdout | ✓ VERIFIED | 29 logs under `data/expected/profile-measurement-logs/`, 29 rows under `data/profiles/measurements/`; **recomputed**: every row's `observed` token appears verbatim on its variant's `field=<id> …` line — **31 keys, 0 mismatches** |
| 30 | The `<variant-id>` is the dashed executed spelling, in all four places at once (argv, log filename, log's `variant=` column, the live pin's second column), with the 30-character truncation printed as `truncated=4` | ✓ VERIFIED | Recomputed: for all 29 fields the derived id `<base>-variant-<slug(30)>` equals the log filename, the log's `variant=` column and the pin's column 2 — **29/29**; the four overrunning ids are visibly truncated (`…-cpu-interrupt-accept-clears-in`, `…-stic-bus-fetch-offset-cpu-cycl`, `…-stic-bus-first-start-cpu-cycle`, `…-stic-display-latch-cleared-eac`); `cmake/IvsProfileVariant.cmake` FATAL_ERRORs on a mismatched second column and `IvsMemmapTable.cmake:241` refuses a dot |
| 31 | Before anything is committed, every `observed` token is compared to its prediction's `observable_expected`; a spelling difference is a renderer defect fixed in the probe, only an integer difference becomes an appended deviation | ✓ VERIFIED | The falsifier on the real tree: `compared=31 differed=0` — no integer difference exists, so no deviation is due; the renderer's `render=3/3` self-check guards the spelling class; `rows 0` in `profile-deviations.ids` is exactly right |
| 32 | The measurement row keeps the pre-registered shape and emits `19 + 8 + 2×2 = 31` keys while `measured` is 29 | ✓ VERIFIED | Recomputed key total across the 29 files = **31**; the exit printed `measured=29` and the falsifier `compared=31` — two different sources, so neither restates the other |
| 33 | `data/expected/profile-measurements-open.ids` is FLIPPED `rows 0` → `rows 29` in the measuring commit, its `until` line kept, and the flip is an appended note never a deleted line | ✓ VERIFIED | The file still carries `rows 0`, the `until phase-27-first-measurement` line, and then an appended `# ---- FLIPPED at plan 27-03 (A10's measurement commit …)` block ending in `rows 29`; the reader's last-token-wins precedence is stated. `git show fea4e017` is the single commit carrying both the rows and the flip |
| 34 | `profile-live.ids` gains the 28 rows the canary's row does not cover, one per measurable field, with `live 1` in the dashed spelling, and `profile-live-count.ids` is recomputed to `rows 29` / `live 29` | ✓ VERIFIED | Pin has 29 rows, 29 with `live 1`; **recomputed**: the pin's `live=1` set equals the logs' `live=1` set exactly (symmetric difference empty) |
| 35 | The prediction freeze is proved an ancestor of the measurement commit, and the measurement commit touches no pinned prediction file | ✓ VERIFIED | `git merge-base --is-ancestor acaf86c8 fea4e017` → 0; `git merge-base --is-ancestor 12918557 fea4e017` → 0; `git show --name-only fea4e017 -- data/profiles/predictions/` is **empty** |
| 36 | The census's commands (each with its `--target`) and measured local cost are recorded in `27-CENSUS.md`, and the gate-time addition is written as `0.00` under D-75 | ✓ VERIFIED | `27-CENSUS.md:102-125` names `ivs_pv_probe_census_a`/`_b`, the two build commands and the two run commands; the gate-time addition is `0.00` because the gate runs no variant |
| 37 | `unmeasured` is honest: `measured` counts fields under `data/profiles/measurements/` in the measurable set, `unmeasured` is the complement, and the branch actually taken is recorded with its reversal | ✓ VERIFIED | The live exit printed `measured=29 unmeasured=0 of=48` and `measured + unmeasured = 29 = measurable`; `27-CENSUS.md`/`27-03-SUMMARY.md` record the O1 branch taken (`measured=29`) and the `measured=25 unmeasured=4` branch as a legal, title-costing outcome |
| 38 | The census's gate-time charge is `0.00` and the 29 rows were produced once, off the gate path, with the roots removed | ✓ VERIFIED | As #27 and #28; the roots are gone from the tree, the rows and logs are committed once at `fea4e017`, and no later commit touches them |

#### Plan 27-04 — the exit, the registry, the flip (10 truths)

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 39 | The ONE pass line carries the six Phase 27 tokens between `profile-selftest=` and `class-vocab=`: `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, each parsed from a named file and guarded with `[ -n "$x" ] \|\| rc=1` | ✓ VERIFIED | The live pass line carries exactly that substring in that position; the guards are visible in `tools/check/steps/profile.sh` (the token block, each `[ -n "$…" ] \|\| rc=1`) |
| 40 | `covered` is a real two-substrate figure in BOTH declared states, and a stale base include reads `covered=3/4` and refuses before the line is printed | ✓ VERIFIED | As #8/#23; `variant-not-live` plants `covered=3/4` and the step refuses `profile-variant-covered: 3/4` |
| 41 | `live` is the PIN's count of live rows (29), recomputed in both states, and the canary's runtime value prints beside it as `canary-live=` (`not-asserted` when not run) | ✓ VERIFIED | Recomputed `live 29`; the exit's `live=29` comes from the pin; the `-- profile-variant` line separates the canary's own value |
| 42 | `canary` is the DECLARED state the variant limb exported — `not-run` here, `run`, or `none` | ✓ VERIFIED | The exit prints `canary=not-run`; the limb printed `not-asserted canary=…`; the three words exist and `none` is exercised by the toy/scratch trees |
| 43 | `measured` counts the `field` values under `data/profiles/measurements/` in the derived measurable set, `unmeasured` is the complement, and `measured + unmeasured = measurable` closes on the line | ✓ VERIFIED | `measured=29 unmeasured=0 of=48`, `measurable=29` on the same line; recomputed from the directory (29 files) |
| 44 | `differed` is the falsifier's own figure, already compared to the deviation pin in both directions — spliced, not recomputed | ✓ VERIFIED | The falsifier run on the real tree: `compared=31 differed=0`; the pin is `rows 0`; the step compares them and prints the spliced figure |
| 45 | The I14 sentence is printed at the exit as `-- profile-measured measured=<n> unmeasured=<n> of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=<state>`, and the record and close carry it in words with the debt row named | ✓ VERIFIED | Line 96 of the live output is exactly `-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run`; `27-CONTEXT.md`'s D-75 note and `27-04-SUMMARY.md` carry it in words with the 4.12-vs-1.94 reason |
| 46 | Three new registry rows under ONE new gate name `profile-variant` register the two in-step cases and the deviation pin, and the registry's own count is recomputed from the file: `gates` 166 → 167, `lines` 459 → 462 | ✓ VERIFIED | Recomputed from `data/expected/important-gates.ids`: `gates=167 lines=476` (the review fix added 14 more lines under the same name, to 476 — the pin agrees); `profile-variant mutant predictions-differ-one / probe-member-absent / variant-not-live TOOL-11` are the three rows, plus the 14 review-fix rows under the same name |
| 47 | TOOL-11's traceability row flips to `Complete` in the SAME commit as the registry rows, with the measured exit token, and the flip is legal even if `unmeasured` were non-zero | ✓ VERIFIED | `.planning/REQUIREMENTS.md:215` — `\| TOOL-11 \| 27 \| Complete \| `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run` \|`; commit `fec17d06` carries both the registry rows and the flip (the same commit, as required by `important-gates-unknown-id`) |
| 48 | The eleven toy registries, their ten count files and the toy requirements table move in the SAME commit, each recomputed from its own registry, and `important-gates-count-stale`'s `EXPECT` literal moves with them so its DIFFERENCE stays 1 | ✓ VERIFIED | `git diff --name-only 923aab39..HEAD` lists the 11 toy registries, the toy count files, `_good/tree/.planning/REQUIREMENTS.md` and `important-gates-count-stale/EXPECT`; the control runner is 420/420 and the toy good pin is `57/61`, so both sides moved together |

**Score:** 48/48 truths verified (0 present, behavior-unverified; 0 overrides)

### Counts, each recomputed from its own file

| Figure | Claimed | Recomputed | Source |
|---|---|---|---|
| `gates` | 167 | **167** | `awk` over `data/expected/important-gates.ids` |
| `lines` | 476 | **476** | same file; agrees with `important-gates-count.ids` (`gates 167` / `lines 476`) |
| `steps` | 38 | **38** | `ls tools/check/steps/*.sh \| wc -l` |
| `controls` | 420 | **420** | `ls -d tools/check/controls/*/ \| grep -v _good \| wc -l` |
| `profile-selftest` | 42/42 | **42 rows** | `awk '!/^#/ && NF' data/expected/profile-selftests.ids`; agrees with `profile-selftests-count.ids` (`selftests 42`) |
| `fields` | 155 | **155** | the step's own pass line |
| `unknown-fields` | 48 | **48** | the step's own pass line |
| `partition` | 48/48 | **48/48** | the step's own pass line |
| `class-join` | 48/48 | **48/48** | the step's own pass line |
| `measurable` | 29 | **29** | the step's derived measurable set (29 ids) |
| `measured` / `unmeasured` | 29 / 0 | **29 / 0** | 29 files under `data/profiles/measurements/` |
| `live` | 29 | **29** | recomputed from `profile-live.ids` |
| `differed` | 0 | **0** | the falsifier run on the real tree |
| `claims` | 29 provisional 28 | **29 / 28** | `data/claims.json` (29 records, 28 provisional, 1 established); the claims step prints `claims=29 provisional=28 handoffs=9` |
| measurement keys | 31 | **31** | recomputed across the 29 measurement files |

**`claims=29 provisional=28` printed WITH its condition** (`27-CONTEXT.md`'s domain block):
`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves`.
The claims step's live run printed `claims=29 provisional=28 handoffs=9` — the figure is unmoved by
this phase, which is the condition being met, not merely asserted.

### Required Artifacts

| Artifact | Expected | Status | Details |
|---|---|---|---|
| `cmake/IvsProfileVariant.cmake` | scratch root, merge semantics, 17-field cap, OUT validation, remove-before-write | ✓ VERIFIED | 309 lines; substantive and wired (the custom command in `tests/profile/profile_variant.cmake` depends on it) |
| `tests/profile/profile_variant.cmake` | the four-target canary chain + two census chains, all `EXCLUDE_FROM_ALL`, inside `if(IVS_FAULT_CONTROLS)` | ✓ VERIFIED | 227 lines; included from `tests/CMakeLists.txt:682` |
| `tests/profile/profile_variant_probe.c` | the probe TU: machine create, render, live, covered, 29 rows | ✓ VERIFIED | 557 lines; compiled into the on-demand binary; every path stat-ed before open (W21) |
| `tests/profile/profile_variant_members.h` | 29 rows, compiled reads, render kinds | ✓ VERIFIED | 29 rows, set-equal to the prediction stems both ways |
| `data/expected/profile-variant-canary.ids` | one row + `# reason:` | ✓ VERIFIED | one `not-run` row with the debt-row reason verbatim |
| `data/expected/profile-live.ids` | 29 rows, 4 columns | ✓ VERIFIED | 29 rows, 29 `live 1` |
| `data/expected/profile-live-count.ids` | `rows 29` / `live 29` | ✓ VERIFIED | both recomputed, both agree |
| `data/expected/profile-deviations.ids` | `rows 0` | ✓ VERIFIED | `rows 0`; matches `differed=0` |
| `data/expected/profile-measurements-open.ids` | flipped `rows 29` with `rows 0` and `until` kept | ✓ VERIFIED | appended flip block, both earlier lines kept |
| `data/profiles/measurements/` | 29 row files | ✓ VERIFIED | 29 JSON files, pre-registered shape, 31 keys |
| `data/expected/profile-measurement-logs/` | 29 raw probe logs | ✓ VERIFIED | 29 logs, one process's full stdout each |
| `tools/check/steps/profile.sh` | the variant limb, the measured limb, the six exit tokens, the I14 line | ✓ VERIFIED | exit 0 with all tokens on the pass line |
| `data/expected/important-gates.ids` + count | 167 / 476 | ✓ VERIFIED | recomputed from the file |
| `.planning/REQUIREMENTS.md` | TOOL-11 `Complete` with the measured token | ✓ VERIFIED | line 215 |
| `.planning/phases/27-the-measured-set/27-CENSUS.md` | commands, cost, removal, branch | ✓ VERIFIED | 297 lines, with the removal recorded and re-measured |

No artifact is a stub, missing, or orphaned. Every one is either read by the gate, read by a
committed pin, or executed by an on-demand target whose output is the committed evidence.

### Key Link Verification

| From | To | Via | Status | Details |
|---|---|---|---|---|
| `cmake/IvsProfileVariant.cmake` | `data/profiles/predictions/*.json` | the script reads the prediction's own `variant_value` | ✓ WIRED | `string(JSON … GET … "variant_value")`; the mutation is never retyped beside the probe |
| `tests/profile/profile_variant.cmake` | `build/dev/profile-variant/canary/gen` | a build-time custom command runs the variant script once for the canary root; the includes are sources of the object targets | ✓ WIRED | one `add_custom_command(OUTPUT ${ivs_pv_gen_files} …)`; the four `.inc` files are the object targets' sources, so the generators precede the first compile |
| `tests/profile/profile_variant_probe.c` | `core/src/memmap/memsys.h` | the two row typedefs moved into the internal header | ✓ WIRED | the probe includes `ivs_profiles.inc` itself and reads `ivs_mm_devices[i][…].fill` |
| `tests/profile/profile_variant_probe.c` | `core/src/machine/machine.c` | `ivs_machine_create` is the coverage refusal, never re-implemented | ✓ WIRED | `IVS_E_UNKNOWN_PROFILE` → `profile-variant-missing: <id>` exit 1 |
| `tests/profile/profile_variant_probe.c` | `data/profiles/predictions/*.json` | the 29 field ids are the stems; the render kind is the token's own shape | ✓ WIRED | set-equality 29/29 recomputed; the 8 hex fields render `$…` |
| `tools/check/steps/profile.sh` | `data/expected/profile-live.ids` | the canary's pinned row supplies the expected `live`; a disagreement is `profile-variant-not-live` | ✓ WIRED | both states read and recompute the pin |
| `tools/check/steps/profile.sh` | `data/expected/profile-variant-canary.ids` | one committed line names the canary AND its declared state | ✓ WIRED | live run printed the `not-asserted` line from that file |
| `tools/check/steps/profile.sh` | `build/dev/core/gen/ivs_*_profile_count` | the `not-run` state reads the four REAL base includes' macros against the base root's glob | ✓ WIRED | live `covered=4/4` |
| `tests/profile/profile_variant.cmake` | `cmake/IvsProfileVariant.cmake` | the manifest's third column is a declared state the generator accepts and ignores | ✓ WIRED | `cmake/IvsProfileVariant.cmake` accepts two or three tokens and refuses a third that is not `run`/`not-run` |
| `cmake/IvsProfileVariant.cmake` | `build/dev/tests/ivs_pv_probe_canary` | every target in the chain is `EXCLUDE_FROM_ALL`, so only `--target` pays | ✓ WIRED | clean-dev `all` graph has 0 `ivs_pv`; the explicit target resolves |
| `tools/check/steps/profile.sh` | `data/expected/profile-deviations.ids` | `differed` compared to the pin in both directions | ✓ WIRED | `differed=0` vs `rows 0`, no refusal |
| `data/profiles/measurements/*.json` | `data/expected/profile-measurement-logs/*.log` | each row's `observed` token appears verbatim on a `field=<id> variant=<vid>` line | ✓ WIRED | 31/31 keys matched, 0 mismatches |
| `tools/check/profile-predictions.cmake` | `data/expected/profile-measurements-open.ids` | `rows 29` arms the comparison | ✓ WIRED | `compared=31 differed=0` |
| `data/expected/profile-live.ids` | `tests/profile/profile_variant_probe.c` | the probe's `live` per variant is what the row pins | ✓ WIRED | pin's `live=1` set == logs' `live=1` set |
| `27-CENSUS.md` | `tests/profile/profile_variant.cmake` | the record names the two census targets and the exact commands | ✓ WIRED | `27-CENSUS.md:102-125` |
| `data/expected/important-gates.ids` | `.planning/REQUIREMENTS.md` | a registry row's requirement must be in the derived accepted set | ✓ WIRED | `TOOL-11` rows resolve; `important-gates` step green |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|---|---|---|---|---|
| `data/profiles/measurements/<field>.json` | `rows[].observed` | the committed probe log for that variant (`data/expected/profile-measurement-logs/<vid>.log`), which is one process's stdout from a machine created by `ivs_machine_create` on the variant id | **Yes** — 31/31 tokens reproduced verbatim from the logs; no static fallback exists | ✓ FLOWING |
| `data/expected/profile-live.ids` | column 4 (`live`) | the same logs' `live=` column | **Yes** — the pin's `live=1` set equals the logs' set exactly | ✓ FLOWING |
| `covered=<n>/4` on the pass line | `matched` | the four generated includes' `#define IVS_*_PROFILE_COUNT` **and** the root's `data/profiles/*.json` glob | **Yes** — two substrates, and `covered=3/4` is reachable (proved by the `variant-not-live` stand-in) | ✓ FLOWING |
| `differed` on the pass line | `differed` | the falsifier's join of `data/profiles/measurements/` against `data/profiles/predictions/` | **Yes** — `compared=31` from 31 real joins, not a literal | ✓ FLOWING |
| `live=29` on the pass line | pin `live` count | `awk` recompute over `profile-live.ids` | **Yes** — recomputed, not typed | ✓ FLOWING |

No value on the exit line is a hardcoded literal or a static return. The one *declared* value —
`canary=not-run` — is a declaration read from a committed file and printed as `not-asserted`, which
is exactly the honest shape D-75 requires and is refused if blank or unknown (W23).

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|---|---|---|---|
| The `profile` step passes on the real tree with every Phase 27 token | `ROOT=$PWD CHECK_DIR=$PWD/tools/check FILELIST=<3280-path sorted list> sh tools/check/steps/profile.sh` | exit **0**; `covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, `profile-selftest=42/42` | ✓ PASS |
| The falsifier reports both figures from real joins | `cmake -DROOT=$PWD -DCHECK_DIR=… -DSTATE=closed -DMEASURABLE=<29 ids> -P tools/check/profile-predictions.cmake` | `predictions=29/29 compared=31 differed=0` | ✓ PASS |
| The 42 profile selftest cases (incl. `variant-not-live`, `probe-member-absent`, `predictions-differ-zero/one`) all pass | inside the step run above | `profile-selftest=42/42` | ✓ PASS |
| The 29 measurement rows reproduce from the 29 committed logs | python join over `data/profiles/measurements/*.json` × `data/expected/profile-measurement-logs/*.log` | 29 files × 31 keys, **0 mismatches** | ✓ PASS |
| `profile-live.ids` reproduces from the logs' `live=1` rows | same join, set comparison | symmetric difference **empty** | ✓ PASS |
| D-75: a plain `cmake --build --preset dev` builds no canary, no root | clean dev configure (1.0 s) + `ninja -t graph all \| grep -c ivs_pv` | **0** (and `ninja -t query all` → `tests/all` → 0 `ivs_pv`) | ✓ PASS |
| D-75: `--target ivs_pv_probe_canary` names the whole chain | `ninja -t query ivs_pv_probe_canary` on the clean tree | resolves to `tests/ivs_pv_probe_canary`; the four object libs, the gen target and the executable are all named | ✓ PASS |
| D-75: the release preset never configures the probe | clean release configure + `grep -c ivs_pv build.ninja` | **0** | ✓ PASS |
| D-75: the explicit target produces both binary and root | file presence in the existing dev tree | `build/dev/tests/ivs_pv_probe_canary` (144 208 bytes) **and** `build/dev/profile-variant/canary/` with `data/profiles/*.json` = 2 and four includes each `#define IVS_*_PROFILE_COUNT 2u` | ✓ PASS |
| I12: nothing but `measurements/` was added under `data/profiles/` | `git diff --name-only 923aab39..HEAD -- data/profiles/` | 29 paths, **all** `data/profiles/measurements/`; 0 outside `predictions/`+`measurements/`; all 29 status `A` | ✓ PASS |
| W19: the freeze is an ancestor of the first measurement commit | `git merge-base --is-ancestor acaf86c8 fea4e017` and `… 12918557 fea4e017` | both exit **0**; `git show --name-only fea4e017 -- data/profiles/predictions/` is empty | ✓ PASS |
| Hygiene | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3280 hygiene-selftest=3/3`, exit 0 | ✓ PASS |

Step 7b/7c: the project has runnable entry points, so the checks above ran rather than being
skipped. No server or service was started; no state was mutated; the full gate was **not** re-run
(see the time-discipline section).

### Probe Execution

| Probe | Command | Result | Status |
|---|---|---|---|
| `tools/check/steps/profile.sh` (the phase's own step) | as above | exit 0, pass line with all six tokens | PASS |
| `tools/check/profile-predictions.cmake` (the falsifier) | as above | `compared=31 differed=0` | PASS |
| `tools/check/records.cmake -DKIND=profile-dependents` (the measurable-set derivation) | as above | 29 `class=measurable` field lines | PASS |
| `tools/check/steps/claims.sh` | as above | `claims=29 provisional=28 handoffs=9` | PASS |
| `cmake/IvsProfileVariant.cmake` scratch-tree refusals (M-3's `-- profile-variant-generator` limb) | inside the step run | `-- profile-variant-generator refused=2/2 guard=1` — the real script on scratch inputs, both refusals asserted **and** a liveness guard | PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| TOOL-11 | 27-01..27-04 | Each of the 48 `unknown-default-chosen` fields either produces a measurement row compared against its frozen prediction, or is named `unmeasured` with the mechanism this tree lacks | ✓ SATISFIED | `measured=29 unmeasured=0 of=48` on the pass line; 29 rows × their predictions joined by the falsifier (`compared=31 differed=0`); 29 logs committed beside the rows; `TOOL-11` flipped to `Complete` in `.planning/REQUIREMENTS.md:215` with the measured exit token |

**Orphaned requirements:** none. `grep "Phase 27" .planning/REQUIREMENTS.md` maps only TOOL-11 to this
phase, and every plan declares `requirements: [TOOL-11]`.

**Roadmap contract check.** ROADMAP's phase-27 gate is *"Liveness, not acceptance: `live=<n>` counts
mutations found in the generated table … A falsifier legal in both directions: the stand-in pair
proves `differ=0` and `differ=1` can both be reported."* Both hold: `live=29` is a count of mutations
found in a generated table (each variant's own `live=1` row), and `predictions-differ-zero` /
`predictions-differ-one` are both committed stand-ins inside the passing 42/42. ROADMAP's goal text
still says *"one canary variant … inside `c-build`"*; **D-75 supersedes that clause** (`.planning/
PROJECT.md`, `27-CONTEXT.md`'s appended note) and the delivered shape is the amended one, printed as
`canary=not-run` with its reason and its reversal. This is an appended supersession, not a missing
deliverable — the mechanism, the census and the 29 rows are all present.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | No `TBD`/`FIXME`/`XXX` marker in any file this phase modified | — | The debt-marker gate is clean: `cmake/IvsProfileVariant.cmake`, `tests/profile/profile_variant{.cmake,_probe.c,_members.h}`, `tools/check/steps/profile.sh`, `core/src/memmap/memsys.{c,h}` all scan clean (`XXX` appears only inside `mktemp -d "${TMPDIR:-/tmp}/profile.XXXXXX"`, which is a template, not a debt marker) |
| — | — | No `TODO`/`HACK`/`PLACEHOLDER`, no `placeholder`/`coming soon`/`not yet implemented` prose | — | None found |
| — | — | No `return null`/`return {}`/`return []`/`=> {}` empty implementation | — | None found; the probe's `NULL` comparisons are guards, not stubs |
| — | — | No hardcoded-empty data flowing to output | — | Every value on the exit line is parsed from a named file or recomputed; the one declared value (`canary=not-run`) is a declaration printed as `not-asserted`, never a green |

**Findings: none at blocker or warning level.**

**One documentation defect, advisory (not a gap):** `27-REVIEW-FIX.md`'s accepted-debt table describes
the probe TU as *"the probe TU (765 lines)"*. The file is **557** lines at HEAD, and was never 765 in
any commit that touched it (479 → 529 → 539 → 557). The figure disagrees with the file it names, which
the project's own rule ("recompute, never quote") calls a defect to correct. It changes no verdict, no
count and no shipped behaviour — the substance of that debt row (the probe is compiled by no gate step,
only by `--target`) is true and measured. Recommended: correct the figure where it lives, in a
follow-up record commit; this verifier did not edit it, because a review record is an append-only
artifact.

### Human Verification Required

None. Every must-have truth was discharged by a command this verifier ran on the real tree, and the
subjective classes (visual appearance, user flow, real-time feel, external service) do not exist in
this phase: its deliverable is a count, a comparison and a printed state, all of which are machine
readable. No truth is behavior-dependent in the sense that would need a human: the runtime behaviours
the phase asserts (a probe refusing a missing member, a `live=0` stand-in, a `not-run` declaration
refusing nothing) are each exercised by a committed in-step case inside the passing 42/42.

### Gaps Summary

None. Every one of the 48 must-have truths across the four plans is delivered at its full recorded
scope, every count reproduces from its own file, the measurement rows reproduce from the committed
logs, the live pin reproduces from those logs, I12 and W19 both hold on measured `git` evidence, the
falsifier reports `compared=31 differed=0` with `rows 0` and both refusing directions standing, D-75
holds on a clean configure in both presets, and the tree is clean with one worktree, no stashes and no
`ivs-` container, image or volume.

**Prohibitions (23 across the four plans), each observed as held:**

| Plan | Prohibition | Observed |
|---|---|---|
| 27-01 | No variant profile under `data/profiles/` (I12/W20.1/R10) | Held — the only `data/profiles/` addition is `measurements/` (29 `A`) |
| 27-01 | No second canary variant, no canary per family | Held — one row in the manifest; a second is refused by name |
| 27-01 | No params-injection seam, no change to `ivs_create_options` | Held — `core/include/**/create` untouched in the phase's file list |
| 27-01 | No edit of any file under `data/profiles/predictions/` | Held — the freeze commit's file list at `fea4e017` is empty; no later commit touches it |
| 27-01 | No new gate step, control directory, fault or golden | Held — `steps=38`, `controls=420`, `faults=238`, `goldens=29` unmoved; only overlays inside existing control dirs changed |
| 27-01 | No claim minted, no tag/value/digest/snapshot/golden moved | Held — `claims=29 provisional=28` with its condition; the phase mints nothing |
| 27-02 | No `run` manifest committed in this tree | Held — the committed manifest is `not-run` with its reason |
| 27-02 | No canary artifact in the default dev build | Held — clean-dev `all` graph: 0 `ivs_pv` |
| 27-02 | No new control directory / gate step / fault / golden | Held (as above) |
| 27-02 | No change to `tools/check/profile-predictions.cmake` | Held — the falsifier is not in the phase's changed-file list |
| 27-02 | No variant profile under `data/profiles/` | Held |
| 27-02 | No `live` inferred from a generator's exit code | Held — `live` is a table diff; a dropped mutation still generates `rc=0` and reads `live=0` |
| 27-02 | No claim minted / no tag, value, digest, snapshot literal or golden moved | Held |
| 27-03 | No edit of any file under `data/profiles/predictions/` | Held |
| 27-03 | No variant profile under `data/profiles/` — only `measurements/` | Held |
| 27-03 | No second canary in the gate and no gate-time census; no census target reachable from `cmake --build --preset dev` | Held — clean-dev `all` graph: 0 `ivs_pv`, census targets included |
| 27-03 | No measurement value retyped by hand | Held — 31/31 tokens reproduced from the logs |
| 27-03 | No claim minted / no tag, value, digest, snapshot literal or golden moved | Held |
| 27-04 | No new gate step / control directory / fault / golden; `steps=38`, `controls=420`, `faults=238`, `goldens=29` stay unmoved | Held — all four recomputed |
| 27-04 | No claim minted; no tag, value, digest, snapshot literal or golden moved | Held |
| 27-04 | No edit of a frozen prediction, the falsifier, or any frozen guardrail row | Held — `GUARDRAILS-v0.6.md` and the falsifier are untouched; the supersessions are appended notes |
| 27-04 | No registry row naming a requirement outside the derived accepted set | Held — `important-gates` step green at `gates=167` |
| 27-04 | No `--history`-style range or relative `HEAD~N` anchor in a verify | Held — every range in the phase's records names a captured sha (`923aab39`, `acaf86c8`, `fea4e017`, …) |

**CONTEXT decisions, as amended by D-75 — all delivered:**

| Decision | Delivered |
|---|---|
| The 29-variant census is a throwaway local act, never a gate act | ✓ two `EXCLUDE_FROM_ALL` census targets, roots removed, rows committed once |
| `cmake/IvsProfileVariant.cmake` copies `data` into a scratch root, writes one variant per field, runs the four generators once per root | ✓ present and executed (the canary root shows 2 profiles, four includes at `2u`) |
| The probe rebuilds all four consumers | ✓ four `OBJECT` libs, variant dir first, base last, never `ivs_core` |
| The canary is one variant, STIC family — **superseded by D-75: not run in the gate** | ✓ `not-run` with the 4.12-vs-1.94 reason; the whole chain `EXCLUDE_FROM_ALL`; `covered=4/4` read from the real base includes |
| `covered=4/4` from two substrates | ✓ two sources in both states |
| `live` is a table diff against the base row, pinned | ✓ `live=29` from the pin; the canary's own `live=1` in its log |
| `live` gets its own pinned file | ✓ `profile-live.ids` + `profile-live-count.ids` |
| `measured` is a field count, not a key count | ✓ `measured=29` beside `compared=31` |
| The measurement row is the pre-registered shape with the pin flipped `rows 0` → `rows 29` | ✓ |
| The probe's raw stdout is committed beside the rows | ✓ 29 logs |
| `observable_expected`'s spelling is the probe's contract | ✓ `render=3/3`; the 8 hex fields render `$…` |
| `unmeasured` is honest and costs the title | ✓ `unmeasured=0`, so the title was earned; the `measured=25 unmeasured=4` branch is recorded as legal |
| A `differ=1` row is an appended deviation with its own commit | ✓ `differed=0`, so no deviation is due; the mechanism and its stand-ins exist |
| Two new in-step harness cases, no new control directory | ✓ `variant-not-live`, `probe-member-absent`; `steps=38`, `controls=420` |
| The I14 sentence is printed at the exit and carried to the close | ✓ line 96 verbatim, and in words in the record |
| Price from 2.590 cumulative and print the arithmetic — **re-priced by D-75** | ✓ D-75's appended re-price (`0.93 + 0.13 = 1.06`, milestone `3.79` under 5.6), the frozen text never edited |
| The phase declares its own registry delta from the file; the eleven toy mirrors move in the same commit | ✓ `gates=167 lines=476` recomputed; the toy mirrors and the `count-stale` `EXPECT` moved in `fec17d06` |
| Claude's discretion (scratch layout, probe name/output, two-batch split) | ✓ exercised and recorded in `27-CENSUS.md` |
| Deferred: the lookup/deferred list/close are Phase 29's; D1/D2 stay accepted debt; the 31 records-debt rows stay parked | ✓ nothing in this phase reaches into Phase 29; the accepted-debt rows are recorded in `27-REVIEW-FIX.md` |

### Clean state

| Check | Result |
|---|---|
| `git status --porcelain` | clean at `be537e8b`; the only untracked path after this report was written is this report itself (`?? …/27-VERIFICATION.md`), which the orchestrator bundles |
| `git worktree list` | one worktree, `<repo-root>  be537e8b [main]` (the absolute path is elided here: `hygiene` refuses a home path in a tracked file, measured at `2860d7c7`) |
| `git stash list` | empty |
| `docker ps -a --filter name=ivs-` | empty |
| `docker images --filter reference='ivs-*'` | empty |
| `docker volume ls --filter name=ivs-` | empty |
| `tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3280 hygiene-selftest=3/3`, exit 0 |
| Throwaway trees | the two census roots are gone from `build/dev/profile-variant/`; only the two census manifests and the regenerable canary root (a `build/` artifact, gitignored, produced only by an explicit `--target`) remain |
| Both shells + `cmp` | recorded by the orchestrator at `be537e8b`: green and `cmp`-silent after normalising the timing lines |
| Container gate | recorded: `gate: PASS`, `gate-linux: exit 0`, log at `/tmp/ivs-gate-linux-20261129T192752Z.log` with `gates=167 lines=476 profile-selftest=42/42 covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run` and exactly two `-- FAIL` lines, both `runner-selftest` proof lines |

---

_Verified: 2026-11-30_
_Verifier: Claude (gsd-verifier)_
