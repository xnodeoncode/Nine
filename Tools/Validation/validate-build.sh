#!/bin/bash

set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
cd "$REPOSITORY_ROOT"

CONFIGURATION="${CONFIGURATION:-Debug}"
RUNTIME="linux-x64"
PUBLISH=false
PUBLISH_DEBUG=false
LOG_DIR="${NINE_LOG_DIR:-$HOME/Downloads/Nine/Logs}"
LOG_FILE="$LOG_DIR/validation-$(date +%Y%m%dT%H%M%S).log"

usage() {
    cat <<'EOF'
Usage:
  ./Tools/Validation/validate-build.sh [options]

Options:
  --release             Build and test with Release configuration.
  --runtime <RID>       Restore RID (default: linux-x64).
  --publish             Publish Nine after validation; implies Release.
  --publish-debug       Publish Nine in Debug after validation.
  -h, --help            Show this help.

Output is written to:
  ~/Downloads/Nine/Logs/validation-<timestamp>.log
Set NINE_LOG_DIR to override the log directory.

The default always performs a deep, clean validation:
  1. Remove 4-Nine/bin and 4-Nine/obj
  2. dotnet clean
  3. dotnet restore for the selected RID
  4. dotnet build --no-restore
  5. dotnet test --no-build --no-restore
  6. optional dotnet publish (Release by default; Debug only with --publish-debug)

Validation combinations:
  ./nt.sh validate
  ./nt.sh validate --release
  ./nt.sh validate --publish
  ./nt.sh validate --release --publish
  ./nt.sh validate --publish-debug

--release --publish is accepted but redundant because --publish implies Release.

Recommended workflow:
  ./nt.sh validate
  ./nt.sh run --clean

Use Release validation or incremental Release runs for deeper checks:
  ./nt.sh validate --release
  ./nt.sh run --release
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --release) CONFIGURATION="Release" ;;
        --runtime)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --runtime requires a RID." >&2; exit 1; }
            RUNTIME="$1"
            ;;
        --publish)
            PUBLISH=true
            CONFIGURATION="Release"
            ;;
        --publish-debug)
            PUBLISH=true
            PUBLISH_DEBUG=true
            CONFIGURATION="Debug"
            ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "Error: unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

mkdir -p "$LOG_DIR"
exec > >(tee "$LOG_FILE") 2>&1

on_exit() {
    local exit_code=$?
    echo
    echo "Validation log: $LOG_FILE"
    return "$exit_code"
}

trap on_exit EXIT

require_command() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "$1 is required but was not found in PATH." >&2
        exit 1
    }
}

echo "Validating build environment..."
require_command dotnet
require_command node
require_command npm
echo "Build environment validation complete."

echo
echo "===== Deep clean ====="
rm -rf -- 4-Nine/bin 4-Nine/obj
dotnet clean Nine.sln

echo
echo "===== Restore ($RUNTIME) ====="
dotnet restore Nine.sln --runtime "$RUNTIME"

echo
echo "===== Build ($CONFIGURATION) ====="
dotnet build Nine.sln \
    --configuration "$CONFIGURATION" \
    --no-restore

echo
echo "===== Test ($CONFIGURATION) ====="
dotnet test Nine.sln \
    --configuration "$CONFIGURATION" \
    --no-build \
    --no-restore

if [ "$PUBLISH" = "true" ]; then
    publish_profile="linux-x64"
    [ "$RUNTIME" = "win-x64" ] && publish_profile="win-x64"

    echo
    echo "===== Publish ($CONFIGURATION, $publish_profile) ====="
    dotnet publish 4-Nine/Nine.csproj \
        --configuration "$CONFIGURATION" \
        --no-restore \
        /p:PublishProfile="$publish_profile"
fi

echo
echo "Build validation completed successfully."