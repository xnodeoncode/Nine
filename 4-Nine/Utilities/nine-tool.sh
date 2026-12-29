#!/bin/bash
# NINE_TOOLSET_VERSION=1.3.0
#
# Nine Tool
# One entry point for the Nine install and removal scripts.
#
# Usage:
#   nine-tool.sh <command> [options]
#
# Commands:
#   install              Download and install the latest online release.
#   install <version>    Download and install a specific online release.
#   install --local dir  Install from an extracted local release directory.
#   repair               Repair integration around the newest installed AppImage.
#   repair <version>     Repair integration around that installed version.
#   start [AppImage]     Start Nine. Uses the newest installed AppImage when omitted.
#   remove               Remove the newest installed version.
#   remove <version>     Remove a specific installed version.
#   remove --all         Remove all versions, data, and the encryption key.
#   remove --keep-appimages
#                        Remove integration and retain all AppImages.
#   status               Print the latest installation manifest and validation results.
#   validate [source]    Verify a release/archive and optionally install after confirmation.
#   diagnose [AppImage]  Measure startup time. Runs diagnose-startup.sh.
#   verify [AppImage]    Verify a build (ports, host header, connections). Runs verify-build.sh.
#                        Needs strace, ss, curl and python3; it lists them and asks before it runs.
#   help                 Show this help.
#
# The scripts are looked for in the same folder as this one. They are run with bash, so they
# do not need the executable bit.
#

set -u

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
INVOKED_NAME="$(basename "$0")"
DEFAULT_APPIMAGE_DIR="$HOME/Applications/Nine"
DEFAULT_DOWNLOAD_DIR="$HOME/Downloads"
GITHUB_RELEASES_API="${NINE_GITHUB_RELEASES_API:-https://api.github.com/repos/xnodeoncode/Nine/releases/latest}"
GITHUB_RELEASES_BASE="${NINE_GITHUB_RELEASES_BASE:-https://github.com/xnodeoncode/Nine/releases/download}"

find_latest_installed_appimage() {
    [ -d "$DEFAULT_APPIMAGE_DIR" ] || return 1
    find "$DEFAULT_APPIMAGE_DIR" -maxdepth 1 -type f \
        -name 'Nine-*-x86_64.AppImage' -print 2>/dev/null |
        sort -V | tail -n 1
}

find_latest_manifest() {
    [ -d "$DEFAULT_APPIMAGE_DIR" ] || return 1
    find "$DEFAULT_APPIMAGE_DIR" -maxdepth 1 -type f \
        -name 'install-*.manifest' -print 2>/dev/null |
        sort | tail -n 1
}

download_url() {
    local url="$1"
    local output="$2"

    if command -v curl >/dev/null 2>&1; then
        local auth_args=()
        if [ -n "${GITHUB_TOKEN:-}" ] &&
           [[ "$url" == https://api.github.com/* ]]; then
            auth_args=(-H "Authorization: Bearer $GITHUB_TOKEN")
        fi
        curl -fLsS --retry 2 --connect-timeout 15 --max-time 300 \
            -A "nine-tool" -H "Accept: application/vnd.github+json" \
            "${auth_args[@]}" "$url" -o "$output"
        return
    fi

    if command -v wget >/dev/null 2>&1; then
        local auth_args=()
        if [ -n "${GITHUB_TOKEN:-}" ] &&
           [[ "$url" == https://api.github.com/* ]]; then
            auth_args+=(--header="Authorization: Bearer $GITHUB_TOKEN")
        fi
        wget -q --tries=3 --timeout=30 \
            --header="User-Agent: nine-tool" \
            --header="Accept: application/vnd.github+json" \
            "${auth_args[@]}" "$url" -O "$output"
        return
    fi

    return 127
}

print_local_install_fallback() {
    local reason="$1"
    echo -e "${RED}Unable to download the latest Nine release: $reason${NC}" >&2
    echo "No installation changes were made." >&2
    echo "Connect to the internet and retry, or install a verified local AppImage:" >&2
    echo "  $0 install /path/to/Nine-<version>-x86_64.AppImage" >&2
}

verify_archive_checksum() {
    local archive_path="$1"
    local checksum_path="$2"
    local archive_name expected actual
    archive_name="$(basename "$archive_path")"

    expected="$(
        awk -v name="$archive_name" '
            {
                file=$2
                sub(/^\.\//, "", file)
                if (file == name) {
                    print $1
                    exit
                }
            }
        ' "$checksum_path"
    )"

    if [ -z "$expected" ] || [ "${#expected}" -ne 64 ]; then
        echo "checksum entry was not found" >&2
        return 1
    fi

    if command -v sha256sum >/dev/null 2>&1; then
        actual="$(sha256sum "$archive_path" | awk '{print $1}')"
    elif command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$archive_path" | awk '{print $1}')"
    else
        echo "no SHA-256 utility is available" >&2
        return 127
    fi

    if [ "$expected" != "$actual" ]; then
        echo "checksum mismatch" >&2
        return 1
    fi
}

validate_archive_paths() {
    local archive_path="$1"
    if tar -tzf "$archive_path" | awk '
        /^\// { bad=1 }
        /(^|\/)\.\.(\/|$)/ { bad=1 }
        END { exit bad }
    '; then
        return 0
    fi

    echo "archive contains unsafe paths" >&2
    return 1
}

print_validation_recovery() {
    local version="$1"
    local source_kind="$2"
    local release_url="https://github.com/xnodeoncode/Nine/releases"
    local release_source="--latest"

    if [ "$version" != "unknown" ] && [ -n "$version" ]; then
        release_url="$release_url/tag/v${version#v}"
        release_source="${version#v}"
    fi

    echo
    echo "Suggested resolution:"
    if [ "$source_kind" = "github" ]; then
        echo "  This failure came from a published GitHub release, so retrying may not"
        echo "  restore files that are absent from the release archive."
        echo "  1. Re-download the complete Linux archive and checksum manifest from:"
        echo "       $release_url"
        echo "  2. Validate the downloaded archive locally:"
        echo "       $0 validate /path/to/Nine-${version:-<version>}-Linux-x86_64.tar.gz"
        echo "  3. If the published archive is still incomplete, do not install it."
        echo "     Report the broken release to the maintainer or use a previous release."
        echo "  4. For manual verification and installation steps, see:"
        echo "       $release_url"
        echo "       https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md"
    else
        echo "  1. Download and validate a complete published release:"
        echo "       $0 validate $release_source --ci-mode"
        echo "  2. Or replace the local directory/archive using the matching assets from:"
        echo "       $release_url"
        echo "     Then run validation again:"
        echo "       $0 validate /path/to/release-directory"
        echo "  3. For manual verification and installation steps, see:"
        echo "       https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md"
    fi
}

print_system_requirement_guidance() {
    echo
    echo "The release files are valid, but system preparation is required."
    echo "Review the fusermount3, AppImage runtime, AppArmor, and sandbox instructions:"
    echo "  https://github.com/xnodeoncode/Nine/blob/main/Documentation/Installation-Guide.md"
}

supports_online_install() {
    local version="${1#v}"
    [ "$(printf '%s\n%s\n' "1.2.0" "$version" | sort -V | head -n 1)" = "1.2.0" ]
}

read_toolset_version() {
    local script_path="$1"
    local version
    version="$(sed -n 's/^# NINE_TOOLSET_VERSION=//p' "$script_path" 2>/dev/null | head -n 1)"
    echo "${version:-0}"
}

install_online_release() {
    local requested_version="${1:-}"
    local temporary_dir release_json tag version archive_name archive_path
    local checksum_path installer_path appimage_path
    local release_url checksum_url

    if ! command -v curl >/dev/null 2>&1 &&
       ! command -v wget >/dev/null 2>&1; then
        print_local_install_fallback "neither curl nor wget is installed"
        return 1
    fi
    if ! command -v tar >/dev/null 2>&1; then
        print_local_install_fallback "tar is not installed"
        return 1
    fi

    temporary_dir="$(mktemp -d)"
    trap 'rm -rf -- "${temporary_dir:-}"' RETURN

    if [ -n "$requested_version" ]; then
        version="${requested_version#v}"
        if ! supports_online_install "$version"; then
            echo -e "${RED}Automated online installation supports Nine v1.2.0 and later.${NC}" >&2
            echo "Earlier releases did not publish the required archive and Utilities layout." >&2
            echo "Download the earlier release assets manually and follow that version's INSTALL.md." >&2
            return 1
        fi
        tag="v$version"
    else
        release_json="$temporary_dir/latest-release.json"
        if ! download_url "$GITHUB_RELEASES_API" "$release_json"; then
            print_local_install_fallback "GitHub Releases could not be reached; check DNS, HTTPS, proxy, firewall, CA certificates, or GitHub rate limiting"
            return 1
        fi

        tag="$(
            sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
                "$release_json" | head -n 1
        )"
        if [ -z "$tag" ]; then
            print_local_install_fallback "the latest release metadata could not be read"
            return 1
        fi
        version="${tag#v}"
    fi
    archive_name="Nine-${version}-Linux-x86_64.tar.gz"
    release_url="$GITHUB_RELEASES_BASE/$tag/$archive_name"
    archive_path="$temporary_dir/$archive_name"
    checksum_path="$temporary_dir/CHECKSUMS"

    if ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.sha256" "$checksum_path" 2>/dev/null; then
        if ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.txt" "$checksum_path"; then
            print_local_install_fallback "the release checksum file could not be downloaded"
            return 1
        fi
    fi

    echo "Downloading Nine $version..."
    if ! download_url "$release_url" "$archive_path"; then
        print_local_install_fallback "the Linux release archive could not be downloaded"
        return 1
    fi

    if ! verify_archive_checksum "$archive_path" "$checksum_path" > /dev/null; then
        echo -e "${RED}The downloaded release did not pass SHA-256 verification.${NC}" >&2
        echo "The archive was not installed." >&2
        return 1
    fi
    if ! validate_archive_paths "$archive_path" > /dev/null; then
        echo -e "${RED}The downloaded archive did not pass path validation.${NC}" >&2
        echo "The archive was not installed." >&2
        return 1
    fi

    if ! tar -xzf "$archive_path" -C "$temporary_dir" --no-same-owner; then
        echo -e "${RED}The downloaded release archive could not be extracted.${NC}" >&2
        return 1
    fi

    appimage_path="$(
        find "$temporary_dir" -type f -path '*/Install/Nine-*-x86_64.AppImage' \
            -print -quit 2>/dev/null
    )"
    installer_path="$(
        find "$temporary_dir" -type f -path '*/Install/Utilities/install-desktop-integration.sh' \
            -print -quit 2>/dev/null
    )"

    if [ -z "$appimage_path" ] || [ -z "$installer_path" ]; then
        echo -e "${RED}The downloaded release has an unexpected archive layout.${NC}" >&2
        return 1
    fi

    echo "Verified Nine $version release archive."
    prepare_toolset_restore "$temporary_dir/toolset-backup"
    bash "$installer_path" "$appimage_path"
    restore_current_tool "$temporary_dir/toolset-backup"
}

repair_online_release() {
    local requested_version="${1#v}"
    local target_appimage="$DEFAULT_APPIMAGE_DIR/Nine-$requested_version-x86_64.AppImage"

    if [ -f "$target_appimage" ]; then
        echo "Repairing integration for: $target_appimage"
        NINE_INSTALL_CONTEXT=repair run_script install-desktop-integration.sh "$target_appimage"
        return
    fi

    echo "Nine $requested_version is missing from $DEFAULT_APPIMAGE_DIR."
    echo "Downloading and validating its matching release for recovery..."
    NINE_INSTALL_CONTEXT=repair install_online_release "$requested_version"
}

install_latest_release() {
    install_online_release
}

install_local_release() {
    local release_dir="$1"
    local appimage_path installer_path version

    [ -d "$release_dir" ] || {
        echo -e "${RED}Error: local release directory not found: $release_dir${NC}" >&2
        return 1
    }

    release_dir="$(cd "$release_dir" && pwd)"
    appimage_path="$(
        find "$release_dir" -type f -name 'Nine-*-x86_64.AppImage' -print -quit 2>/dev/null
    )"
    installer_path="$(
        find "$release_dir" -type f -path '*/Utilities/install-desktop-integration.sh' \
            -print -quit 2>/dev/null
    )"

    if [ -z "$appimage_path" ] || [ -z "$installer_path" ]; then
        echo -e "${RED}The local release directory is incomplete.${NC}" >&2
        echo "Expected a Nine-<version>-x86_64.AppImage and Utilities/install-desktop-integration.sh." >&2
        return 1
    fi

    version="$(basename "$appimage_path" | sed -n 's/^Nine-\(.*\)-x86_64\.AppImage$/\1/p')"
    for required in \
        "$(dirname "$installer_path")/nine-removal.sh" \
        "$(dirname "$installer_path")/nine-tool.sh" \
        "$(dirname "$installer_path")/verify-build.sh"; do
        if [ ! -f "$required" ]; then
            echo -e "${RED}Missing required local release file: $required${NC}" >&2
            return 1
        fi
    done

    echo "Installing local Nine $version release from: $release_dir"
    local toolset_backup
    toolset_backup="$(mktemp -d)"
    prepare_toolset_restore "$toolset_backup"
    bash "$installer_path" "$appimage_path"
    restore_current_tool "$toolset_backup"
    rm -rf -- "$toolset_backup"
}

prepare_toolset_restore() {
    local backup_dir="$1"
    local installed_dir="$DEFAULT_APPIMAGE_DIR/Utilities"
    mkdir -p "$backup_dir"
    if [ -d "$installed_dir" ]; then
        cp -a "$installed_dir/." "$backup_dir/"
    fi
}

restore_current_tool() {
    local backup_dir="${1:-}"
    local source_dir source_file installed_dir installed_file
    source_dir="$(dirname "$(readlink -f "$0")")"
    installed_dir="$DEFAULT_APPIMAGE_DIR/Utilities"
    mkdir -p "$installed_dir"

    if [ -n "$backup_dir" ] &&
       [ "$(printf '%s\n%s\n' "$(read_toolset_version "$backup_dir/nine-tool.sh")" "$(read_toolset_version "$source_dir/nine-tool.sh")" | sort -V | tail -n 1)" = "$(read_toolset_version "$backup_dir/nine-tool.sh")" ]; then
        source_dir="$backup_dir"
    fi

    for source_file in "$source_dir"/*.sh "$source_dir"/*.ps1; do
        [ -f "$source_file" ] || continue
        installed_file="$installed_dir/$(basename "$source_file")"
        cp -f "$source_file" "$installed_file"
        if [[ "$installed_file" == *.sh ]]; then
            chmod +x "$installed_file"
        fi
    done
    return 0
}

validate_release() {
    local source="$1"
    local install_after="$2"
    local keep_download="$3"
    local temporary_dir release_json tag version archive_name archive_path checksum_path
    local release_dir="" install_dir="" extract_dir
    local source_kind="local"
    local final_validation_log
    local local_source=0
    local VALIDATION_PATH_REFRESH_REQUIRED=false
    local VALIDATION_PATH_PROFILE="$HOME/.profile"
    local validation_capture="" validation_log=""

    if ! mkdir -p "$DEFAULT_DOWNLOAD_DIR"; then
        echo -e "${RED}Unable to create the validation log directory: $DEFAULT_DOWNLOAD_DIR${NC}" >&2
        return 1
    fi

    validation_capture="$DEFAULT_DOWNLOAD_DIR/nine-unknown-validation.log"
    validation_log="$validation_capture"
    : > "$validation_capture"
    exec 3>&1
    exec > >(tee -a "$validation_capture" >&3) 2>&1

    echo "Validation log capture started."

    if [ "$source" = "--latest" ] ||
       [[ "$source" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
        source_kind="github"
    fi

    temporary_dir="$(mktemp -d)"
    trap '
        if [ "$keep_download" -ne 1 ]; then
            rm -rf -- "$temporary_dir"
        fi
        echo "nine-${version:-unknown}-validation.log saved to: $validation_log"
        if [ "$VALIDATION_PATH_REFRESH_REQUIRED" = "true" ]; then
            echo ""
            echo "======================="
            echo "REFRESH TERMINAL"
            echo "======================="
            echo "Run:"
            echo "  source ${VALIDATION_PATH_PROFILE:-~/.profile}"
            echo "or log out and back in before using command-line tools."
        fi
        if [ "$validation_capture" != "$validation_log" ]; then
            rm -f "$validation_capture"
        fi
    ' RETURN

    if [ -f "$source" ]; then
        case "$(basename "$source")" in
            Nine-*-Linux-x86_64.tar.gz)
                ;;
            *)
                echo -e "${RED}Validation accepts a Linux release archive or extracted release directory, not an individual file.${NC}" >&2
                echo "Use:" >&2
                echo "  $0 validate /path/to/Nine-<version>-Linux-x86_64.tar.gz" >&2
                echo "or:" >&2
                echo "  $0 validate /path/to/Nine-<version>-x86_64" >&2
                return 1
                ;;
        esac
        archive_path="$source"
        local_source=1
        version="$(
            basename "$archive_path" |
                sed -n 's/^Nine-\([0-9][^-]*\)-Linux-x86_64\.tar\.gz$/\1/p'
        )"
        final_validation_log="$DEFAULT_DOWNLOAD_DIR/nine-${version:-unknown}-validation.log"
        if [ "$final_validation_log" != "$validation_log" ]; then
            ln -f "$validation_capture" "$final_validation_log"
            validation_log="$final_validation_log"
            echo "Validation log: $validation_log"
        fi
        checksum_path="$(dirname "$archive_path")/CHECKSUMS.sha256"
        [ -f "$checksum_path" ] ||
            checksum_path="$(dirname "$archive_path")/CHECKSUMS.txt"
    elif [ -d "$source" ]; then
        release_dir="$(cd "$source" && pwd)"
        local_source=1
        if [ -d "$release_dir/Install" ]; then
            install_dir="$release_dir/Install"
        else
            install_dir="$release_dir"
        fi
        version="$(
            find "$install_dir" -maxdepth 1 -type f \
                -name 'Nine-*-x86_64.AppImage' -print -quit 2>/dev/null |
                sed -n 's|^.*/Nine-\(.*\)-x86_64\.AppImage$|\1|p'
        )"
        if [ -z "$version" ]; then
            version="$(
                basename "$release_dir" |
                    sed -nE 's/^v?([0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?)$/\1/p'
            )"
        fi
        final_validation_log="$DEFAULT_DOWNLOAD_DIR/nine-${version:-unknown}-validation.log"
        if [ "$final_validation_log" != "$validation_log" ]; then
            ln -f "$validation_capture" "$final_validation_log"
            validation_log="$final_validation_log"
            echo "Validation log: $validation_log"
        fi
    elif [ "$source" = "--latest" ]; then
        if ! command -v curl >/dev/null 2>&1 &&
           ! command -v wget >/dev/null 2>&1; then
            print_local_install_fallback "neither curl nor wget is installed"
            return 1
        fi

        release_json="$temporary_dir/latest-release.json"
        if ! download_url "$GITHUB_RELEASES_API" "$release_json"; then
            print_local_install_fallback "GitHub Releases could not be reached"
            return 1
        fi

        tag="$(
            sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
                "$release_json" | head -n 1
        )"
        [ -n "$tag" ] || {
            print_local_install_fallback "release metadata could not be read"
            return 1
        }
        version="${tag#v}"
        final_validation_log="$DEFAULT_DOWNLOAD_DIR/nine-${version:-unknown}-validation.log"
        if [ "$final_validation_log" != "$validation_log" ]; then
            ln -f "$validation_capture" "$final_validation_log"
            validation_log="$final_validation_log"
            echo "Validation log: $validation_log"
        fi
        archive_name="Nine-${version}-Linux-x86_64.tar.gz"
        archive_path="$temporary_dir/$archive_name"
        checksum_path="$temporary_dir/CHECKSUMS"

        if ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.sha256" "$checksum_path" 2>/dev/null &&
           ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.txt" "$checksum_path"; then
            print_local_install_fallback "the release checksum file could not be downloaded"
            return 1
        fi
        if ! download_url "$GITHUB_RELEASES_BASE/$tag/$archive_name" "$archive_path"; then
            print_local_install_fallback "the release archive could not be downloaded"
            return 1
        fi
    elif [[ "$source" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
        if ! command -v curl >/dev/null 2>&1 &&
           ! command -v wget >/dev/null 2>&1; then
            print_local_install_fallback "neither curl nor wget is installed"
            return 1
        fi

        version="${source#v}"
        if ! supports_online_install "$version"; then
            echo -e "${RED}Automated online validation supports Nine v1.2.0 and later.${NC}" >&2
            echo "Earlier releases did not publish the required Linux archive and Utilities layout." >&2
            echo "Download the earlier release assets manually and follow that version's INSTALL.md." >&2
            return 1
        fi
        tag="v$version"
        final_validation_log="$DEFAULT_DOWNLOAD_DIR/nine-$version-validation.log"
        if [ "$final_validation_log" != "$validation_log" ]; then
            ln -f "$validation_capture" "$final_validation_log"
            validation_log="$final_validation_log"
            echo "Validation log: $validation_log"
        fi
        archive_name="Nine-${version}-Linux-x86_64.tar.gz"
        archive_path="$temporary_dir/$archive_name"
        checksum_path="$temporary_dir/CHECKSUMS"

        if ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.sha256" "$checksum_path" 2>/dev/null &&
           ! download_url "$GITHUB_RELEASES_BASE/$tag/CHECKSUMS.txt" "$checksum_path"; then
            print_local_install_fallback "the checksum file for release $tag could not be downloaded"
            return 1
        fi
        if ! download_url "$GITHUB_RELEASES_BASE/$tag/$archive_name" "$archive_path"; then
            print_local_install_fallback "release $tag could not be downloaded"
            return 1
        fi
    else
        echo -e "${RED}Error: source must be --latest, a GitHub release version, a local Linux release archive, or a local release directory.${NC}" >&2
        return 1
    fi

    echo "Validating Nine ${version:-unknown} release..."

    local existing_database
    existing_database="$(
        find "${XDG_CONFIG_HOME:-$HOME/.config}/Nine" -maxdepth 1 \
            -type f -name 'app_v*.db' -print 2>/dev/null |
            sort -V | tail -n 1
    )"
    if [ -n "$existing_database" ]; then
        echo
        echo "Nine ${version:-unknown} database found: $existing_database"
        echo "Create a recovery backup before installation:"
        echo "  1. Open the application."
        echo "  2. Navigate to Application > Manage Database."
        echo "  3. Click Export Unencrypted Backup and enter the database password."
        echo "     If the database is not encrypted, click Create Manual Backup instead."
        echo "The backup will be created in ${XDG_CONFIG_HOME:-$HOME/.config}/Nine/Backups/."
        echo "Store an unencrypted backup securely; it contains sensitive data."
        echo
    fi

    if [ -n "$release_dir" ]; then
        extract_dir="$release_dir"
    else
        [ -f "$checksum_path" ] || {
            echo -e "${RED}Checksum file not found beside the local archive.${NC}" >&2
            print_validation_recovery "${version:-unknown}" "$source_kind"
            return 1
        }
        if ! verify_archive_checksum "$archive_path" "$checksum_path" >/dev/null; then
            echo -e "${RED}Archive checksum validation failed.${NC}" >&2
            print_validation_recovery "${version:-unknown}" "$source_kind"
            return 1
        fi
        if ! validate_archive_paths "$archive_path" >/dev/null; then
            echo -e "${RED}Archive path validation failed.${NC}" >&2
            print_validation_recovery "${version:-unknown}" "$source_kind"
            return 1
        fi

        extract_dir="$temporary_dir/extracted"
        mkdir -p "$extract_dir"
        if ! tar -xzf "$archive_path" -C "$extract_dir" --no-same-owner; then
            echo -e "${RED}Release archive extraction failed.${NC}" >&2
            print_validation_recovery "${version:-unknown}" "$source_kind"
            return 1
        fi
        install_dir="$(find "$extract_dir" -type d -name Install -print -quit 2>/dev/null)"
    fi

    local appimage_path installer_path utility_dir display_root
    display_root="$extract_dir/"
    appimage_path="$install_dir/Nine-${version:-<app-version>}-x86_64.AppImage"
    utility_dir="$install_dir/Utilities"
    installer_path="$utility_dir/install-desktop-integration.sh"

    local missing=0 required_count=0
    local -a missing_files=()
    echo "Validation results:"
    echo "  Toolset: $(read_toolset_version "$utility_dir/nine-tool.sh")"
    local installed_toolset
    installed_toolset="$(read_toolset_version "$DEFAULT_APPIMAGE_DIR/Utilities/nine-tool.sh")"
    echo "  Installed toolset: $installed_toolset"
    for required in \
        "$appimage_path" \
        "$installer_path" \
        "$utility_dir/nine-removal.sh" \
        "$utility_dir/nine-tool.sh" \
        "$utility_dir/verify-build.sh"; do
        required_count=$((required_count + 1))
        if [ -f "$required" ]; then
            printf '  %-60s PASS\n' "${required#$display_root}"
        else
            printf '  %-60s FAIL\n' "${required#$display_root}"
            missing_files+=("$required")
            missing=1
        fi
    done

    if [ -n "$release_dir" ]; then
        if [ -f "$install_dir/CHECKSUMS.sha256" ]; then
            checksum_path="$install_dir/CHECKSUMS.sha256"
        else
            checksum_path="$install_dir/CHECKSUMS.txt"
        fi
        if [ -f "$checksum_path" ] &&
           (cd "$install_dir" && sha256sum -c "$(basename "$checksum_path")" >/dev/null 2>&1); then
            printf '  %-60s PASS\n' "${checksum_path#$display_root}"
        else
            printf '  %-60s FAIL\n' "${checksum_path#$display_root}"
            missing_files+=("$checksum_path")
            missing=1
        fi
    fi

    if [ "$missing" -ne 0 ]; then
        echo
        echo -e "${RED}Missing or invalid required release files:${NC}" >&2
        for required in "${missing_files[@]}"; do
            echo "  - $required" >&2
        done
        echo -e "${RED}Release is not ready to install.${NC}" >&2
        print_validation_recovery "${version:-unknown}" "$source_kind"
        return 1
    fi

    if ! bash -n "$installer_path" ||
       ! bash -n "$utility_dir/nine-tool.sh"; then
        echo -e "${RED}A required utility script has invalid shell syntax.${NC}" >&2
        echo -e "${RED}Release is not ready to install.${NC}" >&2
        print_validation_recovery "${version:-unknown}" "$source_kind"
        return 1
    fi

    local appimage_check="$appimage_path"
    if [ ! -x "$appimage_check" ]; then
        appimage_check="$temporary_dir/Nine-validation-AppImage"
        cp "$appimage_path" "$appimage_check"
        chmod +x "$appimage_check"
    fi

    if ! "$appimage_check" --appimage-version >/dev/null 2>&1; then
        echo -e "${RED}The AppImage could not start its runtime check: $appimage_path${NC}" >&2
        echo -e "${RED}Outcome: SYSTEM ACTION REQUIRED${NC}" >&2
        echo "The self-contained AppImage runtime could not execute on this system." >&2
        echo "Check architecture, execute permissions, mount restrictions, and AppArmor policy." >&2
        echo "The extracted fallback can be tested with --appimage-extract-and-run." >&2
        print_system_requirement_guidance
        return 1
    fi

    if [ "$(printf '%s\n%s\n' "1.3.0" "${version#v}" | sort -V | head -n 1)" = "1.3.0" ]; then
        local fuse_helper
        fuse_helper="$(command -v fusermount3 2>/dev/null || true)"
        printf '  %-60s %s\n' "fusermount3" "$([ -n "$fuse_helper" ] && echo PASS || echo MISSING)"
        printf '  %-60s %s\n' "/dev/fuse" "$([ -e /dev/fuse ] && echo PASS || echo MISSING)"
        if [ -z "$fuse_helper" ] || [ ! -e /dev/fuse ]; then
            echo
            echo -e "${RED}Outcome: SYSTEM ACTION REQUIRED FOR MOUNTED LAUNCH${NC}" >&2
            if [ -z "$fuse_helper" ]; then
                echo "Install the fuse3 package for this distribution to provide fusermount3." >&2
            fi
            if [ ! -e /dev/fuse ]; then
                echo "The Linux FUSE device /dev/fuse is unavailable." >&2
            fi
            echo "The package is valid; --appimage-extract-and-run remains available without mounting." >&2
            print_system_requirement_guidance
            return 1
        fi
    fi

    echo
    echo -e "${GREEN}Overall: READY TO INSTALL${NC}"

    if [ "$install_after" -eq 1 ]; then
        local reply
        read -r -p "Install now? [y/N] " reply
        if [[ "$reply" =~ ^[Yy]$ ]]; then
            bash "$installer_path" "$appimage_path"
            local latest_manifest
            latest_manifest="$(find_latest_manifest || true)"
            if [ -n "$latest_manifest" ] &&
               [ "$(awk -F= '$1=="PATH_ADDED_BY_NINE"{print $2; exit}' "$latest_manifest")" = "true" ]; then
                VALIDATION_PATH_REFRESH_REQUIRED=true
                VALIDATION_PATH_PROFILE="$(awk -F= '$1=="PATH_PROFILE"{print $2; exit}' "$latest_manifest")"
            fi
            return
        fi
        echo "Installation cancelled."
    else
        echo "Installation skipped in CI mode."
    fi

    if [ "$local_source" -eq 0 ] && [ "$keep_download" -eq 1 ]; then
        echo "Downloaded validation files retained at: $temporary_dir"
    elif [ "$local_source" -eq 0 ]; then
        echo "Temporary download and extraction files were removed."
    fi
}

show_status() {
    local manifest installed_on result warnings errors
    manifest="$(find_latest_manifest || true)"
    if [ -z "$manifest" ]; then
        echo -e "${RED}No Nine installation manifest was found in $DEFAULT_APPIMAGE_DIR.${NC}" >&2
        return 1
    fi

    echo "Nine Installation Status"
    echo "========================"
    echo "Manifest: $manifest"
    awk -F= '$1=="ACTIVE_TOOLSET_VERSION"{print "Toolset: " $2; exit}' "$manifest"
    echo

    installed_on="$(awk -F= '$1=="INSTALLED_ON"{sub($1"=",""); print; exit}' "$manifest")"
    result="$(awk -F= '$1=="INSTALL_SUCCESS"{print $2; exit}' "$manifest")"
    warnings="$(awk -F= '$1=="INSTALL_WARNINGS"{print $2; exit}' "$manifest")"
    errors="$(awk -F= '$1=="INSTALL_ERRORS"{print $2; exit}' "$manifest")"

    if [ -n "$installed_on" ]; then
        local formatted_install_time
        formatted_install_time="$(
            date -d "$installed_on" '+%Y-%m-%d %H:%M:%S %Z' 2>/dev/null ||
            date -j -f '%Y-%m-%dT%H:%M:%SZ' "$installed_on" '+%Y-%m-%d %H:%M:%S %Z' 2>/dev/null ||
            echo "$installed_on"
        )"
        echo "Installed: $formatted_install_time"
    else
        echo "Installed: unknown"
    fi
    echo "Result: $([ "$result" = "true" ] && echo successful || echo completed-with-errors)"
    echo "Warnings: ${warnings:-0}"
    echo "Errors: ${errors:-0}"
    echo
    echo "Active Installation"
    echo "-------------------"
    awk -F= '
        $1=="APPIMAGE_PATH" { print "Active AppImage: " substr($0,index($0,"=")+1) }
        $1=="APP_INSTALL_DIR" { print "Install path: " substr($0,index($0,"=")+1) }
        $1=="UTILITIES_DIR" { print "Utilities path: " substr($0,index($0,"=")+1) }
        $1=="USER_BIN_DIR" { print "Command path: " substr($0,index($0,"=")+1) }
        $1=="DESKTOP_FILE" { print "Desktop entry: " substr($0,index($0,"=")+1) }
        $1=="ICON_FILE" { print "Icon: " substr($0,index($0,"=")+1) }
    ' "$manifest"

    echo
    echo "Integration Steps"
    echo "-----------------"
    awk -F= '
        $1 ~ /^UTILITY_/ || $1 == "DESKTOP_ENTRY" || $1 == "ICON_ENTRY" ||
        $1 == "COMMAND_NINE" || $1 == "COMMAND_NINE_TOOL" || $1 == "COMMAND_NINE_TOOL_SH" {
            printf "%-34s %s\n", $1 ":", $2
        }
    ' "$manifest"

    echo
    echo "System Integration"
    echo "------------------"
    awk -F= '
        $1 == "APPIMAGE_RUNTIME" ||
        $1 == "FUSE_HELPER" || $1 == "FUSE_DEVICE" ||
        $1 == "FUSE3_PACKAGE" || $1 == "FUSE3_INSTALLED_BY_NINE" ||
        $1 == "FUSE2_PACKAGE" || $1 == "FUSE2_INSTALLED_BY_NINE" ||
        $1 == "APPARMOR_PROFILE_PATH" || $1 == "APPARMOR_PROFILE_INSTALLED_BY_NINE" ||
        $1 == "PATH_ADDED_BY_NINE" {
            printf "%-34s %s\n", $1 ":", $2
        }
    ' "$manifest"
}

usage() {
    if [ "$INVOKED_NAME" = "nine" ]; then
        echo "Usage: nine [<version> | path-to-Nine-<version>-x86_64.AppImage]"
        echo "Starts the newest installed AppImage, the requested installed version, or the supplied path."
        return
    fi

    sed -n '3,21p' "$0" | sed 's/^# \{0,1\}//'
}

# Runs a sibling script, passing every remaining argument through unchanged.
run_script() {
    local script="$SCRIPT_DIR/$1"
    shift
    if [ ! -f "$script" ]; then
        echo -e "${RED}Error: $(basename "$script") was not found in $SCRIPT_DIR${NC}" >&2
        exit 1
    fi
    exec bash "$script" "$@"
}

if [ "$INVOKED_NAME" = "nine" ]; then
    case "${1:-}" in
        -h|--help)
            usage
            exit 0
            ;;
    esac
    set -- start "$@"
fi

if [ $# -eq 0 ]; then
    usage
    exit 1
fi

COMMAND="$1"
shift

case "$COMMAND" in
    install)
        case "${1:-}" in
            -h|--help)
                echo "Usage: nine-tool.sh install [<version> | --latest | --local path-to-release-directory]"
                echo "With no source, downloads and installs the latest GitHub release."
                echo "A version such as 1.2.2 selects that GitHub release."
                echo "--local installs from an extracted release directory."
                exit 0
                ;;
            --latest)
                if [ "$#" -ne 1 ]; then
                    echo -e "${RED}Error: --latest does not accept another install path.${NC}" >&2
                    exit 1
                fi
                install_latest_release
                exit $?
                ;;
            --local)
                if [ "$#" -ne 2 ] || [ -z "$2" ]; then
                    echo -e "${RED}Error: --local requires exactly one extracted release directory.${NC}" >&2
                    exit 1
                fi
                install_local_release "$2"
                exit $?
                ;;
        esac
        if [ "$#" -eq 0 ]; then
            install_online_release
            exit $?
        fi
        if [ "$#" -eq 1 ] &&
           [[ "$1" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
            install_online_release "$1"
            exit $?
        fi
        echo -e "${RED}Error: install accepts a release version or --local <directory>.${NC}" >&2
        echo "Use 'nine-tool install --help' for examples." >&2
        exit 1
        ;;
    repair)
        case "${1:-}" in
            -h|--help)
                echo "Usage: nine-tool.sh repair [<version>]"
                echo "Repairs desktop integration, command symlinks, utilities, and manifest."
                echo "With an explicit version, a missing AppImage is restored from its verified release."
                echo "When omitted, the version matching the current toolset is used."
                exit 0
                ;;
        esac
        if [ "$#" -eq 0 ]; then
            DEFAULT_VERSION="$(read_toolset_version "$SCRIPT_DIR/nine-tool.sh")"
            if [ "$DEFAULT_VERSION" = "0" ]; then
                echo -e "${RED}Error: the current toolset version could not be determined.${NC}" >&2
                exit 1
            fi
            repair_online_release "$DEFAULT_VERSION"
            exit $?
        elif [ "$#" -eq 1 ] &&
             [[ "$1" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
            DEFAULT_APPIMAGE="$DEFAULT_APPIMAGE_DIR/Nine-${1#v}-x86_64.AppImage"
            repair_online_release "$1"
            exit $?
        else
            echo -e "${RED}Error: repair accepts at most one installed version.${NC}" >&2
            exit 1
        fi
        NINE_INSTALL_CONTEXT=repair run_script install-desktop-integration.sh "$@"
        ;;
    start)
        case "${1:-}" in
            -h|--help)
                echo "Usage: nine-tool start [path-to-Nine-<version>-x86_64.AppImage]"
                echo "Starts the newest installed AppImage when the path is omitted."
                exit 0
                ;;
        esac

        if [ "$#" -gt 1 ]; then
            echo -e "${RED}Error: start accepts at most one AppImage path.${NC}" >&2
            exit 1
        fi

        if [ "$#" -eq 1 ]; then
            if [[ "$1" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
                VERSION="${1#v}"
                APPIMAGE="$DEFAULT_APPIMAGE_DIR/Nine-$VERSION-x86_64.AppImage"
                if [ ! -f "$APPIMAGE" ]; then
                    echo -e "${RED}Nine $VERSION was not found in $DEFAULT_APPIMAGE_DIR.${NC}" >&2
                    exit 1
                fi
            else
                APPIMAGE="$1"
            fi
        else
            APPIMAGE="$(find_latest_installed_appimage || true)"
        fi

        if [ -z "$APPIMAGE" ]; then
            echo -e "${RED}Error: no installed AppImage was found in $DEFAULT_APPIMAGE_DIR.${NC}" >&2
            exit 1
        fi
        if [ ! -f "$APPIMAGE" ]; then
            echo -e "${RED}Error: AppImage not found at: $APPIMAGE${NC}" >&2
            exit 1
        fi

        exec "$APPIMAGE"
        ;;
    status)
        if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
            echo "Usage: nine-tool status"
            echo "Prints the newest installation manifest and integration validation results."
            exit 0
        fi
        if [ "$#" -ne 0 ]; then
            echo -e "${RED}Error: status does not accept arguments.${NC}" >&2
            exit 1
        fi
        show_status
        ;;
    validate)
        VALIDATE_SOURCE=""
        VALIDATE_INSTALL=1
        VALIDATE_KEEP_DOWNLOAD=0
        while [ "$#" -gt 0 ]; do
            case "$1" in
                --latest)
                    [ -z "$VALIDATE_SOURCE" ] || {
                        echo -e "${RED}Error: validate accepts only one release source.${NC}" >&2
                        exit 1
                    }
                    VALIDATE_SOURCE="--latest"
                    ;;
                --ci-mode)
                    VALIDATE_INSTALL=0
                    ;;
                --keep-download)
                    VALIDATE_KEEP_DOWNLOAD=1
                    ;;
                -h|--help)
                    echo "Usage: nine-tool validate [--latest | release-version | path-to-release | path-to-Linux.tar.gz] [--ci-mode] [--keep-download]"
                    echo "Verifies checksums, archive safety, required files, utility syntax, and AppImage readability."
                    echo "Use --ci-mode to skip the install prompt and perform validation only."
                    echo "Writes the report to terminal and ~/Downloads/nine-<version>-validation.log."
                    exit 0
                    ;;
                -*)
                    echo -e "${RED}Error: unknown validate option: $1${NC}" >&2
                    exit 1
                    ;;
                *)
                    [ -z "$VALIDATE_SOURCE" ] || {
                        echo -e "${RED}Error: validate accepts only one release source.${NC}" >&2
                        exit 1
                    }
                    VALIDATE_SOURCE="$1"
                    ;;
            esac
            shift
        done
        [ -n "$VALIDATE_SOURCE" ] || VALIDATE_SOURCE="--latest"
        validate_release "$VALIDATE_SOURCE" "$VALIDATE_INSTALL" "$VALIDATE_KEEP_DOWNLOAD"
        ;;
    remove)
        case "${1:-}" in
            -h|--help)
                echo "Usage: nine-tool remove [<version> | --all] [options]"
                echo "With no version, removes the newest installed AppImage."
                echo "--all removes all versions, data, and the database encryption key."
                echo "--keep-appimages removes desktop integration but retains installed AppImages."
                echo
                echo "Advanced options:"
                echo "  --remove-data --remove-keychain --remove-keychain-only"
                echo "  --dry-run --silent"
                exit 0
                ;;
        esac

        if [ "$#" -eq 0 ]; then
            APPIMAGE="$(find_latest_installed_appimage || true)"
            if [ -z "$APPIMAGE" ]; then
                echo -e "${RED}Error: no installed AppImage was found in $DEFAULT_APPIMAGE_DIR.${NC}" >&2
                exit 1
            fi
            run_script nine-removal.sh --only "$(basename "$APPIMAGE")"
        fi

        if [ "$#" -eq 1 ] &&
           [[ "$1" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.]+)?$ ]]; then
            APPIMAGE="$DEFAULT_APPIMAGE_DIR/Nine-${1#v}-x86_64.AppImage"
            if [ ! -f "$APPIMAGE" ]; then
                echo -e "${RED}Error: installed version was not found: $APPIMAGE${NC}" >&2
                exit 1
            fi
            run_script nine-removal.sh --only "$(basename "$APPIMAGE")"
        fi

        run_script nine-removal.sh "$@"
        ;;
    diagnose)
        run_script diagnose-startup.sh "$@"
        ;;
    verify)
        run_script verify-build.sh "$@"
        ;;
    help|-h|--help)
        usage
        ;;
    *)
        echo -e "${RED}Error: unknown command: $COMMAND${NC}" >&2
        usage
        exit 1
        ;;
esac
