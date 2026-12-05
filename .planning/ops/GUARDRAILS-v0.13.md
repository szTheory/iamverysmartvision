# v0.13.0 Execution Guardrails

**Status:** Frozen upstream policy for BurgerTime Visual Recheck and
Localization. Requirements are in [REQUIREMENTS.md](../REQUIREMENTS.md); the
opening scope and verification design are in
[v0.13.0-CONTEXT.md](../milestones/v0.13.0-CONTEXT.md).

1. **Phase 50 is the only active phase.** Do not plan repair or transition
   work until its separate activation evidence exists.
2. **A BurgerTime title witness needs permission and an independent oracle.**
   Record expected pixels/events, profile/revision, input/operation and frame
   schedule before interpreting any run. A repeated run or same-core
   comparison is not independent.
3. **Progress and output must both be live.** Bound guest ticks/frames and
   process time. Keep guest progress, display state, raw native video, callback
   delivery and host presentation as distinct observations.
4. **Use one judge for positive and negative cases.** A feature omission must
   fail its named expected geometry while progress and unaffected output stay
   live. A stalled/non-producing case must fail a separate liveness predicate.
5. **Local owner feedback is informal.** The requested RetroArch retry does
   not satisfy VIS-04, become a handoff, update H16-2/H31-1, create a claim, or
   support a compatibility statement.
6. **Do not retain owner media or derived data.** Keep ROM/firmware, private
   paths, screenshots, raw frames, audio, logs and media-derived hashes out of
   Git, CI, package, release and claims.
7. **Keep module boundaries unchanged.** The local libretro module and matching
   `.info` remain build-only. No install rule, package member, release asset,
   version bump, tag or publication is part of this milestone.
8. **No new persistent CI by default.** The one-off RetroArch retry stays
   local. Promote a check only for a demonstrated recurring failure the
   existing gate misses at a useful measured cost.
9. **Preserve independent hard stops.** D10 physical qualification, D11
   owner-local EXEC/GROM, rights decisions and P2 history hygiene are not
   cleared by authored checks or owner feedback.
10. **Close with explicit traceability.** Record VIS-04 as witness-ready or
    bounded no-go, keep VIS-02/VIS-03 deferred until their gates pass, and
    reconcile roadmap, state, claims and handoff dispositions.
