#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel)"
cd "$REPOSITORY_ROOT"

usage() {
    cat <<'EOF'
Usage:
  ./nt.sh <command> [options]

Commands:
  package [options]       Run the Linux release packaging workflow.
  package-windows [opts]  Run the Windows release packaging workflow.
  version <operation>     Bump, set, or synchronize version metadata.
  bump [options]          Compatibility alias for version bump.
  set <version> [options] Compatibility alias for version set.
  licenses [options]      Generate dependency and license inventories.
  validate [options]      Run a deep clean, restore, build, and test.
  verify-release [opts]   Verify complete packaged release artifacts.
  release-draft [opts]    Create a GitHub draft from verified assets.
  run [options]           Incrementally run Nine in Debug.
  run --no-build          Start the existing build without validation.
  run --release           Incrementally run Nine in Release.
  run --clean [options]   Deep validate Debug, then run Debug.
  run --clean --release   Deep validate Release, then run Release.
  watch [options]         Run Nine with dotnet watch/hot reload.
  appimage [options]      Run the AppImageHub submission helper.
  copilot-pr <PR_NUMBER>  Append Copilot PR review comments to the backlog.
  help                    Show this help.

Examples:
  ./nt.sh package --help
  ./nt.sh version bump minor
  ./nt.sh version set 1.3.0 --include-db
  ./nt.sh licenses --help
  ./nt.sh validate
  ./nt.sh verify-release --network
  ./nt.sh release-draft
  ./nt.sh run --clean
  ./nt.sh run --release --no-build
EOF
}

command_name="${1:-help}"
if [ "$#" -gt 0 ]; then
    shift
fi

case "$command_name" in
    package)
        exec "$REPOSITORY_ROOT/Tools/Packaging/package-release.sh" "$@"
        ;;
    package-windows)
        if command -v pwsh >/dev/null 2>&1; then
            exec pwsh -NoProfile -File \
                "$REPOSITORY_ROOT/Tools/Packaging/package-release.ps1" "$@"
        fi
        echo "Error: PowerShell 7 (pwsh) is required for package-windows." >&2
        exit 1
        ;;
    version)
        exec "$REPOSITORY_ROOT/Tools/Packaging/set-version.sh" "$@"
        ;;
    bump)
        if [ "${1:-}" = "dotnet" ]; then
            exec "$REPOSITORY_ROOT/Tools/Packaging/set-version.sh" "$@"
        fi
        exec "$REPOSITORY_ROOT/Tools/Packaging/set-version.sh" bump "$@"
        ;;
    set)
        exec "$REPOSITORY_ROOT/Tools/Packaging/set-version.sh" set "$@"
        ;;
    licenses)
        PYTHON_COMMAND="${PYTHON:-python3}"
        if ! command -v "$PYTHON_COMMAND" >/dev/null 2>&1; then
            PYTHON_COMMAND=python
        fi
        if ! command -v "$PYTHON_COMMAND" >/dev/null 2>&1; then
            echo "Error: Python 3.10 or newer is required for the licenses command." >&2
            exit 1
        fi
        exec "$PYTHON_COMMAND" \
            "$REPOSITORY_ROOT/Tools/Licensing/generate-license-inventory.py" "$@"
        ;;
    validate)
        exec "$REPOSITORY_ROOT/Tools/Validation/validate-build.sh" "$@"
        ;;
    verify-release)
        exec "$REPOSITORY_ROOT/Tools/Validation/verify-release.sh" "$@"
        ;;
    release-draft)
        exec "$REPOSITORY_ROOT/Tools/Packaging/release-draft.sh" "$@"
        ;;
    run)
        CLEAN_RUN=false
        RELEASE_RUN=false
        RUN_ARGS=()
        while [ "$#" -gt 0 ]; do
            case "$1" in
                --clean) CLEAN_RUN=true ;;
                --release) RELEASE_RUN=true ;;
                --no-build)
                    CLEAN_RUN=false
                    RUN_ARGS+=(--no-build)
                    ;;
                *) RUN_ARGS+=("$1") ;;
            esac
            shift
        done
        if [ "$CLEAN_RUN" = "true" ]; then
            VALIDATE_ARGS=()
            [ "$RELEASE_RUN" = "true" ] && VALIDATE_ARGS+=(--release)
            "$REPOSITORY_ROOT/Tools/Validation/validate-build.sh" "${VALIDATE_ARGS[@]}"
            RUN_ARGS+=(--no-build)
            if [ "$RELEASE_RUN" = "true" ]; then
                RUN_ARGS+=(--configuration Release)
            fi
        elif [ "$RELEASE_RUN" = "true" ]; then
            RUN_ARGS+=(--configuration Release)
        fi
        exec "$REPOSITORY_ROOT/Tools/Development/run.sh" "${RUN_ARGS[@]}"
        ;;
    watch)
        exec "$REPOSITORY_ROOT/Tools/Development/watch.sh" "$@"
        ;;
    appimage)
        exec "$REPOSITORY_ROOT/Tools/AppImage/prepare-appimage-hub-submission.sh" "$@"
        ;;
    copilot-pr)
        exec "$REPOSITORY_ROOT/Tools/Packaging/copilot-review-to-backlog.sh" "$@"
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        echo "Error: unknown nt command '$command_name'." >&2
        echo >&2
        usage >&2
        exit 1
        ;;
esac
