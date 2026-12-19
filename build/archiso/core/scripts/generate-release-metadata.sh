#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s ROOTFS VERSION CHANNEL COMMIT\n' "$0" >&2
    printf 'Example: %s ./profile/airootfs 2026.12.1 testing 0123456789abcdef\n' "$0" >&2
}

if [[ $# -ne 4 ]]; then
    usage
    exit 2
fi

rootfs=$1
version=$2
channel=$3
commit=$4

if [[ ! "$version" =~ ^[0-9]{4}\.[0-9]+(\.[0-9]+){0,2}$ ]]; then
    printf 'Invalid Redro version: %s (expected YYYY.M[.N[.P]])\n' "$version" >&2
    exit 2
fi

case "$channel" in
    stable|beta|testing|development) ;;
    *)
        printf 'Invalid channel: %s (stable, beta, testing, development)\n' "$channel" >&2
        exit 2
        ;;
esac

if [[ ! "$commit" =~ ^[0-9a-fA-F]{7,40}$ ]]; then
    printf 'Invalid Git commit identifier: %s\n' "$commit" >&2
    exit 2
fi

if [[ ! -d "$rootfs" ]]; then
    printf 'Root filesystem directory does not exist: %s\n' "$rootfs" >&2
    exit 2
fi

build_epoch=${SOURCE_DATE_EPOCH:-$(date -u +%s)}
if [[ ! "$build_epoch" =~ ^[0-9]+$ ]]; then
    printf 'SOURCE_DATE_EPOCH must be an integer Unix timestamp\n' "$build_epoch" >&2
    exit 2
fi

build_date=$(date -u -d "@$build_epoch" '+%Y-%m-%dT%H:%M:%SZ')
mkdir -p "$rootfs/etc"
cat > "$rootfs/etc/redro-release" <<RELEASE
REDRO_NAME="Redro OS"
REDRO_VERSION="$version"
REDRO_CHANNEL="$channel"
REDRO_BASE="Arch Linux"
REDRO_BASE_ID="arch"
REDRO_UPDATE_TRACK="arch-stable"
REDRO_BUILD_COMMIT="${commit,,}"
REDRO_BUILD_DATE="$build_date"
RELEASE
chmod 0644 "$rootfs/etc/redro-release"
printf 'Wrote %s/etc/redro-release\n' "$rootfs"
