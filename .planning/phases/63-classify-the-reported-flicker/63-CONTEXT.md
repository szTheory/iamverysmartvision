# Phase 63: Classify the Reported Flicker - Context

**Gathered:** 2026-12-10
**Status:** Ready for planning

<domain>
## Phase Boundary

Boundedly classify the reported flicker through the display path, not through title
behavior. The phase delivers a durable authored harness (four strobe guests with
hand-derived `displayed` vectors and exact register-window edges), a core-to-host
1:1 delivery proof, a pure flicker classifier with its three named controls, and a
local-only per-frame table probe. The per-title table itself is an owner act: agents
must not run the owner's EXEC/GROM or cartridges (D11 hard stop), so the title run is
recorded as handoff `H63-1 not-performed` and the title-specific classification is
`unknown`. The decision record classifies the mechanism, quantifies the frame-9
`$0020` out-of-window drop with authored guests, names the D10 resolver, and claims
no title behavior. VIS-03 stays deferred.

</domain>

<decisions>
## Implementation Decisions

### Rights boundary and the title table
- The per-frame `displayed` table is produced only by the owner, locally, from the owner's own images; it is never committed, cached, uploaded or run by CI. The phase commits the probe tool and its synthetic-report tests, not the table. Cite the reported title by its seed (`SEED-261204-q8m`), never by name in new tracked docs.
- Agents do not run owner-local games (D11 hard stop). Record `H63-1 not-performed` in `data/expected/handoffs.ids` and `docs/handoffs.md`; the title classification is `unknown` with the drop rule pre-committed and the exact owner procedure named. Never infer `same-defect` from the Phase 61 fix alone.
- Add a rights ledger row for the displayed table (`owner-local-only`, `taken: nothing`) and the `displayed-table` token; update `docs/RIGHTS.md`. The table is counts/flags only; the probe never prints bytes, digests, captures or pixels.

### Authored strobe guests (FLK-02)
- Author two project images in `fixtures/FX-diag-flicker-1/`: `flicker-vbl` (contract-2 interrupt-driven) and `flicker-edge` (contract-1 non-interrupt), selected by the controller word read at `$01FE` as `diag-stic-2` does. Four runner scenarios `diag-flicker-1-{steady,skip,late,early}.ivss` assert hand-derived `displayed` vectors and one content-vs-border pixel per frame.
- The register window is `[S_k, S_k + reg_window_ticks)`; with the shipped profile `reg_window_ticks = 8000`, write stamps are multiples of 4. Cover the exact limbs: before open `S_k - 4`, at open `S_k`, last inside `S_k + 7996`, at close `S_k + 8000` (blocked, tie rule), after close `S_k + 8004`.
- Add `stic.window.reg-edges` to `tests/stic/stic_access.c` because the runner report has no blocked-write key and the early limb's displayed vector is masked. It asserts the blocked counter and latch at each limb using the `sa_bus` seam, with every tick a relation to `p->frame_ticks`/`p->reg_window_ticks`.
- The derivation `docs/video/diag-flicker-1-derivation.md` is committed before the first run (D60-04), with the exact cycle arithmetic, vectors, pixel values and boundary table. No frame hashes as expectations.

### Core-to-host 1:1 delivery (FLK-03)
- Reuse the steady Lamp Tone idle guest and its hand-derived F-S1 plane (`data/video/frames/F-S1.frame`). Extend `tests/host/ivs_host_harness.c` with `--expect-frame <path>`: compare every delivered XRGB word against `ivs_frameppm_palette(expected_index)` for all 13 frames (frame 0 all-zero, frames 1-12 F-S1), require 13 callbacks, and report the first mismatch with frame/x/y/index/expected/got.
- Add `--flip-pixel <frame> <x> <y>` as the same-judge control: replace one delivered word with a different valid palette entry so palette membership still passes while the equality judge must fail. Wire `runner-process.host.delivery-1to1` and `runner-process.judge.host-delivery-1to1` into the existing `runner-process` suite.
- The check proves adapter fidelity (INDEX8 plane to callback XRGB), not rendering correctness; the runner idle case independently anchors the core side. Host presentation (scaling, window timing) is out of scope.

### Flicker classifier and controls (FLK-04)
- Add a pure classifier `tests/video/video_flicker.c` (counts/flags only) over an observed per-frame `displayed` vector and, in authored mode, the hand-derived expected vector. Schema: frames, blank, content, missing, blank-runs, content-runs, transitions, first/last blank, terminal-blank, pattern, match, flags.
- Decision rule per index: missing expected content -> `dropped-frame`; blank expected content with all later blank -> `stalled-transition`; blank expected content with content later -> `extra-blank`; content expected blank -> `unexpected-content`; otherwise `none`.
- Add the positive `video.flicker.steady` and three judges `video.judge.flicker-extra-blank`, `.flicker-dropped-frame`, `.flicker-stalled-transition`; each rejects exactly its named flag and reports `judge-vacuous`/`judge-wrong-reason` otherwise. Register the ids and three `video-judge mutant ... FLK-04` rows (`lines` moves, `gates` stays 175).

### Decision record and requirements (FLK-05)
- Write `docs/video/flicker-classification.md` (the committed record: method/schema, authored mechanism, drop-rule disposition, D10 resolver, handoff, current classification, no title counts/name) and a durable PROJECT.md row **D-111**. The detailed phase record is `63-DECISION.md`.
- Classification vocabulary: same defect, authentic guest intent, policy default, host presentation, unknown. `same-defect` requires zero blank frames in the owner table (drop rule) or an authored reproduction; without the owner run, the record is `unknown` with the resolver named.
- Quantify the frame-9 `$0020` census with the authored late/early guests: under the shipped display-on policy the late write is dropped (`blocked_writes 1`, frame blank) and the early twin is accepted (`blocked_writes 0`, frame displayed). Record the census as authored counts, not title counts.
- D10 resolver: `D10-VID-08` (display-latch persistence and strobe semantics), supported by `D10-VID-06` and `D10-VID-03`; D10 remains open and unperformed. Add FLK-05 to `data/expected/important-gates-excluded.ids` as a close-record-only requirement.
- FLK-02..05 are marked Complete by their evidence. FLK-01's per-title table is **not performed** by this phase; it stays Pending with handoff H63-1, and the phase records that honestly rather than claiming it.

### Decided autonomously
- [Title table] Q: Run the owner-local title table in the phase or record it as an owner handoff? → Selected: owner handoff (`H63-1 not-performed`), commit the probe and synthetic tests only — agents running owner-local games is a D11 hard stop, and the table is not committable.
- [Authored guests] Q: One image per guest or two selector images? → Selected: two selector images with four scenarios plus one in-process edge case — smaller diff, follows the `diag-stic-2` precedent, and the in-process case covers the masked early limb.
- [Core-to-host] Q: New steady guest or reuse Lamp Tone idle? → Selected: reuse the authored idle guest and F-S1 plane — it is already steady, has foreground and background pixels, and the harness already runs it.
- [Controls] Q: Runner-process mutants or a pure video-suite classifier? → Selected: pure `video` classifier with three judges — the input domain is a vector, not a scenario, and it adds no suite runtime.
- [Decision record] Q: Phase record only or phase record plus PROJECT.md row? → Selected: both, with FLK-05 excluded from the gate coverage set — the durable row is one hop from the claim ledger.
- [Requirement status] Q: Claim FLK-01 Complete from the tool or record it not-performed? → Selected: record FLK-01 not-performed with H63-1 — a tool is not a produced title table, and the project never converts an unperformed handoff into a pass.

</decisions>

<code_context>
## Existing Code Insights

### Reusable Assets
- `tests/host/ivs_host_harness.c` `--empty-poll` already loads the Lamp Tone idle images and delivers 13 frames; `data/video/frames/F-S1.frame` is the hand-derived 159x96 plane; `tests/runner/runner_exec.c` already asserts the core side.
- `tests/stic/stic_access.c` `sa_window_gmem_edges` and the `sa_bus` seam are the pattern for `stic.window.reg-edges`.
- `tests/stic/stic_disc.c` judge/stand-in pattern; `tests/video/video_judge.c` row-corruption pattern; `tests/video/video_slot.c` already exposes the per-frame `displayed` slot flag.
- `fixtures/FX-diag-gram-1/` manifest/listing pattern; `tools/asm` `ivs_asm`; `tools/pack` `ivs_pack --ivsc`; `tests/asm-tap.sh` auto-regeneration.
- `docs/owner-images.md` and its sweep-probe section; `docs/RIGHTS.md`; `data/expected/handoffs.ids`.

### Established Patterns
- Derive expectations before the first run; a frame hash is repeatability only.
- Every check has a liveness guard and a committed stand-in proving the guard can fail.
- Rights-bearing material stays in `refs/`; a hash proves identity, not rights.
- New ids register in `data/expected/tests/*.ids` in the same commit; important-gates rows use judge/mutant ids and recomputed counts.

### Integration Points
- `tests/CMakeLists.txt`, `tools/pack/CMakeLists.txt`, `tests/runner-process-tap.sh`, `tests/asm-tap.sh`, `data/scenarios/`, `data/expected/{tests,fixtures,listings,runner-scenarios,important-gates,important-gates-count,handoffs,rights}.ids`, `docs/`, `.planning/PROJECT.md`, `.planning/REQUIREMENTS.md`, `.planning/ROADMAP.md`.

</code_context>

<specifics>
## Specific Ideas

- Frame length 59,736; register window 8,000 ticks; write stamps are multiples of 4 because `access_strobe_ticks = 0` and `ticks_per_cpu_cycle = 4`; the direct `MVO R0, $0020` has access offset 6 CPU cycles.
- Steady vector: `no, yes, yes, yes`; skip: `no, yes, no, yes`; late: `no, no, yes` (frame 1 strobe at tick 67,736, blocked); early: `no, no, yes` (frame 1 strobe at tick 59,732, accepted but the displayed vector is masked; the blocked counter discriminates).
- A displayed frame shows BACKTAB word 0 pixel `(0,0) == 2`; a blank frame is border 0.
- The idle guest's F-S1 plane has no blank position; the frame-0 plane is all zero.

</specifics>

<deferred>
## Deferred Ideas

- The per-title table and title-specific verdict: owner handoff H63-1, then VIS-03.
- Death/respawn transition classification needs a permitted deterministic input schedule (VIS-03), not this phase.
- A libretro-module delivery check (beyond the shim) if FLK-05 must classify the actual RetroArch path.
- Any title-specific claim, release, package or history change.

</deferred>
