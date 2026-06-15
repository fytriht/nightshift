#!/bin/sh

set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
target_dir="$prefix/bin"
target="$target_dir/nightshift"
source="$script_dir/nightshift.m"

if [ ! -f "$source" ]; then
    echo "install.sh: cannot find $source" >&2
    exit 1
fi

if ! command -v clang >/dev/null 2>&1; then
    echo "install.sh: clang not found. Install Xcode Command Line Tools." >&2
    exit 127
fi

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/nightshift.XXXXXX") || {
    echo "install.sh: failed to create temporary directory" >&2
    exit 1
}
bin="$tmp_dir/nightshift"

cleanup() {
    rm -rf "$tmp_dir"
}
trap cleanup EXIT HUP INT TERM

if ! clang -O2 -fobjc-arc -framework Foundation -x objective-c "$source" -o "$bin"; then
    echo "install.sh: failed to compile nightshift" >&2
    exit 1
fi

if [ ! -d "$target_dir" ]; then
    mkdir -p "$target_dir" || exit 1
fi

install -m 0755 "$bin" "$target" || exit 1

echo "Installed nightshift to $target"

case ":$PATH:" in
    *":$target_dir:"*) ;;
    *)
        echo "Warning: $target_dir is not in PATH." >&2
        echo "Add it to PATH or run: $target toggle" >&2
        ;;
esac
