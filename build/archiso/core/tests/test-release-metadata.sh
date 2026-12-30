#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../scripts" && pwd)
script="$script_dir/generate-release-metadata.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/rootfs"

SOURCE_DATE_EPOCH=1797724800 bash "$script" "$tmp/rootfs" 2026.12.1 testing 0123456789abcdef
metadata="$tmp/rootfs/etc/redro-release"
[[ -f "$metadata" ]]
grep -Fxq 'REDRO_NAME="Redro OS"' "$metadata"
grep -Fxq 'REDRO_VERSION="2026.12.1"' "$metadata"
grep -Fxq 'REDRO_CHANNEL="testing"' "$metadata"
grep -Fxq 'REDRO_BASE="Arch Linux"' "$metadata"
grep -Fxq 'REDRO_BASE_ID="arch"' "$metadata"
grep -Fxq 'REDRO_UPDATE_TRACK="arch-stable"' "$metadata"
grep -Fxq 'REDRO_BUILD_COMMIT="0123456789abcdef"' "$metadata"
grep -Fxq 'REDRO_BUILD_DATE="2026-12-20T00:00:00Z"' "$metadata"
[[ "$(stat -c '%a' "$metadata")" == 644 ]]

expect_failure() {
    local label=$1
    shift
    if "$@" >/dev/null 2>&1; then
        printf 'Invalid input unexpectedly accepted: %s\n' "$label" >&2
        exit 1
    fi
}

expect_failure 'invalid version' bash "$script" "$tmp/rootfs" 2026.testing testing 0123456789abcdef
expect_failure 'invalid channel' bash "$script" "$tmp/rootfs" 2026.12.1 preview 0123456789abcdef
expect_failure 'invalid commit' bash "$script" "$tmp/rootfs" 2026.12.1 testing not-a-commit
expect_failure 'invalid build epoch' env SOURCE_DATE_EPOCH=not-a-timestamp bash "$script" "$tmp/rootfs" 2026.12.1 testing 0123456789abcdef
expect_failure 'missing rootfs' bash "$script" "$tmp/missing" 2026.12.1 testing 0123456789abcdef
expect_failure 'missing arguments' bash "$script" "$tmp/rootfs" 2026.12.1 testing

echo 'Release metadata tests passed.'
