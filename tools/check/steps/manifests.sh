#!/bin/sh
# SPDX-License-Identifier: MIT
# Step manifests: fail-closed fixture manifests (docs/fixture-manifest.md, schema_version 1).
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
if [ -z "${SOURCE_FILELIST:-}" ]; then
  SOURCE_FILELIST=$(mktemp "${TMPDIR:-/tmp}/manifests-source.XXXXXX") || {
    printf '%s\n' '-- FAIL manifest-release-source-list-unavailable: could not create tracked path list' >&2
    exit 1
  }
  trap 'rm -f "$SOURCE_FILELIST"' 0
  trap 'exit 1' HUP INT TERM
  if ! git -C "$ROOT" ls-files > "$SOURCE_FILELIST"; then
    printf '%s\n' "-- FAIL manifest-release-source-list-unavailable: git ls-files failed for $ROOT" >&2
    exit 1
  fi
fi
cmake -DROOT="$ROOT" -DFILELIST="$FILELIST" -DSOURCE_FILELIST="$SOURCE_FILELIST" \
  -P "$CHECK_DIR/manifests.cmake" 2>&1
