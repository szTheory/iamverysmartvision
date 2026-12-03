# Phase 41: MAME Candidate Feasibility

**Checked:** 2026-12-02  
**Disposition:** Candidate-specific local no-go; no comparison run  
**Requirement:** ORACLE-02

## Result

The frozen MAME-first feasibility check could not establish a reference setup in this environment because no MAME executable was available on `PATH` and the repository search found no local launcher. No MAME or jzIntv process ran, and no semantic observations or disagreements were produced. The independent comparison remains unresolved.

This is a local availability finding, not a claim that MAME or jzIntv is universally infeasible. An executable outside `PATH` may exist; this check did not scan the whole machine.

## Reproduction details

On 2026-12-02, the availability check ran:

```sh
command -v mame
command -v mame64
command -v jzintv
```

Each command returned no path. A second explicit lookup reported `mame: not found on PATH`, `mame64: not found on PATH`, and `jzintv: not found on PATH`.

The project launcher search used:

```sh
rg --files | rg -i '(^|/)(mame|mame64|jzintv)([^/]*$)'
rg -n -i 'mame(64)?|jzintv' tools docs .github .agents .codex
```

The first search found no candidate-named file. The second found historical/source references and emulator-name refusal fixtures, but no local MAME executable or launcher. The search was limited to the repository and the named project surfaces; it does not prove that no binary exists elsewhere on the machine.

## Candidate and protocol boundary

- **[OBS] MAME executable:** unavailable on `PATH`; no runtime version or machine model could be pinned.
- **[OBS] jzIntv executable:** unavailable on `PATH`; it was not evaluated as a fallback because no bounded deterministic stimulus/observation route has been demonstrated.
- **[UNK] Firmware-free boot:** untested. MAME's Intellivision driver source declares ROM sets including `exec.bin`; that source listing does not establish which exact setup the authored fixture needs or determine the rights status of any local image. See the [MAME Intellivision driver](https://github.com/mamedev/mame/blob/master/src/mame/mattel/intv.cpp), checked 2026-12-02.
- **[UNK] Mapping and stimulus:** cartridge mapping and scheduled logical-input alignment were not exercised.
- **[UNK] Semantic observations:** no machine state, video, PSG, audio, or host observation was read. There are no comparison tolerances to report because no observation pair exists.
- **[OBS] Scripting documentation:** MAME documents Lua access to machine, device, register, memory, and screen state, but also says its Lua API is not declared stable. This is documentation evidence only; no script was run. See the [MAME Lua Scripting Interface](https://docs.mamedev.org/luascript/index.html), checked 2026-12-02.

The only eligible fixture for a future attempt is the project-authored source `fixtures/FX-beacon-catch-1/beacon-catch.asm` with the committed schedule `data/scenarios/beacon-catch-objective.ivss`. No cartridge image, emulator payload, capture, or reference artifact was produced here.

## Reversal condition and future freeze

Reopen MAME only when a pre-existing, permitted executable can be identified and version-pinned, and a bounded repeatable probe demonstrates that it can run the authored fixture without prohibited firmware while accepting deterministic input and exposing named semantic observations. If a future setup requires installation, download, building, or firmware, record the necessary policy change before proceeding.

Before any future comparison, freeze the emulator/version, model, firmware role, cartridge mapping, input timing, semantic observation points, and tolerances. The comparison judge must reject missing observations and changed expectations. Keep guest state, logical input, raw video, PSG records, raw audio, and host presentation separate. Agreement between software emulators would not establish physical hardware behavior.

## Claim and gate boundary

This no-go records no independent comparison, compatibility result, or hardware claim. It adds no CI lane, test, gate, golden, dependency, emulator source, or emulator binary. The report is local documentary evidence for the ORACLE-02 infeasibility branch only.
