# Redro OS

Redro OS is a beginner-friendly Linux desktop project designed to make the transition from Windows straightforward. The project customizes established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Official editions

| Edition | Base distribution | Desktop environment | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop |

Both editions are native Linux systems. Redro does not modify or redistribute Windows. Windows applications are not guaranteed to run; compatibility tools such as Wine may be considered for specific applications where appropriate.

## Product principles

- Familiar desktop workflows: application menu, taskbar, file manager, settings, notifications, software installation, screenshots, window management, and clear update controls.
- Use mature, maintained upstream applications. Build a new application only when an essential Redro requirement cannot be met by existing software.
- Use each base distribution's official repositories and supported update mechanisms.
- Preserve upstream licenses, copyright notices, trademarks, and attribution.
- Make routine tasks accessible through graphical interfaces.
- Share Redro branding across editions: approved logo, reviewed wallpapers, icons, colors, and terminology.
- Never claim compatibility, performance, or release readiness without test evidence.

## Visual identity and wallpaper policy

Use approved Redro artwork and non-geographical technology, abstract, geometric, and logo-based images only. Exclude all cities, landmarks, skylines, maps, governorates, and geographical references. In particular, do not use Aleppo, Damascus, or other city-related imagery. Review every image before packaging it.

## ISO size requirement

The requested release target is **strictly less than 1.70 GB (1,700,000,000 bytes)** for each ISO. Treat this as a measured acceptance target, not a guarantee. Do not remove essential firmware, drivers, security updates, or boot support merely to meet the target. Record exact byte size and SHA-256 checksum for each release candidate. If the target cannot be met responsibly, report the measured result and trade-offs rather than hiding them.

## Updates

- Core follows Fedora's official stable repositories for system, kernel, security, and application updates.
- Core Light follows Debian's configured stable repositories for system, kernel, security, and application updates.
- No separate Redro package repository for base-system packages.
- Clearly communicate when updates require a reboot.

## Repository status

This repository is the official clean starting point for Redro OS. At initialization it contains project requirements and architecture documentation only. It does not yet contain complete live-image build profiles, installer configuration, or verified ISO artifacts. No successful build or hardware test is claimed.

## License and attribution

Licensing and attribution requirements for every included application and asset must be reviewed before distribution. Redro branding must not imply that upstream software was authored by Redro.
