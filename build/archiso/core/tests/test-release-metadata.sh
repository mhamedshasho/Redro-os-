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
grep -Fx 'REDRO_NAME="Redro OS"' "$metadata"
grep -Fx 'REDRO_VERSION="2026.12.1"' "$metadata"
grep -Fx 'REDRO_CHANNEL="testing"' "$metadata"
grep -Fx 'REDRO_BASE_ID="arch"' "$metadata"
grep -Fx 'REDRO_UPDATE_TRACK="arch-stable"' "$metadata"
grep -Fx 'REDRO_BUILD_COMMIT="0123456789abcdef"' "$metadata"
grep -Fx 'REDRO_BUILD_DATE="2026-12-20T00:00:00Z"' "$metadata"

if bash "$script" "$tmp/rootfs" 2026.testing testing 0123456789abcdef >/dev/null 2>&1; then
    echo 'Invalid version unexpectedly accepted' >&2
    exit 1
fi
if "$script" "$tmp/rootfs" 2026.12.1 preview 0123456789abcdef >/dev/null 2>&1; then
    echo 'Invalid channel unexpectedly accepted' >&2
    exit 1
fi
if "$script" "$tmp/rootfs" 2026.12.1 testing not-a-commit >/dev/null 2>&1; then
    echo 'Invalid commit unexpectedly accepted' >&2
    exit 1
fi

echo 'Release metadata tests passed.'
