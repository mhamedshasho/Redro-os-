# Active Engineering Handoff — Redro OS Core

**Updated:** 2026-12-19  
**Repository:** https://github.com/mhamedshasho/Redro-os-  
**Active branch:** `work/core-iso-build`  
**Current direction:** Arch Linux + KDE Plasma + Archiso  
**Status:** source synchronization blocked on the exact local Archiso profile; no Archiso build has been started.

> This file is authoritative for the current Core work. It supersedes older Fedora-focused instructions in the default-branch handoff documents. Fedora is paused.

## Product target

Redro OS Core is an x86_64 Arch Linux desktop using KDE Plasma and Archiso. The live KDE desktop currently running in the owner's build VM is the source of truth. The ISO must reproduce that exact desktop configuration, not a redesigned approximation.

Core Light is a separate XFCE edition. Keep its base, repositories, package manager, and build profile independent from Core.

## Verified repository state

The current branch has:
- Updated README, architecture, build, testing, installation, security, and size-policy documentation describing Archiso as the active direction.
- The old Fedora Kickstart/Lorax workflow retained but disabled. Its job has `if: ${{ false }}`; do not dispatch or re-enable it.
- Historical Fedora Kickstart source, scripts, and QEMU test harness retained for reference.
- Approved Redro logo and three wallpaper assets under `assets/images/`.

The branch does **not** yet contain the complete Archiso profile. In particular, the repository tree has no committed `profiledef.sh`, `packages.x86_64`, Arch `pacman.conf`, complete `airootfs/`, or Archiso boot-profile directories for the active local profile.

The uploaded `redro-desktop-inventory(1).txt` records the running VM's installed package inventory and session details (Arch Linux x86_64, KDE Plasma 6.8.4, Wayland). It is useful evidence, but it is not a substitute for the actual Archiso profile or the desktop's full configuration.

## Local profile expected from the build VM

The owner previously identified the local working directory as `~/RedroOS-Profile`. The exact profile to synchronize should include, where present:

- `profiledef.sh`
- `packages.x86_64`
- `pacman.conf`
- `airootfs/` (users, services, branding, desktop defaults, applications, hooks)
- `efiboot/`, `grub/`, and `syslinux/`
- `repo/` metadata and the required local package(s), including Calamares if still part of the installer plan
- relevant build reports and desktop configuration captures

Do not include package caches or unrelated large build outputs. Do not include credentials, private keys, tokens, personal files, or machine-specific secrets. Keep file permissions and symlinks intact when archiving.

## Current known build configuration

From the inspected local profile information:
- SquashFS image type: `squashfs`
- Compression: XZ
- BCJ filters: `x86,arm64`
- Block size: `1M`
- Dictionary size: `1M`
- Build VM exposes four processors.
- `mkarchiso` passes `airootfs_image_tool_options` directly to `mksquashfs`.

The profile documentation proposes adding `'-processors' '4'` to that option array only after confirming the installed `mksquashfs` supports it. This has **not** been applied to the local profile or repository. Do not patch `/usr/bin/mkarchiso`.

## Latest repository work

Recent verified commits on this branch:
- `d322700` — README direction and profile source of truth.
- `a1c4c1d` — Archiso architecture.
- `da67330` — Archiso build documentation.
- `bd6eb0c` — changelog direction.
- `25153c4` — old Fedora workflow paused.
- `3cc0fd9` — agent instructions aligned with active Archiso direction.

The old Fedora CI runs #77 and #78 (IDs `50095053396` and `50095415986`) failed on December 17 during Fedora package/profile validation. They are historical failures and are not relevant validation of the current Archiso target. No Archiso CI run exists on this branch yet.

## Next implementation sequence

1. Receive the ZIP export of the actual `~/RedroOS-Profile`.
2. Inspect every profile file, package list, boot config, service, hook, installer config, local repository entry, and file mode.
3. Compare the profile with the uploaded desktop inventory and verify KDE panel/layout, launcher, wallpaper, theme, icon theme, fonts, SDDM, services, default apps, Welcome Center, Control Center, Update Center, and terminal branding.
4. Review live-user privileges and ensure live-session autologin/passwordless sudo cannot leak into an installed system.
5. Validate package names, Arch repository signature settings, hook paths, shell scripts, desktop entries, service configuration, boot files, and Calamares source configuration.
6. Add the exact profile to this repository and implement Archiso-specific CI with path filters that do not trigger expensive builds for docs-only edits.
7. Run focused static checks; then one consolidated ISO build. Record source commit, tool versions, logs, package manifest, exact byte size, and SHA-256.
8. Test the exact ISO in disposable BIOS/UEFI VMs where supported. Test installation only to a newly created disposable virtual disk.
9. Keep release gates open until evidence exists. Do not publish a stable release without owner approval.

## Current blocker

The exact local Archiso profile has not been uploaded or synchronized into the repository. This is the one required input before profile implementation can proceed safely. The desktop inventory alone does not contain enough information to reconstruct it without guessing.
