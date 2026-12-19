# SPDX-License-Identifier: MIT
# Root build of the deterministic machine core and its tests (D-19).
# Developer loop: cmake --preset dev && cmake --build --preset dev && ctest --preset dev
cmake_minimum_required(VERSION 3.25)
# One version source of truth (D-34, plan 04-22): the IVS_API_VERSION_{MAJOR,MINOR,PATCH} macros
# of core/include/ivs/ivs.h, read before project() so the package version file, the header and
# ivs_api_version() cannot disagree. A missing or unparsable macro fails the configure.
set(ivs_version_parts "")
foreach(part MAJOR MINOR PATCH)
  file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/core/include/ivs/ivs.h" ivs_version_line
    REGEX "^#define IVS_API_VERSION_${part} [0-9]+[uU]?$")
  list(LENGTH ivs_version_line ivs_version_n)
  if(NOT ivs_version_n EQUAL 1)
    message(FATAL_ERROR "core/include/ivs/ivs.h: expected one '#define IVS_API_VERSION_${part} <n>' line")
  endif()
  string(REGEX REPLACE "^#define IVS_API_VERSION_${part} ([0-9]+)[uU]?$" "\\1" ivs_version_value "${ivs_version_line}")
  list(APPEND ivs_version_parts "${ivs_version_value}")
endforeach()
list(JOIN ivs_version_parts "." ivs_version_parsed)
project(ivs VERSION ${ivs_version_parsed} LANGUAGES C)
include(GNUInstallDirs)

set(CMAKE_C_STANDARD 17)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

option(IVS_WERROR "Treat warnings as errors (ON in the presets, OFF for downstream builds)" OFF)
option(IVS_SAN "Build the core and tests with AddressSanitizer and UndefinedBehaviorSanitizer" OFF)
option(IVS_FAULT_CONTROLS "Build the named-fault control executables (dev tree only)" OFF)

include(cmake/IvsWarnings.cmake)

add_subdirectory(core)
add_subdirectory(runner)
# Build-tree image tool and images (plan 04-14, D-30): sets IVS_IMAGES_DIR before tests.
add_subdirectory(tools/pack)
# Reference PCM converter (plan 05-10, D-21): internal static target, no install rule.
add_subdirectory(tools/pcm)
# Project mini-assembler (plan 07-03, D-17): build-only executable, no install rule.
add_subdirectory(tools/asm)
# Benchmark tool (plan 08-18, D-21): build-only executable ivs-bench, no install rule; the clock lives only in its bench_host.c.
add_subdirectory(tools/bench)
# Wrap tool (plan 14-01, D-47): build-only executable ivs_flatwrap, no install rule; it writes the container the
# core already parses, over the layout in core/src/content/ivsc.h, and detects nothing about its input.
add_subdirectory(tools/flatwrap)
# Inspection instrument (Phase 18, plan 18-02, TOOL-02, TOOL-09): build-only executable ivs-inspect, no
# install rule, so it is never shipped and the installed prefix keeps its eleven paths.
add_subdirectory(tools/inspect)
# Presentation limb (Phase 23, plan 23-02, TOOL-10): build-only executable ivs-present, no install rule, so
# it is never shipped and the installed prefix keeps its eleven paths.
add_subdirectory(tools/present)
# The export spelling of the two host modules (plan 95-02, CAP-02): defined ONCE here, before host/ and
# tests/, so host/libretro's MODULE and the tests' capture stub MODULE define the same IVS_API spelling.
# Every project target carries -fvisibility=hidden (cmake/IvsWarnings.cmake) and the installed headers
# keep IVS_API empty (D-35), so a target that does not define it exports nothing a frontend could resolve.
if(MSVC)
  set(ivs_host_api "__declspec(dllexport)")
else()
  set(ivs_host_api "__attribute__((visibility(\"default\")))")
endif()

# Host shim (plan 15-01, TOOL-08, D-48, D-35): a build-only SHARED target with no install rule, so the
# installed package keeps its eleven paths and the release ships no shared object.
add_subdirectory(host)

enable_testing()
add_subdirectory(tests)
