/*
 * This is a RANDOMLY GENERATED PROGRAM.
 *
 * Generator: csmith 2.3.0
 * Git version: e3fc659
 * Options:   --no-volatiles --no-packed-struct --no-math64 --no-bitfields --max-funcs 15 --lang-cpp
 * Seed:      2368448738
 */


/* -*- mode: C -*-
 *
 * Copyright (c) 2007-2010 The University of Utah
 * All rights reserved.
 *
 * This file is part of `csmith', a random generator of C programs.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 *   * Redistributions of source code must retain the above copyright notice,
 *     this list of conditions and the following disclaimer.
 *
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in the
 *     documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
 * LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

#ifndef RANDOM_RUNTIME_H
#define RANDOM_RUNTIME_H

#ifdef CSMITH_MINIMAL
#include "csmith_minimal.h"
#else

/*****************************************************************************/

#include <string.h>

#define __STDC_LIMIT_MACROS
/* -*- mode: C -*-
 *
 * Copyright (c) 2007-2010 The University of Utah
 * All rights reserved.
 *
 * This file is part of `csmith', a random generator of C programs.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 *   * Redistributions of source code must retain the above copyright notice,
 *     this list of conditions and the following disclaimer.
 *
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in the
 *     documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
 * LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

#ifndef RANDOM_INC_H
#define RANDOM_INC_H


#if defined(STANDALONE)
  #if defined(_MSC_VER)
    #include <limits.h>
    #include "windows/stdint.h"
  #elif defined (IA32_ARCH)
    #include "stdint_ia32.h"
  #elif defined (IA64_ARCH)
    #include "stdint_ia64.h"
  #elif defined (MSP430)
    #include "stdint_msp430.h"
  #elif defined (AVR_ARCH)
    #include "stdint_avr.h"
  #else
    #include "stdint_ia32.h"
  #endif
#else
  #include <limits.h>
  #if defined(_MSC_VER)
    #include "windows/stdint.h"
  #else
    #include <stdint.h>
  #endif
#endif

#include <assert.h>

/*****************************************************************************/

#ifndef DEPUTY
#define COUNT(n)
#define TC
#define SAFE
#endif

/*****************************************************************************/

#ifdef LOG_WRAPPERS
#include "wrapper.h"
char __failed_checks[N_WRAP+1];
char __executed_checks[N_WRAP+1];
#define UNDEFINED(__val) (__failed_checks[index]=1,(__val))
#define LOG_INDEX , int index
#define LOG_EXEC __executed_checks[index]=1;
#else
#define UNDEFINED(__val) (__val)
#define LOG_INDEX
#define LOG_EXEC
#endif

#if defined(AVR_ARCH)
#include "platform_avr.h"
#elif defined (MSP430)
#include "platform_msp430.h"
#else
/* -*- mode: C -*-
 *
 *
 * Copyright (c) 2007, 2008 The University of Utah
 * All rights reserved.
 *
 * This file is part of `csmith', a random generator of C programs.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 *   * Redistributions of source code must retain the above copyright notice,
 *     this list of conditions and the following disclaimer.
 *
 *   * Redistributions in binary form must reproduce the above copyright
 *     notice, this list of conditions and the following disclaimer in the
 *     documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
 * ARE DISCLAIMED.  IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
 * LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
 * CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

#ifndef PLATFORM_GENERIC_H
#define PLATFORM_GENERIC_H

/*****************************************************************************/

#ifdef STANDALONE
extern int printf (const char *, ...);
#else
#include <stdio.h>
#endif

static void
platform_main_begin(void)
{
	/* Nothing to do. */
}

static void
platform_main_end(uint32_t crc, int flag)
{
#if defined (__FRAMAC)
    Frama_C_dump_assert_each();
#endif
	printf ("checksum = %X\n", crc);
#if defined (LOG_WRAPPERS)
	{
		int i, first;

		printf ("executed wrappers: ");
		first = 1;
		for (i=1; i<N_WRAP+1; i++) {
			if (__executed_checks[i]) {
				if (!first) {
					printf (",");
				} else {
					first = 0;
				}
				printf ("%d", i);
			}
		}
		printf ("\n");

		printf ("dead wrappers: ");
		first = 1;
		for (i=1; i<N_WRAP+1; i++) {
			if (!__executed_checks[i]) {
				if (!first) {
					printf (",");
				} else {
					first = 0;
				}
				printf ("%d", i);
			}
		}
		printf ("\n");

		printf ("wrappers that failed at least once: ");
		first = 1;
		for (i=1; i<N_WRAP+1; i++) {
			if (__failed_checks[i]) {
				if (!first) {
					printf (",");
				} else {
					first = 0;
				}
				printf ("%d", i);
			}
		}
		printf ("\n");

		printf ("wrappers that never failed (or never executed): ");
		first = 1;
		for (i=1; i<N_WRAP+1; i++) {
			if (!__failed_checks[i]) {
				if (!first) {
					printf (",");
				} else {
					first = 0;
				}
				printf ("%d", i);
			}
		}
		printf ("\n");
	}
#endif
}

#define MB (1<<20)

/*****************************************************************************/

#endif /* PLATFORM_GENERIC_H */

/*
 * Local Variables:
 * c-basic-offset: 4
 * tab-width: 4
 * End:
 */

/* End of file. */#endif

#define STATIC static

#if defined (USE_MATH_MACROS_NOTMP)
#include "safe_math_macros_notmp.h"
#elif defined (USE_MATH_MACROS)
#include "safe_math_macros.h"
#else
#define FUNC_NAME(x) (safe_##x)

#ifndef SAFE_MATH_H
#define SAFE_MATH_H









STATIC int8_t
FUNC_NAME(unary_minus_func_int8_t_s)(int8_t si LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT8_MAX>=INT_MAX)
    (si==INT8_MIN) ?
    (UNDEFINED(si)) :
#endif
#endif
    -si;
}

STATIC int8_t
FUNC_NAME(add_func_int8_t_s_s)(int8_t si1, int8_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT8_MAX>=INT_MAX)
    (((si1>0) && (si2>0) && (si1 > (INT8_MAX-si2))) || ((si1<0) && (si2<0) && (si1 < (INT8_MIN-si2)))) ?
    (UNDEFINED(si1)) :
#endif
#endif
    (si1 + si2);
}

STATIC int8_t
FUNC_NAME(sub_func_int8_t_s_s)(int8_t si1, int8_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT8_MAX>=INT_MAX)
    (((si1^si2) & (((si1 ^ ((si1^si2) & (~INT8_MAX)))-si2)^si2)) < 0) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    (si1 - si2);
}

STATIC int8_t
FUNC_NAME(mul_func_int8_t_s_s)(int8_t si1, int8_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT8_MAX>=INT_MAX)
    (((si1 > 0) && (si2 > 0) && (si1 > (INT8_MAX / si2))) || ((si1 > 0) && (si2 <= 0) && (si2 < (INT8_MIN / si1))) || ((si1 <= 0) && (si2 > 0) && (si1 < (INT8_MIN / si2))) || ((si1 <= 0) && (si2 <= 0) && (si1 != 0) && (si2 < (INT8_MAX / si1)))) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    si1 * si2;
}

STATIC int8_t
FUNC_NAME(mod_func_int8_t_s_s)(int8_t si1, int8_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT8_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 % si2);
}

STATIC int8_t
FUNC_NAME(div_func_int8_t_s_s)(int8_t si1, int8_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT8_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 / si2);
}

STATIC int8_t
FUNC_NAME(lshift_func_int8_t_s_s)(int8_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32) || (left > (INT8_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC int8_t
FUNC_NAME(lshift_func_int8_t_s_u)(int8_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32) || (left > (INT8_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC int8_t
FUNC_NAME(rshift_func_int8_t_s_s)(int8_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32))? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC int8_t
FUNC_NAME(rshift_func_int8_t_s_u)(int8_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}



STATIC int16_t
FUNC_NAME(unary_minus_func_int16_t_s)(int16_t si LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT16_MAX>=INT_MAX)
    (si==INT16_MIN) ?
    (UNDEFINED(si)) :
#endif
#endif
    -si;
}

STATIC int16_t
FUNC_NAME(add_func_int16_t_s_s)(int16_t si1, int16_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT16_MAX>=INT_MAX)
    (((si1>0) && (si2>0) && (si1 > (INT16_MAX-si2))) || ((si1<0) && (si2<0) && (si1 < (INT16_MIN-si2)))) ?
    (UNDEFINED(si1)) :
#endif
#endif
    (si1 + si2);
}

STATIC int16_t
FUNC_NAME(sub_func_int16_t_s_s)(int16_t si1, int16_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT16_MAX>=INT_MAX)
    (((si1^si2) & (((si1 ^ ((si1^si2) & (~INT16_MAX)))-si2)^si2)) < 0) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    (si1 - si2);
}

STATIC int16_t
FUNC_NAME(mul_func_int16_t_s_s)(int16_t si1, int16_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT16_MAX>=INT_MAX)
    (((si1 > 0) && (si2 > 0) && (si1 > (INT16_MAX / si2))) || ((si1 > 0) && (si2 <= 0) && (si2 < (INT16_MIN / si1))) || ((si1 <= 0) && (si2 > 0) && (si1 < (INT16_MIN / si2))) || ((si1 <= 0) && (si2 <= 0) && (si1 != 0) && (si2 < (INT16_MAX / si1)))) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    si1 * si2;
}

STATIC int16_t
FUNC_NAME(mod_func_int16_t_s_s)(int16_t si1, int16_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT16_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 % si2);
}

STATIC int16_t
FUNC_NAME(div_func_int16_t_s_s)(int16_t si1, int16_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT16_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 / si2);
}

STATIC int16_t
FUNC_NAME(lshift_func_int16_t_s_s)(int16_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32) || (left > (INT16_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC int16_t
FUNC_NAME(lshift_func_int16_t_s_u)(int16_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32) || (left > (INT16_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC int16_t
FUNC_NAME(rshift_func_int16_t_s_s)(int16_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32))? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC int16_t
FUNC_NAME(rshift_func_int16_t_s_u)(int16_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}



STATIC int32_t
FUNC_NAME(unary_minus_func_int32_t_s)(int32_t si LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT32_MAX>=INT_MAX)
    (si==INT32_MIN) ?
    (UNDEFINED(si)) :
#endif
#endif
    -si;
}

STATIC int32_t
FUNC_NAME(add_func_int32_t_s_s)(int32_t si1, int32_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT32_MAX>=INT_MAX)
    (((si1>0) && (si2>0) && (si1 > (INT32_MAX-si2))) || ((si1<0) && (si2<0) && (si1 < (INT32_MIN-si2)))) ?
    (UNDEFINED(si1)) :
#endif
#endif
    (si1 + si2);
}

STATIC int32_t
FUNC_NAME(sub_func_int32_t_s_s)(int32_t si1, int32_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT32_MAX>=INT_MAX)
    (((si1^si2) & (((si1 ^ ((si1^si2) & (~INT32_MAX)))-si2)^si2)) < 0) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    (si1 - si2);
}

STATIC int32_t
FUNC_NAME(mul_func_int32_t_s_s)(int32_t si1, int32_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT32_MAX>=INT_MAX)
    (((si1 > 0) && (si2 > 0) && (si1 > (INT32_MAX / si2))) || ((si1 > 0) && (si2 <= 0) && (si2 < (INT32_MIN / si1))) || ((si1 <= 0) && (si2 > 0) && (si1 < (INT32_MIN / si2))) || ((si1 <= 0) && (si2 <= 0) && (si1 != 0) && (si2 < (INT32_MAX / si1)))) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    si1 * si2;
}

STATIC int32_t
FUNC_NAME(mod_func_int32_t_s_s)(int32_t si1, int32_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT32_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 % si2);
}

STATIC int32_t
FUNC_NAME(div_func_int32_t_s_s)(int32_t si1, int32_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT32_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 / si2);
}

STATIC int32_t
FUNC_NAME(lshift_func_int32_t_s_s)(int32_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32) || (left > (INT32_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC int32_t
FUNC_NAME(lshift_func_int32_t_s_u)(int32_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32) || (left > (INT32_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC int32_t
FUNC_NAME(rshift_func_int32_t_s_s)(int32_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32))? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC int32_t
FUNC_NAME(rshift_func_int32_t_s_u)(int32_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}

#ifndef NO_LONGLONG


STATIC int64_t
FUNC_NAME(unary_minus_func_int64_t_s)(int64_t si LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT64_MAX>=INT_MAX)
    (si==INT64_MIN) ?
    (UNDEFINED(si)) :
#endif
#endif
    -si;
}

STATIC int64_t
FUNC_NAME(add_func_int64_t_s_s)(int64_t si1, int64_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT64_MAX>=INT_MAX)
    (((si1>0) && (si2>0) && (si1 > (INT64_MAX-si2))) || ((si1<0) && (si2<0) && (si1 < (INT64_MIN-si2)))) ?
    (UNDEFINED(si1)) :
#endif
#endif
    (si1 + si2);
}

STATIC int64_t
FUNC_NAME(sub_func_int64_t_s_s)(int64_t si1, int64_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT64_MAX>=INT_MAX)
    (((si1^si2) & (((si1 ^ ((si1^si2) & (~INT64_MAX)))-si2)^si2)) < 0) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    (si1 - si2);
}

STATIC int64_t
FUNC_NAME(mul_func_int64_t_s_s)(int64_t si1, int64_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
#if (INT64_MAX>=INT_MAX)
    (((si1 > 0) && (si2 > 0) && (si1 > (INT64_MAX / si2))) || ((si1 > 0) && (si2 <= 0) && (si2 < (INT64_MIN / si1))) || ((si1 <= 0) && (si2 > 0) && (si1 < (INT64_MIN / si2))) || ((si1 <= 0) && (si2 <= 0) && (si1 != 0) && (si2 < (INT64_MAX / si1)))) ? 
    (UNDEFINED(si1)) : 
#endif
#endif
    si1 * si2;
}

STATIC int64_t
FUNC_NAME(mod_func_int64_t_s_s)(int64_t si1, int64_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT64_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 % si2);
}

STATIC int64_t
FUNC_NAME(div_func_int64_t_s_s)(int64_t si1, int64_t si2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((si2 == 0) || ((si1 == INT64_MIN) && (si2 == (-1)))) ? 
    (UNDEFINED(si1)) : 
#endif
    (si1 / si2);
}

STATIC int64_t
FUNC_NAME(lshift_func_int64_t_s_s)(int64_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32) || (left > (INT64_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC int64_t
FUNC_NAME(lshift_func_int64_t_s_u)(int64_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32) || (left > (INT64_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC int64_t
FUNC_NAME(rshift_func_int64_t_s_s)(int64_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((int)right) < 0) || (((int)right) >= 32))? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC int64_t
FUNC_NAME(rshift_func_int64_t_s_u)(int64_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((left < 0) || (((unsigned int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}

#endif





STATIC uint8_t
FUNC_NAME(unary_minus_func_uint8_t_u)(uint8_t ui LOG_INDEX)
{
  LOG_EXEC
  return -ui;
}

STATIC uint8_t
FUNC_NAME(add_func_uint8_t_u_u)(uint8_t ui1, uint8_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 + ui2;
}

STATIC uint8_t
FUNC_NAME(sub_func_uint8_t_u_u)(uint8_t ui1, uint8_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 - ui2;
}

STATIC uint8_t
FUNC_NAME(mul_func_uint8_t_u_u)(uint8_t ui1, uint8_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ((unsigned int)ui1) * ((unsigned int)ui2);
}

STATIC uint8_t
FUNC_NAME(mod_func_uint8_t_u_u)(uint8_t ui1, uint8_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 % ui2);
}

STATIC uint8_t
FUNC_NAME(div_func_uint8_t_u_u)(uint8_t ui1, uint8_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 / ui2);
}

STATIC uint8_t
FUNC_NAME(lshift_func_uint8_t_u_s)(uint8_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32) || (left > (UINT8_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC uint8_t
FUNC_NAME(lshift_func_uint8_t_u_u)(uint8_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((unsigned int)right) >= 32) || (left > (UINT8_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC uint8_t
FUNC_NAME(rshift_func_uint8_t_u_s)(uint8_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC uint8_t
FUNC_NAME(rshift_func_uint8_t_u_u)(uint8_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (((unsigned int)right) >= 32) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}



STATIC uint16_t
FUNC_NAME(unary_minus_func_uint16_t_u)(uint16_t ui LOG_INDEX)
{
  LOG_EXEC
  return -ui;
}

STATIC uint16_t
FUNC_NAME(add_func_uint16_t_u_u)(uint16_t ui1, uint16_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 + ui2;
}

STATIC uint16_t
FUNC_NAME(sub_func_uint16_t_u_u)(uint16_t ui1, uint16_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 - ui2;
}

STATIC uint16_t
FUNC_NAME(mul_func_uint16_t_u_u)(uint16_t ui1, uint16_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ((unsigned int)ui1) * ((unsigned int)ui2);
}

STATIC uint16_t
FUNC_NAME(mod_func_uint16_t_u_u)(uint16_t ui1, uint16_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 % ui2);
}

STATIC uint16_t
FUNC_NAME(div_func_uint16_t_u_u)(uint16_t ui1, uint16_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 / ui2);
}

STATIC uint16_t
FUNC_NAME(lshift_func_uint16_t_u_s)(uint16_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32) || (left > (UINT16_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC uint16_t
FUNC_NAME(lshift_func_uint16_t_u_u)(uint16_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((unsigned int)right) >= 32) || (left > (UINT16_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC uint16_t
FUNC_NAME(rshift_func_uint16_t_u_s)(uint16_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC uint16_t
FUNC_NAME(rshift_func_uint16_t_u_u)(uint16_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (((unsigned int)right) >= 32) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}



STATIC uint32_t
FUNC_NAME(unary_minus_func_uint32_t_u)(uint32_t ui LOG_INDEX)
{
  LOG_EXEC
  return -ui;
}

STATIC uint32_t
FUNC_NAME(add_func_uint32_t_u_u)(uint32_t ui1, uint32_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 + ui2;
}

STATIC uint32_t
FUNC_NAME(sub_func_uint32_t_u_u)(uint32_t ui1, uint32_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 - ui2;
}

STATIC uint32_t
FUNC_NAME(mul_func_uint32_t_u_u)(uint32_t ui1, uint32_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ((unsigned int)ui1) * ((unsigned int)ui2);
}

STATIC uint32_t
FUNC_NAME(mod_func_uint32_t_u_u)(uint32_t ui1, uint32_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 % ui2);
}

STATIC uint32_t
FUNC_NAME(div_func_uint32_t_u_u)(uint32_t ui1, uint32_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 / ui2);
}

STATIC uint32_t
FUNC_NAME(lshift_func_uint32_t_u_s)(uint32_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32) || (left > (UINT32_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC uint32_t
FUNC_NAME(lshift_func_uint32_t_u_u)(uint32_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((unsigned int)right) >= 32) || (left > (UINT32_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC uint32_t
FUNC_NAME(rshift_func_uint32_t_u_s)(uint32_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC uint32_t
FUNC_NAME(rshift_func_uint32_t_u_u)(uint32_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (((unsigned int)right) >= 32) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}

#ifndef NO_LONGLONG


STATIC uint64_t
FUNC_NAME(unary_minus_func_uint64_t_u)(uint64_t ui LOG_INDEX)
{
  LOG_EXEC
  return -ui;
}

STATIC uint64_t
FUNC_NAME(add_func_uint64_t_u_u)(uint64_t ui1, uint64_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 + ui2;
}

STATIC uint64_t
FUNC_NAME(sub_func_uint64_t_u_u)(uint64_t ui1, uint64_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ui1 - ui2;
}

STATIC uint64_t
FUNC_NAME(mul_func_uint64_t_u_u)(uint64_t ui1, uint64_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return ((unsigned long long int)ui1) * ((unsigned long long int)ui2);
}

STATIC uint64_t
FUNC_NAME(mod_func_uint64_t_u_u)(uint64_t ui1, uint64_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 % ui2);
}

STATIC uint64_t
FUNC_NAME(div_func_uint64_t_u_u)(uint64_t ui1, uint64_t ui2 LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (ui2 == 0) ? 
    (UNDEFINED(ui1)) : 
#endif
    (ui1 / ui2);
}

STATIC uint64_t
FUNC_NAME(lshift_func_uint64_t_u_s)(uint64_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32) || (left > (UINT64_MAX >> ((int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((int)right));
}

STATIC uint64_t
FUNC_NAME(lshift_func_uint64_t_u_u)(uint64_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((unsigned int)right) >= 32) || (left > (UINT64_MAX >> ((unsigned int)right)))) ? 
    (UNDEFINED(left)) : 
#endif
    (left << ((unsigned int)right));
}

STATIC uint64_t
FUNC_NAME(rshift_func_uint64_t_u_s)(uint64_t left, int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    ((((int)right) < 0) || (((int)right) >= 32)) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((int)right));
}

STATIC uint64_t
FUNC_NAME(rshift_func_uint64_t_u_u)(uint64_t left, unsigned int right LOG_INDEX)
{
  LOG_EXEC
  return 
#ifndef UNSAFE
    (((unsigned int)right) >= 32) ? 
    (UNDEFINED(left)) : 
#endif
    (left >> ((unsigned int)right));
}

#endif

#endif
#undef FUNC_NAME
#endif

#define INT_BIT (sizeof(int)*CHAR_BIT)
#define _CSMITH_BITFIELD(x) (((x)>INT_BIT)?((x)%INT_BIT):(x))

#ifdef TCC

void* memcpy(void* dest, const void* src, size_t count) {
  char* dst8 = (char*)dest;
  char* src8 = (char*)src;
  
  while (count--) {
    *dst8++ = *src8++;
  }
  return dest;
}

void *memset(void *s, int c, size_t n)
{
    unsigned char* p=s;
    while(n--)
        *p++ = (unsigned char)c;
    return s;
}

#endif

#endif // RANDOM_INC_H
static uint32_t crc32_tab[256];
static uint32_t crc32_context = 0xFFFFFFFFUL;

static void 
crc32_gentab (void)
{
	uint32_t crc;
	const uint32_t poly = 0xEDB88320UL;
	int i, j;
	
	for (i = 0; i < 256; i++) {
		crc = i;
		for (j = 8; j > 0; j--) {
			if (crc & 1) {
				crc = (crc >> 1) ^ poly;
			} else {
				crc >>= 1;
			}
		}
		crc32_tab[i] = crc;
	}
}

static void 
crc32_byte (uint8_t b) {
	crc32_context = 
		((crc32_context >> 8) & 0x00FFFFFF) ^ 
		crc32_tab[(crc32_context ^ b) & 0xFF];
}

#if defined(__SPLAT__) || defined (__COMPCERT__) || defined(NO_LONGLONG)
static void 
crc32_8bytes (uint32_t val)
{
	crc32_byte ((val>>0) & 0xff);
	crc32_byte ((val>>8) & 0xff);
	crc32_byte ((val>>16) & 0xff);
	crc32_byte ((val>>24) & 0xff);
}

static void 
transparent_crc (uint32_t val, char* vname, int flag)
{
	crc32_8bytes(val);
	if (flag) {
  		printf("...checksum after hashing %s : %X\n", vname, crc32_context ^ 0xFFFFFFFFU);
	}
}
#else
static void 
crc32_8bytes (uint64_t val)
{
	crc32_byte ((val>>0) & 0xff);
	crc32_byte ((val>>8) & 0xff);
	crc32_byte ((val>>16) & 0xff);
	crc32_byte ((val>>24) & 0xff);
	crc32_byte ((val>>32) & 0xff);
	crc32_byte ((val>>40) & 0xff);
	crc32_byte ((val>>48) & 0xff);
	crc32_byte ((val>>56) & 0xff);
}

static void 
transparent_crc (uint64_t val, char* vname, int flag)
{
	crc32_8bytes(val);
	if (flag) {
  		printf("...checksum after hashing %s : %lX\n", vname, crc32_context ^ 0xFFFFFFFFUL);
	}
}
#endif

/*****************************************************************************/

#endif

#endif /* RANDOM_RUNTIME_H */

/*
 * Local Variables:
 * c-basic-offset: 4
 * tab-width: 4
 * End:
 */

/* End of file. */

static long __undefined;

/* --- Struct/Union Declarations --- */
union U0 {
   uint16_t  f0;
   int8_t  f1;
   uint32_t  f2;
   const uint16_t  f3;
};

/* --- GLOBAL VARIABLES --- */
static int16_t g_18[1][7][9] = {{{1L,1L,1L,(-1L),1L,0x008BL,0x008BL,1L,(-1L)},{1L,1L,1L,(-1L),1L,0x008BL,0x008BL,1L,(-1L)},{1L,1L,1L,(-1L),1L,0x008BL,0x008BL,1L,(-1L)},{1L,1L,1L,(-1L),1L,0x008BL,0x008BL,1L,(-1L)},{1L,1L,1L,(-1L),1L,0x008BL,0x008BL,1L,(-1L)},{1L,0x008BL,1L,(-1L),0x008BL,0x4B7CL,0x4B7CL,0x008BL,(-1L)},{1L,0x008BL,1L,(-1L),0x008BL,0x4B7CL,0x4B7CL,0x008BL,(-1L)}}};
static int32_t g_47 = (-1L);
static uint16_t g_55 = 0x9639L;
static uint8_t g_67 = 0xC3L;
static union U0 g_77 = {0x5C78L};
static int32_t g_97 = 0x6F7EBA05L;
static uint16_t g_124 = 0xEE79L;
static int32_t g_126 = 0x61AC8BEBL;
static int32_t *g_125 = &g_126;
static int32_t g_154 = 0xFEC7F1FFL;
static int32_t g_156 = (-1L);
static int8_t g_165 = 0x7FL;
static uint8_t g_166 = 0x67L;
static int32_t g_168 = 0xBBBBCA15L;
static int16_t *g_169 = NULL;
static union U0 g_170 = {0xD1BEL}; // XXX
static union U0 TEMP = {0};
static union U0 *g_178[9][1] = {{&g_77},{&TEMP},{&g_77},{&TEMP},{&g_77},{&TEMP},{&g_77},{&TEMP},{&g_77}};
static union U0 **g_177 = &g_178[7][0];
static uint32_t g_183 = 0x5FB0772EL;
static uint32_t g_191 = 4294967295UL;
static uint32_t g_199 = 1UL;
static int16_t g_239[1] = {0x477AL};
static int16_t g_241 = 1L;
static uint32_t **g_253 = NULL;
static int8_t *g_299 = &g_77.f1;
static int32_t g_334 = 0x014F3CCCL;
static int8_t g_335 = 0x94L;
static uint32_t g_336 = 0xF1FC1168L;
static const int8_t g_410 = 0x05L;
static const int32_t * const *g_437 = NULL;
static uint16_t TEMP2S;
static uint16_t *TEMP2 = &TEMP2S;
static uint16_t *g_469 = &g_170.f0;
static uint16_t **g_468 = &g_469;
static const uint32_t *g_473 = &g_183;
static const uint32_t **g_472 = &g_473;
static uint32_t g_497 = 0UL;
static int32_t g_543[10] = {0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L,0xEA349F03L};
static union U0 ***g_597 = &g_177;
static union U0 **** const g_596 = &g_597;
static const union U0 g_651 = {65533UL};
static const union U0 g_653 = {0x73B5L};
static const union U0 g_655 = {0x99DCL};
static const union U0 *g_654 = &g_655;
static int32_t g_673 = 4L;
static uint32_t *g_815 = NULL;
static uint32_t **g_814 = &g_815;
static union U0 g_846 = {65531UL};
static int32_t g_902 = 7L;
static const int16_t **g_903[6] = {NULL,NULL,NULL,NULL,NULL,NULL};
static const int16_t **g_905 = NULL;
static uint32_t **g_911 = &g_815;
static int32_t *g_928[5] = {&g_154,&g_154,&g_154,&g_154,&g_154};
static uint16_t g_1169 = 0xEA1FL;
static int8_t **g_1239 = &g_299;
static uint32_t * const g_1353[8][8] = {{&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183},{&g_497,&g_183,&g_497,&g_497,&g_183,&g_497,&g_497,&g_183},{&g_183,&g_497,&g_497,&g_183,&g_497,&g_497,&g_183,&g_497},{&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183},{&g_497,&g_183,&g_497,&g_497,&g_183,&g_497,&g_497,&g_183},{&g_183,&g_497,&g_497,&g_183,&g_497,&g_497,&g_183,&g_497},{&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183,&g_183},{&g_497,&g_183,&g_497,&g_497,&g_183,&g_497,&g_497,&g_183}};
static uint32_t * const * const g_1352 = &g_1353[6][5];
static uint32_t * const * const *g_1351 = &g_1352;
static uint32_t * const * const **g_1350 = &g_1351;
static uint8_t g_1362 = 1UL;
static union U0 *g_1420[9][3] = {{&g_846,&g_846,&g_846},{NULL,&TEMP,NULL},{&g_77,&g_77,&TEMP},{NULL,&TEMP,&TEMP},{&TEMP,&g_846,&g_77},{NULL,&g_846,NULL},{&g_77,&TEMP,&g_77},{NULL,NULL,&TEMP},{&g_846,&TEMP,&TEMP}};
static union U0 ** const g_1419 = &g_1420[6][1];
static union U0 ** const *g_1418[9][8][3] = {{{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{NULL,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{NULL,&g_1419,NULL},{&g_1419,&g_1419,&g_1419}},{{NULL,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{NULL,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419}},{{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,&g_1419}},{{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,NULL},{NULL,&g_1419,NULL},{&g_1419,NULL,NULL},{NULL,&g_1419,&g_1419},{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,NULL},{&g_1419,NULL,&g_1419}},{{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419}},{{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,NULL},{NULL,&g_1419,NULL},{&g_1419,NULL,NULL},{NULL,&g_1419,&g_1419},{&g_1419,&g_1419,NULL}},{{&g_1419,&g_1419,NULL},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419}},{{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,NULL},{NULL,&g_1419,NULL},{&g_1419,NULL,NULL}},{{NULL,&g_1419,&g_1419},{&g_1419,&g_1419,NULL},{&g_1419,&g_1419,NULL},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,NULL,&g_1419},{&g_1419,&g_1419,&g_1419},{&g_1419,&g_1419,&g_1419}}};
static uint32_t g_1498 = 0x17E59F99L;
static uint16_t ***g_1513 = &g_468;
static uint16_t ****g_1512[3] = {&g_1513,&g_1513,&g_1513};
static int8_t g_1523 = (-1L);
static int32_t **g_1555 = &g_125;
static int32_t ** const *g_1554 = &g_1555;
static int16_t g_1731 = 0x7409L;
static uint8_t g_1811 = 0x71L;
static const uint8_t *g_1876[1] = {&g_1362};
static const uint8_t **g_1875 = &g_1876[0];
static uint32_t *g_1914[7][5] = {{&g_183,&g_497,&g_183,&g_497,&g_183},{&g_497,&g_497,&g_183,&g_183,&g_183},{&g_183,&g_183,&g_183,&g_183,&g_497},{&g_497,&g_497,&g_497,&g_497,&g_183},{&g_497,&g_183,&g_183,&g_183,NULL},{&g_497,&g_183,&g_183,&g_183,&g_183},{&g_183,&g_497,&g_183,&g_183,&g_183}};
static uint16_t g_1936 = 6UL;
static int32_t g_1972 = 0xE6DDC64FL;
static int32_t *g_2083[5] = {&g_168,&g_168,&g_168,&g_168,&g_168};
static int8_t g_2172[10] = {1L,1L,1L,1L,1L,1L,1L,1L,1L,1L};
static union U0 **g_2259[6][6] = {{&g_1420[6][1],&g_178[2][0],NULL,NULL,&g_178[2][0],&g_1420[6][1]},{&g_1420[6][1],&g_1420[6][1],NULL,&g_1420[6][1],&g_1420[6][1],&g_1420[6][1]},{NULL,&g_1420[6][1],&g_1420[6][1],NULL,&g_178[2][0],NULL},{NULL,&g_178[2][0],NULL,&g_1420[6][1],&g_1420[6][1],NULL},{&g_1420[6][1],&g_1420[6][1],&g_1420[6][1],NULL,&g_1420[6][1],&g_1420[6][1]},{&g_1420[6][1],&g_178[2][0],NULL,NULL,&g_178[2][0],&g_1420[6][1]}};
static uint8_t *g_2272 = &g_1362;
static uint8_t **g_2271 = &g_2272;
static int16_t **** const g_2275 = NULL;
static const int16_t ****g_2281 = NULL;
static const uint32_t ***g_2303 = &g_472;
static const uint32_t ****g_2302 = &g_2303;
static uint16_t g_2330 = 2UL;
static uint8_t g_2385 = 0xE9L;
static int32_t g_2450 = 0x5ECF5640L;
static union U0 g_2540 = {0UL};
static uint16_t g_2562 = 0x17A4L;
static uint16_t ** const **g_2590 = NULL;
static int8_t g_2608 = 1L;
static int32_t ***g_2613 = &g_1555;
static int32_t ****g_2612 = &g_2613;
static uint16_t g_3122 = 8UL;
static int8_t *g_3128 = &g_1523;
static int8_t g_3183 = 0x2FL;
static uint32_t g_3203 = 0x6E488E6FL;
static uint32_t ***g_3310[2][4][5] = {{{&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253}},{{&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,NULL,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253}}};
static uint32_t ****g_3309[9][10] = {{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2]},{&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[0][0][1],&g_3310[0][3][2],&g_3310[0][3][2],&g_3310[1][0][0],&g_3310[0][3][2],&g_3310[0][3][2]}};
static uint32_t *****g_3308 = &g_3309[3][3];
static uint32_t ******g_3307[7][9][4] = {{{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{NULL,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,NULL,NULL},{NULL,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,NULL},{NULL,&g_3308,&g_3308,&g_3308}},{{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,NULL,&g_3308},{NULL,NULL,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{NULL,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{NULL,&g_3308,NULL,&g_3308}},{{&g_3308,&g_3308,&g_3308,NULL},{&g_3308,NULL,NULL,&g_3308},{&g_3308,&g_3308,&g_3308,NULL},{NULL,&g_3308,&g_3308,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308}},{{&g_3308,NULL,NULL,&g_3308},{&g_3308,&g_3308,&g_3308,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{NULL,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,NULL,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,NULL}},{{&g_3308,&g_3308,&g_3308,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,NULL,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{NULL,&g_3308,NULL,&g_3308}},{{&g_3308,NULL,&g_3308,&g_3308},{NULL,NULL,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,NULL,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,NULL}},{{NULL,&g_3308,NULL,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,NULL,&g_3308},{&g_3308,NULL,NULL,NULL},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,NULL,&g_3308},{NULL,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308},{&g_3308,&g_3308,&g_3308,&g_3308}}};
static const int32_t *g_3575 = &g_47;
static int16_t g_3585[1][3][3] = {{{0x81F8L,1L,0x81F8L},{0x7EC1L,0x7EC1L,0x7EC1L},{0x81F8L,1L,0x81F8L}}};
static int32_t g_3587 = 0L;
static int32_t g_3625 = 0x3CAC2DEBL;
static uint32_t g_3682 = 18446744073709551608UL;
static const int32_t ***g_3776 = NULL;
static const int32_t **** const g_3775[1] = {&g_3776};
static const int32_t **** const *g_3774 = &g_3775[0];
static const int32_t **** const **g_3773 = &g_3774;
static uint8_t ** const *g_3848[7][7] = {{&g_2271,&g_2271,&g_2271,NULL,&g_2271,&g_2271,NULL},{&g_2271,&g_2271,&g_2271,&g_2271,&g_2271,&g_2271,&g_2271},{&g_2271,NULL,&g_2271,&g_2271,NULL,&g_2271,&g_2271},{&g_2271,&g_2271,&g_2271,&g_2271,&g_2271,&g_2271,&g_2271},{&g_2271,NULL,&g_2271,NULL,&g_2271,&g_2271,&g_2271},{NULL,&g_2271,NULL,&g_2271,&g_2271,NULL,&g_2271},{&g_2271,&g_2271,&g_2271,NULL,NULL,NULL,NULL}};
static uint8_t ** const **g_3847 = &g_3848[3][4];
static uint16_t **** const *g_3884 = &g_1512[0];
static uint16_t **** const **g_3883 = &g_3884;
static int32_t g_4019 = (-1L);
static int32_t * const *g_4078 = &g_928[4];
static int32_t g_4081 = (-10L);
static int32_t g_4082 = 0x7D86460EL;
static int32_t g_4083[7] = {(-1L),(-1L),(-1L),(-1L),(-1L),(-1L),(-1L)};
static int32_t g_4084 = 0x00FDA96CL;
static int32_t g_4085 = 0xA23AA6ACL;
static int32_t g_4086 = 5L;
static uint16_t g_4124 = 0x09B1L;
static int16_t **g_4148 = &g_169;
static int16_t ***g_4147 = &g_4148;
static int16_t ****g_4146 = &g_4147;
static uint16_t *****g_4183[7] = {&g_1512[0],&g_1512[0],&g_1512[0],&g_1512[0],&g_1512[0],&g_1512[0],&g_1512[0]};
static union U0 g_4192 = {65535UL};
static uint16_t g_4326 = 0UL;
static union U0 g_4330 = {0xDD3FL};
static uint32_t ***g_4553 = &g_814;
static uint32_t ****g_4552 = &g_4553;
static const int32_t g_4609 = 0x9A35FCE9L;
static uint32_t g_4640 = 0UL;
static uint8_t g_4759 = 0UL;
static uint16_t g_4764[10] = {0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L,0xFC97L};
static uint32_t g_4791 = 18446744073709551614UL;
static union U0 g_4985 = {0xAB5EL};
static uint8_t g_4995 = 0x59L;
static uint32_t g_5052 = 0UL;
static uint16_t g_5237 = 65535UL;
static int16_t **** const *g_5280 = &g_2275;
static int16_t **** const ** const g_5279 = &g_5280;
static int32_t *** const **g_5323 = NULL;
static int32_t *** const ***g_5322 = &g_5323;
static int16_t g_5373 = 0x3E92L;


/* --- FORWARD DECLARATIONS --- */
static uint32_t  func_1(void);
static int32_t  func_2(int8_t  p_3, uint32_t  p_4, int32_t  p_5, int8_t  p_6, union U0  p_7);
static int32_t  func_9(int8_t  p_10, uint8_t  p_11, const uint8_t  p_12, int16_t  p_13, int32_t  p_14);
static int8_t  func_24(int16_t * p_25);
static int16_t * func_26(int16_t * p_27, const int16_t * p_28, uint32_t  p_29, int32_t  p_30, int32_t  p_31);
static int16_t * func_32(int8_t  p_33, int16_t * p_34, uint32_t  p_35, uint32_t  p_36, uint16_t  p_37);
static uint32_t  func_38(const int16_t * p_39, int16_t  p_40, union U0  p_41, uint8_t  p_42);
static const uint32_t  func_60(int32_t * p_61);
static int32_t  func_78(uint16_t  p_79, uint16_t  p_80, int32_t * p_81, int32_t  p_82, uint8_t  p_83);
static int16_t  func_84(uint16_t  p_85, int16_t * p_86, union U0  p_87, int32_t  p_88, int32_t * p_89);
static int16_t * func_90(int32_t  p_91, uint16_t  p_92, uint16_t  p_93, int16_t  p_94, union U0 ** p_95);
static int8_t  func_102(int32_t  p_103, int32_t * const  p_104, union U0 ** p_105);
static uint8_t  func_110(union U0  p_111, int32_t  p_112, union U0 ** p_113);
static union U0  func_114(union U0 * p_115, int16_t * p_116, union U0  p_117);
static union U0 * func_118(uint16_t  p_119, int16_t * p_120, union U0 * p_121, int32_t * p_122);


/* --- FUNCTIONS --- */
/* ------------------------------------------ */
/* 
 */
static uint32_t  func_1(void)
{ /* block id: 0 */
    int16_t l_241 = 0;
    union U0 l_43 = {0};
    func_2(0, 0, 0, 0, l_43);
    func_24(&l_241);
    return 0;
}


/* ------------------------------------------ */
/* 
 */
static int32_t  func_2(int8_t  p_3, uint32_t  p_4, int32_t  p_5, int8_t  p_6, union U0  p_7)
{ /* block id: 2376 */
    int32_t *l_5192 = NULL;
    int32_t *l_5193 = &g_4082;
    int32_t *l_5194[1];
    uint32_t l_5195 = 0UL;
    uint8_t l_5230[5][3] = {{0xE1L,0xE1L,0xE1L},{0UL,0UL,0UL},{0xE1L,0xE1L,0xE1L},{0UL,0UL,0UL},{0xE1L,0xE1L,0xE1L}};
    const int16_t *****l_5231 = NULL;
    int16_t *****l_5233[10] = {&g_4146,&g_4146,&g_4146,&g_4146,&g_4146,&g_4146,&g_4146,&g_4146,&g_4146,&g_4146};
    int32_t l_5276 = (-1L);
    int16_t l_5328 = 0x7665L;
    uint32_t **** const *l_5338 = &g_3309[3][3];
    uint32_t **** const **l_5337 = &l_5338;
    uint32_t ***** const *l_5339 = &g_3308;
    int16_t l_5347 = 0x7B3BL;
    uint16_t ***l_5353 = &g_468;
    uint8_t l_5354 = 255UL;
    uint32_t l_5355 = 18446744073709551609UL;
    int i, j;
    for (i = 0; i < 1; i++)
        l_5194[i] = &g_4019;
    for (p_6 = 0; (p_6 <= 4); p_6 += 1)
    { /* block id: 2394 */
        uint32_t l_5222 = 0x3EC0A043L;
        int32_t l_5234 = (-1L);
        int32_t l_5239[9][7] = {{(-1L),0xA71C30CAL,(-3L),0L,1L,0L,9L},{4L,0xFAAF46B4L,0xFB4738A5L,(-5L),0xD2BF5D88L,(-5L),0xFB4738A5L},{0xD2BF5D88L,0xD2BF5D88L,0x68F6CA4CL,0x7B0C8C1DL,0L,(-5L),2L},{0x4CB65F9BL,0x68F6CA4CL,2L,(-8L),4L,0L,0xA71C30CAL},{(-5L),0x06E14AEBL,0L,2L,0L,0x06E14AEBL,(-5L)},{1L,(-5L),(-1L),2L,0xD2BF5D88L,0xA71C30CAL,(-8L)},{9L,(-3L),0xFAAF46B4L,(-8L),1L,4L,4L},{0xFAAF46B4L,0x7B0C8C1DL,0x68F6CA4CL,(-8L),0x7B0C8C1DL,2L,1L},{1L,(-8L),0xFAAF46B4L,(-3L),9L,(-5L),0x06E14AEBL}};
        int16_t ******l_5278 = &l_5233[7];
        int8_t l_5329 = 0x4BL;
        int i, j;
        for (g_55 = 0; (g_55 <= 4); g_55 += 1)
        { /* block id: 2445 */
            const int32_t l_5318 = 0x8F71BA77L;
            int32_t *** const *l_5321 = NULL;
            int32_t *** const **l_5320[3][6] = {{&l_5321,NULL,&l_5321,NULL,&l_5321,NULL},{&l_5321,NULL,&l_5321,NULL,&l_5321,NULL},{&l_5321,NULL,&l_5321,NULL,&l_5321,NULL}};
            int32_t *** const ***l_5319 = &l_5320[0][0];
            int32_t **l_5330 = &l_5192;
            uint32_t ****l_5342[3];
            uint32_t ***** const l_5341 = &l_5342[0];
            uint32_t ***** const *l_5340 = &l_5341;
            int i, j;
            for (i = 0; i < 3; i++)
                l_5342[i] = &g_3310[0][2][2];
            for (l_5195 = 0; l_5195 < 5; l_5195 += 1)
            {
                for (g_170.f2 = 0; g_170.f2 < 3; g_170.f2 += 1) // XXX
                {
                }
            }
            (*l_5193) = (safe_mul_func_uint16_t_u_u((p_7.f0 = (safe_add_func_uint16_t_u_u((safe_sub_func_int16_t_s_s(((l_5337 != (l_5340 = l_5339)) < (((*g_469) &= (((safe_sub_func_uint16_t_u_u(p_7.f3, (safe_rshift_func_int16_t_s_u((l_5347 || (((((p_3 ^ ((~(safe_rshift_func_int16_t_s_u((safe_rshift_func_uint8_t_u_u(((((254UL ^ (0xEFA76C6BL || (((((**l_5330) = ((1L ^ (((***g_3883) == l_5353) <= 0x58L)) != l_5354)) >= 0x8CEC4FC1L) , 0xE434L) <= 1UL))) | p_7.f3) , p_7.f0) > (*g_299)), p_7.f1)), l_5355))) > p_3)) < (*g_3128)) == l_5329) == 4294967295UL) != p_7.f0)), 13)))) , 0xD199L) && 65528UL)) , 0x1DA687B4L)), 65533UL)), 0L))), p_4)); // XXX
        }
    }
    return p_5;
}


/* ------------------------------------------ */
/* 
 */
static int32_t  func_9(int8_t  p_10, uint8_t  p_11, const uint8_t  p_12, int16_t  p_13, int32_t  p_14)
{ /* block id: 1909 */
    const uint8_t l_4374 = 5UL;
    int16_t **l_4391[5][7][7] = {{{NULL,&g_169,&g_169,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,NULL,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,&g_169,NULL,&g_169,&g_169},{&g_169,NULL,&g_169,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,&g_169,&g_169,NULL,&g_169},{&g_169,&g_169,&g_169,&g_169,&g_169,NULL,&g_169}},{{&g_169,&g_169,&g_169,NULL,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,NULL},{NULL,&g_169,NULL,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,&g_169,NULL,&g_169,&g_169},{NULL,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,NULL,&g_169,&g_169,&g_169}},{{NULL,NULL,&g_169,&g_169,NULL,&g_169,NULL},{&g_169,NULL,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,NULL,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,NULL,&g_169,&g_169,NULL},{NULL,&g_169,&g_169,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,NULL,NULL,NULL,&g_169,&g_169}},{{&g_169,&g_169,NULL,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,NULL,&g_169,&g_169},{NULL,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{&g_169,&g_169,NULL,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{NULL,NULL,NULL,&g_169,&g_169,&g_169,&g_169}},{{NULL,NULL,&g_169,&g_169,NULL,&g_169,&g_169},{&g_169,&g_169,NULL,NULL,&g_169,&g_169,&g_169},{&g_169,&g_169,&g_169,NULL,&g_169,&g_169,NULL},{&g_169,&g_169,NULL,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,NULL},{&g_169,&g_169,&g_169,&g_169,&g_169,&g_169,&g_169},{NULL,NULL,&g_169,&g_169,&g_169,&g_169,&g_169}}};
    const uint32_t ****l_4414 = &g_2303;
    uint8_t l_4415[6][4][5] = {{{0xCBL,0x65L,0x12L,0x12L,0x65L},{0UL,1UL,0xE7L,1UL,0UL},{0x65L,0x12L,0x12L,0x65L,0xCBL},{0xC9L,1UL,0xC9L,0x6AL,0xC9L}},{{0x65L,0x65L,0x19L,0x12L,0xCBL},{0UL,0x6AL,0xE7L,0x6AL,0UL},{0xCBL,0x12L,0x19L,0x65L,0x65L},{0xC9L,0x6AL,0xC9L,1UL,0xC9L}},{{0xCBL,0x65L,0x12L,0x12L,0x65L},{0UL,1UL,0xE7L,1UL,0UL},{0x65L,0x12L,0x12L,0x65L,0xCBL},{0xC9L,1UL,0xC9L,0x6AL,0xC9L}},{{0x65L,0x65L,0x19L,0x12L,0xCBL},{0UL,0x6AL,0xE7L,0x6AL,0UL},{0xCBL,0x12L,0x19L,0x65L,0x65L},{0xC9L,0x6AL,0xC9L,1UL,0xC9L}},{{0xCBL,0x65L,0x12L,0x12L,0x65L},{0UL,1UL,0xE7L,1UL,0UL},{0x65L,0x12L,0x12L,0x65L,0xCBL},{0xC9L,1UL,0xC9L,0x6AL,0xC9L}},{{0x65L,0x65L,0x19L,0x12L,0xCBL},{0UL,0x6AL,0xE7L,0x6AL,0UL},{0xCBL,0x12L,0x19L,0x65L,0x65L},{0xC9L,0x6AL,0xC9L,1UL,0xC9L}}};
    int32_t l_4416 = 0x956AE6E8L;
    union U0 l_4428 = {0x943FL};
    uint32_t **l_4497 = NULL;
    uint32_t * const *l_4550 = &g_815;
    uint32_t * const * const *l_4549 = &l_4550;
    uint32_t * const * const **l_4548[10][9] = {{NULL,&l_4549,&l_4549,NULL,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549},{&l_4549,&l_4549,&l_4549,NULL,NULL,NULL,NULL,&l_4549,&l_4549},{&l_4549,&l_4549,&l_4549,NULL,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549},{&l_4549,NULL,&l_4549,&l_4549,&l_4549,NULL,&l_4549,&l_4549,&l_4549},{NULL,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549},{NULL,&l_4549,&l_4549,NULL,&l_4549,NULL,NULL,&l_4549,NULL},{&l_4549,&l_4549,&l_4549,&l_4549,NULL,NULL,&l_4549,&l_4549,&l_4549},{NULL,&l_4549,&l_4549,&l_4549,&l_4549,&l_4549,NULL,&l_4549,&l_4549},{&l_4549,NULL,&l_4549,NULL,&l_4549,NULL,&l_4549,&l_4549,&l_4549},{NULL,&l_4549,NULL,NULL,&l_4549,NULL,NULL,NULL,&l_4549}};
    int32_t l_4556 = 0L;
    int32_t l_4576 = 0xBA78BDFDL;
    int32_t ****l_4604 = &g_2613;
    const int32_t *l_4608 = &g_4609;
    const int32_t **l_4607 = &l_4608;
    uint16_t l_4620 = 0x0A9FL;
    int32_t l_4636 = 0x4722298FL;
    int32_t l_4637 = (-1L);
    int32_t l_4638 = 0L;
    int32_t l_4639[5][3] = {{0x77CCF2E2L,0x089D15FBL,0x089D15FBL},{1L,0x6970B7C1L,0x6970B7C1L},{0x77CCF2E2L,0x089D15FBL,0x089D15FBL},{1L,0x6970B7C1L,0x6970B7C1L},{0x089D15FBL,0x4EB6107DL,0x4EB6107DL}};
    uint8_t *** const l_4668 = &g_2271;
    uint8_t *** const *l_4667 = &l_4668;
    uint8_t *** const **l_4666 = &l_4667;
    union U0 ***l_4674 = &g_177;
    int32_t l_4686 = 0x777FC3FEL;
    uint16_t l_4687 = 0x9A7BL;
    int32_t *l_4750 = &g_4086;
    uint16_t l_4768 = 0x0311L;
    int16_t l_4777 = 5L;
    int32_t l_4780 = 0xCE59AEBFL;
    int16_t ****l_4825[10][8] = {{&g_4147,&g_4147,NULL,NULL,NULL,&g_4147,&g_4147,&g_4147},{&g_4147,NULL,&g_4147,NULL,&g_4147,NULL,&g_4147,NULL},{NULL,NULL,NULL,&g_4147,&g_4147,&g_4147,NULL,NULL},{&g_4147,&g_4147,NULL,NULL,NULL,&g_4147,&g_4147,&g_4147},{&g_4147,NULL,&g_4147,NULL,&g_4147,NULL,&g_4147,NULL},{NULL,NULL,NULL,&g_4147,&g_4147,&g_4147,NULL,NULL},{&g_4147,&g_4147,NULL,NULL,NULL,&g_4147,&g_4147,&g_4147},{&g_4147,NULL,&g_4147,NULL,&g_4147,NULL,&g_4147,NULL},{NULL,NULL,NULL,&g_4147,&g_4147,&g_4147,NULL,NULL},{&g_4147,&g_4147,NULL,NULL,NULL,&g_4147,&g_4147,&g_4147}};
    int32_t l_4923 = (-1L);
    uint16_t l_5094 = 65535UL;
    uint8_t l_5146 = 0xE3L;
    uint32_t l_5154 = 0x0A87B734L;
    union U0 l_5175 = {1UL};
    int i, j, k;
    for (g_4192.f2 = (-3); (g_4192.f2 > 8); g_4192.f2++)
    { /* block id: 1912 */
        uint16_t l_4398[5][2] = {{0x8E3CL,0x8E3CL},{0x1F43L,0x8E3CL},{0x8E3CL,0x1F43L},{0x8E3CL,0x8E3CL},{0x1F43L,0x8E3CL}};
        int32_t *l_4402[8][1][4] = {{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}},{{&g_3625,&g_1972,&g_3625,&g_1972}}};
        int32_t l_4407 = 6L;
        const union U0 l_4412 = {0UL};
        uint32_t ****l_4413 = &g_3310[0][3][2];
        uint32_t ******l_4429 = &g_3308;
        int32_t l_4452 = (-5L);
        union U0 l_4475 = {0x6A3EL};
        int16_t l_4492[2];
        uint32_t ***l_4496[9][6] = {{&g_253,&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,NULL,NULL,NULL,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,NULL,&g_253,&g_253,NULL,&g_253},{&g_253,&g_253,&g_253,NULL,NULL,&g_253},{&g_253,NULL,&g_253,NULL,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,&g_253,&g_253,&g_253},{&g_253,&g_253,&g_253,NULL,&g_253,&g_253}};
        int32_t l_4523 = (-1L);
        int32_t l_4575[9] = {1L,0xA18F5164L,1L,0xA18F5164L,1L,0xA18F5164L,1L,0xA18F5164L,1L};
        int32_t *****l_4603 = &g_2612;
        int i, j, k;
        for (i = 0; i < 2; i++)
            l_4492[i] = 1L;
        if (l_4374)
            break;
        for (g_4084 = 0; (g_4084 <= 0); g_4084 += 1)
        { /* block id: 1916 */
            int32_t **l_4375 = &g_2083[2];
            int32_t *l_4401[7] = {&g_902,&g_902,&g_902,&g_673,&g_673,&g_902,&g_673};
            union U0 *l_4426 = NULL;
            int32_t l_4437 = 1L;
            int32_t ***l_4450 = NULL;
            uint32_t l_4474 = 0UL;
            int32_t l_4559 = 0L;
            int32_t l_4560 = 7L;
            int32_t l_4561 = 0xCB4C7095L;
            int32_t l_4573 = 0xF354A0EDL;
            int32_t l_4574[7][5] = {{8L,0xD082D62AL,1L,0xD5F5ABFDL,0x40AAECD1L},{2L,0x4EAD314AL,0xD5F5ABFDL,(-1L),0xD5F5ABFDL},{0xD5F5ABFDL,0xD5F5ABFDL,0x56E35B7DL,1L,(-1L)},{0xD5F5ABFDL,(-1L),(-1L),0L,0L},{2L,(-3L),0x40AAECD1L,0x03880C6CL,0xAB54A380L},{8L,(-1L),(-1L),8L,0x557971A4L},{0xD082D62AL,0xD5F5ABFDL,(-1L),(-1L),0L}};
            uint32_t l_4578 = 0xCEF3F5F5L;
            int i, j;
            (*l_4375) = &p_14;
            if ((safe_sub_func_uint32_t_u_u((safe_mul_func_uint16_t_u_u((l_4416 = (((((safe_sub_func_int32_t_s_s(((safe_rshift_func_int16_t_s_u((safe_lshift_func_uint16_t_u_s(0x92B4L, (safe_div_func_int16_t_s_s(((safe_mul_func_int8_t_s_s((safe_unary_minus_func_uint32_t_u(((*g_4147) == l_4391[2][5][6]))), (safe_sub_func_uint8_t_u_u((safe_mul_func_int8_t_s_s((safe_lshift_func_uint8_t_u_s((l_4398[1][1] , (safe_div_func_uint32_t_u_u(((((l_4401[2] != l_4402[5][0][3]) , l_4398[1][1]) || ((safe_rshift_func_uint16_t_u_s(((*TEMP2)--), 2)) || ((((safe_sub_func_uint8_t_u_u(((l_4412 , l_4413) != l_4414), l_4374)) ^ 0L) , l_4374) != l_4412.f0))) || l_4412.f0), p_10))), 0)), p_13)), p_13)))) <= p_13), p_14)))), 13)) , 0x5C8DC3EDL), p_11)) || l_4415[2][1][0]) < l_4398[3][0]) == p_14) >= p_10)), 0x75E7L)), p_13)))
            { /* block id: 1920 */
                for (p_14 = 0; (p_14 <= 0); p_14 += 1)
                { /* block id: 1923 */
                    int i, j, k;
                    if (g_18[p_14][p_14][(g_4084 + 1)])
                        break;
                }
            }
            else
            { /* block id: 1926 */
                return l_4412.f0;
            }
        }
        l_4416 = (((((~((*g_299) < ((**g_2271) = (((*l_4603) = &g_2613) != l_4604)))) , (safe_sub_func_int8_t_s_s(((***l_4414) == NULL), (0x6E489C04L | 0UL)))) > p_12) > p_12) < l_4374);
        if (l_4415[2][1][0])
            break;
    }
    l_4556 ^= ((((((l_4374 >= p_13) <= (((l_4428 , (((*l_4607) = (***l_4604)) == (***l_4604))) != (((((safe_rshift_func_uint16_t_u_s((p_12 || (((safe_mul_func_int8_t_s_s((safe_div_func_int32_t_s_s(((safe_sub_func_uint32_t_u_u(0UL, ((((safe_mul_func_uint8_t_u_u(p_10, 0x50L)) < 0L) >= l_4415[2][1][0]) < p_11))) >= p_12), p_13)), 0xCCL)) > p_11) || p_13)), l_4620)) , 9UL) > l_4415[2][1][0]) || l_4415[1][1][2]) <= p_14)) ^ 0x5B8AL)) == 0x160FL) == 1UL) & (*TEMP2)) >= l_4428.f1);
    return p_12;
}


/* ------------------------------------------ */
/* 
 */
static int8_t  func_24(int16_t * p_25)
{ /* block id: 1291 */
    uint16_t *****l_3299 = &g_1512[0];
    uint16_t ******l_3298 = &l_3299;
    l_3298 == 0; // XXX interesting line XXX
    return (**g_1239);
}


/* ------------------------------------------ */
/* 
 * reads :
 * writes:
 */
static int16_t * func_26(int16_t * p_27, const int16_t * p_28, uint32_t  p_29, int32_t  p_30, int32_t  p_31)
{ /* block id: 1288 */
    int16_t *l_3038 = &g_241;
    p_30 = 0x0852279DL;
    return l_3038;
}


/* ------------------------------------------ */
/* 
 */
static int16_t * func_32(int8_t  p_33, int16_t * p_34, uint32_t  p_35, uint32_t  p_36, uint16_t  p_37)
{ /* block id: 4 */
    int32_t *l_46 = &g_47;
    int32_t *l_48 = &g_47;
    int32_t l_49 = 0xCBF77624L;
    int32_t *l_50 = &l_49;
    int32_t l_51[4][9] = {{0x2FF82244L,0x06DE21E5L,0L,(-10L),0xFA08552AL,0xD5B6062CL,0x695EF2B5L,0x695EF2B5L,0xD5B6062CL},{(-10L),1L,0x5036FFE6L,1L,(-10L),0x06DE21E5L,(-1L),0L,0L},{(-1L),0x06DE21E5L,(-10L),1L,0x5036FFE6L,1L,(-10L),0x06DE21E5L,(-1L)},{0x695EF2B5L,0xD5B6062CL,0xFA08552AL,(-10L),0L,0x06DE21E5L,0x2FF82244L,0x06DE21E5L,0L}};
    int32_t *l_52 = &l_49;
    int32_t *l_53 = &l_49;
    int32_t *l_54[2];
    int32_t *l_2986 = NULL;
    uint32_t l_2989 = 1UL;
    union U0 *l_2998 = &TEMP;
    uint32_t l_3008 = 0xB141020EL;
    uint32_t ***l_3014 = &g_253;
    uint32_t ****l_3013 = &l_3014;
    int i, j;
    for (i = 0; i < 2; i++)
        l_54[i] = &l_51[1][4];
lbl_2993:
    g_55--;
    l_2989 |= ((safe_mod_func_uint32_t_u_u(func_60(&g_47), (((+(((0x3EB4967FL & ((*l_52) = (-6L))) <= (safe_rshift_func_int8_t_s_u(p_36, 7))) && (safe_mul_func_uint16_t_u_u(((*l_53) & (safe_add_func_uint8_t_u_u((((NULL != l_2986) || ((safe_rshift_func_int16_t_s_u(1L, 11)) , p_36)) & p_35), p_33))), 0xD10EL)))) > 0xA3L) && (*l_50)))) || 4294967294UL);
    for (g_1972 = 0; (g_1972 > (-26)); g_1972--)
    { /* block id: 1271 */
        int32_t **l_2992 = &l_54[0];
        union U0 *l_2999 = &g_2540;
        int8_t l_3009 = 0xA2L;
        int32_t l_3010 = 1L;
        (*l_2992) = NULL;
        if (g_156)
            goto lbl_2993;
        if (((*l_46) = (l_3010 ^= ((*l_53) ^= (safe_div_func_uint32_t_u_u(((safe_sub_func_uint8_t_u_u((p_33 != ((*l_46) <= ((l_2998 != ((*g_1419) = l_2999)) || (safe_add_func_uint8_t_u_u((p_36 | (-1L)), ((*g_299) = ((**g_2271) | p_37))))))), (safe_add_func_uint8_t_u_u((safe_rshift_func_uint8_t_u_u((safe_mul_func_int8_t_s_s(((p_36 >= (*l_46)) & (*p_34)), p_36)), 7)), l_3008)))) && l_3009), p_35))))))
        { /* block id: 1279 */
            uint32_t *****l_3015 = &l_3013;
            int32_t l_3029 = 0x58AE2442L;
            int16_t *l_3036 = &g_1731;
            (*l_50) = (safe_mul_func_uint8_t_u_u((((((((*l_3015) = l_3013) == NULL) | ((((safe_mul_func_uint8_t_u_u(((!(safe_rshift_func_uint8_t_u_s((safe_sub_func_int8_t_s_s((((safe_sub_func_uint16_t_u_u(((((safe_sub_func_int32_t_s_s((safe_add_func_uint16_t_u_u(l_3029, ((safe_add_func_uint32_t_u_u(p_37, 0x424B6308L)) | (!((!p_37) > (-2L)))))), (safe_mod_func_uint16_t_u_u((***g_1513), ((0x29L < p_37) , 0x4C62L))))) && (**g_1239)) <= 0xCAL) | 4294967289UL), 0x2B5FL)) < 0x9B7B6D05L) || (-5L)), p_35)), (**g_1239)))) != (*l_50)), 9L)) | (-2L)) < p_35) >= (*l_46))) && (*l_53)) , p_33) && 0x85779730L), (-3L)));
            return l_3036;
        }
        else
        { /* block id: 1283 */
            return p_34;
        }
    }
    return &g_18[0][0][0];
}


/* ------------------------------------------ */
/* 
 * reads :
 * writes:
 */
static uint32_t  func_38(const int16_t * p_39, int16_t  p_40, union U0  p_41, uint8_t  p_42)
{ /* block id: 2 */
    return p_41.f1;
}


/* ------------------------------------------ */
/* 
 */
static const uint32_t  func_60(int32_t * p_61)
{ /* block id: 6 */
    int16_t l_66 = 1L;
    int32_t l_2797 = 7L;
    uint8_t l_2798 = 0UL;
    uint32_t **l_2861 = &g_1914[3][0];
    int32_t l_2864 = 0x9325D2A5L;
    union U0 l_2871 = {65533UL};
    int16_t **l_2878[6] = {&g_169,&g_169,&g_169,&g_169,&g_169,&g_169};
    int32_t *** const * const l_2931 = &g_2613;
    uint16_t *l_2948 = &g_124;
    int8_t l_2949 = 4L;
    int32_t l_2950 = 0x6CCCDE69L;
    int32_t l_2962 = (-6L);
    int32_t l_2964 = 0x223E11DBL;
    int32_t l_2965 = 0xE6316F0AL;
    int i;
    for (g_55 = 0; (g_55 < 20); g_55 = safe_add_func_int16_t_s_s(g_55, 8))
    { /* block id: 9 */
        int32_t *l_64 = &g_47;
        int32_t *l_65[8][2][7] = {{{NULL,&g_47,&g_47,&g_47,&g_47,&g_47,NULL},{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47}},{{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47},{NULL,&g_47,&g_47,&g_47,&g_47,&g_47,NULL}},{{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47},{NULL,&g_47,NULL,&g_47,&g_47,&g_47,NULL}},{{&g_47,NULL,&g_47,NULL,&g_47,NULL,&g_47},{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47}},{{&g_47,&g_47,&g_47,NULL,NULL,&g_47,&g_47},{&g_47,&g_47,&g_47,&g_47,NULL,&g_47,&g_47}},{{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47},{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47}},{{&g_47,&g_47,&g_47,&g_47,&g_47,NULL,&g_47},{&g_47,&g_47,NULL,&g_47,&g_47,&g_47,&g_47}},{{&g_47,&g_47,&g_47,&g_47,&g_47,&g_47,&g_47},{NULL,&g_47,&g_47,&g_47,&g_47,NULL,&g_47}}};
        int32_t l_98[4][3] = {{0xD53B18A5L,0L,0xD53B18A5L},{0xD53B18A5L,0L,0xD53B18A5L},{0xD53B18A5L,0L,0xD53B18A5L},{0xD53B18A5L,0L,0xD53B18A5L}};
        int32_t l_2885 = 1L;
        int16_t *l_2899 = NULL;
        uint32_t ****l_2901[1];
        uint32_t *****l_2900 = &l_2901[0];
        uint8_t l_2911 = 0xF1L;
        int i, j, k;
        for (i = 0; i < 1; i++)
            l_2901[i] = NULL;
        --g_67;
        for (g_47 = 0; (g_47 != 16); ++g_47)
        { /* block id: 13 */
            uint32_t l_74 = 1UL;
            int32_t l_879 = 0x00A41456L;
            union U0 l_880 = {7UL};
            uint16_t l_2841 = 65535UL;
            int32_t *l_2879 = &g_673;
            uint32_t *****l_2902 = &l_2901[0];
            int32_t l_2903 = 0x91CD86B3L;
            for (l_66 = 0; (l_66 > (-25)); l_66 = safe_sub_func_int16_t_s_s(l_66, 3))
            { /* block id: 16 */
                union U0 *l_76[2][4][10] = {{{&g_77,&g_77,&g_77,NULL,NULL,NULL,&g_77,&g_77,&g_77,&g_77},{NULL,&g_77,&g_77,&g_77,NULL,&g_77,&g_77,&g_77,&g_77,&g_77},{NULL,&g_77,&g_77,&g_77,&g_77,&g_77,NULL,&g_77,&g_77,&g_77},{&g_77,&g_77,&g_77,NULL,NULL,&g_77,&g_77,&g_77,&g_77,&g_77}},{{&g_77,&g_77,&g_77,&g_77,&g_77,&g_77,NULL,&g_77,&g_77,&g_77},{&g_77,&g_77,&g_77,&g_77,&g_77,&g_77,&g_77,&g_77,&g_77,&g_77},{&g_77,&g_77,&g_77,NULL,&g_77,&g_77,&g_77,&g_77,&g_77,&g_77},{NULL,&g_77,&g_77,&g_77,NULL,&g_77,NULL,&g_77,&g_77,&g_77}}};
                union U0 **l_75 = &l_76[0][2][5];
                int32_t *l_96 = &g_97;
                int32_t l_99 = 0x12ABB1EFL;
                uint16_t *l_123 = &g_124;
                int16_t **l_886 = &g_169;
                int32_t l_2822[7] = {0x4304A6F5L,(-1L),(-1L),0x4304A6F5L,(-1L),(-1L),0x4304A6F5L};
                const int32_t *l_2840 = &g_2450;
                const int32_t **l_2839[1];
                const int32_t ***l_2838 = &l_2839[0];
                uint8_t l_2842 = 0UL;
                int16_t ***l_2848[7] = {&l_886,&l_886,&l_886,&l_886,&l_886,&l_886,&l_886};
                int16_t ****l_2847 = &l_2848[0];
                uint8_t l_2862 = 0x49L;
                uint16_t l_2870 = 0x3062L;
                int i, j, k;
                for (i = 0; i < 1; i++)
                    l_2839[i] = &l_2840;
                l_74 |= g_55;
                (*l_75) = NULL;
            }
            l_2864 ^= (l_2871 , (safe_sub_func_uint8_t_u_u(((((safe_rshift_func_uint16_t_u_s((safe_add_func_int32_t_s_s((*l_64), ((l_2878[2] == ((((*l_2879) &= (*g_125)) , (l_879 && (safe_div_func_uint8_t_u_u((l_2798 <= (safe_mul_func_int16_t_s_s((((safe_unary_minus_func_int16_t_s((l_2885 = ((*p_61) || (*p_61))))) >= ((l_879 | l_74) ^ l_2798)) == l_880.f0), l_880.f1))), 0xE0L)))) , (int16_t**) NULL)) | 0x785CL))), 14)) && 0x2745L) , 0x35L) , l_2841), 1L)));
            l_2903 = ((safe_rshift_func_uint8_t_u_u((safe_rshift_func_int16_t_s_u((safe_rshift_func_int8_t_s_s((safe_add_func_int16_t_s_s((safe_sub_func_int16_t_s_s((safe_unary_minus_func_int32_t_s(((l_879 = (-9L)) & (*p_61)))), (((l_880 , ((safe_div_func_uint8_t_u_u((NULL != p_61), 1UL)) < ((l_2871 , l_2900) == l_2902))) && l_74) > l_2871.f3))), 0xB220L)), 3)), (*TEMP2))), 2)) | 0x240F34BEL);
        }
        for (g_165 = 7; (g_165 <= (-2)); --g_165)
        { /* block id: 1229 */
            int32_t **l_2906 = &l_65[5][1][5];
            int32_t l_2907 = 0xC3FBF60AL;
            int32_t l_2908 = 0x32F1FA7CL;
            int32_t l_2909 = 0x4A7B263EL;
            int32_t l_2910 = (-1L);
            union U0 l_2918[4][9] = {{{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL}},{{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L}},{{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL},{0xA6DAL}},{{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L},{0xC893L}}};
            int16_t **l_2919 = &l_2899;
            int i, j;
            (*l_2906) = l_65[0][1][2];
            l_2911++;
            l_2907 = ((safe_sub_func_int16_t_s_s((safe_mod_func_int16_t_s_s((l_2918[2][8] , (l_2919 == NULL)), ((*p_61) , ((+((**g_2271) = ((**g_1555) , (safe_add_func_int16_t_s_s((safe_sub_func_int32_t_s_s(((*l_64) = (safe_div_func_uint8_t_u_u((safe_lshift_func_int8_t_s_u((*g_299), (l_2871.f1 > 0xC857L))), (safe_lshift_func_uint16_t_u_u((NULL == l_2931), (**g_468)))))), 0x57CB1159L)), 0x9287L))))) || l_2871.f1)))), l_2871.f1)) < (**g_1239));
        }
    }
    (*p_61) |= (NULL == (*g_1239));
    for (g_156 = 0; (g_156 == 13); g_156 = safe_add_func_int8_t_s_s(g_156, 1))
    { /* block id: 1240 */
        uint8_t l_2934[3];
        uint32_t *l_2935 = &g_336;
        int32_t l_2936 = 1L;
        int8_t *l_2946[2];
        int32_t l_2947 = 0x659CEBB2L;
        int32_t l_2951 = (-3L);
        uint32_t *l_2952 = &g_1498;
        uint32_t * const * const ***l_2953 = &g_1350;
        uint32_t * const * const ****l_2954 = &l_2953;
        int32_t l_2966 = 0xF9136AE2L;
        int32_t l_2967 = (-1L);
        int32_t l_2968[4][5] = {{0x59F2CAE1L,0x59F2CAE1L,9L,0x59F2CAE1L,0x59F2CAE1L},{0x73053644L,0x59F2CAE1L,0x73053644L,0x73053644L,0x59F2CAE1L},{0x59F2CAE1L,0x73053644L,0x73053644L,0x59F2CAE1L,0x73053644L},{0x59F2CAE1L,0x59F2CAE1L,9L,0x59F2CAE1L,0x59F2CAE1L}};
        uint8_t l_2969 = 255UL;
        int i, j;
        for (i = 0; i < 3; i++)
            l_2934[i] = 255UL;
        for (i = 0; i < 2; i++)
            l_2946[i] = &g_2172[6];
        if (((((((*l_2935) |= l_2934[1]) <= (l_2936 ^ l_2871.f3)) | (safe_div_func_uint32_t_u_u((safe_lshift_func_uint8_t_u_s((((0x5EL < ((!(((*l_2954) = ((((*l_2952) |= (safe_mod_func_int32_t_s_s((safe_rshift_func_int8_t_s_s((*g_299), (l_2797 = (l_2947 = 0x99L)))), (((l_2951 |= (((l_2950 ^= ((g_335 = (l_2798 < (l_2936 || (((l_2864 = (NULL != l_2948)) > (**g_2271)) < l_2949)))) <= 0L)) && l_2864) ^ l_66)) && l_2951) , l_2934[1])))) >= (*p_61)) , l_2953)) != &g_1350)) && (**g_1239))) , 0xAB4CL) && l_2949), 4)), l_2934[1]))) && l_2871.f3) < l_2871.f1))
        { /* block id: 1250 */
            int32_t *l_2955 = &g_47;
            int32_t *l_2956 = &g_334;
            int32_t *l_2957 = NULL;
            int32_t *l_2958 = &g_47;
            int32_t *l_2959 = &l_2797;
            int32_t *l_2960[5];
            int32_t l_2961 = 0x6D13433AL;
            int32_t l_2963 = 0L;
            int i;
            for (i = 0; i < 5; i++)
                l_2960[i] = &l_2936;
            ++l_2969;
        }
        else
        { /* block id: 1252 */
            union U0 *l_2974 = &g_2540;
            int32_t *l_2977 = &g_334;
            for (g_77.f2 = (-26); (g_77.f2 >= 58); g_77.f2 = safe_add_func_int16_t_s_s(g_77.f2, 2))
            { /* block id: 1255 */
                (**g_597) = l_2974;
            }
            for (g_902 = 0; (g_902 >= (-8)); g_902 = safe_sub_func_uint32_t_u_u(g_902, 8))
            { /* block id: 1260 */
                int32_t **l_2978 = &l_2977;
                (*l_2978) = l_2977;
                return l_2798;
            }
        }
    }
    return l_2871.f1;
}


/* ------------------------------------------ */
/* 
 */
static int32_t  func_78(uint16_t  p_79, uint16_t  p_80, int32_t * p_81, int32_t  p_82, uint8_t  p_83)
{ /* block id: 940 */
    uint32_t l_2237 = 4294967295UL;
    const uint16_t l_2238 = 0xA511L;
    uint16_t ****l_2241 = &g_1513;
    int32_t *l_2242 = &g_156;
    int8_t ***l_2301 = &g_1239;
    int32_t l_2326[6];
    int32_t ***l_2364 = &g_1555;
    int16_t l_2448 = (-5L);
    int32_t *l_2453 = &g_156;
    uint8_t l_2533 = 0x28L;
    uint16_t l_2561 = 0x206EL;
    union U0 *l_2563 = &g_2540;
    int16_t **l_2586 = NULL;
    int16_t ***l_2585[8][4][8] = {{{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{NULL,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586},{&l_2586,NULL,&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586}},{{NULL,&l_2586,NULL,&l_2586,NULL,&l_2586,NULL,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586,NULL},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586}},{{&l_2586,&l_2586,NULL,&l_2586,&l_2586,NULL,NULL,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,NULL,NULL,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586}},{{&l_2586,&l_2586,&l_2586,NULL,&l_2586,NULL,&l_2586,NULL},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586}},{{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586}},{{&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586}},{{&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,NULL,NULL},{&l_2586,&l_2586,&l_2586,NULL,NULL,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586}},{{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,&l_2586},{&l_2586,&l_2586,&l_2586,&l_2586,&l_2586,NULL,&l_2586,&l_2586}}};
    int16_t ****l_2584 = &l_2585[4][2][5];
    int16_t *****l_2583 = &l_2584;
    const int8_t l_2589 = 0x2AL;
    uint32_t * const l_2600 = &g_183;
    union U0 *l_2626 = &g_77;
    const uint32_t l_2627 = 6UL;
    int32_t l_2652 = 0xDD38B32CL;
    int32_t **l_2789 = &g_928[2];
    uint32_t l_2790[7][5][2] = {{{1UL,0UL},{6UL,9UL},{0x02CBC7DDL,0UL},{0xC3329FD5L,0x02CBC7DDL},{18446744073709551610UL,0x4A7FC203L}},{{18446744073709551610UL,0x02CBC7DDL},{0xC3329FD5L,0UL},{0x02CBC7DDL,9UL},{6UL,0UL},{1UL,0x4A7FC203L}},{{0x4A7FC203L,0xAF003907L},{0x0AB3EE35L,18446744073709551612UL},{0x02CBC7DDL,0UL},{0xF775230DL,0UL},{18446744073709551615UL,0x4A7FC203L}},{{0x7E1A47D0L,0x1C66AD1BL},{18446744073709551614UL,0x6584C91BL},{0x02CBC7DDL,0x6584C91BL},{18446744073709551614UL,0x1C66AD1BL},{0x7E1A47D0L,0x4A7FC203L}},{{18446744073709551615UL,0UL},{0xF775230DL,0UL},{0x02CBC7DDL,18446744073709551612UL},{0x0AB3EE35L,0xAF003907L},{0x4A7FC203L,0x4A7FC203L}},{{1UL,0UL},{6UL,9UL},{0x02CBC7DDL,0UL},{0xC3329FD5L,0x02CBC7DDL},{18446744073709551610UL,0x4A7FC203L}},{{18446744073709551610UL,0x02CBC7DDL},{0xC3329FD5L,0UL},{0x02CBC7DDL,9UL},{6UL,0UL},{1UL,0x4A7FC203L}}};
    int i, j, k;
    for (i = 0; i < 6; i++)
        l_2326[i] = 0xA780FBD5L;
    if ((safe_lshift_func_int8_t_s_s((0xF3L < (*g_299)), ((safe_mod_func_int32_t_s_s((9L & ((*l_2242) = (((safe_lshift_func_int8_t_s_s((0xDEA62A31L <= (l_2237 , l_2238)), 1)) <= (p_83 = (safe_rshift_func_int8_t_s_u(((NULL != l_2241) != p_79), (**g_1875))))) , (*p_81)))), p_79)) , p_83))))
    { /* block id: 943 */
        const int32_t *l_2245 = &g_334;
        uint32_t l_2297 = 3UL;
        int8_t ***l_2315 = &g_1239;
        int32_t l_2329 = 1L;
        int32_t l_2346[7][4][2] = {{{0x167CD865L,0x2E84D98CL},{0x33246C05L,(-1L)},{0xBDD1A339L,(-1L)},{0x33246C05L,0x2E84D98CL}},{{0x167CD865L,0xBA9028F9L},{0x167CD865L,0x2E84D98CL},{0x33246C05L,(-1L)},{0xBDD1A339L,(-1L)}},{{0x33246C05L,0x2E84D98CL},{0x167CD865L,0xBA9028F9L},{0x167CD865L,0x2E84D98CL},{0x33246C05L,(-1L)}},{{0xBDD1A339L,(-1L)},{0x33246C05L,0x2E84D98CL},{0x167CD865L,0xBA9028F9L},{0x167CD865L,0x2E84D98CL}},{{0x33246C05L,(-1L)},{0xBDD1A339L,(-1L)},{0x33246C05L,0x2E84D98CL},{0x167CD865L,0xBA9028F9L}},{{0x167CD865L,0x2E84D98CL},{0x33246C05L,(-1L)},{0xBDD1A339L,(-1L)},{0x33246C05L,0x2E84D98CL}},{{0x167CD865L,0xBA9028F9L},{0x167CD865L,0x2E84D98CL},{0x33246C05L,(-1L)},{0xBDD1A339L,(-1L)}}};
        uint32_t l_2349[7] = {18446744073709551607UL,18446744073709551607UL,18446744073709551607UL,18446744073709551607UL,18446744073709551607UL,18446744073709551607UL,18446744073709551607UL};
        int i, j, k;
        for (g_846.f0 = 0; (g_846.f0 <= 1); g_846.f0++)
        { /* block id: 946 */
            const int32_t **l_2246 = &l_2245;
            int32_t l_2254 = (-7L);
            int8_t **l_2255 = &g_299;
            int8_t * const l_2258 = NULL;
            int8_t * const *l_2257 = &l_2258;
            int8_t * const **l_2256 = &l_2257;
            union U0 **l_2260 = &g_1420[5][0];
            const uint8_t **l_2268 = &g_1876[0];
            uint8_t *l_2270 = &g_166;
            uint8_t **l_2269[4][3][8] = {{{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,NULL,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270}},{{&l_2270,&l_2270,NULL,&l_2270,NULL,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,NULL,&l_2270,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,NULL}},{{&l_2270,&l_2270,NULL,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,NULL,&l_2270,NULL},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270}},{{&l_2270,NULL,&l_2270,NULL,&l_2270,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270},{&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270,&l_2270}}};
            int8_t l_2319 = (-5L);
            int32_t l_2345 = 0x6894B0E1L;
            int i, j, k;
            (*l_2246) = l_2245;
            p_82 = (safe_div_func_uint8_t_u_u((+(**l_2246)), (safe_lshift_func_int16_t_s_u((safe_lshift_func_int16_t_s_u(((l_2254 = ((****g_1350) , 0xFBL)) > ((*l_2242) >= (((**l_2246) > (l_2255 != ((*l_2256) = &g_299))) & ((*p_81) , (g_2259[1][1] != l_2260))))), 13)), (**l_2246)))));
            for (g_166 = 0; (g_166 <= 4); g_166 += 1)
            { /* block id: 953 */
                const uint8_t **l_2266 = &g_1876[0];
                const uint8_t ***l_2267[8];
                uint32_t *l_2278 = &g_336;
                const int16_t *****l_2282 = &g_2281;
                const union U0 l_2314[5] = {{0x5B30L},{0x5B30L},{0x5B30L},{0x5B30L},{0x5B30L}};
                int32_t l_2347 = 2L;
                int32_t l_2348 = 0L;
                int i;
                for (i = 0; i < 8; i++)
                    l_2267[i] = &g_1875;
                if ((*l_2245))
                    break;
                if (((safe_sub_func_int8_t_s_s(((p_83 ^= (safe_mul_func_uint16_t_u_u((+((l_2268 = l_2266) == (g_2271 = l_2269[1][0][5]))), (((safe_add_func_int16_t_s_s((*g_169), (*l_2245))) == 2UL) < 0x00L)))) ^ ((g_2275 != ((*l_2282) = (((((*l_2278)++) | ((*g_169) > p_82)) != p_79) , g_2281))) , 0xB8L)), (*g_2272))) >= 0xBF9E9FF4L))
                { /* block id: 960 */
                    int32_t *l_2283 = &g_156;
                    const uint32_t *****l_2304 = NULL;
                    const uint32_t *****l_2305 = NULL;
                    const uint32_t *****l_2306 = &g_2302;
                    const int8_t *l_2318[3];
                    const int8_t **l_2317 = &l_2318[1];
                    const int8_t ***l_2316[6][4][8] = {{{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317},{NULL,NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,NULL,&l_2317,NULL,&l_2317,&l_2317},{&l_2317,&l_2317,NULL,NULL,&l_2317,&l_2317,NULL,&l_2317}},{{NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,NULL,&l_2317,NULL,&l_2317,&l_2317,&l_2317,NULL},{NULL,&l_2317,NULL,&l_2317,&l_2317,&l_2317,&l_2317,NULL},{&l_2317,&l_2317,&l_2317,NULL,NULL,&l_2317,&l_2317,&l_2317}},{{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317},{NULL,NULL,NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{NULL,&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317,&l_2317}},{{&l_2317,&l_2317,NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,NULL},{NULL,&l_2317,&l_2317,NULL,&l_2317,NULL,NULL,&l_2317},{&l_2317,&l_2317,NULL,NULL,NULL,&l_2317,&l_2317,&l_2317}},{{&l_2317,NULL,&l_2317,&l_2317,NULL,NULL,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317}},{{NULL,&l_2317,NULL,&l_2317,&l_2317,&l_2317,NULL,&l_2317},{NULL,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317,&l_2317,&l_2317},{&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,&l_2317,NULL,&l_2317}}};
                    int32_t l_2320 = 8L;
                    int32_t l_2327 = 1L;
                    int32_t l_2328 = 0x4EAB4FD4L;
                    int32_t *l_2333 = &l_2254;
                    int32_t *l_2334 = &g_168;
                    int32_t *l_2335 = &g_168;
                    int32_t *l_2336 = &l_2320;
                    int32_t *l_2337 = &g_168;
                    int32_t *l_2338 = &l_2328;
                    int32_t *l_2339 = &l_2326[1];
                    int32_t *l_2340 = NULL;
                    int32_t *l_2341 = NULL;
                    int32_t *l_2342 = NULL;
                    int32_t *l_2343 = &l_2328;
                    int32_t *l_2344[6] = {&g_168,&g_168,&g_168,&g_168,&g_168,&g_168};
                    int i, j, k;
                    for (i = 0; i < 3; i++)
                        l_2318[i] = &g_653.f1;
                    (*l_2242) = ((NULL != l_2283) , (((p_83 , (safe_unary_minus_func_uint32_t_u((safe_mul_func_uint8_t_u_u((((safe_sub_func_int16_t_s_s(((((*g_169) |= ((NULL == &p_82) || ((safe_rshift_func_uint16_t_u_s((safe_mod_func_uint32_t_u_u((safe_rshift_func_int8_t_s_u(((((safe_add_func_uint16_t_u_u(((*l_2245) >= ((((**g_1239) , (*l_2242)) != ((*l_2242) , p_79)) != (*l_2242))), 9L)) >= (*l_2245)) , (int16_t*****) NULL) != &g_2281), (**l_2246))), (*p_81))), p_80)) < (*g_2272)))) ^ l_2297) == 65530UL), 0x7332L)) , (int32_t**) NULL) == &g_928[2]), 0xB3L))))) & (*l_2245)) , 3L));
                    if ((((**g_1239) == ((((safe_unary_minus_func_uint16_t_u((((l_2301 == ((&g_1351 != ((*l_2306) = g_2302)) , l_2301)) | ((TEMP.f1 = (safe_sub_func_int8_t_s_s((safe_mul_func_uint8_t_u_u(0x7AL, ((((~(((((safe_sub_func_int32_t_s_s(((l_2314[1] , l_2315) != l_2316[1][3][4]), (*l_2245))) , (int8_t**) NULL) == &g_299) >= l_2319) >= 0xBFL)) , (int32_t**) NULL) != (*g_1554)) > (*l_2245)))), p_82))) <= (*l_2245))) , p_82))) , 0x4E50140EL) , (*g_468)) == NULL)) , (*l_2242)))
                    { /* block id: 965 */
                        int32_t *l_2321 = &g_543[5];
                        int32_t *l_2322 = NULL;
                        int32_t *l_2323 = &g_334;
                        int32_t *l_2324 = NULL;
                        int32_t *l_2325[6] = {&g_156,&g_156,NULL,&g_156,&g_156,NULL};
                        int i;
                        g_2330++;
                        (*l_2246) = &l_2329;
                    }
                    else
                    { /* block id: 968 */
                        return (*l_2283);
                    }
                    ++l_2349[2];
                    if ((*p_81))
                        continue;
                }
                else
                { /* block id: 973 */
                    return (*p_81);
                }
                if ((*p_81))
                    break;
            }
        }
        return (*p_81);
    }
    else
    { /* block id: 980 */
        uint32_t l_2353 = 0UL;
        int32_t l_2356 = (-7L);
        int32_t l_2373 = 0x5F54AA4DL;
        int32_t l_2376 = (-1L);
        int32_t l_2378[4][5] = {{0x248CF1E1L,5L,0x248CF1E1L,5L,0x248CF1E1L},{6L,6L,6L,6L,6L},{0x248CF1E1L,5L,0x248CF1E1L,5L,0x248CF1E1L},{6L,6L,6L,6L,6L}};
        uint16_t l_2449 = 1UL;
        int32_t *l_2454[4] = {&g_168,&g_168,&g_168,&g_168};
        uint32_t l_2616[10] = {0x6C9C7033L,0x6C9C7033L,0x0DB931CCL,0x6C9C7033L,0x6C9C7033L,0x0DB931CCL,0x6C9C7033L,0x6C9C7033L,0x0DB931CCL,0x6C9C7033L};
        int i, j;
        for (g_673 = 0; (g_673 <= 0); g_673 += 1)
        { /* block id: 983 */
            int32_t *l_2352 = &l_2326[4];
            uint32_t ***l_2359 = &g_253;
            uint32_t ****l_2358 = &l_2359;
            uint32_t *****l_2357 = &l_2358;
            int32_t l_2377 = 0x550EFA9FL;
            uint32_t l_2379 = 0UL;
            int8_t **l_2388 = &g_299;
            uint16_t l_2402 = 0xDB40L;
            uint8_t **l_2425 = &g_2272;
            int16_t l_2436 = (-5L);
            union U0 l_2441 = {65535UL};
            uint8_t l_2487 = 0x3CL;
            int32_t l_2491 = (-1L);
            int32_t l_2492 = 0xD69965F2L;
            union U0 l_2551 = {0x2154L};
            int16_t ***l_2567 = NULL;
            int16_t ****l_2566 = &l_2567;
            uint8_t l_2611[10][4] = {{0x5CL,8UL,0x5CL,0x75L},{246UL,252UL,255UL,250UL},{0x51L,7UL,252UL,252UL},{0UL,0UL,252UL,0x5CL},{0x51L,253UL,255UL,7UL},{246UL,255UL,0x5CL,255UL},{0x5CL,255UL,246UL,7UL},{255UL,253UL,0x51L,0x5CL},{252UL,0UL,0UL,252UL},{252UL,7UL,0x51L,250UL}};
            int i, j;
            l_2353--;
            for (g_335 = 2; (g_335 >= 0); g_335 -= 1)
            { /* block id: 987 */
                int32_t ***l_2366 = &g_1555;
                int32_t ****l_2365 = &l_2366;
                int32_t l_2371 = 0xA0970D78L;
                int32_t l_2382 = (-1L);
                int32_t l_2383 = 0x5C487D1DL;
                int32_t l_2384[2][9][5] = {{{1L,5L,(-4L),(-5L),(-5L)},{1L,0xCC290538L,1L,9L,(-5L)},{(-1L),(-1L),(-10L),0L,(-8L)},{1L,(-1L),1L,(-8L),3L},{1L,0xCC290538L,(-10L),(-8L),0L},{0x1D344667L,5L,1L,0L,3L},{0x1D344667L,(-3L),(-4L),9L,(-8L)},{0L,3L,0x5625D05EL,1L,1L},{0x5C55C1A9L,0x01E66287L,0x5C55C1A9L,(-10L),1L}},{{(-1L),0x80EC70D3L,0x7E591C83L,1L,(-4L)},{0x5C55C1A9L,0x80EC70D3L,0L,(-4L),1L},{0L,0x01E66287L,0x7E591C83L,(-4L),0x1D344667L},{0L,3L,0x5C55C1A9L,1L,1L},{0L,0xC9D3F912L,0x5625D05EL,(-10L),(-4L)},{0L,3L,0x5625D05EL,1L,1L},{0x5C55C1A9L,0x01E66287L,0x5C55C1A9L,(-10L),1L},{(-1L),0x80EC70D3L,0x7E591C83L,1L,(-4L)},{0x5C55C1A9L,0x80EC70D3L,0L,(-4L),1L}}};
                int8_t **l_2389 = &g_299;
                int32_t *l_2392 = &l_2382;
                int32_t *l_2393 = &g_543[4];
                int32_t *l_2394 = &l_2382;
                int32_t *l_2395 = &g_543[4];
                int32_t *l_2396 = &l_2326[3];
                int32_t *l_2397 = &l_2384[0][1][1];
                int32_t *l_2398 = &l_2378[1][4];
                int32_t *l_2399 = NULL;
                int32_t *l_2400 = NULL;
                int32_t *l_2401 = NULL;
                uint8_t **l_2423 = &g_2272;
                union U0 l_2445 = {1UL};
                int i, j, k;
                (*l_2352) = ((l_2356 ^= 0xF784B9F7L) == p_80);
                if (((((((**g_2271) |= (((*l_2242) , l_2357) != NULL)) & (safe_lshift_func_int16_t_s_u((safe_div_func_uint16_t_u_u((l_2364 == ((*l_2365) = &g_1555)), ((-9L) && (((((*l_2352) = (p_83 | ((safe_mul_func_uint16_t_u_u(p_83, (safe_sub_func_uint32_t_u_u((*l_2242), (*l_2242))))) || 0xEADFL))) != l_2353) | 0xE6L) , l_2371)))), 2))) ^ p_82) | (***g_1513)) , (*l_2242)))
                { /* block id: 993 */
                    int32_t l_2374 = 0xD6D8436AL;
                    int32_t l_2375 = 0x6F115B55L;
                    for (g_846.f2 = 0; (g_846.f2 <= 2); g_846.f2 += 1)
                    { /* block id: 996 */
                        int32_t *l_2372[2];
                        int i;
                        for (i = 0; i < 2; i++)
                            l_2372[i] = &l_2371;
                        l_2379--;
                        g_2385--;
                    }
                }
                else
                { /* block id: 1000 */
                    l_2389 = l_2388;
                    for (g_156 = 0; (g_156 <= 0); g_156 += 1)
                    { /* block id: 1004 */
                        int i, j, k;
                        (*l_2352) = (safe_sub_func_uint16_t_u_u(g_18[g_673][(g_156 + 3)][(g_335 + 2)], (*l_2352)));
                    }
                }
                l_2402++;
                for (g_336 = 1; (g_336 <= 5); g_336 += 1)
                { /* block id: 1011 */
                    int32_t *l_2405 = &g_334;
                    int32_t *l_2406 = &l_2356;
                    int32_t *l_2407 = NULL;
                    int32_t *l_2408[4][8] = {{&g_47,&l_2383,&g_47,&g_47,&l_2383,&g_47,&g_47,&l_2383},{&l_2383,&g_47,&g_47,&l_2383,&g_47,&g_47,&l_2383,&g_47},{&l_2383,&l_2383,&g_543[2],&l_2383,&l_2383,&g_543[2],&l_2383,&l_2383},{&g_47,&l_2383,&g_47,&g_47,&l_2383,&g_47,&g_47,&l_2383}};
                    uint16_t l_2409 = 0UL;
                    uint8_t ***l_2424 = &g_2271;
                    uint32_t *l_2435 = &g_191;
                    int i, j;
                    l_2409++;
                    (*l_2352) = ((((safe_mul_func_int8_t_s_s(((*g_299) = (safe_rshift_func_int8_t_s_s((safe_rshift_func_int16_t_s_u(0xB5B5L, 8)), ((+(((*l_2435) = ((p_79 , ((safe_sub_func_uint8_t_u_u(((safe_mod_func_uint16_t_u_u((((*l_2424) = ((*l_2352) , l_2423)) != l_2425), (((!((l_2353 | ((safe_sub_func_uint16_t_u_u(p_83, ((p_82 >= (safe_sub_func_int32_t_s_s((safe_mod_func_int32_t_s_s(((((safe_rshift_func_uint16_t_u_u(0UL, 11)) <= 1UL) == p_79) < (*l_2242)), p_80)), (*p_81)))) <= (*p_81)))) && 0xF1F8L)) == 0xD50C6FC4L)) <= (**g_1239)) && p_79))) < (-3L)), (*g_2272))) <= l_2378[2][4])) != (*l_2242))) > (*p_81))) > l_2436)))), 0x98L)) | (*l_2394)) , g_651.f1) == p_83);
                }
                for (l_2373 = 0; (l_2373 <= 5); l_2373 += 1)
                { /* block id: 1020 */
                    int32_t l_2442 = 3L;
                    int i, j, k;
                    g_2450 ^= (((p_83 && (g_18[g_673][l_2373][g_335] = (safe_lshift_func_int16_t_s_s((safe_sub_func_int16_t_s_s(0xAED4L, (((((l_2441 , (*l_2352)) , (l_2442 || (safe_lshift_func_int16_t_s_u((l_2445 , (((safe_lshift_func_uint16_t_u_s((((0x6AL == (((l_2448 != (*p_81)) , l_2373) , p_79)) > (*l_2242)) <= l_2449), 4)) , (***l_2241)) == NULL)), 3)))) , (uint32_t****) NULL) == NULL) != (***g_1513)))), p_83)))) , l_2378[3][4]) == 0xFED8A2A2L);
                    for (g_2330 = 0; (g_2330 <= 5); g_2330 += 1)
                    { /* block id: 1025 */
                        int32_t **l_2451 = NULL;
                        int32_t **l_2452[5][5] = {{&l_2401,&l_2242,NULL,&l_2242,&l_2401},{&l_2397,&l_2242,&g_928[1],&l_2401,&g_928[1]},{&g_928[1],&g_928[1],NULL,&l_2401,&l_2397},{&l_2242,&l_2397,&l_2397,&l_2242,&g_928[1]},{&l_2242,&l_2401,&l_2397,&l_2397,&l_2401}};
                        int i, j;
                        g_2083[2] = &p_82;
                        if ((*p_81))
                            continue;
                        if ((*p_81))
                            continue;
                        l_2454[2] = (l_2453 = NULL);
                    }
                }
            }
            for (g_1936 = 0; (g_1936 <= 0); g_1936 += 1)
            { /* block id: 1036 */
                int32_t **l_2455 = &l_2242;
                uint8_t *l_2456 = &g_166;
                const int16_t * const l_2459[1][6][1] = {{{&g_1731},{&l_2448},{&g_1731},{&l_2448},{&g_1731},{&l_2448}}};
                uint32_t *l_2464 = &g_1498;
                union U0 l_2465 = {1UL};
                int16_t *l_2471 = NULL;
                int16_t *l_2472 = &g_18[0][4][3];
                int16_t *l_2473 = &g_241;
                int16_t *l_2474 = &l_2436;
                const uint32_t l_2510 = 0x5CA7D7ACL;
                int32_t l_2560 = 0L;
                int32_t l_2615 = 0L;
                int i, j, k;
                (*l_2455) = &l_2356;
                (**l_2455) = (((*l_2352) = (p_80 && ((*g_169) = (((*l_2425) = (*g_2271)) == l_2456)))) && (safe_add_func_uint32_t_u_u((l_2301 != l_2301), (NULL == l_2459[0][4][0]))));
                if ((((safe_rshift_func_int8_t_s_u((((*l_2474) = (((((safe_mul_func_int16_t_s_s(((*g_169) = (1UL ^ ((*l_2352) |= (*p_81)))), (*TEMP2))) & (**l_2455)) & ((((*l_2464) = 0x0E2C2377L) <= ((l_2465 , ((((p_82 >= (!p_79)) , (safe_add_func_uint32_t_u_u(((safe_mul_func_int16_t_s_s(((*l_2473) = ((*l_2472) = p_79)), 0x787DL)) <= (**l_2455)), g_199))) <= 6L) ^ (-9L))) < p_79)) >= 255UL)) && p_80) ^ p_83)) > p_80), (**g_1875))) , &g_299) != NULL))
                { /* block id: 1048 */
                    int16_t l_2484 = (-3L);
                    int32_t l_2489 = 0x1CD7F696L;
                    int32_t l_2493 = (-1L);
                    uint32_t **l_2531 = &g_815;
                    uint32_t l_2534[8] = {0x92D5BEC6L,9UL,0x92D5BEC6L,0x92D5BEC6L,9UL,0x92D5BEC6L,0x92D5BEC6L,9UL};
                    int i;
                    for (g_1972 = 0; (g_1972 >= 0); g_1972 -= 1)
                    { /* block id: 1051 */
                        int8_t *l_2477 = &l_2441.f1;
                        uint16_t *l_2485 = NULL;
                        uint16_t *l_2486 = &l_2402;
                        int8_t *l_2488[8][5][6] = {{{NULL,&g_335,&g_2172[3],&g_2172[9],&g_165,&g_335},{NULL,&g_165,&l_2465.f1,&g_335,&g_165,&g_165},{NULL,&g_2172[3],&l_2465.f1,NULL,&g_846.f1,&g_335},{&l_2465.f1,&g_165,&g_2172[3],NULL,&g_165,&g_2172[2]},{&l_2465.f1,&g_1523,&g_335,NULL,&g_165,&g_335}},{{NULL,&g_846.f1,&g_2172[3],&g_335,&g_165,&g_846.f1},{NULL,&g_1523,&l_2465.f1,&g_2172[9],&g_165,&g_2172[3]},{NULL,&g_165,&l_2465.f1,&g_1523,&g_846.f1,&g_846.f1},{&l_2465.f1,&g_2172[3],&g_2172[3],&l_2465.f1,&g_165,&g_335},{&l_2465.f1,&g_165,&g_335,&g_1523,&g_165,&g_2172[2]}},{{NULL,&g_335,&g_2172[3],&g_2172[9],&g_165,&g_165},{&g_2172[2],&g_2172[9],&g_335,&g_1523,&g_2172[9],&g_165},{&g_165,&g_335,&g_335,&g_2172[2],&l_2465.f1,&g_165},{NULL,&g_165,&g_335,&l_2465.f1,&g_2172[9],&g_335},{NULL,&l_2465.f1,&g_846.f1,&g_2172[2],&g_165,&g_846.f1}},{{&g_165,&l_2465.f1,&g_335,&g_1523,&g_165,&l_2465.f1},{&g_2172[2],&l_2465.f1,&g_335,&g_165,&g_2172[9],&g_335},{&g_165,&g_165,&g_335,&g_335,&l_2465.f1,&l_2465.f1},{NULL,&g_335,&g_335,NULL,&g_2172[9],&g_846.f1},{NULL,&g_2172[9],&g_846.f1,&g_335,&g_165,&g_335}},{{&g_165,&g_165,&g_335,&g_165,&g_165,&g_165},{&g_2172[2],&g_2172[9],&g_335,&g_1523,&g_2172[9],&g_165},{&g_165,&g_335,&g_335,&g_2172[2],&l_2465.f1,&g_165},{NULL,&g_165,&g_335,&l_2465.f1,&g_2172[9],&g_335},{NULL,&l_2465.f1,&g_846.f1,&g_2172[2],&g_165,&g_846.f1}},{{&g_165,&l_2465.f1,&g_335,&g_1523,&g_165,&l_2465.f1},{&g_2172[2],&l_2465.f1,&g_335,&g_165,&g_2172[9],&g_335},{&g_165,&g_165,&g_335,&g_335,&l_2465.f1,&l_2465.f1},{NULL,&g_335,&g_335,NULL,&g_2172[9],&g_846.f1},{NULL,&g_2172[9],&g_846.f1,&g_335,&g_165,&g_335}},{{&g_165,&g_165,&g_335,&g_165,&g_165,&g_165},{&g_2172[2],&g_2172[9],&g_335,&g_1523,&g_2172[9],&g_165},{&g_165,&g_335,&g_335,&g_2172[2],&l_2465.f1,&g_165},{NULL,&g_165,&g_335,&l_2465.f1,&g_2172[9],&g_335},{NULL,&l_2465.f1,&g_846.f1,&g_2172[2],&g_165,&g_846.f1}},{{&g_165,&l_2465.f1,&g_335,&g_1523,&g_165,&l_2465.f1},{&g_2172[2],&l_2465.f1,&g_335,&g_165,&g_2172[9],&g_335},{&g_165,&g_165,&g_335,&g_335,&l_2465.f1,&l_2465.f1},{NULL,&g_335,&g_335,NULL,&g_2172[9],&g_846.f1},{NULL,&g_2172[9],&g_846.f1,&g_335,&g_165,&g_335}}};
                        int32_t l_2490 = 1L;
                        int i, j, k;
                        l_2490 = ((((*l_2352) = g_18[g_1972][(g_1936 + 4)][(g_673 + 3)]) | 1L) || ((safe_sub_func_uint16_t_u_u(((g_18[g_1972][(g_1936 + 4)][(g_673 + 3)] , ((*l_2242) || ((*p_81) , (l_2489 = ((**g_1555) , ((*g_299) = ((-1L) > (((*l_2477) ^= (**g_1239)) <= (((((safe_div_func_uint16_t_u_u(((*l_2486) &= ((**g_468) ^= ((safe_sub_func_int8_t_s_s(((*l_2352) &= (safe_add_func_uint16_t_u_u((**l_2455), (*l_2242)))), l_2484)) | 0xFBL))), p_79)) && 0x8CL) == l_2487) != l_2484) & p_82))))))))) | p_79), p_80)) , 0UL));
                    }
                    for (g_2385 = 0; (g_2385 <= 0); g_2385 += 1)
                    { /* block id: 1063 */
                        uint32_t l_2494[5];
                        int i;
                        for (i = 0; i < 5; i++)
                            l_2494[i] = 0xECC8E5C8L;
                        l_2494[0]++;
                    }
                    for (l_2441.f0 = 0; (l_2441.f0 <= 0); l_2441.f0 += 1)
                    { /* block id: 1068 */
                        uint16_t *l_2532 = &g_1169;
                        int i, j, k;
                    }
                    ++l_2534[6];
                }
                else
                { /* block id: 1080 */
                    int32_t *l_2537 = &g_543[0];
                    union U0 *l_2539 = &g_2540;
                    for (l_2373 = 0; (l_2373 >= 0); l_2373 -= 1)
                    { /* block id: 1083 */
                        union U0 *l_2538 = &g_77;
                        int i, j, k;
                        (*l_2455) = l_2537;
                        l_2539 = l_2538;
                        return g_18[g_1936][(g_1936 + 2)][(l_2373 + 7)];
                    }
                }
                if (((safe_mod_func_int16_t_s_s(p_82, p_79)) < (((safe_mod_func_uint16_t_u_u((((((safe_mul_func_uint16_t_u_u((((safe_add_func_uint16_t_u_u(0UL, ((1L && (safe_mul_func_int16_t_s_s(((l_2551 , 65535UL) ^ (safe_rshift_func_int8_t_s_s(p_82, (*g_299)))), (l_2561 = (safe_rshift_func_uint16_t_u_s((safe_mul_func_int8_t_s_s(((safe_mod_func_uint8_t_u_u((((l_2560 , &l_2441) != NULL) , (*l_2352)), (**l_2455))) < 0x5294L), p_80)), (*l_2352))))))) & (*l_2352)))) ^ 6L) , g_2562), (*g_169))) , 0xBB9AL) > (*l_2242)) > 0UL) > 0x4AF555DEL), (**l_2455))) <= 0x5DD3F592L) , (*l_2242))))
                { /* block id: 1090 */
                    const uint8_t l_2576 = 0xDBL;
                    union U0 l_2577 = {0UL};
                    int32_t l_2578[7][1] = {{0xC7599A14L},{0x0A7C6E3EL},{0xC7599A14L},{0xC7599A14L},{0x0A7C6E3EL},{0xC7599A14L},{0xC7599A14L}};
                    int i, j;
                    if (((0xBF24FAA9L && p_82) <= (((l_2551 , 0x90L) ^ (*l_2242)) < 0xF2AD2962L)))
                    { /* block id: 1092 */
                        uint16_t l_2579[1];
                        int i;
                        for (i = 0; i < 1; i++)
                            l_2579[i] = 65535UL;
                        l_2579[0]++;
                        (*l_2242) = ((((~0L) ^ ((((*g_125) , p_83) && (p_83 & ((NULL == l_2583) , 4294967288UL))) > (*l_2242))) <= ((safe_lshift_func_int8_t_s_u((((*p_81) == 1L) >= p_83), (*g_2272))) , 1L)) , l_2589);
                    }
                    else
                    { /* block id: 1095 */
                        uint16_t ** const ***l_2591 = NULL;
                        uint16_t ** const ***l_2592 = &g_2590;
                        uint16_t *****l_2593 = &g_1512[0];
                        uint8_t *l_2601[1][4] = {{&g_1811,&g_1811,&g_1811,&g_1811}};
                        int i, j;
                        (**l_2455) |= (((*l_2592) = g_2590) != ((*l_2593) = NULL));
                        p_82 = ((**l_2455) = (safe_add_func_uint32_t_u_u((safe_div_func_uint8_t_u_u(((*g_2272) = ((*g_2272) != ((**g_2271) > (((l_2600 != (uint32_t*) p_81) | (((&p_83 == l_2601[0][0]) != (safe_mul_func_uint8_t_u_u((l_2611[4][0] &= (safe_mod_func_uint8_t_u_u(((*l_2352) = (safe_rshift_func_int8_t_s_u(p_80, 3))), ((g_2608 || ((*l_2456) = (safe_mul_func_uint8_t_u_u(((**g_1239) ^ p_80), 0x7CL)))) , p_83)))), l_2577.f0))) && (**l_2455))) > 0xE7D4DB2FL)))), p_82)), 0xFBDAD738L)));
                        if ((*p_81))
                            break;
                        (*l_2455) = &l_2378[2][1];
                    }
                }
                else
                { /* block id: 1108 */
                    int32_t *****l_2614[7];
                    int i;
                    for (i = 0; i < 7; i++)
                        l_2614[i] = &g_2612;
                    (*l_2242) &= (((g_2612 = g_2612) != &g_1554) && (*l_2352));
                    ++l_2616[9];
                }
                for (g_67 = 0; (g_67 <= 0); g_67 += 1)
                { /* block id: 1115 */
                    (**l_2455) = (-7L);
                }
            }
        }
        (*l_2242) = (*p_81);
    }
    if ((((*p_81) ^ 0x8A89A1EDL) >= (((safe_lshift_func_int16_t_s_s((safe_lshift_func_int8_t_s_s((!(safe_add_func_int16_t_s_s((((*l_2563) , p_82) , 0L), p_82))), 0)), 1)) || 0xE669L) , 0x3C66L)))
    { /* block id: 1123 */
        return (*p_81);
    }
    else
    { /* block id: 1125 */
        uint32_t l_2644 = 0x059B5D67L;
        int32_t l_2649 = 0x638A56F4L;
        const int8_t l_2653 = 1L;
        uint32_t *l_2654 = &g_1498;
        uint32_t * const *l_2675 = &l_2600;
        union U0 l_2738 = {0x9967L};
        const uint32_t l_2773 = 0x27975D88L;
        int32_t l_2776 = 8L;
        uint8_t l_2777 = 0x9FL;
        uint16_t l_2780 = 0x4258L;
        uint32_t ***l_2787 = NULL;
        uint32_t ****l_2786 = &l_2787;
        int32_t *l_2788 = &g_334;
        p_82 |= ((safe_div_func_int8_t_s_s(((((*l_2654) = ((safe_mod_func_int32_t_s_s(((safe_div_func_int16_t_s_s((((safe_sub_func_uint32_t_u_u(0xB7AFEDB2L, (l_2644 && ((safe_rshift_func_uint16_t_u_u(((g_2172[8] = (((safe_add_func_uint16_t_u_u((7UL && 65527UL), (l_2649 |= (***g_1513)))) ^ (safe_sub_func_uint16_t_u_u((p_80 = (((*g_299) = 2L) || 7L)), l_2644))) >= (0x55L | 0xB8L))) & 0xDDL), p_83)) == l_2652)))) & (*g_169)) , 0x94F3L), (-1L))) | (*p_81)), p_79)) <= l_2653)) || l_2653) == 0x299DL), 252UL)) >= (**g_2271));
        for (g_166 = 0; (g_166 != 22); g_166 = safe_add_func_uint16_t_u_u(g_166, 9))
        { /* block id: 1134 */
            int8_t l_2657[9][1];
            uint16_t **** const *l_2672 = &l_2241;
            int32_t l_2726 = 0xB5C1EEBDL;
            int i, j;
            for (i = 0; i < 9; i++)
            {
                for (j = 0; j < 1; j++)
                    l_2657[i][j] = 0x33L;
            }
            if (l_2657[5][0])
            { /* block id: 1135 */
                uint16_t l_2676 = 0x5223L;
                int32_t l_2698 = (-2L);
                int32_t **l_2719 = &l_2453;
                if ((*p_81))
                    break;
                (***g_596) = (*g_1419);
                for (g_126 = 0; (g_126 <= 3); g_126 += 1)
                { /* block id: 1140 */
                    int16_t *l_2685 = &g_241;
                    union U0 *l_2686 = &TEMP;
                    int32_t l_2705 = 0x7C8BD037L;
                    int32_t l_2715 = 1L;
                    for (g_1731 = 0; (g_1731 <= 4); g_1731 += 1)
                    { /* block id: 1143 */
                        int16_t l_2664 = 0xF528L;
                        l_2664 = (safe_sub_func_int8_t_s_s((safe_lshift_func_int8_t_s_s((~1UL), 3)), (+(*g_299))));
                    }
                    for (p_79 = 1; (p_79 <= 4); p_79 += 1)
                    { /* block id: 1148 */
                        int32_t **l_2665 = &g_928[4];
                        uint16_t **** const **l_2673 = NULL;
                        uint16_t **** const **l_2674 = &l_2672;
                        int32_t l_2697 = 0x0DFAA9D0L;
                        int32_t *l_2706 = NULL;
                        int32_t *l_2707 = NULL;
                        int32_t *l_2708 = &g_156;
                        int32_t *l_2709 = &l_2698;
                        int32_t *l_2710 = &g_543[4];
                        int32_t *l_2711 = NULL;
                        int32_t *l_2712 = &g_168;
                        int32_t *l_2713 = &g_543[0];
                        int32_t *l_2714[4][7] = {{&l_2697,&l_2697,&l_2326[2],&l_2697,&g_334,&l_2697,&g_334},{&g_334,&l_2326[2],&l_2326[2],&g_334,&l_2326[2],&l_2326[2],&g_334},{&l_2326[2],&g_334,&l_2326[2],&l_2326[2],&g_334,&l_2326[2],&l_2326[2]},{&g_334,&g_334,&l_2697,&g_334,&g_334,&l_2697,&g_334}};
                        uint8_t l_2716[9] = {0x14L,246UL,246UL,0x14L,246UL,246UL,0x14L,246UL,246UL};
                        int i, j, k;
                        (*l_2665) = (int32_t*) g_1914[(g_126 + 3)][p_79];
                        (***g_596) = l_2686;
                        p_82 = ((safe_unary_minus_func_int32_t_s(0x176DB3C8L)) >= (safe_add_func_int16_t_s_s(((safe_rshift_func_uint8_t_u_u(((safe_rshift_func_int8_t_s_s(0xDAL, (l_2698 ^= (safe_div_func_int32_t_s_s((~p_82), l_2697))))) , (NULL != l_2672)), ((((!((-4L) & ((safe_mod_func_int8_t_s_s(((p_82 , ((safe_unary_minus_func_uint8_t_u(((**g_2271)++))) & 0xA08FL)) <= l_2705), 0xD9L)) > 0xF2723D0DL))) || l_2697) & (**g_1239)) , 0x4FL))) && 249UL), p_82)));
                        ++l_2716[8];
                    }
                }
                (*l_2719) = &p_82;
            }
            else
            { /* block id: 1161 */
                uint8_t l_2751[4][5][2] = {{{0xE2L,0x0BL},{0UL,0UL},{0UL,0x0BL},{0xE2L,0x53L},{0x0BL,0x53L}},{{0xE2L,0x0BL},{0UL,0UL},{0UL,0x0BL},{0xE2L,0x53L},{0x0BL,0x53L}},{{0xE2L,0x0BL},{0UL,0UL},{0UL,0x0BL},{0xE2L,0x53L},{0x0BL,0x53L}},{{0xE2L,0x0BL},{0UL,0UL},{0UL,0x0BL},{0xE2L,0x53L},{0x0BL,0x53L}}};
                int16_t l_2779[6][5][8] = {{{0x7FC9L,0x99A7L,0x38EBL,0x33CFL,0x38EBL,0x99A7L,0x7FC9L,(-1L)},{0xB991L,1L,(-1L),0x99A7L,0x4154L,8L,1L,0x6E8DL},{0x6E8DL,(-9L),0x33CFL,0L,0x4154L,0x4154L,0L,0x33CFL},{0xB991L,0xB991L,0xAEFDL,0x6E8DL,0x38EBL,0x7FC9L,0x33CFL,(-6L)},{0x7FC9L,0L,0xB991L,0x38EBL,0L,(-6L),1L,(-6L)}},{{0L,0x6E8DL,0x4154L,0x6E8DL,0L,0x5879L,0xAEFDL,0x33CFL},{0x4154L,1L,(-9L),0L,0x775FL,0x38EBL,(-1L),0x6E8DL},{(-1L),0xAEFDL,(-9L),0x99A7L,0x99A7L,(-9L),0xAEFDL,(-1L)},{0x775FL,0x7FC9L,0x4154L,0x33CFL,0xB991L,1L,1L,(-9L)},{8L,0L,0xB991L,0x5879L,0x33CFL,1L,0x33CFL,0x5879L}},{{0xAEFDL,0x7FC9L,0xAEFDL,0x4154L,1L,(-9L),0L,0x775FL},{0x5879L,0xAEFDL,0x33CFL,1L,8L,0x38EBL,1L,1L},{0x5879L,1L,(-1L),(-1L),1L,0x5879L,0x7FC9L,0L},{0xAEFDL,0x6E8DL,0x38EBL,0x7FC9L,0x33CFL,(-6L),0x775FL,0x99A7L},{8L,0L,(-6L),0x7FC9L,0xB991L,0x7FC9L,0x7FC9L,0x6E8DL}},{{0x99A7L,8L,0xB991L,0x4154L,0x38EBL,0xAEFDL,0x3663L,0L},{0x4154L,0x5879L,0x6E8DL,0xB991L,0x99A7L,0x3663L,0x3663L,0x99A7L},{0xAEFDL,0xB991L,0xB991L,0xAEFDL,0x6E8DL,0x38EBL,0x7FC9L,0x33CFL},{0x6E8DL,0x38EBL,0x7FC9L,0x33CFL,(-6L),0x775FL,0x99A7L,0x5879L},{(-9L),0x38EBL,0L,(-1L),0L,0x38EBL,(-9L),0x4154L}},{{8L,0xB991L,0x4154L,0x38EBL,0xAEFDL,0x3663L,0L,1L},{1L,0x5879L,(-1L),(-6L),0xAEFDL,0xAEFDL,(-6L),(-1L)},{8L,8L,0x775FL,1L,0L,(-9L),(-1L),0x7FC9L},{(-9L),0x6E8DL,8L,0L,(-6L),0x7FC9L,0xB991L,0x7FC9L},{0x6E8DL,1L,0xAEFDL,1L,0x6E8DL,0x33CFL,0x775FL,(-1L)}},{{0xAEFDL,0L,0x5879L,(-6L),0x99A7L,0L,0x4154L,1L},{0x4154L,0x775FL,0x5879L,0x38EBL,0x38EBL,0x5879L,0x775FL,0x4154L},{0x99A7L,(-9L),0xAEFDL,(-1L),8L,0L,0xB991L,0x5879L},{0x3663L,(-6L),8L,0x33CFL,(-1L),0L,(-1L),0x33CFL},{0x775FL,(-9L),0x775FL,0xAEFDL,0L,0x5879L,(-6L),0x99A7L}}};
                int i, j, k;
                for (g_124 = 0; (g_124 <= 53); g_124++)
                { /* block id: 1164 */
                    int32_t *l_2724 = &g_543[5];
                    int32_t *l_2725[8][2][5] = {{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,&g_47}},{{&g_543[4],NULL,NULL,&g_543[4],&l_2326[5]},{&g_543[6],&l_2326[0],&g_168,NULL,NULL}},{{&g_154,&g_543[4],&g_543[4],&g_154,&g_156},{&g_47,NULL,&g_543[6],NULL,NULL}}};
                    int16_t ***l_2778[10][9][2] = {{{NULL,&l_2586},{NULL,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586}},{{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{NULL,&l_2586},{NULL,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586}},{{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{NULL,&l_2586},{NULL,NULL}},{{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586}},{{&l_2586,NULL},{NULL,&l_2586},{NULL,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586}},{{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{NULL,&l_2586},{NULL,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586}},{{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{NULL,&l_2586}},{{NULL,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL}},{{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{NULL,&l_2586},{NULL,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586}},{{&l_2586,NULL},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,&l_2586},{&l_2586,NULL},{NULL,&l_2586},{NULL,&l_2586},{&l_2586,&l_2586}}};
                    int i, j, k;
                    l_2724 = ((safe_add_func_int8_t_s_s(p_82, 1L)) , (int32_t*) NULL);
                    if ((*p_81))
                        break;
                    if (((l_2726 = 0x7C13E153L) >= ((l_2657[8][0] >= (safe_rshift_func_uint8_t_u_s(((p_80 <= (safe_sub_func_int16_t_s_s((-2L), (safe_add_func_uint8_t_u_u(((((*l_2654)++) ^ (((safe_unary_minus_func_uint16_t_u((safe_lshift_func_uint16_t_u_s((l_2738 , (safe_div_func_int8_t_s_s((p_82 < 0UL), 1UL))), 1)))) != (((--(*****l_2672)) ^ (safe_sub_func_int8_t_s_s((**g_1239), (*g_299)))) ^ l_2653)) > l_2657[5][0])) < (-8L)), p_80))))) ^ 0x73L), 5))) <= l_2738.f1)))
                    { /* block id: 1170 */
                        int16_t l_2760 = (-5L);
                        l_2726 &= (safe_mul_func_uint8_t_u_u((((safe_mod_func_int8_t_s_s((safe_mul_func_uint16_t_u_u((l_2751[1][2][0] >= ((safe_sub_func_int32_t_s_s((*p_81), (safe_lshift_func_uint16_t_u_u(((((((safe_rshift_func_int8_t_s_s((safe_div_func_int8_t_s_s(l_2760, (safe_mul_func_uint16_t_u_u(((*g_2272) <= (((safe_div_func_int8_t_s_s((safe_lshift_func_int16_t_s_s((((safe_rshift_func_uint16_t_u_s(p_82, 11)) | (((p_83 & ((safe_sub_func_int8_t_s_s(l_2773, (safe_rshift_func_int16_t_s_u(((g_2275 != NULL) & 0UL), p_82)))) ^ p_80)) == 8L) | l_2657[5][0])) , l_2776), 8)), 0x99L)) == 0UL) == l_2760)), l_2777)))), (**g_1239))) , l_2778[3][1][0]) == NULL) < p_82) < (*p_81)) >= (**g_2271)), l_2760)))) != (-1L))), (*g_169))), (**g_1239))) & 248UL) ^ p_83), (**g_2271)));
                        return l_2779[2][0][3];
                    }
                    else
                    { /* block id: 1173 */
                        uint16_t l_2783 = 0x8AE2L;
                        l_2780++;
                        l_2783 ^= 0x918D1A77L;
                    }
                }
            }
            g_928[2] = &l_2649;
        }
        (*l_2788) = (safe_lshift_func_int16_t_s_u((NULL == l_2786), p_79));
    }
    (*l_2789) = &l_2326[3];
    return l_2790[3][4][1];
}


/* ------------------------------------------ */
/* 
 */
static int16_t  func_84(uint16_t  p_85, int16_t * p_86, union U0  p_87, int32_t  p_88, int32_t * p_89)
{ /* block id: 376 */
    const uint16_t *l_891 = &g_655.f3;
    const uint16_t **l_890[6][3][2] = {{{&l_891,&l_891},{&l_891,&l_891},{NULL,&l_891}},{{NULL,&l_891},{&l_891,&l_891},{&l_891,&l_891}},{{NULL,&l_891},{NULL,&l_891},{&l_891,&l_891}},{{&l_891,&l_891},{NULL,&l_891},{NULL,&l_891}},{{&l_891,&l_891},{&l_891,&l_891},{NULL,&l_891}},{{NULL,&l_891},{&l_891,&l_891},{&l_891,&l_891}}};
    const uint16_t ***l_889 = &l_890[2][0][0];
    union U0 *l_906 = &g_846;
    int32_t **l_922 = &g_125;
    int32_t l_941 = 0x8067D6CDL;
    int32_t l_961 = 0xAF4B5340L;
    int32_t l_964 = 0x14CCE043L;
    int32_t l_972[9] = {0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL,0x1FF71EECL};
    int16_t * const *l_993 = NULL;
    int32_t l_1035 = 1L;
    const int32_t l_1036 = 0xF1F0FEADL;
    int16_t l_1112 = 0xFBF4L;
    union U0 ***l_1119 = NULL;
    uint16_t l_1205 = 65535UL;
    uint8_t l_1213[10][2] = {{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L},{0x45L,0xB9L}};
    int32_t *l_1241 = NULL;
    int32_t l_1252 = 0x79936557L;
    int32_t l_1323[4][5] = {{0xE6338971L,0L,0L,0xE6338971L,(-10L)},{0xE6338971L,0xD72F5224L,0L,0L,0xD72F5224L},{(-10L),0L,0L,0xE3B4391CL,0xE3B4391CL},{0L,(-10L),0L,0L,0xE3B4391CL}};
    uint16_t l_1340[6];
    uint32_t * const *l_1391 = &g_815;
    uint32_t l_1544 = 1UL;
    int32_t l_1586[3][2] = {{(-9L),(-9L)},{(-9L),(-9L)},{(-9L),(-9L)}};
    union U0 **l_1605 = NULL;
    int16_t l_1665 = 0x7181L;
    int32_t l_1688 = (-9L);
    uint32_t l_1819 = 4294967295UL;
    uint32_t *l_1919[5] = {&g_497,&g_497,&g_497,&g_497,&g_497};
    uint16_t ** const *l_2103 = &g_468;
    uint16_t ** const **l_2102 = &l_2103;
    int32_t l_2171 = 0xC17F440AL;
    int8_t **l_2210 = &g_299;
    int8_t ***l_2211 = &g_1239;
    int8_t l_2225 = 0x89L;
    int16_t l_2226 = 0xE330L;
    uint8_t l_2227[2][9][4] = {{{8UL,0xB8L,2UL,0x0AL},{2UL,0x0AL,255UL,2UL},{0xD7L,0x0AL,0xA7L,0x0AL},{0x0AL,0xB8L,1UL,0UL},{255UL,0xD7L,255UL,1UL},{8UL,0xE0L,0UL,0x0AL},{8UL,255UL,255UL,8UL},{255UL,0x0AL,1UL,255UL},{0x0AL,0xE0L,0xA7L,0UL}},{{0xD7L,255UL,255UL,0UL},{2UL,0xE0L,2UL,255UL},{8UL,0x0AL,0x9EL,8UL},{0xD7L,255UL,1UL,0x0AL},{255UL,0xE0L,1UL,1UL},{0xD7L,0xD7L,0x9EL,0UL},{8UL,0xB8L,2UL,0x0AL},{2UL,0x0AL,255UL,2UL},{0xD7L,0x0AL,0xA7L,0x0AL}}};
    uint16_t l_2230 = 0x8AF2L;
    int i, j, k;
    for (i = 0; i < 6; i++)
        l_1340[i] = 0x8808L;
    for (p_88 = 21; (p_88 < 3); p_88--)
    { /* block id: 379 */
        uint16_t ***l_895 = &g_468;
        int32_t **l_900 = &g_125;
        union U0 *l_908 = &g_77;
        union U0 *l_909 = &TEMP;
        uint32_t **l_910 = NULL;
        int32_t l_923 = 4L;
        uint32_t l_947 = 0x1CD00C74L;
        int32_t l_963 = 0x900EAB4FL;
        int32_t l_965 = 0xDB1E417CL;
        int32_t l_966 = 0x1BAD0456L;
        int32_t l_967 = 0x0E6A0FDDL;
        int32_t l_968[2][7] = {{0x32862D90L,0x32862D90L,0x32862D90L,0x32862D90L,0x32862D90L,0x32862D90L,0x32862D90L},{0x896A4390L,0x896A4390L,0x896A4390L,0x896A4390L,0x896A4390L,0x896A4390L,0x896A4390L}};
        uint32_t l_973 = 0x4C17E1C5L;
        int32_t **l_990 = &g_928[2];
        union U0 ***l_996 = &g_177;
        int16_t l_1004 = 0x9FCAL;
        int i, j;
        if ((*p_89))
        { /* block id: 380 */
            uint16_t ***l_897 = &g_468;
            uint16_t ****l_896 = &l_897;
            int32_t **l_901 = &g_125;
            const int16_t ***l_904 = &g_903[5];
            int32_t *l_907 = &g_543[4];
            (*l_907) |= (((NULL == l_889) , (!255UL)) , (((((((g_905 = ((*l_904) = ((((p_88 != (((safe_mod_func_int8_t_s_s(((l_895 = (p_87.f3 , &g_468)) == ((*l_896) = NULL)), (safe_rshift_func_uint8_t_u_s(((l_900 == l_901) & (*g_169)), 3)))) , g_77.f3) != 4294967291UL)) && 0xAEL) != g_902) , g_903[2]))) == &p_86) >= (*g_299)) > 0x22L) <= 0xEEL) , (*g_177)) == l_906));
        }
        else
        { /* block id: 386 */
            int32_t l_912 = 3L;
            int32_t ***l_921 = &l_900;
            union U0 l_924 = {0x448FL};
            union U0 **l_925 = &g_178[4][0];
            int32_t l_962[3][8] = {{6L,0L,0xD56804AEL,0xD56804AEL,0L,6L,(-3L),6L},{0xD56804AEL,0x4C59E42DL,0L,0x4C59E42DL,0xD56804AEL,(-3L),(-3L),0xD56804AEL},{0x4C59E42DL,0L,0L,0x4C59E42DL,7L,0xD56804AEL,7L,0x4C59E42DL}};
            uint8_t l_986 = 0UL;
            int32_t *l_989 = &l_972[1];
            int i, j;
            if ((func_114(l_908, p_86, func_114(l_909, func_90((&g_815 == (g_911 = l_910)), l_912, (safe_sub_func_int16_t_s_s(((*p_86) ^= l_912), (safe_add_func_uint32_t_u_u(((((safe_div_func_int16_t_s_s(((((*l_921) = l_900) == l_922) < 0L), l_923)) || 253UL) , l_924) , 4294967290UL), 4294967294UL)))), l_923, l_925), p_87)) , (*p_89)))
            { /* block id: 390 */
                int32_t *l_927 = &g_168;
                int32_t **l_926[5] = {&l_927,&l_927,&l_927,&l_927,&l_927};
                uint32_t l_929 = 0x4B2C89DFL;
                int i;
                g_928[2] = &g_156;
                return l_929;
            }
            else
            { /* block id: 393 */
                int32_t l_960 = 0L;
                int32_t l_969 = 0x5F5E4D82L;
                int32_t l_970 = 0xC4341097L;
                int32_t l_971[10][8] = {{0x4FE7425EL,0xAD5917FAL,(-1L),0xAD5917FAL,0x4FE7425EL,0xC480DB80L,0xC480DB80L,0x4FE7425EL},{0xAD5917FAL,0x8988FB23L,0x8988FB23L,0xAD5917FAL,0x2F1FDAA5L,0x4FE7425EL,0x2F1FDAA5L,0xAD5917FAL},{0x8988FB23L,0x2F1FDAA5L,0x8988FB23L,0xC480DB80L,(-1L),(-1L),0xC480DB80L,0x8988FB23L},{0x2F1FDAA5L,0x2F1FDAA5L,(-1L),0x4FE7425EL,7L,0x4FE7425EL,(-1L),0x2F1FDAA5L},{0x2F1FDAA5L,0x8988FB23L,0xC480DB80L,(-1L),(-1L),0xC480DB80L,0x8988FB23L,0x2F1FDAA5L},{0x8988FB23L,0xAD5917FAL,0x2F1FDAA5L,0x4FE7425EL,0x2F1FDAA5L,0xAD5917FAL,0x8988FB23L,0x8988FB23L},{0xAD5917FAL,0x4FE7425EL,0xC480DB80L,0xC480DB80L,0x4FE7425EL,0xAD5917FAL,(-1L),0xAD5917FAL},{0x4FE7425EL,0xAD5917FAL,(-1L),0xAD5917FAL,0x4FE7425EL,0xC480DB80L,0xC480DB80L,0x4FE7425EL},{0xAD5917FAL,0x8988FB23L,0x8988FB23L,0xAD5917FAL,0x2F1FDAA5L,0x4FE7425EL,0x2F1FDAA5L,0xAD5917FAL},{0x8988FB23L,0x2F1FDAA5L,0x8988FB23L,0xC480DB80L,(-1L),(-1L),0xC480DB80L,0x8988FB23L}};
                int i, j;
                for (TEMP.f2 = (-21); (TEMP.f2 >= 36); TEMP.f2 = safe_add_func_int8_t_s_s(TEMP.f2, 9))
                { /* block id: 396 */
                    int8_t l_932 = 0x8BL;
                    int32_t *l_933 = &g_156;
                    int32_t *l_934 = &l_912;
                    int32_t *l_935 = &l_912;
                    int32_t *l_936 = &g_334;
                    int32_t l_937 = 0L;
                    int32_t *l_938 = &g_334;
                    int32_t *l_939 = &g_168;
                    int32_t *l_940 = &g_154;
                    int32_t *l_942 = &l_941;
                    int32_t *l_943 = &l_923;
                    int32_t *l_944 = &g_154;
                    int32_t *l_945 = &g_168;
                    int32_t *l_946 = &g_543[3];
                    int32_t *l_950 = &g_168;
                    int32_t *l_951 = &l_923;
                    int32_t *l_952 = &g_543[1];
                    int32_t *l_953 = &g_168;
                    int32_t *l_954 = &g_334;
                    int32_t *l_955 = &g_543[4];
                    int32_t *l_956 = &g_154;
                    int32_t *l_957 = &g_543[1];
                    int32_t *l_958[1][1];
                    int16_t l_959 = 0L;
                    int32_t **l_980 = &g_125;
                    int i, j;
                    for (i = 0; i < 1; i++)
                    {
                        for (j = 0; j < 1; j++)
                            l_958[i][j] = &g_543[4];
                    }
                    ++l_947;
                    l_973--;
                    for (p_85 = 0; (p_85 <= 0); p_85 += 1)
                    { /* block id: 401 */
                        uint32_t *l_978 = &g_199;
                        int16_t *l_979 = &g_241;
                        int32_t l_983 = (-1L);
                        int32_t l_984 = 0x80E5D2BEL;
                        int32_t l_985[3];
                        int i, j, k;
                        for (i = 0; i < 3; i++)
                            l_985[i] = 2L;
                        (*l_943) |= ((((((safe_rshift_func_int16_t_s_u(((((*l_978) = 4294967289UL) & (g_18[p_85][(p_85 + 5)][(p_85 + 1)] < p_88)) != (((*g_169) >= (((*l_921) = l_900) != (((*l_979) |= (*g_169)) , l_980))) == ((((((safe_sub_func_uint8_t_u_u(1UL, g_18[p_85][(p_85 + 1)][(p_85 + 1)])) , l_962[0][1]) != l_971[2][6]) != p_87.f1) <= 0xD0L) != 0x443C4DB3L))), 3)) ^ 0x9DL) , g_18[p_85][(p_85 + 1)][(p_85 + 1)]) > 0x7913190BL) , (*p_89)) && (*l_944));
                        if ((*p_89))
                            continue;
                        l_986++;
                    }
                }
                l_964 = (l_966 >= (**g_468));
            }
            (*l_989) ^= 0x4EDBC2C9L;
        }
        (*l_990) = &l_961;
    }
    return l_2230;
}


/* ------------------------------------------ */
/* 
 * reads :
 * writes: g_165 g_191 g_178
 */
static int16_t * func_90(int32_t  p_91, uint16_t  p_92, uint16_t  p_93, int16_t  p_94, union U0 ** p_95)
{ /* block id: 372 */
    for (g_165 = 0; g_165 < 9; g_165 += 1)
    {
        for (g_191 = 0; g_191 < 1; g_191 += 1)
        {
            g_178[g_165][g_191] = &TEMP;
        }
    }
    return &g_239[0];
}


/* ------------------------------------------ */
/* 
 * reads :
 * writes: g_168
 */
static int8_t  func_102(int32_t  p_103, int32_t * const  p_104, union U0 ** p_105)
{ /* block id: 369 */
    const int8_t l_881 = 1L;
    int32_t *l_882 = NULL;
    int32_t *l_883 = NULL;
    int32_t *l_884 = NULL;
    int32_t *l_885[8] = {&g_543[8],&g_543[8],&g_543[8],&g_543[8],&g_543[8],&g_543[8],&g_543[8],&g_543[8]};
    int i;
    g_168 = l_881;
    return p_103;
}


/* ------------------------------------------ */
/* 
 */
static uint8_t  func_110(union U0  p_111, int32_t  p_112, union U0 ** p_113)
{ /* block id: 100 */
    int8_t l_339 = (-1L);
    union U0 l_344 = {0xB170L};
    int8_t *l_345[1];
    union U0 **l_388[1];
    union U0 ***l_433 = NULL;
    int32_t l_495 = 5L;
    int32_t *l_505 = &l_495;
    uint32_t ***l_532 = &g_253;
    int32_t l_545 = 1L;
    int32_t l_548 = (-1L);
    int32_t l_551[5] = {5L,5L,5L,5L,5L};
    uint16_t l_570 = 0x2853L;
    int8_t l_577[10] = {(-2L),(-1L),(-2L),(-2L),(-1L),(-2L),(-2L),(-1L),(-2L),(-2L)};
    int32_t l_591 = 5L;
    int8_t l_602 = 0xD5L;
    int8_t l_627[7] = {0x4FL,0x4FL,0x4FL,0x4FL,0x4FL,0x4FL,0x4FL};
    int8_t l_687 = 1L;
    uint32_t l_794 = 4294967295UL;
    int32_t l_813 = 0xE5D10288L;
    uint32_t ** const l_816 = &g_815;
    uint32_t **l_836 = &g_815;
    int32_t l_876 = 9L;
    uint16_t l_878 = 0x758FL;
    int i;
    for (i = 0; i < 1; i++)
        l_345[i] = &l_339;
    for (i = 0; i < 1; i++)
        l_388[i] = &g_178[3][0];
    if (((0L > l_339) <= (safe_sub_func_uint32_t_u_u(((safe_mul_func_int8_t_s_s((((l_339 , (l_344 , (p_112 , l_345[0]))) != &g_165) , p_111.f0), g_77.f3)) ^ g_168), p_111.f3))))
    { /* block id: 101 */
        uint16_t l_365 = 1UL;
        union U0 l_462[5] = {{0x2146L},{0x2146L},{0x2146L},{0x2146L},{0x2146L}};
        int32_t l_464 = 0L;
        uint32_t l_467 = 0x1CAD6A60L;
        uint32_t l_540 = 0x5D92532BL;
        int32_t l_546[3];
        union U0 * const *l_600 = NULL;
        union U0 * const **l_599 = &l_600;
        union U0 * const ***l_598 = &l_599;
        int i;
        for (i = 0; i < 3; i++)
            l_546[i] = 0x6844F862L;
    }
    else
    { /* block id: 204 */
        int32_t **l_603 = &l_505;
        (*l_603) = &p_112;
        return g_239[0];
    }
    if ((g_166 , (*l_505)))
    { /* block id: 208 */
        int32_t l_612 = 0x765A976EL;
        uint32_t *l_615 = NULL;
        union U0 ****l_623 = NULL;
        uint8_t *l_626[2][5][4] = {{{&g_166,&g_166,&g_166,&g_166},{&g_166,&g_166,&g_67,&g_166},{&g_67,&g_166,&g_166,&g_67},{&g_67,&g_166,&g_67,&g_67},{&g_166,&g_67,&g_166,&g_166}},{{&g_166,&g_166,&g_166,&g_166},{&g_166,&g_67,&g_166,&g_67},{&g_67,&g_166,&g_67,&g_67},{&g_166,&g_166,&g_67,&g_166},{&g_67,&g_166,&g_166,&g_166}}};
        int32_t l_628[9][10][1] = {{{0xEB3D3DDBL},{1L},{0x9F798D34L},{(-1L)},{0x9F798D34L},{1L},{0xEB3D3DDBL},{1L},{(-5L)},{0x4B96A1F4L}},{{6L},{0L},{0x94D114ECL},{(-1L)},{1L},{6L},{1L},{1L},{0x9F798D34L},{0x167BEF9EL}},{{(-3L)},{(-1L)},{6L},{(-1L)},{0x62B49E65L},{0L},{0x62B49E65L},{(-1L)},{6L},{(-1L)}},{{(-3L)},{0x167BEF9EL},{0x9F798D34L},{1L},{1L},{6L},{(-1L)},{6L},{1L},{1L}},{{0x9F798D34L},{0x167BEF9EL},{(-3L)},{(-1L)},{6L},{(-1L)},{0x62B49E65L},{0L},{0x62B49E65L},{(-1L)}},{{6L},{(-1L)},{(-3L)},{0x167BEF9EL},{0x9F798D34L},{1L},{1L},{6L},{(-1L)},{6L}},{{1L},{1L},{0x9F798D34L},{0x167BEF9EL},{(-3L)},{(-1L)},{6L},{(-1L)},{0x62B49E65L},{0L}},{{0x62B49E65L},{(-1L)},{6L},{(-1L)},{(-3L)},{0x167BEF9EL},{0x9F798D34L},{1L},{1L},{6L}},{{(-1L)},{6L},{1L},{1L},{0x9F798D34L},{0x167BEF9EL},{(-3L)},{(-1L)},{6L},{(-1L)}}};
        uint8_t l_638 = 0xB0L;
        uint32_t *l_709 = &g_183;
        uint16_t **l_739 = &TEMP2;
        int32_t l_783[5];
        int8_t l_801 = (-1L);
        union U0 l_810 = {6UL};
        union U0 *l_845 = &g_846;
        int i, j, k;
        for (i = 0; i < 5; i++)
            l_783[i] = (-1L);
        for (l_344.f0 = 0; (l_344.f0 == 35); l_344.f0 = safe_add_func_int8_t_s_s(l_344.f0, 7))
        { /* block id: 211 */
            for (l_339 = 0; (l_339 >= (-2)); l_339 = safe_sub_func_uint16_t_u_u(l_339, 5))
            { /* block id: 214 */
                uint32_t **l_616 = NULL;
                uint32_t **l_617 = &l_615;
                int32_t l_620 = 5L;
                for (TEMP.f0 = (-22); (TEMP.f0 < 7); TEMP.f0 = safe_add_func_uint16_t_u_u(TEMP.f0, 9))
                { /* block id: 217 */
                    (*l_505) &= ((safe_mul_func_int16_t_s_s(1L, l_612)) , p_112);
                }
                (*l_505) = (NULL != &g_472);
                if ((((((safe_add_func_uint16_t_u_u(((**g_468) < (((*l_505) , l_505) != (int32_t*) ((*l_617) = l_615))), (((((safe_lshift_func_int16_t_s_u(p_111.f0, 10)) ^ p_111.f0) >= (*g_299)) | ((g_165 <= (4L != 1UL)) && (*l_505))) , 0xB11FL))) == 0x62L) , l_620) <= p_112) && 0xA0658846L))
                { /* block id: 222 */
                    return l_612;
                }
                else
                { /* block id: 224 */
                    if (p_111.f1)
                        break;
                }
            }
        }
lbl_800:
        (*l_505) = (safe_div_func_int16_t_s_s((l_623 != l_623), (((*l_505) || (safe_mul_func_uint8_t_u_u((((0x03L | ((g_166++) > ((safe_mul_func_uint16_t_u_u((safe_sub_func_uint16_t_u_u((safe_unary_minus_func_int16_t_s(((*l_505) , ((((NULL == &l_615) <= (safe_sub_func_int16_t_s_s(1L, p_111.f0))) ^ (*l_505)) ^ l_628[4][6][0])))), 0x624EL)), 0x0A23L)) | l_628[6][1][0]))) <= l_628[4][6][0]) >= p_111.f0), g_156))) | l_638)));
        for (l_344.f0 = 0; (l_344.f0 <= 0); l_344.f0 += 1)
        { /* block id: 233 */
            int8_t l_668[4] = {0xF1L,0xF1L,0xF1L,0xF1L};
            int32_t l_689 = 0x3D71C867L;
            int32_t *l_741 = &l_628[6][0][0];
            int32_t l_789 = 0x0C1FDCF2L;
            int32_t l_790 = 0xE9F2777EL;
            int32_t l_791[9][1][9] = {{{(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L)}},{{1L,1L,1L,1L,1L,1L,1L,1L,1L}},{{(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L)}},{{1L,1L,1L,1L,1L,1L,1L,1L,1L}},{{(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L)}},{{1L,1L,1L,1L,1L,1L,1L,1L,1L}},{{(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L)}},{{1L,1L,1L,1L,1L,1L,1L,1L,1L}},{{(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L),(-3L)}}};
            int32_t l_797 = (-1L);
            int32_t *l_799 = &l_797;
            int i, j, k;
            for (g_241 = 0; (g_241 >= 0); g_241 -= 1)
            { /* block id: 236 */
                union U0 ** const *l_643 = &l_388[0];
                union U0 ** const ** const l_642 = &l_643;
                int16_t *l_648 = &g_18[0][4][7];
                const union U0 *l_652 = &g_653;
                int32_t l_656 = 0x45B92549L;
            }
            for (l_687 = 0; (l_687 >= 0); l_687 -= 1)
            { /* block id: 286 */
                int32_t *l_727 = &g_334;
                (*l_505) ^= p_111.f0;
                (*l_727) = ((*l_505) = 1L);
                if ((*l_505))
                    continue;
            }
            for (g_168 = 0; (g_168 <= 0); g_168 += 1)
            { /* block id: 301 */
                int8_t l_755 = (-5L);
                int32_t l_792 = 0L;
                for (g_199 = 0; (g_199 <= 9); g_199 += 1)
                { /* block id: 304 */
                    uint16_t ***l_740 = &g_468;
                    int32_t l_788 = (-9L);
                    int32_t l_793[9][4][7] = {{{8L,0xE81EAC1EL,8L,(-1L),(-9L),1L,(-1L)},{0x5DB2E6F5L,5L,(-1L),1L,0xA9947BEEL,8L,6L},{1L,0xFCD9B3F1L,0xE71715B1L,8L,(-1L),(-3L),0xE0961FB2L},{1L,(-3L),0xF4F97EA3L,5L,1L,5L,0xF4F97EA3L}},{{0x5DB2E6F5L,0x5DB2E6F5L,1L,(-9L),(-1L),8L,5L},{(-1L),0xE71715B1L,(-1L),0x8F8B51C9L,8L,0xB75A0C05L,6L},{5L,(-1L),0xFC07FF9CL,0xE81EAC1EL,(-1L),0xE0961FB2L,0xC8A75B7BL},{(-1L),(-1L),(-1L),1L,1L,(-7L),(-3L)}},{{6L,(-4L),0x959CFAEEL,1L,0x384B01D5L,1L,0xB75A0C05L},{0xE0961FB2L,(-4L),8L,0xD4362F8DL,(-1L),(-1L),0xD4362F8DL},{0xF4F97EA3L,(-1L),0xF4F97EA3L,0x384B01D5L,6L,0x6958B0C9L,(-1L)},{(-3L),(-1L),8L,0xE71715B1L,0xFCD9B3F1L,1L,(-2L)}},{{(-9L),0xE71715B1L,0xE0961FB2L,0x5DB2E6F5L,0x94856313L,0x6958B0C9L,(-1L)},{(-5L),0L,0xA9947BEEL,0xF06201F8L,1L,(-1L),(-1L)},{0xF06201F8L,5L,0xD4362F8DL,1L,1L,1L,(-5L)},{(-1L),(-5L),0xD4362F8DL,(-1L),0x5DB2E6F5L,(-7L),0x5DB2E6F5L}},{{0xB75A0C05L,0xA9947BEEL,0xA9947BEEL,0xB75A0C05L,(-1L),0xE0961FB2L,0L},{0xA9947BEEL,0x94856313L,0xE0961FB2L,0L,(-1L),0xB75A0C05L,0x8F8B51C9L},{(-4L),(-3L),8L,0xE66164D3L,0L,8L,0L},{0x384B01D5L,(-1L),0xF4F97EA3L,0x959CFAEEL,(-3L),0xA9947BEEL,0x5DB2E6F5L}},{{8L,0xE81EAC1EL,8L,(-7L),0x8F8B51C9L,5L,(-5L)},{0xFCD9B3F1L,1L,0x959CFAEEL,(-7L),0xF06201F8L,(-1L),(-1L)},{0xD4362F8DL,0x959CFAEEL,(-1L),0x959CFAEEL,0xD4362F8DL,1L,(-1L)},{(-7L),(-1L),0xFC07FF9CL,0xE66164D3L,0xE81EAC1EL,1L,(-2L)}},{{1L,0xC8A75B7BL,(-1L),0L,0xFC07FF9CL,0x384B01D5L,(-1L)},{(-7L),0xE66164D3L,1L,0xB75A0C05L,0x6958B0C9L,0xFCD9B3F1L,0xD4362F8DL},{0xD4362F8DL,6L,0xE66164D3L,(-1L),0L,(-1L),0xB75A0C05L},{0xFCD9B3F1L,8L,(-1L),1L,0L,0x8F8B51C9L,(-3L)}},{{8L,0x6958B0C9L,0xF06201F8L,0xF06201F8L,0x6958B0C9L,8L,0xC8A75B7BL},{0x384B01D5L,0x8F8B51C9L,(-1L),0x5DB2E6F5L,0xFC07FF9CL,(-1L),6L},{(-4L),0x384B01D5L,0x6958B0C9L,0xE71715B1L,0xE81EAC1EL,(-4L),5L},{0xA9947BEEL,0x8F8B51C9L,0xC8A75B7BL,0x384B01D5L,0x5DB2E6F5L,0xF4F97EA3L,0xFC07FF9CL}},{{0xD4362F8DL,1L,(-5L),0x5DB2E6F5L,(-3L),0x94856313L,(-2L)},{0xB75A0C05L,(-1L),1L,1L,0xFCD9B3F1L,0x94856313L,0xE66164D3L},{(-3L),0xF4F97EA3L,5L,1L,5L,0xF4F97EA3L,(-3L)},{0xC8A75B7BL,0xFC07FF9CL,1L,0x94856313L,0xE81EAC1EL,1L,(-1L)}}};
                    int i, j, k;
                    l_739 = ((*l_740) = l_739);
                    for (p_111.f1 = 9; (p_111.f1 >= 0); p_111.f1 -= 1)
                    { /* block id: 309 */
                        int32_t **l_742 = &g_125;
                        uint32_t *l_756 = &g_191;
                        int32_t *l_770 = &g_543[(l_344.f0 + 8)];
                        int32_t *l_771 = &l_551[4];
                        int32_t *l_772 = &l_545;
                        int32_t *l_773 = &l_551[2];
                        int32_t *l_774 = &l_545;
                        int32_t *l_775 = &l_548;
                        int32_t *l_776 = NULL;
                        int32_t *l_777 = NULL;
                        int32_t *l_778 = &g_156;
                        int32_t *l_779 = &l_548;
                        int32_t *l_780 = NULL;
                        int32_t *l_781 = &g_543[1];
                        int32_t *l_782 = &l_495;
                        int32_t *l_784 = NULL;
                        int32_t *l_785 = NULL;
                        int32_t *l_786 = &g_543[(l_344.f0 + 8)];
                        int32_t *l_787[8][8][4] = {{{&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_551[1],NULL,NULL,NULL},{NULL,&l_551[(l_344.f0 + 2)],&g_154,NULL},{&g_154,NULL,&l_783[4],&l_783[4]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],NULL,&l_551[1]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)]},{&g_154,&l_551[1],&g_154,&l_783[4]},{NULL,&l_551[1],NULL,&l_551[(l_344.f0 + 2)]}},{{&l_551[1],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_551[1]},{&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_551[1],NULL,NULL,NULL},{NULL,&l_551[(l_344.f0 + 2)],&g_154,NULL},{&g_154,NULL,&l_783[4],&l_783[4]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],NULL,&l_551[1]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)]},{&g_154,&l_551[1],&g_154,&l_783[4]}},{{NULL,&l_551[1],NULL,&l_551[(l_344.f0 + 2)]},{&l_551[1],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_551[1]},{&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_551[1],NULL,NULL,NULL},{NULL,&l_551[(l_344.f0 + 2)],&g_154,NULL},{&g_154,NULL,&l_783[4],&l_783[4]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],NULL,&l_551[1]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)]}},{{&g_154,&l_551[1],&g_154,&l_783[4]},{NULL,&l_551[1],NULL,&l_551[(l_344.f0 + 2)]},{&l_551[1],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_551[1]},{&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_551[1],NULL,NULL,NULL},{NULL,&l_551[(l_344.f0 + 2)],&g_154,NULL},{&g_154,NULL,&l_783[4],&l_783[4]},{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],NULL,&l_551[1]}},{{&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)]},{&g_154,&l_551[1],&g_154,&l_783[4]},{NULL,&l_551[1],NULL,&l_551[(l_344.f0 + 2)]},{&l_551[1],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_551[1]},{&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_551[1],NULL,NULL,NULL},{NULL,&l_551[(l_344.f0 + 2)],&g_154,NULL},{&g_154,NULL,&l_783[4],&g_543[(l_344.f0 + 8)]}},{{&g_154,&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)]},{&g_154,NULL,&g_543[(l_344.f0 + 8)],&g_154},{&g_543[9],&l_551[(l_344.f0 + 2)],&g_543[9],&g_543[(l_344.f0 + 8)]},{&l_783[4],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&g_154},{&l_551[(l_344.f0 + 2)],NULL,NULL,&l_551[(l_344.f0 + 2)]},{&g_543[9],&g_154,NULL,&g_543[(l_344.f0 + 8)]},{&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)],&l_783[4]},{&l_783[4],NULL,&g_543[9],&l_783[4]}},{{&g_543[9],&l_783[4],&g_543[(l_344.f0 + 8)],&g_543[(l_344.f0 + 8)]},{&g_154,&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)]},{&g_154,NULL,&g_543[(l_344.f0 + 8)],&g_154},{&g_543[9],&l_551[(l_344.f0 + 2)],&g_543[9],&g_543[(l_344.f0 + 8)]},{&l_783[4],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&g_154},{&l_551[(l_344.f0 + 2)],NULL,NULL,&l_551[(l_344.f0 + 2)]},{&g_543[9],&g_154,NULL,&g_543[(l_344.f0 + 8)]},{&l_551[(l_344.f0 + 2)],&l_783[4],&l_551[(l_344.f0 + 2)],&l_783[4]}},{{&l_783[4],NULL,&g_543[9],&l_783[4]},{&g_543[9],&l_783[4],&g_543[(l_344.f0 + 8)],&g_543[(l_344.f0 + 8)]},{&g_154,&g_154,&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)]},{&g_154,NULL,&g_543[(l_344.f0 + 8)],&g_154},{&g_543[9],&l_551[(l_344.f0 + 2)],&g_543[9],&g_543[(l_344.f0 + 8)]},{&l_783[4],&l_551[(l_344.f0 + 2)],&l_551[(l_344.f0 + 2)],&g_154},{&l_551[(l_344.f0 + 2)],NULL,NULL,&l_551[(l_344.f0 + 2)]},{&g_543[9],&g_154,NULL,&g_543[(l_344.f0 + 8)]}}};
                        int i, j, k;
                        g_543[(l_344.f0 + 8)] &= (l_741 != ((*l_742) = &g_673));
                        g_543[0] &= ((((l_628[(g_168 + 7)][l_344.f0][g_168] = l_551[(l_344.f0 + 2)]) , l_668[1]) & ((*g_125) , (safe_add_func_int16_t_s_s(((((safe_sub_func_int16_t_s_s(((((safe_add_func_uint8_t_u_u((safe_mod_func_uint32_t_u_u((safe_add_func_uint16_t_u_u((safe_add_func_uint32_t_u_u(0x91D6AF8DL, l_755)), (((*l_756)--) <= (safe_mod_func_uint8_t_u_u((safe_unary_minus_func_uint16_t_u((p_111.f1 > (safe_add_func_uint32_t_u_u((safe_mul_func_uint16_t_u_u((safe_mod_func_uint32_t_u_u(((*l_505) == ((((*l_505) , (**g_468)) && 0L) ^ (*l_505))), g_651.f1)), l_755)), p_111.f1))))), (-1L)))))), p_112)), 0L)) , l_551[(l_344.f0 + 2)]) < p_111.f1) > 0x7531L), 0xEA4CL)) == g_241) >= 0UL) < p_111.f1), p_111.f1)))) & 0L);
                        (*l_505) |= ((safe_rshift_func_int8_t_s_s(0x3EL, 7)) != l_755);
                        l_794--;
                    }
                    if (p_112)
                    { /* block id: 318 */
                        return l_797;
                    }
                    else
                    { /* block id: 320 */
                        int32_t **l_798[3][10][8] = {{{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,NULL,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,NULL,NULL,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,&l_505,NULL,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,NULL,&l_505,&l_505,NULL,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,NULL,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,NULL,NULL,&l_505}},{{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,NULL,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,NULL,&l_505,&l_505,NULL,&l_505,&l_505,&l_505},{NULL,&l_505,&l_505,&l_505,NULL,&l_505,&l_505,NULL},{&l_505,&l_505,&l_505,&l_505,&l_505,NULL,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,NULL,&l_505,&l_505}},{{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,NULL,&l_505,&l_505,NULL,&l_505,&l_505,&l_505},{NULL,&l_505,&l_505,&l_505,NULL,&l_505,&l_505,NULL},{&l_505,&l_505,&l_505,&l_505,&l_505,NULL,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,NULL,&l_505,&l_505},{&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505,&l_505},{&l_505,&l_505,&l_505,NULL,&l_505,&l_505,&l_505,&l_505},{&l_505,NULL,&l_505,&l_505,NULL,&l_505,&l_505,&l_505}}};
                        int i, j, k;
                        l_799 = &p_112;
                        return g_183;
                    }
                }
                if (p_111.f0)
                    goto lbl_800;
                for (TEMP.f2 = 0; (TEMP.f2 <= 0); TEMP.f2 += 1)
                { /* block id: 328 */
                    if (g_183)
                        break;
                    for (g_154 = 0; (g_154 >= 0); g_154 -= 1)
                    { /* block id: 332 */
                        int32_t *l_802[7][3][10] = {{{&g_334,&l_790,&l_545,&l_612,&l_790,&l_612,&l_791[6][0][2],&g_168,&l_797,&g_168},{NULL,&g_168,NULL,NULL,NULL,&g_168,NULL,&l_797,&l_551[1],&l_495},{&l_783[1],&l_495,&l_789,&l_791[6][0][2],&l_548,&l_789,&l_551[1],NULL,&l_551[1],&l_797}},{{&g_334,&l_495,&g_543[6],&l_790,&l_791[6][0][2],&l_791[3][0][7],NULL,&l_495,&l_612,&l_548},{NULL,&g_168,&l_783[1],&l_791[6][0][2],&l_797,&l_797,&l_551[1],&g_154,&l_790,&l_789},{&l_790,&g_168,&g_47,&l_612,&l_797,&l_612,&l_545,&l_551[1],&g_47,&l_545}},{{&l_551[1],&l_783[2],&g_334,&g_168,&l_797,NULL,&l_783[1],&l_797,&l_612,&l_789},{&l_797,&l_545,&l_790,&l_551[1],&l_797,&g_543[6],&l_791[6][0][2],&g_543[6],&l_797,&l_551[1]},{&l_791[3][0][7],&l_797,&l_791[3][0][7],&g_543[6],&l_551[1],&l_612,&g_47,&l_791[6][0][2],&l_612,&l_612}},{{&l_789,&l_797,NULL,&l_789,&l_551[1],NULL,&l_783[1],&l_791[6][0][2],NULL,NULL},{&l_789,&g_154,&l_791[3][0][7],&l_783[2],&l_612,&l_545,&l_797,&g_543[6],&g_543[6],&l_797},{&g_47,&g_168,&l_790,&l_790,&g_168,&g_47,&l_612,&l_797,&l_612,&l_545}},{{&l_783[2],&l_789,&g_334,&l_783[1],&l_789,&g_168,&l_783[2],&l_551[1],NULL,NULL},{&l_783[2],&l_797,&g_47,&l_551[1],&l_791[3][0][7],&g_47,NULL,&g_154,&l_545,&l_551[1]},{&g_47,NULL,&g_154,&l_545,&l_551[1],&l_545,&g_154,NULL,&g_47,&l_791[3][0][7]}},{{&l_789,&l_789,NULL,&l_551[1],NULL,NULL,&l_551[1],&l_783[2],&g_168,&l_789},{&l_789,&l_545,&g_47,&l_551[1],&l_545,&l_612,&l_797,&l_612,&g_47,&g_168},{&l_791[3][0][7],&l_783[2],&l_612,&l_545,&l_797,&g_543[6],&g_543[6],&l_797,&l_545,&l_612}},{{&l_797,&l_797,&g_168,&l_551[1],NULL,NULL,&l_791[6][0][2],&l_783[1],NULL,&l_551[1]},{&l_551[1],NULL,&l_791[3][0][7],&l_783[1],&l_612,&l_612,&l_791[6][0][2],&g_47,&l_612,&l_551[1]},{&l_790,&l_797,&l_545,&l_790,&l_551[1],&l_797,&g_543[6],&l_791[6][0][2],&g_543[6],&l_797}}};
                        int32_t **l_803 = NULL;
                        int32_t **l_804 = &l_802[3][1][9];
                        int i, j, k;
                        if (l_801)
                            break;
                        (*l_804) = l_802[3][1][1];
                        if (g_77.f3)
                            continue;
                        (*l_804) = &p_112;
                    }
                    (*l_505) ^= ((&g_126 != NULL) , (+0xC084L));
                }
            }
        }
        if ((((safe_mul_func_int8_t_s_s((*l_505), p_112)) != ((safe_sub_func_int32_t_s_s((&g_253 != &g_472), (l_810 , (((safe_mul_func_int16_t_s_s(l_813, (-1L))) , (p_111.f1 && (g_814 == l_816))) ^ l_783[4])))) > l_783[2])) < l_638))
        { /* block id: 342 */
            const int32_t *l_817 = &l_783[4];
            const int32_t **l_818 = NULL;
            uint32_t **l_835 = &g_815;
            union U0 l_837 = {0x1BCFL};
            uint16_t l_838 = 0UL;
            int32_t l_839 = 1L;
            const uint32_t l_840 = 0xF5AAC3AFL;
            l_817 = l_817;
            g_543[6] = ((p_112 && g_673) <= (255UL == ((p_111.f1 = (*l_505)) == (g_335 |= ((safe_mod_func_uint16_t_u_u(((safe_lshift_func_int16_t_s_u((safe_rshift_func_int8_t_s_s(((((*l_505) <= (((safe_mod_func_uint8_t_u_u((((((safe_rshift_func_int16_t_s_s(((safe_div_func_uint8_t_u_u(((safe_sub_func_uint16_t_u_u(((((safe_mod_func_uint16_t_u_u(((&g_815 == (l_836 = l_835)) == ((((l_837 , ((p_112 , l_817) != l_817)) || p_112) , 1L) ^ 65528UL)), (*l_817))) , l_628[4][6][0]) , 0x69E49C32L) != p_112), 0x04F6L)) || (*l_505)), (*g_299))) ^ g_497), l_838)) > g_543[4]) < p_112) > l_839) | (*l_817)), p_112)) >= p_112) && p_112)) ^ l_840) , 0L), 3)), 15)) != (*TEMP2)), p_112)) , 0x68L)))));
        }
        else
        { /* block id: 348 */
            int32_t *l_844 = &l_591;
            int32_t **l_847 = &l_505;
            (*l_505) |= 0x70ADCD18L;
            for (l_602 = (-14); (l_602 >= (-8)); l_602++)
            { /* block id: 352 */
                int16_t *l_843 = &g_241;
                l_845 = ((*g_177) = func_118((*TEMP2), l_843, (*p_113), l_844));
            }
            (*l_847) = (g_673 , l_844);
            (*l_505) = (safe_div_func_int16_t_s_s((((safe_mul_func_int16_t_s_s((((**l_847) >= (**l_847)) & (g_653.f1 != (l_783[2] = ((((p_112 != (safe_lshift_func_uint16_t_u_s((safe_add_func_uint8_t_u_u(((safe_add_func_int32_t_s_s((+((safe_div_func_uint8_t_u_u((7UL > (safe_lshift_func_uint8_t_u_s(((((safe_div_func_uint32_t_u_u((0UL > (((((~((((*l_709) = (0xD230L != (p_111.f0 && (**l_847)))) , (**l_847)) != p_111.f1)) , p_112) , (**l_847)) , (*g_299)) || (-1L))), 0xB8A7021AL)) <= p_112) | p_111.f3) | 0x0884L), 6))), l_628[4][6][0])) & 0x3DE6L)), p_112)) | p_111.f0), (*g_299))), 7))) || g_191) , g_655.f0) != (*g_299))))), (*TEMP2))) <= 0UL) & (**l_847)), (**l_847)));
        }
    }
    else
    { /* block id: 361 */
        uint16_t l_868 = 0xAD27L;
        int32_t **l_877 = &l_505;
        p_112 |= ((safe_mod_func_uint8_t_u_u(l_868, (*g_299))) | (0x7CL >= ((((+((((*l_836) = (*l_836)) == &g_191) & (safe_div_func_int8_t_s_s((safe_mod_func_int32_t_s_s(((2L != l_868) <= ((*l_505) & (((g_336++) != 0x40F60495L) && 0xE728L))), (*l_505))), l_876)))) <= g_543[4]) <= p_111.f1) != 0xB08CL)));
        (*l_877) = &l_495;
    }
    return l_878;
}


/* ------------------------------------------ */
/* 
 */
static union U0  func_114(union U0 * p_115, int16_t * p_116, union U0  p_117)
{ /* block id: 30 */
    int32_t l_186 = 0xD857C4E4L;
    uint32_t *l_209 = &g_183;
    union U0 l_265 = {0x9994L};
    int32_t *l_268 = NULL;
    int32_t *l_269[1];
    uint8_t *l_293 = NULL;
    uint8_t *l_294 = NULL;
    uint8_t *l_295[10][8] = {{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67},{&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67,&g_67}};
    uint32_t l_296 = 0x776D9862L;
    uint16_t l_297 = 0x66F1L;
    uint32_t l_298 = 0x4CEE256FL;
    int32_t l_309 = 1L;
    union U0 l_312 = {0xA3D5L};
    uint32_t l_314 = 0x9CB57D1AL;
    uint32_t l_333 = 0x5134EBF0L;
    int i, j;
    for (i = 0; i < 1; i++)
        l_269[i] = &g_168;
    for (p_117.f0 = 0; (p_117.f0 <= 0); p_117.f0 += 1)
    { /* block id: 33 */
        int32_t *l_172 = NULL;
        int32_t **l_171 = &l_172;
        union U0 l_188 = {0xF061L};
        (*l_171) = &g_156;
        for (TEMP.f0 = 0; (TEMP.f0 <= 0); TEMP.f0 += 1)
        { /* block id: 37 */
            int32_t l_187 = 0x9CF3F9EAL;
            union U0 l_232 = {1UL};
            uint32_t *l_243 = &g_191;
            uint16_t l_258 = 0x481CL;
            for (g_126 = 0; (g_126 >= 0); g_126 -= 1)
            { /* block id: 40 */
                uint32_t *l_182 = &g_183;
                uint32_t *l_190 = &g_191;
                uint32_t *l_198 = &g_199;
                const int32_t l_204 = (-1L);
                (*l_172) = (safe_add_func_int32_t_s_s((safe_mod_func_uint8_t_u_u((g_177 == NULL), (l_187 = (safe_rshift_func_uint16_t_u_s((~(0x2EC25503L != (((*l_182) ^= TEMP.f3) , ((safe_mul_func_int8_t_s_s(0x72L, (g_156 >= (((1L && p_117.f0) < l_186) > 0xBCBFL)))) , g_18[0][4][7])))), 0))))), 0x4AF1E809L));
                if (p_117.f3)
                    continue;
                if (((&g_183 == (l_188 , ((*p_115) , (((0x7B1B4A57L >= ((~(--(*l_190))) ^ (safe_rshift_func_uint8_t_u_u((safe_sub_func_uint32_t_u_u(((*l_198) = p_117.f1), (g_47 , (((safe_add_func_uint32_t_u_u((safe_mod_func_uint8_t_u_u((l_204 && (g_156 , (safe_sub_func_int16_t_s_s(((safe_lshift_func_int16_t_s_s(1L, 8)) , 4L), l_187)))), p_117.f0)), 0x8FE46327L)) ^ 1L) , 1UL)))), 5)))) <= 0xDE0C07D6L) , l_209)))) ^ p_117.f3))
                { /* block id: 47 */
                    uint16_t l_215[9][8] = {{0x18D9L,0x5F6DL,0UL,0x7C06L,65533UL,1UL,5UL,65527UL},{4UL,1UL,0UL,0x1BD5L,0xF617L,0x18D9L,0x18D9L,0xF617L},{65533UL,4UL,4UL,65533UL,0xEC97L,65526UL,65531UL,5UL},{0x1BD5L,0UL,1UL,4UL,65526UL,0UL,0UL,0x7C06L},{0x7C06L,0UL,0x5F6DL,0x18D9L,1UL,65526UL,1UL,0x18D9L},{65527UL,4UL,65527UL,0x3A28L,0x4D7DL,0x18D9L,65533UL,1UL},{0xEC97L,1UL,0x1BD5L,0x7C22L,4UL,1UL,0x4D7DL,0UL},{0xEC97L,0x5F6DL,1UL,65533UL,0x4D7DL,0x4D7DL,65533UL,1UL},{65527UL,65527UL,0UL,5UL,1UL,0x5F6DL,0UL,65531UL}};
                    uint8_t *l_223 = &g_67;
                    uint8_t *l_237 = &g_166;
                    int16_t *l_238 = &g_239[0];
                    int16_t *l_240 = &g_241;
                    int32_t l_242[7] = {0x32BA1A25L,0x211E9822L,0x32BA1A25L,0x32BA1A25L,0x211E9822L,0x32BA1A25L,0x32BA1A25L};
                    int i, j, k;
                    if (((((((((safe_sub_func_uint32_t_u_u((safe_sub_func_uint8_t_u_u((+0x682653F3L), l_215[0][7])), (p_117.f0 || (safe_lshift_func_uint16_t_u_s((safe_rshift_func_uint16_t_u_u(((+((safe_rshift_func_uint8_t_u_s(((*l_223) ^= 0x1DL), 6)) || (((*l_190) &= (safe_mul_func_uint16_t_u_u(TEMP.f3, (safe_rshift_func_int8_t_s_s(0x4FL, (safe_mul_func_int16_t_s_s(((*l_240) &= ((*l_238) = ((-8L) || ((safe_sub_func_uint8_t_u_u(((*l_237) = (((((l_232 , (g_18[g_126][(TEMP.f0 + 4)][(TEMP.f0 + 2)] ^= (safe_mul_func_int8_t_s_s(((--(*l_223)) || (p_117.f3 != l_204)), p_117.f1)))) < TEMP.f3) == TEMP.f1) ^ p_117.f0) || p_117.f1)), g_124)) > 9L)))), TEMP.f1))))))) , (*l_172)))) || 4294967287UL), p_117.f1)), l_242[0]))))) , p_117.f3) , l_232.f1) , p_117.f3) & p_117.f3) <= p_117.f3) ^ 0x4A3BL) <= l_186))
                    { /* block id: 55 */
                        uint32_t **l_244 = &l_209;
                        uint32_t **l_245 = &l_182;
                        uint32_t *l_247 = &g_183;
                        uint32_t **l_246 = &l_247;
                        uint16_t *l_248 = &l_232.f0;
                        (*l_172) = (3L | ((NULL == l_243) && ((((*l_248) |= ((NULL != &g_183) > (((*l_245) = ((*l_244) = &g_183)) == ((*l_246) = NULL)))) && (safe_mod_func_uint8_t_u_u(g_156, (((safe_sub_func_uint16_t_u_u((g_239[0] != l_186), g_124)) <= p_117.f0) || (*l_172))))) <= 0x1794L)));
                        (**l_171) = (((*l_238) ^= (p_117.f1 == g_67)) < ((g_253 != g_253) ^ 0x7CL));
                    }
                    else
                    { /* block id: 63 */
                        uint16_t *l_262 = NULL;
                        uint16_t *l_263 = NULL;
                        uint16_t *l_264 = &l_215[3][7];
                        (*l_171) = ((((*l_240) = (safe_div_func_uint8_t_u_u((safe_div_func_uint32_t_u_u(0x0FF70A89L, (l_258 = l_204))), (~((safe_rshift_func_uint16_t_u_u(((*l_264) = 65526UL), 8)) & g_18[0][3][2]))))) < 65526UL) , &g_47);
                        g_168 |= ((0x0AL == (g_166 = 246UL)) >= ((l_188 , 6L) , l_186));
                    }
                }
                else
                { /* block id: 71 */
                    return (*p_115);
                }
                if (l_232.f0)
                { /* block id: 74 */
                    return l_265;
                }
                else
                { /* block id: 76 */
                    int32_t *l_266 = &g_154;
                    int32_t **l_267 = &l_266;
                    (*l_267) = ((*l_171) = l_266);
                }
            }
        }
    }
    g_154 ^= (l_265.f0 , ((*g_125) , p_117.f1));
    if ((safe_mod_func_int16_t_s_s((safe_mod_func_int8_t_s_s((safe_mod_func_int16_t_s_s((l_298 = (safe_lshift_func_int16_t_s_s((safe_unary_minus_func_uint8_t_u(((safe_rshift_func_uint8_t_u_s((safe_div_func_int8_t_s_s((safe_unary_minus_func_uint16_t_u((0x6CL >= (p_117.f1 >= (safe_rshift_func_int16_t_s_u((safe_div_func_uint32_t_u_u((safe_lshift_func_uint16_t_u_u(p_117.f0, (safe_add_func_uint16_t_u_u((!((g_67 &= (NULL == &g_166)) | 2UL)), (((((NULL != (int8_t*) l_295[0][6]) && (g_154 = (((((l_296 <= g_18[0][4][7]) || p_117.f3) & p_117.f1) != g_18[0][1][3]) >= g_77.f3))) ^ g_156) , 7UL) , l_297))))), g_77.f0)), 15)))))), g_166)), p_117.f1)) ^ p_117.f1))), g_183))), g_165)), g_77.f1)), g_77.f0)))
    { /* block id: 87 */
        int8_t l_300 = 0x07L;
        const int32_t *l_301 = &g_156;
        const int32_t **l_302 = &l_301;
        l_300 = ((g_299 = g_299) == (int8_t*) l_294);
        (*l_302) = l_301;
        return (*p_115);
    }
    else
    { /* block id: 92 */
        int32_t *l_303[1][8] = {{&g_154,&g_154,&g_156,&g_154,&g_154,&g_156,&g_154,&g_154}};
        int32_t **l_304 = &l_303[0][7];
        uint16_t l_313 = 0xA50DL;
        int8_t *l_317[1][6][2] = {{{&g_165,&g_165},{&g_165,&g_165},{&g_165,&g_165},{&g_165,&g_165},{&g_165,&g_165},{&g_165,&g_165}}};
        int i, j, k;
        (*l_304) = l_303[0][5];
        g_168 = (safe_lshift_func_int8_t_s_u((safe_mod_func_uint8_t_u_u((((l_309 , 0L) != (safe_sub_func_int32_t_s_s((((l_312 , l_313) , (l_314 <= (((safe_rshift_func_int8_t_s_s((g_165 = (*g_299)), (safe_sub_func_uint32_t_u_u(((l_303[0][2] == l_269[0]) == ((safe_rshift_func_int16_t_s_u((((safe_unary_minus_func_uint32_t_u((((safe_div_func_int32_t_s_s(((safe_mod_func_uint16_t_u_u((((safe_rshift_func_int8_t_s_s(((safe_rshift_func_uint8_t_u_s(((**l_304) = (safe_mod_func_int32_t_s_s(0L, (-1L)))), (*g_299))) ^ 0x2B3A501EL), 7)) <= 0x80L) != (-1L)), 0x1429L)) , TEMP.f3), g_18[0][4][7])) && 8L) && g_124))) & g_126) != 1L), 2)) , 0x7288L)), 0L)))) , g_156) != (-1L)))) || (**l_304)), l_333))) < g_77.f1), (*g_299))), g_18[0][4][7]));
    }
    g_336--;
    return l_265;
}


/* ------------------------------------------ */
/* 
 * reads : g_126 g_154 g_47 g_77.f3 g_124 g_156 g_166 g_168 g_239 g_241
 * writes: g_18 g_154 g_156 g_165 g_168
 */
static union U0 * func_118(uint16_t  p_119, int16_t * p_120, union U0 * p_121, int32_t * p_122)
{ /* block id: 21 */
    int8_t l_133 = (-1L);
    int16_t *l_142 = NULL;
    int16_t *l_143[10] = {&g_18[0][1][1],&g_18[0][3][4],&g_18[0][4][7],&g_18[0][4][7],&g_18[0][3][4],&g_18[0][1][1],&g_18[0][3][4],&g_18[0][4][7],&g_18[0][4][7],&g_18[0][3][4]};
    int32_t l_144 = (-5L);
    int32_t *l_153 = &g_154;
    int32_t *l_155 = &g_156;
    int8_t *l_162 = NULL;
    int8_t *l_163 = NULL;
    int8_t *l_164 = &g_165;
    int32_t *l_167 = &g_168;
    int i;
    (*l_167) ^= (safe_mod_func_uint8_t_u_u(((safe_mul_func_int8_t_s_s(g_126, 1UL)) != ((safe_sub_func_uint8_t_u_u(((l_133 ^ ((safe_sub_func_int16_t_s_s((safe_div_func_int16_t_s_s(((safe_div_func_int8_t_s_s(((safe_sub_func_int16_t_s_s((l_144 |= (g_18[0][4][7] = l_133)), (safe_div_func_uint16_t_u_u((safe_add_func_uint8_t_u_u((((safe_add_func_uint8_t_u_u(8UL, (((*l_164) = ((safe_div_func_int32_t_s_s((((*l_155) = ((*l_153) = 0x4290833CL)) && (((*l_153) || ((((safe_mul_func_uint8_t_u_u(0x84L, (!((safe_lshift_func_uint8_t_u_u((((*l_153) &= 4L) ^ p_119), 2)) | g_47)))) > g_77.f3) , p_119) == (*p_120))) & p_119)), p_119)) , g_124)) , (*l_153)))) | 0L) != 0x1944L), 0x46L)), 0x8B49L)))) <= g_77.f3), 1UL)) & 1L), (*p_120))), 0x617CL)) , 0xCDAAD4FDL)) == p_119), g_47)) || (*l_155))), g_166));
    return &g_77;
}




/* ---------------------------------------- */
int main (int argc, char* argv[])
{
    int i, j, k;
    int print_hash_value = 0;
    if (argc == 2 && strcmp(argv[1], "1") == 0) print_hash_value = 1;
    platform_main_begin();
    crc32_gentab();
    func_1();
    transparent_crc(g_170.f0, "g_170.f0", print_hash_value);
    platform_main_end(crc32_context ^ 0xFFFFFFFFUL, print_hash_value);
    return 0;
}

/************************ statistics *************************
XXX max struct depth: 0
breakdown:
   depth: 0, occurrence: 1391
XXX total union variables: 53

XXX max expression depth: 51
breakdown:
   depth: 1, occurrence: 398
   depth: 2, occurrence: 105
   depth: 3, occurrence: 12
   depth: 4, occurrence: 4
   depth: 6, occurrence: 5
   depth: 7, occurrence: 1
   depth: 10, occurrence: 4
   depth: 11, occurrence: 1
   depth: 12, occurrence: 2
   depth: 13, occurrence: 1
   depth: 14, occurrence: 2
   depth: 15, occurrence: 1
   depth: 16, occurrence: 1
   depth: 17, occurrence: 3
   depth: 18, occurrence: 5
   depth: 19, occurrence: 2
   depth: 20, occurrence: 6
   depth: 21, occurrence: 4
   depth: 22, occurrence: 2
   depth: 23, occurrence: 7
   depth: 24, occurrence: 3
   depth: 25, occurrence: 2
   depth: 26, occurrence: 4
   depth: 27, occurrence: 2
   depth: 28, occurrence: 7
   depth: 29, occurrence: 4
   depth: 30, occurrence: 1
   depth: 31, occurrence: 1
   depth: 33, occurrence: 1
   depth: 34, occurrence: 5
   depth: 35, occurrence: 1
   depth: 36, occurrence: 2
   depth: 38, occurrence: 1
   depth: 39, occurrence: 1
   depth: 40, occurrence: 1
   depth: 41, occurrence: 1
   depth: 44, occurrence: 1
   depth: 51, occurrence: 1

XXX total number of pointers: 1098

XXX times a variable address is taken: 2718
XXX times a pointer is dereferenced on RHS: 967
breakdown:
   depth: 1, occurrence: 737
   depth: 2, occurrence: 197
   depth: 3, occurrence: 31
   depth: 4, occurrence: 2
XXX times a pointer is dereferenced on LHS: 688
breakdown:
   depth: 1, occurrence: 599
   depth: 2, occurrence: 72
   depth: 3, occurrence: 14
   depth: 4, occurrence: 1
   depth: 5, occurrence: 2
XXX times a pointer is compared with null: 84
XXX times a pointer is compared with address of another variable: 26
XXX times a pointer is compared with another pointer: 39
XXX times a pointer is qualified to be dereferenced: 19315

XXX max dereference level: 6
breakdown:
   level: 0, occurrence: 0
   level: 1, occurrence: 5174
   level: 2, occurrence: 1121
   level: 3, occurrence: 226
   level: 4, occurrence: 96
   level: 5, occurrence: 44
   level: 6, occurrence: 30
XXX number of pointers point to pointers: 508
XXX number of pointers point to scalars: 551
XXX number of pointers point to structs: 0
XXX percent of pointers has null in alias set: 30.1
XXX average alias set size: 1.54

XXX times a non-volatile is read: 5005
XXX times a non-volatile is write: 2231
XXX times a volatile is read: 0
XXX    times read thru a pointer: 0
XXX times a volatile is write: 0
XXX    times written thru a pointer: 0
XXX times a volatile is available for access: 0
XXX percentage of non-volatile access: 100

XXX forward jumps: 3
XXX backward jumps: 16

XXX stmts: 404
XXX max block depth: 5
breakdown:
   depth: 0, occurrence: 47
   depth: 1, occurrence: 51
   depth: 2, occurrence: 70
   depth: 3, occurrence: 71
   depth: 4, occurrence: 80
   depth: 5, occurrence: 85

XXX percentage a fresh-made variable is used: 15.2
XXX percentage an existing variable is used: 84.8
********************* end of statistics **********************/


// python /home/alon/Dev/emscripten/emcc -Oz --llvm-opts 1 newfail_27643_1.cpp -I /home/alon/Dev/csmith/runtime -s ALLOW_MEMORY_GROWTH=1 -s MAIN_MODULE=1 -s EMTERPRETIFY=1 --memory-init-file 0 -s MEM_INIT_METHOD=2

