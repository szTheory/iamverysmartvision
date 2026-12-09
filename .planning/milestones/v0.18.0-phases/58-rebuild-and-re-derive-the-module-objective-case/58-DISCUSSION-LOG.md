# Phase 58: Rebuild and Re-derive the Module Objective Case - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-09
**Phase:** 58-rebuild-and-re-derive-the-module-objective-case
**Areas discussed:** Opening records act, Committed case and driver, Gate registration timing, Re-derivation, Controls and corrupted expectations, Wrapper and exit-code fix, Records

---

## Opening records act

| Option | Description | Selected |
|--------|-------------|----------|
| One `58-P2-CENSUS.md` carrying the census and owner packet | Single records file; handoff row in `handoffs.ids` | ✓ |
| Separate census and owner-packet files | Two records files | |
| Owner packet in `PROJECT.md` only | No dedicated census file | |

**User's choice:** None asked — reversible technical; decided autonomously.
**Notes:** The census boundary (tokens, short SHAs, path reachability only; no matched text, no absolute path) and the three lawful dispositions are fixed by GUARDRAILS-v0.18 §10 and the upstream scope §3.

---

## Committed case and driver

| Option | Description | Selected |
|--------|-------------|----------|
| New `--mode objective` in the committed probe + standalone `tests/libretro-objective.sh` | Expectations in `data/expected/libretro-objective.ids`; driver committed standalone | ✓ |
| New probe mode + case wired into `runner-process-tap.sh` and the inventory now | Registers the case in the fast gate immediately | |
| Separate C driver binary | New build target outside the existing probe | |

**User's choice:** None asked — reversible technical; decided autonomously.
**Notes:** The probe is the existing committed fake frontend; the witness ids file is source-cited and digest-frozen before the first run.

---

## Gate registration timing

| Option | Description | Selected |
|--------|-------------|----------|
| Keep local in Phase 58; Phase 59 registers or records non-promotion | Registration follows the pre-committed cost rule | ✓ |
| Register in the fast gate now, demote in Phase 59 if cost fails | Admits the case before the cost measurement | |

**User's choice:** None asked — reversible technical; decided autonomously.
**Notes:** 57-VALIDATION Wave 0 ("no recurring test/CMake/probe edit until the gate passes; if it passes, a later phase decides recurring coverage and cost") and ROADMAP Phase 59 criterion 3 both place registration in Phase 59.

---

## Re-derivation

| Option | Description | Selected |
|--------|-------------|----------|
| Re-derive from authored source before reading the Phase 57 receipt | Cite file:line; prove the derivation commit an ancestor of the first run | ✓ |
| Copy values from `57-ORACLE.md` | Faster, but the oracle is a frozen record, not a source | |

**User's choice:** None asked — required by GUARDRAILS-v0.18 §4 (D-107 applied to a recurring case).
**Notes:** The receipt is corroboration only.

---

## Controls and corrupted expectations

| Option | Description | Selected |
|--------|-------------|----------|
| Four controls + two corrupted-expectation stand-ins (video lane and PCM lane) | Two lanes need two stand-ins | ✓ |
| Four controls + one corrupted-expectation stand-in | One lane only | |

**User's choice:** None asked — required by the frozen control matrix and upstream scope §4.
**Notes:** Each control rejects exactly its named predicate; each stand-in fails at its named predicate while the rest pass.

---

## Wrapper and exit-code fix

| Option | Description | Selected |
|--------|-------------|----------|
| Initialise watchdog state in the parent; synthetic-report `self-control` mode | Direct regression for the Phase 57 `set -u` defect | ✓ |
| Reuse the Phase 57 wrapper as-is | Carries the exit-code defect | |

**User's choice:** None asked — required by ROADMAP Phase 58 criterion 5.
**Notes:** The synthetic all-pass exits 0; a forced rejection exits non-zero, under `set -u`.

---

## Records

| Option | Description | Selected |
|--------|-------------|----------|
| `58-RECEIPT.md` digest-bound plus committed source | Exit artifact | ✓ |
| Receipt only | No committed source | |

**User's choice:** None asked — required by the milestone's definition of done.
**Notes:** Generated content stays in the build tree or a per-task temp dir.

---

## Claude's Discretion

None — no question was delegated with "you decide".

## Deferred Ideas

- Registration in the recurring `runner-process` fast gate and the promotion controls — Phase 59.
- Any release, tag, version, package member, claim or dependency change — out of scope.
- Independent accuracy, hardware, title or raw STIC/PSG evidence — the case is a regression guard only.

## Decided autonomously

[auto] [Gate timing] — Q: "Register the case in the fast-gate suite now or keep it local until Phase 59?" → Selected: "Keep local in Phase 58; Phase 59 registers or records non-promotion" (reversible technical — decided autonomously: one inventory row to add/remove, and both 57-VALIDATION Wave 0 and ROADMAP Phase 59 criterion 3 put registration after the cost decision)
[auto] [Case id] — Q: "What id does the case carry?" → Selected: "runner-process.libretro.objective" (reversible technical — decided autonomously: a string used in report lines and one eventual inventory row)
[auto] [Probe interface] — Q: "How does the driver reach the probe?" → Selected: "New --mode objective with --objective-ids and --objective-role" (reversible technical — decided autonomously: probe flags are internal to the committed harness)
[auto] [Witness file] — Q: "Where do source-cited expectations live?" → Selected: "data/expected/libretro-objective.ids, frozen by digest" (reversible technical — decided autonomously: a committed data file, digest re-taken if edited)
[auto] [Driver script] — Q: "Where does the shell wrapper live?" → Selected: "Committed tests/libretro-objective.sh, standalone" (reversible technical — decided autonomously: folded into runner-process-tap.sh on admission or edited in place)
[auto] [P2 census] — Q: "One file or several?" → Selected: "One 58-P2-CENSUS.md carrying the census and owner packet" (reversible technical — decided autonomously: a records file of appended notes)
[auto] [Handoff row] — Q: "Where does the owner packet handoff live?" → Selected: "H18-1 handed-off evidence: none in data/expected/handoffs.ids" (reversible technical — decided autonomously: one ledger row)
[auto] [Oracle citation] — Q: "How to fix the ticks_per_cpu_cycle citation?" → Selected: "Append a note citing data/profiles/intv-2609-ntsc-family-p1.json:87-96; never edit the frozen record" (reversible technical — decided autonomously: appended text in its own commit)
[auto] [57-VALIDATION] — Q: "How to reconcile it?" → Selected: "Append a closing note recording the frozen pass and Phase 58 supersession" (reversible technical — decided autonomously: appended text; the record is not rewritten)
[auto] [Rewrite record] — Q: "Where to record the executed rewrite?" → Selected: "Update the PROJECT.md decision row to executed, with new tip SHA and backup paths" (reversible technical — decided autonomously: a records edit, revertible)
[auto] [Corrupted expectation] — Q: "How many stand-ins?" → Selected: "Two scratch ids copies (video lane and PCM lane), each failing its named predicate" (reversible technical — decided autonomously: scratch files under the temp dir)
[auto] [Receipt] — Q: "What artifact does Phase 58 exit with?" → Selected: "58-RECEIPT.md, digest-bound, plus committed source" (reversible technical — decided autonomously: a records file)
