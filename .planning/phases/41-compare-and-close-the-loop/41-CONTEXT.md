# Phase 41: Compare and Close the Loop - Context

**Gathered:** 2026-12-02  
**Status:** Ready for planning

<domain>
## Phase Boundary

Close the v0.9.0 playability loop by checking the project-authored Beacon Catch objective against an independent emulator if a bounded, repeatable, rights-clean setup is available. MAME is the first feasibility candidate under D-92. If no permitted local executable and reproducible setup can be established, record the specific candidate no-go, what remains unknown, and what evidence would reopen it. Reconcile ORACLE-02, EV-12, claims and handoffs with the phase evidence.

This phase is local and exploratory. Do not install, download, build, vendor, or ship MAME/jzIntv code or binaries; do not use firmware or owner/commercial images; do not add a CI lane, gate step, golden, compatibility claim, or hardware claim. A candidate no-go is a valid outcome only when its boundary and reversal condition are explicit.
</domain>

<decisions>
## Implementation Decisions

### Candidate feasibility and outcome
- Follow D-92: inspect MAME first using only what is already available locally. Do not pivot to jzIntv unless evidence establishes a bounded deterministic stimulus and observation route.
- Record MAME as a no-go for this environment because `mame` and `mame64` are not available on `PATH`, and no project-documented local launcher was found. Record that no MAME run or comparison occurred.
- Keep firmware-free boot, scheduled-input alignment and semantic observation access unknown; none was tested because no executable was available. MAME source declares Intellivision ROM dependencies, including `exec.bin`, and its Lua interface documents useful state inspection while warning that the API is not stable. These observations support caution, not a claim that every MAME configuration requires restricted firmware or cannot compare the fixture.
- Record jzIntv as not evaluated as a fallback: `jzintv` is also absent from `PATH`, and no bounded route is established. This is not a universal jzIntv infeasibility claim.
- Reopen the MAME candidate only when a pre-existing local executable can be version-pinned and shown to run the project-authored fixture without prohibited firmware, with deterministic input and semantic observations. Any installation, build, download or firmware requirement needs an explicit recorded policy change before work.

### Evidence and reconciliation
- Do not produce emulator captures, golden files, or emulator-specific payloads. Keep any future experiment task-local and outside tracked/release paths.
- Keep comparison status unresolved even though the candidate-specific feasibility check is complete. Do not treat absence on this machine as an independent comparison or compatibility result.
- Reconcile ORACLE-02 against the no-go evidence and EV-12 against the traceability, claims, handoffs, roadmap and state. Do not mint or strengthen a claim.
- No user preference remains open: the candidate order and local-only boundary are frozen by D-92, and autonomous operation delegates reversible choice among the allowed outcomes.

### Decided autonomously
- [Candidate feasibility and outcome] Q: "Can the frozen MAME-first check establish a permitted repeatable comparison in this environment?" → Selected: "Record a MAME-specific local no-go; no executable is available and no comparison ran." — This is bounded by the current machine and frozen no-install/no-firmware policy; a pre-existing pinned executable with a proven fixture route reverses it.
- [Candidate feasibility and outcome] Q: "Should jzIntv be tried as a fallback now?" → Selected: "No; record it as not evaluated because it is absent and no deterministic route is demonstrated." — This follows the frozen candidate order and can be revisited only on bounded route evidence.
</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `fixtures/FX-beacon-catch-1/` contains the project-authored objective program, source, build recipe and rights metadata.
- `data/scenarios/beacon-catch-objective.ivss` provides the bounded logical-input scenario and semantic expectations.
- Existing `runner-process` and `c-tests` paths already validate the fixture within the project emulator; this is not independent evidence.

### Established Patterns
- Keep guest state, logical input, raw video, PSG records, raw audio and host presentation distinct.
- Freeze candidate identity and semantic points before a reference run; require missing or changed expectations to fail for their intended reason.
- Keep one-off experiments local and temporary. Do not add permanent gates unless recurring value is demonstrated and a named retirement exists.

### Integration Points
- The only eligible future comparison input is the authored Beacon Catch fixture and IVSS schedule.
- Any future candidate adapter must map its observations to the scenario's named semantic checkpoints without treating rendered pixels or audio as raw project-core outputs.
- The phase's durable outputs are the candidate report and reconciled planning/claim/handoff records; the core, host adapter, package and CI inventories have no planned changes.
</code_context>

<specifics>
## Specific Ideas

The outcome is a candidate-specific “unavailable in this environment” finding, not a statement that MAME is universally infeasible. The MAME driver and scripting documentation inform the unknowns; actual boot, input and observation behavior remains untested.
</specifics>

<deferred>
## Deferred Ideas

Reconsider comparison only when a pre-existing, version-pinnable candidate and a rights-clean deterministic route are demonstrated. No firmware acquisition or emulator installation/build is authorized by this context.
</deferred>
