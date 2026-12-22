#!/bin/bash

# Nine Semantic Version Bumper
# Usage:
#   ./bump-version.sh [major|minor|patch] [--include-db]
#   ./bump-version.sh [major|minor] --db-only
#   ./bump-version.sh --db-only                 # Defaults to a minor database bump
#   ./bump-version.sh dotnet --sync
#
# App version and database schema version are independent.
# Pass --include-db only when this release includes a schema change.
# Without --include-db the DatabaseFileName in appsettings.json is left unchanged.

set -e

usage() {
    cat <<'EOF'
Usage:
  ./bump-version.sh [major|minor|patch] [--include-db]
  ./bump-version.sh [major|minor] --db-only
  ./bump-version.sh --db-only
  ./bump-version.sh dotnet --sync

Options:
  major          Increment the application major version; reset minor/patch.
  minor          Increment the application minor version; reset patch.
  patch          Increment only the application patch version (default).
  --include-db   Also derive the database version from the new application
                 major/minor version. Ignored for patch releases.
  --db-only      Change only the database version. Defaults to a minor database
                 bump and can be combined with major or minor.
  dotnet --sync  Pin global.json to the installed .NET SDK after the target
                 framework has been updated and tested.
  -h, --help     Show this help.

Examples:
  ./bump-version.sh minor
  ./bump-version.sh minor --include-db
  ./bump-version.sh patch --include-db
  ./bump-version.sh --db-only
  ./bump-version.sh major --db-only
EOF
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
    usage
    exit 0
fi

SYNC_DOTNET=false
if [ "${1:-}" = "dotnet" ]; then
    if [ "${2:-}" != "--sync" ] || [ "$#" -ne 2 ]; then
        echo "Usage: ./bump-version.sh dotnet --sync"
        exit 1
    fi
    SYNC_DOTNET=true
fi

if [ "$SYNC_DOTNET" = "true" ]; then
    GLOBAL_JSON_FILE="global.json"
    CSPROJ_FILE="4-Nine/Nine.csproj"

    SDK_VERSION="$(dotnet --version)"
    TARGET_FRAMEWORK="$(sed -n 's/.*<TargetFramework>net\([0-9]\+\)\.0<\/TargetFramework>.*/net\1.0/p' "$CSPROJ_FILE" | head -n 1)"
    SDK_MAJOR="${SDK_VERSION%%.*}"
    TARGET_MAJOR="$(printf '%s\n' "$TARGET_FRAMEWORK" | sed -n 's/^net\([0-9]\+\)\.0$/\1/p')"

    if [ -z "$TARGET_FRAMEWORK" ]; then
        echo "Error: could not determine TargetFramework from $CSPROJ_FILE"
        exit 1
    fi
    if [ "$SDK_MAJOR" != "$TARGET_MAJOR" ]; then
        echo "Error: SDK $SDK_VERSION targets .NET $SDK_MAJOR, but $CSPROJ_FILE targets $TARGET_FRAMEWORK."
        echo "Update and test the project framework/packages first; --sync will not change them."
        exit 1
    fi

    cat > "$GLOBAL_JSON_FILE" <<EOF
{
  "sdk": {
    "version": "$SDK_VERSION",
    "rollForward": "disable",
    "allowPrerelease": false
  }
}
EOF

    echo "Synchronized $GLOBAL_JSON_FILE to SDK $SDK_VERSION for $TARGET_FRAMEWORK."
    echo "Review: git diff -- $GLOBAL_JSON_FILE"
    exit 0
fi

VERSION_TYPE="${1:-patch}"
INCLUDE_DB=false
DB_ONLY=false
for arg in "$@"; do
    case "$arg" in
        major|minor|patch) ;;
        --include-db)
            INCLUDE_DB=true
            ;;
        --db-only)
            DB_ONLY=true
            INCLUDE_DB=true
            ;;
        *)
            echo "Error: unknown argument '$arg'."
            usage >&2
            exit 1
            ;;
    esac
done
if [ "$DB_ONLY" = "true" ]; then
    if [ "$VERSION_TYPE" = "--db-only" ]; then
        VERSION_TYPE="minor"
    fi
    if [ "$VERSION_TYPE" = "patch" ]; then
        echo "Error: database schema changes are major or minor releases, not patch releases."
        exit 1
    fi
fi
CSPROJ_FILE="4-Nine/Nine.csproj"
APPSETTINGS_FILE="4-Nine/appsettings.json"
ELECTRON_BUILDER_FILE="4-Nine/Properties/electron-builder.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🔄 Nine Version Bumper${NC}"
echo ""

# Extract current version from .csproj
CURRENT_VERSION=$(grep -oP '<Version>\K[^<]+' "$CSPROJ_FILE" | head -1)

if [ -z "$CURRENT_VERSION" ]; then
    echo -e "${RED}❌ Could not find version in $CSPROJ_FILE${NC}"
    exit 1
fi

CURRENT_DB="$(sed -n -E 's/.*"DatabaseFileName"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"
CURRENT_SCHEMA_VERSION="$(sed -n -E 's/.*"SchemaVersion"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"
PREVIOUS_DB="$(sed -n -E 's/.*"PreviousDatabaseFileName"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/p' "$APPSETTINGS_FILE" | head -n 1)"

if [ -z "$CURRENT_DB" ] || [ -z "$CURRENT_SCHEMA_VERSION" ]; then
    echo -e "${RED}Error: could not determine DatabaseFileName and SchemaVersion from $APPSETTINGS_FILE${NC}"
    exit 1
fi
if [ "$CURRENT_DB" != "app_v${CURRENT_SCHEMA_VERSION}.db" ]; then
    echo -e "${RED}Error: DatabaseFileName ($CURRENT_DB) does not match SchemaVersion ($CURRENT_SCHEMA_VERSION).${NC}"
    exit 1
fi

echo -e "Current Version: ${GREEN}$CURRENT_VERSION${NC}"
echo -e "Current Database: ${GREEN}$CURRENT_DB (schema $CURRENT_SCHEMA_VERSION)${NC}"
if [ -n "$PREVIOUS_DB" ]; then
    echo -e "Previous Database: ${GREEN}$PREVIOUS_DB${NC}"
fi

# Parse version components
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"
IFS='.' read -r DB_MAJOR DB_MINOR DB_PATCH <<< "$CURRENT_SCHEMA_VERSION"

# Increment based on type
case "$VERSION_TYPE" in
    major)
        if [ "$DB_ONLY" = "true" ]; then
            echo -e "Bump Type: ${YELLOW}DATABASE MAJOR${NC} (application version remains unchanged)"
        else
            MAJOR=$((MAJOR + 1))
            MINOR=0
            PATCH=0
            echo -e "Bump Type: ${YELLOW}MAJOR${NC} (breaking changes)"
        fi
        ;;
    minor)
        if [ "$DB_ONLY" = "true" ]; then
            echo -e "Bump Type: ${YELLOW}DATABASE MINOR${NC} (application version remains unchanged)"
        else
            MINOR=$((MINOR + 1))
            PATCH=0
            echo -e "Bump Type: ${YELLOW}MINOR${NC} (new features, backward compatible)"
        fi
        ;;
    patch)
        if [ "$DB_ONLY" = "false" ]; then
            PATCH=$((PATCH + 1))
        fi
        echo -e "Bump Type: ${YELLOW}PATCH${NC} (bug fixes, no DB changes)"
        ;;
    *)
        echo -e "${RED}❌ Invalid version type. Use: major, minor, or patch${NC}"
        exit 1
        ;;
esac

NEW_VERSION="$MAJOR.$MINOR.$PATCH"
if [ "$DB_ONLY" = "false" ]; then
    echo -e "New Version: ${GREEN}$NEW_VERSION${NC}"
fi

# Calculate database-only bumps independently from SchemaVersion. For an
# application major/minor bump, the included database version follows the new
# application's major/minor version. Patch bumps do not change the database.
DB_VERSION="$CURRENT_SCHEMA_VERSION"
if [ "$INCLUDE_DB" = "true" ] && [ "$VERSION_TYPE" != "patch" ]; then
    case "$VERSION_TYPE" in
        major)
            if [ "$DB_ONLY" = "true" ]; then
                DB_MAJOR=$((DB_MAJOR + 1))
                DB_MINOR=0
                DB_PATCH=0
                DB_VERSION="$DB_MAJOR.$DB_MINOR.$DB_PATCH"
            else
                DB_VERSION="$MAJOR.$MINOR.0"
            fi
            ;;
        minor)
            if [ "$DB_ONLY" = "true" ]; then
                DB_MINOR=$((DB_MINOR + 1))
                DB_PATCH=0
                DB_VERSION="$DB_MAJOR.$DB_MINOR.$DB_PATCH"
            else
                DB_VERSION="$MAJOR.$MINOR.0"
            fi
            ;;
    esac
    echo -e "New Database Version: ${GREEN}$DB_VERSION${NC}"
elif [ "$INCLUDE_DB" = "true" ]; then
    echo -e "${GREEN}Database version unchanged for PATCH update; --include-db ignored.${NC}"
fi
echo ""

# Ask for confirmation
read -p "Continue with version bump? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}❌ Aborted${NC}"
    exit 1
fi

if [ "$DB_ONLY" = "false" ]; then
    # Update the version metadata in every source project. Test projects without an
    # existing Version block receive one so all compiled assemblies report the same release.
    echo -e "${YELLOW}📝 Updating all project versions...${NC}"
    while IFS= read -r project_file; do
        [ -n "$project_file" ] || continue

        if grep -q '<Version>' "$project_file"; then
            sed -i "s|<Version>[^<]*</Version>|<Version>$NEW_VERSION</Version>|" "$project_file"
        else
            sed -i "0,/<PropertyGroup>/s||<PropertyGroup>\n    <!-- Semantic Versioning -->\n    <Version>$NEW_VERSION</Version>\n    <AssemblyVersion>$NEW_VERSION.0</AssemblyVersion>\n    <FileVersion>$NEW_VERSION.0</FileVersion>\n    <InformationalVersion>$NEW_VERSION</InformationalVersion>\n|" "$project_file"
        fi

        if grep -q '<AssemblyVersion>' "$project_file"; then
            sed -i "s|<AssemblyVersion>[^<]*</AssemblyVersion>|<AssemblyVersion>$NEW_VERSION.0</AssemblyVersion>|" "$project_file"
        fi
        if grep -q '<FileVersion>' "$project_file"; then
            sed -i "s|<FileVersion>[^<]*</FileVersion>|<FileVersion>$NEW_VERSION.0</FileVersion>|" "$project_file"
        fi
        if grep -q '<InformationalVersion>' "$project_file"; then
            sed -i "s|<InformationalVersion>[^<]*</InformationalVersion>|<InformationalVersion>$NEW_VERSION</InformationalVersion>|" "$project_file"
        fi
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

    echo -e "${YELLOW}📝 Updating $APPSETTINGS_FILE application version...${NC}"
    sed -i -E "s|(\"Version\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$NEW_VERSION\2|" "$APPSETTINGS_FILE"

    # Update electron-builder buildVersion (AppImageHub requires it to match the app version).
    # Matches any existing value so it also corrects a value that has drifted.
    echo -e "${YELLOW}📝 Updating $ELECTRON_BUILDER_FILE...${NC}"
    if grep -q '"buildVersion"' "$ELECTRON_BUILDER_FILE"; then
        sed -i "s|\"buildVersion\": \"[^\"]*\"|\"buildVersion\": \"$NEW_VERSION\"|" "$ELECTRON_BUILDER_FILE"
    else
        echo -e "${RED}⚠️  No buildVersion found in $ELECTRON_BUILDER_FILE - add it manually${NC}"
    fi
fi

# Update database settings only when --include-db is explicitly passed
if [ "$INCLUDE_DB" == "true" ] && [ "$VERSION_TYPE" != "patch" ]; then
    echo -e "${YELLOW}📝 Updating database version to app_v${DB_VERSION}.db...${NC}"
    NEW_DB="app_v${DB_VERSION}.db"

    if [ "$CURRENT_DB" = "$NEW_DB" ]; then
        echo -e "${GREEN}✓ Database version already matches $NEW_DB${NC}"
    else
        # Update the connection string before changing DatabaseFileName, so the old
        # name remains available in PreviousDatabaseFileName.
        sed -i "/DataSource=/ s|$CURRENT_DB|$NEW_DB|g" "$APPSETTINGS_FILE"

        sed -i -E "s|(\"DatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$NEW_DB\2|" "$APPSETTINGS_FILE"
        sed -i -E "s|(\"PreviousDatabaseFileName\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$CURRENT_DB\2|" "$APPSETTINGS_FILE"
        sed -i -E "s|(\"SchemaVersion\"[[:space:]]*:[[:space:]]*\")[^\"]*(\")|\1$DB_VERSION\2|" "$APPSETTINGS_FILE"

        echo -e "${YELLOW}⚠️  Database version changed!${NC}"
        echo -e "   - New DB file: ${GREEN}$NEW_DB${NC}"
        echo -e "   - Previous DB: ${GREEN}$CURRENT_DB${NC}"
        echo -e "   - ${RED}You may need to create a migration or copy the old database${NC}"
    fi
else
    if [ "$VERSION_TYPE" == "patch" ]; then
        echo -e "${GREEN}✓ Database version unchanged (PATCH update)${NC}"
    else
        echo -e "${GREEN}✓ Database version unchanged (no --include-db flag)${NC}"
        echo -e "   DatabaseFileName stays: ${GREEN}$CURRENT_DB${NC}"
    fi
fi

echo ""
echo -e "${GREEN}✅ Version bump complete!${NC}"
if [ "$DB_ONLY" = "true" ]; then
    echo -e "   Application version unchanged: ${GREEN}$CURRENT_VERSION${NC}"
    echo -e "   Database: $CURRENT_SCHEMA_VERSION → ${GREEN}$DB_VERSION${NC}"
else
    echo -e "   Application: $CURRENT_VERSION → ${GREEN}$NEW_VERSION${NC}"
    if [ "$INCLUDE_DB" = "true" ]; then
        echo -e "   Database: $CURRENT_SCHEMA_VERSION → ${GREEN}$DB_VERSION${NC}"
    fi
fi
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "   1. Review changes: git diff"
echo "   2. Build and test: dotnet build Nine.sln"
if [ "$DB_ONLY" = "true" ]; then
    echo "   3. Add and verify the matching EF migration/compiled model"
    echo "   4. Commit the database version changes with the schema change"
else
    echo "   3. Commit: git add . && git commit -m 'chore: bump version to $NEW_VERSION'"
    echo "   4. Tag: git tag v$NEW_VERSION"
    echo "   5. Push: git push && git push --tags"
fi
