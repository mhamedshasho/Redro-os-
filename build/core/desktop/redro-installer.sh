#!/usr/bin/env bash
set -Eeuo pipefail

# Calamares is the planned Arch-based installation engine.
# It must be installed and configured in the live image before this launcher
# is included in a release. Calamares handles its own privilege escalation.

if command -v calamares >/dev/null 2>&1; then
  exec calamares "$@"
fi

message="The REDRO installer is not available in this live session. This image may be a development build without the installer package."

if command -v kdialog >/dev/null 2>&1; then
  kdialog --title "REDRO OS Setup" --error "$message"
elif command -v notify-send >/dev/null 2>&1; then
  notify-send --urgency=critical "REDRO OS Setup" "$message"
else
  printf '%s\n' "$message" >&2
fi

exit 127
