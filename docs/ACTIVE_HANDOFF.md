# Active Engineering Handoff — Redro OS Core

**Updated:** 2026-12-30  
**Repository:** https://github.com/mhamedshasho/Redro-os-  
**Active branch:** `work/core-iso-build`  
**Current direction:** Arch Linux + KDE Plasma + Archiso  
**Status:** build-VM inventory and the captured package manifest are now in GitHub; the complete Archiso profile is still missing; no Archiso build has been started.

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

The branch now contains `build/archiso/core/packages.x86_64` (142 package names captured from the VM profile manifest), plus package snapshots under `reports/` (727 installed packages, 34 explicitly installed packages, and 53 KDE/Plasma packages). It also contains `docs/BUILD_REFERENCE.md`, `docs/UPDATE_POLICY.md`, and a tested release-metadata generator. The complete profile is still missing: exact `profiledef.sh`, Arch `pacman.conf`, complete `airootfs/`, and the actual boot-profile directories have not been synchronized.

The uploaded inventory records the running VM's package state, KDE panel layout, icon/theme names, service state, SDDM diagnostics, and profile file paths. The reference report identifies two non-portable VirtualBox shared-folder paths used for the wallpaper and launcher icon, plus an SDDM greeter crash that must be diagnosed. See `docs/BUILD_REFERENCE.md`.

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

## Version and update integration

The repository now defines two distinct update layers. Installed Arch packages receive security and normal updates from official Arch repositories through full system upgrades (`pacman -Syu`). Redro release identity is recorded separately in `/etc/redro-release`; `build/archiso/core/scripts/generate-release-metadata.sh` generates that file from the selected Redro version, channel, and source commit. The terminal Update Center fallback reads that identity and launches the full upgrade command. Release metadata, package-manifest, and updater source tests pass locally. These files are not yet wired into the incomplete Archiso profile. A signed Redro package repository and validated Discover/PackageKit integration do not exist yet; do not claim those are connected. See `docs/UPDATE_POLICY.md`.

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

## Build VM snapshot synchronization — 2026-12-19

The owner's uploaded inventory has now been converted into source/reference files on this branch:

- `build/archiso/core/packages.x86_64` — exact 142-name package manifest captured from the local profile report.
- `reports/reference-installed-packages.txt` — 727 installed package/version entries.
- `reports/reference-explicit-packages.txt` — 34 explicitly installed package/version entries.
- `reports/reference-kde-packages.txt` — 53 KDE/Plasma package/version entries.
- `docs/BUILD_REFERENCE.md` — VM hardware, Arch/KDE versions, panel layout, themes/icons, service state, SDDM greeter crash, and non-portable VirtualBox asset paths.

Update integration source is also prepared:

- `build/archiso/core/scripts/generate-release-metadata.sh` generates `/etc/redro-release` from an explicit Redro version, channel, and source commit.
- `build/archiso/core/desktop/redro-update-center.sh` reads the installed Redro version/channel and launches a full `sudo pacman -Syu` transaction in Konsole.
- `build/archiso/core/desktop/redro-update-center.desktop` adds the launcher.
- Tests cover the metadata generator, the captured package manifest, and updater command construction.

Local validation completed: Bash syntax checks, release-metadata generation test, 142-package manifest test, and updater command-construction test. ShellCheck is not installed in this environment. No ISO build, package transaction, or VM test was run.

Important distinction: Arch security/package updates are designed to come from official Arch repositories. The Redro release version is a separate build identity. A dedicated signed Redro repository for Redro-specific packages and verified Discover/PackageKit integration remain future work. The updater and metadata files are not yet installed into the ISO because the complete profile is still absent.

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

The exact local Archiso profile is only partially represented in GitHub. The captured package manifest and VM inventory have been synchronized, but the actual `profiledef.sh`, `pacman.conf`, `airootfs/`, boot directories, and reproducible Calamares source/configuration are still absent. Those files are required before the profile can be completed safely without guessing.


## REDRO Setup work — 2026-12-30

The Windows-inspired setup direction is now documented and has a browser-based UX prototype:

- `docs/REDRO_SETUP_UX.md` — setup flow, design constraints, integration phases, and acceptance criteria.
- `installer/prototype/` — interactive six-screen setup preview. It is explicitly non-installing and cannot modify disks.
- `installer/README.md` — production integration boundary and required work.
- `installer/tests/check-prototype.py` — static checks for prototype assets, accessibility markers, and launcher direction.
- `.github/workflows/redro-setup-checks.yml` — lightweight checks only; does not build an ISO.
- `build/core/desktop/redro-installer.sh` — legacy launcher path no longer invokes Fedora Anaconda; it delegates to Calamares when installed and otherwise reports that the installer is unavailable.
- `docs/INSTALLATION.md` — corrected to describe Arch + Calamares and the current unverified status.

GitHub Actions validation passed for commit `9d09e671c0751037b07e2d37d6d1b1f66bb287df`: JavaScript syntax, launcher shell syntax, HTML asset references, and static accessibility markers. This validates source structure only; it does not validate a Calamares installation or an ISO.

The Arch package manifest already lists `calamares`, but the exact local profile is still missing from GitHub. Do not infer that Calamares is configured or integrated merely because the package name is present. The next blocking task remains synchronization and inspection of the complete build-VM Archiso profile, including its actual `airootfs/`, boot directories, `profiledef.sh`, and `pacman.conf`. Only then can the native Calamares configuration and launcher be placed at verified paths and tested safely.

## Archiso profile integration checklist — 2026-12-30

Added `build/archiso/core/PROFILE_INTEGRATION_CHECKLIST.md` and linked it from the Archiso Core README. It defines the exact profile source items to synchronize, package-manifest review, Calamares integration prerequisites, live desktop integration, and static/build/VM validation gates. It deliberately does not invent Calamares configuration destinations before the actual profile and package file list are inspected.

The latest branch head at this update is `f0839feb6048f14dd4fbe081d2c02f17cba7d632`. The REDRO Setup static workflow has successful runs for commit `9d09e671c0751037b07e2d37d6d1b1f66bb287df`; these runs validate the prototype checks only. They do not validate the latest documentation commit, build an ISO, or test Calamares.

The release blocker is unchanged: the complete, sanitized `~/RedroOS-Profile` snapshot is not present in the repository. Do not start an Archiso build or claim native installer integration until that profile is synchronized and reviewed.


## CI verification update — 2026-12-30

The Archiso Core source checks were added to `.github/workflows/redro-setup-checks.yml` in commit `704ef446c7aa83cd702a5938c11332bfda4876c1`.

GitHub Actions run **#5** (`52781271170`) completed successfully for that exact commit. All steps passed:
- JavaScript syntax.
- Installer launcher shell syntax.
- Prototype HTML/assets/accessibility static checks.
- Archiso Core shell syntax.
- Captured package manifest test (142 entries).
- Release metadata generator test.
- Update Center command-construction test.

This is a verified source-check pass only. It does not build an ISO, validate package downloads/signatures, boot a live environment, or execute Calamares against a disk.

The current implementation boundary remains unchanged: the browser setup prototype is not the native installer, the Calamares launcher is not yet integrated into the actual live profile, and the complete sanitized `~/RedroOS-Profile` snapshot is still required before safe profile integration and ISO construction.


## Package manifest validation refinement — 2026-12-30

The Archiso package-manifest test now rejects malformed package-name tokens in addition to blank/comment lines, duplicates, unexpected entry counts, and missing required packages. This change is in commit `7d49faab94c8ccd3817f97fd9a5fffa3c89efc79`.

The prior workflow run #5 passed the preceding test version. The new validation change has been committed, but a workflow run for this exact commit has not yet been confirmed. Do not report this refinement as CI-tested until GitHub Actions reports a result.


The first CI attempt for the new package-name check exposed a malformed shell-test edit (run #6, commit `7d49faab`). The test file was replaced with a clean complete version in commit `25cea839d1cf6c4007b02d164a1878f3241b68b7`.

GitHub Actions run **#7** (`52786980196`) completed successfully for the repaired test commit `25cea839`. Every step passed, including package-name token validation, release metadata generation, Update Center command construction, installer prototype checks, and Archiso Core shell syntax. This confirms the repaired source-check workflow; it is not an ISO build or runtime/installation validation.

Latest branch head when this handoff was updated: `862591e8`.


## Release metadata test hardening — 2026-12-30

The release metadata test now also checks the generated file mode (0644) and rejects invalid build timestamps, missing root directories, and missing arguments. GitHub Actions run **#8** (`52789786574`) passed for commit `894f3fb0`; all source-check steps passed, including the expanded release metadata test.

This remains static/source-level validation. No ISO build, boot test, Calamares installation, or real disk operation has been performed.
