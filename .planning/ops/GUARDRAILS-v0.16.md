# v0.16.0 guardrails — No-Content Libretro Demo

These guardrails freeze the v0.16.0 contract. General rules remain in
`AGENTS.md`, `.planning/AUTONOMY.md` and earlier guardrails wherever this file
does not narrow them.

1. **One purpose.** Add a no-content demonstration path to the existing
   build-only libretro module. Do not describe it as a general game launcher or
   as resolving the BurgerTime visual report.
2. **Project-owned bytes only.** Generate the demo from the manifested
   `FX-boot-stub-2` and `FX-demo-lamp-tone-1` sources. Do not commit generated
   images or add outside assets, fonts, music, ROMs or libraries.
3. **Not firmware.** The boot stub is not a Mattel EXEC. No message, API,
   metadata field, claim or test may imply it is.
4. **No filesystem in demo mode.** A null-content launch must not inspect,
   open, hash or log content paths, `exec.bin` or `grom.bin`. Use generated
   project bytes and the existing in-memory zero-GROM setup.
5. **Preserve real-content behavior.** The normal IVSC path and named EXEC,
   GROM and content refusals remain in place. Re-run the existing refusal
   matrix after changing shared load/teardown code.
6. **Live and bounded.** Verify actual callback delivery, expected nonblank
   pixels and progress/input response in a finite run. A negative stand-in
   must make the same judge reject missing or blank output.
7. **Metadata follows behavior.** Set `supports_no_game` to true only together
   with a pinned test of the null-content path. Keep the metadata pin and
   actual module answer in agreement.
8. **No accuracy claim.** Do not add claims, promote tiers, or describe
   same-core agreement as independent accuracy evidence. This demo says
   nothing about real EXEC/GROM, a game, hardware or a host GUI.
9. **No product packaging change.** The module and `.info` remain uninstalled
   and excluded from release assets. No software-version change, tag or release
   is in scope.
10. **GUI and rights boundary.** An already-installed RetroArch may be used
    only for a bounded, isolated, supplemental local smoke. Do not install it,
    use owner media, or make a GUI observation a phase gate or CI requirement.
11. **Phase entry stop.** If the existing harness cannot judge no-content
    startup, no-file-access, bounded visible output and unchanged normal-load
    refusals, record a bounded no-go before implementation and name its exact
    reopening evidence.
