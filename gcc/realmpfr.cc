/* Conversion routines from GCC internal float representation to MPFR.
   Copyright (C) 2010-2026 Free Software Foundation, Inc.

   This file is part of GCC.

   GCC is free software; you can redistribute it and/or modify it under
   the terms of the GNU General Public License as published by the Free
   Software Foundation; either version 3, or (at your option) any later
   version.

   GCC is distributed in the hope that it will be useful, but WITHOUT ANY
   WARRANTY; without even the implied warranty of MERCHANTABILITY or
   FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License
   for more details.

   You should have received a copy of the GNU General Public License
   along with GCC; see the file COPYING3.  If not see
   <http://www.gnu.org/licenses/>.  */

#include "config.h"
#include "system.h"
#include "coretypes.h"
#include "tree.h"
#include "realmpfr.h"
#include "stor-layout.h"

/* Convert from REAL_VALUE_TYPE to MPFR.  The caller is responsible
   for initializing and clearing the MPFR parameter.  */

void
mpfr_from_real (mpfr_ptr m, const REAL_VALUE_TYPE *r, mpfr_rnd_t rndmode)
{
  /* We use a string as an intermediate type.  */
  char buf[128];
  int ret;

  /* Take care of Infinity and NaN.  */
  if (r->cl == rvc_inf)
    {
      mpfr_set_inf (m, r->sign == 1 ? -1 : 1);
      return;
    }

  if (r->cl == rvc_nan)
    {
      mpfr_set_nan (m);
      return;
    }

  real_to_hexadecimal (buf, r, sizeof (buf), 0, 1);
  /* mpfr_set_str() parses hexadecimal floats from strings in the same
     format that GCC will output them.  Nothing extra is needed.  */
  ret = mpfr_set_str (m, buf, 16, rndmode);
  gcc_assert (ret == 0);
}

/* Convert from MPFR to REAL_VALUE_TYPE, for a given format FORMAT and
   rounding mode RNDMODE.  FORMAT is only relevant if M is a NaN.  */

void
real_from_mpfr (REAL_VALUE_TYPE *r, mpfr_srcptr m, const real_format *format,
		mpfr_rnd_t rndmode)
{
  /* We use a string as an intermediate type.  */
  char digits[128], buf[160];
  mpfr_exp_t exp;

  /* Take care of Infinity and NaN.  */
  if (mpfr_inf_p (m))
    {
      *r = dconstinf;
      if (mpfr_sgn (m) < 0)
	*r = real_value_negate (r);
      return;
    }

  if (mpfr_nan_p (m))
    {
      real_nan (r, "", 1, format);
      return;
    }

  /* With N == 0, base 16 needs at most ceil(P / 4) + 1
     digits for precision P, plus a sign and a terminating NUL.
     Use caller-owned storage in the common case without requiring
     mpfr_get_str_ndigits from newer MPFR versions.  */
  const mpfr_prec_t stack_precision = 4 * (sizeof (digits) - 3);
  char *rstr = mpfr_get_str (mpfr_get_prec (m) <= stack_precision
			    ? digits : NULL, &exp, 16, 0, m, rndmode);
  gcc_assert (rstr != NULL);

  /* REAL_VALUE_ATOF expects a binary exponent.  Saturate an exponent
     outside its representable range before multiplying or narrowing.
     The parser then handles overflow or underflow with the same sign.  */
  int binary_exp;
  if (exp > MAX_EXP / 4)
    binary_exp = MAX_EXP + 1;
  else if (exp < -(MAX_EXP / 4))
    binary_exp = -MAX_EXP - 1;
  else
    binary_exp = (int) exp * 4;

  size_t length = strlen (rstr) + 32;
  char *text = length <= sizeof (buf) ? buf : XNEWVEC (char, length);
  int n;
  if (rstr[0] == '-')
    n = snprintf (text, length, "-0x.%sp%d", rstr + 1, binary_exp);
  else
    n = snprintf (text, length, "0x.%sp%d", rstr, binary_exp);
  gcc_assert (n >= 0 && (size_t) n < length);

  if (rstr != digits)
    mpfr_free_str (rstr);

  real_from_string (r, text);
  if (text != buf)
    XDELETEVEC (text);
}

/* Convert from MPFR to REAL_VALUE_TYPE, for a given type TYPE and rounding
   mode RNDMODE.  TYPE is only relevant if M is a NaN.  */

void
real_from_mpfr (REAL_VALUE_TYPE *r, mpfr_srcptr m, tree type,
		mpfr_rnd_t rndmode)
{
  real_from_mpfr (r, m, type ? REAL_MODE_FORMAT (TYPE_MODE (type)) : NULL,
		  rndmode);
}

