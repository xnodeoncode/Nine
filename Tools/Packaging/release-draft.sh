#!/bin/bash

set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
RELEASES_ROOT="${RELEASES_ROOT:-$HOME/Downloads/Nine/Releases}"
RELEASE_DOCS_ROOT="${RELEASE_DOCS_ROOT:-$HOME/Documents/Orion/Projects/Nine/Release Documents}"
LOG_DIR="${NINE_LOG_DIR:-$HOME/Downloads/Nine/Logs}"
VERSION=""
RELEASE_DIR=""
NOTES_FILE=""
TITLE=""
REPOSITORY="${GITHUB_REPOSITORY:-xnodeoncode/Nine}"
MARK_LATEST=true
LOG_FILE="$LOG_DIR/release-draft-$(date +%Y%m%dT%H%M%S).log"

usage() {
    cat <<'EOF'
Usage:
  ./nt.sh release-draft [options]

Options:
  --version <version>       Use an explicit application version.
  --release-dir <path>      Use an explicit verified release directory.
  --notes-file <path>       Use an explicit release-notes Markdown file.
  --title <title>           Set the GitHub Release title.
  --repository <owner/repo> Override the GitHub repository.
  --not-latest              Create the draft without marking it as latest.
  -h, --help                Show this help.

This command only creates a GitHub draft and uploads already-produced release
assets. It does not build, package, verify, tag, or publish a release.

The version defaults to 4-Nine/Nine.csproj and the release directory defaults
to ~/Downloads/Nine/Releases/v<version>. The notes default to:
~/Documents/Orion/Projects/Nine/Release Documents/v<version>/v<version>-Release-Notes.md

The required asset list is fixed:
  - Nine-<version>-x86_64.AppImage
  - Nine-<version>-x64-Setup.exe
  - Nine-<version>-x64-Portable.exe
  - Nine-<version>-Linux-x86_64.tar.gz
  - Nine-<version>-Windows-x64.zip
  - nine-tool.sh
  - nine-tool.ps1
  - CHECKSUMS.sha256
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
        --notes-file)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --notes-file requires a path." >&2; exit 1; }
            NOTES_FILE="$1"
            ;;
        --title)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --title requires a title." >&2; exit 1; }
            TITLE="$1"
            ;;
        --repository)
            shift
            [ "$#" -gt 0 ] || { echo "Error: --repository requires owner/repo." >&2; exit 1; }
            REPOSITORY="$1"
            ;;
        --not-latest) MARK_LATEST=false ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo "Error: unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

require_command() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "Error: $1 is required but was not found in PATH." >&2
        exit 1
    }
}

require_file() {
    [ -f "$1" ] || {
        echo "Error: required release asset is missing: $1" >&2
        exit 1
    }
}

if [ -z "$VERSION" ]; then
    VERSION="$(
        sed -n 's/.*<Version>\([^<]*\)<\/Version>.*/\1/p' \
            "$REPOSITORY_ROOT/4-Nine/Nine.csproj" | head -n 1
    )"
fi
[ -n "$VERSION" ] || { echo "Error: could not determine the application version." >&2; exit 1; }

TAG="v$VERSION"
[ -n "$RELEASE_DIR" ] || RELEASE_DIR="$RELEASES_ROOT/$TAG"
[ -n "$NOTES_FILE" ] ||
    NOTES_FILE="$RELEASE_DOCS_ROOT/$TAG/$TAG-Release-Notes.md"
[ -n "$TITLE" ] || TITLE="Nine $TAG"

require_command gh
require_command git

if ! gh auth status >/dev/null 2>&1; then
    echo "Error: GitHub CLI is not authenticated. Run: gh auth login" >&2
    exit 1
fi

if ! git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
    echo "Error: tag $TAG does not exist locally. Push and verify the release tag first." >&2
    exit 1
fi

if ! git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null 2>&1; then
    echo "Error: tag $TAG has not been pushed to origin." >&2
    exit 1
fi

if gh release view "$TAG" --repo "$REPOSITORY" >/dev/null 2>&1; then
    echo "Error: a GitHub release already exists for $TAG. Draft creation will not replace it." >&2
    exit 1
fi

RELEASE_DIR="$(cd "$RELEASE_DIR" 2>/dev/null && pwd)" || {
    echo "Error: release directory was not found: $RELEASE_DIR" >&2
    exit 1
}
require_file "$NOTES_FILE"

assets=(
    "$RELEASE_DIR/Install/Nine-$VERSION-x86_64.AppImage"
    "$RELEASE_DIR/Install/Nine-$VERSION-x64-Setup.exe"
    "$RELEASE_DIR/Install/Nine-$VERSION-x64-Portable.exe"
    "$RELEASE_DIR/Nine-$VERSION-Linux-x86_64.tar.gz"
    "$RELEASE_DIR/Nine-$VERSION-Windows-x64.zip"
    "$RELEASE_DIR/nine-tool.sh"
    "$RELEASE_DIR/nine-tool.ps1"
    "$RELEASE_DIR/CHECKSUMS.sha256"
)

for asset in "${assets[@]}"; do
    require_file "$asset"
done

mkdir -p "$LOG_DIR"
exec > >(tee "$LOG_FILE") 2>&1

on_exit() {
    local exit_code=$?
    echo
    echo "Release draft log: $LOG_FILE"
    return "$exit_code"
}

trap on_exit EXIT

echo "Creating draft release"
echo "Repository: $REPOSITORY"
echo "Tag: $TAG"
echo "Title: $TITLE"
echo "Release directory: $RELEASE_DIR"
echo "Notes: $NOTES_FILE"
echo
for asset in "${assets[@]}"; do
    echo "Asset: $asset"
done
echo

latest_args=()
if [ "$MARK_LATEST" = "true" ]; then
    latest_args+=(--latest)
fi

gh release create "$TAG" \
    --repo "$REPOSITORY" \
    --verify-tag \
    --draft \
    "${latest_args[@]}" \
    --title "$TITLE" \
    --notes-file "$NOTES_FILE" \
    "${assets[@]}"

echo
echo "Draft created successfully:"
gh release view "$TAG" --repo "$REPOSITORY" --json url,isDraft,tagName
