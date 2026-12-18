#!/usr/bin/env bash
set -Eeuo pipefail

ISO="${1:?Usage: capture-target-rpm-inventory.sh ISO_PATH RESULTS_DIRECTORY}"
RESULTS_DIR="${2:?Usage: capture-target-rpm-inventory.sh ISO_PATH RESULTS_DIRECTORY}"

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[[ -f "$ISO" && -r "$ISO" ]] || fail "ISO is missing or unreadable: $ISO"
mkdir -p "$RESULTS_DIR"

for cmd in xorriso unsquashfs mount umount mountpoint rpm sort awk wc tr find mktemp; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Required target-inventory tool is unavailable: $cmd"
done

TMP_DIR="$(mktemp -d "${TMPDIR:-/var/tmp}/redro-rpm-inventory.XXXXXXXX")"
SQUASHFS_IMAGE="$TMP_DIR/squashfs.img"
ROOT_MOUNT="$TMP_DIR/root"
mkdir -p "$ROOT_MOUNT"

cleanup() {
  local status=$?
  trap - EXIT
  if mountpoint -q "$ROOT_MOUNT"; then
    umount "$ROOT_MOUNT" || printf 'WARNING: Could not unmount target runtime at %s\n' "$ROOT_MOUNT" >&2
  fi
  rm -rf -- "$TMP_DIR"
  exit "$status"
}
trap cleanup EXIT

printf 'RPM_INVENTORY_SOURCE=ISO:/LiveOS/squashfs.img\n'
printf 'Extracting the target runtime from %s\n' "$ISO"
xorriso -osirrox on -indev "$ISO" -extract /LiveOS/squashfs.img "$SQUASHFS_IMAGE"
[[ -s "$SQUASHFS_IMAGE" ]] || fail 'The ISO does not contain a non-empty /LiveOS/squashfs.img.'
if ! LC_ALL=C unsquashfs -s "$SQUASHFS_IMAGE" > "$TMP_DIR/squashfs-superblock.txt" 2>&1; then
  cp -- "$TMP_DIR/squashfs-superblock.txt" "$RESULTS_DIR/target-squashfs-superblock.txt"
  cat "$RESULTS_DIR/target-squashfs-superblock.txt"
  fail 'unsquashfs could not inspect the target runtime.'
fi
cp -- "$TMP_DIR/squashfs-superblock.txt" "$RESULTS_DIR/target-squashfs-superblock.txt"
cat "$RESULTS_DIR/target-squashfs-superblock.txt"
grep -Eiq '^Compression[[:space:]]+xz([[:space:]]|$)' "$TMP_DIR/squashfs-superblock.txt" || \
  fail 'The target runtime is not XZ-compressed as configured.'
grep -Eiq '^Block size[[:space:]]+1048576([[:space:]]|$)' "$TMP_DIR/squashfs-superblock.txt" || \
  fail 'The target runtime does not use the configured 1 MiB SquashFS block size.'

printf 'Mounting the Fedora live runtime read-only as SquashFS.\n'
mount -t squashfs -o loop,ro "$SQUASHFS_IMAGE" "$ROOT_MOUNT"

if [[ ! -d "$ROOT_MOUNT/usr/lib/sysimage/rpm" && ! -d "$ROOT_MOUNT/var/lib/rpm" ]]; then
  printf 'ERROR: The mounted /LiveOS/squashfs.img is not the expected direct Fedora root (no RPM database directory).\n' >&2
  printf 'Mounted root top-level entries:\n' >&2
  find "$ROOT_MOUNT" -mindepth 1 -maxdepth 1 -printf '%f\n' 2>&1 | LC_ALL=C sort >&2 || true
  exit 2
fi

MANIFEST_TMP="$TMP_DIR/target-package-manifest.txt"
SIZES_TMP="$TMP_DIR/target-package-sizes.tsv"
NAMES_TMP="$TMP_DIR/target-package-names.txt"
rpm --root "$ROOT_MOUNT" -qa \
  --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' \
  | LC_ALL=C sort > "$MANIFEST_TMP"
rpm --root "$ROOT_MOUNT" -qa \
  --qf '%{SIZE}\t%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' \
  | LC_ALL=C sort -t $'\t' -k1,1nr -k2,2 > "$SIZES_TMP"
rpm --root "$ROOT_MOUNT" -qa \
  --qf '%{NAME}\n' \
  | LC_ALL=C sort > "$NAMES_TMP"

MANIFEST_COUNT="$(wc -l < "$MANIFEST_TMP" | tr -d '[:space:]')"
SIZES_COUNT="$(awk -F '\t' 'NF >= 2 { count++ } END { print count+0 }' "$SIZES_TMP")"
NAMES_COUNT="$(wc -l < "$NAMES_TMP" | tr -d '[:space:]')"
(( MANIFEST_COUNT > 0 )) || fail 'RPM query returned an empty target package manifest.'
[[ "$MANIFEST_COUNT" == "$SIZES_COUNT" && "$MANIFEST_COUNT" == "$NAMES_COUNT" ]] || \
  fail "RPM inventory counts differ (manifest=$MANIFEST_COUNT sizes=$SIZES_COUNT names=$NAMES_COUNT)."

mv -- "$MANIFEST_TMP" "$RESULTS_DIR/target-package-manifest.txt"
mv -- "$SIZES_TMP" "$RESULTS_DIR/target-package-sizes.tsv"
mv -- "$NAMES_TMP" "$RESULTS_DIR/target-package-names.txt"
{
  printf 'inventory_source=ISO:/LiveOS/squashfs.img (read-only SquashFS root)\n'
  printf 'target_rpm_count=%s\n' "$MANIFEST_COUNT"
  printf 'target_rpm_name_count=%s\n' "$NAMES_COUNT"
  printf 'target_rpmdb_path=%s\n' \
    "$([[ -d "$ROOT_MOUNT/usr/lib/sysimage/rpm" ]] && printf '%s' /usr/lib/sysimage/rpm || printf '%s' /var/lib/rpm)"
} > "$RESULTS_DIR/target-package-inventory-report.txt"
printf 'Target RPM inventory captured: %s packages.\n' "$MANIFEST_COUNT"
