#!/bin/sh

set -u

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
prefix=${PREFIX:-/usr/local}
target_dir="$prefix/bin"
target="$target_dir/nightshift"

if [ ! -f "$script_dir/nightshift" ]; then
    echo "install.sh: cannot find $script_dir/nightshift" >&2
    exit 1
fi

if [ ! -d "$target_dir" ]; then
    mkdir -p "$target_dir" || exit 1
fi

install -m 0755 "$script_dir/nightshift" "$target" || exit 1

echo "Installed nightshift to $target"

case ":$PATH:" in
    *":$target_dir:"*) ;;
    *)
        echo "Warning: $target_dir is not in PATH." >&2
        echo "Add it to PATH or run: $target toggle" >&2
        ;;
esac
