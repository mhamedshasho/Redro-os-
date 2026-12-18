#!/usr/bin/env bash
set -Eeuo pipefail

BUILD_DIR="${REDRO_BUILD_DIR:-/var/tmp/redro-core-build}"
RESULTS_ROOT="${REDRO_RESULTS_ROOT:-/results}"
RESULT_DIR="${REDRO_OUTPUT_DIR:-$RESULTS_ROOT/iso-output}"
LOG_FILE="$RESULTS_ROOT/redro-core-build.log"
LMC_LOG="$RESULTS_ROOT/livemedia-creator.log"
KS="${REDRO_KS:-/workspace/build/core/redro-core.ks}"
VALIDATOR="${REDRO_VALIDATOR:-/workspace/build/core/validate-iso.sh}"
TEST_SCRIPT="${REDRO_TEST_SCRIPT:-/workspace/build/core/tests/test-validate-iso.sh}"
INVENTORY_TEST_SCRIPT="${REDRO_INVENTORY_TEST_SCRIPT:-/workspace/build/core/tests/test-capture-target-rpm-inventory.sh}"
PROFILE_TEST_SCRIPT="${REDRO_PROFILE_TEST_SCRIPT:-/workspace/build/core/tests/test-package-profile.sh}"
INVENTORY_CAPTURE="${REDRO_INVENTORY_CAPTURE:-/workspace/build/core/capture-target-rpm-inventory.sh}"
TARGET_REQUIREMENTS_CHECK="${REDRO_TARGET_REQUIREMENTS_CHECK:-/workspace/build/core/validate-target-package-requirements.sh}"
TARGET_REQUIREMENTS_TEST_SCRIPT="${REDRO_TARGET_REQUIREMENTS_TEST_SCRIPT:-/workspace/build/core/tests/test-target-package-requirements.sh}"
RELEASEVER="45"
MAX_BYTES="${REDRO_MAX_ISO_BYTES:-1700000000}"

fail() {
  local code="$1"
  shift
  printf 'ERROR: %s\n' "$*" >&2
  exit "$code"
}

finish() {
  local status=$?
  trap - EXIT
  printf 'BUILD_EXIT_CODE=%s\n' "$status"
  printf 'BUILD_FINISHED_UTC=%s\n' "$(date -u +%FT%TZ)"
  df -h || true
  df -ih || true
  exit "$status"
}

[[ "$MAX_BYTES" =~ ^[0-9]+$ ]] || fail 2 "REDRO_MAX_ISO_BYTES must be a positive integer."
(( MAX_BYTES > 0 )) || fail 2 "REDRO_MAX_ISO_BYTES must be greater than zero."
RESULT_PARENT="$(dirname -- "$RESULT_DIR")"
RESULT_BASENAME="$(basename -- "$RESULT_DIR")"
mkdir -p "$BUILD_DIR" "$RESULTS_ROOT" "$RESULT_PARENT"
RESULTS_ROOT="$(cd "$RESULTS_ROOT" && pwd)"
RESULT_DIR="$(cd "$RESULT_PARENT" && pwd)/$RESULT_BASENAME"
LOG_FILE="$RESULTS_ROOT/redro-core-build.log"
LMC_LOG="$RESULTS_ROOT/livemedia-creator.log"
rm -f "$LOG_FILE" "$LMC_LOG" \
  "$RESULTS_ROOT/target-package-manifest.txt" \
  "$RESULTS_ROOT/target-package-sizes.tsv" \
  "$RESULTS_ROOT/target-package-names.txt" \
  "$RESULTS_ROOT/target-package-size-summary.txt" \
  "$RESULTS_ROOT/target-package-inventory-report.txt" \
  "$RESULTS_ROOT/build-host-package-manifest.txt"
rm -rf -- "$RESULT_DIR"
exec > >(tee -a "$LOG_FILE") 2>&1
trap finish EXIT

printf 'BUILD_STARTED_UTC=%s\n' "$(date -u +%FT%TZ)"
printf 'FEDORA_RELEASE=%s\n' "$RELEASEVER"
printf 'MAX_ISO_BYTES=%s\n' "$MAX_BYTES"
printf 'BUILD_DIR=%s\nRESULT_DIR=%s\n' "$BUILD_DIR" "$RESULT_DIR"

[[ -r /etc/os-release ]] || fail 2 "Cannot identify the build operating system."
# shellcheck source=/etc/os-release
. /etc/os-release
[[ "${ID:-}" == "fedora" ]] || fail 2 "Build container must be Fedora Linux."
[[ "${VERSION_ID:-}" == "$RELEASEVER" ]] || fail 2 "Expected Fedora $RELEASEVER; found ${VERSION_ID:-unknown}."
[[ "$(uname -m)" == "x86_64" ]] || fail 2 "The first Redro Core build target is x86_64."
[[ -r "$KS" ]] || fail 2 "Kickstart file is not readable: $KS"
[[ -x "$VALIDATOR" ]] || fail 2 "ISO validator is missing or not executable: $VALIDATOR"
[[ -x "$TEST_SCRIPT" ]] || fail 2 "ISO validation regression test is missing or not executable: $TEST_SCRIPT"
[[ -x "$INVENTORY_TEST_SCRIPT" ]] || fail 2 "Target RPM inventory regression test is missing or not executable: $INVENTORY_TEST_SCRIPT"
[[ -x "$PROFILE_TEST_SCRIPT" ]] || fail 2 "Core package profile regression test is missing or not executable: $PROFILE_TEST_SCRIPT"
[[ -x "$INVENTORY_CAPTURE" ]] || fail 2 "Target RPM inventory helper is missing or not executable: $INVENTORY_CAPTURE"
[[ -x "$TARGET_REQUIREMENTS_CHECK" ]] || fail 2 "Target package requirements checker is missing or not executable: $TARGET_REQUIREMENTS_CHECK"
[[ -x "$TARGET_REQUIREMENTS_TEST_SCRIPT" ]] || fail 2 "Target package requirements regression test is missing or not executable: $TARGET_REQUIREMENTS_TEST_SCRIPT"

command -v dnf >/dev/null 2>&1 || fail 2 "dnf is required in the Fedora build container."
timeout --signal=TERM --kill-after=60 5400 dnf -y upgrade --refresh \
  --setopt=retries=3 --setopt=timeout=30

timeout --signal=TERM --kill-after=60 5400 dnf -y install \
  --setopt=retries=3 --setopt=timeout=30 \
  lorax-lmc-novirt pykickstart qemu-img xorriso isomd5sum \
  squashfs-tools syslinux grub2-pc-modules policycoreutils \
  selinux-policy-targeted

command -v livemedia-creator >/dev/null 2>&1 || fail 2 "livemedia-creator is unavailable."
command -v ksvalidator >/dev/null 2>&1 || fail 2 "ksvalidator is unavailable."
command -v load_policy >/dev/null 2>&1 || fail 2 "load_policy is unavailable."
command -v xorriso >/dev/null 2>&1 || fail 2 "xorriso is unavailable."
test -s /usr/lib/grub/i386-pc/moddep.lst || fail 2 "BIOS GRUB modules are missing."
ksvalidator "$KS"

printf '%s\n' 'CORE_PACKAGE_PROFILE_REGRESSION_TEST_BEGIN'
bash "$PROFILE_TEST_SCRIPT" "$KS"
printf '%s\n' 'CORE_PACKAGE_PROFILE_REGRESSION_TEST_PASS'
printf '%s\n' 'TARGET_PACKAGE_REQUIREMENTS_REGRESSION_TEST_BEGIN'
bash "$TARGET_REQUIREMENTS_TEST_SCRIPT" "$TARGET_REQUIREMENTS_CHECK"
printf '%s\n' 'TARGET_PACKAGE_REQUIREMENTS_REGRESSION_TEST_PASS'
printf '%s\n' 'ISO_SIZE_POLICY_REGRESSION_TEST_BEGIN'
bash /workspace/build/core/tests/test-iso-size-policy.sh
printf '%s\n' 'ISO_SIZE_POLICY_REGRESSION_TEST_PASS'

printf '%s\n' 'BUILD_TOOL_VERSIONS_BEGIN'
rpm -q lorax-lmc-novirt lorax pykickstart xorriso isomd5sum squashfs-tools 2>&1 || true
printf '%s\n' 'BUILD_TOOL_VERSIONS_END'
rpm -qa --qf '%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}\n' | LC_ALL=C sort \
  > "$RESULTS_ROOT/build-host-package-manifest.txt"

printf '%s\n' 'ISO_VALIDATOR_REGRESSION_TEST_BEGIN'
bash "$TEST_SCRIPT"
printf '%s\n' 'ISO_VALIDATOR_REGRESSION_TEST_PASS'
printf '%s\n' 'TARGET_RPM_INVENTORY_REGRESSION_TEST_BEGIN'
bash "$INVENTORY_TEST_SCRIPT"
printf '%s\n' 'TARGET_RPM_INVENTORY_REGRESSION_TEST_PASS'

[[ ! -e "$RESULT_DIR" && ! -L "$RESULT_DIR" ]] || \
  fail 2 "livemedia-creator requires a nonexistent result directory: $RESULT_DIR"

LMC_ARGS=(
  --make-iso
  --no-virt
  --iso-only
  --ks "$KS"
  --resultdir "$RESULT_DIR"
  --logfile "$LMC_LOG"
  --project "Redro OS Core"
  --releasever "$RELEASEVER"
  --volid "REDRO_OS_CORE"
  --tmp "$BUILD_DIR"
  --compression xz
  "--compress-arg=-b 1M"
  "--compress-arg=-Xdict-size 1M"
  --compress-arg=-no-recovery
)
printf 'LIVEMEDIA_CREATOR_COMMAND=livemedia-creator'
printf ' %q' "${LMC_ARGS[@]}"
printf '\n'
timeout --signal=TERM --kill-after=300 14400 livemedia-creator "${LMC_ARGS[@]}"

mapfile -t ISOS < <(find "$RESULT_DIR" -maxdepth 1 -type f -iname '*.iso' -printf '%p\n' | LC_ALL=C sort)
if [[ "${#ISOS[@]}" -ne 1 ]]; then
  printf 'ERROR: Expected exactly one top-level ISO in %s; found %s.\n' "$RESULT_DIR" "${#ISOS[@]}" >&2
  printf '%s\n' 'RESULT_DIRECTORY_CONTENTS_BEGIN'
  find "$RESULT_DIR" -maxdepth 4 -type f -printf '%p %s bytes\n' 2>&1 | LC_ALL=C sort || true
  printf '%s\n' 'RESULT_DIRECTORY_CONTENTS_END'
  printf '%s\n' 'LIVEMEDIA_CREATOR_LOG_TAIL_BEGIN'
  tail -n 300 "$LMC_LOG" 2>&1 || true
  printf '%s\n' 'LIVEMEDIA_CREATOR_LOG_TAIL_END'
  printf '%s\n' 'ANACONDA_LOG_FILES_BEGIN'
  find "$RESULTS_ROOT" -maxdepth 4 -type f -name '*.log' -printf '%p %s bytes\n' 2>&1 | LC_ALL=C sort || true
  printf '%s\n' 'ANACONDA_LOG_FILES_END'
  exit 20
fi

ISO="${ISOS[0]}"
INVENTORY_STATUS=0
if "$INVENTORY_CAPTURE" "$ISO" "$RESULTS_ROOT"; then
  INVENTORY_STATUS=0
else
  INVENTORY_STATUS=$?
  printf 'TARGET_RPM_INVENTORY_EXIT_CODE=%s\n' "$INVENTORY_STATUS"
fi
if [[ ! -s "$RESULTS_ROOT/target-package-manifest.txt" || \
      ! -s "$RESULTS_ROOT/target-package-sizes.tsv" || \
      ! -s "$RESULTS_ROOT/target-package-names.txt" ]]; then
  if (( INVENTORY_STATUS == 0 )); then INVENTORY_STATUS=23; fi
  printf 'ERROR: Target RPM inventory files are missing or empty after capture.\n' >&2
fi

PACKAGE_REQUIREMENTS_STATUS=0
if (( INVENTORY_STATUS == 0 )); then
  if "$TARGET_REQUIREMENTS_CHECK" "$RESULTS_ROOT/target-package-names.txt"; then
    PACKAGE_REQUIREMENTS_STATUS=0
  else
    PACKAGE_REQUIREMENTS_STATUS=$?
    printf 'TARGET_PACKAGE_REQUIREMENTS_EXIT_CODE=%s\n' "$PACKAGE_REQUIREMENTS_STATUS"
  fi
fi

if REDRO_MAX_ISO_BYTES="$MAX_BYTES" "$VALIDATOR" "$ISO" "$RESULT_DIR"; then
  VALIDATION_STATUS=0
else
  VALIDATION_STATUS=$?
  printf 'ISO_VALIDATION_EXIT_CODE=%s\n' "$VALIDATION_STATUS"
fi

if (( INVENTORY_STATUS != 0 )); then
  fail 22 "Target RPM inventory could not be captured from the completed ISO (status $INVENTORY_STATUS); ISO validation diagnostics were still generated."
fi
if (( PACKAGE_REQUIREMENTS_STATUS != 0 )); then
  fail 24 "Target RPM inventory is missing one or more protected Core packages; ISO validation diagnostics were still generated."
fi

PACKAGE_BYTES="$(awk -F '\t' 'NF >= 1 { total += $1; count++ } END { printf "%.0f", total }' "$RESULTS_ROOT/target-package-sizes.tsv")"
PACKAGE_TOTAL="$(awk -F '\t' 'NF >= 1 { count++ } END { print count+0 }' "$RESULTS_ROOT/target-package-sizes.tsv")"
printf 'package_count=%s\ninstalled_package_bytes=%s\n' "$PACKAGE_TOTAL" "$PACKAGE_BYTES" \
  > "$RESULTS_ROOT/target-package-size-summary.txt"
if (( VALIDATION_STATUS != 0 )); then
  fail 21 "ISO validation failed; size/hash/structure and package-size diagnostics are retained under $RESULTS_ROOT."
fi

BUILD_COMMIT="unknown"
if [[ -r "$RESULTS_ROOT/build-context.txt" ]]; then
  BUILD_COMMIT="$(awk -F= '$1 == "GITHUB_SHA" { print substr($0, index($0, "=") + 1); exit }' "$RESULTS_ROOT/build-context.txt")"
fi
[[ -n "$BUILD_COMMIT" ]] || BUILD_COMMIT="unknown"
ISO_BYTES="$(stat -c '%s' "$ISO")"
ISO_SHA256="$(sha256sum "$ISO" | awk '{ print $1 }')"
{
  printf 'Redro OS Core build report\n'
  printf 'Build UTC: %s\n' "$(date -u +%FT%TZ)"
  printf 'Build commit: %s\n' "$BUILD_COMMIT"
  printf 'Fedora release: %s\n' "$RELEASEVER"
  printf 'Architecture: %s\n' "$(uname -m)"
  printf 'ISO: %s\n' "$(basename "$ISO")"
  printf 'ISO bytes: %s\n' "$ISO_BYTES"
  printf 'ISO decimal GB: %.6f\n' "$(awk -v bytes="$ISO_BYTES" 'BEGIN { print bytes / 1000000000 }')"
  printf 'ISO SHA-256: %s\n' "$ISO_SHA256"
  printf 'Strict maximum bytes: %s\n' "$MAX_BYTES"
  printf 'Target installed RPM count: %s\n' "$PACKAGE_TOTAL"
  printf 'Target installed RPM size bytes: %s\n' "$PACKAGE_BYTES"
  printf 'ISO filesystem/size/kernel/initramfs/BIOS/UEFI boot validation: PASS\n'
  printf 'Build/UEFI boot/BIOS boot/installer/VM validation: NOT PERFORMED BY THIS SCRIPT\n'
} | tee "$RESULT_DIR/BUILD-REPORT.txt"

find "$RESULT_DIR" -maxdepth 1 -type f -printf '%f %s bytes\n' | LC_ALL=C sort
