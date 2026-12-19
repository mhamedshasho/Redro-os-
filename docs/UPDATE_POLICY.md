# Redro OS Core Update Policy

## Redro version versus Arch package versions

Redro OS Core uses Arch Linux's rolling package ecosystem. The Redro ISO version identifies the Redro image/build originally installed; it does **not** freeze the installed system at that package snapshot.

- Redro release version: `YYYY.M[.N[.P]]`, following the project's version style (for example `2026.1`, `2026.1.1`, or `2026.1.1.1`).
- Arch package state: continuously moves forward through configured official Arch repositories and their signed package updates.
- Redro build identity: records the exact Git commit and build timestamp used to create the ISO.

Each image must carry `/etc/redro-release`, generated from the selected Redro version, channel, and Git commit. It must not infer the Redro release version from the current date or hard-code it into source.

## Upstream Arch security and package updates

The initial Core update track is the official Arch Linux repository set from the final profile. Preserve official package signature verification. All system upgrades must be full upgrades using `pacman -Syu`.

- Do not run `pacman -Sy` as a standalone update operation.
- Do not pin Arch package versions to the Redro ISO version.
- Do not switch to an unverified third-party mirror.
- Keep `archlinux-keyring` current and retain pacman signature checking.
- Review Arch News for manual intervention notices before major transitions.
- Kernel, firmware, Plasma, browser, and security fixes arrive through official Arch package updates as upstream publishes them.

Arch is rolling release. Redro does not promise a fixed-duration point-release support window or a separate security backport stream. Users need regular full system upgrades. The Update Center must show transaction failures accurately.

## Redro-specific updates

Redro components (branding, Welcome Center, Control Center, Update Center, installer integration, themes, and Redro configuration) should eventually be delivered as signed native Arch packages from a dedicated Redro repository.

Before enabling that repository, provide:
1. Reproducible PKGBUILD/source for every package.
2. A dedicated package-signing key and documented fingerprint/bootstrap process.
3. Signed repository metadata and package files.
4. A verified endpoint hosted under Redro control or a validated static repository distribution.
5. Stable/testing channel policy and a rollback/recovery process.

Do not add an unsigned `[redro]` repository or weaken `SigLevel`. Until the signed Redro repository exists, Redro-specific changes are delivered in a new Redro ISO or an explicitly verified signed package release. Arch security updates continue independently from official Arch mirrors.

## Update Center requirements

The Update Center must distinguish:

- Installed Redro release, channel, and build commit.
- Available Arch package upgrades.
- Redro repository updates, once the signed repository exists.
- Reboot-required state after kernel/system upgrades, where reliably detectable.

For Arch packages, request a full transaction through the native package manager/backend, use supported privilege escalation, and display the real transaction result. Never run partial upgrades, bypass signature checks, or overwrite user themes, wallpapers, panel layout, or personal files.

KDE Discover/PackageKit is not yet validated for this exact Arch profile. Do not claim integration is complete until the required Arch backend packages are included and a VM test proves that Discover can refresh metadata, apply a full upgrade, and report errors. A terminal fallback is implemented at `build/archiso/core/desktop/redro-update-center.sh`. It reads the installed Redro release identity and opens Konsole to run `sudo pacman -Syu`. It is source-tested, but has not yet been installed into an ISO or exercised against a live package transaction.

## Build identity generation

`build/archiso/core/scripts/generate-release-metadata.sh` writes `/etc/redro-release` into a supplied root filesystem. The build must provide the release version, channel, and Git commit. It also honors `SOURCE_DATE_EPOCH` for a deterministic build timestamp.

Allowed channels: `development`, `testing`, `beta`, and `stable`.

## Current implementation status

- VM inventory confirms Arch Linux, KDE Plasma 6.8.4, Wayland, pacman 7.1, and Archiso 92.
- Release metadata generator and regression test are committed.
- Arch official repository update policy is defined, but the complete profile has not yet been synchronized and the generator is not wired into an ISO workflow.
- The terminal Update Center fallback and release metadata generator are implemented and source-tested; neither is yet wired into the incomplete Archiso profile.
- The signed Redro package repository, key bootstrap, and verified Discover/PackageKit integration do not exist yet.
- No update transaction has been tested on an installed Redro ISO. Keep these gates open until a disposable VM test succeeds.
