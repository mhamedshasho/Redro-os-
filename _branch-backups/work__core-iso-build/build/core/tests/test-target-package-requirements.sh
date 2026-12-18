#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="${1:-$TEST_DIR/../validate-target-package-requirements.sh}"
[[ -x "$CHECKER" ]] || { printf 'Target-package checker is missing: %s\n' "$CHECKER" >&2; exit 2; }

TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

mapfile -t required_packages < <("$CHECKER" --list-required)
(( ${#required_packages[@]} > 0 )) || { echo 'Required package list is empty.' >&2; exit 2; }
for package in "${required_packages[@]}"; do
  printf '%s\n' "$package"
done > "$TMP/complete-names.txt"
"$CHECKER" "$TMP/complete-names.txt" > "$TMP/complete-result.txt"
grep -Fxq 'Target package requirements: PASS' "$TMP/complete-result.txt"

sed '$d' "$TMP/complete-names.txt" > "$TMP/incomplete-names.txt"
if "$CHECKER" "$TMP/incomplete-names.txt" > "$TMP/incomplete-result.txt" 2>&1; then
  echo 'Target-package checker accepted an incomplete required-package inventory.' >&2
  exit 1
fi
grep -Fq 'ERROR: target ISO is missing required exact package name(s):' "$TMP/incomplete-result.txt"

printf '%s\n' 'linux-firmware-whence' > "$TMP/prefix-collision.txt"
if "$CHECKER" "$TMP/prefix-collision.txt" > "$TMP/prefix-collision-result.txt" 2>&1; then
  echo 'Target-package checker accepted linux-firmware-whence as linux-firmware.' >&2
  exit 1
fi
grep -Fq 'linux-firmware' "$TMP/prefix-collision-result.txt"

if "$CHECKER" "$TMP/missing-names.txt" > "$TMP/missing-result.txt" 2>&1; then
  echo 'Target-package checker accepted a missing inventory file.' >&2
  exit 1
fi
grep -Fq 'ERROR: target package-name inventory is missing or unreadable:' "$TMP/missing-result.txt"

printf '%s\n' 'Target package requirements regression tests: PASS (complete, incomplete, prefix collision and missing inventories)'
