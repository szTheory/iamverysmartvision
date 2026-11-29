# SPDX-License-Identifier: MIT
# The variant-profile canary target (TOOL-11, plan 27-01, W20/W20.1/W20.2): a dev-only executable that
# compiles its OWN copies of the four consumer TUs against the canary scratch root's generated directory
# (that directory FIRST on the include path, the base generated directory last), links every other core
# TU from the plain copies tests/faults.cmake already builds (never ivs_core: it is a static archive of
# the base objects, so a consumer copy beside it is `multiple definition` or a silent base read), and
# drives ivs_machine_create on the variant id.
#
# Included from tests/CMakeLists.txt inside the existing `if(IVS_FAULT_CONTROLS)` block, which only the
# dev preset sets: the release preset never configures or builds this target. It is also not registered
# with ctest (it is a probe, not a suite).
#
# EXCLUDE_FROM_ALL on the WHOLE CHAIN, and the reason is measured (D-75). The canary costs 4.12 hosted
# cpu-s end to end -- the four generator runs PLUS the five compiles and the link -- against the 1.94 of
# room the 5.6 cpu-s milestone ceiling leaves. Excluding only the executable would leave the four
# generators inside `cmake --build --preset dev` and pay most of that anyway, so every target in the
# chain is excluded: the four consumer object libraries and the executable by the EXCLUDE_FROM_ALL
# keyword, and the generator target by NOT being in ALL (which is a custom target's default and its
# only way to be excluded -- `add_custom_target` has no EXCLUDE_FROM_ALL keyword; measured: writing one
# there registers a COMMAND named EXCLUDE_FROM_ALL that fails when the target is built).
#
# What that buys: `cmake --build --preset dev` builds none of it and generates no canary root, so the
# default dev build pays 0.00 for the canary. The ONE on-demand command that still builds all of it is
#
#   cmake --build --preset dev --target ivs_pv_probe_canary
#
# which this plan's verifies and plan 27-03's census use. The gate never pays the 4.12: it reads the
# canary's DECLARED state from data/expected/profile-variant-canary.ids, which is committed `not-run`.
#
# One custom command runs cmake/IvsProfileVariant.cmake once for the canary root; the four generated
# includes are sources of the object targets, so the generators run before the first compile.

set(ivs_pv_canary_root "${CMAKE_BINARY_DIR}/profile-variant/canary")
set(ivs_pv_canary_manifest "${PROJECT_SOURCE_DIR}/data/expected/profile-variant-canary.ids")
set(ivs_pv_base_id "intv-2609-ntsc-family-p1")
set(ivs_pv_script "${PROJECT_SOURCE_DIR}/cmake/IvsProfileVariant.cmake")

set(ivs_pv_gen_files
  "${ivs_pv_canary_root}/gen/ivs_profiles.inc"
  "${ivs_pv_canary_root}/gen/ivs_psg_params.inc"
  "${ivs_pv_canary_root}/gen/ivs_ctrl_lines.inc"
  "${ivs_pv_canary_root}/gen/ivs_stic_params.inc")

file(GLOB ivs_pv_predictions CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/data/profiles/predictions/*.json")
list(SORT ivs_pv_predictions)

add_custom_command(
  OUTPUT ${ivs_pv_gen_files}
  COMMAND "${CMAKE_COMMAND}"
          "-DROOT=${PROJECT_SOURCE_DIR}"
          "-DFIELDS=${ivs_pv_canary_manifest}"
          "-DOUT=${ivs_pv_canary_root}"
          "-DBASE=${ivs_pv_base_id}"
          -P "${ivs_pv_script}"
  DEPENDS "${ivs_pv_script}" "${ivs_pv_canary_manifest}"
          "${PROJECT_SOURCE_DIR}/data/profiles/${ivs_pv_base_id}.json"
          ${ivs_pv_predictions}
  COMMENT "Generating the variant-profile canary tables (one variant, four tables)"
  VERBATIM)
# Not in ALL (a custom target's default), so the default dev build does not run the four generators.
# See the header for why this is the only exclusion form available here.
add_custom_target(ivs_pv_canary_gen DEPENDS ${ivs_pv_gen_files})

# The four generated includes are consumed by exactly one core TU each; rebuilding fewer leaves a table
# NULL and the probe would read a base row while claiming a variant.
set(ivs_pv_consumers
  core/src/memmap/memsys.c
  core/src/machine/machine_input.c
  core/src/psg/psg_regs.c
  core/src/stic/stic_params.c)

set(ivs_pv_consumer_objs "")
foreach(ivs_pv_src IN LISTS ivs_pv_consumers)
  get_filename_component(ivs_pv_stem "${ivs_pv_src}" NAME_WE)
  set(ivs_pv_obj "ivs_pv_obj_${ivs_pv_stem}")
  add_library(${ivs_pv_obj} OBJECT EXCLUDE_FROM_ALL
    "${PROJECT_SOURCE_DIR}/${ivs_pv_src}" ${ivs_pv_gen_files})
  target_include_directories(${ivs_pv_obj} PRIVATE
    "${ivs_pv_canary_root}/gen"
    "${PROJECT_SOURCE_DIR}/core/include"
    "${PROJECT_SOURCE_DIR}/core/src"
    "${ivs_fault_core_gen_dir}")
  add_dependencies(${ivs_pv_obj} ivs_pv_canary_gen ${ivs_fault_core_gen_target})
  target_link_libraries(${ivs_pv_obj} PRIVATE ivs_warnings)
  set_target_properties(${ivs_pv_obj} PROPERTIES INTERPROCEDURAL_OPTIMIZATION OFF)
  ivs_fault_nodebug(${ivs_pv_obj})
  list(APPEND ivs_pv_consumer_objs "$<TARGET_OBJECTS:${ivs_pv_obj}>")
endforeach()

# Every other core TU comes from the shared plain copies, never from ivs_core.
if(NOT ivs_fault_core_rel)
  message(FATAL_ERROR "profile_variant: IVS_CORE_SOURCES is empty")
endif()
set(ivs_pv_other_objs "")
foreach(ivs_pv_rel IN LISTS ivs_fault_core_rel)
  set(ivs_pv_full "core/${ivs_pv_rel}")
  if(ivs_pv_full IN_LIST ivs_pv_consumers)
    continue()
  endif()
  get_filename_component(ivs_pv_stem "${ivs_pv_rel}" NAME_WE)
  if(NOT TARGET ivs_fault_plain_${ivs_pv_stem})
    message(FATAL_ERROR "profile_variant: no plain copy target ivs_fault_plain_${ivs_pv_stem} for ${ivs_pv_full}")
  endif()
  list(APPEND ivs_pv_other_objs "$<TARGET_OBJECTS:ivs_fault_plain_${ivs_pv_stem}>")
endforeach()

add_executable(ivs_pv_probe_canary EXCLUDE_FROM_ALL
  "${CMAKE_CURRENT_SOURCE_DIR}/profile/profile_variant_probe.c"
  ${ivs_pv_gen_files}
  ${ivs_pv_consumer_objs}
  ${ivs_pv_other_objs})
target_include_directories(ivs_pv_probe_canary PRIVATE
  "${ivs_pv_canary_root}/gen"
  "${PROJECT_SOURCE_DIR}/core/include"
  "${PROJECT_SOURCE_DIR}/core/src"
  "${ivs_fault_core_gen_dir}")
add_dependencies(ivs_pv_probe_canary ivs_pv_canary_gen ${ivs_fault_core_gen_target})
target_link_libraries(ivs_pv_probe_canary PRIVATE ivs_warnings)
set_target_properties(ivs_pv_probe_canary PROPERTIES LINKER_LANGUAGE C INTERPROCEDURAL_OPTIMIZATION OFF)
ivs_fault_nodebug(ivs_pv_probe_canary)
