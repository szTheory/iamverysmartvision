#!/bin/sh
# SPDX-License-Identifier: MIT
# Step sources: the reference-document registry (kind source) and SRC-token resolution (R5).
# Every SRC-<slug> token in data/**/*.json (except data/sources.json), docs/**/*.md and README.md
# must be an id in data/expected/sources.ids. Paths are anchored at the repository root, so control
# overlays and good-tree copies under tools/check/controls/ are never scanned on the real tree.
# Since plan 21-01 it also runs the closed candidate ledger: the source-candidates kind
# (kinds/source-candidates.cmake and schema/source-candidates.txt) and sources-ledger.cmake for the
# cross-file limbs the schema DSL cannot express. Each inner pass line is filtered out of stdout and
# its stats merged into this step's ONE pass line (the steps/video.sh idiom).
# Tokens: source-* (see kinds/source.cmake and schema/source.txt), source-unknown-ref: <id>, sources-no-files (no data/**/*.json to scan), source-candidates-* (kinds/source-candidates.cmake), source-ledger-* (sources-ledger.cmake).
# Stats: sources=<n> refs-verified=<k>/<hashed count> sources-candidates=<n> admissible=<k> ledger-ids=<ledger rows>/<frozen lines>.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/sources.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0

out=$(cmake -DROOT="$ROOT" -DKIND=source -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source pass '
sstats=$(printf '%s\n' "$out" | sed -n 's/^-- source pass records=[0-9][0-9]* //p')

# The closed candidate ledger (ORACLE-01, D-59, W11): the kind prints sources-candidates=<n>
# admissible=<k>, both counted from data/sources/candidates.json and from nowhere else.
out=$(cmake -DROOT="$ROOT" -DKIND=source-candidates -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- source-candidates pass '
cstats=$(printf '%s\n' "$out" | sed -n 's/^-- source-candidates pass records=[0-9][0-9]* //p')

# The cross-file limbs the schema DSL cannot express: the two directions of the set equality
# between the ledger and the frozen list, and the empty guards that stop it being vacuous.
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- sources-ledger pass '
lstats=$(printf '%s\n' "$out" | sed -n 's/^-- sources-ledger pass //p')

# Registered ids come from the inventory (the record check proves registry and inventory are equal).
: > "$tmp/ids"
if [ -f "$ROOT/data/expected/sources.ids" ]; then
  awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/sources.ids" > "$tmp/ids"
fi

# Scanned files: anchored repository-root patterns, existing, sorted.
: > "$tmp/scan"
grep -E -e '^data/.*[.]json$' -e '^docs/.*[.]md$' -e '^README[.]md$' "$FILELIST" | grep -v -x -F 'data/sources.json' | sort -u > "$tmp/cand"
while IFS= read -r f; do
  [ -f "$ROOT/$f" ] && printf '%s\n' "$f" >> "$tmp/scan"
done < "$tmp/cand"
if ! grep -q '^data/' "$tmp/scan"; then
  printf -- '-- FAIL sources-no-files: data/\n'
  exit 1
fi

: > "$tmp/refs"
# Whole-token extraction (EV-03 item 1). The class is [A-Za-z0-9_-] and carries NO dot, and the
# quantifier is +, so the match ends only where the token ends: a truncating class silently turns
# 'SRC-bsr-2609_nope' into the registered 'SRC-bsr-2609' (the step then exits zero) and a
# lowercase-only class ignores 'SRC-Nope-Doc' entirely. The dot is excluded on measurement, not
# taste: 'SRC-[A-Za-z0-9_.-]*[A-Za-z0-9]' swallows a trailing file extension and extracts three
# unregistered tokens from the real tree (SRC-gi-1980-catalog.pdf, SRC-gi-1982-catalog.pdf,
# SRC-gi-cp1600-um-1975.pdf), which would turn the gate red; no registry id contains a dot, and
# this class extracts the same 11 tokens the inventory lists, 0 unregistered.
while IFS= read -r f; do
  grep -a -o -E 'SRC-[A-Za-z0-9_-]+' "$ROOT/$f" >> "$tmp/refs"
done < "$tmp/scan"
sort -u "$tmp/refs" | while IFS= read -r id; do
  grep -q -x -F -e "$id" "$tmp/ids" || printf -- '-- FAIL source-unknown-ref: %s\n' "$id"
done > "$tmp/unknown"
cat "$tmp/unknown"
[ -s "$tmp/unknown" ] && rc=1

[ "$rc" -eq 0 ] || exit 1
[ -n "$sstats" ] && [ -n "$cstats" ] && [ -n "$lstats" ] || exit 1
printf -- '-- sources pass %s %s %s\n' "$sstats" "$cstats" "$lstats"
