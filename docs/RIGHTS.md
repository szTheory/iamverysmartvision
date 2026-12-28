# Rights policy

This repository is licensed under the MIT licence, and its GitHub repository is public.
Everything tracked here is therefore published and redistributed.
This page says what may never be tracked, what may, and how the gate catches an accident.
A hash proves identity, not rights.

## Never committed

- EXEC and GROM images, in whole or in part.
- Game ROMs and cartridge images of any kind.
- Diagnostic ROMs without documented permission to redistribute them.
- Manuals, datasheets and their scans.
- Rendered page images of a scan, which are derivative of a rights-bearing document.
- Controller overlays and other scanned artwork.
- Bulk hash databases taken from other projects.
- Credentials, tokens, `.env` files and absolute private paths.

## Allowed

- Material authored for this project, under the project licence.
- A single identity hash of a system image, recorded as a fact.
- Short quotations from a cited source.
  Otherwise paraphrase and cite the source.

## Questions this milestone touches

Each row below is one question about third-party content, recorded as a ledger row in `data/rights/`.
A row states a disposition of `cleared`, `refused` or `owner-local-only`, what was taken, and the spellings the item must never be named as.
The `manifests` step refuses a row that has lost its disposition or its "what was taken" cell, a `cleared` row whose source id does not resolve in `data/sources.json`, a row the inventory in `data/expected/rights.ids` does not list, and a row this table does not name.
It also refuses, by name, any tracked file under `data/rights/` whose name is not a row slug: the file selection and the row grammar are read in both directions, so a misnamed row cannot hide its refused spellings by falling outside the selection.
It also refuses, by name, a `cleared` row that does not name its basis: the optional `basis` key is required of a `cleared` row, it must be a decision id that is a row of the decision table in `.planning/PROJECT.md`, and a row with no basis or with a basis nobody recorded is refused as `rights-cleared-unexplained: <slug>`. A `cleared` disposition is an owner decision about one named item, so it arrives with the record that grants it or it does not arrive at all; the printed `rights-cleared` count is a report, and this rule is what holds the state it reports.
A disposition is a decision about naming and shipping, not a finding about behaviour: a `cleared` row says a thing may be named, never that anything about it is true.

| Item | Disposition | What that means |
|------|-------------|-----------------|
| the frontend ABI subset | `cleared` | may be named; nothing is vendored, and the project writes its own entry points. The basis is `D-48`, the recorded decision that no header is vendored |
| a flat cartridge image | `owner-local-only` | may be read only from the owner's own files and never committed; the derived `IVSC v1` container the project's own wrap tool writes is written outside the work tree, and it is never committed, never a fixture and never a golden |
| the raw cartridge reader format | `owner-local-only` | the operator supplies big-endian decle bytes and a base address. D-84 and D-87 cover the local conversion. The compiled tool and resulting container stay out of the package |
| the configuration container | `refused` | may not be named as a shipped artifact; the project does not parse or describe it |
| a bank-switched cartridge mode | `refused` | may not be named as a shipped capability; no such mode is implemented or described |
| the executive image | `owner-local-only` | may be read only from the owner's own files and never committed |
| the graphics image | `owner-local-only` | may be read only from the owner's own files and never committed |
| a commercial cartridge | `refused` | may not be committed, copied into a fixture, digested or named as a shipped artifact |
| a rendered page image | `refused` | may not be committed or named; a render of a rights-bearing page is derivative of it |
| a saved machine state | `owner-local-only` | may be read only from the owner's own files and never committed as a golden, a fixture or a claim artifact |
| the core information strings | `owner-local-only` | may be read only from the owner's own build output and never committed |
| an inspection trace or disassembly dump | `owner-local-only` | written by the build-only inspection instrument to a path the operator names, outside the work tree or under the ignored `refs/` directory, and never committed as a golden, a fixture, a CI artifact or a claim artifact |
| the frontend core information file | `cleared` | may be named; the file is authored here, states only facts this tree can print, and takes nothing. The basis is `D-78`. The row lands before the file it governs, which Phase 32 writes |
| the second frontend's interface description and licence | `cleared` | may be named; the bounded read takes nothing, and nothing is copied, vendored or committed. The basis is `D-77`, the decision that answers the owner's conditional with a read rather than a second adapter. The row lands before the first page of the source is opened |
| a presented picture or sound of an owner run | `owner-local-only` | written by the build-only presentation limb to a path the operator names, outside the work tree or under the ignored `refs/` directory, and never committed as a golden, a fixture, a CI artifact or a claim artifact |
| a per-frame displayed table of an owner run | `owner-local-only` | written by the owner-local probe to a path the operator names under the ignored `refs/` directory; it holds counts and yes/no/dash flags only and no byte, digest, capture or pixel, and it is never committed as a golden, a fixture, a CI artifact or a claim artifact |
| the ES-DE system-definition schema | `cleared` | may be named; one bounded read learns element names and the `<name>` override key and takes nothing. The basis is `D-113`. The row lands before the read and before the fragment it governs |
| the RetroArch command-line, remap, core-info and core-options override documentation | `cleared` | may be named; bounded reads learn flag, remap, core-info and core-options override field names and take nothing. The basis is `D-113`. The row lands before the reads and before the installer they govern |
| the project-authored ES-DE launch fragment | `cleared` | may be named; the fragment is authored here from element names only and copies no third-party XML, comment or header. The basis is `D-113`. The row lands before the fragment |
| the project-authored player install script | `cleared` | may be named; the script is authored here as POSIX `sh` and copies nothing. The basis is `D-113`. The row lands before the script |
| the project-authored controller action tables and remap generator | `cleared` | may be named; the tables and generator are authored from the machine's control surface and the pinned frontend ids, and nothing third-party is copied. The basis is `D-113`, the recorded decision that the ES-DE and RetroArch reads are bounded and the fragment, installer and remaps are project-authored |
| a frontend lane result note | `owner-local-only` | may be read only from the operator's own files and never committed; the project's own writer puts it outside the work tree, and it is never a golden, a fixture or a claim artifact |
| the owner sweep's per-image outcome and count table | `owner-local-only` | written only under `refs/` by the owner-local sweep, one row per image, ordinal only, plus the outcome class, the first load-refusal or fault reason code, the delivered frame count, the blank-frame count and the unknown-memory-map flag, and nothing else: no path, basename, title, digest, frame, pixel or image byte; never committed, uploaded or loaded by CI; `evidence: none` either way and no claim is made; a population census needs a separate owner decision |
| the output of the reference comparison | `owner-local-only` | what the installed MAME and FreeIntv produce in the v0.35.0 comparison (`D-161`), written only under `refs/`; never committed, uploaded or loaded by CI; `evidence: none` and no claim is made; nothing is copied from either program |

## The closed source list (2026-11-27)

Every candidate on the closed source list carries a row here before any page of it is opened, because a rights row is what stands between a page and a commit.
None of these documents has been through a rights review, and the registry's `rights: unknown` does not move, so every row below is `owner-local-only`: a local copy may be read from the ignored `refs/` directory and nothing from it may be named in a tracked path.
A citable read needs a `cleared` row, which is an owner decision about one named document and not something this phase makes.
The `sources` step joins this ledger to the closed list by slug, so a candidate with no ledger row, a row that is not clearable and a row that names a different source id are each refused by name, and a ledger row that cites a document the closed list owns without being a candidate is refused in the other direction.

| Item | Disposition | What that means |
|------|-------------|-----------------|
| the 1980 General Instrument data catalogue | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| the 1982 General Instrument data catalogue | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| an AY-3-8910 datasheet | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| the AY-3-8910 data book | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| the AN-0505D speech chipset application note | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| a 2609 service manual page set | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| the 1978 2609 subassembly service manual | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| the graphics patent DE3248224 | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named |
| a part-number cross-reference page | `owner-local-only` | a local copy may be read from `refs/`; nothing from it may be named, and the ledger refuses this candidate at a deciding tier, so it never decides |

## The refs/ cache

Reference documents, page renders and downloads live only in the local `refs/` directory.
Files there are named `refs/SRC-<slug>.<ext>`, where `<slug>` stands for the source id.
The directory is gitignored, is never cached or uploaded by CI, and is never tracked.
The registry in `data/sources.json` records each source with `rights: unknown`, a digest and a local path, so a developer can re-fetch and confirm identity.

## Fixtures

Every fixture has a manifest that states its source, licence evidence, rights review and allowed use.
The schema and the effective-redistributable rule are in `docs/fixture-manifest.md`.
Bytes are committed only for a manifest whose effective value is `yes`.

## Names

The word "Intellivision" is never part of a package, product or repository name.
It appears only to say which machine the emulator targets.
The non-affiliation notice lives in the README.

## How this is checked

- The `manifests` step reads every `fixtures/<id>/manifest.json` and fails closed on a missing or misspelled key, an unproven `yes`, committed bytes without effective `yes`, or a digest that does not match.
- The `files` step fails on any tracked path under `refs/`, any tracked `.env` file, any tracked file that is binary by name (`tools/check/binary-ext.txt`) or by content (a NUL byte, or mostly non-text bytes) and is not a committed output of an effective `yes` manifest, and any unlisted file inside a fixture directory.
- The same step refuses a ledger row's refused spellings inside four path prefixes and nowhere else: `core/src/`, `runner/`, `tools/` (the control overlays under `tools/check/controls/` are exempt, or the tree would refuse its own test data) and `host/`; and additionally on twelve pinned operator pages, which are `README.md`, `docs/running.md`, `docs/owner-images.md`, `docs/packaging.md`, `docs/libretro.md`, `docs/diagnostics.md`, `docs/handoffs.md`, `docs/stic/source-ledger.md`, `docs/stic/source-forms.md`, `docs/stic/second-reader-protocol.md`, `docs/presenting.md` and this page.
  The list of pages is written in the check, not a directory glob, so naming a further page is a deliberate diff.
- A spelling that was already there when the rule landed is suppressed only by a `(token, path)` pair in `data/expected/rights-pinned.ids`, written as two whitespace-separated fields: a tab or a run of spaces is a separator, in both directions.
  The list is read in both directions: an occurrence with no pair is refused, and a pair that matches nothing is refused too, so the list cannot rot into a wildcard and deleting a line is a behaviour change rather than a tidy-up.
  The five pairs recorded today are the operator's own argument placeholders in `tools/owner-run.sh` and `docs/owner-images.md`, and the `.info` template's own key in `host/libretro/ivs_retro_libretro.info.in`: an operator is told to supply their own images under exactly those placeholders, so renaming them would break the instruction without refusing anything.
- Each failure class has a negative control that must fail for its intended reason.
- The checks compare recorded identities and file names.
  They cannot decide whether the author of a licence statement had the authority to give it, and a binary that is deliberately made to look like text (no NUL byte, mostly printable bytes, or a text extension from `tools/check/text-ext.txt` and no NUL byte) is not detected.
  A committed output of an effective `yes` manifest that has no extension in the binary list still fails the NUL rule of the `integrity` step, so give such outputs a binary extension.

## If something gets in

- Remove it going forward with a normal commit and record what happened.
- Escalate to the owner, because a rights decision is not the agent's to make.
- Never force-push `main` or rewrite published history; that is an irreversible action reserved to the owner under the autonomy policy.
