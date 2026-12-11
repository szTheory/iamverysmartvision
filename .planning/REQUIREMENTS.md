# Requirements: iamverysmartvision

**Defined:** 2026-12-10
**Milestone:** v0.20.0 Deck Player Preview — ES-DE, Self-Description and Release Integrity
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.

Requirements for milestone v0.20.0. Each maps to one roadmap phase. The frozen upstream
contract is `.planning/milestones/v0.20.0-UPSTREAM-SCOPE.md`; execution rules are
`.planning/ops/GUARDRAILS-v0.20.md`. Host-layer only: no core behavior, snapshot, digest,
package member, version or claim change.

## v1 Requirements

### ES-DE Launch Path

- [ ] **ESDE-01**: The player asset carries a project-authored `es_systems.xml` custom-system fragment that overrides the `intellivision` system by `<name>`, lists the `.ivsc` extension, and launches `-L %CORE_RETROARCH%/ivs_retro_libretro.so %ROM%`. The fragment is authored from element names only; no third-party XML text, comment or header is copied.
- [ ] **ESDE-02**: A project-authored `install.sh` installs the fragment, the module, `.info` and remaps under `$HOME` idempotently: a second run leaves a byte-identical file set, and `--dry-run` and `--uninstall` work. It uses POSIX `sh`, no `sudo`, no network, and refuses `HOME` unset or `/`. The release asset README's unverified "ES-DE lists `.ivsc`" sentence is corrected.
- [ ] **ESDE-03**: The four rights rows for the ES-DE and RetroArch reads and the authored fragment/installer (`es-de-system-definitions`, `retroarch-interface`, `es-de-launch-fragment`, `player-install-script`) plus D-113 land in `data/expected/rights.ids` and `docs/RIGHTS.md` **before** any governed page is opened or any governed byte is committed.

### Host Self-Description

- [ ] **DESC-01**: The generated `.info` carries the seven firmware keys (`exec.bin` required, `grom.bin` optional; spellings pinned from the bounded RetroArch docs read, not memory), `data/expected/libretro-info.ids` grows from 17 to 24 rows, and the checker's `keys=<n>/<m>` count is derived from the pin, never typed.
- [ ] **DESC-02**: `retro_set_controller_port_device` accepts `RETRO_DEVICE_ANALOG` on the disc port while keeping `RETRO_DEVICE_JOYPAD`; every other device is refused by name. All 16 disc directions read under analog and none under joypad/none.
- [ ] **DESC-03**: `SET_INPUT_DESCRIPTORS` is answered from the pinned binding table: one descriptor per `mapped` row in `data/expected/libretro-input.ids`, with matching labels, and `descriptors=<n>/<m>` printed with `m` derived from the pin.
- [ ] **DESC-04**: The display aspect is derived from width, height and `video_row_lines` under a pinned presentation policy, compared against an independently derived literal, and the old `159/96` (1.656) value is refused by name. The result is recorded as a policy, not a compatibility claim.

### Release Integrity

- [ ] **REL-01**: The P2 history pin is re-baselined after the 2026-12-09 rewrite; `history-scan=full` equals the regenerated pin in both directions, and a stale or absent pair is refused by name (`history-scan-refused: …`) instead of exiting 0.
- [ ] **REL-02**: `release.sh` refuses a tag whose commit is not an ancestor of `origin/main`, by name, exit 2; a failed `main` fetch is a refusal, never a pass. A synthetic off-main tag in a one-commit repository proves the refusal, and the rev-list count proves the commit is real.
- [ ] **REL-03**: The release asset README is generated from a tracked template, carries no unverified ES-DE claim, and is covered by the claim/naming scans; the asset's ten members and inner `SHA256SUMS` are pinned by the release-asset check.
- [ ] **REL-04**: Root `SECURITY.md` exists with the supported-version line, disclosure route, scope (core, runner, libretro module, installer), the unsigned-build/`SHA256SUMS` statement, the user-supplied EXEC/GROM statement and the no-network/no-subprocess/no-sudo statement; the Phases 60–63 retro security records exist with `threats_open: 0` or a named accepted risk, and the Phase 61 `VALIDATION.md` / Phase 60 Nyquist gap is reconciled without editing frozen records.

### Deck Controls (droppable)

- [ ] **DECK-01**: Pinned action tables for the first two titles carry provenance; every generated `.rmp` target exists in `data/expected/libretro-input.ids`; a parser check passes and `remaps=<n> targets=<n>` is printed. No file is named after a commercial title, no manual or overlay art is copied, and no title claim is minted.
- [ ] **DECK-02**: A timeboxed D-pad→disc spike records whether the 16 directions are reachable; the fallback (a generic table plus `declared-not-run` title remaps) is committed before the spike result is known. The spike is deleted once the decision is recorded.

## Future Requirements

- **VIS-02**: Title-specific geometry repair and verification, only after a permitted deterministic witness reproduces the failure under live progress and the same judge rejects omission and stall controls.
- **VIS-03**: Title-specific transition flicker, only after a permitted before/during/after sequence with independent expected display state and frame behavior.
- **ORACLE-04**: Independent emulator comparison of the project-authored Beacon Catch objective.
- **CTRL-01**: Game-aware keyboard and controller defaults beyond the pinned per-title remaps, after representative gameplay geometry is readable.
- **Save-state/audio/video rework**: Verify on the Deck first; the adapter already implements them.
- **Cartridge wrapping UX**: Beyond messages; `ivs_flatwrap` deliberately states bytes and performs no auto-detection.

## Out of Scope

| Feature | Reason |
|---------|--------|
| Any core behavior, snapshot, digest, golden, fault or install-package member change | Host-layer milestone; a core change needs its own decision row and milestone. |
| Any commercial ROM, EXEC/GROM image, manual/overlay scan, capture, digest, screenshot or title-derived expectation in the repository | Rights-bearing; `data/rights/commercial-rom.json` and the rights ledger refuse it. |
| A title claim, "supports ES-DE", "compatible" or "runs" label | Requires independent evidence and content rights; the milestone mints no claim. |
| Forking, patching or vendoring ES-DE or RetroArch | Third-party GPL projects; reads take nothing and the fragment/installer are authored. |
| Moving or deleting `v0.7.3`, rewriting history or force-pushing | Owner-only, irreversible hard stops; the forward fix is the next patch from `main`. |
| A new CI lane, gate step, matrix, cache or dependency | Existing preflight/`c-tests`/release steps carry the checks; "another copy-paste is better than another dependency." |
| D10/D11 physical measurement, owner images, PAL, `.bin/.cfg` import, Intellivision II/ECS/IntelliVoice/Sears | Separate owner and milestone gates; unchanged by this milestone. |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| ESDE-01 | 64 | Pending |
| ESDE-02 | 64 | Pending |
| ESDE-03 | 64 | Pending |
| DESC-01 | 65 | Pending |
| DESC-02 | 65 | Pending |
| DESC-03 | 65 | Pending |
| DESC-04 | 65 | Pending |
| REL-01 | 66 | Pending |
| REL-02 | 66 | Pending |
| REL-03 | 66 | Pending |
| REL-04 | 66 | Pending |
| DECK-01 | 67 | Pending (droppable) |
| DECK-02 | 67 | Pending (droppable) |
