#!/bin/bash

set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
cd "$REPOSITORY_ROOT/4-Nine"

echo "Watching Nine for source changes..."
exec dotnet watch "$@"
