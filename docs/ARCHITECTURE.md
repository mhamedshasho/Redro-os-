# Architecture

## Product model

Redro OS maintains independent editions that share a visual identity and user-experience principles while retaining their upstream package ecosystems.

### Redro OS Core
- Base: Arch Linux
- Desktop: KDE Plasma
- Update source: official Arch Linux repositories via pacman
- Intended experience: familiar, polished Windows-to-Linux transition with a full desktop feature set.
- Current published image: ISO 57 experimental; graphical boot and installation are not yet validated.

### Redro OS Core Light
- Base: Arch Linux
- Desktop: XFCE
- Desktop profile: XFCE
- Update source: official Arch Linux repositories via pacman
- Intended experience: lower-overhead desktop workflows for older or resource-limited PCs.
- Image target: below 1.5 GB, subject to retaining essential drivers, firmware, security, accessibility, networking, installer, and recovery support.
- Status: separate lightweight edition; validate its own image, boot, installer, and installed system independently.

## Shared experience

The editions should provide consistent terminology and branding for:
- Application launcher and taskbar/panel
- File management and trash
- System settings and network/audio quick access
- Notifications and screenshot workflow
- Window controls, snapping, and common keyboard shortcuts
- Software discovery and installation
- Graphical system updates and restart notices
- Native Welcome Center, onboarding, and help documentation

Use native desktop components and established applications wherever possible. Do not create duplicate system utilities without a documented gap.

## Native Welcome Center

The Redro Welcome Center is a native desktop application built with Qt 6, QML, and C++. It must not be implemented as a website or WebView. The intended experience includes a dashboard, first-use tutorial, getting-started guidance, application discovery, appearance and settings shortcuts, update guidance, help, and About information.

The user controls whether the application starts automatically at login. The preference is per-user, can be changed without administrator privileges, and must not prevent manual launching. Do not claim the application or any feature is shipped until it is packaged in the image and verified in a live session.

## Update and security model

Both editions use Arch Linux package management (`pacman`) and official Arch repositories. Do not add repositories from other Linux distributions. Preserve package signature verification, keyring maintenance, supported kernel updates, and recovery/fallback behavior. Avoid partial upgrades; apply coherent system upgrades. Any third-party repository must be justified, documented, and separately reviewed; the default is to avoid one.

## Build and release architecture

Maintain separate reproducible Arch-based build profiles for KDE Core and XFCE Core Light. Keep package lists, desktop settings, services, branding, and size budgets distinct. Build in clean, supported environments. Pin or record base release versions and package manifests. Generate checksums and a software inventory. Validate bootability, installer flow, networking, storage, graphics, audio, updates, and basic usability in virtual machines before publishing. Physical hardware testing is required before broad compatibility claims.

## Acceptance gates

1. Requirements and package selection reviewed.
2. Build scripts are reproducible and fail clearly.
3. ISO boots in UEFI and legacy BIOS where supported by the chosen image tooling.
4. Installer and first boot complete without manual repair.
5. Network, storage, audio, display, updates, and core applications are tested.
6. Wallpaper and branding policy is satisfied.
7. Exact ISO byte size and SHA-256 are recorded.
8. Known limitations and test evidence are published.
9. Project owner reviews the evidence and explicitly approves the release.

A build is not a release until all mandatory gates are recorded.
