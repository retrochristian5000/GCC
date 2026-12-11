#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Verify that GCC runtime libraries retain the compiler -c/-o probe.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
for lib in libgfortran libquadmath libffi libvtv; do
    grep -q '^AC_PROG_CC$' "$root/$lib/configure.ac"
    grep -q '^AM_INIT_AUTOMAKE' "$root/$lib/configure.ac"
    if grep -q '^AM_PROG_CC_C_O' "$root/$lib/configure.ac"; then
        echo "Redundant AM_PROG_CC_C_O in $lib" >&2
        exit 1
    fi
    # The checked-in Automake 1.15.1 macro bundle attaches the test
    # to AC_PROG_CC and defines the old entry point as AC_REQUIRE only.
    grep -Fq '[_AM_PROG_CC_C_O' "$root/$lib/aclocal.m4"
    grep -Fq 'AC_DEFUN_ONCE([AM_PROG_CC_C_O], [AC_REQUIRE([AC_PROG_CC])])' \
        "$root/$lib/aclocal.m4"
    grep -q 'understands -c and -o together' "$root/$lib/configure"
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
trap 'exit 1' HUP INT TERM
cd "$tmp"
cat > configure.ac <<'EOF'
AC_INIT([cc-probe], [1.0])
AM_INIT_AUTOMAKE([foreign])
AC_PROG_CC
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
EOF
printf '%s\n' 'bin_PROGRAMS = probe' 'probe_SOURCES = probe.c' > Makefile.am
printf '%s\n' 'int main (void) { return 0; }' > probe.c
"${AUTORECONF:-autoreconf}" -fi
./configure > configure.out
grep -q 'understands -c and -o together' configure.out
"${MAKE:-make}"
test -f probe || test -f probe.exe
printf '%s\n' 'Automake compiler probe regression passed'
