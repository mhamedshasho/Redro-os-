#!/usr/bin/env bash
set -Eeuo pipefail

ISO="${1:?Usage: validate-iso.sh ISO_PATH [REPORT_DIR]}"
REPORT_DIR="${2:-$(dirname -- "$ISO")}"
MAX_BYTES="${REDRO_MAX_ISO_BYTES:-2000000000}"
REPORT="$REPORT_DIR/ISO-VALIDATION.txt"
FILE_LIST="$REPORT_DIR/iso-file-list.txt"
ELTORITO_REPORT="$REPORT_DIR/iso-eltorito-report.txt"

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[[ "$MAX_BYTES" =~ ^[0-9]+$ ]] || fail "REDRO_MAX_ISO_BYTES must be a positive integer."
(( MAX_BYTES > 0 )) || fail "REDRO_MAX_ISO_BYTES must be greater than zero."
[[ -f "$ISO" && -r "$ISO" ]] || fail "ISO is missing or unreadable: $ISO"
command -v xorriso >/dev/null 2>&1 || fail "xorriso is required to inspect the ISO."
mkdir -p "$REPORT_DIR"

BYTES="$(stat -c '%s' "$ISO")"
SHA256="$(sha256sum "$ISO" | awk '{ print $1 }')"
FAILURES=()

if (( BYTES >= MAX_BYTES )); then
  FAILURES+=("ISO size $BYTES bytes is not strictly below $MAX_BYTES bytes")
fi

if ! xorriso -indev "$ISO" -find / -type f -exec lsdl > "$FILE_LIST" 2>&1; then
  FAILURES+=("xorriso could not inspect the ISO filesystem; see $FILE_LIST")
fi

if [[ -s "$FILE_LIST" ]]; then
  grep -Eiq 'vmlinuz' "$FILE_LIST" || FAILURES+=("no kernel (vmlinuz*) was found in the ISO")
  if ! grep -Eiq 'initrd|initramfs' "$FILE_LIST"; then
    FAILURES+=("no initrd/initramfs image was found in the ISO")
  fi
  grep -Eiq '/EFI/BOOT/BOOTX64\.EFI' "$FILE_LIST" || \
    FAILURES+=("EFI/BOOT/BOOTX64.EFI is missing")
  grep -Eiq '/EFI/BOOT/grubx64\.efi' "$FILE_LIST" || \
    FAILURES+=("EFI/BOOT/grubx64.efi is missing")
fi

if ! xorriso -indev "$ISO" -report_el_torito plain > "$ELTORITO_REPORT" 2>&1; then
  FAILURES+=("xorriso could not read the El Torito boot catalog; see $ELTORITO_REPORT")
else
  grep -Eiq 'El Torito catalog' "$ELTORITO_REPORT" || \
    FAILURES+=("El Torito boot catalog is missing")
  grep -Eiq 'El Torito boot img[[:space:]]*:[[:space:]]*[0-9]+[[:space:]]+BIOS[[:space:]]+y' "$ELTORITO_REPORT" || \
    FAILURES+=("El Torito BIOS boot entry is missing")
  grep -Eiq 'El Torito boot img[[:space:]]*:[[:space:]]*[0-9]+[[:space:]]+UEFI[[:space:]]+y' "$ELTORITO_REPORT" || \
    FAILURES+=("El Torito UEFI boot entry is missing")
fi

{
  printf 'ISO: %s\n' "$(basename -- "$ISO")"
  printf 'ISO bytes: %s\n' "$BYTES"
  printf 'ISO decimal GB: %.6f\n' "$(awk -v bytes="$BYTES" 'BEGIN { print bytes / 1000000000 }')"
  printf 'SHA-256: %s\n' "$SHA256"
  printf 'Strict maximum bytes: %s\n' "$MAX_BYTES"
  if ((${#FAILURES[@]} == 0)); then
    printf 'ISO filesystem, size, kernel/initramfs, BIOS/UEFI boot entries and UEFI loader checks: PASS\n'
  else
    printf 'ISO filesystem, size, kernel/initramfs, BIOS/UEFI boot entries and UEFI loader checks: FAIL\n'
    for failure in "${FAILURES[@]}"; do printf 'Failure: %s\n' "$failure"; done
  fi
  printf 'xorriso version: %s\n' "$(xorriso -version 2>/dev/null | sed -n '1p')"
} > "$REPORT"

cat "$REPORT"
if ((${#FAILURES[@]} > 0)); then
  exit 1
fi
