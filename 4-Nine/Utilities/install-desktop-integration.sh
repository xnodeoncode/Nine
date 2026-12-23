#!/bin/bash
# NINE_TOOLSET_VERSION=1.3.0
#
# Nine Desktop Integration Installer
# Adds Nine to the application launcher for the Nine Property Management AppImage:
#   - copies the AppImage to ~/Applications/Nine (the original is left where it is)
#   - copies every script in this script's folder to ~/Applications/Nine/Utilities
#   - creates the launcher entry and icon
#
# Usage: 
#   First make this script executable: chmod +x install-desktop-integration.sh
#   Then run: ./install-desktop-integration.sh /path/to/Nine-1.0.0-x86_64.AppImage
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if AppImage path provided
if [ $# -eq 0 ]; then
    echo -e "${RED}Error: No AppImage path provided${NC}"
    echo "Usage: $0 /path/to/Nine.AppImage"
    exit 1
fi

APPIMAGE_PATH="$1"

# Check if AppImage exists
if [ ! -f "$APPIMAGE_PATH" ]; then
    echo -e "${RED}Error: AppImage not found at: $APPIMAGE_PATH${NC}"
    exit 1
fi

# Get absolute path
APPIMAGE_PATH="$(readlink -f "$APPIMAGE_PATH")"
APPIMAGE_DIR="$(dirname "$APPIMAGE_PATH")"
APPIMAGE_NAME="$(basename "$APPIMAGE_PATH")"
# Get version from filename (assumes format Nine-1.0.0-x86_64.AppImage)
# APPIMAGE_VERSION="$(echo "$APPIMAGE_NAME" | sed 's/Nine-\(.*\)-x86_64\.AppImage/\1/')"

# Extract version from filename (robust parsing) using parameter expansion
APPIMAGE_VERSION="${APPIMAGE_NAME#Nine-}"   # strip prefix
APPIMAGE_VERSION="${APPIMAGE_VERSION%-x86_64.AppImage}"  # strip suffix

echo -e "${GREEN}Nine Desktop Integration Installer${NC}"
echo "========================================"
echo ""

SCRIPT_PATH="$(readlink -f "$0")"
INSTALL_SUCCESS=true
INSTALL_WARNINGS=0
INSTALL_ERRORS=0

echo "AppImage: $APPIMAGE_NAME"
echo "Location: $APPIMAGE_DIR"
echo ""

APP_INSTALL_DIR="$HOME/Applications/Nine"
NINE_INSTALL_CONTEXT="${NINE_INSTALL_CONTEXT:-install}"
PREVIOUS_MANIFEST="$(
    find "$APP_INSTALL_DIR" -maxdepth 1 -type f -name 'install-*.manifest' \
        -print 2>/dev/null | sort | tail -n 1
)"
previous_manifest_value() {
    local key="$1"
    [ -f "$PREVIOUS_MANIFEST" ] || return 1
    awk -F= -v key="$key" '
        index($0, key "=") == 1 {
            print substr($0, length(key) + 2)
            exit
        }
    ' "$PREVIOUS_MANIFEST"
}

if [ "$NINE_INSTALL_CONTEXT" = "install" ] || [ "$NINE_INSTALL_CONTEXT" = "repair" ]; then
    DATA_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/Nine"
    EXISTING_DATABASE="$(find "$DATA_DIR" -maxdepth 1 -type f -name 'app_v*.db' -print 2>/dev/null | sort -V | tail -n 1)"
    if [ -n "$EXISTING_DATABASE" ]; then
        echo -e "${YELLOW}Nine $APPIMAGE_VERSION database found:${NC}"
        echo "  $EXISTING_DATABASE"
        echo "Create a recovery backup before installation:"
        echo "  1. Open the application."
        echo "  2. Navigate to Application > Manage Database."
        echo "  3. Click Export Unencrypted Backup and enter the database password."
        echo "     If the database is not encrypted, click Create Manual Backup instead."
        echo "The backup will be created in $DATA_DIR/Backups/."
        echo "Store an unencrypted backup securely; it contains sensitive data."
        echo "Close Nine completely after the backup is confirmed."
        if [ ! -t 0 ]; then
            echo -e "${RED}Database pre-upgrade confirmation requires an interactive terminal.${NC}"
            exit 1
        fi
        read -r -p "Backup complete? Continue with installation? [y/N] " BACKUP_CONFIRMATION
        if [[ ! "$BACKUP_CONFIRMATION" =~ ^[Yy]$ ]]; then
            echo -e "${RED}Installation cancelled. No application files were changed.${NC}"
            exit 1
        fi
        if pgrep -f '\.mount_Nine|resources/bin/Nine' >/dev/null 2>&1; then
            echo -e "${RED}Nine is still running. Close all Nine windows and retry installation.${NC}"
            exit 1
        fi
    fi
fi

# Current Nine AppImages require the FUSE2 library (libfuse.so.2).
# FUSE3 may also be installed and must remain untouched.
FUSE2_INSTALLED_BY_NINE="$(previous_manifest_value FUSE2_INSTALLED_BY_NINE 2>/dev/null || echo false)"
APPARMOR_PROFILE_INSTALLED_BY_NINE="$(previous_manifest_value APPARMOR_PROFILE_INSTALLED_BY_NINE 2>/dev/null || echo false)"

# Register the recovery tool before system dependency or application integration work.
# If a later step fails, the user can still diagnose, retry, repair, or remove Nine.
UTILITIES_DIR="$APP_INSTALL_DIR/Utilities"
USER_BIN_DIR="$HOME/.local/bin"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
mkdir -p "$APP_INSTALL_DIR" "$UTILITIES_DIR" "$USER_BIN_DIR"

read_toolset_version() {
    local script_path="$1"
    local version
    version="$(sed -n 's/^# NINE_TOOLSET_VERSION=1.3.0//p' "$script_path" 2>/dev/null | head -n 1)"
    echo "${version:-0}"
}

INCOMING_TOOLSET_VERSION="$(read_toolset_version "$SCRIPT_DIR/nine-tool.sh")"
INSTALLED_TOOLSET_VERSION="$(read_toolset_version "$UTILITIES_DIR/nine-tool.sh")"
UPDATE_TOOLSET=true
if [ "$INCOMING_TOOLSET_VERSION" != "$INSTALLED_TOOLSET_VERSION" ] &&
   [ "$(printf '%s\n%s\n' "$INCOMING_TOOLSET_VERSION" "$INSTALLED_TOOLSET_VERSION" | sort -V | head -n 1)" = "$INCOMING_TOOLSET_VERSION" ]; then
    UPDATE_TOOLSET=false
fi

copy_script() {
    local source_file="$1"
    local name target_file
    name="$(basename "$source_file")"
    target_file="$UTILITIES_DIR/$name"
    if [ "$source_file" -ef "$target_file" ]; then
        [[ "$name" == *.sh ]] && chmod +x "$target_file"
        echo "✓ $name already in $UTILITIES_DIR/"
    elif cp -f "$source_file" "$target_file"; then
        [[ "$name" == *.sh ]] && chmod +x "$target_file"
        echo "✓ Copied $name to $UTILITIES_DIR/"
    else
        INSTALL_SUCCESS=false
        INSTALL_ERRORS=$((INSTALL_ERRORS + 1))
        echo -e "${RED}Error: could not copy $name to $UTILITIES_DIR/${NC}" >&2
    fi
}

if [ "$UPDATE_TOOLSET" = "true" ]; then
    echo "Installing toolset $INCOMING_TOOLSET_VERSION."
    for source_file in "$SCRIPT_DIR"/*.sh "$SCRIPT_DIR"/*.ps1; do
        [ -f "$source_file" ] && copy_script "$source_file"
    done
else
    echo "Keeping installed toolset $INSTALLED_TOOLSET_VERSION (incoming $INCOMING_TOOLSET_VERSION)."
fi

for expected_script in \
    diagnose-startup.sh \
    install-desktop-integration.sh \
    nine-removal.sh \
    nine-tool.sh \
    verify-build.sh; do
    if [ ! -f "$UTILITIES_DIR/$expected_script" ]; then
        INSTALL_SUCCESS=false
        INSTALL_ERRORS=$((INSTALL_ERRORS + 1))
        echo -e "${RED}Error: expected recovery utility $expected_script is unavailable.${NC}" >&2
    elif ! chmod +x "$UTILITIES_DIR/$expected_script"; then
        INSTALL_SUCCESS=false
        INSTALL_ERRORS=$((INSTALL_ERRORS + 1))
        echo -e "${RED}Error: could not make recovery utility $expected_script executable.${NC}" >&2
    elif [ -x "$UTILITIES_DIR/$expected_script" ]; then
        echo "✓ Made $expected_script executable"
    fi
done
if [ ! -f "$UTILITIES_DIR/nine-tool.sh" ]; then
    exit 1
fi

register_command() {
    local command_name="$1"
    local command_path="$USER_BIN_DIR/$command_name"

    if [ -e "$command_path" ] || [ -L "$command_path" ]; then
        if [ "$(readlink -f "$command_path" 2>/dev/null || true)" = "$(readlink -f "$UTILITIES_DIR/nine-tool.sh")" ]; then
            echo "✓ $command_name is already registered"
            return 0
        fi

        INSTALL_WARNINGS=$((INSTALL_WARNINGS + 1))
        echo -e "${YELLOW}Warning: $command_path already exists; it was left unchanged.${NC}" >&2
        return 0
    fi

    ln -s "$UTILITIES_DIR/nine-tool.sh" "$command_path"
    echo "✓ Registered $command_name at $command_path"
}

register_command "nine-tool"
register_command "nine-tool.sh"
register_command "nine"

if [ -f "$HOME/.bash_profile" ]; then
    PATH_PROFILE="$HOME/.bash_profile"
elif [ -f "$HOME/.bash_login" ]; then
    PATH_PROFILE="$HOME/.bash_login"
else
    PATH_PROFILE="$HOME/.profile"
fi
PATH_ADDED_BY_NINE="$(previous_manifest_value PATH_ADDED_BY_NINE 2>/dev/null || echo false)"
case ":${PATH:-}:" in
    *":$USER_BIN_DIR:"*)
        echo "✓ $USER_BIN_DIR is already in PATH"
        ;;
    *)
        echo "$USER_BIN_DIR is not currently in PATH."
        printf "Add it to %s for future terminal sessions? [y/N] " "$PATH_PROFILE"
        read -r ADD_LOCAL_BIN_PATH
        if [[ "$ADD_LOCAL_BIN_PATH" =~ ^[Yy]$ ]]; then
            if ! grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$PATH_PROFILE" 2>/dev/null; then
                {
                    echo
                    echo "# Added by Nine desktop integration"
                    echo 'export PATH="$HOME/.local/bin:$PATH"'
                } >> "$PATH_PROFILE"
                PATH_ADDED_BY_NINE=true
                echo "✓ Added $USER_BIN_DIR to $PATH_PROFILE"
            fi
            PATH_REFRESH_REQUIRED=true
        else
            echo "Skipped PATH update. Invoke the tool through:"
            echo "  $USER_BIN_DIR/nine-tool"
        fi
        ;;
esac
echo ""

fuse2_is_available() {
    if command -v ldconfig > /dev/null 2>&1 &&
       ldconfig -p 2>/dev/null | grep -q 'libfuse\.so\.2'; then
        return 0
    fi

    for library_path in \
        /lib/libfuse.so.2 \
        /lib64/libfuse.so.2 \
        /usr/lib/libfuse.so.2 \
        /usr/lib64/libfuse.so.2; do
        [ -e "$library_path" ] && return 0
    done

    return 1
}

detect_linux_family() {
    local os_release_file="${NINE_OS_RELEASE_FILE:-/etc/os-release}"
    if [ -r "$os_release_file" ]; then
        # shellcheck disable=SC1091
        . "$os_release_file"
    fi

    DISTRO_ID="${ID:-unknown}"
    DISTRO_VERSION="${VERSION_ID:-unknown}"
    DISTRO_ID_LIKE="${ID_LIKE:-}"

    case " $DISTRO_ID $DISTRO_ID_LIKE " in
        *" rhel "*|*" fedora "*|*" centos "*)
            DISTRO_FAMILY="rhel"
            ;;
        *" ubuntu "*|*" debian "*)
            DISTRO_FAMILY="debian"
            ;;
        *" arch "*|*" endeavouros "*)
            DISTRO_FAMILY="arch"
            ;;
        *)
            DISTRO_FAMILY="unknown"
            ;;
    esac
}

get_fuse2_package() {
    case "$DISTRO_FAMILY" in
        rhel)
            echo "fuse-libs"
            ;;
        debian)
            if [ "$(printf '%s\n%s\n' "24.04" "$DISTRO_VERSION" | sort -V | head -n 1)" = "24.04" ]; then
                echo "libfuse2t64"
            else
                echo "libfuse2"
            fi
            ;;
        arch)
            echo "fuse2"
            ;;
        *)
            echo ""
            ;;
    esac
}

get_fuse2_install_command() {
    local package="$1"
    case "$DISTRO_FAMILY" in
        rhel) echo "sudo dnf install $package" ;;
        debian) echo "sudo apt install $package" ;;
        arch) echo "sudo pacman -S $package" ;;
        *) echo "" ;;
    esac
}

install_fuse2_package() {
    local package="$1"
    case "$DISTRO_FAMILY" in
        rhel)
            sudo dnf install -y "$package"
            ;;
        debian)
            sudo apt update && sudo apt install -y "$package"
            ;;
        arch)
            sudo pacman -S --needed --noconfirm "$package"
            ;;
        *)
            return 1
            ;;
    esac
}

detect_linux_family
FUSE2_PACKAGE="$(get_fuse2_package)"
FUSE2_INSTALL_COMMAND="$(get_fuse2_install_command "$FUSE2_PACKAGE")"

if fuse2_is_available; then
    echo "✓ FUSE2 library detected (libfuse.so.2)"
else
    echo -e "${YELLOW}FUSE2 library not found (libfuse.so.2).${NC}"
    echo "Current Nine AppImages require FUSE2. An existing FUSE3 installation is not replaced."
    if [ -z "$FUSE2_PACKAGE" ] || [ -z "$FUSE2_INSTALL_COMMAND" ]; then
        echo -e "${RED}Error: could not determine the FUSE2 package for $DISTRO_ID $DISTRO_VERSION.${NC}"
        echo "Install the package that provides libfuse.so.2, or run the AppImage with --appimage-extract-and-run."
        exit 1
    fi

    echo "Detected distribution: $DISTRO_ID $DISTRO_VERSION ($DISTRO_FAMILY family)"
    echo "Required package: $FUSE2_PACKAGE"
    echo "Install command: $FUSE2_INSTALL_COMMAND"
    printf "Install %s now? [y/N] " "$FUSE2_PACKAGE"
    read -r INSTALL_FUSE2
    if [[ ! "$INSTALL_FUSE2" =~ ^[Yy]$ ]]; then
        echo -e "${RED}Installation cancelled. Install $FUSE2_PACKAGE and run this script again.${NC}"
        echo "Alternatively, launch the AppImage with --appimage-extract-and-run."
        exit 1
    fi

    echo "Installing $FUSE2_PACKAGE..."
    install_fuse2_package "$FUSE2_PACKAGE"

    if ! fuse2_is_available; then
        echo -e "${RED}Error: $FUSE2_PACKAGE was installed, but libfuse.so.2 was not found.${NC}"
        exit 1
    fi
    FUSE2_INSTALLED_BY_NINE=true
    echo -e "${GREEN}✓ FUSE2 library is available${NC}"
fi

echo ""

# Copy the AppImage to ~/Applications/Nine/ (the original is left where it was)
if [ "$APPIMAGE_PATH" -ef "$APP_INSTALL_DIR/$APPIMAGE_NAME" ]; then
    echo "✓ AppImage already in $APP_INSTALL_DIR/"
else
    echo "Copying AppImage to $APP_INSTALL_DIR/..."
    cp -f "$APPIMAGE_PATH" "$APP_INSTALL_DIR/$APPIMAGE_NAME" || { echo -e "${RED}Error: could not copy the AppImage to $APP_INSTALL_DIR/${NC}"; exit 1; }
    echo -e "${GREEN}✓ Copied to: $APP_INSTALL_DIR/$APPIMAGE_NAME${NC}"
fi
APPIMAGE_PATH="$APP_INSTALL_DIR/$APPIMAGE_NAME"
APPIMAGE_DIR="$APP_INSTALL_DIR"

# Make AppImage executable
chmod +x "$APPIMAGE_PATH"
echo "✓ Made AppImage executable"

install_apparmor_profile() {
    local profile_file="/etc/apparmor.d/nine-appimage"
    local profile_temp
    local appimage_pattern="@{HOME}/Applications/Nine/Nine-*-x86_64.AppImage"
    profile_temp="$(mktemp)"

    cat > "$profile_temp" <<EOF
abi <abi/4.0>,
include <tunables/global>

profile nine-appimage $appimage_pattern flags=(unconfined) {
  userns,
}
EOF

    if sudo install -m 0644 "$profile_temp" "$profile_file" &&
       sudo apparmor_parser -r "$profile_file"; then
        rm -f -- "$profile_temp"
        APPARMOR_PROFILE_INSTALLED_BY_NINE=true
        APPARMOR_PROFILE_PATH="$profile_file"
        echo -e "${GREEN}✓ Installed and loaded AppArmor profile: $profile_file${NC}"
        return 0
    fi

    rm -f -- "$profile_temp"
    INSTALL_WARNINGS=$((INSTALL_WARNINGS + 1))
    echo -e "${YELLOW}Warning: could not install or load the AppArmor profile.${NC}" >&2
    return 1
}

apparmor_is_enabled() {
    if [ -r /sys/module/apparmor/parameters/enabled ] &&
       [ "$(tr -d '[:space:]' < /sys/module/apparmor/parameters/enabled)" = "Y" ]; then
        return 0
    fi

    command -v aa-status > /dev/null 2>&1 && aa-status --enabled > /dev/null 2>&1
}

if apparmor_is_enabled &&
   command -v apparmor_parser > /dev/null 2>&1; then
    APPARMOR_PROFILE_PATH="/etc/apparmor.d/nine-appimage"
    if [ -f "$APPARMOR_PROFILE_PATH" ]; then
        echo "✓ An AppArmor profile for Nine is already present"
    else
        echo -e "${YELLOW}This system uses AppArmor.${NC}"
        echo "A targeted AppArmor profile may be needed for Electron's sandbox."
        echo "Profile path: $APPARMOR_PROFILE_PATH"
        echo "The profile applies only to: ~/Applications/Nine/Nine-*-x86_64.AppImage"
        printf "Install and load this AppArmor profile? [y/N] "
        read -r INSTALL_APPARMOR_PROFILE
        if [[ "$INSTALL_APPARMOR_PROFILE" =~ ^[Yy]$ ]]; then
            install_apparmor_profile || true
        else
            echo "Skipped AppArmor profile installation. Nine may require manual profile setup."
        fi
    fi
elif apparmor_is_enabled; then
    echo -e "${YELLOW}AppArmor is enabled, but no AppArmor parser was detected.${NC}"
    echo "If Nine reports a chrome-sandbox error, follow the Installation Guide."
fi

echo ""

# Create directories
mkdir -p ~/.local/share/applications
mkdir -p ~/.local/share/icons/hicolor/512x512/apps

# Remove any stale Aquiis files (Nine was previously named Aquiis)
if [ -f ~/.local/share/applications/aquiis.desktop ]; then
    rm ~/.local/share/applications/aquiis.desktop
    echo "✓ Removed legacy Aquiis desktop entry"
fi
if [ -f ~/.local/share/icons/hicolor/512x512/apps/aquiis.png ]; then
    rm ~/.local/share/icons/hicolor/512x512/apps/aquiis.png
    echo "✓ Removed legacy Aquiis icon"
fi
if [ -d "$HOME/Applications/Aquiis" ]; then
    echo -e "${YELLOW}Note: Legacy Aquiis app found at ~/Applications/Aquiis/ — remove it manually if no longer needed.${NC}"
fi

# Extract icon from inside the AppImage.
# Note: selective extraction (passing a filename to --appimage-extract) is not
# supported by all runtimes -- always do a full extract then pick the file out.
ICON_PATH="application-x-executable"
EXTRACT_WORKDIR="$(mktemp -d)"

echo "Extracting icon from AppImage..."
(cd "$EXTRACT_WORKDIR" && "$APPIMAGE_PATH" --appimage-extract > /dev/null 2>&1) || true

if [ -f "$EXTRACT_WORKDIR/squashfs-root/usr/share/icons/hicolor/512x512/apps/nine.png" ]; then
    cp "$EXTRACT_WORKDIR/squashfs-root/usr/share/icons/hicolor/512x512/apps/nine.png" \
        ~/.local/share/icons/hicolor/512x512/apps/nine.png
    ICON_PATH="nine"
    echo "✓ Extracted and installed icon from AppImage"
elif [ -f "$EXTRACT_WORKDIR/squashfs-root/nine.png" ]; then
    cp "$EXTRACT_WORKDIR/squashfs-root/nine.png" \
        ~/.local/share/icons/hicolor/512x512/apps/nine.png
    ICON_PATH="nine"
    echo "✓ Extracted and installed icon from AppImage"
elif [ -L "$EXTRACT_WORKDIR/squashfs-root/.DirIcon" ] || [ -f "$EXTRACT_WORKDIR/squashfs-root/.DirIcon" ]; then
    cp -L "$EXTRACT_WORKDIR/squashfs-root/.DirIcon" \
        ~/.local/share/icons/hicolor/512x512/apps/nine.png
    ICON_PATH="nine"
    echo "✓ Extracted and installed icon from AppImage (.DirIcon)"
else
    INSTALL_WARNINGS=$((INSTALL_WARNINGS + 1))
    echo -e "${YELLOW}Warning: Could not extract icon from AppImage. Using generic icon.${NC}"
fi

rm -rf "$EXTRACT_WORKDIR"

# Create desktop entry
cat > ~/.local/share/applications/nine.desktop << EOF
[Desktop Entry]
Name=Nine Property Management
Comment=Multi-tenant property management system for DIY landlords and property managers
Exec=${APPIMAGE_PATH}
Icon=${ICON_PATH}
Type=Application
Categories=Office;Finance;
Terminal=false
StartupWMClass=Nine Property Management
X-AppImage-Version=${APPIMAGE_VERSION}
Keywords=property;management;landlord;rental;lease;tenant;invoice;
EOF

echo "✓ Created desktop entry"

# Make desktop file executable
chmod +x ~/.local/share/applications/nine.desktop
echo "✓ Made desktop entry executable"

# Update desktop database
if command -v update-desktop-database &> /dev/null; then
    update-desktop-database ~/.local/share/applications/
    echo "✓ Updated desktop database"
else
    INSTALL_WARNINGS=$((INSTALL_WARNINGS + 1))
    echo -e "${YELLOW}Warning: update-desktop-database not found. You may need to log out and back in.${NC}"
fi

# Update icon cache
if command -v gtk-update-icon-cache &> /dev/null; then
    gtk-update-icon-cache -f -t ~/.local/share/icons/hicolor/ 2>/dev/null || true
    echo "✓ Updated icon cache"
elif command -v xdg-icon-resource &> /dev/null; then
    xdg-icon-resource forceupdate 2>/dev/null || true
    echo "✓ Updated icon cache"
else
    INSTALL_WARNINGS=$((INSTALL_WARNINGS + 1))
    echo -e "${YELLOW}Warning: no supported icon-cache updater was found.${NC}"
fi

# Record the integration changes and validation outcome after all optional
# integration checks have run. This file contains no credentials.
MANIFEST_TIMESTAMP="$(date -u +%Y%m%dT%H%M%S%NZ)"
MANIFEST_FILE="$APP_INSTALL_DIR/install-$MANIFEST_TIMESTAMP.manifest"
MANIFEST_TEMP="$(mktemp "$APP_INSTALL_DIR/.install.manifest.XXXXXX")"
cat > "$MANIFEST_TEMP" << EOF
LOG_VERSION=1
INSTALL_SUCCESS=$INSTALL_SUCCESS
INSTALL_WARNINGS=$INSTALL_WARNINGS
INSTALL_ERRORS=$INSTALL_ERRORS
APP_INSTALL_DIR=$APP_INSTALL_DIR
APPIMAGE_PATH=$APPIMAGE_PATH
UTILITIES_DIR=$UTILITIES_DIR
USER_BIN_DIR=$USER_BIN_DIR
PATH_PROFILE=$PATH_PROFILE
PATH_ADDED_BY_NINE=$PATH_ADDED_BY_NINE
COMMAND_FILES=$USER_BIN_DIR/nine-tool,$USER_BIN_DIR/nine-tool.sh,$USER_BIN_DIR/nine
UTILITY_DIAGNOSE_STARTUP=$([ -x "$UTILITIES_DIR/diagnose-startup.sh" ] && echo executable || echo missing)
UTILITY_INSTALL_DESKTOP=$([ -x "$UTILITIES_DIR/install-desktop-integration.sh" ] && echo executable || echo missing)
UTILITY_REMOVAL=$([ -x "$UTILITIES_DIR/nine-removal.sh" ] && echo executable || echo missing)
UTILITY_TOOL=$([ -x "$UTILITIES_DIR/nine-tool.sh" ] && echo executable || echo missing)
UTILITY_VERIFY_BUILD=$([ -x "$UTILITIES_DIR/verify-build.sh" ] && echo executable || echo missing)
INCOMING_TOOLSET_VERSION=$INCOMING_TOOLSET_VERSION
ACTIVE_TOOLSET_VERSION=$(read_toolset_version "$UTILITIES_DIR/nine-tool.sh")
DESKTOP_ENTRY=$([ -f "$HOME/.local/share/applications/nine.desktop" ] && echo present || echo missing)
ICON_ENTRY=$([ -f "$HOME/.local/share/icons/hicolor/512x512/apps/nine.png" ] && echo present || echo missing)
COMMAND_NINE=$([ -L "$USER_BIN_DIR/nine" ] && echo present || echo missing)
COMMAND_NINE_TOOL=$([ -L "$USER_BIN_DIR/nine-tool" ] && echo present || echo missing)
COMMAND_NINE_TOOL_SH=$([ -L "$USER_BIN_DIR/nine-tool.sh" ] && echo present || echo missing)
DESKTOP_FILE=$HOME/.local/share/applications/nine.desktop
ICON_FILE=$HOME/.local/share/icons/hicolor/512x512/apps/nine.png
FUSE2_PACKAGE=${FUSE2_PACKAGE:-}
FUSE2_INSTALLED_BY_NINE=$FUSE2_INSTALLED_BY_NINE
APPARMOR_PROFILE_PATH=${APPARMOR_PROFILE_PATH:-}
APPARMOR_PROFILE_INSTALLED_BY_NINE=$APPARMOR_PROFILE_INSTALLED_BY_NINE
INSTALLED_ON=$(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF
chmod 600 "$MANIFEST_TEMP"
mv -f "$MANIFEST_TEMP" "$MANIFEST_FILE"

echo
echo "Integration validation:"
printf '  %-32s %s\n' "diagnose-startup.sh" "$([ -x "$UTILITIES_DIR/diagnose-startup.sh" ] && echo EXECUTABLE || echo MISSING/NOT-EXECUTABLE)"
printf '  %-32s %s\n' "install-desktop-integration.sh" "$([ -x "$UTILITIES_DIR/install-desktop-integration.sh" ] && echo EXECUTABLE || echo MISSING/NOT-EXECUTABLE)"
printf '  %-32s %s\n' "nine-removal.sh" "$([ -x "$UTILITIES_DIR/nine-removal.sh" ] && echo EXECUTABLE || echo MISSING/NOT-EXECUTABLE)"
printf '  %-32s %s\n' "nine-tool.sh" "$([ -x "$UTILITIES_DIR/nine-tool.sh" ] && echo EXECUTABLE || echo MISSING/NOT-EXECUTABLE)"
printf '  %-32s %s\n' "verify-build.sh" "$([ -x "$UTILITIES_DIR/verify-build.sh" ] && echo EXECUTABLE || echo MISSING/NOT-EXECUTABLE)"
printf '  %-32s %s\n' "nine command" "$([ -L "$USER_BIN_DIR/nine" ] && echo OK || echo MISSING)"
printf '  %-32s %s\n' "nine-tool command" "$([ -L "$USER_BIN_DIR/nine-tool" ] && echo OK || echo MISSING)"
printf '  %-32s %s\n' "desktop entry" "$([ -f "$HOME/.local/share/applications/nine.desktop" ] && echo OK || echo MISSING)"
printf '  %-32s %s\n' "icon" "$([ -f "$HOME/.local/share/icons/hicolor/512x512/apps/nine.png" ] && echo OK || echo GENERIC)"
echo "  warnings: $INSTALL_WARNINGS"
echo "  errors: $INSTALL_ERRORS"

if [ "$INSTALL_SUCCESS" != "true" ]; then
    echo -e "${YELLOW}Installation completed with recorded errors. Review $MANIFEST_FILE.${NC}" >&2
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "AppImage location: $APPIMAGE_PATH"
echo "Install manifest: $MANIFEST_FILE"
echo "✓ AppImage is executable and ready to use"
echo "✓ Desktop integration installed"
echo "✓ Icons and application launcher updated"
echo ""
echo "Nine Property Management should now appear in your application launcher."
echo "You can search for 'Nine' or find it in Office/Finance categories."
echo ""
echo "To remove Nine, use the tool that was copied to the Utilities folder:"
echo "  $UTILITIES_DIR/nine-tool.sh remove --help"
echo ""
echo "Or remove the desktop integration manually:"
echo "  rm ~/.local/share/applications/nine.desktop"
echo "  rm ~/.local/share/icons/hicolor/512x512/apps/nine.png"
echo "  update-desktop-database ~/.local/share/applications/"
echo "  rm -rf $APP_INSTALL_DIR"
echo ""
echo "These commands do not delete your data (~/.config/Nine) or the database encryption key."
echo ""
if [ "${PATH_REFRESH_REQUIRED:-false}" = "true" ]; then
    echo "======================="
    echo "REFRESH TERMINAL"
    echo "======================="
    echo "Run:"
    echo "  source $PATH_PROFILE"
    echo "or log out and back in before using command-line tools."
    echo ""
fi
