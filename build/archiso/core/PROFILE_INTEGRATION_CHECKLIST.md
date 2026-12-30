# REDRO Core — Archiso Profile Integration Checklist

**Status:** preparation only. This document does not claim that the Archiso profile is complete or that Calamares is integrated.

## 1. Required source snapshot

The repository currently contains a partial profile at `build/archiso/core/`. Before building, synchronize the exact working profile from the Arch build VM and preserve its file modes and symlinks.

Required source items:

- [ ] Complete `profiledef.sh` from the working profile.
- [ ] Complete `pacman.conf`, including repository order and signature policy.
- [ ] Complete `airootfs/` tree, including all hooks, services, users, desktop defaults, and configuration.
- [ ] Every boot directory actually used by the profile (for example `efiboot/`, `grub/`, and/or `syslinux/`); do not create unused placeholders.
- [ ] Any profile-local scripts, packages, overlays, and build hooks referenced by the above files.
- [ ] A reproducible source for every non-official package. A cached package archive or repository database alone is not a reproducible source.
- [ ] A sanitized file inventory containing relative path, file type, mode, and symlink target.

Exclude `work/`, `out/`, package caches, credentials, private keys, tokens, browser profiles, personal files, and machine-specific transient state. Do not remove files merely because their purpose is unclear; record them for review.

## 2. Package manifest review

The current `packages.x86_64` is a captured 142-name manifest, not a validated minimal package set.

- [ ] Verify every package name against the configured Arch repositories.
- [ ] Confirm the desktop stack boots to the expected KDE session and SDDM configuration.
- [ ] Decide whether `archinstall` remains as a separate supported path or is removed in favor of the intended Calamares flow. Do not silently expose two competing installers.
- [ ] Verify Calamares and all required modules/dependencies can be installed reproducibly from trusted repositories or a reviewed build recipe.
- [ ] Review package size and installed footprint against the Core ISO target.
- [ ] Keep Core Light's XFCE package/profile separate.

## 3. Calamares integration — only after profile paths are verified

Do not guess destination paths. First inspect the actual `airootfs/` layout and the installed Calamares package file list, then record the selected paths here.

- [ ] Identify the Calamares executable and package version in the target root.
- [ ] Identify the actual Calamares configuration root and module configuration paths from the packaged files.
- [ ] Add the main Calamares settings and only the modules required for the supported installation path.
- [ ] Define partitioning behavior, filesystem choices, bootloader target, locale, keyboard, timezone, users, hostname, and package installation policy.
- [ ] Ensure the installer runs with the required privileges through the supported Calamares launch mechanism; do not add broad passwordless sudo rules.
- [ ] Add REDRO branding only after confirming the configuration keys and asset paths supported by the installed Calamares version.
- [ ] Verify the live-session launcher is installed into the image and points to the tested executable.
- [ ] Verify the installed system does not inherit live-user autologin, temporary passwords, or live-session sudo policy.
- [ ] Ensure no disk write begins before the target disk and planned operations are clearly presented and the user explicitly confirms.

The browser prototype under `installer/prototype/` is a UX reference only. It is not a Calamares frontend and must not be represented as an operational installer.

## 4. Desktop and first-boot integration

- [ ] Replace VirtualBox shared-folder asset references with repository-owned assets installed at stable system paths.
- [ ] Recreate the approved Plasma panel and defaults using portable system-wide configuration or a clean first-login provisioning step.
- [ ] Verify the SDDM greeter issue recorded in `docs/BUILD_REFERENCE.md`; do not treat login as validated until tested.
- [ ] Verify NetworkManager, audio, display, input methods, file manager, terminal, and shutdown/reboot flows in the live session.
- [ ] Integrate the REDRO Welcome, Control, and Update launchers only after their final installed paths and dependencies are verified.
- [ ] Keep user-specific files and host machine identifiers out of the image.

## 5. Validation gates

### Static profile checks

- [ ] Validate profile structure and file modes.
- [ ] Validate package names and repository signatures.
- [ ] Validate shell scripts, desktop entries, systemd units, and configuration syntax.
- [ ] Check all referenced files and executables exist inside the staged root.
- [ ] Record Archiso, pacman, kernel, and relevant package versions.

### Build and boot

- [ ] Run `mkarchiso` only against the complete reviewed profile.
- [ ] Capture the full build log, source commit, tool versions, ISO byte size, and SHA-256.
- [ ] Boot the exact output ISO in disposable BIOS and UEFI VMs where supported.
- [ ] Test live KDE login, networking, graphics, audio, and application launch.
- [ ] Test the installer only against a newly created disposable virtual disk.
- [ ] Verify installed boot, first login, user privileges, and update behavior.
- [ ] Keep release status blocked if any destructive-disk, boot, or privilege test is unresolved.

## 6. Current repository boundary

The following are present but do not satisfy the missing-profile gate:

- `build/archiso/core/packages.x86_64`: captured package names.
- `docs/BUILD_REFERENCE.md`: VM and desktop inventory.
- `installer/prototype/`: non-installing browser UX prototype.
- `build/core/desktop/redro-installer.sh`: legacy-path launcher that delegates to Calamares when found; it is not yet proven to be installed in the Archiso live image.
- `.github/workflows/redro-setup-checks.yml`: static prototype checks, not an ISO build.

**Next blocking input:** the sanitized, complete `~/RedroOS-Profile` source snapshot. Until it is available, native Calamares integration and a reproducible Archiso build must remain unclaimed.
