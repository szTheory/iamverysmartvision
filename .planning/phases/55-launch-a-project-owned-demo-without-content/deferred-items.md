# Deferred Items

- The local gate's `hygiene-home-path` check flags the absolute GSD workflow and summary-template references in the pre-existing Phase 55 plan files (55-01, 55-02 and 55-03). These planning artifacts were present at task start and sit outside this plan's product scope; defer path cleanup to planning-document hygiene.
- The local gate's `hygiene-history-home-path` check flagged pre-existing history entries during both runs (reported short hashes `0bd460845f` and `90764fc902`). No source change in this task introduced them; defer the history cleanup to its owning maintenance work.

The feature-specific text scan now passes, and the gate's build, test, registry and staged install checks passed on both runs.
