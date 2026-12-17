/* SPDX-License-Identifier: MIT */
/* Mandatory first include of every core .c file (D-21, A-09). Only these standard headers
 * are allowed in the core. The poison pragma comes last: placed before <stddef.h> it trips
 * on a standard typedef (RESEARCH Pitfall 1). The core is integer-only. */
#ifndef IVS_PRELUDE_H
#define IVS_PRELUDE_H

#include <limits.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

/* MSVC has no __builtin_trap: end the process the same way. The poison pragma is GCC and Clang
 * only; the c-purity step holds the float ban for every host. */
#ifdef _MSC_VER
__declspec(noreturn) void __fastfail(unsigned int code);
#pragma intrinsic(__fastfail)
#define __builtin_trap() __fastfail(7u)
#else
#pragma GCC poison float double
#endif

#endif
