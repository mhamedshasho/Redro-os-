#!/usr/bin/env bash
set -Eeuo pipefail

BUILD_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
VALIDATOR="$BUILD_DIR/validate-iso.sh"
command -v xorriso >/dev/null 2>&1 || { echo 'xorriso is required for validator tests' >&2; exit 2; }
[[ -f "$VALIDATOR" ]] || { echo "validator is missing: $VALIDATOR" >&2; exit 2; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

make_iso() {
  local tree="$1" output="$2"
  mkdir -p "$tree/isolinux" "$tree/images"
  dd if=/dev/zero of="$tree/isolinux/isolinux.bin" bs=2048 count=1 status=none
  dd if=/dev/zero of="$tree/images/efiboot.img" bs=1M count=1 status=none
  xorriso -as mkisofs -quiet -o "$output" -R \
    -b isolinux/isolinux.bin -c isolinux/boot.cat \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -eltorito-alt-boot -e images/efiboot.img -no-emul-boot "$tree"
}

FULL_TREE="$TMP/full-tree"
mkdir -p "$FULL_TREE/images/pxeboot" "$FULL_TREE/EFI/BOOT"
touch "$FULL_TREE/images/pxeboot/vmlinuz-7.3.8-test"
touch "$FULL_TREE/images/pxeboot/initramfs-7.3.8-test.img"
touch "$FULL_TREE/EFI/BOOT/BOOTX64.EFI"
touch "$FULL_TREE/EFI/BOOT/grubx64.efi"
FULL_ISO="$TMP/full.iso"
make_iso "$FULL_TREE" "$FULL_ISO"

REDRO_MAX_ISO_BYTES=2000000000 bash "$VALIDATOR" "$FULL_ISO" "$TMP/valid" > "$TMP/valid-output.txt"
grep -q 'checks: PASS' "$TMP/valid/ISO-VALIDATION.txt"
grep -q 'vmlinuz-7.3.8-test' "$TMP/valid/iso-file-list.txt"
grep -q 'initramfs-7.3.8-test.img' "$TMP/valid/iso-file-list.txt"
grep -q 'BOOTX64.EFI' "$TMP/valid/iso-file-list.txt"
grep -q 'grubx64.efi' "$TMP/valid/iso-file-list.txt"
grep -Eiq 'El Torito boot img[[:space:]]*:[[:space:]]*[0-9]+[[:space:]]+BIOS[[:space:]]+y' \
  "$TMP/valid/iso-eltorito-report.txt"
grep -Eiq 'El Torito boot img[[:space:]]*:[[:space:]]*[0-9]+[[:space:]]+UEFI[[:space:]]+y' \
  "$TMP/valid/iso-eltorito-report.txt"

ISO_BYTES="$(stat -c '%s' "$FULL_ISO")"
if REDRO_MAX_ISO_BYTES="$ISO_BYTES" bash "$VALIDATOR" "$FULL_ISO" "$TMP/equal-limit" > "$TMP/equal-limit-output.txt" 2>&1; then
  echo 'validator accepted an ISO exactly equal to the configured maximum' >&2
  exit 1
fi
grep -q 'not strictly below' "$TMP/equal-limit/ISO-VALIDATION.txt"

NONBOOT_ISO="$TMP/nonboot.iso"
xorriso -as mkisofs -quiet -o "$NONBOOT_ISO" -R "$FULL_TREE"
if REDRO_MAX_ISO_BYTES=2000000000 bash "$VALIDATOR" "$NONBOOT_ISO" "$TMP/nonboot" > "$TMP/nonboot-output.txt" 2>&1; then
  echo 'validator accepted an ISO without an El Torito boot catalog' >&2
  exit 1
fi
grep -q 'El Torito boot catalog is missing' "$TMP/nonboot/ISO-VALIDATION.txt"

INCOMPLETE_TREE="$TMP/incomplete-tree"
mkdir -p "$INCOMPLETE_TREE/images/pxeboot" "$INCOMPLETE_TREE/EFI/BOOT"
touch "$INCOMPLETE_TREE/images/pxeboot/vmlinuz"
touch "$INCOMPLETE_TREE/images/pxeboot/initrd.img"
touch "$INCOMPLETE_TREE/EFI/BOOT/BOOTX64.EFI"
INCOMPLETE_ISO="$TMP/incomplete.iso"
make_iso "$INCOMPLETE_TREE" "$INCOMPLETE_ISO"
if REDRO_MAX_ISO_BYTES=2000000000 bash "$VALIDATOR" "$INCOMPLETE_ISO" "$TMP/incomplete" > "$TMP/incomplete-output.txt" 2>&1; then
  echo 'validator accepted an ISO missing the EFI GRUB loader' >&2
  exit 1
fi
grep -q 'EFI/BOOT/grubx64.efi is missing' "$TMP/incomplete/ISO-VALIDATION.txt"

echo 'ISO validator regression tests: PASS (filesystem listing, BIOS/UEFI catalog entries, bootloader files, strict size boundary)'
