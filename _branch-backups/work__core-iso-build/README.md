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

**Core ISO 49 is available as an experimental prerelease. It is not a stable or installation-approved release.**

- Base: Fedora Linux 45, KDE Plasma, x86_64.
- ISO size: 1,946,269,696 bytes (1.946270 decimal GB), below the strict 2,000,000,000-byte ceiling.
- SHA-256: `26e580b48bddba520a52107112e586d06dd7e2d81860061b5a53addde8fb14c9`.
- Build: [GitHub Actions Build #49](https://github.com/mhamedshasho/Redro-os-/actions/runs/49771068717).
- Release: [Redro OS Core ISO 49 (Experimental)](https://github.com/mhamedshasho/Redro-os-/releases/tag/redro-core-iso-49).
- The release includes the ISO, a BitTorrent `.torrent` file, and SHA-256 checksum files.
- Automated ISO structure, size, kernel/initramfs, BIOS/UEFI boot-entry, and UEFI loader checks passed.

### Open validation gates

Graphical boot reliability is not yet established. QEMU runs against the earlier ISO 48 have produced conflicting results: some runs detected KDE, while another reached a text login prompt in both BIOS and UEFI. The latest diagnostic rerun is investigating SDDM/Wayland session startup. ISO 49 has not yet passed its own QEMU desktop test.

Anaconda installation, permanent-user security, installed-system updates, physical hardware compatibility, and Core Light validation remain unverified. Do not install this experimental image on a disk containing important data. Use a disposable virtual machine and virtual disk only.

A subsequent Core build is in progress with the Redro terminal ASCII logo and system-information display. Its result and size have not yet been verified.

## ISO size requirement

The release ceiling is **strictly below 2,000,000,000 bytes** (decimal 2 GB). An ISO at or above that value fails. Do not remove essential firmware, drivers, security, accessibility, network, installer, SELinux, firewall, or boot support merely to meet the limit. See [docs/ISO_SIZE_BUDGET.md](docs/ISO_SIZE_BUDGET.md).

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
