#!/bin/bash

# Nine version synchronization tool.
#
# Bump mode calculates the next version from the main application project.
# Set mode assigns an exact version and can repair drift across projects.

set -e

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOSITORY_ROOT="$(git -C "$TOOL_DIR" rev-parse --show-toplevel)"
if [ -z "$REPOSITORY_ROOT" ]; then
    echo "Error: could not determine the Nine repository root from $TOOL_DIR" >&2
    exit 1
fi
cd "$REPOSITORY_ROOT"

CSPROJ_FILE="4-Nine/Nine.csproj"
APPSETTINGS_FILE="4-Nine/appsettings.json"
ELECTRON_BUILDER_FILE="4-Nine/Properties/electron-builder.json"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

usage() {
    cat <<'EOF'
Usage:
  ./Tools/Packaging/set-version.sh set <version> [--include-db] [--prev-db <version>] [--csproj <path>]
  ./Tools/Packaging/set-version.sh <major|minor|patch> [--include-db]
  ./Tools/Packaging/set-version.sh bump [major|minor|patch] [--include-db]
  ./Tools/Packaging/set-version.sh bump [major|minor] --db-only
  ./Tools/Packaging/set-version.sh dotnet --sync

Compatibility:
  ./Tools/Packaging/set-version.sh <version> [options]

Set options:
  --version <version>  Exact MAJOR.MINOR.PATCH application/project version.
  --csproj <path>      Update only this project. Omitting it updates every
                       source .csproj plus appsettings and packaging metadata.
  --include-db         Derive the database version from the application
                       version. Ignored when --csproj is supplied.
  --prev-db <version>  Set PreviousDatabaseFileName explicitly. Requires
                       --include-db.

Bump options:
  major                Increment application major; reset minor and patch.
  minor                Increment application minor; reset patch.
  patch                Increment application patch.
  --include-db         Also move the database to the new major/minor version.
                       It is ignored for patch bumps.
  --db-only            Leave the application unchanged and bump only the
                       database version. Defaults to a minor database bump.

Examples:
  ./Tools/Packaging/set-version.sh minor
  ./Tools/Packaging/set-version.sh patch
  ./Tools/Packaging/set-version.sh bump minor
  ./Tools/Packaging/set-version.sh bump minor --include-db
  ./Tools/Packaging/set-version.sh bump --db-only
  ./Tools/Packaging/set-version.sh set 1.3.0
  ./Tools/Packaging/set-version.sh set 1.3.0 --include-db
  ./Tools/Packaging/set-version.sh set 1.3.0 --csproj 0-Nine.Core/Nine.Core.csproj
EOF
}

die() {
    echo -e "${RED}Error: $*${NC}" >&2
    exit 1
}

read_current_versions() {
    CURRENT_VERSION="$(sed -n 's/.*<Version>\([^<]*\)<\/Version>.*/\1/p' "$CSPROJ_FILE" | head -n 1)"
    CURRENT_DB="$(sed -n -E 's/.*"DatabaseFileName"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"
    CURRENT_SCHEMA_VERSION="$(sed -n -E 's/.*"SchemaVersion"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"
    CURRENT_PREVIOUS_DB="$(sed -n -E 's/.*"PreviousDatabaseFileName"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"

    [ -n "$CURRENT_VERSION" ] || die "could not read Version from $CSPROJ_FILE"
    [ -n "$CURRENT_DB" ] || die "could not read DatabaseFileName from $APPSETTINGS_FILE"
    [ -n "$CURRENT_SCHEMA_VERSION" ] || die "could not read SchemaVersion from $APPSETTINGS_FILE"
    [ "$CURRENT_DB" = "app_v${CURRENT_SCHEMA_VERSION}.db" ] ||
        die "DatabaseFileName ($CURRENT_DB) does not match SchemaVersion ($CURRENT_SCHEMA_VERSION)"
}

set_project_version() {
    local project_file="$1"

    if grep -q '<Version>' "$project_file"; then
        sed -i "s|<Version>[^<]*</Version>|<Version>$NEW_VERSION</Version>|" "$project_file"
    else
        sed -i "0,/<PropertyGroup>/s||<PropertyGroup>\n    <!-- Semantic Versioning -->\n    <Version>$NEW_VERSION</Version>\n    <AssemblyVersion>$NEW_VERSION.0</AssemblyVersion>\n    <FileVersion>$NEW_VERSION.0</FileVersion>\n    <InformationalVersion>$NEW_VERSION</InformationalVersion>\n|" "$project_file"
    fi
    sed -i "s|<AssemblyVersion>[^<]*</AssemblyVersion>|<AssemblyVersion>$NEW_VERSION.0</AssemblyVersion>|" "$project_file"
    sed -i "s|<FileVersion>[^<]*</FileVersion>|<FileVersion>$NEW_VERSION.0</FileVersion>|" "$project_file"
    sed -i "s|<InformationalVersion>[^<]*</InformationalVersion>|<InformationalVersion>$NEW_VERSION</InformationalVersion>|" "$project_file"
}

write_application_versions() {
    if [ "$EXPLICIT_PROJECT" = "true" ]; then
        echo -e "${YELLOW}Updating $CSPROJ_TARGET...${NC}"
        set_project_version "$CSPROJ_TARGET"
        return
    fi

    echo -e "${YELLOW}Updating all project versions...${NC}"
    while IFS= read -r project_file; do
        [ -n "$project_file" ] || continue
        set_project_version "$project_file"
    done < <(find . -type f -name '*.csproj' \
        -not -path './.git/*' \
        -not -path '*/bin/*' \
        -not -path '*/obj/*' \
        | sort)

    for utility_file in 4-Nine/Utilities/*.sh 4-Nine/Utilities/*.ps1; do
        [ -f "$utility_file" ] || continue
        if grep -q 'NINE_TOOLSET_VERSION=' "$utility_file"; then
            sed -i "s|NINE_TOOLSET_VERSION=[0-9.]*|NINE_TOOLSET_VERSION=$NEW_VERSION|" "$utility_file"
        fi
    done

    echo -e "${YELLOW}Updating $APPSETTINGS_FILE application version...${NC}"
    sed -i -E "s|(\"Version\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$NEW_VERSION\2|" "$APPSETTINGS_FILE"

    echo -e "${YELLOW}Updating $ELECTRON_BUILDER_FILE...${NC}"
    if grep -q '"buildVersion"' "$ELECTRON_BUILDER_FILE"; then
        sed -i "s|\"buildVersion\": \"[^\"]*\"|\"buildVersion\": \"$NEW_VERSION\"|" "$ELECTRON_BUILDER_FILE"
    else
        die "$ELECTRON_BUILDER_FILE has no buildVersion entry"
    fi
}

write_database_version() {
    [ "$INCLUDE_DB" = "true" ] || return 0

    local new_db="app_v${DB_VERSION}.db"
    echo -e "${YELLOW}Updating database version to $new_db...${NC}"
    if [ "$CURRENT_DB" = "$new_db" ]; then
        echo -e "${GREEN}Database version already matches $new_db${NC}"
        return
    fi

    sed -i "/DataSource=/ s|$CURRENT_DB|$new_db|g" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"DatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$new_db\2|" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"PreviousDatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$PREVIOUS_DB_FILE\2|" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"SchemaVersion\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$DB_VERSION\2|" "$APPSETTINGS_FILE"
}

sync_dotnet_sdk() {
    local sdk_version target_framework sdk_major target_major roll_forward
    local target_tfm publish_profile package_script
    sdk_version="$(dotnet --version)"
    target_framework="$(sed -n 's/.*<TargetFramework>net\([0-9]\+\)\.0<\/TargetFramework>.*/net\1.0/p' "$CSPROJ_FILE" | head -n 1)"
    sdk_major="${sdk_version%%.*}"
    target_major="$(printf '%s\n' "$target_framework" | sed -n 's/^net\([0-9]\+\)\.0$/\1/p')"

    [ -n "$target_framework" ] || die "could not determine TargetFramework from $CSPROJ_FILE"
    [ "$sdk_major" = "$target_major" ] ||
        die "SDK $sdk_version targets .NET $sdk_major, but $CSPROJ_FILE targets $target_framework"

    target_tfm="$target_framework"
    for publish_profile in \
        4-Nine/Properties/PublishProfiles/linux-x64.pubxml \
        4-Nine/Properties/PublishProfiles/win-x64.pubxml; do
        sed -i -E "s|(<TargetFramework>)[^<]+(</TargetFramework>)|\1$target_tfm\2|" \
            "$publish_profile"
    done

    sed -i -E \
        "s|(Release/)net[0-9]+\\.0|\\1$target_tfm|g" \
        Tools/Packaging/package-release.sh
    sed -i -E \
        "s|(Release\\\\)net[0-9]+\\.0|\\1$target_tfm|g" \
        Tools/Packaging/package-release.ps1

    sed -i -E \
        "s|4-Nine/bin/Debug/net[0-9]+\\.0/Nine\\.dll|4-Nine/bin/Debug/$target_tfm/Nine.dll|" \
        .vscode/launch.json
    sed -i -E \
        "s|4-Nine/bin/Debug/net[0-9]+\\.0/|4-Nine/bin/Debug/$target_tfm/|" \
        4-Nine/README.md

    roll_forward="$(
        sed -n -E 's/.*"rollForward"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p' \
            global.json | head -n 1
    )"
    [ -n "$roll_forward" ] || roll_forward="disable"

    cat > global.json <<EOF
{
  "sdk": {
    "version": "$sdk_version",
    "rollForward": "$roll_forward",
    "allowPrerelease": false
  }
}
EOF
    echo "Synchronized .NET $sdk_version settings and publish paths for $target_framework."
}

MODE=""
NEW_VERSION=""
INCLUDE_DB=false
DB_ONLY=false
DB_VERSION=""
PREVIOUS_DB_FILE=""
EXPLICIT_PROJECT=false
CSPROJ_TARGET="$CSPROJ_FILE"

for argument in "$@"; do
    case "$argument" in
        -h|--help)
            usage
            exit 0
            ;;
    esac
done

case "${1:-}" in
    set)
        MODE="set"
        shift
        ;;
    bump)
        MODE="bump"
        shift
        ;;
    dotnet)
        shift
        [ "${1:-}" = "--sync" ] && [ "$#" -eq 1 ] || die "usage: set-version.sh dotnet --sync"
        sync_dotnet_sdk
        exit 0
        ;;
    "")
        MODE="set"
        ;;
    major|minor|patch)
        MODE="bump"
        VERSION_TYPE="$1"
        shift
        set -- "$VERSION_TYPE" "$@"
        ;;
    *)
        MODE="set"
        ;;
esac

if [ "$MODE" = "set" ]; then
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --version)
                [ "$#" -ge 2 ] || die "--version requires a value"
                NEW_VERSION="$2"
                shift 2
                ;;
            --csproj)
                [ "$#" -ge 2 ] || die "--csproj requires a path"
                CSPROJ_TARGET="$2"
                EXPLICIT_PROJECT=true
                shift 2
                ;;
            --include-db)
                INCLUDE_DB=true
                shift
                ;;
            --prev-db)
                [ "$#" -ge 2 ] || die "--prev-db requires a version"
                PREV_DB_VERSION="$2"
                shift 2
                ;;
            -*)
                die "unknown option '$1'"
                ;;
            *)
                [ -z "$NEW_VERSION" ] || die "unexpected argument '$1'"
                NEW_VERSION="$1"
                shift
                ;;
        esac
    done
else
    VERSION_TYPE="${1:-minor}"
    if [ "$VERSION_TYPE" = "--db-only" ]; then
        VERSION_TYPE="minor"
    else
        case "$VERSION_TYPE" in
            major|minor|patch) shift ;;
            *) die "bump requires major, minor, or patch" ;;
        esac
    fi
    for arg in "$@"; do
        case "$arg" in
            --include-db) INCLUDE_DB=true ;;
            --db-only) DB_ONLY=true; INCLUDE_DB=true ;;
            *) die "unknown bump option '$arg'" ;;
        esac
    done
fi

read_current_versions
IFS='.' read -r CURRENT_MAJOR CURRENT_MINOR CURRENT_PATCH <<< "$CURRENT_VERSION"
IFS='.' read -r DB_MAJOR DB_MINOR DB_PATCH <<< "$CURRENT_SCHEMA_VERSION"

if [ "$MODE" = "bump" ]; then
    [ "$DB_ONLY" = "false" ] || [ "$VERSION_TYPE" != "patch" ] ||
        die "database schema changes are major or minor releases, not patch releases"

    if [ "$DB_ONLY" = "false" ]; then
        case "$VERSION_TYPE" in
            major)
                CURRENT_MAJOR=$((CURRENT_MAJOR + 1))
                CURRENT_MINOR=0
                CURRENT_PATCH=0
                ;;
            minor)
                CURRENT_MINOR=$((CURRENT_MINOR + 1))
                CURRENT_PATCH=0
                ;;
            patch)
                CURRENT_PATCH=$((CURRENT_PATCH + 1))
                ;;
        esac
    fi
    NEW_VERSION="$CURRENT_MAJOR.$CURRENT_MINOR.$CURRENT_PATCH"

    DB_VERSION="$CURRENT_SCHEMA_VERSION"
    if [ "$INCLUDE_DB" = "true" ] && [ "$VERSION_TYPE" != "patch" ]; then
        if [ "$DB_ONLY" = "true" ]; then
            case "$VERSION_TYPE" in
                major)
                    DB_MAJOR=$((DB_MAJOR + 1))
                    DB_MINOR=0
                    DB_PATCH=0
                    ;;
                minor)
                    DB_MINOR=$((DB_MINOR + 1))
                    DB_PATCH=0
                    ;;
            esac
            DB_VERSION="$DB_MAJOR.$DB_MINOR.$DB_PATCH"
        else
            DB_VERSION="$CURRENT_MAJOR.$CURRENT_MINOR.0"
        fi
    fi
else
    [ -n "$NEW_VERSION" ] || die "set requires a MAJOR.MINOR.PATCH version"
    [[ "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
        die "invalid version '$NEW_VERSION'; expected MAJOR.MINOR.PATCH"
    if [ -n "${PREV_DB_VERSION:-}" ]; then
        [[ "$PREV_DB_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
            die "invalid previous database version '$PREV_DB_VERSION'"
        [ "$INCLUDE_DB" = "true" ] || die "--prev-db requires --include-db"
        PREVIOUS_DB_FILE="app_v${PREV_DB_VERSION}.db"
    fi
    if [ "$EXPLICIT_PROJECT" = "true" ] && [ "$INCLUDE_DB" = "true" ]; then
        echo -e "${YELLOW}--include-db ignored when --csproj is supplied.${NC}"
        INCLUDE_DB=false
    fi
    if [ "$INCLUDE_DB" = "true" ]; then
        DB_VERSION="${NEW_VERSION%.*}.0"
    fi
fi

if [ -n "$CSPROJ_TARGET" ]; then
    [ -f "$CSPROJ_TARGET" ] || die "project file not found: $CSPROJ_TARGET"
fi
if [ "$INCLUDE_DB" = "true" ] && [ -z "$PREVIOUS_DB_FILE" ]; then
    PREVIOUS_DB_FILE="$CURRENT_DB"
fi

echo -e "${YELLOW}Nine Version Tool${NC}"
echo -e "Operation: $MODE"
echo -e "Current Version: ${GREEN}$CURRENT_VERSION${NC}"
echo -e "Target Version:  ${GREEN}$NEW_VERSION${NC}"
echo -e "Current Database: $CURRENT_DB (schema $CURRENT_SCHEMA_VERSION)"
if [ "$INCLUDE_DB" = "true" ]; then
    echo -e "Target Database:  ${GREEN}app_v${DB_VERSION}.db${NC} (previous: $PREVIOUS_DB_FILE)"
elif [ "$MODE" = "bump" ] && [ "$VERSION_TYPE" = "patch" ]; then
    echo -e "Database unchanged for PATCH update."
fi

read -r -p "Continue? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || die "aborted"

if [ "$DB_ONLY" = "false" ]; then
    write_application_versions
fi
write_database_version

echo
echo -e "${GREEN}Version update complete.${NC}"
