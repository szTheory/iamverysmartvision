# SPDX-License-Identifier: MIT
# Hook for kind profile-dependents (plan 25-01, TOOL-12, W18, W18.1, W23).
# A ledger row is a classification of THIS tree's state and never evidence (W14-prime.2), so the two
# refusals below are about what a cell may NOT be, and they land before any ledger row exists: W18.1
# requires them to be an ancestor of the first row, proved with `git merge-base --is-ancestor`.
# Failure tokens:
#   profile-dependents-digest: <row>/<column>   a cell holds a token of 64 or more hex characters. The
#     frozen prediction's own `sha256` column is exempt, and the exemption is NAMED here rather than
#     implied: W19.1 pins a prediction by sha256, so that one column is a digest by design and no
#     other cell may carry one (R14: a hash establishes identity, never rights, and a digest in a
#     ledger cell is an owner-observable smuggled in as a machine fact).
#   profile-dependents-owner-observable: <row>  an `observable` cell names a picture, frame or pixel,
#     a .ppm/.wav/.vraw/.ivsn/.ivst artifact, or a path outside the work tree. An owner-observable is
#     not a machine observation and may not stand in for one (W18.1, R14).
# Stats: consulted=<n>/<rows>, the rows whose cells were examined against the rows read.
# The count is printed TWICE on purpose. gate_stat() puts it on the pass line, and the STATUS line
# before gate_finish prints it on a FAILING run too: lib.cmake:35-44 emits the stats only on the pass
# branch, so without the second line the figure is unreachable exactly when it matters (measured).
# The Q1 rules -- `not-applicable: <reason>`, the blank refusal and the consulted-count comparison --
# are plan 25-02's and are not claimed here.
cmake_minimum_required(VERSION 3.25)

function(hook_record id rec)
  gate_incr(pd-rows)
  # W18.1's first refusal: a digest in any cell but the frozen prediction's own sha256 column.
  json_members(pd_cells "${rec}")
  foreach(c IN LISTS pd_cells)
    if(c STREQUAL "sha256")
      continue()
    endif()
    json_type(ct "${rec}" ${c})
    if(NOT ct STREQUAL "STRING")
      continue()
    endif()
    string(JSON v GET "${rec}" ${c})
    string(REGEX MATCHALL "[0-9a-fA-F]+" pd_toks "${v}")
    set(pd_digest FALSE)
    foreach(t IN LISTS pd_toks)
      string(LENGTH "${t}" pd_len)
      if(pd_len GREATER 63)
        set(pd_digest TRUE)
        break()
      endif()
    endforeach()
    if(pd_digest)
      gate_fail(profile-dependents-digest "${id}/${c}")
      return()
    endif()
  endforeach()
  # W18.1's second refusal: an owner-observable in the `observable` column. A word boundary is
  # required on both sides so `frame` is caught and `framework` is not.
  json_type(ot "${rec}" observable)
  if(ot STREQUAL "STRING")
    string(JSON obs GET "${rec}" observable)
    set(pd_owner FALSE)
    if("${obs}" MATCHES "(^|[^a-z0-9-])(picture|frame|pixel)s?([^a-z0-9-]|$)")
      set(pd_owner TRUE)
    elseif("${obs}" MATCHES "[.](ppm|wav|vraw|ivsn|ivst)($|[^a-z0-9])")
      set(pd_owner TRUE)
    elseif("${obs}" MATCHES "^/")
      set(pd_owner TRUE)
    elseif("${obs}" MATCHES "(^|[/\\\\])[.][.](/|$)")
      set(pd_owner TRUE)
    endif()
    if(pd_owner)
      gate_fail(profile-dependents-owner-observable "${id}")
      return()
    endif()
  endif()
endfunction()

function(hook_finish)
  gate_count(pd_nr pd-rows)
  gate_stat(consulted "${pd_nr}/${pd_nr}")
  message(STATUS "profile-dependents-consulted=${pd_nr}/${pd_nr}")
endfunction()
