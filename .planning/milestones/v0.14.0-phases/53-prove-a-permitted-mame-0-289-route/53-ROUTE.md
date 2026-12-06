# Phase 53 Route: MAME 0.289 Preflight

- **Research observation date:** 2026-12-05
- **Disposition:** Candidate-specific refusal before checkout or build.
- **Source pin: mame0289 / d0b7160e54874fa58f553614db373d73100d5ecb / f34f02505e32c1993c6a782b6814232cbfc74e36**

## Candidate identity and evidence boundary

[OBS] Phase 53 research re-resolved the official `mamedev/mame` `mame0289` ref to annotated tag object `d0b7160e54874fa58f553614db373d73100d5ecb`, peeling to commit `f34f02505e32c1993c6a782b6814232cbfc74e36`. The official tag API reports the signature as verified, and a read-only `git ls-remote` corroborated the ref resolution. These observations establish source identity only. See [Phase 53 research](53-RESEARCH.md#summary), the [official tag ref](https://api.github.com/repos/mamedev/mame/git/ref/tags/mame0289), and the [annotated tag object](https://api.github.com/repos/mamedev/mame/git/tags/d0b7160e54874fa58f553614db373d73100d5ecb).

[OBS] Exact-tag `COPYING` describes MAME as a whole under the GPL and contains third-party notices, including component license text. The inspected Intellivision driver, cartridge loader, hand controller, CP1610 and STIC sources carry BSD-3-Clause headers. These selected files provide partial notice coverage; they are not the configuration-specific executable source or link closure. See [exact-tag COPYING](https://github.com/mamedev/mame/blob/mame0289/COPYING#L4-L18), [Intellivision driver](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/intv.cpp), [cartridge loader](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv/slot.cpp), [hand controller](https://github.com/mamedev/mame/blob/mame0289/src/devices/bus/intv_ctrl/handctrl.cpp), [CP1610](https://github.com/mamedev/mame/blob/mame0289/src/devices/cpu/cp1610/cp1610.cpp), and [STIC](https://github.com/mamedev/mame/blob/mame0289/src/mame/mattel/stic.cpp).

[CITED] The official build guide describes configuration-dependent source/object selection, optional modules, dependency discovery, and choices between bundled and system libraries. It does not provide the exact manifest for a target executable built with a specific configuration. See the [MAME 0.289 build options](https://docs.mamedev.org/initialsetup/compilingmame.html#useful-options) and the research's [preflight findings](53-RESEARCH.md#exact-tag-rights-and-dependency-preflight).

[OBS] The research inventory found Apple clang/Xcode, GNU Make, Python and an installed `sdl2-compat 2.32.70` entry discoverable through `pkg-config` and Homebrew; it found no `mame` or `mame0289` executable. These are documentation/inventory observations, not a build result or proof the selected build path works. The exact SDL package/framework implementation, selected path and applicable terms remain open. See the [research standard stack and tool inventory](53-RESEARCH.md#standard-stack).

## Failed prerequisite

First blocker: exact executable source, object, link and dependency closure, including installed SDL path terms, unresolved

[OBS] The exact configuration-specific executable's complete source/object inventory and link closure are unresolved. This includes bundled modules, actual linked system libraries/frameworks, required host dependencies, and the installed SDL implementation/path and its terms. The frozen D-106 rule stops the candidate before checkout/build whenever a use, notice or dependency term is unclear. An exact pin and selected file notices establish provenance and partial notice coverage only; they do not establish permission for the resulting executable.

[INF] Because this is the first applicable blocker, no later runtime behavior can be inferred from the inspected loader, driver, documentation, or fixture records. The route decision is specific to this official MAME pin and the authored Beacon Catch fixture; it does not generalize to another MAME revision or emulator.

## Gated questions for this branch

1. **Configuration-specific executable source and link closure — BLOCKING, unresolved.** This is the first applicable stop. The current branch is a bounded candidate-specific no-go; do not acquire, checkout, build, or run MAME to discover the closure. Reopen only after reviewing a complete exact-pin/configuration source/object/link manifest, every applicable bundled and system library license/use term/notice obligation, the actual installed SDL package/framework path and terms, and a supported installed-tool/resource plan, all before checkout/build. [Research question 1](53-RESEARCH.md#gated-questions--closed-for-the-current-preflight-branch)

2. **Authored cartridge format and conversion/address/byte order — GATED, not run, closed for this no-go branch.** These technical questions remain unknown because question 1 blocks checkout/build and runtime. Reopen only after question 1 clears in a separately resumed Phase 53 attempt; then derive and verify a scratch-only conversion from project-authored format source and guest observations. Do not substitute media. [Research question 2](53-RESEARCH.md#gated-questions--closed-for-the-current-preflight-branch)

3. **Lua controller binding and timed guest input/progress/semantic observation — GATED, not run, closed for this no-go branch.** Runtime tags, guest reads, and semantic observations remain untested. Reopen only after question 1 clears in a separately resumed Phase 53 attempt; then prove guest-sampled input, progress, semantic state, and the same-judge controls. [Research question 3](53-RESEARCH.md#gated-questions--closed-for-the-current-preflight-branch)

4. **Raw video, raw audio, and host-presentation mappings — GATED, not run, closed for this no-go branch.** Their mappings remain unavailable evidence. Reopen only after question 1 clears in a separately resumed Phase 53 attempt; assess each exposed channel independently, and keep unsupported mappings unavailable. [Research question 4](53-RESEARCH.md#gated-questions--closed-for-the-current-preflight-branch)

## Reopening evidence

Before any checkout/build, provide the reviewable exact-pin/configuration source/object/link manifest; identify every applicable bundled and system component license, use term, and notice obligation; document the acceptability and terms of the actual installed SDL package/framework path; and support the installed-tool and resource plan. The review must establish this closure without using checkout/build as a discovery step.

After that preflight clears, the cartridge mapping, authored stub startup, Lua observation, and signal-equivalence questions remain separate gates. They are not resolved by this preflight refusal and require the exact evidence described in research questions 2–4.

## Execution boundary

[OBS] Research records no MAME checkout, build, installation, conversion, or runtime. No candidate tree or candidate process was created. This route record uses only the research observations and repository-authored fixture records; no candidate media, source, raw output, or private path is retained.

[REC] Keep the candidate stopped until the conjunctive reopening evidence above is complete. Do not treat this bounded refusal as a statement that the exact candidate cannot run.
