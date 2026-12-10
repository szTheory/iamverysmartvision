# Phase 63: Classify the Reported Flicker - Research

**Researched:** 2026-12-10
**Domain:** Intellivision STIC display-path evidence, authored CP1610 guests, libretro adapter delivery, pure test classifiers
**Confidence:** HIGH on repository seams and registration rules; MEDIUM on authored-guest timing feasibility; LOW on any title behavior (deliberately unknown)

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- The per-frame `displayed` table is produced only by the owner, locally, from the owner's own images; it is never committed, cached, uploaded or run by CI. The phase commits the probe tool and its synthetic-report tests, not the table. Cite the reported title by its seed (`SEED-261204-q8m`), never by name in new tracked docs.
- Agents do not run owner-local games (D11 hard stop). Record `H63-1 not-performed` in `data/expected/handoffs.ids` and `docs/handoffs.md`; the title classification is `unknown` with the drop rule pre-committed and the exact owner procedure named. Never infer `same-defect` from the Phase 61 fix alone.
- Add a rights ledger row for the displayed table (`owner-local-only`, `taken: nothing`) and the `displayed-table` token; update `docs/RIGHTS.md`. The table is counts/flags only; the probe never prints bytes, digests, captures or pixels.
- Author two project images in `fixtures/FX-diag-flicker-1/`: `flicker-vbl` (contract-2 interrupt-driven) and `flicker-edge` (contract-1 non-interrupt), selected by the controller word read at `$01FE` as `diag-stic-2` does. Four runner scenarios `diag-flicker-1-{steady,skip,late,early}.ivss` assert hand-derived `displayed` vectors and one content-vs-border pixel per frame.
- The register window is `[S_k, S_k + reg_window_ticks)`; with the shipped profile `reg_window_ticks = 8000`, write stamps are multiples of 4. Cover the exact limbs: before open `S_k - 4`, at open `S_k`, last inside `S_k + 7996`, at close `S_k + 8000` (blocked, tie rule), after close `S_k + 8004`.
- Add `stic.window.reg-edges` to `tests/stic/stic_access.c` because the runner report has no blocked-write key and the early limb's displayed vector is masked. It asserts the blocked counter and latch at each limb using the `sa_bus` seam, with every tick a relation to `p->frame_ticks`/`p->reg_window_ticks`.
- The derivation `docs/video/diag-flicker-1-derivation.md` is committed before the first run (D60-04), with the exact cycle arithmetic, vectors, pixel values and boundary table. No frame hashes as expectations.
- Reuse the steady Lamp Tone idle guest and its hand-derived F-S1 plane (`data/video/frames/F-S1.frame`). Extend `tests/host/ivs_host_harness.c` with `--expect-frame <path>`: compare every delivered XRGB word against `ivs_frameppm_palette(expected_index)` for all 13 frames (frame 0 all-zero, frames 1-12 F-S1), require 13 callbacks, and report the first mismatch with frame/x/y/index/expected/got.
- Add `--flip-pixel <frame> <x> <y>` as the same-judge control: replace one delivered word with a different valid palette entry so palette membership still passes while the equality judge must fail. Wire `runner-process.host.delivery-1to1` and `runner-process.judge.host-delivery-1to1` into the existing `runner-process` suite.
- The check proves adapter fidelity (INDEX8 plane to callback XRGB), not rendering correctness; the runner idle case independently anchors the core side. Host presentation (scaling, window timing) is out of scope.
- Add a pure classifier `tests/video/video_flicker.c` (counts/flags only) over an observed per-frame `displayed` vector and, in authored mode, the hand-derived expected vector. Schema: frames, blank, content, missing, blank-runs, content-runs, transitions, first/last blank, terminal-blank, pattern, match, flags.
- Decision rule per index: missing expected content -> `dropped-frame`; blank expected content with all later blank -> `stalled-transition`; blank expected content with content later -> `extra-blank`; content expected blank -> `unexpected-content`; otherwise `none`.
- Add the positive `video.flicker.steady` and three judges `video.judge.flicker-extra-blank`, `.flicker-dropped-frame`, `.flicker-stalled-transition`; each rejects exactly its named flag and reports `judge-vacuous`/`judge-wrong-reason` otherwise. Register the ids and three `video-judge mutant ... FLK-04` rows (`lines` moves, `gates` stays 175).
- Write `docs/video/flicker-classification.md` (the committed record: method/schema, authored mechanism, drop-rule disposition, D10 resolver, handoff, current classification, no title counts/name) and a durable PROJECT.md row **D-111**. The detailed phase record is `63-DECISION.md`.
- Classification vocabulary: same defect, authentic guest intent, policy default, host presentation, unknown. `same-defect` requires zero blank frames in the owner table (drop rule) or an authored reproduction; without the owner run, the record is `unknown` with the resolver named.
- Quantify the frame-9 `$0020` census with the authored late/early guests: under the shipped display-on policy the late write is dropped (`blocked_writes 1`, frame blank) and the early twin is accepted (`blocked_writes 0`, frame displayed). Record the census as authored counts, not title counts.
- D10 resolver: `D10-VID-08` (display-latch persistence and strobe semantics), supported by `D10-VID-06` and `D10-VID-03`; D10 remains open and unperformed. Add FLK-05 to `data/expected/important-gates-excluded.ids` as a close-record-only requirement.
- FLK-02..05 are marked Complete by their evidence. FLK-01's per-title table is **not performed** by this phase; it stays Pending with handoff H63-1, and the phase records that honestly rather than claiming it.

### Decided autonomously
- [Title table] Q: Run the owner-local title table in the phase or record it as an owner handoff? -> Selected: owner handoff (`H63-1 not-performed`), commit the probe and synthetic tests only - agents running owner-local games is a D11 hard stop, and the table is not committable.
- [Authored guests] Q: One image per guest or two selector images? -> Selected: two selector images with four scenarios plus one in-process edge case - smaller diff, follows the `diag-stic-2` precedent, and the in-process case covers the masked early limb.
- [Core-to-host] Q: New steady guest or reuse Lamp Tone idle? -> Selected: reuse the authored idle guest and F-S1 plane - it is already steady, has foreground and background pixels, and the harness already runs it.
- [Controls] Q: Runner-process mutants or a pure video-suite classifier? -> Selected: pure `video` classifier with three judges - the input domain is a vector, not a scenario, and it adds no suite runtime.
- [Decision record] Q: Phase record only or phase record plus PROJECT.md row? -> Selected: both, with FLK-05 excluded from the gate coverage set - the durable row is one hop from the claim ledger.
- [Requirement status] Q: Claim FLK-01 Complete from the tool or record it not-performed? -> Selected: record FLK-01 not-performed with H63-1 - a tool is not a produced title table, and the project never converts an unperformed handoff into a pass.

### Claude's Discretion
None recorded. Every decision in `63-CONTEXT.md` is locked.

### Deferred Ideas (OUT OF SCOPE)
- The per-title table and title-specific verdict: owner handoff H63-1, then VIS-03.
- Death/respawn transition classification needs a permitted deterministic input schedule (VIS-03), not this phase.
- A libretro-module delivery check (beyond the shim) if FLK-05 must classify the actual RetroArch path.
- Any title-specific claim, release, package or history change.
</user_constraints>

## Summary

Phase 63 is an evidence-and-records phase, not a rendering or policy change. It adds (1) an owner-local, counts-only probe for the per-frame `displayed` table and its synthetic-report tests, (2) two authored selector programs plus four deterministic runner scenarios that exercise the register-window boundary through guest code, (3) one in-process `stic.window.reg-edges` case (with a recommended judge) that reads the blocked-write counter the runner report cannot expose, (4) a host-adapter equality test over the existing Lamp Tone idle stream with a `--flip-pixel` same-judge control, (5) a pure video-suite classifier with one positive and three must-fail judges, and (6) the classification record, D-111, H63-1 and the registration ledgers.

The repository already has every seam this needs: `ivs_machine_bus` stamps STIC accesses and applies the tie rule; the STIC slot header carries `IVS_FRAME_F_DISPLAYED`; `ivs-run` reports each frame assert's `got` word; `ivs_host_harness` already parses the delivered XRGB with the project palette; `video.c`/`stic.c` have registered case tables and fault-neutral source lists; and `tools/disc-sweep.sh` is the exact owner-local probe precedent (CI refusal, `refs/` output containment, fixed bounds, skip 77).

The two highest planning risks are not code-feasibility but record-feasibility: (a) FLK-02 currently has no judge/mutant-shaped id, and `important-gates.sh` resolves a `mutant` row only through `<suite>.judge.<slug>` or `<suite>.mutant.<slug>`, so the plan must either add `stic.judge.reg-window-edges` or exclude FLK-02; and (b) the CONTEXT's early-strobe description mixes a before-open blocked limb with an "accepted twin" limb, so the derivation must name and separate them before authoring. Both are flagged below with concrete remedies.

**Primary recommendation:** Plan six commits in this order: (1) derivation + fixture sources/listings + manifests; (2) pack/CMake images and four scenarios/registrations; (3) `stic.window.reg-edges` plus a `stic.judge.reg-window-edges` liveness judge; (4) host `--expect-frame`/`--flip-pixel` and the two runner-process ids; (5) `video_flicker.c` + three judges + ids/rows; (6) `flicker-probe.sh` + synthetic-report tests + rights/handoff/decision records and the FLK-05 exclusion. Mark FLK-02..05 Complete, leave FLK-01 Pending with H63-1, and do not claim any title behavior.

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| FLK-01 | A per-frame `displayed` table for each reported title, counts/flags only | The report has no per-frame key (`runner/report.c:1-130`), and `--video-raw` is refused for `content <role> user` (`runner/main.c:768`). Use a `disc-sweep.sh`-style owner-local probe that builds temporary scenarios in **batches of at most 16 frames** (`IVS_SCN_CAPTURE_VIDEO_MAX 16u`, `IVS_SCN_MAX_ASSERTS 64u`) with `capture video <first> 16` + one `assert frame k displayed` per frame and reads the assert `got` word; a `--classify` mode parses the committed synthetic reports for the CI tests (synthetic only; an owner run is classified by applying the drop rule to the table). If the title needs controller input, forward an owner-local `--replay-input` log (allowed for user content; it holds no content byte) kept under `refs/`. It is committed, but the title run is H63-1 `not-performed`; FLK-01 stays Pending. |
| FLK-02 | Authored steady/skip/late/early guests with hand-derived vectors, both register-window limbs | Add `stic.window.reg-edges` in `tests/stic/stic_access.c` using `sa_bus` at the five limbs; author `flicker-vbl`/`flicker-edge` selector images and four scenarios; derivation first. Add a `stic.judge.reg-window-edges` liveness judge (recommended) so FLK-02 has a registerable mechanism. |
| FLK-03 | Authored steady guest proves core-to-host 1:1 delivery and pixel equality | Extend `ivs_host_harness.c` with `--expect-frame` over F-S1 and `--flip-pixel`; add `runner-process.host.delivery-1to1` and `runner-process.judge.host-delivery-1to1`. The existing idle runner case anchors the core side. |
| FLK-04 | Three named controls committed with stand-ins and judges that reject them | Pure `tests/video/video_flicker.c` with `video.flicker.steady` + three `video.judge.flicker-*` ids; register in `video.ids` and three `video-judge mutant` rows. |
| FLK-05 | Decision record classifies the flicker, names the D10 resolver, claims no title behavior | Write `docs/video/flicker-classification.md`, `63-DECISION.md`, PROJECT.md D-111; add FLK-05 to `important-gates-excluded.ids` as `close_record_only`. D10 resolver is `D10-VID-08`, supported by `D10-VID-06`/`D10-VID-03`. |

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|--------------|----------------|-----------|
| Per-frame `displayed` observation | Core STIC (frame flag) | Local probe/classifier | The slot header is written by `ivs_stic_frame_deliver`; only the owner-local probe may read the owner's images. |
| Register-window boundary evidence | Core STIC + machine bus | In-process stic suite | `sa_bus` stamps an access at a chosen tick and the tie rule applies the event first; the runner report cannot expose `blocked_writes`. |
| Authored strobe guests | Guest programs (`ivs_asm`) | Runner scenarios | Guests exercise the machine path; scenarios assert the `displayed`/pixel consequence. |
| Core-to-host delivery equality | Host adapter (shim) | Host harness | The shim converts INDEX8 to XRGB; the harness compares palette equality and localizes any mismatch to the adapter. |
| Flicker classification rule | Pure test module | Decision record | The classifier is a vector-in/verdict-out unit; the record states the method and the unknown title verdict. |
| Rights/handoff/decision records | Docs + ledgers | Gate steps | The probe/table is owner-local-only; the phase records H63-1 and D-111 without minting a claim. |

## Standard Stack

No new libraries or dependencies are needed. The phase reuses the existing C17/CMake/CTest stack and build-only tools.

### Core
| Library/Tool | Version | Purpose | Why Standard |
|--------------|---------|---------|--------------|
| C17 + CMake presets | repo floor 3.25 | Test sources, suite registration, image build | Existing `tests/CMakeLists.txt`, `tools/pack/CMakeLists.txt`; no new lane. |
| CTest (`dev`/`release`) | bundled | Run stic/video/asm/runner-process suites | Existing suite names: `stic`, `video`, `asm`, `runner-process` (`tests/CMakeLists.txt:322,362,724,779`). |
| `ivs_asm` | repo-built | Assemble the two flicker sources into committed listings | Existing fixture recipe pattern; `asm-tap.sh:420-459` regenerates every `fixtures/*/*.asm`. |
| `ivs_pack --ivsc` | repo-built | Pack listings into build-tree `.ivsc` images | Existing `tools/pack/CMakeLists.txt` pattern for `diag-gram-1`. |
| `ivs-run` | repo-built | Execute the four scenarios and owner-local probe runs | Existing runner-process suite. |
| `ivs_host_harness` | repo-built | dlopen the shim and compare delivered XRGB | Existing host tests; links `runner/frame_export.c` for the palette. |
| `ivs_tests_video` / `ivs_tests_stic` | repo-built | Pure classifier and in-process edge tests | Existing suite source lists. |
| `ivs_frameppm_palette` | repo-built | Index -> XRGB preview palette | `runner/frame_export.h`; 17 entries. |

### Supporting
| Tool | Purpose | When to Use |
|------|---------|-------------|
| `tools/disc-sweep.sh` pattern | Owner-local probe with CI refusal, `refs/` containment, bounds, skip 77 | Model for `tools/flicker-probe.sh`. |
| `cmake -E sha256sum` | Fixture manifest hashes | New fixture manifest recipe/outputs. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Owner-local probe reading a runner report | `--video-raw` slot headers | **Refused** for `content <role> user` (`runner/main.c:768`), so it cannot read owner images. |
| A new `--frame-table` runner option | A shell probe that copies the template scenario | Would widen the runner's output surface and rights refusal matrix; the probe pattern already exists. |
| A generated `.inc` for F-S1 | A small runtime parser in the harness | The harness is not built with the video literal generator; a bounded parser is smaller and keeps the harness independent of core tables. |
| A new C tool for classification | The pure `video_flicker.c` + shell probe | The CONTEXT locks the pure video classifier; the probe only needs table/summary classification. |

**Installation:**
```bash
# None. Build the existing presets:
cmake --preset dev && cmake --build --preset dev
```

## Package Legitimacy Audit

No external packages are installed or added by this phase. The package legitimacy gate is not applicable.

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Architecture Patterns

### System Architecture Diagram

```
Owner-local lane (never CI, D11):
  owner EXEC/GROM/cart in refs/
        |
        v
  tools/flicker-probe.sh --out refs/<table> --frames N
        |  (builds a temp scenario: capture video 0 N; run-to N frames;
        |   N x "assert frame k displayed == yes")
        v
  ivs-run --exec --grom [--cart]  -> report with step.N.assert.M ... got yes|no|-
        |
        v
  probe table (counts/flags only, durable under refs/); classify mode runs only on committed synthetic reports
        |
        v
  docs/video/flicker-classification.md  (classification unknown until owner runs)
        |
        v
  H63-1 not-performed -> VIS-03 deferred

Authored lane (gate):
  fx-diag-flicker-1/*.asm -> ivs_asm -> listings -> ivs_pack -> build images
        |
        v
  4 runner scenarios (steady/skip/late/early) --ivs-run--> displayed + pixel asserts
        |
        +--> tests/stic/stic_access.c: stic.window.reg-edges (sa_bus, five limbs)
        |       + optional stic.judge.reg-window-edges (selector-0 liveness)
        v
  docs/video/diag-flicker-1-derivation.md (committed first) + D-111

Host lane (gate):
  core video slot (flags bit 0) -> libretro shim (INDEX8 -> XRGB)
        -> ivs_host_harness --empty-poll --expect-frame F-S1.frame
        -> delivery.frames 13 / delivery.checked / delivery.equal 1
        -> --flip-pixel F-S1.frame f x y must fail equality with frame/x/y/index/expected/got

Classifier lane (gate):
  pure vectors -> video_flicker.c -> counts/flags/match
        -> video.flicker.steady + 3 video.judge.flicker-* must-fail controls
```

### Recommended Project Structure

```
fixtures/FX-diag-flicker-1/
├── manifest.json
├── flicker-vbl.asm        # contract-2 interrupt-driven selector image
├── flicker-vbl.listing.txt
├── flicker-edge.asm       # contract-1 non-interrupt selector image
└── flicker-edge.listing.txt
data/scenarios/
├── diag-flicker-1-steady.ivss
├── diag-flicker-1-skip.ivss
├── diag-flicker-1-late.ivss
└── diag-flicker-1-early.ivss
docs/video/
├── diag-flicker-1-derivation.md   # committed before the first run
└── flicker-classification.md      # committed record (FLK-05)
.planning/phases/63-classify-the-reported-flicker/
└── 63-DECISION.md
tests/video/video_flicker.c        # pure classifier + judges
tools/flicker-probe.sh             # owner-local probe + --classify mode
tests/flicker/reports/*.report     # synthetic reports (no owner images)
data/rights/displayed-table.json   # owner-local-only rights row
```

### Pattern 1: Owner-local probe in the `disc-sweep.sh` shape
**What:** A shell tool that refuses CI, requires output under `refs/`, bounds the run count, builds a temporary scenario outside the work tree, and records an observation row per run.
**When to use:** FLK-01, because the runner's derived-output options are refused for `content <role> user`.
**Example:** `tools/disc-sweep.sh` (fixed offset list, `--max-runs`, `--out` under `refs/`, `SKIPPED ... exit 77`, one `ivs-run` per offset, reads the assert `got` word). Reuse that structure for `tools/flicker-probe.sh`, but batch the frame table: a run may capture at most 16 frames (`IVS_SCN_CAPTURE_VIDEO_MAX 16u`) and a scenario may hold at most 64 asserts (`IVS_SCN_MAX_ASSERTS 64u`), so cover frames `[16b, 16b+16)` with `capture video 16b 16`, `run-to 16(b+1) frames`, and at most 16 `assert frame k displayed` lines. Repeat from power-on for each batch; the title behavior is deterministic, and the total run count is bounded by `--frames / 16`.

### Pattern 2: In-process STIC edge test through `sa_bus`
**What:** Create a trivial guest instance, reset, and invoke `ivs_machine_bus` with `unit_start_tick` chosen so the access stamp is the desired tick; the STIC catch-up applies events at or below the stamp first (tie rule).
**When to use:** FLK-02's `stic.window.reg-edges`, and the recommended selector-0 judge.
**Example:**
```c
/* tests/stic/stic_access.c:48-64 */
static ivs_bus_reply sa_bus(ivs_ms_inst *x, uint64_t unit_start, uint8_t kind, uint16_t addr, uint16_t data)
{
  ...
  c.unit_start_tick = unit_start;
  c.ticks_per_cpu_cycle = ivs_profile_get(im->profile)->ticks_per_cpu_cycle;
  ...
  c.stic = ivs_stic_params_get(im->profile);
  ...
  return ivs_machine_bus(&c, &a);
}
```
The new case uses `unit_start` = `S_1 - 4`, `S_1`, `S_1 + 7996`, `S_1 + 8000`, `S_1 + 8004` (relations to `p->frame_ticks`, `p->reg_window_ticks`), writes `$0020`, and asserts `blocked_writes` and `display_latch`.

### Pattern 3: Derive-before-run
**What:** Commit the hand derivation (cycle arithmetic, vectors, pixels, boundary table) before the first run; no frame hash becomes an expectation.
**When to use:** FLK-02. The base cycle table is already established in `docs/video/diag-gram-1-derivation.md:57-122` (direct `MVO` access offset 6 cycles; `MVO@` 4; delay `15N + 6`; frame 59,736 ticks; REG_CLOSE tick 8,000; GMEM_CLOSE 15,120).

### Pattern 4: Pure classifier with same-judge controls
**What:** A vector-in/verdict-out function plus a positive vector and one corrupted vector per named flag. A judge prints `judge-vacuous` if the corrupted vector passes and `judge-wrong-reason` if it fails for another flag.
**When to use:** FLK-04; model on `tests/stic/stic_disc.c` judge tokens and `tests/video/video_judge.c`.

### Pattern 5: Host adapter equality by palette lookup
**What:** Compare the delivered 32-bit XRGB against `ivs_frameppm_palette(expected_index)` for every plane position; do not compare against a PPM file or a frame hash.
**When to use:** FLK-03. The existing `on_video` already does palette membership; add an expected-plane lookup and a first-mismatch detail.

### Pattern 6: Register ids in the same commit
**What:** New suite cases go in `data/expected/tests/<suite>.ids`; runner scenarios go in `data/expected/runner-scenarios.ids`; fixtures/listings/manifests go in their inventories; important-gates rows use judge/mutant-shaped ids and recomputed counts.
**When to use:** Every task in this phase. The tests-inventory, manifests, listing, asm, claims and important-gates steps refuse a missing or extra row.

### Anti-Patterns to Avoid
- **Using `--video-raw` or `--frame-ppm` on an owner-local scenario:** refused by name for `content <role> user` (`runner/main.c:768`), and a rights violation if forced.
- **Claiming `same-defect` from the Phase 61 fix:** the CONTEXT forbids it; without the owner table the classification is `unknown`.
- **Copying the CONTEXT's early vector without deriving it:** the CONTEXT mixes "before open" and "accepted twin" wording; derive and name the limbs.
- **Adding a runner report key for `blocked_writes`:** the CONTEXT chooses the in-process seam instead; the report key would widen the report contract for a test-only need.
- **Registering FLK-02 through `stic.window.reg-edges` alone:** `important-gates.sh` only resolves `<suite>.judge.<slug>`/`<suite>.mutant.<slug>` for a `mutant` row (see Open Questions).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Assembling CP1610 sources | A new assembler | `ivs_asm` and committed listings | Existing fixture recipe and `asm-tap.sh` regeneration. |
| Packing IVSC images | A new packer | `ivs_pack --ivsc` | Existing `ivs_images` target. |
| Index -> XRGB conversion | A second palette | `ivs_frameppm_palette` (compiled into the harness) | One palette, pinned distinct entries. |
| Frame slot format | A second header parser in core | `IVS_FRAME_HEADER_BYTES`/offset contract or report asserts | The 32-byte header is pinned in `ivs_machine.h`. |
| SHA-256 | A new digest | Existing `ivs_sha256` / `cmake -E sha256sum` | Project's one digest implementation. |
| Owner-local output policy | A new containment rule | `tools/disc-sweep.sh`'s `refs/` rule and CI refusal | Existing security controls test it. |
| A new CI lane | A new suite/test step | Existing `stic`, `video`, `asm`, `runner-process` suites | The project forbids a new lane for this. |

## Registration and Ledger Checklist

All rows below move in the same commit as the code they register. "Current context" is the state read this session; the planner should re-read before editing if earlier phase work moved.

| File | What to add | Current context |
|------|-------------|-----------------|
| `tests/CMakeLists.txt` | `video/video_flicker.c` in `IVS_VIDEO_TEST_SOURCES`; no new `add_test` | `IVS_VIDEO_TEST_SOURCES` at line 358; `add_test(NAME video ...)` at 362; `asm` at 724; `runner-process` at 779 |
| `tests/video/video_cases.h` | `extern const ivs_test_case ivs_video_flicker_cases[];` + count | existing declarations at lines 25-55 |
| `tests/video/video_main.c` | `video_add(ivs_video_flicker_cases, ...)`; 16th section (cap `VIDEO_MAX_SECTIONS 16u`, 15 sections today) | lines 9-14 (caps), 62-76 (adds) |
| `tests/stic/stic_access.c` | `stic.window.reg-edges` case + recommended `stic.judge.reg-window-edges`; append to `ivs_stic_access_cases` | table at lines 657-685; `sa_bus` at 48-65; `sa_window_gmem_edges` at 232-285 |
| `tests/host/ivs_host_harness.c` | `--expect-frame`/`--flip-pixel`; F-S1 parser; delivery counters; first-mismatch detail | mode parsing 338-350; `on_video` 141-191; drive 534-541; output 564-569; constants 36-37 |
| `tests/runner-process-tap.sh` | new host delivery/judge cases; `flicker-probe` cases; copy-list images | copy list at 288; `check_host_empty` 3439-3502; `host.empty-poll` 3673-3696; disc-sweep model 3307-3415 |
| `tools/pack/CMakeLists.txt` | two custom commands + `ivs_images` deps | gram block lines 130-160; `add_custom_target(ivs_images ...)` at 164-166 |
| `data/expected/tests/stic.ids` | `stic.window.reg-edges`; `stic.judge.reg-window-edges` (recommended) | 116 lines today |
| `data/expected/tests/video.ids` | `video.flicker.steady`; three `video.judge.flicker-*` | 155 lines today |
| `data/expected/tests/runner-process.ids` | 4 scenario ids; `host.delivery-1to1`; `judge.host-delivery-1to1`; probe cases | 209 lines today; host ids at 293-298 |
| `data/expected/tests/asm.ids` | `asm.regen-<vbl-id>`; `asm.regen-<edge-id>` | 60 lines today; regen rows at 40-45 |
| `data/expected/fixtures.ids` | `FX-diag-flicker-1` | exact set at 1-16 |
| `data/expected/listings.ids` | both listing rows | gram rows at 12-13 |
| `data/expected/runner-scenarios.ids` | 4 pass/deterministic rows | gram rows at 65-66 |
| `data/expected/important-gates.ids` | `host mutant runner-process.judge.host-delivery-1to1 FLK-03`; 3 `video-judge mutant video.judge.flicker-* FLK-04`; recommended `stic-windows mutant stic.judge.reg-window-edges FLK-02` | tail rows for GRAM at the end; `gates 175 lines 525` |
| `data/expected/important-gates-count.ids` | recompute `gates`/`lines` with the header's awk command, never increment by hand | `gates 175`, `lines 525` |
| `data/expected/important-gates-excluded.ids` | `FLK-05 close_record_only_flicker_classification_decision_record_and_project_decision_register_row` | nineteen rows today; `FLK-05` must be Complete in the same commit |
| `data/expected/handoffs.ids` | `H63-1 not-performed evidence: none` | twelve rows today |
| `tools/check/steps/claims.sh` | `H63-1` in `HANDOFF_IDS`; `H63-1=not-performed` in `HANDOFF_DISP`; comment twelve -> thirteen | lines 46, 50 |
| `data/expected/rights.ids` | `displayed-table` | 23 rows? (recompute; membership only) |
| `data/rights/displayed-table.json` | owner-local-only row, `source: null`, `taken: "nothing"`, chosen `tokens` | model: `inspection-output.json`, `presented-owner-art.json` |
| `docs/RIGHTS.md` | one row naming the item and disposition | table at 33-51 |
| `docs/owner-images.md` | "The flicker probe" section with CI refusal, `refs/` output, skip 77, bounds | existing "The sweep probe" section at 137-153 |
| `docs/handoffs.md` | `## H63-1` packet | D10-VID-08 packet at 78-95; append at the end |
| `docs/video/diag-flicker-1-derivation.md` | derivation (committed before first run) | model: `docs/video/diag-gram-1-derivation.md` |
| `docs/video/flicker-classification.md` | committed record | new |
| `.planning/phases/63-.../63-DECISION.md` | phase decision record | new |
| `.planning/PROJECT.md` | D-111 row; milestone status/last-updated | decision table ends at D-110 (line 855) |
| `.planning/REQUIREMENTS.md` | FLK-02..05 `[x]` + traceability Complete; FLK-01 stays `[ ]` Pending | FLK rows at 21-25, traceability at 58-62 |
| `.planning/ROADMAP.md` | Phase 63 plans list and top checkbox | phase 63 at 141-151; top line 33 |

**Important-gates count:** current `gates 175 lines 525`. Adding 3 FLK-04 rows + 1 FLK-03 row = `lines 529`; adding the recommended FLK-02 judge row = `lines 530`; `gates` stays 175 because `video-judge`, `host` and `stic-windows` already exist. Recompute with:
```sh
awk '!/^#/ && NF { n++; x[$1]=1 } END { for (y in x) ng++; print "gates=" ng, "lines=" n }' data/expected/important-gates.ids
```
No toy registry moves: no new gate name and no toy row names an FLK requirement.

## Common Pitfalls

### Pitfall 1: Confusing the display latch with the frame's displayed flag
**What goes wrong:** A guest strobes after REG_CLOSE and the test expects the frame displayed because "the latch was written".
**Why it happens:** The frame's `displayed` flag is `s->windows_active`, decided at GMEM_CLOSE from the latch; a blocked write never sets the latch.
**How to avoid:** Derive `displayed` from an accepted write inside `[S_k, S_k + reg_window_ticks)`, and assert `blocked_writes` in-process for the blocked limbs.
**Warning signs:** The late and early scenarios both produce `no,no,yes`; only the in-process counter distinguishes them.

### Pitfall 2: Misreading the tie rule
**What goes wrong:** An access stamped exactly at `S_k + reg_window_ticks` is expected to land.
**Why it happens:** `ivs_stic_catch_up` applies an event whose tick is `<= to_tick` before the caller acts (`stic_events.c:55-57`), so the close applies first and the access is blocked.
**How to avoid:** Treat the close tick as blocked; the last inside tick is `S_k + reg_window_ticks - 4` because stamps are multiples of 4.
**Warning signs:** A boundary test passes for the wrong limb.

### Pitfall 3: Using a runner output option on owner images
**What goes wrong:** The probe tries `--video-raw` to read slot headers and is refused (exit 14).
**Why it happens:** All frame/video/golden/audio/psg-log outputs are refused for `content <role> user` (`runner/main.c:768-791`).
**How to avoid:** Use the report's assert `got` words or in-memory capture; write nothing but the counts/flags table.
**Warning signs:** The probe needs an output option; stop and redesign.

### Pitfall 4: F-S1 parser mistakes
**What goes wrong:** The harness compares 160 columns, includes the cut-off `-`, or includes spaces.
**Why it happens:** The grammar is 96 rows of 20 groups of 8 symbols; the 160th symbol of each row is the cut-off pixel and is not published.
**How to avoid:** Strip spaces, require 160 symbols of `0-9A-F-`, take the first 159 hex digits, ignore the final `-`, and fail closed otherwise.
**Warning signs:** A width mismatch or a palette error at x=159.

### Pitfall 5: Test ids not registered in the same commit
**What goes wrong:** The suite passes locally but the `tests-inventory` step reports missing/extra ids.
**Why it happens:** The inventory is exact and bidirectional.
**How to avoid:** Add `stic.window.reg-edges`/`stic.judge.reg-window-edges` to `data/expected/tests/stic.ids`; the four `video` ids to `video.ids`; the four runner scenarios, two host cases and judge to `runner-process.ids`; the two `asm.regen-*` ids to `asm.ids`; the four rows to `runner-scenarios.ids`; the fixture/listing rows.
**Warning signs:** `tests-missing` or `tests-extra` in the gate.

### Pitfall 6: Important-gates rows must be judge/mutant-shaped
**What goes wrong:** A row names `stic.window.reg-edges` or `runner-process.host.delivery-1to1`; the step reports `important-gates-unknown-id`.
**Why it happens:** The step only resolves a `mutant` id matching `^[a-z0-9-]+[.](judge|mutant)[.][^ ]+$` from `data/expected/tests/*.ids` (`important-gates.sh:142-143,234-237`).
**How to avoid:** Register `stic.judge.reg-window-edges`, `runner-process.judge.host-delivery-1to1`, and the three `video.judge.flicker-*` ids; FLK-05 is excluded.
**Warning signs:** The row is rejected at the registry step.

### Pitfall 7: Handoff pinned lists
**What goes wrong:** Adding `H63-1` to the ledger but not to `claims.sh` fails `claim-handoff-row: unknown id H63-1`.
**Why it happens:** The id set and dispositions are pinned in `tools/check/steps/claims.sh:46,50`.
**How to avoid:** Add `H63-1` to `HANDOFF_IDS` and `H63-1=not-performed` to `HANDOFF_DISP` in the same commit; update the "twelve ids" comment to thirteen.
**Warning signs:** The claims step fails before the ledger is read.

### Pitfall 8: Rights naming collision
**What goes wrong:** A new refused token appears in the new docs/pages and the `files` step reports `rights-token`.
**Why it happens:** The naming limb scans docs prefixes and exact operator pages with character-bounded tokens.
**How to avoid:** Keep the ledger slug `displayed-table`, but choose `tokens` that are not spellings used by the docs (e.g. `displayed-capture`, `displayed-dump`), use spaced prose ("per-frame displayed table") in the docs, and run `sh tools/gate.sh` to verify.
**Warning signs:** A naming finding in the new pages.

### Pitfall 9: `asm-tap.sh` auto-regeneration
**What goes wrong:** A new `.asm` source has no `asm.regen-<id>` inventory line or its `# id:` header does not match `listings.ids`.
**Why it happens:** The suite derives one case per `fixtures/*/*.asm` (`asm-tap.sh:420-459`).
**How to avoid:** Give each source a unique `# id:` header, add its listing row, and add the `asm.regen-<id>` id.
**Warning signs:** `asm.regen-...` not ok or a missing listing row.

### Pitfall 10: New video family hits the section cap
**What goes wrong:** Adding a 17th video section writes past `video_sections[VIDEO_MAX_SECTIONS]`; `video_main.c` declares `VIDEO_MAX_SECTIONS 16u` and has **no runtime check** in `video_add`.
**Why it happens:** `video_main.c` has 15 sections today (geom, slot, buffers, stop, slice, fgbg, card, probe, meta, judge, cstack, mob, collision, border, delay), so one new section fits exactly; a second new family would overflow silently.
**How to avoid:** Add `video_flicker.c` as the 16th section (or append its ids to an existing family). Do not add a second new family without raising the cap and checking the total.
**Warning signs:** Out-of-bounds writes or a section count of 17.

### Pitfall 11: Scenario capture/assert caps
**What goes wrong:** The FLK-01 probe tries to capture and assert 32 or 120 frames in one scenario and the parser refuses or truncates.
**Why it happens:** `IVS_SCN_CAPTURE_VIDEO_MAX 16u` (`runner/ivs_runner.h:114`) and `IVS_SCN_MAX_ASSERTS 64u` (`:111`); `capture video <first> <count>` allows `first` up to `0x7FFFFFFF` but `count` at most 16 (`runner/scenario.c:734-753`).
**How to avoid:** Batch the probe in windows of 16 frames, each with its own `capture video <first> 16`, a `run-to` after the window, and at most 16 asserts. Keep the four authored scenarios at 4 frames x 2 asserts (well inside the caps).
**Warning signs:** `bad-capture-video` or `too-many-asserts` from the parser.

## Code Examples

### Access stamping and the tie rule
```c
/* core/src/machine/machine_bus.c:83-85 */
uint64_t at = c->unit_start_tick + (uint64_t)a->offset_cpu_cycles * (uint64_t)c->ticks_per_cpu_cycle +
              (uint64_t)c->stic->access_strobe_ticks;
ivs_stic_catch_up(c->stic, &c->m->stic, &c->m->mem, at, c->sink, &c->m->obs.video);
```
```c
/* core/src/stic/stic_events.c:9-13,55-57: an event at or below the stamp is applied first */
 * Tie rule (A-06): an event whose tick is at or below to_tick is applied before the caller acts, so an access
 * stamped exactly at an event tick sees the event (step first, then act: an access at the close tick is blocked)
...
if (at > to_tick) {
  break;
}
```

### The frame's displayed flag and slot header
```c
/* core/src/stic/stic_frame.c:395 */
uint32_t displayed = s->windows_active != 0u ? 1u : 0u;
/* core/src/stic/stic_frame.c:424 */
ivs_frame_be(header + 24u, 4u, displayed != 0u ? IVS_FRAME_F_DISPLAYED : 0u);
```
```c
/* core/include/ivs/ivs_machine.h:122,127-129 */
 *   offset 24  be32 flags    bit 0 (IVS_FRAME_F_DISPLAYED): the display was enabled for the frame
#define IVS_FRAME_HEADER_BYTES 32u
#define IVS_FRAME_F_DISPLAYED 1u
#define IVS_PIXEL_BLANK 0xFFu
```

### The in-process bus seam
```c
/* tests/stic/stic_access.c:48-64 (abridged) */
c.unit_start_tick = unit_start;
c.ticks_per_cpu_cycle = ivs_profile_get(im->profile)->ticks_per_cpu_cycle;
c.stic = ivs_stic_params_get(im->profile);
return ivs_machine_bus(&c, &a);
```

### The host palette equality
```c
/* tests/host/ivs_host_harness.c:169-190 */
for (row = 0u; row < h; row++) {
  for (col = 0u; col < w; col++) {
    uint32_t px = xrgb[(size_t)row * stride + (size_t)col];
    ...
    if ((((uint32_t)rgb[0] << 16) | ((uint32_t)rgb[1] << 8) | (uint32_t)rgb[2]) == px) {
      matches++;
    }
  }
}
```
The new equality compares `px` against `ivs_frameppm_palette(expected_index, rgb)` at each `(col,row)`; `--flip-pixel <path> <frame> <x> <y>` loads the plane from the same path the `--expect-frame` mode takes and compares against `(plane_index_at(x,y) + 1u) % 16u` at one coordinate, so the coordinate's index is resolved from the file rather than a scratch-cwd-relative literal.

### The runner-report assert shape
```text
step.1.assert.6 pass frame 0 displayed == no got no
```
(from `tests/runner/runner_exec.c:1921`). A `not-run` assert carries `got -`; the probe's classify mode treats that as `missing`.

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Unconditional graphics-gate close at GMEM_CLOSE | `open-while-blank` (selector 3) keeps the graphics gate open while the latch is clear | Phase 61 | Blank-display out-of-window GRAM stores land; the register gate still closes at REG_CLOSE. |
| Display latch persistence (selector 0) | `display_latch_cleared_each_frame = 1` shipped | Phase 19 | One strobe displays one frame; a skipped/late/blocked strobe leaves the frame blank. |
| Ad-hoc per-title observations | A counts/flags-only probe + authored mechanism + host equality | Phase 63 | The title verdict stays `unknown`; the durable harness classifies the mechanism without title claims. |

**Deprecated/outdated:**
- The Phase 60 "Exit A" assumption that the positive witness fails; Phase 61 flipped it to pass under `open-while-blank`.
- Treating `--video-raw` as an owner-local observation route; it is refused for user content.
- Using the report's `output.video.frames` as a per-frame displayed table; it is only a count.

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | Idle frames 1-12 all equal F-S1, and frame 0 is all-zero | FLK-03 | The delivery equality would fail for the wrong reason; the idle derivation says no event occurs, and the scenario asserts F-S1 at frames 1, 6, 12. Verify with the `--expect-frame` positive run. |
| A2 | The contract-2 ISR can place a strobe deterministically inside each frame's register window | FLK-02 | The steady/skip vectors could be off by a frame; derive the ISR entry/offset before authoring, and keep late/early in the non-interrupt image. |
| A3 | "Early" means the before-open limb (`S_k - 4`) and the "accepted twin" is the last-inside limb (`S_k + 7996`) | FLK-02, FLK-05 | The CONTEXT's early text mixes the two; if wrong, the vector names and the census sentence are wrong. Name both limbs in the derivation. |
| A4 | The probe's `--classify` mode may run in CI because it reads only a named synthetic report, not an image, and it is never applied to an owner run (the owner applies the drop rule to the table) | FLK-01 | If the probe refuses CI globally, the synthetic tests need a copy with CI cleared; that is weaker evidence that classify mode reads no image. Prefer mode-scoped CI refusal. |
| A5 | F-S1 hex digits map directly to palette indices 0..15 | FLK-03 | The palette has 17 entries (0..15 + blank); F-S1 uses 0/1/2, so this holds for the idle plane. |
| A6 | The reported frame-9 `$0020` strobes are display-on out-of-window writes | FLK-05 | This is the reported lead, not verified; the record must say "reported" and quantify only authored counts. |
| A7 | No new named fault or golden is needed | FLK-04 | New test code without `IVS_FAULT_*` needs no `faults/*.ids` cell; deterministic scenarios need no golden, only dev/release report equality. |

## Open Questions (RESOLVED)

1. **How is FLK-02 registered in important-gates? — RESOLVED**
   - What we know: `stic.window.reg-edges` is suite-shaped, not judge/mutant-shaped; `important-gates.sh` resolves a `mutant` row only through `<suite>.judge.<slug>`/`<suite>.mutant.<slug>` (`important-gates.sh:142-143,234-237`). FLK-02 must be Complete or Pending; if Complete, it needs a row or an exclusion.
   - What's unclear: whether the CONTEXT's "FLK-02..05 Complete" intends an FLK-02 exclusion or a new judge.
   - Resolution: add `stic.judge.reg-window-edges` under the existing `stic-windows` gate name. It re-runs the edge helper under a stack copy of the params with `access_gating_when_off = 0` (the test-only broad alternate). Under selector 0 `REG_CLOSE` does not close the register gate while the display latch is clear (`stic_events.c:77`), so the judge expects the before-open, at-close and after-close limbs to move to accepted while at-open and last-inside stay accepted, proving the shipped blocked pole live. If that is judged out of scope, exclude FLK-02 as `gate_machinery_self_evidence_suite_test_stic_window_reg_edges_and_runner_scenarios` and say so explicitly.

2. **What exactly is the "early" limb? — RESOLVED**
   - What we know: the five limbs are before open, at open, last inside, at close, after close. The CONTEXT's early vector is `no,no,yes` but its census says the "early twin is accepted (`blocked_writes 0`, frame displayed)".
   - What's unclear: whether the early guest is the before-open blocked limb or the last-inside accepted twin.
   - Resolution: name them separately in `docs/video/diag-flicker-1-derivation.md`: `early` = before open (`S_k - 4`, blocked, vector `no,no,yes`), `last-inside twin` = `S_k + 7996` (accepted, vector `no,yes,yes`). The in-process test covers both; the census cites the twin as the accepted pole.

3. **Does the probe's classify mode duplicate the C classifier? — RESOLVED**
   - What we know: the CONTEXT wants a pure `video_flicker.c` and a probe with synthetic-report tests.
   - What's unclear: whether the probe should print only counts/runs or also the named flags.
   - Resolution: have the probe print the same schema and flags, and add a synthetic report test that asserts the probe's flags equal the C judge's expected flag for the same vector. This keeps one rule with two implementations checked against each other; if duplication is unacceptable, the probe prints counts/runs only and the decision record applies the rule. The probe's classify mode reads only the committed synthetic reports; a real runner report carries `scenario.id`/`outcome`/`digest.*` lines and is out of scope, so the owner applies the drop rule to the table.

4. **Which palette entry is the flip target? — RESOLVED**
   - What we know: F-S1 uses indices 0/1/2 and `decision` palette entries are pinned distinct.
   - Resolution: `--flip-pixel` takes the F-S1 path as its first argument (the host cases run with a scratch cwd, so a repo-relative literal cannot resolve), loads the same plane as `--expect-frame`, uses frame 6, x=51, y=35 (the idle scenario already asserts index 1 there), and compares against index 2; the delivered pixel remains a valid palette entry, so the palette-membership check passes and the equality fails.

5. **Does `--expect-frame` compare frame 0? — RESOLVED**
   - What we know: frame 0 is display-off with border 0, so its plane is all zeros; F-S1 describes display-on frames.
   - Resolution: compare frame 0 to all zeros and frames 1-12 to F-S1; require exactly 13 callbacks. Do not add an F-S0 literal.

6. **Does the owner table need a title-name-free procedure page? — RESOLVED**
   - What we know: `docs/owner-images.md` is the operator page; `docs/handoffs.md` is the packet; both are in the rights naming scan.
   - Resolution: put the procedure in `docs/handoffs.md` under `## H63-1` and a short pointer in `docs/owner-images.md`; cite `SEED-261204-q8m`, never the title name.

7. **Does the reported title need controller input to reach the flicker? — RESOLVED**
   - What we know: `ivs-run` supports `--record-input`/`--replay-input` for an ivsl v1 log, and the log is not refused for `content <role> user` because it holds no content byte (`runner/main.c:22-24,126-129`).
   - What's unclear: whether the reported flicker occurs at the title screen (no input) or during gameplay.
   - Resolution: support an optional `--replay-input <owner-local log>` in the probe and keep the log under `refs/`; the committed record states only the method, never a title result. A gameplay input schedule is still VIS-03 territory.

## Environment Availability

No new external dependency is introduced. The phase uses the existing build/test toolchain and build-tree tools.

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| CMake + Ninja | build/tests | ✓ | repo presets (floor 3.25) | — |
| C17 compiler | core/tests | ✓ | existing preset compiler | — |
| `ivs_asm`/`ivs_pack` | fixtures/images | ✓ | built by `ivs_images` | — |
| `ivs-run`/`ivs_host_harness` | tests/probe | ✓ | built by presets | — |
| POSIX `sh`/awk/sed | probe and suite scripts | ✓ | host | — |

**Missing dependencies with no fallback:** none.
**Missing dependencies with fallback:** none.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | CTest (dev/release presets) + repo shell TAP harnesses |
| Config file | `CMakePresets.json`, `tests/CMakeLists.txt` |
| Quick run command | `ctest --preset dev -R '^(stic|video|asm)$'` |
| Full suite command | `sh tools/gate.sh` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| FLK-01 | Probe classifies synthetic reports; probe refuses CI/output outside `refs/`; owner table is H63-1 | unit/integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 (`tools/flicker-probe.sh`, `tests/flicker/reports/*`) |
| FLK-02 | Five register-window limbs; blocked counter/latch; four guest vectors and pixels | unit + integration | `ctest --preset dev -R '^stic$'`; `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 (`stic_access.c` case, fixtures, scenarios) |
| FLK-03 | 13-frame XRGB equality; flip-pixel must fail for the named coordinate | integration | `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` | ❌ Wave 0 (harness args, runner-process cases) |
| FLK-04 | Steady vector passes; three corrupted vectors fail for exactly their flag | unit | `ctest --preset dev -R '^video$'` | ❌ Wave 0 (`video_flicker.c`) |
| FLK-05 | Decision record exists; FLK-05 excluded from gate coverage; D-111 row | structural/gate | `sh tools/gate.sh` | ❌ Wave 0 (docs + ledgers) |

### Sampling Rate
- **Per task commit:** `ctest --preset dev -R '^(stic|video|asm)$'` (fast), plus the focused runner-process case when the task touches it.
- **Per wave merge:** `IVS_TEST_OUT_DIR=build/gate/dev/runner ctest --preset dev -R '^runner-process$'` (about 50 s measured for the suite) and the release counterpart.
- **Phase gate:** `sh tools/gate.sh` green (includes c-tests both presets, c-faults, goldens, important-gates, manifests, rights, claims and tests-inventory).

### Wave 0 Gaps
- [ ] `tests/video/video_flicker.c` - FLK-04 positive + three judges.
- [ ] `tests/stic/stic_access.c` `stic.window.reg-edges` (+ recommended `stic.judge.reg-window-edges`) - FLK-02.
- [ ] `fixtures/FX-diag-flicker-1/{manifest.json,*.asm,*.listing.txt}` and the pack images - FLK-02.
- [ ] Four `data/scenarios/diag-flicker-1-*.ivss` and their runner registrations - FLK-02.
- [ ] `tests/host/ivs_host_harness.c` `--expect-frame`/`--flip-pixel` and two runner-process cases - FLK-03.
- [ ] `tools/flicker-probe.sh` + `tests/flicker/reports/*` + runner-process cases - FLK-01 probe.
- [ ] `data/rights/displayed-table.json`, `docs/RIGHTS.md`, `docs/handoffs.md`, `data/expected/handoffs.ids`, `claims.sh` pinned lists, `important-gates-excluded.ids`, `PROJECT.md` D-111 - FLK-05.
- [ ] No framework install or new CI lane.

## Security Domain

`security_enforcement` is enabled and ASVS level 1 is configured.

### Applicable ASVS Categories
| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | no | No authentication surface. |
| V3 Session Management | no | No sessions. |
| V4 Access Control | no | No access-control surface. |
| V5 Input Validation | yes | Probe argument/report parsing and F-S1 plane parsing must be bounded and fail closed; fixture manifests are schema-checked. |
| V6 Cryptography | no new use | Reuse the project SHA-256 for fixture manifests; never hand-roll. |
| V8 Data Protection | yes | Owner images and the displayed table are owner-local-only; CI refusal and `refs/` containment. |

### Known Threat Patterns for this stack
| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Malformed synthetic report / plane file | Tampering / DoS | Fixed row/symbol counts, length checks, fail-closed `fail` lines, bounded file reads. |
| Output path outside `refs/` | Information disclosure | Probe resolves the physical parent and refuses inside-tree paths, like `disc-sweep.sh`. |
| Owner images in CI | Information disclosure | Probe refuses `CI`/`GITHUB_ACTIONS` in run mode; tests use only synthetic reports in classify mode. |
| Bytes/digests/captures in the table | Information disclosure | Probe prints only counts and `yes/no/-` flags. |
| Unbounded run count | DoS | Fixed `--frames` cap; refuse values above it. |

## Sources

### Primary (HIGH confidence)
- `tests/stic/stic_access.c:48-65,232-285,657-685` - `sa_bus`, `sa_window_gmem_edges`, case table.
- `tests/host/ivs_host_harness.c:36-37,141-191,338-350,534-541,564-569` - frame calls, `on_video`, mode parsing, drive, output.
- `tests/video/video_judge.c:1-58`, `video_slot.c:320-336`, `video_cases.h:25-55,154-184`, `video_main.c:1-100`.
- `tests/CMakeLists.txt:322,358-362,724-726,746-750,779-790`.
- `tests/runner-process-tap.sh:288,3307-3415,3439-3502,3673-3696`.
- `tools/pack/CMakeLists.txt:1-174`; `tests/asm-tap.sh:420-459`.
- `core/src/stic/stic_params.h:24-35,56-107`; `core/src/stic/stic_events.c:9-13,55-57`; `core/src/stic/stic_frame.c:395,424`; `core/src/machine/machine_bus.c:83-85`; `core/include/ivs/ivs_machine.h:114-129`.
- `runner/frame_export.h:12-24`; `runner/frame_export.c:12-46`; `runner/main.c:104-125,768-791`; `runner/report.c:1-130`.
- `data/profiles/intv-2609-ntsc-family-p1.json` (`stic.reg_window_cpu_cycles=2000`, `stic.gmem_window_cpu_cycles=3780`, `stic.access_strobe_ticks=0`, `stic.access_gating_when_off=open-while-blank`, `stic.display_latch_cleared_each_frame=1`, `ticks_per_cpu_cycle=4`); generated `build/dev/core/gen/ivs_stic_params.inc:8-31` (`.frame_ticks = 59736u`, `.reg_window_ticks = 8000u`, `.gmem_window_ticks = 15120u`, `.access_strobe_ticks = 0u`, `.access_gating_when_off = 3u`, `.display_latch_cleared_each_frame = 1u`).
- `docs/video/diag-gram-1-derivation.md:57-145` (base cycles, delay `15N + 6`, MVO offsets 6/4, boundary ticks).
- `docs/owner-images.md` (owner-local routes, refusal of frame/video/golden/audio outputs for user content, `disc-sweep` probe).
- `tools/disc-sweep.sh` (probe shape, CI refusal, `refs/` rule, skip 77, assert `got` read).
- `data/expected/important-gates.ids` tail; `data/expected/important-gates-count.ids` (`gates 175`, `lines 525`); `tools/check/steps/important-gates.sh:142-143,234-237`.
- `data/expected/handoffs.ids`; `tools/check/steps/claims.sh:46,50`; `docs/handoffs.md` H7-H31 sections.
- `data/rights/inspection-output.json`, `data/rights/presented-owner-art.json`; `tools/check/rights-lib.cmake:1-60,380-445`; `docs/RIGHTS.md:25-56`; `data/expected/rights.ids`.
- `data/expected/fixtures.ids`, `listings.ids`, `runner-scenarios.ids`, `tests/{stic,video,runner-process,asm}.ids`.
- `data/video/frames/F-S1.frame:1-34`; `docs/video/demo-lamp-tone-1-derivation.md:172,283-310`; `data/scenarios/demo-lamp-tone-idle.ivss`.
- `docs/stic/d10-procedure.md:38`; `data/expected/d10-measurements.ids:41-46`; `docs/handoffs.md:78-95` (D10-VID-08).

### Secondary (MEDIUM confidence)
- Contract-2 VBL ISR timing for the `flicker-vbl` image: modeled counts exist in `tests/stic/stic_cases.h:112-130`, but the exact ISR entry latency for this guest must be derived.
- The idle frames 2-5, 7-11 are all F-S1: documented in `docs/video/demo-lamp-tone-1-derivation.md` (no event; idle literal), and the idle scenario asserts frames 1, 6, 12; the new positive run verifies all 13.

### Tertiary (LOW confidence)
- The reported title's frame-9 behavior (`$0020` strobes, flicker pattern) is an owner report, not verified here; the classification remains `unknown`.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - no new dependencies; existing suites and tools verified in-repo.
- Architecture: HIGH for the seams and registration rules; MEDIUM for the authored-guest/contract-2 timing.
- Pitfalls: HIGH for the repo rules and report/registration mechanics; MEDIUM for the early/late vector naming.

**Research date:** 2026-12-10
**Valid until:** 30 days (stable repo; re-check line numbers if Phase 62 or Phase 61 files move)
