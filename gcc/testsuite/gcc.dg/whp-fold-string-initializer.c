/* { dg-do run } */
/* { dg-options "-std=gnu11 -Os" } */

/* The last element and terminating zero of a multibyte string are
   valid initializer operands, just as for an ordinary string.  */
static const __WCHAR_TYPE__ w[] = { L"abcd"[3], L"abcd"[4], L"a"[0] };
static const __CHAR16_TYPE__ u[] = { u"abcd"[3], u"abcd"[4], u"a"[0] };
static const __CHAR32_TYPE__ v[] = { U"abcd"[3], U"abcd"[4], U"a"[0] };
static const char c[] = { "abcd"[3], "abcd"[4], "a"[0] };

int
main (void)
{
  if (w[0] != L'd' || w[1] != 0 || w[2] != L'a'
      || u[0] != u'd' || u[1] != 0 || u[2] != u'a'
      || v[0] != U'd' || v[1] != 0 || v[2] != U'a'
      || c[0] != 'd' || c[1] != 0 || c[2] != 'a')
    __builtin_abort ();
  return 0;
}
