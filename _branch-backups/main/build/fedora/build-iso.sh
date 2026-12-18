#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
KS="${REDRO_KS:-$ROOT/build/fedora/redro-core.ks}"
OUT="${REDRO_OUTPUT_DIR:-$ROOT/out/fedora}"
MAX_BYTES="${REDRO_MAX_ISO_BYTES:-1699999999}"

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[[ "$(id -u)" -eq 0 ]] || fail "Run this script as root on a dedicated Fedora build host."
[[ -r /etc/os-release ]] || fail "Cannot identify the build operating system."
. /etc/os-release
[[ "${ID:-}" == "fedora" ]] || fail "The build host must be Fedora Linux."
[[ "$(uname -m)" == "x86_64" ]] || fail "The first Redro Core build target is x86_64."
[[ -f "$KS" ]] || fail "Kickstart file not found: $KS"
command -v livemedia-creator >/dev/null 2>&1 || fail "Install the Fedora lorax package first."
command -v sha256sum >/dev/null 2>&1 || fail "sha256sum is required."
command -v rpm >/dev/null 2>&1 || fail "rpm is required."

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"

livemedia-creator --make-iso --ks "$KS" --no-virt --resultdir "$OUT"

mapfile -t images < <(find "$OUT" -maxdepth 1 -type f -name '*.iso' -printf '%p\n' | sort)
[[ "${#images[@]}" -eq 1 ]] || fail "Expected exactly one ISO in $OUT; found ${#images[@]}."

ISO="${images[0]}"
BYTES="$(stat -c '%s' "$ISO")"
SHA="$(sha256sum "$ISO" | awk '{print $1}')"

printf '%s\n' "$BYTES" > "$OUT/iso-size-bytes.txt"
printf '%s  %s\n' "$SHA" "$(basename "$ISO")" > "$OUT/SHA256SUMS"
rpm -qa --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' | sort > "$OUT/build-host-rpm-inventory.txt"

{
  printf 'Redro OS Core build report\n'
  printf 'Build host: %s\n' "${PRETTY_NAME:-Fedora}"
  printf 'Build host release: %s\n' "${VERSION_ID:-unknown}"
  printf 'Architecture: %s\n' "$(uname -m)"
  printf 'ISO: %s\n' "$(basename "$ISO")"
  printf 'ISO bytes: %s\n' "$BYTES"
  printf 'ISO SHA-256: %s\n' "$SHA"
  printf 'Target maximum bytes: %s\n' "$MAX_BYTES"
  if (( BYTES <= MAX_BYTES )); then
    printf 'Size target: PASS\n'
  else
    printf 'Size target: FAIL\n'
  fi
  printf 'Build and VM validation: NOT PERFORMED BY THIS SCRIPT\n'
} > "$OUT/BUILD-REPORT.txt"

cat "$OUT/BUILD-REPORT.txt"

(( BYTES <= MAX_BYTES )) || fail "ISO exceeds the configured size target. No components were removed automatically."
