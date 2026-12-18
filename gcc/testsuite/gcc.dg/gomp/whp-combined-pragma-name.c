/* { dg-do compile } */
/* { dg-options "-fopenmp" } */

/* Keep the entire combined directive name in clause diagnostics.  */
void
f (int *a)
{
#pragma omp target teams distribute parallel for simd ordered /* { dg-error "ordered.*is not valid for.*#pragma omp target teams distribute parallel for simd" } */
  for (int i = 0; i < 8; ++i)
    a[i] = i;
#pragma omp parallel for simd device(0) /* { dg-error "device.*is not valid for.*#pragma omp parallel for simd" } */
  for (int i = 0; i < 8; ++i)
    a[i] = i;
}

/* Keep the full directive name when the required loop construct is absent.  */
void
missing_for (void)
{
#pragma omp target teams distribute parallel /* { dg-error "expected.*for.*after.*#pragma omp target teams distribute parallel" } */
  ;
}
