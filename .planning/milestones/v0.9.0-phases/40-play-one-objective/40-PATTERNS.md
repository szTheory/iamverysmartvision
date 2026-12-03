# Phase 40: Play One Objective - Pattern Map

**Mapped:** 2026-12-02  
**Files analyzed:** 12 likely created or modified paths  
**Analogs found:** 11 / 12 (one generic manifest analog; no direct IVSS fixture manifest)

## File Classification

All proposed Beacon Catch paths and IDs below are examples, not frozen names.

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| fixtures/FX-beacon-catch-1/beacon-catch.asm | guest program fixture | event-driven | fixtures/FX-demo-lamp-tone-1/lamp-tone.asm | role-match; not game logic |
| fixtures/FX-beacon-catch-1/beacon-catch.listing.txt | generated fixture artifact | transform | fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt | role-match |
| fixtures/FX-beacon-catch-1/manifest.json | fixture manifest | metadata / transform | fixtures/FX-demo-lamp-tone-1/manifest.json | exact program-fixture role |
| data/scenarios/beacon-catch-objective.ivss | scenario fixture | event-driven / request-response | data/scenarios/demo-lamp-tone-idle.ivss; partial video pattern: diag-stic2-mob-pass.ivss | role-match |
| fixtures/FX-beacon-catch-scenario-1/manifest.json | fixture manifest | metadata / transform | fixtures/FX-ivsc-vectors/manifest.json | partial; no IVSS-manifest analog |
| tools/pack/CMakeLists.txt | build config | transform | existing lamp-tone image block | exact |
| tests/runner-process-tap.sh | process integration test | request-response | existing scenario loop and helpers | exact seam |
| data/expected/fixtures.ids | fixture inventory | registry | existing FX-demo-lamp-tone-1 row | exact |
| data/expected/listings.ids | listing inventory | registry | existing ivs-demo-lamp-tone-1 row | exact |
| data/expected/tests/asm.ids | test inventory | registry | asm.regen-ivs-demo-lamp-tone-1 | exact |
| data/expected/runner-scenarios.ids | scenario inventory | request-response | demo-lamp-tone-idle row | exact |
| data/expected/tests/runner-process.ids | test inventory | request-response | runner-process.scenario.demo-lamp-tone-idle | exact |

No CTest registration change is indicated: tests/CMakeLists.txt already defines the runner-process target and passes the existing runner, packer, image directory, and assembler paths (lines 779–787).

## Pattern Assignments

### Example program source: fixtures/FX-beacon-catch-1/beacon-catch.asm

**Analog:** fixtures/FX-demo-lamp-tone-1/lamp-tone.asm, lines 1–3, 18–19, 49–50.

Copy only the authored-cartridge header and entry layout. The example source ID below is not frozen; derive the program behavior from the Beacon Catch decisions and hand-derived expectations.

~~~asm
# id: ivs-demo-lamp-tone-1
# kind: cart
# profile: intv-2609-ntsc-family-p1
ENTRY     EQU   $5000
ISR       EQU   $5004
        ORG   ENTRY
        B     init
~~~

Lamp Tone is the closest project-authored program, but it has no player-controlled objective or moving object. Do not copy its lamp/tone behavior. The diagnostic moving-object program is only an observation-shape reference; its STIC state is outside the chosen Beacon Catch objective oracle.

### Example generated listing: fixtures/FX-beacon-catch-1/beacon-catch.listing.txt

**Analog:** fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt and its source.

The committed .asm is authoritative; regenerate the listing with ivs_asm and commit its exact output. tests/asm-tap.sh lines 420–457 derives the regeneration case from the source header and listing inventory:

~~~sh
rid=$(sed -n 's/^# id: //p' "$src" | head -n 1)
rlst=$(awk -v id="$rid" '!/^#/ && NF >= 3 && $1 == id { print $3; exit }' data/expected/listings.ids)
tid="asm.regen-$rid"
"$asm" "$src" "$tmp/regen.listing"
cmp -s "$tmp/regen.listing" "$rlst"
~~~

Use one matching, not-yet-frozen listing ID in the source header and data/expected/listings.ids; the generated packed image is not the listing and stays under build.

### Example program manifest: fixtures/FX-beacon-catch-1/manifest.json

**Analog:** fixtures/FX-demo-lamp-tone-1/manifest.json, lines 2–24, 35–46, 48–63.

~~~json
"id": "FX-demo-lamp-tone-1",
"kind": "original-source",
"path": "fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt",
"recipe": {
  "tool": "ivs_asm",
  "tool_version": "ivs_asm 1",
  "command": "ivs_asm fixtures/FX-demo-lamp-tone-1/lamp-tone.asm fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt; ivs_pack --ivsc fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt build/<preset>/images/lamp-tone.ivsc"
},
"outputs": [
  { "path": "fixtures/FX-demo-lamp-tone-1/lamp-tone.asm", "sha256": "90a53f08548e779c828c9d5a9f207acd8dce0f2a652f4e9cb3e8602d80900970", "size_bytes": 8879 },
  { "path": "fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt", "sha256": "5c5585ae07a3954bd9bff308b1b9018ba8db740ccc9b00d60ccddd0ba31a2dd7", "size_bytes": 8874 }
],
"redistributable": "yes",
"allowed_use": ["local-test", "ci", "repo", "release"]
~~~

Keep source and listing as manifest outputs with digests, explicit rights evidence and allowed uses. The packed IVSC is a build output, not a tracked manifest output.

### Example IVSS scenario: data/scenarios/beacon-catch-objective.ivss

**Analogs:** data/scenarios/demo-lamp-tone-idle.ivss, lines 17–20, 36–49; data/scenarios/diag-stic2-mob-pass.ivss, lines 15–35; docs/runner.md, lines 66–89, 103–108, 134–144.

Lamp Tone shows the existing capture and separate PSG/audio assertion forms:

~~~text
capture video 0 13
capture psglog
capture audio
run-to 806568 ticks
assert psglog count == 6
assert audio at 100000 A=0 B=0 C=0
~~~

The moving-object scenario shows scheduled logical input, guest memory assertions, and raw pixel probes:

~~~text
capture video 0 10
input at_tick=0 c0=KEY_1 c1=0x0
run-to 640000 ticks
assert mem 02F2 == 007E
assert frame 2 pixel 150 90 == 4
~~~

For Beacon Catch, keep the game outcome in guest-owned lane/action/score state. Pair consumed input with changed guest state; moving-object state with pixels; each captured frame with a nonblank marker; PSG writes with delivered raw audio samples. Do not substitute frame hashes or a digest golden for these observations. The IVSS capture count is at most 16 frames (docs/runner.md:77, 89); keep input before the final run-to bound and allow the existing frame-poll settling interval (docs/runner.md:103–108).

### Example scenario manifest: fixtures/FX-beacon-catch-scenario-1/manifest.json

**Nearest generic analog:** fixtures/FX-ivsc-vectors/manifest.json, lines 2–18 and 24–37. It records authored data under a fixtures/FX-* manifest with output paths under data/, and uses recipe null. docs/fixture-manifest.md lines 3, 17–25, 30–39 define the tracked manifest location, schema, and recipe-null form for material that is not built.

~~~json
"id": "FX-ivsc-vectors",
"kind": "original-source",
"path": "data/cart/ivsc-parse.json",
"recipe": null,
"outputs": [
  { "path": "data/cart/ivsc-parse.json", "...": "..." }
]
~~~

Keep the scenario’s authorship, rights, permission, and digest record separate from the program record. There is no tracked manifest whose primary output is an IVSS schedule. Resolve the recipe wording in planning: the phase context asks for explicit recipes, but the current schema permits null for directly authored, unbuilt material and registers only the existing assembler/packer recipe tools. Do not add a scenario generator or manifest-checker mechanism to force a non-null recipe.

### Build wiring: tools/pack/CMakeLists.txt

**Analog:** lines 89–99 and 111–112.

~~~cmake
set(IVS_LAMP_TONE_LISTING "${PROJECT_SOURCE_DIR}/fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt")
set(IVS_LAMP_TONE_IVSC "${IVS_IMAGES_DIR}/lamp-tone.ivsc")
add_custom_command(
  OUTPUT "${IVS_LAMP_TONE_IVSC}"
  COMMAND "${CMAKE_COMMAND}" -E make_directory "${IVS_IMAGES_DIR}"
  COMMAND ivs_pack --ivsc "${IVS_LAMP_TONE_LISTING}" "${IVS_LAMP_TONE_IVSC}"
  DEPENDS ivs_pack "${IVS_LAMP_TONE_LISTING}"
  VERBATIM)
add_custom_target(ivs_images ALL DEPENDS "${IVS_BOOT_STUB_EXEC}" "${IVS_BOOT_STUB_2_EXEC}" "${IVS_DIAG_CPU_1_IVSC}"
  "${IVS_DIAG_CTRL_PSG_1_IVSC}" "${IVS_DIAG_STIC_1_IVSC}" "${IVS_LAMP_TONE_IVSC}" "${IVS_DIAG_STIC_2_IVSC}")
~~~

Add the example image beside this custom command and include it in the existing ivs_images target. Preserve its build-tree destination and the command’s listing dependency. tests/CMakeLists.txt already passes the target path for ivs_asm to runner-process; no second registration is needed.

### Runner process test: tests/runner-process-tap.sh

**Analog:** lines 285–293, 351–366, 441–459, 735–777, 792–810, 814–823.

The setup copies built images into test-owned temporary content and already has an EXIT cleanup trap at lines 260–272:

~~~sh
for f in boot-stub.exec boot-stub-2.exec diag-cpu-1.ivsc diag-ctrl-psg-1.ivsc diag-stic-1.ivsc lamp-tone.ivsc diag-stic-2.ivsc; do
  cp "$images/$f" "$content/$f" || exit 1
done
~~~

The existing function extracts expected detail/stderr comments, runs the real process, and applies the same report judge:

~~~sh
check_scenario() {
  _r=$1; _nm=$2; _f="$scen/$3.ivss"; _ex=$4; _eo=$5; _args=$6
  _edp=$(sed -n 's/^# expect-detail: //p' "$_f")
  _esl=$(sed -n 's/^# expect-stderr: //p' "$_f")
  [ -n "$_edp" ] || _edp=-
  if [ "$_args" = - ]; then
    run_one "$tmp" "$_nm" "$_r" --content-dir "$content" "$_f"
  else
    set -f; IFS=,; set -- $_args; IFS=$ifs0; set +f
    run_one "$tmp" "$_nm" "$_r" --content-dir "$content" "$@" "$_f"
  fi
  judge "$_nm" "$_ex" "$_eo" "$_edp" "$_esl"
}
~~~

The scenario loop reads runner-scenarios.ids, calls check_scenario, and emits result runner-process.scenario.<id>. The exact function/target names are run_one, judge, check_scenario, result, and CTest runner-process. Keep positive execution and the intended-reason must-fail stand-ins inside this same TAP case/judgment route, using only per-case temporary scenario variants. The existing run_mutant/check_fails pattern (lines 792–823) demonstrates checking the exact failing assertion; do not add a registered control, fault, golden, mutation inventory, or separate gate step for this phase.

The script’s watchdog defaults to IVS_RUNNER_PROCESS_TIMEOUT=60 seconds (lines 14–15, 258–260). Retain that existing bound; generated variants, reports, and captures belong under its temporary directory, not tracked paths.

### Inventories

Each inventory is a file-derived registry; add one matching example entry to the existing file rather than creating a parallel registry.

| File | Analog excerpt and entry | Required alignment |
|---|---|---|
| data/expected/fixtures.ids | Line 9: FX-demo-lamp-tone-1 | Add one source-fixture ID and one separate scenario-fixture ID; both must name tracked fixtures/<id>/manifest.json files. |
| data/expected/listings.ids | Line 9: ivs-demo-lamp-tone-1 cart fixtures/FX-demo-lamp-tone-1/lamp-tone.listing.txt | Add a cart listing row whose ID matches the new source’s # id header and whose path is the committed listing. |
| data/expected/tests/asm.ids | Lines 25–27, 40–42: asm.regen-<listing id>; asm.regen-ivs-demo-lamp-tone-1 | Register the asm.regen-<new listing ID> case required by tests/asm-tap.sh. |
| data/expected/runner-scenarios.ids | Lines 1–4, 39–40: six-column scenario rows and demo-lamp-tone-idle 0 pass deterministic run - | Add one deterministic pass row naming the same basename as data/scenarios/<id>.ivss. |
| data/expected/tests/runner-process.ids | Lines 1–7 and 141–144: runner-process.scenario.<id>, including runner-process.scenario.demo-lamp-tone-idle | Add the scenario result ID generated by the TAP loop. Keep all stand-ins inside this existing case if they do not need separate result rows. |

## Shared Patterns

### Fixture rights and build outputs

Source: fixtures/FX-demo-lamp-tone-1/manifest.json and docs/fixture-manifest.md. Maintain independent source and scenario records. Build packed cartridges under build/<preset>/images and keep runner-generated outputs in the current mktemp workspace. No cartridge payload or capture becomes a committed or installed file.

### Independent observations and bounds

Source: data/scenarios/diag-stic2-mob-pass.ivss, data/scenarios/demo-lamp-tone-idle.ivss, docs/runner.md, and .planning/ops/GUARDRAILS-v0.9.md lines 37 and 64–65. Keep input consumption, guest state, raw frames/pixels, PSG records, and delivered raw audio distinct. Every claimed predicate needs a positive liveness guard and a same-judge stand-in that fails for the stated reason. Keep IVSS as the sole committed input schedule, at most 16 captured frames, and the existing 60-second process watchdog.

### Existing gate boundary

Source: .planning/ops/GUARDRAILS-v0.9.md lines 37, 41, 60–66. Preserve the current runner-process/c-tests path and existing fixture/listing/scenario/test inventories. Add no gate step, control, fault, golden, package/install file, compatibility claim, duplicate IVSL, or scenario-pair row.

## No Analog Found

| File or behavior | Role | Data Flow | Reason |
|---|---|---|---|
| fixtures/FX-beacon-catch-scenario-1/manifest.json | fixture manifest | metadata | No direct manifest for an IVSS scenario exists; the generic FX-ivsc-vectors record is only a schema-shape example. |
| Beacon Catch guest objective logic in the example .asm | guest program | event-driven | No current project program combines a controllable player, moving object, scored action, and guest-owned objective state. Lamp Tone is not game logic; diag-stic2-mob-pass demonstrates moving pixels but is not an original game or score oracle. |

## Metadata

**Analog search scope:** tracked fixtures, data/scenarios, tools/pack, tests, data/expected, docs, and the v0.9 guardrails.  
**Pattern extraction date:** 2026-12-02  
**Execution note:** no source changes, builds, or tests were performed.
