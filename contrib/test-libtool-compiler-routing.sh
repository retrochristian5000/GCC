#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Exercise the recursive Libtool compiler boundary without building GCC.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
trap 'exit 1' HUP INT TERM
for source in Makefile.tpl Makefile.in; do
    # Extract the actual export recipes, omitting configure's conditionals.
    awk '
        /^(BUILD_EXPORTS|BASE_TARGET_EXPORTS|POSTSTAGE1_HOST_EXPORTS) = / {
            active=1
        }
        active && /^@/ { next }
        active { print; if ($0 !~ /\\$/) active=0 }
    ' "$root/$source" > "$tmp/Makefile"
    cat >> "$tmp/Makefile" <<'MAKE'
BASE_EXPORTS =
HOST_EXPORTS = CC=host-cc; export CC;
SHELL = /bin/sh
RPATH_ENVVAR = LD_LIBRARY_PATH
CC_FOR_BUILD = build-cc
CFLAGS_FOR_BUILD = -DBUILD
CC_FOR_TARGET = target-cc
CFLAGS_FOR_TARGET = -DTARGET
HOST_SUBDIR = host
build:
	@$(BUILD_EXPORTS) test "$${LTCC+set}$${LTCFLAGS+set}" = "" && test "$$CC" = build-cc && test "$$CFLAGS" = -DBUILD
target:
	@$(BASE_TARGET_EXPORTS) test "$${LTCC+set}$${LTCFLAGS+set}" = "" && test "$$CC" = "target-cc  " && test "$$CFLAGS" = -DTARGET
later:
	@$(POSTSTAGE1_HOST_EXPORTS) test "$${LTCC+set}$${LTCFLAGS+set}" = ""
MAKE
    LTCC=foreign-cc LTCFLAGS=-m32 "${MAKE:-make}" -s -f "$tmp/Makefile" build target later
done
printf '%s\n' 'Libtool recursive compiler routing regression passed'
