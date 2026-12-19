# Architecture

## Product model

Redro OS editions are independently built customizations of established Linux distributions. Each edition retains its upstream package ecosystem and update mechanism.

### Redro OS Core — active target
- Base: Arch Linux
- Desktop: KDE Plasma
- Image builder: Archiso
- Package manager and updates: pacman and official Arch repositories
- Reference environment: the running KDE desktop in the Redro build VM

The Core ISO must reproduce the reference VM's actual desktop configuration, package set, branding, and live-session behavior. Do not substitute Fedora or another distribution in the active Core build.

### Redro OS Core Light
- Desktop target: XFCE
- Separate profile and package manifest
- Must remain independently buildable and must not inherit KDE packages accidentally
- Confirm and document its base distribution before enabling its build pipeline

## Core build architecture

The active Core profile is currently maintained at `~/RedroOS-Profile` in the build VM. Its important inputs are:
- `profiledef.sh`: ISO identity and image options
- `packages.x86_64`: target package manifest
- `pacman.conf`: repository configuration
- `airootfs/`: live-system configuration, services, users, and desktop integration
- `efiboot/`, `grub/`, and `syslinux/`: boot configuration
- `repo/`: local packages required by the profile

Synchronize this profile into version control before claiming that a GitHub Actions build is reproducible. GitHub Actions must build the committed profile, not a separately maintained or guessed configuration.

## Shared desktop experience

- Preserve native KDE Plasma components and the exact reference desktop layout.
- Keep the Redro red/charcoal/black/white visual identity.
- Use approved Redro wallpapers and logo assets only.
- Provide native Welcome, Control Center, Update Center, installer integration, and terminal system identity.
- Keep Arabic and English usability in view.
- Prefer upstream desktop components over unnecessary custom replacements.

## Updates and security

Core must use official Arch repositories and pacman. Do not add Fedora or Debian repositories to Core. Keep package signature verification enabled. Any third-party or local repository must be documented and reviewed.

The live user's convenience settings must not become the installed system's permanent security policy. Test permanent-user creation, sudo policy, autologin, and services during installation validation.

## Build and release architecture

1. Version the complete Archiso profile and approved assets.
2. Run profile, shell syntax, package-list, and configuration checks.
3. Build in a clean, documented Arch environment with Archiso.
4. Record the source commit, package manifest, tool versions, build logs, ISO size, and SHA-256.
5. Validate ISO structure and BIOS/UEFI boot configuration.
6. Boot the exact artifact in a disposable VM and test KDE, networking, audio, input, and core utilities.
7. Test installation only against a disposable VM disk.
8. Publish only with explicit release approval and a complete test report.

## Paused work

The Fedora 45 + KDE Kickstart/Lorax implementation is retained as historical experimental work only. Its build workflow must remain disabled while Archiso is the active Core target. Do not dispatch Fedora builds unless the project owner explicitly changes direction.
