# SPDX-License-Identifier: MIT
# Hook for kind source-verdict (VID-09, GUARDRAILS-v0.5 W14): the read-disposition record for the
# closed candidate list. A RECORD pass over committed evidence, never a read: every real row is either
# `not-read` (a document the closed list never reached) or `not-printed` (a document whose pages an
# earlier milestone read for these questions).
# Failure tokens: source-verdict-format: <id>/<field> (a page field outside the `pdf <n>[, <n>...]`
#   form, a `not-read` row carrying anything but `-` in its four reading fields, or a reading row
#   carrying `-` where a question and a page are required), source-verdict-paraphrase: <id> (a
#   paraphrase over the frozen 40-word bound, or carrying a quotation mark of either kind).
# The paraphrase bound is the phase's page-text guard: a paraphrase is the only column that could
# carry page text into a tracked path, so it is bounded at 40 whitespace-separated words and refuses
# a `"` and any non-ASCII byte (a curly quotation mark of either kind is outside ASCII, which is why
# the ban needs no non-ASCII literal in this file). EVERY REAL ROW of this phase carries `-` in that
# column -- a `not-read` row has nothing to paraphrase and a `not-printed` row has nothing that was
# printed -- so this branch is reached only by the constructed rows the in-step harness builds, and
# the bound is proved on those and not on the real tree. That is stated here so a reader knows the
# real rows do not exercise it: a bound exercised only by emptiness is a check that cannot fail.
# Stats: source-verdict-rows=<n> (rows in this record file and nowhere else), prints-rule=<k>
#   (count(disposition == prints-rule), arithmetic over this file).
# The `pdf <n>` form is checked here and not in the schema, because the DSL splits a directive on
# whitespace and a space-carrying regex cannot be written (the second-reader-stic precedent).
cmake_minimum_required(VERSION 3.25)

function(hook_record id rec)
  gate_incr(sv-total)

  set(disp "")
  json_type(dt "${rec}" disposition)
  if(dt STREQUAL "STRING")
    string(JSON disp GET "${rec}" disposition)
  endif()

  # The four reading fields, in the order a reader of the record reads them.
  set(question "")
  json_type(qt "${rec}" question)
  if(qt STREQUAL "STRING")
    string(JSON question GET "${rec}" question)
  endif()
  set(pdf "")
  json_type(pt "${rec}" pdf_page)
  if(pt STREQUAL "STRING")
    string(JSON pdf GET "${rec}" pdf_page)
  endif()
  set(paraphrase "")
  json_type(xt "${rec}" paraphrase)
  if(xt STREQUAL "STRING")
    string(JSON paraphrase GET "${rec}" paraphrase)
  endif()
  set(second_read "")
  json_type(st "${rec}" second_read)
  if(st STREQUAL "STRING")
    string(JSON second_read GET "${rec}" second_read)
  endif()

  # The page-text guard runs BEFORE any other shape rule on this field, which is the only order in
  # which it can fire (the phase-21 lesson from source-form-words): a paraphrase that satisfies a
  # shape rule could otherwise be refused for the shape and never for being page text.
  if(NOT paraphrase STREQUAL "-")
    set(quotes "")
    string(FIND "${paraphrase}" "\"" qq)
    if(qq GREATER -1)
      set(quotes "quotation-mark")
    elseif(NOT "${paraphrase}" MATCHES "^[ -~]*$")
      set(quotes "non-ascii-quotation-mark")
    endif()
    if(NOT quotes STREQUAL "")
      gate_fail(source-verdict-paraphrase "${id}")
    else()
      string(REGEX REPLACE "[ \t]+" ";" pwords "${paraphrase}")
      list(LENGTH pwords npw)
      if(npw GREATER 40)
        gate_fail(source-verdict-paraphrase "${id}")
      endif()
    endif()
  endif()

  # A row that was never read carries `-` in every reading field: there is no question it answered,
  # no page it was read at, nothing to paraphrase and no second read. This is the structural rule and
  # it runs before the page grammar, so one wrong cell is one finding and not two.
  if(disp STREQUAL "not-read")
    if(NOT question STREQUAL "-")
      gate_fail(source-verdict-format "${id}/question")
    endif()
    if(NOT pdf STREQUAL "-")
      gate_fail(source-verdict-format "${id}/pdf_page")
    endif()
    if(NOT paraphrase STREQUAL "-")
      gate_fail(source-verdict-format "${id}/paraphrase")
    endif()
    if(NOT second_read STREQUAL "-")
      gate_fail(source-verdict-format "${id}/second_read")
    endif()
    return()
  endif()

  # A reading row must name the question it answers and the page it was read at.
  if(question STREQUAL "-")
    gate_fail(source-verdict-format "${id}/question")
  endif()
  if(pdf STREQUAL "-")
    gate_fail(source-verdict-format "${id}/pdf_page")
  elseif(NOT "${pdf}" MATCHES "^pdf [0-9]+([,] [0-9]+)*$")
    gate_fail(source-verdict-format "${id}/pdf_page")
  endif()

  if(disp STREQUAL "prints-rule")
    gate_incr(sv-prints-rule)
  endif()
endfunction()

function(hook_finish)
  # `read_date` is the date the record was taken, not a page read: it is a `YYYY-MM-DD` string and
  # nothing else, read out of the top level the way kinds/second-reader.cmake reads its own field.
  json_type(rt "${REC_DOC}" read_date)
  if(rt STREQUAL "STRING")
    string(JSON rd GET "${REC_DOC}" read_date)
    if(NOT "${rd}" MATCHES "^(19|20)[0-9][0-9]-[0-9][0-9]-[0-9][0-9]$")
      gate_fail(source-verdict-format "read_date")
    endif()
  endif()
  gate_count(n sv-total)
  gate_count(k sv-prints-rule)
  gate_stat(source-verdict-rows "${n}")
  gate_stat(prints-rule "${k}")
endfunction()
