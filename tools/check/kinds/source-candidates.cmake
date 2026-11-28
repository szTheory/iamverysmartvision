# SPDX-License-Identifier: MIT
# Hook for kind source-candidates (ORACLE-01, D-59, GUARDRAILS-v0.5 W11): the closed source ledger.
# Failure tokens: source-candidates-unknown-class: <id>/<class> (a class the frozen vocabulary does
#   not hold), source-candidates-unhashed: <id>/<src> (an admissible row whose registry entry is not
#   capture: hashed with a 64-hex sha256 and a refs/ local_path named after it),
#   source-ledger-project-own: <id> (an admissible row whose src_id is a project path, so the
#   "deciding" source is a document the engine produced), source-ledger-src-unresolved: <id> (an
#   admissible row whose src_id resolves nowhere in data/sources.json), source-ledger-tier:
#   <id>/<tier> (the registry's authority_tier is outside data/expected/source-deciding-tiers.ids),
#   source-ledger-tier-vocab: <tier> (a ceiling line the authority-tag vocabulary does not hold).
# The tier, the capture, the digest and the local_path are read from the registry and never from the
# candidate row, so a row cannot declare its own authority.
# Stats: sources-candidates=<n> admissible=<k>, both counted from this record file and from nowhere
#   else: admissible = count(admissibility == admissible) is arithmetic over the ledger.
# The registry is read once into global properties and cached, exactly as records.cmake's enum_ids
# does, so a row cannot declare its own authority: the tier, the capture, the digest and the local
# path of an admissible row are read from data/sources.json.
cmake_minimum_required(VERSION 3.25)

# First field of every non-comment line of an ids file. read_ids() appends whole lines (lib.cmake:99),
# so a three-column file cannot be read with it; this reader takes the first field and lib.cmake is
# left alone rather than gaining a second variant.
function(sc_first_fields out relpath)
  set(${out} "" PARENT_SCOPE)
  if(NOT EXISTS "${ROOT}/${relpath}")
    return()
  endif()
  file(READ "${ROOT}/${relpath}" txt)
  gate_lines(lines "${txt}")
  set(vals "")
  foreach(l IN LISTS lines)
    gate_unprotect(l "${l}")
    string(STRIP "${l}" l)
    if(l STREQUAL "" OR l MATCHES "^#")
      continue()
    endif()
    string(REGEX REPLACE "[ \t]+" ";" f "${l}")
    list(GET f 0 v)
    list(APPEND vals "${v}")
  endforeach()
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

# The document-class vocabulary, read once.
function(sc_classes out)
  get_property(cached GLOBAL PROPERTY "SC_CLASSES_SET")
  if(NOT cached)
    sc_first_fields(vals "data/expected/source-classes.ids")
    set_property(GLOBAL PROPERTY "SC_CLASSES" "${vals}")
    set_property(GLOBAL PROPERTY "SC_CLASSES_SET" TRUE)
  endif()
  get_property(vals GLOBAL PROPERTY "SC_CLASSES")
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

# The deciding-tier ceiling and the authority-tag vocabulary, each read once.
function(sc_deciding_tiers out)
  get_property(cached GLOBAL PROPERTY "SC_DECIDING_SET")
  if(NOT cached)
    sc_first_fields(vals "data/expected/source-deciding-tiers.ids")
    set_property(GLOBAL PROPERTY "SC_DECIDING" "${vals}")
    set_property(GLOBAL PROPERTY "SC_DECIDING_SET" TRUE)
  endif()
  get_property(vals GLOBAL PROPERTY "SC_DECIDING")
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

function(sc_authority_tags out)
  get_property(cached GLOBAL PROPERTY "SC_TAGS_SET")
  if(NOT cached)
    sc_first_fields(vals "data/expected/source-authority-tags.ids")
    set_property(GLOBAL PROPERTY "SC_TAGS" "${vals}")
    set_property(GLOBAL PROPERTY "SC_TAGS_SET" TRUE)
  endif()
  get_property(vals GLOBAL PROPERTY "SC_TAGS")
  set(${out} "${vals}" PARENT_SCOPE)
endfunction()

# The registry, read once. One property per source id, and one marker for the read itself, so the
# file is parsed exactly once per run whatever the ledger's size.
function(sc_registry_read)
  get_property(cached GLOBAL PROPERTY "SC_REGISTRY_SET")
  if(cached)
    return()
  endif()
  if(EXISTS "${ROOT}/data/sources.json")
    file(READ "${ROOT}/data/sources.json" doc)
    json_type(t "${doc}" sources)
    if(t STREQUAL "ARRAY")
      string(JSON n LENGTH "${doc}" sources)
      if(n GREATER 0)
        math(EXPR last "${n} - 1")
        foreach(i RANGE 0 ${last})
          string(JSON rec GET "${doc}" sources ${i})
          set(rid "")
          json_type(it "${rec}" id)
          if(it STREQUAL "STRING")
            string(JSON rid GET "${rec}" id)
          endif()
          set(vals "")
          foreach(k capture sha256 local_path authority_tier)
            set(v "")
            json_type(kt "${rec}" ${k})
            if(kt STREQUAL "STRING")
              string(JSON v GET "${rec}" ${k})
            endif()
            list(APPEND vals "${v}")
          endforeach()
          if(NOT rid STREQUAL "")
            list(JOIN vals "|" joined)
            set_property(GLOBAL PROPERTY "SC_REG:${rid}" "${joined}")
          endif()
        endforeach()
      endif()
    endif()
  endif()
  set_property(GLOBAL PROPERTY "SC_REGISTRY_SET" TRUE)
endfunction()

# One registry row: capture, sha256, local_path, authority_tier, each empty when absent.
function(sc_registry capture sha lp tier src)
  sc_registry_read()
  set(c "")
  set(s "")
  set(p "")
  set(t "")
  get_property(v GLOBAL PROPERTY "SC_REG:${src}")
  if(NOT "${v}" STREQUAL "")
    string(REPLACE "|" ";" parts "${v}")
    list(GET parts 0 c)
    list(GET parts 1 s)
    list(GET parts 2 p)
    list(GET parts 3 t)
  endif()
  set(${capture} "${c}" PARENT_SCOPE)
  set(${sha} "${s}" PARENT_SCOPE)
  set(${lp} "${p}" PARENT_SCOPE)
  set(${tier} "${t}" PARENT_SCOPE)
endfunction()

function(hook_record id rec)
  gate_incr(sc-total)

  # (1) The class must be a member of the frozen vocabulary. The schema DSL cannot express this:
  # enumfrom reads a JSON array, and the vocabulary is a one-column ids file.
  set(cls "")
  json_type(ct "${rec}" class)
  if(ct STREQUAL "STRING")
    string(JSON cls GET "${rec}" class)
  endif()
  sc_classes(classes)
  if(NOT "${cls}" IN_LIST classes)
    gate_fail(source-candidates-unknown-class "${id}/${cls}")
  endif()

  # (2) The deciding-source rules, in this order per row so the token that fires is the intended
  # one: project-own, then unresolved, then capture/digest/local_path, then the tier.
  set(adm "")
  json_type(at "${rec}" admissibility)
  if(at STREQUAL "STRING")
    string(JSON adm GET "${rec}" admissibility)
  endif()
  if(NOT adm STREQUAL "admissible")
    return()
  endif()
  gate_incr(sc-admissible)
  set(src "")
  json_type(st "${rec}" src_id)
  if(st STREQUAL "STRING")
    string(JSON src GET "${rec}" src_id)
  endif()

  # (2a) A deciding source is a document the engine did not produce. A src_id shaped like a project
  # path is refused by MEANING here, and the schema ALSO fires source-candidates-format on the same
  # value -- twice, because it matches neither the unconditional shape rule nor the
  # `when admissibility=admissible` one (review L-01). That duplication is accepted and stated rather
  # than papered over: the schema DSL's `when` has no negation, so the only mutually exclusive spelling
  # would be one `when` per non-admissible value (five rules for two), and a rule rewrite for a
  # duplicated LINE is not worth a wider surface. The two refusals are still two different questions
  # (meaning here, shape there); the shape one is merely printed once per matching rule. The row is
  # skipped from the registry lookups, because a path is not a registry id and would only add a
  # second, weaker reason.
  if("${src}" MATCHES "^(docs|data|core|runner|tests|tools|cmake)/")
    gate_fail(source-ledger-project-own "${id}")
    return()
  endif()

  sc_registry(cap sha lp tier "${src}")

  # (2b) The id must resolve in the registry at all.
  if(cap STREQUAL "" AND sha STREQUAL "" AND lp STREQUAL "" AND tier STREQUAL "")
    gate_fail(source-ledger-src-unresolved "${id}")
    return()
  endif()

  # (2c) A digest, a refs/ path and capture: hashed.
  set(ok TRUE)
  if(NOT cap STREQUAL "hashed")
    set(ok FALSE)
  endif()
  string(LENGTH "${sha}" shalen)
  if(NOT shalen EQUAL 64 OR NOT "${sha}" MATCHES "^[0-9a-f]+$")
    set(ok FALSE)
  endif()
  set(lp_ok FALSE)
  if("${lp}" MATCHES "^refs/[A-Za-z0-9-]+[.][a-z0-9]+$")
    string(FIND "${lp}" "refs/${src}." pos)
    if(pos EQUAL 0)
      set(lp_ok TRUE)
    endif()
  endif()
  if(NOT lp_ok)
    set(ok FALSE)
  endif()
  if(NOT ok)
    gate_fail(source-candidates-unhashed "${id}/${src}")
  endif()

  # (2d) The tier ceiling. data/tiers.json's where_allowed admits tier4-community and cannot express
  # D-60's ceiling, so the deciding subset is its own file. A ceiling line that is not in the
  # authority-tag vocabulary at all is refused once, in hook_finish.
  sc_deciding_tiers(deciding)
  if(NOT "${tier}" IN_LIST deciding)
    gate_fail(source-ledger-tier "${id}/${tier}")
  endif()
endfunction()

function(hook_finish)
  # (3) The ceiling may not name a tier the vocabulary does not hold: a ceiling file that invented a
  # tag would refuse every real row for the wrong reason, and the toy tree would have to widen its
  # own tag vocabulary to reach a real-tree tier.
  sc_deciding_tiers(deciding)
  sc_authority_tags(tags)
  foreach(t IN LISTS deciding)
    if(NOT "${t}" IN_LIST tags)
      gate_fail(source-ledger-tier-vocab "${t}")
    endif()
  endforeach()
  gate_count(n sc-total)
  gate_count(k sc-admissible)
  gate_stat(sources-candidates "${n}")
  gate_stat(admissible "${k}")
endfunction()
