#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
SERVER_PORT=18767
cleanup() {
    rm -rf -- "$TEST_ROOT"
}
trap cleanup EXIT

build_release() {
    local version="$1"
    local checksum="$2"
    local release_dir="$TEST_ROOT/serve/download/v$version"
    local repo_dir="$TEST_ROOT/repo"
    local archive="$release_dir/Nine-${version}-Linux-x86_64.tar.gz"

    rm -rf -- "$repo_dir"
    mkdir -p "$repo_dir/Install/Utilities" "$release_dir"
    printf '#!/bin/bash\ntrue\n' > "$repo_dir/Install/Nine-${version}-x86_64.AppImage"
    chmod 0644 "$repo_dir/Install/Nine-${version}-x86_64.AppImage"
    cat > "$repo_dir/Install/Utilities/install-desktop-integration.sh" <<'EOF'
#!/bin/bash
printf 'INSTALLED:%s\n' "$1" > "$HOME/nine-bootstrap-test.txt"
mkdir -p "$HOME/Applications/Nine/Utilities"
cp "$1" "$HOME/Applications/Nine/$(basename "$1")"
cp "$(dirname "$0")"/*.sh "$HOME/Applications/Nine/Utilities/"
chmod +x "$HOME/Applications/Nine/"*.AppImage \
    "$HOME/Applications/Nine/Utilities/"*.sh
EOF
    chmod 0644 "$repo_dir/Install/Utilities/install-desktop-integration.sh"
    for utility in nine-removal.sh nine-tool.sh verify-build.sh; do
        printf '#!/bin/bash\ntrue\n' > "$repo_dir/Install/Utilities/$utility"
        chmod 0644 "$repo_dir/Install/Utilities/$utility"
    done
    tar -C "$repo_dir" -czf "$archive" .

    if [ "$checksum" = "valid" ]; then
        sha256sum "$archive" |
            awk -v name="Nine-${version}-Linux-x86_64.tar.gz" '{print $1 "  ./" name}' \
            > "$release_dir/CHECKSUMS.sha256"
    else
        printf '%064d  ./Nine-%s-Linux-x86_64.tar.gz\n' 0 "$version" \
            > "$release_dir/CHECKSUMS.sha256"
    fi
}

mkdir -p "$TEST_ROOT/serve" "$TEST_ROOT/home"
mkdir -p "$TEST_ROOT/home/.config/Nine"
touch "$TEST_ROOT/home/.config/Nine/app_v1.2.0.db"
build_release "9.9.9" "valid"
printf '{"tag_name":"v9.9.9"}\n' > "$TEST_ROOT/serve/latest"
timeout 20s python -m http.server "$SERVER_PORT" --directory "$TEST_ROOT/serve" \
    >"$TEST_ROOT/server.log" 2>&1 &
sleep 0.5

if HOME="$TEST_ROOT/home" \
   NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/should-not-download" \
   bash "$SCRIPT_DIR/nine-tool.sh" install 1.1.0 >"$TEST_ROOT/unsupported.out" 2>&1; then
    echo "Unsupported legacy version unexpectedly succeeded"
    exit 1
fi
grep -q "supports Nine v1.2.0 and later" "$TEST_ROOT/unsupported.out"
! grep -q "should-not-download" "$TEST_ROOT/unsupported.out"

HOME="$TEST_ROOT/home" \
NINE_GITHUB_RELEASES_API="http://127.0.0.1:$SERVER_PORT/latest" \
NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
bash "$SCRIPT_DIR/nine-tool.sh" validate --latest --ci-mode \
    >"$TEST_ROOT/validate.out" 2>&1

grep -q "Overall: READY TO INSTALL" "$TEST_ROOT/validate.out"
grep -q "Nine 9.9.9 database found:" "$TEST_ROOT/validate.out"
grep -q "Create Manual Backup" "$TEST_ROOT/validate.out"
grep -q "Export Unencrypted Backup" "$TEST_ROOT/validate.out"
[ -f "$TEST_ROOT/home/Downloads/nine-9.9.9-validation.log" ]
grep -q "Validation log: $TEST_ROOT/home/Downloads/nine-9.9.9-validation.log" \
    "$TEST_ROOT/validate.out"
grep -q "nine-9.9.9-validation.log saved to: $TEST_ROOT/home/Downloads/nine-9.9.9-validation.log" \
    "$TEST_ROOT/validate.out"
grep -q "Overall: READY TO INSTALL" \
    "$TEST_ROOT/home/Downloads/nine-9.9.9-validation.log"
[ ! -d "$TEST_ROOT/home/Applications/Nine" ]

if HOME="$TEST_ROOT/home" \
   bash "$SCRIPT_DIR/nine-tool.sh" validate \
   "$TEST_ROOT/repo/Install/Nine-9.9.9-x86_64.AppImage" --ci-mode \
   >"$TEST_ROOT/appimage-input.out" 2>&1; then
    echo "Individual AppImage unexpectedly validated"
    exit 1
fi
grep -q "not an individual file" "$TEST_ROOT/appimage-input.out"

chmod 0644 "$TEST_ROOT/repo/Install/Utilities/nine-tool.sh"
(cd "$TEST_ROOT/repo/Install" &&
    find . -type f ! -name CHECKSUMS.sha256 -print0 |
        sort -z |
        xargs -0 sha256sum > CHECKSUMS.sha256)
HOME="$TEST_ROOT/home" \
bash "$SCRIPT_DIR/nine-tool.sh" validate "$TEST_ROOT/repo" --ci-mode \
    >"$TEST_ROOT/not-executable.out" 2>&1
grep -q "Overall: READY TO INSTALL" "$TEST_ROOT/not-executable.out"
HOME="$TEST_ROOT/home" \
bash "$SCRIPT_DIR/nine-tool.sh" install --local "$TEST_ROOT/repo"
[ -x "$TEST_ROOT/home/Applications/Nine/Utilities/nine-tool.sh" ]
grep -q 'NINE_TOOLSET_VERSION=1.3.0' \
    "$TEST_ROOT/home/Applications/Nine/Utilities/nine-tool.sh"

HOME="$TEST_ROOT/home" \
NINE_GITHUB_RELEASES_API="http://127.0.0.1:$SERVER_PORT/latest" \
NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
bash "$SCRIPT_DIR/nine-tool.sh" install

grep -q "INSTALLED:.*Nine-9.9.9-x86_64.AppImage" \
    "$TEST_ROOT/home/nine-bootstrap-test.txt"

HOME="$TEST_ROOT/home" \
NINE_GITHUB_RELEASES_API="http://127.0.0.1:$SERVER_PORT/latest" \
NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
bash "$SCRIPT_DIR/nine-tool.sh" install 9.9.9

rm -f "$TEST_ROOT/home/nine-bootstrap-test.txt"
rm -f "$TEST_ROOT/home/Applications/Nine/Nine-9.9.9-x86_64.AppImage"
HOME="$TEST_ROOT/home" \
NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
bash "$SCRIPT_DIR/nine-tool.sh" repair 9.9.9
grep -q "INSTALLED:.*Nine-9.9.9-x86_64.AppImage" \
    "$TEST_ROOT/home/nine-bootstrap-test.txt"
[ -f "$TEST_ROOT/home/Applications/Nine/Nine-9.9.9-x86_64.AppImage" ]

build_release "1.3.0" "valid"
rm -f "$TEST_ROOT/home/nine-bootstrap-test.txt"
HOME="$TEST_ROOT/home" \
NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
bash "$SCRIPT_DIR/nine-tool.sh" repair
grep -q "INSTALLED:.*Nine-1.3.0-x86_64.AppImage" \
    "$TEST_ROOT/home/nine-bootstrap-test.txt"
[ -f "$TEST_ROOT/home/Applications/Nine/Nine-1.3.0-x86_64.AppImage" ]

build_release "9.9.9" "valid"
rm -f "$TEST_ROOT/home/nine-bootstrap-test.txt"
HOME="$TEST_ROOT/home" \
bash "$SCRIPT_DIR/nine-tool.sh" install --local "$TEST_ROOT/repo"
grep -q "INSTALLED:.*Nine-9.9.9-x86_64.AppImage" \
    "$TEST_ROOT/home/nine-bootstrap-test.txt"
grep -q 'NINE_TOOLSET_VERSION=1.3.0' \
    "$TEST_ROOT/home/Applications/Nine/Utilities/nine-tool.sh"

sed -i 's/NINE_TOOLSET_VERSION=1.3.0/NINE_TOOLSET_VERSION=2.0.0/' \
    "$TEST_ROOT/home/Applications/Nine/Utilities/nine-tool.sh"
HOME="$TEST_ROOT/home" \
bash "$SCRIPT_DIR/nine-tool.sh" install --local "$TEST_ROOT/repo"
grep -q 'NINE_TOOLSET_VERSION=2.0.0' \
    "$TEST_ROOT/home/Applications/Nine/Utilities/nine-tool.sh"

build_release "9.9.8" "invalid"
printf '{"tag_name":"v9.9.8"}\n' > "$TEST_ROOT/serve/latest"
rm -f "$TEST_ROOT/home/nine-bootstrap-test.txt"

if HOME="$TEST_ROOT/home" \
   NINE_GITHUB_RELEASES_API="http://127.0.0.1:$SERVER_PORT/latest" \
   NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
   bash "$SCRIPT_DIR/nine-tool.sh" install >"$TEST_ROOT/invalid.out" 2>&1; then
    echo "Checksum failure unexpectedly succeeded"
    exit 1
fi

grep -q "did not pass SHA-256 verification" "$TEST_ROOT/invalid.out"
[ ! -e "$TEST_ROOT/home/nine-bootstrap-test.txt" ]

mkdir -p "$TEST_ROOT/incomplete/v9.9.7/Install"
if HOME="$TEST_ROOT/home" \
   bash "$SCRIPT_DIR/nine-tool.sh" validate "$TEST_ROOT/incomplete/v9.9.7" \
   --ci-mode >"$TEST_ROOT/incomplete.out" 2>&1; then
    echo "Incomplete local release unexpectedly succeeded"
    exit 1
fi
grep -q "Missing or invalid required release files:" "$TEST_ROOT/incomplete.out"
grep -q "nine-tool.sh validate 9.9.7 --ci-mode" "$TEST_ROOT/incomplete.out"
grep -q "https://github.com/xnodeoncode/Nine/releases/tag/v9.9.7" "$TEST_ROOT/incomplete.out"
grep -q "nine-9.9.7-validation.log saved to:" "$TEST_ROOT/incomplete.out"

incomplete_archive="$TEST_ROOT/serve/download/v9.9.7/Nine-9.9.7-Linux-x86_64.tar.gz"
mkdir -p "$TEST_ROOT/incomplete-release/Install/Utilities"
printf '#!/bin/bash\ntrue\n' > \
    "$TEST_ROOT/incomplete-release/Install/Nine-9.9.7-x86_64.AppImage"
chmod +x "$TEST_ROOT/incomplete-release/Install/Nine-9.9.7-x86_64.AppImage"
mkdir -p "$(dirname "$incomplete_archive")"
tar -C "$TEST_ROOT/incomplete-release" -czf "$incomplete_archive" .
sha256sum "$incomplete_archive" |
    awk -v name="Nine-9.9.7-Linux-x86_64.tar.gz" '{print $1 "  ./" name}' \
    > "$(dirname "$incomplete_archive")/CHECKSUMS.sha256"

if HOME="$TEST_ROOT/home" \
   NINE_GITHUB_RELEASES_API="http://127.0.0.1:$SERVER_PORT/latest" \
   NINE_GITHUB_RELEASES_BASE="http://127.0.0.1:$SERVER_PORT/download" \
   bash "$SCRIPT_DIR/nine-tool.sh" validate 9.9.7 --ci-mode \
   >"$TEST_ROOT/incomplete-github.out" 2>&1; then
    echo "Incomplete GitHub release unexpectedly succeeded"
    exit 1
fi
grep -q "published GitHub release" "$TEST_ROOT/incomplete-github.out"
grep -q "Report the broken release" "$TEST_ROOT/incomplete-github.out"

echo "nine-tool latest-release tests passed"
