# Security policy

This page states the supported versions, how to report a vulnerability, the parts this policy
covers, how a build is checked, the status of firmware and content, and the process and privilege
the shipped players use. Each sentence here is a policy statement, not a compatibility claim.

## Supported versions

The supported version is the latest published `0.7.x` prerelease. Earlier prereleases are not
maintained. A fix lands on `main` and is published from the exact tested commit.

## Reporting a vulnerability

Report a security problem through GitHub private vulnerability reporting where this repository
enables it. If that channel is not available, contact the repository owner through the owner's
GitHub profile. Do not open a public issue for a suspected vulnerability. Do not include a
credential, an absolute private path or a rights-bearing image in a report. This repository does
not publish an email address.

## Scope

This policy covers four parts: the machine core, the runner, the libretro module and the installer.
A problem in any of them is in scope. The core is an in-process library; the runner and the module
are hosts around it; the installer only copies packaged files.

## Builds and checksums

A released player asset is an unsigned build. Its integrity is checked only by comparing each
member against the `SHA256SUMS` list published with it; there is no code signing and no trusted
timestamp. A mismatch means the download is not the published asset.

## Firmware and content

The EXEC and GROM images are supplied by the user. This repository never distributes EXEC or GROM
images, game ROMs, manuals or overlays. A hash of such an image establishes identity, not a right
to redistribute it.

## Network, subprocess and privilege

The libretro module and the installer use no network access, start no subprocess and require no
`sudo`. The module is loaded by a frontend; the installer copies files into a user-chosen prefix.
