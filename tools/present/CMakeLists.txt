# SPDX-License-Identifier: MIT
# tools/present (Phase 23, plan 23-02, TOOL-10, D23-01, D23-02): the target ivs_present and the executable
# ivs-present (the underscore target / hyphen executable convention ivs_pack, ivs_asm, ivs_bench,
# ivs_flatwrap and ivs_inspect follow; the source list below is the hyphenated ivs-present-sources.txt).
# It is a development instrument: NO install rule anywhere in this file, never shipped, built in both
# presets like the other tools, so the installed prefix keeps its eleven paths and no release archive can
# carry it. tools/check/steps/pkg-install.sh's `present-absent` case and release-assets.sh's
# `present-unlisted-member` case are what make its absence a check rather than a statement.
#
# It links NO runner code. runner/frame_export.c is COMPILED IN as a source -- the
# tests/CMakeLists.txt ivs_host_harness precedent -- rather than linked from ivs_runner_lib, and ivs_refpcm
# is the already separate static library of tools/pcm. The link line therefore carries neither
# ivs_runner_lib nor ivs_core_internal, so the artifact holds no ivs_runner_* symbol at all and cannot
# reach the runner's own export callbacks, which runner/ivs_runner.h documents as never for a scenario
# that names owner content. runner-process.present.link-closure reads the built artifact and requires
# exactly that, with ivs-run as the stand-in that must fire.
#
# IVS_PRESENT_TREE_ROOT is the configure-time work-tree root the output rule compares against, resolved
# physically at run time. What the frozen page calls "the work tree" is therefore THIS checkout -- the tree
# the binary was configured against -- and not a property of the invocation (WR-01, stated in present.c's
# header): a second checkout of the repository is physically outside it and is accepted, and a build whose
# source tree has moved refuses every output (fail closed). Resolving the root at run time from the binary's
# own location was considered and rejected: a binary copied out of its tree has no tree to resolve, so the
# rule would either refuse every output on a PATH invocation or move the boundary rather than close it.
# IVS_PRESENT_SOURCES (relative to tools/present/) is written repo-relative to the
# build tree (ivs-present-sources.txt) like the lists of the other tools, so the c-build step finds a
# tracked tools/present/*.c that is not compiled. runner/frame_export.c is deliberately NOT listed there:
# it is already a line of ivs-runner-sources.txt, and a second listing would make the c-build step see one
# tracked path twice under two different module patterns.
#
# A header (present.h) exists here and tools/inspect deliberately has none: that tool pinned its command
# surface to two sources and refused a fourth file, while plan 23-02's CONTEXT decides on four files for
# this limb. The header is the decision and says so; a four-file split whose only seam is an implicit
# prototype written twice would be the worse trade.

set(IVS_PRESENT_SOURCES
  present.c
  present_run.c
)

add_executable(ivs_present ${IVS_PRESENT_SOURCES} "${PROJECT_SOURCE_DIR}/runner/frame_export.c")
set_target_properties(ivs_present PROPERTIES OUTPUT_NAME ivs-present INTERPROCEDURAL_OPTIMIZATION OFF
  LINKER_LANGUAGE C)
target_include_directories(ivs_present PRIVATE "${PROJECT_SOURCE_DIR}/runner")
target_link_libraries(ivs_present PRIVATE ivs_core ivs_refpcm ivs_warnings ivs_san)
target_compile_definitions(ivs_present PRIVATE "IVS_PRESENT_TREE_ROOT=\"${PROJECT_SOURCE_DIR}\"")

set(listed "")
foreach(src IN LISTS IVS_PRESENT_SOURCES)
  string(APPEND listed "tools/present/${src}\n")
endforeach()
file(WRITE "${CMAKE_BINARY_DIR}/ivs-present-sources.txt.tmp" "${listed}")
file(COPY_FILE "${CMAKE_BINARY_DIR}/ivs-present-sources.txt.tmp" "${CMAKE_BINARY_DIR}/ivs-present-sources.txt"
  ONLY_IF_DIFFERENT)
