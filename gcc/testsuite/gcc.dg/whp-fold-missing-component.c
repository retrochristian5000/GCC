/* { dg-do run } */
/* { dg-options "-std=gnu11 -Os" } */

/* Keep explicit and implicitly zeroed integral fields distinct, including
   unaligned packed fields and bit-fields.  */
struct __attribute__((packed)) record
{
  unsigned char tag;
  unsigned short offset;
  unsigned int length;
  unsigned int flags : 3;
};

static const struct record descriptor = { .tag = 7 };
static const unsigned char tag = descriptor.tag;
static const unsigned short offset = descriptor.offset;
static const unsigned int length = descriptor.length;
static const unsigned int flags = descriptor.flags;

static volatile struct record regs;
static unsigned int calls;

static volatile struct record *
get_regs (void)
{
  ++calls;
  return &regs;
}

int
main (void)
{
  if (tag != 7 || offset != 0 || length != 0 || flags != 0)
    __builtin_abort ();
  regs.offset = 123;
  if (get_regs ()->offset != 123 || calls != 1)
    __builtin_abort ();
  regs.offset = 456;
  if (get_regs ()->offset != 456 || calls != 2)
    __builtin_abort ();
  return 0;
}
