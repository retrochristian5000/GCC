/* { dg-do compile } */
/* { dg-options "-std=gnu11 -Os" } */

/* Correcting the element count must not allow invalid indices.  */
static const __CHAR16_TYPE__ a = u"a"[2]; /* { dg-error "initializer element is not constant" } */
static const __CHAR32_TYPE__ b = U"a"[-1]; /* { dg-error "initializer element is not constant" } */
