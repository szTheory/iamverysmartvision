---
phase: 35-the-operator-s-cartridge
plan: "01"
subsystem: cartridge
tags: [flatwrap, archive, boot]
requires: [synthetic-ram-transfer]
provides: [validated-raw-cartridge-route]
affects: [36, 37]
requirements-completed: [BOOT-03]
completed: 2026-12-02
---

# Phase 35 Plan 01 Summary

## Outcome

The existing build-only `ivs_flatwrap` route replaced the temporary
converter for the supported big-endian decle input. It produced the
same container bytes and the owner-run helper accepted the cartridge
through the core. The original flat-image rights record precedes the
reader implementation. The Phase 35 format row also precedes the
route change and the local comparison.

The package gate refused a planted `bin/ivs_flatwrap` by name. The dry
run built real source and installation archives. The install archive
matches the existing 11-file inventory. The source archive includes the
reader source, and both archive listings exclude the compiled reader.

The files gate caught a restricted format token in an early draft of
the operator guide. The corrected guide states the supported input
directly. Review also verified the fresh archive setup, which now
creates `refs/` before placing the input files and wrapping the raw
cartridge.

## Verification

The focused release-assets step, both native shells, Ubuntu amd64, tree hygiene, and the real release dry run passed. The native summaries matched byte for byte. The W32 comparison rejected a planted count change. The tested tree ends at `97188e43`.

```text
steps=38/38 controls=420/420 faults=238/238 goldens=29 prefix-files=11 binaries-listed=0
gates=173 lines=508 claims=29 provisional=28 handoffs=10 rights=24 rights-cleared=3
tests-expected=5166 tests-executed=5160 tests-missing=0 docs=69
invariants-unchanged=yes
operator-run: flatwrap-core-load=pass
```
