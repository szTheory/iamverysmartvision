# Requirements: iamverysmartvision

**Milestone:** v0.8.0 The Real Executive
**Defined:** 2026-12-02
**Core Value:** A deterministic, observable machine core whose every compatibility claim is bound to an exactly named profile and independent evidence — never an unqualified "it runs Intellivision games" label.
**Scope record:** `.planning/milestones/v0.8.0-CONTEXT.md`, amended by
`.planning/milestones/v0.8.0-SCOPE-AMENDMENT.md` (D-87). **Guardrails:** `.planning/ops/GUARDRAILS-v0.8.md`.
**Prior art this milestone builds on:** `.planning/ops/SMOKE-2026-12-02-retroarch.md` (the smoke test and the
diagnostic spike that localized the fault).

The v0.7.0 set (5 requirements, all Complete) is archived in
`.planning/milestones/v0.7.0-REQUIREMENTS.md`; v0.6.0 (5: 4 Complete, `TOOL-14` Deferred and later restored),
v0.5.0 (4 Complete), v0.4.0 (5 Complete), v0.3.0 (9 Complete), v0.2.0 (8 Complete, 2 Deferred) and v0.1.0
(50 Complete) in their own archives. Numbering continues per category; the boot category starts at `BOOT-01`.

**This milestone mints at most one claim, and only if `BOOT-04` passes.** `claims=29` and `provisional=28` are
printed with their condition on the same line (`GUARDRAILS-v0.8` cites W14′). If `BOOT-04` passes, `D-85`
authorises exactly one `provisional` row in the project's only allowed wording for this tier; nothing reaches
`measured-hardware`, and `CL-0002` remains the only `established` claim. **A cartridge that draws a frame is
not a cartridge that is playable**, and no requirement below may be read as saying otherwise (D-81).

## v0.8.0 Requirements

### The boot

- [x] **BOOT-01** — **The cause of the failed cartridge transfer is measured.**
  The isolated CP-1610 call must reach the target encoded by its instruction and save the return
  address. If the call is correct, D-82 and A18 require the upstream location and producer to be
  recorded. Every production fix follows the failing regression committed under W29. An original
  synthetic program drives a call through RAM and reports the cartridge entry it reached.
  *Exit figure:* the vector's own id passing, the measured cause, and `boot-transfer target=5054`.

- [x] **BOOT-02** — **The Executive ROM reaches its display-enable write.** On the operator's own images, the
  boot probe reports `stic.regs20-display=1` when the live latch is set by the STIC's `$0020` strobe, and every
  cause found between the `BOOT-01` diagnosis and that figure is either a named test or a recorded gap with an owner
  and a reversal. The figure is a **state**, not an absence of faults (W31): the core reports
  `fault_reason none` while executing `FFFF` for ever, and the smoke record proves it.
  *Exit figure:* `stic.regs20-display=1` on the operator run, recorded with its command.

- [x] **BOOT-03** — **The operator's own cartridge file is usable without a throwaway script.** A build-only
  reader takes the operator's raw cartridge file and hands the core the bytes it needs,
  with its rights row landed **before** its first line (W12.1), no `.cfg`, no bank switching, no persistence,
  and nothing installed or shipped: `prefix-files=11` unmoved, `binaries-listed=0`, and an absence case in
  `release-assets` proving it is not an archive member.
  *Exit figure:* the reader's own pass line plus the absence case id.

### The picture

- [x] **BOOT-04** — **A run with a commercial cartridge produces a nonblank frame.** The presenter uses the runner's PPM converter. On operator content, the measurement reports `distinct-colours>1` at a named frame index, with the frame index and the count printed
  together. A **handoff row** `H31-1` records the one thing no tool can judge — a person seeing a picture in
  their own RetroArch — with `evidence: none` and a precondition that is the printed figure (W27/W30).
  *Exit figure:* `frame=<n> distinct-colours=<m>` with `m>1`, plus `H31-1` with its precondition row.

### The close

- [x] **BOOT-05** — **The claim, the rights record and the release decision are one line each.** At most one
  `provisional` claim in the allowed wording with its condition on the same line (D-85); the D-83 rights disposition for the operator images and earlier smoke excerpt; the archive and
  the clean-state reconciliation of `MILESTONE-RITUAL.md` §7; and a release decision that is either
  `PUBLISHED v0.7.0 (prerelease)` or `READY, NOT PUBLISHED: blocked by P<n>` — the software version follows
  the last published one (`D-80`), never the milestone label.

## Traceability

| Requirement | Phase | Status | Evidence (the printed figure a stranger checks) |
|---|---|---|---|
| BOOT-01 | 34 | Complete | `cpu.J.jsr-ram-target`, `boot-transfer target=5054`, and the measured graphics read in the Phase 34 smoke correction |
| BOOT-02 | 36 | Complete | `stic.boot.grom-read-while-blank` and `stic.regs20-display=1` at tick 299572 |
| BOOT-03 | 35 | Complete | `flatwrap-core-load=pass`, `flatwrap-unlisted-member`, and `prefix-files=11` |
| BOOT-04 | 37 | Complete | `frame=5 distinct-colours=9`, `runner-process.judge.picture-nonblank` and H31-1 |
| BOOT-05 | 38 | Complete | `PUBLISHED v0.7.0 (prerelease)`, verified P1–P8, and milestone close record |

*Rows are filled at each phase's close from the figure its own step printed, never quoted from another record.*

## Out of Scope (v0.8.0)

| Refused | Why |
|---|---|
| Any compatibility label, percentage, or "playable" outside its claim tier | D-81, D-85, W14′ |
| Input, progression, audio or playability measurement | D-81 — a different milestone with a different oracle; this one's words are "boots and draws" |
| A real-RetroArch lane in the gate, or a screenshot comparison as a phase exit | W27/W30 — it needs a GUI; it is a handoff row with a gate-checked precondition |
| A committed EXEC, GROM, cartridge, digest or path of the operator's images | D-83, R3, D-11 |
| An adapter shim, an image patch, or "skip the boot" as a route to a picture | D-82 |
| A new gate step, fault, golden or control | I18; `steps=38 faults=238 goldens=29 controls=420` |
| `.cfg`, bank switching, Intellicart/CC3/JLP/LTO, persistence, a content database | D-84, FMT-01..03, OQ8 |
| Installing or shipping the module, the `.info`, the reader or any host | D-35/D-48/D-49; `prefix-files=11` |
| A second frontend adapter | D-13; `D-79` deferred it on its own condition |
| Any tier move, or a `measured-hardware` row | W14′, R12, D10 unperformed |
