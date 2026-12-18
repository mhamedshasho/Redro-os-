# Redro OS

Redro OS is a beginner-friendly Linux desktop distribution project designed to make the transition from Windows straightforward. It customizes established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Editions

| Edition | Base distribution | Desktop environment | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop |

Redro OS is built on upstream Linux distributions; it does not currently maintain an independent kernel, package manager, or desktop environment. Redro's work focuses on the edition profile, default experience, branding, installer integration, and original Redro utilities.

## Core edition

The current Core engineering profile includes Fedora Linux 45, KDE Plasma, SDDM, Firefox, Dolphin, Konsole, Kate, Ark, Spectacle, KDE Discover, Anaconda, NetworkManager, Firewalld, SELinux, and approved Redro artwork.

Build instructions, live-session security notes, update guidance, and validation requirements are in [build/core/README.md](build/core/README.md).

## Product principles

- Familiar desktop workflows: application menu, taskbar, file manager, settings, notifications, software installation, screenshots, window management, and clear update controls.
- Use mature, maintained upstream applications. Build a new application only when an essential Redro requirement cannot be met by existing software.
- Use each base distribution's official repositories and supported update mechanisms.
- Preserve upstream licenses, copyright notices, trademarks, and attribution.
- Make routine tasks accessible through graphical interfaces.
- Share Redro branding across editions: approved logo, reviewed wallpapers, icons, colors, and terminology.
- Never claim compatibility, performance, or release readiness without test evidence.

## Visual identity and wallpaper policy

Use approved Redro artwork and non-geographical technology, abstract, geometric, and logo-based images only. Exclude cities, landmarks, skylines, maps, governorates, and geographical references. Review every image before packaging it.

## ISO size requirement

The requested release target is strictly less than 1.70 GB (1,700,000,000 bytes). Treat this as a measured acceptance target, not a guarantee. Do not remove essential firmware, drivers, security updates, or boot support merely to meet the target. Record exact byte size and SHA-256 checksum for each release candidate.

## Updates

- Core follows Fedora's official stable repositories for system, kernel, security, and application updates.
- Core Light follows Debian's configured stable repositories for system, kernel, security, and application updates.
- No separate Redro package repository for base-system packages.
- Clearly communicate when updates require a reboot.

## Release status

Redro OS Core is under active engineering. An ISO is not considered ready until it boots, installs into a disposable test disk, creates a permanent user safely, updates successfully, and passes the documented validation checks. Do not use an unverified installer on a computer containing important data.

## Licensing and attribution

Licensing and attribution requirements for every included application and asset must be reviewed before distribution. Redro branding must not imply that upstream software was authored by Redro.