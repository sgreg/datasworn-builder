#!/bin/bash

usage() {
    echo "Usage: $0 /path/to/sources" >&2
    exit 1
}

SOURCES_PATH="$1"
PKG_CONFIG_PATH="./src/scripts/pkg/pkgConfig.ts"

if [ -z "$SOURCES_PATH" ] ; then
    echo "Error: missing sources path" >&2
    usage
elif [ ! -d "$SOURCES_PATH" ] ; then
    echo "Error: '$SOURCES_PATH' doesn't exist or isn't a directory" >&2
    exit 1
fi

shopt -s nullglob
files=("${SOURCES_PATH}"/*.yaml)

if [ ${#files[@]} -eq 0 ] ; then
    echo "No .yaml files found in '${SOURCES_PATH}'" >&2
    exit 1
fi

if [ ! -f "$PKG_CONFIG_PATH" ] ; then
    echo "Warning: pkgConfig.ts doesn't exist, assuming local test run" >&2
    TEST="yes"
fi

for file in "${files[@]}" ; do
    echo "Handling $file" >&2
    id=$(sed -En 's/^id: (\S+)/\1/p' "$file")
    if [ -z "$id" ] ; then
        echo "Error: Cannot find id from $file, skipping"
        continue
    fi

    if [ -n "$TEST" ] ; then
        bun run mkconfig "$file"
        echo "id: $id"
    else
        bun run mkconfig "$file" "$PKG_CONFIG_PATH"
        bun run build:json
        ls -l "$(readlink -f "datasworn/$id/$id.json")"
    fi
done
