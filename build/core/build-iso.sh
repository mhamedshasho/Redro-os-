#!/usr/bin/env bash
set -Eeuo pipefail

BUILD_DIR="/var/tmp/redro-core-build"
RESULT_DIR="/results/iso-output"
LOG_FILE="/results/redro-core-build.log"
LMC_LOG="/results/livemedia-creator.log"
KS="/workspace/build/core/redro-core.ks"
RELEASEVER="45"
MAX_BYTES="1700000000"

mkdir -p "$BUILD_DIR" "$RESULT_DIR"
rm -f "$LOG_FILE" "$LMC_LOG"
exec > >(tee -a "$LOG_FILE") 2>&1
trap 'status=$?; echo "BUILD_EXIT_CODE=$status"; echo "BUILD_FINISHED_UTC=$(date -u +%FT%TZ)"; df -h; df -ih; exit "$status"' EXIT
rm -rf "$RESULT_DIR"
timeout --signal=TERM --kill-after=60 5400 dnf -y upgrade --refresh --setopt=retries=3 --setopt=timeout=30
timeout --signal=TERM --kill-after=60 5400 dnf -y install --setopt=retries=3 --setopt=timeout=30 lorax-lmc-novirt pykickstart qemu-img xorriso isomd5sum squashfs-tools syslinux grub2-pc-modules git-core policycoreutils selinux-policy-targeted

command -v livemedia-creator >/dev/null
command -v ksvalidator >/dev/null
command -v load_policy >/dev/null
test -s /usr/lib/grub/i386-pc/moddep.lst
ksvalidator "$KS"

echo "BUILD_TOOL_VERSIONS_BEGIN"
rpm -q lorax-lmc-novirt lorax anaconda xorriso 2>&1 || true
echo "BUILD_TOOL_VERSIONS_END"

timeout --signal=TERM --kill-after=300 14400 livemedia-creator \
  --make-iso \
  --iso-only \
  --no-virt \
  --ks "$KS" \
  --resultdir "$RESULT_DIR" \
  --logfile "$LMC_LOG" \
  --project "Redro OS Core" \
  --releasever "$RELEASEVER" \
  --volid "REDRO_OS_CORE" \
  --tmp "$BUILD_DIR"

mapfile -t ISOS < <(find "$RESULT_DIR" -maxdepth 1 -type f -iname '*.iso' -printf '%p\n' | sort)
if [[ "${#ISOS[@]}" -eq 0 ]]; then
  echo "ERROR: livemedia-creator returned success but no top-level ISO exists in $RESULT_DIR." >&2
  echo "RESULT_DIRECTORY_CONTENTS_BEGIN"
  find "$RESULT_DIR" -maxdepth 4 -type f -printf '%p %s bytes\n' 2>&1 | sort || true
  echo "RESULT_DIRECTORY_CONTENTS_END"
  echo "LIVEMEDIA_CREATOR_LOG_TAIL_BEGIN"
  tail -n 300 "$LMC_LOG" 2>&1 || true
  echo "LIVEMEDIA_CREATOR_LOG_TAIL_END"
  echo "ANACONDA_LOG_FILES_BEGIN"
  find /results -maxdepth 4 -type f -name '*.log' -printf '%p %s bytes\n' 2>&1 | sort || true
  echo "ANACONDA_LOG_FILES_END"
  exit 20
fi

{
  echo "Redro OS Core build report"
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
