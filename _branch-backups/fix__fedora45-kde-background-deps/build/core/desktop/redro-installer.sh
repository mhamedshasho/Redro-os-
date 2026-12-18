#!/usr/bin/env bash
set -Eeuo pipefail

if [[ -x /usr/bin/liveinst ]]; then
  exec sudo -E /usr/bin/liveinst "$@"
fi

if [[ -x /usr/bin/anaconda ]]; then
  exec sudo -E /usr/bin/anaconda --liveinst "$@"
fi

if command -v kdialog >/dev/null 2>&1; then
  kdialog --title "Redro OS Installer" --icon redro-logo --error \
    "The graphical installer is not available in this live session. Please report this issue with the ISO build number."
fi
exit 127
