#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Compare legacy and modern libgo initialization using installed Autotools.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
source_file=$root/libgo/configure.ac
for macro in 'AC_CONFIG_HEADERS([config.h])' AC_CANONICAL_TARGET \
    LT_PATH_LD 'LT_INIT([dlopen])' \
    'AS_HELP_STRING([--enable-version-specific-runtime-libs],'; do
    grep -Fq "$macro" "$source_file"
done
if grep -Eq '^[[:space:]]*(AC_CONFIG_HEADER|AC_CANONICAL_SYSTEM|AC_PROG_LD|AC_PROG_RANLIB|AC_LIBTOOL_DLOPEN|AM_PROG_LIBTOOL|AC_HELP_STRING)([^[:alnum:]_]|$)' "$source_file"; then
    echo "Obsolete libgo initialization macro found" >&2
    exit 1
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
trap 'exit 1' HUP INT TERM
cd "$tmp"
cat > configure.ac <<'EOF'
AC_INIT([libgo-probe], [1.0])
AC_CONFIG_HEADER([config.h])
AC_CANONICAL_SYSTEM
AM_INIT_AUTOMAKE([foreign])
AC_PROG_CC
AC_PROG_LD
AC_PROG_RANLIB
AC_LIBTOOL_DLOPEN
AM_PROG_LIBTOOL
AC_ARG_ENABLE([version-specific-runtime-libs], [AC_HELP_STRING([--enable-version-specific-runtime-libs], [Use version-specific runtime directories])])
AC_SUBST([enable_dlopen])
AC_SUBST([enable_shared])
AC_SUBST([enable_static])
AC_CONFIG_FILES([Makefile routing])
AC_OUTPUT
EOF
printf '%s\n' 'lib_LTLIBRARIES = libprobe.la' \
    'libprobe_la_SOURCES = probe.c' > Makefile.am
printf '%s\n' 'int probe(void) { return 42; }' > probe.c
printf '%s\n' 'build=@build@' 'host=@host@' 'target=@target@' \
    'LD=@LD@' 'dlopen=@enable_dlopen@' 'shared=@enable_shared@' \
    'static=@enable_static@' > routing.in
snapshot()
{
    ./libtool --config | grep -E '^(LD|RANLIB|build|host|enable_shared|enable_static|dlopen_support|dlopen_self|dlopen_self_static)='
}
"${AUTORECONF:-autoreconf}" -fi
./configure
cp routing old.routing
cp config.h old.config.h
snapshot > old.ltconfig
"${MAKE:-make}"
test -f libprobe.la
"${MAKE:-make}" distclean
sed -e 's/AC_CONFIG_HEADER(/AC_CONFIG_HEADERS(/' \
    -e 's/^AC_CANONICAL_SYSTEM$/AC_CANONICAL_TARGET/' \
    -e 's/^AC_PROG_LD$/LT_PATH_LD/' \
    -e '/^AC_PROG_RANLIB$/d' \
    -e '/^AC_LIBTOOL_DLOPEN$/d' \
    -e 's/^AM_PROG_LIBTOOL$/LT_INIT([dlopen])/' \
    -e 's/AC_HELP_STRING(/AS_HELP_STRING(/' configure.ac > configure.new
mv configure.new configure.ac
"${AUTORECONF:-autoreconf}" -fi
./configure
snapshot > new.ltconfig
cmp old.routing routing
cmp old.config.h config.h
cmp old.ltconfig new.ltconfig
"${MAKE:-make}"
test -f libprobe.la
printf '%s\n' 'libgo initialization equivalence regression passed'
