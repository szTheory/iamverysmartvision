---
phase: 58-rebuild-and-re-derive-the-module-objective-case
status: secured
threats_total: 12
threats_closed: 12
threats_open: 0
asvs_level: 1
verified: 2026-12-09
---

# Phase 58 — Security Verification

Threat register authored at plan time across `58-01-PLAN.md`, `58-02-PLAN.md` and `58-03-PLAN.md`.
All 12 threats verified closed against the implementation at HEAD. ASVS L1; verification went
beyond L1 where cheap (live positive, four controls, two corrupted stand-ins, `sh`/`dash`
self-control, and a tampered-digest / out-of-range-coordinate negative control).

## Threat verification

| Threat ID | Category | Severity | Disposition | Evidence |
|-----------|----------|----------|-------------|----------|
| T-58-01 | Information disclosure | high | mitigate | `58-P2-CENSUS.md` carries the four `(token, short-SHA)` pairs, one relative path, reachability, the main-only distinction and the three-disposition owner packet; no absolute home path, no matched text, no personal name, no owner-material digest. |
| T-58-02 | Tampering | high | mitigate | `data/expected/libretro-objective.ids` cites every key group to source `file:line`; the ids commit is an ancestor of the first run; the wrapper verifies the ids SHA-256 and derivation-commit ancestry before the first child. |
| T-58-03 | Tampering | high | mitigate | One judge serves positive and all four controls; each rejects exactly its named first predicate (`score`, `beacon-move`, `initial`, `pcm-tone`) with liveness and the unaffected lane live. |
| T-58-04 | Tampering | high | mitigate | Two scratch ids copies, each changed in exactly one anchored row and proven distinct; each fails at its named predicate while every other passes. |
| T-58-05 | Tampering / DoS | high | mitigate | `rc`/`hung`/`wdbad` initialised in the parent; synthetic all-pass and forced-rejection self-control under `sh` and `dash`, rc 0. |
| T-58-06 | Tampering / DoS | high | mitigate | `on_video` validates width/height/pitch before indexing; `obj_load_coords` refuses out-of-range coordinates at load time; `on_audio_batch` validates extent and bounds before the stereo loop. Live out-of-range negative refused. |
| T-58-07 | DoS | medium | mitigate | Armed 15 s watchdog with marker-before-TERM and reap; `mktemp -d` scratch with cleanup trap; quoted paths; no `eval`. |
| T-58-08 | Tampering / DoS | high | mitigate | The control path drives the identical probe/mode and shares the geometry/extent validation; malformed input is a named `delivery` finding. |
| T-58-09 | DoS | medium | mitigate | Controls use the copied watchdog, `mktemp -d` scratch and quoted paths; no `eval`. |
| T-58-10 | Tampering / DoS | high | mitigate | `tests/runner-process-tap.sh`, `data/expected/tests/runner-process.ids`, `tests/CMakeLists.txt` and `host/libretro/ivs_libretro.c` unchanged; no callback/geometry case retired; the only post-preservation probe change is the CR-01 bounds strengthening. |
| T-58-11 | DoS | medium | mitigate | Preservation path uses the armed watchdog, marker-before-TERM, reap, `mktemp -d` scratch with cleanup trap, quoted paths and no `eval`. |
| T-58-SC | Supply chain | low | mitigate | No CMake/dependency/package change; new tracked source is project-authored with an SPDX MIT header. |

## Unregistered flags

None. The code review's CR-01 (an unvalidated ids coordinate) maps to the existing
ids/callback trust boundary (T-58-02 / T-58-06) and is closed at HEAD by `7fdcd976`.

## Auditor notes (non-blocking)

- CR-01 was a genuine out-of-bounds read; the committed fix is present and its refusal was
  reproduced live. The receipt's appended post-review note records the pre-fix binding unchanged
  plus the post-fix probe/wrapper digests, which were re-computed and match.
- `distinct-words-min 2` has no row-level citation but is traceable to the cited palette/pixel
  group and the fixture draw; the plan's standard is one citation per key group.
- The synthetic self-control does not execute `run_one`; T-58-05's exit-code path is proven
  structurally (parent initialisation) plus by the real positive/control runs.
