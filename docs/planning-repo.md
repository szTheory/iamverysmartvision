# Planning records live in a private repository

The public repository carries code, tests and deliberately published evidence. The GSD planning
records (`.planning/`) live in a **private** repository and are mounted here as a git submodule:

- private repo: `https://github.com/szTheory/iamverysmartvision-planning` (private)
- public path: `.planning/` (a gitlink; the public tree holds no planning file)

## Working locally

```sh
git clone --recurse-submodules https://github.com/szTheory/iamverysmartvision.git
# or, in an existing clone:
git submodule update --init .planning
```

The submodule needs access to the private repo (your GitHub credentials). Without it, `.planning`
is empty and GSD cannot read its state; the public gate still executes with `--public`.

## Committing planning changes

GSD executes with `commit_docs: false` in `.planning/config.json`, so its own planning commits are
skipped rather than failing. A tracked post-commit hook keeps the private repo and the public
pointer in sync:

```sh
sh tools/install-hooks.sh        # once per clone
```

After any public commit, the hook commits pending `.planning` changes in the submodule, pushes
them to the private repo, and commits the updated gitlink in the public repo. If the private push
fails, the pointer is left untouched and the hook prints a warning. To sync by hand:

```sh
sh tools/planning-sync.sh "docs(planning): describe the change"
```

## CI

CI does not check out the private submodule. The gate's seven planning-dependent steps (`files`,
`manifests`, `important-gates`, `profile`, `glossary`, `denylist`, `ci-log`) are skipped in
`sh tools/gate.sh --public` with a named `gate-planning: absent` line. The full gate (no flag)
executes every step locally and must be green before a push.

The full gate requires the submodule to be committed and to match the gitlink of `HEAD`.
`tools/check/planning-state.sh` judges this before any step starts and again before the summary, and
prints `gate-planning: checked commit=<sha>`. It refuses with one of three names:

- `gate-planning-absent`: `.planning` is missing, holds no `PROJECT.md`, or is not its own repository;
- `gate-planning-gitlink-skew`: the gitlink of `HEAD`, the index and the submodule `HEAD` differ;
- `gate-planning-dirty`: the planning tree has uncommitted, untracked or hidden changes.

For interim local work there is a flag, `sh tools/gate.sh --allow-uncommitted-planning`. No
environment variable stands for it. It is refused under CI and with `--public`, it never relaxes
`gate-planning-absent`, and it prints `gate-planning: uncommitted-allowed reason=...` instead of
`checked`, so its log is no evidence about the committed record. The release scripts do not pass it.

The hook and `tools/planning-sync.sh` move the pointer only when they made the submodule commit
themselves. After committing inside `.planning` by hand, push it and bump the pointer by hand:
`git add .planning`, then commit. The release-time attestation of this state is described in
`docs/packaging.md`, amendment A-74-01.

## What this does not do

Public history through v0.19.0 already contains `.planning` from earlier milestones. This layout
protects everything from the move forward; removing the older content is a history rewrite and a
separate owner decision. A hash proves identity, not rights: the private repo holds planning
records, never EXEC/GROM images, cartridges, manual scans or other rights-bearing material.
