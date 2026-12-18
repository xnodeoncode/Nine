#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT

export HOME="$TEST_ROOT/home"
mkdir -p "$HOME/Applications/Nine/Utilities"

cp "$SCRIPT_DIR/nine-tool.sh" "$HOME/Applications/Nine/Utilities/"
chmod +x "$HOME/Applications/Nine/Utilities/nine-tool.sh"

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

echo "nine-tool selection tests passed"
