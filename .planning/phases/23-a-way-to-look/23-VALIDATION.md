---
phase: "23"
slug: "a-way-to-look"
# status lifecycle: draft (seeded by plan-phase) → validated (set by validate-phase §6)
# audit-milestone §5.5 distinguishes NOT-VALIDATED (draft) from PARTIAL (validated + nyquist_compliant: false) (#2117)
status: draft
nyquist_compliant: false
wave_0_complete: false
created: "2026-11-28"
---

# Phase 23 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `ctest` + the project's TAP shell suites + the `tools/gate.sh` step/control runner |
| **Config file** | `tests/CMakeLists.txt` (suite registration), `tools/gate.sh` (step order), `tools/check/run-controls.sh` (controls) |
| **Quick run command** | `cmake --build --preset dev --target ivs_present && sh tests/runner-process-tap.sh "$PWD" build/dev/runner/ivs-run build/dev/tools/pack/ivs-pack build/dev/images Debug build/dev/tools/flatwrap/ivs-flatwrap build/dev/host/libivs_retro.so build/dev/tests/ivs_host_harness build/dev/tools/inspect/ivs-inspect build/dev/tools/present/ivs-present` |
| **Full suite command** | `sh tools/gate.sh` (measured this session: `gate-time total=82`, `gate-cpu user=148.91 sys=145.27`) |
| **Estimated runtime** | ~82 s full gate; ~5 s for the one suite plus a control |

---

## Sampling Rate

- **After every task commit:** `cmake --build --preset dev --target ivs_present` + the one affected suite (`sh tests/runner-process-tap.sh …` for a present id, `sh tools/check/run-controls.sh` for a control) + the cheap consistency steps (`files`, `manifests`, `integrity`, `important-gates`)
- **After every plan wave:** `sh tools/gate.sh`, both shells sequentially and compared (lesson 33)
- **Before `/gsd:verify-work`:** Full suite must be green, plus the two verify-block probes (the page's ancestry, `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` empty)
- **Max feedback latency:** 90 seconds (the full gate)

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 23-01-01 | 01 | 1 | TOOL-10 (criterion 1) | — | the page is frozen alone, before any tool path exists | verify-block probe | `git log --diff-filter=A --format=%H -- docs/presenting.md` → one sha; `git ls-tree -r --name-only <sha> \| grep -c '^tools/present/'` → 0; `git merge-base --is-ancestor <doc> <first tool commit>` → 0 | ❌ W0 (the page) | ⬜ pending |
| 23-02-01 | 02 | 2 | TOOL-10 (criterion 2) | T-23-01 | three in-tree spellings refused, the `refs/` positive succeeds, the two files written | process id | `runner-process.present.neg.present-output-tree` (positive limb in the same id) | ❌ W1 | ⬜ pending |
| 23-02-01 | 02 | 2 | TOOL-10 (criterion 2) | T-23-01 | an existing path is refused and left byte-identical | process id | `runner-process.present.neg.present-output-exists` | ❌ W1 | ⬜ pending |
| 23-02-01 | 02 | 2 | TOOL-10 (criterion 2) | T-23-01 | any name not ending `.ppm`/`.wav` is refused | process id | `runner-process.present.neg.present-output-extension` | ❌ W1 | ⬜ pending |
| 23-02-02 | 02 | 2 | TOOL-10 (criterion 3) | T-23-02 | the artifact imports no `ivs_runner_*`; the predicate fires on `ivs-run` and stays quiet on `ivs-flatwrap`; `nm` is non-empty and carries an `ivs_` name | process id | `runner-process.present.link-closure` | ❌ W1 | ⬜ pending |
| 23-02-02 | 02 | 2 | TOOL-10 (criterion 3) | T-23-03 | the two owner-content blocks name exactly five options; `frame-ppm-user-content` precedes `ex_create` | process id (static source assertion) | `runner-process.present.d31-non-regression` | ❌ W1 | ⬜ pending |
| 23-02-02 | 02 | 2 | TOOL-10 (criterion 3) | T-23-02 | no positional argument, `--help` names the six options, every printed token is named in the page and vice versa | process id | `runner-process.present.surface` | ❌ W1 | ⬜ pending |
| 23-02-02 | 02 | 2 | TOOL-10 (criterion 3) | — | no file under `runner/` changed across the phase | verify-block probe | `git diff --name-only <phase-21-close> <phase-23-close> -- runner/` prints nothing | ✅ existing | ⬜ pending |
| 23-02-03 | 02 | 2 | TOOL-10 (criterion 4) | T-23-04 | the rights row parses, is in `rights.ids`, its `item` is verbatim in `docs/RIGHTS.md`, `rights-pinned` stays 4/4, both tokens are refused where planted | control | `rights-presented-owner-art` (`CHECK files`; `EXPECT FAIL rights-token: presented-art tools/present/…`) | ❌ W1 | ⬜ pending |
| 23-02-04 | 02 | 2 | TOOL-10 (criterion 5) | — | the binary is absent from the 11-file prefix | in-step selftest | `pkg-install` `present-absent` (planted `bin/ivs-present` → `pkg-inventory-extra: bin/ivs-present`) | ❌ W1 | ⬜ pending |
| 23-02-04 | 02 | 2 | TOOL-10 (criterion 5) | — | the binary is absent from a release archive | `release-assets` case | `present-unlisted-member` (extensionless `bin/ivs-present` → `release-assets-extra-member`, with the two negative limbs required not to fire) | ❌ W1 | ⬜ pending |
| 23-02-04 | 02 | 2 | TOOL-10 (criterion 5) | — | the new sources are compiled and listed | `c-build` control | `c-build-unlisted-present-source` (overlay `tools/present/extra.c` → `FAIL c-build-unlisted-source: tools/present/extra.c`) | ❌ W1 | ⬜ pending |
| 23-02-04 | 02 | 2 | TOOL-10 (criterion 5) | — | no frame, audio, trace or disassembly artifact is tracked; no new extension, no new ignore line; `steps=38`, `faults=238`, `goldens=29`, `prefix-files=11`, `handoffs=9`, `claims=29`, `provisional=28` | the gate's own pass line | `sh tools/gate.sh` — token-by-token comparison against the plan's predicted string | ✅ existing | ⬜ pending |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [ ] `docs/presenting.md` — the page itself, frozen alone in wave 1 (plan 23-01). Nothing else in the phase may exist in that commit.
- [ ] `tools/present/{CMakeLists.txt,present.c,present_run.c,present.h}` — wave 2.
- [ ] `data/expected/tests/runner-process.ids` — the new `present.*` ids, same commit as their cases.
- [ ] `data/expected/pkg-selftests.ids`, `data/expected/release-assets-selftests.ids`, `data/expected/controls/runner-hygiene.ids`, `data/expected/controls/rights.ids` — one new case/control name each, same commit.
- [ ] `data/rights/presented-owner-art.json` + `data/expected/rights.ids` + `docs/RIGHTS.md` + `tools/check/rights-lib.cmake`'s page list — one commit (W17).
- [ ] `tools/check/controls/_good/tree/CMakeLists.txt` (the ninth `file(WRITE …)`) + `tools/check/controls/_good/tree/tools/present/good.c`.
- [ ] `data/expected/important-gates.ids` (+ `important-gates-count.ids`) and the toy registry pair + the toy `.planning/REQUIREMENTS.md` — one commit, together with the TOOL-10 flip.
- [ ] `tools/check/integrity.cmake`'s C pattern gains `present`.
- Framework install: none — `ctest`, the TAP suites and the gate already exist.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| An operator looks at a picture and listens to a sound | TOOL-10 | A person's judgement of a picture or a sound is never evidence (criterion 1's own sentence), and no committed check may read a presented file | Outside CI, on the operator's own images under `refs/`: build `ivs_present`, run `ivs-present --exec <image> --grom <image> --frames 2 --frame-out refs/a.ppm --audio-out refs/a.wav`, open both, then delete them. This is `H16-2`, already a handoff row — it is **not** an exit criterion and no claim rests on it |

*Every other phase behavior has automated verification.*

---

## Validation Sign-Off

- [ ] All tasks have `<automated>` verify or Wave 0 dependencies
- [ ] Sampling continuity: no 3 consecutive tasks without automated verify
- [ ] Wave 0 covers all MISSING references
- [ ] No watch-mode flags
- [ ] Feedback latency < 90s
- [ ] `nyquist_compliant: true` set in frontmatter

**Approval:** pending
