# Redro OS Core Testing

## Source-level checks

Before the consolidated ISO build:
- Run `bash -n` on all shell launchers and build scripts.
- Run the package-profile regression test.
- Run target-package requirement tests.
- Run ISO validator and RPM inventory fixture tests.
- Run Python unit tests for the QEMU smoke-test helpers.
- Validate Kickstart syntax with Fedora 45 `ksvalidator`.
- Validate workflow YAML and desktop-entry files.
- Review asset presence, package licenses, and the source-to-installed paths.

The build wrapper runs the relevant package-profile, ISO-validator, and inventory regression suites before invoking Lorax.

## ISO structural checks

The build must verify:
- Exact file size below 1,700,000,000 bytes for Core.
- SHA-256 checksum.
- ISO filesystem and boot catalog.
- Kernel and initramfs.
- Required BIOS and UEFI boot files and catalog entries.
- Target RPM inventory and all required package names.

## Virtual-machine checks

Use a disposable VM with no valuable disks. The QEMU smoke test has no guest hard disk and no network interface. It must use the exact successful build run ID, source commit, artifact name, byte size, and SHA-256.

Test both supported firmware modes:
- Legacy BIOS
- UEFI with disposable OVMF variables

Capture actual screenshots and logs. Verify:
- Redro boot splash and system identity.
- KDE session and Redro default wallpaper.
- Three wallpapers in the wallpaper selector.
- Redro launcher icon and application menu.
- Welcome dialog.
- Installer launch and Anaconda storage-selection flow.
- Control Center and Update Center launch.
- Network, audio, display, keyboard, mouse, and browser basics.

## Installation and security checks

Install only to a newly created disposable VM disk. Verify a separate permanent user is created and that the live user's empty password, autologin, and passwordless sudo do not persist into the installed system. Verify SELinux enforcing, firewall state, package updates, reboot, and recovery.

## Reporting

Mark every check as passed, failed, skipped, blocked, or not run. VM-only tests do not establish physical hardware compatibility. No release is approved while required desktop, installer, security, or installation checks remain open.
