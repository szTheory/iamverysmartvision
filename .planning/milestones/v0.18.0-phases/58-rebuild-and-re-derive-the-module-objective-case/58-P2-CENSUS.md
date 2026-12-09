---
status: recorded
created: 2026-12-09
phase: 58-rebuild-and-re-derive-the-module-objective-case
---

# Phase 58 P2 census, executed-rewrite record and owner packet

This file is a records act, not a rights decision and not a history action. It
records only tokens, short SHAs and path reachability. It contains no matched
text, no absolute home path (the `/tmp` replacement and backup paths named below
are the only absolute paths the executed-rewrite record requires), no personal
name and no digest of owner material.

## P2 census

The `--history` scan reports four findings with the token
`hygiene-history-home-path`. Each finding is recorded here as a
`(token, short-SHA)` pair and nothing else:

| Token | Short SHA |
|---|---|
| `hygiene-history-home-path` | `50a2e75893` |
| `hygiene-history-home-path` | `1742dc1c27` |
| `hygiene-history-home-path` | `0f82586a87` |
| `hygiene-history-home-path` | `39858f8414` |

**Reachability:** all four are ancestors of the pre-rewrite `origin/main`. They
share one cause: one historical planning file at those trees.

**The one historical relative path:**
`.planning/phases/47-localize-missing-playfield-geometry/47-UI-REVIEW.md`.

**What the matched text is (a description, never a quotation):** an absolute
home path containing a personal user name. The text itself is not reproduced
here, and no digest of it or of the owner material around it is recorded.

**Current tree clean:** the current tracked tree carries no such finding; a
fresh `--tree` scan passes. **Archived copy clean:** the current archived copy
of the same record under `.planning/milestones/v0.12.0-phases/` is clean, and
`hygiene.sh --tree` passes.

**Main-only subset:** the `--all` scan also reaches unpublished local branches,
so the four pairs above are a main-only subset of the reachable history and do
not by themselves clear P2. This census creates no pin entry, advances no
`scanned-through` marker, and does not move
`data/expected/hygiene-history-pinned.ids` or `tools/check/hygiene-baseline.txt`.

## Executed-rewrite record

The owner-authorized history rewrite was executed on 2026-12-09 as a separate
owner act, not milestone work:

- **Local rewrite:** `git filter-repo --replace-text /tmp/ivs-replace.txt`.
- **Force-push:** all branches and `main` were force-pushed after temporarily
  lifting ruleset `28169379` and the classic `main` protection; both were
  restored afterwards.
- **Backups:** `/tmp/ivs-pre-rewrite-2026-12-08.bundle` and
  `/tmp/ivs-pre-rewrite-final-2026-12-08.bundle`.
- **Post-rewrite tip recorded at the rewrite:** `f7d934b2` (later records
  commits follow it).

A fresh post-rewrite check is recorded above; this file does not claim P2 is
cleared beyond what that fresh check shows, and it does not purge the pull
request refs GitHub keeps.

## Owner packet: the three lawful dispositions

The disposition is owner-only. Each lawful option and its consequence:

1. **Option 1 — accept the published occurrence.** The occurrence stays in the
   published history. Release stays blocked until the occurrence is accepted in
   the decision register.
2. **Option 2 — authorize the rewrite.** Performed 2026-12-09 (recorded above).
   This is owner-only and irreversible: it force-pushes rewritten history and
   does not purge GitHub pull request refs. It was executed only after a local
   backup.
3. **Option 3 — request a GitHub Support purge.** External and not guaranteed;
   it is a request to a third party, not a project action.

The decision-register evidence expected for whichever option the owner records
is a recorded choice with no name, path or matched text. This packet performs no
history action and creates no rights row; the P2 census is not a rights item.
The accompanying handoff row is `H18-1 handed-off evidence: none` in
`data/expected/handoffs.ids`.
