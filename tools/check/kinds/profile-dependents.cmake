# SPDX-License-Identifier: MIT
# Hook for kind profile-dependents (plan 25-01, TOOL-12, W18, W18.1, W23; Q1 added by plan 25-02).
# A ledger row is a classification of THIS tree's state and never evidence (W14-prime.2), so the two
# rights refusals below are about what a cell may NOT be, and they landed before any ledger row
# existed: W18.1 requires them to be an ancestor of the first row, proved with
# `git merge-base --is-ancestor`. Plan 25-02 adds Q1 -- the `not-applicable: <reason>` grammar, the
# blank refusal and the consulted count -- in the same hook, because the schema DSL has no negation:
# a `match` regex that accepts the prefix also accepts a blank reason, so a `-format` token would
# prove the wrong half of the rule.
# Failure tokens:
#   profile-dependents-digest: <row>/<column>   a cell holds a token of 64 or more hex characters. The
#     frozen prediction's own `sha256` column is exempt, and the exemption is NAMED here rather than
#     implied: W19.1 pins a prediction by sha256, so that one column is a digest by design and no
#     other cell may carry one (R14: a hash establishes identity, never rights, and a digest in a
#     ledger cell is an owner-observable smuggled in as a machine fact).
#   profile-dependents-owner-observable: <row>  an `observable` cell names a picture, frame or pixel,
#     a .ppm/.wav/.vraw/.ivsn/.ivst artifact, or a path outside the work tree. An owner-observable is
#     not a machine observation and may not stand in for one (W18.1, R14).
#   profile-dependents-empty-evidence: <row>/<column>   a cell whose evidence is absent -- a blank, a
#     whitespace-only string, a bare `not-applicable` token, an empty array or an empty object. A
#     bare token is a blank with decoration: the row says nothing and must not read as agreement
#     (W23). This is why the refusal is here and not a `nonblank`/`match` rule in the schema.
#   profile-dependents-not-applicable: <row>/<column>   a `not-applicable: <reason>` whose reason is
#     not a word of data/expected/profile-applicability.ids. The vocabulary is closed, so an unknown
#     reason is refused BY NAME and a reason with whitespace in it is unknown by construction (the
#     vocabulary is single-word). A cell may not smuggle free text through the exemption (T-25-10).
#   profile-dependents-applies: <row>/<word>   the `applies` cell is not a word of the CLOSED
#     applicability vocabulary (data/expected/profile-applicability.ids, the file the cell cites).
#     The words are read from that file, never from a second hard-coded list, so a word added there
#     is a word here. An unknown word is refused BY NAME: a ledger row that cites a state the
#     vocabulary does not name states nothing (W18, W18.2, T-25-10).
#   profile-dependents-discharge: <row>/<word>   the `discharge` cell is not one of the three stored
#     words of the CLOSED discharge vocabulary (data/expected/profile-discharge.ids). The dead long
#     form `gated` is refused here by name, which is the spelling W22.1 exists to refuse.
#   profile-dependents-consulted: <n> (rows <rows>)   the rows whose cells were examined are fewer
#     than the rows read. The liveness guard: a kind that examined nothing prints `0/0` only when
#     there are no rows at all, so on any tree with rows the comparison is what makes an empty
#     examination a finding rather than a number (W18's consulted-count limb, W23). Every refusal
#     below increments the count BEFORE it returns: a row refused for a digest or an owner-observable
#     WAS examined, so the count reports an examination and never the refusal (LO-05).
# Stats: consulted=<n>/<rows>, the rows whose cells were examined against the rows read.
# The count is printed TWICE on purpose. gate_stat() puts it on the pass line, and the STATUS line
# before gate_finish prints it on a FAILING run too: lib.cmake:35-44 emits the stats only on the pass
# branch, so without the second line the figure is unreachable exactly when it matters (measured).
cmake_minimum_required(VERSION 3.25)

# The applicability vocabulary's words, read ONCE and cached in a GLOBAL property with a `_SET`
# marker, so the `not-applicable: <reason>` limb and the vocabulary limb in profile-vocab.cmake share
# one list and one parse. First field of each non-comment line; read_ids()'s shape without its
# inventory tokens, because a missing vocabulary file must refuse every reason by name rather than
# print a second `-inventory-missing` for a file profile-vocab.cmake already owns.
function(pd_applicability_words out)
  get_property(isset GLOBAL PROPERTY "PD_APPLICABILITY_SET")
  if(NOT isset)
    set(words "")
    set(f "${ROOT}/data/expected/profile-applicability.ids")
    if(EXISTS "${f}")
      file(READ "${f}" txt)
      gate_lines(lines "${txt}")
      foreach(l IN LISTS lines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(l STREQUAL "" OR l MATCHES "^#")
          continue()
        endif()
        string(REGEX REPLACE "[ \t]+" ";" toks "${l}")
        list(GET toks 0 w)
        list(APPEND words "${w}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_APPLICABILITY_SET" "${words}")
  endif()
  get_property(words GLOBAL PROPERTY "PD_APPLICABILITY_SET")
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# The discharge vocabulary's words, read ONCE from the file the `discharge` cell cites and cached
# with a `_SET` marker, exactly like the applicability list above: the vocabulary is the FILE's, so
# this is a loader and not a second hard-coded list.
function(pd_discharge_words out)
  get_property(isset GLOBAL PROPERTY "PD_DISCHARGE_SET")
  if(NOT isset)
    set(words "")
    set(f "${ROOT}/data/expected/profile-discharge.ids")
    if(EXISTS "${f}")
      file(READ "${f}" txt)
      gate_lines(lines "${txt}")
      foreach(l IN LISTS lines)
        gate_unprotect(l "${l}")
        string(STRIP "${l}" l)
        if(l STREQUAL "" OR l MATCHES "^#")
          continue()
        endif()
        string(REGEX REPLACE "[ \t]+" ";" toks "${l}")
        list(GET toks 0 w)
        list(APPEND words "${w}")
      endforeach()
    endif()
    set_property(GLOBAL PROPERTY "PD_DISCHARGE_SET" "${words}")
  endif()
  get_property(words GLOBAL PROPERTY "PD_DISCHARGE_SET")
  set(${out} "${words}" PARENT_SCOPE)
endfunction()

# TRUE when <s> holds a token of 64 or more hex characters: the digest shape W18.1 governs.
function(pd_digest_in out s)
  string(REGEX MATCHALL "[0-9a-fA-F]+" pd_toks "${s}")
  set(found FALSE)
  foreach(t IN LISTS pd_toks)
    string(LENGTH "${t}" pd_len)
    if(pd_len GREATER 63)
      set(found TRUE)
      break()
    endif()
  endforeach()
  set(${out} "${found}" PARENT_SCOPE)
endfunction()

# Walk ONE JSON value, recording the FIRST digest found and its path in the GLOBAL property
# PD_DIGEST_DETAIL. Recursive because `json_members` sees the top level only: W18.1 governs ANY cell,
# and a nested object (`{"evidence":{"sha":"a1b2..."}}`), an array element
# (`{"evidence":["a1b2..."]}`) and a KEY NAME (`{"a1b2...":"x"}`) each escaped a top-level-only
# scan (measured on a scratch copy of _good/tree: both rows were counted consulted and no refusal was
# raised). <expr> is the string(JSON) path as a CMake list; <disp> is the human spelling for the
# refusal, so the token names the cell the digest sits in.
function(pd_digest_walk json expr disp)
  get_property(done GLOBAL PROPERTY PD_DIGEST_DETAIL)
  if(NOT done STREQUAL "")
    return()
  endif()
  string(JSON vt TYPE "${json}" ${expr})
  if(vt STREQUAL "OBJECT" OR vt STREQUAL "ARRAY")
    string(JSON nm LENGTH "${json}" ${expr})
    if(nm GREATER 0)
      math(EXPR last "${nm} - 1")
      foreach(i RANGE 0 ${last})
        if(vt STREQUAL "OBJECT")
          string(JSON k MEMBER "${json}" ${expr} ${i})
          pd_digest_in(khit "${k}")
          if(khit)
            set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "${disp}/${k}")
            return()
          endif()
          pd_digest_walk("${json}" "${expr};${k}" "${disp}/${k}")
        else()
          pd_digest_walk("${json}" "${expr};${i}" "${disp}[${i}]")
        endif()
        get_property(done GLOBAL PROPERTY PD_DIGEST_DETAIL)
        if(NOT done STREQUAL "")
          return()
        endif()
      endforeach()
    endif()
  elseif(vt STREQUAL "STRING")
    string(JSON v GET "${json}" ${expr})
    pd_digest_in(hit "${v}")
    if(hit)
      set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "${disp}")
    endif()
  endif()
endfunction()

function(hook_record id rec)
  gate_incr(pd-rows)
  # W18.1's first refusal: a digest in any cell but the frozen prediction's own sha256 column. The
  # exemption is positional AND named: only the record's top-level `sha256` member is skipped, and
  # every other cell -- string, number, boolean, nested object, array, or key NAME -- is walked.
  set_property(GLOBAL PROPERTY PD_DIGEST_DETAIL "")
  json_members(pd_cells "${rec}")
  foreach(c IN LISTS pd_cells)
    if(c STREQUAL "sha256")
      continue()
    endif()
    pd_digest_in(key_hit "${c}")
    if(key_hit)
      gate_fail(profile-dependents-digest "${id}/${c}")
      gate_incr(pd-consulted)
      return()
    endif()
    pd_digest_walk("${rec}" "${c}" "${c}")
    get_property(pd_dd GLOBAL PROPERTY PD_DIGEST_DETAIL)
    if(NOT pd_dd STREQUAL "")
      gate_fail(profile-dependents-digest "${id}/${pd_dd}")
      gate_incr(pd-consulted)
      return()
    endif()
  endforeach()
  # W18.1's second refusal: an owner-observable in the `observable` column. The cell is lower-cased
  # before matching, because `Picture`/`Frame`/`Pixel` are ordinary prose capitalisations and the rule
  # is about the WORD, not its spelling. The boundary class is `[^a-z0-9]`: `-` is a separator and not
  # a word character, so a hyphen-joined spelling (`per-frame-hash`) fires too. The consequence is
  # stated rather than discovered: `frames-per-second` in prose FIRES (an observable naming a frame is
  # an owner-observable however it is spelled), so a row about the display rate must name the rate and
  # not the idiom. Path forms: a leading `/`, `~/`, a drive letter (`C:/`), `file:`, or a `..` segment.
  json_type(ot "${rec}" observable)
  if(ot STREQUAL "STRING")
    string(JSON obs GET "${rec}" observable)
    string(TOLOWER "${obs}" obs_l)
    set(pd_owner FALSE)
    if("${obs_l}" MATCHES "(^|[^a-z0-9])(picture|frame|pixel)s?([^a-z0-9]|$)")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "[.](ppm|wav|vraw|ivsn|ivst)($|[^a-z0-9])")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "^(/|~/|[a-z]:[/\\\\]|file:)")
      set(pd_owner TRUE)
    elseif("${obs_l}" MATCHES "(^|[/\\\\])[.][.](/|$)")
      set(pd_owner TRUE)
    endif()
    if(pd_owner)
      gate_fail(profile-dependents-owner-observable "${id}")
      gate_incr(pd-consulted)
      return()
    endif()
  endif()
  # Q2/W18. The two classification cells cite CLOSED vocabularies, so an unknown word is refused by
  # name. `enumfrom` cannot do this (it reads ids from a JSON record), and a hard-coded second list
  # would drift from the file the cell cites -- both lists are loaded from those files above.
  string(JSON ap GET "${rec}" applies)
  pd_applicability_words(ap_words)
  if(NOT "${ap}" IN_LIST ap_words)
    gate_fail(profile-dependents-applies "${id}/${ap}")
    gate_incr(pd-consulted)
    return()
  endif()
  string(JSON dch GET "${rec}" discharge)
  pd_discharge_words(dis_words)
  if(NOT "${dch}" IN_LIST dis_words)
    gate_fail(profile-dependents-discharge "${id}/${dch}")
    gate_incr(pd-consulted)
    return()
  endif()
  # Q1. The `evidence` cell. Absent, NULL, blank, whitespace-only, a bare `not-applicable`, or an
  # empty array/object is a REFUSAL, never agreement: the row says nothing about this tree's state,
  # and a ledger whose silence read as a pass would be the F-05 exploit wearing a vocabulary.
  json_type(et "${rec}" evidence)
  if(et STREQUAL "MISSING" OR et STREQUAL "NULL")
    gate_fail(profile-dependents-empty-evidence "${id}/evidence")
    gate_incr(pd-consulted)
    return()
  endif()
  if(et STREQUAL "ARRAY" OR et STREQUAL "OBJECT")
    string(JSON en LENGTH "${rec}" evidence)
    if(en EQUAL 0)
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
  endif()
  if(et STREQUAL "STRING")
    string(JSON ev GET "${rec}" evidence)
    string(STRIP "${ev}" ev)
    if(ev STREQUAL "")
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
    # A bare `not-applicable` is a blank with decoration: the token alone states no state.
    if(ev STREQUAL "not-applicable")
      gate_fail(profile-dependents-empty-evidence "${id}/evidence")
      gate_incr(pd-consulted)
      return()
    endif()
    if(ev MATCHES "^not-applicable:")
      string(REGEX REPLACE "^not-applicable:[ \t]*" "" reason "${ev}")
      string(STRIP "${reason}" reason)
      pd_applicability_words(words)
      if(NOT "${reason}" IN_LIST words)
        gate_fail(profile-dependents-not-applicable "${id}/evidence")
        gate_incr(pd-consulted)
        return()
      endif()
    endif()
  endif()
  # The row reached its evidence cell and states something this hook can name. The increment is also
  # on every refusal path above, so this one covers the success path only (LO-05).
  gate_incr(pd-consulted)
endfunction()

function(hook_finish)
  gate_count(pd_nr pd-rows)
  gate_count(pd_nc pd-consulted)
  gate_stat(consulted "${pd_nc}/${pd_nr}")
  # Printed before gate_finish, so the figure exists on a FAILING run as well as on the pass line.
  message(STATUS "profile-dependents-consulted=${pd_nc}/${pd_nr}")
  if(NOT pd_nc EQUAL pd_nr)
    gate_fail(profile-dependents-consulted "${pd_nc} (rows ${pd_nr})")
  endif()
endfunction()
