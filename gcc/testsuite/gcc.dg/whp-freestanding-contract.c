/* { dg-do compile } */
/* { dg-options "-std=gnu11 -Os -ffreestanding -Wall -Wextra -Werror -fdump-tree-optimized" } */

/* Freestanding C does not assume that the unprefixed library name has
   standard semantics.  Explicit builtins remain available.  */
#if !defined (__STDC_HOSTED__) || __STDC_HOSTED__ != 0
#error expected freestanding C
#endif

extern __SIZE_TYPE__ strlen (const char *);

__SIZE_TYPE__
firmware_strlen (void)
{
  return strlen ("abc");
}

_Static_assert (__builtin_strlen ("abc") == 3,
                "explicit builtin must remain usable");

/* An implementation-defined entry point need not return int.  */
void
main (void)
{
}

/* { dg-final { scan-tree-dump {strlen \("abc"\)} "optimized" } } */
