#!/bin/bash

set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
LOG_DIR="${NINE_LOG_DIR:-$HOME/Downloads/Nine/Logs}"
LOG_FILE="$LOG_DIR/app-development-$(date +%Y%m%dT%H%M%S).log"

mkdir -p "$LOG_DIR"
cd "$REPOSITORY_ROOT"

echo "Development log: $LOG_FILE"
echo "Override the log directory with NINE_LOG_DIR."
dotnet run --project 4-Nine/Nine.csproj "$@" 2>&1 | tee "$LOG_FILE"
