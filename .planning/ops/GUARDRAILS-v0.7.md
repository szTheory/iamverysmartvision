# Guardrails v0.7.0 — Playable through Frontends

**Status:** current, 2026-11-30. Supersedes `GUARDRAILS-v0.6.md`; **its rows still bind wherever this
file cites them**, and its text is kept as recorded.
**Scope:** every phase of v0.7.0 (30, 31, 32, 33 — 33 droppable by C8) and every agent working on it.
**Companion records:** `.planning/milestones/v0.7.0-CONTEXT.md` (frozen scope, D-77/D-78),
`.planning/research/v0.7.0-scoping-frontends.md` (the argument and the measurements),
`.planning/seeds/frontend-adapters.md` (the owner's direction and the precedent). This file is the
**obeyable** set.

Do not re-ask the owner anything this file, `.planning/AUTONOMY.md` or `.planning/ops/INDEX.md`
already answers. Recompute every figure; never quote one.

---

## 1. The row set

### 1.1 Carried forward, by citation only (not restated — read the source)

| rows | where | note |
|---|---|---|
| **W1–W23** | `GUARDRAILS-v0.6.md` §1 (which cites v0.5 §1, v0.4 §1 and v0.3 §1 for W1–W17, I1–I11, R1–R8, A1–A6) | they bind in full. **W14′** (a claim line carries its condition), **W19** (a prediction precedes its measurement), **W21** (a reader stats before it opens), **W22** (every rule row states `gate`, `review` or `none` with a pointer) and **W23** (a blank is a refusal, never agreement) do most of the work here |
| **I12–I14** | `GUARDRAILS-v0.6.md` §1.4 | `data/profiles/` gains no profile file; the registry delta is declared and recomputed; I14's honest sentence keeps printing |
| **C5–C7** | `GUARDRAILS-v0.6.md` §1.4 | C5 fired at the v0.6.0 close (the measured charge met the restoration condition); C7 is discharged by `lookup-rows=48` |
| **R9–R16** | `GUARDRAILS-v0.6.md` §1.4 | R9 (no params-injection seam — **and no interface seam inside the core**: the same reasoning, a digest consequence), R12 (no claim, no tag/digest/golden move), R13 (no format page for a schema someone else parses), R14/R16 bind |
| **A7–A11** | `GUARDRAILS-v0.6.md` §1.5 | the v0.6 atomic shapes; A12–A15 below are this milestone's |
| **the v0.6.0 close §8 lesson** | `.planning/milestones/v0.6.0-MILESTONE-CLOSE.md` | the history pin was not exhaustive; made a rule as **W28** |

### 1.2 New rows

Each row is one sentence of rule, its discharge, and the thing that proves the mechanism can fail.
Every stand-in is committed (I7) and every liveness guard is shown doing the work, not the comparison.

**W24 — an adapter's surface is pinned twice: names by the linker, shape by a case.**
*Rule:* a frontend-facing object's exported set is generated from a committed ids file **and** checked
against it in both directions, and every struct and enum the object fills or answers has its size,
offsets and values pinned in a second committed file, compared by a case. **A names-only pin may not be
described as an ABI conformance check.** *Discharge:* **gate** — `host-symbols.sh` with
`data/expected/libretro-symbols.ids` (both directions) plus `libretro-abi-shape <n>/<n>`, riding
`runner-process` (`steps=38` unmoved). *Stand-in:* the existing `host-symbols-missing`/`-extra`
demonstrations re-run against the new ids file, plus `libretro-abi-shape-stale` (two fields swapped in
the expectation). *Liveness:* the export set and the shape pin are read from **different files**, so a
run that compares one to itself cannot pass.

**W25 — a reader that can hang names its refusal before it opens, and counts what it intercepted.**
*Rule:* a host reader stats before it opens (W21 extended from a directory to a path), refuses a
non-regular file by name in under a second, and **every fault case prints the number of calls it
actually interposed**, compared to that case's own expectation — so a case that intercepted nothing
fails instead of passing on a real read. *Discharge:* **gate** —
`libretro-refusals named=6/6 intercepted=<n>`. *Stand-in:* a case whose planted condition is at a path
the adapter does not open must report `intercepted=0` and be refused. *Liveness:* the per-case count,
never a total.

**W26 — a frontend-facing metadata file carries no claim the tree cannot print.**
*Rule:* every key of the `.info`, and each key's value vocabulary, is committed data parsed and
compared at gate time; a missing key, a blank value (W23) and an unknown key are each refused by name;
and no key may carry a compatibility word, a percentage, an owner image name or digest, or a version
the build did not produce. *Discharge:* **gate** — `libretro-info keys=<n>/<n> unknown=0`.
*Stand-in:* one case per refusal (missing, blank, unknown). *Liveness:* the pinned key count is a
**pair** count, so a vocabulary that lost a word fails rather than shrinking quietly.

**W27 — a GUI-dependent procedure is a handoff row with a gate-checkable precondition.**
*Rule:* a procedure no tool on a hosted runner can perform is a `handoffs.ids` row with `evidence:
none`, and its **precondition** — the artifact names, the export set, the metadata parse — is a
gate-time case, so the procedure cannot rot into pointing at a name the build does not produce. **The
procedure itself is never a phase exit criterion.** *Discharge:* **gate** for the precondition,
**review** for the row. *Stand-in:* the precondition case driven against a module with one entry point
removed must refuse. *Liveness:* the case reads the **built artifact**, not the doc.

**W28 — a history pin is regenerated from a scan, and the scan is incremental from a pinned baseline.**
*Rule:* the history pin is produced by a scan of the real history and carries the commit it scanned
through; a later scan covers only `<baseline>..HEAD`, so every commit is scanned exactly once and the
release check's "nothing new" is derivable rather than hoped for. *Discharge:* **review** — a recorded
command and its output in each phase record, plus the release check (P2); **the container is
history-blind, so this is never a gate step** (5,114 local cpu-s). *Stand-in:* a commit carrying a
planted home-path shape after the baseline must be reported as new, and the baseline's own findings
must not be. *Liveness:* the baseline sha must be **reachable** and the scan must print `scanned=<n>`,
so a scan that resolved `HEAD..HEAD` (empty by construction, exit 0 on nothing) is refused — the exact
defect `29-03` recorded.

### 1.3 New invariants, conditionals, refusals

| # | row |
|---|---|
| **I15** | **The gate shape does not move:** `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `controls=420`, `claims=29 provisional=28` unmoved. The **declared** deltas are `handoffs 9 → 10`, `tests-expected +N×2` (the new `runner-process.libretro.*` ids, × the two presets), and `gates`/`lines` `+k` (the registry rows and their toy mirrors, recomputed at the opening commit, never incremented) |
| **I16** | **The module and the `.info` are non-members:** `pkg-install-files.ids` stays **11**, `binaries-listed=0`, no release asset added, no install rule anywhere. Discharged by the `pkg-install` and `files` steps in both directions |
| **I17** | **The input table is total:** every one of the **31** controller bits (`data/expected/input-bits.ids`) is either mapped by the committed mapping table or declared `unmapped: <reason>`; `mapped + unmapped = 31` is printed. A bit that is neither is refused by name |
| **C8** | **Phase 33 is droppable** if LibFuturo's interface has no public description: the decision lands in the opening commit as an `[UNK]` with its reversal, and the doc and the handoff row move into Phase 32. Recorded at the opening, never discovered at the close |
| **C9** | **`supports_no_game = "false"`** unless a project-authored cartridge can be loaded without embedding a byte. If a later phase finds a route (a system-directory project container), the key flips with its own commit and its own stand-in |
| **R17** | **Refused at review:** a vendored `libretro.h` or any copied constant table; a `docs/formats/` page for the `.info`; a real-RetroArch lane in the gate; a screenshot comparison as a phase exit; a second frontend adapter; `supports_no_game = "true"` without a cartridge; an embedded EXEC/GROM/cartridge/palette; a claim minted by an adapter passing its own harness; a new gate step, fault, golden or control; **an interface seam inside the core** |
| **R18** | **Refused:** any owner image, EXEC, GROM or commercial cartridge in a tracked path or a case, and any cell naming one (D-11, R3, D-72, R14) |

### 1.4 The atomic commit shapes

| shape | commit contents | phase |
|---|---|---|
| **A12 the adapter contract** | the `MODULE` target + the project-authored ABI header + `data/expected/libretro-symbols.ids` + `libretro-imports.ids` + `libretro-abi-shape.ids` + the linker export-list generation + the three `runner-process` pin cases + their `judge` stand-ins + the registry rows + the eleven toy mirrors + `data/rights/libretro-core-info.json` + its `docs/RIGHTS.md` row. **One commit**: a listed name the object does not export and an export the list does not carry are each a red gate, and neither half may land alone (I7) | 31 |
| **A13 the content envelope** | the system-directory reader + the named refusals + the fault-matrix binary + its per-case `intercepted` expectations + `data/expected/libretro-info.ids` + the `.info` + `docs/libretro.md`'s content and controls sections + the input mapping table + the `mapped+unmapped=31` case | 32 |
| **A14 the decision and the handoff** | the `SRC-` id + the rights row for the read (**before** the read, W12.1) + the decision line + `H30-1` + `docs/handoffs.md`'s section + `docs/libretro.md`'s unmeasured list + the precondition case | 33 |
| **A15 the history pin** | the regenerated pin (one appended block that says it is a full-scan regeneration, not a widened baseline) + the `scanned-through=<sha>` line + the incremental limb + its stand-in pair. **An ancestor of the next phase's first commit** | 30 |

A commit that carries the left column of W24–W28 and not its partners is a stop, not a re-bless.

**Note under the A13 row, appended 2026-12-01 at plan 31-03 (an append, not an edit: the row keeps its
words).** A13's contents list still carries "the input mapping table + the `mapped+unmapped=31` case"
in Phase 32's commit, and that is not where they landed. The table and its case land in
**Phase 31 under A12**, because `ROADMAP.md`'s Phase 31 exit line prints
`libretro-input mapped=31/31 unmapped=0` while Phase 32's exit line carries no `libretro-input` token at
all, and because a token printed by one phase cannot be evidenced by another phase's commit. The more
specific pair (`I17` plus the Phase 31 exit line) wins over the general list. The two records this note
reconciles are this table's A13 row and `ROADMAP.md`'s Phase 31 block; `31-CONTEXT.md`'s appended
boundary resolution (2) is the decision that settled it, and `data/expected/libretro-input.ids` plus
`runner-process.libretro.input` and its `judge` stand-in are what Phase 31 actually landed. Read A13's
row with this note; do not read it as a claim that Phase 32 owes the input table.

---

## 2. The retarget checklist every plan walks

1. **Recompute, do not quote.** Print `git rev-parse HEAD` beside the five medians recomputed from
   `.planning/ci-runs.tsv`.
2. **Name the rows.** Which of W1–W28 fire, which I/C/R rows bind, which atomic shape (A7–A15) the
   commit takes. A plan that names none is not yet a plan.
3. **Name the counts and their files.** For each count that moves: the file, the value at the start
   commit, the predicted value, the arithmetic. No outcome by a pipeline tail.
4. **Predict both branches where a branch exists.**
5. **Prove the predicate before committing the plan** (two limbs: an accept case and a near-miss).
6. **Never re-ask.** Cite `.planning/ops/INDEX.md`; a question a record answers is a defect.
7. **Name the container-gate obligation** (W16) and the hygiene limbs (W15, W21) **and run
   `hygiene.sh --history` at the phase boundary** (W28).
8. **Name the deferral records** — every row not closed names its next owner.
9. **Name the tier ceiling** — `none` for every artifact this milestone produces.
10. **Price from the plan's own start commit** against the 5.6 ceiling, and say which lever (if any)
    was taken.

---

## 3. Tier ceilings

| artifact | highest tier it may reach | why |
|---|---|---|
| the adapter, its pins and its harness | `none` | an adapter agreeing with its own harness is not an oracle |
| the `.info` and `docs/libretro.md` | `none` | a metadata file and a spec are descriptions, not evidence |
| the history pin | `none` | a scan of this repository's own history |
| any claim | **none may be minted** (W14′) | no tag moves, no source is read, no handoff resolves |

`measured-hardware` stays unreachable (`claim-measured-without-d10`). `CL-0002` remains the only
`established` claim.

---

## 4. Definition of done

### 4.1 What "done" means here

A phase is done when **a printed comparison exists that a stranger can check**, not when a feature
exists: the exit token string printed from files, each count naming its file and the plan's start
commit, every new check with its three artifacts, both shells green and `cmp`-identical, the container
gate run or a visible `not run: <reason>`, the tree clean, and every row not closed naming its next
owner.

### 4.2 The verify block (copy into every plan)

```sh
cd "$(git rev-parse --show-toplevel)" && git rev-parse HEAD && \
sh tools/gate.sh | tail -1 && dash tools/gate.sh | tail -1 && \
sh tools/hygiene.sh --tree | tail -1 && sh tools/hygiene.sh --history | grep -c '^-- FAIL'
```

with the three timing families normalised before any `cmp`, and `hygiene.sh --history` compared to the
pin's **baseline** (W28), never to a count.

### 4.3 The close-state checklist (in this order — each step can destroy the previous one's evidence)

1. Copy the container log first → `git status` → the ledger row → containers removed → processes and
   temp trees removed → the tree clean → the records.
2. The arithmetic in `.planning/CI-EFFICIENCY.md` recomputed from `ci-runs.tsv`; the milestone's charge
   against the 5.6 ceiling; one checkpoint line per phase boundary with its three-word vocabulary.
3. `git status --porcelain` empty on `main`; one worktree; no stashes; no `ivs-` container, image or
   volume; no background job, temp tree or open connection.
4. Records reconciled: `REQUIREMENTS.md`, `STATE.md`, the roadmap archive, one `CI-EFFICIENCY` entry per
   run, `RETROSPECTIVE.md`, `MILESTONES.md`, the close record, `RELEASE-OPS.md` if the release line
   changes, every handoff row dispositioned, a stale-text sweep over every record touched.
5. The release decision, one recomputed line.
6. One sentence naming what a frontend user can and cannot do, in claim-table form (profile + tier +
   artifact), never a compatibility adjective.

**Note under the A13 row, appended 2026-12-01 at Phase 32 (an append, not an edit: the row keeps its
words).** A13's contents list says "the named refusals", and two records enumerate them differently:
`REQUIREMENTS.md`'s `FE-02` says *absent, truncated, oversized, non-regular, read error, wrong signature*,
while `v0.7.0-scoping-frontends.md` §4.3 says *absent, truncated, oversized, non-regular, read error, open
error*. **`FE-02` wins**, because the exit token `libretro-refusals named=6/6` evidences the requirement
and `important-gates` derives the accepted set from the traceability table, not from research prose. The
scoping table is also not self-consistent with the code it cites: its `absent` cell points at
`IVS_REASON_SNAP_SLOT_MISSING`'s sibling, and that reason (75) is a *savestate* reason with no
content-read counterpart; its `oversized` cell names `IVS_REASON_IMAGE_LONG`/`TOO_LARGE`, and both are
**unreachable through this adapter** because the adapter's own cap fires first (`lr_read_file`'s
`too_long`), so the oversized case expects the adapter's own string and the core's over-length arms stay
pinned by the core's own `api-reasons`/faults evidence. `open error` is not lost: it is a named string the
typed reader produces and is exercised as a second limb of the read-error case, so **no named string is
untested** and `named=6/6` counts `FE-02`'s own six. The limbs are seven and the per-case counts are
`1+1+2+4+4+4+4 = 20`, recomputed from `data/expected/libretro-refusals.ids`; the pin is
`data/expected/libretro-refusals.ids` and the comparator is `tools/check/libretro-refusals.sh`, which is
**not** a gate step (`steps` counts `tools/check/steps/*.sh`), so `steps=38` is unmoved. This note is the
reconciliation `32-CONTEXT.md` promised; the three records it reconciles are this table's A13 row,
`REQUIREMENTS.md`'s `FE-02` and the scoping record's §4.3.
