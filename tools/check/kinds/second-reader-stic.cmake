# SPDX-License-Identifier: MIT
# Hook for kind second-reader-stic (SKELETON.md section 4; plan 21-03, ORACLE-01, W12).
# Failure tokens: second-reader-stic-format: <id>/pdf, second-reader-stic-non-admissible: <id>/<src>.
# Stats: stic-read-rows=<n>, stic-read-agree=<n>, stic-read-resolved=<n>.
# The three stat names carry the `stic-read-` prefix on purpose: the CP-1610 family's hook already
# emits agree=<n> and resolved=<n>, and both kinds are merged onto ONE sources pass line, so an
# unprefixed name here would shadow the other family's count instead of sitting beside it.
# The family is a review act under a committed protocol with a committed dated answer, registered as a
# schema instance inside the existing `sources` step and NOT as a step of its own, and it adds no row
# to data/expected/handoffs.ids: a handoff is an act no tool and no committed procedure can perform.
cmake_minimum_required(VERSION 3.25)

# The `SRC-` ids of the frozen candidates whose admissibility is `admissible`, read once from the
# closed list's own inventory and cached. A second read cited to an unreachable or tier-refused
# document is refused by name: the row would be evidence about a document the ledger cannot reach.
function(sr_stic_admissible out)
  get_property(isset GLOBAL PROPERTY "SR-STIC-ADMISSIBLE" SET)
  if(NOT isset)
    set(ids "")
    if(EXISTS "${ROOT}/data/expected/source-candidates.ids")
      file(READ "${ROOT}/data/expected/source-candidates.ids" stxt)
      gate_lines(slines "${stxt}")
      foreach(l IN LISTS slines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(l STREQUAL "" OR l MATCHES "^#")
          continue()
        endif()
        string(REGEX REPLACE "[ \t]+" ";" f "${l}")
        list(LENGTH f nf)
        if(nf LESS 3)
          continue()
        endif()
        list(GET f 1 sid)
        list(GET f 2 adm)
        if(adm STREQUAL "admissible" AND NOT sid STREQUAL "-" AND NOT sid STREQUAL "")
          list(APPEND ids "${sid}")
        endif()
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "SR-STIC-ADMISSIBLE" "${ids}")
  endif()
  get_property(ids GLOBAL PROPERTY "SR-STIC-ADMISSIBLE")
  set(${out} "${ids}" PARENT_SCOPE)
endfunction()

function(hook_record id rec)
  json_type(vt "${rec}" verdict)
  if(vt STREQUAL STRING)
    string(JSON verdict GET "${rec}" verdict)
    if("${verdict}" STREQUAL "agree")
      gate_incr(stic-read-agree)
    elseif("${verdict}" STREQUAL "resolved")
      gate_incr(stic-read-resolved)
    endif()
  endif()
  json_type(pt "${rec}" pdf)
  if(pt STREQUAL STRING)
    string(JSON pdf GET "${rec}" pdf)
    if(NOT "${pdf}" MATCHES "^pdf [0-9]+$")
      gate_fail(second-reader-stic-format "${id}/pdf")
    endif()
  endif()
  # Every row's note names the document the row is evidence about, and that document must be an
  # admissible candidate. EVERY cited id must be admissible, not merely one of them (review M-05): a
  # note citing one reachable document and one the closed list does not own is evidence about a
  # document the ledger cannot reach, and an "any one" rule accepted it. A note naming none is
  # refused by the same token, with `-` where the id would be, and the detail carries the FIRST
  # offending id so a mixed note names what it was refused for.
  json_type(nt "${rec}" note)
  if(nt STREQUAL STRING)
    string(JSON note GET "${rec}" note)
    sr_stic_admissible(adm)
    string(REGEX MATCHALL "SRC-[A-Za-z0-9_-]+" refs "${note}")
    list(LENGTH refs nrefs)
    set(ok FALSE)
    set(shown "-")
    if(nrefs GREATER 0)
      set(ok TRUE)
      foreach(r IN LISTS refs)
        if(NOT "${r}" IN_LIST adm)
          set(ok FALSE)
          if(shown STREQUAL "-")
            set(shown "${r}")
          endif()
        endif()
      endforeach()
    endif()
    if(NOT ok)
      gate_fail(second-reader-stic-non-admissible "${id}/${shown}")
    endif()
  endif()
endfunction()

function(hook_finish)
  gate_count(a stic-read-agree)
  gate_count(r stic-read-resolved)
  gate_stat(stic-read-rows "${nrecs}")
  gate_stat(stic-read-agree "${a}")
  gate_stat(stic-read-resolved "${r}")
endfunction()
