# Phase 35 research and validation architecture

The independent reader and packaging advisers both found that
`ivs_flatwrap` already implements the supported big-endian one-segment
format. It takes an explicit address, validates the decle width, and
has a passing synthetic round-trip check in runner-process. The original
flat-image rights record predates the reader's first implementation.

Use the same raw file and base locally, compare the current result with
the temporary wrapper's output, and observe a successful core load.
Keep results private except for a scalar pass line. The gate checks the
same contract on project-created bytes and verifies named archive-member
refusal. Full local gates assert unchanged fixed invariants.

Follow `present-unlisted-member` in release-assets and preserve the
11 existing install paths. The new rights record uses the closed
rights JSON schema. It describes the format class in prose.
