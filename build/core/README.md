# Redro OS Core ISO build

This build profile targets Fedora Linux 45 with KDE Plasma.

## Distribution architecture

Redro OS Core is currently a Fedora-based Linux distribution profile. Fedora supplies the Linux kernel, system services, package management, security framework, and upstream repositories; KDE Plasma supplies the desktop environment. Redro currently contributes the product identity, selected packages, live-session defaults, artwork, and image-build configuration. This project does not yet maintain an independent kernel, package manager, or desktop environment. The immediate engineering goal is a dependable, clearly branded and safely installable Fedora-based system; original Redro system utilities can be developed on top of that foundation.

## Automated build

The GitHub Actions workflow `.github/workflows/build-core-iso.yml` runs on pushes to the Core build branch and the engineering branch, and can also be started manually from the Actions tab.

The workflow uses a privileged Fedora container on a GitHub-hosted Ubuntu runner. The resulting ISO and build report are uploaded as a workflow artifact when the build produces them.

## Local prerequisites

- A Fedora 45 build environment
- Root privileges
- Internet access to Fedora repositories
- At least 35 GB of free disk space recommended

Run:

```bash
sudo bash build/core/build-iso.sh
```

The script writes ISO files and `BUILD-REPORT.txt` to `/results/iso-output`.

## First-build scope

This is an initial live-image engineering profile, not a release-certified installer. It must be boot-tested in both UEFI and BIOS virtual machines where supported, and checked for desktop login, networking, audio, display, storage, package updates, and installer behavior.

The current kickstart integrates the supplied Redro logo and wallpapers into the image. The first wallpaper is configured as the Plasma desktop background; the other supplied artwork is retained in the image for review. The ISO builder now explicitly installs the BIOS GRUB module package and checks for its `i386-pc/moddep.lst` file before starting image creation, because the previous build failed when that file was absent.

## Live-session access and release security

The live image creates a `redro` account, enables automatic SDDM sign-in, removes its password, and grants unrestricted passwordless `sudo`. This is a convenience configuration for an isolated live test session, not a secure permanent-user setup. Anyone with access to the running live session can obtain administrative privileges. Do not use this configuration as the security model for an installed system or a public multi-user release. A first-boot account-creation flow and a separate least-privilege policy are still required.

## ISO size

The script records exact bytes and SHA-256. The 1.70 GB target is measured, not guaranteed. An oversized ISO is retained for engineering review rather than removing essential firmware, drivers, security updates, or desktop functionality.

## Included system components

The current Core profile contains:

- Fedora Linux 45 with KDE Plasma
- SDDM display manager and automatic sign-in to the temporary Redro live desktop
- Firefox, Dolphin, Konsole, Kate, Ark, and Spectacle
- KDE Discover for graphical application and system updates
- Anaconda graphical and text installers
- NetworkManager with Wi-Fi support
- Firewalld, SELinux enforcing policy, and the Fedora kernel
- Redro logo and supplied desktop artwork

This is a focused Core desktop profile. It does not currently promise an office suite, proprietary media codecs, or third-party application stores.

## Live session and installed user

The `redro` account is a convenience account for the live environment. SDDM signs it in automatically; the account has an empty password and unrestricted passwordless `sudo`. This is deliberately convenient for a disposable live session, but it is not secure for a permanent installation or a shared computer. The installed system must be tested to confirm that Anaconda creates the intended permanent user and that neither this account nor its live-session privilege policy is carried into the installed system.

## Updates without intentionally removing personal files

After installation, use **KDE Discover → Updates → Update All** or run `sudo dnf upgrade --refresh` from a terminal. These are normal package-update operations; they do not repartition or format disks and are not intended to delete files in the user's home directory. Review any package-removal prompt before accepting it.

Before major version upgrades, reinstallations, partition changes, or disk repairs, make a separate backup of personal files. Never choose an installer option that erases or reformats a partition containing data you need. A live-session file saved only inside the live environment is temporary and may disappear after shutdown; copy it to an external drive or another persistent location.

The build kickstart contains partitioning instructions for constructing the image. The real installer storage screen must still be checked in a virtual machine before release to confirm that disk selection and formatting are explicit and do not happen automatically.
