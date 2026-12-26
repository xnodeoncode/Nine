#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel)"
cd "$REPOSITORY_ROOT"

usage() {
    cat <<'EOF'

Description:
  Nine release management helper script. It assists with packaging, versioning,
  licensing, validation, and release management tasks.

  The script provides a unified interface for several other release-related scripts
  and tools within the repository.

  Some commands map directly to underlying scripts, and passes any additional arguments directly to them.
  More details are in Tools/README.md.
Usage:
  ./nt.sh <command> [options]

Quick discovery commands:
  nt --help
  nt package --help
  nt build --help
  nt test --help
  nt validate --help
  nt verify-release --help
  nt release-draft --help
  nt version --help
  nt licenses --help
  nt install-nt --help
  nt run --help
  nt watch --help
  nt appimage --help
  nt copilot-pr --help

Commands:
  package [options]       Run the Linux release packaging workflow.
  package-windows [opts]  Run the Windows release packaging workflow.
  version <operation>     Bump, set, or synchronize version metadata.
  bump [options]          Compatibility alias for version bump.
  set <version> [options] Compatibility alias for version set.
  licenses [options]      Generate dependency and license inventories.
  build [options]         Build the Nine solution.
    -c, --clean           Clean the solution before building.
  test [options]          Run the Nine solution tests.
  validate [options]      Run a deep clean, restore, build, and test. Wrapper for validate-build.sh
    --release             Build and test with Release configuration.
    --runtime <RID>       Restore RID (default: linux-x64).
    --publish             Publish Nine after validation; implies Release.
    --publish-debug       Publish Nine in Debug after validation.
    -h, --help            Show this help.
  verify-release [opts]   Verify complete packaged release artifacts.
  release-draft [opts]    Create a GitHub draft from verified assets.
  install-nt              Install the user-local nt command wrapper.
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
  ./nt.sh build
  ./nt.sh test
  ./nt.sh validate
  ./nt.sh verify-release --network
  ./nt.sh release-draft
  ./nt.sh install-nt
  ./nt.sh run --clean
  ./nt.sh run --release --no-build
EOF
    echo
    echo "Documentation file:"
    echo "  $REPOSITORY_ROOT/Tools/README.md"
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
    build)
        CLEAN_BUILD=false
        BUILD_ARGS=()
        CLEAN_ARGS=()
        while [ "$#" -gt 0 ]; do
            case "$1" in
                -c|--clean) CLEAN_BUILD=true ;;
                --configuration|--framework|--runtime)
                    [ "$#" -ge 2 ] || {
                        echo "Error: $1 requires a value." >&2
                        exit 1
                    }
                    CLEAN_ARGS+=("$1" "$2")
                    BUILD_ARGS+=("$1" "$2")
                    shift
                    ;;
                *) BUILD_ARGS+=("$1") ;;
            esac
            shift
        done
        if [ "$CLEAN_BUILD" = "true" ]; then
            dotnet clean "$REPOSITORY_ROOT/Nine.sln" "${CLEAN_ARGS[@]}" || exit $?
        fi
        exec dotnet build "$REPOSITORY_ROOT/Nine.sln" "${BUILD_ARGS[@]}"
        ;;
    test)
        if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
            exec dotnet test --help
        fi
        exec dotnet test "$REPOSITORY_ROOT/Nine.sln" "$@"
        ;;
    verify-release)
        exec "$REPOSITORY_ROOT/Tools/Validation/verify-release.sh" "$@"
        ;;
    release-draft)
        exec "$REPOSITORY_ROOT/Tools/Packaging/release-draft.sh" "$@"
        ;;
    install-nt)
        if [ "$#" -ne 0 ]; then
            echo "Error: install-nt does not accept arguments." >&2
            exit 1
        fi
        USER_BIN_DIR="$HOME/.local/bin"
        NT_WRAPPER="$USER_BIN_DIR/nt"
        mkdir -p "$USER_BIN_DIR"
        cat > "$NT_WRAPPER" <<EOF
#!/bin/bash
exec "$REPOSITORY_ROOT/nt.sh" "\$@"
EOF
        chmod +x "$NT_WRAPPER"
        echo "Installed nt wrapper: $NT_WRAPPER"
        case ":$PATH:" in
            *":$USER_BIN_DIR:"*)
                echo "nt is ready to use:"
                echo "  nt validate"
                ;;
            *)
                echo "Add $USER_BIN_DIR to PATH, then open a new terminal:"
                echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
                echo "After that, use:"
                echo "  nt validate"
                ;;
        esac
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
