#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_SCRIPT="$TEST_DIR/../capture-target-rpm-inventory.sh"
command -v xorriso >/dev/null 2>&1 || { echo 'xorriso is required for RPM inventory tests' >&2; exit 2; }
[[ -x "$CAPTURE_SCRIPT" ]] || { echo "RPM inventory helper is missing: $CAPTURE_SCRIPT" >&2; exit 2; }

TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT
FAKE_BIN="$TMP/fake-bin"
ISO_TREE="$TMP/iso-tree"
mkdir -p "$FAKE_BIN" "$ISO_TREE/LiveOS"
printf 'synthetic direct squashfs placeholder\n' > "$ISO_TREE/LiveOS/squashfs.img"
ISO="$TMP/inventory-test.iso"
xorriso -as mkisofs -quiet -o "$ISO" -R "$ISO_TREE"

cat > "$FAKE_BIN/mount" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
[[ "${1:-}" == "-t" && "${2:-}" == "squashfs" && "${3:-}" == "-o" && "${4:-}" == "loop,ro" ]] || {
  echo "unexpected mount options: $*" >&2
  exit 2
}
[[ -s "${5:?SquashFS image path required}" ]] || { echo 'SquashFS image is missing' >&2; exit 2; }
DEST="${!#}"
mkdir -p "$DEST/usr/lib/sysimage/rpm"
printf 'mounted\n' > "$DEST/.fake-mounted"
EOF
cat > "$FAKE_BIN/mountpoint" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
[[ -f "${2:?mountpoint path required}/.fake-mounted" ]]
EOF
cat > "$FAKE_BIN/umount" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
rm -f -- "${1:?mountpoint path required}/.fake-mounted"
EOF
cat > "$FAKE_BIN/unsquashfs" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
[[ "${1:-}" == '-s' && -s "${2:-}" ]] || { echo "unexpected unsquashfs arguments: $*" >&2; exit 2; }
printf '%s\n' 'Found a valid SQUASHFS 4:0 superblock' "Compression ${FAKE_SQUASHFS_COMPRESSION:-xz}" "Block size ${FAKE_SQUASHFS_BLOCK_SIZE:-1048576}"
if [[ "${FAKE_UNSQUASHFS_EXIT:-0}" != 0 ]]; then
  printf '%s\n' 'synthetic unsquashfs failure' >&2
  exit "$FAKE_UNSQUASHFS_EXIT"
fi
EOF
cat > "$FAKE_BIN/rpm" <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
case "$*" in
  *'%{SIZE}'*)
    printf '1024\talpha-1.0-1.fc45.x86_64\n'
    printf '4096\tbeta-2.0-3.fc45.noarch\n'
    ;;
  *'%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n'*)
    printf 'beta-2.0-3.fc45.noarch\n'
    printf 'alpha-1.0-1.fc45.x86_64\n'
    ;;
  *'%{NAME}\n'*)
    printf 'beta\n'
    printf 'alpha\n'
    ;;
  *'%{NAME}'*)
    printf 'beta-2.0-3.fc45.noarch\n'
    printf 'alpha-1.0-1.fc45.x86_64\n'
    ;;
  *)
    echo "unexpected rpm arguments: $*" >&2
    exit 2
    ;;
esac
EOF
chmod +x "$FAKE_BIN"/*

PATH="$FAKE_BIN:$PATH" TMPDIR="$TMP" bash "$CAPTURE_SCRIPT" "$ISO" "$TMP/results" > "$TMP/capture-output.txt"

[[ "$(cat "$TMP/results/target-package-manifest.txt")" == $'alpha-1.0-1.fc45.x86_64\nbeta-2.0-3.fc45.noarch' ]]
[[ "$(wc -l < "$TMP/results/target-package-manifest.txt" | tr -d '[:space:]')" == 2 ]]
[[ "$(cat "$TMP/results/target-package-names.txt")" == $'alpha\nbeta' ]]
[[ "$(wc -l < "$TMP/results/target-package-names.txt" | tr -d '[:space:]')" == 2 ]]
[[ "$(sed -n '1p' "$TMP/results/target-package-sizes.tsv")" == $'4096\tbeta-2.0-3.fc45.noarch' ]]
[[ "$(sed -n '2p' "$TMP/results/target-package-sizes.tsv")" == $'1024\talpha-1.0-1.fc45.x86_64' ]]
grep -q '^target_rpm_count=2$' "$TMP/results/target-package-inventory-report.txt"
grep -q '^target_rpm_name_count=2$' "$TMP/results/target-package-inventory-report.txt"
grep -q '^inventory_source=ISO:/LiveOS/squashfs.img' "$TMP/results/target-package-inventory-report.txt"
grep -Fxq 'Compression xz' "$TMP/results/target-squashfs-superblock.txt"
grep -Fxq 'Block size 1048576' "$TMP/results/target-squashfs-superblock.txt"

if PATH="$FAKE_BIN:$PATH" TMPDIR="$TMP" FAKE_SQUASHFS_BLOCK_SIZE=131072 \
  bash "$CAPTURE_SCRIPT" "$ISO" "$TMP/results-invalid" > "$TMP/capture-invalid-output.txt" 2>&1; then
  echo 'Inventory capture should reject a non-1-MiB SquashFS block size.' >&2
  exit 1
fi
grep -Fq 'The target runtime does not use the configured 1 MiB SquashFS block size.' "$TMP/capture-invalid-output.txt"
grep -Fxq 'Block size 131072' "$TMP/results-invalid/target-squashfs-superblock.txt"
[[ ! -e "$TMP/results-invalid/target-package-manifest.txt" ]]

if PATH="$FAKE_BIN:$PATH" TMPDIR="$TMP" FAKE_UNSQUASHFS_EXIT=7 \
  bash "$CAPTURE_SCRIPT" "$ISO" "$TMP/results-unsquashfs-failed" > "$TMP/capture-unsquashfs-failed-output.txt" 2>&1; then
  echo 'Inventory capture should reject a failed unsquashfs inspection.' >&2
  exit 1
fi
grep -Fq 'unsquashfs could not inspect the target runtime.' "$TMP/capture-unsquashfs-failed-output.txt"
grep -Fq 'synthetic unsquashfs failure' "$TMP/results-unsquashfs-failed/target-squashfs-superblock.txt"

printf '%s\n' 'Target RPM inventory regression tests: PASS (ISO extraction, unsquashfs output format, report retention on inspection/settings failure, direct-root layout, exact package names, manifest, deterministic size order, inventory report)'
