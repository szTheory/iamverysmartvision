# v0.20.0 scoping 3/5 — rights, format and packaging

**Scope:** what the Deck player milestone may write down and ship (ES-DE/RetroArch schema reads, the
`es_systems.xml` fragment, the install script, remaps, the `.info` keys), what it may not, and how the
player asset is packaged and versioned. Labels: `[OBS]` repository observation, `[INF]` inference,
`[REC]` recommendation, `[UNK]` unresolved.

## Rights rows required before work

**Rule `[OBS]`:** a rights row lands before any page it governs is opened or any byte it governs is
committed (W12.1; `docs/RIGHTS.md`). A `cleared` row needs a `basis` that is a `PROJECT.md` decision
row and a `source` that resolves in `data/sources.json`. No ES-DE or RetroArch source id exists today
`[OBS]`: only `SRC-libretro-api-docs` (the API, not the frontend's CLI or remap format).

| Source / item | Use | Disposition | Evidence / basis |
|---|---|---|---|
| `SRC-es-de-system-definitions` — ES-DE `resources/systems/linux/es_systems.xml` and the `custom_systems` documentation | one bounded read to learn the element names and the `<name>` override key; nothing copied | row `es-de-system-definitions`, `cleared`, `taken: nothing` | new registry entry (`rights: unknown`, living page, no digest, `[OBS]` shape precedent `SRC-libretro-api-docs`); basis **D-113** (new) |
| `SRC-retroarch-docs` — RetroArch `-L` CLI, `.rmp` remap format, core-info field names | one bounded read to author the launch command, the remap and the seven firmware keys; nothing copied | row `retroarch-interface`, `cleared`, `taken: nothing` | new registry entry; basis **D-113**; RetroArch is GPLv3 while libretro is MIT `[OBS]` `data/sources.json` note — a doc read copies no code |
| the ES-DE launch fragment (project-authored `es_systems.xml`) | shipped in the player asset | row `es-de-launch-fragment`, `cleared`, `taken: nothing`, source `SRC-es-de-system-definitions` | authored file, same shape as `libretro-core-info`; lands **before** the file (W12.1) |
| the player install script (project-authored `install.sh`) | shipped in the player asset | row `player-install-script`, `cleared`, `taken: nothing`, source `SRC-retroarch-docs` | authored shell; writes only under `$HOME`, no vendored code |
| the controller action tables and remap generator (project-authored) | shipped as data + generator | row `title-remap-table`, `cleared`, `taken: nothing`, source `SRC-retroarch-docs` | no title-named member ships; tokens empty as a recorded answer |

**D-113 (proposed, delegated):** "The ES-DE and RetroArch schema reads are bounded, take nothing, and
vendor nothing; the fragment, installer and remaps are project-authored." Reversal: a read finds a
schema that cannot be expressed without copying its text. `data/expected/rights.ids` gains the four
new ids; `docs/RIGHTS.md`'s "Questions this milestone touches" gains the four rows (that page is in
the pinned list, so this is a deliberate diff `[OBS]`). Existing rows are reused and **not** edited:
`libretro-core-info` (the seven firmware keys extend the same file under the same row),
`libretro-abi`, `commercial-rom`, `exec-image`, `grom-image`, `presented-owner-art`,
`rendered-frame`, `save-state`.

## What may ship in the player asset

`[REC]` The archive keeps its name and grows from five to ten members. The expected-member list at
`tools/release.sh:274` and `docs/packaging.md`'s release-content paragraph move in the same commit.

| Member | Status | Note |
|---|---|---|
| `README.txt` | corrected | generated from a **tracked** template so the claim tripwire scans it; no unverified ES-DE claim |
| `SOURCE-REVISION.txt` | extended | `tag=`, `commit=`, `main_tip=`, `provenance=ancestor-of-main` |
| `SHA256SUMS` | **new** | inner checksums over the asset's own members (outer `SHA256SUMS` still covers the tarball) |
| `ivs_retro_libretro.so` | unchanged | the module |
| `ivs_retro_libretro.info` | extended | the seven firmware keys; `display_version` equals the tag |
| `ivs_flatwrap` | unchanged | project-authored wrapper |
| `es_systems.xml` | **new** | one `<system>` block, `<name>intellivision</name>`, `.ivsc`, `-L %CORE_RETROARCH%/ivs_retro_libretro.so %ROM%` |
| `install.sh` | **new** | idempotent, `--dry-run`, `--uninstall`, temp-`HOME` testable, no sudo, no network |
| `remap/intellivision-core.rmp` | **new** | a core-level remap; no commercial title in its name |
| `remap/make-content-remap.sh` | **new** | derives `<content-stem>.rmp` from the owner's own file at install time |

## What must not ship

- `[OBS]` No EXEC/GROM image, cartridge, flat dump, IVSC container, manual/datasheet/overlay scan or
  render, third-party emulator binary (`freeintv`, a RetroArch core), save state, screenshot,
  presented picture, trace, log, owner-media digest or private path (`docs/RIGHTS.md`, `AUTONOMY.md` §1).
- `[REC]` No file named after a commercial title. Title names stay in tracked prose (they already
  appear in `PROJECT.md` and the seeds `[OBS]`); a shipped member named after one reads as naming a
  commercial cartridge as an artifact, which `data/rights/commercial-rom.json` refuses.
- `[REC]` No copied ES-DE/RetroArch XML text, comments or header blocks. The fragment is authored
  from element names only; a diff that contains a third-party comment is a rights finding.
- `[REC]` No claim word (`supports`, `compatible`, `runs`, `plays`, …) in the README, the fragment or
  the installer without a claim tag or `[nc]`; the README must not say ES-DE "lists" `.ivsc` — it
  lists it only under the project's custom system.

## Packaging and versioning policy

- **Name `[OBS]`/`[REC]`:** keep `ivs-<tag>-<os>-<arch>-libretro.tar.gz` (hyphens). D-112 spells it
  `ivs_<tag>_<os>_<arch>_libretro` (underscores); the shipped name is the hyphen form, so correct
  D-112's prose in the records commit and change no filename.
- **Version `[OBS]`:** one version, the software tag. The asset carries no version of its own; the
  `.info` `display_version`, the header macros and the tag agree by the existing `release-assets
  version` check. The milestone ships as a patch from `main`.
- **Source revision `[REC]`:** `SOURCE-REVISION.txt` states tag, commit and the `main` tip the commit
  is an ancestor of. The release job fetches `main` read-only (no API polling) and `release.sh`
  refuses a tag whose commit is not an ancestor of `origin/main`, by name, exit 2. A failed fetch is
  a refusal, never a pass.
- **Checksums `[REC]`:** outer `SHA256SUMS` over the three assets (unchanged); inner `SHA256SUMS`
  over the ten members, so a reader can verify after extraction.
- **Tag-on-main `[OBS]`:** `v0.7.3` (`3acc64ea`) is not an ancestor of `origin/main` and tags are
  immutable, so it is not moved or deleted. The next patch from `main` is the first tag-on-main
  player asset; its notes say so and supersede the v0.7.3 preview.
- **P2 `[OBS]`:** the history pin's 74 pairs resolve to 0 after the rewrite and `release-readiness.sh`
  still exits 0. `[REC]` Regenerate the pin from the rewritten history, and make an unresolvable pair
  a named refusal (`history-scan-refused: …`), not a silent pass. Pin regeneration is a records
  commit, never inside the release job.
- **Draft-first `[OBS]`:** unchanged — a draft prerelease created by the workflow, published by a
  person after the P1–P8 checks.

## Security and disclosure records

- `[OBS]` There is no root `SECURITY.md` and no `CONTRIBUTING.md`. `[REC]` Add `SECURITY.md` with: the
  supported-version line, the disclosure route, the scope (core, runner, libretro module, installer),
  the statement that the asset is an **unsigned** build verified only by `SHA256SUMS`, that EXEC/GROM
  are user-supplied and never distributed, and that no network, subprocess or `sudo` is used by the
  module or the installer.
- `[REC]` Add the retro threat records with `threats_open: 0` or a named accepted risk. The new
  surface is the installer (writes under `$HOME`, must refuse `HOME` unset or `/`, must not follow a
  symlink out of the tree) and the fragment (an XML file a frontend parses; no entity, no external
  reference). Attestations stay deferred (D-33).
- `[REC]` No vulnerability claim, no "hardened" word; a security record is a statement about this
  tree, not about any frontend.

## Risks

1. **Row-before-read inversion (top).** Any agent opening ES-DE or RetroArch source before
   `es-de-system-definitions` / `retroarch-interface` land makes the phase structurally invalid.
   Mitigation: phase 1's first commit is the four rows + D-113 + `rights.ids`, and no other file.
2. **The shipped asset is unscanned.** `README.txt`, `es_systems.xml` and `install.sh` are generated
   or non-member files, so the `files` step's refused-spelling scan and the `text` claim tripwire
   never see them `[OBS]`. A refused token (`screenshot`, `commercial-rom`, `bank-switch`) or an
   untagged claim can ship. Mitigation: track the README template under `host/libretro/`, add the
   generated asset to the naming scan, and pin the fragment/installer spellings.
3. **Title-named remaps.** Shipping `BurgerTime.rmp`/`Defender.rmp` is the cheapest implementation
   and the one that most easily reads as naming commercial cartridges. Mitigation: the generator
   approach above; title names stay in docs only.
4. **Fail-open provenance.** A tag-on-main check that skips when `main` cannot be fetched is worse
   than none. Mitigation: refusal on fetch failure, with a synthetic off-main tag control.
5. **Unverified `.info` spellings.** The seventeen keys are `[ASSUMED]` training knowledge
   (`data/expected/libretro-info.ids` header); seven more multiply the exposure. Mitigation: pin the
   new spellings from the bounded RetroArch read, not memory, and record the read date.
6. **D-112 name drift.** Two spellings of the asset name invite a broken link or a member check that
   compares the wrong string. Mitigation: one records commit corrects the prose.
7. **ES-DE override fragility.** A `custom_systems` override matches by `<name>`; an ES-DE rename
   silently stops the override matching `[INF]`. Not a rights risk; record it as a known limit.
