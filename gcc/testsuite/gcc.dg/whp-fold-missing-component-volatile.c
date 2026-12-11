/* { dg-do compile } */
/* { dg-options "-std=gnu11 -Os" } */

/* An inactive union member is not an omitted record field.  */
union value { unsigned char tag; unsigned short offset; };
static const union value u = { .tag = 7 };
static const unsigned short other = u.offset; /* { dg-error "initializer element is not constant" } */

/* A volatile member must not be treated as a constant zero.  */
struct record { unsigned char tag; volatile unsigned short offset; };
static const struct record r = { .tag = 7 };
static const unsigned short reg = r.offset; /* { dg-error "initializer element is not constant" } */
