# Security policy

Toy control tree: the root policy the `claims` step reads. Plain Markdown, no frontmatter; this
overlay keeps all six headings and drops one required statement from the builds heading, so the
step refuses by name.

## Supported versions

The supported version is the latest published `0.10.x` prerelease.

## Reporting a vulnerability

Report through GitHub private vulnerability reporting where enabled, with the repository owner's
GitHub profile as the fallback; no email address is published.

## Scope

The policy covers the core, the runner, the libretro module and the installer.

## Builds and checksums

The player asset is an unsigned build; its members are checked for integrity at download time.

## Firmware and content

The EXEC and GROM images are user-supplied and never distributed.

## Network, subprocess and privilege

The module and the installer use no network, subprocess or `sudo`.
