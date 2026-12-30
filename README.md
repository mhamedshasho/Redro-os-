# Redro OS

Redro OS is a beginner-friendly Linux desktop project designed to make the transition from Windows straightforward. It customizes established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Active development direction

**Redro OS Core currently targets Arch Linux + KDE Plasma, built with Archiso. Fedora is paused and is not the active Core target.**

The live KDE desktop running in the Redro build VM is the visual and functional reference for Core. The ISO must reproduce that desktop rather than introduce a different desktop layout or package selection.

| Edition | Base distribution | Desktop environment | Build system | Focus |
|---|---|---|---|---|
| Redro OS Core | Arch Linux | KDE Plasma | Archiso | Full-featured everyday desktop |
| Redro OS Core Light | Separate profile; confirm before build | XFCE | Separate build profile | Lower-overhead desktop |

Core and Core Light must remain separate profiles. Do not mix package repositories or package managers between distributions.

## Core source of truth

The current local working profile is `~/RedroOS-Profile`. It contains the Archiso profile definition, x86_64 package manifest, pacman configuration, boot assets, live-root configuration, and local package repository.

The next engineering task is to synchronize and validate this exact profile in the GitHub repository before treating GitHub Actions as the canonical reproducible build path. Do not replace it with the paused Fedora Kickstart implementation.

## Desktop fidelity requirements

- Preserve KDE Plasma as shown in the running reference VM.
- Capture and version the actual package manifest and required desktop configuration from that VM.
- Reproduce the panel, launcher, wallpaper, theme, icons, fonts, display manager, services, and live-session behavior in the ISO.
- Use only approved Redro artwork from the project assets.
- Keep Redro Welcome, Control Center, Update Center, terminal identity, and installer native to Linux.
- Do not create a web page that imitates a desktop utility.
- Preserve upstream Arch repositories and normal Arch package updates.

## Build and release policy

- Build Core with Archiso only.
- Use the existing profile's SquashFS compression configuration; processor tuning must be added through Archiso's supported image-tool options, not by patching system scripts.
- Keep official package signature verification enabled.
- Do not trigger expensive ISO builds for documentation-only or isolated source edits.
- Complete source synchronization and static checks before one consolidated build.
- Record the source commit, exact package manifest, build logs, ISO byte size, SHA-256, and validation results.
- A successful image build is not proof that the desktop, installer, or installed system works.
- Do not publish a stable release without explicit approval.

## Experimental Fedora work

Earlier Fedora 45 + KDE Kickstart/Lorax files and artifacts are historical experiments. They are paused. Do not dispatch the Fedora ISO workflow or describe Fedora as the current Core base. Keep the old work available for reference until the Archiso profile is fully synchronized and validated.

## ISO size requirement

The Core target is strictly below 2,000,000,000 bytes (decimal 2 GB). Do not remove essential firmware, drivers, networking, security, accessibility, installer, or boot support merely to meet the limit.

## Safety

Test experimental ISOs only in disposable virtual machines. Installer tests must use a newly created virtual disk with no valuable data. Verify that live-session autologin and passwordless sudo do not persist into an installed system.

## Documentation

- [Active engineering handoff](docs/ACTIVE_HANDOFF.md)
- [Reference build inventory](docs/BUILD_REFERENCE.md)
- [Update policy and Redro versioning](docs/UPDATE_POLICY.md)
- [Captured Archiso source snapshot](build/archiso/core/README.md)
- [REDRO Setup implementation notes](installer/README.md)
- [REDRO Setup UX specification](docs/REDRO_SETUP_UX.md)
- [REDRO Setup interface preview](installer/prototype/index.html)
- [Architecture](docs/ARCHITECTURE.md)
- [Build guide](docs/BUILDING.md)
- [Testing and acceptance gates](docs/TESTING.md)
- [ISO size budget](docs/ISO_SIZE_BUDGET.md)
- [Changelog](CHANGELOG.md)
