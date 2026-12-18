#!/usr/bin/env bash
set -Eeuo pipefail

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROFILE_DIR="$SOURCE_DIR/build/core-light"
WORK_DIR="$SOURCE_DIR/.build/core-light"
RESULT_ROOT="${1:-$SOURCE_DIR/output/core-light}"
RESULT_DIR="$RESULT_ROOT/output"
MAX_ISO_BYTES=1500000000
PACKAGE_TEST="$PROFILE_DIR/tests/test-package-list.sh"

mkdir -p "$RESULT_DIR" "$WORK_DIR"
exec > >(tee "$RESULT_ROOT/build.log") 2>&1
if [[ ! -f "$PACKAGE_TEST" ]]; then
  echo "Missing Core Light package-list regression test: $PACKAGE_TEST" >&2
  exit 2
fi
bash "$PACKAGE_TEST" "$PROFILE_DIR/config/package-lists/redro-core-light.list.chroot" "$PROFILE_DIR/config/archives/redro-security.list.chroot" "$PROFILE_DIR/build-iso.sh"
cd "$WORK_DIR"
rm -rf config
cp -a "$PROFILE_DIR/config" .

lb config \
  --mode debian \
  --distribution trixie \
  --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --binary-images iso-hybrid \
  --compression xz \
  --security false \
  --linux-packages none \
  --initsystem systemd \
  --debian-installer live \
  --debian-installer-gui false \
  --apt-recommends false \
  --apt-indices false \
  --apt-source-archives false

lb build

mapfile -t images < <(find "$WORK_DIR" -maxdepth 1 -type f -name "*.iso" -size +0c)
if [[ "${#images[@]}" -ne 1 ]]; then
  printf 'Expected exactly one non-empty ISO, found %s\n' "${#images[@]}" >&2
  exit 1
fi

ISO_NAME="redro-os-core-light-trixie-amd64.iso"
cp "${images[0]}" "$RESULT_DIR/$ISO_NAME"
ISO_BYTES="$(stat -c '%s' "$RESULT_DIR/$ISO_NAME")"
ISO_SHA256="$(sha256sum "$RESULT_DIR/$ISO_NAME" | awk '{print $1}')"

cat > "$RESULT_DIR/BUILD-REPORT.txt" <<EOF
Redro OS Core Light
Version: 2026.1
Base: Debian 13 Trixie
Architecture: amd64
Desktop: XFCE
Size bytes: $ISO_BYTES
SHA-256: $ISO_SHA256
Maximum target bytes: $MAX_ISO_BYTES
Size decimal GB: $(awk -v size="$ISO_BYTES" 'BEGIN { printf "%.3f", size / 1000000000 }')
Target met: $([[ "$ISO_BYTES" -lt "$MAX_ISO_BYTES" ]] && echo yes || echo no)
Source commit: ${GITHUB_SHA:-local}
Build run: ${GITHUB_RUN_ID:-local}
EOF

(cd "$RESULT_DIR" && sha256sum "$ISO_NAME" > SHA256SUMS)
cat "$RESULT_DIR/BUILD-REPORT.txt"

if [[ "$ISO_BYTES" -ge "$MAX_ISO_BYTES" ]]; then
  echo "ISO exceeds the strict 1.50 GB acceptance target." >&2
  exit 1
fi
