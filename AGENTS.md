# Redro OS Engineering Instructions

## Active owner direction (2026-12-19)

**Redro OS Core is currently Arch Linux + KDE Plasma, built with Archiso. Fedora is paused.** This is the latest explicit project direction from the owner and supersedes older Fedora-focused instructions and handoff notes on `main`. Do not resume Fedora or run its ISO workflow unless the owner changes direction.

Core must reproduce the KDE desktop actually running in the owner's Arch VM. Do not substitute another desktop layout or invent a package/configuration profile from memory.

Core Light remains a separate XFCE edition. Its base/profile must be treated independently; do not mix repositories, package managers, or build tooling with Core.

## Read before implementation

1. `docs/ACTIVE_HANDOFF.md` — current authoritative status and next action.
2. `README.md`, `docs/ARCHITECTURE.md`, `docs/BUILDING.md`, `docs/TESTING.md`, `docs/SECURITY.md`.
3. Historical Fedora records in `MANUS_HANDOFF.txt`, `BUILD_FAILURE_HISTORY.txt`, and main-branch handoff documents only when investigating the old Fedora implementation.

Older Fedora-focused instructions on `main` describe a superseded project phase. They are historical evidence, not current build authorization.

## Engineering principles

- Inspect before changing; preserve existing user work and branch history.
- Prefer upstream-maintained components and Arch's native package/update mechanisms.
- Keep official Arch package signature verification enabled.
- Make only changes that can be validated; report pass, fail, blocked, skipped, and unrun checks accurately.
- Never claim a successful build, boot, installation, security property, or hardware compatibility without evidence.
- Never trigger an expensive ISO build for documentation-only changes. The source profile must be synchronized and static checks must pass before a consolidated build.
- Use disposable virtual machines and disposable virtual disks for boot/installer tests. Never run destructive installer tests against the owner's physical disks or valuable data.
- Keep the live-session convenience account and installed-system security model separate.
- Do not commit credentials, tokens, private user data, or secrets. Do not create paid infrastructure or incur charges.
- Preserve all historical Fedora work; do not delete branches or rewrite shared history.

## Current Core architecture

- Base: Arch Linux
- Desktop: KDE Plasma
- Builder: Archiso
- Architecture: x86_64
- Package manager/update source: pacman and official Arch repositories
- ISO target: strictly below 2,000,000,000 bytes
- Reference desktop: the actual running KDE VM
- Local profile expected at the build VM: `~/RedroOS-Profile`

The complete local Archiso profile is not yet synchronized into this repository. Do not claim that GitHub Actions can build Core until the exact profile, package manifest, boot assets, live-root configuration, and required local packages are version-controlled and validated.

## Required workflow

1. Inspect current repository tree, branch, workflows, and profile files.
2. Obtain and inspect the exact local Archiso profile; do not guess missing files.
3. Reproduce the reference KDE session, including panel, launcher, wallpaper, theme, icons, display manager, services, apps, and Redro utilities.
4. Validate package names, repository trust, shell scripts, desktop entries, service configuration, boot assets, and installer/live-user boundaries.
5. Add a reproducible Archiso CI workflow only after the source profile is complete.
6. Build once after consolidated source/static verification; retain logs, tool versions, package manifest, exact ISO size, and SHA-256.
7. Boot the exact artifact in disposable BIOS/UEFI VMs as supported. Test installer only against a new disposable virtual disk.
8. Keep release status experimental until all applicable gates have evidence and the owner approves release.

## Safety and quality

- Never disable package signature verification to work around repository issues.
- Never run arbitrary remote scripts without inspecting and verifying their source.
- Review enabled services and default privileges.
- Preserve firmware, graphics/network/storage drivers, Wi-Fi, audio, accessibility, kernel/initramfs, and supported boot paths.
- Check third-party licensing and attribution for assets and bundled software.
- Keep documentation synchronized with actual implementation.
