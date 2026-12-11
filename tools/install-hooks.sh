#!/bin/sh
# SPDX-License-Identifier: MIT
# Install the tracked git hooks into this checkout. Idempotent; an existing hook is backed up.
set -eu
ROOT=$(git rev-parse --show-toplevel) || exit 1
HOOK=$(git rev-parse --git-path hooks/post-commit)
[ -f "$ROOT/tools/git-hooks/post-commit" ] || { printf 'install-hooks: tracked hook missing\n' >&2; exit 1; }
if [ -f "$HOOK" ] && ! cmp -s "$HOOK" "$ROOT/tools/git-hooks/post-commit"; then
  cp "$HOOK" "$HOOK.bak-$(date -u +%Y%m%d%H%M%S)"
fi
cp "$ROOT/tools/git-hooks/post-commit" "$HOOK"
chmod +x "$HOOK"
printf 'installed %s\n' "$HOOK"
