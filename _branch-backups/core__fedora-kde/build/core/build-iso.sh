#!/usr/bin/env bash
set -Eeuo pipefail

BUILD_DIR="/var/tmp/redro-core-build"
RESULT_DIR="/results/iso-output"
KS="/workspace/build/core/redro-core.ks"
RELEASEVER="45"
MAX_BYTES="1700000000"

mkdir -p "$BUILD_DIR"
rm -rf "$RESULT_DIR"
dnf -y upgrade --refresh
dnf -y install lorax-lmc-novirt pykickstart qemu-img xorriso isomd5sum squashfs-tools syslinux git-core

command -v livemedia-creator >/dev/null
command -v ksvalidator >/dev/null
ksvalidator "$KS"

livemedia-creator \
  --make-iso \
  --no-virt \
  --ks "$KS" \
  --resultdir "$RESULT_DIR" \
  --project "Redro OS Core" \
  --releasever "$RELEASEVER" \
  --volid "REDRO_OS_CORE" \
  --tmp "$BUILD_DIR"

mapfile -t ISOS < <(find "$RESULT_DIR" -maxdepth 1 -type f -iname '*.iso' -printf '%p\n' | sort)
if [[ "${#ISOS[@]}" -eq 0 ]]; then
  echo "ERROR: Build completed without producing an ISO." >&2
  exit 20
fi

{
  echo "Redro OS Core build report"
  echo "Redro OS version: 2026.1"
  echo "Build UTC: $(date -u +%FT%TZ)"
  echo "Fedora release: $RELEASEVER"
  echo
  for iso in "${ISOS[@]}"; do
    bytes="$(stat -c '%s' "$iso")"
    sha="$(sha256sum "$iso" | awk '{print $1}')"
    printf 'ISO: %s\nBytes: %s\nDecimal GB: %.3f\nSHA-256: %s\n' \
      "$(basename "$iso")" "$bytes" "$(awk -v n="$bytes" 'BEGIN {print n/1000000000}')" "$sha"
    if (( bytes < MAX_BYTES )); then
      echo "Size target: PASS (< 1,700,000,000 bytes)"
    else
      echo "Size target: NOT MET (image retained; no essential components removed)"
    fi
    echo
  done
} | tee "$RESULT_DIR/BUILD-REPORT.txt"

for iso in "${ISOS[@]}"; do
  xorriso -indev "$iso" -find / -name vmlinuz -print > "$RESULT_DIR/iso-kernel-files.txt" 2>&1
  grep -qi 'vmlinuz' "$RESULT_DIR/iso-kernel-files.txt"
  xorriso -indev "$iso" -find / -name initrd.img -print > "$RESULT_DIR/iso-initrd-files.txt" 2>&1
  grep -qi 'initrd.img' "$RESULT_DIR/iso-initrd-files.txt"
  xorriso -indev "$iso" -find / -name BOOTX64.EFI -print > "$RESULT_DIR/iso-uefi-files.txt" 2>&1 || true
done

find "$RESULT_DIR" -maxdepth 1 -type f -printf '%f %s bytes\n' | sort
