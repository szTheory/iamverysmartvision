#!/bin/sh
# SPDX-License-Identifier: MIT
# Step release-assets: the content-based release asset check stays alive in the gate (plan 08-01, D-32,
# threat T-08-02). tools/check/release-assets.sh is a library that judges the MEMBERS of a release
# archive, never its outer file name (binary-ext.txt lists gz and tar, so an outer-name rule would refuse
# the very .tar.gz assets); tools/release.sh runs it on the real assets at release time. This step
#   (a) scans every FILELIST path (the source archive of a release is git ls-files, which FILELIST equals
#       once everything is committed) for a last extension on tools/check/binary-ext.txt, and
#   (b) selftests the library on synthetic archives built under a temp dir with tar -czf. The cases are
#       exactly the names in data/expected/release-assets-selftests.ids (first token of each non-comment
#       line); a listed case this script does not know is a failure, so the inventory and the script
#       cannot drift apart silently. Every case but the positive cases must fail for its intended
#       token; outer-name-pass, version-agree-pass, changelog-section-pass, inner-pass and shipped-pass
#       are the positive cases and must exit 0:
#         source-extra-member   a member that is not in the list is reported by name
#         source-missing-member a listed path without a member is reported by name
#         install-extra-member  an extra library member in an install archive is reported by name
#         rom-member            a .rom member that the list itself names is still refused (the binary
#                               rule does not depend on the list)
#         so-member             a .so member that the list itself names is still refused, and refused for that
#                               reason alone (plan 15-02: the build-only host object is a non-member, so no
#                               host artifact can enter a release archive whatever the list says)
#         inspect-unlisted-member an extensionless bin/ivs-inspect member the list does not name is reported by
#                               name through the EXISTING extra-member limb (plan 18-02: the build-only inspection
#                               tool of TOOL-02 is a non-member too; the eleven-path inventory has no bin/ entry),
#                               and the case's negative limb requires that neither the binary-member rule nor the
#                               missing-member rule fired - the binary rule needs a dot in the base name, so a run
#                               that reported this member would have passed for a reason other than this one)
#         present-unlisted-member an extensionless bin/ivs-present member the list does not name is reported by
#                               name through the SAME extra-member limb (plan 23-02: the build-only presentation
#                               limb of TOOL-10 is a non-member too, and the eleven-path inventory has no bin/
#                               entry), and the case's negative limb requires that neither the binary-member rule
#                               nor the missing-member rule fired - for the reason inspect-unlisted-member states
#         outer-name-pass       a clean archive whose outer name is ivs-test.tar.gz passes
#       Three cases (plan 66-03, REL-03, T-66-06) judge the inner SHA256SUMS of the libretro player
#       asset, whose module is the one binary that must ship (the inner mode skips the binary rule):
#         inner-count           a SHA256SUMS with one line too few is refused as release-assets-inner-count
#         inner-digest          one altered digest is refused as release-assets-inner-digest, by name
#         inner-pass            a clean archive with a correct inner SHA256SUMS passes (the positive case)
#       Three cases (plan 68-03, SHIP-05, T-68-01) judge the optional source-root comparison: the
#       extracted members must equal the staging tree that produced the archive, byte for byte.
#         shipped-digest        one byte of the source root's module differs from the archive, refused
#                               as release-assets-shipped-digest by name
#         shipped-missing       the source root's module is absent, refused as
#                               release-assets-shipped-missing by name
#         shipped-pass          a clean install archive and its staged source root pass with
#                               members=2 shipped=2 (the positive case; install-mode extraction)
#       One case (plan 69-01, QUAL-01, T-69-02, T-69-03) folds the owner packet into this step rather
#       than a new gate step: `packet` runs tools/check/packet.sh over the fenced commands of
#       docs/handoffs.md H64-1 section against the ten-member pin and the .info pin, and its members=<m>
#       packet=<n> figure is appended to this step's pass line when the case ran. A scratch packet that
#       names a member outside the pin, omits the installer's --from or calls exec.bin optional is
#       refused by its own token, so the pin, the installer form and the firmware words cannot drift.
#       The same case (plan 76-02, LANE-02, T-76-07, T-76-10) runs tools/check/frontend-packet.sh a second time, on a
#       good lane result packet built from the pin's own rows and on failing stand-ins made from it by line number:
#       a home path, a 64-digit hex value, each digest-algorithm word (one in upper case), a .ivsc value, each
#       owner-media word, an extra key, a deleted line, a repeated line, an out-of-set value and the first coherence
#       row broken, each refused by its own token and field and never echoed; an empty packet (one missing-field
#       line per pin row), a reduced pin (unknown-field) and five inventory refusals (missing pin, lane pin and
#       packet, a directory as the pin, a pin row cut to one word; exit 2, role only). Seven lane limbs follow, every one
#       naming its frontend through IVS_RETROARCH (a missing path or a scratch witness script) with the confirmation
#       unset: CI refused, no-frontend with a packet that passes, an existing packet refused, a short asset directory
#       (module-not-staged), a packet directory inside the work tree (unsafe-output-path), owner-paused and no-display,
#       the last two proving the witness never ran. The case id, the pass line and the other limbs are unchanged.
#       Five cases (plan 08-02, D-30) judge the version and changelog modes on synthetic inputs, each
#       a header with the three IVS_API_VERSION defines plus a config version file with a
#       PACKAGE_VERSION line, or a CHANGELOG.md:
#         version-skew             a tag that differs from the header, and a package version that
#                                  differs from the header, are each reported with both values
#         version-tag-form         the tag v1.0 is refused for its form
#         version-agree-pass       tag, header and package all 0.1.0: passes (the positive case)
#         changelog-section-missing a CHANGELOG with only an Unreleased section has no 0.1.0 section
#         changelog-section-pass   a CHANGELOG with a section headed ## [0.1.0] - draft passes
#       A last case, readiness-selftest, is listed only in the real inventory (the toy tree has no
#       readiness script): it runs tools/release-readiness.sh --selftest and requires its last line
#       selftest 26/26; a missing script while the case is listed is release-selftest-missing. The count
#       is a literal on BOTH sides (plan 30-02, W28): the script prints "selftest <ok>/26" and this step
#       asserts the whole string, so a deleted case makes the tail 25/26 (the denominator is a literal,
#       not a count) and the step refuses - that is the anti-deletion guard for the seven history-range
#       cases and the rehearse-release-lines and rehearse-members-anchor cases (plan 68-02, SHIP-04;
#       plan 71-01) and the planning-state cases (plan 74-01, GATE-01, GATE-02) and the release-mode and
#       attestation and wiring cases (plan 74-03) and the gate-binding case (74 review WR-02), and no inventory line
#       is added for them because readiness-selftest already covers
#       every case inside the readiness script.
#   (c) holds the claim table of the release notes to the claim ledger (plan 08-02, D-27): when
#       CHANGELOG.md is in FILELIST, the lines strictly between the markers claims-table-begin and
#       claims-table-end must equal, byte for byte, the output of tools/check/claims-table.cmake on ROOT
#       (the table is rendered from data/claims.json, never typed), so a commit that changes
#       data/claims.json regenerates the table in the same commit; and when tools/release.sh is in
#       FILELIST but CHANGELOG.md is not, the release has no notes file.
# Reads ROOT, CHECK_DIR and FILELIST only. Every temp file is under one mktemp dir removed on exit.
# Tokens: release-assets-source-binary: <path>, release-assets-ext-list: <what>,
#   release-selftest-inventory: <what>, release-selftest-missing: <case>, release-selftest-<case>: <detail>,
#   release-changelog-claims-drift: CHANGELOG.md (the detail is markers when the marker pair is not exactly
#   one begin line followed by one end line), release-changelog-missing: CHANGELOG.md, and the tokens of
#   claims-table.cmake when it cannot render (release-claims-measured-hardware, release-claims-unreadable).
# Stats: release-selftest=<ok>/<total>.
LC_ALL=C; export LC_ALL
: "${ROOT:?ROOT is not set}"
: "${CHECK_DIR:?CHECK_DIR is not set}"
: "${FILELIST:?FILELIST is not set}"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/release-assets.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
rc=0
bad() { printf -- '-- FAIL %s: %s\n' "$1" "$2"; rc=1; }
helper="$CHECK_DIR/release-assets.sh"
inv="$ROOT/data/expected/release-assets-selftests.ids"
extfile="$CHECK_DIR/binary-ext.txt"

# (a) Tree-level scan: a FILELIST path whose last extension is on the binary list.
if [ ! -f "$extfile" ] || ! grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$extfile" | grep -q .; then
  bad release-assets-ext-list "binary-ext.txt"
else
  awk -v extfile="$extfile" '
    BEGIN {
      while ((getline l < extfile) > 0) {
        sub(/^[ \t]+/, "", l)
        if (l == "" || substr(l, 1, 1) == "#") continue
        sub(/[ \t].*$/, "", l)
        bin[tolower(l)] = 1
      }
      close(extfile)
    }
    {
      base = $0
      sub(/^.*\//, "", base)
      k = split(base, part, ".")
      if (k >= 2 && (tolower(part[k]) in bin)) print
    }' "$FILELIST" | sort > "$tmp/binhits"
  sed -n '1,20p' "$tmp/binhits" | while IFS= read -r p; do
    printf -- '-- FAIL release-assets-source-binary: %s\n' "$p"
  done
  [ -s "$tmp/binhits" ] && rc=1
fi

# (b) Selftest of the library.
# mkarch <case> <archive name> <prefix> <member>...: $tmp/<case>/<name> holds the members (one line of
# text each) under <prefix>/. COPYFILE_DISABLE keeps macOS tar from adding metadata members.
mkarch() {
  ma_case=$1
  ma_name=$2
  ma_prefix=$3
  shift 3
  ma_src="$tmp/$ma_case/src"
  mkdir -p "$ma_src/$ma_prefix" || return 1
  for ma_m in "$@"; do
    mkdir -p "$(dirname "$ma_src/$ma_prefix/$ma_m")" || return 1
    printf 'x\n' > "$ma_src/$ma_prefix/$ma_m" || return 1
  done
  (cd "$ma_src" && COPYFILE_DISABLE=1 tar -czf "../$ma_name" "$ma_prefix") > "$tmp/$ma_case/tar.out" 2>&1
}
# retar <case> <archive name> <prefix>: re-archive the case's staged tree after a mutation.
retar() {
  (cd "$tmp/$1/src" && COPYFILE_DISABLE=1 tar -czf "../$2" "$3") > "$tmp/$1/tar.out" 2>&1
}
# mkinner <case> <archive name> <prefix> <member>...: like mkarch, but writes a real inner SHA256SUMS
# over the given members (sorted, one line each) under <prefix>/, then archives. The case's list must
# name SHA256SUMS too, so the member-equality rule sees the same set.
mkinner() {
  mi_case=$1
  mi_name=$2
  mi_prefix=$3
  shift 3
  mi_src="$tmp/$mi_case/src"
  mkdir -p "$mi_src/$mi_prefix" || return 1
  for mi_m in "$@"; do
    mkdir -p "$(dirname "$mi_src/$mi_prefix/$mi_m")" || return 1
    printf 'x\n' > "$mi_src/$mi_prefix/$mi_m" || return 1
  done
  (
    cd "$mi_src/$mi_prefix" || exit 1
    printf '%s\n' "$@" | sort | while IFS= read -r mi_n; do
      [ "$mi_n" = SHA256SUMS ] || printf '%s\n' "$mi_n"
    done > "$tmp/$mi_case/names"
    set --
    while IFS= read -r mi_n; do set -- "$@" "$mi_n"; done < "$tmp/$mi_case/names"
    cmake -E sha256sum "$@"
  ) > "$mi_src/$mi_prefix/SHA256SUMS" || return 1
  retar "$mi_case" "$mi_name" "$mi_prefix"
}
# runlib <case> <mode> <archive name> <prefix> <list entry>...: runs the library on the archive of the
# case against a list of the entries; output in $tmp/<case>/lib.out, exit status in $lib_st.
runlib() {
  rl_case=$1
  rl_mode=$2
  rl_name=$3
  rl_prefix=$4
  shift 4
  : > "$tmp/$rl_case/list"
  for rl_e in "$@"; do printf '%s\n' "$rl_e" >> "$tmp/$rl_case/list"; done
  lib_st=0
  CHECK_DIR="$CHECK_DIR" sh "$helper" "$rl_mode" "$tmp/$rl_case/$rl_name" "$rl_prefix" "$tmp/$rl_case/list" \
    > "$tmp/$rl_case/lib.out" 2>&1 || lib_st=$?
}
# wantfail <case> <line>: the last library run exited 1 and printed exactly this line.
wantfail() {
  [ "$lib_st" -eq 1 ] || { detail="library exit $lib_st, want 1"; return 1; }
  grep -q -x -F -e "$2" "$tmp/$1/lib.out" || { detail="no line '$2'"; return 1; }
  return 0
}

# mkver <case> <header version> <config version>: a synthetic ivs.h with the three version defines (the u
# suffix as in the real header) and a synthetic config version file, in $tmp/<case>.
mkver() {
  mv_case=$1
  mkdir -p "$tmp/$mv_case" || return 1
  mv_rest=${2#*.}
  printf '#define IVS_API_VERSION_MAJOR %su\n#define IVS_API_VERSION_MINOR %su\n#define IVS_API_VERSION_PATCH %su\n' \
    "${2%%.*}" "${mv_rest%%.*}" "${mv_rest#*.}" > "$tmp/$mv_case/ivs.h" || return 1
  printf 'set(PACKAGE_VERSION "%s")\n' "$3" > "$tmp/$mv_case/ivsConfigVersion.cmake"
}
# runver <case> <tag>: the version mode on the synthetic inputs; output in $tmp/<case>/lib.out, status in $lib_st.
runver() {
  lib_st=0
  sh "$helper" version "$2" "$tmp/$1/ivs.h" "$tmp/$1/ivsConfigVersion.cmake" > "$tmp/$1/lib.out" 2>&1 || lib_st=$?
}
# runchg <case> <version>: the changelog mode on $tmp/<case>/CHANGELOG.md.
runchg() {
  lib_st=0
  sh "$helper" changelog "$2" "$tmp/$1/CHANGELOG.md" > "$tmp/$1/lib.out" 2>&1 || lib_st=$?
}
# wantpass <case> <line>: the last library run exited 0 and printed exactly this line.
wantpass() {
  [ "$lib_st" -eq 0 ] || { detail="library exit $lib_st, want 0"; return 1; }
  grep -q -x -F -e "$2" "$tmp/$1/lib.out" || { detail="no line '$2'"; return 1; }
  return 0
}
# runlib_ship <case> <mode> <archive name> <prefix> <source root> <list entry>...: like runlib, with the
# optional fifth argument (the case's staged source tree) so the library compares the extracted members
# with the bytes that produced them.
runlib_ship() {
  rs_case=$1
  rs_mode=$2
  rs_name=$3
  rs_prefix=$4
  rs_sroot=$5
  shift 5
  : > "$tmp/$rs_case/list"
  for rs_e in "$@"; do printf '%s\n' "$rs_e" >> "$tmp/$rs_case/list"; done
  lib_st=0
  CHECK_DIR="$CHECK_DIR" sh "$helper" "$rs_mode" "$tmp/$rs_case/$rs_name" "$rs_prefix" "$tmp/$rs_case/list" "$rs_sroot" \
    > "$tmp/$rs_case/lib.out" 2>&1 || lib_st=$?
}

# Runs case $1: status 0 behaved as stated, 1 did not ($detail says why), 2 unknown case.
run_case() {
  detail=
  c=$1
  case $c in
    source-extra-member)
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x a b extra || { detail="cannot build the archive"; return 1; }
      runlib "$c" source a.tar.gz ivs-x a b
      wantfail "$c" 'release-assets-extra-member: extra' || return 1
      ;;
    source-missing-member)
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x a || { detail="cannot build the archive"; return 1; }
      runlib "$c" source a.tar.gz ivs-x a b
      wantfail "$c" 'release-assets-missing-member: b' || return 1
      ;;
    install-extra-member)
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a lib/libextra.a \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a
      wantfail "$c" 'release-assets-extra-member: lib/libextra.a' || return 1
      ;;
    rom-member)
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h share/doc/ivs/diag.rom \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h share/doc/ivs/diag.rom
      wantfail "$c" 'release-assets-binary-member: share/doc/ivs/diag.rom' || return 1
      if grep -q -e 'release-assets-extra-member' -e 'release-assets-missing-member' "$tmp/$c/lib.out"; then
        detail="the list was not honoured, so the binary rule is not the only finding"
        return 1
      fi
      ;;
    so-member)
      # The build-only host object is not a release member (plan 15-02, TOOL-08, D-48, D-49, GUARDRAILS-v0.3 V6): a
      # synthetic archive whose own list names lib/libivs_retro.so must still be refused by the binary rule, which
      # does not consult the list. The last limb is what proves the rule fires whatever the list says - a checker that
      # honoured the list would report nothing here and pass for the wrong reason.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a lib/libivs_retro.so \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a lib/libivs_retro.so
      wantfail "$c" 'release-assets-binary-member: lib/libivs_retro.so' || return 1
      if grep -q -e 'release-assets-extra-member' -e 'release-assets-missing-member' "$tmp/$c/lib.out"; then
        detail="the list was not honoured, so the binary rule is not the only finding"
        return 1
      fi
      ;;
    inspect-unlisted-member)
      # The build-only inspection tool is not a release member (plan 18-02, TOOL-02, D-52): an extensionless
      # bin/ivs-inspect the list does not name is refused by the existing extra-member limb, with no new rule,
      # control or step. The negative limb is what makes the reading falsifiable: the binary rule is
      # extension-only (`k >= 2` needs a dot in the base name), so it cannot see this member at all, and a run
      # that reported either of those two tokens passed for a reason other than the one this case names.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a bin/ivs-inspect \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a
      wantfail "$c" 'release-assets-extra-member: bin/ivs-inspect' || return 1
      if grep -q -e 'release-assets-binary-member' -e 'release-assets-missing-member' "$tmp/$c/lib.out"; then
        detail="the extension rule saw the extensionless member, or a listed path went missing"
        return 1
      fi
      ;;
    present-unlisted-member)
      # The build-only presentation limb is not a release member (plan 23-02, TOOL-10, D23-01): an extensionless
      # bin/ivs-present the list does not name is refused by the existing extra-member limb, with no new rule,
      # control or step. The negative limb is what makes the reading falsifiable - the binary rule is
      # extension-only (k >= 2 needs a dot in the base name), so it cannot see this member at all, and a run that
      # reported either of those two tokens passed for a reason other than the one this case names. That is the
      # window T-23-05 exists to close: a look limb that becomes a shipped host.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a bin/ivs-present \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a
      wantfail "$c" 'release-assets-extra-member: bin/ivs-present' || return 1
      if grep -q -e 'release-assets-binary-member' -e 'release-assets-missing-member' "$tmp/$c/lib.out"; then
        detail="the extension rule saw the extensionless member, or a listed path went missing"
        return 1
      fi
      ;;
    flatwrap-unlisted-member)
      # The build-only flat wrapper is not a release member (plan 35-01, BOOT-03): plant an
      # extensionless bin/ivs_flatwrap beside the usual synthetic install members, but omit it from
      # the list. Compare the full report so this passes only for the one named extra-member finding.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a bin/ivs_flatwrap \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a
      [ "$lib_st" -eq 1 ] || { detail="library exit $lib_st, want 1"; return 1; }
      printf '%s\n' 'release-assets-extra-member: bin/ivs_flatwrap' > "$tmp/$c/expected" \
        || { detail="cannot write expected report"; return 1; }
      cmp -s "$tmp/$c/expected" "$tmp/$c/lib.out" \
        || { detail="report differs from the single expected extra-member finding"; return 1; }
      ;;
    outer-name-pass)
      mkdir -p "$tmp/$c" && mkarch "$c" ivs-test.tar.gz ivs-test include/ivs/ivs.h lib/libivs_core.a \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" install ivs-test.tar.gz ivs-test include/ivs/ivs.h lib/libivs_core.a
      [ "$lib_st" -eq 0 ] || { detail="library exit $lib_st, want 0 for a clean archive named .tar.gz"; return 1; }
      grep -q -x -F -e 'release-assets install ok members=2' "$tmp/$c/lib.out" || { detail="no ok line"; return 1; }
      ;;
    version-skew)
      mkver "$c" 0.1.0 0.1.0 || { detail="cannot build the inputs"; return 1; }
      runver "$c" v0.1.1
      wantfail "$c" 'release-version-skew: tag 0.1.1 differs from header 0.1.0' || return 1
      mkver "$c" 0.1.0 0.1.1 || { detail="cannot build the inputs"; return 1; }
      runver "$c" v0.1.0
      wantfail "$c" 'release-version-skew: header 0.1.0 differs from package 0.1.1' || return 1
      ;;
    version-tag-form)
      mkver "$c" 0.1.0 0.1.0 || { detail="cannot build the inputs"; return 1; }
      runver "$c" v1.0
      wantfail "$c" 'release-version-tag-form: v1.0' || return 1
      ;;
    version-agree-pass)
      mkver "$c" 0.1.0 0.1.0 || { detail="cannot build the inputs"; return 1; }
      runver "$c" v0.1.0
      wantpass "$c" 'release-assets version ok 0.1.0' || return 1
      ;;
    changelog-section-missing)
      mkdir -p "$tmp/$c" || { detail="cannot build the inputs"; return 1; }
      printf '# Changelog\n\n## [Unreleased]\n\nnotes\n' > "$tmp/$c/CHANGELOG.md" || { detail="cannot build the inputs"; return 1; }
      runchg "$c" 0.1.0
      wantfail "$c" 'release-changelog-section-missing: 0.1.0' || return 1
      ;;
    changelog-section-pass)
      mkdir -p "$tmp/$c" || { detail="cannot build the inputs"; return 1; }
      printf '# Changelog\n\n## [Unreleased]\n\nnotes\n\n## [0.1.0] - draft\n\nnotes\n' > "$tmp/$c/CHANGELOG.md" \
        || { detail="cannot build the inputs"; return 1; }
      runchg "$c" 0.1.0
      wantpass "$c" 'release-assets changelog ok 0.1.0' || return 1
      ;;
    readiness-selftest)
      rd="$ROOT/tools/release-readiness.sh"
      [ -f "$rd" ] || return 2
      mkdir -p "$tmp/$c" || { detail="cannot build the inputs"; return 1; }
      rd_st=0
      sh "$rd" --selftest > "$tmp/$c/lib.out" 2>&1 < /dev/null || rd_st=$?
      if [ "$rd_st" -ne 0 ]; then
        grep '^selftest .* FAIL' "$tmp/$c/lib.out" # which case, for a failure only seen on a runner
        detail="readiness selftest exit $rd_st, want 0"
        return 1
      fi
      [ "$(tail -n 1 "$tmp/$c/lib.out")" = 'selftest 26/26' ] \
        || { detail="last line is not 'selftest 26/26'"; return 1; }
      ;;
    inner-count)
      # plan 66-03 (REL-03, T-66-06): an inner SHA256SUMS one line short is refused by the count.
      mkdir -p "$tmp/$c" && mkinner "$c" a.tar.gz ivs-lr README.txt ivs_retro_libretro.so \
        || { detail="cannot build the archive"; return 1; }
      sed '$d' "$tmp/$c/src/ivs-lr/SHA256SUMS" > "$tmp/$c/src/ivs-lr/S" \
        && mv "$tmp/$c/src/ivs-lr/S" "$tmp/$c/src/ivs-lr/SHA256SUMS" || { detail="cannot shorten SHA256SUMS"; return 1; }
      retar "$c" a.tar.gz ivs-lr || { detail="cannot re-archive"; return 1; }
      runlib "$c" inner a.tar.gz ivs-lr README.txt SHA256SUMS ivs_retro_libretro.so
      wantfail "$c" 'release-assets-inner-count: 1 (want 2)' || return 1
      ;;
    inner-digest)
      # one altered digest is refused by name; the module is a .so, so the inner mode must also allow
      # the one binary that ships (a binary-member finding here would be the wrong reason).
      mkdir -p "$tmp/$c" && mkinner "$c" a.tar.gz ivs-lr README.txt ivs_retro_libretro.so \
        || { detail="cannot build the archive"; return 1; }
      awk 'NR == 1 { h = $1; c0 = substr(h, 1, 1); n = (c0 == "0" ? "1" : "0"); $1 = n substr(h, 2) } { print }' \
        "$tmp/$c/src/ivs-lr/SHA256SUMS" > "$tmp/$c/src/ivs-lr/S" \
        && mv "$tmp/$c/src/ivs-lr/S" "$tmp/$c/src/ivs-lr/SHA256SUMS" || { detail="cannot alter the digest"; return 1; }
      retar "$c" a.tar.gz ivs-lr || { detail="cannot re-archive"; return 1; }
      runlib "$c" inner a.tar.gz ivs-lr README.txt SHA256SUMS ivs_retro_libretro.so
      wantfail "$c" 'release-assets-inner-digest: README.txt' || return 1
      ;;
    inner-pass)
      mkdir -p "$tmp/$c" && mkinner "$c" a.tar.gz ivs-lr README.txt ivs_retro_libretro.so \
        || { detail="cannot build the archive"; return 1; }
      runlib "$c" inner a.tar.gz ivs-lr README.txt SHA256SUMS ivs_retro_libretro.so
      wantpass "$c" 'release-assets inner ok members=3' || return 1
      ;;
    shipped-digest)
      # plan 68-03 (SHIP-05, T-68-01): a clean archive whose source root differs in one byte of the
      # module is refused by name - byte identity, not the archive's own checksum, is the judge.
      mkdir -p "$tmp/$c" && mkinner "$c" a.tar.gz ivs-lr README.txt ivs_retro_libretro.so \
        || { detail="cannot build the archive"; return 1; }
      printf 'y' | dd of="$tmp/$c/src/ivs-lr/ivs_retro_libretro.so" bs=1 seek=0 conv=notrunc 2> /dev/null \
        || { detail="cannot flip the source-root byte"; return 1; }
      runlib_ship "$c" inner a.tar.gz ivs-lr "$tmp/$c/src/ivs-lr" README.txt SHA256SUMS ivs_retro_libretro.so
      wantfail "$c" 'release-assets-shipped-digest: ivs_retro_libretro.so' || return 1
      ;;
    shipped-missing)
      # A listed member absent from the source root is named missing, never silently skipped.
      mkdir -p "$tmp/$c" && mkinner "$c" a.tar.gz ivs-lr README.txt ivs_retro_libretro.so \
        || { detail="cannot build the archive"; return 1; }
      rm "$tmp/$c/src/ivs-lr/ivs_retro_libretro.so" \
        || { detail="cannot remove the source-root module"; return 1; }
      runlib_ship "$c" inner a.tar.gz ivs-lr "$tmp/$c/src/ivs-lr" README.txt SHA256SUMS ivs_retro_libretro.so
      wantfail "$c" 'release-assets-shipped-missing: ivs_retro_libretro.so' || return 1
      ;;
    shipped-pass)
      # The positive case runs in install mode, so the install-mode extraction and the shipped field of
      # the pass line are both exercised; no source root anywhere else keeps its old pass line.
      mkdir -p "$tmp/$c" && mkarch "$c" a.tar.gz ivs-x include/ivs/ivs.h lib/libivs_core.a \
        || { detail="cannot build the archive"; return 1; }
      runlib_ship "$c" install a.tar.gz ivs-x "$tmp/$c/src/ivs-x" include/ivs/ivs.h lib/libivs_core.a
      wantpass "$c" 'release-assets install ok members=2 shipped=2' || return 1
      ;;
    packet)
      # Plan 69-01 (QUAL-01, T-69-02, T-69-03): the H64-1 section packet's fenced commands agree with the
      # ten-member pin and the .info pin's firmware optionality. The checker is tools/check/packet.sh;
      # its members=<m> packet=<n> line feeds the pass line's conditional fields. Three scratch packets
      # are run through the real checker against the real pins, each refused for its own token, so the
      # member, installer-form and firmware limbs are live rather than asserted.
      mkdir -p "$tmp/$c" || { detail="cannot build the case dir"; return 1; }
      # A good minimal packet: three-plus fence lines, a pinned member, --from, exec.bin required,
      # grom.bin optional, and the hand-off literal.
      printf '%s\n' \
        '## H64-1: scratch packet' \
        '' \
        '`H64-1 not-performed evidence: none`' \
        '' \
        '```sh' \
        'asset=ivs-v0.7.4-linux-x86_64-libretro' \
        'tar -xzf "$asset.tar.gz"' \
        'sh "$asset/install.sh" --from "$asset"' \
        'cp exec.bin "$HOME/x/exec.bin" # required' \
        'cp grom.bin "$HOME/x/grom.bin" # optional' \
        '```' > "$tmp/$c/good.md" || { detail="cannot write the good scratch packet"; return 1; }
      # The good packet plus an archive member outside the ten-member pin, inside the same fence.
      printf '%s\n' \
        '## H64-1: scratch packet' \
        '' \
        '`H64-1 not-performed evidence: none`' \
        '' \
        '```sh' \
        'asset=ivs-v0.7.4-linux-x86_64-libretro' \
        'tar -xzf "$asset.tar.gz"' \
        'sh "$asset/install.sh" --from "$asset"' \
        'cp exec.bin "$HOME/x/exec.bin" # required' \
        'cp grom.bin "$HOME/x/grom.bin" # optional' \
        'cp "$asset/remap/extra.rmp" "$HOME/x/x"' \
        '```' > "$tmp/$c/member.md" || { detail="cannot write the extra-member packet"; return 1; }
      # The good packet with the installer's --from removed.
      sed '/install\.sh/ s/ --from "\$asset"//' "$tmp/$c/good.md" > "$tmp/$c/install.md" \
        || { detail="cannot strip --from"; return 1; }
      # The good packet with exec.bin called optional.
      sed '/exec\.bin/ s/# required/# optional/' "$tmp/$c/good.md" > "$tmp/$c/firmware.md" \
        || { detail="cannot make exec.bin optional"; return 1; }
      # The real packet: any finding fails the case with the checker's first token as detail.
      pk_st=0
      CHECK_DIR="$CHECK_DIR" sh "$CHECK_DIR/packet.sh" "$ROOT/docs/handoffs.md" \
        "$ROOT/data/expected/libretro-asset-members.ids" "$ROOT/data/expected/libretro-info.ids" \
        > "$tmp/$c/packet.out" 2>&1 < /dev/null || pk_st=$?
      if [ "$pk_st" -ne 0 ]; then
        grep '^-- ' "$tmp/$c/packet.out" || true
        detail=$(sed -n 's/^-- FAIL \([a-z-]*\):.*/\1/p' "$tmp/$c/packet.out" | sed -n '1p')
        [ -n "$detail" ] || detail="packet checker exit $pk_st"
        return 1
      fi
      pk_stats=$(sed -n 's/^-- packet members=\([0-9][0-9]*\) packet=\([0-9][0-9]*\)$/\2 \1/p' "$tmp/$c/packet.out")
      [ -n "$pk_stats" ] || { detail="no packet stats line"; return 1; }
      printf '%s\n' "$pk_stats" > "$tmp/packet.stats"
      # The good scratch packet passes, so a refusal below is attributable to the mutation alone.
      pk_good_st=0
      CHECK_DIR="$CHECK_DIR" sh "$CHECK_DIR/packet.sh" "$tmp/$c/good.md" \
        "$ROOT/data/expected/libretro-asset-members.ids" "$ROOT/data/expected/libretro-info.ids" \
        > "$tmp/$c/good.out" 2>&1 < /dev/null || pk_good_st=$?
      [ "$pk_good_st" -eq 0 ] || { detail="the good scratch packet was refused"; return 1; }
      # pk_refuse <name> <doc> <expected token>: a refusing run that names the given token.
      pk_refuse() {
        _pr_st=0
        CHECK_DIR="$CHECK_DIR" sh "$CHECK_DIR/packet.sh" "$2" \
          "$ROOT/data/expected/libretro-asset-members.ids" "$ROOT/data/expected/libretro-info.ids" \
          > "$tmp/$c/$1.out" 2>&1 < /dev/null || _pr_st=$?
        if [ "$_pr_st" -eq 0 ]; then
          detail="scratch $1 passed, want a refusal"
          return 1
        fi
        grep -q -F -e "$3" "$tmp/$c/$1.out" || { detail="scratch $1 did not print '$3'"; return 1; }
        return 0
      }
      pk_refuse extra-member "$tmp/$c/member.md" 'packet-member: remap/extra.rmp' || return 1
      pk_refuse install-form "$tmp/$c/install.md" 'packet-install-form' || return 1
      pk_refuse firmware "$tmp/$c/firmware.md" 'packet-firmware: exec.bin' || return 1
      # Plan 76-02 (LANE-02, T-76-07, T-76-10): the lane result packet's checker, run a second time inside this
      # same case (no new gate step). The good packet is built from the pin's own rows, so no field name is typed
      # here. Every stand-in is an edit of that packet by line number and must exit 1 with its own token and the
      # pin field of the edited line, and no finding line may carry the offending value.
      fp_pin=$ROOT/data/expected/frontend-capture-packet.ids
      fp_lane=$ROOT/data/expected/frontend-lane.ids
      fp_chk=$CHECK_DIR/frontend-packet.sh
      fp_d=$tmp/$c/fp
      mkdir -p "$fp_d" "$fp_d/lt" || { detail="cannot build the frontend packet case dir"; return 1; }
      awk 'FNR == NR { if ($0 !~ /^#/ && NF >= 2 && !($1 in first)) first[$1] = $2; next }
        /^#/ || !NF || $1 == "when" { next }
        { if ($2 == "enum") { split($3, m, "|"); v = m[1]; if (substr(v, 1, 1) == "@") v = first[substr(v, 2)] }
          else if ($2 == "int") v = $3
          else v = "0.0.0"
          print $1, v }' "$fp_lane" "$fp_pin" > "$fp_d/good" || { detail="cannot build the good frontend packet"; return 1; }
      fp_n=$(awk '!/^#/ && NF && $1 != "when" { c++ } END { print c + 0 }' "$fp_pin")
      [ "$fp_n" -gt 0 ] && [ "$(wc -l < "$fp_d/good" | tr -d ' ')" = "$fp_n" ] || { detail="the good frontend packet has the wrong line count"; return 1; }
      fp_good_st=0
      sh "$fp_chk" "$fp_pin" "$fp_lane" "$fp_d/good" > "$fp_d/good.out" 2>&1 < /dev/null || fp_good_st=$?
      [ "$fp_good_st" -eq 0 ] && [ "$(cat "$fp_d/good.out")" = "-- frontend-packet fields=$fp_n" ] \
        || { detail="the good frontend packet was refused"; return 1; }
      fp_name() { awk -v l="$1" 'NR == l { print $1 }' "$fp_d/good"; }
      # fp_set <file> <line> <value>: the good packet with the value of one line replaced
      fp_set() { awk -v l="$2" -v v="$3" 'NR == l { print $1, v; next } { print }' "$fp_d/good" > "$fp_d/$1"; }
      # fp_judge <name> <packet> <token> <detail> [value]: exit 1, exactly that finding, no echo of the value
      fp_judge() {
        _fj_st=0
        sh "$fp_chk" "$fp_pin" "$fp_lane" "$2" > "$fp_d/$1.out" 2>&1 < /dev/null || _fj_st=$?
        [ "$_fj_st" -eq 1 ] || { detail="frontend stand-in $1 exit $_fj_st, want 1"; return 1; }
        grep -q -x -F -e "-- FAIL frontend-packet-$3: $4" "$fp_d/$1.out" || { detail="frontend stand-in $1 did not print $3"; return 1; }
        if [ "$3" != value ] && grep -q -F -e 'frontend-packet-value' "$fp_d/$1.out"; then
          detail="frontend stand-in $1 printed the value token"; return 1
        fi
        if [ -n "$5" ] && grep -q -F -e "$5" "$fp_d/$1.out"; then detail="frontend stand-in $1 echoed its value"; return 1; fi
        return 0
      }
      fp_f2=$(fp_name 2)
      fp_f5=$(fp_name 5)
      fp_a=/Us; fp_b=ers/x
      fp_set home 2 "$fp_a$fp_b"
      fp_judge home "$fp_d/home" home-path "$fp_f2" "$fp_b" || return 1
      fp_hex=$(printf '%064d' 0 | tr 0 a)
      fp_set hex 2 "$fp_hex"
      fp_judge hex "$fp_d/hex" digest "$fp_f2" "$fp_hex" || return 1
      fp_w1=sha; fp_w2=256
      fp_set dig1 2 "$fp_w1$fp_w2"
      fp_judge dig1 "$fp_d/dig1" digest "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=CR; fp_w2=C32
      fp_set dig2 2 "$fp_w1$fp_w2"
      fp_judge dig2 "$fp_d/dig2" digest "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=m; fp_w2=d5
      fp_set dig3 2 "$fp_w1$fp_w2"
      fp_judge dig3 "$fp_d/dig3" digest "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=x.ivs; fp_w2=c
      fp_set med0 2 "$fp_w1$fp_w2"
      fp_judge med0 "$fp_d/med0" owner-media "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=ex; fp_w2=ec
      fp_set med1 2 "$fp_w1$fp_w2"
      fp_judge med1 "$fp_d/med1" owner-media "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=gr; fp_w2=om
      fp_set med2 2 "$fp_w1$fp_w2"
      fp_judge med2 "$fp_d/med2" owner-media "$fp_f2" "$fp_w1$fp_w2" || return 1
      fp_w1=cart; fp_w2=ridge
      fp_set med3 2 "$fp_w1$fp_w2"
      fp_judge med3 "$fp_d/med3" owner-media "$fp_f2" "$fp_w1$fp_w2" || return 1
      { cat "$fp_d/good"; printf 'zzz yes\n'; } > "$fp_d/extra"
      fp_judge extra "$fp_d/extra" unknown-field "line $((fp_n + 1))" zzz || return 1
      awk 'NR != 5' "$fp_d/good" > "$fp_d/deleted"
      fp_judge deleted "$fp_d/deleted" missing-field "$fp_f5" || return 1
      awk 'NR == 5 { print } { print }' "$fp_d/good" > "$fp_d/repeated"
      fp_judge repeated "$fp_d/repeated" duplicate-field "$fp_f5" || return 1
      fp_set oos 2 zz
      fp_judge oos "$fp_d/oos" value "$fp_f2" zz || return 1
      # the first coherence row broken: its target field takes the second member of its set
      fp_co=$(awk 'FNR == NR { if ($0 !~ /^#/ && NF >= 2) { nl++; lk[nl] = $1; lv[nl] = $2 } next }
        /^#/ || !NF { next }
        $1 == "when" { if (!tgt) { p = index($3, "!="); if (!p) p = index($3, "="); tgt = substr($3, 1, p - 1) } next }
        { rown++; spec[$1] = $3; at[$1] = rown }
        END { n = split(spec[tgt], ms, "|"); c = 0
          for (i = 1; i <= n; i++) {
            if (substr(ms[i], 1, 1) == "@") { w = substr(ms[i], 2); for (j = 1; j <= nl; j++) if (lk[j] == w) { c++; mem[c] = lv[j] } }
            else { c++; mem[c] = ms[i] }
          }
          print tgt, at[tgt], mem[2] }' "$fp_lane" "$fp_pin")
      fp_ct=${fp_co%% *}; fp_cr=${fp_co#* }; fp_cl=${fp_cr%% *}; fp_cv=${fp_cr#* }
      [ -n "$fp_ct" ] && [ -n "$fp_cl" ] && [ -n "$fp_cv" ] && [ "$fp_cv" != "$fp_cr" ] || { detail="no first coherence row"; return 1; }
      fp_set coh "$fp_cl" "$fp_cv"
      fp_judge coh "$fp_d/coh" value "$fp_ct" || return 1
      # liveness: an empty packet is one missing-field line per pin row, and nothing else
      : > "$fp_d/empty"
      fp_st=0
      sh "$fp_chk" "$fp_pin" "$fp_lane" "$fp_d/empty" > "$fp_d/empty.out" 2>&1 < /dev/null || fp_st=$?
      [ "$fp_st" -eq 1 ] && [ "$(grep -c -x -e '-- FAIL frontend-packet-missing-field: [a-z_]*' "$fp_d/empty.out")" = "$fp_n" ] \
        && [ "$(wc -l < "$fp_d/empty.out" | tr -d ' ')" = "$fp_n" ] || { detail="the empty frontend packet was not refused field by field"; return 1; }
      # a reduced pin: the good packet's first line is then an unknown field
      awk '!done && !/^#/ && NF && $1 != "when" { done = 1; next } { print }' "$fp_pin" > "$fp_d/pin-reduced"
      fp_st=0
      sh "$fp_chk" "$fp_d/pin-reduced" "$fp_lane" "$fp_d/good" > "$fp_d/reduced.out" 2>&1 < /dev/null || fp_st=$?
      [ "$fp_st" -eq 1 ] && grep -q -x -F -e '-- FAIL frontend-packet-unknown-field: line 1' "$fp_d/reduced.out" \
        || { detail="the reduced pin was not refused as unknown-field"; return 1; }
      # inventory refusals: exit 2, exactly the role, never a path
      awk '!done && !/^#/ && NF && $1 != "when" { done = 1; print $1; next } { print }' "$fp_pin" > "$fp_d/pin-short"
      fp_inv() {
        _fi_st=0
        sh "$fp_chk" "$2" "$3" "$4" > "$fp_d/inv-$1.out" 2>&1 < /dev/null || _fi_st=$?
        [ "$_fi_st" -eq 2 ] && [ "$(cat "$fp_d/inv-$1.out")" = "-- FAIL frontend-packet-inventory-missing: $5" ] \
          || { detail="inventory stand-in $1 was not refused as $5 with exit 2"; return 1; }
        return 0
      }
      # a misspelled coherence row (an unpinned field, then an out-of-set value) is a malformed pin, never a silently skipped check
      awk '$1 == "when" && !done { sub(/lane=/, "lanee="); done = 1 } { print }' "$fp_pin" > "$fp_d/pin-when-field"
      awk '$1 == "when" && !done { sub(/=ran /, "=rann "); done = 1 } { print }' "$fp_pin" > "$fp_d/pin-when-value"
      awk '$1 == "when" && !done { sub(/reason=-$/, "reasonn=-"); done = 1 } { print }' "$fp_pin" > "$fp_d/pin-when-target"
      cmp -s "$fp_pin" "$fp_d/pin-when-field" && { detail="the misspelled-field pin was not built"; return 1; }
      cmp -s "$fp_pin" "$fp_d/pin-when-value" && { detail="the misspelled-value pin was not built"; return 1; }
      cmp -s "$fp_pin" "$fp_d/pin-when-target" && { detail="the misspelled-target pin was not built"; return 1; }
      fp_inv when-field "$fp_d/pin-when-field" "$fp_lane" "$fp_d/good" pin || return 1
      fp_inv when-value "$fp_d/pin-when-value" "$fp_lane" "$fp_d/good" pin || return 1
      fp_inv when-target "$fp_d/pin-when-target" "$fp_lane" "$fp_d/good" pin || return 1
      fp_inv no-pin "$fp_d/absent" "$fp_lane" "$fp_d/good" pin || return 1
      fp_inv no-lane "$fp_pin" "$fp_d/absent" "$fp_d/good" lane-pin || return 1
      fp_inv no-packet "$fp_pin" "$fp_lane" "$fp_d/absent" packet || return 1
      fp_inv dir-pin "$fp_d" "$fp_lane" "$fp_d/good" pin || return 1
      fp_inv short-pin "$fp_d/pin-short" "$fp_lane" "$fp_d/good" pin || return 1
      # the lane's own packets (plumbing): the frontend is always named through IVS_RETROARCH (a missing path or a
      # scratch witness), CI and the confirmation are scrubbed, and no limb can start a frontend
      fp_sox=so
      [ "$(uname -s)" != Darwin ] || fp_sox=dylib
      fp_asset=$fp_d/asset
      while IFS= read -r fp_m || [ -n "$fp_m" ]; do
        case $fp_m in '' | '#'*) continue ;; esac
        fp_m=$(printf '%s\n' "$fp_m" | sed "s/@SOEXT@/$fp_sox/")
        mkdir -p "$fp_asset/$(dirname "$fp_m")" || { detail="cannot build the scratch asset directory"; return 1; }
        case $fp_m in *.info) printf 'display_version = "0.0.0"\n' > "$fp_asset/$fp_m" ;; *) : > "$fp_asset/$fp_m" ;; esac
      done < "$ROOT/data/expected/libretro-asset-members.ids"
      fp_miss=$fp_d/missing-frontend
      fp_wit=$fp_d/witness-frontend
      printf '#!/bin/sh\nprintf x > "%s/witness-ran"\n' "$fp_d" > "$fp_wit"
      chmod 700 "$fp_wit"
      # fp_lane_run <name> <env assignments...>: the lane on the scratch asset directory; sets fp_rc, stdout in <name>.o
      fp_lane_run() {
        _fl_n=$1; shift
        fp_rc=0
        env -u CI -u GITHUB_ACTIONS -u IVS_LANE_CONFIRM -u IVS_LANE_PACKET_DIR -u SSH_CONNECTION -u IVS_RETROARCH \
          TMPDIR="$fp_d/lt" "$@" sh "$ROOT/tools/frontend-lane.sh" "$fp_asset" > "$fp_d/$_fl_n.o" 2> "$fp_d/$_fl_n.e" < /dev/null || fp_rc=$?
      }
      fp_reason_ok() { awk -v t="$1" '!/^#/ && $1 == "reason" && $2 == t { f = 1 } END { exit f ? 0 : 1 }' "$fp_lane"; }
      # fp_lane_want <name> <exit> <reason>: the exit and the one line, the reason a row of the lane pin
      fp_lane_want() {
        fp_reason_ok "$3" || { detail="lane limb $1: reason $3 is not a row of the lane pin"; return 1; }
        [ "$fp_rc" -eq "$2" ] && [ "$(cat "$fp_d/$1.o")" = "lane: not-run: $3" ] \
          || { detail="lane limb $1 did not print not-run $3 with exit $2"; return 1; }
        return 0
      }
      # fp_packet_ok <dir>: the written packet passes with fields=<n>
      fp_packet_ok() {
        sh "$fp_chk" "$fp_pin" "$fp_lane" "$1/frontend-lane.packet" 2> /dev/null | grep -q -x -e "-- frontend-packet fields=$fp_n"
      }
      # (a) CI refuses
      fp_lane_run a CI=1 IVS_RETROARCH="$fp_miss"
      fp_lane_want a 2 ci-environment || return 1
      # (b) a missing frontend path: not-run no-frontend, and the packet it wrote passes
      fp_pk=$fp_d/pk-b; mkdir "$fp_pk"
      fp_lane_run b IVS_RETROARCH="$fp_miss" IVS_LANE_PACKET_DIR="$fp_pk"
      fp_lane_want b 77 no-frontend || return 1
      fp_packet_ok "$fp_pk" || { detail="lane limb b: the written packet does not pass the checker"; return 1; }
      # (c) the same directory again: an existing packet is refused
      fp_lane_run c IVS_RETROARCH="$fp_miss" IVS_LANE_PACKET_DIR="$fp_pk"
      [ "$fp_rc" -eq 2 ] && [ ! -s "$fp_d/c.o" ] || { detail="lane limb c: an existing packet was not refused with exit 2"; return 1; }
      # (d) a scratch directory missing one member
      fp_short=$fp_d/asset-short
      cp -R "$fp_asset" "$fp_short" && fp_victim=$(find "$fp_short" -type f | sort | sed -n 1p) && rm -f "$fp_victim" \
        || { detail="cannot build the short asset directory"; return 1; }
      fp_rc=0
      env -u CI -u GITHUB_ACTIONS -u IVS_LANE_CONFIRM -u IVS_LANE_PACKET_DIR -u SSH_CONNECTION TMPDIR="$fp_d/lt" IVS_RETROARCH="$fp_miss" \
        sh "$ROOT/tools/frontend-lane.sh" "$fp_short" > "$fp_d/d.o" 2> "$fp_d/d.e" < /dev/null || fp_rc=$?
      fp_lane_want d 77 module-not-staged || return 1
      # (e) a packet directory inside the work tree: refused, nothing written
      fp_lane_run e IVS_RETROARCH="$fp_miss" IVS_LANE_PACKET_DIR="$ROOT/data"
      fp_lane_want e 2 unsafe-output-path || return 1
      [ ! -e "$ROOT/data/frontend-lane.packet" ] || { detail="lane limb e: a packet appeared inside the work tree"; return 1; }
      # (f) no launch without the confirmation: the witness frontend never runs, the packet names owner-paused
      fp_pk=$fp_d/pk-f; mkdir "$fp_pk"
      fp_lane_run f DISPLAY=:fp IVS_RETROARCH="$fp_wit" IVS_LANE_PACKET_DIR="$fp_pk"
      fp_lane_want f 77 owner-paused || return 1
      [ ! -e "$fp_d/witness-ran" ] || { detail="lane limb f: the witness frontend ran without the confirmation"; return 1; }
      fp_packet_ok "$fp_pk" && grep -q -x -e 'reason owner-paused' "$fp_pk/frontend-lane.packet" \
        || { detail="lane limb f: the packet does not pass or does not name the owner-paused reason"; return 1; }
      # (g) no display: the witness frontend never runs, the packet passes
      fp_pk=$fp_d/pk-g; mkdir "$fp_pk"
      fp_lane_run g SSH_CONNECTION=fp DISPLAY= IVS_RETROARCH="$fp_wit" IVS_LANE_PACKET_DIR="$fp_pk"
      fp_lane_want g 77 no-display || return 1
      [ ! -e "$fp_d/witness-ran" ] || { detail="lane limb g: the witness frontend ran"; return 1; }
      fp_packet_ok "$fp_pk" || { detail="lane limb g: the written packet does not pass the checker"; return 1; }
      ;;
    *) return 2 ;;
  esac
  return 0
}

if [ ! -f "$helper" ]; then
  bad release-selftest-inventory "tools/check/release-assets.sh"
  exit 1
fi
if [ ! -f "$inv" ]; then
  bad release-selftest-inventory "data/expected/release-assets-selftests.ids"
  exit 1
fi
awk '/^#/ { next } NF { print $1 }' "$inv" > "$tmp/cases"
[ -s "$tmp/cases" ] || bad release-selftest-inventory "no cases"
ok=0
total=0
while IFS= read -r name; do
  total=$((total + 1))
  st=0
  run_case "$name" < /dev/null || st=$?
  case $st in
    0) ok=$((ok + 1)) ;;
    2) bad release-selftest-missing "$name" ;;
    *) bad "release-selftest-$name" "$detail" ;;
  esac
done < "$tmp/cases"

# (c) The claim table of CHANGELOG.md against the claim ledger, and the notes file of a release.
if grep -q -x -F 'CHANGELOG.md' "$FILELIST" && [ -f "$ROOT/CHANGELOG.md" ]; then
  rendered=1
  cmake -DROOT="$ROOT" -P "$CHECK_DIR/claims-table.cmake" > "$tmp/table.want" 2> "$tmp/table.err" < /dev/null || rendered=0
  if [ "$rendered" -eq 0 ]; then
    # The generator prints its findings on stdout: one line per finding, token first.
    if grep -q '^release-claims-' "$tmp/table.want"; then
      sed -n 's/^\(release-claims-[a-z-]*: .*\)$/-- FAIL \1/p' "$tmp/table.want" | sed -n '1,20p'
    else
      bad release-claims-unreadable "claims-table.cmake"
    fi
    rc=1
  elif awk -v b='<!-- claims-table-begin -->' -v e='<!-- claims-table-end -->' '
    $0 == b { if (st != 0) bad = 1; st = 1; next }
    $0 == e { if (st != 1) bad = 1; st = 2; next }
    st == 1 { print }
    END { if (st != 2 || bad) exit 3 }' "$ROOT/CHANGELOG.md" > "$tmp/table.have"; then
    cmp -s "$tmp/table.want" "$tmp/table.have" || bad release-changelog-claims-drift "CHANGELOG.md"
  else
    bad release-changelog-claims-drift "CHANGELOG.md markers"
  fi
elif grep -q -x -F 'tools/release.sh' "$FILELIST"; then
  bad release-changelog-missing "CHANGELOG.md"
fi

[ "$rc" -eq 0 ] || exit 1
# The packet's derived figures appear only when the packet case ran: the real inventory lists it, the
# toy inventory does not, and the toy tree's pass line stays byte-identical to its old one.
if [ -f "$tmp/packet.stats" ]; then
  read -r pk_n pk_m < "$tmp/packet.stats"
  printf -- '-- release-assets pass release-selftest=%s/%s packet=%s members=%s\n' "$ok" "$total" "$pk_n" "$pk_m"
else
  printf -- '-- release-assets pass release-selftest=%s/%s\n' "$ok" "$total"
fi
