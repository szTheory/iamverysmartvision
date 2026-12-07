# Deferred Items

- The initial `hygiene-home-path` and `hygiene-history-home-path` failures had the same cause: the phase plans contained absolute GSD workflow and summary-template references. The history step builds a throwaway one-commit repository from the current file tree; its reported short hash identifies that synthetic commit, not repository history. Phase verification replaced those references with `$HOME`-based paths and the UI review now uses relative links.
- The project publication check `sh tools/hygiene.sh --history` scans actual commits. The historical phase-plan commits still contain the original absolute paths; this work does not rewrite history. Review that publication-only check separately before a release.

The feature-specific text scan, build, tests, registry and staged install checks passed. The latest post-fix gate run confirmed 36/38 steps; the two hygiene findings were traced to current planning paths and are addressed above. Rerun the gate after this cleanup.
