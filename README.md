# Redro OS

Redro OS is a beginner-friendly Linux desktop project designed to make the transition from Windows straightforward. It customizes established Linux distributions and mature desktop applications with a consistent Redro identity and familiar workflows.

## Official editions

| Edition | Base distribution | Desktop environment | Focus |
|---|---|---|---|
| Redro OS Core | Fedora Linux 45 | KDE Plasma | Full-featured everyday desktop |
| Redro OS Core Light | Debian GNU/Linux | XFCE | Lower-overhead desktop |

Both editions are native Linux systems. Redro does not modify or redistribute Windows. Windows application compatibility is not guaranteed.

## Project direction

- Keep both editions independent and based on their upstream package ecosystems.
- Use mature upstream applications wherever possible.
- Keep routine desktop tasks accessible through graphical interfaces.
- Apply the Redro visual identity: charcoal/black surfaces, Redro-red accents, approved logo and wallpapers.
- Build an Arabic-friendly experience, with RTL support where appropriate and clear English fallback.
- Preserve upstream licenses, copyright notices, trademarks, and attribution.
- Never claim compatibility, performance, build success, or release readiness without test evidence.

## Current engineering status

**The latest published Fedora Core candidate is ISO 57 (Experimental). It is not a stable or installation-approved release.**

- Base: Fedora Linux 45, KDE Plasma, x86_64.
- ISO size: 1,946,347,520 bytes (1.946348 decimal GB). This exceeds the current Core acceptance target of 1,700,000,000 bytes and is therefore not compliant with the target.
- SHA-256: `26e580b48bddba520a52107112e586d06dd7e2d81860061b5a53addde8fb14c9`.
- Build: [GitHub Actions Build #57](https://github.com/mhamedshasho/Redro-os-/actions/runs/50095415986).
- Release: [Redro OS Core ISO 57 (Experimental)](https://github.com/mhamedshasho/Redro-os-/releases/tag/redro-core-iso-57).
- The release includes the ISO, a BitTorrent `.torrent` file, and SHA-256 checksum files.
- Automated ISO structure, size, kernel/initramfs, BIOS/UEFI boot-entry, and UEFI loader checks passed.

### Open validation gates

Graphical boot reliability is not yet established. QEMU runs against the earlier ISO 48 have produced conflicting results: some runs detected KDE, while another reached a text login prompt in both BIOS and UEFI. The latest diagnostic rerun is investigating SDDM/Wayland session startup. ISO 49 has not yet passed its own QEMU desktop test.

Anaconda installation, permanent-user security, installed-system updates, physical hardware compatibility, and Core Light validation remain unverified. Do not install this experimental image on a disk containing important data. Use a disposable virtual machine and virtual disk only.

The published candidate remains oversized against the current Core target. The next ISO must meet the 1.70 GB limit without removing essential security, firmware, driver, accessibility, network, installer, SELinux, firewall, or boot support.

## ISO size requirement

The Fedora Core ceiling is **strictly below 1,700,000,000 bytes** (decimal 1.70 GB). Core Light has a separate ceiling of **1,500,000,000 bytes** (decimal 1.50 GB). An ISO at or above its edition limit fails. Do not remove essential firmware, drivers, security, accessibility, network, installer, SELinux, firewall, or boot support merely to meet the limit. See [docs/ISO_SIZE_BUDGET.md](docs/ISO_SIZE_BUDGET.md).

## Updates

Core follows Fedora's supported repositories and update mechanisms. Core Light follows Debian's supported repositories and update mechanisms. Never mix the distributions' package repositories.

## Safety

Test experimental ISOs in disposable virtual machines. Verify the installer target, permanent-user creation, password/sudo policy, reboot, and updates. Live-session autologin and passwordless sudo must not leak into the installed system.

## Licensing

Review licenses and attribution for every application and asset before distribution.


## Redro OS Core documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Product requirements](docs/PRODUCT_REQUIREMENTS.md)
- [Build guide](docs/BUILDING.md)
- [Testing and acceptance gates](docs/TESTING.md)
- [Installation guide](docs/INSTALLATION.md)
- [Security model](docs/SECURITY.md)
- [ISO size budget](docs/ISO_SIZE_BUDGET.md)
- [Wallpaper and artwork policy](docs/WALLPAPER_POLICY.md)
- [Changelog](CHANGELOG.md)

Core is currently in active engineering. The next ISO build is intentionally deferred until the complete source implementation and static validation are ready.
