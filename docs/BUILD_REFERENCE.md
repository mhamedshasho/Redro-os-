# Reference Build Inventory

This document records facts extracted from the owner's uploaded `redro-desktop-inventory(1).txt`. It is a snapshot of the running Arch build VM and its KDE session, not a complete export of the Archiso profile. Exact package snapshots are archived under `reports/`.

## Build VM and desktop

- Snapshot timestamp recorded by the source report: `2026-12-20T01:53:34+03:00`.
- Base: Arch Linux, x86_64.
- Kernel: `7.3.9-arch1-1`.
- Archiso: `92-1`.
- Pacman: `7.1.0.r9.g54d9411-4`.
- CPU: Intel Core i5-10210U, four online CPUs/threads.
- Desktop: KDE Plasma `6.8.4`, Wayland session (`XDG_CURRENT_DESKTOP=KDE`).
- Installed package snapshot: 727 entries.
- Explicitly installed package snapshot: 34 entries.
- KDE/Plasma package subset: 53 entries.
- The active profile package manifest captured in the report contains 142 package names and is now copied to `build/archiso/core/packages.x86_64`.

Package versions in the reports are evidence of the VM state at capture time. The build manifest intentionally contains package names rather than pinned versions because Core follows Arch's rolling repositories.

## Desktop layout captured

The Plasma configuration shows a bottom panel containing:

- Kickoff launcher, desktop pager, icon-only task manager, separator, system tray, digital clock, and show-desktop widget.
- Pinned task launchers: Firefox, System Settings, preferred file manager, and Konsole.
- System tray items: notifications, brightness, device notifier, input method, dwell clicker, keyboard layout, battery, clipboard, camera indicator, volume, and NetworkManager.
- Icon theme: `Tela-circle-black`.
- GTK themes present: Breeze, Breeze Dark, and Breeze Twilight.
- KDE color schemes present: Breeze Classic, Breeze Dark, and Breeze Light.
- Tela Circle black, black-dark, and black-light icon theme directories are present.

The exact panel configuration is retained as reference information in the uploaded inventory; it should be translated into a clean system-wide default under `/etc/skel` or an equivalent first-login provisioning step. Do not copy the build VM's entire home directory, browser profile, transient state, or machine-specific UUIDs into the ISO.

## Non-portable asset paths

The captured wallpaper path is `/media/sf_linux/wallpaper 1.png`; the Kickoff icon path is `/media/sf_linux/Glossy Crimson R Emblem.png`. Both are VirtualBox shared-folder paths. They will not work on a normal installation.

Install the approved Redro wallpaper and logo assets at stable system paths, such as `/usr/share/backgrounds/redro/` and `/usr/share/icons/`, then reference those paths from the Plasma defaults.

## Profile branding and installer findings

The report shows the following current `profiledef.sh` values:

- `iso_name="archlinux"`
- `iso_label="ARCH_..."`
- `iso_publisher="Arch Linux <https://archlinux.org>"`
- `install_dir="arch"`

These values still carry generic Archiso branding and need to be changed to Redro in the actual profile. The inventory only captured a few lines of `profiledef.sh`; it does not contain the complete file or full boot-mode declaration.

The local repository listing contains `calamares-3.4.2-2-x86_64.pkg.tar.zst` and repository database files. The package archive alone is not a reproducible package source. CI needs its PKGBUILD/source, dependencies, license notices, and a signed package/repository process, or it must be replaced with a trusted maintained source.

## Issues that must be fixed or tested

1. SDDM logged a `sddm-greeter-qt6` crash with exit code 1. Login is not verified; diagnose this before release.
2. The desktop session is Wayland, while the captured SDDM greeter process used Xorg. This can be valid, but both paths need testing.
3. Wallpaper and launcher icon currently point to VirtualBox shared-folder paths and must be migrated to portable system paths.
4. The VM's installed package list and the ISO profile's package manifest are different sets. Do not automatically add all 727 host packages to the ISO.
5. The profile manifest contains Python/PyQt6, while the requested Redro Welcome Center architecture is Qt 6/QML/C++. Resolve this mismatch when the actual application source is reviewed.

## Still missing for a reproducible build

The report records paths under `~/RedroOS-Profile`, but not the contents of the complete profile. The repository still needs the actual `profiledef.sh`, `pacman.conf`, `airootfs/`, boot configuration directories, installer configuration, and any local package build sources before the Archiso build can be reproduced.
