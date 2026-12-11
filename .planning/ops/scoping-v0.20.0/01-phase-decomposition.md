# v0.20.0 — Phase decomposition and sequencing

Status: scoping input (read-only). Candidate: `.planning/ops/NEXT-MILESTONE-CANDIDATE.md`.
Recommended shape: **4 execution phases + 1 milestone close checkpoint** (the candidate's five
phases collapse to four plus a close act).

## Recommended phase shape

| # | Phase | Exit evidence | Droppable | Depends on |
|---|---|---|---|---|
| A | **ES-DE launch path** — project-authored `es_systems.xml` custom-system fragment overriding `intellivision` (`.ivsc`, `-L <core>/ivs_retro_libretro.so`), idempotent installer, asset README correction | Installer runs twice against a temp HOME with the same file set; XML parses with the expected name/extension/command; one command leaves the owner able to launch a wrapped cartridge from ES-DE; ES-DE schema rights row (`taken: nothing`) committed first; owner check `evidence: none`; no new gate step | No — critical path | Nothing; works from the checkout against the v0.7.3 asset or a local build |
| B | **Host self-description** — seven `.info` firmware keys (`exec.bin` required, `grom.bin` optional; spellings to verify), accept `ANALOG` on the disc port (keep `JOYPAD`), answer `SET_INPUT_DESCRIPTORS` from the pinned binding table, derive the display aspect under a pinned policy | `.info` pin and file agree both ways with the new key count; all 16 disc directions pass under analog and 0 under joypad/none; descriptor count/labels match the mapped rows; aspect equals the derived literal and the old `159/96` value is refused; libretro-docs rights row (`taken: nothing`); no core/package change | No — this is the "describe controls, display and firmware" half of the goal | Nothing code-wise; best validated after A |
| C | **Release integrity** — re-baseline the P2 pin after the rewrite, make a stale/absent pair fail closed, enforce tag-on-green-`main` provenance in the release path, correct the asset README's ES-DE claim, add the missing security records | `history-scan=full` equals the regenerated pin both ways; a stale/absent pair is refused by name; `release.sh` refuses a tag whose commit is not an ancestor of `origin/main`; a synthetic off-main tag is refused; root `SECURITY.md` + retro records with `threats_open: 0` or accepted risks; release asset check green; claims token unmoved | No — release blocker under D-112 | PR #93 merged and `main` green; A's asset contents |
| D | **Deck controls for the first two titles** — pinned action tables and per-title remaps for BurgerTime and Defender, D-pad→disc spike, pre-committed fallback | Tables pinned with provenance; generated `.rmp` targets all exist in `libretro-input.ids`; parser check; no copied manual/overlay art; no title claim; owner check `evidence: none` | **Yes** — the only droppable phase | A (launch path); ideally B (descriptors) and owner-confirmed geometry |
| Close | **Owner packet, triage and release** — checklist, fixed result vocabulary, asset identity binding, triage each symptom to a lead/seed/no-go, cut the next patch from `main` | Full gate green; owner check recorded `evidence: none`; release asset identity bound; claims token unmoved; release decision recorded; if blocked, the owner-runnable build is delivered and the release deferred | n/a — milestone act, never a phase exit criterion | A–D |

## Sequencing rationale

- **A first** because it is the only owner-visible Deck result that needs no C, pin or release change,
  and it settles the ES-DE schema/variable assumption before later phases build on it. [REC]
- **B second** because it is independent code-wise but needs a running frontend to validate
  descriptors/firmware/aspect; doing it after A keeps the first owner test free of a frozen-pin change. [REC]
- **C third, before D**, because C is the release blocker and is independent of controls; a dropped D
  then cannot delay the release path. The candidate puts controls before release integrity, which lets
  a conditional, owner-dependent phase sit between the critical path and the blocker. [REC]
- **D fourth and droppable** because it depends on owner-confirmed geometry and title-specific action
  facts; the milestone goal is met without it. [REC]
- **Close last as a checkpoint**, not a phase, because it depends on the owner's report and must never
  be an exit criterion (AUTONOMY §3; the candidate says the same). [OBS/REC]

## Smallest first phase

**Phase A, narrowed to the ES-DE fragment + idempotent installer + README correction.** The owner runs
one command from a checkout against the published v0.7.3 player asset (or a local build), opens ES-DE,
sees the Intellivision system with `.ivsc`, and launches a wrapped cartridge. No `.info` change, no C
change, no release. [REC]

The firmware keys are deliberately **not** in A: they are self-description, they move the frozen
17-key pin and its count, and the launch path works without them. Moving them to B makes A smaller and
keeps the first owner test free of a pin change. [REC]

## What changes from the candidate note

1. **Split candidate Phase 1**: the seven `.info` firmware keys move to Phase B; Phase A is the ES-DE
   launch path only, and "the release asset carries the files" moves to C. [REC]
2. **Fold candidate Phase 5 into a close checkpoint**, not a phase: it is conditional on the owner's
   report and must never be an exit criterion; a phase that depends on an owner act blocks autonomous
   completion. [REC]
3. **Reorder release integrity before Deck controls**: C becomes Phase 3, D Phase 4. [REC]
4. **Name the droppable phase explicitly**: Deck controls (D); the candidate does not name one. [REC]
5. **Add an opening precondition**: merge PR #93 and cut the next patch (`0.7.4`) from `main`;
   `v0.7.3` is `3acc64ea`, not an ancestor of `origin/main`, and tag deletion is a hard stop. This is
   an opening act, not a phase. [OBS]
6. **Label the aspect item a host presentation policy, not a claim**: if no independent derivation
   exists, pin a policy (e.g. DAR 4:3 from 159×96×2 lines and the NTSC raster) and record it as such;
   mint no compatibility claim. [REC]

## Risks/unknowns

- **Top risk — ES-DE schema/variable.** The custom-system XML shape and the `%CORE_RETROARCH%`-style
  variable are unverified; the candidate's [OBS] covers the bundled `es_systems.xml` and override-by-
  `<name>`, not the command variable. A wrong fragment means the owner sees no system, and A is the
  critical path. Read the ES-DE docs under a rights row and pin the fragment before planning. [UNK]
- **Seven firmware key spellings.** The existing 17 keys are `[ASSUMED]`; adding seven more without
  reading the libretro docs repeats the assumption. The gate cannot catch a wrong spelling because the
  pin is the only place a spelling enters. Read the primary docs and record the consequence. [OBS/UNK]
- **Aspect derivation.** No primary source for a 4:3 DAR was found; `159/96` is the storage aspect, not
  the display aspect. If the derivation is a policy, say so; changing the owner's view on a guess is
  worse than leaving the old value with a recorded note. [UNK]
- **Tag-on-main in the release workflow.** `release.yml` checks out the tag with a shallow clone;
  `origin/main` is not fetched, so the ancestry check needs a fetch (`fetch-depth: 0` or explicit
  `git fetch origin main`) and a `ci-parity` allowlist update. Test with a synthetic off-main tag.
  [OBS/INF]
- **P2 stale pin.** `history_compare` prints a NOTE for a pinned pair not found and exits 0 when no new
  finding exists, so a stale pin reads clean. The fix must distinguish "no findings" from "pin does not
  resolve" and refuse the latter by name. [OBS]
- **Release version.** `v0.7.3` is off-main; the next patch from `main` is `0.7.4`. The bump touches
  six files and the gate refuses skew; the CHANGELOG section must exist. [OBS]
- **Controls facts.** Per-title action names and cartridge identity may be owner-local or rights-bearing;
  the seed's "verified cartridge identity" cannot become a committed digest (D-83/D-11). Keep D
  droppable if the facts are not rights-clean or geometry is unconfirmed. [OBS/INF]
- **Gate cost.** The installer-idempotence and XML-parse checks must land as ids in an existing suite,
  not a new gate step; a new suite would be a priced scope change. [REC]
- **Owner availability.** The Deck check is `evidence: none`; the close must not turn it into a pass.
  If the owner cannot run it, deliver the owner-runnable build and defer the release. [OBS]
