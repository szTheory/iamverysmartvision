---
feasibility_status: pending
oracle_commit: 06a960d1c0755a64e90f9b620b0cac3c200cd546
oracle_sha256: 5cd404eedf5a386a517fbd7f3f704ee96b7d7049d1eb98e3abae5794ba46b2d5
driver_source_sha256: 8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc
capture_impl_sha256: 8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc
wrapper_sha256: 7d1178756a0e311635289f9bb4f1fc1e9d04cf1c83300fa0508e0746dd10b868
driver_executable_sha256: dee5a3bf45b0e2e39bd9f085055271f5064d35e4a688ac8096230f79d2aee799
positive_run: pending
controls_run: pending
---

# Phase 57 feasibility receipt

## Frozen pre-run binding

The corrected schedule, XRGB/PCM witness, control matrix and 15-second child bound are frozen
in [57-ORACLE.md](57-ORACLE.md). This receipt binds that exact oracle commit and digest before
the first positive module session. The oracle bytes were checked with `shasum -a 256`.

| Binding | Value |
|---|---|
| Oracle commit | `06a960d1c0755a64e90f9b620b0cac3c200cd546` |
| Oracle SHA-256 | `5cd404eedf5a386a517fbd7f3f704ee96b7d7049d1eb98e3abae5794ba46b2d5` |

No positive module session or objective control has run yet.

## Disposable comparator and command binding

The disposable comparator, capture implementation, command wrapper and compiled driver
executable are hashed and committed here **before** the positive.

| Item | SHA-256 |
|---|---|
| Scratch driver source (feasibility mode + callback capture, one TU) | `8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc` |
| Callback capture implementation (same translation unit) | `8f38febf7af7d7bff43d35b9415692becc0ffa132dfa4a697ab11f450a1d09bc` |
| Watchdog and command wrapper | `7d1178756a0e311635289f9bb4f1fc1e9d04cf1c83300fa0508e0746dd10b868` |
| Sanitized driver executable | `dee5a3bf45b0e2e39bd9f085055271f5064d35e4a688ac8096230f79d2aee799` |

The disposable build was configured exactly as recorded in the oracle (Debug, `-O1 -g`,
`IVS_SAN=ON`, `IVS_WERROR=ON`, `IVS_FAULT_CONTROLS=ON`, install libdir `lib`) and built the
targets `ivs_retro_libretro ivs_libretro_probe ivs_images ivs_asm ivs_pack`. The wrapper passed
`sh -n` and the watchdog self-control (quiet stop plus a one-second expiry observing the marker
before TERM and reaping both children) before the positive.

Built identities for this run:

| Artifact | SHA-256 |
|---|---|
| Module `host/ivs_retro_libretro.dylib` | `4d3953e6003bfbee7a0d0ea91ee6f210e2a85a1a13af980fec99e8d6d8e4395d` |
| Generated `images/beacon-catch.ivsc` | `53be6295ed7e5f1becb094e621b272cab96cba1a4451e283bc1e5b38729ac8d0` |
| Generated `images/boot-stub-2.exec` / private `exec.bin` | `a2cea795516799811a3ed1df9020d8ed80b90a5a2322d4e5feac38f350538660` |

The generated IVSC and boot stub are byte-identical to the Phase 56 build; the module digest
differs because the module was rebuilt from the Phase 57 source base. The private scratch system
directory contains only `exec.bin`; the absent `grom.bin` is supplied by the module as its
documented in-memory zero GROM.

## Positive result and disposition

Pending: one bounded ordinary-content positive (8 `retro_run` calls, armed 15-second watchdog)
has not run. `feasibility_status` stays `pending` until the positive is decided and, only on a
positive pass, the four controls resolve it.
