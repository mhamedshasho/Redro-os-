#!/usr/bin/env bash
set -euo pipefail

release_file=${REDRO_RELEASE_FILE:-/etc/redro-release}
redro_version=unknown
redro_channel=unknown

if [[ -r "$release_file" ]]; then
    redro_version=$(awk -F= '$1 == "REDRO_VERSION" { gsub(/"/, "", $2); print $2; exit }' "$release_file")
    redro_channel=$(awk -F= '$1 == "REDRO_CHANNEL" { gsub(/"/, "", $2); print $2; exit }' "$release_file")
    redro_version=${redro_version:-unknown}
    redro_channel=${redro_channel:-unknown}
fi

for command_name in konsole pacman sudo; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        printf 'Redro Update Center: required command not found: %s\n' "$command_name" >&2
        exit 127
    fi
done

update_command='printf "\\nREDRO OS UPDATE CENTER\\n"; printf "Installed Redro release: %s (%s)\\n" "$1" "$2"; printf "\\nStarting a full system upgrade from the configured Arch repositories.\\n"; sudo pacman -Syu; status=$?; if [ "$status" -eq 0 ]; then printf "\\nUpdate transaction completed successfully.\\n"; else printf "\\nUpdate transaction failed with exit code %s.\\n" "$status"; fi; read -r -p "Press Enter to close this window..."; exit "$status"'

exec konsole --hold -e bash -lc "$update_command" redro-update "$redro_version" "$redro_channel"
