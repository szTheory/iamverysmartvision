# Next milestone candidate — synthesized by the milestone ritual (2026-12-10)

**Status:** candidate, not yet scoped. Run the ritual's step 4 (five-lens upstream scoping pass) and then `/gsd-new-milestone` before execution.

## Recommended milestone

**v0.20.0 — Deck Player Preview: ES-DE, Self-Description and Release Integrity**

**Goal:** Make the published libretro player work end to end on a Steam Deck through ES-DE, with a frontend that can describe its controls, display and firmware, and with every prerelease provably coming from a green `main` commit whose P2 pin and security records are current. Host-layer only: no core behavior, snapshot, digest, package member or claim change.

**Why this and not a core-accuracy milestone:** the owner's critical path is the Deck/ES-DE player. The four-lens fan-out found the blockers are at the host and release layers; the core is deterministic, fast (~70x realtime) and its snapshots/audio already work. The title verdict stays deferred under VIS-03.

## Phase shape (proposed; refine in the scoping pass)

| # | Phase | Exit evidence | Gate |
|---|---|---|---|
| 1 | **ES-DE launch path and first-run visibility** — project-authored `es_systems.xml` custom-system fragment overriding `intellivision` with `.ivsc` and `-L %CORE_RETROARCH%/ivs_retro_libretro.so`, an idempotent install script, and the seven `.info` firmware keys (`exec.bin` required, `grom.bin` optional) | Installer runs twice against a temp HOME with the same file set; XML parses with the expected name/extension/command; `.info` checker prints the new key count; the release asset carries the files; owner check `evidence: none` | Host-only; rights rows for the ES-DE/RetroArch schema reads (`taken: nothing`) committed first; no new gate step |
| 2 | **Host self-description and correctness** — accept `RETRO_DEVICE_ANALOG` on the disc port (and keep `JOYPAD`), answer `SET_INPUT_DESCRIPTORS` from the pinned binding table, derive the display aspect from width/height/`video_row_lines` under a pinned policy | Probe cases for all 16 disc directions under analog and 0 under joypad/none; descriptor count/labels match the mapped rows; aspect equals an independently derived literal and the old 1.656 value is refused | Existing `libretro` probe/shape/input/info checks; no new gate step; no core change |
| 3 | **Deck controls for the first two titles** — pinned action tables and per-title remaps for BurgerTime and Defender, with a D-pad→disc spike and a pre-committed fallback | Tables pinned with provenance; generated `.rmp` targets all exist in `libretro-input.ids`; parser check; owner check `evidence: none` | No title claim; no copied manual/overlay art; host-layer only |
| 4 | **Release integrity** — re-baseline the P2 history pin after the rewrite, make a stale pin fail closed, enforce tag-on-green-`main` provenance in the release path, correct the unverified ES-DE claim in the asset README, and add the missing security records | `history-scan=full` equals the regenerated pin both ways; a stale/absent pair is refused by name; `release.sh` refuses a tag whose commit is not an ancestor of `origin/main`; a synthetic off-main tag is refused; root `SECURITY.md` + retro records with `threats_open: 0` or accepted risks | P2/P1/D-112/P3/P7; tag deletion is a hard stop, so the forward fix is the next patch from `main` |
| 5 | **Owner Deck check, triage and release** — checklist, fixed result vocabulary, asset identity binding, triage each symptom to a lead/seed/no-go, cut the next patch from `main` | Full gate green; owner check `evidence: none`; release asset check; claims token unmoved; release decision recorded | Release gate unchanged; if blocked, deliver the owner-runnable build and defer the release |

Phase 5 is conditional on the owner's report; it must never be a phase exit criterion. Phase 4 is a release blocker and cannot be dropped if the cadence continues.

## Deferred

- Save-state/audio/video rework (verify on the Deck first; the adapter already implements them).
- Cartridge wrapping UX beyond messages (`ivs_flatwrap` deliberately states bytes; no auto-detection).
- The remaining controller shortlist, two-player beyond port sampling, VIS-02/VIS-03, ORACLE-04, core accuracy, D10/D11, PAL, `.bin/.cfg` import.

## Rolling roadmap rows

| Horizon | Candidate | Gate |
|---|---|---|
| **Near** | v0.20.0 Deck Player Preview: ES-DE, Self-Description and Release Integrity | Host-only; P2/P1/D-112; rights rows for schema reads; no claim/package/core change |
| Mid 1 | Playability feedback automation (SEED-261202-0ih) | Reproducible trigger + independent expectation + same-judge live failure control |
| Mid 2 | Remaining controller shortlist (SEED-261204-pqj) | Verified cartridge identity + permitted manual facts + pinned action table + owner check |
| Mid 3 | VIS-02/VIS-03 permitted visual witness | Permitted deterministic witness + independent geometry/frames + live omission/stall controls |
| Mid 4 | ORACLE-04 independent comparison | Permitted pinned candidate accepts the committed schedule and exposes bounded guest observations |
| Long | Accurate deterministic core; reproducible host integration; release readiness | D10/D11; a real consumer; P2/rights/package/`main` |

## Evidence carried in

- [OBS] ES-DE `resources/systems/linux/es_systems.xml` (master, fetched 2026-12-10) lists `.bin .BIN .int .INT .rom .ROM .7z .7Z .zip .ZIP` and launches `freeintv_libretro.so`; no `.ivsc`, no ivs core. ES-DE supports `$HOME/ES-DE/custom_systems/es_systems.xml` overrides by `<name>`.
- [OBS] `host/libretro/ivs_libretro.c`: analog read at ~400-403, device refusal at ~704-713, aspect `159/96` at ~689-695, five env commands at ~596-637.
- [OBS] `data/expected/libretro-input.ids`: all bindings port 0; the disc is the left analog pair; the D-pad is the side buttons.
- [OBS] `data/expected/libretro-info.ids:56-60`: firmware keys omitted; the "seven more keys" reversal is named.
- [OBS] `data/expected/hygiene-history-pinned.ids`: 74 pairs, 0 resolve after the 2026-12-09 rewrite; `tools/release-readiness.sh` exits 0 on stale pairs.
- [OBS] `v0.7.3` = `3acc64ea`, not an ancestor of `origin/main`; the release workflow runs only `release.sh --publish` (no P2, no tag-on-main check).
- [OBS] `tools/release.sh` README says ES-DE lists `.ivsc`; that is unverified and false for the bundled system.

## Next steps

1. Run the ritual's five-lens upstream scoping pass (phase decomposition, gate cost/evidence durability, rights/format/packaging, verification strategy, downstream guardrails).
2. Freeze the phase shape, decision rows, requirements and roadmap; run `/gsd-new-milestone`.
3. Merge the open v0.19.0 PR first (it is green) so the next tag can come from `main`.
