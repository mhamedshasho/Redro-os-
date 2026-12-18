# Redro OS Core ISO build

Redro OS Core is an experimental Fedora Linux 45-based desktop distribution using KDE Plasma. Fedora supplies the kernel, system services, package management, security framework, and upstream repositories. Redro supplies the selected package profile, live-session defaults, product identity, artwork, and image-build configuration.

## Current included components

- Fedora Linux 45 base and kernel
- KDE Plasma desktop and SDDM display manager
- Firefox, Dolphin, Konsole, Kate, Ark, and Spectacle
- KDE Discover for graphical application and system updates
- Anaconda graphical and text installers
- NetworkManager and Wi-Fi support
- Firewalld and SELinux in enforcing mode
- Redro logo, wallpapers, release identity, and live-session welcome text

The image is a Fedora-based Redro distribution profile; it does not contain an independently developed kernel, package manager, or desktop environment.

## Live session and security

The experimental live image creates a `redro` user, enables SDDM automatic sign-in, removes the live user's password, and grants passwordless `sudo` through the `wheel` group. This is intended only for a disposable live session. Anyone with access to the live session can obtain administrative privileges. Do not use this configuration as the security model for an installed system or a shared computer.

The live account is not a permanent account-creation solution. Before a general release, verify that Anaconda creates a separate permanent user and that the live account's empty password, automatic sign-in, and passwordless privilege policy are not copied into the installed system. A first-boot user-creation and least-privilege flow remains future work.

## Automated build

The GitHub Actions workflow `.github/workflows/build-core-iso.yml` runs on pushes to the Core build branch and the engineering branch, and can also be started manually from the Actions tab.

The workflow uses a privileged Fedora container on a GitHub-hosted Ubuntu runner. ISO output, build logs, and reports are uploaded as workflow artifacts when generated.

## Local prerequisites

- Fedora 45 build environment
- Root privileges
- Internet access to Fedora repositories
- At least 35 GB of free disk space recommended

Run:

```bash
sudo bash build/core/build-iso.sh
```

The script writes ISO files and `BUILD-REPORT.txt` to `/results/iso-output`, with diagnostics in `/results/redro-core-build.log`.

## Installation and data safety

The Kickstart partition directives are used by `livemedia-creator` to construct the live image's build target. They are not proof that the user-facing Anaconda installer is safe or destructive. The generated ISO must be tested in a disposable virtual machine before release.

Do not install on a computer containing important files until the installer has been tested. Review the destination disk and partitioning summary carefully; selecting automatic reclaim, erase, reformat, or repartition options can destroy existing data. Back up important files before installation.

## Updates

In the live session or an installed Fedora-based system, KDE Discover provides a graphical update interface. The terminal equivalent is:

```bash
sudo dnf upgrade --refresh
```

Normal package updates are not intended to repartition or format disks, but major upgrades, package removals, and manual storage changes still require care and backups. Review package transaction summaries before confirming.

Live-session files are temporary and normally disappear after shutdown. Save anything important to another drive or a verified persistent storage location.

## Validation status

This is an engineering image profile, not a release-certified installer. Each ISO candidate must be checked for:

- UEFI boot and, if supported, legacy BIOS boot
- KDE login, desktop session, audio, display, and networking
- Application launch and Discover updates
- Anaconda installation into a disposable virtual disk
- First boot, permanent-user creation, reboot, and subsequent updates
- Confirmation that the installer does not unexpectedly alter any disk other than the selected virtual target

No installation safety, persistent-user, or hardware-compatibility claim should be made until those tests pass.

## ISO size

The build records exact byte size and SHA-256. The 1.70 GB target is measured, not guaranteed. An oversized ISO is retained for engineering review rather than removing essential firmware, drivers, security updates, or desktop functionality.