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
run() {
    PATH="$tmp/tools" /bin/sh contrib/download_prerequisites \
        --only-gettext --no-verify --directory=cache "$@"
}
run
test -f gettext/configure
rm -f gettext
rm -rf cache/gettext-1.0
printf 'not a gzip archive\n' > cache/gettext-1.0.tar.gz
if run; then
    echo "Corrupt archive was accepted" >&2
    exit 1
fi
test ! -e cache/gettext-1.0
test ! -e gettext
for path in cache/.gcc-prereq.*; do test ! -e "$path"; done
rm -f cache/gettext-1.0.tar.gz
if run; then
    echo "Missing archive was accepted without a downloader" >&2
    exit 1
fi
test ! -e cache/gettext-1.0.tar.gz
printf '%s\n' 'Offline prerequisite regression passed'
