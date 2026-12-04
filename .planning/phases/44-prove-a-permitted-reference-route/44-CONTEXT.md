# Phase 44: Prove a Permitted Reference Route - Context

**Gathered:** 2026-12-04  
**Status:** Ready for planning

<domain>
## Phase Boundary

Determine whether the frozen jzIntv-first route can run the project-authored
Beacon Catch objective with permitted boot, GROM and cartridge media, timed
input, bounded guest progress and named observations. Record a candidate-
specific go/no-go with provenance and a reversal condition. If no permitted
route passes, defer Phase 45 and ORACLE-04 before planning that phase. This
phase adds no compatibility claim, CI lane, gate, control, golden, dependency,
installed file or release artifact.

</domain>

<decisions>
## Implementation Decisions

### Candidate identity and rights
- Use `FujiNetWIFI/jzintv` at immutable commit `fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700`; the moving `main` ref is not an executable identity.
- The pinned `COPYING.txt` is GNU GPL version 2 and the pinned README states GPL v2 or later. The local-only build route is permitted by D-97 after pin and license review. Do not distribute or place source or binaries in this repository, CI, package or release.
- The README lists a C/C++ toolchain and SDL2 development files. This host has Apple Clang, Xcode and SDL2 2.32.70 available. The native macOS makefile must use the existing `sdl2-config` setup; do not install or update system packages.
- The README identifies ordinary EXEC and GROM images as copyrighted and excluded. Use no stock, embedded mini, owner-held or other third-party firmware.

### Feasibility protocol and refusal
- Candidate roles, if a probe can be run: project-authored `boot-stub-2.exec` as the explicit EXEC-map input; a 2,048-byte zero-filled project stand-in as GROM input; and a locally generated jzIntv-supported cart image derived only from `fixtures/FX-beacon-catch-1/beacon-catch.asm` and its committed listing. The boot stub is explicitly not a standard EXEC, and zero-GROM is not a real GROM; neither is evidence of firmware compatibility. Keep all generated images in the one task-owned temporary tree.
- The input protocol is the committed `data/scenarios/beacon-catch-objective.ivss`: logical KEY_3 at tick 100,000, neutral at 160,000, KEY_9 at 220,000 and neutral at 280,000. The named guest service samples are 119,472 / 179,208 / 238,944 / 298,680 ticks, with expected port bytes `$DE` / `$FF` / `$DB` / `$FF`. Do not accept host key presses or a one-frame timing shift as equivalent.
- The bounded stops are 40,000 / 150,000 / 200,000 / 340,000 / 520,000 ticks, with the existing 10,000 ms wall cap. Discrete input and guest-state values require exact equality. The project's 56-tick instruction-boundary bound is not a reference tolerance until independently demonstrated. Keep video, PSG/audio and host presentation separate; report raw video/audio only if the candidate exposes comparable raw data.
- The pin's documented `--gui-mode` stdin interface accepts pause, quit and reset. Its debugger scripts provide CPU run/step and state-inspection commands but no timed logical-controller input. The available keyboard/controller path is interactive host input, so the frozen schedule cannot be injected at named emulated ticks through the candidate's documented interfaces. A source patch or project-linked harness is outside this phase's frozen scope.
- **No-go selected:** stop at the missing deterministic input interface. Do not build or launch jzIntv, because a successful compile or boot-only run cannot establish the required scheduled input route. Record the exact source evidence, attempted protocol (not run), missing condition and reversal evidence. Do not represent this source-level refusal as a runtime probe.
- MAME remains only a conditional alternative under the frozen scope. The current PATH eligibility check found no `mame` or `mame64`; this is not a replacement Phase 41 result. Do not search the whole machine or install MAME.

### Decided autonomously
- [Candidate identity] Q: "Which jzIntv revision is the candidate?" → Selected: "`fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700`" — an immutable pin is cheap to replace before any build or run.
- [Probe boundary] Q: "Should a source build proceed despite the missing scheduled-input interface?" → Selected: "Stop before build/run and record a candidate-specific no-go" — no code or data changes to jzIntv can restore this phase's permitted deterministic-input requirement, and building alone would add no evidence.

### the agent's Discretion
- Keep the record concise and source-backed. Preserve only the candidate pin, license/build facts and minimum scalar refusal evidence; delete the temporary checkout before phase handoff.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `fixtures/FX-beacon-catch-1/beacon-catch.asm` and its manifest contain the authored objective and rights record.
- `data/scenarios/beacon-catch-objective.ivss` and `fixtures/FX-beacon-catch-scenario-1/manifest.json` contain the frozen schedule and provenance.
- `fixtures/FX-boot-stub-2/boot-stub-2.asm` and its manifest define the project boot stub and explicitly state it is not an EXEC.
- Phase 40's verification and Phase 43's entry probe describe the project's existing progress, input and semantic-observation patterns. Their results are historical, not jzIntv evidence.

### Established Patterns
- Generated cartridge images stay in build or task scratch trees; source and schedules remain the provenance-bearing inputs.
- Keep guest progress, logical input, raw video, raw audio and host presentation as separate observations.
- A no-go must identify the candidate-specific failed prerequisite and what new evidence would reopen it.

### Integration Points
- Update active milestone records only after the phase result is established; preserve the frozen v0.11.0 upstream context and guardrails.
- Phase 45 planning is conditional and must be omitted after this no-go. Record ORACLE-04's deferral and reversal condition in the active requirements/state/roadmap records.

</code_context>

<specifics>
## Specific Ideas

Use only the frozen Beacon Catch schedule and project-authored boot/cart
sources. The jzIntv source identity is
`https://github.com/FujiNetWIFI/jzintv/commit/fe4a0c4e7314ac0f7d3aadda9a09eb1c65677700`.
The protocol's full checkpoints and media roles are specified above even
though the runtime probe is refused before execution.

</specifics>

<deferred>
## Deferred Ideas

Phase 45 and ORACLE-04 are deferred by the conditional Phase 44 no-go. Reopen
only when a permitted independent candidate exposes tick-scheduled controller
input and the named guest observations for project-authored media, or when a
newly authorized, independent route supplies equivalent evidence without
changing the frozen rights boundary.

</deferred>
