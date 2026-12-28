#ifndef STDAFX_H
#define STDAFX_H

#if !defined(UINT32_MAX)
	#define UINT32_MAX (4294967295U)
#endif
#if !defined(UINT16_MAX)
	#define UINT16_MAX (65535U)
#endif
#if !defined(UINT8_MAX)
	#define UINT8_MAX  (255)
#endif

typedef unsigned long size_t;

typedef unsigned char byte;

	typedef unsigned int uint;

	typedef unsigned char    uint8;
	typedef   signed char     int8;
	typedef unsigned short   uint16;
	typedef   signed short    int16;
	typedef unsigned int     uint32;
	typedef   signed int      int32;

#define lengthof(x) (sizeof(x) / sizeof(x[0]))
#define cpp_offsetof(s, m)   (((size_t)&reinterpret_cast<const volatile char&>((((s*)(char*)8)->m))) - 8)
#define cpp_sizeof(base, variable) (sizeof(((base*)8)->variable))

#if defined(MAX_PATH)
	/* It's already defined, no need to override */
#elif defined(PATH_MAX) && PATH_MAX > 0
	/* Use the value from PATH_MAX, if it exists */
	#define MAX_PATH PATH_MAX
#else
	/* If all else fails, hardcode something :( */
	#define MAX_PATH 260
#endif

#endif /* STDAFX_H */
