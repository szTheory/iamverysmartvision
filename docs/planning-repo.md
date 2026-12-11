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

## What this does not do

Public history through v0.19.0 already contains `.planning` from earlier milestones. This layout
protects everything from the move forward; removing the older content is a history rewrite and a
separate owner decision. A hash proves identity, not rights: the private repo holds planning
records, never EXEC/GROM images, cartridges, manual scans or other rights-bearing material.
