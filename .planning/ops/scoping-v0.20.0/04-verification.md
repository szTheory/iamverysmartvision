# v0.20.0 scoping — verification strategy

**Status:** candidate input to `/gsd-new-milestone`; not frozen. Host-layer only: no core, snapshot,
digest, package-member or claim change. Authority: `.planning/AUTONOMY.md` §3 (shift left; CI only for a
recurring failure class; throwaway is legitimate; every handoff is a ledger row, never evidence).

## 1. Capability → verification table

Placement vocabulary: **gate** = a case inside the existing `c-tests` suite (`tests/runner-process-tap.sh`),
so no new gate step and no new `data/expected/gate-steps/*.ids` row; **readiness** = `release-readiness`
selftest, local + `release.yml`; **release** = `tools/release.sh` / `release-rehearse.sh`, never CI;
**records** = a preflight step (`state`/`records.cmake` family).

| Capability | Automated command (placement) | Liveness guard | Must-fail control | Owner handoff? |
|---|---|---|---|---|
| **ES-DE installer + fragment** — idempotent install of `es_systems.xml` (`intellivision`, `.ivsc`, `-L %CORE_RETROARCH%/ivs_retro_libretro.so`) | `runner-process.esde.install` (gate): run the installer twice against a fresh `mktemp` HOME; compare the file set and each file's digest before/after the second run; parse the fragment for name/extension/command and print `files=<n>`. Same case prints the `.info` key count. | installer prints `files=<n>` with `n>0`; the second run must be byte-identical or the case fails (a no-op installer that writes nothing also fails) | `runner-process.judge.esde-install` (gate): the same checker on (a) a fragment with a wrong extension, (b) a fragment naming the wrong core, (c) a dirty HOME that already holds a foreign block — each refused by name | Yes: H64-1 |
| **`.info` firmware keys** — seven rows (`firmware0_file`/`_opt`…`firmware1_…`) added to `data/expected/libretro-info.ids` | extend `runner-process.libretro.info` (gate): the checker already iterates the pin and refuses unknown/missing; the pass line moves `keys=17/17`→`keys=24/24` (the pin's own row count, never typed) | `keys=<n>/<m>` with `n==m` and `m` read from the pin; a shrunken pin fails the pair | extend `runner-process.judge.libretro-info` (gate): one limb drops a firmware row (`-missing`), one adds an unknown key (`-unknown`), both on the SAME checker | No |
| **Analog device + descriptors** — accept `RETRO_DEVICE_ANALOG` on the disc port (keep `JOYPAD`), answer `SET_INPUT_DESCRIPTORS` from the pinned binding table | `runner-process.libretro.analog` (gate): drive all 16 disc directions under ANALOG and 0 under JOYPAD/none; assert the port device is accepted for both and refused (named log) for any other; extend `runner-process.libretro.input-drive` with the analog lane | the probe must observe a nonzero accepted-device count and the analog lane must produce ≥1 nonzero disc word; a joypad-only stand-in fails | stand-in with joypad-only analog, and a stand-in with a descriptor count ≠ the mapped-row count, both refused by the same judge | Yes: H64-2 (feel) |
| **Input descriptors** — `SET_INPUT_DESCRIPTORS` count/labels match the mapped rows | `runner-process.libretro.descriptors` (gate): count and each label against `data/expected/libretro-input.ids`'s `mapped` rows; print `descriptors=<n>/<m>` | `n==m` and `m` read from the pin; zero descriptors fails | same case's judge: a descriptor naming an id not in the pin is refused | No |
| **Aspect derivation** — derive from width/height/`video_row_lines` under a pinned policy; refuse the old `159/96`=1.656 | extend `runner-process.libretro.av-info` (gate): compare the module's aspect to an **independently derived literal** committed in the case (not the module's own expression), and require the old 1.656 to be refused | the derived literal must be printed and must differ from the old value, or the negative limb is vacuous | a scratch module answering the old aspect is refused for its own token | No |
| **Per-title remaps** — pinned action tables + `.rmp` for BurgerTime and Defender | `runner-process.libretro.remaps` (gate): parse each `.rmp`; every target must exist in `libretro-input.ids`; print `remaps=<n> targets=<n>`; provenance of each table is a committed rights row | each `.rmp` has ≥1 line and the target count is >0; a remap that maps nothing fails | `runner-process.judge.libretro-remaps` (gate): an id absent from the pin and a duplicated target are each refused | Yes: H64-2 (playability) |
| **P2 provenance** — re-baseline the history pin; stale/absent pair fails closed; tag must be an ancestor of `origin/main` | `release-readiness --selftest` (readiness): three new cases — (a) a stale pin, (b) an absent pair, (c) an off-main tag against a synthetic one-commit repo; `release.sh` gains a provenance library the selftest drives | the synthetic repo must actually carry the off-main commit (assert its rev-list count) or the case is vacuous | each case must be refused by its named token (`history-scan-refused`, `release-provenance-off-main`); the full scan stays release-time (≈6,927 cpu-s, not CI) | No |
| **Shipped-asset smoke** — the asset the gate never executes is now executed | `release.sh` (release): extract `ivs-<tag>-<os>-<arch>-libretro.tar.gz`, run the built `ivs_libretro_probe` against the **extracted** `.so` in `--mode shape`/`input`/`av`, compare to the committed pins; assert the extracted digest equals the build-tree module's | the probe must print the shape rows and the module must answer its own version; an asset with no `.so` fails before the probe runs | point the same probe at `libivs_retro` (the shim): the export judge must refuse it; a one-byte-flipped `.so` must fail the digest limb | Yes: H30-1 (cite) |
| **Security records** — root `SECURITY.md` + retro records for 62/63 | extend the `records` preflight check (records): each in-scope phase has a `SECURITY.md` with `threats_open: 0` or an accepted-risk list; print `security=<n>/<m>` | `m` read from the phase inventory; a missing file fails | a synthetic phase with a `SECURITY.md` naming `threats_open: 1` and no accepted risk is refused | No |

**New automated checks: 12** — 6 gate cases (`esde.install`, `judge.esde-install`,
`libretro.descriptors`, `libretro.analog`, `libretro.remaps`, `judge.libretro-remaps`), 3
`release-readiness` selftest limbs, 2 release-time asset checks, 1 records check. Three existing
cases are **extended, not counted** (`libretro.info` pin 17→24, `libretro.input-drive` analog lane,
`libretro.av-info` aspect limb). No new gate step, no new `gate-steps` id, no `c-tests` id beyond the
six named.

## 2. v0.19.0 debt disposition

| Debt (audit) | Disposition here | Why |
|---|---|---|
| No `SECURITY.md` for phases 62/63 | **Paid** in Phase 4 via the security-records capability (run `/gsd-secure-phase 62`, `63`) | Directly in scope; the only debt the candidate already names |
| Phase 61 has no `VALIDATION.md`; Phase 60 is `draft`/`nyquist_compliant: false` | **Paid** as a records-only act in Phase 4 (run `/gsd-validate-phase 61`; reconcile 60's `VALIDATION.md`) | Cheap, evidence-only, no core behavior; clears the audit's `partial` Nyquist verdict |
| `60-VERIFICATION.md` pre-fix snapshot; `63-DECISION.md` frozen pre-append body | **Not paid** — append-only by design; cite the appended sections | Changing them would break citations |
| Title verdict / VIS-03; H63-1 blank-frame lead | **Not paid** — deferred under VIS-03; cite H63-1, do not re-ask | Owner-local, `evidence: none` |

## 3. Deliberately not automated

- **Deck/ES-DE launch and first-run visibility** (H64-1): physical hardware and a subjective "does it
  present" judgement; no tool on this host can supply it.
- **D-pad→disc feel and per-title playability** (H64-2): subjective; the spike's data is recorded, the
  verdict is not.
- **Firmware-missing UX in a real frontend** (H64-3): the frontend's own message is not ours to assert.
- **The full P2 history scan in CI**: ≈6,927 cpu-s and history-blind in the container; release-time
  only, with the fail-closed logic kept live by synthetic-repo selftests.
- **A real ES-DE/RetroArch parsing our XML/`.info`/`.rmp`**: covered only by H64-1/H30-1, which are
  never evidence.

## 4. Risks

1. **Top risk — the checks are self-referential.** Every new gate case compares our artifacts to our
   pins; none proves ES-DE or RetroArch accepts them. A green gate can still ship a Deck path that
   fails at the frontend, and the only integration evidence is a handoff (never evidence). [INF]
   Mitigation: pin the schema reads to the fetched ES-DE source, keep the must-fail controls live, and
   treat H64-1 as the gate on any *claim* (none is minted).
2. **P2 fail-closed is exercised only on synthetic repos.** A real stale pin can pass until
   release-time; the release path must refuse before `gh`, and the rehearsal must run it. [INF]
3. **Analog realism.** 16 synthetic directions pass on a stand-in, but a real RetroArch reports
   different analog magnitudes and deadzones; the class thresholds are a policy we pin, not a measured
   fact. [UNK]
4. **Remap ids vs frontend honour.** The parser proves ids exist in our pin, not that RetroArch applies
   a `.rmp` without the core advertising matching descriptors; descriptor work and remaps must land
   together or the remaps are inert. [INF]
5. **Installer scope creep.** A "custom system override" that edits a user's existing ES-DE tree can
   clobber; the idempotence case must include a pre-existing foreign block (already a must-fail limb).
   [REC]
