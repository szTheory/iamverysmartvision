---
phase: "57"
slug: "derive-and-freeze-a-corrected-source-bound-public-witness-fo"
plan: "02"
status: complete
created: "2026-12-08"
---

# Phase 57 — Preservation and Repo-Hygiene Verification

This record confirms that the Phase 57 gate work (Plan 57-01) did not disturb Phase 55's
ordinary-content behavior and that the repository is clean. It does not re-run or re-judge the
feasibility gate; the disposition it confirms is the frozen one in
[57-FEASIBILITY.md](57-FEASIBILITY.md).

**Bound disposition:** `feasibility_status: passed` — the corrected source-bound witness passed
one bounded ordinary-content positive and all four same-judge controls (57-01). This verification
confirms preservation only and never rewrites that verdict.

## Task 1 — Phase 55 ordinary-content behavior is preserved

**Command:**

```sh
IVS_TEST_OUT_DIR="$(mktemp -d)" IVS_TEST_NONCE=none \
  ctest --preset dev -R '^runner-process$' --output-on-failure
```

`IVS_TEST_OUT_DIR` is the same variable the project's own gate step
(`tools/check/steps/c-tests.sh`) sets before invoking `ctest`. The `runner-process.libretro.av-info`
case compares the module's answered geometry against the runner's own report at
`$IVS_TEST_OUT_DIR/runner/demo-lamp-tone-pass.report`, which the scenario cases write during the
same run. With the directory set, the run is clean: **200 executed, 3 skipped, 0 failed**; the
three skips are the pre-existing Release-only static variants of the Debug preset, not Phase 55
cases.

The Phase 55 cases, unchanged in definition from the v0.16.0 close, all pass:

| Case | Phase 55 meaning | Result |
|---|---|---|
| `runner-process.libretro.null-path-refusal` | Exact-null content path refused; no file or directory access | ok |
| `runner-process.libretro.lamp-tone-no-content` | Ordinary-content launch of the project demo (Lamp Tone) | ok |
| `runner-process.libretro.lamp-tone-no-files` | No file-system or system-directory access during the run | ok |
| `runner-process.libretro.lamp-tone-content-reload` | Ordinary-content unload/reload lifecycle and refusal behavior | ok |

The full result line was `# suite=runner-process executed=200 skipped=3 failed=0`, and the CTest
summary was `100% tests passed out of 1`. No test, CTest registration, CMake file, probe, or
production source file was edited to obtain this result; the run used the clean `dev` preset
(`build/dev`), not the disposable scratch tree.

## Task 2 — Repo hygiene and verification finalization

**Working tree.** `git status --porcelain` showed exactly one entry:

```text
 M .planning/state.json
```

That delta is the pre-existing GSD orchestrator state change (milestone/phase pointer), which
this phase neither authored nor stages. No tracked modification exists outside the Phase 57
planning artifacts: no production source, authored fixture (`fixtures/FX-beacon-catch-1/`), IVSS,
profile, palette, `runner/frame_export.c`, `tools/pcm/ivs_refpcm.c`, `host/libretro/ivs_libretro.c`,
or recurring test file was modified by Plan 57-01 or 57-02.

**Scratch and generated content.** The Plan 57-01 disposable scratch root (the `mktemp -d` tree
holding `feasibility.sh`, the driver/capture TU and the sanitized `build/`) is gone: no
`feasibility.sh` exists under `/tmp` or `/private/tmp`, and no `$phase57_scratch` directory
remains. No generated `.ivsc`/`.exec` image, capture, log, or scratch system directory is tracked
(`git ls-files` returns no `.ivsc`/`.exec` entries). The temporary `IVS_TEST_OUT_DIR` created for
this verification was removed after the run.

**Verdict records.** `57-FEASIBILITY.md` is tracked (`git ls-files --error-unmatch`) and non-empty
(`test -s`), and `57-ORACLE.md` is likewise tracked and non-empty. `57-NO-GO.md` is correctly
absent: the gate passed, so the no-go branch does not apply.

**Whitespace.** `git diff --check` reported no errors.

## Cost disposition (guardrail 12)

The Phase 57 feasibility work is **local-only and disposable**. No CI lane, gate step, or package
member was added. The positive and the four controls ran in a sanitized local build tree and were
removed at handoff; this verification re-ran only the existing `runner-process` regression in the
standard `dev` preset. Recurring coverage of the corrected Beacon Catch objective is a later-phase
decision that may begin only from the `feasibility_status: passed` verdict recorded here and in
[57-FEASIBILITY.md](57-FEASIBILITY.md); it is not admitted by this plan.

## Result

Phase 55's ordinary-content behavior is preserved, the repository is clean, the disposable scratch
and generated content are removed, and the frozen `passed` disposition is confirmed without
alteration. This verification does not mark a no-go as passed.
