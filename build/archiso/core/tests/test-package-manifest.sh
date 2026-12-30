#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
manifest="$root/packages.x86_64"
[[ -s "$manifest" ]]

if grep -qE '^[[:space:]]*$|^[[:space:]]*#' "$manifest"; then
    echo 'Package manifest must contain only package names, one per line.' >&2
    exit 1
fi

if grep -Eqv '^[a-z0-9][a-z0-9@._+-]*
duplicates=$(sort "$manifest" | uniq -d)
if [[ -n "$duplicates" ]]; then
    printf 'Duplicate package names found:\n%s\n' "$duplicates" >&2
    exit 1
fi

count=$(wc -l < "$manifest")
[[ "$count" -eq 142 ]] || {
    printf 'Expected 142 captured manifest entries, found %s\n' "$count" >&2
    exit 1
}

for package in base linux linux-firmware grub syslinux plasma-desktop plasma-workspace sddm networkmanager calamares; do
    grep -Fxq "$package" "$manifest" || {
        printf 'Required captured package is missing: %s\n' "$package" >&2
        exit 1
    }
done

echo "Captured Archiso package manifest checks passed ($count packages)."
 "$manifest"; then
    echo 'Package manifest contains an invalid Arch package-name token.' >&2
    exit 1
fi

duplicates=$(sort "$manifest" | uniq -d)
if [[ -n "$duplicates" ]]; then
    printf 'Duplicate package names found:\n%s\n' "$duplicates" >&2
    exit 1
fi

count=$(wc -l < "$manifest")
[[ "$count" -eq 142 ]] || {
    printf 'Expected 142 captured manifest entries, found %s\n' "$count" >&2
    exit 1
}

for package in base linux linux-firmware grub syslinux plasma-desktop plasma-workspace sddm networkmanager calamares; do
    grep -Fxq "$package" "$manifest" || {
        printf 'Required captured package is missing: %s\n' "$package" >&2
        exit 1
    }
done

echo "Captured Archiso package manifest checks passed ($count packages)."
