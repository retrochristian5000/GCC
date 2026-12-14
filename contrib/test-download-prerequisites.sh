#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Exercise offline prerequisite reuse and failed extraction without downloads.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' 0
trap 'exit 1' HUP INT TERM
mkdir -p "$tmp/tree/gcc" "$tmp/tree/contrib" "$tmp/tree/cache" \
    "$tmp/src/gettext-1.0" "$tmp/tools"
cp "$root/contrib/download_prerequisites" "$tmp/tree/contrib/"
touch "$tmp/tree/gcc/BASE-VER" "$tmp/src/gettext-1.0/configure"
(cd "$tmp/src" && tar -czf "$tmp/tree/cache/gettext-1.0.tar.gz" gettext-1.0)
for tool in uname awk cat grep gzip tar mktemp rm mv ln; do
    ln -s "$(command -v "$tool")" "$tmp/tools/$tool"
done
cd "$tmp/tree"
# Expected failures are test evidence, not live build errors.
expect_failure() {
    expected=$1
    shift
    if output=$("$@" 2>&1); then
        printf 'Unexpected prerequisite test success: %s\n%s\n' "$expected" "$output" >&2
        exit 1
    fi
    if ! printf '%s\n' "$output" | grep -Fq "$expected"; then
        printf 'Wrong prerequisite test failure: expected %s\n%s\n' "$expected" "$output" >&2
        exit 1
    fi
}
run_math() {
    PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
        --no-gettext --no-isl --no-verify --directory=cache "$@"
}
run() {
    PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
        --only-gettext --no-verify --directory=cache "$@"
}
run
test -f gettext/configure
rm -f gettext
rm -rf cache/gettext-1.0
printf 'not a gzip archive\n' > cache/gettext-1.0.tar.gz
expect_failure 'Cannot decompress package from gettext-1.0.tar.gz' run
test ! -e cache/gettext-1.0
test ! -e gettext
for path in cache/.gcc-prereq.*; do test ! -e "$path"; done
rm -f cache/gettext-1.0.tar.gz
expect_failure 'Install wget or curl to download missing archive gettext-1.0.tar.gz' run
test ! -e cache/gettext-1.0.tar.gz
# A separately supplied MPC must not require or create an MPC archive.
for package in gmp-6.3.0 mpfr-4.2.2; do
    mkdir -p "cache/$package"
    touch "cache/$package/configure" "cache/$package.tar.bz2"
done
mkdir -p fork-mpc
touch fork-mpc/configure
ln -s fork-mpc mpc
PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
    --no-gettext --no-isl --no-mpc --no-verify --directory=cache
test -f gmp/configure
test -f mpfr/configure
test -f mpc/configure
test ! -e cache/mpc-1.3.1.tar.gz
expect_failure 'Install wget or curl to download missing archive mpc-1.3.1.tar.gz' \
    run_math --mpc
# Both editable forks may be supplied, leaving only GMP to download.
rm -f mpfr cache/mpfr-4.2.2.tar.bz2
mkdir -p fork-mpfr
touch fork-mpfr/configure
ln -s fork-mpfr mpfr
PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
    --no-gettext --no-isl --no-mpfr --no-mpc --no-verify --directory=cache
test -f gmp/configure
test "$(readlink mpfr)" = fork-mpfr
test "$(readlink mpc)" = fork-mpc
test ! -e cache/mpfr-4.2.2.tar.bz2
test ! -e cache/mpc-1.3.1.tar.gz
# The default also recognizes the two supplied forks without skip flags.
PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
    --no-gettext --no-isl --no-verify --directory=cache
test "$(readlink mpfr)" = fork-mpfr
test "$(readlink mpc)" = fork-mpc
test ! -e cache/mpfr-4.2.2.tar.bz2
test ! -e cache/mpc-1.3.1.tar.gz
# An incomplete supplied source must not silently fall back to downloads.
rm -f fork-mpfr/configure
expect_failure 'Incomplete supplied mpfr source: missing configure' run_math
test "$(readlink mpfr)" = fork-mpfr
test ! -e cache/mpfr-4.2.2.tar.bz2
touch fork-mpfr/configure
expect_failure 'Install wget or curl to download missing archive mpfr-4.2.2.tar.bz2' \
    run_math --no-mpfr --mpfr --no-mpc
test ! -e cache/mpfr-4.2.2.tar.bz2
test "$(readlink mpfr)" = fork-mpfr
test "$(readlink mpc)" = fork-mpc
printf '%s\n' 'Offline prerequisite regression passed'
