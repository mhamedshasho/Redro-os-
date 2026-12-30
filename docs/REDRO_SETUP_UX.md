# REDRO Setup — Windows-Inspired Installer Experience

**Status:** Product and engineering specification  
**Edition:** REDRO OS Core  
**Base:** Arch Linux x86_64 + KDE Plasma  
**Live environment:** Archiso  
**Initial installation engine:** Calamares, customized with REDRO branding and configuration

## Product decision

REDRO keeps the familiar **Live Desktop → Install REDRO → Setup Wizard → Installed Desktop** journey.

The user boots the USB and reaches a usable KDE Plasma live desktop before choosing to install. The installer should feel like a polished, guided desktop operating-system setup rather than a generic package installer.

This is a UI and workflow direction. It does not replace the need for a complete, reproducible Archiso profile.

## User journey

1. **Welcome** — REDRO logo, product name, Start installation, and Continue trying REDRO.
2. **Language and region** — display language, keyboard layout, locale, and time zone.
3. **Installation destination** — detected disks, whole-disk or manual partitioning, and clear data-loss warnings.
4. **Installation summary** — show the target disk and planned partition changes; require explicit final confirmation before destructive operations.
5. **Account setup** — username, computer name, password confirmation, and administrator policy.
6. **Install** — meaningful phases, real progress, understandable errors, and retained diagnostic logs.
7. **Finish** — explain USB removal and offer restart; never reboot without confirmation.

## Visual direction

- Windows-inspired clarity and step-by-step pacing, not a pixel-for-pixel Windows clone.
- REDRO identity: red, black, and white; no national flags.
- Calm neutral backgrounds, readable typography, consistent spacing, and large touch-friendly controls.
- One clear primary action per screen, visible back navigation, and a compact step indicator.
- Responsive layout for common laptop and desktop resolutions.
- Keyboard navigation, visible focus, accessible contrast, and screen-reader labels.
- No fake progress: progress must reflect actual installer phases or engine-reported progress.

## Technical implementation strategy

### Phase 1 — Customize Calamares

Use Calamares as the initial installation engine to avoid reimplementing partitioning, bootloader setup, filesystem handling, and installation transactions.

Customize supported branding and configuration surfaces: REDRO logo and text, colors and slideshow, module order and configuration, locale, keyboard, partitioning, users, bootloader, and summary workflow.

Do not claim that branding alone provides a completely custom Windows-style wizard. Validate the actual Calamares UI capabilities in the target version before promising a fully redesigned shell.

### Phase 2 — Evaluate a dedicated REDRO Setup shell

If Calamares cannot deliver the required experience, evaluate a separately maintained setup shell that orchestrates supported installer operations. This is a significant engineering project, not a visual-only wrapper.

Requirements: no improvised disk-formatting commands from UI code; use established and auditable system tools with explicit privilege boundaries; validate every target and operation; require final confirmation for destructive changes; handle cancellation, failures, logs, and recovery states; test only against disposable virtual disks until verified.

## Live-session requirements

- Boot into the REDRO KDE Plasma desktop.
- Provide a visible Install REDRO launcher on the desktop and/or application menu.
- Allow the user to explore the live environment without starting installation.
- Keep live-user autologin and temporary privileges confined to the live environment.
- Configure installed accounts, services, and permissions independently.

## Acceptance criteria

- [ ] Live USB boots to the expected REDRO KDE desktop in supported test firmware modes.
- [ ] Install REDRO launches the setup flow from the live desktop.
- [ ] Language, keyboard, disk, account, and summary steps work.
- [ ] No disk modification occurs before explicit final confirmation.
- [ ] The installer handles missing disks, invalid selections, cancellation, and failures.
- [ ] Installation creates a bootable system on a disposable test disk.
- [ ] Installed system does not inherit live-session autologin or passwordless sudo.
- [ ] First boot reaches the expected REDRO KDE desktop.
- [ ] BIOS and UEFI behavior is tested where supported.
- [ ] Logs, ISO checksum, source commit, and test evidence are retained.

## Current repository blocker

The complete source profile from the build VM is still required before the live ISO can be built reproducibly. The exact profile definition, Arch package-manager configuration, live root filesystem, boot-profile directories, and reproducible Calamares package/configuration must be inspected and synchronized. Do not invent these files or run Archiso against the partial snapshot.

See [Active Engineering Handoff](ACTIVE_HANDOFF.md), [Build Reference](BUILD_REFERENCE.md), and [Testing](TESTING.md).