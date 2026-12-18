#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
KS="${1:-$TEST_DIR/../redro-core.ks}"
[[ -r "$KS" ]] || { echo "Core Kickstart is missing or unreadable: $KS" >&2; exit 2; }

CORE_DIR="$(cd -- "$TEST_DIR/.." && pwd)"
REPO_ROOT="$(cd -- "$CORE_DIR/../.." && pwd)"
ASSET_DIR="$REPO_ROOT/assets/images"

for asset in \
  "logo for start.png" \
  "wallpaper 1.png" \
  "wallpaper 2.png" \
  "wallpaper 3.png"; do
  [[ -s "$ASSET_DIR/$asset" ]] || {
    echo "Missing or empty approved Redro image asset: $ASSET_DIR/$asset" >&2
    exit 1
  }
done

for source_wallpaper in "wallpaper 1.png" "wallpaper 2.png" "wallpaper 3.png"; do
  grep -Fq -- "$source_wallpaper" "$KS" || {
    echo "Kickstart does not install approved Redro wallpaper asset: $source_wallpaper" >&2
    exit 1
  }
done

grep -Fq 'logo for start.png' "$KS" || {
  echo 'Kickstart does not install the approved Redro logo asset.' >&2
  exit 1
}
grep -Fq 'Name=Redro' "$KS" || {
  echo 'Kickstart is missing the Redro icon-theme identity.' >&2
  exit 1
}

if ! grep -Fxq '%packages --excludedocs --inst-langs=en_US:en:ar --exclude-weakdeps' "$KS"; then
  echo 'Core profile must filter translation payloads and exclude weak dependencies.' >&2
  exit 1
fi

if ! grep -Fxq "keyboard --vckeymap=us --xlayouts='us,ara' --switch='grp:alt_shift_toggle'" "$KS"; then
  echo 'Core profile must expose US and Arabic keyboard layouts with a documented switch.' >&2
  exit 1
fi

for forbidden in \
  -qt6-qtwebengine \
  -qt6-qtwebview \
  -kaccounts-providers \
  -signon-ui; do
  if grep -Fxq -- "$forbidden" "$KS"; then
    echo "Core profile excludes package required by the retained Discover/Qt experience: $forbidden" >&2
    exit 1
  fi
done

if grep -Fxq -- '-qt6-qtpdf' "$KS"; then
  echo 'Core profile must retain Qt PDF because Fedora 45 QtWebEngine requires it.' >&2
  exit 1
fi

for required_background_package in \
  kde-settings-plasma \
  system-backgrounds-kde \
  desktop-backgrounds-compat \
  desktop-backgrounds-kde \
  f45-backgrounds-base \
  f45-backgrounds-kde; do
  grep -Fxq -- "$required_background_package" "$KS" || {
    echo "Core profile is missing a required SDDM/Plasma background dependency: $required_background_package" >&2
    exit 1
  }
done
if grep -Fxq -- '-plasma-workspace-wallpapers' "$KS"; then
  echo 'Core profile must not exclude the KDE wallpaper compatibility package while SDDM and Plasma require Fedora 45 background dependencies.' >&2
  exit 1
fi

grep -Fxq 'falkon' "$KS" || { echo 'Core profile must include the Falkon browser.' >&2; exit 1; }
if grep -Fxq -- '-desktop-backgrounds-kde' "$KS"; then
  echo 'Core profile must retain Fedora KDE background dependency required by kde-settings-plasma.' >&2
  exit 1
fi
for required_background_dependency in -f45-backgrounds-base -f45-backgrounds-kde; do
  if grep -Fxq -- "$required_background_dependency" "$KS"; then
    echo "Core profile excludes a required SDDM/Plasma background dependency: $required_background_dependency" >&2
    exit 1
  fi
done
grep -Fxq -- '-firefox' "$KS" || { echo 'Core profile must explicitly omit Firefox to control live-image size.' >&2; exit 1; }
grep -Fxq -- '-firefox-langpacks' "$KS" || { echo 'Core profile must explicitly omit the Firefox locale bundle.' >&2; exit 1; }
if grep -Fxq 'firefox' "$KS"; then
  echo 'Core profile must not explicitly install Firefox in the live image.' >&2
  exit 1
fi

for required in \
  @desktop-accessibility \
  @hardware-support \
  pciutils \
  xrandr \
  linux-firmware \
  orca \
  speech-dispatcher \
  espeak-ng \
  plasma-discover \
  plasma-systemsettings \
  plasma-discover-notifier \
  qt6-qtpdf \
  PackageKit \
  PackageKit-Qt6 \
  dnf5daemon-server \
  appstream-data \
  anaconda \
  anaconda-gui \
  kdialog \
  plymouth-theme-spinner \
  anaconda-tui \
  isomd5sum \
  kernel \
  grub2-pc-modules \
  grub2-efi-x64 \
  grub2-efi-x64-cdboot \
  shim-x64 \
  NetworkManager-wifi \
  pipewire-pulseaudio \
  firewalld \
  selinux-policy-targeted \
  glibc-langpack-en \
  glibc-langpack-ar \
  google-noto-sans-fonts \
  google-noto-sans-vf-fonts \
  google-noto-sans-arabic-vf-fonts \
  google-noto-naskh-arabic-vf-fonts \
  google-noto-emoji-fonts; do
  if ! grep -Fxq -- "$required" "$KS"; then
    echo "Core profile is missing a required package/group: $required" >&2
    exit 1
  fi
done

grep -Fxq 'firewall --enabled' "$KS" || { echo 'Firewall must remain enabled.' >&2; exit 1; }
grep -Fxq 'selinux --enforcing' "$KS" || { echo 'SELinux must remain enforcing.' >&2; exit 1; }
grep -Fxq 'systemctl set-default graphical.target' "$KS" || { echo 'Core must boot into graphical.target by default.' >&2; exit 1; }
grep -Fxq 'systemctl enable sddm.service' "$KS" || { echo 'Core must enable its graphical SDDM display manager.' >&2; exit 1; }

for shell_file in \
  "$TEST_DIR/../desktop/redro-installer.sh" \
  "$TEST_DIR/../desktop/redro-welcome.sh" \
  "$TEST_DIR/../desktop/redro-control-center.sh" \
  "$TEST_DIR/../desktop/redro-update-center.sh" \
  "$TEST_DIR/../desktop/redro-apply-default-wallpaper.sh"; do
  bash -n "$shell_file" || { echo "Invalid Redro desktop shell script: $shell_file" >&2; exit 1; }
done

for desktop_file in \
  "$TEST_DIR/../desktop/redro-installer.sh" \
  "$TEST_DIR/../desktop/redro-welcome.sh" \
  "$TEST_DIR/../desktop/redro-control-center.sh" \
  "$TEST_DIR/../desktop/redro-update-center.sh" \
  "$TEST_DIR/../desktop/redro-apply-default-wallpaper.sh" \
  "$TEST_DIR/../desktop/redro-installer.desktop" \
  "$TEST_DIR/../desktop/redro-welcome.desktop" \
  "$TEST_DIR/../desktop/redro-control-center.desktop" \
  "$TEST_DIR/../desktop/redro-update-center.desktop" \
  "$TEST_DIR/../desktop/redro-welcome-autostart.desktop" \
  "$TEST_DIR/../desktop/redro-wallpaper-autostart.desktop"; do
  [[ -s "$desktop_file" ]] || { echo "Missing Redro desktop integration file: $desktop_file" >&2; exit 1; }
done

grep -Fq 'redro-control-center.sh' "$KS" || { echo 'Kickstart must install the Redro Control Center launcher.' >&2; exit 1; }
grep -Fq 'redro-update-center.sh' "$KS" || { echo 'Kickstart must install the Redro Update Center launcher.' >&2; exit 1; }
grep -Fq 'redro-installer.sh' "$KS" || { echo 'Kickstart must install the Redro installer launcher.' >&2; exit 1; }
grep -Fq 'redro-control-center.desktop' "$KS" || { echo 'Kickstart must expose Redro Control Center in the application menu.' >&2; exit 1; }
grep -Fq 'redro-update-center.desktop' "$KS" || { echo 'Kickstart must expose Redro Update Center in the application menu.' >&2; exit 1; }
grep -Fxq 'Name=Redro Control Center' "$TEST_DIR/../desktop/redro-control-center.desktop" || {
  echo 'Redro Control Center desktop entry has the wrong application name.' >&2
  exit 1
}
grep -Fxq 'Exec=/usr/local/bin/redro-control-center' "$TEST_DIR/../desktop/redro-control-center.desktop" || {
  echo 'Redro Control Center desktop entry does not launch its native wrapper.' >&2
  exit 1
}
grep -Fxq 'Name=Redro Update Center' "$TEST_DIR/../desktop/redro-update-center.desktop" || {
  echo 'Redro Update Center desktop entry has the wrong application name.' >&2
  exit 1
}
grep -Fxq 'Exec=/usr/local/bin/redro-update-center' "$TEST_DIR/../desktop/redro-update-center.desktop" || {
  echo 'Redro Update Center desktop entry does not launch its native wrapper.' >&2
  exit 1
}
grep -Fq 'redro-welcome.sh' "$KS" || { echo 'Kickstart must install the Redro welcome app.' >&2; exit 1; }
grep -Fq 'redro-apply-default-wallpaper.sh' "$KS" || { echo 'Kickstart must install the Redro wallpaper initializer.' >&2; exit 1; }
grep -Fq 'plymouth-set-default-theme -R spinner' "$KS" || { echo 'Kickstart must rebuild the initramfs with the Redro Plymouth watermark.' >&2; exit 1; }
grep -Fq 'wallpaper-1.png' "$KS" || { echo 'The default Redro wallpaper must be installed at its shared path.' >&2; exit 1; }
grep -Fq 'wallpaper-2.png' "$KS" || { echo 'The second Redro wallpaper must be installed.' >&2; exit 1; }
grep -Fq 'wallpaper-3.png' "$KS" || { echo 'All three Redro wallpapers must be installed together.' >&2; exit 1; }
grep -Fq '/usr/share/plymouth/themes/spinner/watermark.png' "$KS" || {
  echo 'The approved Redro logo must replace the Plymouth spinner watermark.' >&2
  exit 1
}
grep -Fq 'PRETTY_NAME="Redro OS Core (based on Fedora Linux 45)"' "$KS" || {
  echo 'The live system must identify itself as Redro OS Core.' >&2
  exit 1
}
grep -Fq 'LOGO=redro-logo' "$KS" || {
  echo 'The operating-system metadata must point to the Redro logo.' >&2
  exit 1
}

printf '%s\n' 'Core package profile regression tests: PASS (Redro branding/assets, Welcome, installer, Control Center, Update Center, English/Arabic layout, Discover, security, accessibility, drivers, firmware and boot support)'
