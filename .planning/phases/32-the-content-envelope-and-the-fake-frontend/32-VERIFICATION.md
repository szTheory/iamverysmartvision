---
phase: 32-the-content-envelope-and-the-fake-frontend
verified: 2026-12-01T21:07:05Z
status: passed
score: 21/21 must-haves verified
requirement: FE-02
tree: 9b3715db04e83558a369bf6a1644e4e2b9d01eb1
phase_start_commit: d5e10a8f
gate: "sh tools/gate.sh -> gate: PASS, exit 0, 161 summary tokens, gate-time total=178; dash tools/gate.sh -> gate: PASS, exit 0, byte-identical token line after normalising step-time/gate-time/gate-cpu (0 differing tokens of 161); sh tools/gate-linux.sh -> gate-linux: exit 0, build/gate-linux.log (2026-12-01 15:49, i.e. after the last code fix 347253d1's parent chain), exactly the four allowed host tokens differ (cc=GNU, core-imports=5, archive=sha256, refs-verified=0/4); sh tools/hygiene.sh --tree -> pass hygiene-files=3371 hygiene-selftest=3/3; sh tools/hygiene.sh --history --since e7db698000b88545969e7f509ba2588fd7478534 -> exit 1, eleven hygiene-history-home-path findings, all one shape, all in the eleven commits that carried a scratch path inside this report before 347253d1 removed it from the file (recorded as forward obligation 7; the tree is clean, the history is not, and only a pin append or an owner rewrite can close it)"
covered_files: [".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-01-PLAN.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-01-SUMMARY.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-02-PLAN.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-02-SUMMARY.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-03-PLAN.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-03-SUMMARY.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-REVIEW-FIX.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-REVIEW.md", ".planning/phases/32-the-content-envelope-and-the-fake-frontend/32-VALIDATION.md", "data/expected/important-gates-count.ids", "data/expected/important-gates.ids", "data/expected/libretro-info.ids", "data/expected/libretro-refusals.ids", "data/expected/libretro-state.ids", "data/expected/rights-pinned.ids", "data/expected/tests/runner-process.ids", "docs/libretro.md", "host/libretro/ivs_libretro.c", "host/libretro/ivs_retro_libretro.info", "tests/CMakeLists.txt", "tests/ivs_libretro_probe.c", "tests/ivs_libretro_refusals.c", "tests/runner-process-tap.sh", "tools/check/controls/_good/tree/.planning/REQUIREMENTS.md", "tools/check/controls/_good/tree/.planning/milestones/v0.1.0-REQUIREMENTS.md", "tools/check/controls/_good/tree/data/expected/important-gates-count.ids", "tools/check/controls/_good/tree/data/expected/important-gates.ids", "tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-bad-req-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-bad-req-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-count-stale/EXPECT", "tools/check/controls/important-gates-count-stale/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-req-uncovered-phase7/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-uncovered-gate/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id-phase5/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id-phase6/overlay/data/expected/important-gates.ids", "tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates-count.ids", "tools/check/controls/important-gates-unknown-id/overlay/data/expected/important-gates.ids", "tools/check/controls/rights-naming-ledger-pages/EXPECT", "tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md", "tools/check/libretro-info.sh", "tools/check/libretro-refusals.sh", "tools/check/rights-lib.cmake"]
covered_digest: "v4:sha256:3b9487e2ee2dee46e83f5c9977f97434ecdad2a9d6b3e7d920e4979076b7a1e1"
behavior_unverified: 0
overrides_applied: 0
re_verification:
  previous_status: passed
  previous_score: 21/21
  previous_tree: f47dfce2
  gaps_closed:
    - "CR-01 the refusal matrix's reason= was printed and never compared (ed99e9df)"
    - "CR-02 the expected refusal text was compared as a substring (13e7d38f)"
    - "WR-01 the absent content path named its symptom, not its cause (be6d4fac)"
    - "WR-02 the comparator accepted a zero-interception run (d2b29cb1)"
    - "WR-03 a failing input-drive case could still print a passing token (c5c9fe02)"
    - "WR-04 a restored snapshot left the input cache and event schedule stale (77527051)"
    - "WR-05 the page claimed the timing values were compared to the runner's geometry (f7f20c0a)"
  gaps_remaining: []
  regressions: []
deferred:
  - truth: "the real-RetroArch session — a person loading this module in a real frontend and judging the picture and the sound"
    addressed_in: "Phase 33"
    evidence: "`H30-1` is Phase 33's `handoffs.ids` row with `evidence: none` and a gate-checked precondition (W27, C7); `ROADMAP.md`'s Phase 33 block names it, and Phase 33 is droppable by C8 without moving it into this phase's exit line. This phase lands all three precondition limbs (`libretro-abi exported=25/25`, `libretro-info keys=17/17`, the core/info stem case) so the procedure cannot point at a name the build does not produce"
  - truth: "the eleven unpinned history-hygiene findings this phase's own record commit created"
    addressed_in: "Phase 33 (the close, which owns `tools/release-readiness.sh` and the pin)"
    evidence: "`data/expected/hygiene-history-pinned.ids`'s `scanned-through=e7db6980…` makes the incremental scan's baseline this phase's own start; its header records the disposition (`accepted without a rewrite`, a delegated decision the owner may veto). The close either appends the eleven pairs with that justification or the owner chooses a rewrite (an owner-only hard stop). No code, pin, case or token moves either way"
next_action: "Proceed to Phase 33 (`A14`) with six items carried into its opening: the `H30-1` row and its precondition case; the owner's one cost decision (10.62 measured / 10.64 with this phase's predicted 0.02, of the 5.6 ceiling, levers available 1.25, taken none); the eleven unpinned `hygiene-history-home-path` findings the incremental history scan prints today (pin them with the pin's own justification, or the owner chooses a rewrite); the stale `ROADMAP.md` overview line that still reads `Phase 32 … not started` while the phase block below it is complete; the appended GUARDRAILS note this phase did land, so only its `ROADMAP.md` sibling is owed; and the phase-33 list (the LibFuturo bounded read, the `SRC-` id and rights row, the decision line, `docs/libretro.md`'s single `## Amendments` line, and the close)"
---

# Phase 32: The Content Envelope and the Fake Frontend — Verification Report

**Phase Goal (ROADMAP.md):** the system-directory envelope (EXEC + GROM from the frontend's system
directory, cartridge from the content path), the named refusal matrix with per-case interposition counts,
the full fake frontend, and `docs/libretro.md`.
**Requirement:** FE-02. **Plans:** 3, two waves, atomic shape A13. **Tier ceiling:** none.
**Verified:** 2026-12-01T21:07:05Z at `9b3715db` (phase start `d5e10a8f`).
**Status:** passed — **Re-verification:** Yes — after the phase's code review and its seven fixes.

This report replaces the one measured at `f47dfce2`. That report was accurate for the tree it measured and
then went stale twice over: the phase's code review landed seven fix commits that changed the mechanisms
three of its truths cite, and its own appended section carried a claim (`hygiene --history … new=0`) that
was true when the report was still uncommitted and false the moment the report itself entered history.
Everything below was re-derived in this verification's own process at `9b3715db`. Where a figure could not
be re-derived without a multi-hour run, the report says so and names what it cited instead; no figure is
quoted from a SUMMARY without a command beside it.

## The code review, and the seven defects it found

The phase's gate was green when the review opened, and the review still found **2 Critical and 5 Warning**
defects that no case could see (`32-REVIEW.md`, `d5e10a8f..HEAD`, 19 files). All seven are closed, each in
its own commit with its own near-miss (`32-REVIEW-FIX.md`); nine Info findings were recorded and left as
recorded, none of them a defect. **No pinned count moved**: the fixes changed comparisons, not pins.

| id | severity | what was wrong | commit | the near-miss that proves the fix can fail |
|---|---|---|---|---|
| CR-01 | Critical | the matrix printed `reason=IVS_REASON_<n>` and **nothing read it**, so `wrong-signature` passed on a truncated image and any number passed at all | `ed99e9df` | a run whose `wrong-signature/magic` reports `IVS_REASON_1` → `-- FAIL libretro-refusals-reason: … printed=IVS_REASON_1 resolved=IVS_REASON_TRUNCATED expected=IVS_REASON_MAGIC`, exit 1; judge limbs 4 and 5 |
| CR-02 | Critical | the expected text was compared with `grep -F` (substring), and the `absent` sentence is a strict prefix of the read-error sentence — the one distinction the typed reader exists to make | `13e7d38f` | the accept run's bytes with the absent case echoing the read-error line → `-- FAIL libretro-refusals-text: absent/absent`, exit 1; judge limb 6, vacuity-guarded on the two lines differing |
| WR-01 | Warning | `LR_ABSENT` on the content path still printed the retired `could not be read` sentence | `be6d4fac` | the run now prints `the content path is absent: no such file, a dangling symlink, or an unreachable directory component`; the pin row moved with it, and CR-02's limb still refuses |
| WR-02 | Warning | the comparator **skipped** a limb whose `intercepted` was 0 and still printed `named=6/6 … intercepted=0`, exit 0 — on a standalone artifact the plan's own verify runs | `d2b29cb1` | `--misplant` through the comparator → seven `-- FAIL libretro-refusals-nothing: <case> intercepted=0`, exit 1 (pre-fix: `intercepted=0`, exit 0) |
| WR-03 | Warning | `libretro-input-drive` kept its green token whenever the moved-row limb fired, so a `not ok` case could print a fully green line | `c5c9fe02` | one row appended to `data/expected/input-bits.ids` (temporary, reverted) → `not ok 151` and **no** token line (pre-fix: `not ok 151` followed by `rows=31 moved=31 …`) |
| WR-04 | Warning | `retro_unserialize` left `words`/`sched`/`consumed` belonging to the replaced timeline, so a held button was dropped after a state load | `77527051` | `--mode state` limb 5 → `input=1`; with only the three clears removed and rebuilt → `-- FAIL libretro-state-input: the state load dropped a button the frontend is still holding`, exit 1 |
| WR-05 | Warning | the page said the two timing values are compared to the runner's geometry; `compare_av` reads one key and they are compared to nothing | `f7f20c0a` | `grep -n 'fps\|rate\|sample_rate' runner/report.c` → no row; the page now states what the case does and why there is nothing to compare them to |

Two of the review's suggested fixes were **not applied literally**, and the difference is recorded rather
than smoothed over: CR-02's whole-line equality is applied to the refusal's **sentence** (the channel prefix
and the ` (IVS_REASON_<n>)` suffix removed) because pinning the raw `LOG:` echo would put a reason number in
the pin — the second copy the pin's header refuses; and CR-01's "fifth column" is the fourth **field**,
because the text runs to the end of the row. `93270c30` then corrected the comparator's own header, which
had gone false after those three fixes (no behaviour change; the accept run and the six judge limbs are
unmoved by it).

**What the fixes moved, and what they did not.** Judge limbs **3 → 6** (`# -- libretro-refusals-judge
limbs=6 nothing=1 count=1 text=2 reason=2`); `libretro-state-detail` fields **5 → 6** (`input=<0|1>`); the
refusals pin **4 → 5 columns** with its row count (7), class count (6) and `expected-calls` sum (20) all
unmoved; one pin **cell** (the absent sentence); the comparator's arguments **2 → 3** (a two-argument
invocation is a usage error, exit 2, never a quieter comparison); `--mode state`'s required arguments **2 →
3** (`--input-table`). `tests-expected=5160`, `runner-process.ids=190`, `libretro-cases=11/11`,
`gates=173`, `lines=504`, `rights-pinned=5/5`, `docs=69` are all **unmoved**, and `git diff
4774924c..HEAD -- core/` is empty (R9).

**The gate was re-run at this tree, after the fixes, and is green in all three environments** — the two
local runs are this verification's own (§ Behavioral spot-checks), and the Ubuntu leg is
`build/gate-linux.log` (15:49): `gate: PASS`, `cc=GNU`, and the test figures identical
(`tests-expected=5160 tests-executed=5154 tests-skipped=6 tests-missing=0`).

## Goal Achievement

### Observable Truths (the merged must-have set)

Merged from the ROADMAP's five success criteria and the three plans' `must_haves.truths` (38 plan-level
truths, deduplicated to 21 — a plan truth that restated a success criterion keeps the criterion's wording,
and none was allowed to reduce the roadmap's scope).

| # | Truth | Status | Evidence (the command or file whose output proves it) |
|---|-------|--------|------------------------------------------------------|
| 1 | **The content envelope**: the cartridge is the content path; `exec.bin` and `grom.bin` come from the frontend's `GET_SYSTEM_DIRECTORY`; nothing is embedded | ✓ VERIFIED | `host/libretro/ivs_libretro.c` reads exactly those three paths (`lr_read` sites in `retro_load_game`); the matrix runs with a scratch system dir holding the project's own boot stub and **no** `grom.bin`; `git ls-files \| grep -iE '\.(bin\|rom\|itv\|cfg\|png\|jpg\|wav\|zip)$'` → none; gate `binaries-listed=0`, `prefix-files=11` |
| 2 | **Every absence/refusal is refused by name** (ROADMAP SC1, W25): the reader is a typed outcome, `absent`/`open`/`io` print three distinct strings, and the two strings a case greps are unchanged verbatim | ✓ VERIFIED | `ivs_libretro.c:287-292` the six-value enum; `:979-996` the five distinct sentences, `LR_ABSENT` now naming its cause (`the content path is absent: …`, WR-01) and `LR_IO` its own (`… could not be read after it was opened`), so neither is a prefix of the other; `the content path is not a regular file` still verbatim (`:986`); TAP `# -- libretro-refusals named=6/6 limbs=7 intercepted=20` |
| 3 | **Each fault case prints the calls it actually interposed**, per **planted path**, compared to that case's **own** expectation — and a case that intercepted nothing fails | ✓ VERIFIED | `tests/ivs_libretro_refusals.c` `calls_planted` (per-path, never a run total) + `libretro-refusals-nothing` self-refusal; `tools/check/libretro-refusals.sh` compares each row's `intercepted` to its `expected-calls`, its **reason** (resolved through `api-reasons.ids`, both directions, CR-01) and its **text whole** (`grep -F -x` on the sentence, CR-02), and refuses a zero-count limb rather than skipping it (WR-02); pin column sum `awk '!/^#/ && NF{s+=$3} END{print s}' data/expected/libretro-refusals.ids` → **20**; the stand-in `--misplant` yields exactly one token: TAP `# -- libretro-refusals-judge limbs=6 nothing=1 count=1 text=2 reason=2` |
| 4 | **The matrix is a separate statically-linked binary that includes the adapter, and the adapter gains no hook** (W24): no `#ifdef`, no test macro, three edits and no fourth | ✓ VERIFIED | `tests/CMakeLists.txt:833` `add_executable(ivs_libretro_refusals ivs_libretro_refusals.c $<TARGET_OBJECTS:ivs_host_frame_export>)`; the TU defines function-like `fopen`/`fread`/`fclose`/`stat` then `#include`s the adapter then `#undef`s; `grep -nE '#ifdef\|getenv\|ivs_test' host/libretro/ivs_libretro.c` → one **comment** line only (`:39`); the shipped surface is unmoved: `exported=25/25 extra=0 missing=0`, `allowed=15 outside=0`, `libretro-abi-shape 61/61` |
| 5 | **The fake frontend is the existing dlopen probe extended with `--mode frame\|av\|input\|state`** (default `frame`), still linking no core and including only the declaration — with **one declared** SHA-256 utility TU | ✓ VERIFIED | probe `#include`s only `common/ivs_sha256.h` and `libretro/ivs_libretro.h` (`:75-76`); `tests/CMakeLists.txt:795` compiles `core/src/common/ivs_sha256.c` into the probe and `:798` `target_link_libraries(ivs_libretro_probe PRIVATE ivs_warnings ivs_san ${CMAKE_DL_LIBS})` — no `ivs_core`; the deviation is stated in the probe's header, in the plan's must-haves and prohibitions, and in `32-CONTEXT.md`'s appended boundary resolution; `# -- libretro-frame frames=2 audio=1602 api=1` |
| 6 | **Geometry is compared to the runner's own observation**, with a moved-report negative limb; the two timing values are printed and only required finite and positive | ✓ VERIFIED | TAP `# -- libretro-av base=159x96 runner=159x96 equal=1 fps=59.922743 rate=48000.000000 negative=1`; the case writes a scratch report with `width+1` and requires refusal by exactly `libretro-av` (`tests/runner-process-tap.sh`); `mode_av` prints what the module filled, nothing computed; the page's unmeasured list now says what the case does — printed, required finite and strictly positive, **nothing compares them to a measurement** (WR-05), because `runner/report.c` carries no `fps` or sample-rate row |
| 7 | **All 31 controller bits are driven through the module**, comparing **only** `obs.input.words` (bytes `[4144,4164)`), with a **control row** that must be zero and a second negative limb | ✓ VERIFIED | TAP `# -- libretro-input-drive rows=31 moved=31 bytes=4299 negative=2`; `4137 + 7 = 4144`, `+20 = 4164` recomputed from `data/expected/ivsn-literals.ids` and `data/expected/libretro-state.ids`; the probe prints `control=%u` and refuses `libretro-input-drive-control` when the frame alone moves the row; `rows` is required to equal **both** the table's row count and `input-bits.ids`'s count; the token is printed **only** on `ok=1` (WR-03), which was proved by a temporary 32-row table producing `not ok` and no token |
| 8 | **`--mode state` proves the round-trip, its determinism and the cross-build refusal**, with a liveness clause before any comparison, a **resealed** params-digest refusal, every offset anchored before use, **and a held button surviving a load** | ✓ VERIFIED | TAP `# -- libretro-state roundtrip=1 determinism=1 cross-build=refused` and `# -- libretro-state-detail frames=8 bytes=4299 reason=IVS_REASON_74 unsealed=IVS_REASON_70 liveness=1 input=1`; `ivs_libretro_probe.c` — `S1 != S2 && S1 == S1` **before** restore/serialize, `restore(S1)+8 frames == S2`, `restore(S1)→serialize == S1`, `XOR 0xFF` at 120 then `ivs_sha256_digest` over `[0,4267)`; anchors (length == `total-bytes`, `header-prefix-hex`, bytes `[120,152)` == `params-digest-sha256`, the INPUT frame's `IVSD`/domain 18/version `00 01`/count 4); limb 5 restores twice with a table row held and requires `input=1` (WR-04), with the three-clears-removed build refused by name; the case resolves **both** printed numbers through `data/expected/api-reasons.ids` |
| 9 | **The `.info` is tracked, never installed and never shipped**, and its stem equals the module's `OUTPUT_NAME` | ✓ VERIFIED | `git ls-files host/libretro/ivs_retro_libretro.info` → tracked; `grep -rn ivs_retro_libretro.info` over `host/CMakeLists.txt`, `CMakeLists.txt`, `data/expected/pkg-install-files.ids`, `tools/check/steps/release-assets.sh` → no hit; gate `prefix-files=11`, `binaries-listed=0`, `manifests=11`; the case compares `basename <module>`'s stem to `basename <info>`'s stem |
| 10 | **Seventeen keys with a closed vocabulary in the pin**, the checker reading keys **from the pin only**, and missing/blank/unknown/value/duplicate/version each refused by name, stat before open (W26, W23, W21) | ✓ VERIFIED | `awk '!/^#/ && NF' data/expected/libretro-info.ids \| wc -l` → **17** (11 with an explicit closed set, 6 free text); the only occurrence of a key name in `tools/check/libretro-info.sh` is a comment (`:28`); TAP `# -- libretro-info keys=17/17 unknown=0`; judge `# -- libretro-info-judge limbs=4 missing=1 blank=1 unknown=1 value=1` |
| 11 | **`display_version` is checked against the built artifact's own answer across three readers**, never a hand-typed cell | ✓ VERIFIED | pin row `display_version @version -`; the checker substitutes `@version` from `core/include/ivs/ivs.h`'s `IVS_API_VERSION_*` and compares it to **both** the file's cell and the fourth argument; the fourth argument is the probe's `-- libretro-system-info version=<v>`, which the frame case requires to exist; `host/libretro/ivs_retro_libretro.info` carries `display_version = "0.5.0"` |
| 12 | **One appended `rights-pinned` pair (4 → 5) with its own justification**, and `savestate_features` correctly does not fire | ✓ VERIFIED | `awk '!/^#/ && NF' data/expected/rights-pinned.ids` → 5, the fifth being `savestate host/libretro/ivs_retro_libretro.info`; gate `rights-pinned=5/5` (my run) |
| 13 | **`libretro-cases` is a view of two existing refusals, never a third inventory** — same population both sides, no `getline`, printer excluded by one literal, plus two negative limbs | ✓ VERIFIED | TAP `# -- libretro-cases=11/11 negative=2`; `grep -cE '^runner-process[.]libretro[.]' data/expected/tests/runner-process.ids` → **12**, minus the one printer named by `_self=runner-process.libretro.cases` → **11**; the awk keeps `prev` and never calls `getline`, refuses `libretro-cases-token`/`-missing`/`-extra`, and both negative limbs are built on scratch copies and must fire |
| 14 | **Two `mutant` registry rows under two new gate names; `gates` 171 → 173 and `lines` 502 → 504 recomputed; `FE-02` `Complete` in the same commit**; the eleven toy mirrors and ten toy counts move with them | ✓ VERIFIED | `data/expected/important-gates.ids` carries `libretro-refusals` and `libretro-info`; `awk '!/^#/ && NF {n++; x[$1]=1} END{for(y in x) ng++; print ng, n}'` → **173 504** at start **171 502** (`git show d5e10a8f:…`), equal to `data/expected/important-gates-count.ids`; 11 toy registries carry an `FE-02` row, `_good` recomputes to `gates 60 lines 65`, and `important-gates-count-stale/EXPECT` reads `lines (printed 64, expected 65)` — difference **1** |
| 15 | **`docs/libretro.md` is written complete**: twelve sections in `docs/presenting.md`'s order, **no count literal**, no key-table transcription, no rights token, `H30-1` by id only, an unmeasured list that states what is *not* compared, and an empty `## Amendments` | ✓ VERIFIED | `grep -n '^## ' docs/libretro.md` → 11 headings + the untitled intro; `grep -nE '[0-9]' docs/libretro.md` → only `H30-1` (twice) and `Phase 33`; the `## The metadata file` section names `data/expected/libretro-info.ids` and states it does not transcribe it; `H30-1` appears twice, both "by id" with no procedure; the unmeasured list's timing paragraph was corrected at `f7f20c0a`; the `files` step finds 0 `rights-token` in it (gate green) |
| 16 | **The page is inside the rights naming scan (11 → 12)**, with a dated paragraph that spells no refused token, and a **control overlay + one `EXPECT` line** proving the new scope live; `controls=420` unmoved | ✓ VERIFIED | `sed -n '/set(pages /,/)/p' tools/check/rights-lib.cmake \| grep -o '"[^"]*"' \| wc -l` → **12** (includes `"docs/libretro.md"`); `tools/check/controls/rights-naming-ledger-pages/overlay/docs/libretro.md` plants `toy-image` once and `EXPECT`'s last line is `FAIL rights-token: toy-image docs/libretro.md`; my gate run prints `controls=420/420` and `rights-pinned=5/5` with no `rights-token` finding |
| 17 | **The phase's two record corrections are appends, never edits** | ✓ VERIFIED | `grep -qF '5126 → **5140**' .planning/ROADMAP.md` → the Phase 31 block keeps its words; the dated note under it carries `5144`, the arithmetic (`2572 × 2`) and the recompute command; Phase 32's block carries its three plans, outcomes and the two `review` rows with their pointers. The `GUARDRAILS-v0.7` A13 reconciliation note `32-CONTEXT.md` promised **was** appended at `91728a18` (`:188-205`) |
| 18 | **ROADMAP SC5 — the harness is independent of the adapter's author** — discharged by expectations that predate the harness, and the residual stated rather than absorbed | ✓ VERIFIED | the oracles read are `data/expected/ivsn-literals.ids` (hand-derived before any serializer), `api-reasons.ids` (82 rows, append-only), `input-bits.ids`, the runner's own `video.geometry` for the same profile, and `data/golden/*`; the judging binary includes only the declaration, and the declaration is itself pinned by `libretro-abi-shape 61/61`. The residual is stated in the plans, in `docs/libretro.md` and in this report's tier sentences: agreement between two project artifacts is `deterministic-repeatability`, **not** an independent oracle |
| 19 | **The exit line's four tokens print as written**, and every figure in them is recomputable from a committed file | ✓ VERIFIED | see the token table below; all four lines are present in `build/gate/dev/runner-process.txt` and reproduced by my own gate run |
| 20 | **I15's invariants are unmoved and each declared delta is recomputed from its own file** | ✓ VERIFIED | see the invariant table below |
| 21 | **The tier ceiling holds**: every artifact is evidence tier `none`, and `claims=29 provisional=28` is printed with its condition on the same line (W14′) | ✓ VERIFIED | `git log --oneline d5e10a8f..HEAD -- data/claims.json data/golden data/expected/claims.ids` → empty; `node -e` over `data/claims.json` → 29 rows, 28 `standing: provisional` + 1 `established`; the gate's summary carries `claims=29 provisional=28`; the three SUMMARYs print them with `# no phase of v0.7.0 can mint: …` on the same line; the four sentences are restated in order below |

**Score: 21/21 truths verified** (0 present-behaviour-unverified, 0 overrides). Truth 8's state transition
(`a held button survives a load`) is the one behaviour-dependent truth in the set, and it carries a
**behavioural** test — `input=1` on a real restore — whose near-miss was produced by removing only the
three clears from the same tree.

### The exit line, token by token

`ROADMAP.md`'s Phase 32 exit line, as printed by the boundary's own TAP files
(`build/gate/dev/runner-process.txt`, identical on the `release` preset):

| Token (as the ROADMAP spells it) | As printed | Recomputed from | Status |
|---|---|---|---|
| `libretro-refusals named=6/6 intercepted=<n>` | `# -- libretro-refusals named=6/6 limbs=7 intercepted=20` | `named=6/6`: `awk '!/^#/ && NF{print $1}' data/expected/libretro-refusals.ids \| sort -u \| wc -l` → **6**; `limbs=7`: the pin's data-row count → **7**; `intercepted=20`: the comparator's sum of the **run's** per-case `intercepted` values, each compared to that row's `expected-calls` (whose own column sums to **20**) | ✓ |
| `libretro-cases=<n>/<n>` | `# -- libretro-cases=11/11 negative=2` | `grep -cE '^runner-process[.]libretro[.]' data/expected/tests/runner-process.ids` → 12, minus the printer named by one literal → **11**; the numerator is the results file's own `ok`-followed-by-token count | ✓ |
| `libretro-info keys=<n>/<n> unknown=0` | `# -- libretro-info keys=17/17 unknown=0` | `awk '!/^#/ && NF' data/expected/libretro-info.ids \| wc -l` → **17**; `unknown=0` is printed **only** on the pass path (any unknown key calls `fail()` first), and that refusal is proved live by `libretro-info-judge … unknown=1` | ✓ |
| `libretro-state roundtrip=1 determinism=1 cross-build=refused` | `# -- libretro-state roundtrip=1 determinism=1 cross-build=refused` | the probe's `mode_state` returns 0 only after `S1 != S2 && S1 == S1`, `restore(S1)+8 == S2`, `restore(S1)→serialize == S1`, the held-button limb (`input=1`), and `unsealed == 70` / `sealed == 74` resolved through `api-reasons.ids`; the detail line prints all six fields | ✓ |

Three supporting lines the phase added so the view cannot read short: `# -- libretro-refusal-fifo ms=0`,
`# -- libretro-input-bindings rows=31 probes=39 ok=39`, and `# -- libretro-refusals-judge limbs=6
nothing=1 count=1 text=2 reason=2` (the six-limb judge, two of whose limbs exist only because of CR-01 and
CR-02).

### The invariants, and the declared deltas

Every figure below is read from the file that holds it, at this tree, and appears on my own gate run's
summary line.

| Figure | File that holds it | Phase start `d5e10a8f` | Now | Verdict |
|---|---|---|---|---|
| `steps` | `data/expected/gate-steps/*.ids` | 38 | **38** | unmoved (I15) |
| `faults` | `data/expected/faults/*.ids` | 238 | **238** | unmoved |
| `goldens` | `data/golden/` | 29 | **29** | unmoved |
| `controls` | `tools/check/controls/` minus `_good` | 420 | **420** | unmoved (a limb, not an id) |
| `prefix-files` | `data/expected/pkg-install-files.ids` | 11 | **11** | unmoved (I16) |
| `binaries-listed` | `files` step | 0 | **0** | unmoved (I16) |
| `handoffs` | `data/expected/handoffs.ids` | 9 | **9** | unmoved (the 9 → 10 move is Phase 33's) |
| `claims` / `provisional` | `data/claims.json` | 29 / 28 | **29 / 28** | unmoved (W14′/R12) |
| `tests-expected` | `data/expected/tests/*.ids` × 2 presets | 2572 × 2 = **5144** | 2580 × 2 = **5160** | **+16** = 8 new ids × 2, recomputed (`refusal-matrix`, `judge.libretro-refusal-matrix`, `av-info`, `input-drive`, `state`, `info`, `judge.libretro-info`, `cases`); `runner-process.ids` 182 → **190**; the review's fixes moved **none** of them |
| `gates` | `data/expected/important-gates.ids` | 171 | **173** | **+2**, recomputed (`libretro-refusals`, `libretro-info`) |
| `lines` | the same registry | 502 | **504** | **+2**, recomputed |
| `docs` | `tools/check/steps/text.sh`'s own scan | 68 | **69** | **+1** (`docs/libretro.md`) |
| `rights-pinned` | `data/expected/rights-pinned.ids` | 4 | **5** | **+1** (`savestate`) |
| `keys` | `data/expected/libretro-info.ids` | absent | **17** | new pin |
| `tracked` | `git ls-tree -r --name-only HEAD` | 3356 | **3371** | **+15** added, 0 deleted (`git diff --diff-filter=A --name-only d5e10a8f..HEAD \| wc -l` → 15): three SUMMARYs, the review's two records, this report, five new pin/implementation files (`libretro-info.ids`, `libretro-refusals.ids`, `libretro-state.ids`, `docs/libretro.md`, `ivs_retro_libretro.info`), one new test source, the control overlay, and the two new checkers |

Also unmoved and printed: `rights=22 rights-cleared=2`, `manifests=11`, `hygiene-files=3371
hygiene-selftest=3/3`, `core-imports=7` (local), `libretro-abi exported=25/25`, `libretro-imports
allowed=15 outside=0`, `libretro-abi-shape 61/61`, `libretro-input mapped=31/31 unmapped=0`.

### Prohibitions (the must-NOT block)

| # | Prohibition | Status | Evidence |
|---|---|---|---|
| P1 | **R17** — no vendored `libretro.h`, no copied constant table, no `docs/formats/` page for the `.info` | ✓ HELD | `git ls-files \| grep -iE '(^\|/)libretro\.h$'` → none; `ls host/libretro` → the adapter, its project-authored declaration and the `.info` only; `ls docs/formats` → `ivsc-v1.md`, `ivsl-v1.md`, `ivsn-v1.md`; the probe's SHA-256 is the tree's own TU, not a hand-written table |
| P2 | **R17** — no embedded EXEC/GROM/cartridge/palette, no real-RetroArch lane, no screenshot comparison, no second frontend adapter | ✓ HELD | no tracked binary of any content or image extension; the matrix plants every fixture in memory/scratch and the system dir holds the project's own boot stub; the phase diff contains no `docs/formats/`, no lane, no second adapter |
| P3 | **R17/R12** — no claim minted by an adapter passing its own harness | ✓ HELD | `data/claims.json`, `data/golden/`, `data/expected/claims.ids` untouched since `d5e10a8f`; gate `claims=29 provisional=28`, `tags=10` |
| P4 | **R18** — no owner image, EXEC, GROM or commercial cartridge in a tracked path or a case | ✓ HELD | the two new test sources reference only the project's own `exec.bin` boot stub (copied into a scratch dir) and `lamp-tone.ivsc`; `data/rights/{exec-image,grom-image}.json` remain `owner-local-only` and unchanged; the phase diff adds no fixture, no scenario and no manifest |
| P5 | **I15** — no new gate step, fault, golden or control | ✓ HELD | `steps=38`, `faults=238`, `goldens=29`, `controls=420` unmoved in my gate run; the only `tools/check/controls` changes are modified toy mirrors and one overlay file inside an existing control |
| P6 | **I16** — the module and the `.info` are non-members | ✓ HELD | no install rule, no `pkg-install-files.ids` row, no release asset, `prefix-files=11`, `binaries-listed=0` |
| P7 | **No `#ifdef`, hook, function pointer, linker wrap or test macro inside the adapter**; no second SHA-256 | ✓ HELD | the adapter's diff is three regions plus a header note; `grep -nE '#ifdef\|getenv\|ivs_test'` over it → one comment; `grep -rn sha256 tests/*.c` → the one `common/ivs_sha256.h` include |
| P8 | **No edit of a frozen oracle or of another phase's contract** | ✓ HELD | the phase diff touches neither `data/expected/ivsn-literals.ids`, `api-reasons.ids`, `input-bits.ids`, `libretro-input.ids`, `libretro-abi-shape.ids` nor `data/rights/*`; `libretro-state.ids` is a **new** small file rather than an appended key in the frozen oracle. `libretro-refusals.ids` gained a **column** and one sentence at `ed99e9df`/`be6d4fac` — this phase's own pin, with the change recorded in its appended dated note |
| P9 | **No unreachable expectation** (reasons 2 and 22 are unreachable through this adapter) | ✓ HELD | no row of `libretro-refusals.ids` names them; the pin's header records why, and the oversized limb expects the adapter's own string |
| P10 | **No scratch path, home path or absolute user path in any record, comment or commit message; no relative `HEAD~N` range in a verify** (W28, R6) | ✓ HELD in the tree, **⚠️ not in history** | `sh tools/hygiene.sh --tree` → pass (`hygiene-files=3371`); `grep -nE '/Users/\|/home/\|/tmp/\|~/'` over the three PLANs, three SUMMARYs, the review records and this report → no hit; `git log --format='%s%n%b'` over the phase's commits → no hit. **The history is a different matter:** eleven commits carry a temp-directory path inside the pre-`347253d1` text of this report — see finding F1 below and forward obligation 7 |
| P11 | **No `TODO`/`FIXME`/`TBD`/`XXX`/`HACK`/`PLACEHOLDER` in any phase-modified file** | ✓ HELD | scanned `ivs_libretro.c`, `ivs_libretro_refusals.c`, `ivs_libretro_probe.c`, `libretro-info.sh`, `libretro-refusals.sh`, `docs/libretro.md`, the `.info`, `runner-process-tap.sh` → no hit (the two `XXXXXX` hits are `mktemp` templates) |

### Findings that do not change the verdict

| # | Finding | Severity | Why it is not a gap |
|---|---|---|---|
| F1 | **Eleven commits carry a scratch path in history.** `sh tools/hygiene.sh --history --since e7db698000b88545969e7f509ba2588fd7478534` exits **1** with eleven `hygiene-history-home-path` findings: `91728a18`, `4774924c`, `13e7d38f`, `ed99e9df`, `be6d4fac`, `d2b29cb1`, `c5c9fe02`, `77527051`, `f7f20c0a`, `93270c30`, `4c2ed939`. Each names a commit whose tree carries a temp-directory path inside `32-VERIFICATION.md`; its last component is `ivs-32-01-fixcheck` (quoted alone — spelling the directory prefix here would re-introduce the very finding). `347253d1` removed it from the **file**, so HEAD's tree is clean, but a commit's tree is history and no edit can reach it. The path was introduced at `91728a18`, when this report first entered git | ⚠️ Warning — publication hygiene, **not** a phase gap | it blocks no deliverable, no truth and no gate step; the pin's own header defines the disposition (`accepted without a rewrite`, a delegated decision the owner may veto) and `scanned-through=e7db6980…` makes this phase's start the incremental baseline. It is **owed to Phase 33's close** (forward obligation 7), which owns `tools/release-readiness.sh`. Note that the previous report's claim that this scan read `new=0` was true only while the report was still uncommitted |
| F2 | `ROADMAP.md`'s v0.7.0 overview line still reads `- [ ] Phase 32: … — FE-02 — not started` while the phase block below it records all three plans complete and this report records 21/21 | ℹ️ Info — record defect | not this phase's file (the phase's own block and `STATE.md` are correct); a one-line correction at the close. Listed as forward obligation 6 |
| F3 | `docs/libretro.md` satisfies the claim tripwire **vacuously** — the page carries no tripwire word at all | ℹ️ Info | the mechanism is live for any `docs/*.md` page (controls `text-untagged-claim-word`, `text-untagged-look-listen`, `text-untagged-playable` all plant the word in `docs/x.md` and are refused), so this is a stronger outcome than a page full of `[nc]`, not a weaker one |
| F4 | `data/expected/libretro-info.ids`: 11 of the 17 keys carry an explicit closed vocabulary; the other 6 (`display_name`, `authors`, `corename`, `manufacturer`, `systemname`, `display_version`) are free text (`-`) | ℹ️ Info — narrowing stated | each of the six is still pinned to exactly one value, so a wrong value is `libretro-info-value`; what the `-` gives up is the *word-class* refusal on those six (W26's compatibility-word limb is enforced by the vocabulary on the eleven) |
| F5 | The nine Info findings of the review (`IN-01`…`IN-09`) are recorded and **not** taken | ℹ️ Info — recorded | `IN-03`'s fix would move the `libretro-cases` requirement token, `IN-04`'s two unnamed refusals would need their own stand-in (I7), and `IN-05` is a scope decision for the owner; the remaining six the review itself says are not defects. `32-REVIEW-FIX.md` records each disposition |

## What is genuinely unmeasured

Named as a list, with the evidence that does **not** exist. None of these is a gap: each is refused as a
claim, recorded on the page, or handed off.

1. **No real frontend has ever loaded this module.** There is no evidence that RetroArch — or any
   frontend's parser — accepts the module or the `.info`. What does not exist: a frontend process, a GUI
   run, a screenshot, a log from a parser. This is `H30-1`'s handoff row (Phase 33, W27), not a phase exit
   criterion.
2. **The seventeen key spellings are `[ASSUMED]`** against `SRC-libretro-api-docs`. What does not exist: a
   read of the source page by the executing session, or any observation of a parser accepting a spelling.
   The pin records the assumption where it can be read, and the artifact is a non-member, so a wrong
   spelling is a recorded defect rather than a shipped one.
3. **No picture and no sound judgement.** What does not exist: any frame or tone judged by a person or a
   reference; R17 refuses a screenshot comparison as an exit, and the harness compares only digests and
   geometry the core already produces.
4. **The two timing values have no second reader.** `fps=59.922743` and `rate=48000.000000` are printed by
   the module and required finite and strictly positive; nothing in this tree corroborates either
   independently, and the page's unmeasured list now says exactly that (WR-05).
5. **The refusal counts are a re-derivation, not an oracle.** The per-path `expected-calls` are derived
   from the adapter's own control flow, and the adapter and its pin share an author. What the matrix does
   prove is that each case actually interposed calls on its own planted path (a zero fails) and that the
   reason each case reports resolves to the name the pin claims; what it cannot prove is that the numbers
   are *right* about the machine.
6. **No owner content, no firmware, no hardware.** `D-11` `not-performed` and `D-10` `not-performed`
   stand: the harness uses the project's own boot stub and `lamp-tone.ivsc`, and no EXEC/GROM/cartridge
   byte is read from the repository or from an owner path.
7. **No compatibility result of any kind.** `claims=29 provisional=28` is unmoved; the phase mints nothing.

## What is owed forward

| # | Item | Owner | State at this tree |
|---|---|---|---|
| 1 | **`H30-1`** — the real-RetroArch session as a `handoffs.ids` row with `evidence: none`, plus its **gate-checked precondition** (W27, C7: the export set equals the ids, the `.info` parses, the core/info stems agree) | Phase 33 (`A14`); droppable by **C8** | the row does not exist yet (`handoffs=9`); **all three precondition limbs already pass** (`exported=25/25 extra=0 missing=0`, `keys=17/17 unknown=0`, the stem case), so the procedure cannot point at a name the build does not produce |
| 2 | **The container gate (W16)** | run | **run and green after the fixes**: `build/gate-linux.log` (2026-12-01 15:49), `gate: PASS`, `cc=GNU`, `core-imports=5`, `archive=sha256`, `refs-verified=0/4` — exactly the four allowed host tokens, and every other token identical to my local run (`tests-expected=5160 tests-executed=5154 tests-skipped=6 tests-missing=0`). W16 earned its keep earlier in the phase: the Ubuntu leg's gcc `-Werror=format-truncation` refused the probe's `snprintf("%s")` into a 64-byte key, and `f47dfce2` replaced it with a named refusal plus a `memcpy` of the measured length |
| 3 | **The hygiene boundary (W28), tree half** | run | **run and green**: `sh tools/hygiene.sh --tree` → `-- hygiene pass mode=tree hygiene-files=3371 hygiene-selftest=3/3`. The gate's own `hygiene` step prints the same figures, and its `hygiene-history` step (a throwaway one-commit repo) prints `history-commits=1` |
| 4 | **The cost checkpoint** — the one reprice-or-record-as-over decision the owner owes | owner, at the milestone close | phase measured **1.81** (32-01) + **0.25** (32-02) + **0.02 predicted** (32-03, which adds no child process) against a frozen **1.19**; the milestone's recorded standing position is **8.56 of 5.6** (Phase 30 4.62 + Phase 31 3.94), so this phase takes it to **10.62 measured / 10.64 with the predicted term = 189.6 % / 190.0 %**, room **−5.02 / −5.04**; levers available **1.25**, **taken none** (L2 is unavailable for *correctness* — it would print `intercepted=0`); Phase 33 adds 0.08. The ceiling is a standing constant (D-58) and re-pricing it is an owner-level act |
| 5 | **Record upkeep this phase did and did not do** | the boundary / Phase 33 | **done at this tree:** `.planning/STATE.md` records Phase 32 complete, verified 21/21 and closed (`4774924c`); `32-VALIDATION.md` is `status: validated`, `nyquist_compliant: true`, `wave_0_complete: true`; the `GUARDRAILS-v0.7` A13 reconciliation note `32-CONTEXT.md` promised **was** appended (`91728a18`, `:188-205`); the stray detached worktree is gone (`git worktree list` → one worktree, this one). **still owed:** F2's `ROADMAP.md` overview line (forward obligation 6) |
| 6 | **`ROADMAP.md`'s overview line for Phase 32** still reads `not started` while its own block is complete | the close (or any boundary commit) | a one-line correction of the checkbox and status words; the phase block below it already carries the three plans' outcomes, so no evidence is missing — only the index line is stale |
| 7 | **The eleven unpinned history findings (F1)** | Phase 33's close, via `tools/release-readiness.sh` and the pin | `history-scan=incremental baseline=e7db698000 scanned=86 new=11` would print today. The disposition is the pin's own: append eleven `<token> <short-sha>` pairs with the pin's standing justification (a delegated decision, owner veto available), or the owner chooses a history rewrite — an owner-only hard stop, and one that would not purge pull-request refs. **No code, pin, case or token moves either way**, which is why this is a record decision and not a plan |
| 8 | Phase 33's own list — the LibFuturo bounded read, the `SRC-` id and rights row, the decision line, `docs/libretro.md`'s single `## Amendments` line, and the close | Phase 33 | not started; the page's `## Amendments` section is empty and says Phase 33 may append at most one line |

## The four evidence-tier sentences, in `v0.7.0-scoping-frontends.md` §4.5's order

1. **Every artifact of this milestone is evidence tier `none`.** A pin, a harness case and a parse are
   statements about this tree, not about the machine (`GUARDRAILS-v0.6` §3's ceiling, carried; this
   milestone's `GUARDRAILS-v0.7` §3 repeats it for the adapter, the `.info`, `docs/libretro.md` and the
   history pin).
2. **An adapter passing its own harness is not a compatibility claim.** The harness is written by the same
   project as the adapter; agreement between them is `deterministic-repeatability` at best, and
   "shared-core agreement is not an independent oracle" (`AGENTS.md`).
3. **`installed-host-behavior` is unreachable**, because nothing is installed (`D-35`/`D-49`) — a
   build-tree module's behaviour is not an installed host's.
4. **`playable-guest-progress` and `measured-hardware` are unreachable**, because no owner content runs
   (`D-11` `not-performed`) and no hardware is measured (`D-10` `not-performed`).

`claims=29 provisional=28` therefore stays unmoved, printed with its condition on the same line (W14′):
`claims=29 provisional=28   # no phase of v0.7.0 can mint: no tag moves, no source is read into a tier, no
handoff resolves`.

## Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|---|---|---|---|---|
| FE-02 | 32-01, 32-02, 32-03 | the content envelope is the cartridge with EXEC/GROM from the frontend's system directory and nothing embedded; every absence refused **by name** with each fault case printing the calls it actually interposed; a fake frontend drives the real adapter end to end (callbacks, geometry, the 31-bit input matrix, the savestate round-trip and its determinism, every refusal); `docs/libretro.md` documents the controls, the content story and what is unmeasured | ✓ SATISFIED | `libretro-refusals named=6/6 intercepted=20`, `libretro-cases=11/11 negative=2`, `libretro-info keys=17/17 unknown=0`, `libretro-state roundtrip=1 determinism=1 cross-build=refused` — the four `# --` tokens of the gate's own TAP file, every figure recomputed above; plus `gates=173 lines=504`, `rights-pinned=5/5`, `docs=69`, and the page's twelve sections |

**Orphaned requirements:** none. `REQUIREMENTS.md`'s traceability table maps exactly one requirement to
Phase 32 (`FE-02`), and all three plans declare `requirements: [FE-02]`.

**The two boundary corrections a reader must carry, both recorded rather than implied.**

- **ROADMAP success criterion (2)** ("the 31 controller bits are mapped or declared `unmapped: <reason>`,
  I17") was landed by **Phase 31** under `A12`, not here: `GUARDRAILS-v0.7` §1.4's appended note under the
  `A13` row moves the table and its `mapped+unmapped=31` case out of this phase's commit, because Phase
  31's exit line prints `libretro-input mapped=31/31 unmapped=0` while Phase 32's prints no
  `libretro-input` token at all. What this phase adds is the **drive**: `libretro-input-drive rows=31
  moved=31` requires every one of the 31 rows to move `obs.input.words` through the module, and a row the
  callback cannot answer fails by name.
- **FE-02's own text names `docs/libretro.md`**, which is 32-03's, a sibling in the same wave as 32-02.
  The phase's exit line is the boundary that judges both, so `REQUIREMENTS.md`'s `Complete` (landed with
  the registry rows at `59da8ff4`) claims the tokens this phase prints and not a page 32-02 did not
  write; the page did land (`docs=69`, in the naming scan), so no further appended note is owed.

## Artifacts, wiring and data flow

| Artifact | Exists | Substantive | Wired | Data flows | Status |
|---|---|---|---|---|---|
| `host/libretro/ivs_libretro.c` (typed reader, three named load refusals, a reason-printing unserialize refusal, a post-restore input reset) | ✓ | ✓ six named outcomes, five distinct sentences, no debt marker | ✓ the `MODULE`'s only source; every arm reached by the matrix and the probe | ✓ reasons resolved from the core's report | ✓ VERIFIED |
| `tests/ivs_libretro_refusals.c` | ✓ | ✓ one include, four function-like macros, seven limbs, per-path counting, `--misplant` | ✓ `add_executable` + the fifteenth `runner-process` argument; its output is read by the one comparator | ✓ real adapter bytes, real planted fixtures | ✓ VERIFIED |
| `tools/check/libretro-refusals.sh` | ✓ | ✓ three arguments, both columns compared per row, the reason resolved through `api-reasons.ids` in both directions, the text compared whole, a zero-count limb refused, four named refusals | ✓ called by the accept limb, the six stand-ins and the plan's verify | ✓ pin + run + reason table | ✓ VERIFIED |
| `tests/ivs_libretro_probe.c` (four modes) | ✓ | ✓ modes compute their own verdicts; anchors every offset before use; `--mode state` requires `--input-table` | ✓ driven as `$<TARGET_FILE:…>` arguments | ✓ module's own answers (geometry, snapshot bytes, input words) | ✓ VERIFIED |
| `host/libretro/ivs_retro_libretro.info` | ✓ | ✓ 17 keys, every value double-quoted, `supports_no_game = "false"` (C9) | ✓ read by the checker; never installed or shipped | ✓ 11 keys with an explicit closed set + 6 pinned to one value; the version cell is build-derived | ✓ VERIFIED |
| `data/expected/libretro-info.ids` | ✓ | ✓ 17 rows, `@version` the one metavariable | ✓ the only place a key name enters | ✓ three readers | ✓ VERIFIED |
| `tools/check/libretro-info.sh` | ✓ | ✓ no key name in code, stat before open, blanks by the row's own separator runs | ✓ one child per preset, called by the case and the four-limb judge | ✓ pin → file → artifact | ✓ VERIFIED |
| `data/expected/libretro-refusals.ids` / `libretro-state.ids` | ✓ | ✓ 7 rows / 6 rows, five columns / two columns, each derived and explained | ✓ read by the comparator / the probe | ✓ run → pin; pin → probe | ✓ VERIFIED |
| `docs/libretro.md` | ✓ | ✓ 12 sections, no count literal, no transcription, no rights token, unmeasured list | ✓ inside the naming scan and the claim tripwire; nothing reads it as authority | ✓ names the files it points at | ✓ VERIFIED |
| `tools/check/rights-lib.cmake` + the control overlay | ✓ | ✓ page set 12, dated paragraph quoting no token | ✓ the control's own run is the proof; `controls=420/420` | ✓ overlay page → `FAIL rights-token` | ✓ VERIFIED |

**Key links.** `libretro-refusals.ids → libretro-refusals.sh → the case` is one code path (the accept limb,
the six stand-ins and the plan's verify all run the same program) ✓. `ivs_libretro_refusals.c →
ivs_libretro.c` is a compile-time include, so the shipped `MODULE` is byte-identical (its export/import/shape
pins are unmoved in the same run) ✓. `libretro-state.ids → the probe` is anchored against `ivsn-literals.ids`
before any offset is used ✓. `the probe → the runner's own report` is two programs, no new pin ✓.
`libretro-info.ids → libretro-info.sh` never spells a key ✓. `core/include/ivs/ivs.h → the .info` is three
readers ✓. `rights-pinned.ids → the .info` has a stale check ✓. `runner-process.ids → the cases view` is
same-population both directions ✓.

## Behavioral spot-checks (run in this verification's own process)

| Behavior | Command | Result | Status |
|---|---|---|---|
| the whole gate, `sh` | `sh tools/gate.sh` | `gate: PASS steps=38/38 controls=420/420 faults=238/238 goldens=29 gates=173 lines=504 tests-expected=5160 tests-executed=5154 tests-skipped=6 tests-missing=0 docs=69 rights-pinned=5/5 prefix-files=11 binaries-listed=0 claims=29 provisional=28 handoffs=9`, exit 0, `gate-time total=178` | ✓ PASS |
| the whole gate, `dash`, and the two shells' identity | `dash tools/gate.sh`, then a token-by-token `diff` of both summary lines after normalising `step-time`/`gate-time`/`gate-cpu` | `gate: PASS`, exit 0, **0 differing tokens** (161 tokens each side) | ✓ PASS |
| the Ubuntu container leg | `build/gate-linux.log` (15:49) vs my local summary line, same normalisation | `gate: PASS`, exit 0; **exactly four** tokens differ (`cc`, `core-imports`, `archive`, `refs-verified`); test figures identical | ✓ PASS (cited, not re-run: ~12 min of container) |
| the tree hygiene | `sh tools/hygiene.sh --tree` | `-- hygiene pass mode=tree hygiene-files=3371 hygiene-selftest=3/3` | ✓ PASS |
| the history boundary (W28) | `sh tools/hygiene.sh --history --since e7db698000…` | exit 1; eleven `hygiene-history-home-path` findings, one shape, the eleven commits F1 names | ✗ FAIL — recorded as F1, owed to the close |
| the four exit tokens exist and print as written | `grep -E '^# -- libretro' build/gate/dev/runner-process.txt` | 16 token lines, including all four the ROADMAP spells and the six-limb judge line | ✓ PASS |
| every new case ran `ok` | `grep -cE '^ok [0-9]+ runner-process[.]libretro[.]'` / `grep -c '^not ok'` | 12 libretro ids all `ok`, 5 `judge.libretro*` ids all `ok`, 190 `ok` lines, **0** `not ok` | ✓ PASS |
| the figures behind the tokens | the per-file recomputations in the token and invariant tables | every one reproduced | ✓ PASS |

**Probe execution:** SKIPPED — this phase ships no `scripts/*/tests/probe-*.sh` and its plans declare none;
the runnable evidence is the gate's own suite, run above.

## Anti-patterns found

| File | Line | Pattern | Severity | Impact |
|---|---|---|---|---|
| — | — | `TBD`/`FIXME`/`XXX`/`TODO`/`HACK`/`PLACEHOLDER` in any phase-modified file | none found | P11's scan |
| — | — | stub shapes (`return null`, hardcoded empty props, `=> {}`, "not yet implemented") | none found | no UI in this phase; every delivered value traces to the module or the core (see the data-flow column) |
| eleven commits (`91728a18`…`4c2ed939`) | — | a temp-directory scratch path inside this report's earlier text | ⚠️ Warning | F1: history only; the tree is clean; owed to the close |

## Gaps Summary

No gaps. All five ROADMAP success criteria, all 21 merged must-have truths and all eleven prohibitions
resolve to VERIFIED or HELD at `9b3715db`, each with a command or a committed file behind it, and the
figures the phase's exit line prints were re-derived from the files that hold them rather than quoted.

What changed since the report measured at `f47dfce2` is not a deliverable but the **strength of three
mechanisms**: the refusal comparator now reads the reason it prints (CR-01) and compares the sentence whole
(CR-02); the input drive cannot print a green token on a red case (WR-03); and a restored snapshot re-reads
the controller (WR-04), which is the one behaviour-dependent truth in the set and now carries a behavioural
test with a proven near-miss. Two of the seven fixes (WR-01, WR-05) corrected claims the tree could not
support — a refusal naming its symptom and a page claiming a comparison that did not exist — which is the
class of defect a gate cannot catch and a review can.

Two things a reader must not take from this report. First, **the phase did not land inside its price**:
its measured cost is 2.06 hosted cpu-s (1.81 + 0.25) plus a predicted 0.02, against a frozen 1.19, which
takes the milestone to 10.62 of a 5.6 ceiling (189.6 %, room −5.02). That is a recorded overrun and the
owner's one decision at the close — it is not a verification gap, and it is not a pass either. Second,
**21/21 certifies the must-have set as planned**: the harness proves the adapter refuses by name, counts
what it interposed, drives every bit, round-trips the snapshot and parses its metadata file — and it
proves nothing about whether a real frontend, a real cartridge or the machine itself behaves as this tree
assumes. That is what tier `none` means, and it is the whole of what this phase claims.

One thing is genuinely owed rather than done: **F1's eleven history findings**. They exist because this
report's own earlier text carried a scratch path into eleven commits; the file was corrected (`347253d1`)
and the tree is clean, but a commit's tree cannot be edited. The disposition is the pin's own and the owner
of it is Phase 33's close. This report states the figure (`new=11`) rather than repeating the previous
report's `new=0`, which was measured before the report was committed and was never true afterwards.

---

_Verified: 2026-12-01T21:07:05Z at `9b3715db`_
_Verifier: Claude (gsd-verifier)_
