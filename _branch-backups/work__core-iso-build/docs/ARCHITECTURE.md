# Architecture

## Product model

Redro OS ships two independent editions that share visual identity and user-experience principles but retain their upstream package ecosystems.

### Redro OS Core
- Base: Fedora Linux
- Desktop: KDE Plasma
- Update source: official Fedora repositories
- Intended experience: familiar, polished Windows-to-Linux transition with a full desktop feature set.

### Redro OS Core Light
- Base: Debian GNU/Linux
- Desktop: XFCE
- Update source: official Debian repositories
- Intended experience: familiar desktop workflows with a lower-overhead desktop environment.

## Shared experience

The editions should provide consistent terminology and branding for:
- Application launcher and taskbar/panel
- File management and trash
- System settings and network/audio quick access
- Notifications and screenshot workflow
- Window controls, snapping, and common keyboard shortcuts
- Software discovery and installation
- Graphical system updates and restart notices
- Welcome/onboarding and help documentation

Use native desktop components and established applications wherever possible. Do not create duplicate system utilities without a documented gap.

## Update and security model

Do not replace Fedora or Debian package management. Do not point either edition at the other edition's repositories. Preserve supported kernel update and fallback behavior. Security updates must remain enabled. Any third-party repository must be justified, documented, and separately reviewed; the default is to avoid one.

## Build and release architecture

Maintain separate reproducible build definitions for Fedora KDE and Debian XFCE. Build in clean, supported environments. Pin or record base release versions and package manifests. Generate checksums and a software inventory. Validate bootability, installer flow, networking, storage, graphics, audio, updates, and basic usability in virtual machines before publishing. Physical hardware testing is required before broad compatibility claims.

## Acceptance gates

1. Requirements and package selection reviewed.
2. Build scripts are reproducible and fail clearly.
3. ISO boots in UEFI and legacy BIOS where supported by the chosen image tooling.
4. Installer and first boot complete without manual repair.
5. Network, storage, audio, display, updates, and core applications are tested.
6. Wallpaper and branding policy is satisfied.
7. Exact ISO byte size and SHA-256 are recorded.
8. Known limitations and test evidence are published.

A build is not a release until all mandatory gates are recorded.
