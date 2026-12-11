# v0.20.0 execution guardrails — Deck Player Preview: ES-DE, Self-Description and Release Integrity

These guardrails govern the scoped milestone. General requirements remain in
`AGENTS.md`, `.planning/AUTONOMY.md`, `.planning/ops/MILESTONE-RITUAL.md` and earlier
guardrails where this file does not narrow them. Frozen 2026-12-10; the upstream contract
is `.planning/milestones/v0.20.0-UPSTREAM-SCOPE.md`.

1. **One purpose, host-layer only.** Make the published libretro player work end to end on
   a Steam Deck through ES-DE, describe its controls/display/firmware, and make every
   prerelease provably come from a green `main` commit. Do not describe the result as
   accuracy, title support, hardware qualification, package readiness beyond the named
   player asset, or release readiness beyond the recorded decision.
2. **No core change.** No file under `core/` changes behavior; no snapshot, digest,
   golden, fault, benchmark or CMake install-package member (the 11-file archive)
   changes. A review check asserts `git diff -- core/` is empty. Any core change needs a
   recorded decision row and a new milestone. The libretro player archive may gain the
   ES-DE fragment, installer and corrected README; its membership is pinned by its own
   check.
3. **Rights row before read.** Phase 64's first commit is the four rights rows
   (`es-de-system-definitions`, `retroarch-interface`, `es-de-launch-fragment`,
   `player-install-script`) + D-113 + `data/expected/rights.ids`, and no other file. No
   ES-DE or RetroArch page is opened and no governed byte is committed before that
   commit. Reads take nothing and vendor nothing; a copied third-party comment, header or
   XML block is a rights finding.
4. **Project-authored bytes only.** The fragment, installer, remaps and README template
   are authored from element/field names, never copied. No file is named after a
   commercial title. Title names stay in tracked prose only. No EXEC/GROM image,
   cartridge, flat dump, IVSC container, manual/datasheet/overlay scan or render,
   third-party emulator binary, save state, screenshot, presented picture, trace, log,
   owner-media digest or private path enters the tree or the asset.
5. **The gate grows inside existing steps.** Add no gate step, `gate-steps` id, CI lane,
   matrix, cache, schedule, path filter or dependency. The eight gate checks land in
   preflight or the existing `c-tests` probes; the three release-only checks stay in
   `release.sh`; the full P2 rescan stays release-time (≈6,927 cpu-s, 796 s wall). Every
   new check ships with its must-fail fixture in the same commit; a fixture that does not
   fail is a finding.
6. **Frozen pins move deliberately, once.** The `.info` key pin moves 17 → 24 with the
   seven firmware spellings pinned from the bounded RetroArch read (not memory), the
   checker's `keys=<n>/<m>` pair derived from the pin, and the extra judge limb in the
   same commit. The aspect literal is replaced by an independently derived value; the old
   `159/96` value is refused by name. No other pin moves.
7. **Aspect is a presentation policy, not a claim.** If no independent derivation exists,
   pin a policy (for example DAR 4:3 from 159×96×2 lines and the NTSC raster) and record
   it as a policy. Mint no compatibility claim. Changing the owner's view on a guess is
   worse than leaving the old value with a recorded note.
8. **Fail closed on provenance.** `release.sh` refuses a tag whose commit is not an
   ancestor of `origin/main`, by name, exit 2. A failed `main` fetch is a refusal, never
   a pass. Exercise the refusal with a synthetic off-main tag whose rev-list count proves
   the commit is real. Never move or delete `v0.7.3`; the forward fix is the next patch
   from `main` (`0.7.4`).
9. **P2 is re-baselined, not re-pinned until green.** Regenerate the history pin from the
   rewritten history and require `history-scan=full` equality both ways. A stale or
   absent pair is refused by name (`history-scan-refused: …`), not a silent pass.
   Accepted rows keep their recorded disposition. A real leak not on the pin stops the
   release; the history action is owner-only.
10. **Owner checks are handoffs, never evidence.** H64-1 (Deck/ES-DE launch and
    first-run visibility), H64-2 (D-pad/disc feel and per-title playability) and H64-3
    (firmware-missing UX) are `data/expected/handoffs.ids` rows with `evidence: none`;
    `not-performed` if unperformed. The Deck check is one command at `end-of-phase`, with
    the mechanical prep done in-session. It is never a pass, never evidence, never a
    phase exit criterion, and no claim may cite it.
11. **Droppable controls stay droppable.** Phase 67 (Deck controls for the first two
    titles) is the only droppable phase. If the D-pad spike cannot reach 16 directions or
    the action set cannot be verified, use the pre-committed generic table and record the
    title remap `declared-not-run`. A title claim is never minted. The milestone goal is
    met without Phase 67.
12. **Release integrity is not droppable.** Phase 66 is a release blocker under D-112
    and cannot be dropped while the cadence continues. A blocked release records
    `READY, NOT PUBLISHED: blocked by P<n>` and ships the owner-runnable build; it never
    ships an open high finding unrecorded.
13. **Claims and package stay put.** `claims=29 provisional=28` is unmoved or a recorded
    reason exists. The library install archive still carries no shared object. The player
    asset grows from five to ten members and no other package member, version, tag or
    release asset changes except the next patch tag from `main`.
14. **Clean autonomous execution.** Cheap checks first, then the affected case, the full
    local gate, the workflow shape and the Ubuntu substance; record every hosted run and
    one efficiency entry; remove task processes, containers, scratch files and temporary
    directories (`ivs-<purpose>`) before handoff. Close only when the ritual's clean-state
    conditions are stated in the close record, `main` is green with its push row, PRs and
    issues are triaged, rulesets are dispositioned, records agree with evidence, and the
    release decision is one recomputed line.
