# Phase 58: Rebuild and Re-derive the Module Objective Case - Context

**Gathered:** 2026-12-09
**Status:** Ready for planning

<domain>
## Phase Boundary

Convert the passed but disposable v0.17 Phase 57 module-driven Beacon Catch witness into a committed, source-derived, reproducible case, and perform the opening records act. Deliverables: (1) the opening records act — the P2 census, the owner packet, the appended `57-ORACLE.md` citation note, and the `57-VALIDATION.md` reconcile, plus the record that the owner-authorized history rewrite was executed; (2) a committed `--mode objective` in `tests/ivs_libretro_probe.c` with a committed source-cited witness ids file and a committed shell wrapper; (3) one bounded ordinary-content positive and four fresh-session controls, each rejecting exactly its named predicate; (4) two corrupted-expectation stand-ins; (5) the fixed wrapper exit-code path under `set -u`. Exit: committed source plus a digest-bound receipt, or a bounded no-go if the witness cannot be reproduced. No claim, package, release, version, tag, dependency or fast-gate-registration change. Placement (fast gate / local / scheduled) is Phase 59, not this phase.
</domain>

<decisions>
## Implementation Decisions

### Opening records act
- The P2 census is one committed file, `58-P2-CENSUS.md`, recording the four `(token, short-SHA)` pairs — `hygiene-history-home-path` at `50a2e75893`, `1742dc1c27`, `0f82586a87` and `39858f8414` — the reachability note (all four are ancestors of the pre-rewrite `origin/main`), the one historical relative path `.planning/phases/47-localize-missing-playfield-geometry/47-UI-REVIEW.md`, a current-tree-clean note, a description (never a quotation) that the matched text is an absolute home path containing a personal user name, and the distinction that the `--all` scan also reaches unpublished local branches so the census is a main-only subset. No matched text, no absolute path, no digest of owner material. **Reversibility:** reversible — appended records only.
- The census also records that the owner-authorized history rewrite was executed on 2026-12-09 (local `git filter-repo --replace-text /tmp/ivs-replace.txt`, all branches and `main` force-pushed after temporarily lifting ruleset `28169379` and classic `main` protection, both restored), with the pre-rewrite backups named, and a fresh post-rewrite check note. It does not claim P2 is cleared beyond what a fresh check shows.
- The owner packet is a tracked section inside `58-P2-CENSUS.md`, not a separate file. It names the three lawful dispositions — accept the published occurrence (release stays blocked until accepted), authorize the rewrite (performed 2026-12-09), or request a GitHub Support purge (external, not guaranteed) — and states each consequence and the decision-register evidence expected (a recorded choice with no name, path or matched text). It performs no history action. It adds one handoff row `H18-1 handed-off evidence: none` to `data/expected/handoffs.ids`.
- The `57-ORACLE.md` citation defect is fixed by an **appended** note only (lesson 21), never an edit: the `ticks_per_cpu_cycle` value is cited to `data/profiles/intv-2609-ntsc-family-p1.json:87-96` (value 4, `tag: inference`, conflict C8, decision D2). The frozen oracle bytes and their digest are not changed.
- `57-VALIDATION.md` is reconciled by an **appended** closing note recording the frozen `feasibility_status: passed` verdict and that this phase's committed case supersedes the disposable validation; the draft record is not rewritten.
- The executed rewrite is recorded in `PROJECT.md`'s decision row (status `executed`, new tip SHA, backup paths) as the first commit of the phase, so "complete and recorded" holds before any case work.

### Committed case and driver
- A new `--mode objective` is added to the committed `tests/ivs_libretro_probe.c`, with `--objective-ids <path>` (the witness ids file) and `--objective-role <positive|suppressed-action|beacon-stall|video-blank|audio-blank>`. The C never embeds an expected value and never reads `57-FEASIBILITY.md` or `57-ORACLE.md`; it compares observations against the ids file only.
- The witness ids file is `data/expected/libretro-objective.ids`. Every value carries a `file:line` citation to the authored fixture/listing, the unchanged IVSS, the profile, the palette or the converter. The file is frozen with a SHA-256 digest before the first run.
- The shell driver is a committed, standalone `tests/libretro-objective.sh`. It runs the five roles through the probe with a per-child watchdog (armed before the run, timeout marker written before TERM, child reaped), aggregates verdicts, and exits 0 only on a full positive pass with all four controls rejecting at their named predicates. It is not registered in `data/expected/tests/runner-process.ids`, not added to `tests/CMakeLists.txt` as a recurring case, and not given a `# -- libretro-objective` suite token in this phase.
- The case id is reserved as `runner-process.libretro.objective` for the report lines and for Phase 59's eventual registration.

### Gate registration timing
- Phase 58 keeps the case local and out of the fast gate. Registration in the recurring `runner-process` suite — the inventory row, the `# -- libretro-objective` token, and the `tests-missing` / `tests-unlisted` / `judge-wrong-reason` / `libretro-cases` promotion controls — is Phase 59's outcome (ROADMAP Phase 59 criterion 3; 57-VALIDATION Wave 0: "no recurring test/CMake/probe edit until the gate passes; if it passes, a later phase decides recurring coverage and cost"). The pre-committed cost rule must decide admission before the case runs in every gate.

### Re-derivation
- Every expected value is re-derived from the authored `fixtures/FX-beacon-catch-1` source and listing, the unchanged `data/scenarios/beacon-catch-objective.ivss`, `data/profiles/intv-2609-ntsc-family-p1.json`, `runner/frame_export.c` and `tools/pcm/ivs_refpcm.c`, with `file:line` citations, before reading the Phase 57 receipt. The re-derivation commit is proved an ancestor of the first run, and the ids digest is frozen before it. The Phase 57 receipt is corroboration only and never sets an expected value.
- The frozen predicate, liveness bound, named failure reasons, frame/sample windows, tolerances and all four controls are preserved byte-for-byte; a rebuild that cannot reproduce them exits a bounded no-go rather than inventing a new predicate.

### Controls and corrupted expectations
- Four fresh-session controls run through the same judge: `suppressed-action` (KEY_9 withheld at runs 4-5; reject at `score`), `beacon-stall` (scratch `beacon-frozen` cart from `beacon_to_bottom: MVII #1, R2` to `CLRR R2`; reject at `beacon-move`), `video-blank` (zero only the observer's recorded XRGB payload after real validation/counting; reject at `initial`), and `audio-blank` (zero only the observer's recorded PCM payload; reject at `pcm-tone`). Each keeps liveness and the unaffected lane live.
- Two corrupted-expectation stand-ins, because there are two content lanes: a scratch copy of the ids file with slot-1 catcher-top `00228822` changed to `00228823` (must fail at `initial`) and a scratch copy with the PCM tone range narrowed (must fail at `pcm-tone`). In each, the remaining predicates still pass, proving the comparator reads expectations rather than echoing observations.

### Wrapper and exit-code fix
- The Phase 57 `set -u`/subshell defect (a `hung` flag assigned inside command substitution and unbound in the parent) is fixed by initialising watchdog state in the parent and never relying on a variable assigned inside a subshell. The wrapper's `self-control` mode runs synthetic reports: a synthetic all-pass positive plus four correctly rejecting controls exits 0, and a synthetic forced rejection (or a control rejecting at the wrong first predicate) exits non-zero, all under `set -u`.

### Records
- The phase exits with `58-RECEIPT.md`, digest-bound: the positive line, the four control lines, the ids digest, the probe/module/image digests, the corrupted-expectation results, and the wrapper self-control result. Generated `.ivsc`/`.exec` images, captures, logs and scratch system directories stay in the build tree or a per-task temporary directory and are never tracked or packaged.
- No package member, version, tag, release asset, dependency, compatibility claim or claim-ledger movement. The module and `.info` stay build-only and uninstalled.

### Decided autonomously
- [Gate timing] Q: "Register the case in the fast-gate suite now or keep it local until Phase 59?" → Selected: "Keep local in Phase 58; Phase 59 registers or records non-promotion" — one inventory row to add/remove, and both 57-VALIDATION Wave 0 and ROADMAP Phase 59 criterion 3 put registration after the cost decision.
- [Case id] Q: "What id does the case carry?" → Selected: "runner-process.libretro.objective" — a string used in report lines and one eventual inventory row.
- [Probe interface] Q: "How does the driver reach the probe?" → Selected: "New --mode objective with --objective-ids and --objective-role" — probe flags are internal to the committed harness.
- [Witness file] Q: "Where do source-cited expectations live?" → Selected: "data/expected/libretro-objective.ids, frozen by digest" — a committed data file, digest re-taken if edited.
- [Driver script] Q: "Where does the shell wrapper live?" → Selected: "Committed tests/libretro-objective.sh, standalone" — folded into runner-process-tap.sh on admission or edited in place.
- [P2 census] Q: "One file or several?" → Selected: "One 58-P2-CENSUS.md carrying the census and owner packet" — a records file of appended notes.
- [Handoff row] Q: "Where does the owner packet handoff live?" → Selected: "H18-1 handed-off evidence: none in data/expected/handoffs.ids" — one ledger row.
- [Oracle citation] Q: "How to fix the ticks_per_cpu_cycle citation?" → Selected: "Append a note citing data/profiles/intv-2609-ntsc-family-p1.json:87-96; never edit the frozen record" — appended text in its own commit.
- [57-VALIDATION] Q: "How to reconcile it?" → Selected: "Append a closing note recording the frozen pass and Phase 58 supersession" — appended text; the record is not rewritten.
- [Rewrite record] Q: "Where to record the executed rewrite?" → Selected: "Update the PROJECT.md decision row to executed, with new tip SHA and backup paths" — a records edit, revertible.
- [Corrupted expectation] Q: "How many stand-ins?" → Selected: "Two scratch ids copies (video lane and PCM lane), each failing its named predicate" — scratch files under the temp dir.
- [Receipt] Q: "What artifact does Phase 58 exit with?" → Selected: "58-RECEIPT.md, digest-bound, plus committed source" — a records file.

### Claude's Discretion
None — no question was delegated with "you decide".
</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/ivs_libretro_probe.c` already has `probe_ids` and `probe_table` parsers, a `--mode` dispatcher (`frame|av|input|state|demo-*`), and a per-mode verdict pattern. The new `objective` mode reuses these.
- `tests/runner-process-tap.sh` already carries the watchdog (`run_one`), the `beacon_make_source_variant`/`beacon_build_source_variant` mutation helpers (including `beacon-freeze` at `beacon_to_bottom:`), and the `result`/`why` case idiom. The committed driver reuses the same watchdog pattern.
- `tests/CMakeLists.txt` builds the module, the probe, and the `ivs_images` targets; the `beacon-catch.ivsc` and `boot-stub-2.exec` generated images already exist in the build tree.
- `data/expected/tests/runner-process.ids` is the suite inventory (17 `runner-process.libretro.*` ids today); `data/expected/handoffs.ids` holds the handoff rows.

### Established Patterns
- One case = a block that prepares inputs, runs the probe via the watchdog, parses exact tokens, and calls `result <id>`; a missing probe/module is `not ok` with a reason, never a skip.
- Expected values live in `data/expected/*.ids` and are compared, never embedded in C.
- Self-controls drive a scratch copy of the input through the same judge to prove the judge can fail (the `self_control_run` idiom).

### Integration Points
- The new mode joins the probe's usage/dispatch; the driver joins the test tree as a committed script; Phase 59 will wire the driver into `runner-process-tap.sh` and the inventory if the cost rule admits it.
- The census and owner packet join the phase records; the `H18-1` row joins `data/expected/handoffs.ids`.
</code_context>

<specifics>
## Specific Ideas

- Preserve the frozen witness exactly: slot-1 `(35,48)=0x00228822`, `(91,48)=0x0022AAAA`; slot-2 catcher-move; slot-3 beacon-move; slot-4/7 score `0x00AA22AA`; PCM 3,190=`0`, 4,292∈[8738,8958], 4,295∈[-1267,-1047], stereo equal; 8 runs/polls/video callbacks/audio batches of 801 frames (6,408 total); width 159 / height 96 / pitch ≥ 636; `memory_view=0`.
- Judge predicate order is frozen: liveness/bounds → delivery → slot-1 initial → slot-2 catcher-move → slot-3 beacon-move → slot-4/7 score → PCM (prescore, tone, stereo last).
- The `beacon-frozen` mutation is the existing unique recipe at `beacon_to_bottom:` `MVII #1, R2` → `CLRR R2`; the authored fixture is never modified.
</specifics>

<deferred>
## Deferred Ideas

- Registration in the recurring `runner-process` fast gate, the `# -- libretro-objective` token, and the `tests-missing` / `tests-unlisted` / `judge-wrong-reason` / `libretro-cases` promotion controls — Phase 59.
- Any release, tag, version, package member, claim or dependency change — out of scope.
- Independent accuracy, hardware, title or raw STIC/PSG evidence — the case is a regression guard only.
</deferred>
