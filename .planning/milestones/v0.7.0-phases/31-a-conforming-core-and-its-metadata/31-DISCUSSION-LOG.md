# Phase 31 — Discussion Log

**Mode:** smart discuss (autonomous), 2026-11-30.

No question was put to the owner. Every grey area this phase has is already answered by a frozen
upstream record — `GUARDRAILS-v0.7.md`'s W24, I15, I16, I17, R17 and the A12 atomic shape,
`.planning/research/v0.7.0-scoping-frontends.md` §3.2 and §4.2, and `REQUIREMENTS.md`'s FE-01. Per
smart-discuss sub-step 1, a decided question is not re-asked; re-asking one is the defect.

## Areas and where each answer comes from

| Area | Question | Answer | Its record |
|---|---|---|---|
| Contract | What is pinned, and in how many files? | names in both directions from `libretro-symbols.ids`, imports from `libretro-imports.ids`, shape from `libretro-abi-shape.ids` — three files | W24 |
| Contract | May the header be vendored? | No. Project-authored, no copied constant table | R17 |
| Contract | May the core gain a seam for the adapter? | No | R9 (cited by GUARDRAILS-v0.7 §1.1) |
| Contract | Does the module ship? | No — `pkg-install-files=11`, `binaries-listed=0` | I16 |
| Contract | May the gate grow a step? | No — `steps=38 faults=238 goldens=29` | I15 |
| Input | Is the input table total? | Yes — 31 bits, mapped or `unmapped: <reason>`, `mapped + unmapped = 31` printed | I17 |
| Packaging | What is the commit shape? | A12, one commit, rights row included | GUARDRAILS-v0.7 §1.4 |
| Boundary | Which phase owns the `.info`? | The file, its key pin and its parse case are A13's (Phase 32); Phase 31 lands the rights row | §1.4, A13 vs the ROADMAP goal sentence — resolved in CONTEXT.md |
| Cost | May this phase assume room? | No. 0.98 hosted cpu-s remains and the frozen price is 1.63, so the plan prices from its own start commit and lever 1 binds | STATE.md, Phase 30 checkpoint decision |

## Decided autonomously

[auto] [Harness] — Q: "Where do the three pin cases live?" → Selected: "inside the existing `runner-process` suite as new ids, not as a new step" (reversible technical — decided autonomously: an ids line and its registry row)
[auto] [Harness] — Q: "How does the module get dlopened for the one-frame case?" → Selected: "the existing `host-symbols.sh` plus a `judge` case that dlopens the built artifact, reusing the shim's mechanism" (reversible technical — decided autonomously: one case body)
[auto] [Naming] — Q: "What are the new count tokens called?" → Selected: "`libretro-abi`, `libretro-imports`, `libretro-abi-shape`, `libretro-input`, as the ROADMAP and W24/I17 already spell them" (reversible technical — decided autonomously: a token rename inside one step)
[auto] [Layout] — Q: "Where does the adapter source live?" → Selected: "`host/libretro/`, beside the existing build-only host and outside `core/`" (reversible technical — decided autonomously: a directory move with no published consumer)
[auto] [Build] — Q: "Which preset builds the module?" → Selected: "the existing dev preset gains a `MODULE` target; no new preset" (reversible technical — decided autonomously: a target, not a configuration)
[auto] [Data] — Q: "How is the 31-bit mapping table stored?" → Selected: "one committed ids file in the project's existing `data/expected/*.ids` shape" (reversible technical — decided autonomously: a data file and its reader)

## Reversal

An autonomous decision is reversed by editing it in `31-CONTEXT.md` or by re-running discuss for this
phase, before planning starts. There is no confirmation step; this log is the audit trail.
