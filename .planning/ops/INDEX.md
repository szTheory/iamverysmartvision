# Durable knowledge index (the project's second brain)

Purpose: an agent landing cold in this repository must be able to find every
durable decision, rule and lesson in one hop, and must never re-litigate
something already settled. **If you are about to ask the owner a question, check
this index first.**

## Standing policy (read before doing anything)

| File | Holds |
|---|---|
| `AGENTS.md` | Project instructions: owner direction, workflow, engineering and evidence rules, the milestone ritual pointer |
| `.planning/AUTONOMY.md` | Owner delegation, the discuss fan-out protocol, the verification protocol (shift left), the CI-efficiency rule, **green-locally-before-push**, **process/container/resource cleanup (`ivs-<purpose>`)**, the release/CD flow, the hygiene check, the milestone ritual, local CI replay (`act`, `tools/gate-linux.sh`) |
| `.planning/ops/MILESTONE-RITUAL.md` | The six-step ritual every new milestone runs: refresh rolling roadmap → inspect → fan out → upstream scoping pass → freeze and run → one command; plus the mandatory clean-state close |
| `.planning/ops/GUARDRAILS-v0.5.md` | **Current.** The retarget table W1–W10 carried forward plus W1′ (a display-path field decided by a document), W11 the closed source ledger, W12 rights before bytes extended to documents, W13 enumeration before the read, W14 the claims-conditional invariant, W15 the special-path clean-state limb, W16 the container gate as a phase exit, W17 the present limb; the six atomic commit shapes; the milestone rules (no new step/fault/golden; cost is `cpu_s`, priced locally and monitored hosted, allowance a standing constant; the checkpoint vocabulary; a default is decided by discrimination or an independent oracle, never by fit; rights before bytes; the count-gate contract), the tier ceilings, the definition of done, the discuss/verify boilerplate, the close-state order |
| `.planning/ops/GUARDRAILS-v0.4.md` | **Superseded 2026-11-27, kept as recorded.** Its W1–W10 rows carry forward and bind where `GUARDRAILS-v0.5` cites them; W1's last two clauses are superseded for the display-path fields only by W1′ (D-60) |
| `.planning/ops/GUARDRAILS-v0.3.md` | **Superseded 2026-11-26, kept as recorded.** Its V1–V10 rows carry forward and still bind where `GUARDRAILS-v0.4` cites them; V11 is spent (the ten D-09-06 mechanisms closed at the v0.3.0 close) |
| `.planning/ops/GUARDRAILS-v0.2.md` | **Superseded 2026-11-26, kept as recorded.** Its R-rows are cited by `GUARDRAILS-v0.3` V5/V7 and still bind where cited |
| `.planning/ops/EXEC-RULES.md` | What an executor may and may not do (no `gh`, no tags, never stage orchestrator state) |
| `.planning/ops/RELEASE-OPS.md` | The release step order and the checks P1–P8 |
| `.planning/ops/PLAN-LESSONS.md` | Numbered planning lessons 1–32; cite them by number in plans |
| `.planning/ops/verify-push.sh` | Helper for the verification-push shape |

## Project state (the current truth)

| File | Holds |
|---|---|
| `.planning/PROJECT.md` | What this is, Core Value, requirements by state, constraints, the Decision Register (owner decisions, delegated decisions, recommendations, open questions) |
| `.planning/REQUIREMENTS.md` | The current milestone's REQ-IDs and traceability (archived per milestone under `.planning/milestones/`) |
| `.planning/ROADMAP.md` | The rolling roadmap: near / mid / long horizons, plus the archived milestone detail |
| `.planning/STATE.md` | Frontmatter state, current position, releases, accumulated context |
| `.planning/MILESTONES.md` | What shipped, per milestone, with the key accomplishments |
| `.planning/RETROSPECTIVE.md` | What worked, what was inefficient, patterns, key lessons, cross-milestone trends, and **"Carried Into the Next Milestone"** |
| `.planning/CI-EFFICIENCY.md` | Append-only hosted-run log and the cost rule: budget 7.8, revisit 8.3, the pre-committed lever order, per-phase checkpoints |
| `.agents/skills/ops-hygiene/SKILL.md` | **The discoverable entry point for subagents.** Local-first before any push (`gate.sh` under both shells, `hygiene.sh`, `gate-linux.sh`, `act` for workflow shape), cheap consistency checks before long suites, the post-run CI efficiency review, `ivs-<purpose>` container naming and removal, and the process/temp-tree cleanup checklist. Adds no rule of its own: it points at `AUTONOMY.md` section 4 and section 9 |
| `.planning/ci-runs.tsv` | The machine-readable hosted rows the cost rule is computed from |
| `.planning/milestones/<version>-*/` | Archived phases, requirements, roadmap, context and close record for a shipped milestone |
| `.planning/MILESTONE-CONTEXT.md` | **Current milestone only.** The frozen upstream artifact: why this milestone, the phase shape, the frozen decisions, the verification strategy, the cost arithmetic, the risks, and what it refuses. Replaced wholesale at each milestone opening; archived as `<version>-CONTEXT.md`. **Absent between milestones** — v0.5.0's copy is `.planning/milestones/v0.5.0-CONTEXT.md`, and the next opening writes the current one |
| `.planning/research/v<version>-scoping-*.md` | The five frozen upstream scoping outputs of the current milestone (phase decomposition, gate cost, rights/format/packaging, verification, guardrails/autonomy) |
| `data/claims.json` | The claim ledger: every claim with its profile, evidence tier, artifact and standing |
| `data/discrepancies.json` | Conflicts and pinned defaults with their resolvers |
| `data/expected/important-gates.ids` | The registry that ties each requirement to a mechanism that cannot pass vacuously |
| `data/expected/handoffs.ids` | Items only a human can judge (D10, D11, H7-1/H7-2 look and listen) — never evidence, never citable by a claim |

## Rules of the second brain

1. **Write it once, then cite it.** A rule that exists in two places will drift;
   put it in one file and reference it by path and section.
2. **Label the claim.** `[OBS]` observed in the repo, `[INF]` inference,
   `[REC]` recommendation, `[UNK]` unknown. Owner decisions, delegated
   decisions, recommendations and open questions stay in separate tables in
   `PROJECT.md` so a recommendation is never mistaken for a decision.
3. **Recompute figures, never quote them.** Cost medians, counts and coverage
   are derivable from committed files. A quoted figure that disagrees with the
   file is a defect; record the correction where the stale figure lives.
4. **Archives are append-only.** A correction to a frozen oracle or an archived
   record is an appended note with its own commit, never an edit of the frozen
   line.
5. **Close the loop.** A lesson becomes a check, a control, a guardrail row or a
   ledger entry — otherwise it will recur. "We learned X" with no mechanism is
   not a lesson, it is a note.
