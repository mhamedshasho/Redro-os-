#!/usr/bin/env bash
set -Eeuo pipefail

REQUIRED_PACKAGES=(
  pciutils
  xrandr
  plasma-desktop
  plasma-workspace
  sddm
  dolphin
  konsole
  kate
  ark
  spectacle
  falkon
  plasma-discover
  plasma-discover-notifier
  qt6-qtwebview
  qt6-qtpdf
  PackageKit
  PackageKit-Qt6
  dnf5daemon-server
  appstream-data
  kdialog
  plymouth-theme-spinner
  anaconda
  anaconda-gui
  desktop-backgrounds-kde
  f45-backgrounds-base
  f45-backgrounds-kde
  anaconda-core
  kernel-core
  kernel-modules-core
  isomd5sum
  grub2-pc-modules
  grub2-efi-x64
  grub2-efi-x64-cdboot
  shim-x64
  NetworkManager-wifi
  NetworkManager-bluetooth
  wpa_supplicant
  bluez
  pipewire-pulseaudio
  pipewire-alsa
  wireplumber
  alsa-utils
  orca
  speech-dispatcher
  espeak-ng
  firewalld
  policycoreutils
  selinux-policy-targeted
  sudo
  btrfs-progs
  dosfstools
  exfatprogs
  ntfs-3g
  parted
  lvm2
  cryptsetup
  glibc-langpack-en
  glibc-langpack-ar
  google-noto-sans-fonts
  google-noto-sans-vf-fonts
  google-noto-sans-arabic-vf-fonts
  google-noto-naskh-arabic-vf-fonts
  google-noto-emoji-fonts
  linux-firmware
  nvidia-gpu-firmware
  amd-gpu-firmware
  atheros-firmware
  iwlwifi-mvm-firmware
  mt7xxx-firmware
  mesa-dri-drivers
  mesa-vulkan-drivers
)

if [[ "${1:-}" == '--list-required' ]]; then
  printf '%s\n' "${REQUIRED_PACKAGES[@]}"
  exit 0
fi

PACKAGE_NAMES="${1:?Usage: validate-target-package-requirements.sh TARGET_PACKAGE_NAMES}"
[[ -r "$PACKAGE_NAMES" ]] || { printf 'ERROR: target package-name inventory is missing or unreadable: %s\n' "$PACKAGE_NAMES" >&2; exit 2; }
[[ -s "$PACKAGE_NAMES" ]] || { printf 'ERROR: target package-name inventory is empty: %s\n' "$PACKAGE_NAMES" >&2; exit 2; }

missing=()
for package in "${REQUIRED_PACKAGES[@]}"; do
  if ! grep -Fxq -- "$package" "$PACKAGE_NAMES"; then
    missing+=("$package")
  fi
done

if (( ${#missing[@]} > 0 )); then
  printf 'ERROR: target ISO is missing required exact package name(s): %s\n' "${missing[*]}" >&2
  exit 1
fi

printf '%s\n' 'Target package requirements: PASS'
