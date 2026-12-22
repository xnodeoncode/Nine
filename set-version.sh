#!/bin/bash

# Nine Version Setter
# Directly sets a specific version without calculating a bump.
#
# Usage:
#   ./set-version.sh "1.1.0"
#   ./set-version.sh "1.1.0" --include-db
#   ./set-version.sh "1.1.0" --include-db --prev-db "0.3.0"
#   ./set-version.sh --version "1.3.0" --csproj "0-Nine.Core/Nine.Core.csproj"
#
# A custom --csproj target updates only that project file. Omit --csproj to
# synchronize every source project plus appsettings and packaging metadata.

set -e

usage() {
    cat <<'EOF'
Usage:
  ./set-version.sh <version>
  ./set-version.sh --version <version>
  ./set-version.sh <version> --include-db
  ./set-version.sh <version> --include-db --prev-db <version>
  ./set-version.sh --version <version> --csproj <path/to/project.csproj>

Options:
  --version <version>  Exact MAJOR.MINOR.PATCH application/project version.
  --csproj <path>      Update only this project. Omitting this updates every
                       source .csproj plus appsettings and packaging metadata.
  --include-db         Derive SchemaVersion and DatabaseFileName from the
                       application version. Ignored when --csproj is supplied.
  --prev-db            Set PreviousDatabaseFileName explicitly. Requires
                       --include-db.
  -h, --help           Show this help.

Examples:
  ./set-version.sh 1.3.0
  ./set-version.sh --version 1.3.0
  ./set-version.sh 1.3.0 --include-db
  ./set-version.sh --version 1.3.0 \
    --csproj 0-Nine.Core/Nine.Core.csproj
EOF
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
    usage
    exit 0
fi

NEW_VERSION=""
DB_VERSION=""
PREV_DB_VERSION=""
INCLUDE_DB=false
CSPROJ_FILE=""
EXPLICIT_PROJECT=false

# Parse flags
while [ "$#" -gt 0 ]; do
    case "$1" in
        --version)
            [ "$#" -ge 2 ] || { echo "Error: --version requires a value."; exit 1; }
            NEW_VERSION="$2"
            shift 2
            ;;
        --csproj)
            [ "$#" -ge 2 ] || { echo "Error: --csproj requires a path."; exit 1; }
            CSPROJ_FILE="$2"
            EXPLICIT_PROJECT=true
            shift 2
            ;;
        --include-db)
            INCLUDE_DB=true
            shift
            ;;
        --prev-db)
            [ "$#" -ge 2 ] || { echo "Error: --prev-db requires a value."; exit 1; }
            PREV_DB_VERSION="$2"
            shift 2
            ;;
        -*)
            echo "Error: unknown option '$1'."
            usage >&2
            exit 1
            ;;
        *)
            if [ -z "$NEW_VERSION" ]; then
                NEW_VERSION="$1"
                shift
            else
                echo "Error: unexpected argument '$1'."
                exit 1
            fi
            ;;
    esac
done

if [ -z "$CSPROJ_FILE" ]; then
    CSPROJ_FILE="4-Nine/Nine.csproj"
fi
APPSETTINGS_FILE="4-Nine/appsettings.json"
ELECTRON_BUILDER_FILE="4-Nine/Properties/electron-builder.json"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🔧 Nine Version Setter${NC}"
echo ""

# Validate new version
if [ -z "$NEW_VERSION" ]; then
    echo -e "${RED}❌ Usage: ./set-version.sh --version \"1.3.0\" [--csproj \"path/to/project.csproj\"]${NC}"
    exit 1
fi

if ! [[ "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo -e "${RED}❌ Invalid version format: $NEW_VERSION (expected MAJOR.MINOR.PATCH)${NC}"
    exit 1
fi

if [ -n "$PREV_DB_VERSION" ] && ! [[ "$PREV_DB_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo -e "${RED}❌ Invalid prev-db format: $PREV_DB_VERSION (expected MAJOR.MINOR.PATCH)${NC}"
    exit 1
fi

if [ ! -f "$CSPROJ_FILE" ]; then
    echo -e "${RED}❌ Project file not found: $CSPROJ_FILE${NC}"
    exit 1
fi
if [ -n "$PREV_DB_VERSION" ] && [ "$INCLUDE_DB" = "false" ]; then
    echo -e "${RED}❌ --prev-db requires --include-db.${NC}"
    exit 1
fi
if [ "$EXPLICIT_PROJECT" = "true" ] && [ "$INCLUDE_DB" = "true" ]; then
    echo -e "${YELLOW}ℹ️  --include-db ignored when --csproj is supplied.${NC}"
    INCLUDE_DB=false
fi
if [ "$INCLUDE_DB" = "true" ]; then
    DB_VERSION="${NEW_VERSION%.*}.0"
fi

# Read the application/project version used in the confirmation summary.
CURRENT_VERSION=$(grep -oP '<Version>\K[^<]+' "$CSPROJ_FILE" | head -1)
CURRENT_VERSION="${CURRENT_VERSION:-unset}"

echo -e "Current Version: ${GREEN}$CURRENT_VERSION${NC}"
echo -e "New Version:     ${GREEN}$NEW_VERSION${NC}"

if [ -n "$DB_VERSION" ]; then
    CURRENT_DB="$(sed -n -E 's/.*"DatabaseFileName"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"
    if [ -z "$CURRENT_DB" ]; then
        echo -e "${RED}❌ Could not determine DatabaseFileName from $APPSETTINGS_FILE${NC}"
        exit 1
    fi
    NEW_DB="app_v${DB_VERSION}.db"
    # Determine what PreviousDatabaseFileName will be set to
    if [ -n "$PREV_DB_VERSION" ]; then
        PREV_DB="app_v${PREV_DB_VERSION}.db"
    else
        PREV_DB="$CURRENT_DB"
    fi
    echo -e "Database:        ${GREEN}$CURRENT_DB${NC} → ${GREEN}$NEW_DB${NC} (schema: $DB_VERSION)"
    echo -e "Previous DB:     ${GREEN}$PREV_DB${NC}"
fi

echo ""
read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}❌ Aborted${NC}"
    exit 1
fi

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

if [ "$EXPLICIT_PROJECT" = "true" ]; then
    echo -e "${YELLOW}📝 Updating $CSPROJ_FILE...${NC}"
    set_project_version "$CSPROJ_FILE"
    echo ""
    echo -e "${GREEN}✅ Version in $CSPROJ_FILE set to $NEW_VERSION${NC}"
    exit 0
fi

echo -e "${YELLOW}📝 Updating all project versions...${NC}"
while IFS= read -r project_file; do
    [ -n "$project_file" ] || continue
    set_project_version "$project_file"
done < <(find . -type f -name '*.csproj' \
    -not -path './.git/*' \
    -not -path '*/bin/*' \
    -not -path '*/obj/*' \
    | sort)

# Keep all release utility scripts synchronized with the application version.
for utility_file in 4-Nine/Utilities/*.sh 4-Nine/Utilities/*.ps1; do
    [ -f "$utility_file" ] || continue
    if grep -q 'NINE_TOOLSET_VERSION=' "$utility_file"; then
        sed -i "s|NINE_TOOLSET_VERSION=[0-9.]*|NINE_TOOLSET_VERSION=$NEW_VERSION|" "$utility_file"
    fi
done

# Update appsettings.json version
echo -e "${YELLOW}📝 Updating $APPSETTINGS_FILE...${NC}"
sed -i -E "s|(\"Version\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$NEW_VERSION\2|" "$APPSETTINGS_FILE"

# Update electron-builder buildVersion (AppImageHub requires it to match the app version).
# Matches any existing value so it also corrects a value that has drifted.
echo -e "${YELLOW}📝 Updating $ELECTRON_BUILDER_FILE...${NC}"
if grep -q '"buildVersion"' "$ELECTRON_BUILDER_FILE"; then
    sed -i "s|\"buildVersion\": \"[^\"]*\"|\"buildVersion\": \"$NEW_VERSION\"|" "$ELECTRON_BUILDER_FILE"
else
    echo -e "${RED}⚠️  No buildVersion found in $ELECTRON_BUILDER_FILE - add it manually${NC}"
fi

# Update database settings if --include-db was provided for the full application workflow.
if [ -n "$DB_VERSION" ]; then
    sed -i "/DataSource=/ s|$CURRENT_DB|$NEW_DB|g" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"DatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$NEW_DB\2|" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"PreviousDatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$PREV_DB\2|" "$APPSETTINGS_FILE"
    sed -i -E "s|(\"SchemaVersion\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$DB_VERSION\2|" "$APPSETTINGS_FILE"
    echo -e "   DB file: ${GREEN}$NEW_DB${NC}, PreviousDB: ${GREEN}$PREV_DB${NC}"
fi

echo ""
echo -e "${GREEN}✅ All project and application versions set to $NEW_VERSION${NC}"
