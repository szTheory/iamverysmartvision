# Security policy

Toy control tree: the root policy the `claims` step reads. Plain Markdown, no frontmatter; this
overlay drops the `## Network, subprocess and privilege` heading so the step refuses by name.

## Supported versions

The supported version is the latest published `0.10.x` prerelease.

## Reporting a vulnerability

Report through GitHub private vulnerability reporting where enabled, with the repository owner's
GitHub profile as the fallback; no email address is published.

## Scope

The policy covers the core, the runner, the libretro module and the installer.

## Builds and checksums

The player asset is an unsigned build; its integrity is checked against `SHA256SUMS`.

## Firmware and content

The EXEC and GROM images are user-supplied and never distributed.

The module and the installer use no network, subprocess or `sudo`.
