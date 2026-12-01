# Phase 32: The Content Envelope and the Fake Frontend - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-01
**Phase:** 32-the-content-envelope-and-the-fake-frontend
**Areas discussed:** The refusal matrix, The fake frontend and the case inventory, The `.info` and its
parse, `docs/libretro.md`, Cost and the lever

**Mode:** autonomous smart discuss with the `.planning/AUTONOMY.md` §2 fan-out: five decision points,
one `gsd-phase-researcher` per point, each weighing the emulator/QA/rights/CI/API/product lenses and
running an adversarial pass against its own recommendation; the recommendations were then synthesised
into one coherent set and auto-selected. Nothing was asked of the owner: `.planning/AUTONOMY.md` §2
delegates this class of decision, and every question a record already answers was not re-asked
(`.planning/ops/INDEX.md`).

---

## The refusal matrix

| Option | Description | Selected |
|--------|-------------|----------|
| FE-02's six (absent, truncated, oversized, non-regular, read error, wrong signature) | The requirement's own enumeration; the exit token evidences the requirement | ✓ |
| The scoping record's six (absent, truncated, oversized, non-regular, read error, open error) | Research prose; `open error` and `read error` are two failure modes of one site | |
| Seven classes | Both enumerations, counted together | |

**Choice:** FE-02's six, with `open error` exercised as a second limb of the read-error case so no named
string is untested. The reconciliation is an appended note under `GUARDRAILS-v0.7` §1.4's A13 row.

**Notes:** the scoping table's `absent` cell cites `IVS_REASON_SNAP_SLOT_MISSING`, which is a *savestate*
reason; its `oversized` cell cites `IVS_REASON_IMAGE_LONG`/`TOO_LARGE`, which are unreachable through this
adapter because the adapter's own cap fires first. Both findings are recorded in CONTEXT.md.

| Option | Description | Selected |
|--------|-------------|----------|
| One TU that includes the adapter, with function-like macros over `fopen`/`fread`/`fclose`/`stat` | The tree's existing `ivs_libretro_input.c` shape; adapter gains zero lines; one new TU | ✓ |
| A second OBJECT target of the adapter with per-target `-D` renames | Same isolation, but a second adapter-sized compile and no extra safety | |
| A mode of the dlopen probe | Cheapest, but a dlopened DSO binds libc/libSystem, so `intercepted` would be 0 for every case | |

**Choice:** one including TU, function-like `stat` so `struct stat` is untouched, adapter source unchanged.

**Notes:** the dlopen mode is not a cost trade, it is a correctness failure — it would make W25
unprovable while looking like a pass. This is also why lever L2 is unavailable, not merely expensive.

## The fake frontend and the case inventory

| Option | Description | Selected |
|--------|-------------|----------|
| Extend the dlopen probe with `--mode frame\|av\|input\|state` (default `frame`) | Keeps today's invocation byte-identical and keeps the artifact evidence in one binary | ✓ |
| A second dlopen binary for the extended drive | Duplicates the 25-name resolution and splits the artifact evidence | |
| Drive the fake frontend through the static core | Loses the only statement about the shipped module | |

**Choice:** extend the probe; a new statically-linked binary only for the interposed refusal matrix.

**Notes:** the 31-bit matrix is driven (restore → press → run → serialize), and the record says only "the
bit reached `obs.input.words`", never a guest semantic. `libretro-cases` is a view of the ids file and the
results file, with the printing id excluded from its own denominator by name.

## The `.info` and its parse

| Option | Description | Selected |
|--------|-------------|----------|
| `host/libretro/ivs_retro_libretro.info`, 17 keys, `@version` metavariable, checked against the built artifact | Stem agreement (C7), no drift on a version bump, W26 claim surface | ✓ |
| A hand-typed `display_version` equal to the milestone label | Simple, but `v0.7.0` is a GSD milestone and the built version is 0.5.0 | |
| `data/libretro/ivs_retro_libretro.info` | Escapes the rights scan entirely, so nothing covers its strings | |

**Choice:** `host/libretro/`, 17 keys, `@version` cross-checked against a new
`-- libretro-system-info` line the probe prints (a limb of `libretro.frame`, zero new spawns).

**Notes:** `supported_extensions` is the file's field name and `valid_extensions` is the struct member the
scoping table transcribed; `database` is omitted because nothing in the tree names a content database.
`savestate = "true"` needs one appended `rights-pinned` pair because `savestate` is an `owner-local-only`
token scanned inside `host/`; `savestate_features` does not fire (the boundary class contains `_`).

## `docs/libretro.md`

| Option | Description | Selected |
|--------|-------------|----------|
| Complete in Phase 32, including the unmeasured list; Phase 33 appends at most one line under `## Amendments` | FE-02 names the doc and Phase 33 is droppable (C8) | ✓ |
| Split: content and controls in 32, the unmeasured list in 33 | Follows A14's contents list, but makes a non-droppable requirement depend on a droppable phase | |
| No page until Phase 33 | Loses the page if C8 drops 33 | |

**Choice:** complete in Phase 32; the reconciliation is an appended note under A14's row.

**Notes:** the page states no count literal — it names `data/claims.json` and the token the claims step
prints. It joins the rights naming page set 11 → 12 with an overlay on the existing control.

## Cost and the lever

| Option | Description | Selected |
|--------|-------------|----------|
| No lever; a separate static-linked matrix binary | The whole lever set is 42 % of an existing breach and cannot close it; L2 is unavailable for correctness | ✓ |
| L2 — share the conformance harness's process (saves 0.80 hosted) | Would print `intercepted=0` for every case, making W25 unprovable | |
| L1 — dev preset only (saves 0.40 hosted) | Costs the release preset's proof that the module links under `-O2` | |
| L3 — the `.info` parse rides the export case (saves 0.05 hosted) | Makes a W26 failure indistinguishable from a C1 failure in the TAP stream | |

**Choice:** no lever; the phase prices twice (frozen 1.19 and a measured re-price dominated by child
spawns) and prints the one reprice decision the owner owes at the close.

**Notes:** the milestone stands at 8.56 of the 5.6 hard ceiling (recomputed as 4.62 + 3.94), room −2.96.
Re-pricing is an owner act (D-58); it is not taken mid-phase.

---

## Claude's Discretion

The plan may choose the `--mode` names and dispatch shape; the exact refusal strings beyond the two a case
greps; the `.info`'s ordering and comment style; the `libretro-info.ids` allowed-set separator; the
snapshot-restore helper's shape; the twelve sections' exact headings; and the number and grouping of cases
— provided each token is printed from counters a reader can see, each stand-in declares its complete
finding-token set, and no case can pass on a comparison of nothing.

## Deferred Ideas

- The LibFuturo bounded read, the second-frontend decision, `H30-1`, the handoff precondition and the
  close — Phase 33 (A14), droppable by C8.
- A real-RetroArch lane in the gate, a screenshot comparison, a cartridge importer, `supports_no_game =
  "true"`, a vendored `libretro.h`, a `docs/formats/` page for the `.info`, run-ahead/rewind/netplay/
  overlays/remapping/shaders — all refused by R17, C9, D-16/D-47 or the project's Out of Scope.
- Re-pricing the 5.6 ceiling — an owner act (D-58), handed over at the milestone close as one line.

## Decided autonomously

[auto] [Refusals] — Q: "Which six classes are counted?" → Selected: "FE-02's six, with open error as a second limb of the read-error case" (reversible technical — decided autonomously: an ids row and a case body)
[auto] [Refusals] — Q: "How is the interposition isolated?" → Selected: "function-like macros over one including TU, adapter unchanged" (reversible technical — decided autonomously: one TU)
[auto] [Refusals] — Q: "Where do the per-case expectations live?" → Selected: "data/expected/libretro-refusals.ids, one name-plus-expected-calls row per case" (reversible technical — decided autonomously: a data file)
[auto] [Frontend] — Q: "Extend the probe or add a binary?" → Selected: "extend it with a --mode selector, default frame" (reversible technical — decided autonomously: a flag and a dispatch)
[auto] [Frontend] — Q: "How is geometry checked?" → Selected: "printed by --mode av and compared to the runner's own video.geometry for the same profile" (reversible technical — decided autonomously: a comparison in the case)
[auto] [Frontend] — Q: "Where do the callbacks land?" → Selected: "a limb of the existing libretro.frame id, so no new id" (reversible technical — decided autonomously: an added assertion)
[auto] [Frontend] — Q: "What names the new ids?" → Selected: "libretro.av-info, libretro.input-drive, libretro.state, libretro.info, libretro.cases, plus the two judge ids" (reversible technical — decided autonomously: a rename)
[auto] [Info] — Q: "Where does the .info live?" → Selected: "host/libretro/, beside the module, so the stems agree" (reversible technical — decided autonomously: a move)
[auto] [Info] — Q: "How is it parsed?" → Selected: "tools/check/libretro-info.sh called once by a new runner-process.libretro.info id, awk inside the script" (reversible technical — decided autonomously: a script and an ids row)
[auto] [Info] — Q: "What are the refusal tokens?" → Selected: "libretro-info-missing, -blank, -unknown, -value, -version, -duplicate" (reversible technical — decided autonomously: a token rename)
[auto] [Info] — Q: "How is a blank refused?" → Selected: "by the row's own separator runs, never a whitespace split" (reversible technical — decided autonomously: a parse detail)
[auto] [Info] — Q: "Is the key count pinned?" → Selected: "yes, as a pair count, so a vocabulary that lost a word fails" (reversible technical — decided autonomously: one row)
[auto] [Docs] — Q: "Which sections?" → Selected: "the twelve-section order, following docs/presenting.md" (reversible technical — decided autonomously: an edit)
[auto] [Docs] — Q: "Does it need an index entry?" → Selected: "no: there is no docs index and no step inventories docs/*.md" (reversible technical — decided autonomously: nothing)
[auto] [Cost] — Q: "Which medians?" → Selected: "all five, printed beside git rev-parse HEAD and recomputed from .planning/ci-runs.tsv" (reversible technical — decided autonomously: a command)
[auto] [Cost] — Q: "Is the stale tests-expected=5140 in ROADMAP corrected?" → Selected: "yes, to 5144 with a note, because the file computes 2572 x 2" (reversible technical — decided autonomously: an appended correction)
