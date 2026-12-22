#!/bin/bash

# Nine Semantic Version Bumper
# Usage:
#   ./bump-version.sh [major|minor|patch] [--bump-db]
#   ./bump-version.sh dotnet --sync
#
# App version and database schema version are independent.
# Pass --bump-db only when this release includes a schema change.
# Without --bump-db the DatabaseFileName in appsettings.json is left unchanged.

set -e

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
BUMP_DB=false
for arg in "$@"; do
    if [ "$arg" == "--bump-db" ]; then
        BUMP_DB=true
    fi
done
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

echo -e "Current Version: ${GREEN}$CURRENT_VERSION${NC}"

# Parse version components
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"

# Increment based on type
case "$VERSION_TYPE" in
    major)
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        echo -e "Bump Type: ${YELLOW}MAJOR${NC} (breaking changes)"
        ;;
    minor)
        MINOR=$((MINOR + 1))
        PATCH=0
        echo -e "Bump Type: ${YELLOW}MINOR${NC} (new features, backward compatible)"
        ;;
    patch)
        PATCH=$((PATCH + 1))
        echo -e "Bump Type: ${YELLOW}PATCH${NC} (bug fixes, no DB changes)"
        ;;
    *)
        echo -e "${RED}❌ Invalid version type. Use: major, minor, or patch${NC}"
        exit 1
        ;;
esac

NEW_VERSION="$MAJOR.$MINOR.$PATCH"
echo -e "New Version: ${GREEN}$NEW_VERSION${NC}"
echo ""

# Determine database version (ignores PATCH for DB filename)
DB_VERSION="$MAJOR.$MINOR.0"

# Ask for confirmation
read -p "Continue with version bump? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}❌ Aborted${NC}"
    exit 1
fi

# Update .csproj file
echo -e "${YELLOW}📝 Updating $CSPROJ_FILE...${NC}"
sed -i "s|<Version>$CURRENT_VERSION</Version>|<Version>$NEW_VERSION</Version>|g" "$CSPROJ_FILE"
sed -i "s|<AssemblyVersion>$CURRENT_VERSION.0</AssemblyVersion>|<AssemblyVersion>$NEW_VERSION.0</AssemblyVersion>|g" "$CSPROJ_FILE"
sed -i "s|<FileVersion>$CURRENT_VERSION.0</FileVersion>|<FileVersion>$NEW_VERSION.0</FileVersion>|g" "$CSPROJ_FILE"
sed -i "s|<InformationalVersion>$CURRENT_VERSION</InformationalVersion>|<InformationalVersion>$NEW_VERSION</InformationalVersion>|g" "$CSPROJ_FILE"

# Keep all release utility scripts synchronized with the application version.
for utility_file in 4-Nine/Utilities/*.sh 4-Nine/Utilities/*.ps1; do
    [ -f "$utility_file" ] || continue
    if grep -q 'NINE_TOOLSET_VERSION=' "$utility_file"; then
        sed -i "s|NINE_TOOLSET_VERSION=[0-9.]*|NINE_TOOLSET_VERSION=$NEW_VERSION|" "$utility_file"
    fi
done

# Update appsettings.json
echo -e "${YELLOW}📝 Updating $APPSETTINGS_FILE...${NC}"
sed -i "s|\"Version\": \"$CURRENT_VERSION\"|\"Version\": \"$NEW_VERSION\"|g" "$APPSETTINGS_FILE"

# Update electron-builder buildVersion (AppImageHub requires it to match the app version).
# Matches any existing value so it also corrects a value that has drifted.
echo -e "${YELLOW}📝 Updating $ELECTRON_BUILDER_FILE...${NC}"
if grep -q '"buildVersion"' "$ELECTRON_BUILDER_FILE"; then
    sed -i "s|\"buildVersion\": \"[^\"]*\"|\"buildVersion\": \"$NEW_VERSION\"|" "$ELECTRON_BUILDER_FILE"
else
    echo -e "${RED}⚠️  No buildVersion found in $ELECTRON_BUILDER_FILE - add it manually${NC}"
fi

# Update database settings only when --bump-db is explicitly passed
if [ "$BUMP_DB" == "true" ]; then
    echo -e "${YELLOW}📝 Updating database version to app_v${DB_VERSION}.db...${NC}"
    
    # Get current database filename
    CURRENT_DB=$(grep -oP '"DatabaseFileName": "\K[^"]+' "$APPSETTINGS_FILE")
    NEW_DB="app_v${DB_VERSION}.db"
    
    # Update DatabaseFileName and PreviousDatabaseFileName
    sed -i "s|\"DatabaseFileName\": \"$CURRENT_DB\"|\"DatabaseFileName\": \"$NEW_DB\"|g" "$APPSETTINGS_FILE"
    sed -i "s|\"PreviousDatabaseFileName\": \"[^\"]*\"|\"PreviousDatabaseFileName\": \"$CURRENT_DB\"|g" "$APPSETTINGS_FILE"
    sed -i "s|\"SchemaVersion\": \"[^\"]*\"|\"SchemaVersion\": \"$DB_VERSION\"|g" "$APPSETTINGS_FILE"
    
    # Update connection string
    sed -i "s|DataSource=Infrastructure/Data/$CURRENT_DB|DataSource=Infrastructure/Data/$NEW_DB|g" "$APPSETTINGS_FILE"
    
    echo -e "${YELLOW}⚠️  Database version changed!${NC}"
    echo -e "   - New DB file: ${GREEN}$NEW_DB${NC}"
    echo -e "   - Previous DB: ${GREEN}$CURRENT_DB${NC}"
    echo -e "   - ${RED}You may need to create a migration or copy the old database${NC}"
else
    if [ "$VERSION_TYPE" == "patch" ]; then
        echo -e "${GREEN}✓ Database version unchanged (PATCH update)${NC}"
    else
        echo -e "${GREEN}✓ Database version unchanged (no --bump-db flag)${NC}"
        echo -e "   DatabaseFileName stays: ${GREEN}$(grep -oP '"DatabaseFileName": "\K[^"]+' "$APPSETTINGS_FILE")${NC}"
    fi
fi

echo ""
echo -e "${GREEN}✅ Version bump complete!${NC}"
echo -e "   $CURRENT_VERSION → ${GREEN}$NEW_VERSION${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "   1. Review changes: git diff"
echo "   2. Build and test: dotnet build Nine.sln"
echo "   3. Commit: git add . && git commit -m 'chore: bump version to $NEW_VERSION'"
echo "   4. Tag: git tag v$NEW_VERSION"
echo "   5. Push: git push && git push --tags"
