/* { dg-do compile } */
/* { dg-options "-fopenacc" } */

/* Diagnose the directive with its complete name.  */
void
f (int *a)
{
#pragma acc loop num_gangs(2) /* { dg-error "num_gangs.*is not valid for.*#pragma acc loop" } */
  for (int i = 0; i < 8; ++i)
    a[i] = i;
}
