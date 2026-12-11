# v0.20.0 downstream guardrails and autonomous execution

**Scoping decision 5 of 5** for the milestone ritual (`.planning/ops/MILESTONE-RITUAL.md` §4.5), drafted 2026-12-10. [OBS] Read: `NEXT-MILESTONE-CANDIDATE.md`, `AUTONOMY.md`, `MILESTONE-RITUAL.md`, the `PROJECT.md` Decision Register (D-110..D-112), `STATE.md`, `ROADMAP.md`, `RETROSPECTIVE.md`, `ops/INDEX.md`, `data/expected/handoffs.ids`, `data/claims.json`. This file freezes downstream rules; it mints no requirement and decides no product question.

## Definition of done

The milestone is done when all of these are true and stated in one close record. [REC]

1. **Boundary held.** No file under `core/` changes behavior; no snapshot, digest, golden, fault or CMake install-package member (the 11-file archive) changes; `claims=29 provisional=28` is unmoved or a recorded reason exists. The libretro player archive may gain the ES-DE fragment, installer and corrected README; its membership is pinned by its own check. [OBS: STATE, D-112]
2. **Phase 1.** A clean temp `HOME` runs the documented install twice with the same file set; the custom-system fragment parses with the expected name, `.ivsc` extension and `-L %CORE_RETROARCH%/ivs_retro_libretro.so`; the `.info` carries the seven firmware keys and its key count is derived, never quoted. [OBS: `libretro-info.ids:56-60`]
3. **Phase 2.** All 16 disc directions read under `RETRO_DEVICE_ANALOG`, zero under joypad/none; `SET_INPUT_DESCRIPTORS` answers one descriptor per mapped row; the aspect equals an independently derived literal and the old `159/96` is refused by name. [OBS: `ivs_libretro.c:400-410,694-713`]
4. **Phase 3.** Both action tables are pinned with provenance; every generated `.rmp` target exists in `libretro-input.ids`; the parser check passes; the D-pad spike's fallback is pre-committed.
5. **Phase 4.** `history-scan=full` equals the regenerated pin in both directions; a stale or absent pair is refused by name; `release.sh` refuses a tag whose commit is not an ancestor of `origin/main`; root `SECURITY.md` and the Phases 60–63 retro records exist with `threats_open: 0` or accepted risks. [OBS: 75 pin rows, 0 resolve; `v0.7.3` peels to `3acc64ea`, not an ancestor of `origin/main` — recomputed 2026-12-10]
6. **Owner and release.** The owner check is one command and one handoff row (`evidence: none`); the release decision is one recomputed line; the clean-state close below holds.
7. **No new gate step by default.** A new check lands inside an existing `libretro`/`release-assets` step; a new step needs a measured distinct recurring failure class at useful cost (AUTONOMY §3–4). [REC]

**Every phase plan must carry:** a retarget line naming the merged files and `file:line` it read (never this candidate doc); its requirement IDs; its must-pass control and must-fail stand-in; the sentence "host-layer only — no core change" and the file list it may touch; its verification split (automated / throwaway / handed off); and its ledger row (decision, handoff, debt) in the same commit. [OBS: lesson pattern, RETROSPECTIVE; AUTONOMY §3]

## Per-phase guardrails

| Phase | Must not | Must-have control | Drop / pivot rule |
|---|---|---|---|
| 1. ES-DE launch path | Copy ES-DE's full `es_systems.xml` or any third-party XML/text; ship the release README's "ES-DE lists `.ivsc`" sentence before verifying it; write into a real `$HOME` from a check; add a dependency | Install twice into a temp `HOME` → identical file set; XML parses with expected name/extension/command; `.info` key count derived; negative: a fragment that does not override by `<name>` fails | If the pinned ES-DE's custom-system override cannot work, ship the documented manual copy step and record the fragment `declared-not-run`; never patch or vendor ES-DE |
| 2. Self-description | Change core or public API; silently retune the aspect; accept analog on non-disc ports; link libm | 16/16 analog and 0 joypad/none; descriptor count/labels match the mapped rows; independent aspect literal; old value refused; negative descriptor row with no bit | If a real frontend ignores `SET_INPUT_DESCRIPTORS` or analog on the disc, keep the JOYPAD path and record the descriptor answer `declared-not-run`; no fabricated descriptors |
| 3. Deck controls | Commit manual/overlay art or title-derived expectations; mint a title claim; copy a community remap; require a title to run the check | Tables pinned with provenance; `.rmp` targets exist in the pin; parser check; negative target absent from the pin | If the D-pad spike cannot reach 16 directions or the action set cannot be verified, use the pre-committed generic table and record the title remap `declared-not-run` |
| 4. Release integrity | Rewrite history, move/delete the `v0.7.3` tag, force-push (hard stops); re-pin until green; claim P2 clean without a fresh full scan; ship an open high finding unrecorded | Pin equality both ways; stale/absent pair refused by name; synthetic off-main tag refused; `SECURITY.md` threats dispositioned | Not droppable while the cadence continues (D-112). A real leak stops the release; the history action is owner-only; deliver `READY, NOT PUBLISHED: blocked by P2` |
| 5. Deck check and release | Make the owner report a phase exit criterion or evidence; tag off-main; publish an asset whose `SOURCE-REVISION.txt` ≠ the tag commit | Full gate green; owner row `evidence: none`; asset identity check; claims token unmoved; one release line | If blocked, ship the owner-runnable build and defer; close `READY, NOT PUBLISHED: blocked by P<n>` |

## Owner checkpoints vs autonomous

- **Autonomous:** discuss → plan → execute → verify per phase; local gates and hosted runs; PR/merge; the P2 re-baseline; `SECURITY.md`; release prep; the tag and `gh release` through the delegated flow (AUTONOMY §1); PR #93 triage. [OBS]
- **Owner only (hard stops):** the Deck run; any history rewrite or force-push; deleting a published tag or release; D10/D11 physical measurement and owner images; paid services; "Intellivision" in a package/product/repo name. [OBS: AUTONOMY §1]
- The Deck check is `end-of-phase`, **one command**, with the mechanical prep (extract, wrap) done in-session; it is a handoff row (`handed-off` or `not-performed`), never a pass, never evidence, never a phase criterion (AUTONOMY §3; D-110/D-111). [OBS/REC]

## Clean-state close checklist

The ritual's §7 conditions, plus this milestone's items, all stated in the close record: [REC]

- `main` green at the merge commit with an `event=push` row in `.planning/ci-runs.tsv`; clean tree; one worktree; no stashes; no stray unmerged phase branches.
- PR #93 merged or dispositioned; issues triaged to zero or each recorded.
- Rulesets read with ids `28169379` / `28169381` or recorded not applied.
- Records reconciled: REQUIREMENTS traceability, STATE, ROADMAP archive, one CI-EFFICIENCY entry per run, RETROSPECTIVE lessons, ACCEPTED-DEBT for every deferral, every handoff row dispositioned (`H63-1`, `H30-1`, the new Deck H-id; D10/D11 unchanged).
- Stale-text sweep: the ES-DE sentence, the P2 pin count, the `.info` key count, `v0.7.3` off-main (recorded; forward fix only), PR #93.
- P2 and the claim count recomputed, never quoted; release decision one line; containers/processes/temp removed (`ivs-<purpose>`).

## Reversal triggers

| Trigger | Response |
|---|---|
| Deck report shows a core defect (blank frame, wrong geometry, audio stall) | Stop host work; open a core milestone; this milestone does not fix core behavior [REC] |
| ES-DE custom systems unavailable or the override fails on the pinned version | Manual install + documented steps; never fork ES-DE [REC] |
| P2 finds a real leak not on the pin (credential, private path, PII) | Release stops; history action owner-only; forward fix only [OBS: AUTONOMY §1] |
| Analog or descriptors unsupported in the pinned frontend | Keep JOYPAD; record the version boundary and `declared-not-run` |
| The `.info` key reversal moves `keys=`/`gates`/`lines` | Re-derive in the same change, or record accepted debt [OBS: `libretro-info.ids` note] |
| Tag-on-main refuses the current path because `v0.7.3` is off-main | Next patch from `main`; never move the immutable tag [OBS] |
| A real high security finding | Fix or record accepted risk; never ship it unrecorded |
| A new check costs more than its recurring value | Decline it (AUTONOMY §3–4) [REC] |

## Risks

1. **Top: host-only boundary erosion.** A Deck symptom or an ES-DE gap tempts a core edit, or a descriptor fix becomes an API change. Guard: a review check that `git diff -- core/` is empty, and any core change needs a recorded decision row and a new milestone. [REC]
2. The owner report becomes evidence or an exit criterion (the D-110/D-111 pattern). Guard: handoff row `evidence: none`; one command. [OBS/REC]
3. P2 re-baseline becomes "re-pin until green". Guard: both-ways equality; stale/absent refused by name; the accepted rows keep their disposition.
4. ES-DE prose corrected but the generated release README still ships the old sentence (`tools/release.sh:252`). Guard: correct before the tag; assert the asset README content. [OBS]
5. A gate step sneaks in for XML/descriptor checks. Guard: existing steps only; a new step needs measured value.
6. `SECURITY.md` retro records for Phases 60–63 expand scope. Guard: record accepted risk, never silence (ritual §7). [OBS: RETROSPECTIVE carried items]
7. PR #93 and the off-main `v0.7.3` reconciled by prose instead of a forward fix. Guard: a recorded disposition plus the next patch from `main`.
