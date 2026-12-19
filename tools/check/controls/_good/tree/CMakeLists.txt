# SPDX-License-Identifier: MIT
# Toy project of the control tree (plan 05-10): the c-build step configures and builds the dev and release
# presets and compares the tracked C sources with the lists the build writes. This project writes the nine
# lists (ivs-core-sources.txt, ivs-runner-sources.txt, ivs-pack-sources.txt, ivs-pcm-sources.txt,
# ivs-asm-sources.txt, plan 07-03, ivs-bench-sources.txt, plan 08-18, ivs-flatwrap-sources.txt, plan 14-01, empty
# like the pack list, ivs-inspect-sources.txt, plan 18-02, and ivs-present-sources.txt, plan 23-02) for the toy
# sources and has the target ivs_faults the dev tree builds; it compiles nothing.
cmake_minimum_required(VERSION 3.25)
project(toy LANGUAGES C)
file(WRITE "${CMAKE_BINARY_DIR}/ivs-core-sources.txt" "core/src/cpu/good.c\ncore/src/machine/machine_digest.c\n")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-runner-sources.txt" "runner/good.c\nrunner/hostio.c\n")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-pack-sources.txt" "")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-pcm-sources.txt" "tools/pcm/good.c\n")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-asm-sources.txt" "tools/asm/good.c\n")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-bench-sources.txt" "")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-flatwrap-sources.txt" "")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-inspect-sources.txt" "tools/inspect/good.c\n")
file(WRITE "${CMAKE_BINARY_DIR}/ivs-present-sources.txt" "tools/present/good.c\n")
add_custom_target(ivs_faults)
# The capture stub target the real tree builds (review WR-07): the toy project compiles nothing, so this
# is an empty target of the same name; c-build's sentinel/symbol/load checks run only where a real stub
# file exists.
add_custom_target(ivs_capture_stub)
