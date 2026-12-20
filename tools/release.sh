#!/bin/sh
# SPDX-License-Identifier: MIT
# Release job script (plan 08-01, D-29, D-32): the single run line of .github/workflows/release.yml.
#
#   sh tools/release.sh [--publish] [--release] [--no-gate] [--no-planning] [--tag vX.Y.Z] [--out DIR]
#
# Every run first checks the committed planning record itself (tools/check/planning-state.sh, D-121),
# also with --no-gate, and refuses (exit 2) a dirty, skewed or absent one by name. Only --publish on a
# checkout without .planning/PROJECT.md (the tag job) skips that check and takes the public gate.
#
# Default is a dry run that never touches the GitHub CLI. It builds, in order: the tag, the gate
# (unless --no-gate), the deterministic source archive (git archive with the prefix ivs-<tag>/, then
# gzip -n), the install archive of the release preset (cmake --install into a staging prefix, the
# version agreement of the tag, the IVS_API_VERSION macros and the installed ivsConfigVersion.cmake
# (tools/check/release-assets.sh version, plan 08-02, D-30), members sorted, mtime fixed to the commit
# time, owner 0), the content check of both archives
# (tools/check/release-assets.sh: members equal git ls-files and data/expected/pkg-install-files.ids, no
# binary extension on any member), SHA256SUMS (cmake -E sha256sum), and the installed consumer built
# against the very install archive that ships and compared with data/expected/pkg-consumer.golden.
#   --publish  only inside GitHub Actions (GITHUB_ACTIONS=true, else exit 2), never with --no-gate: after
#              every check, creates the release as a draft pre-release with the gh CLI
#              (--draft --prerelease --verify-tag --latest=false). It is the only path that calls gh.
#   --release  a dry run that also applies the release-only checks: first of all, before the gate or any
#              asset, tools/release-provenance.sh refuses a candidate commit that is not an ancestor of
#              origin/main (release-provenance-off-main, exit 2; a failed fetch is
#              release-provenance-main-unreadable). Then the planning check in release mode (the planning
#              commit is on the planning origin/main) and `planning-state.sh verify HEAD` (the committed
#              tag-bound attestation; it runs in the tag job too). Then CHANGELOG.md must hold a section
#              for the version of the header macros (tools/check/release-assets.sh changelog; the run halts with exit 1
#              when it does not). --publish implies --release. A plain dry run writes
#              provenance=not-checked and does not need the section.
#   --no-gate  skip tools/gate.sh; needs build/release and its images (local rehearsal only).
#   --no-planning  skip only the planning-record check (tools/check/planning-state.sh check). It is the
#              maintenance-lane dry-run mode: the private planning submodule is API-verified, so a
#              hosted checkout cannot fetch it without a secret. It is refused with --publish and with
#              --release; the gate, the provenance check, the attestation and every asset check stay.
#   --tag T    the tag, strictly v<digits>.<digits>.<digits>; default GITHUB_REF_NAME, else v plus the
#              three IVS_API_VERSION macros of core/include/ivs/ivs.h.
#   --out DIR  asset directory; default build/release-assets (recreated); another DIR must be absent or
#              empty. Assets: ivs-<tag>-source.tar.gz, ivs-<tag>-install-<os>-<arch>.tar.gz, ivs-<tag>-<os>-<arch>-libretro.tar.gz, SHA256SUMS.
# The release body is the matching section of CHANGELOG.md, headed with the version in square brackets;
# --publish refuses, before any gh call, when that section is absent or empty.
# Every temporary path is under one mktemp directory removed on exit. No absolute path of this host is
# written into an asset (the install tree is scanned for the checkout path).
# Exit: 0 ok, 1 a check failed, 2 usage error or refusal.
LC_ALL=C; export LC_ALL
# The repository that is judged must be the one that is read: drop what a hook or a shell exported.
unset $(git rev-parse --local-env-vars)
unset GIT_LITERAL_PATHSPECS GIT_GLOB_PATHSPECS GIT_NOGLOB_PATHSPECS GIT_ICASE_PATHSPECS

usage() {
  sed -n '3,45p' "$0" | sed 's/^# \{0,1\}//'
}
refuse() { printf 'release: refused: %s\n' "$1" >&2; exit 2; }
fail() { printf 'release: FAIL: %s\n' "$1" >&2; exit 1; }

publish=0
release=0
nogate=0
noplanning=0
tag=
out=
while [ "$#" -gt 0 ]; do
  case $1 in
    --publish) publish=1 ;;
    --release) release=1 ;;
    --no-gate) nogate=1 ;;
    --no-planning) noplanning=1 ;;
    --tag)
      [ "$#" -ge 2 ] || { usage >&2; exit 2; }
      tag=$2
      shift
      ;;
    --out)
      [ "$#" -ge 2 ] || { usage >&2; exit 2; }
      out=$2
      shift
      ;;
    -h | --help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
  shift
done

# The publish guard comes before any other work: --publish exists only inside GitHub Actions, and it
# never takes the planning-record skip (it must keep its full planning check).
if [ "$publish" -eq 1 ]; then
  [ "$noplanning" -eq 0 ] || refuse "--no-planning cannot be combined with --publish"
  [ "${GITHUB_ACTIONS:-}" = true ] || refuse "--publish only runs inside GitHub Actions"
  [ "$nogate" -eq 0 ] || refuse "--publish does not skip the gate"
  release=1
fi
# The release-only checks (provenance, the release-mode planning check, the attestation, the CHANGELOG
# section) are never weakened by the maintenance dry run; --publish, which implies --release, was
# already refused above.
if [ "$release" -eq 1 ] && [ "$noplanning" -eq 1 ]; then
  refuse "--no-planning cannot be combined with --release"
fi

here=$(cd "$(dirname "$0")" && pwd) || exit 2
ROOT=$(cd "$here/.." && pwd) || exit 2
cd "$ROOT" || exit 2
for tool in git tar gzip awk cmake; do
  command -v "$tool" > /dev/null 2>&1 || refuse "$tool not found"
done
if [ "$publish" -eq 1 ]; then command -v gh > /dev/null 2>&1 || refuse "gh not found"; fi

# The software version of the header macros (D-30): the one source of the version. The tag, the installed
# package and the CHANGELOG section are each held against it.
hdr=core/include/ivs/ivs.h
vmaj=$(sed -n 's/^#define IVS_API_VERSION_MAJOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr")
vmin=$(sed -n 's/^#define IVS_API_VERSION_MINOR \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr")
vpat=$(sed -n 's/^#define IVS_API_VERSION_PATCH \([0-9][0-9]*\)[uU]\{0,1\}$/\1/p' "$hdr")
hdrver=
if [ -n "$vmaj" ] && [ -n "$vmin" ] && [ -n "$vpat" ]; then hdrver=$vmaj.$vmin.$vpat; fi

# The planning record (D-121). The one caller without the private submodule is the tag job: --publish
# (which exists only inside GitHub Actions) on a checkout that holds no .planning/PROJECT.md. No opt-out
# is ever passed. --no-planning is the maintenance lane's narrow skip: it returns before the helper, so
# every other check below still runs.
planning_public=0
if [ "$publish" -eq 1 ] && [ ! -f .planning/PROJECT.md ]; then planning_public=1; fi
planning_check() {
  [ "$planning_public" -eq 0 ] || return 0
  [ "$noplanning" -eq 0 ] || return 0
  sh tools/check/planning-state.sh check --root "$ROOT" "$@" || refuse "the planning record was refused"
}

# (0) The release-only checks come first, before the gate or any asset (--release, and --publish which
# implies it). The provenance check is first: the candidate commit must be an ancestor of a freshly
# fetched origin/main (tools/release-provenance.sh; a non-ancestor or a failed fetch refuses with exit 2).
# Then the planning record in release mode and the committed attestation, which needs only outer git
# objects. Then CHANGELOG.md must hold a section for the version of the header macros. A plain dry run
# runs only the planning check: it writes provenance=not-checked and needs no section.
prov_line=not-checked
prov_main=
if [ "$release" -eq 1 ]; then
  . "$here/release-provenance.sh" || refuse "release-provenance-unreadable: cannot source tools/release-provenance.sh"
  command -v provenance_check > /dev/null 2>&1 \
    || refuse "release-provenance-unreadable: provenance_check is not defined by tools/release-provenance.sh"
  # provenance_check exits 2 by name on every failure path (tools/release-provenance.sh), so no
  # caller-side refusal is needed or reachable here.
  provenance_check "$(git rev-parse HEAD)"
  prov_line=ancestor-of-main
  prov_main=$PROVENANCE_MAIN_TIP
  printf 'release: provenance=%s\n' "$prov_line"
  planning_check --release
  sh tools/check/planning-state.sh verify HEAD --root "$ROOT" || refuse "the planning attestation was refused"
  [ -n "$hdrver" ] || refuse "cannot read the IVS_API_VERSION macros of $hdr"
  if ! sh tools/check/release-assets.sh changelog "$hdrver" CHANGELOG.md; then
    printf 'release halted: CHANGELOG.md has no section for %s\n' "$hdrver" >&2
    exit 1
  fi
fi

if [ "$release" -eq 0 ]; then planning_check; fi

# (a) The tag.
if [ -z "$tag" ]; then tag=${GITHUB_REF_NAME:-}; fi
if [ -z "$tag" ]; then
  [ -n "$hdrver" ] || refuse "cannot read the IVS_API_VERSION macros of $hdr"
  tag=v$hdrver
fi
printf '%s\n' "$tag" | grep -E -q '^v[0-9]+[.][0-9]+[.][0-9]+$' || refuse "the tag '$tag' is not v<digits>.<digits>.<digits>"
version=${tag#v}

# The notes file: the CHANGELOG section of the version. A missing section is a refusal for --publish
# (before any gh call); a dry run only reports it.
work=$(mktemp -d "${TMPDIR:-/tmp}/release.XXXXXX") || exit 2
trap 'rm -rf "$work"' EXIT
trap 'exit 2' HUP INT TERM
notes="$work/notes.md"
if [ -f CHANGELOG.md ]; then
  awk -v h="## [$version]" '
    index($0, h) == 1 { on = 1; next }
    on && /^## \[/ { exit }
    on { print }' CHANGELOG.md > "$notes"
else
  : > "$notes"
fi
if grep -q '[^[:space:]]' "$notes"; then
  printf 'release: notes: CHANGELOG.md section [%s] present\n' "$version"
elif [ "$publish" -eq 1 ]; then
  refuse "CHANGELOG.md has no section [$version], nothing to publish as the release body"
else
  printf 'release: notes: CHANGELOG.md section [%s] absent (a dry run does not need it)\n' "$version"
fi

# The output directory: the default is recreated, any other must be absent or empty.
default_out=build/release-assets
[ -n "$out" ] || out=$default_out
case $out in /*) ;; *) out=$ROOT/$out ;; esac
if [ "$out" = "$ROOT/$default_out" ]; then
  rm -rf "$out"
elif [ -e "$out" ] && { [ ! -d "$out" ] || [ -n "$(ls -A "$out")" ]; }; then
  refuse "the output directory $out must be absent or empty"
fi
mkdir -p "$out" || exit 2

printf 'release: tag %s, publish=%s, release-checks=%s, gate=%s\n' "$tag" "$publish" "$release" \
  "$([ "$nogate" -eq 1 ] && echo skipped || echo run)"
if [ -n "$(git status --porcelain --untracked-files=no 2> /dev/null)" ]; then
  printf 'release: note: tracked files differ from HEAD; the assets are built from HEAD\n'
fi

# (b) The gate, or the local rehearsal prerequisites.
rel=build/release
imgs="boot-stub.exec diag-cpu-1.ivsc diag-ctrl-psg-1.ivsc diag-stic-1.ivsc boot-stub-2.exec lamp-tone.ivsc"
if [ "$nogate" -eq 0 ]; then
  # The tag job checks out without the private planning submodule and runs the public gate; every other
  # run reaches here with a checked record and runs the full gate. gate.sh owns its gate-planning: line.
  if [ "$planning_public" -eq 1 ]; then
    printf 'release: gate-mode public (no .planning)\n'
    sh tools/gate.sh --public || fail "tools/gate.sh --public did not pass"
  else
    sh tools/gate.sh || fail "tools/gate.sh did not pass"
  fi
fi
[ -f "$rel/CMakeCache.txt" ] || refuse "$rel does not exist (run sh tools/gate.sh first or drop --no-gate)"
for i in $imgs; do
  [ -f "$rel/images/$i" ] || refuse "$rel/images/$i does not exist (run sh tools/gate.sh first or drop --no-gate)"
done

# (c) The assets.
os=$(uname -s | tr 'A-Z' 'a-z')
arch=$(uname -m | tr 'A-Z' 'a-z')
ct=$(git log -1 --format=%ct) || fail "git log"
rev=$(git rev-parse HEAD) || fail "git rev-parse HEAD"
case $os in
  linux) soext=so ;;
  darwin) soext=dylib ;;
  *) fail "unsupported host OS for the libretro asset: $os" ;;
esac
case $ct in '' | *[!0-9]*) fail "the commit time is not a number" ;; esac
src_name=ivs-$tag-source.tar.gz
inst_dir=ivs-$tag-install-$os-$arch
inst_name=$inst_dir.tar.gz

git archive --format=tar --prefix="ivs-$tag/" HEAD > "$work/src.tar" || fail "git archive"
gzip -n -c "$work/src.tar" > "$out/$src_name" || fail "gzip of the source archive"

stage="$work/stage"
mkdir -p "$stage" || exit 2
if ! cmake --install "$rel" --prefix "$stage/$inst_dir" > "$work/install.log" 2>&1; then
  cat "$work/install.log"
  fail "cmake --install $rel"
fi
# The version agreement (D-30, T-08-05): tag == header macros == the version of the installed package,
# on the staged prefix, before the install archive is written.
if ! sh tools/check/release-assets.sh version "$tag" "$hdr" "$stage/$inst_dir/lib/cmake/ivs/ivsConfigVersion.cmake"; then
  fail "the tag, the header macros and the installed package do not agree on the version"
fi
if tar --version 2> /dev/null | head -n 1 | grep -q 'GNU tar'; then
  tar_mode=gnu-tar
  (cd "$stage" && tar --sort=name --mtime="@$ct" --owner=0 --group=0 --numeric-owner -cf "$work/inst.tar" "$inst_dir") \
    || fail "tar of the install tree"
else
  tar_mode=cmake-tar
  iso=$(date -u -r "$ct" +"%Y-%m-%d %H:%M:%S UTC" 2> /dev/null || date -u -d "@$ct" +"%Y-%m-%d %H:%M:%S UTC" 2> /dev/null) \
    || fail "cannot format the commit time"
  (cd "$stage" && find "$inst_dir" ! -type d | sort > "$work/inst.members") || fail "listing the install tree"
  (cd "$stage" && cmake -E tar cf "$work/inst.tar" "--mtime=$iso" --format=gnutar "--files-from=$work/inst.members") \
    || fail "cmake -E tar of the install tree"
fi
printf 'release: install archive built with %s (members sorted, mtime of the commit)\n' "$tar_mode"
gzip -n -c "$work/inst.tar" > "$out/$inst_name" || fail "gzip of the install archive"

# (c2) The libretro player asset: the build-only module, its .info, the flatwrap tool, a README and the
# exact source revision. It is a separate download; the library install archive never carries it.
lr_mod="$rel/host/ivs_retro_libretro.$soext"
lr_info="$rel/host/ivs_retro_libretro.info"
lr_wrap="$rel/tools/flatwrap/ivs_flatwrap"
for f in "$lr_mod" "$lr_info" "$lr_wrap"; do
  [ -f "$f" ] || refuse "$f does not exist (the release preset must build the libretro module and flatwrap)"
done
lr_dir=ivs-$tag-$os-$arch-libretro
lr_name=$lr_dir.tar.gz
lrstage="$work/libretro"
mkdir -p "$lrstage/$lr_dir" || exit 2
# The member list is data, not a literal: render @SOEXT@, sort, and compare it with the tar in both
# directions. members=<n> is the non-comment, non-blank row count of the data file, never a typed
# literal (grep -c . would count the header comment).
members_file=data/expected/libretro-asset-members.ids
[ -f "$members_file" ] || refuse "the libretro asset member list $members_file does not exist"
lr_members=$(awk '!/^#/ && NF' "$members_file" | wc -l | tr -d ' ')
awk '!/^#/ && NF' "$members_file" | sed -e "s|@SOEXT@|$soext|g" | sort > "$work/lr.expected" \
  || fail "render the libretro asset member list"
printf 'release: libretro asset members=%s\n' "$lr_members"
cp "$lr_mod" "$lrstage/$lr_dir/ivs_retro_libretro.$soext" || fail "copy the libretro module"
cp "$lr_info" "$lrstage/$lr_dir/ivs_retro_libretro.info" || fail "copy the libretro info"
cp "$lr_wrap" "$lrstage/$lr_dir/ivs_flatwrap" || fail "copy flatwrap"
git show "HEAD:LICENSE" > "$lrstage/$lr_dir/LICENSE" || fail "stage LICENSE"
git show "HEAD:host/libretro/es_systems.xml" > "$lrstage/$lr_dir/es_systems.xml" || fail "stage es_systems.xml"
git show "HEAD:host/libretro/install.sh"     > "$lrstage/$lr_dir/install.sh"     || fail "stage install.sh"
chmod 755 "$lrstage/$lr_dir/install.sh"
# The two remap members (plan 67-02, DECK-02): staged from HEAD beside the installer, the generator
# executable so the owner can run it from the unpacked asset.
mkdir -p "$lrstage/$lr_dir/remap" || fail "create the remap directory"
git show "HEAD:host/libretro/remap/ivs-core.rmp" > "$lrstage/$lr_dir/remap/ivs-core.rmp" \
  || fail "stage ivs-core.rmp"
git show "HEAD:host/libretro/remap/make-content-remap.sh" > "$lrstage/$lr_dir/remap/make-content-remap.sh" \
  || fail "stage make-content-remap.sh"
chmod 755 "$lrstage/$lr_dir/remap/make-content-remap.sh"
{
  printf 'tag=%s\ncommit=%s\n' "$tag" "$rev"
  if [ -n "$prov_main" ]; then printf 'main_tip=%s\n' "$prov_main"; fi
  printf 'provenance=%s\n' "$prov_line"
} > "$lrstage/$lr_dir/SOURCE-REVISION.txt" || fail "write SOURCE-REVISION.txt"
git show "HEAD:host/libretro/README.txt.in" > "$work/README.txt.in" || fail "read README template"
sed -e "s|@TAG@|$tag|g" -e "s|@COMMIT@|$rev|g" -e "s|@OS@|$os|g" \
    -e "s|@ARCH@|$arch|g" -e "s|@SOEXT@|$soext|g" \
    "$work/README.txt.in" > "$lrstage/$lr_dir/README.txt" || fail "render README.txt"
if grep -q '@[A-Z][A-Z_]*@' "$lrstage/$lr_dir/README.txt"; then
  fail "README.txt has an unsubstituted @TOKEN@"
fi
# The inner SHA256SUMS lives inside the staged asset, after every other member and before the tar,
# over the other N-1 members (it cannot hash itself), sorted.
awk '$0 != "SHA256SUMS"' "$work/lr.expected" > "$work/lr.inner.names"
(
  cd "$lrstage/$lr_dir" || exit 1
  set --
  while IFS= read -r n; do set -- "$@" "$n"; done < "$work/lr.inner.names"
  cmake -E sha256sum "$@"
) > "$lrstage/$lr_dir/SHA256SUMS" || fail "cmake -E sha256sum of the inner members"
[ "$(grep -c . "$lrstage/$lr_dir/SHA256SUMS")" -eq "$((lr_members - 1))" ] \
  || fail "the inner SHA256SUMS does not hold members-1 lines"
if tar --version 2> /dev/null | head -n 1 | grep -q 'GNU tar'; then
  (cd "$lrstage" && tar --sort=name --mtime="@$ct" --owner=0 --group=0 --numeric-owner -cf "$work/lr.tar" "$lr_dir") \
    || fail "tar of the libretro asset"
else
  iso=$(date -u -r "$ct" +"%Y-%m-%d %H:%M:%S UTC" 2> /dev/null || date -u -d "@$ct" +"%Y-%m-%d %H:%M:%S UTC" 2> /dev/null) \
    || fail "cannot format the commit time"
  (cd "$lrstage" && find "$lr_dir" ! -type d | sort > "$work/lr.members") || fail "listing the libretro asset"
  (cd "$lrstage" && cmake -E tar cf "$work/lr.tar" "--mtime=$iso" --format=gnutar "--files-from=$work/lr.members") \
    || fail "cmake -E tar of the libretro asset"
fi
gzip -n -c "$work/lr.tar" > "$out/$lr_name" || fail "gzip of the libretro asset"
tar -tzf "$out/$lr_name" | sed 's|^[^/]*/||' | grep -v '/$' | grep -v '^$' | sort > "$work/lr.actual"
cmp -s "$work/lr.expected" "$work/lr.actual" || fail "the libretro archive members differ from the expected list"
# The inner checksum is verified on the built asset (count = members-1, every member once, each
# digest recomputed), then the generated prose is scanned for an untagged claim word. The rendered
# README and the staged fragment/installer are the whole generated-prose surface; the tracked
# template's scan cannot see the rendered bytes.
CHECK_DIR="$ROOT/tools/check"
export CHECK_DIR
# The libretro staging tree is the fifth argument (plan 68-03, SHIP-05, T-68-01): the checker proves
# tar round-trip fidelity - the archive reproduces the staging-tree bytes that produced it, byte for
# byte, so it cannot detect a stale build (a stale staging tree and its archive are identical).
# Usability is proved independently by the extracted-module probe in section (g) below (plan 68-03, T-68-02).
if ! sh tools/check/release-assets.sh inner "$out/$lr_name" "$lr_dir" "$work/lr.expected" "$lrstage/$lr_dir" \
  > "$work/lr.check" 2>&1; then
  cat "$work/lr.check"
  fail "the libretro asset inner checksum: $(awk '/^release-assets-/ { print; exit }' "$work/lr.check")"
fi
cat "$work/lr.check"
sh tools/check/release-assets.sh claims \
  "$lrstage/$lr_dir/README.txt" "$lrstage/$lr_dir/es_systems.xml" "$lrstage/$lr_dir/install.sh" \
  "$lrstage/$lr_dir/remap/ivs-core.rmp" "$lrstage/$lr_dir/remap/make-content-remap.sh" \
  || fail "a claim word in the generated libretro asset prose"
unset CHECK_DIR

# (d) The content check of both archives, member by member.
# A submodule is a gitlink (mode 160000); `git archive` does not carry its contents, so the source
# member check must not expect it. The planning records live in the private submodule.
git ls-files > "$work/src.raw" || fail "git ls-files"
if grep -qxF '.planning' "$work/src.raw"; then
  grep -v -x -F '.planning' "$work/src.raw" > "$work/src.list" || fail "source list"
else
  cp "$work/src.raw" "$work/src.list" || fail "source list"
fi
CHECK_DIR="$ROOT/tools/check"; export CHECK_DIR
sh tools/check/release-assets.sh source "$out/$src_name" "ivs-$tag" "$work/src.list" || fail "source archive content"
# The install staging tree is the fifth argument (plan 68-03, SHIP-05, T-68-01): byte identity with
# $stage/$inst_dir is the check, and a shipped-missing/shipped-digest finding is the refusal token.
if ! sh tools/check/release-assets.sh install "$out/$inst_name" "$inst_dir" \
  data/expected/pkg-install-files.ids "$stage/$inst_dir" > "$work/inst.check" 2>&1; then
  cat "$work/inst.check"
  fail "install archive content: $(awk '/^release-assets-/ { print; exit }' "$work/inst.check")"
fi
cat "$work/inst.check"
unset CHECK_DIR

# (e) SHA256SUMS over the assets, sorted by name, LF-terminated.
printf '%s\n%s\n%s\n' "$inst_name" "$lr_name" "$src_name" | sort > "$work/asset.names"
(
  cd "$out" || exit 1
  set --
  while IFS= read -r n; do set -- "$@" "$n"; done < "$work/asset.names"
  cmake -E sha256sum "$@"
) > "$work/SHA256SUMS" || fail "cmake -E sha256sum"
[ "$(grep -c . "$work/SHA256SUMS")" -eq 3 ] || fail "SHA256SUMS does not hold three lines"
cp "$work/SHA256SUMS" "$out/SHA256SUMS" || exit 2

# (f) The installed consumer against the very install archive that ships.
cons="$work/consumer"
mkdir -p "$cons/prefix" || exit 2
(cd "$cons/prefix" && tar -xzf "$out/$inst_name") || fail "extracting the install archive"
pfx="$cons/prefix/$inst_dir"
[ -d "$pfx" ] || fail "the install archive has no top directory $inst_dir"
# No path of this host inside the shipped install tree, in the logical or the physical form.
phys=$(cd "$ROOT" && pwd -P) || phys=$ROOT
if grep -r -a -l -F -e "$ROOT" -e "$phys" "$cons/prefix" > "$work/leak.out" 2> /dev/null; then
  fail "the install archive holds a path of this checkout: $(sed -n '1p' "$work/leak.out" | sed "s|$cons/prefix/||")"
fi
cp -R tests/installed-consumer "$cons/src" || exit 2
if ! (
  unset CMAKE_PREFIX_PATH CMAKE_MODULE_PATH CMAKE_INSTALL_PREFIX CMAKE_TOOLCHAIN_FILE ivs_DIR ivs_ROOT IVS_ROOT \
    CPATH C_INCLUDE_PATH CPLUS_INCLUDE_PATH OBJC_INCLUDE_PATH LIBRARY_PATH CFLAGS CPPFLAGS LDFLAGS \
    LD_LIBRARY_PATH DYLD_LIBRARY_PATH DYLD_FALLBACK_LIBRARY_PATH DYLD_FRAMEWORK_PATH DYLD_INSERT_LIBRARIES
  cmake -G Ninja -S "$cons/src" -B "$cons/build" -DCMAKE_PREFIX_PATH="$pfx" \
    -DCMAKE_FIND_USE_PACKAGE_REGISTRY=OFF -DCMAKE_FIND_USE_SYSTEM_PACKAGE_REGISTRY=OFF
) > "$work/consumer.cfg.log" 2>&1; then
  cat "$work/consumer.cfg.log"
  fail "configuring the consumer against the install archive"
fi
if ! cmake --build "$cons/build" > "$work/consumer.build.log" 2>&1; then
  cat "$work/consumer.build.log"
  fail "building the consumer against the install archive"
fi
set --
for i in $imgs; do set -- "$@" "$rel/images/$i"; done
cst=0
"$cons/build/consumer" "$@" > "$work/consumer.out" 2> "$work/consumer.err" || cst=$?
if [ "$cst" -ne 0 ]; then
  sed 's/^/# /' "$work/consumer.out" "$work/consumer.err"
  fail "the consumer exited $cst"
fi
grep -v '^#' data/expected/pkg-consumer.golden > "$work/golden.body"
if ! cmp -s "$work/golden.body" "$work/consumer.out"; then
  diff "$work/golden.body" "$work/consumer.out" | sed 's/^/# /' | head -n 20
  fail "the consumer output differs from data/expected/pkg-consumer.golden"
fi
printf 'release: consumer against %s: output equals data/expected/pkg-consumer.golden (%s lines)\n' \
  "$inst_name" "$(grep -c . "$work/consumer.out")"

# (g) The extracted module (plan 68-03, SHIP-05, T-68-02): unpack the libretro archive outside the
# build tree, hand it the project-made zero firmware and a committed container, and require the load
# to answer the committed shape/AV pins. Byte identity proves the staged bytes ship; only a load
# proves the module is usable outside the build tree. Runs before gh release create, never in it.
probe_bin="$rel/tests/ivs_libretro_probe"
[ -x "$probe_bin" ] || refuse "$probe_bin does not exist (the release preset must build the libretro probe)"
psys="$work/probe-sys"
mkdir -p "$psys" "$work/exp" || exit 2
tar -xzf "$out/$lr_name" -C "$work/exp" || fail "extracting the libretro archive for the probe"
dd if=/dev/zero of="$psys/exec.bin" bs=8192 count=1 2> /dev/null || fail "making the zero EXEC image"
dd if=/dev/zero of="$psys/grom.bin" bs=2048 count=1 2> /dev/null || fail "making the zero GROM image"
geom=$(awk '$1 == "video.geometry" { print $2; exit }' data/golden/demo-lamp-tone-pass.digests)
[ -n "$geom" ] || fail "data/golden/demo-lamp-tone-pass.digests has no video.geometry row"
asp=$(awk 'BEGIN { printf "%.6f", 4 / 3 }')
probe_st=0
"$probe_bin" "$work/exp/$lr_dir/ivs_retro_libretro.$soext" "$psys" "$rel/images/lamp-tone.ivsc" --mode av \
  > "$work/probe.log" 2>&1 || probe_st=$?
if [ "$probe_st" -ne 0 ]; then
  sed 's/^/# /' "$work/probe.log"
  fail "the extracted module did not load (libretro-probe-load)"
fi
grep -q -x -F -- "-- libretro-system-info name=ivs version=$version" "$work/probe.log" \
  || { sed 's/^/# /' "$work/probe.log"; fail "the extracted module did not answer the system-info version $version"; }
si_row=$(grep -m1 '^-- libretro-system-info ' "$work/probe.log")
printf '%s\n' "$si_row"
av_row=$(grep -m1 '^-- libretro-av ' "$work/probe.log")
printf '%s\n' "$av_row" | grep -q -F -- "base=$geom max=$geom aspect=$asp" \
  || { sed 's/^/# /' "$work/probe.log"; fail "the extracted module's AV row is not base=$geom max=$geom aspect=$asp"; }
av_ok=$(printf '%s\n' "$av_row" | awk '
  {
    for (i = 1; i <= NF; i++) {
      k = $i; sub(/=.*/, "", k); v = $i; sub(/^[^=]*=/, "", v)
      if (k == "fps" || k == "rate") {
        seen[k]++
        if (v !~ /^[0-9]+([.][0-9]+)?([eE][-+]?[0-9]+)?$/ || v + 0 <= 0) bad = 1
      }
    }
  }
  END { print (!bad && seen["fps"] == 1 && seen["rate"] == 1) ? "ok" : "bad" }')
[ "$av_ok" = ok ] \
  || { sed 's/^/# /' "$work/probe.log"; fail "the extracted module's fps or rate is absent or not finite and positive"; }
printf 'release: extracted-module %s\n' "$av_row"

printf 'release: assets in %s\n' "${out#"$ROOT"/}"
for n in "$src_name" "$inst_name" "$lr_name" SHA256SUMS; do
  printf 'release:   %s %s bytes\n' "$n" "$(wc -c < "$out/$n" | tr -d ' ')"
done
sed 's/^/release:   sha256 /' "$out/SHA256SUMS"

# (h) Publish: the draft pre-release, only inside GitHub Actions, only after every check above.
if [ "$publish" -eq 1 ]; then
  gh release create "$tag" "$out/$src_name" "$out/$inst_name" "$out/$lr_name" "$out/SHA256SUMS" \
    --draft --prerelease --verify-tag --latest=false --title "$tag" --notes-file "$notes" \
    || fail "gh release create"
  printf 'release: draft pre-release %s created\n' "$tag"
else
  printf 'release: dry run complete, nothing was published\n'
fi
