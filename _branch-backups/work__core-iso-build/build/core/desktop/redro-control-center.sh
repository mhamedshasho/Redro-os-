#!/usr/bin/env bash
set -Eeuo pipefail

if command -v systemsettings >/dev/null 2>&1; then
  exec systemsettings "$@"
fi

if command -v kdialog >/dev/null 2>&1; then
  kdialog --title "Redro Control Center" --icon redro-logo --error \
    "KDE System Settings is not available in this session."
fi
exit 127
