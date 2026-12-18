! { dg-do run }
! { dg-options "-fno-range-check -O0" }
! { dg-add-options ieee }

! The expressions are parameters so the Fortran front end must fold them.
program test_complex_nan_compare
  implicit none
  real, parameter :: nan = 0.0 / 0.0
  complex, parameter :: real_nan = cmplx(nan, 0.0)
  complex, parameter :: imag_nan = cmplx(1.0, nan)
  logical, parameter :: test_eq = real_nan == cmplx(0.0, 0.0)
  logical, parameter :: test_ne = imag_nan /= cmplx(1.0, 0.0)
  logical, parameter :: self_eq = real_nan == real_nan
  logical, parameter :: signed_zero_eq = cmplx(-0.0, 1.0) == cmplx(0.0, 1.0)
  integer, parameter :: pos(1) = findloc([real_nan, cmplx(0.0, 0.0)], cmplx(0.0, 0.0))

  if (test_eq) stop 1
  if (.not. test_ne) stop 2
  if (self_eq) stop 3
  if (.not. signed_zero_eq) stop 4
  if (pos(1) /= 2) stop 5
end program
