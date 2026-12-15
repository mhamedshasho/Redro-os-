# Redro OS

Redro OS is an Arabic-first, beginner-friendly Linux desktop distribution project. Its goal is to make the transition from Windows straightforward by combining established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Editions and implementation status

| Edition | Base distribution | Desktop | Status |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Active engineering implementation |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Planned; build and installer are not yet verified |

Redro OS is built on upstream Linux distributions. It does not maintain an independent kernel, package manager, or desktop environment. Redro's work focuses on edition profiles, the default experience, branding, installer integration, and original Redro utilities.

## Current Core implementation

The Core engineering profile includes Fedora Linux 45, KDE Plasma, SDDM, Firefox, Dolphin, Konsole, Kate, Ark, Spectacle, KDE Discover, Anaconda installer packages, NetworkManager, Firewalld, SELinux, and approved Redro artwork.

- [Core build guide](build/core/README.md)
- [Project status and roadmap](docs/PROJECT_STATUS.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Product requirements](docs/PRODUCT_REQUIREMENTS.md)
- [Development and release workflow](docs/DEVELOPMENT_WORKFLOW.md)
- [Contributor task board](docs/CONTRIBUTOR_TASKS.md)

## For developers and AI coding agents

Start with [AGENTS.md](AGENTS.md). It defines repository-specific engineering rules, high-risk areas, testing expectations, and pull-request discipline.

Contributors should also read [CONTRIBUTING.md](CONTRIBUTING.md). Use the pull-request template to report scope, validation evidence, safety impact, and known limitations. The contributor task board lists concrete work for build engineers, Fedora testers, Arabic contributors, and future Debian developers.

## Product principles

- Familiar desktop workflows: application menu, taskbar, file manager, settings, notifications, software installation, screenshots, window management, and clear update controls.
- Use mature, maintained upstream applications. Build a new application only when an essential Redro requirement cannot be met by existing software.
- Use each base distribution's official repositories and supported update mechanisms.
- Preserve upstream licenses, copyright notices, trademarks, and attribution.
- Make routine tasks accessible through graphical interfaces.
- Share Redro branding across editions: approved logo, reviewed wallpapers, icons, colors, and terminology.
- Never claim compatibility, performance, or release readiness without test evidence.

## Visual identity and wallpaper policy

Use approved Redro artwork and non-geographical technology, abstract, geometric, and logo-based images only. Exclude cities, landmarks, skylines, maps, governorates, and geographical references. Review every image before packaging it. See [wallpaper policy](docs/WALLPAPER_POLICY.md).

## ISO size and release policy

The Core build script on the engineering baseline measures against a target below 1,700,000,000 bytes. An open, unmerged pull request proposes a separate strict threshold below 2,000,000,000 bytes. These values are not interchangeable: check the active branch and current accepted requirement before changing size checks or describing a build as compliant.

Never remove essential firmware, drivers, security updates, or boot support merely to meet a size target. Record exact byte size and SHA-256 for each release candidate.

## Updates

- Core follows Fedora's official repositories for system, kernel, security, and application updates.
- Planned Core Light will follow Debian's official repositories.
- No separate Redro package repository for base-system packages is currently defined.
- Clearly communicate when updates require a reboot.

## Release status

Redro OS Core is under active engineering, not certified for general installation. An ISO is not ready until it boots, installs into a disposable test disk, creates a permanent user safely, updates successfully, and passes documented validation checks. Do not use an unverified installer on a computer containing important data.

## Licensing and attribution

Licensing and attribution requirements for every included application and asset must be reviewed before distribution. Redro branding must not imply that upstream software was authored by Redro.