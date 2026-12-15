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
      [ "$rd_st" -eq 0 ] || { detail="readiness selftest exit $rd_st, want 0"; return 1; }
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
