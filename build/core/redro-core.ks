lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us,ara' --switch='grp:alt_shift_toggle'
timezone Etc/UTC --utc
network --bootproto=dhcp --device=link --activate
url --url=https://dl.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/
repo --name=fedora-updates --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f45&arch=x86_64
rootpw --lock
firewall --enabled
selinux --enforcing
services --enabled=NetworkManager
zerombr
clearpart --all --initlabel
part /boot/efi --size=600 --fstype=efi
part /boot --size=1024 --fstype=ext4
part / --size=16384 --fstype=ext4 --grow
bootloader --timeout=5

%packages --excludedocs --inst-langs=en_US:en:ar --exclude-weakdeps
@core
@base-graphical
@desktop-accessibility
@hardware-support
linux-firmware
orca
speech-dispatcher
espeak-ng
plasma-desktop
plasma-workspace
kde-settings-plasma
system-backgrounds-kde
desktop-backgrounds-compat
desktop-backgrounds-kde
f45-backgrounds-base
f45-backgrounds-kde
plasma-workspace-x11
kwin
plasma-systemsettings
plasma-nm
plasma-pa
powerdevil
kscreen
kinfocenter
kde-gtk-config
plasma-breeze
breeze-icon-theme
breeze-gtk
xdg-desktop-portal-kde
sddm
dolphin
konsole
kate
kdialog
ark
spectacle
falkon
plasma-discover
plasma-discover-notifier
qt6-qtpdf
PackageKit
PackageKit-Qt6
dnf5daemon-server
appstream-data
NetworkManager-wifi
NetworkManager-bluetooth
wpa_supplicant
bluez
pipewire-pulseaudio
pipewire-alsa
wireplumber
alsa-utils
udisks2
anaconda
anaconda-gui
anaconda-tui
dracut-live
isomd5sum
plymouth-theme-spinner
kernel
grub2-pc-modules
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
btrfs-progs
dosfstools
exfatprogs
ntfs-3g
parted
lvm2
cryptsetup
firewalld
policycoreutils
selinux-policy-targeted
sudo
nano
vim-minimal
pciutils
xrandr
glibc-langpack-en
glibc-langpack-ar
default-fonts-core-sans
default-fonts-core-mono
google-noto-sans-fonts
google-noto-sans-vf-fonts
google-noto-sans-arabic-vf-fonts
google-noto-naskh-arabic-vf-fonts
google-noto-emoji-fonts
-glibc-all-langpacks
-firefox
-firefox-langpacks
%end

%post
set -eux
systemctl enable NetworkManager
systemctl set-default graphical.target
systemctl enable sddm.service
useradd --create-home --groups wheel redro
passwd -d redro
install -d -m 0755 /etc/sddm.conf.d
cat > /etc/sddm.conf.d/redro-autologin.conf <<'EOF'
[Autologin]
User=redro
Session=plasma
Relogin=false
EOF
cat > /etc/sudoers.d/90-redro-live <<'EOF'
redro ALL=(ALL) NOPASSWD: ALL
EOF
chmod 0440 /etc/sudoers.d/90-redro-live
visudo -cf /etc/sudoers.d/90-redro-live
test "$(id -u redro)" -ge 1000
test -s /etc/sddm.conf.d/redro-autologin.conf
install -d -m 0755 /etc/skel/Pictures/Redro
install -d -m 0755 /usr/share/backgrounds/redro
install -d -m 0755 /usr/share/redro/showcase
install -d -m 0755 /usr/share/color-schemes
cat > /usr/share/color-schemes/Redro.colors <<'EOF'
[General]
Name=Redro
ColorScheme=Redro
shadeSortColumn=true

[Colors:Window]
BackgroundNormal=24,24,27
BackgroundAlternate=32,32,36
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:View]
BackgroundNormal=19,19,22
BackgroundAlternate=29,29,33
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Button]
BackgroundNormal=39,39,44
BackgroundAlternate=48,48,54
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Selection]
BackgroundNormal=190,20,45
BackgroundAlternate=150,15,35
ForegroundNormal=255,255,255
ForegroundInactive=235,220,223
ForegroundActive=255,255,255
ForegroundLink=255,255,255
ForegroundVisited=245,220,225
DecorationFocus=235,55,75
DecorationHover=255,90,105

[Colors:Tooltip]
BackgroundNormal=35,25,28
BackgroundAlternate=45,30,34
ForegroundNormal=255,245,247
ForegroundInactive=190,170,175
ForegroundActive=255,255,255
ForegroundLink=255,100,120
ForegroundVisited=220,120,140
DecorationFocus=205,25,50
DecorationHover=235,55,75

[Colors:Complementary]
BackgroundNormal=20,20,23
BackgroundAlternate=30,30,34
ForegroundNormal=245,245,247
ForegroundInactive=160,160,166
ForegroundActive=255,255,255
ForegroundLink=235,55,75
ForegroundVisited=190,90,115
DecorationFocus=205,25,50
DecorationHover=235,55,75
EOF
cat > /etc/skel/.config-kde-redro-defaults <<'EOF'
[General]
ColorScheme=Redro
AccentColor=190,20,45

[Icons]
Theme=Redro

[KDE]
widgetStyle=Breeze
EOF
install -d -m 0755 /etc/skel/.config
install -m 0644 /etc/skel/.config-kde-redro-defaults /etc/skel/.config/kdeglobals
rm -f /etc/skel/.config-kde-redro-defaults
install -d -m 0755 /home/redro/.config
install -m 0644 /etc/skel/.config/kdeglobals /home/redro/.config/kdeglobals
install -d -m 0755 /usr/local/share/redro
cat > /usr/local/share/redro/terminal-logo.sh <<'EOF'
#!/usr/bin/env bash
[[ $- == *i* ]] || return 0

redro_logo=$(cat <<'LOGO'
  ██████╗ ███████╗██████╗ ██████╗  ██████╗
  ██╔══██╗██╔════╝██╔══██╗██╔══██╗██╔═══██╗
  ██████╔╝█████╗  ██║  ██║██████╔╝██║   ██║
  ██╔══██╗██╔══╝  ██║  ██║██╔══██╗██║   ██║
  ██║  ██║███████╗██████╔╝██║  ██║╚██████╔╝
  ╚═╝  ╚═╝╚══════╝╚═════╝ ╚═╝  ╚═╝ ╚═════╝
LOGO
)

redro_os="Redro OS Core"
redro_kernel=$(uname -r)
redro_host=$(hostname)
redro_shell=${SHELL##*/}
redro_de=${XDG_CURRENT_DESKTOP:-KDE Plasma}
redro_wm=${XDG_SESSION_TYPE:-unknown}
redro_uptime=$(uptime -p 2>/dev/null | sed 's/^up //')
redro_cpu=$(awk -F: '/model name/ {sub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo)
redro_gpu=$(lspci 2>/dev/null | awk -F': ' '/VGA compatible controller|3D controller|Display controller/ {print $2; exit}')
redro_memory=$(free -h 2>/dev/null | awk '/^Mem:/ {print $3 " / " $2}')
redro_resolution=$( (xrandr 2>/dev/null | awk '/\*/ {print $1; exit}') || true )
redro_packages=$(rpm -qa 2>/dev/null | wc -l | tr -d ' ')
redro_user=${USER:-user}

redro_info=(
  "\033[1;37m${redro_user}@${redro_host}\033[0m"
  "\033[31m──────────────────────────────\033[0m"
  "OS       ${redro_os}"
  "Distro   Fedora Linux 45"
  "Kernel   ${redro_kernel}"
  "Uptime   ${redro_uptime:-unknown}"
  "Packages ${redro_packages}"
  "Shell    ${redro_shell}"
  "DE       ${redro_de}"
  "Session  ${redro_wm}"
  "CPU      ${redro_cpu:-unknown}"
  "GPU      ${redro_gpu:-unknown}"
  "Memory   ${redro_memory:-unknown}"
  "Display  ${redro_resolution:-unknown}"
)

mapfile -t redro_logo_lines <<< "$redro_logo"
redro_count=${#redro_logo_lines[@]}
(( ${#redro_info[@]} > redro_count )) && redro_count=${#redro_info[@]}

printf '\n'
for ((i=0; i<redro_count; i++)); do
  logo_line=${redro_logo_lines[i]:-}
  info_line=${redro_info[i]:-}
  if (( i < 6 )); then
    printf '\033[31m%-44s\033[0m' "$logo_line"
  else
    printf '%-44s' "$logo_line"
  fi
  printf '  %b\n' "$info_line"
done
printf '\n'
EOF
chmod 0755 /usr/local/share/redro/terminal-logo.sh
for user_rc in /etc/skel/.bashrc /home/redro/.bashrc; do
  touch "$user_rc"
  if ! grep -q 'terminal-logo.sh' "$user_rc"; then
    cat >> "$user_rc" <<'EOF'

if [[ $- == *i* ]] && [[ -r /usr/local/share/redro/terminal-logo.sh ]]; then
  source /usr/local/share/redro/terminal-logo.sh
fi
EOF
  fi
done
cat > /etc/redro-release <<'EOF'
Redro OS Core
Based on Fedora Linux 45
Desktop: KDE Plasma
Appearance: Redro Dark with red accents
Build channel: Experimental
Product URL: https://github.com/mhamedshasho/Redro-os-
EOF
cat > /etc/issue <<'EOF'
Redro OS Core - Experimental
Based on Fedora Linux 45 with KDE Plasma

EOF
cat > /etc/motd <<'EOF'
Welcome to Redro OS Core.
This is an experimental Fedora-based live system.
Back up important files before installing or changing partitions.
EOF
%end

%post --nochroot
set -eux
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/pixmaps/redro-logo.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/hicolor/256x256/apps/redro-logo.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/hicolor/256x256/apps/start-here-kde.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/hicolor/256x256/apps/start-here.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/Redro/48/apps/start-here-kde.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/Redro/48/apps/start-here.png"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/icons/Redro/256/apps/redro-logo.png"
cat > "$INSTALL_ROOT/usr/share/icons/Redro/index.theme" <<'EOF'
[Icon Theme]
Name=Redro
Comment=Redro OS icon overrides with Breeze Dark fallback
Inherits=breeze-dark,hicolor
Directories=48/apps,256/apps

[48/apps]
Size=48
Context=Applications
Type=Fixed

[256/apps]
Size=256
Context=Applications
Type=Fixed
EOF
install -D -m 0644 "/workspace/assets/images/wallpaper 1.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-1.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 2.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-2.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 3.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-3.png"
cat > "$INSTALL_ROOT/usr/share/backgrounds/redro/.directory" <<'EOF'
[Desktop Entry]
Name=Redro Wallpapers
Icon=redro-logo
EOF

install -D -m 0755 "/workspace/build/core/desktop/redro-installer.sh" "$INSTALL_ROOT/usr/local/bin/redro-installer"
install -D -m 0755 "/workspace/build/core/desktop/redro-welcome.sh" "$INSTALL_ROOT/usr/local/bin/redro-welcome"
install -D -m 0755 "/workspace/build/core/desktop/redro-control-center.sh" "$INSTALL_ROOT/usr/local/bin/redro-control-center"
install -D -m 0755 "/workspace/build/core/desktop/redro-update-center.sh" "$INSTALL_ROOT/usr/local/bin/redro-update-center"
install -D -m 0755 "/workspace/build/core/desktop/redro-apply-default-wallpaper.sh" "$INSTALL_ROOT/usr/local/bin/redro-apply-default-wallpaper"
install -D -m 0644 "/workspace/build/core/desktop/redro-installer.desktop" "$INSTALL_ROOT/usr/share/applications/redro-installer.desktop"
install -D -m 0644 "/workspace/build/core/desktop/redro-welcome.desktop" "$INSTALL_ROOT/usr/share/applications/redro-welcome.desktop"
install -D -m 0644 "/workspace/build/core/desktop/redro-control-center.desktop" "$INSTALL_ROOT/usr/share/applications/redro-control-center.desktop"
install -D -m 0644 "/workspace/build/core/desktop/redro-update-center.desktop" "$INSTALL_ROOT/usr/share/applications/redro-update-center.desktop"
install -D -m 0644 "/workspace/build/core/desktop/redro-welcome-autostart.desktop" "$INSTALL_ROOT/etc/xdg/autostart/redro-welcome.desktop"
install -D -m 0644 "/workspace/build/core/desktop/redro-wallpaper-autostart.desktop" "$INSTALL_ROOT/etc/xdg/autostart/redro-wallpaper.desktop"

install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/plymouth/themes/spinner/watermark.png"
cat > "$INSTALL_ROOT/etc/plymouth/plymouthd.conf" <<'EOF'
[Daemon]
Theme=spinner
ShowDelay=0
EOF
if [[ -x "$INSTALL_ROOT/usr/sbin/plymouth-set-default-theme" ]]; then
  chroot "$INSTALL_ROOT" /usr/sbin/plymouth-set-default-theme -R spinner
elif [[ -x "$INSTALL_ROOT/usr/bin/plymouth-set-default-theme" ]]; then
  chroot "$INSTALL_ROOT" /usr/bin/plymouth-set-default-theme -R spinner
else
  echo "ERROR: plymouth-set-default-theme is unavailable; Redro splash cannot be embedded." >&2
  exit 1
fi

if [[ -f "$INSTALL_ROOT/usr/lib/os-release" ]]; then
  sed -i \
    -e 's/^NAME=.*/NAME="Redro OS"/' \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Redro OS Core (based on Fedora Linux 45)"/' \
    "$INSTALL_ROOT/usr/lib/os-release"
  if grep -q '^LOGO=' "$INSTALL_ROOT/usr/lib/os-release"; then
    sed -i 's/^LOGO=.*/LOGO=redro-logo/' "$INSTALL_ROOT/usr/lib/os-release"
  else
    printf '\nLOGO=redro-logo\n' >> "$INSTALL_ROOT/usr/lib/os-release"
  fi
fi

install -d -m 0755 "$INSTALL_ROOT/home/redro/.config" "$INSTALL_ROOT/etc/skel/.config"
cat > "$INSTALL_ROOT/home/redro/.config/plasma-org.kde.plasma.desktop-appletsrc" <<'EOF'
[Containments][1]
activityId=
formfactor=0
immutability=1
lastScreen=0
location=0
plugin=org.kde.plasma.folder
wallpaperplugin=org.kde.image

[Containments][1][Wallpaper][org.kde.image][General]
Image=file:///usr/share/backgrounds/redro/wallpaper-1.png
EOF
install -m 0644 "$INSTALL_ROOT/home/redro/.config/plasma-org.kde.plasma.desktop-appletsrc" "$INSTALL_ROOT/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc"
install -m 0644 "$INSTALL_ROOT/home/redro/.config/kdeglobals" "$INSTALL_ROOT/etc/skel/.config/kdeglobals"
install -d -m 0755 "$INSTALL_ROOT/home/redro/Desktop"
install -m 0644 "$INSTALL_ROOT/usr/share/applications/redro-installer.desktop" "$INSTALL_ROOT/home/redro/Desktop/Install Redro OS.desktop"
chmod 0755 "$INSTALL_ROOT/home/redro/Desktop/Install Redro OS.desktop"
chown -R 1000:1000 "$INSTALL_ROOT/home/redro"
%end
