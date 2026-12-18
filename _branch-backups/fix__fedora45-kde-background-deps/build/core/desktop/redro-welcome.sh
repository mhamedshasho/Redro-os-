#!/usr/bin/env bash
set -Eeuo pipefail

state_dir="${XDG_CONFIG_HOME:-$HOME/.config}/redro"
state_file="$state_dir/welcome-shown"
[[ -e "$state_file" ]] && exit 0
command -v kdialog >/dev/null 2>&1 || exit 0

mkdir -p "$state_dir"
message=$'Welcome to Redro OS Core.\n\nA familiar KDE desktop with Redro\'s own identity, tools, and settings.\n\nYou can explore the live system first, or install Redro OS to your computer.\n\nImportant: back up your files and review the target disk carefully before installation.'

if kdialog --title "Welcome to Redro OS Core" --icon redro-logo \
  --yes-label "Install Redro OS" --no-label "Explore Desktop" --yesno "$message"; then
  /usr/local/bin/redro-installer || {
    kdialog --title "Redro OS Installer" --icon redro-logo --error \
      "The installer could not be started. You can still use the live desktop and try again from the Install Redro OS shortcut."
  }
fi

touch "$state_file"
