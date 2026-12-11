# v0.20.0 scoping — gate cost and evidence durability

Scope: how the Deck Player Preview milestone may add checks. Rule applied: a CI check exists only for a
distinct recurring failure class at useful cost; no new lane without measured value (AGENTS.md,
`.planning/AUTONOMY.md` §4). [OBS: AUTONOMY §4]

## Recommendation in one line [REC]

Eight new gate checks, **zero new gate steps and zero new controls**, all preflight or folded into the
existing `c-tests` probes; three release-only checks; one owner handoff; one throwaway spike. Expected gate
wall cost **+0.3 to +0.9 s** against a 160–240 s hosted gate (<0.5 %). [INF, from the measured profiles]

## Check inventory

| # | Check | Failure class | Placement | Est. cost | Liveness / must-fail control |
|---|---|---|---|---|---|
| 1 | ES-DE fragment shape: `<name>`, `.ivsc`, `-L %CORE_RETROARCH%/ivs_retro_libretro.so` | ES-DE does not list the core's only extension, or launches the wrong core | gate, **preflight**, folded into `release-assets` (new selftest cases) | ~0.05–0.1 s | malformed fragment fixture must fail by token; case name in `release-assets-selftests.ids` |
| 2 | Installer idempotence: run twice against a temp `HOME`, same file set | second install duplicates or corrupts the frontend config | gate, preflight, same step | ~0.05–0.2 s | non-idempotent fixture must fail by token |
| 3 | `.info` firmware keys: seven rows added to the pin (17 → 24) | frontend cannot name the missing `exec.bin`/`grom.bin` before the core refuses | gate, `c-tests` case `runner-process.libretro.info` (same probe) | <0.05 s | existing four judge limbs; add one limb that deletes a firmware row |
| 4 | `RETRO_DEVICE_ANALOG` accepted on the disc port; `JOYPAD` kept; other devices still refused | disc dead under RetroArch's default analog device | gate, `c-tests` `runner-process.libretro.input-bindings` (same process) | <0.05 s | stand-in that returns 0 for analog must fail; device-refusal case keeps the negative |
| 5 | `SET_INPUT_DESCRIPTORS` count and labels match the mapped rows | frontend shows wrong control labels on the Deck | gate, same probe | <0.05 s | descriptor stand-in with one wrong label must fail |
| 6 | Display aspect derived from width/height/`video_row_lines`; the old `1.656` refused | wrong picture geometry; stale literal | gate, `c-tests` `runner-process.libretro.av-info` (same probe) | <0.05 s | stale-aspect stand-in must fail; independent literal derived from the profile |
| 7 | Per-title `.rmp` targets exist in `libretro-input.ids`; parser round-trip | remap names a nonexistent id or the parser drifts | gate, preflight, folded into `input` step | ~0.02–0.05 s | fixture with an unknown id must fail |
| 8 | P2 pin `scanned-through=` resolves and is an ancestor of HEAD | stale pin after a history rewrite (the v0.7.3 class: 74 pairs, 0 resolve) | gate, preflight, folded into `hygiene-history` step | ~0.02–0.1 s | synthetic stale/non-ancestor pin fixture must fail |
| 9 | Tag-on-`origin/main` provenance: `release.sh` refuses a tag not an ancestor of `origin/main` | release cut from an off-main commit (v0.7.3 = `3acc64ea`) | **release-only** (`release.sh --publish`) | <0.05 s in the release job | synthetic off-main tag refused in a local dry-run rehearsal |
| 10 | Full P2 history rescan equals the regenerated pin both ways | pin drift the cheap check cannot see | **release-only / handoff** (`release-readiness --history`) | **6,927.64 cpu-s, 796 s wall** [OBS: pin file] | existing selftest pairs; a new finding exits 1 |
| 11 | Shipped-asset smoke: extract the libretro asset, run one frame from the extracted module | asset ships a broken module or mismatched `.info` | **release-only**, inside `release.sh` after asset build | ~1–3 s | fixture with the module removed must fail |
| 12 | Security records: root `SECURITY.md`, retro phase records with `threats_open: 0` | unrecorded threat | **owner handoff** (release checklist) | 0 gate | manual review; not a CI check |
| 13 | D-pad→disc spike | unknown feasibility | **throwaway** (timeboxed, deleted) | 0 | n/a |

Gate count: rows 1–8 = **8 checks** (rows 1–2 are two cases in one existing step; rows 3–6 extend
existing probes; rows 7–8 fold into existing preflight steps). Release-only: rows 9–11 = **3 checks**.
Handoff: row 12. Throwaway: row 13.

## What is retired or merged

- **Retired:** the unverified ES-DE sentence in `tools/release.sh`'s asset README ("the core advertises
  `.ivsc`, so ES-DE lists only wrapped cartridges") is corrected, not checked. [OBS: release.sh 252–256]
- **Merged, not added:** the `.info` firmware keys extend `data/expected/libretro-info.ids` and the one
  checker; the "seven more keys" reversal note is retired by the change. [OBS: libretro-info.ids]
- **Merged:** analog, descriptors and aspect ride the existing `ivs_libretro_input`/`ivs_libretro_probe`
  processes; no second process and no second case id. [OBS: tests/ivs_libretro_input.c, probe]
- **Merged:** remap validation goes into `input`; pin resolution goes into `hygiene-history`; both are
  preflight by the gate's derived partition (neither names `IVS_GATE_DIR` nor `build/`). [OBS: gate.sh 139–150]
- **Replaced, not duplicated:** the `1.656` aspect literal is replaced by the derived value.
- **Kept out:** the full history rescan stays release-only; it is already outside the gate. [OBS: release-readiness.sh]
- **Deleted:** the spike is removed once the fallback decision is recorded.

## No-new-lane justification

- One workflow, one job, one run line stay unchanged; no matrix, cache, schedule or path filter. [OBS: gate.yml]
- All eight gate checks are preflight or inside the existing `c-tests`; the four dominant steps
  (`c-build`, `c-faults`, `c-tests`, `controls`, ~88 % of the gate) are untouched. [OBS: AUTONOMY §4]
- Measured hosted gate: 152–249 s over the last rows; five-row median `gate_s=194`. A <1 s addition is
  below run-to-run noise and far below the 300 s review trigger. [OBS: ci-runs.tsv; CI-EFFICIENCY]
- Release-only checks run inside the existing 15-minute release job; no new job. [OBS: release.yml]
- Liveness comes from in-step inventories (the `release-assets-selftests.ids` pattern) and existing
  judge limbs, so controls stay **420/420** and steps stay **38/38**. [OBS: release-assets.sh 294–330]

## Measurement plan

1. Baseline: last green hosted row `48376915373` (`gate_s=152`) and the five-row median `gate_s=194`;
   quote the rows, never a remembered figure. [OBS]
2. Local: three alternated before/after `sh tools/gate.sh` runs; median `step-time` for `release-assets`,
   `input`, `hygiene-history`, `c-tests`. Accept if the total delta is <2 s and the four dominant steps
   are unchanged. [REC]
3. Hosted: append the first green PR row to `ci-runs.tsv`; compare its `step-time` lines; review only if
   `gate_s` crosses 300 s. [REC]
4. Release: `sh tools/release.sh --release` dry run; time the asset smoke and the tag guard; record both
   in `CI-EFFICIENCY.md`. [REC]
5. P2: run `sh tools/release-readiness.sh --history` once at the release boundary and record
   `history-scan=full scanned=<n> new=<k>`; never in the gate. [REC]
6. Every new check ships with its must-fail fixture in the same commit; a check whose fixture does not
   fail is a finding, not a pass (the existing `judge-wrong-reason` rule). [OBS: runner-process-tap.sh]

## Risks

- **Top cost risk:** the full P2 rescan (6,927 cpu-s / 796 s wall) being pulled into the gate to "prove"
  the pin. It must stay release-only; the cheap ancestry check is the gate's share. [OBS/REC]
- **Temp-HOME portability:** the installer test can differ on macOS and Linux (XDG vs Flatpak paths).
  Parameterize `HOME`/`XDG_CONFIG_HOME`, use POSIX `sh` only, and assert a file set, not an absolute path.
- **XML parsing without a dependency:** no `xmllint` in the tree; a grep parse is fragile. Use a strict
  line grammar over the project's own fragment plus a malformed fixture, and pin the ES-DE revision read.
- **`.info` key-count change:** it moves the frozen seventeen-key decision and the `keys=<n>/<m>` pair;
  needs a decision record, the pin update and the extra judge limb in one commit.
- **Release-only checks are invisible on PRs:** a broken tag guard is found at tag time. Mitigate with a
  local `release.sh --release --no-gate` rehearsal in the release PR and the synthetic off-main fixture.
- **c-tests token drift:** new assertions change the case's token line; run `tests-inventory` and the
  golden step locally before pushing (the standing "green locally first" rule). [OBS: AUTONOMY §4]
- **ES-DE schema drift:** pin the fetched revision and assert only the keys this project writes, not the
  whole third-party file; record `taken: nothing` in the rights row. [REC]
