#!/bin/bash

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
if [ -z "$SCRIPT_DIR" ]; then
    echo "Error: could not determine the Nine repository root from $TOOL_DIR" >&2
    exit 1
fi
cd "$SCRIPT_DIR"

RELEASE_DOCS_ROOT="${RELEASE_DOCS_ROOT:-$HOME/Documents/Orion/Projects/Nine/Release Documents}"
RELEASES_ROOT="${RELEASES_ROOT:-$HOME/Downloads/Nine/Releases}"
PUBLISH_ROOT="${PUBLISH_ROOT:-$HOME/Downloads/Nine/Publish/Release/net11.0}"
PUBLISH_CLEAN_ROOT="${PUBLISH_CLEAN_ROOT:-$HOME/Downloads/Nine/Publish}"
LINUX_PUBLISH_DIR="$PUBLISH_ROOT/linux-x64"
WINDOWS_DOWNLOAD_DIR="${WINDOWS_DOWNLOAD_DIR:-$HOME/Downloads}"
GITHUB_ASSETS_DIRECTORY=""

SKIP_BUILD=0
ADD_WINDOWS=0
LOG_DIR="$HOME/Downloads/Nine/Logs"
LOG_TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
LOG_FILE="$LOG_DIR/package-release-$LOG_TIMESTAMP.log"
CURRENT_STEP="initialization"
FAILED_STEP=""

mkdir -p "$LOG_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1

log_step() {
    CURRENT_STEP="$1"
    echo
    echo "===== $(date -u +%Y-%m-%dT%H:%M:%SZ) | $CURRENT_STEP ====="
}

on_error() {
    local exit_code=$?
    FAILED_STEP="$CURRENT_STEP"
    echo -e "${RED}FAILED: $FAILED_STEP (exit code $exit_code)${NC}" >&2
    echo "Packaging log: $LOG_FILE" >&2
    echo "Review the log, correct the failure, and rerun the packager." >&2
    pause_on_failure
    return "$exit_code"
}

pause_on_failure() {
    if [ -t 0 ]; then
        read -r -p "Press Enter to close the release packager..." _
    fi
}

on_exit() {
    local exit_code=$?
    if [ "$exit_code" -eq 0 ]; then
        echo "Packaging completed successfully at $(date -u +%Y-%m-%dT%H:%M:%SZ)."
        echo "Packaging log: $LOG_FILE"
    else
        echo -e "${RED}Packaging stopped during: $FAILED_STEP${NC}" >&2
        echo "Packaging log: $LOG_FILE" >&2
    fi
}

trap on_error ERR
trap on_exit EXIT

usage() {
    cat <<'EOF'
Usage: ./Tools/Packaging/package-release.sh [options]

Options:
  --skip-build       Skip dotnet clean/build/test/publish and use existing publish output.
  --add-windows      Add Windows binaries from ~/Downloads to an existing release
                     and regenerate the Windows archive/checksums.
  -h, --help         Show this help.

Environment overrides:
  RELEASE_DOCS_ROOT  Release documentation root
  RELEASES_ROOT      Destination root for versioned releases
  PUBLISH_ROOT       Published Linux output root
  PUBLISH_CLEAN_ROOT Publish directory cleared before a normal build
  WINDOWS_DOWNLOAD_DIR Root folder containing Windows executables

Normal runs replace the existing v<version> release directory to prevent stale
artifacts. Use --add-windows only after Linux staging is complete.
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --skip-build) SKIP_BUILD=1 ;;
        --add-windows) ADD_WINDOWS=1 ;;
        -h|--help) usage; exit 0 ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}" >&2
            usage
            exit 1
            ;;
    esac
    shift
done

die() {
    FAILED_STEP="$CURRENT_STEP"
    echo -e "${RED}Error: $*${NC}" >&2
    echo -e "${RED}FAILED: $FAILED_STEP${NC}" >&2
    echo "Packaging log: $LOG_FILE" >&2
    pause_on_failure
    exit 1
}

confirm() {
    local prompt="$1"
    local reply
    read -r -p "$prompt [y/N] " reply
    [[ "$reply" =~ ^[Yy]$ ]]
}

version_from_project() {
    sed -n 's/.*<Version>\([^<]*\)<\/Version>.*/\1/p' 4-Nine/Nine.csproj | head -n 1
}

generate_checksums() {
    local directory="$1"
    local output_name="$2"
    (
        cd "$directory"
        find . -type f ! -path "./$output_name" -print0 |
            sort -z |
            xargs -0 sha256sum > "$output_name"
    )
}

stage_github_assets() {
    [ -n "$GITHUB_ASSETS_DIRECTORY" ] ||
        GITHUB_ASSETS_DIRECTORY="$RELEASE_DIR/GH/Assets"

    rm -rf -- "$GITHUB_ASSETS_DIRECTORY"
    mkdir -p "$GITHUB_ASSETS_DIRECTORY"

    local -a assets=(
        "$RELEASE_DIR/Install/Nine-$VERSION-x86_64.AppImage"
        "$RELEASE_DIR/Install/Nine-$VERSION-x64-Setup.exe"
        "$RELEASE_DIR/Install/Nine-$VERSION-x64-Portable.exe"
        "$RELEASE_DIR/Nine-$VERSION-Linux-x86_64.tar.gz"
        "$RELEASE_DIR/Nine-$VERSION-Windows-x64.zip"
        "$RELEASE_DIR/nine-tool.sh"
        "$RELEASE_DIR/nine-tool.ps1"
        "$RELEASE_DIR/Quick-Start-Guide.md"
        "$RELEASE_DIR/v$VERSION-Build-Notes.md"
        "$RELEASE_DIR/v$VERSION-Release-Notes.md"
        "$RELEASE_DIR/v$VERSION-Release-Verification.md"
    )

    local asset
    for asset in "${assets[@]}"; do
        [ -f "$asset" ] || die "Cannot stage missing GitHub release asset: $asset"
        cp -f "$asset" "$GITHUB_ASSETS_DIRECTORY/"
    done

    echo "GitHub assets staged at: $GITHUB_ASSETS_DIRECTORY"
}

require_clean_development() {
    local branch
    branch="$(git branch --show-current)"
    [ "$branch" = "development" ] ||
        die "Package releases only from the development branch. Current branch: $branch"

    if [ -n "$(git status --porcelain)" ]; then
        git status --short
        die "The worktree is not clean. Commit or stash pending changes before packaging."
    fi
}

run_build_pipeline() {
    log_step "Clear previous publish output"
    echo -e "${GREEN}Clearing previous build and publish artifacts...${NC}"
    case "$PUBLISH_CLEAN_ROOT" in
        "/"|"$HOME"|"")
            die "Refusing to clear unsafe publish directory: $PUBLISH_CLEAN_ROOT"
            ;;
    esac
    mkdir -p "$PUBLISH_CLEAN_ROOT"
    find "$PUBLISH_CLEAN_ROOT" -mindepth 1 -delete
    while IFS= read -r -d '' build_output_dir; do
        echo "Removing build output: $build_output_dir"
        rm -rf -- "$build_output_dir"
    done < <(
        find "$SCRIPT_DIR" \
            -type d \( -name bin -o -name obj \) \
            -prune \
            -print0
    )

    log_step "dotnet clean"
    echo -e "${GREEN}Cleaning solution...${NC}"
    dotnet clean Nine.sln

    log_step "dotnet restore for linux-x64"
    echo -e "${GREEN}Restoring Linux runtime assets...${NC}"
    dotnet restore Nine.sln --runtime linux-x64

    log_step "dotnet build"
    echo -e "${GREEN}Building solution...${NC}"
    dotnet build Nine.sln --no-restore

    log_step "dotnet test"
    echo -e "${GREEN}Running tests...${NC}"
    dotnet test Nine.sln --no-restore

    log_step "Linux publish"
    echo -e "${GREEN}Publishing Linux AppImage...${NC}"
    cd 4-Nine
    dotnet publish Nine.csproj /p:PublishProfile=linux-x64
    cd "$SCRIPT_DIR"
}

VERSION="$(version_from_project)"
[ -n "$VERSION" ] || die "Could not read <Version> from 4-Nine/Nine.csproj"

RELEASE_DIR="$RELEASES_ROOT/v$VERSION"
RELEASE_DOCS_DIR="$RELEASE_DOCS_ROOT/v$VERSION"
LINUX_APPIMAGE="$LINUX_PUBLISH_DIR/Nine-$VERSION-x86_64.AppImage"
LINUX_ARCHIVE="$RELEASE_DIR/Nine-$VERSION-Linux-x86_64.tar.gz"
WINDOWS_ARCHIVE="$RELEASE_DIR/Nine-$VERSION-Windows-x64.zip"

echo -e "${GREEN}Nine Release Packager${NC}"
echo "========================================"
echo "Version: $VERSION"
echo "Release directory: $RELEASE_DIR"
echo "Release documents: $RELEASE_DOCS_DIR"
echo "Packaging log: $LOG_FILE"
echo

log_step "Validate development branch and worktree"
require_clean_development

command -v dotnet >/dev/null 2>&1 || die "dotnet is not installed"
command -v tar >/dev/null 2>&1 || die "tar is not installed"
command -v zip >/dev/null 2>&1 || die "zip is not installed"
command -v sha256sum >/dev/null 2>&1 || die "sha256sum is not installed"

[ -d "$RELEASE_DOCS_DIR" ] ||
    die "Release documentation directory does not exist: $RELEASE_DOCS_DIR"

if [ "$ADD_WINDOWS" -eq 1 ]; then
    log_step "Add Windows release assets"
    [ -d "$RELEASE_DIR/Install" ] ||
        die "Linux release directory is not available: $RELEASE_DIR"

    WINDOWS_SETUP_SOURCE="$WINDOWS_DOWNLOAD_DIR/Nine-$VERSION-x64-Setup.exe"
    WINDOWS_PORTABLE_SOURCE="$WINDOWS_DOWNLOAD_DIR/Nine-$VERSION-x64-Portable.exe"
    [ -f "$WINDOWS_SETUP_SOURCE" ] ||
        die "Missing Windows setup executable: $WINDOWS_SETUP_SOURCE"
    [ -f "$WINDOWS_PORTABLE_SOURCE" ] ||
        die "Missing Windows portable executable: $WINDOWS_PORTABLE_SOURCE"

    cp -f "$WINDOWS_SETUP_SOURCE" "$RELEASE_DIR/Install/"
    cp -f "$WINDOWS_PORTABLE_SOURCE" "$RELEASE_DIR/Install/"

    log_step "Generate Install checksums"
    generate_checksums "$RELEASE_DIR/Install" "CHECKSUMS.sha256"

    log_step "Create Windows archive"
    rm -f "$WINDOWS_ARCHIVE"
    (
        cd "$RELEASE_DIR"
        zip -qr "$WINDOWS_ARCHIVE" \
            Documentation \
            Install \
            Quick-Start-Guide.md \
            -x 'Install/*.AppImage' \
               'Install/Utilities/*.sh'
    )

    log_step "Stage GitHub release assets"
    stage_github_assets

    log_step "Generate GitHub asset checksums"
    generate_checksums "$GITHUB_ASSETS_DIRECTORY" "CHECKSUMS.sha256"

    log_step "Regenerate release checksums"
    generate_checksums "$RELEASE_DIR" "CHECKSUMS.sha256"

    log_step "Verify Windows and release checksums"
    (
        cd "$RELEASE_DIR/Install"
        sha256sum -c CHECKSUMS.sha256
    )
    (
        cd "$RELEASE_DIR"
        sha256sum -c CHECKSUMS.sha256
    )

    echo -e "${GREEN}Windows release assets added successfully.${NC}"
    echo "Location: $RELEASE_DIR"
    exit 0
fi

if [ -e "$RELEASE_DIR" ]; then
    echo -e "${YELLOW}Replacing existing release directory:${NC} $RELEASE_DIR"
    rm -rf -- "$RELEASE_DIR"
fi

if [ "$SKIP_BUILD" -eq 0 ]; then
    run_build_pipeline
else
    echo -e "${YELLOW}Skipping clean/build/test/publish; using existing output.${NC}"
fi

[ -f "$LINUX_APPIMAGE" ] ||
    die "Linux AppImage was not found: $LINUX_APPIMAGE"

echo -e "${GREEN}Assembling release tree...${NC}"
log_step "Assemble release tree"
mkdir -p "$RELEASE_DIR/Documentation" \
         "$RELEASE_DIR/Install/Utilities"

cp -a "$SCRIPT_DIR/Documentation/." "$RELEASE_DIR/Documentation/"
cp -a "$SCRIPT_DIR/4-Nine/Utilities/." "$RELEASE_DIR/Install/Utilities/"
rm -rf "$RELEASE_DIR/Install/Utilities/tests"
rm -f "$RELEASE_DIR/Install/Utilities/nine-tool.sh.bak"
cp -f "$LINUX_APPIMAGE" "$RELEASE_DIR/Install/"
chmod 0644 "$RELEASE_DIR/Install/$(basename "$LINUX_APPIMAGE")"
cp -f "$SCRIPT_DIR/Documentation/Quick-Start-Guide.md" "$RELEASE_DIR/Quick-Start-Guide.md"
cp -f "$SCRIPT_DIR/4-Nine/Utilities/nine-tool.sh" "$RELEASE_DIR/nine-tool.sh"
cp -f "$SCRIPT_DIR/4-Nine/Utilities/nine-tool.ps1" "$RELEASE_DIR/nine-tool.ps1"
chmod 0644 "$RELEASE_DIR/nine-tool.sh"
chmod 0644 "$RELEASE_DIR/nine-tool.ps1"
find "$RELEASE_DIR/Install/Utilities" -maxdepth 1 -type f -name '*.sh' \
    -exec chmod 0644 {} +

required_files=(
    "$RELEASE_DIR/Install/Nine-$VERSION-x86_64.AppImage"
    "$RELEASE_DIR/Install/Utilities/nine-tool.sh"
    "$RELEASE_DIR/Install/Utilities/install-desktop-integration.sh"
    "$RELEASE_DIR/Install/Utilities/nine-removal.sh"
    "$RELEASE_DIR/Quick-Start-Guide.md"
    "$RELEASE_DIR/nine-tool.ps1"
)
for required_file in "${required_files[@]}"; do
    [ -f "$required_file" ] || die "Required release file is missing: $required_file"
done

cp -f "$RELEASE_DOCS_DIR"/*.md "$RELEASE_DIR/" 2>/dev/null ||
    die "No Markdown release documents found in $RELEASE_DOCS_DIR"

echo -e "${YELLOW}Windows assets are intentionally omitted from the initial staging run.${NC}"
echo "After Windows publishing, copy these files to $WINDOWS_DOWNLOAD_DIR:"
echo "  Nine-$VERSION-x64-Setup.exe"
echo "  Nine-$VERSION-x64-Portable.exe"
echo "Then run: ./Tools/Packaging/package-release.sh --add-windows"

echo -e "${GREEN}Generating per-folder checksums...${NC}"
log_step "Generate folder checksums"
generate_checksums "$RELEASE_DIR/Documentation" "CHECKSUMS.sha256"
generate_checksums "$RELEASE_DIR/Install" "CHECKSUMS.sha256"

echo -e "${GREEN}Creating Linux archive...${NC}"
log_step "Create Linux archive"
(
    cd "$RELEASE_DIR"
    tar -czf "$LINUX_ARCHIVE" \
        --exclude='Install/*.exe' \
        Documentation \
        Install \
        Quick-Start-Guide.md
)

echo -e "${GREEN}Generating release checksums...${NC}"
log_step "Generate release checksums"
generate_checksums "$RELEASE_DIR" "CHECKSUMS.sha256"

echo -e "${GREEN}Verifying checksum manifests...${NC}"
log_step "Verify all checksums"
(
    cd "$RELEASE_DIR/Documentation"
    sha256sum -c CHECKSUMS.sha256
)
(
    cd "$RELEASE_DIR/Install"
    sha256sum -c CHECKSUMS.sha256
)
(
    cd "$RELEASE_DIR"
    sha256sum -c CHECKSUMS.sha256
)

echo -e "${GREEN}Release package complete.${NC}"
echo "Location: $RELEASE_DIR"
echo
find "$RELEASE_DIR" -maxdepth 2 -type f -printf '%P\t%k KB\n' | sort
