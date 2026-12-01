# Requirements: iamverysmartvision

**Milestone:** v0.7.0 Playable through Frontends
**Defined:** 2026-11-30
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.
**Scope record:** `.planning/MILESTONE-CONTEXT.md`. **Guardrails:** `.planning/ops/GUARDRAILS-v0.7.md`. **Scoping:** `.planning/research/v0.7.0-scoping-frontends.md`.

The v0.6.0 set (5 requirements: 4 Complete, `TOOL-14` Deferred) is archived in
`.planning/milestones/v0.6.0-REQUIREMENTS.md`; v0.5.0 (4 Complete), v0.4.0 (5 Complete), v0.3.0 (9
Complete), v0.2.0 (8 Complete, 2 Deferred) and v0.1.0 (50 Complete) in their own archives. Numbering
continues from them per category; the frontend category starts at `FE-01`.
**`TOOL-14` was restored by D-76 and is `Complete` as of Phase 30 (plan 30-01)**, so the archive
sentence above is a true statement about that archive and not about this milestone.

**This milestone mints no claim.** `claims=29` and `provisional=28` are printed with their condition on
the same line (`GUARDRAILS-v0.7` cites W14′): no tag moves, no source is read, no handoff resolves.
Every artifact this milestone produces has evidence tier `none` — **an adapter passing its own harness
is not a compatibility claim.** `measured-hardware` stays unreachable and `CL-0002` remains the only
`established` claim.

## v0.7.0 Requirements

### The owed obligations

- [x] **TOOL-14** *(restored by D-76)*: the per-family separability sweep measures the fields of one
  family against their frozen predictions and prints what moved, so a later change to two fields in one
  family does not have to re-measure both. The sweep's own table is generated, and a `differed>0`
  branch is reachable. **Dropped at v0.6.0's opening by arithmetic (D-73); restored because the measured
  charge met C5's condition.** **Discharged by plan 30-01:**
  `tools/check/profile-sweep.cmake` reads the committed census by family (3 families: 18 + 7 + 4 = 29
  fields) and prints `-- profile-sweep families=3 measured=29 differed=0` with `sweep=29` on the
  `profile` step's pass line; the table is regenerated and compared in both directions plus a
  whole-file sha256, and `differed=1` is reachable on a scratch tree (W19).
- [x] **EV-11** *(new; the v0.6.0 close §8 lesson)*: the history pin is regenerated from a **full** scan,
  carries `scanned-through=<sha>`, and a later scan covers only `<baseline>..HEAD` and prints
  `scanned=<n> new=0` — so the release check's "nothing new" is derivable rather than hoped for. A
  planted home-path commit after the baseline must be reported as new, and the baseline's own findings
  must not be. **Discharged by `review`** (5,114 local cpu-s; the container is history-blind), never by
  a gate step. **Complete** (plan 30-02): the pin is a full-scan regeneration equal to the scan's finding
  set in both directions, carries `scanned-through=e7db6980…`, the limb prints
  `history-scan=incremental baseline=e7db6980 scanned=1 new=0` at the A15 commit, and the six range
  cases ride `--selftest` at `selftest 10/10`. The full scan measured **796.47 s wall / 6,927.64 s cpu**
  over 1,063 commits, charged 0.00 to the gate.

### The frontend

- [x] **FE-01**: a conforming libretro core exists as a build-only `MODULE` over the **unchanged** static
  core — the `retro_*` surface, a **project-authored** ABI declaration (no vendored header, no copied
  constant table), the export set checked in both directions from a committed ids file, the import set
  bounded, the ABI **shape** (sizes, offsets, enum values) pinned in a second file and compared by a
  case, the 31 controller bits each mapped or declared `unmapped: <reason>`, `retro_serialize*` over
  IVSN, and the `.info` parsed and compared at gate time. The module is non-installed and non-shipped
  (`pkg-install-files=11`, `binaries-listed=0` unmoved).
- [x] **FE-02**: the content envelope is the cartridge, with **EXEC and GROM read from the frontend's
  system directory** and nothing embedded; every absence (absent, truncated, oversized, non-regular,
  read error, wrong signature) is refused **by name** and each fault case prints the calls it actually
  interposed; a fake frontend drives the real adapter end to end (callbacks, geometry, the 31-bit input
  matrix, the savestate round-trip and its determinism, every refusal); `docs/libretro.md` documents the
  controls, the content story and what is **unmeasured**.
  **Appended 2026-12-02, at plan 32-02 (the reading this phase froze, recorded here so the records agree).**
  The requirement's word "absence" is doing **double duty**, and this phase froze the split: "a load that must
  be refused" and "a path that is not there" are two different things, and only *absent* and *non-regular* are
  absences of a **path**. The other four classes the requirement lists — truncated, oversized, read error,
  wrong signature — are refusals of **content that is present**, and `named=6/6` counts exactly the
  requirement's own six-word list, not six kinds of missing file. That is why `libretro-refusals` prints
  `named=6/6 limbs=7`: `limbs` is the pin's own data-row count and carries the `read-error` case's second
  limb (the `open` route beside the `io` route), so the two figures differ on purpose and neither is a total.
  This note also records the boundary the status above depends on: FE-02's own text names `docs/libretro.md`,
  and that page is plan **32-03**'s — a sibling in the same wave as 32-02, not part of 32-02. The phase's exit
  line is the boundary that judges both plans together, so `Complete` here claims the tokens this phase prints
  and does **not** claim a page 32-02 did not write. If 32-03 does not land, this status is corrected by a
  further **appended** note, never by editing this line or the requirement's words. And `libretro-info
  keys=17/17 unknown=0` is a statement about **this tree's own pin**, not a conformance claim: the seventeen
  key spellings are `[ASSUMED]` against `SRC-libretro-api-docs` and the pin records that, with the artifact a
  non-member so a wrong spelling is a recorded defect and not a shipped one.
- [x] **FE-03**: the second frontend is decided by a **bounded read of its interface and licence before
  any use** — one `SRC-` id, one rights row, one decision line with its reversal. The outcome is either
  `served-by-the-conforming-core` (if it is a libretro frontend) or `second-adapter-deferred` (D-13's
  condition, "not before a real consumer exists"). The real-RetroArch session is a **handoff row**
  (`evidence: none`) whose precondition is gate-checked, never a phase exit criterion.

## Traceability

| Requirement | Phase | Status | Evidence (the printed figure a stranger checks) |
|---|---|---|---|
| TOOL-14 | 30 | Complete | `-- profile-sweep families=3 measured=29 differed=0`, `sweep=29` on the pass line, `profile-sweep` 8 registry rows, `gates=169 lines=499`, `profile-selftest=65/65` — measured at `52347481` (plan 30-01's limb and case commits); the registry rows land with this line |
| EV-11 | 30 | Complete | `history-scan=incremental baseline=e7db6980 scanned=1 new=0` (the boundary limb at this commit), the pin's **26** pairs equal `sh tools/hygiene.sh --history`'s finding set in **both** directions over `git rev-list --all` = **1,063** commits, `selftest 10/10` (six range cases, run by the `release-assets` step) — the limb and its cases measured at `973a9b53` and `e7db6980`; this commit carries the regenerated pin, its `scanned-through=` line and its exclusion row |
| FE-01 | 31 | Complete | `libretro-abi exported=25/25 extra=0 missing=0 libretro-imports allowed=15 outside=0 libretro-abi-shape 61/61 libretro-input mapped=31/31 unmapped=0` — the four `# --` tokens of the gate's own TAP file (`build/gate/dev/runner-process.txt`), with `25`, `15`, `61` and `31` re-counted from `data/expected/libretro-symbols.ids`, `libretro-imports.ids`, `libretro-abi-shape.ids` and `input-bits.ids`; plus `gates=171 lines=502` recomputed from `data/expected/important-gates.ids` and `rights=22 rights-cleared=2` from the `manifests` pass line. `allowed` is **15** and not the 14 plan 31-03 measured: the Phase 31 code review's WR-02 added the `stat` row (a reader stats before it opens, W21/W25), recomputed from `data/expected/libretro-imports.ids` at `31-REVIEW-FIX.md`'s commit, not incremented. The `.info` clause of this requirement's text is Phase 32's `libretro-info keys=<n>/<n> unknown=0`; this phase lands the rights row it needs — see the appended note below the table |
| FE-02 | 32 | Complete | `libretro-refusals named=6/6 intercepted=20`, `libretro-cases=11/11 negative=2`, `libretro-info keys=17/17 unknown=0`, `libretro-state roundtrip=1 determinism=1 cross-build=refused` — the four `# --` tokens of the gate's own TAP file (`build/gate/dev/runner-process.txt`), with `6` re-counted from `data/expected/libretro-refusals.ids` (its own distinct classes), `11` from `data/expected/tests/runner-process.ids`'s own count of `^runner-process[.]libretro[.]` ids minus the one printer that id list excludes by name, `17` from `data/expected/libretro-info.ids`'s own data-row count, and `20` the sum of the seven per-path counts the matrix printed; plus `gates=173 lines=504` recomputed from `data/expected/important-gates.ids` and `rights-pinned=5/5` from the `files` pass line |
| FE-03 | 33 | Complete | `frontend-decision=second-adapter-deferred:D13` and `handoffs=10`. **`handoffs=10` is from the `claims` pass line** (`-- claims pass claims=29 provisional=28 handoffs=10`, counted from `data/expected/handoffs.ids`). **`frontend-decision` is not a gate token and no step prints it** — it is a decision recorded as `| D-79 |` in `.planning/PROJECT.md` and asserted by plan 33-01's Task 4 verify; the integration check's warning that this cell attributed both halves to the `claims` pass line was correct and is corrected here; the token is the one the bounded read produced, `read-outcome: not-libretro-shaped` in `33-01-READ.md`, recorded as `| D-79 |` in `.planning/PROJECT.md` with its reversal on the same row. The read's authorisation is `SRC-libfuturo-interface` in `data/sources.json` and `libfuturo-interface` in `data/rights/` (cleared, taken `nothing`, `tokens: []`, basis `D-77`), both committed in `b955da92`, which is an ancestor of the read note's commit `1398ac6e` — the W12.1 order, proved by ancestry and not by prose. `gates=173 lines=505` recomputed from `data/expected/important-gates.ids`; `rights=23 rights-cleared=3` from the `manifests` pass line; `sources=18` and `rights-joined=9` from the `sources` pass line |

**Appended 2026-12-01, at plan 31-03 (the scoped reading `31-CONTEXT.md` froze, recorded here so the
records agree).** `FE-01`'s text names three things whose *evidence* this phase does not print: the `.info`
"parsed and compared at gate time", the savestate round-trip (`retro_serialize*` over IVSN — the three
entry points are among the 25 names this phase exports, and their round-trip token is Phase 32's), and
the full content envelope. All three are Phase 32's (A13, W26) and all three are evidenced by that
phase's own tokens (`libretro-info keys=<n>/<n> unknown=0`,
`libretro-state roundtrip=1 determinism=1 cross-build=refused`, `libretro-refusals named=6/6`). What
Phase 31 commits and this line evidence is the conforming core itself — the `MODULE` over the unchanged
static core, the project-authored declaration, the export/import/shape pins, the 31-bit input table —
plus the **rights row**
`data/rights/libretro-core-info.json` that the `.info` will need, landed before the artifact because a
rights row committed after the bytes it governs is the inversion `GUARDRAILS-v0.7` W12.1 prevents. So
this line is complete for what this phase committed and it does not claim Phase 32's evidence; the
`.info` clause's owner is named rather than implied. `FE-02`'s and `FE-03`'s rows are untouched.

## Out of Scope (v0.7.0)

| Refused | Why |
|---|---|
| A second frontend **adapter** | `PROJECT.md` D-13: "not before a real consumer exists"; the seed: "roughly the same work again, and a milestone of its own" |
| A cartridge importer (`.rom`, `.bin`+`.cfg`) | D-16/D-47; our content is the project's IVSC container, and `.cfg` is refused by name |
| Installing or shipping the module, the `.info` or any host | D-35/D-48/D-49; `prefix-files=11` is unmoved |
| A real-RetroArch lane **in the gate**, or a screenshot comparison as a phase exit | it needs a GUI; it is a handoff row with a gate-checked precondition (W27) |
| A vendored `libretro.h`, a copied constant table, or a `docs/formats/` page for the `.info` | R17/R13 — the header is project-authored and the `.info`'s reader is the frontend's own parser |
| `supports_no_game = "true"` without a project-authored cartridge | C9 — the core refuses a zero-length cartridge (`core/src/content/ivsc.c:84`) |
| An embedded EXEC, GROM, cartridge or palette; any owner image in a tracked path or a case | D-78, D-11, R3, D-72, R18 |
| Run-ahead, rewind, netplay, overlays, remapping UI, shaders | `PROJECT.md` Out of Scope: host-layer features, and a window is never the evidence |
| Any claim at any tier, or a tag/value/digest/snapshot-literal/golden move | W14′, R12 — the milestone builds a surface, it does not measure the machine |
| A new gate step, fault, golden or control | I1; `steps=38 faults=238 goldens=29 controls=420` |
| An interface seam inside the core | R9's reasoning applied to a vtable: a digest and `api-effects` consequence |
