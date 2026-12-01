# Phase 25: The Applicability Vocabulary - Pattern Map

**Mapped:** 2026-11-29
**Measured at:** HEAD `c0eee96f` (`-- profile pass records=155 fields=155 unknown-fields=48`;
`gates=162 lines=439`; `controls=418`; `sources-selftests=55`; `steps=38`; `data/rights/*.json`=21)
**Files analyzed:** 31 (14 new, 17 modified)
**Analogs found:** 29 / 31 (2 rows are data-only, pattern inherited from their own family)

Every analog below is **git-tracked source** (verified with `git ls-files -- <path>`; all 31 paths
resolve). No analog is a gitignored mirror.

The phase's own argument is that every mechanism it needs already exists at least once in
`tools/check/`. This map therefore gives, per artifact, the one file:line to open and the excerpt to
imitate — not a design.

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|---|---|---|---|---|
| `data/expected/profile-applicability.ids` | pin (closed vocabulary, 2-col) | file-I/O read | `data/expected/source-classes.ids` + `important-gates-count.ids` | role-match |
| `data/expected/profile-discharge.ids` | pin (closed vocabulary, 2-col) | file-I/O read | same | role-match |
| `data/expected/profile-vocab-count.ids` | pin (count, `<token> <n>`) | file-I/O read | `data/expected/important-gates-count.ids` | exact |
| `data/expected/profile-dependents-open.ids` | pin (declared opening state) | file-I/O read | `data/expected/important-gates-count.ids` | exact |
| `data/expected/profile-dependents.ids` | inventory (empty, declared) | file-I/O read | `data/expected/cp1610-skips.ids` | exact |
| `data/expected/discharge-rules.ids` | inventory (derived-set target) | file-I/O read | `data/expected/source-classes.ids` | role-match |
| `data/profile-dependents.json` | record | CRUD (0 rows) | `data/claims.json` | role-match |
| `data/discharge.json` | record | CRUD (21 rows) | `data/discrepancies.json` | role-match |
| `tools/check/profile-vocab.cmake` | script (vocabulary limb) | transform + set-equality | `tools/check/sources-ledger.cmake` | role-match |
| `tools/check/schema/profile-dependents.txt` | schema | request-response | `tools/check/schema/profile.txt` | exact |
| `tools/check/schema/profile-discharge.txt` | schema | request-response | `tools/check/schema/claim.txt` | exact |
| `tools/check/kinds/profile-dependents.cmake` | hook | per-row transform | `tools/check/kinds/profile.cmake` + `kinds/source-candidates.cmake` | exact |
| `tools/check/kinds/profile-discharge.cmake` | hook | per-row transform + cross-file join | `tools/check/kinds/source-candidates.cmake` | role-match |
| `tools/check/controls/profile-vocab-discharge/` | control | batch (overlay → run → refuse) | `tools/check/controls/claims-handoff-artifact/` | exact |
| `tools/check/controls/profile-dependents-rights/` | control | batch | `tools/check/controls/profile-blank-value/` | exact |
| `tools/check/steps/profile.sh` | step (dispatch + merge) | request-response | `tools/check/steps/vocab.sh` + `steps/sources.sh` | exact |
| `tools/check/sources-ledger.cmake` | script (directory reader) | file-I/O | `tools/check/lib.cmake` `read_record_file` | role-match |
| `tools/check/steps/sources.sh` | step (selftest harness) | batch | itself, pass branch at `:826` | exact |
| `data/expected/sources-selftests.ids` | inventory (case names) | file-I/O read | itself | exact |
| `data/expected/important-gates.ids` | registry | file-I/O read | itself (append at END) | exact |
| `data/expected/important-gates-count.ids` | pin (count) | file-I/O read | itself | exact |
| `data/expected/controls/skeleton.ids` | inventory (control ids) | file-I/O read | itself (`profile-*` block) | exact |
| 11 toy registries + 10 toy count files | mirror | file-I/O | themselves | exact |
| 2 toy requirement records | mirror | file-I/O | themselves | exact |
| `tools/check/controls/_good/tree/data/**` (new files) | mirror | file-I/O | `_good/tree/data/expected/` | exact |
| `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` | mirror (A-25-02) | file-I/O | — (no `.planning/ops/` under `_good/tree` today) | **none** |
| `.planning/REQUIREMENTS.md` | record | file-I/O | itself (`TOOL-12` row) | exact |

---

## Pattern Assignments

### 1. A kind hook — `tools/check/kinds/profile-dependents.cmake`, `kinds/profile-discharge.cmake`

**Analog:** `tools/check/kinds/profile.cmake` (whole file, 34 lines) — the shortest complete hook in
the tree. **Second analog for the cross-file reader:**
`tools/check/kinds/source-candidates.cmake:23-42`.

**Header shape + hook pair** (`kinds/profile.cmake:1-34`):

```cmake
# SPDX-License-Identifier: MIT
# Hook for kind profile (SKELETON.md section 4).
# Failure tokens: profile-d3-uncited, profile-tier5-only: <field>,
#   profile-measured-without-d10: <field>.
# Stats: fields=<n>, unknown-fields=<n of unknown-default-chosen>.
cmake_minimum_required(VERSION 3.25)

function(hook_record id rec)
  gate_incr(profile-fields)
  json_type(tt "${rec}" tag)
  if(NOT tt STREQUAL STRING)
    return()
  endif()
  string(JSON tag GET "${rec}" tag)
  if(tag STREQUAL "unknown-default-chosen")
    gate_incr(profile-unknown)
  elseif(tag STREQUAL "tier5-emulator-hint")
    gate_fail(profile-tier5-only "${id}")
  endif()
endfunction()

function(hook_finish)
  ...
  gate_count(nf profile-fields)
  gate_stat(fields "${nf}")
  gate_stat(unknown-fields "${nu}")
endfunction()
```

Copy: `hook_record` = one row, `gate_incr` per counted fact, `gate_fail` per refusal, **early
`return()`** so one row cannot fire two tokens for the same defect; `hook_finish` = `gate_count` then
`gate_stat` in the order the stats must print. The hook file declares **no** `cmake_minimum_required`
beyond 3.25 and never includes `lib.cmake` (records.cmake already did).

**Reading another file's ids from a hook** (`kinds/source-candidates.cmake:23-42`):

```cmake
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
```

This is the reader the two new vocabularies need (`<word> <meaning>` is two columns, so `read_ids`
cannot read it). Copy the function shape **and** the cache pattern below it
(`kinds/source-candidates.cmake:45-72`: `get_property(cached GLOBAL PROPERTY "X_SET")` → read once →
`set_property(GLOBAL PROPERTY "X" ...)`) so the file is parsed once per run, not once per row.

**What the two hooks must own (never the schema DSL):** every rule in CONTEXT's Q1/Q2 tables —
`not-applicable: <reason>` (a prefixed value), the blank refusal, the consulted count, W18.1's two
rights refusals, the three discharge refusals, the derived-set comparison. The DSL has no negation
and `match` proves a format, not a non-blank reason.

---

### 2. A schema entry — `tools/check/schema/profile-dependents.txt`, `schema/profile-discharge.txt`

**Analog:** `tools/check/schema/profile.txt` (whole, 26 lines) for the directive grammar;
`tools/check/schema/claim.txt` for an `array`-mode record with a per-row `id`.

`schema/profile.txt` (whole):

```
# Profile record (D-10). Records are the members of fields; ids are field paths.
file data/profiles/intv-2609-ntsc-family-p1.json
topkeys schema_version id selected_by note fields
top schema_version NUMBER
top id STRING
top selected_by STRING
top note STRING
top fields OBJECT
members fields
inventory data/expected/profile-fields.ids
keys value tag cite conflict resolving_evidence revisit_trigger decision note
req value STRING|NUMBER|OBJECT|ARRAY
...
nonblank value
enumfrom tag data/tiers.json source_authority_tags id
match conflict ^C[0-9]+$
when tag=unknown-default-chosen nonblank resolving_evidence
hook profile
```

`schema/claim.txt` (the `array`-mode shape to copy):

```
file data/claims.json
topkeys schema_version note claims
top claims ARRAY
array claims
idkey id
inventory data/expected/claims.ids
keys id statement profile tier artifact depends_on standing note
req id STRING
...
match id ^CL-[0-9][0-9][0-9][0-9]$
enumfrom tier data/tiers.json evidence_tiers id
hook claim
```

Directive grammar is fixed by `records.cmake:36-100`: `file`, `topkeys`, `keys`, `top`, `array`|
`members`, `idkey`, `inventory`, `hook`, and the rule verbs `req|nonblank|match|enumfrom|when`. Any
other first token is `<kind>-schema`. A schema needs `file`, `array|members`, and (`array` mode only)
`idkey` (`records.cmake:100-102`).

**Do not** put the `not-applicable: <reason>` rule here: a `match` regex that accepts the prefix also
accepts a blank reason, and a `-format` token proves the wrong half.

---

### 3. A multi-kind step loop — `tools/check/steps/profile.sh`

**Analog:** `tools/check/steps/vocab.sh:7-18` (the committed two-kind precedent):

```sh
rc=0
tags=0
tiers=0
for kind in tags evidence-tiers; do
  out=$(cmake -DROOT="$ROOT" -DKIND="$kind" -P "$CHECK_DIR/records.cmake" 2>&1) || rc=1
  printf '%s\n' "$out"
  n=$(printf '%s\n' "$out" | sed -n "s/^-- $kind pass records=\([0-9][0-9]*\).*/\1/p")
  [ -n "$n" ] || rc=1
  if [ "$kind" = tags ]; then tags=$n; else tiers=$n; fi
done
[ "$rc" -eq 0 ] || exit 1
printf -- '-- vocab pass tags=%s tiers=%s\n' "$tags" "$tiers"
```

**Second analog, the stats-splice** (`tools/check/steps/sources.sh:69-72`) — needed because the new
kinds print several stats each and a hand-copied token list rots:

```sh
out=$(cmake -DROOT="$ROOT" -DCHECK_DIR="$CHECK_DIR" -P "$CHECK_DIR/sources-ledger.cmake" 2>&1) || rc=1
printf '%s\n' "$out" | grep -v '^-- sources-ledger pass '
lstats=$(printf '%s\n' "$out" | sed -n 's/^-- sources-ledger pass //p')
```

`profile.sh` today is 7 lines and streams `cmake ... 2>&1` with **no capture** (`steps/profile.sh:1-7`):

```sh
cmake -DROOT="$ROOT" -DKIND=profile -P "$CHECK_DIR/records.cmake" 2>&1
```

Copy from `vocab.sh`: the `|| rc=1` capture, the `[ -n "$n" ] || rc=1` guard on **every** parsed
stat, the `[ "$rc" -eq 0 ] || exit 1`, and the single final `printf -- '-- profile pass …'`.
Copy from `sources.sh`: `grep -v '^-- <sub-kind> pass '` on each sub-kind's output and a whole-stats
splice. Do **not** copy `vocab.sh`'s bare `printf '%s\n' "$out"` for a sub-kind whose name differs
from the step's: the sub-kind pass line must be filtered, or the step's own output carries three
`pass` lines.

Order constraint: the vocabulary limb runs **first** (so an absent/empty ledger cannot skip it), but
all stats accumulate in shell variables and one `printf` emits the merged line **last**, with the
three vocabulary tokens at the end (A-25-04).

---

### 4. A count pin and its refusals — `data/expected/profile-vocab-count.ids`

**Analog:** `data/expected/important-gates-count.ids` (whole) + `tools/check/steps/important-gates.sh:249-262`
and `:303-311`.

`data/expected/important-gates-count.ids` (tail; the header is 20 lines of why):

```
gates 162
lines 439
```

The reading limb (`important-gates.sh:249-262`):

```sh
cnt="$exp/important-gates-count.ids"
cntok=0
: > "$tmp/count.raw"
if [ ! -f "$cnt" ]; then
  printf 'important-gates-count-inventory-missing %s\n' \
    "data/expected/important-gates-count.ids" >> "$find"
else
  awk '/^#/ { next } NF { print $1, $2 }' "$cnt" > "$tmp/count.raw"
  if [ ! -s "$tmp/count.raw" ]; then
    printf 'important-gates-count-inventory-missing %s\n' \
      "data/expected/important-gates-count.ids (no row)" >> "$find"
  else
    cntok=1
  fi
fi
```

The comparison limb (`important-gates.sh:303-310`) — one refusal per token, both numbers printed:

```awk
if (cntok == 1) {
  if (!("gates" in want)) bad("important-gates-count-missing", "gates")
  else if (want["gates"] != ngates) \
    bad("important-gates-count-stale", "gates (printed " ngates ", expected " want["gates"] ")")
  if (!("lines" in want)) bad("important-gates-count-missing", "lines")
  else if (want["lines"] != lines) \
    bad("important-gates-count-stale", "lines (printed " lines ", expected " want["lines"] ")")
}
```

Copy the **whole** shape: `<token> <n>` two-column file with a `#` header; `-inventory-missing`
refused once when the file is absent **or** holds no row; `-missing` per absent token; `-stale` with
`(printed <p>, expected <e>)`. CONTEXT's two tokens plus A-25-03's third are exactly this triple.
Write the file's header as prose that names *why* it exists (the `important-gates-count.ids` header
records the measured defect that made it necessary) — and recompute the numbers from the tree, never
increment them.

---

### 5. An inventory with both-way set equality — `lib.cmake` `read_ids` + `records.cmake`

**Analog:** `tools/check/lib.cmake:75-117` (the reader) and `tools/check/records.cmake:313-327` (the
comparison).

`read_ids` (`lib.cmake:75-117`, abridged to its refusal surface):

```cmake
function(read_ids out relpath kind)
  set(${out} "" PARENT_SCOPE)
  set(f "${ROOT}/${relpath}")
  if(NOT EXISTS "${f}")
    gate_fail(${kind}-inventory-missing "${relpath}")
    return()
  endif()
  file(READ "${f}" txt)
  gate_lines(lines "${txt}")
  ...
    if(l MATCHES "^#allow-empty:[ \t]*[^ \t]")
      set(allow TRUE)
      continue()
    endif()
  ...
  list(LENGTH ids total)
  if(total EQUAL 0)
    if(NOT allow)
      gate_fail(${kind}-inventory-empty "${relpath}")
    endif()
    return()
  endif()
  list(SORT ids)
  set(uniq ${ids})
  list(REMOVE_DUPLICATES uniq)
  list(LENGTH uniq nuniq)
  if(NOT nuniq EQUAL total)
    gate_fail(${kind}-inventory-duplicate "${relpath}")
  endif()
  set(${out} "${uniq}" PARENT_SCOPE)
endfunction()
```

The both-way comparison (`records.cmake:313-327`):

```cmake
# ---- inventory (exact set, order-independent, sorted output) ----
if(NOT INV_FILE STREQUAL "")
  read_ids(inv "${INV_FILE}" ${KIND})
  list(SORT rec_ids)
  foreach(x IN LISTS inv)
    if(NOT "${x}" IN_LIST rec_ids)
      gate_fail(${KIND}-id-missing "${x}")
    endif()
  endforeach()
  foreach(x IN LISTS rec_ids)
    if(NOT "${x}" IN_LIST inv)
      gate_fail(${KIND}-id-extra "${x}")
    endif()
  endforeach()
endif()
```

Both new schemas name `inventory` and get this limb for free. `read_ids` appends **whole lines**, so
it reads `profile-dependents.ids` and `discharge-rules.ids` (one id per line) and must **not** be
used for the two `<word> <meaning>` vocabulary files.

---

### 6. A denotation pin — `tools/check/profile-vocab.cmake`

**Analog:** `tools/check/sources-ledger.cmake:1003-1010` (the list) and `:1054-1066` (the refusal).

```cmake
# Each word's DENOTATION, pinned as "<word>|<admissibility>|<read_disposition>", the second field
# empty for a word the table states as one value (REVIEW L-06, 21-VALIDATION G-05, SECURITY.md F-05).
# Membership in the two vocabularies cannot see a word re-pointed at ANOTHER WORD's legal pair:
# rewriting `read-decides: admissible + read-allowed-local-cache` to `admissible + not-held` left the
# limb green at ledger-vocab=7/7, so the CONTEXT decision's stated purpose -- "so no committed case
# citing an old word is silently re-pointed" -- was not sampled at all.
set(VOCAB_PAIRS
  "refused-tier|inadmissible-tier|"
  "refused-project-own|not-a-document|"
  "refused-rights|inadmissible-rights|"
  "not-held|unreachable|not-held"
  "held-unread|admissible|not-held"
  "read-partial|admissible|read-allowed-local-cache"
  "read-decides|admissible|read-allowed-local-cache")
```

The lookup + refusal (`sources-ledger.cmake:1052-1066`):

```cmake
    set(want_pair "")
    foreach(p IN LISTS VOCAB_PAIRS)
      string(FIND "${p}" "|" b1)
      string(SUBSTRING "${p}" 0 ${b1} pw)
      if(pw STREQUAL w)
        math(EXPR b2 "${b1} + 1")
        string(SUBSTRING "${p}" ${b2} -1 want_pair)
        break()
      endif()
    endforeach()
    if(want_pair STREQUAL "" OR NOT "${a}|${r}" STREQUAL "${want_pair}")
      gate_fail(source-ledger-vocab-denotation "${w}")
      continue()
    endif()
```

Reuse the **shape**, not the file: a `"<word>|<meaning>"` list in `profile-vocab.cmake`, a
`want_pair` lookup by word, and three refusals in this order — `-pair` (word not in the list),
`-denotation` (stored meaning ≠ the meaning that word denotes), `-missing` (a listed word absent from
the file). The `continue()` after each refusal is load-bearing: one word fires one token.

The once-per-defect missing-file precedent is `sources-ledger.cmake:1074-1081`:

```cmake
set(nvocab 0)
# A missing page is refused once, by name (source-ledger-vocab-missing); reporting all seven words as
# absent from a page that is not there would name that one defect seven more times.
if(EXISTS "${ROOT}/${VOCAB_PAGE}")
  foreach(w IN LISTS VOCAB_WORDS)
    if("${w}" IN_LIST vocab_seen)
      math(EXPR nvocab "${nvocab} + 1")
    else()
      gate_fail(source-ledger-vocab "${w}")
    endif()
  endforeach()
endif()
gate_stat(ledger-vocab "${nvocab}/7")
```

**Arithmetic (no `math(EXPR)` comparison — it is a syntax error in this tree):**

```cmake
set(den_n ${napp})                 # numerator = the weaker vocabulary
if(ndis LESS den_n)
  set(den_n ${ndis})
endif()
set(den_d ${pin_app})              # denominator = the STORED pin, never list(LENGTH)
```

`profile-vocab.cmake` is a **script**, not a kind: it takes `-DROOT` and `-DCHECK_DIR`, includes
`lib.cmake`, prints refusal lines, and **must not print a pass line** (only `profile.sh` does). Its
`gate_finish` is therefore replaced by "emit the three values, exit non-zero on any failure" — the
simplest faithful form is to `message(STATUS "applicable-vocab=… discharge-vocab=… denotation=…")`
and `message(FATAL_ERROR)` on failure, or to print the three values and let `profile.sh` parse them.
Whichever is chosen, the three values must be parseable by a `sed -n 's/^applicable-vocab=…'` and
must be non-empty (see Convention C3).

---

### 7. An in-step selftest case — `tools/check/steps/sources.sh` + `sources-selftests.ids`

**Analog:** `tools/check/steps/sources.sh:142-146` (the harness signature), `:780-850` (the run +
pass branch), `:853-877` (the inventory loop and merged line).

The harness (`sources.sh:142-146`):

```sh
selftest_case() {
  _c=$1
  _d="$tmp/self/$_c"
  _t="$_d/tree"
  mkdir -p "$_t/data/sources" "$_t/data/expected" "$_t/data/rights" "$_t/data/stic" \
    "$_t/docs/stic" || return 1
```

The pass branch (`sources.sh:820-849`) — **this is the shape the two FIFO cases need**, because both
are cases whose finding is a *passing* run with a new stat:

```sh
  case $_c in
    ledger-good|verdict-prints-rule-stat)
    if [ "$_lrc" -eq 0 ] && [ "$_rrc" -eq 0 ] && [ "$_vrc" -eq 0 ] && [ "$_src" -eq 0 ] \
      && [ "$_stc" -eq 0 ] && grep -q '^-- sources-ledger pass ' "$_d/out"; then
      # verdict-prints-rule-stat is the constructed correct example for the NEW count: passing is not
      # enough, the derived number must be the one the tree holds.
      if [ "$_c" = verdict-prints-rule-stat ] \
        && ! grep -q -E '^-- sources-stats pass .*prints-rule=1' "$_d/out"; then
        printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
          "the derived prints-rule count was not 1 on a tree holding one"
        return 1
      fi
      return 0
    fi
    printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
      "the constructed correct tree did not pass (ledger rc=$_lrc records rc=$_rrc verdict rc=$_vrc second rc=$_src)"
    return 1
    ;;
  esac
```

and the non-pass branch (`sources.sh:842-849`) — the rule a new case must not break:

```sh
  if [ "$_lrc" -eq 0 ] && [ "$_rrc" -eq 0 ] && [ "$_vrc" -eq 0 ] && [ "$_src" -eq 0 ] \
    && [ "$_stc" -eq 0 ]; then
    printf -- '-- FAIL sources-selftest-%s: %s\n' "$_c" \
      "the mutated tree still passed (ledger rc=$_lrc records rc=$_rrc verdict rc=$_vrc stats rc=$_stc)"
    return 1
  fi
```

The inventory loop (`sources.sh:853-877`):

```sh
if [ -f "$ROOT/data/expected/sources-selftests.ids" ]; then
  awk '/^#/ { next } NF { print $1 }' "$ROOT/data/expected/sources-selftests.ids" \
    > "$tmp/selftest.names"
else
  : > "$tmp/selftest.names"
fi
if [ ! -s "$tmp/selftest.names" ]; then
  printf -- '-- FAIL sources-selftest-missing: %s\n' data/expected/sources-selftests.ids
  rc=1
else
  while IFS= read -r _case; do
    st_total=$((st_total + 1))
    if selftest_case "$_case"; then
      st_ok=$((st_ok + 1))
    else
      rc=1
    fi
  done < "$tmp/selftest.names"
fi
[ "$rc" -eq 0 ] || exit 1
[ -n "$sstats" ] && [ -n "$cstats" ] && [ -n "$lstats" ] && [ -n "$rstats" ] || exit 1
printf -- '-- sources pass %s %s %s %s sources-selftest=%s/%s\n' \
  "$sstats" "$cstats" "$lstats" "$rstats" "$st_ok" "$st_total"
```

`data/expected/sources-selftests.ids` header (first 7 lines) is the model for the appended lines:

```
# Owning plan 21-01 (ORACLE-01, GUARDRAILS-v0.5 W11): the in-step selftest cases of the sources
# step, one case name per line. Read by tools/check/steps/sources.sh, which refuses a name it does not
# know (sources-selftest-missing) and prints sources-selftest=<ok>/<total> on its pass line.
# Each case builds a synthetic minimal tree under the step's own temp directory and runs only
# sources-ledger.cmake and records.cmake on it, never the step itself. selftests=5.
```

Copy: append **two** case names (`sources-ledger-fifo-refused`, `sources-ledger-fifo-regular-not-refused`)
plus a `#` comment naming the owning plan and what each proves; add both names to the pass-branch
`case` list at `sources.sh:820`; assert the stat with an independent grep, never an order-dependent
regex (the stat order is whatever `gate_stat` call order produces).

The harness already creates `$_t/data/rights/` (`sources.sh:144`), which is why F-12 needs no new
control directory and no new tree builder.

**Bound:** `sources.sh` has no timeout anywhere. Copy the `run_limited` **shape** from
`tools/check/steps/c-faults.sh:141-167` (background `sleep` + `kill -TERM`, `.armed` marker so `dash`
cannot drop the stop), applied only to the two FIFO cases, and refuse by name when it fires.
`timeout(1)` is refused: it is `/opt/homebrew/bin/timeout` on this host, not macOS base.

---

### 8. A consolidated control — `tools/check/controls/profile-vocab-discharge/`, `…/profile-dependents-rights/`

**Analog:** `tools/check/controls/claims-handoff-artifact/` (the 8-token EXPECT precedent) and
`tools/check/controls/profile-blank-value/` (the profile-record overlay shape).

Directory shape (every control has exactly these members, `run-controls.sh:160-163`):

```
tools/check/controls/profile-blank-value/
  CHECK                     # one line: the step name
  EXPECT                    # one fixed-string token per line; every line must appear
  FORBID                    # optional; no line may appear
  MAKE                      # optional; write/delete/empty/rename/symlink/crlf/bom/... verbs
  overlay/                  # optional; copied over _good/tree
```

`claims-handoff-artifact/CHECK` + `EXPECT` (8 tokens, the measured cap):

```
claims
```
```
FAIL claim-handoff-artifact: CL-0001
FAIL claim-handoff-artifact: CL-0002
...
FAIL claim-handoff-artifact: CL-0008
```

`profile-blank-value/EXPECT` (the one-token shape a refusal-only control uses):

```
FAIL profile-blank: model/value
```

`profile-blank-value/overlay/data/profiles/intv-2609-ntsc-family-p1.json` shows the overlay idiom: a
**whole-file** replacement of the record, not a patch.

`claims-handoff-artifact/MAKE` shows the assembly idiom when a fixture cannot be committed:

```
# Every cited target must EXIST, so claim-dangling-path cannot fire and only the handoff predicate
# can. Two are assembled at run time rather than committed: a `.wav`/`.ppm` is binary by name
# (tools/check/binary-ext.txt) and would drag a rights row into the files step, and a `Build/` path
# would be a case-variant duplicate of `build/` in the repository.
write out/x.wav x
write out/x.ppm x
symlink x build
```

`apply_make`'s verb list is fixed (`run-controls.sh:100-150`): `delete empty write rename symlink
crlf bom nonascii homepath secret password binary highbytes nul scratchpath credential email`. There
is **no** `mkfifo` verb — which is the mechanical reason F-12 is an in-step selftest and not a
control.

The two rules a new control must satisfy (`run-controls.sh:210-236`): no blank EXPECT line
(`control-expect-blank`), and the step must exit **non-zero** (`control-exit-zero`). A control can
never assert a pass line.

---

### 9. A stat-before-read helper — `sources-ledger.cmake`'s `data/rights/` reader

**Analog:** `tools/check/lib.cmake:119-135` (`read_record_file`) — the only stat-before-read in the
tree:

```cmake
# Record file: must exist, be non-empty and parse as JSON. Empty result on failure.
function(read_record_file out relpath kind)
  set(${out} "" PARENT_SCOPE)
  set(f "${ROOT}/${relpath}")
  if(NOT EXISTS "${f}")
    gate_fail(${kind}-file-missing "${relpath}")
    return()
  endif()
  file(SIZE "${f}" sz)
  if(sz EQUAL 0)
    gate_fail(${kind}-file-empty "${relpath}")
    return()
  endif()
  file(READ "${f}" doc)
  ...
```

**The unbounded reader it replaces** (`sources-ledger.cmake:758-773`) — the shape **not** to copy:

```cmake
function(ledger_json_field out path key)
  set(v "MISSING")
  if(EXISTS "${path}")
    file(READ "${path}" doc)
```

`if(EXISTS)` is TRUE for a FIFO; `file(READ)` blocks on one. The fix is one classification consumed by
both limbs:

- build `right_readable` / `right_refused` once, right after
  `ledger_first_fields(rights_ids "data/expected/rights.ids")` (`sources-ledger.cmake:840`);
- `file(SIZE)` per globbed entry (bare stat, returns `0` on a FIFO without blocking);
- only when a zero-size entry exists, **one** `execute_process(sh -c 'test -f …')` classifies the
  candidates (`test -f` is true only for regular files and follows symlinks);
- a refused entry is named (`message(STATUS "source-ledger-fifo-refused: ${rel}")`, no `FAIL` prefix)
  and counted (`gate_stat(fifo-refused "<n>")`), and never enters the readable set;
- the **forward** limb (`sources-ledger.cmake:854-864`) tests
  `NOT EXISTS ... OR NOT ... IN_LIST right_readable` so a FIFO shadowing a frozen slug lands on the
  existing `source-ledger-rights-not-clearable` token;
- the **reverse** limb (`sources-ledger.cmake:889-904`) iterates `right_readable` instead of
  re-globbing — one glob, one stat pass, one classification.

Liveness: `rights-joined` (`gate_stat` at `:908`) must be unmoved beside `fifo-refused=1`.

Note the **carrier** (A-25-06): `sources.sh:70-71` filters `^-- sources-ledger pass ` and splices
`lstats` onto `-- sources pass`. So `-- sources-ledger pass … fifo-refused=1` is the
direct-invocation form and `-- sources pass … fifo-refused=1` is the gate-log form; both are printed
from the same `gate_stat`. The verify block must name which line it greps.

---

## Conventions That Constrain the Copy

**C1 — Token naming.** `<owner>-<what>: <detail>`. The leading segment names the **mechanism that
owns the refusal**, not the schema kind: `profile-tier5-only: <field>` (kind `profile`),
`source-candidates-unknown-class: <id>/<class>` (kind `source-candidates`),
`source-ledger-vocab-denotation: <word>` (script `sources-ledger.cmake`). Consequences the new code
must respect:

- `records.cmake` emits `<kind>-id-missing` / `<kind>-id-extra` from the schema's `inventory`
  directive (`records.cmake:319-324`). The **derived-set** comparison is a different question and
  must carry its own prefix — `discharge-rules-id-missing` / `-id-extra` — or two distinct findings
  print the same token.
- A refusal that names a **row and column** uses `<row>/<column>` (`profile-blank: model/value`);
  one that names a **rule and pointer** uses `<rule>/<pointer>`; one that names only the offending
  value uses just the value.
- Detail text carries the numbers when a comparison failed:
  `(printed <p>, expected <e>)`. Never a bare "mismatch".

**C2 — Stat naming.** `key=value`, lower-case, hyphenated; a fraction is `a/b`
(`ledger-vocab=7/7`, `records=155`, `unknown-fields=48`, `rights-joined=9`). Stats are appended by
`gate_stat` in call order and joined with spaces by `gate_finish` (`lib.cmake:35-45`); therefore
`records=` prints **before** any hook stat, because `records.cmake:329` calls `gate_stat(records)`
before `hook_finish`. The frozen `-- profile pass records=155 fields=155 unknown-fields=48` order is
a consequence of that, not a convention anyone chose. New stats append **after** the frozen prefix
and **before** the three vocabulary tokens (A-25-04).

**C3 — An empty stat is a failure, not agreement.** `vocab.sh:14` (`[ -n "$n" ] || rc=1`) and
`sources.sh:876` (`[ -n "$sstats" ] && … || exit 1`) are the two committed guards. Every parsed stat
in the new `profile.sh` needs one, or a renamed stat prints `applicable-vocab=` on a line that still
exits 0.

**C4 — Comment header shape.** Every checker file opens with `# SPDX-License-Identifier: MIT`, then a
title line naming the owning plan / requirement / guardrail, then a `# Failure tokens:` block with
one token per line **and its meaning in parentheses**, then `# Stats:` with each stat and how it is
derived. See `kinds/profile.cmake:1-6`, `kinds/source-candidates.cmake:1-16`,
`sources-ledger.cmake:1-40`. A token added to the code but not to the header is a documentation
defect of the same class as a quoted count.

**C5 — `gate_fail` / `gate_stat` / `gate_incr` usage.** `gate_fail` may be called anywhere;
`gate_incr` in `hook_record` per counted fact; `gate_count` + `gate_stat` in `hook_finish`;
`gate_finish` **exactly once**, at the end (called by `records.cmake:333` for kinds, and by the script
itself for a `cmake -P` checker). Refusals are `message(STATUS "FAIL <token>: <detail>")` and are
never word-wrapped. Every informational `message(STATUS …)` must be emitted **before**
`gate_finish`, or the pass line is not last (`pass-line.sh:19-25`, exit 2).

**C6 — `#allow-empty: <reason>`.** `lib.cmake:88-92`: the escape for a legal empty inventory; the
regex `^#allow-empty:[ \t]*[^ \t]` requires a **non-blank reason**, and the line is skipped rather
than treated as an id. `data/expected/cp1610-skips.ids:2` is the shortest committed example
(`#allow-empty: no expected skips (A-05)`). A-25-05 requires exactly this on
`data/expected/profile-dependents.ids`.

**C7 — `_good/tree` obligations.** `run-controls.sh:155-158` copies `_good/tree` and runs the whole
step on it for every distinct `CHECK`; `good_one` requires rc 0 **and** the pass line last
(`run-controls.sh:176-192`). Therefore every `data/` and `data/expected/` file the new limbs read
must land in `_good/tree` **byte-identical in the same commit** — including, if the derivation reads
prose, `_good/tree/.planning/ops/GUARDRAILS-v0.6.md` (A-25-02).

**C8 — Where a new control's id line goes.** Into a file under `data/expected/controls/`, first
column. The `profile` step's existing controls live in `data/expected/controls/skeleton.ids` (the
`profile-*` block, lines 7-16, alongside `integrity-*` and `vocab-*`), so the two new ids append
there. The inventory and the directory set are compared **both ways**
(`run-controls.sh:289-298`): a listed id with no directory is `control-inventory-orphan`, a directory
with no listed id is `control-not-in-inventory`. `controls=418` is **not** pinned by a count file —
it is that set equality — so I13's `controls=418→423` is a derived figure, never a number to edit.

**C9 — Registry rows.** `data/expected/important-gates.ids`, four columns
`<gate> <fault|control|mutant> <id> <REQ>`, appended at the **end** (`important-gates.sh:285-292`,
and the toy registry's own header says why: two controls' EXPECTs name a line number). The
mechanism column must resolve (`important-gates.sh:246-251`): `control <id>` from
`data/expected/controls/*.ids`, `mutant <id>` from one of the six in-step selftest inventories or a
`<suite>.judge|mutant.<slug>` test id, `fault <id>` from `data/expected/faults/*.ids`.
**Hard constraint on the research's 7-row proposal:** a `control` mechanism id costs a control
**directory** (C8's both-way equality), and CONTEXT caps this phase at **two** new controls — so the
five distinct `control` ids in `25-RESEARCH.md` §25-01 would need five directories. The rows must
therefore **reuse** the two consolidated control ids across gate names, or move a row to `mutant`
via an inventory line that is truthful for it. A gate name that covers another family's refusals is
an overstated registry (F-08's defect class) — so reuse the *id*, not the *name*.

**C10 — `TOOL-12` flips in the same commit as its rows.** The accepted-requirement set is derived
from `## Traceability` rows with `Complete` (`important-gates.sh:20-30`); a row naming `TOOL-12` while
the requirement is `Pending` is `important-gates-unknown-id`, and a `Complete` requirement with no
row is `important-gates-complete-uncovered`. The two toy requirement records and the eleven toy
registries move in that same commit, each count recomputed from its own tree.

---

## Divergences — What the New Code Must NOT Copy

| Do not copy | Where it lives | Why | Copy instead |
|---|---|---|---|
| `if(EXISTS …)` as a read guard | `sources-ledger.cmake:760` (`ledger_json_field`) | TRUE for a FIFO; `file(READ)` then blocks (`timeout 15` → rc 124) | `lib.cmake:126-129`'s `file(SIZE)`-first shape |
| A bare `not-applicable` grammar | `kinds/cp1610-row.cmake:43-47` (`^(not-applicable\|unsupported\|supported: .+)$`) | a bare token is a blank with decoration — the exact W23 defect | `not-applicable: <reason>` in the hook, reason from the vocabulary |
| A `match` regex for the prefixed value | the schema DSL | no negation; a format match accepts a blank reason and fires a `-format` token that proves the wrong half | the hook |
| `read_ids` for a two-column file | `lib.cmake:75-117` appends whole lines | `<word> <meaning>` would become one id `"core-read the-core…"` | `sc_first_fields` (`kinds/source-candidates.cmake:23-42`) — and do **not** add a second variant to `lib.cmake` |
| `sc_first_fields`' silent empty on a missing file | `kinds/source-candidates.cmake:26-28` | returns `""` with no refusal; harmless for a vocabulary that refuses a missing word by name, fatal for the count file | add `-count-inventory-missing` once (A-25-03), the `sources-ledger.cmake:1074-1081` precedent |
| `math(EXPR r "3 < 4")` | — | hard syntax error in this tree | `if(a LESS b)` / `if(a EQUAL b)` |
| Dispatching the kind on a zero-row record | `records.cmake:269-270` refuses `${KIND}-empty` | a Phase-25 ledger with `"dependents": []` would fail `profile-dependents-empty` on the declared opening state | drive the dispatch from `profile-dependents-open.ids`, not from the file |
| `vocab.sh`'s unfiltered `printf '%s\n' "$out"` | `steps/vocab.sh:12` | prints each sub-kind's own pass line; correct there only because no step is named `tags`/`evidence-tiers` | `sources.sh:70-71`'s `grep -v '^-- <sub-kind> pass '` + `lstats` splice |
| `profile.sh`'s current `cmake … 2>&1` with no capture | `steps/profile.sh:7` | the merged line cannot be last if sub-kind output streams through unfiltered | capture, accumulate, one final `printf` |
| A hand-copied token list for an inner line's stats | — | `STATE.md:906` records exactly this defect for the `sources` step's header | splice the whole stats suffix |
| A `control` row for every refusal token | `25-RESEARCH.md` §25-01's 7-row table | each `control` id costs a directory (`run-controls.sh:289-298`); the cap is two | reuse the two consolidated control ids across gate names (C9) |
| A control asserting a pass line or a new stat | `run-controls.sh:236` (`control-exit-zero`) | a control must exit non-zero | an in-step selftest case in the pass branch (`sources.sh:820-838`) |
| An `mkfifo` control | `run-controls.sh:100-150` has no such verb | a FIFO cannot be committed and no MAKE verb builds one | the in-step selftest (`sources.sh:142`) |
| An unbounded FIFO case | `sources.sh` has no timeout anywhere | a regression hangs the gate; the only backstop is CI's `timeout-minutes: 5` | `c-faults.sh:141-167`'s `run_limited` shape |
| `timeout(1)` as the bound | `/opt/homebrew/bin/timeout` | not macOS base; the local fast path would depend on homebrew coreutils | the POSIX `sleep`+`kill -TERM` shape |
| A new top key on the profile record | `data/profiles/intv-2609-ntsc-family-p1.json` | 17 committed control overlays replace the whole file; a new key touches every one | `data/discharge.json`, a `data/`-root record (`data/claims.json` shape) |
| Any file under `data/profiles/` | I12 | `data/profiles/` gains exactly `predictions/` and `measurements/`, and no file, this phase | — |
| A quoted count in prose or a comment | `_good/tree/…/important-gates-count.ids` header says "57 rows over 53 names" while the file says `gates 54 lines 58` | quoted counts rot | recompute with `awk` from the file, command beside the number |
| A sorted insertion into the registry or an overlay's registry | `important-gates-bad-req-phase5/EXPECT` = `FAIL …: line 19` | two controls' EXPECTs name a line number | append at the END |

---

## Shared Patterns

### Refusal-only token surface
**Source:** `kinds/source-candidates.cmake:180-260` (the ordered per-row rule sequence with early
`return()`), `kinds/profile.cmake:15-20`.
**Apply to:** both new hooks. Order the per-row rules so the token that fires is the intended one;
`return()` after a refusal that makes the remaining rules meaningless (a row that is `none` cannot
also be `unregistered`).

### Cross-file id membership with a cached read
**Source:** `kinds/source-candidates.cmake:45-72` (`sc_classes`, `sc_deciding_tiers`,
`sc_authority_tags`) and `:86-140` (`sc_registry_read`).
**Apply to:** the vocabulary files, the applicability word list, `important-gates.ids` (the `gate`
resolver), `data/expected/rights.ids`. One global property per file plus one `_SET` marker, so a
21-row record does not parse `important-gates.ids` 21 times.

### Derived set compared both ways to a committed inventory
**Source:** `steps/important-gates.sh:20-30` (the derivation rule, in prose) and `:279-300` (the
comparison with per-direction tokens).
**Apply to:** `data/expected/discharge-rules.ids` — the derivation command, its output count at the
plan's start commit, and the both-way run must all be printed, or a hand-picked subset can pass.

### Two-limb self-consistency
**Source:** `steps/sources.sh:766-790` (one constructed tree, four checkers run on it, five rcs) and
`:820-849` (one pass branch and one fail branch).
**Apply to:** every new refusal — a clean row beside the doctored row, in the same case, so a limb
that refuses everything is itself refused.

### Frozen prefix, appended tokens
**Source:** `steps/sources.sh:877` (four spliced stat strings then `sources-selftest=ok/total`) and
`steps/vocab.sh:18`.
**Apply to:** `-- profile pass`. The first three tokens are frozen; new stats append; the three
vocabulary tokens are last.

---

## No Analog Found

| File | Role | Data Flow | Reason |
|---|---|---|---|
| `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` | mirror | file-I/O | `_good/tree` has no `.planning/ops/` directory today, so there is no copy to imitate. A-25-02 fixes it as a **byte-identical** copy rather than a third toy mirror (a toy copy would have no `control-toy-drift` coverage). The residual — a doctored pair could agree — is an accepted limitation to record in the phase record, the property the two toy requirement records already have. |
| `data/expected/profile-dependents-open.ids` (as a *kind* of pin) | pin | file-I/O | no committed pin declares an **absent-or-zero row state and is driven by the pin rather than by the file**. Closest shape is `important-gates-count.ids` (C4/§4); the *dispatch rule* is new and must be stated in the plan, not inferred. |

---

## File-by-File Change Table

Every file Phase 25 is likely to touch, with the analog it follows. "Recompute" means the number is
derived by a command at the plan's start commit and printed with the sha.

| # | File | New/Mod | Analog it follows | Note |
|---|---|---|---|---|
| 1 | `data/expected/profile-applicability.ids` | new | `data/expected/source-classes.ids` (header + one row per line) | 3 rows, `<word> <meaning>`; header names the state each word asserts |
| 2 | `data/expected/profile-discharge.ids` | new | same | 3 rows; header names `gated`/`review-discharged` as **non-tokens** (the W22.1 mapping line) |
| 3 | `data/expected/profile-vocab-count.ids` | new | `data/expected/important-gates-count.ids` | `applicable-vocab 3` / `discharge-vocab 3` |
| 4 | `data/expected/profile-dependents-open.ids` | new | `data/expected/important-gates-count.ids` | `rows 0` / `until phase-26-freeze`; shape is Claude's Discretion |
| 5 | `data/expected/profile-dependents.ids` | new | `data/expected/cp1610-skips.ids` (`#allow-empty:`) | empty body + declared reason (A-25-05) |
| 6 | `data/expected/discharge-rules.ids` | new | `data/expected/source-classes.ids` | derived set, both-way compared; `W14′`'s prime kept verbatim (non-ASCII, recorded) |
| 7 | `data/profile-dependents.json` | new | `data/claims.json` (`schema_version` + `note` + array) | absent in Phase 25; the pin declares it |
| 8 | `data/discharge.json` | new | `data/discrepancies.json` | 21 rows (A-25-01) with real pointers |
| 9 | `tools/check/profile-vocab.cmake` | new | `tools/check/sources-ledger.cmake:1-40,1003-1010,1054-1081` | script, not a kind; prints three values, **no** pass line |
| 10 | `tools/check/schema/profile-dependents.txt` | new | `tools/check/schema/profile.txt` + `claim.txt` | `array` mode, `idkey`, `inventory`, `hook` |
| 11 | `tools/check/schema/profile-discharge.txt` | new | `tools/check/schema/claim.txt` | same; **no** `match` for the pointer grammar |
| 12 | `tools/check/kinds/profile-dependents.cmake` | new | `kinds/profile.cmake` + `kinds/source-candidates.cmake:23-72` | Q1 + W18.1's two refusals + consulted count |
| 13 | `tools/check/kinds/profile-discharge.cmake` | new | `kinds/source-candidates.cmake:45-140,180-260` | W22's three refusals + derived set + debt pair + review resolver |
| 14 | `tools/check/controls/profile-vocab-discharge/{CHECK,EXPECT,overlay/}` | new | `controls/claims-handoff-artifact/` (8 tokens) | `CHECK=profile`; one overlay doctors vocabulary + ledger + discharge record |
| 15 | `tools/check/controls/profile-dependents-rights/{CHECK,EXPECT,overlay/}` | new | `controls/profile-blank-value/` | 2 ledger rows + `frame 42` + a 64-hex cell |
| 16 | `data/expected/controls/skeleton.ids` | mod | itself, `profile-*` block (lines 7-16) | append the two control ids |
| 17 | `tools/check/steps/profile.sh` | mod | `steps/vocab.sh:7-18` + `steps/sources.sh:69-72` | vocab first, three kinds, one merged line, `[ -n ]` guard per stat |
| 18 | `tools/check/sources-ledger.cmake` | mod | `lib.cmake:119-135` | one classification before both limbs; `fifo-refused=` stat |
| 19 | `tools/check/steps/sources.sh` | mod | itself `:142`, `:820-849`, `:853-877` | 2 pass-branch cases + the `run_limited` bound |
| 20 | `data/expected/sources-selftests.ids` | mod | itself | append 2 case names + a `#` comment |
| 21 | `data/expected/important-gates.ids` | mod | itself (append at END) | rows under the fewest truthful gate names, ids reused per C9 |
| 22 | `data/expected/important-gates-count.ids` | mod | itself | `gates`/`lines` recomputed |
| 23-33 | 11 toy registries (`_good` + 10 overlays) | mod | themselves | append the toy `TOOL-12` line at the END |
| 34-43 | 10 toy count files | mod | themselves | each recomputed from its own tree |
| 44-45 | 2 toy requirement records | mod | themselves | one `TOOL-12 … Complete` traceability row each |
| 46 | `.planning/REQUIREMENTS.md` | mod | itself | `TOOL-12` → `Complete`, same commit as #21 |
| 47 | `tools/check/controls/_good/tree/data/**` (the new pins) | mod | `_good/tree/data/expected/` | byte-identical, same commit |
| 48 | `tools/check/controls/_good/tree/.planning/ops/GUARDRAILS-v0.6.md` | mod | **none** (A-25-02) | byte-identical copy; residual recorded |

Not touched, and provably so: `data/profiles/**` (I12), `steps=38` (no new step script),
`data/expected/profile-fields.ids` (155), `unknown-fields=48`, every golden/digest/snapshot literal,
the two frozen scoping files (INDEX rule 4), `.planning/ops/GUARDRAILS-v0.6.md` itself.

---

## Metadata

**Analog search scope:** `tools/check/{kinds,schema,steps,controls}/`, `tools/check/*.cmake`,
`tools/check/*.sh`, `data/expected/`, `data/*.json`, `.planning/ops/`.
**Files scanned:** 21 opened at file:line (every excerpt above), plus 14 inspected for shape only.
**Tracked-source gate:** 16/16 sampled analog paths return a non-empty `git ls-files -- <path>`;
no `.gsd/capabilities/**` mirror is named.
**Figures recomputed at mapping time** (HEAD `c0eee96f`): `profile` pass line; `gates=162 lines=439`
by the `awk` in §4; `controls=418` by `ls -d tools/check/controls/*/ | grep -v _good | wc -l`;
`sources-selftests=55` by `awk '!/^#/ && NF'`; `steps=38` by `ls tools/check/steps/*.sh`;
`data/rights/*.json`=21. None of these is quoted from CONTEXT or RESEARCH.
**Pattern extraction date:** 2026-11-29
