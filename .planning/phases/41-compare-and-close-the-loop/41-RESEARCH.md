# Phase 41: Compare and Close the Loop - Feasibility Research

**Date:** 2026-12-02  
**Purpose:** Assess whether the frozen MAME-first candidate can provide a local, bounded, rights-clean comparison without installing, downloading, building, or vendoring emulator code or firmware.

## Finding

- **[OBS] Local availability:** `command -v mame`, `command -v mame64`, and `command -v jzintv` returned no executable. The repository contains no documented local MAME launcher. No emulator was started.
- **[OBS] MAME capability:** MAME documents Lua interfaces for inspecting device state, CPU registers and memory, and for reacting to events. The same official documentation says the Lua API is incomplete and not declared stable ([MAME Lua Scripting Interface](https://docs.mamedev.org/luascript/index.html)).
- **[OBS] ROM boundary:** MAME's Intellivision driver source declares several ROM sets, including an `exec.bin` load ([MAME Intellivision driver](https://github.com/mamedev/mame/blob/master/src/mame/mattel/intv.cpp)). The source declaration does not establish which exact system configuration the authored fixture would need or the rights status of any local image.
- **[INF] Feasibility:** Under the phase's no-install/no-build/no-firmware boundary, this environment has no available MAME instance that can be pinned or run. No repeatable comparison path is established. Whether the fixture can boot without restricted firmware, accept the same scheduled input, and expose the required semantic observations remains untested.
- **[REC] Outcome:** Record MAME as a candidate-specific local no-go: no executable on `PATH`, no documented launcher found, and no comparison run. Keep jzIntv “not evaluated as a fallback,” because it is also absent and no deterministic route has been demonstrated. Do not add a gate, golden, claim, or emulator artifact.
- **[UNK] Reversal evidence:** Reopen only if a pre-existing executable can be version-pinned and a bounded probe demonstrates a rights-clean run of the authored fixture with deterministic input and named semantic observations. A need for installation, build, download or firmware requires an explicit policy change first.

## Alternatives considered

| Option | Benefits | Costs and risks | Disposition |
|---|---|---|---|
| Run a local MAME comparison | Could provide independent semantic evidence | No executable is available; boot, input and observation seam are unknown | Not possible under current local state |
| Record a bounded MAME no-go | Satisfies the frozen infeasibility exit and preserves unknowns | Does not compare behavior; PATH lookup cannot prove global absence | Recommended; phrase narrowly and retain reversal condition |
| Acquire/build a candidate | Could enable a future probe | Violates current boundary and could introduce firmware/rights or maintenance obligations | Out of scope |
| Switch to jzIntv | Could be an alternate implementation | No executable or demonstrated deterministic route; would skip the frozen first candidate without evidence | Not evaluated now |

## Lens review

- **Architecture / hardware:** no independent machine process means no semantic comparison; nothing here establishes physical behavior.
- **QA / evidence:** record the non-run clearly and do not label missing observations as disagreements.
- **Rights / security:** stay within the authored fixture and current rights boundary; the driver ROM list is a caution, not a legal conclusion.
- **CI / operations:** keep this exploratory and local; no recurring pinned value has been measured.
- **Integration / API:** a future run must freeze the executable version, model, firmware role, cartridge map, input timing, observation points and tolerances before interpretation.
- **Product / DX:** a narrow no-go preserves useful next-step information without implying that the requirement was compared successfully.

## Adversarial review

The local PATH lookup may miss an executable outside `PATH`, and the public MAME source may change. Therefore this report claims only what was observed locally and cites the official docs/source used on the report date. The stronger reversal is to identify a pre-existing binary, pin its version and prove a rights-clean fixture route. No conclusion is drawn about universal MAME or jzIntv feasibility.
