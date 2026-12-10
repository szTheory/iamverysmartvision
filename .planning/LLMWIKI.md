# LLM Wiki — the `.planning` second brain

**What this is:** the index to the durable project knowledge in `.planning`.
Treat it as the canonical entry point when you need to know *why* something is
the way it is, what was already tried, or what the owner has already decided.
It is not a status page (that is `STATE.md`) and not a claim ledger (that is
`data/claims.json`).

**Update rules:** update the owning canonical page instead of appending a
second copy; label provenance and status on new reference material; convert a
recurring lesson into a gate or a test, not another paragraph.

---

## Canonical project records

| Need | Read |
|---|---|
| What this is, core value, requirements, constraints, decision register | [`PROJECT.md`](PROJECT.md) |
| Current milestone scope and traceability | [`REQUIREMENTS.md`](REQUIREMENTS.md) |
| Phase structure, conditional/drop rules, rolling roadmap | [`ROADMAP.md`](ROADMAP.md) |
| Current position, blockers, deferred items | [`STATE.md`](STATE.md) |
| Shipped milestones and their outcomes | [`MILESTONES.md`](MILESTONES.md) |
| Lessons by milestone | [`RETROSPECTIVE.md`](RETROSPECTIVE.md) |
| Owner policy: autonomy, gates, rights, CI, releases | [`AUTONOMY.md`](AUTONOMY.md) and root [`AGENTS.md`](../AGENTS.md) |
| Agent working rules for this repo | [`../.claude/CLAUDE.md`](../.claude/CLAUDE.md) |

## Reference intelligence

| Topic | Read |
|---|---|
| Sibling-emulator lessons (determinism, API, rights, CI, release, footguns) | [`intel/EMULATOR-LESSONS.md`](intel/EMULATOR-LESSONS.md) |
| CI cost and efficiency measurements | [`CI-EFFICIENCY.md`](CI-EFFICIENCY.md) |
| Windows build notes | [`WINDOWS.md`](WINDOWS.md) |
| Domain and controller research | [`research/`](research/) |
| Operations, guardrails, smoke runs, release checks | [`ops/`](ops/) |
| Planted ideas not yet in scope | [`seeds/`](seeds/) |
| Archived milestone records | [`milestones/`](milestones/) |

## High-signal rules that recur

- **A green test that cannot fail is not evidence.** Every gate needs a named
  fault or negative control that demonstrably bites, and a hand-derived
  expectation committed before the run.
- **A hash proves identity, not rights or accuracy.** Keep rights-bearing
  content out of the tree; keep independent expected values separate from the
  implementation that is judged.
- **Determinism is a gate, not a claim.** Measure it (object-level lint,
  cross-platform hash equality, no-FP lane) and keep host clocks, filesystems
  and presentation policy out of the machine.
- **One canonical local command, measured before changing CI.** Record
  `no-change` decisions; annotate timeouts with measured samples.
- **Lessons become gates.** If the same lesson appears twice in the
  retrospective, add the check.
- **A green gate the owner cannot see is not a visible result.** End every
  milestone with a build the owner can run and a named check (D-110). Measure
  the installed artifact, not just the source tree.

## Recent additions

- 2026-12-09 — [`intel/EMULATOR-LESSONS.md`](intel/EMULATOR-LESSONS.md): 78
  high-signal takeaways from a read-only survey of 20 sibling emulator projects,
  with citations and an adopt-now/next/defer plan.
- 2026-12-09 — same page, section 10: the owner-supplied cross-project review
  was checked against this repo by five read-only lenses. What was already
  satisfied, what was adopted (visible result, process measurement, shared
  constants), what was stale, and the confirmed external-oracle gap.

---

*Last updated: 2026-12-09.*
