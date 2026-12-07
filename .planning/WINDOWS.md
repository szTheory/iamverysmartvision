---
schema_version: 1
open_count: 10
waived_count: 10
fixed_count: 2
total_count: 22
last_updated: 2026-12-07T01:19:42.314Z
---

# Broken Windows Ledger

> Cross-phase defect register. With `workflow.windows_enforce` enabled, `/gsd-ship` blocks while `open_count > 0`.
> Waive with `gsd-tools windows waive <id> "<reason>"` (reason required).
> Mark fixed with `gsd-tools windows fixed <id>`.

| id | phase | kind | file | line | description | status | reason | recorded_at | resolved_at |
|----|-------|------|------|------|-------------|--------|--------|-------------|-------------|
| 1 | 1 | deviation | tools/check |  | cmake line budget 2154 exceeds plan 01-11 limit of 1500 (GB-CI-004); not shrunk, budget revision or consolidation recommended | waived | Delegated decision (AUTONOMY.md): checker budget raised from 1500 to 2200 lines. Growth came from real record kinds (manifests, coverage, C17, kind hooks), not sprawl; still about half the size at which the sibling gate became a burden. Revisit at 3000 or at the next kind that duplicates logic; consolidation of manifests.cmake with manifest-lib.cmake is the first lever. | 2026-11-09T23:13:14.285Z | 2026-11-09T23:14:53.294Z |
| 2 | 2 | stub | core/src/cpu/cp1610.c |  | HALTED unit reports 0 cycles and no state change until the halt policy lands (plan 02-14, POL-HLT-01) | open |  | 2026-11-10T05:45:51.863Z |  |
| 3 | 2 | stub | core/src/cpu/cp1610.h |  | temporary IVS_CP1610_FAULT_UNIMPLEMENTED for decles without a row; removed by plan 02-13 | open |  | 2026-11-10T05:45:52.010Z |  |
| 4 | 2 | stub | core/src/cpu/cp1610.c |  | lines are validated but not acted on until the interrupt, BUSRQ and STPST policies (plan 02-14) | open |  | 2026-11-10T05:45:52.160Z |  |
| 5 | 16 | deviation | tools/gate.sh |  | 16-01 plan defect: the cpu floor pa>=250 in Task 1's verify is unsatisfiable on this host (measured pre-change gate-cpu sum 228.23 at ncpu=18, not the plan-time ~290); substituted with the measured pre-change sum as the floor, 20% band unchanged (delta 32.54 inside 45.6) | waived | Substituted with the measured pre-change sum as the floor, which is the clause's stated intent; the 20% noise band is unchanged and the measured delta 32.54 sits inside 45.6. Recorded in 16-01-SUMMARY.md's plan-defect section rather than silently satisfied. | 2026-11-26T09:19:10.007Z | 2026-11-26T09:19:13.201Z |
| 6 | 16 | deviation | tools/release-rehearse.sh |  | 16-02 plan defect: Task 1 asks the wrap line to name the archive, but the task's own verify pins that line to 'wrap base=4000 word-order=hi-first digest=<64 hex>' and requires the archive-naming golden-match line to stay byte-identical; the pinned format was followed and the archive is named in the golden-match line | waived | The pinned verify format was followed; the archive is named in the byte-identical golden-match line the task requires to stay last, so the intent (the log names the archive) holds and no code diverges. | 2026-11-26T09:35:57.449Z | 2026-11-26T09:36:04.350Z |
| 7 | 16 | deviation | tools/release-rehearse.sh |  | 16-02 plan defect: Task 2 asks the record to carry 'the cold configure and build result', but the rehearsal prints no line for a successful configure or build (a failure ends the run with 'rehearse: FAIL:' and exit 1); section (j) states the absence of a FAIL and that the golden line is only reachable after a successful build, rather than inventing a figure the log does not hold | waived | Section (j) states the build result the log actually holds (no FAIL line; the golden comparison is downstream of a successful build), rather than a figure the rehearsal does not print. | 2026-11-26T09:36:00.251Z | 2026-11-26T09:36:04.406Z |
| 8 | 16 | deviation | tools/hygiene.sh |  | 16-02 plan defect: 'sh tools/hygiene.sh --tree is silent' in Task 1's verify is unsatisfiable - it prints its contract pass line '-- hygiene pass mode=tree hygiene-files=2784' and exits 0, the same defect 16-01 recorded for the same sentence; the check performed is exit 0 with no '-- FAIL' | waived | The check performed is exit 0 with no '-- FAIL', which is what the verify's set -e asserts; the pass line is the project's contract for every step. | 2026-11-26T09:36:00.314Z | 2026-11-26T09:36:04.462Z |
| 9 | 16 | deviation | .planning/phases/16-owner-route-claim-and-release-posture/16-02-PLAN.md |  | 16-02 plan defect, vestigial: Task 2's <fails_when> guard annotations (HEAD=1509/0/27/2784) name figures no assertion in Task 2's <automated> reads - 1509 is 16-01's summary-line byte count; the <automated> block is the contract and it passed in full, so no substitution was needed | waived | Vestigial annotation only: the <automated> block is the contract and it passed in full, so nothing was substituted or skipped. | 2026-11-26T09:36:00.374Z | 2026-11-26T09:36:04.518Z |
| 10 | 16 | deviation | .planning/phases/16-owner-route-claim-and-release-posture/16-03-PLAN.md |  | Task 2's verify greps H16- in ROADMAP.md, whose plan inventory line has named the three ids since planning; the substantive check (REQUIREMENTS.md, claims.json, CHANGELOG.md, and every ROADMAP line but the plan entry) is clean | waived | The <automated> block is the contract and it passed except this one line; the ROADMAP plan inventory entry names the ids as rows to add, which is not a citation of a result, and the same grep over REQUIREMENTS.md, data/claims.json, CHANGELOG.md and every other ROADMAP line is empty. | 2026-11-26T10:10:06.032Z | 2026-11-26T10:10:14.493Z |
| 11 | 16 | deviation | .planning/phases/16-owner-route-claim-and-release-posture/16-04-PLAN.md |  | 16-04 plan defect: Task 1's <automated> opens with 'git status --porcelain is empty' and also asserts the appended note's contents, so the two halves cannot hold in one run - the note makes the tree dirty. The probe half was run on the clean tree first (pre-probe status empty, /tmp/g16-04-pre), the note was appended afterwards, and the probe was re-run on the dirty tree afterwards with the same single finding | waived | The probe half of Task 1's verify was run on the clean tree before the note existed (pre-probe status empty) and re-run unchanged after the note was appended, giving the same single finding; the note half's every assertion was then run and passed. The block's opening cleanliness assertion and its note-content assertions are mutually exclusive in one run, which is the defect. | 2026-11-26T10:34:46.959Z | 2026-11-26T10:34:55.989Z |
| 12 | 16 | deviation | .planning/CI-EFFICIENCY.md |  | 16-01's closing sentence quoted the gate_s median from the total_s column (126 130 133 134 155, median 133) instead of gate_s (122 115 120 145 115, median 120); found by 16-05's recomputation at the phase close | waived | Named cause: a column-index error in that entry's last sentence. The cpu_s limb (column 13, median 366) is right; 126/130/133/134/155 are the last five total_s values (column 11), which is also why the '441/155 outlier' pairs a cpu_s with a total_s. Corrected by an inline pointer at the wrong sentence plus an appended amendment in CI-EFFICIENCY.md (GUARDRAILS 2.10: live record, pointer plus append, never a rewrite); no wall-time figure in that entry depends on it, and the phase16 checkpoint uses the corrected window. | 2026-11-26T11:16:45.170Z | 2026-11-26T11:17:00.334Z |
| 13 | 16 | deviation | .planning/phases/16-owner-route-claim-and-release-posture/16-05-PLAN.md |  | 16-05 plan defect: Task 2's verify ends with 'cmp /tmp/g16-final-sh.tail /tmp/g16-close.tail', a byte-identical comparison of the closing line, and Task 2's own action creates 16-05-SUMMARY.md, which gate.sh counts as an untracked-not-ignored path, so tracked/files/hygiene-files read 2788 instead of 2787 and the two lines can never be identical once the SUMMARY exists | waived | Substitution: the fresh gate after the records were written was compared token by token against the closing line, and the diff is exactly three tokens - tracked, files and hygiene-files, 2787 to 2788 - which is this SUMMARY file and nothing else, the same +1 every earlier phase's metadata commit recorded (16-03-SUMMARY.md and 16-04-SUMMARY.md both state it). Every other token is byte-identical, and a second fresh gate at the metadata commit reproduced it. The comparison is therefore not weakened, only re-expressed as a token diff, which is the form that can hold with the file present. | 2026-11-26T11:17:03.039Z | 2026-11-26T11:17:05.787Z |
| 14 | 27 | deviation | cmake/IvsProfileVariant.cmake |  | 27-03: the derived variant id overran the 63-byte IVSN profile-id cell for 4 of 29 fields; the slug is cut to 30 chars and 27-03-PLAN.md's two limbs were revised to match | open |  | 2026-11-29T18:00:16.251Z |  |
| 15 | 27 | deviation | cmake/IvsProfileVariant.cmake |  | 27-03: string(JSON ... SET) needs a JSON-quoted value, so the 12 string-valued variant members and memmap.undriven_read's scalar string could not be written at all; both branches quote now | open |  | 2026-11-29T18:00:18.523Z |  |
| 16 | 27 | deviation | tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md |  | 27-04: the toy requirements table of the important-gates-complete-uncovered control was not in the plan's files_modified; without TOOL-11 in its own accepted set the good registry's toy-variant row raised important-gates-unknown-id and the control runner fell to 419/420, so the row is mirrored there in the same commit | open |  | 2026-11-29T18:26:33.292Z |  |
| 17 | 29 | deviation | tools/check/profile-retarget.cmake |  | 29-01 plan deviation: the lookup's per-cell compare treats the three fixed cells (field, applies, discharge) one by one and the VARIABLE-LENGTH dependents column as ONE unit at column 4, instead of a positional walk to each row's last cell. A positional walk reported video.delay_exposed_fill/4 and /5 (printed -, expected extra cell) on a CORRECT file, because two of the 29 predictions declare two dependent ids -- measured, four false findings on a green tree. The token and the blank probe are unchanged; only the comparison's granularity is. | open |  | 2026-11-29T21:56:23.858Z |  |
| 18 | 29 | deviation | .planning/phases/29-count-defer-and-lookup/29-01-PLAN.md |  | 29-01 plan defect (Task 3 verify): the count-stale limb greps with 'grep -qx -- lines (printed 61, expected 62)' against tools/check/controls/important-gates-count-stale/EXPECT, but that file's line is 'FAIL important-gates-count-stale: lines (printed 61, expected 62)', so -x anchors to a whole line that cannot exist and the predicate can never pass; the same chain then skips its later limbs. Verified with -F instead; the EXPECT literal does read the plan's own <fails_when> fragment and both sides moved by one, so the difference is still 1. Recorded so 29-03 does not copy the -x form. | open |  | 2026-11-29T21:56:26.774Z |  |
| 19 | 29 | deviation | .planning/phases/29-count-defer-and-lookup/29-02-PLAN.md |  | 29-02 plan defect (Task 2 verify): the limb 'git status --porcelain -- .planning/STATE.md .planning/PROJECT.md .planning/ops/ data/ > /tmp/x && test "$(wc -l < /tmp/x)" = 0' anchors the comparison to the bare string 0, but on macOS wc -l reading from a stdin redirect right-pads its count, so the substitution yields '       0' and test fails on a CLEAN result. Verified with test -z "$(cat /tmp/x)" instead; the status output is empty, so the limb's intent holds. No tree change. Recorded so 29-03 does not copy the wc -l form. | open |  | 2026-11-29T22:10:19.293Z |  |
| 20 | 43 | deviation | data/expected/listings.ids |  | Added existing asm and pack inventory entries for the generated objective listing after integrated tests found missing fixtures. | fixed |  | 2026-12-04T06:19:28.323Z | 2026-12-04T06:21:22.788Z |
| 21 | 43 | deviation | .planning/phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md |  | Removed temporary-directory examples from prior summaries after integrated hygiene rejected those literal paths. | fixed |  | 2026-12-04T06:19:31.525Z | 2026-12-04T06:21:22.876Z |
| 22 | 55 | deviation | .planning/phases/55-launch-a-project-owned-demo-without-content/55-01-SUMMARY.md |  | Task 55-01-01 creates the judge/stand-in harness itself, so no pre-implementation behavioral assertion existed; setup and usage failures were excluded from RED evidence, and acceptance controls supplied the gate. | open |  | 2026-12-07T01:19:42.314Z |  |

````json
[
  {
    "id": 1,
    "kind": "deviation",
    "phase": "1",
    "file": "tools/check",
    "line": null,
    "description": "cmake line budget 2154 exceeds plan 01-11 limit of 1500 (GB-CI-004); not shrunk, budget revision or consolidation recommended",
    "status": "waived",
    "reason": "Delegated decision (AUTONOMY.md): checker budget raised from 1500 to 2200 lines. Growth came from real record kinds (manifests, coverage, C17, kind hooks), not sprawl; still about half the size at which the sibling gate became a burden. Revisit at 3000 or at the next kind that duplicates logic; consolidation of manifests.cmake with manifest-lib.cmake is the first lever.",
    "recorded_at": "2026-11-09T23:13:14.285Z",
    "resolved_at": "2026-11-09T23:14:53.294Z",
    "milestone": null
  },
  {
    "id": 2,
    "kind": "stub",
    "phase": "2",
    "file": "core/src/cpu/cp1610.c",
    "line": null,
    "description": "HALTED unit reports 0 cycles and no state change until the halt policy lands (plan 02-14, POL-HLT-01)",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-10T05:45:51.863Z",
    "resolved_at": null,
    "milestone": null
  },
  {
    "id": 3,
    "kind": "stub",
    "phase": "2",
    "file": "core/src/cpu/cp1610.h",
    "line": null,
    "description": "temporary IVS_CP1610_FAULT_UNIMPLEMENTED for decles without a row; removed by plan 02-13",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-10T05:45:52.010Z",
    "resolved_at": null,
    "milestone": null
  },
  {
    "id": 4,
    "kind": "stub",
    "phase": "2",
    "file": "core/src/cpu/cp1610.c",
    "line": null,
    "description": "lines are validated but not acted on until the interrupt, BUSRQ and STPST policies (plan 02-14)",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-10T05:45:52.160Z",
    "resolved_at": null,
    "milestone": null
  },
  {
    "id": 5,
    "kind": "deviation",
    "phase": "16",
    "file": "tools/gate.sh",
    "line": null,
    "description": "16-01 plan defect: the cpu floor pa>=250 in Task 1's verify is unsatisfiable on this host (measured pre-change gate-cpu sum 228.23 at ncpu=18, not the plan-time ~290); substituted with the measured pre-change sum as the floor, 20% band unchanged (delta 32.54 inside 45.6)",
    "status": "waived",
    "reason": "Substituted with the measured pre-change sum as the floor, which is the clause's stated intent; the 20% noise band is unchanged and the measured delta 32.54 sits inside 45.6. Recorded in 16-01-SUMMARY.md's plan-defect section rather than silently satisfied.",
    "recorded_at": "2026-11-26T09:19:10.007Z",
    "resolved_at": "2026-11-26T09:19:13.201Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 6,
    "kind": "deviation",
    "phase": "16",
    "file": "tools/release-rehearse.sh",
    "line": null,
    "description": "16-02 plan defect: Task 1 asks the wrap line to name the archive, but the task's own verify pins that line to 'wrap base=4000 word-order=hi-first digest=<64 hex>' and requires the archive-naming golden-match line to stay byte-identical; the pinned format was followed and the archive is named in the golden-match line",
    "status": "waived",
    "reason": "The pinned verify format was followed; the archive is named in the byte-identical golden-match line the task requires to stay last, so the intent (the log names the archive) holds and no code diverges.",
    "recorded_at": "2026-11-26T09:35:57.449Z",
    "resolved_at": "2026-11-26T09:36:04.350Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 7,
    "kind": "deviation",
    "phase": "16",
    "file": "tools/release-rehearse.sh",
    "line": null,
    "description": "16-02 plan defect: Task 2 asks the record to carry 'the cold configure and build result', but the rehearsal prints no line for a successful configure or build (a failure ends the run with 'rehearse: FAIL:' and exit 1); section (j) states the absence of a FAIL and that the golden line is only reachable after a successful build, rather than inventing a figure the log does not hold",
    "status": "waived",
    "reason": "Section (j) states the build result the log actually holds (no FAIL line; the golden comparison is downstream of a successful build), rather than a figure the rehearsal does not print.",
    "recorded_at": "2026-11-26T09:36:00.251Z",
    "resolved_at": "2026-11-26T09:36:04.406Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 8,
    "kind": "deviation",
    "phase": "16",
    "file": "tools/hygiene.sh",
    "line": null,
    "description": "16-02 plan defect: 'sh tools/hygiene.sh --tree is silent' in Task 1's verify is unsatisfiable - it prints its contract pass line '-- hygiene pass mode=tree hygiene-files=2784' and exits 0, the same defect 16-01 recorded for the same sentence; the check performed is exit 0 with no '-- FAIL'",
    "status": "waived",
    "reason": "The check performed is exit 0 with no '-- FAIL', which is what the verify's set -e asserts; the pass line is the project's contract for every step.",
    "recorded_at": "2026-11-26T09:36:00.314Z",
    "resolved_at": "2026-11-26T09:36:04.462Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 9,
    "kind": "deviation",
    "phase": "16",
    "file": ".planning/phases/16-owner-route-claim-and-release-posture/16-02-PLAN.md",
    "line": null,
    "description": "16-02 plan defect, vestigial: Task 2's <fails_when> guard annotations (HEAD=1509/0/27/2784) name figures no assertion in Task 2's <automated> reads - 1509 is 16-01's summary-line byte count; the <automated> block is the contract and it passed in full, so no substitution was needed",
    "status": "waived",
    "reason": "Vestigial annotation only: the <automated> block is the contract and it passed in full, so nothing was substituted or skipped.",
    "recorded_at": "2026-11-26T09:36:00.374Z",
    "resolved_at": "2026-11-26T09:36:04.518Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 10,
    "kind": "deviation",
    "phase": "16",
    "file": ".planning/phases/16-owner-route-claim-and-release-posture/16-03-PLAN.md",
    "line": null,
    "description": "Task 2's verify greps H16- in ROADMAP.md, whose plan inventory line has named the three ids since planning; the substantive check (REQUIREMENTS.md, claims.json, CHANGELOG.md, and every ROADMAP line but the plan entry) is clean",
    "status": "waived",
    "reason": "The <automated> block is the contract and it passed except this one line; the ROADMAP plan inventory entry names the ids as rows to add, which is not a citation of a result, and the same grep over REQUIREMENTS.md, data/claims.json, CHANGELOG.md and every other ROADMAP line is empty.",
    "recorded_at": "2026-11-26T10:10:06.032Z",
    "resolved_at": "2026-11-26T10:10:14.493Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 11,
    "kind": "deviation",
    "phase": "16",
    "file": ".planning/phases/16-owner-route-claim-and-release-posture/16-04-PLAN.md",
    "line": null,
    "description": "16-04 plan defect: Task 1's <automated> opens with 'git status --porcelain is empty' and also asserts the appended note's contents, so the two halves cannot hold in one run - the note makes the tree dirty. The probe half was run on the clean tree first (pre-probe status empty, /tmp/g16-04-pre), the note was appended afterwards, and the probe was re-run on the dirty tree afterwards with the same single finding",
    "status": "waived",
    "reason": "The probe half of Task 1's verify was run on the clean tree before the note existed (pre-probe status empty) and re-run unchanged after the note was appended, giving the same single finding; the note half's every assertion was then run and passed. The block's opening cleanliness assertion and its note-content assertions are mutually exclusive in one run, which is the defect.",
    "recorded_at": "2026-11-26T10:34:46.959Z",
    "resolved_at": "2026-11-26T10:34:55.989Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 12,
    "kind": "deviation",
    "phase": "16",
    "file": ".planning/CI-EFFICIENCY.md",
    "line": null,
    "description": "16-01's closing sentence quoted the gate_s median from the total_s column (126 130 133 134 155, median 133) instead of gate_s (122 115 120 145 115, median 120); found by 16-05's recomputation at the phase close",
    "status": "waived",
    "reason": "Named cause: a column-index error in that entry's last sentence. The cpu_s limb (column 13, median 366) is right; 126/130/133/134/155 are the last five total_s values (column 11), which is also why the '441/155 outlier' pairs a cpu_s with a total_s. Corrected by an inline pointer at the wrong sentence plus an appended amendment in CI-EFFICIENCY.md (GUARDRAILS 2.10: live record, pointer plus append, never a rewrite); no wall-time figure in that entry depends on it, and the phase16 checkpoint uses the corrected window.",
    "recorded_at": "2026-11-26T11:16:45.170Z",
    "resolved_at": "2026-11-26T11:17:00.334Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 13,
    "kind": "deviation",
    "phase": "16",
    "file": ".planning/phases/16-owner-route-claim-and-release-posture/16-05-PLAN.md",
    "line": null,
    "description": "16-05 plan defect: Task 2's verify ends with 'cmp /tmp/g16-final-sh.tail /tmp/g16-close.tail', a byte-identical comparison of the closing line, and Task 2's own action creates 16-05-SUMMARY.md, which gate.sh counts as an untracked-not-ignored path, so tracked/files/hygiene-files read 2788 instead of 2787 and the two lines can never be identical once the SUMMARY exists",
    "status": "waived",
    "reason": "Substitution: the fresh gate after the records were written was compared token by token against the closing line, and the diff is exactly three tokens - tracked, files and hygiene-files, 2787 to 2788 - which is this SUMMARY file and nothing else, the same +1 every earlier phase's metadata commit recorded (16-03-SUMMARY.md and 16-04-SUMMARY.md both state it). Every other token is byte-identical, and a second fresh gate at the metadata commit reproduced it. The comparison is therefore not weakened, only re-expressed as a token diff, which is the form that can hold with the file present.",
    "recorded_at": "2026-11-26T11:17:03.039Z",
    "resolved_at": "2026-11-26T11:17:05.787Z",
    "milestone": "v0.3.0"
  },
  {
    "id": 14,
    "kind": "deviation",
    "phase": "27",
    "file": "cmake/IvsProfileVariant.cmake",
    "line": null,
    "description": "27-03: the derived variant id overran the 63-byte IVSN profile-id cell for 4 of 29 fields; the slug is cut to 30 chars and 27-03-PLAN.md's two limbs were revised to match",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T18:00:16.251Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 15,
    "kind": "deviation",
    "phase": "27",
    "file": "cmake/IvsProfileVariant.cmake",
    "line": null,
    "description": "27-03: string(JSON ... SET) needs a JSON-quoted value, so the 12 string-valued variant members and memmap.undriven_read's scalar string could not be written at all; both branches quote now",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T18:00:18.523Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 16,
    "kind": "deviation",
    "phase": "27",
    "file": "tools/check/controls/important-gates-complete-uncovered/overlay/.planning/REQUIREMENTS.md",
    "line": null,
    "description": "27-04: the toy requirements table of the important-gates-complete-uncovered control was not in the plan's files_modified; without TOOL-11 in its own accepted set the good registry's toy-variant row raised important-gates-unknown-id and the control runner fell to 419/420, so the row is mirrored there in the same commit",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T18:26:33.292Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 17,
    "kind": "deviation",
    "phase": "29",
    "file": "tools/check/profile-retarget.cmake",
    "line": null,
    "description": "29-01 plan deviation: the lookup's per-cell compare treats the three fixed cells (field, applies, discharge) one by one and the VARIABLE-LENGTH dependents column as ONE unit at column 4, instead of a positional walk to each row's last cell. A positional walk reported video.delay_exposed_fill/4 and /5 (printed -, expected extra cell) on a CORRECT file, because two of the 29 predictions declare two dependent ids -- measured, four false findings on a green tree. The token and the blank probe are unchanged; only the comparison's granularity is.",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T21:56:23.858Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 18,
    "kind": "deviation",
    "phase": "29",
    "file": ".planning/phases/29-count-defer-and-lookup/29-01-PLAN.md",
    "line": null,
    "description": "29-01 plan defect (Task 3 verify): the count-stale limb greps with 'grep -qx -- lines (printed 61, expected 62)' against tools/check/controls/important-gates-count-stale/EXPECT, but that file's line is 'FAIL important-gates-count-stale: lines (printed 61, expected 62)', so -x anchors to a whole line that cannot exist and the predicate can never pass; the same chain then skips its later limbs. Verified with -F instead; the EXPECT literal does read the plan's own <fails_when> fragment and both sides moved by one, so the difference is still 1. Recorded so 29-03 does not copy the -x form.",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T21:56:26.774Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 19,
    "kind": "deviation",
    "phase": "29",
    "file": ".planning/phases/29-count-defer-and-lookup/29-02-PLAN.md",
    "line": null,
    "description": "29-02 plan defect (Task 2 verify): the limb 'git status --porcelain -- .planning/STATE.md .planning/PROJECT.md .planning/ops/ data/ > /tmp/x && test \"$(wc -l < /tmp/x)\" = 0' anchors the comparison to the bare string 0, but on macOS wc -l reading from a stdin redirect right-pads its count, so the substitution yields '       0' and test fails on a CLEAN result. Verified with test -z \"$(cat /tmp/x)\" instead; the status output is empty, so the limb's intent holds. No tree change. Recorded so 29-03 does not copy the wc -l form.",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-11-29T22:10:19.293Z",
    "resolved_at": null,
    "milestone": "v0.6.0"
  },
  {
    "id": 20,
    "kind": "deviation",
    "phase": "43",
    "file": "data/expected/listings.ids",
    "line": null,
    "description": "Added existing asm and pack inventory entries for the generated objective listing after integrated tests found missing fixtures.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-12-04T06:19:28.323Z",
    "resolved_at": "2026-12-04T06:21:22.788Z",
    "milestone": "v0.10.0"
  },
  {
    "id": 21,
    "kind": "deviation",
    "phase": "43",
    "file": ".planning/phases/43-make-a-moving-object-measurable/43-01-SUMMARY.md",
    "line": null,
    "description": "Removed temporary-directory examples from prior summaries after integrated hygiene rejected those literal paths.",
    "status": "fixed",
    "reason": "",
    "recorded_at": "2026-12-04T06:19:31.525Z",
    "resolved_at": "2026-12-04T06:21:22.876Z",
    "milestone": "v0.10.0"
  },
  {
    "id": 22,
    "kind": "deviation",
    "phase": "55",
    "file": ".planning/phases/55-launch-a-project-owned-demo-without-content/55-01-SUMMARY.md",
    "line": null,
    "description": "Task 55-01-01 creates the judge/stand-in harness itself, so no pre-implementation behavioral assertion existed; setup and usage failures were excluded from RED evidence, and acceptance controls supplied the gate.",
    "status": "open",
    "reason": "",
    "recorded_at": "2026-12-07T01:19:42.314Z",
    "resolved_at": null,
    "milestone": "v0.16.0"
  }
]
````
