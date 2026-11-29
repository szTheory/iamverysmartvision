# SPDX-License-Identifier: MIT
# Variant-profile scratch root (TOOL-11, plan 27-01, W20): copies the base profile and data/expected into
# a build-tree scratch root, writes one variant profile per manifest line (the id rewritten to
# <base>-variant-<field> and exactly one fields.<field>.value set to the prediction's own
# `variant_value`), then runs the four table generators ONCE each over the whole root and prints one
# value line. It proves nothing by itself: what it makes reachable is a probe whose compiled tables hold
# a mutation, so a wrong include order or a dropped mutation is a refusal by name rather than a silent
# read of the base table. A variant profile never enters data/profiles/ (I12/W20.1/R10): every write is
# under OUT, which this script VALIDATES as a scratch root and then removes before it writes it, so a
# second run cannot inherit a stale table and a mistyped -DOUT cannot delete the tree (27-REVIEW M-3).
#
# Two refusals come before anything is removed or opened, because a build script that destroys or hangs
# on a mistyped argument is a worse failure than one that stops: OUT is refused by name when it is `/`,
# the tree itself, an ancestor of the tree, or inside `data/profiles/`; and the base profile and every
# prediction are STAT-ED before they are opened (W21, 27-REVIEW M-2 -- `EXISTS` is true for a FIFO and
# `file(READ)` blocks on one, measured). Both are exercised on every gate run by the profile step's
# `-- profile-variant-generator` limb, since the gate itself never generates a variant (C6/D-75).
#
# The four generators glob ${ROOT}/data/profiles/*.json and list(SORT) the result, so a profile's index
# is its 0-based position in the sorted relative-path list (the same order in all four tables), and N
# variants in one root cost one generator run each, not four per variant. The ctrl generator reads
# data/expected/input-bits.ids through ROOT, so data/expected comes along. The memmap generator caps a
# root at 18 profiles (14 regions x 18 = 252, cmake/IvsMemmapTable.cmake:555-557), so this script
# refuses a manifest of more than 17 fields by name instead of letting that generator die on
# "more than 253 regions".
#
# Usage: cmake -DROOT=<repo> -DFIELDS=<manifest> -DOUT=<scratch root> -DBASE=<profile id> -P cmake/IvsProfileVariant.cmake
# Manifest grammar: one `<field> <variant-id> [run|not-run]` line per variant; `#` lines and blank
# lines are ignored. The variant id is `<base>-variant-<field>` with every character of the field id
# that is not in [a-z0-9] written as '-', because cmake/IvsMemmapTable.cmake:241 accepts a profile id
# only as ^[a-z0-9][a-z0-9-]*$ of at most 63 characters (dots and underscores are refused). A manifest
# line whose variant id is not that derived form is refused by name.
#
# The 63-character cap is a format constraint (docs/formats/ivsn-v1.md:52), and `<base>-variant-<field>`
# overruns it for four of Phase 27's 29 field ids, so the derived slug is TRUNCATED to the room the
# base id leaves (`63 - length("<base>-variant-")`). The rule is deterministic and applies to the whole
# manifest, two lines deriving one id are refused by name, and the value line's `truncated=<n>` prints
# how many ids it shortened -- a shortened id is visible, never implied. The field id travels in column
# 1, so nothing joins on the id's spelling.
#
# The THIRD column is a DECLARED STATE, not a value: `run` or `not-run` (plan 27-02, D-75). It decides
# whether the GATE runs the probe, never what this generator writes, so it is validated and then
# IGNORED here -- one grammar read by both the build and the step, rather than two. Two tokens stay
# legal, so a census manifest needs no column; a third token that is anything else is refused by name.
# Build output only: nothing is written under ROOT, and OUT is validated and then removed first.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT FIELDS OUT BASE)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "IvsProfileVariant: missing -D${required}")
  endif()
endforeach()

# W21: a reader stats before it opens, and refuses a non-regular file BY NAME. The step
# (tools/check/steps/profile.sh) and the probe (tests/profile/profile_variant_probe.c) both do this;
# this script opened the base profile and every prediction after an `EXISTS` test only, and `EXISTS` is
# true for a FIFO -- `file(READ)` then opens an ifstream, which blocks with no writer, so a hand
# invocation with a FIFO at either path hung instead of refusing (27-REVIEW M-2, the exact failure
# W21's stand-in describes: `timeout 15` returning 124 with no output). CMake has no `IS_REGULAR`, so
# the reliable probe is `file(SIZE)`: it STATS (a FIFO and a directory both measure 0) and a
# zero-length profile or prediction cannot be a JSON document either. The refusal is named, and the
# in-step limb `-- profile-variant-generator` runs this function on a FIFO on every gate run.
function(pv_require_regular path what)
  if(NOT EXISTS "${path}")
    message(FATAL_ERROR "IvsProfileVariant: ${path}: ${what} is missing")
  endif()
  if(IS_DIRECTORY "${path}")
    message(FATAL_ERROR "IvsProfileVariant: ${path}: ${what} is a directory")
  endif()
  file(SIZE "${path}" pv_sz)
  if(pv_sz EQUAL 0)
    message(FATAL_ERROR "IvsProfileVariant: ${path}: ${what} is empty or not a regular file")
  endif()
endfunction()

# M-3/R10: the scratch root is VALIDATED BEFORE it is removed. This script is the only writer of a
# variant profile and its own rule is that a variant never enters data/profiles/ (I12/W20.1/R10); it
# used to `file(REMOVE_RECURSE "${OUT}")` first and validate nothing, so `-DOUT=<repo>/data/profiles`,
# `-DOUT=<repo>` or `-DOUT=/` deleted the target tree, and the guardrail that should have caught it was
# a printed `git diff` AFTERWARDS. The two in-tree callers pass `${CMAKE_BINARY_DIR}/...`, so this was
# reachable from every hand invocation -- and the census is a hand invocation. Refused by name: OUT is
# never `/`, never the tree itself, never an ANCESTOR of the tree (which would take data/profiles/ with
# it), and never inside data/profiles/.
get_filename_component(pv_out_abs "${OUT}" ABSOLUTE)
get_filename_component(pv_root_abs "${ROOT}" ABSOLUTE)
set(pv_out_bad 0)
if(pv_out_abs STREQUAL "/")
  set(pv_out_bad 1)
elseif(pv_out_abs STREQUAL "${pv_root_abs}")
  set(pv_out_bad 1)
else()
  string(FIND "${pv_out_abs}" "/data/profiles" pv_dp)
  if(pv_dp GREATER -1)
    string(LENGTH "/data/profiles" pv_dplen)
    math(EXPR pv_dpafter "${pv_dp} + ${pv_dplen}")
    string(LENGTH "${pv_out_abs}" pv_outlen)
    if(pv_dpafter EQUAL pv_outlen)
      set(pv_out_bad 1)
    else()
      string(SUBSTRING "${pv_out_abs}" ${pv_dpafter} 1 pv_dpnext)
      if(pv_dpnext STREQUAL "/")
        set(pv_out_bad 1)
      endif()
    endif()
  endif()
  string(FIND "${pv_root_abs}" "${pv_out_abs}/" pv_root_in_out)
  if(pv_root_in_out EQUAL 0)
    set(pv_out_bad 1)
  endif()
endif()
if(pv_out_bad)
  message(FATAL_ERROR "IvsProfileVariant: OUT=${OUT} is not a scratch root (a variant profile never enters data/profiles/, and OUT is never the tree, an ancestor of it, or /)")
endif()

if(NOT EXISTS "${FIELDS}")
  message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: manifest file is missing")
endif()
file(SIZE "${FIELDS}" pv_manifest_bytes)
if(pv_manifest_bytes EQUAL 0)
  message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: manifest file is empty")
endif()

file(STRINGS "${FIELDS}" pv_manifest_lines)
set(pv_entries "")
foreach(pv_line IN LISTS pv_manifest_lines)
  string(STRIP "${pv_line}" pv_line)
  if(pv_line STREQUAL "" OR pv_line MATCHES "^#")
    continue()
  endif()
  list(APPEND pv_entries "${pv_line}")
endforeach()
list(LENGTH pv_entries pv_count)
if(pv_count EQUAL 0)
  message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: no '<field> <variant-id> [run|not-run]' line")
endif()
if(pv_count GREATER 17)
  message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: ${pv_count} fields; the memmap generator caps a root at 18 profiles (14 regions x 18 = 252), so a manifest may name at most 17")
endif()

set(pv_base_profile "${ROOT}/data/profiles/${BASE}.json")
pv_require_regular("${pv_base_profile}" "base profile")
if(NOT IS_DIRECTORY "${ROOT}/data/expected")
  message(FATAL_ERROR "IvsProfileVariant: ${ROOT}/data/expected: directory is missing (the ctrl generator reads input-bits.ids through ROOT)")
endif()
file(READ "${pv_base_profile}" pv_base_doc)

# Counters for the two properties the value line prints: how many ids the 63-character cap shortened,
# and which ids this manifest derives (so a truncation collision is refused by name).
set(pv_truncated 0)
set(pv_seen_vids "")

file(REMOVE_RECURSE "${OUT}")
file(MAKE_DIRECTORY "${OUT}/data/profiles" "${OUT}/gen")
file(COPY "${ROOT}/data/expected" DESTINATION "${OUT}/data")
file(COPY "${pv_base_profile}" DESTINATION "${OUT}/data/profiles")

foreach(pv_entry IN LISTS pv_entries)
  separate_arguments(pv_tokens UNIX_COMMAND "${pv_entry}")
  list(LENGTH pv_tokens pv_ntok)
  if(pv_ntok LESS 2 OR pv_ntok GREATER 3)
    message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: '${pv_entry}' is not '<field> <variant-id> [run|not-run]'")
  endif()
  list(GET pv_tokens 0 pv_field)
  list(GET pv_tokens 1 pv_vid)
  # The declared state: validated, then ignored for generation (it decides whether the gate runs the
  # probe, never what this script writes). A blank or unknown third column is a refusal by name, and
  # the refusal names the token -- a blank is a refusal, never agreement (W23).
  if(pv_ntok EQUAL 3)
    list(GET pv_tokens 2 pv_state)
    if(NOT pv_state STREQUAL "run" AND NOT pv_state STREQUAL "not-run")
      message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: '${pv_entry}' third column '${pv_state}' is not run|not-run")
    endif()
  endif()
  string(REGEX REPLACE "[^a-z0-9]" "-" pv_field_slug "${pv_field}")
  # The 63-character cap is a FORMAT constraint, not a preference: docs/formats/ivsn-v1.md:52 gives the
  # IVSN profile-id cell 64 bytes with "at most 63 bytes before the first NUL", and
  # cmake/IvsMemmapTable.cmake:241 refuses a longer id. `<BASE>-variant-<slug>` overruns it for four of
  # Phase 27's 29 field ids (measured at plan 27-03: 70, 66, 65 and 64 characters), so the SLUG is
  # truncated to the room the base id leaves -- a deterministic rule, not a per-field choice. The
  # truncation is printed (`truncated=<n>`) so a shortened id is visible at build time and never
  # implied (I14); the field id travels in column 1, so nothing joins on the id's spelling; and two
  # manifest lines that derive ONE id are refused by name below, because truncation could in principle
  # collide.
  set(pv_vid_prefix "${BASE}-variant-")
  string(LENGTH "${pv_vid_prefix}" pv_prefix_len)
  set(pv_want_vid "${pv_vid_prefix}${pv_field_slug}")
  string(LENGTH "${pv_want_vid}" pv_vid_len)
  if(pv_vid_len GREATER 63)
    math(EXPR pv_slug_cap "63 - ${pv_prefix_len}")
    if(pv_slug_cap LESS 1)
      message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: the base id '${BASE}' is ${pv_prefix_len} characters of prefix, so it leaves no room for a slug inside a 63-character profile id")
    endif()
    string(SUBSTRING "${pv_field_slug}" 0 ${pv_slug_cap} pv_field_slug)
    set(pv_want_vid "${pv_vid_prefix}${pv_field_slug}")
    math(EXPR pv_truncated "${pv_truncated} + 1")
  endif()
  if(NOT pv_vid STREQUAL pv_want_vid)
    message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: variant id '${pv_vid}' for field '${pv_field}' is not '${pv_want_vid}'")
  endif()
  if(NOT pv_want_vid MATCHES "^[a-z0-9][a-z0-9-]*$")
    message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: variant id '${pv_want_vid}' for field '${pv_field}' is not [a-z0-9-]")
  endif()
  # 27-REVIEW L-2: the post-truncation length refusal that stood here could never fire -- the slug has
  # just been cut to `63 - prefix_len`, so the id is at most 63 by construction. The PRE-truncation
  # check above is the one that does the work, and the regex check bounds the characters; a third
  # refusal that cannot fire is a refusal that proves nothing (lesson 20), so it is deleted.
  # A truncated id could collide with another field's id; the generator would also refuse a duplicate
  # profile id, but that refusal arrives after every variant has been written and names the profile
  # rather than the two fields, so the manifest is refused here by name first.
  if(pv_want_vid IN_LIST pv_seen_vids)
    message(FATAL_ERROR "IvsProfileVariant: ${FIELDS}: field '${pv_field}' derives variant id '${pv_want_vid}', which an earlier line already derives (a truncated slug can collide)")
  endif()
  list(APPEND pv_seen_vids "${pv_want_vid}")

  set(pv_prediction "${ROOT}/data/profiles/predictions/${pv_field}.json")
  pv_require_regular("${pv_prediction}" "prediction file for field '${pv_field}'")
  file(READ "${pv_prediction}" pv_pred_doc)
  string(JSON pv_vtype ERROR_VARIABLE pv_vtype_err TYPE "${pv_pred_doc}" variant_value)
  if(NOT "${pv_vtype_err}" STREQUAL "NOTFOUND")
    message(FATAL_ERROR "IvsProfileVariant: ${pv_prediction}: variant_value is missing")
  endif()
  string(JSON pv_vvalue ERROR_VARIABLE pv_vvalue_err GET "${pv_pred_doc}" variant_value)
  if(NOT "${pv_vvalue_err}" STREQUAL "NOTFOUND")
    message(FATAL_ERROR "IvsProfileVariant: ${pv_prediction}: variant_value cannot be read")
  endif()

  if(pv_vtype STREQUAL "OBJECT")
    # An object-valued variant_value is a MERGE into the shipped object, not a replacement: a
    # replacement drops the siblings (memmap.cart_span's hi, memmap.device.*'s bits/rmask/store,
    # psg.noise.lfsr's width/galois_mask/out_bit/invert, psg.mixer.port_dir_bits's A/B,
    # stic.power_on's registers/mode, video.border_ext_strip's rows) and the generator fails closed.
    string(JSON pv_shipped_type ERROR_VARIABLE pv_shipped_err TYPE "${pv_base_doc}" fields "${pv_field}" value)
    if(NOT "${pv_shipped_err}" STREQUAL "NOTFOUND")
      message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: the base profile has no fields.${pv_field}.value")
    endif()
    if(NOT pv_shipped_type STREQUAL "OBJECT")
      message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: variant_value is an object but the shipped value is a '${pv_shipped_type}'")
    endif()
    string(JSON pv_shipped GET "${pv_base_doc}" fields "${pv_field}" value)
    string(JSON pv_nkeys ERROR_VARIABLE pv_nkeys_err LENGTH "${pv_vvalue}")
    if(NOT "${pv_nkeys_err}" STREQUAL "NOTFOUND")
      message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: variant_value object has no readable members")
    endif()
    math(EXPR pv_last_key "${pv_nkeys} - 1")
    set(pv_merged "${pv_shipped}")
    foreach(pv_ki RANGE 0 ${pv_last_key})
      string(JSON pv_key MEMBER "${pv_vvalue}" ${pv_ki})
      # `string(JSON ... SET)` parses its value argument as JSON, so a STRING value must be handed
      # over with its quotes: `$4100` is a parse error and `"$4100"` is the string. The 29 frozen
      # predictions hold 12 string-valued members (`memmap.cart_span`'s `lo`, the four device `fill`s,
      # `psg.noise.lfsr`'s `seed`, and `memmap.undriven_read`'s scalar value), so an unquoted SET is a
      # hard failure on the first root, not a corner case. A value carrying a quote or a backslash
      # cannot be quoted safely here, so it is refused by name instead of written half-escaped.
      string(JSON pv_key_type ERROR_VARIABLE pv_key_type_err TYPE "${pv_vvalue}" "${pv_key}")
      if(NOT "${pv_key_type_err}" STREQUAL "NOTFOUND")
        message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: variant_value.${pv_key} has no readable type")
      endif()
      string(JSON pv_key_value GET "${pv_vvalue}" "${pv_key}")
      if(pv_key_type STREQUAL "STRING")
        if(pv_key_value MATCHES "\"" OR pv_key_value MATCHES "\\\\")
          message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: variant_value.${pv_key} carries a quote or a backslash, which this merge cannot quote safely")
        endif()
        string(JSON pv_merged SET "${pv_merged}" "${pv_key}" "\"${pv_key_value}\"")
      else()
        string(JSON pv_merged SET "${pv_merged}" "${pv_key}" "${pv_key_value}")
      endif()
    endforeach()
    set(pv_new_value "${pv_merged}")
  else()
    # The same rule on the scalar path: a STRING `variant_value` (`memmap.undriven_read`'s `$0000`)
    # is a parse error unquoted, and an integer is written as the JSON number it is.
    if(pv_vtype STREQUAL "STRING")
      if(pv_vvalue MATCHES "\"" OR pv_vvalue MATCHES "\\\\")
        message(FATAL_ERROR "IvsProfileVariant: ${pv_field}: variant_value carries a quote or a backslash, which this write cannot quote safely")
      endif()
      set(pv_new_value "\"${pv_vvalue}\"")
    else()
      set(pv_new_value "${pv_vvalue}")
    endif()
  endif()

  string(JSON pv_doc SET "${pv_base_doc}" id "\"${pv_vid}\"")
  string(JSON pv_doc SET "${pv_doc}" fields "${pv_field}" value "${pv_new_value}")
  file(WRITE "${OUT}/data/profiles/${pv_vid}.json" "${pv_doc}")
endforeach()

# One run per generator over the whole root, never one per variant (each generator globs the root).
set(pv_generator_pairs
  "IvsMemmapTable:ivs_profiles.inc"
  "IvsPsgTable:ivs_psg_params.inc"
  "IvsCtrlTable:ivs_ctrl_lines.inc"
  "IvsSticTable:ivs_stic_params.inc")
foreach(pv_pair IN LISTS pv_generator_pairs)
  string(REPLACE ":" ";" pv_pair_parts "${pv_pair}")
  list(GET pv_pair_parts 0 pv_generator)
  list(GET pv_pair_parts 1 pv_include)
  execute_process(
    COMMAND "${CMAKE_COMMAND}" "-DROOT=${OUT}" "-DOUT=${OUT}/gen/${pv_include}"
            -P "${CMAKE_CURRENT_LIST_DIR}/${pv_generator}.cmake"
    RESULT_VARIABLE pv_rc ERROR_VARIABLE pv_err OUTPUT_QUIET)
  if(NOT pv_rc EQUAL 0)
    message(FATAL_ERROR "IvsProfileVariant: ${pv_generator} failed on the scratch root ${OUT} (manifest ${FIELDS}, base ${BASE}): ${pv_err}")
  endif()
endforeach()

# `truncated=` is appended to the one value line rather than printed on a second one: it says how many
# variant ids the 63-character profile-id cap shortened, so a shortened id is visible at build time
# (I14) and the line stays a single machine-readable record.
message(STATUS "variants=${pv_count} root=${OUT} truncated=${pv_truncated}")
