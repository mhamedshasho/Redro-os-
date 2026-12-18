#!/usr/bin/env bash
set -Eeuo pipefail

if command -v plasma-discover >/dev/null 2>&1; then
  exec plasma-discover --mode update "$@"
fi

if command -v kdialog >/dev/null 2>&1; then
  kdialog --title "Redro Update Center" --icon redro-logo --error \
    "Redro Update Center could not start KDE Discover. Check that Discover is installed."
fi
exit 127
