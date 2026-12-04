# Guardrails v0.10.0 — Visible Objects, Measurable Playability

**Status:** closed 2026-12-04. It superseded `GUARDRAILS-v0.9.md` for v0.10.0; prior applicable rules carry forward by citation.
**Scope:** Phases 42–43 and every agent working on v0.10.0.
**Companion:** `.planning/milestones/v0.10.0-CONTEXT.md`; requirements in `.planning/milestones/v0.10.0-REQUIREMENTS.md`.

Do not re-ask an owner question already answered by `.planning/AUTONOMY.md`, this file, or `.planning/ops/INDEX.md`. Recompute every figure from its source file. The owner selected the dormant playability seed to carry forward; the delegated milestone choice is recorded as D-93.

## 1. Carried and new rules

### 1.1 Carried forward by citation

| Rows | Source | Application |
|---|---|---|
| W1–W35, I12–I18, C8–C10, R9–R19, A12–A19 | `.planning/ops/GUARDRAILS-v0.9.md` and cited predecessors | Bind in full. In particular: independent observations and live falsifiers (W33), bounded reproduced symptoms (W34), pinned reference comparisons (W35), tracked source/IVSS and build-only outputs (A19), no unretired gate machinery (I18), and D-86's retired budget apparatus. |
| W27 and handoff rules | `.planning/ops/GUARDRAILS-v0.7.md` §1 and `.planning/AUTONOMY.md` §3 | GUI, subjective, physical or owner-held evidence stays a ledger row with `evidence: none`; it is never an automated phase exit. |
| Fixture and package rights | `.planning/PROJECT.md`, `docs/fixture-manifest.md`, `.planning/milestones/v0.10.0-scoping-3-rights-format-packaging.md` | Committed source fixture outputs in the source release need effective redistributability and explicit `release` permission. Unknown authorship stops the affected path. |
| Autonomous discussion and close | `.planning/AUTONOMY.md` §§1–4 and `.planning/ops/MILESTONE-RITUAL.md` §§5–7 | Follow the frozen phase gate, shift checks left, inspect hosted runs under D-86, and close in the required reconciled state. |

### 1.2 New v0.10.0 rules

**W36 — source-archive fixture permission is joined and live.** Every committed fixture output selected into the complete tracked-file source archive must map to an effective-yes manifest with `allowed_use.release`. The existing `manifests` path must refuse a missing permission, prove the checked selection is nonempty, and show an authorized positive. The same-checker negative must be an effective-yes committed output missing `release`; the existing unknown-committed negative remains live.

**W37 — dynamic MOB work must prove a distinct collision-to-progress gap.** Phase 43 exists only if its bounded entry differential demonstrates that a collision-to-guest-progress failure passes the existing low-level MOB/collision and Beacon Catch checks but fails the proposed same-judge objective while input consumption and visible MOB motion remain live. If that differential fails, drop Phase 43 and its requirement before planning; do not add a redundant fixture.

## 2. Opening counts and invariants

The v0.9 closing tree at the milestone opening reads `steps=38`, `controls=420`, `faults=238`, `goldens=29`, `gates=173`, `lines=511`, `test_ids=2589`, `tests_expected=5178`, `claims=29` (`provisional=28`, `established=1`), `prefix_files=11`, `binaries_listed=0`, and `handoffs=11`. These figures are recomputed from the Phase 41 gate, current source inventories and claim ledger; remeasure at every phase boundary.

Expected scoped deltas: Phase 42 adds one `PKG-07` registry line under existing `release-posture` and no unique gate name, step, fault, golden or control id. If Phase 43 survives, it adds one `PLAY-03` registry line under existing `runner-process`, two runner-process inventory ids, and four expected dev/release executions. For each Complete requirement, update the main registry and count expectation, all 10 control-overlay toy registries, the 9 existing overlay count files, and the two good-tree requirement records and count file; recompute each actual count from its own file. `important-gates-count-stale` intentionally has no local count file: adjust its `EXPECT` while preserving the deliberate registry-versus-inherited-count mismatch. No invariant may move without a same-boundary named retirement under I18/W32.

The latest-five hosted medians at opening are `cpu_s=469`, `build_s=37`, `test_s=131`, `gate_s=167`, `total_s=186`; all five totals are below 300 seconds. This is monitoring only. D-86 permits no budget, checkpoint word or per-phase cost line.

## 3. Phase acceptance bounds

| Phase | Bound |
|---|---|
| 42 — Resolve Fixture Release Use | Keep full source archive membership. The check's selected file set is nonempty and path-joined; every included committed fixture output maps to an effective-yes manifest that contains `release`. A specifically missing-release stand-in fails for that reason, an authorized positive passes, and the existing unknown-committed control remains. No next release precedes this fix. |
| 43 — Make a Moving Object Measurable (conditional) | Before planning, pass the W37 differential or drop the phase. If retained, use the existing `runner-process` CTest, 60-second watchdog, and at most 16 captured frames. Require consumed input, guest response, different MOB coordinates and raw pixels at two displayed checkpoints, nonzero collision observation, and later guest objective progress. Same-judge stand-in preserves input/motion while failing collision/result. No audio, emulator, commercial-title or hardware claim is added. |

## 4. Refusals

| Refusal | Reason |
|---|---|
| A source release while an included committed fixture lacks effective redistributability or `allowed_use.release` | W36, D-94, R3 |
| Rewriting or deleting published v0.7.1 history/artifacts to resolve the manifest mismatch | D-94 and the destructive-history hard stop |
| Phase 43 planning without the distinctness differential | W37, D-95 |
| Owner/private EXEC/GROM, commercial ROMs, captures, or third-party firmware in Git/gates/CI | R3, D11, A19 |
| MAME/jzIntv code/binaries, firmware or a CI emulator lane | No permitted repeatable comparison path or recurring value yet |
| A new gate step/fault/golden/control without a named I18 retirement | I18 |
| D10 physical measurement or D11 owner-local image run as acceptance | Existing owner hard stops |
| Any hosted cost budget/checkpoint apparatus | D-86; only one row per hosted run and one review above 300 seconds |

## 5. Retarget and close order

Each phase plan pins its start commit and recomputes relevant counts, inputs, rights, deltas and owner-only observations. Each summary records actual before/after results and names its local temporary/resource cleanup. Follow `.planning/milestones/v0.10.0-scoping-5-guardrails-autonomy.md` for the milestone-specific checklist and the close checklist in `.planning/ops/MILESTONE-RITUAL.md` §7.
