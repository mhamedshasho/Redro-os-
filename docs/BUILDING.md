# Building Redro OS Core

## Active build target

- Edition: Redro OS Core
- Base: Arch Linux
- Desktop: KDE Plasma
- Architecture: x86_64
- Image builder: Archiso
- Active local profile: `~/RedroOS-Profile`
- Target ISO size: strictly below 2,000,000,000 bytes

Fedora is paused. Do not use the Fedora Kickstart/Lorax build path for current Core development.

## Profile contents

The current local profile contains:
- `profiledef.sh`
- `packages.x86_64`
- `pacman.conf`
- `airootfs/`
- `efiboot/`, `grub/`, and `syslinux/`
- `repo/`
- `reports/`

The running KDE desktop in the build VM is the reference. Capture the actual package list and desktop configuration and commit them with the profile. Do not approximate the desktop from memory.

## Build host and SquashFS

The current build VM exposes four processors. The profile currently specifies XZ compression, x86/arm64 BCJ filters, 1 MiB blocks, and a 1 MiB dictionary.

Archiso passes `airootfs_image_tool_options` from `profiledef.sh` directly to `mksquashfs`. The supported processor option can therefore be added to that array while preserving the existing compression options:

```bash
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M' '-processors' '4')
```

Apply this change to the version-controlled profile after confirming the installed SquashFS binary accepts `-processors`. Do not patch `/usr/bin/mkarchiso`. Do not change compression format or disable package signature verification as a shortcut.

## Build invocation

From the build VM, use the Archiso command against the profile:

```bash
sudo mkarchiso -v -w ~/RedroOS-Builds/work -o ~/RedroOS-Builds/out ~/RedroOS-Profile
```

Use a clean or deliberately managed work directory for each build. Preserve the build log and do not delete previous successful artifacts until the new output has been verified.

## Before building

- Confirm the profile is committed to the intended Git branch.
- Validate package names and repository configuration.
- Check all files referenced by profile hooks and boot configuration.
- Run shell syntax checks on custom scripts.
- Confirm live-user and installer security behavior.
- Review ISO size budget and package cache availability.
- Do not start a long build merely to test a one-line documentation change.

## Required build evidence

Record:
- Git commit and branch
- Archiso and pacman versions
- SquashFS-tools version and exact compression options
- Exact package manifest
- Build log and exit status
- ISO byte size and SHA-256
- ISO file listing and boot catalog validation
- VM boot and installer test results

## Release policy

A successful Archiso build is not a release. Test BIOS/UEFI boot as supported, KDE desktop startup, networking, audio, display, keyboard, mouse, applications, and installation in a disposable VM. Never test partitioning against a real disk containing important data. Stable release requires explicit owner approval.

## Historical Fedora implementation

Files under `build/core/` that define Fedora Kickstart/Lorax are retained for reference only. They are not the active Core build path and must not be dispatched while Archiso is the selected target.
