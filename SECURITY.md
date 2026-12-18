# Security policy

This page states the supported versions, how to report a vulnerability, the parts this policy
covers, how a build is checked, the status of firmware and content, and the process and privilege
the shipped players use. Each sentence here is a policy statement, not a compatibility claim.

## Supported versions

The supported version is the latest published `0.10.x` prerelease. Earlier prereleases are not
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

The local lane (`tools/frontend-lane.sh`) can execute the operator's own installed frontend, and
only after an explicit local confirmation; without it the lane never starts a frontend and reports
`not-run: owner-paused`. The only path it ever executes is the one the operator names in the
frontend-path variable, which when set is the sole path considered (a name with no slash is run from
the directory it was tested in, never found on PATH); a PATH or application-bundle lookup, used only
when that variable is unset, merely tests for an executable file and runs nothing before the
confirmation. Before the confirmation the lane runs only local inspection tools: the host's library
lister (`otool` or `ldd`) on a copy of the module, `uname`, `mktemp`, `cp`, `awk`, `sed` and `grep`.
After the confirmation it starts that one frontend, up to the pinned attempt budget (the version query
is one attempt), and uses `ps`, `lsof` and `nc` to find its own pid's listener and to send its two
state commands to the loopback address (127.0.0.1) when, and only when, every listener line of that pid
names a loopback address; a frontend that listens on a wildcard address receives nothing. The lane does
not control the address a frontend binds, so what the frontend itself does on the network is the
frontend's own behaviour and is not claimed here. The lane makes no other network access, never sends
the frontend's status command, writes a local run manifest of its own pid and paths that is kept
outside the repository only after a crash and never read by any tool, never reads a crash report,
stops only its own pid, and is local-only and never run by CI. No step of the 0.7.6 release launches
a frontend. The result writer (`tools/frontend-report.sh`) starts no network process and no frontend,
needs no elevated privilege, runs only local helper commands (`mktemp`, `cat`, `sh` for the packet
checker, `sed`, `ln`, `rm`) and writes one operator-named file outside the repository.
The module and installer statements above are unchanged.
