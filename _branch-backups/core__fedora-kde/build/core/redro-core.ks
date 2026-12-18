lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
timezone Etc/UTC --utc
network --bootproto=dhcp --device=link --activate
url --url=https://download.fedoraproject.org/pub/fedora/linux/releases/45/Everything/x86_64/os/
repo --name=fedora-updates --mirrorlist=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f45&arch=x86_64
rootpw --lock
firewall --enabled
selinux --enforcing
services --enabled=NetworkManager,sddm
zerombr
clearpart --all --initlabel
part /boot/efi --size=600 --fstype=efi
part /boot --size=1024 --fstype=ext4
part / --size=16384 --fstype=ext4 --grow
bootloader --timeout=5

%packages
@kde-desktop-environment
anaconda
anaconda-tui
sddm
policycoreutils
firefox
xdg-utils
curl
dolphin
konsole
kate
ark
spectacle
plasma-discover
NetworkManager-wifi
firewalld
dracut-live
kernel
sudo
nano
git
vim-minimal
dnf-automatic
-@kde-apps
%end

%post
set -eux
systemctl enable NetworkManager
systemctl enable sddm
useradd --create-home --groups wheel redro
passwd --delete redro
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
install -d -m 0755 /etc/skel/Pictures/Redro
install -d -m 0755 /usr/share/backgrounds/redro
install -d -m 0755 /usr/share/redro/showcase
cat > /etc/redro-release <<'EOF'
Redro OS Core
Version: 2026.1
Based on Fedora Linux 45
Desktop: KDE Plasma
Build channel: Experimental
EOF
printf '2026.1\n' > /etc/redro-version
install -d -m 0755 /etc/dnf
cat > /etc/dnf/automatic.conf <<'EOF'
[commands]
upgrade_type = security
random_sleep = 360
network_online_timeout = 60
download_updates = yes
apply_updates = yes

[emitters]
emit_via = motd

[base]
debuglevel = 1
EOF
systemctl enable dnf-automatic-install.timer
%end

%post --nochroot
set -eux
install -D -m 0755 "/workspace/build/core/redro-teldrive" "$INSTALL_ROOT/usr/local/bin/redro-teldrive"
install -D -m 0644 "/workspace/build/core/redro-teldrive.desktop" "$INSTALL_ROOT/usr/share/applications/redro-teldrive.desktop"
install -D -m 0644 "/workspace/assets/images/logo for start.png" "$INSTALL_ROOT/usr/share/pixmaps/redro-logo.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 1.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-1.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 2.png" "$INSTALL_ROOT/usr/share/backgrounds/redro/wallpaper-2.png"
install -D -m 0644 "/workspace/assets/images/wallpaper 3.png" "$INSTALL_ROOT/usr/share/redro/showcase/desktop-concept.png"
install -d -m 0755 "$INSTALL_ROOT/home/redro/.config"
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
REDRO_UID="$(chroot "$INSTALL_ROOT" id -u redro)"
REDRO_GID="$(chroot "$INSTALL_ROOT" id -g redro)"
chown -R "$REDRO_UID:$REDRO_GID" "$INSTALL_ROOT/home/redro"
%end
