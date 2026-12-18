#!/usr/bin/env bash
set -Eeuo pipefail

wallpaper="/usr/share/backgrounds/redro/wallpaper-1.png"
state_dir="${XDG_CONFIG_HOME:-$HOME/.config}/redro"
state_file="$state_dir/default-wallpaper-applied"

[[ -e "$state_file" ]] && exit 0
[[ -r "$wallpaper" ]] || exit 0
command -v plasma-apply-wallpaperimage >/dev/null 2>&1 || exit 0

mkdir -p "$state_dir"
for attempt in {1..20}; do
  if pgrep -x plasmashell >/dev/null 2>&1; then
    if plasma-apply-wallpaperimage "$wallpaper"; then
      touch "$state_file"
      exit 0
    fi
  fi
  sleep 1
done

logger -t redro-wallpaper "Could not apply the default Redro wallpaper in this session."
exit 1
