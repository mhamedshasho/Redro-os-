# Installing REDRO OS Core

> REDRO OS Core is experimental. Do not install it on a computer containing important data until the exact release has passed its installation and security validation gates.

## Before installation

1. Back up important files to separate storage.
2. Verify the ISO SHA-256 checksum against the build report.
3. Confirm the release architecture and hardware requirements.
4. Create bootable USB media using a trusted imaging tool.
5. Boot from the USB and choose the REDRO live environment.

## Live desktop

REDRO is intended to boot into its KDE Plasma live desktop first. You can explore the desktop before starting installation.

When the installer integration is present, launch **Install REDRO OS** from the desktop shortcut or application menu. The launcher starts Calamares, the planned installation engine for the Arch-based Core edition.

## Installation safety

- Confirm the exact target disk and partition plan.
- Read every data-loss warning.
- Do not proceed until the final summary matches your intended installation.
- The production installer must not modify storage before explicit confirmation.
- For development testing, use only a disposable virtual machine with a newly created virtual disk.

## After installation

When the installer reports completion, follow its restart instructions. Remove the USB when prompted and boot into the installed system.

Verify that the installed system:
- Starts the expected REDRO KDE Plasma desktop.
- Uses the created user account.
- Does not inherit live-session autologin or passwordless administrative access.
- Can connect to the network and update through the configured Arch repositories.

## Validation status

The Windows-inspired REDRO Setup interface currently exists as a browser-based UX prototype. It is not connected to Calamares and does not partition disks or install an operating system.

The actual Calamares package, configuration, live-session integration, and disposable-disk installation test remain release blockers. Do not describe an ISO as installable until those tests pass.
