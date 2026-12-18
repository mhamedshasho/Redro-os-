#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_LIST="${1:-$TEST_DIR/../config/package-lists/redro-core-light.list.chroot}"
SECURITY_LIST="${2:-$TEST_DIR/../config/archives/redro-security.list.chroot}"
BUILD_SCRIPT="${3:-$TEST_DIR/../build-iso.sh}"
PROFILE_SCRIPT="$TEST_DIR/../config/includes.chroot/etc/profile.d/redro-neofetch.sh"
BRANDING_HOOK="$TEST_DIR/../config/hooks/normal/0200-redro-branding.hook.chroot"
ZRAM_CONFIG="$TEST_DIR/../config/includes.chroot/etc/default/zramswap"

for file in "$PACKAGE_LIST" "$SECURITY_LIST" "$BUILD_SCRIPT" "$PROFILE_SCRIPT" "$BRANDING_HOOK" "$ZRAM_CONFIG"; do
  [[ -s "$file" ]] || { echo "Required Core Light build file is missing: $file" >&2; exit 1; }
done

grep -Fxq 'fastfetch' "$PACKAGE_LIST" || {
  echo 'Debian Trixie Core Light must use the available fastfetch package.' >&2
  exit 1
}
grep -Fxq 'live-config-systemd' "$PACKAGE_LIST" || {
  echo 'Core Light package list must select the systemd live-config backend.' >&2
  exit 1
}
for unavailable in neofetch live-installer live-config-sysvinit sysvinit-core; do
  if grep -Fxq "$unavailable" "$PACKAGE_LIST"; then
    echo "Core Light package list contains unavailable/unsupported package: $unavailable" >&2
    exit 1
  fi
done

grep -Fxq 'deb http://security.debian.org/debian-security trixie-security main contrib non-free-firmware' "$SECURITY_LIST" || {
  echo 'Core Light must configure the official Debian Trixie Security archive during bootstrap.' >&2
  exit 1
}
grep -Fq -- '--debian-installer live' "$BUILD_SCRIPT" || {
  echo 'Core Light must retain the Debian live installer integration.' >&2
  exit 1
}
grep -Fq -- '--initsystem systemd' "$BUILD_SCRIPT" || {
  echo 'Core Light live-build must explicitly select systemd to avoid the SysVinit package conflict.' >&2
  exit 1
}

grep -Fq 'fastfetch --logo-type file --logo /usr/local/share/redro/neofetch-logo.txt' "$PROFILE_SCRIPT" || {
  echo 'Interactive Redro terminal branding must use Fastfetch.' >&2
  exit 1
}
grep -Fq 'fastfetch --logo-type file --logo /usr/local/share/redro/neofetch-logo.txt' "$BRANDING_HOOK" || {
  echo 'The branding hook must install a Fastfetch-compatible terminal profile.' >&2
  exit 1
}
grep -Fxq 'ALGO=lz4' "$ZRAM_CONFIG" || { echo 'Core Light must use the documented low-overhead LZ4 ZRAM algorithm.' >&2; exit 1; }
grep -Fxq 'PERCENT=50' "$ZRAM_CONFIG" || { echo 'Core Light ZRAM maximum must remain 50 percent of RAM.' >&2; exit 1; }
grep -Fxq 'PRIORITY=100' "$ZRAM_CONFIG" || { echo 'Core Light ZRAM swap priority must remain 100.' >&2; exit 1; }

if grep -Eiq 'trusted=yes|allow-unauthenticated|Verify-Peer[[:space:]]*=[[:space:]]*false|Verify-Host[[:space:]]*=[[:space:]]*false' "$SECURITY_LIST" "$BUILD_SCRIPT"; then
  echo 'Core Light must not bypass APT repository authentication or TLS verification globally.' >&2
  exit 1
fi

printf '%s\n' 'Core Light package-list regression tests: PASS (Trixie package names, Fastfetch branding, Debian Installer integration, signed Debian Security archive)'
