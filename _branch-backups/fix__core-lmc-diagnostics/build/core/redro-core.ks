lang en_US.UTF-8
keyboard --vckeymap=us --xlayouts='us'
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

%packages
grub2-pc-modules
grub2-efi-x64
grub2-efi-x64-cdboot
shim-x64
@kde-desktop-environment
sddm
anaconda
anaconda-tui
firefox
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
policycoreutils
selinux-policy
selinux-policy-targeted
sudo
nano
git
vim-minimal
-@kde-apps
%end

%post
set -eux
systemctl enable NetworkManager
install -d -m 0755 /etc/systemd/system/graphical.target.wants
ln -sfn /usr/lib/systemd/system/sddm.service /etc/systemd/system/graphical.target.wants/sddm.service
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
cat > /etc/redro-release <<'EOF'
Redro OS Core
Based on Fedora Linux 45
Desktop: KDE Plasma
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
chown -R 1000:1000 "$INSTALL_ROOT/home/redro"
%end
