# Fedora Core ISO Size Analysis

## Baseline evidence

This analysis uses the published Fedora Core 57 build diagnostics:

- GitHub Actions build: `49773868722`
- Source commit: `fe616f353ea52293581f29b378c0bb56bda0305c`
- ISO size recorded in the build report: `1,946,408,960` bytes
- SquashFS size: `1,658,034,248` bytes
- SquashFS compression: XZ, 1 MiB blocks
- Target RPM inventory: 1,087 packages
- RPM-reported installed package bytes: `3,674,733,023`

The release 57 asset is `1,946,347,520` bytes. Both measurements exceed the current strict Fedora Core target of `1,700,000,000` bytes. The release asset is approximately 246 MB above the target.

RPM installed-size values are not compressed ISO sizes. Do not estimate ISO savings by directly subtracting installed package sizes; rebuild and measure the resulting ISO after each controlled package-profile experiment.

## Largest installed packages in the baseline inventory

| Package | Installed size |
|---|---:|
| qt6-qtwebengine | 291.4 MB |
| mesa-vulkan-drivers | 181.9 MB |
| llvm-libs | 153.2 MB |
| kernel-core | 107.5 MB |
| nvidia-gpu-firmware | 105.9 MB |
| kernel-modules | 84.3 MB |
| qt6-qtdeclarative | 72.7 MB |
| iwlwifi-mvm-firmware | 65.7 MB |
| mesa-dri-drivers | 56.5 MB |
| kernel-modules-core | 55.0 MB |
| atheros-firmware | 51.5 MB |
| python3-libs | 50.6 MB |
| google-noto-sans-fonts | 45.2 MB |
| libicu | 39.7 MB |
| plasma-workspace | 39.4 MB |

Values are rounded from the captured RPM inventory and are not the amount each package contributes to the compressed ISO.

## Optimization policy

Do not remove kernel components, core Mesa DRI drivers, essential Wi-Fi/storage/GPU firmware, Arabic font coverage, accessibility, installer components, SELinux, firewalld, or boot support just to reach the size ceiling.

Potential experiments require dependency and usability review before changing the package profile:

- Evaluate whether the default Vulkan driver set is required for the standard Core edition; keep it if the edition's graphics or gaming goals require it.
- Evaluate the browser choice and the size of its rendering engine. Do not remove the only graphical browser without an explicitly approved replacement or a documented decision to make it an optional post-install download.
- Audit broad font packages for duplicate coverage while retaining Arabic display and readable UI fonts.
- Audit build-only or developer-oriented packages such as Git if they are present in the installed target without a user-facing purpose.
- Review KDE theme/icon assets and language payloads for duplication.

Change one package group at a time, retain a copy of the previous package manifest, rebuild, and compare the actual ISO and SquashFS sizes. A package must not be removed solely because its installed-size number is large.

## Acceptance

The build and ISO validator enforce a strict size below `1,700,000,000` bytes. An oversized image must fail acceptance and must not be described as compliant. If the image cannot meet the target without unacceptable losses in security, accessibility, hardware support, or usability, report the measured size and request a product decision rather than silently weakening those capabilities.
