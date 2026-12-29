#!/bin/bash

# Compatibility wrapper. New callers should use:
#   ./Tools/Packaging/set-version.sh bump ...

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "DEPRECATED: bump-version.sh is a compatibility wrapper." >&2
echo "Use: ./nt.sh version bump [major|minor|patch] [options]" >&2
echo "bump-version.sh will be removed after v1.3.0." >&2
echo >&2

if [ "${1:-}" = "dotnet" ]; then
    shift
    exec "$TOOL_DIR/set-version.sh" dotnet "$@"
fi

exec "$TOOL_DIR/set-version.sh" bump "$@"
