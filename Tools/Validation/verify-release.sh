#!/bin/bash

# Verify a Nine release by checking required artifacts, checksums, and optional AppImage network validation.

# Prevent script from continuing on errors, unset variables, or failed pipes.
# -e — exit immediately when a command fails.
# -u — treat an unset variable as an error instead of substituting an empty value.
# -o pipefail — make a pipeline fail if any command in it fails, not only the final command.
set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
RELEASES_ROOT="${RELEASES_ROOT:-$HOME/Downloads/Nine/Releases}"
LOG_DIR="${NINE_LOG_DIR:-$HOME/Downloads/Nine/Logs}"
VERSION=""
RELEASE_DIR=""
NETWORK=false
LOG_FILE="$LOG_DIR/release-verification-$(date +%Y%m%dT%H%M%S).log"

usage() {
    cat <<'EOF'
Usage:
  ./nt.sh verify-release [options]

Options:
  --version <version>       Verify a specific release version.
  --release-dir <path>      Verify an explicit release directory.
  --network                 Also run nine-tool verify against the AppImage
                            with isolated-network checks.
  -h, --help                Show this help.

By default, the application version is read from 4-Nine/Nine.csproj and the
release directory is:
  ~/Downloads/Nine/Releases/v<version>

Set RELEASES_ROOT to override the parent release directory or NINE_LOG_DIR to
override the log directory.

Verification includes:
  1. Required standalone and archive artifacts
  2. Documentation, root, and Install checksum manifests
  3. Linux tar and Windows ZIP readability
  4. Packaged nine-tool archive validation
  5. Optional AppImage runtime/network verification with --network
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --version)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --version requires a version." >&2; exit 1; }
            VERSION="$1"
            ;;
        --release-dir)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --release-dir requires a path." >&2; exit 1; }
            RELEASE_DIR="$1"
            ;;
        --network) NETWORK=true ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "Error: unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

if [ -z "$VERSION" ]; then
    VERSION="$(
        sed -n 's/.*<Version>\([^<]*\)<\/Version>.*/\1/p' \
            "$REPOSITORY_ROOT/4-Nine/Nine.csproj" | head -n 1
    )"
fi

[ -n "$VERSION" ] || { echo "Error: could not determine the application version." >&2; exit 1; }
[ -n "$RELEASE_DIR" ] || RELEASE_DIR="$RELEASES_ROOT/v$VERSION"
RELEASE_DIR="$(cd "$RELEASE_DIR" 2>/dev/null && pwd)" || {
    echo "Error: release directory was not found: $RELEASE_DIR" >&2
    exit 1
}

mkdir -p "$LOG_DIR"
exec > >(tee "$LOG_FILE") 2>&1

on_exit() {
    local exit_code=$?
    echo
    echo "Release verification log: $LOG_FILE"
    return "$exit_code"
}

trap on_exit EXIT

require_command() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "Error: $1 is required but was not found in PATH." >&2
        exit 1
    }
}

require_file() {
    [ -f "$1" ] || {
        echo "Error: required release file is missing: $1" >&2
        exit 1
    }
}

verify_checksums() {
    local directory="$1"
    local manifest="$directory/CHECKSUMS.sha256"
    require_file "$manifest"
    echo "===== Checksums: $directory ====="
    (
        cd "$directory"
        sha256sum -c CHECKSUMS.sha256
    )
}

require_command bash
require_command sha256sum
require_command tar
require_command unzip

APPIMAGE="$RELEASE_DIR/Install/Nine-$VERSION-x86_64.AppImage"
SETUP_EXE="$RELEASE_DIR/Install/Nine-$VERSION-x64-Setup.exe"
PORTABLE_EXE="$RELEASE_DIR/Install/Nine-$VERSION-x64-Portable.exe"
LINUX_ARCHIVE="$RELEASE_DIR/Nine-$VERSION-Linux-x86_64.tar.gz"
WINDOWS_ARCHIVE="$RELEASE_DIR/Nine-$VERSION-Windows-x64.zip"
GITHUB_ASSETS_DIR="$RELEASE_DIR/GH/Assets"
NINE_TOOL="$RELEASE_DIR/nine-tool.sh"

echo "===== Release identity ====="
echo "Version: $VERSION"
echo "Release directory: $RELEASE_DIR"
echo

echo "===== Required artifacts ====="
required_files=(
    "$APPIMAGE"
    "$SETUP_EXE"
    "$PORTABLE_EXE"
    "$LINUX_ARCHIVE"
    "$WINDOWS_ARCHIVE"
    "$NINE_TOOL"
    "$RELEASE_DIR/nine-tool.ps1"
    "$RELEASE_DIR/Quick-Start-Guide.md"
    "$RELEASE_DIR/v$VERSION-Build-Notes.md"
    "$RELEASE_DIR/v$VERSION-Release-Notes.md"
    "$RELEASE_DIR/v$VERSION-Release-Verification.md"
    "$RELEASE_DIR/Install/Utilities/nine-tool.sh"
    "$RELEASE_DIR/Install/Utilities/install-desktop-integration.sh"
    "$RELEASE_DIR/Install/Utilities/nine-removal.sh"
    "$RELEASE_DIR/Install/Utilities/verify-build.sh"
    "$RELEASE_DIR/Install/Utilities/nine-tool.ps1"
    "$RELEASE_DIR/Install/Utilities/install-desktop-integration.ps1"
)

for required_file in "${required_files[@]}"; do
    require_file "$required_file"
    echo "PASS $(realpath --relative-to="$RELEASE_DIR" "$required_file")"
done

unexpected_files="$(
    find "$RELEASE_DIR/Install" -maxdepth 1 -type f \
        \( -name 'Nine-*-x86_64.AppImage' -o -name 'Nine-*-x64-Setup.exe' -o -name 'Nine-*-x64-Portable.exe' \) \
        ! -name "Nine-$VERSION-x86_64.AppImage" \
        ! -name "Nine-$VERSION-x64-Setup.exe" \
        ! -name "Nine-$VERSION-x64-Portable.exe" \
        -print
)"
if [ -n "$unexpected_files" ]; then
    echo "Error: unexpected versioned installer artifacts found:" >&2
    echo "$unexpected_files" >&2
    exit 1
fi
echo "PASS no stale-version installer artifacts"

echo
echo "===== GitHub release assets ====="
[ -d "$GITHUB_ASSETS_DIR" ] ||
    { echo "Error: GitHub assets directory is missing: $GITHUB_ASSETS_DIR" >&2; exit 1; }
expected_assets=(
    "CHECKSUMS.sha256"
    "Nine-$VERSION-Linux-x86_64.tar.gz"
    "Nine-$VERSION-Windows-x64.zip"
    "Nine-$VERSION-x64-Portable.exe"
    "Nine-$VERSION-x64-Setup.exe"
    "Nine-$VERSION-x86_64.AppImage"
    "Quick-Start-Guide.md"
    "nine-tool.ps1"
    "nine-tool.sh"
    "v$VERSION-Build-Notes.md"
    "v$VERSION-Release-Notes.md"
    "v$VERSION-Release-Verification.md"
)
for expected_asset in "${expected_assets[@]}"; do
    require_file "$GITHUB_ASSETS_DIR/$expected_asset"
    echo "PASS GH/Assets/$expected_asset"
done
asset_count="$(find "$GITHUB_ASSETS_DIR" -maxdepth 1 -type f | wc -l)"
[ "$asset_count" -eq 12 ] ||
    { echo "Error: expected 12 GitHub assets, found $asset_count." >&2; exit 1; }

echo
verify_checksums "$RELEASE_DIR/Documentation"
verify_checksums "$RELEASE_DIR/Install"
verify_checksums "$RELEASE_DIR"

echo
echo "===== Archive readability ====="
tar -tzf "$LINUX_ARCHIVE" >/dev/null
echo "PASS $(basename "$LINUX_ARCHIVE")"
unzip -tq "$WINDOWS_ARCHIVE"
echo "PASS $(basename "$WINDOWS_ARCHIVE")"
unzip -Z1 "$WINDOWS_ARCHIVE" |
    grep -qx 'Install/Utilities/nine-tool.ps1' ||
    {
        echo "Error: Windows archive is missing Install/Utilities/nine-tool.ps1." >&2
        exit 1
    }
unzip -Z1 "$WINDOWS_ARCHIVE" |
    grep -qx 'Install/Utilities/install-desktop-integration.ps1' ||
    {
        echo "Error: Windows archive is missing Install/Utilities/install-desktop-integration.ps1." >&2
        exit 1
    }

echo
echo "===== Packaged release validation ====="
bash "$NINE_TOOL" validate "$LINUX_ARCHIVE" --ci-mode

if [ "$NETWORK" = "true" ]; then
    echo
    echo "===== Packaged AppImage runtime verification ====="
    bash "$NINE_TOOL" verify "$APPIMAGE" --network --yes
fi

echo
echo "Release verification completed successfully."
