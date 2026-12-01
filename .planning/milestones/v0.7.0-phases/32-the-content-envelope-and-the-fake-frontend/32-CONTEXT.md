# Phase 32: The Content Envelope and the Fake Frontend - Context

**Gathered:** 2026-12-01
**Status:** Ready for planning

<domain>
## Phase Boundary

The content envelope and the harness that judges it. Four deliverables, one atomic shape (**A13**):

1. **The content envelope** — the cartridge is the content path; `exec.bin` and `grom.bin` are read from
   the frontend's `GET_SYSTEM_DIRECTORY`; nothing is embedded. Every absence is refused **by name**, and
   **each fault case prints the number of calls it actually interposed** (W25).
2. **The named refusal matrix** — the six classes `FE-02` enumerates, per case, each with its own
   `intercepted=<n>` compared to that case's own expectation, never to a total.
3. **The full fake frontend** — the dlopen probe extended to drive callbacks, geometry, the 31-bit input
   matrix, the savestate round-trip and its determinism, the cross-build refusal, and every refusal.
4. **`docs/libretro.md`** — the controls table, the device mapping, the content story, the exact-build
   savestate caveat, and an explicit unmeasured list.

The `.info` file, its key pin and its parse-and-compare case are this phase's too (Phase 31 landed only
the rights row that the artifact needs; `31-CONTEXT.md`'s boundary resolution (1) and the `REQUIREMENTS.md`
note appended 2026-12-01 both record that split).

**The exit a stranger can check** (`ROADMAP.md` Phase 32):
`libretro-refusals named=6/6 intercepted=<n>` · `libretro-cases=<n>/<n>` ·
`libretro-info keys=<n>/<n> unknown=0` · `libretro-state roundtrip=1 determinism=1 cross-build=refused`.

**Not this phase:** the second-frontend decision, `H30-1`, the handoff precondition and the milestone
close — those are Phase 33 (`A14`), and Phase 33 is droppable by C8.

**Every artifact is evidence tier `none`.** An adapter passing its own harness is not a compatibility
claim: `claims=29 provisional=28` does not move, and the phase prints it with that condition on the same
line (W14′).

</domain>

<decisions>
## Implementation Decisions

### The refusal matrix (A13, W25, C5)
- **The six counted classes are `FE-02`'s enumeration:** absent, truncated, oversized, non-regular, read
  error, wrong signature. `open error` is **not** a seventh counted class; it is a named string the typed
  reader produces and is exercised as a second limb of the read-error case, so no named string is untested
  and `named=6/6` counts `FE-02`'s own list. The scoping record's §4.3 table is reconciled by an appended
  note under `GUARDRAILS-v0.7` §1.4's A13 row (an append, never an edit), the same shape as the note that
  moved the input table into Phase 31. — **Reversibility:** costly — the exit token and the phase's
  evidence are the requirement's enumeration; a later change is a coordinated edit of the requirement, the
  ids file and the case.
- **The interposition is one new TU that includes the adapter, and the adapter gains zero lines.**
  `tests/ivs_libretro_refusals.c` includes `<stdio.h>` and `<sys/stat.h>` first, defines counting wrappers,
  defines **function-like** macros `fopen`, `fread`, `fclose` and `stat`, then `#include`s
  `host/libretro/ivs_libretro.c`, then `#undef`s. `stat` is renamed only as a function-like macro so
  `struct stat` is untouched. The shipped `MODULE` compiles the identical bytes: no `#ifdef`, no hook, no
  test macro. This is the tree's existing `tests/ivs_libretro_input.c` shape (which already includes the
  adapter) and `muhtari`'s precedent, and it costs **one** new TU — the unit the frozen price already buys.
  — **Reversibility:** one-way — a test hook in the adapter would change the shipped artifact and its
  digest/pin surface; the include shape is what keeps the artifact byte-identical.
- **The matrix is a separate statically-linked binary; the dlopen probe keeps the artifact-level limbs.**
  A dlopened DSO binds `fopen`/`stat` to libc/libSystem (Darwin's two-level namespace; glibc's resolution
  order), so counting through `dlopen` would print `intercepted=0` for every case and every refusal case
  would pass on a real read — the exact rot W25 exists to catch. The probe's FIFO limb stays the
  **artifact-level** statement that the module refuses without opening; the matrix is the **source-level**
  statement of each class. Both are kept, and the record says which is which. — **Reversibility:** costly —
  this is why lever **L2 is unavailable for correctness**, not merely expensive; a later attempt to merge
  them would silently print `intercepted=0`.
- **The adapter's reader becomes a typed outcome** (`OK / ABSENT / NOT_REGULAR / OPEN / IO / TOO_LONG`)
  instead of the current `int + too_long + not_regular`, because today an absent content path and a read
  error print the **same** string. The `refuse:` block prints the core's own reason for the kind that
  failed, resolved from `data/expected/api-reasons.ids`; a reason the adapter cannot produce is never
  invented (it prints `IVS_REASON_<n>`). New strings are all under `"retro_load_game refused"`, and
  `the content path is not a regular file` is **kept verbatim** because the Phase 31 FIFO limb greps it.
  — **Reversibility:** costly — the log strings are what the frontend user sees and what the cases grep;
  a rename is a coordinated edit of the reader, the case and the doc.
- **`IVS_REASON_IMAGE_LONG` (22) and `IVS_REASON_TOO_LARGE` (2) are unreachable through this adapter** —
  the adapter's cart cap equals `IVS_IVSC_MAX_BYTES` and the exec cap is `8192 + 1`, so `lr_read_file`'s
  `too_long` fires before the core ever sees an over-length image. The oversized case therefore expects the
  **adapter's own** string, and the core's over-length arms stay pinned by the core's own
  `api-reasons`/faults evidence. An expectation row naming an unreachable reason is a case that can never
  fire. — **Reversibility:** costly — an unreachable expectation is a permanently green case.

### The fake frontend and the case inventory
- **The fake frontend is the existing dlopen probe extended with a mode selector** —
  `--mode frame|av|input|state`, default `frame`, so today's invocation and `--refuse-format` stay
  byte-identical. It keeps linking **no core** and including **only the declaration**: that is what makes
  every case a statement about the artifact rather than about the runner. No second dlopen binary.
  — **Reversibility:** costly — the probe is the only case that judges the shipped module; a second binary
  would duplicate the 25-name resolution and split the artifact evidence.
- **The 31-bit input matrix is driven through the module**, not just tabulated: restore a neutral snapshot,
  press one row, run one frame, serialize, require the snapshot to differ; repeat for all 31 rows. The
  record says only **"the bit reached `obs.input.words`"** and never a guest semantic — `obs.input.words`
  is an IVSN state row, so a pressed bit is observable in `retro_serialize` bytes. — **Reversibility:**
  costly — a claim about what the guest does with the bit would be a compatibility claim this milestone
  refuses.
- **`libretro-state` proves `roundtrip=1 determinism=1 cross-build=refused`** with a **liveness clause**
  (`S1 != S2`, so a constant serializer cannot pass) and a **flipped-byte refusal** at the params digest
  whose reason is resolved from `api-reasons.ids`. — **Reversibility:** costly — the token's three fields
  are the requirement's and its liveness clause is what stops it passing on nothing.
- **`libretro-cases=<n>/<n>` is a view of two existing refusals, never a third inventory.** `<n>` is the
  count of `^runner-process\.libretro\.` ids in `data/expected/tests/runner-process.ids`; the numerator is
  how many of them produced an `ok` result **followed by at least one `# -- libretro` line**; the id that
  prints the token is excluded from its own denominator **by name**, one literal, stated in the case's
  comment. A case that stopped running is already `tests-missing`/`tests-failed`; this limb adds the one
  failure the inventory cannot see — ran `ok` but its exit token vanished. — **Reversibility:** costly — it
  is the phase's exit token and must not be able to be silently stricter or weaker than the inventory.
- **A stand-in that proves a rule is a `judge` id; a liveness clause that proves a comparison is not
  self-referential is a limb of its own case.** So the two matrix-shaped mechanisms get judge ids
  (`runner-process.judge.libretro-refusal-matrix`, `runner-process.judge.libretro-info`) because their
  finding must be visible to `important-gates`; the smaller liveness clauses (a swapped `av` line, a
  constant serialize buffer) stay inside their cases. Each judge id declares its **complete**
  finding-token set, and a stand-in rejected for a third reason is `judge-wrong-reason` (the existing
  WR-02 rule). — **Reversibility:** costly — a folded stand-in is invisible to a reader counting `judge.*`
  rows, and a judge id drags the eleven toy mirrors.
- **Criterion 5 ("the harness is independent of the adapter's author") is discharged by expectations that
  predate the harness:** `data/expected/ivsn-literals.ids` (hand-derived before any serializer),
  `api-reasons.ids`, `input-bits.ids`, the runner's own `video.geometry` for the same profile, and the
  `data/golden/*` digests written before this milestone; the judging binary includes only the declaration,
  and the declaration is itself pinned by `libretro-abi-shape`. The honest residual is stated in the
  record: agreement between two project artifacts is `deterministic-repeatability`, **not** an independent
  oracle. — **Reversibility:** costly — the sentence is the phase's evidence boundary.

### The `.info` and its parse
- **`host/libretro/ivs_retro_libretro.info`**, stem equal to the module's `OUTPUT_NAME` (C7's
  "core/info stems agree"), **tracked, never installed, no release asset** (I16). — **Reversibility:**
  one-way — an installed or shipped `.info` moves `prefix-files=11` and needs D-49's owner instruction.
- **`display_version` is checked against the built artifact's own answer, not a hand-typed cell.** The
  probe gains one `-- libretro-system-info name=<n> version=<v>` line (a limb of the existing
  `libretro.frame` id, so no new spawn and no new id), and the checker compares the `.info` cell to it.
  The pin's cell is the metavariable `@version`, substituted from the header the build reads, so the pin
  cannot go stale on a version bump and a hand-edited cell is red until it equals the build. The built
  version is **0.5.0** (the `IVS_API_VERSION_*` chain), not the milestone label `v0.7.0`. — **Reversibility:**
  costly — a literal in the pin or the file is a version that can drift from the build.
- **Seventeen keys**, each with a closed value vocabulary, in `data/expected/libretro-info.ids`; no key
  name appears in the checker (it reads keys from the pin only — the `libretro-import-denies.ids` rule).
  Two deltas from the scoping table are **appended notes, never edits**: `supported_extensions` is the
  file's field name while `valid_extensions` is the struct member the table transcribed, and `database` is
  **omitted** because nothing in this tree names a content database (W26: no claim the tree cannot print).
  — **Reversibility:** costly — the key set is the metadata claim surface.
- **`savestate = "true"` is a required key and `savestate` is an `owner-local-only` token** from
  `data/rights/save-state.json` scanned inside `host/`, so the file needs **one appended
  `data/expected/rights-pinned.ids` pair** with its own justification — a schema key the frontend's parser
  requires, not an operator placeholder. `savestate_features` does not fire: the boundary class contains
  `_`. — **Reversibility:** costly — an unpinned occurrence is `rights-token` and a red gate, and the pin
  is a recorded diff with a stale check.
- **`docs/libretro.md` joins the rights naming page set 11 → 12**, and the existing
  `rights-naming-ledger-pages` control gains an overlay that plants a refused spelling in the new page. The
  control id, the finding token and `controls=420` are unmoved (plan 23-02's exact shape for
  `docs/presenting.md`). A page outside the scan is the F-08/F-04 shape — the likeliest place a
  rights-bearing name lands unseen. — **Reversibility:** costly — the scan is the mechanism; a page outside
  it is a widening nobody sees.

### `docs/libretro.md`
- **The page is written complete in Phase 32, including the unmeasured list; Phase 33 appends at most one
  line under an `## Amendments` section.** `FE-02` names the doc and Phase 33 is droppable (C8), so a
  document a non-droppable requirement names may not depend on a droppable phase. The reconciliation is an
  appended note under A14's row and a boundary resolution here — appends, never edits. — **Reversibility:**
  costly — two phases each claiming one section is the split A14's row exists to prevent.
- **The page states no count literal.** It names `data/claims.json` and the token the claims step prints,
  so it cannot rot when a claim lands (recompute, never quote). `docs/handoffs.md`'s opening is the
  precedent: the page names the token, not the number. — **Reversibility:** costly — a literal is a defect
  the day the file changes.
- **Twelve sections in `docs/presenting.md`'s order** for a build-only, never-installed artifact: intro,
  built on, controls table, device mapping, content story, refusals, the metadata file, snapshots are
  exact-build, what is unmeasured, claims, what this page is not, amendments. It names `H30-1` **by id
  only** and edits neither `docs/handoffs.md` nor `docs/RIGHTS.md`; a procedure in the page would rot into
  a name the build may not produce (W27). — **Reversibility:** costly — the two negative sections are what
  make the page safe.
- **What it may not state:** a compatibility result, a picture or sound judgement, an owner image name or
  digest, a percentage, a game or cartridge name, a version the build did not produce, or any sentence
  about another frontend's behaviour. The existing `text.sh` claim tripwire already refuses the words
  those statements need unless the line cites a claim or carries `[nc]`. — **Reversibility:** costly — the
  tripwire is the mechanism, not the discipline.

### Cost and the lever (binding on the plan)
- **No lever is taken.** The whole pre-committed set (L1 + L2 + L3 = 1.25 hosted) is 42 % of a breach that
  already exists (8.56 of 5.6, room −2.96) and cannot close it, so a lever buys nothing against the ceiling
  and costs evidence. **L2 is worse than its stated cost:** it puts the interposition in the binary that
  `dlopen`s the module, where `fopen`/`stat` bind libc and `intercepted` prints 0 — L2 would not weaken
  W25, it would make W25 unprovable. **L1** costs the release preset's proof that the module links under
  `-O2`. **L3** makes a W26 failure indistinguishable from a C1 failure in the TAP stream. — **Reversibility:**
  costly — the lever set is pre-committed and the choice must be recorded in `CI-EFFICIENCY.md` with the
  saving foregone.
- **The phase prices twice and prints both.** The frozen 1.19 reproduces from this start commit's unit
  prices; the measured re-price is dominated by **child spawns** (`children/preset × measured per-child ×
  2 presets × 1.675`), not TU compiles — the same cause that made Phase 30 4.4× and Phase 31 2.4× their
  frozen price. The plan **measures the first three children** and stops pricing if the median exceeds
  `0.10` local cpu-s, printing the ratio beside the frozen term. — **Reversibility:** costly — a single
  quoted figure would be the estimate class that has already been wrong twice.
- **The checkpoint prints `lever-required` plus the arithmetic and the one reprice decision the owner owes
  at the close.** The ceiling is not re-priced mid-phase: D-58 makes 5.6 a standing constant and re-pricing
  is an owner-level act. The line prints all four terms, the two medians it divides by, and the cumulative
  figure beside the milestone figure so the two cannot be confused. — **Reversibility:** one-way —
  re-pricing the ceiling is the owner's.

### Decided autonomously
- [Refusals] Q: 'Which six classes are counted?' → Selected: 'FE-02's six, with open error as a second limb of the read-error case' — cheap to undo: an ids row and a case body.
- [Refusals] Q: 'How is the interposition isolated?' → Selected: 'function-like macros over one including TU, adapter unchanged' — cheap to undo: one TU.
- [Refusals] Q: 'Where do the per-case expectations live?' → Selected: 'data/expected/libretro-refusals.ids, one name-plus-expected-calls row per case' — cheap to undo: a data file.
- [Frontend] Q: 'Extend the probe or add a binary?' → Selected: 'extend it with a --mode selector, default frame' — cheap to undo: a flag and a dispatch.
- [Frontend] Q: 'How is geometry checked?' → Selected: 'printed by --mode av and compared to the runner's own video.geometry for the same profile, not to a new ids pin' — cheap to undo: a comparison in the case.
- [Frontend] Q: 'Where do the callbacks land?' → Selected: 'a limb of the existing libretro.frame id, so no new id' — cheap to undo: an added assertion.
- [Frontend] Q: 'What names the new ids?' → Selected: 'libretro.av-info, libretro.input-drive, libretro.state, libretro.info, libretro.cases, plus the two judge ids' — cheap to undo: a rename.
- [Info] Q: 'Where does the .info live?' → Selected: 'host/libretro/, beside the module, so the stems agree' — cheap to undo: a move.
- [Info] Q: 'How is it parsed?' → Selected: 'tools/check/libretro-info.sh called once by a new runner-process.libretro.info id, awk inside the script (lever 1)' — cheap to undo: a script and an ids row.
- [Info] Q: 'What are the refusal tokens?' → Selected: 'libretro-info-missing, -blank, -unknown, -value, -version, -duplicate' — cheap to undo: a token rename.
- [Info] Q: 'How is a blank refused?' → Selected: 'by the row's own separator runs, never a whitespace split, so a blank middle cell is visible' — cheap to undo: a parse detail.
- [Info] Q: 'Is the key count pinned?' → Selected: 'yes, as a pair count, so a vocabulary that lost a word fails instead of shrinking quietly' — cheap to undo: one row.
- [Docs] Q: 'Which sections?' → Selected: 'the twelve-section order above, following docs/presenting.md' — cheap to undo: an edit.
- [Docs] Q: 'Does it need an index entry?' → Selected: 'no: there is no docs index and no step inventories docs/*.md' — cheap to undo: nothing.
- [Cost] Q: 'Which medians?' → Selected: 'all five, printed beside git rev-parse HEAD and recomputed from .planning/ci-runs.tsv (129 rows)' — cheap to undo: a command.
- [Cost] Q: 'Is the stale tests-expected=5140 in ROADMAP corrected?' → Selected: 'yes, to 5144 with a note, because the file computes 2572 x 2' — cheap to undo: an appended correction.

### Claude's Discretion
The plan may choose: the `--mode` names and the dispatch shape; the exact refusal strings beyond the two a
case greps (`the content path is not a regular file`, the grom.bin substitution line); the `.info`'s
ordering and comment style; the `libretro-info.ids` allowed-set separator (one word or a `|` set); the
snapshot-restore helper's shape; the twelve sections' exact headings; and the number and grouping of cases —
provided each token is printed from counters a reader can see, each stand-in declares its **complete**
finding-token set, and **no case can pass on a comparison of nothing**.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/ivs_libretro_probe.c` — the dlopen one-frame probe: resolves the 25 names, answers the six
  callbacks with counting stubs, counts frames/audio/polls/log levels/distinct pixel words, and takes
  `--refuse-format`. Phase 32 extends it with a mode selector and one `-- libretro-system-info` line.
- `tests/ivs_libretro_input.c` — **already `#include`s `host/libretro/ivs_libretro.c`** and links the
  `ivs_host_frame_export` OBJECT library; this is the exact recipe the refusal matrix reuses.
- `tests/ivs_libretro_shape.c` — prints the ABI shape rows from the declaration; the shape pin's source.
- `tools/check/libretro-input.sh` and `tools/check/libretro-shape.sh` — the "awk inside the script, one
  child per preset" shape `tools/check/libretro-info.sh` copies (lever 1).
- `tools/check/rights-lib.cmake` — `rights_scan_naming(paths)` with its four code prefixes (including
  `host/`), its eleven exact operator pages and its `<token> <path>` pin file.
- `tests/runner-process-tap.sh` — 4,993 lines; every libretro case is a function here, and each appends its
  token immediately after its `result` line (the `libretro-cases` view reads that adjacency).
- `data/expected/api-reasons.ids` (82 rows) — the refusal reason numbers and names, so the adapter never
  invents one.
- `data/expected/ivsn-literals.ids`, `data/expected/input-bits.ids`, `data/golden/*` — oracles that predate
  this milestone.

### Established Patterns
- Every count names the file it counts and is **recomputed, never incremented**; the eleven toy mirrors and
  the ten toy count files carry their own literals and are recomputed from their own trees.
- Every mechanism ships three artifacts: the check, a committed stand-in showing it can fail, and a
  liveness guard proving the comparison is not self-referential.
- Shell files are `sh -n` **and** `dash -n` clean; the gate is byte-identical under both shells after the
  three timing families are normalised.
- Records are appended to, never rewritten: a superseded line keeps its text and gains a dated note.
- A stand-in rejected for the wrong reason is `judge-wrong-reason` (WR-02); a stand-in declares its
  **complete** finding-token set so neither token can hide the other.

### Integration Points
- The new cases join `runner-process` (the `c-tests` step). `steps=38`, `faults=238`, `goldens=29`,
  `prefix-files=11`, `controls=420` and `claims=29 provisional=28` stay unmoved (I15); only
  `tests-expected`, `gates`/`lines`, `docs`, `rights-pinned` and `keys` move, each recomputed.
- The `.info` and `docs/libretro.md` are **non-members**: no install rule, no release asset, no
  `pkg-install-files.ids` row, `binaries-listed=0` (I16).
- `data/rights/libretro-core-info.json` (landed in Phase 31, `cleared`, `taken: "nothing"`) governs the
  authored file. It does **not** cover the field names (routed to the cleared `libretro-abi` row), the
  bytes (`exec-image`/`grom-image` stay `owner-local-only`, D-11 `not-performed`), or truth. It is cited
  unchanged; the only rights-side edit is the one `rights-pinned` pair.
- The container gate (`tools/gate-linux.sh`) must run with its log copied first (W16); `hygiene.sh --tree`
  in the gate and `hygiene.sh --history` at the boundary, incremental from the pinned baseline (W28).

</code_context>

<specifics>
## Specific Ideas

- The exit token strings are spelled in the ROADMAP and must be printed as written:
  `libretro-refusals named=6/6 intercepted=<n>`, `libretro-cases=<n>/<n>`,
  `libretro-info keys=<n>/<n> unknown=0`,
  `libretro-state roundtrip=1 determinism=1 cross-build=refused`.
- **Predicted counts at this start commit `cbf47c6c`**, each recomputed from its file, for the plan to
  re-derive at its own start commit (never copy these forward):
  - `tests-expected` **5144 → 5160** (`2572` unique ids × 2 presets; `+8 ids × 2 = +16`) — the eight are
    `libretro.refusal-matrix`, `judge.libretro-refusal-matrix`, `libretro.av-info`, `libretro.input-drive`,
    `libretro.state`, `libretro.info`, `judge.libretro-info`, `libretro.cases`.
  - `gates` **171 → 171 + k** and `lines` **502 → 502 + k** (`data/expected/important-gates.ids`; candidate
    tokens `libretro-refusals`, `libretro-info`, `libretro-state`, plus the two judge rows — `k` is the
    plan's own count, and the eleven toy mirrors and ten toy count files are recomputed from their trees).
  - `docs` **68 → 69** (`tools/check/steps/text.sh`'s `docs=`; the glossary's `doc-files=` moves likewise).
  - `rights-pinned` **4 → 5** (`data/expected/rights-pinned.ids`), `keys` **0 → 17**
    (`data/expected/libretro-info.ids`).
  - **Unmoved and printed:** `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `controls=420`,
    `binaries-listed=0`, `handoffs=9`, `claims=29 provisional=28`, `rights=22 rights-cleared=2`.
- **A defect to correct where it lives:** `ROADMAP.md`'s Phase 31 block prints `tests-expected=5140`; the
  file computes `2572 × 2 = 5144` (the two `31-REVIEW-FIX` ids × 2 presets), and `31-REVIEW-FIX.md` already
  carries 5144. The correction is an appended note, not an edit of the phase's words.
- The cost checkpoint's one line, at the phase close, names both figures:
  `priced <frozen> frozen; measured <terms>; milestone <a> + <b> + 0.08 of 5.6; levers available 1.25, taken none; ceiling decision owed: reprice or record as over`.

</specifics>

<deferred>
## Deferred Ideas

- The LibFuturo bounded read, the second-frontend decision, the `SRC-` id and rights row, `H30-1`, the
  handoff precondition case, and the milestone close — Phase 33 (`A14`), droppable by C8.
- A real-RetroArch lane in the gate — refused at review (R17); it is `H30-1`'s handoff row in Phase 33.
- A screenshot comparison — refused (R17); the fake frontend compares digests the core already produces.
- A cartridge importer (`.rom`, `.bin` + `.cfg`) — refused (D-16/D-47).
- `supports_no_game = "true"` — refused without a project-authored cartridge (C9).
- A vendored `libretro.h`, a copied constant table, or a `docs/formats/` page for the `.info` — refused
  (R17/R13).
- Run-ahead, rewind, netplay, overlays, remapping UI, shaders — out of scope (host-layer features).
- Re-pricing the 5.6 ceiling — an owner act (D-58), handed over at the milestone close as one line.

</deferred>

---

## Appended 2026-12-01, at planning (the UI-SPEC gate's false positive, recorded so the records agree)

`gsd_run check ui-plan-gate 32` answers `frontend: true` with `hasFrontendEvidence: false`,
`matchedToken: "frontend"` and `matchedLine: "### Phase 32: The Content Envelope and the Fake Frontend"`.
The match is the word **Frontend in the phase title**, and in this project that word means a **libretro
frontend** — a consumer of the `retro_*` surface — not a user interface. The phase ships a C adapter, a
test harness and one Markdown page; `GUARDRAILS-v0.7` R17 refuses overlays, remapping UI and shaders, and
the milestone's Out of Scope refuses every host-layer window. **No `UI-SPEC.md` is generated**, because a
design contract for this phase would assert a design surface the phase does not have. This is a recorded
answer, not a skipped check: if a later phase genuinely has a UI, the gate's `hasFrontendEvidence` limb is
the one to read, and this note is what a reader finds when they ask why Phase 32 has no design contract.

---

## Appended 2026-12-01, at the plan-checker's second revision (a boundary resolution, recorded so the records agree)

**`cross-build=refused` needs a resealed trailer, and the probe compiles one utility TU.** The
`libretro-state` case must be refused at `IVS_REASON_SNAP_PROFILE_PARAMS` (74), not at the trailer check
(70). A raw byte flip inside the params block trips the trailer first, because the trailer is the SHA-256
over every earlier byte (`docs/formats/ivsn-v1.md:127,218`). Reaching 74 therefore requires flipping the
params byte **and recomputing the trailer**, which needs a SHA-256. Three routes were weighed: (a) compile
`core/src/common/ivs_sha256.c` into the probe — a pure integer utility, no machine, state or runner
symbol, still `dlopen`ing the module and still including only the declaration; (b) a second SHA-256
implementation in the test — refused, "don't hand-roll" and a second copy of a pinned algorithm; (c) a
hand-written digest — refused as a copied constant table (R17). **Route (a) is taken**, and the
"links no core" clause of this file's domain section is read with that qualification: the probe links no
**machine**, which is what C4's independence argument needs, and the one utility TU is named in the plan's
must-haves, prohibitions and header note rather than absorbed. **The same case adds the adapter's third
edit:** `retro_unserialize` now passes a report and prints `IVS_REASON_<n>`, because it printed no reason
at all — which is what makes 74 an observation instead of an assertion, and is W25's rule applied to the
snapshot path. The mode additionally requires the **unresealed** flip to report 70, so a reseal that
changed nothing is refused by name rather than passing on the sealed run alone.

---

## Appended 2026-12-01, at planning completion (a tool defect, recorded rather than worked around)

`gsd_run query check.decision-coverage-plan` answers `passed: false`, `reason: could-not-parse`, `total:
null`. The cause is a **grammar mismatch, not a missing decision**: this file is a smart-discuss
`<decisions>` block, which by the smart-discuss contract carries **no `D-NN` ids** (the ids are the
planner's), while `bin/lib/decisions.cjs` extracts only `- **D-NN:**` / `- **D4-NN:**` /
`- **D-NN — title**` bullets and treats the prose `D-77`/`D-78`/`D-35` tokens in the decision text as
evidence that the block is decision-shaped. Both halves are doing what they were written to do; the two
contracts disagree. **The gate did not pass and is not recorded as passing.**

The coverage it exists to provide was provided by a different mechanism in this run, and its result is
recorded: the `gsd-plan-checker`'s `context_compliance` dimension read this file against all three plans
and **found one real gap** — the swapped-`av`-line liveness clause the judge-id decision names was absent
from 32-01 Task 3 — which the revision then added, with its proof. Two further boundary resolutions in
this file (the UI-SPEC false positive and the cross-build reseal) were checked against the plans in the
same dimension. **The lesson is booked for the next milestone**, where it belongs: either the smart-discuss
template gains phase-prefixed ids (`D32-NN`, the grammar the parser already supports) or the parser stops
treating prose `D-NN` tokens as block evidence. It is not fixed here, because changing either one is a
harness change that would need its own stand-in and its own gate-cost accounting.
