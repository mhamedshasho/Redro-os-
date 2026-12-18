#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/../../.." && pwd)"
CORE_BUILD="$ROOT/build/core/build-iso.sh"
CORE_VALIDATOR="$ROOT/build/core/validate-iso.sh"
CORE_TEST="$ROOT/build/core/tests/test-validate-iso.sh"
CORE_TESTING_DOC="$ROOT/docs/TESTING.md"
BUDGET_DOC="$ROOT/docs/ISO_SIZE_BUDGET.md"
README="$ROOT/README.md"
CORE_LIMIT=1700000000
LIGHT_LIMIT=1500000000

for file in "$CORE_BUILD" "$CORE_VALIDATOR" "$CORE_TEST" "$CORE_TESTING_DOC" "$BUDGET_DOC" "$README"; do
  [[ -s "$file" ]] || { echo "Missing ISO size policy file: $file" >&2; exit 1; }
done

grep -Fq 'MAX_BYTES="${REDRO_MAX_ISO_BYTES:-1700000000}"' "$CORE_BUILD" || {
  echo "Fedora Core build default must be $CORE_LIMIT bytes." >&2; exit 1;
}
grep -Fq 'MAX_BYTES="${REDRO_MAX_ISO_BYTES:-1700000000}"' "$CORE_VALIDATOR" || {
  echo "Fedora Core validator default must be $CORE_LIMIT bytes." >&2; exit 1;
}
grep -Fq 'REDRO_MAX_ISO_BYTES=1700000000' "$CORE_TEST" || {
  echo "ISO validator regression fixtures must use the current Core limit." >&2; exit 1;
}
grep -Fq "strictly below **1,700,000,000 bytes**" "$BUDGET_DOC" || {
  echo "ISO budget must state the strict Core limit." >&2; exit 1;
}
grep -Fq "strictly below **1,500,000,000 bytes**" "$BUDGET_DOC" || {
  echo "ISO budget must state the strict Core Light limit." >&2; exit 1;
}
grep -Fq 'below 1,700,000,000 bytes' "$CORE_TESTING_DOC" || {
  echo "Testing guide must state the strict Core limit." >&2; exit 1;
}
grep -Fq '1,946,347,520 bytes' "$README" || {
  echo "README must accurately disclose the size of the latest published candidate." >&2; exit 1;
}
grep -Fq 'exceeds the current Core acceptance target' "$README" || {
  echo "README must not describe the oversized candidate as compliant." >&2; exit 1;
}

printf '%s\n' 'ISO size policy regression tests: PASS (Core <1.70 GB, Core Light <1.50 GB, build/validator/docs/release status aligned)'
