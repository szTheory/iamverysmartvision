---
phase: 27-the-measured-set
asvs_level: 1
status: secured
high: 0
medium: 0
low: 4
verdict: secured
threats_total: 30
threats_closed: 30
threats_open: 0
audited: 2026-11-29T20:10:26Z
auditor: Claude (gsd-security-auditor)
tree: 2860d7c7
phase_base: f8393a20
block_on: high
notes: >-
  The four plans declare 34 T-27 rows but 30 distinct ids, because T-27-SC (no package manager
  is invoked, nothing is installed) is declared once per plan and is one threat; threats_total
  counts distinct ids. 18 of the 30 are `high`. Nothing at or above `high` is open, so
  threats_open is 0. Four LOW observations are recorded past the edge of a declared mitigation
  and are not counted as open threats. The full gate and the container gate were NOT re-run
  (recorded PASS at be5378eb under both shells and in the container); the phase's own profile
  step WAS re-run at 2860d7c7 and is green with every new limb live.
---

# Phase 27 Security Audit: The Measured Set

**Audited tree:** `2860d7c7`. Phase base `f8393a20` (the plan commit). The recorded gate runs are
at `be5378eb` (`gate: PASS`, `steps=38/38 controls=420/420 … gates=167 lines=476 … covered=4/4
live=29 measured=29 differed=0 unmeasured=0 canary=not-run`, both shells, and `gate: PASS` in the
container); the four commits after it are documentation-only (`git diff --stat be5378eb..2860d7c7`
names `27-VERIFICATION.md` and the fix record).
**ASVS level 1** — the depth applied is "the declared mitigation is PRESENT at the site the plan
names, and a cheap probe does not defeat it". Nothing is accepted from `27-VERIFICATION.md`,
`27-REVIEW-FIX.md` or the SUMMARYs; every row below names a probe run in this session or a file:line
read on this tree.
**Blocking threshold:** `high`. **Adversarial stance:** each mitigation was assumed absent until a
probe placed it, then assumed defeatable until a probe failed to defeat it.

The attack surface of this phase is narrow and unusual: one cmake script that removes a directory
named by `-DOUT`, copies a tree and writes JSON out of a manifest (`cmake/IvsProfileVariant.cmake`);
one dev-only C probe TU that opens paths derived from `argv`; three new limbs in
`tools/check/steps/profile.sh` whose inputs are committed `.ids` files and a build tree; and 58
committed evidence files (29 measurement rows + 29 raw probe logs) plus four `.ids` pins. There is no
network surface, no authentication path, no credential, no user input and no third-party byte.

## Threat Verification

| Threat ID | Category | Severity | Disposition | Evidence |
|-----------|----------|----------|-------------|----------|
| T-27-01 | Tampering | high | mitigated | `cmake/IvsProfileVariant.cmake:84-113` validates `OUT` (refused when `/`, the tree, an ancestor of it, or under `data/profiles/`) **before** the `file(REMOVE_RECURSE "${OUT}")` at :152; every write is `${OUT}/…` (:153, :284). Probe: `git diff --name-only f8393a20..HEAD -- data/profiles/` = 29 rows, all `data/profiles/measurements/`, zero top-level profile files; `ls data/profiles/*.json` = 1 (the base), `profile-fields.ids` = 155. The in-step limb `-- profile-variant-generator refused=2/2 guard=1` exercises the `OUT`-inside-`data/profiles` refusal and a passing guard on every gate run (re-run at 2860d7c7). |
| T-27-02 | Tampering | high | mitigated | `:218-283`: `string(JSON … TYPE)` on the shipped value and on `variant_value`; a non-`OBJECT` shipped value or a missing `fields.<f>.value` is a by-name refusal, then key-by-key `SET` merge into the shipped object (:227-283). 9 of the 29 frozen predictions carry object `variant_value` (recomputed: `memmap.cart_span`, the four `memmap.device.*`, `psg.noise.lfsr`, `psg.mixer.port_dir_bits`, `stic.power_on`, `video.border_ext_strip`), and the census produced a row and a `live=1` log line for each, so the merge path ran, not just compiled. |
| T-27-03 | Spoofing | high | mitigated | Include order: `tests/profile/profile_variant.cmake:78-82` and `:112-116` put `${ivs_pv_canary_root}/gen` FIRST and `${ivs_fault_core_gen_dir}` LAST. An id the compiled table lacks is `pv_refuse("profile-variant-missing", …)` (`tests/profile/profile_variant_probe.c:404`, `:419`) and `ivs_machine_create` is the coverage refusal (`:460-467`) — never re-implemented. `profile-variant-missing`/`-create`/`-info` are in the refusal set; the run-path stand-ins (`variant-not-live`, `probe-member-absent`) are registered and pass. |
| T-27-04 | Denial of service | medium | mitigated | Every path the probe opens is `stat`-ed first: `pv_read_file` refuses `!S_ISREG` by name (`:91`) and a zero size (`:95`); `pv_count_json` stats each `*.json` (`:287-295`); `pv_include_profile_count` goes through `pv_read_file`. The cmake script's `pv_require_regular` (:63-76) does `EXISTS`+`IS_DIRECTORY`+`file(SIZE)` — the `file(SIZE)` stat is what refuses a FIFO. The canary root is `${CMAKE_BINARY_DIR}/profile-variant/canary` (`profile_variant.cmake:34`) and the script `REMOVE_RECURSE`s it first, so a planted entry cannot survive a build. Liveness: the step's `run_bounded 20` on the FIFO case is green on every run (`refused=2/2`). |
| T-27-05 | Repudiation | high | mitigated | `:216-225` reads `${ROOT}/data/profiles/predictions/${field}.json` (after `pv_require_regular` at :216) and refuses a missing `variant_value` (`:220`) and an unreadable one (`:225`). No value is typed beside the probe: the canary manifest names a field and an id only (`data/expected/profile-variant-canary.ids`, one data line). |
| T-27-06 | Denial of service | medium | mitigated | `:136-138`: `pv_count GREATER 17` is a by-name refusal **before** any generator runs; the memmap cap (18 profiles) is cited at the site. Census roots are 18 and 13 profiles by construction (`build/dev/profile-variant/fields-a.ids` = 17 fields, `fields-b.ids` = 12 — recomputed this session; `27-CENSUS.md:39-41`). |
| T-27-07 | Tampering | medium | mitigated | Ids are derived and re-derived: slug from the field id (`:174`), truncation to `63 - prefix` (`:186-198`), then `NOT pv_vid STREQUAL pv_want_vid` and `^[a-z0-9][a-z0-9-]*$` refusals (`:194-202`), plus a collision refusal (`:210-213`). The step reads the manifest with `awk '{print $2}'` (`profile.sh:389`) and passes it quoted: `"$ROOT/$pv_probe" "$pv_canary_vid" "$pv_base" …` (`profile.sh:496-497`); the generator is invoked with every `-D` as one quoted argument (`profile.sh:1124-1126`, `:1138-1140`, `profile_variant.cmake:49-54`, all `VERBATIM`). No id is interpolated into a command string. |
| T-27-08 | Tampering | high | mitigated | `live` is computed in the probe from the named member's compiled value against the base's AND a same-include generated-piece comparison (`profile_variant_probe.c:512-541`); no generator `rc` is consulted anywhere on the path that produces `live` (the script's `execute_process` rc at `IvsProfileVariant.cmake:297-308` is a build failure, not a verdict). **Residual, recorded not open:** for the seven `ivs_profiles.inc` rows the second half is a constant (27-REVIEW H-1), so `live` reduces to the member's value there — corrected in the pin's live column, the probe header and `27-REVIEW-FIX.md:30-38`; a dropped mutation still reads `live=0`, so the verdict is unchanged. |
| T-27-09 | Spoofing | high | mitigated | The step reads exactly one manifest line and refuses any other count by name (`profile.sh:373-383`, `(the canary is one)`), a blank third column by name (`:397-402`), and an unknown token (`:391-394`). The build chain is `EXCLUDE_FROM_ALL` end to end (`profile_variant.cmake:76`, `:107`, `:166`, `:193`) and included only under `if(IVS_FAULT_CONTROLS)` (`tests/CMakeLists.txt:678-683`), so the release preset has no probe target. Shipped state is one `not-run` line — `canary=not-run` on the pass line (re-run this session). |
| T-27-10 | Repudiation | high | mitigated | `profile.sh:584-600` compares the falsifier's own `differed` to `profile-deviations.ids`'s `rows` in BOTH directions under one token (`profile-deviations-stale`), refusing an absent pin (`:587`) and a phantom record alike. Liveness: `predictions-differ-zero` and `predictions-differ-one` are both in `data/expected/profile-selftests.ids` (`:80-81`), and the refusing direction is registered separately as `profile-variant mutant variant-deviation-unrecorded TOOL-11`. Pin recomputed this session: `rows 0`, `differed=0`. |
| T-27-11 | Denial of service | medium | mitigated | Every new reader stats before opening: probe `pv_read_file`/`pv_count_json` (above); the measured limb's one cmake reader does `IS_DIRECTORY` + `file(SIZE) > 0` before `file(READ)` (`profile.sh:677-700`); the shell's pin/manifest reads are `-e` then `-f` (`:366-370`, `:551-556`, `:587`). The FIFO stand-ins exist and are green: `predictions-measured-fifo`, `canary-not-regular`, and the generator limb's `fifo-base` under `run_bounded 20`. |
| T-27-12 | Tampering | medium | mitigated | `profile.sh:551-583` recomputes `rows` and `live` from `profile-live.ids` with `awk` on every run and compares to `profile-live-count.ids` in both directions (`profile-live-count-stale`). Recomputed this session: 29 / 29, pin `rows 29` / `live 29`. The planted-disagreement stand-in is `live-count-stale` (registered). |
| T-27-13 | Repudiation | high | mitigated | The variant root is written only by 27-01's script from the pinned prediction's `variant_value` (`IvsProfileVariant.cmake:216-284`); 27-02's plan only reads the root, and the probe echoes `argv` verbatim. The step's run path passes `"$pv_canary_vid" "$pv_base"` and never a value (`profile.sh:496-497`). |
| T-27-14 | Repudiation | high | mitigated | 29 committed raw logs (`data/expected/profile-measurement-logs/*.log`) beside 29 rows. **Re-verified this session with a fresh probe, not the recorded one:** for all 29 predictions the log line `field=<f> variant=<vid>` exists, its `observed=` token is byte-equal to the row's `observed`, to the row's `field`, and to the prediction's frozen `observable_expected` — `preds=29 checked=29 bad=0`. Every log also carries `covered=4/4 render=3/3 rows=29` (29/29). |
| T-27-15 | Tampering | high | mitigated | Freeze commit `12918557` is an ancestor of HEAD (`git merge-base --is-ancestor` rc 0) and of the phase base; `git diff --name-only 12918557..HEAD -- data/profiles/predictions/` is empty (no prediction edited since the freeze); all 29 sha256 pins recompute (`pins=29 stale=0`). The measurement commit touches no pinned path (`27-CENSUS.md`, and the recorded verify at `27-03-PLAN.md:407`). |
| T-27-16 | Tampering | high | mitigated | The renderer's own self-check runs before any row and refuses by name (`profile_variant_probe.c:326-374`, `profile-variant-render: <n>/3`), and every committed log carries `render=3/3` (29/29). The classification never had to be made: `27-CENSUS.md:230-233` records **zero spelling and zero integer differences**, so no formatting artefact was recorded as a finding; `differed=0` and `rows 0` agree. |
| T-27-17 | Denial of service | medium | mitigated | Same site as T-27-06 (`:136-138`). The two census roots are 18 and 13 profiles (`27-CENSUS.md:39-41`), i.e. 17 and 12 manifest fields — recomputed from the build-tree manifests this session. |
| T-27-18 | Denial of service | medium | mitigated | Both census roots are removed and the removal is recorded (`27-CENSUS.md:168-172`). Probed this session: `ls -d build/dev/profile-variant/census-*` = 0; `docker ps -a --filter name=ivs-`, `docker images --filter reference='ivs-*'`, `docker volume ls --filter name=ivs-` all return a header only. |
| T-27-19 | Elevation of privilege | high | mitigated | The whole canary and census chain is `EXCLUDE_FROM_ALL` (`profile_variant.cmake:76`, `:107`, `:166`, `:193`) inside `if(IVS_FAULT_CONTROLS)` (`tests/CMakeLists.txt:678-683`), so `cmake --build --preset dev` builds neither root and the release preset has no target at all. Under D-75 the gate runs no variant: the re-run pass line reads `canary=not-run` with `no-generated-variant-table-reread` on the I14 line. |
| T-27-20 | Repudiation | high | mitigated | Six figures spliced from named sources on two printed lines (`profile.sh:1936-1953`). Re-run at this tree: `-- profile-measured measured=29 unmeasured=0 of=48 rows-taken-once-and-pinned no-generated-variant-table-reread canary=not-run` and `-- profile pass … covered=4/4 live=29 measured=29 differed=0 unmeasured=0 canary=not-run`. `measured`/`unmeasured` are able to move (the selftest cases move them and keep `covered` at 4/4). |
| T-27-21 | Tampering | high | mitigated | `TOOL-11` is `Complete` in `.planning/REQUIREMENTS.md:215` with the measured token, in the same commit as the rows (`fec17d06`). The registry's own refusal is `important-gates-unknown-id` (`tools/check/steps/important-gates.sh:291`, `:294`) against the derived accepted set. Recomputed: 17 `profile-variant` rows, all resolving to committed stand-ins in `profile-selftests.ids` (42 rows); `gates=167 lines=476` agrees with `important-gates-count.ids`. |
| T-27-22 | Tampering | medium | mitigated | Four figures, four sources, each named in the step header (`profile.sh:50-70`): `live` from limb (d)'s pin recompute, `measured` from the measurement directory intersected with the falsifier's own `$tmp/measurable.ids`, `differed` from the falsifier's value line, `covered` from the four include macros. No figure is re-derived in the exit block (`profile.sh:599-620` shape-checks, never recomputes). |
| T-27-23 | Repudiation | medium | mitigated | The eleven toy registries carry `toy-variant control toy-control TOOL-11` (recomputed: 11 files) and their counts are compared to their own registry by the important-gates step; `tools/check/controls/important-gates-count-stale/EXPECT` records the defect token `FAIL important-gates-count-stale: lines (printed 60, expected 61)`. The recorded gate at `be5378eb` reads `controls=420/420` with `gates=167 lines=476`. |
| T-27-24 | Denial of service | medium | mitigated | The exit removes the census roots and reads `docker ps -a` / `docker images` / `docker volume ls` / `git status --porcelain` (`27-04-PLAN.md:546-550`). Probed: no `ivs-` container, image or volume; `build/dev/profile-variant/census-*` absent. Residue that IS present is listed under LOW observations below (dirty `.planning/` records, a leftover canary binary under `build/`) — visible, not a silent pass. |
| T-27-25 | Elevation of privilege | high | mitigated | The claims pair is printed **with its condition** on every phase record and plan (`claims=29 provisional=28   # no phase of v0.6.0 can mint: no tag moves, no source is read, no handoff resolves` — 27-01/02/03/04 SUMMARYs and plans). Probed: no tag points at any phase commit (`for c in $(git rev-list f8393a20..HEAD); do git tag --points-at $c; done` is empty; 5 tags in the repo, none moved); `handoffs=9` unmoved; the tier ceiling is `none` (W14′.2). The gate's machine line prints the bare pair — see LOW observation 3. |
| T-27-26 | Repudiation | high | mitigated | The `not-run` state prints `not-asserted` with the reason on the same line and refuses nothing about the canary (`profile.sh:412-466`), a `not-run` row with no `# reason:` is refused by name (`:415-419`), and the exit carries `canary=not-run` spliced from the manifest's declared state, never a literal (`profile.sh:611`, `:1940-1941`). Re-run this tree: `-- profile-variant not-asserted canary=… (not run: measured 4.12 hosted against the 1.94 of room the 5.6 ceiling leaves, with no lever in L1-L6 remaining) covered=4/4`. Two `run`-state cases keep the run path live. |
| T-27-27 | Tampering | medium | mitigated | In the `not-run` state `covered` is read from the four REAL base includes' `*_PROFILE_COUNT` macros against the base root's own glob, with an absent include refused by name (`profile.sh:433-458`); re-run prints `covered=4/4` from that path. The figure can fail: `variant-not-live`'s stand-in plants a probe reporting `covered=3/4` and requires the `profile-variant-covered: 3/4` refusal (registered, green). |
| T-27-28 | Spoofing | high | mitigated | `canary=` is spliced from the manifest's DECLARED state (`profile.sh:611`, shape-checked `run|not-run|none` at `:618`), the I14 line carries `no-generated-variant-table-reread` (`:1940`), and no verify asserts a `live=`/`canary-live=` figure the `not-run` state never produced (the pin's `live=29` is limb (d)'s, explicitly a different question — `profile.sh:544-548`). Re-run prints `canary=not-run` on both lines. |
| T-27-29 | Tampering | medium | mitigated | `covered` is a computed figure, not a constant: it is `pv_covered` from the state-appropriate substrate (`profile.sh:453`, `:510`, `:534`), and the moving-scratch evidence keeps it at 4/4 while `measured` moves to 28 (`27-REVIEW-FIX.md`, the M-1/`measured-field-one-line` case) and the stale-include stand-in reads `3/4`. |
| T-27-SC | Tampering | high | mitigated | No package manager ran and no manifest was added. Probed: `git diff --name-only f8393a20..HEAD` contains no `package.json`, lockfile, `requirements.txt`, `Cargo.*`, `Gemfile` or `go.sum`; the 78 added paths are 29 measurement JSON, 29 logs, 8 phase records, 4 `data/expected` files, 4 toy-tree fixtures, 3 `tests/profile` files and 1 cmake script. The container gate's build is the repo's own toolchain image, not a registry install. |

**18 high, 12 medium, 0 low declared. 30/30 closed. Nothing at `high` is open.**

## Unregistered Flags

None. All four SUMMARYs state `## Threat Flags: None` (27-01-SUMMARY.md:328, 27-02-SUMMARY.md:423,
27-03-SUMMARY.md:322, 27-04-SUMMARY.md:364), and the phase diff adds no surface those registers do not
already name: 58 evidence files, 4 `.ids` pins, 1 cmake script, 3 `tests/profile` files, 4 toy-tree
fixtures and 1 step file. The review's six HIGH/MEDIUM fixes (`27-REVIEW-FIX.md`) all **narrowed** the
surface (validated `OUT` before removal, stat-before-open, one parser, a required `live=` token, a
dead refusal deleted) — no fix opened a new one.

## Rights, digest and owner-identity check (R3 / R14 / D-72)

- `git diff --name-only f8393a20..HEAD -- data/rights/` = 0 rows added, 0 reused; `docs/` untouched.
- No 64-hex token in any committed measurement row, log, pin or the census record. The only 64-hex
  value the phase adds is `27-VERIFICATION.md:30`'s `covered_digest` — a sha256 of this project's own
  covered-file set, not a third-party byte and not an owner-image digest, so R3/D-72 are not engaged.
- No `.ppm`/`.wav`/`.vraw`/`.ivsn`/`.ivst` reference and no absolute host path in the rows, logs or
  the census record (probed with a grep over all 58 evidence files and `27-CENSUS.md`).

## LOW observations (recorded, not counted as open threats)

1. **The worktree is not clean at audit time.** `git status --porcelain` shows three modified
   documentation files (`.planning/ROADMAP.md`, `.planning/STATE.md`, `.planning/state.json`). T-27-24
   requires exactly this to be read as a visible finding rather than a silent pass, which it is here;
   the phase's close owns committing them.
2. **A canary binary is left in the build tree.** `build/dev/tests/ivs_pv_probe_canary` exists from an
   on-demand build. It is inside `build/` (W20 allows the scratch root), it is reachable only by
   explicit `--target`, and the shipped manifest is `not-run` so the step never executes it. Not a
   gate path; recorded so a reader does not read the binary as evidence that the canary ran.
3. **The gate's machine line prints the claims pair bare.** `-- claims pass claims=29 provisional=28
   handoffs=9` and the `gate: PASS … claims=29 provisional=28 …` tail carry no condition, while W14′
   asks a "gate tail" to carry it. The discharge W14′ names is **review**, and every phase record and
   plan carries the condition on the same line; the condition is not implied away, it is one line up
   in the record. Not a minting path — no tag moved, no source was read, no handoff resolved — so this
   is recorded, not counted.
4. **`27-04-SUMMARY.md` and `STATE.md:86` still quote `lines=462`** where the file now reads 476 (the
   review fix added 14 rows under the same gate name). `27-REVIEW-FIX.md:13` and
   `27-VERIFICATION.md:153` carry the recomputed 476 and the pin agrees; the frozen SUMMARY lines are
   append-only by I9/W9. Recorded as record debt, not a security finding.

**30 threats verified, 30 closed, 0 open** (high 0 open, medium 0 open). Findings: **0 high, 0
medium blocking, 4 low observations.** Verdict: **secured** — every declared mitigation is present at
the site its plan names and survives a cheap probe on this tree, and nothing at or above the `high`
blocking threshold is open.

## SECURITY COMPLETE

---

## Appended note (2026-11-30) — the registry figures in T-27-21 and T-27-23

This record's figures are the tree at `2860d7c7` and stay as written. Two of them moved in the
Nyquist remediation (`005a46bd`, `58f81223`, `.planning/phases/27-the-measured-set/27-VALIDATION.md`
§9), so the present-tense "agrees with" in **T-27-21** is restated here rather than edited there:
`profile-selftests.ids` holds **47** rows (not 42) and the registry reads **`gates=167 lines=481`**
(not 476), recomputed from both files. Five of the `profile-variant` rows are the remediation's
(`logs-missing`, `logs-stale`, `live-pin-log-disagree`, `logs-inventory-missing`,
`variant-generator-refusals`), each resolving to a committed stand-in — so T-27-21's property (every
row names a mechanism that exists) holds at the new figure. T-27-23's toy side is unmoved: no toy
registry, no toy count file and no `important-gates-count-stale` EXPECT literal changed, and its
difference stays 1.
