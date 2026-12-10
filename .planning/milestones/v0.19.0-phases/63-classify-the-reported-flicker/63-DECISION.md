# Phase 63 Decision Record: the reported flicker and the exit it lands

Plan 63-05, FLK-05, D-103, D-111. This record is written and committed **before** the owner run of handoff `H63-1` is performed, and it is append-only: the classification vocabulary, the drop rule and the authored counts below are frozen first, and any owner result is appended **after** them as a later section. No line above an appended section is edited by a measurement. An enumeration or rule written after the result is known cannot be told from a fit, which is the whole reason the order is fixed here.

The reported title is cited only as `SEED-261204-q8m`. This record carries no title count and no title name.

## The classification vocabulary

Exactly five labels, and nothing else:

- **same defect** - the title shows the mechanism this phase reproduces;
- **authentic guest intent** - the title's own program intends the blank or transition;
- **policy default** - the shipped STIC policy produces it;
- **host presentation** - the host or frontend introduces it after the core delivers a frame;
- **unknown** - not yet distinguished.

The current label is **unknown**: the mechanism is classified, and the title itself has not been observed. `same-defect` requires either zero blank frames in the owner table or an authored reproduction; the Phase 61 display-path fix alone is **not** evidence for it.

## The evidence limbs (committed this phase)

- Authored register-window guests: `diag-flicker-1-{steady,skip,late,early}` with hand-derived `displayed` vectors and pixels, plus the in-process `stic.window.reg-edges` (five limbs, blocked counter and latch) and its same-helper control `stic.judge.reg-window-edges` (FLK-02).
- Core-to-host 1:1 delivery: `runner-process.host.delivery-1to1` over 13 frames and `runner-process.judge.host-delivery-1to1` (FLK-03).
- Pure flicker classifier: `video.flicker.steady` and the three must-fail judges `video.judge.flicker-{extra-blank,dropped-frame,stalled-transition}` (FLK-04).
- Owner-local probe and handoff: `tools/flicker-probe.sh`, its five synthetic-report cases and `H63-1 not-performed` (FLK-01 probe).

## The two limbs a first reading confuses

The register window is `[S_k, S_k + reg_window_ticks)`. The derivation names five limbs; two of them, which the gathered context mixed, are separated here:

- **early** = the *before-open blocked* limb (`S_k - 4`): dropped, frame blank.
- **accepted twin** = the distinct *last-inside* limb (`S_k + reg_window_ticks - 4`): accepted, frame displayed. It is not the early limb.

## The authored census (frame-9 `$0020`, authored counts only)

Under the shipped display-on policy, measured with the project's own guests:

- late, out-of-window write: `blocked_writes 1`, frame blank;
- accepted last-inside twin: `blocked_writes 0`, frame displayed.

These are **authored counts**, never title counts.

## The drop rule (frozen before the owner run)

- Zero blank frames in the owner table among displayed frames closes **same-defect**.
- Any blank frame, or an observed cluster of transition frames, is recorded for `VIS-03`, which owns title-specific transition flicker under its own gate.

## The D10 resolver

`D10-VID-08` (the display strobe and the latch, at swept offsets), supported by `D10-VID-06` and `D10-VID-03`. D10 remains open and unperformed; this phase names the resolver and does not answer it.

## The handoff and the requirement status

`H63-1` is recorded `not-performed` in `data/expected/handoffs.ids`, pinned in `tools/check/steps/claims.sh`, and paged at `## H63-1` in `docs/handoffs.md`. FLK-01's per-title table is **not performed** by this phase, so FLK-01 stays `Pending`; the phase records that honestly rather than converting an unperformed handoff into a pass. FLK-02, FLK-03, FLK-04 and FLK-05 are Complete by their committed evidence, and FLK-05 is excluded from the important-gates coverage set as a close-record-only requirement.

## The exit this record lands

The mechanism is classified and quantified; the resolver and the owner procedure are named; the title label is **unknown**; no claim, package or release member is minted. The reversal evidence is the drop rule above: an owner table with zero blank frames closes same-defect, and an observed transition cluster re-opens `VIS-03` under its own gate.

---

*Appended sections, if any, follow this line and are added only after the owner runs `H63-1`. Nothing above is edited by an appended section.*

## The owner run (appended 2026-12-10)

The owner performed `H63-1` on 2026-12-10 with the committed probe against their own images under `refs/`; the table is owner-local and uncommitted, and only its qualitative disposition is recorded here. The frozen drop rule was applied: the table shows blank frames, so the zero-blank **same-defect** close did not apply, and the blank/transition pattern is recorded for `VIS-03`. The label remains **unknown**; the register-window/`$0020` policy is the leading candidate rather than the graphics-RAM gate, but that is not asserted for the title without `D10-VID-08` and the `VIS-03` analysis. The handoff row is now `handed-off` with `evidence: none`, and `FLK-01` is Complete because the per-title table was produced locally, not because its result is evidence for any claim. No title count, byte, digest, capture or name is recorded.
