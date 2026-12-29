#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT

export HOME="$TEST_ROOT/home"
mkdir -p "$HOME/Applications/Nine/Utilities"

cp "$SCRIPT_DIR/nine-tool.sh" "$HOME/Applications/Nine/Utilities/"
chmod +x "$HOME/Applications/Nine/Utilities/nine-tool.sh"
cat > "$HOME/Applications/Nine/Utilities/install-desktop-integration.sh" <<'EOF'
#!/bin/bash
printf 'REPAIR:%s\n' "$1"
EOF
cat > "$HOME/Applications/Nine/Utilities/nine-removal.sh" <<'EOF'
#!/bin/bash
printf 'REMOVE:%s\n' "$*"
EOF

create_appimage() {
    local version="$1"
    local path="$HOME/Applications/Nine/Nine-${version}-x86_64.AppImage"
    cat > "$path" <<'EOF'
#!/bin/bash
printf 'START:%s\n' "$0"
EOF
    chmod +x "$path"
}

assert_output() {
    local expected="$1"
    shift
    local actual
    actual="$("$@")"
    if [ "$actual" != "$expected" ]; then
        echo "Expected: $expected"
        echo "Actual:   $actual"
        exit 1
    fi
}

create_appimage "1.2.2"
sleep 0.01
create_appimage "1.10.0"
sleep 0.01
touch "$HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage"

assert_output \
    "START:$HOME/Applications/Nine/Nine-1.10.0-x86_64.AppImage" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" start

ln -s "$HOME/Applications/Nine/Utilities/nine-tool.sh" "$HOME/nine"
assert_output \
    "START:$HOME/Applications/Nine/Nine-1.10.0-x86_64.AppImage" \
    "$HOME/nine"

assert_output \
    "START:$HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage" \
    "$HOME/nine" "$HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage"

assert_output \
    "START:$HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage" \
    "$HOME/nine" 1.2.2

if "$HOME/nine" 1.2.1 >"$TEST_ROOT/missing.out" 2>&1; then
    echo "Missing installed version unexpectedly succeeded"
    exit 1
fi
grep -q "Nine 1.2.1 was not found in $HOME/Applications/Nine." \
    "$TEST_ROOT/missing.out"

assert_output \
    "Repairing integration for: $HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage
REPAIR:$HOME/Applications/Nine/Nine-1.2.2-x86_64.AppImage" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" repair 1.2.2

assert_output \
    "REMOVE:--only Nine-1.10.0-x86_64.AppImage" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" remove

assert_output \
    "REMOVE:--only Nine-1.2.2-x86_64.AppImage" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" remove 1.2.2

assert_output \
    "REMOVE:--all" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" remove --all

assert_output \
    "REMOVE:--keep-appimages" \
    "$HOME/Applications/Nine/Utilities/nine-tool.sh" remove --keep-appimages

echo "nine-tool selection tests passed"
