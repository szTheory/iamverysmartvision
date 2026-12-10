---
phase: 63-classify-the-reported-flicker
plan: 05
subsystem: testing
tags: [flicker, owner-local-probe, rights-ledger, handoff, decision-record, important-gates]

requires:
  - phase: 63
    plan: 01
    provides: the hand-derived displayed vectors, the four diag-flicker scenarios and their registry rows
  - phase: 63
    plan: 02
    provides: stic.window.reg-edges and the same-helper judge stic.judge.reg-window-edges
  - phase: 63
    plan: 03
    provides: runner-process.host.delivery-1to1 and runner-process.judge.host-delivery-1to1
  - phase: 63
    plan: 04
    provides: video.flicker.steady and the three video.judge.flicker-* judges
provides:
  - tools/flicker-probe.sh, the owner-local, counts-only per-frame displayed probe with a CI-safe classify mode
  - five synthetic reports under tests/flicker/reports and five runner-process cases plus a stand-in judge
  - data/rights/displayed-table.json, the rights row and inventory entry
  - docs/video/flicker-classification.md and .planning/phases/63-.../63-DECISION.md
  - docs/handoffs.md H63-1 and the pinned handoff ledger entry
  - PROJECT.md D-111 and the FLK-02..05 important-gates registrations
affects: [63]

actuals:
  tokens: 13500
  tasks: 3
  commits: 3
  plan_head_before: ba36e989
  plan_head_after: 4eeabc5c

tech-stack:
  added: []
  patterns:
    - "Owner-local probe in the disc-sweep shape: mode-scoped CI refusal (run mode only), physical-parent refs/ containment for images and output, skip 77, fixed bounds, temp scenario outside the tree"
    - "A synthetic-report grammar refuses a real runner report by construction: first line ivsr 3, last line report.end <n> with n the lines before it, and only step.<k>.assert.<j> ... got <yes|no|-> lines between"
    - "One classification rule in two implementations checked against each other: the pure C classifier and the probe's awk classify mode print the same schema and named flag"
    - "A same-check stand-in judge: fp_classify_check is the one check the classify case and the judge case run, so suppressing the named flag is judge-vacuous and reporting another is judge-wrong-reason"

key-files:
  created:
    - tools/flicker-probe.sh
    - tests/flicker/reports/steady.report
    - tests/flicker/reports/extra-blank.report
    - tests/flicker/reports/dropped-frame.report
    - tests/flicker/reports/stalled-transition.report
    - tests/flicker/reports/malformed.report
    - data/rights/displayed-table.json
    - docs/video/flicker-classification.md
    - .planning/phases/63-classify-the-reported-flicker/63-DECISION.md
  modified:
    - tests/runner-process-tap.sh
    - data/expected/tests/runner-process.ids
    - data/expected/rights.ids
    - docs/RIGHTS.md
    - docs/owner-images.md
    - docs/handoffs.md
    - data/expected/handoffs.ids
    - tools/check/steps/claims.sh
    - tools/check/controls/_good/tree/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-disposition/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-duplicate/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-extra/overlay/data/expected/handoffs.ids
    - tools/check/controls/claims-handoff-id-missing/overlay/data/expected/handoffs.ids
    - data/expected/important-gates.ids
    - data/expected/important-gates-count.ids
    - data/expected/important-gates-excluded.ids
    - .planning/PROJECT.md
    - .planning/REQUIREMENTS.md
    - .planning/ROADMAP.md

key-decisions:
  - "The probe's classify mode is a second implementation of the pure classifier, checked against it on the five synthetic reports; it is never applied to an owner run, because a real runner report cannot satisfy the synthetic grammar."
  - "The FLK-02 and FLK-03 important-gates rows landed in the records commit, not the later flip commit, because those requirements were already Complete from plans 63-02/63-03 and a Complete requirement with no row is important-gates-complete-uncovered; the final five rows still total lines 530."
  - "H63-1 is pinned as not-performed in claims.sh and its good/overlay control fixtures move in the same commit, so the pinned set (thirteen ids) cannot drift from the ledger."
  - "The title verdict is unknown with a frozen drop rule (zero blank frames closes same-defect; a blank frame or transition cluster re-opens VIS-03), and the Phase 61 fix alone is explicitly not evidence."
  - "FLK-01 stays Pending: the phase commits the probe and synthetic tests, but the per-title table is the owner act H63-1 and is never converted to a pass."

requirements-completed: [FLK-04, FLK-05]

coverage:
  - id: P1
    description: "tools/flicker-probe.sh writes a per-frame displayed table from the owner's own images in 16-frame batches, refusing CI in run mode and any image or output outside refs/ by physical path, with --frames bounded to 1..4096."
    requirement: FLK-01
    verification:
      - kind: integration
        ref: "IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$' (flicker-probe.ci-refusal, .output-tree, .bound)"
        status: pass
    human_judgment: false
  - id: P2
    description: "Classify mode reads only a named synthetic report, prints the same schema and named flag as the pure classifier, and refuses a malformed report with one `fail report` line and exit 1."
    requirement: FLK-01
    verification:
      - kind: integration
        ref: "runner-process.flicker-probe.classify and runner-process.judge.flicker-probe-wrong-reason"
        status: pass
    human_judgment: false
  - id: P3
    description: "The rights ledger, H63-1 handoff, decision record, PROJECT D-111 and the FLK registrations land with a green full gate."
    requirement: FLK-05
    verification:
      - kind: gate
        ref: "sh tools/gate.sh (PASS steps=38/38 controls=420/420 gates=175 lines=530)"
        status: pass
    human_judgment: false
---

# Phase 63 Plan 05: The Owner-Local Probe, the Records and the Requirement Close Summary

The flicker mechanism is classified and quantified with committed evidence and the owner-local probe is added and contained; the per-title verdict stays `unknown` because agents cannot run an owner-local game (D11), so FLK-01 is recorded honestly as the handoff H63-1 not-performed while FLK-04 and FLK-05 close by their own evidence.

## What Was Built

- **`tools/flicker-probe.sh`** — the owner-local probe. Run mode refuses `CI`/`GITHUB_ACTIONS`, requires every image and the output under `refs/` by physical path (literal, `..` and symlink spellings answer the same), bounds `--frames` to 1..4096, batches at most 16 frames per run, and writes only `frame <k> displayed <yes|no|->` rows. Classify mode reads one named synthetic report, is CI-safe, prints the classifier's schema and named flag, and fails closed with one `fail report` line.
- **Five synthetic reports** under `tests/flicker/reports/`: steady, extra-blank, dropped-frame, stalled-transition and malformed (image-free test inputs).
- **Five runner-process cases** plus the stand-in judge wired into `tests/runner-process-tap.sh`, with the ids registered in `data/expected/tests/runner-process.ids`: `flicker-probe.ci-refusal`, `.output-tree`, `.bound`, `.classify`, and `judge.flicker-probe-wrong-reason`.
- **Rights**: `data/rights/displayed-table.json` (`owner-local-only`, `taken: nothing`, tokens chosen to occur in no tracked doc), the `data/expected/rights.ids` entry and the `docs/RIGHTS.md` row.
- **Operator page and packet**: `docs/owner-images.md` "The flicker probe" and `docs/handoffs.md` "## H63-1" with the frozen drop rule; `data/expected/handoffs.ids` H63-1 and the pinned `claims.sh` lists.
- **Records**: `docs/video/flicker-classification.md` and `.planning/phases/63-classify-the-reported-flicker/63-DECISION.md`, classifying the mechanism, naming `D10-VID-08` (supported by `D10-VID-06`/`D10-VID-03`), recording the frame-9 `$0020` census as authored counts only, and stating the title verdict `unknown`; `.planning/PROJECT.md` D-111 with the drop-rule reversal.
- **Requirement close**: FLK-04 and FLK-05 flip to Complete with three `video-judge` rows and the FLK-05 close-record-only exclusion; FLK-02/FLK-03 rows land under existing gate names. The count is recomputed, never incremented: `gates 175`, `lines 530`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] FLK-02/FLK-03 gate rows moved into the records commit**
- **Found during:** Task 2's `sh tools/gate.sh`
- **Issue:** FLK-02 and FLK-03 were already Complete from plans 63-02/63-03, so the `important-gates` step reported `complete-uncovered` for them at the records commit; Task 3's "add five rows" could not make Task 2 green because the FLK-04/FLK-05 rows name requirements still Pending until Task 3.
- **Fix:** appended the two resolvable rows (`stic-windows mutant stic.judge.reg-window-edges FLK-02`, `host mutant runner-process.judge.host-delivery-1to1 FLK-03`) and recomputed the count (175/527) in Task 2; Task 3 then added the three FLK-04 rows and moved `lines` to 530. The final registry and count match the plan's target.
- **Files modified:** `data/expected/important-gates.ids`, `data/expected/important-gates-count.ids`
- **Commit:** 8663e37f

**2. [Rule 2 - Missing critical functionality] Pinned handoff set's control fixtures updated with H63-1**
- **Found during:** Task 2's `sh tools/gate.sh`
- **Issue:** adding H63-1 to `HANDOFF_IDS`/`HANDOFF_DISP` made the claims step's good tree and three overlay controls report a spurious `missing id H63-1` (and two `control-forbidden-token` failures).
- **Fix:** added `H63-1 not-performed evidence: none` to the good tree and the disposition/duplicate/extra/missing overlay ledgers; each control's own planted defect remains its sole finding.
- **Files modified:** the five `tools/check/controls/.../handoffs.ids` fixtures
- **Commit:** 8663e37f

**3. [Rule 2 - Required convention] `[nc]` waivers on five lines flagged by the text tripwire**
- **Found during:** Task 2's `sh tools/gate.sh`
- **Issue:** the R1 claim-word tripwire matched the word `runs` in the new operator/handoff prose and in the schema line listing `blank-runs`/`content-runs`.
- **Fix:** appended the established `[nc]` waiver to those five prose lines; no claim word was rephrased into a claim.
- **Files modified:** `docs/handoffs.md`, `docs/video/flicker-classification.md`
- **Commit:** 8663e37f

## Authentication Gates

None.

## Verification

- `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` — 100% pass, including all five flicker-probe ids.
- `awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids` → `gates=175 lines=530`.
- `sh tools/gate.sh` → `gate: PASS steps=38/38 controls=420/420 ... claims=29 ... handoffs=13 ... rights=25 ... gates=175 lines=530`, run green after the records and again after the flips.

## Known Stubs

None.

## Threat Flags

None beyond the plan's threat model. The probe's run mode prints only counts and flags, its classify mode accepts only the synthetic grammar, and no case supplies an owner image.

## Self-Check: PASSED

- `tools/flicker-probe.sh`, the five reports, `data/rights/displayed-table.json`, `docs/video/flicker-classification.md` and `63-DECISION.md` exist.
- Commits 6825263e, 8663e37f and 4eeabc5c are ancestors of HEAD.
