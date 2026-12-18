# Redro OS Core Light

## Platform

- Debian 13 Trixie
- amd64
- XFCE desktop
- LightDM
- NetworkManager
- PipeWire
- Firefox ESR
- Fastfetch (replacing the unavailable Neofetch package in Debian 13)
- Noto fonts

## ISO acceptance target

The build rejects any ISO at or above 1,500,000,000 bytes (1.5 decimal GB). The image uses XZ compression. Essential boot, network, firmware, and security support must not be removed merely to meet the size target.

## Debian security updates

Core Light uses Debian's official Trixie repositories. The security archive is configured as:

`http://security.debian.org/debian-security trixie-security`

The live-build default security-suite mapping is disabled because it generates the obsolete `trixie/updates` path. The init system is explicitly selected with `--initsystem systemd` so live-build does not select the conflicting SysVinit backend. The correct Trixie security repository is added explicitly over HTTP during the bootstrap stage, before the live system's CA bundle is installed. APT still verifies the signed Release metadata and package signatures; HTTPS is not used as a substitute for APT's repository authentication.

The installed system includes `unattended-upgrades` and APT periodic settings to refresh package indexes and automatically install Debian Security updates daily. Automatic reboot is disabled. Updates require an internet connection and access to Debian mirrors. Users can also update manually with `sudo apt update && sudo apt upgrade`.

These settings provide ongoing security updates after installation; they do not mean a released ISO updates itself while offline.

## Build and artifacts

Run the **Build Redro OS Core Light ISO** GitHub Actions workflow on branch `core-light/debian-xfce` or the active repair branch. The workflow runs package-profile and shell checks before building. A successful run uploads the ISO, SHA-256 checksum, and build report as a 14-day workflow artifact.

See [Core Light build failure notes](CORE_LIGHT_BUILD_FAILURES.md) for the previous package-resolution failure and the current repair validation state.

A successful build alone does not establish hardware compatibility. Test BIOS/UEFI boot, installer, networking, audio, graphics, storage, and package updates before publishing a stable release.

## Redro Core Light desktop identity and low-memory profile

The XFCE desktop uses the Redro-Classic dark charcoal theme with restrained red accents, a custom Redro Core Light wallpaper, a compact 32-pixel panel, and small system fonts. The greeter uses the same visual identity. Default XFCE settings disable window compositing, shadows, and animation-heavy effects to reduce graphics and memory overhead. Defaults are installed through `/etc/skel` for newly created users.

The system includes `zram-tools`, configured for LZ4-compressed RAM swap with a maximum size of 50 percent of physical memory and priority 100. ZRAM allocates memory as needed and can reduce memory pressure on low-RAM machines, at the cost of CPU time during compression. It does not replace physical RAM.

The design target includes older standard-definition displays such as 1024x768 and common 1366x768 laptop panels. The wallpaper is authored at 1024x768 and scales to other resolutions.

The low-memory profile avoids adding heavyweight desktop effects or large desktop suites. Hardware compatibility and actual idle RAM usage must be measured on real machines before publishing performance claims.

### Performance tuning decisions

ZRAM uses LZ4 rather than a compression algorithm with higher CPU cost, prioritizing responsiveness on older processors. Its maximum configured size is 50% of physical RAM and it allocates memory as needed. The Redro-Icons theme provides a custom Redro launcher icon while inheriting the Adwaita icon set for complete application coverage.
