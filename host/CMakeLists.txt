# SPDX-License-Identifier: MIT
# The build-only host shim (plan 15-01, TOOL-08, D-48, D-35): libivs_retro, a SHARED object over the
# unchanged static core. It is a NON-MEMBER by construction: this file carries no install rule and none
# may be added anywhere, so the package stays eleven files and the release ships no shared object.
# Three things this file is the only place for:
#   - IVS_API, defined for this target alone as default visibility: every project target carries
#     -fvisibility=hidden (cmake/IvsWarnings.cmake), and the installed headers keep IVS_API empty, so
#     D-35's static-only package stands;
#   - the linker's export list, GENERATED from data/expected/host-symbols.ids, so the artifact and the
#     pin are one contract: Apple -exported_symbols_list, GNU --version-script with `local: *`;
#   - the palette, reached by compiling runner/frame_export.c IN rather than copying it (one palette in
#     the tree, never in core/), and the one PCM converter, linked as ivs_refpcm (never a second one).
# ivs_san is not optional: the dev preset builds the core archive instrumented, and an instrumented
# object loaded into a plain process fails with "ASan runtime does not come first" (research Pitfall 3).
# Scoping's "no sanitizer lane for the shim" means no EXTRA lane, not no sanitizer.

set(IVS_HOST_SYMBOLS_FILE "${PROJECT_SOURCE_DIR}/data/expected/host-symbols.ids")
# The reader cannot see a comment: every comment line begins with '#' and so cannot match this regex.
file(STRINGS "${IVS_HOST_SYMBOLS_FILE}" IVS_HOST_SYMBOLS REGEX "^[A-Za-z_][A-Za-z0-9_]*$")

# One palette in the tree, compiled ONCE per preset (plan 31-01's measured lever). runner/frame_export.c
# is linked into BOTH the shim and the module, and compiling it twice was measured at 1.60 local cpu-s per
# dev build - 72 percent of this plan's whole added cost, because the dev preset instruments it. An OBJECT
# library compiles it once and both targets link the same object, so the palette is still one palette and
# the tree has one copy of it. The runner's own copy is part of the runner library and is untouched.
add_library(ivs_host_frame_export OBJECT "${PROJECT_SOURCE_DIR}/runner/frame_export.c")
target_include_directories(ivs_host_frame_export PRIVATE "${PROJECT_SOURCE_DIR}/runner"
  "${PROJECT_SOURCE_DIR}/core/include")
target_link_libraries(ivs_host_frame_export PRIVATE ivs_warnings ivs_san)
set_target_properties(ivs_host_frame_export PROPERTIES POSITION_INDEPENDENT_CODE ON)

# The export spelling of the two host modules is defined once at the ROOT (plan 95-02, CAP-02), before
# add_subdirectory(host), so this directory and tests/ share one spelling: ivs_host_api.

add_library(ivs_retro_shim SHARED ivs_retro_shim.c $<TARGET_OBJECTS:ivs_host_frame_export>)
target_include_directories(ivs_retro_shim PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}" "${PROJECT_SOURCE_DIR}/runner" "${PROJECT_SOURCE_DIR}/core/include")
# The only place in the tree where IVS_API is defined (D-35). The escaped quotes are required: the flag
# must reach the compiler with its parentheses intact.
target_compile_definitions(ivs_retro_shim PRIVATE "IVS_API=${ivs_host_api}")
target_link_libraries(ivs_retro_shim PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san)
set_target_properties(ivs_retro_shim PROPERTIES OUTPUT_NAME ivs_retro PREFIX "lib")

# The export list, one contract file read by the linker here and by tools/check/host-symbols.sh there.
# Apple's ld adds the leading underscore itself, so the generated list carries it and the check's norm()
# recipe strips it again; GNU's version script names the symbol as written.
if(APPLE)
  set(ivs_host_exports "")
  foreach(sym IN LISTS IVS_HOST_SYMBOLS)
    string(APPEND ivs_host_exports "_${sym}\n")
  endforeach()
  file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/host-exports.txt" CONTENT "${ivs_host_exports}")
  target_link_options(ivs_retro_shim PRIVATE
    "LINKER:-exported_symbols_list,${CMAKE_CURRENT_BINARY_DIR}/host-exports.txt")
elseif(NOT MSVC) # MSVC exports by __declspec; link.exe has no version script
  set(ivs_host_exports "{ global:\n")
  foreach(sym IN LISTS IVS_HOST_SYMBOLS)
    string(APPEND ivs_host_exports "  ${sym};\n")
  endforeach()
  string(APPEND ivs_host_exports "  local: *;\n};\n")
  file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/host-exports.map" CONTENT "${ivs_host_exports}")
  target_link_options(ivs_retro_shim PRIVATE
    "LINKER:--version-script,${CMAKE_CURRENT_BINARY_DIR}/host-exports.map")
endif()

# NO INSTALL RULE HERE, EVER: the object is build-only (D-35). Plan 15-02 proves the absence from the
# installed package's inventory and from tools/check/binary-ext.txt.

# ---------------------------------------------------------------------------------------------------
# The conforming core (plan 31-01, FE-01, W24, R9, R17, I16): ivs_retro_libretro, a MODULE over the
# SAME ivs_core / ivs_refpcm objects the runner links. The core gains no callback, no sink and no option
# bag (R9): this is a build target, never an interface seam inside the core.
# Four properties, and each is the reason it is written here:
#   - MODULE, PREFIX "" and an explicit platform SUFFIX: a frontend dlopens a file, so the artifact is
#     not a shared library with a library's soname and not a program;
#   - the export list is GENERATED from data/expected/libretro-symbols.ids, so the artifact and the pin
#     are one contract (Apple -exported_symbols_list, GNU --version-script with `local: *`);
#   - IVS_API is defined for this target alone as default visibility, because every project target
#     carries -fvisibility=hidden (cmake/IvsWarnings.cmake) and the installed headers keep IVS_API empty;
#   - the version string retro_get_system_info answers is a compile definition DERIVED from
#     core/include/ivs/ivs.h's own macros through project() (W10's chain), never a hand-typed literal.
# The palette is reached by compiling runner/frame_export.c IN rather than copying it (one palette in the
# tree, never in core/), and the one PCM converter is linked as ivs_refpcm (never a second one).
# NO INSTALL RULE for this target or its metadata artifact, and none may be added: the absence IS the
# non-membership (I16). The metadata is copied only into the preset's build tree for a frontend pair.
set(IVS_LIBRETRO_SYMBOLS_FILE "${PROJECT_SOURCE_DIR}/data/expected/libretro-symbols.ids")
# The reader cannot see a comment: every comment line begins with '#' and so cannot match this regex.
file(STRINGS "${IVS_LIBRETRO_SYMBOLS_FILE}" IVS_LIBRETRO_SYMBOLS REGEX "^[A-Za-z_][A-Za-z0-9_]*$")

add_library(ivs_retro_libretro MODULE libretro/ivs_libretro.c $<TARGET_OBJECTS:ivs_host_frame_export>)
target_include_directories(ivs_retro_libretro PRIVATE
  "${CMAKE_CURRENT_SOURCE_DIR}" "${CMAKE_CURRENT_SOURCE_DIR}/libretro" "${CMAKE_CURRENT_BINARY_DIR}"
  "${PROJECT_SOURCE_DIR}/runner" "${PROJECT_SOURCE_DIR}/core/include")
target_compile_definitions(ivs_retro_libretro PRIVATE
  "IVS_API=${ivs_host_api}"
  "IVS_RETRO_BUILD_VERSION=\"${PROJECT_VERSION}\"")
target_link_libraries(ivs_retro_libretro PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san)
set_target_properties(ivs_retro_libretro PROPERTIES OUTPUT_NAME ivs_retro_libretro PREFIX "")
if(APPLE)
  set_target_properties(ivs_retro_libretro PROPERTIES SUFFIX ".dylib")
else()
  set_target_properties(ivs_retro_libretro PROPERTIES SUFFIX ".so")
endif()

# The frontend metadata stays beside its module in this preset's build tree. Only the .info.in template is tracked.
configure_file("${CMAKE_CURRENT_SOURCE_DIR}/libretro/ivs_retro_libretro.info.in"
  "${CMAKE_CURRENT_BINARY_DIR}/ivs_retro_libretro.info" COPYONLY)

# Project-owned demo bytes are generated once into the build tree from the two manifested inputs. Both the artifact
# and source-included adapter tests compile these exact bytes; no runtime image read or committed binary is involved.
set(IVS_LIBRETRO_DEMO_IMAGES_INC "${CMAKE_CURRENT_BINARY_DIR}/ivs_libretro_demo_images.inc")
add_custom_command(
  OUTPUT "${IVS_LIBRETRO_DEMO_IMAGES_INC}"
  COMMAND "$<TARGET_FILE:ivs_pack>" --c-include "${IVS_LIBRETRO_DEMO_IMAGES_INC}"
          "boot_stub_2=${IVS_BOOT_STUB_2_EXEC}" "lamp_tone=${IVS_LAMP_TONE_IVSC}"
  DEPENDS ivs_pack ivs_images "${IVS_BOOT_STUB_2_EXEC}" "${IVS_LAMP_TONE_IVSC}"
  COMMENT "Generating the build-only libretro demo image include"
  VERBATIM)
add_custom_target(ivs_libretro_demo_images DEPENDS "${IVS_LIBRETRO_DEMO_IMAGES_INC}")
add_dependencies(ivs_retro_libretro ivs_libretro_demo_images)

# The export list, one contract file read by the linker here and by tools/check/host-symbols.sh there, in
# both directions. Apple's ld adds the leading underscore itself, so the generated list carries it and
# the check's norm() recipe strips it again; GNU's version script names the symbol as written.
if(APPLE)
  set(ivs_libretro_exports "")
  foreach(sym IN LISTS IVS_LIBRETRO_SYMBOLS)
    string(APPEND ivs_libretro_exports "_${sym}\n")
  endforeach()
  file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/libretro-exports.txt" CONTENT "${ivs_libretro_exports}")
  target_link_options(ivs_retro_libretro PRIVATE
    "LINKER:-exported_symbols_list,${CMAKE_CURRENT_BINARY_DIR}/libretro-exports.txt")
elseif(NOT MSVC)
  set(ivs_libretro_exports "{ global:\n")
  foreach(sym IN LISTS IVS_LIBRETRO_SYMBOLS)
    string(APPEND ivs_libretro_exports "  ${sym};\n")
  endforeach()
  string(APPEND ivs_libretro_exports "  local: *;\n};\n")
  file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/libretro-exports.map" CONTENT "${ivs_libretro_exports}")
  target_link_options(ivs_retro_libretro PRIVATE
    "LINKER:--version-script,${CMAKE_CURRENT_BINARY_DIR}/libretro-exports.map")
endif()

# ---------------------------------------------------------------------------------------------------
# The controller-bit binding table, GENERATED from data/expected/libretro-input.ids (plan 31-01, FE-01,
# I17, T-31-07). The table the artifact uses and the table the case checks are then the SAME BYTES: a
# hand-edited row is a build change and not a silent divergence between the pin and the artifact.
# Every row is transcribed TEXTUALLY, so no number is copied a second time: the bit is the core's own
# IVS_CTRL_* constant, a joypad button is IVS_RETRO_DEVICE_ID_JOYPAD_<suffix> of the header's own name, and
# an analog direction becomes the sign pair plus one of the four ratio classes the adapter tests. A row
# declared `unmapped: <reason>` generates NO binding and says so in a comment: the table stays total (the
# check proves it) while the artifact simply has nothing to read for that bit.
set(IVS_LIBRETRO_INPUT_FILE "${PROJECT_SOURCE_DIR}/data/expected/libretro-input.ids")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${IVS_LIBRETRO_INPUT_FILE}")
file(STRINGS "${IVS_LIBRETRO_INPUT_FILE}" IVS_LIBRETRO_INPUT_ROWS)
# The descriptor-label pin (plan 101-01, CTL-02): one row per mapped control, the label the generated
# array's `description` carries. A label edit re-configures the generated include rather than leaving it
# stale; a mapped control with no row is a configure error, so the pin cannot silently lose a label.
set(IVS_LIBRETRO_LABELS_FILE "${PROJECT_SOURCE_DIR}/data/expected/libretro-labels.ids")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${IVS_LIBRETRO_LABELS_FILE}")
file(STRINGS "${IVS_LIBRETRO_LABELS_FILE}" IVS_LIBRETRO_LABELS_ROWS)
set(ivs_libretro_bindings
  "/* GENERATED from data/expected/libretro-input.ids by host/CMakeLists.txt. Do not edit this file:\n * edit the ids file and re-configure, or the pin and the artifact disagree (I17). */\n")
foreach(row IN LISTS IVS_LIBRETRO_INPUT_ROWS)
  string(STRIP "${row}" row)
  if(row STREQUAL "" OR row MATCHES "^#")
    continue()
  endif()
  separate_arguments(cols UNIX_COMMAND "${row}")
  list(LENGTH cols ncols)
  if(NOT ncols EQUAL 3)
    message(FATAL_ERROR
      "data/expected/libretro-input.ids: expected '<ivs_ctrl_name> <frontend_input_id|-> <state>', got: ${row}")
  endif()
  list(GET cols 0 ctrl)
  list(GET cols 1 src)
  list(GET cols 2 state)
  if(state MATCHES "^unmapped:")
    string(APPEND ivs_libretro_bindings "  /* ${ctrl} is declared unmapped: no binding is generated. */\n")
    continue()
  endif()
  if(NOT state STREQUAL "mapped")
    message(FATAL_ERROR
      "data/expected/libretro-input.ids: ${ctrl} has state '${state}', which is neither mapped nor unmapped:<reason>")
  endif()
  string(REPLACE ":" ";" parts "${src}")
  list(LENGTH parts nparts)
  list(GET parts 0 kind)
  if(kind STREQUAL "joypad")
    if(NOT nparts EQUAL 3)
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} has a malformed joypad token '${src}'")
    endif()
    list(GET parts 1 port)
    list(GET parts 2 button)
    # WR-04: the port is transcribed TEXTUALLY into `${port}u` and lr_sample_input silently skips a binding
    # whose port is outside IVS_INPUT_CONTROLLER_WORDS (4), so a row outside 0..3 is a configure error here as
    # well as a named refusal in tools/check/libretro-input.sh. The button is a header constant suffix, so a
    # name the header does not carry is a compile error; the shape of the token is refused here.
    if(NOT port MATCHES "^[0-3]$")
      message(FATAL_ERROR
        "data/expected/libretro-input.ids: ${ctrl} names port '${port}', which is outside 0..3 - the words the artifact reads")
    endif()
    if(NOT button MATCHES "^[A-Z][A-Z0-9]*$")
      message(FATAL_ERROR
        "data/expected/libretro-input.ids: ${ctrl} names button '${button}', which is not an IVS_RETRO_DEVICE_ID_JOYPAD_* suffix")
    endif()
    string(APPEND ivs_libretro_bindings
      "  { ${ctrl}, IVS_LIBRETRO_BIND_JOYPAD, ${port}u, 0u, IVS_RETRO_DEVICE_ID_JOYPAD_${button}, 0, 0, 0 },\n")
  elseif(kind STREQUAL "analog")
    if(NOT nparts EQUAL 6)
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} has a malformed analog token '${src}'")
    endif()
    list(GET parts 1 port)
    list(GET parts 2 axis)
    list(GET parts 3 sx)
    list(GET parts 4 sy)
    list(GET parts 5 cls)
    # WR-04, mirrored from tools/check/libretro-input.sh: a port the artifact cannot read and a sign pair no
    # class test can reach are configure errors, so a hand edit fails the build instead of generating a dead row.
    if(NOT port MATCHES "^[0-3]$")
      message(FATAL_ERROR
        "data/expected/libretro-input.ids: ${ctrl} names port '${port}', which is outside 0..3 - the words the artifact reads")
    endif()
    if("${sx}" STREQUAL "0" AND "${sy}" STREQUAL "0")
      message(FATAL_ERROR
        "data/expected/libretro-input.ids: ${ctrl} has both analog signs 0, so no class test can reach it")
    endif()
    if(axis STREQUAL "left")
      set(axis_c "IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT")
    else()
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} names axis '${axis}', which is not one of the analog selectors")
    endif()
    if("${sx}" STREQUAL "+")
      set(sx_c "1")
    elseif("${sx}" STREQUAL "-")
      set(sx_c "-1")
    elseif("${sx}" STREQUAL "0")
      set(sx_c "0")
    else()
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} has horizontal sign '${sx}', which is not +, - or 0")
    endif()
    if("${sy}" STREQUAL "+")
      set(sy_c "1")
    elseif("${sy}" STREQUAL "-")
      set(sy_c "-1")
    elseif("${sy}" STREQUAL "0")
      set(sy_c "0")
    else()
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} has vertical sign '${sy}', which is not +, - or 0")
    endif()
    if(cls STREQUAL "axis")
      set(cls_c "IVS_LIBRETRO_DISC_AXIS")
    elseif(cls STREQUAL "shallow")
      set(cls_c "IVS_LIBRETRO_DISC_SHALLOW")
    elseif(cls STREQUAL "diag")
      set(cls_c "IVS_LIBRETRO_DISC_DIAG")
    elseif(cls STREQUAL "steep")
      set(cls_c "IVS_LIBRETRO_DISC_STEEP")
    else()
      message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} has class '${cls}', which is not one of the four ratio classes")
    endif()
    string(APPEND ivs_libretro_bindings
      "  { ${ctrl}, IVS_LIBRETRO_BIND_ANALOG, ${port}u, ${axis_c}, 0, ${sx_c}, ${sy_c}, ${cls_c} },\n")
  else()
    message(FATAL_ERROR "data/expected/libretro-input.ids: ${ctrl} names binding kind '${kind}', which is not joypad or analog")
  endif()
endforeach()
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/ivs_libretro_bindings.inc" CONTENT "${ivs_libretro_bindings}")

# ---------------------------------------------------------------------------------------------------
# The input DESCRIPTORS this module answers SET_INPUT_DESCRIPTORS with, GENERATED from the `mapped` rows of
# data/expected/libretro-input.ids (plan 65-03, DESC-03). One descriptor per mapped row, answered before init
# from a STATIC array, so the array the artifact answers with and the table the checker reads are the same
# bytes. A descriptor's label is the row's label in data/expected/libretro-labels.ids (plan 101-01, CTL-02),
# looked up by control name; a mapped control with no label row is a configure error, and the same pin supplies
# tools/check/libretro-descriptors.sh and tools/check/libretro-options.sh, so the artifact and the checkers
# read ONE table. A joypad row names its button constant; an analog row names the LEFT axis pair's X axis (the
# pair's first axis), so one descriptor stands for the whole direction. `unmapped:` rows generate no
# descriptor, and the array is NULL-terminated.
set(ivs_label_lookup "")
foreach(row IN LISTS IVS_LIBRETRO_LABELS_ROWS)
  string(STRIP "${row}" row)
  if(row STREQUAL "" OR row MATCHES "^#")
    continue()
  endif()
  separate_arguments(cols UNIX_COMMAND "${row}")
  list(LENGTH cols ncols)
  if(NOT ncols EQUAL 3)
    message(FATAL_ERROR
      "data/expected/libretro-labels.ids: expected '<IVS_CTRL_name> <label-token> <class>', got: ${row}")
  endif()
  list(GET cols 0 ctrl)
  list(GET cols 1 token)
  string(REPLACE "_" " " label "${token}")
  set("ivs_label_${ctrl}" "${label}")
  string(APPEND ivs_label_lookup "${ctrl}")
endforeach()
if(ivs_label_lookup STREQUAL "")
  message(FATAL_ERROR "data/expected/libretro-labels.ids: no data row")
endif()
set(ivs_libretro_descriptors
  "/* GENERATED from data/expected/libretro-input.ids and data/expected/libretro-labels.ids by host/CMakeLists.txt.\n * Do not edit this file: edit the ids files and re-configure, or the pin and the artifact disagree (I17).\n * A descriptor's label is the control's row in data/expected/libretro-labels.ids; an analog row names the\n * left axis pair's first axis. The array is NULL-terminated. */\n")
foreach(row IN LISTS IVS_LIBRETRO_INPUT_ROWS)
  string(STRIP "${row}" row)
  if(row STREQUAL "" OR row MATCHES "^#")
    continue()
  endif()
  separate_arguments(cols UNIX_COMMAND "${row}")
  list(GET cols 0 ctrl)
  list(GET cols 1 src)
  list(GET cols 2 state)
  if(state MATCHES "^unmapped:")
    string(APPEND ivs_libretro_descriptors "  /* ${ctrl} is declared unmapped: no descriptor is generated. */\n")
    continue()
  endif()
  if(NOT DEFINED ivs_label_${ctrl})
    message(FATAL_ERROR "data/expected/libretro-labels.ids: no label row for ${ctrl}")
  endif()
  set(label "${ivs_label_${ctrl}}")
  string(REPLACE ":" ";" parts "${src}")
  list(GET parts 0 kind)
  if(kind STREQUAL "joypad")
    list(GET parts 1 port)
    list(GET parts 2 button)
    string(APPEND ivs_libretro_descriptors
      "  { ${port}u, IVS_RETRO_DEVICE_JOYPAD, 0u, IVS_RETRO_DEVICE_ID_JOYPAD_${button}, \"${label}\" },\n")
  elseif(kind STREQUAL "analog")
    list(GET parts 1 port)
    string(APPEND ivs_libretro_descriptors
      "  { ${port}u, IVS_RETRO_DEVICE_ANALOG, IVS_RETRO_DEVICE_INDEX_ANALOG_LEFT, IVS_RETRO_DEVICE_ID_ANALOG_X, \"${label}\" },\n")
  endif()
endforeach()
string(APPEND ivs_libretro_descriptors "  { 0u, 0u, 0u, 0u, NULL },\n")
file(GENERATE OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/ivs_libretro_descriptors.inc" CONTENT "${ivs_libretro_descriptors}")
