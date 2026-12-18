# Installing Redro OS Core

> Redro OS Core is experimental. Do not install it on a computer containing important data until the release has passed its installation and security validation gates.

## Before installation

1. Back up important files to separate storage.
2. Confirm the ISO checksum against the published build report.
3. Confirm the architecture and system requirements for the release.
4. Create bootable USB media using a trusted imaging tool.
5. Boot from the USB and choose the Redro live option.

## Starting the installer

From the live KDE desktop:
- Use the first-login Welcome dialog and choose **Install Redro OS**, or
- Open the application menu and choose **Install Redro OS**.

The launcher starts Fedora's Anaconda live-install path. Review the target disk, partition layout, and installation summary carefully before confirming any storage changes.

## After installation

Complete Anaconda's user and system setup, remove the USB media when prompted, and reboot. Once the installed system starts:
- Open Redro Update Center to check Fedora updates.
- Open Redro Control Center to configure display, network, sound, keyboard, mouse, and appearance.
- Confirm your user account and permissions before storing personal data.

## Known validation limitation

The current source includes the installer launcher and Anaconda packages, but the latest source has not yet passed a fresh ISO build or disposable-disk installation test. Treat the installation path as unverified until the test report for the exact release says otherwise.
