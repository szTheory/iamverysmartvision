# SPDX-License-Identifier: MIT
# Tracked-file rights check (docs/RIGHTS.md, docs/fixture-manifest.md).
# Inputs (passed with -D):
#   ROOT      the tree under test (required)
#   FILELIST  file with one repo-relative path per line (required)
#   CONTENT_BINARY  file with one path per line that binscan.sh classified as binary by content
#             (required; steps/files.sh builds it)
# Rules, applied to FILELIST paths in sorted order:
#   refs/ paths                         -> files-tracked-refs
#   .env and .env.* files               -> files-env
#   binary by name (tools/check/binary-ext.txt) or by content (CONTENT_BINARY, the path list
#   printed by binscan.sh binary) and not listed as a committed output of an effective-yes manifest
#                                       -> files-unlisted-binary
#   file inside repository-root fixtures/<dir>/ that its manifest does not list
#                                       -> files-unlisted-fixture-file
#   repository-root fixtures/<dir>/ without a manifest.json -> files-fixture-without-manifest
#   a path under fixtures/, data/scenarios/, data/golden/, tools/ or tests/ whose text contains the console
#   brand word in any letter case (D-29, plan 07-06: the project name rule of AGENTS.md and
#   .planning/AUTONOMY.md made machine-checked; the scope is names of fixtures, scenarios, goldens, tools and
#   test files, and prose inside docs is not a name) -> files-trademark-name
#   a spelling a rights-ledger row refuses, inside core/src/, runner/, tools/ (minus tools/check/controls/)
#   or one of the eleven pinned operator pages, unless a "<token> <path>" pair in
#   data/expected/rights-pinned.ids suppresses it -> rights-token; a pin whose pair no longer occurs
#   -> rights-pinned-stale; a pin line that is not exactly two fields -> rights-pinned-malformed.
#   Both pin directions compare one canonical pair (two fields, one space), so a tab or a run of
#   spaces is a separator in the pin file, never a silently unpinned occurrence.
#   (RTS-02; the limb lives in rights-lib.cmake so the token list stays data and is never transcribed
#   into the source that judges it)
# Tokens also: files-filelist-empty, files-ext-list-empty, rights-token, rights-pinned-stale,
#   rights-pinned-malformed, rights-pinned-inventory-missing/-empty/-duplicate.
# Success line: "files pass tracked=<n> binaries-listed=<k> rights-pinned=<matched>/<total>".
# The rights-pinned stat is registered after the two file stats, because gate_finish() prints
# GATE_STATS in insertion order and the printed line must equal the order this header documents.
cmake_minimum_required(VERSION 3.25)

foreach(required ROOT FILELIST)
  if(NOT DEFINED ${required} OR "${${required}}" STREQUAL "")
    message(FATAL_ERROR "files.cmake is missing ${required}")
  endif()
endforeach()
include("${CMAKE_CURRENT_LIST_DIR}/lib.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/manifest-lib.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/rights-lib.cmake")

file(STRINGS "${CMAKE_CURRENT_LIST_DIR}/binary-ext.txt" BINARY_EXT REGEX "^[a-z0-9]+$")
if("${BINARY_EXT}" STREQUAL "")
  gate_fail(files-ext-list-empty "tools/check/binary-ext.txt")
endif()
if(NOT DEFINED CONTENT_BINARY OR NOT EXISTS "${CONTENT_BINARY}")
  message(FATAL_ERROR "files.cmake is missing CONTENT_BINARY")
endif()
file(READ "${CONTENT_BINARY}" cb_text)
gate_lines(cb_lines "${cb_text}")
set(content_binary "")
foreach(l IN LISTS cb_lines)
  gate_unprotect(l "${l}")
  if(NOT l STREQUAL "")
    list(APPEND content_binary "${l}")
  endif()
endforeach()

# Manifests (parse problems are reported by the manifests step, not here). An unparseable
# manifest lists nothing, so its files fail closed below.
manifest_load_all(FALSE)
get_property(nm GLOBAL PROPERTY MANIFEST_N)
set(mdirs "")
set(mfiles "")
set(binary_ok "")
if(nm GREATER 0)
  math(EXPR lastm "${nm} - 1")
  foreach(i RANGE 0 ${lastm})
    get_property(mp GLOBAL PROPERTY "MANIFEST_PATH_${i}")
    get_property(doc GLOBAL PROPERTY "MANIFEST_DOC_${i}")
    string(REGEX MATCH "^fixtures/([A-Za-z0-9._-]+)/" _m "${mp}")
    list(APPEND mdirs "${CMAKE_MATCH_1}")
    manifest_listed_files(listed "${doc}")
    set(entry "|")
    foreach(f IN LISTS listed)
      if(f MATCHES "^[A-Za-z0-9._/-]+$")
        string(APPEND entry "${f}|")
      endif()
    endforeach()
    list(APPEND mfiles "${entry}")
    # Binary-like outputs count only when the manifest is committed and effective yes.
    json_type(ct "${doc}" committed)
    if(ct STREQUAL "BOOLEAN")
      string(JSON cv GET "${doc}" committed)
      manifest_effective(eff "${doc}")
      if(cv AND eff STREQUAL "yes")
        manifest_listed_outputs(outs "${doc}")
        foreach(o IN LISTS outs)
          if(o MATCHES "^[A-Za-z0-9._/-]+$")
            list(APPEND binary_ok "${o}")
          endif()
        endforeach()
      endif()
    endif()
  endforeach()
endif()

file(READ "${FILELIST}" list_text)
gate_lines(lines "${list_text}")
set(paths "")
foreach(l IN LISTS lines)
  gate_unprotect(l "${l}")
  if(NOT l STREQUAL "")
    list(APPEND paths "${l}")
  endif()
endforeach()
list(SORT paths)
list(LENGTH paths ntracked)
if(ntracked EQUAL 0)
  gate_fail(files-filelist-empty "FILELIST")
endif()

# The brand word is built from two halves and compared in lower case, so this file does not hold it either.
string(CONCAT brand_word "intelli" "vision")
set(fixture_dirs "")
set(manifest_dirs "")
set(nbin 0)
foreach(p IN LISTS paths)
  if(p MATCHES "^refs/")
    gate_fail(files-tracked-refs "${p}")
  endif()
  if(p MATCHES "^(fixtures|data/scenarios|data/golden|tools|tests)/")
    string(TOLOWER "${p}" p_lower)
    string(FIND "${p_lower}" "${brand_word}" brand_at)
    if(NOT brand_at EQUAL -1)
      gate_fail(files-trademark-name "${p}")
    endif()
  endif()
  get_filename_component(name "${p}" NAME)
  if(name STREQUAL ".env" OR name MATCHES "^[.]env[.]")
    gate_fail(files-env "${p}")
  endif()
  get_filename_component(ext "${p}" LAST_EXT)
  string(TOLOWER "${ext}" ext)
  string(REGEX REPLACE "^[.]" "" ext "${ext}")
  set(is_binary FALSE)
  if(NOT "${ext}" STREQUAL "" AND "${ext}" IN_LIST BINARY_EXT)
    set(is_binary TRUE)
  endif()
  if("${p}" IN_LIST content_binary)
    set(is_binary TRUE)
  endif()
  if(is_binary)
    if("${p}" IN_LIST binary_ok)
      math(EXPR nbin "${nbin} + 1")
    else()
      gate_fail(files-unlisted-binary "${p}")
    endif()
  endif()
  # Repository-root fixtures/ only (same anchor as manifests.cmake).
  if(p MATCHES "^fixtures/")
    if(NOT p MATCHES "^fixtures/([A-Za-z0-9._-]+)/(.+)$")
      gate_fail(files-fixture-path-invalid "${p}")
    else()
      set(fdir "${CMAKE_MATCH_1}")
      set(rest "${CMAKE_MATCH_2}")
      list(APPEND fixture_dirs "${fdir}")
      if(rest STREQUAL "manifest.json")
        list(APPEND manifest_dirs "${fdir}")
      else()
        list(FIND mdirs "${fdir}" idx)
        set(listed_ok FALSE)
        if(NOT idx EQUAL -1)
          list(GET mfiles ${idx} entry)
          string(FIND "${entry}" "|${p}|" pos)
          if(NOT pos EQUAL -1)
            set(listed_ok TRUE)
          endif()
        endif()
        if(NOT listed_ok)
          gate_fail(files-unlisted-fixture-file "${p}")
        endif()
      endif()
    endif()
  endif()
endforeach()

list(REMOVE_DUPLICATES fixture_dirs)
list(SORT fixture_dirs)
foreach(d IN LISTS fixture_dirs)
  if(NOT "${d}" IN_LIST manifest_dirs)
    gate_fail(files-fixture-without-manifest "${d}")
  endif()
endforeach()

gate_stat(tracked "${ntracked}")
gate_stat(binaries-listed "${nbin}")
# The naming limb runs here, after the file stats and immediately before gate_finish(files): the scan
# is complete, the sorted path list is still in scope, and a finding registered now is a FAIL line
# rather than a NOTE. It is also what makes the printed stat order match the header.
rights_scan_naming("${paths}")
gate_finish(files)
